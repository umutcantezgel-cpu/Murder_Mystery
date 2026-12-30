import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../session/game_session.dart';
import '../stil/schonung.dart';
import '../stil/eingabe.dart';
import '../stil/kino.dart' show MKulisse, MLadevorhang;
import '../stil/rollen.dart' show nimmRad;
import '../stil/tokens.dart' show MFarben;
import '../stil/widgets/m_fokus_fang.dart' show MFokus;
import '../stil/widgets/m_rahmen.dart' show MRahmen;
import 'input/action_button.dart';
import 'input/erste_schritte.dart';
import 'input/joystick.dart';
import 'mordakte_game.dart';
import 'szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;

/// Die 2.5D-Spielszene (Flame) inkl. Joystick, Aktionsknopf und Tastatur.
///
/// Vertrag für die UI: `GameView(session: s)` füllt den verfügbaren Platz.
/// Interaktionen laufen ausschließlich über [GameSession.send]/[GameSession.move];
/// Dialoge, Beweiswand usw. öffnet die UI als Reaktion auf Session-Ereignisse.
///
/// Reservierte Zonen: Joystick = linke 45 % der unteren 60 % (Ursprung dort,
/// wo der Daumen aufsetzt), Aktionsknopf = unten rechts (88 px, 24 px Rand).
/// Langes Drücken auf die Karte außerhalb des Joysticks setzt einen Ping.
class GameView extends StatefulWidget {
  const GameView({
    super.key,
    required this.session,
    this.steuerung = true,
    this.verdeckt = false,
    this.regung,
    this.kameraPassend = false,
    this.sichtRand = SzenenRand.keiner,
    this.umgebung,
    this.fokus,
    this.onWahl,
    this.vorhang,
    this.onBereit,
    this.stumm = false,
    this.ersteSchritte = false,
    this.wem,
    this.losgehen,
  });

  final GameSession session;

  /// Zoom und Ausschnitt folgen Detektiv und Zielen (Partykarte); die Sitzung
  /// braucht dafür [SzenenKamera]. Pinch-Zoom wirkt weiter darauf.
  final bool kameraPassend;

  /// Vom Bedienfeld verdeckter Teil des Bildes (Pixel); der Ausschnitt liegt im Rest.
  final SzenenRand sichtRand;

  /// Hintergrund außerhalb der Karte statt reinem Schwarz.
  final SzenenUmgebung? umgebung;

  /// Ohne [steuerung]: Ein Ziel der laufenden Wahl ist angetippt (Kennung der
  /// Figur oder des Orts). Wischen rollt weiterhin die Seite.
  final void Function(String id)? onWahl;

  /// Joystick, Aktionsknopf und Eingabe; `false` für reine Ansichten
  /// (Rückblende im Partymodus).
  final bool steuerung;

  /// Liegt ein Fenster darüber, bleibt die Welt im Browser stehen ([MordakteGame.verdeckt]).
  final bool verdeckt;

  /// Ändert sich dieser Wert, regt sich auch die verdeckte Welt noch einmal ([MordakteGame.ruehre]).
  final Object? regung;

  /// Was im Browser zu sehen ist, solange der Ort noch entsteht ([MordakteGame.bereit]).
  /// Ohne Angabe die Kulisse der Akte, zu der die Seite gehört.
  final Widget? vorhang;

  /// Der Ort ist zu sehen (`true`) oder entsteht noch hinter dem [vorhang]. Meldet jeden Wechsel,
  /// damit ein Film nicht schon läuft, während ihn noch niemand sieht.
  final ValueChanged<bool>? onBereit;

  /// Ohne jeden Ton ([MordakteGame.stumm]).
  final bool stumm;

  /// Beim allerersten Mal zeigen, wie man läuft und etwas tut ([ErsteSchritte]).
  final bool ersteSchritte;

  /// Name der Person, der man hier hinterhergehen soll, für den Hinweis dazu.
  final String? wem;

  /// Meldet er sich, geht die Figur zum Ziel ([MordakteGame.geheZumZiel]).
  final Listenable? losgehen;

  /// Eigener Fokus der Szene, damit die Seite ihn nach einem Fenster zurückgeben kann.
  final FocusNode? fokus;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  late MordakteGame _game;
  late final FocusNode _focus = widget.fokus ?? FocusNode(debugLabel: 'MordakteScene');
  final JoystickState _joy = JoystickState();

  // Nicht-Joystick-Finger: Ping (langes Drücken) und Pinch-Zoom.
  final Map<int, Offset> _touches = {};
  final Map<int, Offset> _touchStart = {};
  Timer? _longPress;
  double? _pinchStartDist;
  double _pinchStartZoom = 1;

