import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../buehne.dart';
import '../zwischen.dart';

String glasinhalt(L l, Glasinhalt i) => switch (i) { Glasinhalt.knoepfe => l.bunt_glas_knoepfe, Glasinhalt.murmeln => l.bunt_glas_murmeln, Glasinhalt.muttern => l.bunt_glas_muttern, Glasinhalt.bonbons => l.bunt_glas_bonbons };

/// Erst steht das Glas da, dann ist es weg, und man stellt eine Zahl ein.
class Glasfrage extends StatefulWidget {
  const Glasfrage({super.key, required this.glas, required this.onWeg, required this.onAntwort, required this.fertig});
  final Glas glas;

  /// Das Glas ist fort, jetzt wird geschätzt.
  final VoidCallback onWeg;
  final ValueChanged<int> onAntwort;
  final bool fertig;

  @override
  State<Glasfrage> createState() => GlasfrageState();
}

class GlasfrageState extends State<Glasfrage> {
  Timer? _weg;
  bool zeigt = true;
  int zahl = Glas.hoechstens ~/ 2;

  @override
  void initState() {
    super.initState();
    Klang.instanz.spiele('ding_korken', laut: 0.5);
    _weg = Timer(Vorhangwechsel.dauer + const Duration(seconds: Glas.sekunden), () {
      Klang.instanz.spiele('ruettel', laut: 0.6);
      setState(() => zeigt = false);
      widget.onWeg();
    });
  }

  @override
  void dispose() {
    _weg?.cancel();
    super.dispose();
  }

  void _stelle(int n) => setState(() => zahl = n.clamp(0, Glas.hoechstens));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), ruhig = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final h = math.max(180.0, math.min(box.maxHeight, 460.0)), b = math.min(box.maxWidth, h * 0.86);
        return Center(
          child: SizedBox(
            width: math.min(box.maxWidth, 560),
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (!zeigt)
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$zahl', key: const ValueKey('glas-zahl'), style: s.titel.copyWith(fontSize: math.min(120, h * 0.42), height: 1, color: f.akzent)),
                        if (!widget.fertig) ...[
                        const SizedBox(height: MMass.s12),
                        Row(
                          children: [
                            _taste(context, Icons.remove_rounded, l.ohr_weniger, () => _stelle(zahl - 1)),
                            Expanded(child: Slider(value: zahl.toDouble(), max: Glas.hoechstens.toDouble(), onChanged: (x) => _stelle(x.round()))),
                            _taste(context, Icons.add_rounded, l.ohr_mehr, () => _stelle(zahl + 1)),
                          ],
                        ),
                        const SizedBox(height: MMass.s16),
                        MKnopf(key: const ValueKey('glas-gib'), text: l.bunt_glas_gib, icon: Icons.check_rounded, onPressed: () => widget.onAntwort(zahl)),
                        ],
                      ],
                    ),
                  ),
                AnimatedPositioned(
                  duration: ruhig ? Duration.zero : const Duration(milliseconds: 620),
                  curve: Curves.easeInBack,
                  left: zeigt ? (math.min(box.maxWidth, 560) - b) / 2 : -MediaQuery.sizeOf(context).width,
                  top: 0,
                  width: b,
                  height: h,
                  child: Glasbild(widget.glas),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _taste(BuildContext context, IconData zeichen, String wort, VoidCallback auf) => IconButton(tooltip: wort, onPressed: auf, icon: Icon(zeichen, size: 30, color: MFarben.von(context).akzent));
}

/// Das Glas mit allem, was darin liegt. Beim Auflösen steht die Zahl auf dem Schild.
class Glasbild extends StatelessWidget {
  const Glasbild(this.glas, {super.key, this.schild});
  final Glas glas;
  final String? schild;

  @override
  Widget build(BuildContext context) => AlsBild(child: CustomPaint(size: Size.infinite, painter: _Glasmaler(glas, schild)));
}

class _Glasmaler extends CustomPainter {
  const _Glasmaler(this.glas, this.schild);
  final Glas glas;
  final String? schild;

