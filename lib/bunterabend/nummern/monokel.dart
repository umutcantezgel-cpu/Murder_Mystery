import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../../ui/widgets/portrait.dart';
import '../monokel.dart';
import '../torte.dart' show Punkt;
import '../vorrat.dart' show philomena;
import 'teilen.dart' show prozent;

/// „93,4 % rund“
String rundwort(L l, int antwort) => l.bunt_monokel_wert(prozent(l, 1000 - Monokel.daneben(antwort)));

/// Der Schminkspiegel: Ein Kreis in einem Zug wird zu Philomenas Monokel.
class Monokelspiel extends StatefulWidget {
  const Monokelspiel({super.key, required this.saat, required this.onAntwort, required this.fertig});

  /// Davon hängt ab, wie der Zirkel wackelt, wenn jemand mit den Tasten malt.
  final int saat;
  final ValueChanged<int> onAntwort;
  final bool fertig;

  @override
  State<Monokelspiel> createState() => MonokelspielState();
}

class MonokelspielState extends State<Monokelspiel> with TickerProviderStateMixin {
  late final _gold = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final Ticker _zirkel = createTicker(_dreh);
  final _fokus = FocusNode(debugLabel: 'Monokel');

  /// Der Strich, der gerade entsteht. Das Bild reicht von minus eins bis eins.
  final _strich = ValueNotifier<List<Punkt>>(const []);
  Rundung? _rund;
  int? _antwort;
  Strichfehler? _fehler;

  /// Der Zirkel für die Tasten: wie weit er herum ist, wie weit er offen steht, und wohin gedrückt wird.
  double _winkel = 0, _offen = 0.5;
  Duration _seit = Duration.zero;
  final _druck = <LogicalKeyboardKey, double>{};
  late final double _a = widget.saat % 628 / 100, _b = widget.saat ~/ 7 % 628 / 100;

  @override
  void dispose() {
    _gold.dispose();
    _zirkel.dispose();
    _fokus.dispose();
    _strich.dispose();
    super.dispose();
  }

  bool get _frei => _antwort == null && !widget.fertig;

  void _setz(Punkt p) {
    if (!_frei || _zirkel.isActive) return;
    Klang.instanz.spiele('hand_kratzen', laut: 0.35);
    _strich.value = [p];
    if (_fehler != null) setState(() => _fehler = null);
  }

  void _zieh(Punkt p) {
    if (!_frei || _zirkel.isActive || _strich.value.isEmpty) return;
    final s = _strich.value = [..._strich.value, p];
    // Wer wieder am Anfang ankommt, ist fertig.
    if (s.length > 24 && math.sqrt(math.pow(p.x - s.first.x, 2) + math.pow(p.y - s.first.y, 2)) < 0.07) {
      final (:rund, fehler: _) = Monokel.miss(s);
      if (rund != null) _fertig(rund);
    }
  }

  void _setzAb() {
    if (!_frei || _zirkel.isActive || _strich.value.isEmpty) return;
    final (:rund, :fehler) = Monokel.miss(_strich.value);
    if (rund != null) return _fertig(rund);
    setState(() => _fehler = fehler);
    _strich.value = const [];
  }

  void _fertig(Rundung r) {
    setState(() {
      _rund = r;
      _antwort = r.antwort;
      _fehler = null;
    });
    Klang.instanz
      ..spiele('butler_kette', nach: const Duration(milliseconds: 180))
      ..spiele(r.daneben <= 80 ? 'erfolg' : 'butler_loeffel', laut: 0.6, nach: const Duration(milliseconds: 520));
    Haptics.medium();
    if (MediaQuery.disableAnimationsOf(context)) {
      _gold.value = 1;
      widget.onAntwort(_antwort!);
    } else {
      unawaited(_gold.forward().whenComplete(() {
        if (mounted) widget.onAntwort(_antwort!);
      }));
    }
  }

