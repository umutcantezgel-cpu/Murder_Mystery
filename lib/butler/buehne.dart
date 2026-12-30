import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'pinsel.dart';
import 'spielwerk.dart';
import 'streich.dart';
import 'zeichen.dart';

/// Wo eine Bühne auf dem Bildschirm liegt. Die inneren 400 mal 400 sind immer ganz zu sehen, darüber ist Platz für Befehl und Kerze.
class Feld {
  Feld(this.ort, EdgeInsets rand, {this.gedreht = false}) {
    const kopf = 80.0, fuss = 10.0;
    mass = math.min(ort.width / 400, (ort.height - rand.vertical) / (400 + kopf + fuss));
    final hoch = ort.height / mass, frei = hoch - 400 - kopf - fuss - rand.vertical / mass;
    final oben = kopf + rand.top / mass + frei * 0.5, breit = ort.width / mass;
    ganz = Rect.fromLTWH(200 - breit / 2, -oben, breit, hoch);
  }

  final Rect ort;

  /// Für die Person gegenüber steht alles auf dem Kopf.
  final bool gedreht;
  late final double mass;
  late final Rect ganz;

  Offset zurBuehne(Offset p) {
    final q = gedreht ? ort.topLeft + (ort.bottomRight - p) : p;
    return (q - ort.topLeft) / mass + ganz.topLeft;
  }

  void rahme(Canvas c, VoidCallback malt) {
    c.save();
    c.clipRect(ort);
    if (gedreht) {
      c.translate(ort.center.dx, ort.center.dy);
      c.rotate(math.pi);
      c.translate(-ort.center.dx, -ort.center.dy);
    }
    c.translate(ort.left, ort.top);
    c.scale(mass);
    c.translate(-ganz.left, -ganz.top);
    malt();
    c.restore();
  }
}

/// Malt, was bei zweien zwischen den Aufgaben zu sehen ist.
typedef Duellmaler = void Function(Canvas c, Rect ganz, int platz, Brettstand brett);

/// Spielt ein [Spielwerk] auf dem ganzen Bildschirm: Uhr, Hände, Pause.
class Butlerbuehne extends StatefulWidget {
  const Butlerbuehne({super.key, required this.werk, required this.onEnde, required this.onRaus, this.duellbrett, this.streich, this.gruppe = false});
  final Spielwerk werk;
  final VoidCallback onEnde, onRaus;
  final Duellmaler? duellbrett;

  /// Was einem jemand eingebrockt hat, siehe `gemeinsam/`.
  final Streich? streich;

  /// Alle spielen zugleich am eigenen Gerät: Die Pause hält nur das eigene an.
  final bool gruppe;

  @override
  State<Butlerbuehne> createState() => ButlerbuehneState();
}

class _Uhr extends ChangeNotifier {
  void tick() => notifyListeners();
}

class ButlerbuehneState extends State<Butlerbuehne> with SingleTickerProviderStateMixin {
  final _uhr = _Uhr(), _fokus = FocusNode(debugLabel: 'Butler', skipTraversal: true);
  late final Ticker _ticker;
  late final AppLifecycleListener _ruht;
  Duration _zuletzt = Duration.zero;
  final _finger = <int, int>{};
  bool _pause = false, _vorbei = false;
  Akt? _akt;
  String _gerufen = '';
  List<Feld> _felder = const [];
  late final List<_Kulisse> _kulissen = [for (final _ in werk.plaetze) _Kulisse()];

  Spielwerk get werk => widget.werk;

