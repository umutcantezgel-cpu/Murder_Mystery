// Malt Plakat und Hintergrund des Ohrenzeugen für die Startseite:
//   flutter test --no-pub tool/bild/ohrenzeuge_plakat_test.dart
//   →  build/plakate/ohrenzeuge.png (freigestellt, 1200 × 800) und build/kulissen/ohrenzeuge_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ohrenzeuge/band.dart';
import 'package:mordakte/ohrenzeuge/figur.dart';
import 'package:mordakte/ohrenzeuge/kisten.dart';
import 'package:mordakte/ohrenzeuge/kulisse.dart';

import '../../test/schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  Future<void> lege(WidgetTester t, String datei, Size g, CustomPainter maler) async {
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    final rahmen = GlobalKey();
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: RepaintBoundary(key: rahmen, child: CustomPaint(size: g, painter: maler))));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }

  testWidgets('Plakat', (t) => lege(t, 'build/plakate/ohrenzeuge.png', const Size(1200, 800), _Plakat({for (final n in Kisten.namen) n: Kisten.lies(File('content/ohrenzeuge/$n.txt').readAsStringSync(), 0)})));
  testWidgets('Keller', (t) => lege(t, 'build/kulissen/ohrenzeuge_1.png', const Size(1600, 900), const _Keller()));
}

Paint _v(int c) => Paint()..color = Color(c);
Paint _s(int c, double w) => _v(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Ein Tonbandgerät, aus dem das Band herausläuft; darauf gehen die Leute aus den Kisten.
class _Plakat extends CustomPainter {
  const _Plakat(this.kisten);
  final Map<String, Kiste> kisten;

  @override
  void paint(Canvas c, Size g) {
    // Das Gerät.
    final kasten = RRect.fromLTRBR(214, 14, 986, 560, const Radius.circular(30));
    c
      ..drawRRect(kasten, Paint()..shader = ui.Gradient.linear(const Offset(214, 14), const Offset(986, 560), const [Color(0xFF8C5530), Color(0xFF5A331C)]))
      ..drawRRect(kasten.deflate(18), Paint()..shader = ui.Gradient.linear(const Offset(0, 30), const Offset(0, 540), const [Color(0xFFF3E6CB), Color(0xFFD9C4A0)]));
    for (final (x, voll, w) in const [(405.0, 0.86, 0.35), (795.0, 0.62, 1.1)]) {
      final m = Offset(x, 208);
      c
        ..drawCircle(m.translate(5, 9), 164, _v(0x44301B10))
        ..drawCircle(m, 162, _v(0xFF2A1F22))
        ..drawCircle(m, 162 * voll, Paint()..shader = ui.Gradient.radial(m, 162 * voll, const [Color(0xFF8E4A2B), Color(0xFF6B3420), Color(0xFF8E4A2B)], const [0.4, 0.75, 1]));
      for (var i = 0; i < 7; i++) {
        c.drawCircle(m, 66 + i * 11.0 * voll, _s(0x22FFE0B0, 1.4));
      }
      c.drawCircle(m, 162, _s(0xFFC9CDD2, 7));
      for (var i = 0; i < 3; i++) {
        final a = w + i * math.pi * 2 / 3;
        c.drawPath(
            Path()
              ..moveTo(m.dx + math.cos(a - 0.5) * 48, m.dy + math.sin(a - 0.5) * 48)
              ..lineTo(m.dx + math.cos(a - 0.17) * 160, m.dy + math.sin(a - 0.17) * 160)
              ..arcToPoint(Offset(m.dx + math.cos(a + 0.17) * 160, m.dy + math.sin(a + 0.17) * 160), radius: const Radius.circular(160))
              ..lineTo(m.dx + math.cos(a + 0.5) * 48, m.dy + math.sin(a + 0.5) * 48)
              ..close(),
            _v(0xFFE4E3DD));
      }
      c
        ..drawCircle(m, 56, _v(0xFFF4EFE2))
        ..drawCircle(m, 56, _s(0xFFB9B4A6, 3))
        ..drawCircle(m, 17, _v(0xFF3A2A28));
    }
    // Köpfe, Aussteuerung, Tasten.
    c
      ..drawPath(
          Path()
            ..moveTo(258, 270)
            ..lineTo(470, 396)
            ..lineTo(730, 396)
            ..lineTo(944, 270),
          _s(0xFF6B3420, 7))
      ..drawRRect(RRect.fromLTRBR(480, 368, 720, 432, const Radius.circular(10)), _v(0xFF3A2A28))
      ..drawRRect(RRect.fromLTRBR(520, 382, 580, 422, const Radius.circular(5)), _v(0xFFC9CDD2))
      ..drawRRect(RRect.fromLTRBR(620, 382, 680, 422, const Radius.circular(5)), _v(0xFFC9CDD2));
    for (final (x, z) in const [(330.0, -0.5), (870.0, 0.42)]) {
      final r = Rect.fromCenter(center: Offset(x, 462), width: 172, height: 96);
      c
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(7), const Radius.circular(12)), _v(0xFF3A2A28))
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), Paint()..shader = ui.Gradient.radial(r.bottomCenter, 130, const [Color(0xFFFFE7AE), Color(0xFFE8A24A)]))
        ..drawArc(Rect.fromCircle(center: r.bottomCenter.translate(0, 16), radius: 78), -2.5, 1.35, false, _s(0xFF3A2A28, 4))
        ..drawArc(Rect.fromCircle(center: r.bottomCenter.translate(0, 16), radius: 78), -1.15, 0.5, false, _s(0xFFC8302A, 7))
        ..drawLine(r.bottomCenter, r.bottomCenter + Offset(math.sin(z), -math.cos(z)) * 78, _s(0xFF2B1712, 4));
    }
    for (var i = 0; i < 5; i++) {
      final r = Rect.fromLTWH(462 + i * 57, 466, 48, 46);
      c
        ..drawRRect(RRect.fromRectAndRadius(r.translate(0, 5), const Radius.circular(7)), _v(0x66301B10))
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(7)), _v(i == 2 ? 0xFFC8502E : 0xFF4A3A38));
    }
    // Das Band läuft vorn heraus und wird zum Weg.
    final weg = Path()
      ..moveTo(958, 300)
      ..cubicTo(1120, 330, 1210, 470, 1150, 590)
      ..cubicTo(1120, 650, 900, 640, 600, 640)
      ..cubicTo(300, 640, 60, 650, 18, 690)
      ..lineTo(4, 792)
      ..cubicTo(120, 760, 360, 762, 640, 762)
      ..cubicTo(960, 762, 1176, 772, 1194, 610)
      ..cubicTo(1206, 480, 1130, 300, 966, 268)
      ..close();
    c
      ..drawPath(weg.shift(const Offset(0, 8)), _v(0x66000000))
      ..drawPath(weg, Paint()..shader = ui.Gradient.linear(const Offset(0, 270), const Offset(0, 790), const [Color(0xFF7A3D25), Color(0xFFA35A38)]));
    c.drawPath(
        Path()
          ..moveTo(20, 712)
          ..cubicTo(200, 668, 420, 668, 620, 668)
          ..cubicTo(900, 668, 1120, 676, 1156, 600),
        _s(0x33FFE0B0, 3));
    // Ringe unter den Schritten.
    Person p(String k, String id) => kisten[k]!.leute[id]!;
    final leute = [
      (p('poldi', 'poldi'), const Offset(1010, 722), 262.0, false, 0xFFFFD79A),
      (p('stiege', 'mizzi'), const Offset(846, 708), 238.0, false, 0xFFE77F8E),
      (p('zug', 'auguste'), const Offset(716, 742), 226.0, false, 0xFFFFD79A),
      (p('theater', 'hruschka'), const Offset(560, 712), 246.0, false, 0xFFFFD79A),
      (p('laden', 'ferdl'), const Offset(424, 734), 250.0, false, 0xFFE77F8E),
      (p('stiege', 'waldi'), const Offset(296, 744), 230.0, false, 0xFFFFD79A),
      (p('laden', 'nagl'), const Offset(142, 744), 266.0, false, 0xFFE77F8E),
    ];
    for (final (_, m, _, _, farbe) in leute) {
      for (var i = 0; i < 3; i++) {
        c.drawOval(Rect.fromCenter(center: m, width: 92 + i * 44, height: 30 + i * 15), _s(farbe, 3.4 - i)..color = Color(farbe).withValues(alpha: 0.75 - 0.22 * i));
      }
    }
    for (final (i, (wer, m, h, rechts, _)) in leute.indexed) {
      maleFigur(c, wer, m, h, geht: true, schritt: 0.2 + 0.5 * (i % 2), rechts: rechts);
    }
    // Frau Hruschka ist König.
    c.save();
    c.translate(556, 474);
    c.drawPath(Path()..addPolygon(const [Offset(-27, 8), Offset(-31, -22), Offset(-14, -5), Offset(0, -31), Offset(14, -5), Offset(31, -22), Offset(27, 8)], true), _v(0xFFF2C14E));
    c.restore();
  }

  @override
  bool shouldRepaint(_Plakat alt) => false;
}

