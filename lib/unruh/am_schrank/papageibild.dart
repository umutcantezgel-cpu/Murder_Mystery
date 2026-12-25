import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../bild/holz.dart';

/// Ein Papagei aus Blech auf seiner Stange, mit einem Schlüssel zum Aufziehen im Rücken.
class Papageibild extends StatelessWidget {
  const Papageibild({super.key});
  @override
  Widget build(BuildContext context) => const ExcludeSemantics(child: AlsBild(child: CustomPaint(painter: _Papagei(), child: SizedBox.expand())));
}

class _Papagei extends CustomPainter {
  const _Papagei();

  @override
  void paint(Canvas c, Size g) {
    final s = math.min(g.width, g.height), o = Offset((g.width - s) / 2, g.height - s);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(s);
    Paint blech(Color f, Rect r) => Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [Color.lerp(f, Colors.white, 0.4)!, f, Color.lerp(f, Colors.black, 0.4)!], const [0, 0.45, 1]);
    final rahmen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.014
      ..color = const Color(0xFF2A170B);
    // Bügel und Stange.
    c
      ..drawArc(const Rect.fromLTRB(0.1, 0.02, 0.9, 1.3), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.022..color = Holz.messing)
      ..drawLine(const Offset(0.1, 0.8), const Offset(0.9, 0.8), Paint()..color = Holz.messingTief..strokeWidth = 0.05..strokeCap = StrokeCap.round)
      ..drawLine(const Offset(0.1, 0.79), const Offset(0.9, 0.79), Paint()..color = Holz.messingHell..strokeWidth = 0.014..strokeCap = StrokeCap.round);
    // Schwanz.
    for (final (x, f) in const [(0.36, Color(0xFF2F74BF)), (0.42, Color(0xFFE9B93B)), (0.48, Color(0xFFC8382E))]) {
      final feder = Path()
        ..moveTo(x, 0.68)
        ..quadraticBezierTo(x - 0.1, 0.86, x - 0.12, 0.99)
        ..quadraticBezierTo(x + 0.04, 0.93, x + 0.08, 0.7)
        ..close();
      c
        ..drawPath(feder, blech(f, feder.getBounds()))
        ..drawPath(feder, rahmen);
    }
    // Leib, Kopf, Flügel.
    final leib = Path()
      ..moveTo(0.52, 0.2)
      ..cubicTo(0.26, 0.24, 0.24, 0.6, 0.42, 0.8)
      ..cubicTo(0.66, 0.84, 0.78, 0.58, 0.68, 0.34)
      ..close();
    c
      ..drawPath(leib, blech(const Color(0xFF3F9158), leib.getBounds()))
      ..drawPath(leib, rahmen);
    const kopf = Rect.fromLTRB(0.42, 0.08, 0.76, 0.42);
    c
      ..drawOval(kopf, blech(const Color(0xFFC8382E), kopf))
      ..drawOval(kopf, rahmen);
    for (final (w, l) in const [(-2.2, 0.12), (-1.9, 0.16), (-1.55, 0.13)]) {
      final a = const Offset(0.55, 0.13), e = a + Offset.fromDirection(w, l);
      c.drawLine(a, e, Paint()..color = const Color(0xFFE9B93B)..strokeWidth = 0.035..strokeCap = StrokeCap.round);
    }
    final fluegel = Path()
      ..moveTo(0.4, 0.38)
      ..cubicTo(0.24, 0.48, 0.28, 0.72, 0.4, 0.84)
      ..cubicTo(0.56, 0.74, 0.6, 0.5, 0.4, 0.38)
      ..close();
    c
      ..drawPath(fluegel, blech(const Color(0xFF2F74BF), fluegel.getBounds()))
      ..drawPath(fluegel, rahmen);
    for (final y in const [0.52, 0.62, 0.72]) {
      c.drawArc(Rect.fromCenter(center: Offset(0.42, y), width: 0.17, height: 0.12), 0.3, 2.5, false, rahmen);
    }
    // Auge und Schnabel.
    final schnabel = Path()
      ..moveTo(0.7, 0.18)
      ..quadraticBezierTo(0.92, 0.2, 0.8, 0.4)
      ..quadraticBezierTo(0.76, 0.3, 0.68, 0.3)
      ..close();
    c
      ..drawPath(schnabel, blech(const Color(0xFFE2A53C), schnabel.getBounds()))
      ..drawPath(schnabel, rahmen)
      ..drawCircle(const Offset(0.6, 0.22), 0.055, Paint()..color = Holz.bein)
      ..drawCircle(const Offset(0.61, 0.22), 0.026, Paint()..color = const Color(0xFF1B1009));
    // Krallen und Nieten, und der Schlüssel im Rücken.
    for (final x in const [0.48, 0.58]) {
      c.drawLine(Offset(x, 0.76), Offset(x, 0.84), Paint()..color = const Color(0xFF6B5432)..strokeWidth = 0.03..strokeCap = StrokeCap.round);
    }
    for (final (x, y) in const [(0.6, 0.48), (0.63, 0.58), (0.58, 0.69)]) {
      c.drawCircle(Offset(x, y), 0.013, Paint()..color = Holz.messingHell);
    }
    c
      ..drawLine(const Offset(0.31, 0.5), const Offset(0.17, 0.46), Paint()..color = Holz.messing..strokeWidth = 0.03)
      ..drawCircle(const Offset(0.13, 0.39), 0.045, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.026..color = Holz.messing)
      ..drawCircle(const Offset(0.13, 0.52), 0.045, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.026..color = Holz.messing)
      ..restore();
  }

  @override
  bool shouldRepaint(_Papagei alt) => false;
}

/// Eine Sprechblase, deren Spitze nach links zum Papagei zeigt.
class Sprechblase extends CustomPainter {
  const Sprechblase();
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(14, 2, s.width - 2, s.height - 4), const Radius.circular(16)))
      ..addPolygon([Offset(16, s.height * 0.3), Offset(0, s.height * 0.36), Offset(16, s.height * 0.5)], true);
    c
      ..drawPath(p.shift(const Offset(0, 3)), Paint()..color = const Color(0x66000000))
      ..drawPath(p, Paint()..color = MDruck.karteikarte);
  }

  @override
  bool shouldRepaint(Sprechblase alt) => false;
}
