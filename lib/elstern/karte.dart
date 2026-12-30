import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Die große Europakarte: Bahnstrecken, Schiffslinien und wie man bisher gefahren ist. Man kann sie schieben und vergrößern.
class Europakarte extends StatefulWidget {
  const Europakarte({super.key, required this.vorrat, this.hier, this.route = const [], this.ziele = const {}, this.gestrichen = const {}, this.wahl, this.onStadt, this.kraehen = const [], this.neu = false});
  final Elsternvorrat vorrat;

  /// Wo man ist. Die Karte fängt dort an.
  final String? hier;
  final List<String> route;

  /// Diese Städte sind hervorgehoben, die gestrichenen durchgestrichen.
  final Set<String> ziele, gestrichen;
  final String? wahl;
  final ValueChanged<String>? onStadt;

  /// Hier liegen Federn, etwa die Tatorte.
  final Iterable<String> kraehen;

  /// Mit dem einen Punkt, der auf keiner anderen Karte steht.
  final bool neu;

  static const feld = Size(1000, 880);

  /// Obernirgend: mitten in Europa, an der Strecke von Prag nach Krakau.
  static const nirgend = Offset(645, 413);

  @override
  State<Europakarte> createState() => _EuropakarteState();
}

class _EuropakarteState extends State<Europakarte> {
  final _fenster = GlobalKey<KartenfensterState>();

  @override
  void didUpdateWidget(Europakarte alt) {
    super.didUpdateWidget(alt);
    if (widget.wahl case final w? when w != alt.wahl) _fenster.currentState?.hin(_ort(w));
  }

  Offset _ort(String s) {
    final x = widget.vorrat.staedte[s]!;
    return Offset(x.x, x.y);
  }

  void _tippe(Offset p, double mal) {
    String? nah;
    var weite = 30 / mal;
    for (final s in widget.vorrat.staedte.values) {
      final d = (Offset(s.x, s.y) - p).distance;
      if (d < weite) {
        weite = d;
        nah = s.id;
      }
    }
    if (nah != null) widget.onStadt?.call(nah);
  }

  @override
  Widget build(BuildContext context) {
    // So nah, dass alle Ziele zu sehen sind.
    Rect? blick;
    if (widget.hier case final hier?) {
      blick = Rect.fromCircle(center: _ort(hier), radius: 90);
      for (final z in widget.ziele) {
        blick = blick!.expandToInclude(Rect.fromCircle(center: _ort(z), radius: 46));
      }
    }
    return Kartenfenster(
      key: _fenster,
      blick: blick,
      kennung: 'els-karte',
      onTipp: widget.onStadt == null ? null : _tippe,
      children: [
        AlsBild(feinheit: 1.5, child: CustomPaint(isComplex: true, painter: Kartenmaler(widget.vorrat, neu: widget.neu))),
        CustomPaint(painter: _Reise(widget.vorrat, widget.hier, [...widget.route], widget.ziele, widget.gestrichen, widget.wahl, widget.kraehen.toList())),
      ],
    );
  }
}

/// Der Ausschnitt einer Karte von [Europakarte.feld] Größe: schieben, vergrößern, irgendwohin fahren.
class Kartenfenster extends StatefulWidget {
  const Kartenfenster({super.key, required this.children, this.blick, this.onTipp, this.kennung = 'karte', this.rund = 8, this.unten = 8, this.weitester = 0, this.still = false, this.meer = const Color(0xFF8DBFC4)});
  final List<Widget> children;

  /// Was am Anfang zu sehen ist. Ohne Angabe die ganze Karte.
  final Rect? blick;

  /// Wohin auf der Karte getippt wurde, und wie groß sie gerade ist.
  final void Function(Offset stelle, double mal)? onTipp;
  final String kennung;
  final double rund;

  /// So weit sitzen die Lupen vom unteren Rand weg.
  final double unten;

