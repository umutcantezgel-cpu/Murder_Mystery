import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Einrichtung, LookDef, Pt, Raum, RaumGraph, Tuer;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'beweiskarte.dart' show kartenPapier;

/// Ein Raum, in den man gehen kann: wer dort ist, was man dort gleich ansprechen oder öffnen kann
/// ([wege]) und ob es noch etwas gibt.
typedef OrtEintrag = ({String id, String name, bool hier, List<Sprecher> leute, List<({String name, VoidCallback los})> wege, bool offen});

/// Was der Grundriss über die Karte wissen muss. Alle Orte stehen in Kacheln.
typedef PlanDaten = ({
  RaumGraph graph,
  ({LookDef look, Offset ort}) ich,
  List<({Sprecher wer, Offset ort})> leute,

  /// Wer in der Runde gerade wo steht.
  List<({String name, LookDef look, Color farbe, Offset ort})> freunde,
});

/// So groß ist eine Kachel auf dem Papier.
const _k = 40.0;
const _tinte = Color(0xFF2B241F);

/// Der Grundriss liegt als Zeichnung auf dem Tisch: Räume antippen, sehen, wer wo steht, und
/// loslaufen. Der Weg zeichnet sich auf dem Papier ein, dann ist man da.
class PlanFenster extends StatefulWidget {
  const PlanFenster({super.key, required this.raeume, required this.daten, required this.onGeh, required this.onZu, this.wechsel});
  final List<OrtEintrag> raeume;
  final PlanDaten daten;
  final void Function(String raum) onGeh;
  final VoidCallback onZu;

  /// Der Weg zur Liste.
  final Widget? wechsel;

  @override
  State<PlanFenster> createState() => _PlanFensterState();
}

class _PlanFensterState extends State<PlanFenster> with TickerProviderStateMixin {
  final _blick = TransformationController();
  late final _fahrt = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final _gang = AnimationController(vsync: this);
  String? _wahl;
  Path? _weg;
  Size? _fenster;

  RaumGraph get _graph => widget.daten.graph;
  late final Map<String, OrtEintrag> _offen = {for (final r in widget.raeume) r.id: r};

  /// Das Papier: alle Räume und ein Rand.
  late final Rect _blatt = () {
    var r = Rect.largest;
    for (final (i, x) in _graph.raeume.values.indexed) {
      final f = _feld(x);
      r = i == 0 ? f : r.expandToInclude(f);
    }
    return r.inflate(_k * 1.5);
  }();

  static Rect _feld(Raum r) => Rect.fromLTWH(r.x * _k, r.y * _k, r.b * _k, r.l * _k);
  Offset _auf(Offset kachel) => kachel * _k - _blatt.topLeft;

  @override
  void initState() {
    super.initState();
    _wahl = widget.raeume.where((r) => r.hier).firstOrNull?.id;
  }

  @override
  void dispose() {
    _blick.dispose();
    _fahrt.dispose();
    _gang.dispose();
    super.dispose();
  }

  // --- Blick ---------------------------------------------------------------------

  double get _passend => math.min(_fenster!.width / _blatt.width, _fenster!.height / _blatt.height);

  /// Rückt [mitte] (auf dem Papier) in die Mitte des freien Felds, ohne über den Rand hinauszufahren.
  Matrix4 _mitte(Offset mitte, double s) {
    double achse(double m, double welt, double platz) => welt * s <= platz ? (platz - welt * s) / 2 : (platz / 2 - m * s).clamp(platz - welt * s, 0.0);
    return Matrix4.identity()
      ..translateByDouble(achse(mitte.dx, _blatt.width, _fenster!.width), achse(mitte.dy, _blatt.height, _fenster!.height), 0, 1)
      ..scaleByDouble(s, s, s, 1);
  }

  void _lege(Size fenster) {
    if (_fenster == fenster) return;
    _fenster = fenster;
    // Auf dem Handy so nah, dass man die Namen lesen kann; am PC passt meist alles auf einmal.
    _blick.value = _mitte(_auf(widget.daten.ich.ort), math.max(_passend, 0.74));
  }

