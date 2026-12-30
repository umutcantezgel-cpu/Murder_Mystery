import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'teile.dart';

/// Eine Elster, die auf etwas sitzt. Null, null liegt zwischen ihren Füßen, sie ist etwa hundert hoch und schaut nach rechts.
void maleElster(Canvas c, {bool muetze = false, double schnabel = 0}) {
  final schwarz = Paint()..color = const Color(0xFF14172A), weiss = Paint()..color = const Color(0xFFF7F3E8), blau = Paint()..color = const Color(0xFF3568B8), gruen = Paint()..color = const Color(0xFF1F6F66);
  c
    // Der lange Schwanz
    ..drawPath(Path()..moveTo(-26, -34)..quadraticBezierTo(-62, -14, -96, 26)..lineTo(-82, 32)..quadraticBezierTo(-46, 4, -12, -20)..close(), schwarz)
    ..drawPath(Path()..moveTo(-34, -26)..quadraticBezierTo(-60, -6, -86, 26)..lineTo(-81, 28)..quadraticBezierTo(-50, 0, -24, -20)..close(), gruen)
    // Beine
    ..drawPath(Path()..moveTo(-3, -16)..lineTo(-6, 0)..moveTo(9, -16)..lineTo(8, 0)..moveTo(-13, 0)..lineTo(2, 0)..moveTo(2, 0)..lineTo(16, 0), Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..strokeCap = StrokeCap.round..color = const Color(0xFF2A2438))
    // Rumpf, Kopf und weißer Bauch
    ..drawPath(Path()..moveTo(-30, -30)..cubicTo(-34, -58, -8, -76, 10, -80)..cubicTo(14, -98, 40, -98, 42, -78)..cubicTo(42, -62, 34, -56, 30, -44)..cubicTo(26, -20, 4, -8, -10, -14)..cubicTo(-20, -16, -28, -20, -30, -30)..close(), schwarz)
    ..drawPath(Path()..moveTo(27, -52)..cubicTo(28, -28, 10, -10, -8, -13)..cubicTo(-14, -14, -8, -34, 4, -44)..cubicTo(12, -50, 20, -54, 27, -52)..close(), weiss)
    // Flügel mit weißer Schulter und blauem Schimmer
    ..drawPath(Path()..moveTo(-2, -66)..cubicTo(14, -56, 6, -36, -12, -28)..cubicTo(-26, -22, -44, -20, -54, -12)..cubicTo(-46, -34, -28, -62, -2, -66)..close(), Paint()..color = const Color(0xFF1C2038))
    ..drawPath(Path()..moveTo(-4, -63)..cubicTo(8, -56, 2, -46, -10, -42)..cubicTo(-20, -44, -16, -58, -4, -63)..close(), weiss)
    ..drawPath(Path()..moveTo(-12, -38)..cubicTo(-22, -28, -40, -24, -52, -13)..cubicTo(-44, -30, -28, -40, -12, -38)..close(), blau)
    // Schnabel und Auge
    ..drawPath(Path()..moveTo(40, -84)..quadraticBezierTo(56, -84, 64, -77 - schnabel)..quadraticBezierTo(52, -77, 40, -76)..close(), Paint()..color = const Color(0xFF2B2B3A))
    ..drawPath(Path()..moveTo(40, -77)..quadraticBezierTo(52, -76, 62, -75 + schnabel)..quadraticBezierTo(50, -70, 39, -71)..close(), Paint()..color = const Color(0xFF3B3B4C))
    ..drawCircle(const Offset(30, -82), 4.4, weiss)
    ..drawCircle(const Offset(31, -82), 2.8, Paint()..color = const Color(0xFF14172A))
    ..drawCircle(const Offset(32, -83.2), 0.9, weiss);
  if (muetze) {
    c
      ..save()
      ..translate(26, -92)
      ..rotate(-0.12)
      ..drawPath(Path()..moveTo(-20, 0)..quadraticBezierTo(-26, -20, 0, -21)..quadraticBezierTo(26, -20, 20, 0)..close(), Paint()..color = Bahn.rot)
      ..drawRect(const Rect.fromLTWH(-18, -6, 36, 8), Paint()..color = const Color(0xFF14172A))
      ..drawPath(Path()..moveTo(2, 1)..quadraticBezierTo(24, -1, 31, 8)..quadraticBezierTo(16, 6, 2, 4)..close(), Paint()..color = const Color(0xFF14172A))
      ..drawCircle(const Offset(4, -10), 4, Paint()..color = Bahn.gold)
      ..restore();
  }
}