  /// Bis dahin darf man hinausgehen, auch wenn dann Rand bleibt. Null heißt: Die Karte füllt das Fenster immer.
  final double weitester;

  /// Nur zum Ansehen, ohne Lupen: für den großen Bildschirm, an dem niemand sitzt.
  final bool still;

  /// Was neben der Karte zu sehen ist.
  final Color meer;

  @override
  State<Kartenfenster> createState() => KartenfensterState();
}

class KartenfensterState extends State<Kartenfenster> with SingleTickerProviderStateMixin {
  final _sicht = TransformationController();
  late final _fahrt = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  Size? _fenster;
  double _klein = 0.3;

  /// Ob jemand die Karte selbst verschoben hat. Dann bleibt sie, wo sie ist.
  bool _selbst = false;

  /// Für diese Höhe wurde der Ausschnitt zuletzt gewählt.
  double _bezug = 1;

  double get mal => _sicht.value.getMaxScaleOnAxis();

  @override
  void dispose() {
    _sicht.dispose();
    _fahrt.dispose();
    super.dispose();
  }

  Matrix4 _auf(Offset mitte, double mal) {
    final f = _fenster!;
    double grenze(double wunsch, double fenster, double ganz) => ganz <= fenster ? (fenster - ganz) / 2 : wunsch.clamp(fenster - ganz, 0.0);
    return Matrix4.identity()
      ..translateByDouble(grenze(f.width / 2 - mitte.dx * mal, f.width, Europakarte.feld.width * mal), grenze(f.height / 2 - mitte.dy * mal, f.height, Europakarte.feld.height * mal), 0, 1)
      ..scaleByDouble(mal, mal, mal, 1);
  }

  Matrix4 _fuer(Rect? r) {
    if (r == null) return _auf(Europakarte.feld.center(Offset.zero), _klein);
    final f = _fenster!;
    _bezug = f.height;
    return _auf(r.center, math.min(f.width / r.width, f.height / r.height).clamp(_klein, 2.0));
  }

  void _gleite(Matrix4 nach) {
    if (_sicht.value == nach) return;
    final weg = Matrix4Tween(begin: _sicht.value.clone(), end: nach).chain(CurveTween(curve: Curves.easeInOutCubic));
    void zieh() => _sicht.value = weg.evaluate(_fahrt);
    _fahrt
      ..reset()
      ..addListener(zieh)
      ..forward().whenCompleteOrCancel(() => _fahrt.removeListener(zieh));
  }

  /// Fährt dorthin, wo [r] ganz zu sehen ist.
  void zeige(Rect? r) {
    _selbst = false;
    if (_fenster != null) _gleite(_fuer(r));
  }

  /// Fährt nach [stelle] und wird dabei nicht kleiner.
  void hin(Offset stelle) => _fenster == null ? null : _gleite(_auf(stelle, math.max(mal, 0.8)));

  /// Rückt die Karte nur so weit, dass [stelle] mit etwas Rand zu sehen ist.
  void sichtbar(Offset stelle, {double rand = 64}) {
    final f = _fenster;
    if (f == null) return;
    final da = _sicht.value.getTranslation(), p = stelle * mal + Offset(da.x, da.y);
    double schub(double wo, double lang) => wo < rand ? rand - wo : (wo > lang - rand ? lang - rand - wo : 0);
    final weg = Offset(schub(p.dx, f.width), schub(p.dy, f.height));
    if (weg.distance > 1) _gleite(_auf((f.center(Offset.zero) - weg - Offset(da.x, da.y)) / mal, mal));
  }