  /// Der Zirkel läuft von selbst herum und will immer woandershin. Mit den Tasten hält man dagegen.
  void _dreh(Duration jetzt) {
    final dt = math.min(0.05, (jetzt - _seit).inMicroseconds / 1e6), t = jetzt.inMicroseconds / 1e6;
    _seit = jetzt;
    _winkel += dt / _umlauf * 2 * math.pi;
    final zug = 0.13 * math.sin(1.7 * t + _a) + 0.1 * math.sin(2.9 * t + _b), hand = _druck.values.fold(0.0, (s, d) => s + d).clamp(-1.0, 1.0) * 0.26;
    _offen = (_offen + (zug + hand) * dt).clamp(0.25, 0.86);
    _strich.value = [..._strich.value, (x: _offen * math.sin(_winkel), y: -_offen * math.cos(_winkel))];
    if (_winkel < 2 * math.pi) return;
    _zirkel.stop();
    _druck.clear();
    if (Monokel.miss(_strich.value).rund case final r?) _fertig(r);
  }

  /// Wie weit der Zirkel offen steht. In der Mitte fängt er an.
  double get offen => _offen;

  static const _umlauf = 6.0;

  KeyEventResult _taste(FocusNode node, KeyEvent e) {
    if (!_frei || !node.hasPrimaryFocus) return KeyEventResult.ignored;
    final wohin = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowRight => 1.0,
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowLeft => -1.0,
      _ => null,
    };
    if (_zirkel.isActive) {
      if (wohin == null) return KeyEventResult.ignored;
      e is KeyUpEvent ? _druck.remove(e.logicalKey) : _druck[e.logicalKey] = wohin;
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent || !const [LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.space].contains(e.logicalKey)) return KeyEventResult.ignored;
    _winkel = 0;
    _offen = 0.5;
    _seit = Duration.zero;
    _strich.value = const [(x: 0, y: -0.5)];
    unawaited(_zirkel.start());
    Klang.instanz.spiele('hand_kratzen', laut: 0.35);
    setState(() => _fehler = null);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return LayoutBuilder(
      builder: (context, box) {
        const unten = 58.0;
        final d = math.max(170.0, math.min(math.min(box.maxWidth, 540.0), box.maxHeight - unten));
        Punkt punkt(Offset o) => (x: (o.dx / d * 2 - 1) / _innen, y: (o.dy / d * 2 - 1) / _innen);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(
                focusNode: _fokus,
                autofocus: true,
                canRequestFocus: _frei,
                onKeyEvent: _taste,
                child: Semantics(
                  key: const ValueKey('monokel-spiegel'),
                  label: l.bunt_monokel_spiegel,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    dragStartBehavior: DragStartBehavior.down,
                    onPanDown: _frei ? (e) => _setz(punkt(e.localPosition)) : null,
                    onPanUpdate: _frei ? (e) => _zieh(punkt(e.localPosition)) : null,
                    onPanEnd: _frei ? (_) => _setzAb() : null,
                    onPanCancel: _frei ? _setzAb : null,
                    child: SizedBox.square(
                      dimension: d,
                      child: Spiegel(
                        breite: d,
                        look: philomena,
                        glas: _rund == null ? null : (mitte: _rund!.mitte, radius: _rund!.radius, form: _strich.value),
                        strich: _strich,
                        gold: _gold,
                        leuchtet: _fokus,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: unten,
                child: Center(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_gold, _fokus]),
                    builder: (context, _) => Text(
                      _antwort != null
                          ? _gold.value < 0.6 ? '' : '${rundwort(l, _antwort!)}. ${switch (Monokel.daneben(_antwort!)) { <= 30 => l.bunt_monokel_genau, <= 80 => l.bunt_monokel_gut, <= 200 => l.bunt_monokel_geht, _ => l.bunt_monokel_ei }}'
                          : switch (_fehler) {
                              Strichfehler.offen => l.bunt_monokel_offen,
                              Strichfehler.klein => l.bunt_monokel_klein,
                              null when widget.fertig => '',
                              null when _zirkel.isActive => l.bunt_monokel_halte,
                              null when _fokus.hasPrimaryFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional => Eingabe.pad.value ? l.bunt_monokel_pad : l.bunt_monokel_tasten,
                              null => l.bunt_monokel_mal,
                            },
                      key: const ValueKey('monokel-wort'),
                      textAlign: TextAlign.center,
                      style: s.ueberschrift.copyWith(fontSize: breit ? 27 : 21, height: 1.1, color: MFarben.von(context).akzentHell),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// So weit reicht das Spiegelglas, der Rest ist Rahmen mit Birnen.
const _innen = 0.87;

/// Ein Glas auf dem Spiegel: wo, wie groß und welche Form.
typedef Glasform = ({Punkt mitte, double radius, List<Punkt> form});

class Spiegel extends StatelessWidget {
  const Spiegel({super.key, required this.breite, required this.look, required this.glas, required this.strich, required this.gold, this.leuchtet});
  final double breite;
  final LookDef look;
  final Glasform? glas;
  final ValueNotifier<List<Punkt>> strich;
  final Animation<double> gold;
  final FocusNode? leuchtet;

  @override
  Widget build(BuildContext context) {
    final innen = breite * _innen;
    Widget bild() => Portrait(look: look, size: innen, accent: const Color(0xFF7A2859), stimmung: PortraitStimmung.freundlich);
    Offset px(Punkt p) => Offset((p.x + 1) / 2 * innen, (p.y + 1) / 2 * innen);
    return Stack(
      children: [
        Positioned.fill(child: AlsBild(child: CustomPaint(painter: const _Rahmenmaler()))),
        Positioned(
          left: (breite - innen) / 2,
          top: (breite - innen) / 2,
          width: innen,
          height: innen,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(innen * 0.04),
            child: Stack(
              children: [
                AlsBild(child: bild()),
                if (glas case final g?)
                  FadeTransition(
                    opacity: CurvedAnimation(parent: gold, curve: const Interval(0.3, 0.7)),
                    child: ClipPath(
                      clipper: _Glasschnitt(glaspfad([for (final p in g.form) px(p)])),
                      child: Transform.scale(scale: 1.35, origin: px(g.mitte) - Offset(innen / 2, innen / 2), child: AlsBild(child: bild())),
                    ),
                  ),
                Positioned.fill(child: CustomPaint(painter: _Strichmaler(strich, gold, fertig: glas != null, radius: (glas?.radius ?? 0) * innen / 2, mitte: glas == null ? Offset.zero : px(glas!.mitte)))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Ein fertiges Monokel auf dem Gesicht, das es gemalt hat. Von der Form sind nur die acht Abstände bekannt.
class Monokelkopf extends StatelessWidget {
  const Monokelkopf({super.key, required this.look, required this.antwort, required this.groesse, required this.farbe});
  final LookDef look;
  final int antwort;
  final double groesse;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    final g = groesse, k = g * 1.5, wo = PortraitPainter.augeVon(look), form = Monokel.form(antwort), auge = Offset(wo.dx / 100 * k, wo.dy / 100 * k);
    // Das Gesicht füllt das Bild, das Auge sitzt ein wenig über der Mitte.
    final weg = Offset((g - k) / 2, g * 0.46 - auge.dy), m = auge + weg, r = g * 0.2;
    final pfad = glaspfad([
      for (var i = 0; i < 48; i++)
        if (i * 2 * math.pi / 48 case final w) m + Offset(math.cos(w), math.sin(w)) * r * Monokel.abstand(form, w),
    ]);
    Widget bild() => OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: k,
      maxWidth: k,
      minHeight: k,
      maxHeight: k,
      child: Transform.translate(offset: weg, child: Portrait(look: look, size: k, accent: farbe, stimmung: PortraitStimmung.freundlich)),
    );
    return AlsBild(
      child: Container(
        width: g,
        height: g,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(shape: BoxShape.circle, color: MFarben.von(context).flaeche),
        foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: farbe, width: math.max(2.5, g * 0.03))),
        child: Stack(
          children: [
            Positioned.fill(child: bild()),
            Positioned.fill(child: ClipPath(clipper: _Glasschnitt(pfad), child: Transform.scale(scale: 1.55, origin: m - Offset(g / 2, g / 2), child: bild()))),
            Positioned.fill(child: CustomPaint(painter: _Fertigmaler(pfad, m, r))),
          ],
        ),
      ),
    );
  }
}

Path glaspfad(List<Offset> p) => Path()..addPolygon(p, true);

class _Glasschnitt extends CustomClipper<Path> {
  const _Glasschnitt(this.pfad);
  final Path pfad;
  @override
  Path getClip(Size size) => pfad;
  @override
  bool shouldReclip(_Glasschnitt alt) => alt.pfad != pfad;
}

/// Goldrand, Glanz und Kette.
void _fasse(Canvas c, Path form, Offset m, double r, double t) {
  if (t <= 0) return;
  final dick = math.max(2.0, r * 0.11) * t;
  c
    ..save()
    ..clipPath(form)
    ..drawPath(form, Paint()..color = const Color(0xFFBFE6F2).withValues(alpha: 0.16 * t))
    ..drawPath(
      Path()..addPolygon([m + Offset(-r * 1.4, -r * 0.1), m + Offset(-r * 0.1, -r * 1.4), m + Offset(r * 0.25, -r * 1.4), m + Offset(-r * 1.4, r * 0.25)], true),
      Paint()..color = Colors.white.withValues(alpha: 0.26 * t),
    )
    ..drawPath(
      Path()..addPolygon([m + Offset(-r * 1.4, r * 0.45), m + Offset(r * 0.45, -r * 1.4), m + Offset(r * 0.56, -r * 1.4), m + Offset(-r * 1.4, r * 0.56)], true),
      Paint()..color = Colors.white.withValues(alpha: 0.2 * t),
    )
    ..restore();
  // Die Kette hängt am rechten Rand und schwingt nach unten weg.
  final ab = form.getBounds(), oben = Offset(ab.right - dick * 0.2, m.dy + r * 0.3), kette = Path()
    ..moveTo(oben.dx, oben.dy)
    ..cubicTo(oben.dx + r * 0.5, oben.dy + r * 0.9, oben.dx - r * 0.3, oben.dy + r * 2, oben.dx + r * 0.25, oben.dy + r * 3.4);
  for (final teil in kette.computeMetrics()) {
    final glied = math.max(2.6, r * 0.09);
    for (var x = 0.0; x < teil.length * t; x += glied * 1.35) {
      final p = teil.getTangentForOffset(x)!.position;
      c
        ..drawCircle(p + Offset(glied * 0.15, glied * 0.3), glied * 0.5, Paint()..color = const Color(0x66000000))
        ..drawCircle(p, glied * 0.5, Paint()..color = const Color(0xFFE3B346))
        ..drawCircle(p, glied * 0.2, Paint()..color = const Color(0xFF7A5414));
    }
  }
  Paint rand(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;
  c
    ..drawPath(form.shift(Offset(dick * 0.25, dick * 0.4)), rand(const Color(0x77000000), dick * 1.1))
    ..drawPath(form, rand(const Color(0xFF7A5414), dick * 1.15))
    ..drawPath(form, rand(const Color(0xFFE3B346), dick * 0.8))
    ..drawPath(form.shift(Offset(-dick * 0.12, -dick * 0.16)), rand(const Color(0xFFFFEBB0), dick * 0.24));
}

class _Fertigmaler extends CustomPainter {
  const _Fertigmaler(this.form, this.m, this.r);
  final Path form;
  final Offset m;
  final double r;
  @override
  void paint(Canvas c, Size s) => _fasse(c, form, m, r, 1);
  @override
  bool shouldRepaint(_Fertigmaler alt) => alt.form != form;
}

/// Erst Lippenstift auf dem Spiegel, danach ein Rand aus Gold.
class _Strichmaler extends CustomPainter {
  _Strichmaler(this.strich, this.gold, {required this.fertig, required this.radius, required this.mitte}) : super(repaint: Listenable.merge([strich, gold]));
  final ValueNotifier<List<Punkt>> strich;
  final Animation<double> gold;
  final bool fertig;
  final double radius;
  final Offset mitte;

  @override
  void paint(Canvas c, Size s) {
    final p = [for (final e in strich.value) Offset((e.x + 1) / 2 * s.width, (e.y + 1) / 2 * s.height)];
    if (p.isEmpty) return;
    final t = fertig ? gold.value : 0.0, dick = s.width * 0.022;
    if (t < 0.5) {
      final f = 1 - t * 2;
      final weg = Path()..moveTo(p.first.dx, p.first.dy);
      for (final e in p.skip(1)) {
        weg.lineTo(e.dx, e.dy);
      }
      Paint stift(Color farbe, double b) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = b
        ..color = farbe.withValues(alpha: farbe.a * f);
      c
        ..drawPath(weg.shift(Offset(dick * 0.2, dick * 0.3)), stift(const Color(0x55000000), dick))
        ..drawPath(weg, stift(const Color(0xFFD02C44), dick))
        ..drawPath(weg.shift(Offset(-dick * 0.14, -dick * 0.16)), stift(const Color(0xFFFF8E98), dick * 0.26));
      // Hier hat es angefangen: Da muss man wieder hin.
      if (!fertig) c.drawCircle(p.first, dick * 0.95, Paint()..color = const Color(0xFFD02C44));
    }
    if (fertig) _fasse(c, glaspfad(p), mitte, radius, Curves.easeOut.transform(((t - 0.2) / 0.8).clamp(0, 1)));
  }

  @override
  bool shouldRepaint(_Strichmaler alt) => alt.strich != strich || alt.fertig != fertig;
}

/// Ein Schminkspiegel, ringsum Glühbirnen.
class _Rahmenmaler extends CustomPainter {
  const _Rahmenmaler();

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, ganz = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(b * 0.06)), dick = b * (1 - _innen) / 2;
    c
      ..drawRRect(ganz, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(b, b), const [Color(0xFF8C5A33), Color(0xFF5B3520), Color(0xFF3A2015)], const [0, 0.5, 1]))
      ..drawRRect(ganz.deflate(b * 0.006), Paint()..style = PaintingStyle.stroke..strokeWidth = b * 0.006..color = const Color(0xFFE3B346))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(dick, dick, b - 2 * dick, b - 2 * dick).inflate(b * 0.008), Radius.circular(b * 0.045)), Paint()..color = const Color(0xFF20120C));
    const n = 7;
    for (var i = 0; i < n; i++) {
      final a = dick + (b - 2 * dick) * (i + 0.5) / n;
      for (final p in [Offset(a, dick / 2), Offset(a, b - dick / 2), Offset(dick / 2, a), Offset(b - dick / 2, a)]) {
        final r = dick * 0.3;
        c
          ..drawCircle(p, r * 2.1, Paint()..shader = ui.Gradient.radial(p, r * 2.1, const [Color(0x88FFE3A0), Color(0x00FFE3A0)]))
          ..drawCircle(p, r * 1.12, Paint()..color = const Color(0xFFB98427))
          ..drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p - Offset(r * 0.25, r * 0.3), r * 1.2, const [Color(0xFFFFFFFF), Color(0xFFFFF0C2), Color(0xFFF3C767)], const [0, 0.5, 1]));
      }
    }
  }

  @override
  bool shouldRepaint(_Rahmenmaler alt) => false;
}