  static const _farben = {
    Glasinhalt.knoepfe: [Color(0xFFD9483B), Color(0xFF2F7F86), Color(0xFFE9B949), Color(0xFFF1E6D0), Color(0xFF5C4B8A), Color(0xFF7DA453)],
    Glasinhalt.murmeln: [Color(0xFF3E8ED0), Color(0xFF4FB286), Color(0xFFE07A3F), Color(0xFFB04A7C), Color(0xFFE5C34C), Color(0xFF7E6BC4)],
    Glasinhalt.muttern: [Color(0xFF9AA3AD), Color(0xFFB9C0C6), Color(0xFF7E868F), Color(0xFFC9A45C)],
    Glasinhalt.bonbons: [Color(0xFFE8505B), Color(0xFFF6C54C), Color(0xFF58B4AE), Color(0xFFF3F0E7), Color(0xFFF08A5D)],
  };

  @override
  void paint(Canvas c, Size s) {
    final w = math.Random(glas.saat ^ 0x55), b = s.width, h = s.height;
    final innen = Rect.fromLTRB(b * 0.12, h * 0.17, b * 0.88, h * 0.94), glasform = RRect.fromRectAndCorners(innen, topLeft: Radius.circular(b * 0.12), topRight: Radius.circular(b * 0.12), bottomLeft: Radius.circular(b * 0.09), bottomRight: Radius.circular(b * 0.09));
    // Schatten auf dem Tisch, Rückwand.
    c
      ..drawOval(Rect.fromCenter(center: Offset(b / 2, h * 0.945), width: b * 0.86, height: h * 0.07), Paint()..color = const Color(0x80000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7))
      ..drawRRect(glasform, Paint()..color = const Color(0x30DFF3F2));
    // Dicht gepackt in versetzten Reihen, von unten nach oben. Wie groß ein Stück ist, verrät also nichts über die Zahl.
    final r = b * (0.042 + w.nextDouble() * 0.008), weite = innen.width - r * 1.3;
    final plaetze = <Offset>[];
    for (var reihe = 0; plaetze.length < glas.zahl; reihe++) {
      final y = innen.bottom - r * 1.25 - reihe * r * 1.36, versatz = reihe.isOdd ? r * 0.82 : 0.0;
      final diese = <Offset>[for (var x = innen.left + r * 1.2 + versatz; x < innen.left + r * 0.7 + weite; x += r * 1.66) Offset(x, y)]..shuffle(w);
      plaetze.addAll(diese.take(glas.zahl - plaetze.length));
    }
    c
      ..save()
      ..clipRRect(glasform);
    for (final p in plaetze..shuffle(w)) {
      final o = p + Offset((w.nextDouble() - 0.5) * r * 0.42, (w.nextDouble() - 0.5) * r * 0.42), farben = _farben[glas.inhalt]!;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w.nextDouble() * math.pi * 2);
      _stueck(c, r, farben[w.nextInt(farben.length)]);
      c.restore();
    }
    c.restore();
    // Das Glas davor: Kanten, Lichtstreifen, Deckel.
    c
      ..drawRRect(glasform, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.topRight, const [Color(0x59FFFFFF), Color(0x00FFFFFF), Color(0x00FFFFFF), Color(0x40FFFFFF)], const [0, 0.16, 0.86, 1]))
      ..drawRRect(
        glasform,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = b * 0.014
          ..color = const Color(0xA6E9F7F5),
      )
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(innen.left + b * 0.06, innen.top + h * 0.07, b * 0.035, innen.height * 0.62), Radius.circular(b * 0.02)), Paint()..color = const Color(0x73FFFFFF));
    final hals = Rect.fromLTRB(b * 0.2, h * 0.1, b * 0.8, h * 0.19), deckel = RRect.fromRectAndRadius(Rect.fromLTRB(b * 0.17, h * 0.03, b * 0.83, h * 0.13), Radius.circular(b * 0.02));
    c
      ..drawRect(hals, Paint()..color = const Color(0x4DDFF3F2))
      ..drawRRect(deckel, Paint()..shader = ui.Gradient.linear(deckel.outerRect.centerLeft, deckel.outerRect.centerRight, const [Color(0xFF7D5A1F), Color(0xFFF2CF7B), Color(0xFFC79539), Color(0xFF7D5A1F)], const [0, 0.35, 0.7, 1]));
    for (var x = deckel.left + b * 0.02; x < deckel.right; x += b * 0.024) {
      c.drawLine(Offset(x, h * 0.055), Offset(x, h * 0.12), Paint()..color = const Color(0x4D3A2608)..strokeWidth = 1.2);
    }
    if (schild case final wort?) {
      final z = Rect.fromCenter(center: Offset(b / 2, h * 0.58), width: b * 0.46, height: b * 0.27);
      final t = TextPainter(text: TextSpan(text: wort, style: MRohSchrift.titel.copyWith(fontSize: b * 0.2, height: 1, color: MDruck.tinte)), textDirection: TextDirection.ltr)..layout();
      c
        ..drawRect(z.shift(const Offset(0, 3)), Paint()..color = const Color(0x66000000))
        ..drawRect(z, Paint()..color = MDruck.karteikarte)
        ..drawRect(
          z.deflate(b * 0.013),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = MDruck.rot,
        );
      t
        ..paint(c, z.center - Offset(t.width / 2, t.height / 2))
        ..dispose();
    }
  }

  void _stueck(Canvas c, double r, Color farbe) {
    final tief = Color.lerp(farbe, Colors.black, 0.42)!, hell = Color.lerp(farbe, Colors.white, 0.5)!;
    c.drawCircle(Offset(0, r * 0.1), r, Paint()..color = const Color(0x4D000000));
    switch (glas.inhalt) {
      case Glasinhalt.knoepfe:
        c
          ..drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.3, -r * 0.3), r * 1.5, [hell, farbe, tief], const [0, 0.45, 1]))
          ..drawCircle(Offset.zero, r * 0.7, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.1..color = tief.withValues(alpha: 0.55));
        for (final (x, y) in const [(-1, -1), (1, -1), (-1, 1), (1, 1)]) {
          c.drawCircle(Offset(x * r * 0.24, y * r * 0.24), r * 0.11, Paint()..color = const Color(0xCC1B1210));
        }
      case Glasinhalt.murmeln:
        c
          ..drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.3, -r * 0.35), r * 1.5, [hell, farbe, tief], const [0, 0.4, 1]))
          ..drawPath(
            Path()
              ..moveTo(-r * 0.7, r * 0.3)
              ..quadraticBezierTo(0, -r * 0.7, r * 0.72, r * 0.1)
              ..quadraticBezierTo(0, r * 0.1, -r * 0.7, r * 0.3),
            Paint()..color = const Color(0x8CFFFFFF),
          )
          ..drawCircle(Offset(-r * 0.36, -r * 0.4), r * 0.17, Paint()..color = const Color(0xD9FFFFFF));
      case Glasinhalt.muttern:
        final sechs = Path()..addPolygon([for (var i = 0; i < 6; i++) Offset(math.cos(i * math.pi / 3), math.sin(i * math.pi / 3)) * r], true);
        c
          ..drawPath(sechs, Paint()..shader = ui.Gradient.linear(Offset(-r, -r), Offset(r, r), [hell, farbe, tief], const [0, 0.5, 1]))
          ..drawCircle(Offset.zero, r * 0.5, Paint()..color = const Color(0xFF241B18))
          ..drawCircle(Offset.zero, r * 0.5, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.12..color = hell.withValues(alpha: 0.7));
      case Glasinhalt.bonbons:
        for (final x in const [-1.0, 1.0]) {
          c.drawPath(Path()..addPolygon([Offset(x * r * 0.62, 0), Offset(x * r * 1.16, -r * 0.42), Offset(x * r * 1.16, r * 0.42)], true), Paint()..color = hell);
        }
        final koerper = Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 1.24);
        c
          ..drawOval(koerper, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.2, -r * 0.3), r * 1.2, [hell, farbe, tief], const [0, 0.5, 1]))
          ..save()
          ..clipPath(Path()..addOval(koerper));
        for (var i = -1; i < 2; i++) {
          c.drawLine(Offset(i * r * 0.5 - r * 0.2, -r), Offset(i * r * 0.5 + r * 0.2, r), Paint()..color = const Color(0x66FFFFFF)..strokeWidth = r * 0.14);
        }
        c.restore();
    }
  }

  @override
  bool shouldRepaint(_Glasmaler alt) => alt.glas.saat != glas.saat || alt.schild != schild;
}
