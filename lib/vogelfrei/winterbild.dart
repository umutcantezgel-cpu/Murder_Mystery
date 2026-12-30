import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../elstern/halle.dart' show maleElster;
import '../elstern/teile.dart' show Bahn;
import '../ui/als_bild.dart';

/// Der Wartesaal von Zwischenhalt: Schnee vor dem Fenster, ein Ofen, und auf dem Tisch Europa mit einem Vogel darauf.
class Wartesaal extends StatelessWidget {
  const Wartesaal({super.key, this.vogel = true, this.koffer = true, this.hoehe = 0.56});
  final bool vogel, koffer;
  final double hoehe;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => ExcludeSemantics(
      child: AlsBild(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: CustomPaint(size: Size(box.maxWidth, box.maxWidth * (box.maxWidth > 560 ? hoehe * 0.8 : hoehe)), painter: Saalmaler(vogel: vogel, koffer: koffer)))),
    ),
  );
}

class Saalmaler extends CustomPainter {
  const Saalmaler({this.vogel = true, this.koffer = true, this.tisch = true});
  final bool vogel, koffer, tisch;

  static const feld = Size(1000, 560);

  @override
  void paint(Canvas c, Size s) {
    final m = math.max(s.width / feld.width, s.height / feld.height);
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate((s.width - feld.width * m) / 2, s.height - feld.height * m)
      ..scale(m);
    // Wand mit Holztäfelung
    c
      ..drawRect(const Rect.fromLTWH(-500, -900, 2000, 1300), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 400), const [Color(0xFF5B2F2B), Color(0xFF7B4133)]))
      ..drawRect(const Rect.fromLTWH(-500, 400, 2000, 900), Paint()..color = const Color(0xFF35190F))
      ..drawRect(const Rect.fromLTWH(-500, 288, 2000, 130), Paint()..color = const Color(0xFF4A2720))
      ..drawRect(const Rect.fromLTWH(-500, 282, 2000, 9), Paint()..color = const Color(0xFF9C5B3C));
    for (var x = -480.0; x < 1500; x += 74) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 306, 58, 92), const Radius.circular(3)), Paint()..color = const Color(0xFF5B3128));
    }
    // Das Fenster: Schneetreiben und ein eingeschneiter Zug
    const f = Rect.fromLTWH(338, 42, 330, 226);
    c
      ..drawRect(f.inflate(15), Paint()..color = const Color(0xFFB97A4B))
      ..drawRect(f.inflate(5), Paint()..color = const Color(0xFF7E4B30))
      ..save()
      ..clipRect(f)
      ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF14204F), Color(0xFF3C5FA0), Color(0xFF9DB9DC)], const [0, 0.55, 1]));
    final berg = Path()..moveTo(330, 200)..lineTo(400, 110)..lineTo(448, 160)..lineTo(520, 84)..lineTo(600, 168)..lineTo(640, 128)..lineTo(700, 200)..close();
    c
      ..drawPath(berg, Paint()..color = const Color(0xFF7D97C4))
      ..drawPath(Path()..moveTo(500, 105)..lineTo(520, 84)..lineTo(546, 112)..lineTo(530, 106)..lineTo(520, 116)..close(), Paint()..color = const Color(0xFFF1F6FF))
      // Lokomotive unter dem Schnee
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(380, 176, 170, 52), const Radius.circular(10)), Paint()..color = const Color(0xFF1B2440))
      ..drawRect(const Rect.fromLTWH(548, 150, 74, 80), Paint()..color = const Color(0xFF1B2440))
      ..drawRect(const Rect.fromLTWH(564, 166, 26, 26), Paint()..color = const Color(0xFFFFD27A))
      ..drawRect(const Rect.fromLTWH(404, 146, 22, 34), Paint()..color = const Color(0xFF1B2440))
      ..drawPath(Path()..moveTo(372, 182)..quadraticBezierTo(400, 160, 440, 172)..quadraticBezierTo(500, 158, 552, 174)..lineTo(552, 184)..quadraticBezierTo(470, 178, 372, 190)..close(), Paint()..color = const Color(0xFFF7FAFF))
      ..drawPath(Path()..moveTo(540, 154)..quadraticBezierTo(585, 134, 630, 154)..lineTo(628, 162)..lineTo(542, 162)..close(), Paint()..color = const Color(0xFFF7FAFF))
      ..drawPath(Path()..moveTo(398, 148)..quadraticBezierTo(414, 134, 432, 148)..close(), Paint()..color = const Color(0xFFF7FAFF))
      ..drawPath(Path()..moveTo(320, 230)..quadraticBezierTo(420, 204, 520, 224)..quadraticBezierTo(620, 208, 690, 232)..lineTo(690, 280)..lineTo(320, 280)..close(), Paint()..color = const Color(0xFFF1F6FF));
    final z = math.Random(5);
    for (var i = 0; i < 90; i++) {
      c.drawCircle(Offset(f.left + z.nextDouble() * f.width, f.top + z.nextDouble() * f.height), 1.4 + z.nextDouble() * 2.6, Paint()..color = Color.fromRGBO(255, 255, 255, 0.5 + z.nextDouble() * 0.5));
    }
    c.restore();
    final kreuz = Paint()..color = const Color(0xFFB97A4B);
    c
      ..drawRect(Rect.fromLTWH(f.center.dx - 5, f.top, 10, f.height), kreuz)
      ..drawRect(Rect.fromLTWH(f.left, f.top + 84, f.width, 8), kreuz)
      ..drawPath(Path()..moveTo(f.left - 14, f.bottom + 4)..quadraticBezierTo(f.left + 70, f.bottom - 26, f.left + 150, f.bottom + 2)..close(), Paint()..color = const Color(0xFFF7FAFF))
      ..drawRect(Rect.fromLTWH(f.left - 24, f.bottom + 12, f.width + 48, 13), Paint()..color = const Color(0xFFC88A57));
    _uhr(c, const Offset(782, 116));
    _ofen(c);
    if (tisch) _tisch(c);
    c.restore();
  }

  static void _uhr(Canvas c, Offset m) {
    c
      ..drawCircle(m.translate(0, 4), 50, Paint()..color = const Color(0x55000000))
      ..drawCircle(m, 50, Paint()..color = const Color(0xFF2B1A16))
      ..drawCircle(m, 43, Paint()..color = const Color(0xFFFCF3DC));
    for (var i = 0; i < 12; i++) {
      final r = Offset.fromDirection(i * math.pi / 6);
      c.drawLine(m + r * 38, m + r * (i % 3 == 0 ? 28 : 33), Paint()..strokeWidth = i % 3 == 0 ? 4 : 2.4..color = const Color(0xFF2B1A16));
    }
    c
      ..drawLine(m, m + const Offset(-13, -18), Paint()..strokeWidth = 5..strokeCap = StrokeCap.round..color = const Color(0xFF2B1A16))
      ..drawLine(m, m + const Offset(0, -33), Paint()..strokeWidth = 3.6..strokeCap = StrokeCap.round..color = const Color(0xFF2B1A16))
      ..drawCircle(m, 4, Paint()..color = Bahn.rot);
  }

  static void _ofen(Canvas c) {
    const eisen = Color(0xFF241A1E);
    c
      ..drawCircle(const Offset(170, 330), 230, Paint()..shader = ui.Gradient.radial(const Offset(170, 330), 230, const [Color(0x66FF9A3C), Color(0x00FF9A3C)]))
      ..drawRect(const Rect.fromLTWH(152, -900, 34, 1080), Paint()..color = eisen)
      ..drawRect(const Rect.fromLTWH(146, 40, 46, 10), Paint()..color = const Color(0xFF3A2C30))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(98, 170, 144, 232), const Radius.circular(16)), Paint()..color = eisen)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(86, 160, 168, 22), const Radius.circular(8)), Paint()..color = const Color(0xFF3A2C30))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(120, 226, 100, 88), const Radius.circular(12)), Paint()..color = const Color(0xFF120B0D))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(127, 233, 86, 74), const Radius.circular(8)), Paint()..shader = ui.Gradient.radial(const Offset(170, 300), 80, const [Color(0xFFFFE08A), Color(0xFFFF8A2B), Color(0xFFB43215)], const [0, 0.5, 1]));
    for (var i = 1; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(127 + i * 20.5, 233, 5, 74), Paint()..color = eisen);
    }
    for (final x in const [108.0, 214.0]) {
      c.drawRect(Rect.fromLTWH(x, 398, 18, 30), Paint()..color = eisen);
    }
    // Ein Kessel
    c
      ..drawPath(Path()..moveTo(196, 126)..quadraticBezierTo(238, 108, 226, 152), Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = const Color(0xFFC98A3A))
      ..drawPath(Path()..moveTo(146, 160)..quadraticBezierTo(140, 118, 172, 114)..quadraticBezierTo(206, 118, 202, 160)..close(), Paint()..color = const Color(0xFFE0A04A))
      ..drawPath(Path()..moveTo(148, 140)..lineTo(122, 122)..lineTo(130, 118)..lineTo(152, 128)..close(), Paint()..color = const Color(0xFFE0A04A));
  }

  void _tisch(Canvas c) {
    // Tisch, in den Raum hinein verkürzt
    c
      ..drawPath(Path()..moveTo(150, 418)..lineTo(890, 418)..lineTo(1080, 640)..lineTo(-40, 640)..close(), Paint()..color = const Color(0xFF3A1D16))
      ..drawPath(Path()..moveTo(160, 404)..lineTo(880, 404)..lineTo(1060, 600)..lineTo(-20, 600)..close(), Paint()..shader = ui.Gradient.linear(const Offset(0, 400), const Offset(0, 600), const [Color(0xFFA8623C), Color(0xFF7D4229)]));
    // Die Karte darauf
    final karte = Path()..moveTo(252, 418)..lineTo(794, 418)..lineTo(900, 580)..lineTo(130, 580)..close();
    c
      ..drawPath(karte.shift(const Offset(0, 6)), Paint()..color = const Color(0x55000000))
      ..drawPath(karte, Paint()..color = const Color(0xFF7FB3BC))
      ..save()
      ..clipPath(karte);
    final land = Paint()..color = const Color(0xFFF0DBA4);
    c
      ..drawPath(Path()..moveTo(300, 590)..quadraticBezierTo(280, 530, 380, 516)..quadraticBezierTo(400, 480, 470, 478)..quadraticBezierTo(500, 440, 590, 446)..quadraticBezierTo(680, 420, 820, 424)..lineTo(930, 590)..quadraticBezierTo(800, 560, 740, 572)..quadraticBezierTo(700, 540, 660, 560)..quadraticBezierTo(640, 590, 610, 592)..quadraticBezierTo(600, 550, 540, 540)..quadraticBezierTo(470, 560, 440, 590)..close(), land)
      ..drawPath(Path()..moveTo(300, 470)..quadraticBezierTo(330, 440, 360, 456)..quadraticBezierTo(376, 482, 340, 492)..quadraticBezierTo(300, 494, 300, 470)..close(), land)
      ..drawPath(Path()..moveTo(470, 420)..quadraticBezierTo(520, 412, 540, 432)..quadraticBezierTo(520, 446, 490, 438)..close(), land);
    const orte = [Offset(340, 470), Offset(430, 500), Offset(520, 470), Offset(620, 460), Offset(560, 520), Offset(700, 500), Offset(790, 540), Offset(400, 556), Offset(740, 446)];
    final gleis = Paint()..strokeWidth = 4..color = const Color(0xFF5A4632);
    for (final (a, b) in const [(0, 1), (1, 2), (2, 3), (1, 4), (4, 5), (5, 6), (3, 8), (1, 7), (2, 4), (5, 8), (3, 5)]) {
      c.drawLine(orte[a], orte[b], gleis);
    }
    for (final o in orte) {
      c
        ..drawOval(Rect.fromCenter(center: o, width: 22, height: 14), Paint()..color = Bahn.papier)
        ..drawOval(Rect.fromCenter(center: o, width: 14, height: 8), Paint()..color = Bahn.rot);
    }
    c.restore();
    // Die kleinen Eisenbahner
    for (final (o, f) in const [(Offset(430, 500), Color(0xFF2F6FC4)), (Offset(700, 500), Color(0xFFC8402E)), (Offset(400, 556), Color(0xFF3E8C5F)), (Offset(740, 446), Color(0xFFC98A1E))]) {
      final hell = Color.lerp(f, Colors.white, 0.35)!;
      c
        ..drawOval(Rect.fromCenter(center: o.translate(4, 3), width: 44, height: 16), Paint()..color = const Color(0x55000000))
        ..drawPath(Path()..moveTo(o.dx - 17, o.dy)..quadraticBezierTo(o.dx - 7, o.dy - 20, o.dx - 8, o.dy - 38)..lineTo(o.dx + 8, o.dy - 38)..quadraticBezierTo(o.dx + 7, o.dy - 20, o.dx + 17, o.dy)..quadraticBezierTo(o.dx, o.dy + 9, o.dx - 17, o.dy)..close(), Paint()..color = f)
        ..drawCircle(o.translate(0, -46), 12.5, Paint()..color = const Color(0xFFEBC39C))
        ..drawPath(Path()..moveTo(o.dx - 15, o.dy - 50)..quadraticBezierTo(o.dx, o.dy - 68, o.dx + 15, o.dy - 50)..close(), Paint()..color = f)
        ..drawLine(o + const Offset(-4, -30), o + const Offset(-8, -8), Paint()..strokeWidth = 4..strokeCap = StrokeCap.round..color = hell);
    }
    if (vogel) {
      c
        ..save()
        ..translate(566, 520)
        ..drawOval(Rect.fromCenter(center: const Offset(6, 4), width: 92, height: 26), Paint()..color = const Color(0x55000000))
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: 78, height: 24), Paint()..color = Bahn.gold)
        ..translate(0, -5)
        ..scale(1.35);
      maleElster(c);
      c.restore();
    }
    if (koffer) {
      // Ein sehr schwerer Koffer mit Strickzeug darauf
      c
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(858, 306, 170, 118), const Radius.circular(12)), Paint()..color = const Color(0xFF8C5A2E))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(858, 306, 170, 118), const Radius.circular(12)), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xFF5C3517))
        ..drawRect(const Rect.fromLTWH(886, 306, 14, 118), Paint()..color = const Color(0xFF5C3517))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(918, 288, 50, 20), const Radius.circular(8)), Paint()..style = PaintingStyle.stroke..strokeWidth = 7..color = const Color(0xFF5C3517))
        ..drawCircle(const Offset(950, 282), 24, Paint()..color = const Color(0xFFC94F6A));
      for (var i = 0; i < 4; i++) {
        c.drawArc(Rect.fromCircle(center: const Offset(950, 282), radius: 7.0 + i * 5), i * 0.8, 3.2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFEFA0B0));
      }
      c.drawPath(Path()..moveTo(930, 296)..quadraticBezierTo(900, 312, 880, 298)..quadraticBezierTo(866, 288, 872, 306), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round..color = const Color(0xFFC94F6A));
      for (final (von, nach) in const [(Offset(944, 266), Offset(968, 214)), (Offset(956, 268), Offset(992, 226))]) {
        c
          ..drawLine(von, nach, Paint()..strokeWidth = 4..strokeCap = StrokeCap.round..color = const Color(0xFFF3E2C0))
          ..drawCircle(nach, 5, Paint()..color = const Color(0xFFF2B24C));
      }
    }
  }

  @override
  bool shouldRepaint(Saalmaler alt) => alt.vogel != vogel || alt.koffer != koffer || alt.tisch != tisch;
}
