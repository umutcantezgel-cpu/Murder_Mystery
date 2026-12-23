import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../einsatz/bausteine.dart';
import '../game/game_view.dart';
import '../game/schleichen.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/daten.dart';
import '../stil/stil.dart';
import 'auftrag.dart';
import 'karte.dart';

/// Was auf der Straße herauskam.
typedef Strassenbilanz = ({List<Aufnahme> aufnahmen, int stutzer, int fehler});

/// Der Auftrag auf der Straße: alle Abschnitte nacheinander, mit Kamera.
class StrassenSpiel extends StatefulWidget {
  const StrassenSpiel({super.key, required this.auftrag, required this.daten, required this.onFertig, required this.onRaus, this.ab = 0});
  final Beschattungsauftrag auftrag;

  /// Erster Abschnitt (Bildwerkstatt).
  final int ab;

  /// Die Altstadt je Abschnitt (Wetter und Tageszeit können wechseln).
  final PartyDaten Function(int abschnitt) daten;
  final void Function(Strassenbilanz bilanz) onFertig;
  final VoidCallback onRaus;

  @override
  State<StrassenSpiel> createState() => StrassenSpielState();
}

class StrassenSpielState extends State<StrassenSpiel> with WidgetsBindingObserver {
  late StrassenKarte karte = _neueKarte(widget.ab);
  final List<Aufnahme> _aufnahmen = [];
  int _stutzer = 0, _fehler = 0;

  final _fokus = FocusNode(debugLabel: 'Beschattung');
  final _bild = GlobalKey(debugLabel: 'Straßenbild');

  // Was gerade über der Szene liegt.
  bool _einblendung = true, _abbruch = false;
  SchleichEnde? _aus;

  /// Ein Satz, der kurz oben steht (Hinweise, Antworten von Passanten).
  String? _zettel;
  Timer? _zettelZeit;

  /// Mitte des Suchers im Bild.
  Offset? _mitte;
  bool _blitzt = false;
  Aufnahme? _frisch;

  bool get _frei => !_einblendung && !_abbruch && _aus == null;

  StrassenKarte _neueKarte(int nr, {int film = 12, bool umgezogen = false}) => StrassenKarte(
    widget.daten(nr),
    widget.auftrag,
    abschnittNr: nr,
    film: film,
    umgezogen: umgezogen,
    aufnahmen: _aufnahmen,
    onEnde: _ende,
    onHinweis: _sage,
  )..halte(true);

  void _auf(VoidCallback was) {
    if (!mounted) return;
    setState(was);
    if (!_frei) karte.hebeKamera(false);
    karte.halte(!_frei);
  }

  void _sage(String text, {int sekunden = 6}) {
    if (!mounted) return;
    _zettelZeit?.cancel();
    setState(() => _zettel = text);
    _zettelZeit = Timer(Duration(seconds: sekunden), () {
      if (mounted) setState(() => _zettel = null);
    });
  }