/// Ein Koffer von vorn, von [r] eingerahmt.
void maleKoffer(Canvas c, Rect r, Color f, {List<Color> kleber = const []}) {
  final dunkel = Color.lerp(f, const Color(0xFF000000), 0.35)!;
  c
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: r.topCenter.translate(0, -3), width: r.width * 0.26, height: 12), const Radius.circular(5)), Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = dunkel)
    ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(7)), Paint()..color = f)
    ..drawRect(Rect.fromLTWH(r.left, r.top + r.height * 0.32, r.width, 2.4), Paint()..color = dunkel);
  for (final x in [r.left + r.width * 0.2, r.right - r.width * 0.2]) {
    c
      ..drawRect(Rect.fromLTWH(x - 4, r.top, 8, r.height), Paint()..color = dunkel)
      ..drawRect(Rect.fromLTWH(x - 5, r.top + r.height * 0.26, 10, 9), Paint()..color = Bahn.gold);
  }
  for (final (i, k) in kleber.indexed) {
    c
      ..save()
      ..translate(r.left + r.width * (0.36 + i * 0.17), r.top + r.height * (i.isEven ? 0.66 : 0.6))
      ..rotate(i.isEven ? -0.2 : 0.16)
      ..scale(math.max(1, r.width / 150))
      ..drawRect(const Rect.fromLTWH(-9, -7, 18, 14), Paint()..color = const Color(0xFFF7EBC9))
      ..drawRect(const Rect.fromLTWH(-7, -5, 14, 10), Paint()..color = k)
      ..restore();
  }
}

/// Der Bahnsteig bei Nacht: Glasdach, Schlafwagen, Laternen, und auf den Koffern sitzt jemand mit Schirmmütze.
class Hallenbild extends CustomPainter {
  const Hallenbild({this.elster = true, this.weg = 0});
  final bool elster;

  /// Wie weit der Zug schon hinausgefahren ist.
  final double weg;

  static const feld = Size(1000, 560);

