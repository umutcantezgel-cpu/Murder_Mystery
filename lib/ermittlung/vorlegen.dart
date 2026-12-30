import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'bausteine.dart';
import 'beweiskarte.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'wand.dart' show Herkunft, herkunftVon;

/// Etwas vorlegen: Die Person steht groß im Bild, was man weiß, liegt wie ein Blatt Karten in der
/// Hand. Zur Seite blättern, nach oben ziehen und loslassen. Wer nicht zieht, nimmt den Knopf.
class VorlegenFenster extends StatefulWidget {
  const VorlegenFenster({
    super.key,
    required this.stand,
    required this.fakten,
    required this.frage,
    required this.look,
    required this.sprecher,
    required this.onWahl,
    required this.onZu,
    this.stimmung = PortraitStimmung.ruhig,
    this.gezeigt,
    this.zuerst,
    this.filter,
    this.wechsel,
  });

  final ErmittlungsStand stand;

  /// Was in der Hand liegt, das Neueste zuerst.
  final List<Fakt> fakten;
  final String frage;
  final LookDef look;
  final PortraitStimmung stimmung;
  final Sprecher? Function(String wer) sprecher;

  /// Kennt die Person das schon?
  final bool Function(String fakt)? gezeigt;

  /// Die Karte, von der das Ziel spricht. Sie liegt vorn.
  final String? zuerst;

  /// Unter der Frage: was in der Hand liegt. Neben dem Knopf: der Weg zur Liste.
  final Widget? filter;
  final Widget? wechsel;
  final void Function(String fakt) onWahl;
  final VoidCallback onZu;

  @override
  State<VorlegenFenster> createState() => _VorlegenFensterState();
}

class _VorlegenFensterState extends State<VorlegenFenster> with TickerProviderStateMixin {
  /// Welche Karte vorn liegt; dazwischen wandert der Fächer.
  late final _vorn = AnimationController.unbounded(vsync: this)..addListener(_blaettere);
  late final _flug = AnimationController(vsync: this)..addListener(_fliege);
  final _blick = ValueNotifier<Offset?>(null);
  late final Map<String, Herkunft> _herkunft = herkunftVon(widget.stand.kapitel);

  int _nummer = 0;
  double _rad = 0;
  bool _da = false;

  /// Die Karte, die gerade nicht im Fächer liegt, und wo ihre Mitte ist. Sie bleibt in der Luft, auch wenn der
  /// Fächer darunter inzwischen andere Karten zeigt.
  Fakt? _gezogen;
  final _ort = ValueNotifier<({Offset mitte, double neigung, double groesse, double deckung})>((mitte: Offset.zero, neigung: 0, groesse: 1, deckung: 1));
  Offset _griff = Offset.zero, _von = Offset.zero, _nach = Offset.zero;
  bool _drueben = false, _gibt = false;

  // Vom Aufbau, für die Finger.
  Size _feld = Size.zero;
  double _handOben = 0, _schritt = 100, _mass = 1;
  Offset _gesicht = Offset.zero;

  List<Fakt> get _karten => widget.fakten;
  Fakt? get _vorderste => _karten.isEmpty ? null : _karten[_nummer.clamp(0, _karten.length - 1)];

