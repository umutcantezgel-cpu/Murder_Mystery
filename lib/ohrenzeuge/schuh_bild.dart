import 'package:flutter/material.dart';

import 'band.dart';

/// Ein Schuh auf Poldis Regal, von der Seite gesehen, in der Farbe seiner Besitzerin.
class SchuhBild extends StatelessWidget {
  const SchuhBild(this.schuh, {super.key, this.breite = 84, this.matt = false});
  final Schuhwerk schuh;
  final double breite;

  /// Nur als Umriss, solange niemand weiß, wem er gehört.
  final bool matt;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: SizedBox(width: breite, height: breite * 0.72, child: CustomPaint(painter: _SchuhMaler(schuh, matt))));
}

class _SchuhMaler extends CustomPainter {
  _SchuhMaler(this.schuh, this.matt);
  final Schuhwerk schuh;
  final bool matt;

  // Gezeichnet auf 100 mal 72, die Spitze zeigt nach rechts, der Boden liegt bei 64.
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 72);
    final c = matt ? const Color(0xFF6E6A78) : schuh.farbe;
    canvas.drawOval(const Rect.fromLTRB(8, 61, 95, 69), Paint()..color = const Color(0x66000000));
    if (schuh.zweiter == 'stock') _stock(canvas, matt);
    if (schuh.zweiter == 'taststock') {
      canvas
        ..drawLine(const Offset(93, 63), const Offset(60, 3), _s(matt ? const Color(0xFF8A8594) : const Color(0xFFF7F2E8), 3.4))
        ..drawLine(const Offset(93, 63), const Offset(88.6, 55), _s(const Color(0xFFB3261E), 3.6));
    }
    if (schuh.zweiter case final z? when !istStock(z)) {
      canvas
        ..save()
        ..translate(-7, -5)
        ..scale(0.9);
      _male(canvas, z, z == 'gang_holz' && schuh.klang == 'gang_stiefel' ? 'bein' : null, Color.lerp(c, const Color(0xFF9A7650), 0.7)!);
      canvas.restore();
    }
    _male(canvas, schuh.klang, null, c);
  }

  static Paint _p(Color c) => Paint()..color = c;
  static Paint _s(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _stock(Canvas canvas, bool matt) {
    final p = Path()
      ..moveTo(88, 64)
      ..lineTo(80, 12)
      ..quadraticBezierTo(78, 2, 70, 4)
      ..quadraticBezierTo(64, 6, 66, 13);
    canvas
      ..drawPath(p, _s(matt ? const Color(0xFF55515E) : const Color(0xFF6B4426), 4))
      ..drawPath(p.shift(const Offset(-0.8, 0)), _s(const Color(0x44FFFFFF), 1));
  }

  void _male(Canvas canvas, String art, String? wie, Color c) {
    final dunkel = Color.lerp(c, Colors.black, 0.42)!, hell = Color.lerp(c, Colors.white, 0.4)!;
    const sohle = Color(0xFF1B1418), glanz = Color(0x66FFFFFF);
    if (wie == 'bein') {
      // Ein Holzbein, unten mit einem Gummi.
      final p = Path()
        ..moveTo(24, 0)
        ..lineTo(44, 0)
        ..lineTo(38, 58)
        ..lineTo(30, 58)
        ..close();
      canvas
        ..drawPath(p, _p(c))
        ..drawPath(Path()..addRect(const Rect.fromLTRB(28, 57, 40, 64)), _p(sohle))
        ..drawLine(const Offset(30, 3), const Offset(33, 54), _s(glanz, 1.4));
      return;
    }
    switch (art) {
      case 'gang_absatz':
        final p = Path()
          ..moveTo(9, 22)
          ..quadraticBezierTo(8, 34, 16, 38)
          ..quadraticBezierTo(38, 38, 54, 54)
          ..quadraticBezierTo(70, 64, 93, 62)
          ..quadraticBezierTo(96, 56, 82, 50)
          ..quadraticBezierTo(62, 45, 50, 32)
          ..quadraticBezierTo(38, 38, 22, 28)
          ..quadraticBezierTo(16, 20, 9, 22)
          ..close();
        canvas
          ..drawPath(Path()..addPolygon(const [Offset(9, 30), Offset(19, 38), Offset(14, 64), Offset(10, 64)], true), _p(dunkel))
          ..drawPath(p, _p(c))
          ..drawPath(Path()
            ..moveTo(18, 39)
            ..quadraticBezierTo(38, 40, 54, 56)
            ..quadraticBezierTo(70, 66, 93, 63), _s(sohle, 2))
          ..drawPath(Path()
            ..moveTo(60, 47)
            ..quadraticBezierTo(70, 52, 84, 55), _s(glanz, 2));
      case 'gang_stiefel' || 'gang_sporn' || 'gang_gummi' || 'gang_nagel':
        final hoch = art == 'gang_nagel' ? 20.0 : 2.0;
        final p = Path()
          ..moveTo(18, hoch)
          ..lineTo(48, hoch + 1)
          ..quadraticBezierTo(47, 30, 52, 38)
          ..quadraticBezierTo(66, 42, 84, 46)
          ..quadraticBezierTo(94, 50, 92, 60)
          ..lineTo(16, 60)
          ..quadraticBezierTo(20, 34, 18, hoch)
          ..close();
        canvas
          ..drawPath(p, _p(c))
          ..drawPath(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(14, 58, 94, 65), topRight: const Radius.circular(3), bottomRight: const Radius.circular(4), bottomLeft: const Radius.circular(2))), _p(art == 'gang_gummi' ? const Color(0xFFE8DFC8) : sohle))
          ..drawLine(Offset(24, hoch + 5), const Offset(25, 50), _s(glanz, 2.4));
        if (art == 'gang_gummi') canvas.drawRect(Rect.fromLTRB(18, hoch, 48, hoch + 5), _p(hell));
        if (art == 'gang_stiefel') {
          canvas
            ..drawLine(const Offset(20, 12), const Offset(47, 12), _s(dunkel, 2.4))
            ..drawLine(const Offset(21, 40), const Offset(52, 40), _s(dunkel, 1.6));
        }
        if (art == 'gang_nagel') {
          for (var i = 0; i < 4; i++) {
            canvas.drawLine(Offset(40, 26.0 + 5 * i), Offset(52 + 2.0 * i, 29.0 + 4 * i), _s(const Color(0xFFE9D9A8), 1.7));
          }
          for (var x = 20.0; x < 92; x += 9) {
            canvas.drawCircle(Offset(x, 65.5), 1.7, _p(const Color(0xFFD8DCE4)));
          }
        }
        if (art == 'gang_sporn') {
          for (final y in const [14.0, 28.0]) {
            canvas
              ..drawLine(Offset(19, y), Offset(48, y), _s(dunkel, 3))
              ..drawRect(Rect.fromLTWH(38, y - 3.5, 7, 7), _s(const Color(0xFFE7C66A), 1.8));
          }
          canvas
            ..drawLine(const Offset(16, 50), const Offset(5, 50), _s(const Color(0xFFE7C66A), 2.4))
            ..drawCircle(const Offset(4, 50), 3.4, _s(const Color(0xFFE7C66A), 1.8));
        }
      case 'gang_schlappen':
        final p = Path()
          ..moveTo(40, 58)
          ..quadraticBezierTo(42, 34, 62, 36)
          ..quadraticBezierTo(92, 40, 94, 58)
          ..close();
        canvas
          ..drawPath(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(8, 56, 95, 65), const Radius.circular(5))), _p(const Color(0xFFE6D6B8)))
          ..drawPath(p, _p(c))
          ..drawPath(Path()
            ..moveTo(42, 50)
            ..quadraticBezierTo(46, 38, 62, 38), _s(hell, 3))
          ..drawCircle(const Offset(62, 36), 6.5, _p(hell))
          ..drawCircle(const Offset(60, 34), 2, _p(glanz));
      case 'gang_holz':
        final p = Path()
          ..moveTo(10, 40)
          ..quadraticBezierTo(8, 62, 20, 62)
          ..lineTo(84, 62)
          ..quadraticBezierTo(97, 60, 98, 42)
          ..quadraticBezierTo(90, 50, 80, 42)
          ..quadraticBezierTo(66, 28, 46, 38)
          ..quadraticBezierTo(28, 46, 22, 38)
          ..quadraticBezierTo(16, 34, 10, 40)
          ..close();
        canvas
          ..drawPath(p, _p(c))
          ..drawPath(Path()..addPolygon(const [Offset(16, 61), Offset(34, 61), Offset(31, 66), Offset(18, 66)], true), _p(dunkel))
          ..drawPath(Path()
            ..moveTo(48, 40)
            ..quadraticBezierTo(66, 32, 80, 46), _s(hell, 2.2))
          ..drawLine(const Offset(26, 54), const Offset(80, 55), _s(dunkel, 1.2));
      case 'gang_schlurf' || 'gang_leder' || 'schritt_teppich':
        final p = Path()
          ..moveTo(14, 32)
          ..quadraticBezierTo(10, 48, 13, 58)
          ..lineTo(93, 58)
          ..quadraticBezierTo(96, 48, 78, 44)
          ..quadraticBezierTo(60, 40, 48, 30)
          ..quadraticBezierTo(34, 38, 14, 32)
          ..close();
        canvas
          ..drawPath(p, _p(c))
          ..drawRect(const Rect.fromLTRB(11, 57, 94, 61), _p(sohle))
          ..drawRect(const Rect.fromLTRB(11, 60, 34, 65), _p(sohle));
        if (art == 'gang_leder') {
          canvas
            ..drawPath(Path()
              ..moveTo(70, 43)
              ..quadraticBezierTo(66, 50, 70, 57), _s(dunkel, 1.6))
            ..drawPath(Path()
              ..moveTo(76, 47)
              ..quadraticBezierTo(84, 48, 90, 53), _s(glanz, 2.6));
          for (var i = 0; i < 3; i++) {
            canvas.drawLine(Offset(48 + 5.0 * i, 34 + 3.0 * i), Offset(44 + 6.0 * i, 40 + 2.6 * i), _s(hell, 1.6));
          }
        } else {
          canvas
            ..drawRect(const Rect.fromLTRB(46, 36, 62, 42), _p(hell))
            ..drawLine(const Offset(80, 60), const Offset(94, 62), _s(const Color(0xFFB8A88C), 1.4));
        }
      case 'gang_sandale':
        canvas
          ..drawPath(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(9, 57, 95, 65), const Radius.circular(4))), _p(const Color(0xFF6B4A2C)))
          ..drawPath(Path()
            ..moveTo(14, 57)
            ..quadraticBezierTo(10, 38, 18, 28)
            ..quadraticBezierTo(32, 36, 46, 30), _s(c, 5.5))
          ..drawPath(Path()
            ..moveTo(62, 58)
            ..quadraticBezierTo(66, 38, 80, 42)
            ..quadraticBezierTo(88, 48, 86, 58), _s(c, 6))
          ..drawLine(const Offset(44, 31), const Offset(72, 42), _s(c, 5))
          ..drawRect(const Rect.fromLTWH(38, 27, 7, 7), _s(const Color(0xFFEBD48A), 1.8));
      case 'gang_barfuss':
        final p = Path()
          ..moveTo(20, 10)
          ..lineTo(42, 10)
          ..quadraticBezierTo(42, 32, 54, 40)
          ..quadraticBezierTo(72, 46, 86, 52)
          ..quadraticBezierTo(94, 57, 88, 63)
          ..lineTo(56, 63)
          ..quadraticBezierTo(44, 56, 34, 63)
          ..lineTo(18, 63)
          ..quadraticBezierTo(12, 54, 18, 40)
          ..close();
        canvas
          ..drawPath(p, _p(c))
          ..drawPath(Path()
            ..moveTo(78, 52)
            ..quadraticBezierTo(76, 56, 78, 60), _s(dunkel, 1.4))
          ..drawLine(const Offset(24, 14), const Offset(24, 40), _s(glanz, 2));
      case 'gang_socke':
        final p = Path()
          ..moveTo(22, 6)
          ..lineTo(46, 6)
          ..quadraticBezierTo(46, 32, 56, 40)
          ..quadraticBezierTo(74, 44, 88, 48)
          ..quadraticBezierTo(97, 56, 88, 63)
          ..lineTo(26, 63)
          ..quadraticBezierTo(14, 58, 20, 42)
          ..close();
        canvas
          ..drawPath(p, _p(c))
          ..drawRect(const Rect.fromLTRB(21, 6, 47, 14), _p(hell))
          ..drawLine(const Offset(22, 22), const Offset(47, 22), _s(hell, 3))
          ..drawLine(const Offset(21, 30), const Offset(49, 30), _s(hell, 3))
          ..drawCircle(const Offset(86, 53), 3.4, _p(const Color(0xFFE9B996)));
      case 'gang_pfote':
        for (final (dx, dy) in const [(0.0, 0.0), (36.0, -14.0)]) {
          canvas.drawOval(Rect.fromCenter(center: Offset(34 + dx, 52 + dy), width: 21, height: 17), _p(c));
          for (final (x, y) in const [(-12.0, -11.0), (-4.5, -17.0), (4.5, -17.0), (12.0, -11.0)]) {
            canvas.drawOval(Rect.fromCenter(center: Offset(34 + dx + x, 52 + dy + y), width: 7, height: 9.5), _p(c));
          }
        }
      case 'gang_ross' || 'gang_huf':
        // Ein Hufeisen, die Öffnung nach unten.
        final p = Path()
          ..moveTo(33, 62)
          ..cubicTo(18, 34, 28, 10, 50, 10)
          ..cubicTo(72, 10, 82, 34, 67, 62);
        canvas
          ..drawPath(p, _s(dunkel, 15))
          ..drawPath(p, _s(c, 11));
        for (final (x, y) in const [(29.0, 48.0), (27.5, 34.0), (35.0, 19.0), (65.0, 19.0), (72.5, 34.0), (71.0, 48.0)]) {
          canvas.drawCircle(Offset(x, y), 1.9, _p(sohle));
        }
      case 'gang_rad':
        final m = _s(c, 5);
        canvas
          ..drawCircle(const Offset(50, 40), 23, m)
          ..drawCircle(const Offset(50, 40), 4, _p(hell));
        for (var i = 0; i < 6; i++) {
          final d = Offset.fromDirection(i * 1.0472, 21);
          canvas.drawLine(const Offset(50, 40), const Offset(50, 40) + d, _s(dunkel, 2.4));
        }
      default:
        canvas.drawOval(const Rect.fromLTRB(12, 40, 92, 64), _p(c));
    }
  }

  @override
  bool shouldRepaint(_SchuhMaler alt) => alt.schuh != schuh || alt.matt != matt;
}