  @override
  void paint(Canvas c, Size s) {
    final m = math.max(s.width / feld.width, s.height / feld.height);
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate((s.width - feld.width * m) / 2, s.height - feld.height * m)
      ..scale(m)
      ..drawRect(Offset.zero & feld, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 430), const [Color(0xFF101C4A), Color(0xFF2B4C94), Color(0xFF6E8FC4)], const [0, 0.6, 1]));
    // Mond hinter dem Glas
    c
      ..drawCircle(const Offset(690, 120), 150, Paint()..shader = ui.Gradient.radial(const Offset(690, 120), 150, const [Color(0x66FFF2C4), Color(0x00FFF2C4)]))
      ..drawCircle(const Offset(690, 120), 46, Paint()..color = const Color(0xFFFFF2CF));
    // Die Stadt draußen
    final z = math.Random(3), stadt = Paint()..color = const Color(0xFF1C326E), licht = Paint()..color = const Color(0xFFFFD27A);
    for (var x = 0.0; x < 1000;) {
      final b = 40 + z.nextDouble() * 50, h = 60 + z.nextDouble() * 90;
      c.drawRect(Rect.fromLTWH(x, 380 - h, b + 1, h + 20), stadt);
      if (z.nextInt(3) == 0) c.drawPath(Path()..moveTo(x, 380 - h)..lineTo(x + b / 2, 340 - h)..lineTo(x + b, 380 - h)..close(), stadt);
      for (var i = 0; i < 3; i++) {
        if (z.nextBool()) c.drawRect(Rect.fromLTWH(x + 8 + z.nextDouble() * (b - 20), 390 - h + z.nextDouble() * (h - 30), 5, 7), licht);
      }
      x += b;
    }
    // Das Dach: Bögen aus Eisen und Glas
    final eisen = Paint()..style = PaintingStyle.stroke..color = const Color(0xFF0B1230);
    for (final (dy, dick) in const [(0.0, 12.0), (-46.0, 5.0), (-92.0, 5.0)]) {
      c.drawPath(Path()..moveTo(-60, 400 + dy)..cubicTo(60, 20 + dy * 1.1, 940, 20 + dy * 1.1, 1060, 400 + dy), eisen..strokeWidth = dick);
    }
    for (var i = 0; i < 17; i++) {
      final a = math.pi + i / 16 * math.pi, p = Offset(500 + math.cos(a) * 540, 400 + math.sin(a) * 285), q = Offset(500 + math.cos(a) * 660, 300 + math.sin(a) * 400);
      c.drawLine(p, q, eisen..strokeWidth = 4);
    }
    // Der Zug
    c
      ..save()
      ..translate(weg * 1200, 0);
    for (var i = 0; i < 3; i++) {
      final x = -170.0 + i * 420;
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 236, 408, 190), const Radius.circular(18)), Paint()..color = const Color(0xFF1C3A78))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 8, 224, 392, 28), const Radius.circular(14)), Paint()..color = const Color(0xFF0B1230))
        ..drawRect(Rect.fromLTWH(x + 6, 368, 396, 5), Paint()..color = Bahn.gold)
        ..drawRect(Rect.fromLTWH(x + 6, 380, 396, 2.4), Paint()..color = Bahn.gold);
      for (var k = 0; k < 5; k++) {
        final r = Rect.fromLTWH(x + 26 + k * 74, 268, 58, 82);
        c
          ..drawRRect(RRect.fromRectAndRadius(r.inflate(4), const Radius.circular(9)), Paint()..color = Bahn.gold)
          ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFFFE9AE), Color(0xFFEFB45C)]));
        final n = i * 5 + k;
        if (n % 3 != 1) {
          // Fahrgäste als Schatten, mit und ohne Hut
          final schatten = Paint()..color = const Color(0xFF6B3E22), p = Offset(r.center.dx + (n.isEven ? -6 : 7), 330);
          c
            ..drawOval(Rect.fromCenter(center: p.translate(0, -14), width: 21, height: 25), schatten)
            ..drawPath(Path()..moveTo(p.dx - 23, 350)..quadraticBezierTo(p.dx - 18, 330, p.dx, 329)..quadraticBezierTo(p.dx + 18, 330, p.dx + 23, 350)..close(), schatten);
          if (n % 4 == 0) {
            c
              ..drawRect(Rect.fromCenter(center: p.translate(0, -27), width: 36, height: 4), schatten)
              ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p.translate(0, -35), width: 23, height: 17), const Radius.circular(7)), schatten);
          }
        }
        if (n % 4 == 3) c.drawRect(Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.5), Paint()..color = const Color(0xFF8C2F2A));
      }
    }
    c
      ..restore()
      // Der Bahnsteig
      ..drawRect(const Rect.fromLTWH(0, 416, 1000, 144), Paint()..shader = ui.Gradient.linear(const Offset(0, 416), const Offset(0, 560), const [Color(0xFF39406A), Color(0xFF1A2046)]))
      ..drawRect(const Rect.fromLTWH(0, 416, 1000, 7), Paint()..color = const Color(0xFFE8E0C8))
      ..drawRect(const Rect.fromLTWH(0, 430, 1000, 3), Paint()..color = const Color(0x55E8E0C8));
    for (var i = 0; i < 13; i++) {
      c.drawLine(Offset(500 + (i - 6) * 74, 434), Offset(500 + (i - 6) * 150, 560), Paint()..strokeWidth = 1.6..color = const Color(0x2AFFFFFF));
    }
    for (final x in const [70.0, 905.0]) {
      final schein = Offset(x, 214);
      c
        ..drawCircle(schein, 130, Paint()..shader = ui.Gradient.radial(schein, 130, const [Color(0x77FFE2A0), Color(0x00FFE2A0)]))
        ..drawRect(Rect.fromLTWH(x - 4, 226, 8, 250), Paint()..color = const Color(0xFF0B1230))
        ..drawPath(Path()..moveTo(x - 16, 478)..lineTo(x - 8, 456)..lineTo(x + 8, 456)..lineTo(x + 16, 478)..close(), Paint()..color = const Color(0xFF0B1230))
        ..drawPath(Path()..moveTo(x - 16, 196)..lineTo(x + 16, 196)..lineTo(x + 11, 228)..lineTo(x - 11, 228)..close(), Paint()..color = const Color(0xFFFFEBB0))
        ..drawPath(Path()..moveTo(x - 20, 197)..lineTo(x, 178)..lineTo(x + 20, 197)..close(), Paint()..color = const Color(0xFF0B1230));
    }
    if (elster) {
      maleKoffer(c, const Rect.fromLTWH(560, 476, 170, 62), const Color(0xFF9C5A2E), kleber: const [Color(0xFF2F5FA8), Color(0xFFC8402E), Color(0xFF3E8C5F)]);
      maleKoffer(c, const Rect.fromLTWH(584, 420, 124, 50), const Color(0xFFC8402E), kleber: const [Color(0xFFE2B13C), Color(0xFF2F5FA8)]);
      c
        ..save()
        ..translate(650, 412)
        ..scale(1.32);
      maleElster(c, muetze: true);
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Hallenbild alt) => alt.weg != weg || alt.elster != elster;
}