  /// Nur für Bilder und Tests.
  Feld feld([int platz = 0]) => _felder[platz];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _ruht = AppLifecycleListener(onHide: () => _halte(true));
  }

  @override
  void dispose() {
    _ruht.dispose();
    _ticker.dispose();
    _uhr.dispose();
    _fokus.dispose();
    for (final k in _kulissen) {
      k.dispose();
    }
    super.dispose();
  }

  void _tick(Duration jetzt) {
    final dt = _zuletzt == Duration.zero ? 0.0 : math.min(0.05, (jetzt - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = jetzt;
    werk.tick(dt);
    if (werk.akt != _akt) {
      if (werk.akt == Akt.danach) werk.plaetze.every((p) => p.a!.ausgang!) ? Haptics.light() : Haptics.medium();
      _akt = werk.akt;
      if (werk.akt == Akt.befehl && werk.befehl != _gerufen) setState(() => _gerufen = werk.befehl);
    }
    if (werk.akt == Akt.ende) {
      if (_vorbei) return;
      _vorbei = true;
      _ticker.stop();
      // Der Wechsel zur nächsten Seite wartet das laufende Bild ab.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onEnde();
      });
      return;
    }
    _uhr.tick();
  }

  void _halte(bool an) {
    if (_pause == an || _vorbei || !mounted) return;
    setState(() => _pause = an);
    if (an) {
      werk.lasseAlles();
      _finger.clear();
      _ticker.stop();
    } else {
      _zuletzt = Duration.zero;
      _ticker.start();
      _fokus.requestFocus();
    }
  }

  void _zurueck() => _pause ? widget.onRaus() : _halte(true);

  Offset _ort(int i, Offset p) {
    final o = _felder[i].zurBuehne(p), s = widget.streich;
    return s == null || werk.akt == Akt.brett ? o : s.heraus(o, werk.seitBefehl);
  }

  int _platzBei(Offset p) => math.max(0, _felder.indexWhere((f) => f.ort.contains(p)));

  void _ab(PointerDownEvent e) {
    if (_pause || _felder.isEmpty) return;
    if (e.kind == PointerDeviceKind.mouse && e.buttons != 1) return;
    _fokus.requestFocus();
    final i = _finger[e.pointer] = _platzBei(e.localPosition);
    werk.druck(i, _ort(i, e.localPosition));
  }

  void _bewegt(PointerMoveEvent e) {
    final i = _finger[e.pointer];
    if (i == null) return;
    final wo = _ort(i, e.localPosition);
    werk.zug(i, wo, wo - _ort(i, e.localPosition - e.localDelta));
  }

  void _auf(PointerEvent e) {
    final i = _finger.remove(e.pointer);
    if (i != null && !_finger.containsValue(i)) werk.los(i);
  }

  void _schwebt(PointerHoverEvent e) {
    if (_pause || _felder.isEmpty || werk.plaetze.length > 1) return;
    werk.schwebe(0, _ort(0, e.localPosition));
  }

  static final _pfeile = {LogicalKeyboardKey.arrowLeft: Seite.links, LogicalKeyboardKey.arrowRight: Seite.rechts, LogicalKeyboardKey.arrowUp: Seite.hoch, LogicalKeyboardKey.arrowDown: Seite.runter};

  /// Nach der Lage auf der Tastatur, damit es auch auf anderen Belegungen links, rechts, hoch und runter ist.
  static final _linkeHand = {PhysicalKeyboardKey.keyA: Seite.links, PhysicalKeyboardKey.keyD: Seite.rechts, PhysicalKeyboardKey.keyW: Seite.hoch, PhysicalKeyboardKey.keyS: Seite.runter};
  /// E drückt überall im Spiel den Hauptknopf, also auch hier. Leertaste und E liegen bei der linken Hand.
  static final _ok = {LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.gameButtonA, ..._links}, _links = {LogicalKeyboardKey.space, LogicalKeyboardKey.keyE};

  KeyEventResult _taste(FocusNode n, KeyEvent e) {
    if (_pause || !(ModalRoute.of(context)?.isCurrent ?? true)) return KeyEventResult.ignored;
    final zwei = werk.plaetze.length > 1, unten = e is! KeyUpEvent;
    if (_pfeile[e.logicalKey] case final s?) {
      if (e is! KeyRepeatEvent) werk.pfeil(zwei ? 1 : 0, widget.streich?.pfeil(s) ?? s, unten);
      return KeyEventResult.handled;
    }
    if (_linkeHand[e.physicalKey] case final s?) {
      if (e is! KeyRepeatEvent) werk.pfeil(0, widget.streich?.pfeil(s) ?? s, unten);
      return KeyEventResult.handled;
    }
    if (_ok.contains(e.logicalKey)) {
      final i = zwei && !_links.contains(e.logicalKey) ? 1 : 0;
      if (e is KeyDownEvent) werk.druck(i, null);
      if (e is KeyUpEvent) werk.los(i);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.pause && e is KeyDownEvent) {
      _halte(true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  List<Feld> _teile(Size s, EdgeInsets rand) {
    if (werk.plaetze.length < 2) return [Feld(Offset.zero & s, rand)];
    if (s.width > s.height) {
      final b = s.width / 2 - 3;
      return [Feld(Rect.fromLTWH(0, 0, b, s.height), rand.copyWith(right: 0)), Feld(Rect.fromLTWH(b + 6, 0, b, s.height), rand.copyWith(left: 0))];
    }
    final h = s.height / 2 - 3;
    // Oben sitzt die Person gegenüber: Ihr Rand ist der obere, nur von ihr aus gesehen unten.
    return [Feld(Rect.fromLTWH(0, 0, s.width, h), EdgeInsets.only(bottom: rand.top), gedreht: true), Feld(Rect.fromLTWH(0, h + 6, s.width, h), EdgeInsets.only(bottom: rand.bottom))];
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), rand = MediaQuery.paddingOf(context);
    return MZurueck(
      onZurueck: _zurueck,
      child: Scaffold(
        backgroundColor: const Color(0xFF241230),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Focus(
              focusNode: _fokus,
              autofocus: true,
              onKeyEvent: _taste,
              child: Semantics(
                label: _gerufen,
                liveRegion: true,
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _ab,
                  onPointerMove: _bewegt,
                  onPointerUp: _auf,
                  onPointerCancel: _auf,
                  onPointerHover: _schwebt,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      _felder = _teile(box.biggest, rand);
                      return RepaintBoundary(
                        child: CustomPaint(
                          size: box.biggest,
                          willChange: true,
                          painter: _Maler(werk, _felder, _kulissen, widget.duellbrett, MediaQuery.devicePixelRatioOf(context), l.but_weiter, _uhr, streich: widget.streich, urteil: widget.gruppe),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            if (_pause)
              Positioned.fill(
                child: MFokusFang(
                  child: ColoredBox(
                    color: const Color(0xE6241230),
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(MMass.s24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l.but_pause, textAlign: TextAlign.center, style: MSchrift.von(context).titel.copyWith(fontSize: 40, color: const Color(0xFFFFF2D6))),
                              const SizedBox(height: MMass.s8),
                              Text(widget.gruppe ? l.emp_pause : l.but_pause_text, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 18, color: const Color(0xFFE9DCF2))),
                              const SizedBox(height: MMass.s24),
                              MKnopf(key: const ValueKey('butler-weiter'), text: l.but_weiter, icon: Icons.play_arrow_rounded, gross: true, onPressed: () => _halte(false)),
                              const SizedBox(height: MMass.s12),
                              MKnopf(key: const ValueKey('butler-raus'), text: l.but_feierabend, icon: Icons.logout_rounded, art: MKnopfArt.zweit, onPressed: widget.onRaus),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              _pausenknopf(context, l, rand),
          ],
        ),
      ),
    );
  }

  Widget _pausenknopf(BuildContext context, L l, EdgeInsets rand) {
    final mitte = werk.plaetze.length > 1, hochkant = MediaQuery.sizeOf(context).height >= MediaQuery.sizeOf(context).width;
    final knopf = Semantics(
      button: true,
      label: l.but_pause,
      excludeSemantics: true,
      child: MTipp(
        key: const ValueKey('butler-pause'),
        onTap: () => _halte(true),
        child: const DecoratedBox(
          decoration: BoxDecoration(color: Color(0xB82A1036), shape: BoxShape.circle),
          child: SizedBox.square(dimension: 48, child: Icon(Icons.pause_rounded, size: 28, color: Color(0xFFFFF2D6))),
        ),
      ),
    );
    if (!mitte) return Positioned(top: rand.top + 8, right: rand.right + 8, child: knopf);
    return hochkant ? Align(alignment: Alignment.centerRight, child: knopf) : Align(alignment: Alignment.topCenter, child: Padding(padding: EdgeInsets.only(top: rand.top + 8), child: knopf));
  }
}

/// Dasselbe Haus zum Zuschauen: Auf der großen Bühne spielt niemand, da läuft nur die Uhr.
class Butlerblick extends StatefulWidget {
  const Butlerblick({super.key, required this.werk});
  final Spielwerk werk;

  @override
  State<Butlerblick> createState() => _ButlerblickState();
}

class _ButlerblickState extends State<Butlerblick> with SingleTickerProviderStateMixin {
  final _uhr = _Uhr(), _kulisse = _Kulisse();
  late final Ticker _ticker = createTicker(_tick);
  Duration _zuletzt = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _tick(Duration jetzt) {
    final dt = _zuletzt == Duration.zero ? 0.0 : math.min(0.05, (jetzt - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = jetzt;
    widget.werk.tick(dt);
    widget.werk.akt == Akt.ende ? _ticker.stop() : _uhr.tick();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _uhr.dispose();
    _kulisse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => RepaintBoundary(
      child: CustomPaint(
        size: box.biggest,
        willChange: true,
        painter: _Maler(widget.werk, [Feld(Offset.zero & box.biggest, EdgeInsets.zero)], [_kulisse], null, MediaQuery.devicePixelRatioOf(context), '', _uhr),
      ),
    ),
  );
}

/// Die Rückwand einer Aufgabe als fertiges Bild. Sie steht still, also wird sie nur einmal gemalt.
class _Kulisse {
  Object? _was;
  Size _groesse = Size.zero;
  ui.Image? _bild;

  void lege(Canvas c, Object was, Feld f, double dichte, void Function(Canvas, Rect) malt) {
    if (_was != was || _groesse != f.ort.size) {
      _bild?.dispose();
      _was = was;
      _groesse = f.ort.size;
      // Schärfer als zweifach sieht auf einer bewegten Bühne niemand.
      final d = math.min(2.0, dichte), r = ui.PictureRecorder(), b = Canvas(r);
      b.scale(d * f.mass);
      b.translate(-f.ganz.left, -f.ganz.top);
      malt(b, f.ganz);
      final p = r.endRecording();
      _bild = p.toImageSync(math.max(1, (f.ort.width * d).ceil()), math.max(1, (f.ort.height * d).ceil()));
      p.dispose();
    }
    final i = _bild!, d = math.min(2.0, dichte);
    c.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()), f.ganz.topLeft & Size(i.width / d / f.mass, i.height / d / f.mass), Paint()..filterQuality = FilterQuality.low);
  }

  void dispose() => _bild?.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.werk, this.felder, this.kulissen, this.duellbrett, this.dichte, this.weiter, Listenable uhr, {this.streich, this.urteil = false}) : super(repaint: uhr);
  final Spielwerk werk;
  final List<Feld> felder;
  final List<_Kulisse> kulissen;
  final Duellmaler? duellbrett;
  final double dichte;
  final String weiter;
  final Streich? streich;
  final bool urteil;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, f) in felder.indexed) {
      f.rahme(canvas, () => _feld(canvas, i, f));
    }
  }

  void _feld(Canvas c, int i, Feld f) {
    final p = werk.plaetze[i];
    if (werk.akt == Akt.brett || p.a == null) {
      final b = werk.brett;
      if (b == null) return;
      if (duellbrett case final d?) return d(c, f.ganz, i, b.brett);
      kulissen[i].lege(c, 'brett', f, dichte, maleBrettHinten);
      return maleBrett(c, f.ganz, b.brett..weiter = b.wartet ? weiter : '');
    }
    final a = p.a!;
    void szene() {
      kulissen[i].lege(c, a, f, dichte, a.maleHinten);
      a.male(c, f.ganz);
    }

    if (streich case final s?) {
      s.ruecke(c, f.ganz, werk.seitBefehl, szene);
      // Danach ist wieder Licht, damit man sieht, was man angerichtet hat.
      if (werk.akt != Akt.danach) s.maleDavor(c, f.ganz, werk.seitBefehl, p.h.tasten ? null : p.h.zeiger);
    } else {
      szene();
    }
    if (werk.akt == Akt.spiel || werk.akt == Akt.befehl) kerze(c, Rect.fromLTRB(70, -20 - hoeher(f.ganz), 330, -8 - hoeher(f.ganz)), p.entschieden != null ? 0 : werk.anteil(p), werk.uhr);
    if (werk.akt != Akt.danach && p.entschieden == null) maleBefehl(c, f.ganz, werk.befehl, a.griff, werk.seitBefehl, werk.uhr);
    if ((felder.length > 1 || urteil) && p.entschieden != null) _urteil(c, a);
  }

  /// Im Duell sieht man sofort, wie es bei einem selbst ausging.
  void _urteil(Canvas c, Aufgabe a) {
    final u = hoppla(a.danach * 3), gut = a.ausgang!;
    c.um(const Offset(200, -44), 0, gross: u, () {
      c.kreis(Offset.zero, 27, gut ? Bunt.gruen : Bunt.rot);
      if (gut) {
        c.zug(
          Path()
            ..moveTo(-13, 1)
            ..lineTo(-3, 11)
            ..lineTo(14, -10),
          7,
          Bunt.weiss,
        );
      } else {
        c.strich(const Offset(-10, -10), const Offset(10, 10), 7, Bunt.weiss);
        c.strich(const Offset(10, -10), const Offset(-10, 10), 7, Bunt.weiss);
      }
    });
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