  // Tippen erkennen: kurzer Druck ohne nennenswerte Bewegung (auch in der Joystick-Zone).
  final Map<int, DateTime> _downZeit = {};
  final Map<int, double> _weiteste = {};
  Offset? _joyStart;

  static const double _buttonSize = 88;
  static const double _buttonMargin = 24;

  @override
  void initState() {
    super.initState();
    _game = _createGame(widget.session);
    _joy.addListener(_onJoy);
    MFokus.alsSzene(_focus);
    HardwareKeyboard.instance.addHandler(_verirrteTaste);
    widget.losgehen?.addListener(_losgehen);
  }

  void _losgehen() => _game.geheZumZiel();

  /// Die Einblendung der Seite ([MordakteGame.wartet]).
  Animation<double>? _einblendung;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final a = Schonung.an ? ModalRoute.of(context)?.animation : null;
    if (!identical(a, _einblendung)) {
      _einblendung?.removeStatusListener(_eingeblendet);
      _einblendung = a?..addStatusListener(_eingeblendet);
    }
    _game.wartet = a?.status == AnimationStatus.forward;
  }

  void _eingeblendet(AnimationStatus stand) => _game.wartet = stand == AnimationStatus.forward;

  MordakteGame _createGame(GameSession s) {
    final game = _neuesSpiel(s);
    game.bereit.addListener(() {
      if (mounted && identical(game, _game)) widget.onBereit?.call(game.bereit.value);
    });
    return game;
  }

  MordakteGame _neuesSpiel(GameSession s) => MordakteGame(session: s)
    ..focusNode = _focus
    ..wartet = _einblendung?.status == AnimationStatus.forward
    ..verdeckt = widget.verdeckt
    ..stumm = widget.stumm
    ..begleitet = !widget.steuerung
    ..kameraPassend = widget.kameraPassend
    ..sichtRand = widget.sichtRand
    ..umgebung = widget.umgebung;

  @override
  void didUpdateWidget(GameView old) {
    super.didUpdateWidget(old);
    _game
      ..verdeckt = widget.verdeckt
      ..begleitet = !widget.steuerung
      ..kameraPassend = widget.kameraPassend
      ..sichtRand = widget.sichtRand
      ..umgebung = widget.umgebung;
    if (old.regung != widget.regung) _game.ruehre();
    if (old.losgehen != widget.losgehen) {
      old.losgehen?.removeListener(_losgehen);
      widget.losgehen?.addListener(_losgehen);
    }
    if (!identical(old.session, widget.session)) {
      final prev = _game;
      _game = _createGame(widget.session);
      WidgetsBinding.instance.addPostFrameCallback((_) => prev.dispose());
    }
    // Ist die Szene wieder frei und nichts anderes gewählt, gehören ihr die Tasten.
    if (widget.steuerung && !old.steuerung) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final jetzt = FocusManager.instance.primaryFocus;
        // Liegt ein Fenster darüber, hat es seinen eigenen Bereich und behält die Tasten.
        if (mounted && widget.steuerung && (jetzt == null || jetzt == FocusScope.of(context)) && (ModalRoute.of(context)?.isCurrent ?? true)) _focus.requestFocus();
      });
    }
  }

  /// Hat der Browser die Seite aus dem Blick verloren (er tut das, wenn das Element mit dem Fokus verschwindet), hört
  /// niemand mehr auf die Tasten. Die nächste Lauftaste holt die Welt zurück, statt ins Leere zu gehen.
  bool _verirrteTaste(KeyEvent e) {
    if (e is KeyUpEvent || !widget.steuerung || widget.verdeckt) return false;
    final jetzt = FocusManager.instance.primaryFocus;
    if (jetzt != null && jetzt != FocusManager.instance.rootScope) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    _focus.requestFocus();
    return _game.onKeyEvent(e, HardwareKeyboard.instance.logicalKeysPressed) == KeyEventResult.handled;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_verirrteTaste);
    widget.losgehen?.removeListener(_losgehen);
    _longPress?.cancel();
    _einblendung?.removeStatusListener(_eingeblendet);
    _joy.removeListener(_onJoy);
    _joy.dispose();
    _game.dispose();
    if (widget.fokus == null) _focus.dispose();
    super.dispose();
  }

  void _onJoy() => _game.stick = _joy.vector;

  bool _inJoystickZone(Offset p, Size size) => p.dx < size.width * 0.45 && p.dy > size.height * 0.4;

  void _onDown(PointerDownEvent e, Size size) {
    if (!_focus.hasFocus) _focus.requestFocus();
    // Solange die Welt noch hinter dem Vorhang entsteht, führt kein Klick irgendwohin.
    if (!_game.bereit.value) return;
    final p = e.localPosition;
    _downZeit[e.pointer] = DateTime.now();
    _weiteste[e.pointer] = 0;
    if (!_joy.active && _inJoystickZone(p, size)) {
      _joy.start(e.pointer, p);
      _joyStart = p;
      return;
    }
    _touches[e.pointer] = p;
    _touchStart[e.pointer] = p;
    if (_touches.length == 1) {
      _longPress?.cancel();
      final id = e.pointer;
      _longPress = Timer(const Duration(milliseconds: 520), () {
        final at = _touches[id];
        if (at == null || _touches.length != 1) return;
        final ok = _game.ping(at);
        HapticFeedback.mediumImpact();
        if (!ok) HapticFeedback.lightImpact();
      });
    } else if (_touches.length == 2) {
      _longPress?.cancel();
      final pts = _touches.values.toList();
      _pinchStartDist = (pts[0] - pts[1]).distance;
      _pinchStartZoom = _game.userZoom;
    }
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer == _joy.pointer) {
      final s = _joyStart;
      if (s != null) _weiteste[e.pointer] = math.max(_weiteste[e.pointer] ?? 0, (e.localPosition - s).distance);
      // Der Joystick greift erst, wenn der Finger wirklich zieht; ein Tipp bleibt ein Tipp.
      if ((_weiteste[e.pointer] ?? 0) > 12) _joy.move(e.localPosition);
      return;
    }
    final start0 = _touchStart[e.pointer];
    if (start0 != null) _weiteste[e.pointer] = math.max(_weiteste[e.pointer] ?? 0, (e.localPosition - start0).distance);
    if (!_touches.containsKey(e.pointer)) return;
    _touches[e.pointer] = e.localPosition;
    final start = _touchStart[e.pointer];
    if (start != null && (e.localPosition - start).distance > 14) _longPress?.cancel();
    final d0 = _pinchStartDist;
    if (_touches.length >= 2 && d0 != null && d0 > 10) {
      final pts = _touches.values.toList();
      final d = (pts[0] - pts[1]).distance;
      _game.userZoom = (_pinchStartZoom * d / d0).clamp(0.6, 1.8);
    }
  }

  /// War der Druck [pointer] ein kurzer Tipp ohne Ziehen?
  bool _warTipp(int pointer) {
    final t = _downZeit.remove(pointer);
    final weit = _weiteste.remove(pointer) ?? 0;
    return t != null && weit <= 12 && DateTime.now().difference(t) < const Duration(milliseconds: 380) && _touches.length <= 1;
  }

  void _onUp(int pointer, [Offset? wo]) {
    final tipp = _warTipp(pointer);
    if (pointer == _joy.pointer) {
      _joy.end();
      final start = _joyStart;
      _joyStart = null;
      if (tipp && start != null) _game.tippen(wo ?? start);
      return;
    }
    if (tipp && wo != null && _pinchStartDist == null) {
      _longPress?.cancel();
      _game.tippen(wo);
    }
    _touches.remove(pointer);
    _touchStart.remove(pointer);
    if (_touches.length < 2) _pinchStartDist = null;
    if (_touches.isEmpty) _longPress?.cancel();
  }

  void _onSignal(PointerSignalEvent e) => nimmRad(e, (e) => _game.userZoom = (_game.userZoom * math.exp(-e.scrollDelta.dy * 0.0015)).clamp(0.6, 1.8));

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    // Am PC führen Maus und Tasten: Der Joystick ruht unsichtbar, der Knopf nennt seine Taste.
    // Ein Tablet quer ist ebenso breit, braucht aber den Joystick.
    final amPc = Eingabe.ohneFinger && MRahmen.doppelseite(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final rest = Offset(
          _buttonMargin + pad.left + JoystickState.radius + 14,
          size.height - _buttonMargin - pad.bottom - JoystickState.radius - 14,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            // Eine reine Ansicht liegt den Pfeilen nicht im Weg: Aus ihr fände sonst niemand zurück zu den Knöpfen.
            ExcludeFocusTraversal(
              excluding: !widget.steuerung,
              // Die Welt reicht über das Bild hinaus: Ohne Rand malte sie über Leiste und Papier daneben.
              child: ClipRect(
                child: GameWidget(
                  key: ObjectKey(_game),
                  game: _game,
                  focusNode: _focus,
                  autofocus: widget.steuerung,
                ),
              ),
            ),
            if (Schonung.an) WeltVorhang(bereit: _game.bereit, child: ColoredBox(color: widget.umgebung?.rand ?? _game.backgroundColor(), child: widget.vorhang ?? weltKulisse(context))),
            if (!widget.steuerung && widget.onWahl != null)
              _Zeiger(
                game: _game,
                onHover: (p) => _game.greifbar.value = p != null && _game.wahlBei(p) != null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) {
                    if (_game.wahlBei(d.localPosition) case final id?) widget.onWahl!(id);
                  },
                ),
              ),
            if (widget.steuerung) _Zeiger(game: _game, onHover: _game.zeige, child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _onDown(e, size),
              onPointerMove: _onMove,
              onPointerUp: (e) => _onUp(e.pointer, e.localPosition),
              onPointerCancel: (e) {
                _downZeit.remove(e.pointer);
                _weiteste.remove(e.pointer);
                _onUp(e.pointer);
              },
              onPointerSignal: _onSignal,
              child: _ErstWennDa(
                bereit: _game.bereit,
                child: CustomPaint(
                  painter: JoystickPainter(_joy, rest, _game.palette.accent, ruhend: !amPc),
                  size: size,
                ),
              ),
            )),
            if (widget.steuerung)
              Positioned(
                right: _buttonMargin + pad.right,
                bottom: _buttonMargin + pad.bottom,
                width: amPc ? null : _buttonSize,
                height: amPc ? null : _buttonSize,
                child: _ErstWennDa(
                  bereit: _game.bereit,
                  child: amPc
                      ? ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Aktionsleiste(game: _game))
                      : ActionButton(game: _game, size: _buttonSize),
                ),
              ),
            // Am PC unten in der Mitte, am Handy oben: Unten liegen dort beide Daumen.
            if (widget.steuerung && widget.ersteSchritte)
              Positioned(
                left: 16,
                right: 16,
                top: amPc ? null : math.max(pad.top + 8, widget.sichtRand.oben + 8),
                // Darunter bleibt Platz für das, was die Leute sagen.
                bottom: amPc ? _buttonMargin + pad.bottom + 48 : null,
                child: Center(
                  heightFactor: 1,
                  child: ErsteSchritte(bereit: _game.bereit, gelaufen: _game.gelaufen, gehandelt: _game.gehandelt, gefolgt: _game.gefolgt, ziel: _game.target, wem: widget.wem),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Der Vorhang einer Seite, die selbst keinen mitbringt. Ohne Akte bleibt es bei der Farbe.
Widget? weltKulisse(BuildContext context) {
  final k = MKulisse.von(context), akte = k?.akte ?? MFarben.von(context).akte;
  return akte.isEmpty ? null : MLadevorhang(akte: akte, bild: k?.bild ?? 1);
}

/// Liegt vor der Welt, bis sie steht, und blendet dann auf.
class WeltVorhang extends StatelessWidget {
  const WeltVorhang({super.key, required this.bereit, required this.child});

  final ValueListenable<bool> bereit;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: bereit,
    child: child,
    builder: (_, da, vorhang) => IgnorePointer(
      child: AnimatedOpacity(opacity: da ? 0 : 1, duration: Duration(milliseconds: da ? 450 : 0), child: vorhang),
    ),
  );
}

/// Die Maus am PC: Über allem, was ein Klick anspricht oder anfasst, wird der Zeiger zur Hand.
class _Zeiger extends StatelessWidget {
  const _Zeiger({required this.game, required this.onHover, required this.child});

  final MordakteGame game;

  /// Wo die Maus steht; `null`, sobald sie die Welt verlässt.
  final ValueChanged<Offset?> onHover;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: game.greifbar,
    child: child,
    builder: (_, da, kind) => MouseRegion(
      cursor: da ? SystemMouseCursors.click : MouseCursor.defer,
      onHover: (e) => onHover(e.localPosition),
      onExit: (_) => onHover(null),
      child: kind,
    ),
  );
}

/// Joystick und Knopf der Spielwelt: Vor dem Vorhang böten sie an, was noch niemand sieht.
class _ErstWennDa extends StatelessWidget {
  const _ErstWennDa({required this.bereit, required this.child});

  final ValueListenable<bool> bereit;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: bereit,
    child: child,
    builder: (_, da, knopf) => Visibility(visible: da, maintainState: true, maintainSize: true, maintainAnimation: true, child: knopf!),
  );
}
