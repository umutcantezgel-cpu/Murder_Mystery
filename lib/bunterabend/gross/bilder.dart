import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../ui/als_bild.dart';
import '../nummern/applaus.dart' show Klatschbild;

/// Philomenas volles Glas unter einem Tuch. Wer zählen will, muss auf das eigene Handy schauen.
class VerhuelltesGlas extends StatelessWidget {
  const VerhuelltesGlas({super.key});
  @override
  Widget build(BuildContext context) => const AlsBild(child: CustomPaint(size: Size.infinite, painter: _Tuchmaler()));
}

class _Tuchmaler extends CustomPainter {
  const _Tuchmaler();

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, h = s.height;
    c.drawOval(Rect.fromCenter(center: Offset(b / 2, h * 0.94), width: b * 0.96, height: h * 0.09), Paint()..color = const Color(0x80000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    // Unten schaut noch ein Streifen Glas hervor.
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(b * 0.16, h * 0.6, b * 0.84, h * 0.93), Radius.circular(b * 0.07)), Paint()..color = const Color(0xFFBFD9DA));
    final tuch = Path()
      ..moveTo(b * 0.27, h * 0.075)
      ..quadraticBezierTo(b * 0.5, h * 0.03, b * 0.73, h * 0.075)
      ..quadraticBezierTo(b * 0.84, h * 0.11, b * 0.86, h * 0.24)
      ..lineTo(b * 0.95, h * 0.84);
    // Der Saum fällt in Bögen.
    const boegen = 7;
    for (var i = 0; i < boegen; i++) {
      final x1 = b * (0.95 - 0.9 * (i + 1) / boegen), xm = b * (0.95 - 0.9 * (i + 0.5) / boegen);
      tuch.quadraticBezierTo(xm, h * (i.isEven ? 0.915 : 0.885), x1, h * (0.835 + 0.02 * (i % 3)));
    }
    tuch
      ..lineTo(b * 0.14, h * 0.24)
      ..quadraticBezierTo(b * 0.16, h * 0.11, b * 0.27, h * 0.075)
      ..close();
    c
      ..drawPath(tuch, Paint()..shader = ui.Gradient.linear(Offset(b * 0.05, 0), Offset(b * 0.95, 0), const [Color(0xFF6E1F4F), Color(0xFFB23C80), Color(0xFF8D2A66), Color(0xFF5A1740)], const [0, 0.32, 0.7, 1]))
      ..save()
      ..clipPath(tuch);
    for (var i = 0; i < 9; i++) {
      final oben = b * (0.24 + 0.52 * i / 8), unten = b * (0.06 + 0.88 * i / 8);
      c.drawPath(
        Path()
          ..moveTo(oben, h * 0.12)
          ..cubicTo(oben + (unten - oben) * 0.2, h * 0.35, unten, h * 0.5, unten + b * 0.01, h * 0.93),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = b * (i.isEven ? 0.03 : 0.014)
          ..color = i.isEven ? const Color(0x33000000) : const Color(0x2EFFFFFF),
      );
    }
    // Goldene Sterne im Stoff.
    final w = math.Random(9);
    for (var i = 0; i < 26; i++) {
      _stern(c, Offset(b * (0.12 + 0.76 * w.nextDouble()), h * (0.14 + 0.68 * w.nextDouble())), b * (0.012 + 0.012 * w.nextDouble()));
    }
    c
      ..restore()
      ..drawPath(
        tuch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = b * 0.012
          ..color = const Color(0xFFE2B34B),
      );
    final tp = TextPainter(text: TextSpan(text: '?', style: TextStyle(fontFamily: 'Limelight', fontSize: h * 0.34, color: const Color(0xFFF6D88A))), textDirection: TextDirection.ltr)..layout();
    tp
      ..paint(c, Offset((b - tp.width) / 2, h * 0.5 - tp.height / 2))
      ..dispose();
  }

  void _stern(Canvas c, Offset m, double r) {
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4, q = i.isEven ? r : r * 0.34, o = m + Offset(math.sin(w), -math.cos(w)) * q;
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    c.drawPath(p..close(), Paint()..color = const Color(0xA6F2CF7B));
  }

  @override
  bool shouldRepaint(_Tuchmaler alt) => false;
}

/// Ein goldenes Monokel an seiner Kette, davor der Stift, mit dem alle ihren Kreis malen.
class Monokelauge extends StatelessWidget {
  const Monokelauge({super.key});
  @override
  Widget build(BuildContext context) => const AlsBild(child: CustomPaint(size: Size.infinite, painter: _Augenmaler()));
}

class _Augenmaler extends CustomPainter {
  const _Augenmaler();

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, h = s.height, m = Offset(b * 0.46, h * 0.42), r = b * 0.31, gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b * 0.042
      ..shader = ui.Gradient.linear(m - Offset(r, r), m + Offset(r, r), const [Color(0xFFFBE7A6), Color(0xFFC8923A), Color(0xFF7B5316)], const [0, 0.55, 1]);
    c
      ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m - Offset(r * 0.3, r * 0.3), r * 1.5, const [Color(0x66E8FAFF), Color(0x1AA9D8E6)]))
      ..drawCircle(m + Offset(b * 0.012, h * 0.018), r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = b * 0.05
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawCircle(m, r, gold);
    // Glanz auf dem Glas.
    final glanz = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = b * 0.022
      ..color = const Color(0xB3FFFFFF);
    c
      ..drawArc(Rect.fromCircle(center: m, radius: r * 0.76), math.pi * 1.08, math.pi * 0.28, false, glanz)
      ..drawArc(Rect.fromCircle(center: m, radius: r * 0.76), math.pi * 1.42, math.pi * 0.06, false, glanz);
    // Die Kette hängt in Gliedern herunter.
    final kette = Path()
      ..moveTo(m.dx + r * 0.78, m.dy + r * 0.72)
      ..cubicTo(b * 0.98, h * 0.72, b * 0.7, h * 0.98, b * 0.32, h * 0.9)
      ..cubicTo(b * 0.12, h * 0.86, b * 0.1, h * 0.96, b * 0.04, h * 0.94);
    for (final stueck in kette.computeMetrics()) {
      for (var i = 0; i * b * 0.03 < stueck.length; i++) {
        final t = stueck.getTangentForOffset(i * b * 0.03)!;
        c
          ..save()
          ..translate(t.position.dx, t.position.dy)
          ..rotate(-t.angle)
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: b * 0.034, height: b * (i.isEven ? 0.02 : 0.009)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = b * 0.0065
              ..color = const Color(0xFFE2B34B),
          )
          ..restore();
      }
    }
    // Ein zittriger Kreis in Kreide, wie ihn alle malen.
    final kreide = Path();
    for (var i = 0; i <= 72; i++) {
      final w = i / 72 * math.pi * 1.93 - 1.2, q = r * (0.56 + 0.035 * math.sin(w * 3) + 0.02 * math.cos(w * 5)), o = m + Offset(math.cos(w), math.sin(w)) * q;
      i == 0 ? kreide.moveTo(o.dx, o.dy) : kreide.lineTo(o.dx, o.dy);
    }
    c.drawPath(
      kreide,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = b * 0.016
        ..color = const Color(0xE6FFF4DC),
    );
  }

  @override
  bool shouldRepaint(_Augenmaler alt) => false;
}

/// Zwei Handschuhe, die gleich klatschen, im Lichtkegel.
class Klatschbuehne extends StatelessWidget {
  const Klatschbuehne({super.key, required this.hoehe});
  final double hoehe;

  @override
  Widget build(BuildContext context) => Center(child: SizedBox.square(dimension: hoehe, child: const Klatschbild()));
}