  /// Der Fächer liegt so da, dass er die Mitte füllt; das Neueste ist links. Vorn liegt eine Karte, die die Person noch
  /// nicht kennt, solange es eine gibt: So zeigt derselbe Knopf nicht immer wieder dieselbe.
  void _faechere() {
    final mitte = math.min(_karten.length ~/ 2, MRahmen.doppelseite(context) ? 4 : 1);
    int weg(int i) => (i - mitte).abs();
    final neu = [for (final (i, f) in _karten.indexed) if (!(widget.gezeigt?.call(f.id) ?? false)) i];
    final gemeint = _karten.indexWhere((f) => f.id == widget.zuerst);
    _nummer = gemeint >= 0 ? gemeint : (neu.isEmpty ? mitte : neu.reduce((a, b) => weg(b) < weg(a) ? b : a));
    _vorn.value = _nummer.toDouble();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_da) _faechere();
    _da = true;
  }

  @override
  void didUpdateWidget(VorlegenFenster alt) {
    super.didUpdateWidget(alt);
    if (!listEquals([for (final f in alt.fakten) f.id], [for (final f in _karten) f.id])) _faechere();
  }

  @override
  void dispose() {
    _vorn.dispose();
    _flug.dispose();
    _blick.dispose();
    _ort.dispose();
    super.dispose();
  }

  // --- Blättern --------------------------------------------------------------------

  /// Wohin Tasten oder Mausrad gerade blättern. Die Karte gilt sofort als die vorderste, der Fächer gleitet nach: So zählt
  /// jeder Druck, auch schnell hintereinander, und E legt die Karte vor, die man gerade gewählt hat.
  int? _ziel;

  void _schritte(int d) {
    if (_karten.isEmpty) return;
    final n = (_nummer + d).clamp(0, _karten.length - 1);
    if (n != _nummer) Haptics.selection();
    setState(() => _nummer = _ziel = n);
    _nachVorn(n);
  }

  void _blaettere() {
    if (_ziel case final z?) {
      if ((_vorn.value - z).abs() > 0.02) return;
      _ziel = null;
    }
    final n = math.max(0, math.min(_vorn.value.round(), _karten.length - 1));
    if (n != _nummer) {
      Haptics.selection();
      setState(() => _nummer = n);
    }
  }

  void _nachVorn(int i, {double schwung = 0}) {
    final double ziel = i.clamp(0, math.max(0, _karten.length - 1)).toDouble();
    if (MBewegung.ruhig(context)) {
      _vorn.value = ziel;
      return;
    }
    _vorn.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 210, damping: 26), _vorn.value, ziel, schwung));
  }

  void _schiebe(DragUpdateDetails d) {
    _blick.value = const Offset(0, 0.95);
    _ziel = null;
    _vorn.value = (_vorn.value - d.delta.dx / _schritt).clamp(-0.35, _karten.length - 0.65);
  }

  void _lasse(DragEndDetails d) {
    _blick.value = null;
    final v = -d.velocity.pixelsPerSecond.dx / _schritt;
    _nachVorn((_vorn.value + v * 0.16).round(), schwung: v);
  }

  void _drehe(PointerScrollEvent e) {
    _rad += e.scrollDelta.dx.abs() > e.scrollDelta.dy.abs() ? e.scrollDelta.dx : e.scrollDelta.dy;
    if (_rad.abs() < 40) return;
    _schritte(_rad > 0 ? 1 : -1);
    _rad = 0;
  }

  // --- Hochziehen ------------------------------------------------------------------

  void _hebe(Fakt f, Offset finger, Offset mitte) {
    if (_gibt) return;
    _flug.stop();
    _griff = mitte - finger;
    _von = mitte;
    _ort.value = (mitte: mitte, neigung: 0, groesse: 1.04, deckung: 1);
    Haptics.light();
    setState(() {
      _gezogen = f;
      _drueben = false;
    });
  }

  void _ziehe(DragUpdateDetails d, Offset finger) {
    if (_gezogen == null || _gibt) return;
    final o = _ort.value;
    _ort.value = (mitte: finger + _griff, neigung: (o.neigung * 0.8 + d.delta.dx * 0.012).clamp(-0.28, 0.28), groesse: 1.04, deckung: 1);
    _schau(o.mitte);
    final drueben = finger.dy < _handOben - 28;
    if (drueben != _drueben) {
      Haptics.selection();
      setState(() => _drueben = drueben);
    }
  }

  /// Die Augen folgen der Karte.
  void _schau(Offset wohin) {
    final d = wohin - _gesicht;
    _blick.value = Offset((d.dx / (_feld.width * 0.32)).clamp(-1.1, 1.1), (d.dy / (_feld.height * 0.42)).clamp(-0.5, 1.0));
  }

  void _lassLos(Velocity v) {
    if (_gezogen == null || _gibt) return;
    final wurf = v.pixelsPerSecond.dy < -650 && _ort.value.mitte.dy < _von.dy - 24;
    if (_drueben || wurf) return _gib(_gezogen!);
    _blick.value = null;
    _starte(_von, const Duration(milliseconds: 260));
  }

  void _starte(Offset nach, Duration dauer) {
    _nach = nach;
    _start = _ort.value;
    _flug
      ..duration = MBewegung.ruhig(context) ? Duration.zero : dauer
      ..forward(from: 0).whenComplete(_gelandet);
  }

  late var _start = _ort.value;

  void _fliege() {
    final t = Curves.easeOutCubic.transform(_flug.value);
    _ort.value = (
      mitte: Offset.lerp(_start.mitte, _nach, t)!,
      neigung: _start.neigung * (1 - t),
      groesse: _gibt ? _start.groesse - 0.42 * t : _start.groesse + (1 - _start.groesse) * t,
      deckung: _gibt ? 1 - ((_flug.value - 0.62) / 0.38).clamp(0.0, 1.0) : 1,
    );
    if (_gibt) _schau(_ort.value.mitte);
  }

  void _gelandet() {
    if (!mounted) return;
    final f = _gezogen;
    if (_gibt && f != null) return widget.onWahl(f.id);
    setState(() {
      _gezogen = null;
      _drueben = false;
    });
  }

  /// Die Karte geht über den Tisch.
  void _gib(Fakt f) {
    if (_gibt) return;
    Klang.instanz.spiele('karte');
    if (_gezogen == null) {
      final h = _hoehe(f);
      _ort.value = (mitte: Offset(_feld.width / 2, _obenVon(0, h) + h / 2), neigung: 0, groesse: 1, deckung: 1);
    }
    setState(() {
      _gezogen = f;
      _gibt = true;
    });
    _starte(_gesicht + Offset(0, _feld.height * 0.13), const Duration(milliseconds: 420));
  }

  // --- Der Fächer ------------------------------------------------------------------

  TextScaler get _skala => MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
  double _hoehe(Fakt f) => _mass * Beweiskarte.hoehe(f, _herkunft[f.id]?.stelle, _skala);
  double get _breite => _mass * Beweiskarte.breite;

  /// Oberkante einer Karte, [d] Plätze neben der Mitte. Die vorderste steht so hoch, dass man sie ganz sieht.
  double _obenVon(double d, double hoehe) {
    final a = d.abs(), t = Curves.easeOut.transform((1 - a).clamp(0.0, 1.0));
    // Kleine Zettel liegen etwas tiefer, sonst hinge unter ihnen ein Loch.
    final ruhe = _handOben + 36 + math.min(3.4 * a * a, 70) + math.max(0, 150 - hoehe) * 0.4;
    final frei = _feld.height - MediaQuery.paddingOf(context).bottom - MMass.s12 - math.max(hoehe, 180 * _mass);
    return ruhe + (frei - ruhe) * t;
  }

  Widget _karte(Fakt f, {bool hell = false}) {
    final h = _herkunft[f.id];
    final alt = widget.gezeigt?.call(f.id) ?? false;
    final karte = Beweispapier(
      art: f.art,
      hell: hell,
      child: RepaintBoundary(child: Beweiskarte(f, unter: h?.stelle, wer: h?.person == null ? null : widget.sprecher(h!.person!), nummer: widget.stand.notizbuch.indexOf(f) + 1)),
    );
    return SizedBox(
      width: _breite,
      height: _hoehe(f),
      child: FittedBox(
        child: SizedBox(
          width: Beweiskarte.breite,
          height: _hoehe(f) / _mass,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: alt ? ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xFFB9AFA3), BlendMode.modulate), child: karte) : karte,
          ),
        ),
      ),
    );
  }

  Widget _imFaecher(int i) {
    final f = _karten[i], h = _hoehe(f);
    final d = i - _vorn.value;
    final oben = _obenVon(d, h);
    final mitte = Offset(_feld.width / 2 + d * _schritt * (1 - 0.012 * d.abs().clamp(0, 8)), oben + h / 2);
    Offset lokal(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);
    void hebe(DragStartDetails e) => _hebe(f, lokal(e.globalPosition), mitte);
    void ziehe(DragUpdateDetails e) => _ziehe(e, lokal(e.globalPosition));
    void lasse(DragEndDetails e) => _lassLos(e.velocity);
    void ab() => _lassLos(Velocity.zero);
    return Positioned(
      key: ValueKey('hand-${f.id}'),
      left: mitte.dx - _breite / 2,
      top: oben,
      child: Visibility.maintain(
        visible: _gezogen?.id != f.id,
        child: Transform.rotate(
          angle: (d * 0.052).clamp(-0.27, 0.27),
          alignment: const Alignment(0, 2.2),
          child: Semantics(
            button: true,
            selected: i == _nummer,
            label: f.titel,
            excludeSemantics: true,
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: RawGestureDetector(
                key: ValueKey('fakt-${f.id}'),
                behavior: HitTestBehavior.opaque,
                gestures: {
                  // Der Finger blättert zur Seite und zieht nach oben; die Maus greift die Karte in jede Richtung.
                  VerticalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
                    () => VerticalDragGestureRecognizer(supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus}),
                    (r) => r
                      ..onStart = hebe
                      ..onUpdate = ziehe
                      ..onEnd = lasse
                      ..onCancel = ab,
                  ),
                  PanGestureRecognizer: GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                    () => PanGestureRecognizer(supportedDevices: const {PointerDeviceKind.mouse}),
                    (r) => r
                      ..onStart = hebe
                      ..onUpdate = ziehe
                      ..onEnd = lasse
                      ..onCancel = ab,
                  ),
                  TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(TapGestureRecognizer.new, (r) => r.onTap = () => _nachVorn(i)),
                },
                child: _karte(f, hell: i == _nummer),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Aufbau ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final farbe = sprecherFarbe(widget.look);
    final vorn = _vorderste;
    final lang = widget.frage.length > 44;
    // Außen um den Fokusfang: Solange noch kein Knopf gewählt ist, liegt der Fokus auf dem Fang selbst.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _schritte(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _schritte(1),
      },
      child: MFokusFang(
        onZurueck: widget.onZu,
        child: LayoutBuilder(
          builder: (context, box) {
            _feld = box.biggest;
            _handOben = _feld.height - rand.bottom - (breit ? 250 : math.min(218, _feld.height * 0.33));
            _mass = breit ? 1.2 : 1;
            _schritt = breit ? 152 : 98;
            final figur = math.min(_feld.width * (breit ? 0.6 : 1.06), _handOben + (breit ? 84 : 30) - rand.top - (breit ? 20 : 64));
            final figurOben = _handOben + (breit ? 84 : 30) - figur;
            _gesicht = Offset(_feld.width / 2, figurOben + figur * 0.4);
            final zettel = AnimatedOpacity(
              duration: MBewegung.schnell(context),
              opacity: _gezogen == null ? 1 : 0,
              child: IgnorePointer(ignoring: _gezogen != null, child: vorn == null ? null : _zettel(vorn, l, s, breit)),
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(center: Alignment(0, _gesicht.dy / _feld.height * 2 - 1), radius: 1.05, colors: [Color.lerp(f.grund, farbe, 0.34)!.withValues(alpha: 0.86), f.grund.withValues(alpha: 0.95)]),
                    ),
                  ),
                ),
                Positioned(
                  left: (_feld.width - figur) / 2,
                  top: figurOben,
                  child: ExcludeSemantics(
                    child: AnimatedScale(
                      scale: _drueben ? 1.035 : 1,
                      alignment: Alignment.bottomCenter,
                      duration: MBewegung.normal(context),
                      curve: Curves.easeOutCubic,
                      child: LebendesPortrait(look: widget.look, size: figur, stimmung: _drueben && widget.stimmung == PortraitStimmung.ruhig ? PortraitStimmung.misstrauisch : widget.stimmung, schaut: _blick, kante: farbe, accent: farbe),
                    ),
                  ),
                ),
                // Der Tisch: Hier liegt die Hand, und hier geht die Figur ins Dunkle über.
                Positioned(
                  left: 0,
                  right: 0,
                  top: _handOben - (breit ? 90 : 170),
                  bottom: 0,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: const Alignment(0, -0.1), colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.94)])),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: _handOben - 20,
                  bottom: 0,
                  child: Listener(
                    onPointerSignal: (e) => nimmRad(e, _drehe),
                    child: GestureDetector(
                      key: const ValueKey('hand'),
                      behavior: HitTestBehavior.opaque,
                      supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.trackpad},
                      onHorizontalDragUpdate: _schiebe,
                      onHorizontalDragEnd: _lasse,
                    ),
                  ),
                ),
                Positioned(
                  left: breit ? 56 : MMass.s20,
                  top: rand.top + (breit ? MMass.s32 : MMass.s16),
                  width: breit ? math.min(_feld.width * 0.3, 460) : _feld.width - 2 * MMass.s20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MSignalstrich(),
                      const SizedBox(height: 10),
                      Padding(
                        padding: EdgeInsets.only(right: breit ? 0 : 48),
                        child: Semantics(
                          header: true,
                          child: MGanzeWorte(widget.frage, minimum: 20, stil: s.titel.copyWith(fontSize: breit ? (lang ? 34 : 52) : (lang ? 25 : 34), height: 1.04, shadows: const [Shadow(color: Color(0xB3000000), blurRadius: 14)])),
                        ),
                      ),
                      if (widget.filter case final w?) breit ? w : SizedBox(height: 60, child: SingleChildScrollView(scrollDirection: Axis.horizontal, clipBehavior: Clip.none, child: w)),
                    ],
                  ),
                ),
                if (breit)
                  Positioned(right: 56, width: math.min(_feld.width * 0.27, 420), bottom: _feld.height - _handOben + 34, child: zettel)
                else
                  Positioned(left: MMass.s20, right: MMass.s20, bottom: _feld.height - _handOben + 22, child: zettel),
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.deferToChild,
                    onPointerSignal: (e) => nimmRad(e, _drehe),
                    child: AnimatedBuilder(
                      animation: _vorn,
                      builder: (context, _) {
                        final weit = _feld.width / 2 / _schritt + 1.4;
                        final da = [for (var i = 0; i < _karten.length; i++) if ((i - _vorn.value).abs() < weit) i]..sort((a, b) => (b - _vorn.value).abs().compareTo((a - _vorn.value).abs()));
                        return RawGestureDetector(
                          gestures: {
                            HorizontalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<HorizontalDragGestureRecognizer>(
                              () => HorizontalDragGestureRecognizer(supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus, PointerDeviceKind.trackpad}),
                              (r) => r
                                ..onUpdate = _schiebe
                                ..onEnd = _lasse,
                            ),
                          },
                          child: Stack(clipBehavior: Clip.none, children: [for (final i in da) _imFaecher(i)]),
                        );
                      },
                    ),
                  ),
                ),
                if (_gezogen case final x?) IgnorePointer(child: _inDerLuft(x, l, s, f)),
                Positioned(
                  top: rand.top + (breit ? MMass.s20 : MMass.s8),
                  right: breit ? MMass.s20 : MMass.s8,
                  child: ZuKnopf(onZu: widget.onZu),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _inDerLuft(Fakt x, L l, MSchrift s, MFarben f) => Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: _handOben - 46,
            child: AnimatedOpacity(
              duration: MBewegung.schnell(context),
              opacity: _drueben && !_gibt ? 1 : 0,
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 10, links: true)),
                  child: Padding(padding: const EdgeInsets.fromLTRB(26, 8, 26, 10), child: Text(l.ermittlung_hand_los, style: s.knopf.copyWith(color: f.signalAuf))),
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: _ort,
            child: _karte(x, hell: true),
            builder: (context, o, karte) => Positioned(
              left: o.mitte.dx - _breite / 2,
              top: o.mitte.dy - _hoehe(x) / 2,
              child: Opacity(opacity: o.deckung, child: Transform.rotate(angle: o.neigung, child: Transform.scale(scale: o.groesse, child: karte))),
            ),
          ),
        ],
      );

  /// Was auf der vordersten Karte steht, in ganzer Länge, und der Knopf dazu.
  Widget _zettel(Fakt x, L l, MSchrift s, bool breit) {
    final alt = widget.gezeigt?.call(x.id) ?? false;
    final text = x.text.isEmpty ? x.titel : x.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: MBewegung.schnell(context),
          layoutBuilder: mBlendstapel,
          child: Column(
            key: ValueKey(x.id),
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (alt) Text(l.ermittlung_hand_gezeigt, style: s.marke),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: breit ? 220 : 92),
                child: SingleChildScrollView(child: Text(text, style: s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3, shadows: const [Shadow(color: Color(0xE6000000), blurRadius: 10)]))),
              ),
            ],
          ),
        ),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: MMass.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MKnopf(key: const ValueKey('hand-vorlegen'), text: l.ermittlung_hand_zeigen, taste: 'E', icon: Icons.keyboard_double_arrow_up_rounded, onPressed: () => _gib(x)),
            ?widget.wechsel,
          ],
        ),
      ],
    );
  }
}