/// Das Archiv im Keller: Regale voller Schachteln, eine Lampe, ein Lichtkegel.
class _Keller extends CustomPainter {
  const _Keller();

  @override
  void paint(Canvas c, Size g) {
    const boden = 640.0;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, boden), const [Color(0xFF10292C), Color(0xFF1F4A4A)]));
    maleKulisse(c, 'schere', const Rect.fromLTRB(-40, 40, 1640, boden), 0.9);
    c
      ..drawRect(const Rect.fromLTRB(0, boden, 1600, 900), Paint()..shader = ui.Gradient.linear(const Offset(0, boden), const Offset(0, 900), const [Color(0xFF3E2A22), Color(0xFF5E3C2A)]))
      ..drawRect(const Rect.fromLTRB(0, boden - 14, 1600, boden + 6), _v(0xFF16201F));
    for (var i = -14; i <= 14; i++) {
      c.drawLine(Offset(800 + i * 90, boden), Offset(800 + i * 200, 900), _s(0x55180E0A, 3));
    }
    // Lichtkegel von oben.
    c
      ..drawRect(Offset.zero & g, _v(0x66050C0E))
      ..drawPath(
          Path()
            ..moveTo(960, 0)
            ..lineTo(1080, 0)
            ..lineTo(1520, 900)
            ..lineTo(520, 900)
            ..close(),
          Paint()
            ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 900), const [Color(0x66FFE2A8), Color(0x11FFE2A8)])
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26))
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(const Offset(1000, 380), 900, const [Color(0x00000000), Color(0xAA04090A)], const [0.45, 1]));
  }

  @override
  bool shouldRepaint(_Keller alt) => false;
}