  void _ende(SchleichEnde e) {
    if (!mounted) return;
    if (e != SchleichEnde.gelungen) return _auf(() => _aus = e);
    _stutzer += karte.stutzer;
    _fehler += karte.fehler;
    final naechster = karte.abschnittNr + 1;
    if (naechster >= widget.auftrag.abschnitte.length) return widget.onFertig((aufnahmen: _aufnahmen, stutzer: _stutzer, fehler: _fehler));
    final alt = karte;
    setState(() {
      karte = _neueKarte(naechster, film: math.max(alt.film, 8), umgezogen: alt.umgezogen)..bewegungReduziert = MBewegung.ruhig(context);
      _einblendung = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(alt.dispose()));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _frei) _auf(() => _abbruch = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    karte.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _zettelZeit?.cancel();
    _fokus.dispose();
    unawaited(karte.dispose());
    super.dispose();
  }

  /// Die Einblendung ist gelesen, es geht los.
  void beginne() {
    _auf(() => _einblendung = false);
    _fokus.requestFocus();
    if (karte.abschnitt.tipp case final tipp?) _sage(tipp, sekunden: 9);
  }

  // --- Kamera --------------------------------------------------------------------

  void _kamera() {
    if (!_frei) return;
    if (karte.sucher) return karte.hebeKamera(false);
    if (karte.film <= 0) return _sage(L.of(context).beschattung_film_leer, sekunden: 3);
    final g = MediaQuery.sizeOf(context);
    setState(() => _mitte = karte.zielImBild ?? Offset(g.width / 2, g.height * 0.42));
    karte.hebeKamera(true);
  }

  /// Rückt den Sucher auf eine Stelle im Bild.
  void zieleAuf(Offset? stelle) {
    if (stelle != null) setState(() => _mitte = stelle);
  }

  Size _rahmenGroesse(Size flaeche) {
    final b = math.min(math.min(flaeche.width * 0.7, flaeche.height * 0.56 * 4 / 3), 348.0);
    return Size(b, b * 3 / 4);
  }

  Rect _rahmen(Size flaeche) {
    final g = _rahmenGroesse(flaeche), m = _mitte ?? flaeche.center(Offset.zero);
    return Rect.fromCenter(
      center: Offset(m.dx.clamp(g.width / 2, math.max(g.width / 2, flaeche.width - g.width / 2)), m.dy.clamp(g.height / 2, math.max(g.height / 2, flaeche.height - g.height / 2))),
      width: g.width,
      height: g.height,
    );
  }

  Future<void> ausloesen() async {
    if (!karte.sucher || _blitzt) return;
    final rand = _bild.currentContext?.findRenderObject();
    if (rand is! RenderRepaintBoundary) return;
    final rahmen = _rahmen(rand.size), k = karte, a = k.loeseAus(rahmen);
    if (a == null) return _sage(L.of(context).beschattung_film_leer, sekunden: 3);
    Klang.instanz.spiele('schalter', laut: 0.8, tonhoehe: 0.8);
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _blitzt = true);
    // Ein Bild lang malt die Karte nur, was ein Foto zeigen würde.
    k.nurBild = true;
    try {
      SchedulerBinding.instance.scheduleFrame();
      await SchedulerBinding.instance.endOfFrame;
      SchedulerBinding.instance.scheduleFrame();
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted) return;
      a.bild = await _schneideAus(rand, rahmen);
    } finally {
      k.nurBild = false;
    }
    if (!mounted) return;
    setState(() {
      _blitzt = false;
      _frisch = a;
    });
    if (k.film <= 0) k.hebeKamera(false);
    unawaited(Future<void>.delayed(const Duration(milliseconds: 2600), () {
      if (mounted && identical(_frisch, a)) setState(() => _frisch = null);
    }));
  }

  static const _breite = 560.0;

  Future<ui.Image> _schneideAus(RenderRepaintBoundary rand, Rect rahmen) async {
    final fein = (_breite / rahmen.width).clamp(1.0, 2.5);
    final ganz = await rand.toImage(pixelRatio: fein);
    final auf = ui.PictureRecorder();
    const ziel = Rect.fromLTWH(0, 0, _breite, _breite * 3 / 4);
    Canvas(auf).drawImageRect(ganz, Rect.fromLTRB(rahmen.left * fein, rahmen.top * fein, rahmen.right * fein, rahmen.bottom * fein), ziel, Paint()..filterQuality = FilterQuality.medium);
    final bild = await auf.endRecording().toImage(ziel.width.round(), ziel.height.round());
    ganz.dispose();
    return bild;
  }

  void _mantel() {
    if (!_frei || karte.sucher || !karte.kannUmziehen) return;
    karte.ziehDichUm();
    _sage(L.of(context).beschattung_mantel_getauscht, sekunden: 3);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (!_frei || e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (karte.sucher) {
      final druck = e is KeyDownEvent;
      if (druck && (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.keyE)) {
        unawaited(ausloesen());
      } else if (druck && (k == LogicalKeyboardKey.escape || k == LogicalKeyboardKey.keyC || k == LogicalKeyboardKey.keyL)) {
        _kamera();
      } else if (!_Sucher.richtungen.containsKey(k)) {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (k) {
      case LogicalKeyboardKey.keyC || LogicalKeyboardKey.keyL:
        _kamera();
      case LogicalKeyboardKey.keyM || LogicalKeyboardKey.keyN:
        _mantel();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Aufbau --------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final rand = MediaQuery.paddingOf(context), quer = MediaQuery.orientationOf(context) == Orientation.landscape;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (karte.sucher) return karte.hebeKamera(false);
        if (_abbruch) return _auf(() => _abbruch = false);
        if (_frei) _auf(() => _abbruch = true);
      },
      child: _mitMusik(
        Scaffold(
          backgroundColor: f.grund,
          body: Focus(
            onKeyEvent: _taste,
            canRequestFocus: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ValueListenableBuilder(
                    valueListenable: karte.anzeige,
                    builder: (context, _, _) => RepaintBoundary(
                      key: _bild,
                      child: GameView(
                        session: karte,
                        fokus: _fokus,
                        steuerung: _frei && !karte.sucher,
                        sichtRand: quer
                            ? SzenenRand(oben: rand.top + 64, unten: rand.bottom + 16, links: rand.left + 24, rechts: rand.right + 120)
                            : SzenenRand(oben: rand.top + 72, unten: rand.bottom + 200),
                        umgebung: SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ValueListenableBuilder(
                    valueListenable: karte.anzeige,
                    builder: (context, _, _) => !_frei ? const SizedBox.shrink() : (karte.sucher ? _sucher(context) : _leiste(context)),
                  ),
                ),
                if (_frei) _untertitel(context),
                if (_frisch case final a?) _abzug(context, a),
                if (_blitzt) const Positioned.fill(child: IgnorePointer(child: ColoredBox(color: Color(0xF2FFFFFF)))),
                if (!_frei) Positioned.fill(child: _auflage(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mitMusik(Widget kind) => ValueListenableBuilder(
    valueListenable: karte.anzeige,
    builder: (_, _, kind) {
      final g = karte.gang;
      final druck = !_frei ? 0.0 : math.max(g.argwohn > 0.5 ? 0.8 : (g.argwohn > g.gemerkt + 0.1 ? 0.45 : 0.0), g.kalt > 0.4 ? 0.7 : 0.0);
      return KapitelMusik(akte: 'haelfte', szene: Kapitelszene.schleichen, druck: druck, child: kind!);
    },
    child: kind,
  );

  Widget _leiste(BuildContext context) {
    final l = L.of(context);
    final amPc = Eingabe.tastatur && MRahmen.doppelseite(context);
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            top: MMass.s8,
            left: MMass.s8,
            right: MMass.s8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RundKnopf(icon: Icons.arrow_back_rounded, text: l.beschattung_abbrechen, onTap: () => _auf(() => _abbruch = true)),
                const SizedBox(width: MMass.s8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: _zettel == null ? const SizedBox.shrink() : Zettel(_zettel!, key: ValueKey(_zettel)),
                  ),
                ),
                const SizedBox(width: MMass.s8),
                _Lage(karte),
              ],
            ),
          ),
          Positioned(
            right: 24 + 10,
            bottom: 24 + 88 + MMass.s16,
            child: MitTaste(
              taste: amPc ? const MTaste('C', pad: 'X', hell: true) : null,
              child: RundKnopf(key: const ValueKey('kamera'), icon: Icons.photo_camera_rounded, text: '${l.beschattung_kamera}. ${l.beschattung_film(karte.film)}', gross: true, zahl: karte.film, onTap: _kamera),
            ),
          ),
          if (!karte.umgezogen)
            Positioned(
              right: 24 + 88 + (amPc ? 44 : MMass.s16),
              bottom: 24 + 10,
              child: MitTaste(
                taste: amPc ? const MTaste('M', pad: 'Y', hell: true) : null,
                child: RundKnopf(key: const ValueKey('mantel'), icon: Icons.checkroom_rounded, text: l.beschattung_mantel, gross: true, onTap: karte.kannUmziehen ? _mantel : null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sucher(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _Sucher(
      rahmen: _rahmen(box.biggest),
      karte: karte,
      zeichen: !_blitzt,
      onZieh: (d) => setState(() => _mitte = _rahmen(box.biggest).center + d),
      onAusloesen: () => unawaited(ausloesen()),
      onWeg: () => karte.hebeKamera(false),
    ),
  );

  /// Was in der Nähe gesagt wird, unten im Bild wie im Kino.
  Widget _untertitel(BuildContext context) => Positioned(
    left: MMass.s16,
    right: MMass.s16,
    bottom: MediaQuery.orientationOf(context) == Orientation.landscape ? MMass.s20 : 24 + 88 * 2 + MMass.s32,
    child: IgnorePointer(
      child: SafeArea(
        child: Center(
          child: ValueListenableBuilder(
            valueListenable: karte.rede,
            builder: (context, r, _) {
              if (r == null || karte.sucher) return const SizedBox.shrink();
              final f = MFarben.von(context), t = MSchrift.von(context);
              return ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: f.grund.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(MMass.r10)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: MMass.s8),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${r.wer}: ', style: TextStyle(color: f.akzentHell, fontWeight: FontWeight.w700)),
                          TextSpan(text: r.text),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: t.text.copyWith(fontSize: 18, height: 1.35),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  /// Der frische Abzug, kurz oben im Bild.
  Widget _abzug(BuildContext context, Aufnahme a) => Positioned(
    top: MediaQuery.paddingOf(context).top + 68,
    left: MMass.s16,
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(a),
        tween: Tween(begin: 0, end: 1),
        duration: MBewegung.normal(context),
        curve: Curves.easeOutBack,
        builder: (context, k, kind) => Transform.rotate(angle: -0.06 * k, child: Transform.scale(scale: 0.5 + 0.5 * k, child: kind)),
        child: Abzug(a, breite: 150, unten: guetetext(L.of(context), a.guete)),
      ),
    ),
  );

  Widget _auflage(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    Widget tafel(List<Widget> inhalt, {bool unten = false, required Key key, Color grund = const Color(0x66000000)}) => ColoredBox(
      color: grund,
      child: Auflage(
        key: key,
        unten: unten,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: inhalt),
      ),
    );
    if (_abbruch) {
      return tafel(key: const ValueKey('abbruch'), [
        Text(l.beschattung_abbruch_frage, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s16),
        MKnopf(text: l.beschattung_bleiben, breit: true, onPressed: () => _auf(() => _abbruch = false)),
        const SizedBox(height: MMass.s12),
        MKnopf(text: l.beschattung_abbrechen, art: MKnopfArt.zweit, breit: true, onPressed: widget.onRaus),
      ]);
    }
    if (_aus case final e?) {
      final verloren = e == SchleichEnde.verloren;
      final hier = verloren ? karte.abschnitt.verloren : karte.abschnitt.entdeckt;
      final texte = hier.isNotEmpty ? hier : (verloren ? widget.auftrag.verloren : widget.auftrag.entdeckt);
      return tafel(key: const ValueKey('aus'), [
        Text(verloren ? l.beschattung_verloren : l.beschattung_entdeckt, style: t.titel.copyWith(color: f.signal)),
        const SizedBox(height: MMass.s8),
        for (final z in texte) Text(z, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s16),
        MKnopf(
          text: l.beschattung_weiter_ab,
          icon: Icons.replay_rounded,
          breit: true,
          onPressed: () {
            karte.nochmal();
            _auf(() => _aus = null);
          },
        ),
      ]);
    }
    final a = karte.abschnitt;
    return tafel(key: ValueKey('einblendung-${karte.abschnittNr}'), unten: true, grund: const Color(0x4D000000), [
      for (final z in a.einblendung) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z, style: t.text.copyWith(fontSize: 19, height: 1.45))),
      const SizedBox(height: MMass.s8),
      MKnopf(
        text: l.beschattung_weiter,
        breit: true,
        onPressed: beginne,
      ),
    ]);
  }
}

String guetetext(L l, int guete) => switch (guete) {
  0 => l.beschattung_guete_0,
  1 => l.beschattung_guete_1,
  2 => l.beschattung_guete_2,
  _ => l.beschattung_guete_3,
};

/// Der Blick durch die Kamera: Der Rahmen lässt sich ziehen, mit den Pfeilen
/// oder dem Stick verschieben, und zeigt an den Ecken, wie gut das Bild wird.
class _Sucher extends StatefulWidget {
  const _Sucher({required this.rahmen, required this.karte, required this.onZieh, required this.onAusloesen, required this.onWeg, required this.zeichen});
  final Rect rahmen;
  final StrassenKarte karte;
  final void Function(Offset d) onZieh;
  final VoidCallback onAusloesen, onWeg;
  final bool zeichen;

  static final richtungen = {
    LogicalKeyboardKey.arrowLeft: const Offset(-1, 0),
    LogicalKeyboardKey.keyA: const Offset(-1, 0),
    LogicalKeyboardKey.arrowRight: const Offset(1, 0),
    LogicalKeyboardKey.keyD: const Offset(1, 0),
    LogicalKeyboardKey.arrowUp: const Offset(0, -1),
    LogicalKeyboardKey.keyW: const Offset(0, -1),
    LogicalKeyboardKey.arrowDown: const Offset(0, 1),
    LogicalKeyboardKey.keyS: const Offset(0, 1),
  };

  @override
  State<_Sucher> createState() => _SucherState();
}

class _SucherState extends State<_Sucher> with SingleTickerProviderStateMixin {
  late final Ticker _uhr;
  Duration _alt = Duration.zero;
  int _guete = 0;

  @override
  void initState() {
    super.initState();
    _uhr = createTicker(_takt)..start();
  }

  void _takt(Duration t) {
    final dt = (t - _alt).inMicroseconds / 1e6;
    _alt = t;
    var d = Offset.zero;
    for (final k in HardwareKeyboard.instance.logicalKeysPressed) {
      d += _Sucher.richtungen[k] ?? Offset.zero;
    }
    if (d != Offset.zero) widget.onZieh(d / d.distance * 320 * math.min(dt, 0.05));
    final g = widget.karte.vorschau(widget.rahmen);
    if (g != _guete) {
      if (g == 3) unawaited(HapticFeedback.selectionClick());
      setState(() => _guete = g);
    }
  }

  @override
  void dispose() {
    _uhr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final amPc = Eingabe.tastatur && MRahmen.doppelseite(context);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (d) => widget.onZieh(d.delta),
            onTapUp: (d) => widget.onZieh(d.localPosition - widget.rahmen.center),
            child: CustomPaint(painter: _SucherBild(widget.rahmen, _guete, f.akzentHell)),
          ),
        ),
        if (widget.zeichen)
          Positioned(
            left: widget.rahmen.left,
            width: widget.rahmen.width,
            top: math.max(MediaQuery.paddingOf(context).top + 4, widget.rahmen.top - 34),
            child: IgnorePointer(
              child: Text(
                _guete == 0 ? l.beschattung_film(widget.karte.film) : guetetext(l, _guete),
                textAlign: TextAlign.center,
                style: t.text.copyWith(color: _guete == 3 ? f.akzentHell : Colors.white, fontWeight: FontWeight.w700, shadows: const [Shadow(color: Color(0xFF000000), blurRadius: 6)]),
              ),
            ),
          ),
        SafeArea(
          child: Stack(
            children: [
              Positioned(
                right: 24,
                bottom: 24,
                child: MitTaste(
                  taste: amPc ? const MTaste('Enter', pad: 'A', hell: true) : null,
                  child: RundKnopf(key: const ValueKey('ausloesen'), icon: Icons.camera_rounded, text: l.beschattung_ausloesen, gross: true, riesig: true, an: _guete >= 2, onTap: widget.onAusloesen),
                ),
              ),
              Positioned(
                left: 24,
                bottom: 24 + 10,
                child: MitTaste(
                  taste: amPc ? const MTaste('Esc', pad: 'B', hell: true) : null,
                  child: RundKnopf(key: const ValueKey('kamera-weg'), icon: Icons.close_rounded, text: l.beschattung_kamera_weg, gross: true, onTap: widget.onWeg),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SucherBild extends CustomPainter {
  _SucherBild(this.rahmen, this.guete, this.gold);
  final Rect rahmen;
  final int guete;
  final Color gold;

  @override
  void paint(Canvas c, Size size) {
    c.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRect(rahmen),
      Paint()..color = const Color(0x99060809),
    );
    final farbe = guete >= 2 ? gold : (guete == 1 ? Colors.white : const Color(0xB3FFFFFF));
    final p = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = guete == 3 ? 5 : 3;
    const e = 30.0;
    for (final (o, dx, dy) in [(rahmen.topLeft, 1.0, 1.0), (rahmen.topRight, -1.0, 1.0), (rahmen.bottomLeft, 1.0, -1.0), (rahmen.bottomRight, -1.0, -1.0)]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx + e * dx, o.dy)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx, o.dy + e * dy),
        p,
      );
    }
    final m = rahmen.center, q = Paint()
      ..color = farbe.withValues(alpha: 0.7)
      ..strokeWidth = 1.4;
    c.drawLine(m.translate(-9, 0), m.translate(9, 0), q);
    c.drawLine(m.translate(0, -9), m.translate(0, 9), q);
    // Drittellinien, ganz leise.
    final d = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..strokeWidth = 1;
    for (final k in const [1 / 3, 2 / 3]) {
      c.drawLine(Offset(rahmen.left + rahmen.width * k, rahmen.top), Offset(rahmen.left + rahmen.width * k, rahmen.bottom), d);
      c.drawLine(Offset(rahmen.left, rahmen.top + rahmen.height * k), Offset(rahmen.right, rahmen.top + rahmen.height * k), d);
    }
  }

  @override
  bool shouldRepaint(_SucherBild alt) => alt.rahmen != rahmen || alt.guete != guete || alt.gold != gold;
}

/// Ein Papierabzug mit weißem Rand.
class Abzug extends StatelessWidget {
  const Abzug(this.aufnahme, {super.key, this.breite = 200, this.unten, this.gewaehlt = false});
  final Aufnahme aufnahme;
  final double breite;
  final String? unten;
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return Semantics(
      image: true,
      label: l.beschattung_bild_von(aufnahme.nr, aufnahme.ort),
      child: Container(
        width: breite,
        padding: EdgeInsets.fromLTRB(breite * 0.045, breite * 0.045, breite * 0.045, unten == null ? breite * 0.12 : breite * 0.04),
        decoration: BoxDecoration(
          color: const Color(0xFFF4EFE4),
          border: Border.all(color: gewaehlt ? f.akzent : const Color(0x00000000), width: 3),
          boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 12, offset: Offset(0, 5))],
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: aufnahme.bild == null ? const ColoredBox(color: Color(0xFF22262A)) : RawImage(image: aufnahme.bild, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
              ),
              if (unten case final u?)
                Padding(
                  padding: EdgeInsets.only(top: breite * 0.03),
                  child: Text(u, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).text.copyWith(color: const Color(0xFF2A2420), fontSize: (breite * 0.075).clamp(12.0, 17.0), height: 1.2)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wie die Person gestimmt ist, ob man sie noch sieht, und ob man getarnt ist.
class _Lage extends StatelessWidget {
  const _Lage(this.karte);
  final StrassenKarte karte;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: karte.gang,
    builder: (context, _) {
      final l = L.of(context), f = MFarben.von(context), g = karte.gang;
      const rot = Color(0xFFFF6A55);
      final (text, icon, farbe) = g.art == AbschnittArt.entdecken
          ? (l.beschattung_lage_belegt(StrassenKarte.belegeNoetig, karte.belegt.length), Icons.photo_library_rounded, f.akzentHell)
          : g.art == AbschnittArt.fuehren && g.ziel.folgt
          ? (g.schautHin
                ? (l.beschattung_lage_umgedreht, Icons.visibility_rounded, rot)
                : g.kalt > 0.12
                ? (l.beschattung_lage_verliert, Icons.ac_unit_rounded, const Color(0xFF9FD4F2))
                : (l.beschattung_lage_vorn, Icons.directions_walk_rounded, f.papierLeise))
          : !g.ziel.da
          ? (l.beschattung_lage_warten, Icons.hourglass_empty_rounded, f.papierLeise)
          : g.hinweis == SchleichHinweis.gesehen
          ? (l.beschattung_lage_gesehen, Icons.visibility_rounded, rot)
          : g.kalt > 0.12
          ? (l.beschattung_lage_kalt, Icons.ac_unit_rounded, const Color(0xFF9FD4F2))
          : g.tarnung != null
          ? (l.beschattung_lage_getarnt, Icons.newspaper_rounded, f.papier)
          : g.ziel.unruhe > 0
          ? (l.beschattung_lage_dreht, Icons.priority_high_rounded, f.akzentHell)
          : (l.beschattung_lage_gut, Icons.directions_walk_rounded, f.papierLeise);
      final kalt = g.kalt > 0.12 && g.hinweis != SchleichHinweis.gesehen;
      final breit = MediaQuery.sizeOf(context).width > 620;
      return Semantics(
        liveRegion: true,
        label: text,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s4),
          decoration: BoxDecoration(
            color: f.flaeche.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(MMass.r10),
            border: Border.all(color: farbe == rot || kalt ? farbe : f.linieStark, width: farbe == rot || kalt ? 2 : 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(value: kalt ? g.kalt : g.argwohn, strokeWidth: 3, color: kalt ? farbe : Color.lerp(f.akzentHell, rot, g.argwohn), backgroundColor: f.linie),
                    Icon(icon, size: 18, color: farbe),
                  ],
                ),
              ),
              if (breit) ...[
                const SizedBox(width: MMass.s8),
                Text(text, style: MSchrift.von(context).text.copyWith(fontSize: 15, height: 1.2)),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// Ein Satz oben im Bild.
class Zettel extends StatelessWidget {
  const Zettel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), t = MSchrift.von(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520, minHeight: MMass.tippflaeche),
        padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s8),
        decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(MMass.r10), border: Border.all(color: f.linieStark)),
        child: Text(text, style: t.text.copyWith(fontSize: 16, height: 1.3)),
      ),
    );
  }
}