  void _zoome(double um, [Offset? stelle]) {
    _selbst = true;
    final f = _fenster!, p = stelle ?? f.center(Offset.zero), alt = mal, neu = (alt * um).clamp(_klein, 3.0), da = _sicht.value.getTranslation();
    final feld = Offset((p.dx - da.x) / alt, (p.dy - da.y) / alt);
    _sicht.value = _auf(feld + (f.center(Offset.zero) - p) / neu, neu);
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(widget.rund),
    child: LayoutBuilder(
      builder: (context, box) {
        if (_fenster != box.biggest) {
          // Wird nur die Leiste darunter höher oder niedriger, bleibt der Ausschnitt, wie er war.
          final alt = _fenster, da = _sicht.value.getTranslation(), vorher = mal, mitte = alt == null ? null : (alt.center(Offset.zero) - Offset(da.x, da.y)) / vorher;
          _fenster = box.biggest;
          final fuellt = math.max(box.maxWidth / Europakarte.feld.width, box.maxHeight / Europakarte.feld.height);
          _klein = widget.weitester > 0 ? math.max(math.min(box.maxWidth / Europakarte.feld.width, box.maxHeight / Europakarte.feld.height), math.min(fuellt, widget.weitester)) : fuellt;
          _sicht.value = mitte == null || alt!.width != box.maxWidth || _fahrt.isAnimating || !_selbst && (_bezug - box.maxHeight).abs() > _bezug * 0.15 ? _fuer(widget.blick) : _auf(mitte, math.max(vorher, _klein));
        }
        return Stack(
          children: [
            Positioned.fill(child: AnimatedContainer(duration: const Duration(milliseconds: 700), color: widget.meer)),
            Positioned.fill(
              child: IgnorePointer(ignoring: widget.still, child: Listener(
                onPointerSignal: (e) => nimmRad(e, (e) => _zoome(math.exp(-e.scrollDelta.dy / 500), e.localPosition)),
                child: InteractiveViewer(
                  transformationController: _sicht,
                  onInteractionStart: (_) => _selbst = true,
                  constrained: false,
                  scaleEnabled: true,
                  trackpadScrollCausesScale: true,
                  minScale: _klein,
                  maxScale: 3,
                  child: GestureDetector(
                    onTapUp: widget.onTipp == null ? null : (d) => widget.onTipp!(d.localPosition, mal),
                    child: SizedBox.fromSize(size: Europakarte.feld, child: Stack(fit: StackFit.expand, children: widget.children)),
                  ),
                ),
              )),
            ),
            if (!widget.still) Positioned(
              right: 8,
              bottom: widget.unten,
              child: Column(
                children: [
                  _Lupe(key: ValueKey('${widget.kennung}-naeher'), icon: Icons.add_rounded, onTap: () => _zoome(1.5)),
                  const SizedBox(height: 8),
                  _Lupe(key: ValueKey('${widget.kennung}-weiter'), icon: Icons.remove_rounded, onTap: () => _zoome(1 / 1.5)),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Lupe extends StatelessWidget {
  const _Lupe({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => MTipp(
    onTap: onTap,
    child: Container(width: 44, height: 44, decoration: BoxDecoration(color: Bahn.nacht, shape: BoxShape.circle, border: Border.all(color: Bahn.gold, width: 2)), child: Icon(icon, color: Bahn.papier, size: 26)),
  );
}

/// Land, Meer, Strecken und Städte. Ändert sich nie.
class Kartenmaler extends CustomPainter {
  Kartenmaler(this.vorrat, {this.neu = false, this.namen = true});
  final Elsternvorrat vorrat;
  final bool neu, namen;

  @override
  void paint(Canvas c, Size s) {
    final ganz = Offset.zero & Europakarte.feld;
    c.drawRect(ganz, Paint()..shader = ui.Gradient.linear(ganz.topLeft, ganz.bottomRight, const [Color(0xFF9CCBCD), Color(0xFF7FB3BC)]));
    // Wellen, wie sie auf alten Karten gestrichelt sind
    final welle = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..strokeCap = StrokeCap.round..color = const Color(0x3BFFFFFF), z = math.Random(7);
    for (var i = 0; i < 260; i++) {
      final p = Offset(z.nextDouble() * 1000, z.nextDouble() * 880);
      c.drawPath(Path()..moveTo(p.dx, p.dy)..relativeQuadraticBezierTo(4, -4, 8, 0)..relativeQuadraticBezierTo(4, 4, 8, 0), welle);
    }
    final land = Path();
    for (final l in vorrat.land) {
      land.addPolygon([for (var i = 0; i + 1 < l.length; i += 2) Offset(l[i], l[i + 1])], true);
    }
    c
      ..drawPath(land, Paint()..style = PaintingStyle.stroke..strokeWidth = 13..strokeJoin = StrokeJoin.round..color = const Color(0x33E9F5EE))
      ..drawPath(land, Paint()..style = PaintingStyle.stroke..strokeWidth = 6..strokeJoin = StrokeJoin.round..color = const Color(0x44E9F5EE))
      ..drawPath(land.shift(const Offset(2, 3)), Paint()..color = const Color(0x55385C62))
      ..drawPath(land, Paint()..shader = ui.Gradient.linear(const Offset(200, 0), const Offset(700, 880), const [Color(0xFFE9DFB4), Color(0xFFF3E1B0), Color(0xFFEDC98E)], const [0, 0.5, 1]))
      ..drawPath(land, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..strokeJoin = StrokeJoin.round..color = const Color(0xFF94733F));

    Offset ort(String id) => Offset(vorrat.staedte[id]!.x, vorrat.staedte[id]!.y);
    final gleis = Paint()..color = const Color(0xFF5A4632)..strokeWidth = 2.2, schwelle = Paint()..color = const Color(0xFF5A4632)..strokeWidth = 1.4, linie = Paint()..color = const Color(0xFFFFFFFF)..strokeWidth = 2.4..strokeCap = StrokeCap.round;
    for (final (a, b, schiff) in vorrat.netz.strecken) {
      final p = ort(a), q = ort(b), l = (q - p).distance, r = (q - p) / l, n = Offset(-r.dy, r.dx);
      if (schiff) {
        for (var d = 8.0; d < l - 8; d += 9) {
          c.drawLine(p + r * d, p + r * (d + 2.4), linie);
        }
      } else {
        c.drawLine(p, q, gleis);
        for (var d = 9.0; d < l - 6; d += 8) {
          c.drawLine(p + r * d + n * 3, p + r * d - n * 3, schwelle);
        }
      }
    }
    for (final s in vorrat.staedte.values) {
      final p = Offset(s.x, s.y);
      c
        ..drawCircle(p.translate(0.8, 1.6), 7.4, Paint()..color = const Color(0x55000000))
        ..drawCircle(p, 7.4, Paint()..color = Bahn.papier)
        ..drawCircle(p, 5, Paint()..color = Bahn.rot);
    }
    if (neu) {
      _stern(c, Europakarte.nirgend, 12, Bahn.gold);
    }
    if (namen) beschrifte(c, vorrat);
  }

  /// Die Namen aller Städte, nachts hell auf dunkel.
  static void beschrifte(Canvas c, Elsternvorrat vorrat, {Color schrift = Bahn.tinte, Color rand = const Color(0xE6FBF1D6)}) {
    final belegt = <Rect>[for (final s in vorrat.staedte.values) Rect.fromCircle(center: Offset(s.x, s.y), radius: 8)];
    for (final s in vorrat.staedte.values) {
      _name(c, s.name, Offset(s.x, s.y), belegt, schrift, rand);
    }
  }

  static void _stern(Canvas c, Offset m, double r, Color f) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * math.pi / 5, x = i.isEven ? r : r * 0.45, q = m + Offset(math.cos(a), math.sin(a)) * x;
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    c
      ..drawPath(p..close(), Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeJoin = StrokeJoin.round..color = Bahn.tinte)
      ..drawPath(p, Paint()..color = f);
  }

  static void _name(Canvas c, String name, Offset p, List<Rect> belegt, Color farbe, Color saum) {
    TextPainter schrift(Paint? rand) => TextPainter(
      text: TextSpan(text: name, style: MRohSchrift.titel.copyWith(fontSize: 18.5, height: 1, letterSpacing: 0.4, color: rand == null ? farbe : null, foreground: rand)),
      textDirection: TextDirection.ltr,
    )..layout();
    final t = schrift(null), g = t.size;
    final plaetze = [Offset(17, -g.height / 2), Offset(-17 - g.width, -g.height / 2), Offset(-g.width / 2, 15), Offset(-g.width / 2, -15 - g.height), Offset(12, 8), Offset(12, -8 - g.height), Offset(-12 - g.width, 8), Offset(-12 - g.width, -8 - g.height)];
    final o = plaetze.map((x) => p + x).firstWhere((o) => !belegt.any((b) => b.overlaps(o & g)) && (Offset.zero & Europakarte.feld).contains(o) && o.dx + g.width < 1000, orElse: () => p + plaetze.first);
    belegt.add((o & g).inflate(1));
    schrift(Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeJoin = StrokeJoin.round..color = saum).paint(c, o);
    t.paint(c, o);
  }

  @override
  bool shouldRepaint(Kartenmaler alt) => alt.vorrat != vorrat || alt.neu != neu;
}

/// Was sich auf der Karte ändert: die eigene Reise und die Ziele.
class _Reise extends CustomPainter {
  _Reise(this.vorrat, this.hier, this.route, this.ziele, this.gestrichen, this.wahl, this.kraehen);
  final Elsternvorrat vorrat;
  final String? hier, wahl;
  final List<String> route, kraehen;
  final Set<String> ziele, gestrichen;

  Offset _ort(String id) => Offset(vorrat.staedte[id]!.x, vorrat.staedte[id]!.y);

  @override
  void paint(Canvas c, Size s) {
    final faden = Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round..color = Bahn.rot;
    for (var i = 0; i + 1 < route.length; i++) {
      final p = _ort(route[i]), q = _ort(route[i + 1]), m = (p + q) / 2 + Offset(-(q - p).dy, (q - p).dx) * 0.1;
      final weg = Path()..moveTo(p.dx, p.dy)..quadraticBezierTo(m.dx, m.dy, q.dx, q.dy);
      c
        ..drawPath(weg.shift(const Offset(1, 2)), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0x44000000))
        ..drawPath(weg, faden);
    }
    for (final z in ziele) {
      final p = _ort(z), weg = gestrichen.contains(z);
      c.drawCircle(p, 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..color = weg ? const Color(0x887A7A7A) : Bahn.blau);
      if (weg) {
        c
          ..drawLine(p + const Offset(-10, -10), p + const Offset(10, 10), Paint()..strokeWidth = 4..strokeCap = StrokeCap.round..color = Bahn.tinte)
          ..drawLine(p + const Offset(10, -10), p + const Offset(-10, 10), Paint()..strokeWidth = 4..strokeCap = StrokeCap.round..color = Bahn.tinte);
      }
    }
    for (final k in kraehen) {
      c
        ..drawCircle(_ort(k), 9, Paint()..color = Bahn.gold)
        ..drawPath(Path()..moveTo(_ort(k).dx - 4, _ort(k).dy)..relativeLineTo(3, 4)..relativeLineTo(6, -8), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = Bahn.tinte);
    }
    if (wahl case final w?) c.drawCircle(_ort(w), 17, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = Bahn.gold);
    if (hier case final h?) {
      final p = _ort(h);
      c
        ..drawPath(Path()..moveTo(p.dx, p.dy)..cubicTo(p.dx - 26, p.dy - 26, p.dx - 14, p.dy - 48, p.dx, p.dy - 48)..cubicTo(p.dx + 14, p.dy - 48, p.dx + 26, p.dy - 26, p.dx, p.dy)..close(), Paint()..color = Bahn.nacht)
        ..drawCircle(p.translate(0, -31), 8, Paint()..color = Bahn.gold);
    }
  }

  @override
  bool shouldRepaint(_Reise alt) => true;
}