  void _fahre(Offset mitte) {
    final nach = _mitte(mitte, _blick.value.getMaxScaleOnAxis());
    if (MBewegung.ruhig(context)) {
      _blick.value = nach;
      return;
    }
    final weg = Matrix4Tween(begin: _blick.value, end: nach).chain(CurveTween(curve: Curves.easeInOutCubic)).animate(_fahrt);
    void folge() => _blick.value = weg.value;
    weg.addListener(folge);
    _fahrt.forward(from: 0).whenCompleteOrCancel(() => weg.removeListener(folge));
  }

  // --- Gehen ---------------------------------------------------------------------

  void _waehle(String id) {
    if (_weg != null) return;
    if (_wahl == id && !_offen[id]!.hier) return _geh(id);
    setState(() => _wahl = id);
    _fahre(_feld(_graph.raeume[id]!).center - _blatt.topLeft);
  }

  void _geh(String id) {
    if (_weg != null) return;
    Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.5);
    if (MBewegung.ruhig(context)) return widget.onGeh(id);
    final weg = _route(id);
    final laenge = weg.computeMetrics().fold(0.0, (s, m) => s + m.length);
    setState(() => _weg = weg);
    _gang
      ..duration = Duration(milliseconds: (320 + laenge / _k * 26).clamp(420, 1100).round())
      ..forward(from: 0).whenComplete(() {
        if (mounted) widget.onGeh(id);
      });
  }

  /// Der wirkliche Weg durch die Türen, etwas geglättet; wo es keinen gibt, eine gerade Linie.
  Path _route(String id) {
    final von = widget.daten.ich.ort, r = _graph.raeume[id]!;
    final mitte = Offset(r.x + r.b / 2, r.y + r.l / 2);
    final orte = [for (final o in _graph.orte.values) if (o.raum == id) Offset(o.x, o.y)]..sort((a, b) => (a - mitte).distance.compareTo((b - mitte).distance));
    final ziel = orte.firstOrNull ?? mitte;
    final kacheln = _graph.raster.findPath(Pt(von.dx.floor(), von.dy.floor()), Pt(ziel.dx.floor(), ziel.dy.floor()));
    final punkte = [von, for (final p in kacheln ?? const <Pt>[]) Offset(p.x + 0.5, p.y + 0.5), ziel].map(_auf).toList();
    final weg = Path()..moveTo(punkte.first.dx, punkte.first.dy);
    for (var i = 1; i < punkte.length - 1; i++) {
      final m = (punkte[i] + punkte[i + 1]) / 2;
      weg.quadraticBezierTo(punkte[i].dx, punkte[i].dy, m.dx, m.dy);
    }
    return weg..lineTo(punkte.last.dx, punkte.last.dy);
  }

  // --- Aufbau ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    return MFokusFang(
      onZurueck: widget.onZu,
      child: LayoutBuilder(
        builder: (context, box) {
          final kopf = rand.top + (breit ? 0 : 84);
          final seite = breit ? math.min(box.maxWidth * 0.3, 440.0) : 0.0;
          final unten = breit ? 0.0 : math.min(box.maxHeight * 0.36, 290.0) + rand.bottom;
          final feld = Rect.fromLTRB(breit ? MMass.s32 : 0, breit ? MMass.s32 : kopf, box.maxWidth - seite - (breit ? MMass.s32 : 0), box.maxHeight - (breit ? MMass.s32 : unten));
          _lege(feld.size);
          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(center: Alignment(breit ? -0.3 : 0, -0.2), radius: 1.1, colors: [Color.lerp(f.grund, f.akzent, 0.16)!.withValues(alpha: 0.95), f.grund.withValues(alpha: 0.97)]),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: feld,
                child: InteractiveViewer(
                  transformationController: _blick,
                  constrained: false,
                  clipBehavior: Clip.none,
                  minScale: _passend * 0.9,
                  maxScale: 2,
                  boundaryMargin: const EdgeInsets.all(60),
                  onInteractionStart: (_) => _fahrt.stop(),
                  child: _papier(context),
                ),
              ),
              if (!breit)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: kopf + 22,
                  child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0, 0.76, 1], colors: [f.grund, f.grund.withValues(alpha: 0.94), f.grund.withValues(alpha: 0)])))),
                ),
              if (!breit)
                Positioned(
                  left: MMass.s20,
                  right: 64,
                  top: rand.top + MMass.s16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MSignalstrich(),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: Semantics(header: true, child: MGanzeWorte(l.ermittlung_wohin, stil: s.titel.copyWith(fontSize: 34, height: 1), minimum: 22))),
                          ?widget.wechsel,
                        ],
                      ),
                    ],
                  ),
                ),
              Positioned(
                left: breit ? null : 0,
                right: 0,
                top: breit ? 0 : null,
                bottom: 0,
                width: breit ? seite : null,
                height: breit ? null : unten,
                child: _tafel(context, breit, rand),
              ),
              Positioned(
                top: rand.top + (breit ? MMass.s20 : MMass.s8),
                right: breit ? MMass.s20 : MMass.s8,
                child: ZuKnopf(onZu: widget.onZu),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _papier(BuildContext context) {
    final f = MFarben.von(context);
    final d = widget.daten;
    return SizedBox.fromSize(
      size: _blatt.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Zeichnung(_graph, _blatt, _offen.keys.toSet())))),
          for (final r in widget.raeume)
            Positioned.fromRect(
              rect: _feld(_graph.raeume[r.id]!).inflate(_k * 0.28).shift(-_blatt.topLeft),
              child: _Raumfeld(
                key: ValueKey('plan-${r.id}'),
                raum: r,
                gewaehlt: _wahl == r.id,
                farbe: f.signal,
                aufFarbe: f.signalAuf,
                onTap: () => _waehle(r.id),
              ),
            ),
          if (_weg case final weg?) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _Wegzeichnung(weg, _gang, f.signal)))),
          for (final p in _verteilt(d))
            Positioned(
              left: p.ort.dx - p.groesse / 2,
              top: p.ort.dy - p.groesse / 2,
              child: IgnorePointer(child: ExcludeSemantics(child: _Abzug(look: p.look, farbe: p.farbe, groesse: p.groesse, neigung: p.neigung))),
            ),
          AnimatedBuilder(
            animation: _gang,
            child: IgnorePointer(child: ExcludeSemantics(child: _Ich(look: d.ich.look, farbe: f.signal))),
            builder: (context, kind) {
              var ort = _auf(d.ich.ort);
              if (_weg case final weg?) {
                final m = weg.computeMetrics().firstOrNull;
                if (m != null) ort = m.getTangentForOffset(m.length * Curves.easeInOut.transform(_gang.value))?.position ?? ort;
              }
              return Positioned(left: ort.dx - 26, top: ort.dy - 58, child: kind!);
            },
          ),
        ],
      ),
    );
  }

  /// Die Bilder der Leute liegen dort, wo sie stehen, aber nicht aufeinander und nicht über den Namen der Räume.
  List<({LookDef look, Color farbe, Offset ort, double groesse, double neigung})> _verteilt(PlanDaten d) {
    final aus = <({LookDef look, Color farbe, Offset ort, double groesse, double neigung})>[];
    final alle = [
      // Wer hinter einer verschlossenen Tür ist, verrät der Plan nicht.
      for (final p in d.leute)
        if (_offen.containsKey(_graph.raumAn(p.ort.dx, p.ort.dy)?.id)) (look: p.wer.look, farbe: sprecherFarbe(p.wer.look), ort: p.ort),
      for (final p in d.freunde) (look: p.look, farbe: p.farbe, ort: p.ort),
    ];
    // Der Kopf der eigenen Nadel.
    final nadel = _auf(d.ich.ort) - const Offset(0, 32);
    for (final (i, p) in alle.indexed) {
      final raum = _graph.raumAn(p.ort.dx, p.ort.dy);
      const g = 46.0;
      var ort = _auf(p.ort);
      if (raum != null) {
        final r = _feld(raum).shift(-_blatt.topLeft);
        final innen = Rect.fromLTRB(r.left + g / 2 - 6, math.min(r.top + 24 + g / 2, r.bottom - g / 2 + 8), r.right - g / 2 + 6, r.bottom - g / 2 + 8);
        Offset hinein(Offset o) => Offset(o.dx.clamp(innen.left, math.max(innen.left, innen.right)), o.dy.clamp(innen.top, math.max(innen.top, innen.bottom)));
        ort = hinein(ort);
        bool frei(Offset o) => (o - nadel).distance >= g * 1.02 && !aus.any((a) => (a.ort - o).distance < g * 0.9);
        final her = ort;
        for (var versuch = 0; versuch < 24 && !frei(ort); versuch++) {
          ort = hinein(her + Offset.fromDirection(versuch * math.pi / 4 + 0.3, g * (0.8 + versuch ~/ 8 * 0.7)));
        }
      }
      aus.add((look: p.look, farbe: p.farbe, ort: ort, groesse: g, neigung: ((i * 7) % 5 - 2) * 0.035));
    }
    return aus;
  }

  /// Was über den gewählten Raum zu sagen ist, und der Knopf dorthin.
  Widget _tafel(BuildContext context, bool breit, EdgeInsets rand) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final r = _offen[_wahl];
    final raum = _graph.raeume[_wahl];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: breit
            ? LinearGradient(colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.96)], stops: const [0, 0.16])
            : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0, 0.1], colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.97)]),
      ),
      child: Padding(
        padding: breit ? EdgeInsets.fromLTRB(56, rand.top + MMass.s32, 48, rand.bottom + 44) : EdgeInsets.fromLTRB(MMass.s20, 30, MMass.s20, rand.bottom + MMass.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (breit) ...[
              const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
              const SizedBox(height: 10),
              Padding(padding: const EdgeInsets.only(right: 48), child: Semantics(header: true, child: MGanzeWorte(l.ermittlung_wohin, stil: s.titel.copyWith(fontSize: 60, height: 1), minimum: 30))),
              if (widget.wechsel case final w?) Align(alignment: Alignment.centerLeft, child: w),
              const SizedBox(height: 56),
            ],
            if (r != null && raum != null)
              Flexible(
                fit: breit ? FlexFit.loose : FlexFit.tight,
                child: AnimatedSwitcher(
                  duration: MBewegung.schnell(context),
                  layoutBuilder: (jetzt, frueher) => Stack(alignment: breit ? Alignment.bottomLeft : Alignment.topLeft, children: [...frueher, ?jetzt]),
                  child: SingleChildScrollView(
                    key: ValueKey(r.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (r.hier) Text(l.ermittlung_plan_hier, style: s.marke),
                        MGanzeWorte(r.name, stil: s.ueberschrift.copyWith(fontSize: breit ? 34 : 25, height: 1.05), minimum: 18),
                        if (raum.beschreibung.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(raum.beschreibung, style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.3, color: f.papierLeise))),
                        if (r.leute.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: MMass.s8),
                            child: Wrap(
                              spacing: MMass.s12,
                              runSpacing: MMass.s4,
                              children: [
                                for (final p in r.leute)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [MPortrait(look: p.look, groesse: breit ? 44 : 34, akzent: sprecherFarbe(p.look)), const SizedBox(width: 6), Text(p.name, style: s.text.copyWith(fontSize: breit ? 18 : 16))],
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            if (r != null) ...[
              const SizedBox(height: MMass.s12),
              // Mit wem man schon gesprochen hat, zu dem führt der Weg gleich ins Gespräch.
              Wrap(
                spacing: MMass.s8,
                runSpacing: MMass.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!r.hier) MKnopf(key: const ValueKey('plan-geh'), text: l.ermittlung_plan_geh, icon: Icons.directions_walk_rounded, onPressed: _weg != null ? null : () => _geh(r.id)),
                  for (final w in r.wege.take(breit ? 6 : 2)) MKnopf(text: w.name, icon: r.leute.any((p) => p.name == w.name) ? Icons.forum_outlined : Icons.search_rounded, art: r.hier ? MKnopfArt.zweit : MKnopfArt.leise, onPressed: _weg != null ? null : w.los),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Die Fläche eines Raums: der Name in der Ecke, ein Fähnchen, wenn es dort noch etwas gibt.
class _Raumfeld extends StatefulWidget {
  const _Raumfeld({super.key, required this.raum, required this.gewaehlt, required this.farbe, required this.aufFarbe, required this.onTap});
  final OrtEintrag raum;
  final bool gewaehlt;
  final Color farbe, aufFarbe;
  final VoidCallback onTap;

  @override
  State<_Raumfeld> createState() => _RaumfeldState();
}

class _RaumfeldState extends State<_Raumfeld> {
  bool _an = false;
  final _knoten = FocusNode(debugLabel: 'plan-raum');

  @override
  void dispose() {
    _knoten.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.raum;
    const stil = TextStyle(fontFamily: MSchriftFamilie.titel, fontWeight: FontWeight.w800, fontSize: 17, height: 1.02, letterSpacing: 0.3, color: _tinte, backgroundColor: Color(0xD9F7F1E4));
    return Semantics(
      button: true,
      selected: widget.gewaehlt,
      label: [r.name, for (final p in r.leute) p.name].join(', '),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          focusNode: _knoten,
          // Wer mit der Maus wählt und dann E drückt, meint diesen Raum.
          onTap: () {
            _knoten.requestFocus();
            widget.onTap();
          },
          onHover: (an) => setState(() => _an = an),
          onFocusChange: (an) => setState(() => _an = an),
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          splashColor: widget.farbe.withValues(alpha: 0.2),
          child: AnimatedContainer(
            duration: MBewegung.schnell(context),
            decoration: BoxDecoration(
              color: widget.farbe.withValues(alpha: widget.gewaehlt ? 0.2 : (_an ? 0.1 : 0)),
              border: Border.all(color: widget.farbe.withValues(alpha: widget.gewaehlt ? 1 : (_an ? 0.6 : 0)), width: 3),
            ),
            padding: const EdgeInsets.fromLTRB(5, 4, 4, 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: MediaQuery.withNoTextScaling(child: MGanzeWorte(r.name.toUpperCase(), stil: stil, minimum: 9)),
                ),
                if (r.offen)
                  Padding(
                    padding: const EdgeInsets.only(left: 3, top: 1),
                    child: DecoratedBox(decoration: ShapeDecoration(color: widget.farbe, shape: const MSchraege(schraege: 4)), child: const SizedBox(width: 15, height: 13)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein kleiner Fotoabzug, der auf dem Plan liegt.
class _Abzug extends StatelessWidget {
  const _Abzug({required this.look, required this.farbe, required this.groesse, required this.neigung});
  final LookDef look;
  final Color farbe;
  final double groesse, neigung;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: neigung,
        child: Container(
          width: groesse,
          height: groesse,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x73000000), blurRadius: 5, offset: Offset(1, 3))]),
          child: MPortrait(look: look, groesse: groesse - 6, rahmen: false, akzent: farbe),
        ),
      );
}

/// Wo man selbst steht: ein Bild an einer Nadel, die Spitze zeigt auf die Stelle.
class _Ich extends StatelessWidget {
  const _Ich({required this.look, required this.farbe});
  final LookDef look;
  final Color farbe;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 52,
        height: 60,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned.fill(child: CustomPaint(painter: _Spitze(farbe))),
            Positioned(top: 4, child: MPortrait(look: look, groesse: 42, rahmen: false, kreis: true, akzent: farbe)),
          ],
        ),
      );
}

class _Spitze extends CustomPainter {
  const _Spitze(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final weg = Path()
      ..addOval(Rect.fromCircle(center: Offset(size.width / 2, 25), radius: 25))
      ..addPolygon([Offset(size.width / 2 - 11, 44), Offset(size.width / 2 + 11, 44), Offset(size.width / 2, size.height)], true);
    canvas
      ..drawShadow(weg, Colors.black, 4, false)
      ..drawPath(weg, Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(_Spitze alt) => alt.farbe != farbe;
}

/// Der Weg, der sich beim Gehen einzeichnet.
class _Wegzeichnung extends CustomPainter {
  _Wegzeichnung(this.weg, this.t, this.farbe) : super(repaint: t);
  final Path weg;
  final Animation<double> t;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final stift = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final m in weg.computeMetrics()) {
      final bis = m.length * Curves.easeInOut.transform(t.value);
      for (var x = 0.0; x < bis; x += 17) {
        canvas.drawPath(m.extractPath(x, math.min(x + 8, bis)), stift);
      }
    }
  }

  @override
  bool shouldRepaint(_Wegzeichnung alt) => alt.weg != weg || alt.farbe != farbe;
}

/// Die Zeichnung selbst: Papier mit Falten, Mauern in Tusche, Türen mit ihrem Bogen, Möbel als
/// dünne Umrisse. Was noch zu ist, bleibt schraffiert und ohne Namen.
class _Zeichnung extends CustomPainter {
  const _Zeichnung(this.graph, this.blatt, this.offen);
  final RaumGraph graph;
  final Rect blatt;
  final Set<String> offen;

  static const _draussen = {'gravel', 'grass', 'snow', 'asphalt'};

  static Color _boden(String b) => switch (b) {
        'planks' || 'parquet' => const Color(0xFFE9D3AE),
        'carpet' => const Color(0xFFE6C3B2),
        'grass' => const Color(0xFFCBD5A9),
        'snow' => const Color(0xFFE4EAEC),
        'gravel' => const Color(0xFFE0D6BF),
        'asphalt' || 'concrete' => const Color(0xFFD3CFC8),
        'tiles' || 'checker' || 'linoleum' => const Color(0xFFD8E0DA),
        'schokolade' => const Color(0xFFC9A88F),
        _ => const Color(0xFFE3DDD0),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final papier = Offset.zero & size;
    canvas
      ..drawRect(papier.shift(const Offset(5, 9)), Paint()..color = const Color(0x99000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawRect(papier, Paint()..color = kartenPapier)
      ..save()
      ..clipRect(papier);
    // Karopapier.
    final karo = Paint()..color = const Color(0x142B4A66)..strokeWidth = 1;
    for (var x = (-blatt.left) % _k; x < size.width; x += _k) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), karo);
    }
    for (var y = (-blatt.top) % _k; y < size.height; y += _k) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), karo);
    }
    canvas.translate(-blatt.left, -blatt.top);

    final mauer = Path(), raeume = graph.raeume.values.toList();
    bool aussen(Raum r) => _draussen.contains(r.boden);
    for (final r in raeume) {
      if (!aussen(r)) mauer.addRect(_PlanFensterState._feld(r).inflate(_k * 0.52));
    }
    // Draußen zuerst, dann die Mauern, dann die Zimmer: So läuft keine Wiese über eine Wand.
    for (final r in raeume.where(aussen)) {
      final f = _PlanFensterState._feld(r).inflate(_k * 0.28);
      canvas.drawRect(f, Paint()..color = _boden(r.boden));
      _strichle(canvas, f, _tinte.withValues(alpha: 0.5));
      if (!offen.contains(r.id)) _schraffiere(canvas, f);
    }
    canvas.drawPath(mauer, Paint()..color = _tinte);
    for (final r in raeume.where((r) => !aussen(r))) {
      final f = _PlanFensterState._feld(r).inflate(_k * 0.28);
      canvas.drawRect(f, Paint()..color = _boden(r.boden));
      if (!offen.contains(r.id)) _schraffiere(canvas, f);
    }
    for (final t in graph.tueren.values) {
      _tuer(canvas, t);
    }
    _moebel(canvas);
    canvas.restore();

    // Zweimal gefaltet.
    for (final x in [size.width / 3, size.width * 2 / 3]) {
      _falte(canvas, Rect.fromLTWH(x - 14, 0, 28, size.height), false);
    }
    _falte(canvas, Rect.fromLTWH(0, size.height / 2 - 14, size.width, 28), true);
    canvas.drawRect(papier, Paint()..shader = ui.Gradient.radial(papier.center, size.longestSide * 0.62, const [Color(0x00000000), Color(0x00000000), Color(0x2E5A3A12)], const [0, 0.62, 1]));
  }

  void _falte(Canvas canvas, Rect r, bool quer) => canvas.drawRect(
        r,
        Paint()..shader = ui.Gradient.linear(quer ? r.topCenter : r.centerLeft, quer ? r.bottomCenter : r.centerRight, const [Color(0x00000000), Color(0x1C000000), Color(0x40FFFFFF), Color(0x00FFFFFF)], const [0, 0.48, 0.54, 1]),
      );

  void _strichle(Canvas canvas, Rect r, Color farbe) {
    final p = Paint()..color = farbe..strokeWidth = 2.2;
    void linie(Offset a, Offset b) {
      final l = (b - a).distance, d = (b - a) / l;
      for (var x = 0.0; x < l; x += 13) {
        canvas.drawLine(a + d * x, a + d * math.min(x + 7, l), p);
      }
    }

    linie(r.topLeft, r.topRight);
    linie(r.topRight, r.bottomRight);
    linie(r.bottomRight, r.bottomLeft);
    linie(r.bottomLeft, r.topLeft);
  }

  void _schraffiere(Canvas canvas, Rect r) {
    canvas
      ..save()
      ..clipRect(r);
    final p = Paint()..color = _tinte.withValues(alpha: 0.42)..strokeWidth = 1.6;
    for (var x = r.left - r.height; x < r.right; x += 11) {
      canvas.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), p);
    }
    canvas.restore();
  }

  void _tuer(Canvas canvas, Tuer t) {
    if (t.kacheln.isEmpty) return;
    var loch = Rect.fromLTWH(t.kacheln.first.x * _k, t.kacheln.first.y * _k, _k, _k);
    for (final p in t.kacheln.skip(1)) {
      loch = loch.expandToInclude(Rect.fromLTWH(p.x * _k, p.y * _k, _k, _k));
    }
    final von = graph.raeume[t.von], nach = graph.raeume[t.nach];
    if (von == null || nach == null) return;
    // Liegt der Raum davor links oder rechts der Tür, führt der Weg waagrecht hindurch.
    final waagrecht = loch.center.dx < von.x * _k || loch.center.dx > (von.x + von.b) * _k;
    final auf = waagrecht ? Rect.fromLTRB(loch.left + _k * 0.2, loch.top + 3, loch.right - _k * 0.2, loch.bottom - 3) : Rect.fromLTRB(loch.left + 3, loch.top + _k * 0.2, loch.right - 3, loch.bottom - _k * 0.2);
    canvas.drawRect(auf, Paint()..color = const Color(0xFFF7F1E4));
    final strich = Paint()..color = _tinte.withValues(alpha: 0.8)..strokeWidth = 1.8..style = PaintingStyle.stroke;
    if (t.verschlossen) {
      canvas.drawRect(waagrecht ? Rect.fromCenter(center: auf.center, width: 6, height: auf.height) : Rect.fromCenter(center: auf.center, width: auf.width, height: 6), Paint()..color = const Color(0xFFB3261E));
      return;
    }
    // Das Türblatt steht offen, der Bogen zeigt, wohin es schlägt.
    final breite = math.min(waagrecht ? auf.height : auf.width, _k * 0.86);
    if (waagrecht) {
      final angel = Offset(auf.right, auf.top);
      canvas
        ..drawLine(angel, angel + Offset(breite, 0), strich)
        ..drawArc(Rect.fromCircle(center: angel, radius: breite), 0, math.pi / 2, false, strich..strokeWidth = 1);
    } else {
      final angel = Offset(auf.left, auf.bottom);
      canvas
        ..drawLine(angel, angel + Offset(0, breite), strich)
        ..drawArc(Rect.fromCircle(center: angel, radius: breite), 0, math.pi / 2, false, strich..strokeWidth = 1);
    }
  }

  void _moebel(Canvas canvas) {
    final da = {for (final e in graph.einrichtung.values) (e.x, e.y): e.typ};
    final linie = Paint()..color = _tinte.withValues(alpha: 0.42)..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final fuellung = Paint()..color = const Color(0x5CFFFFFF);
    for (final Einrichtung e in graph.einrichtung.values) {
      final raum = graph.raumAn(e.x + 0.5, e.y + 0.5);
      if (raum == null || !offen.contains(raum.id)) continue;
      final m = Offset(e.x + 0.5, e.y + 0.5) * _k;
      switch (e.typ) {
        case 'lamp' || 'party_laterne' || 'candles' || 'puddle' || 'papers' || 'neon_sign':
          continue;
        case 'chair' || 'bar_stool' || 'seat' || 'barrel' || 'ascheneimer':
          canvas
            ..drawCircle(m, _k * 0.22, fuellung)
            ..drawCircle(m, _k * 0.22, linie);
        case 'plant' || 'bush' || 'tree' || 'party_hecke' || 'party_beet':
          final g = _k * (e.typ == 'tree' ? 0.46 : 0.34);
          canvas.drawCircle(m, g, Paint()..color = const Color(0x4D6F8F4E));
          for (var i = 0; i < 6; i++) {
            canvas.drawArc(Rect.fromCircle(center: m + Offset.fromDirection(i * math.pi / 3, g * 0.72), radius: g * 0.42), i * math.pi / 3 - 1.4, 2.8, false, linie);
          }
        default:
          // Gleiche Möbel auf Nachbarkacheln gehören zusammen: eine Tafel, ein Regal.
          bool gleich(int dx, int dy) => da[(e.x + dx, e.y + dy)] == e.typ;
          const i = _k * 0.13;
          final f = Rect.fromLTRB(e.x * _k + (gleich(-1, 0) ? 0 : i), e.y * _k + (gleich(0, -1) ? 0 : i), (e.x + 1) * _k - (gleich(1, 0) ? 0 : i), (e.y + 1) * _k - (gleich(0, 1) ? 0 : i));
          canvas.drawRect(f, fuellung);
          if (!gleich(-1, 0)) canvas.drawLine(f.topLeft, f.bottomLeft, linie);
          if (!gleich(1, 0)) canvas.drawLine(f.topRight, f.bottomRight, linie);
          if (!gleich(0, -1)) canvas.drawLine(f.topLeft, f.topRight, linie);
          if (!gleich(0, 1)) canvas.drawLine(f.bottomLeft, f.bottomRight, linie);
          if (e.typ == 'bed') canvas.drawRect(Rect.fromLTWH(f.left + 5, f.top + 4, f.width - 10, 9), linie);
          if (const {'bookshelf', 'cabinet', 'wardrobe', 'crate', 'fridge'}.contains(e.typ)) canvas.drawLine(f.topLeft, f.bottomRight, linie);
      }
    }
  }

  @override
  bool shouldRepaint(_Zeichnung alt) => alt.graph != graph || alt.offen.length != offen.length;
}
