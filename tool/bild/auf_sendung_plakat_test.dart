// Malt Plakat und Hintergrund von „Auf Sendung“ für die Startseite:
//   flutter test --no-pub tool/bild/auf_sendung_plakat_test.dart
//   →  build/plakate/auf_sendung.png (freigestellt, 1200 × 800) und build/kulissen/auf_sendung_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/ding_bild.dart';

import '../../test/schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  Future<void> lege(WidgetTester t, String datei, Size g, Widget bild) async {
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    final rahmen = GlobalKey();
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: RepaintBoundary(key: rahmen, child: bild)));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }

  Widget ding(String id, double x, double y, double g, [double w = 0]) => Positioned(left: x - g / 2, top: y - g * 0.92, child: Transform.rotate(angle: w, child: DingBild(id, groesse: g)));
  testWidgets(
      'Plakat',
      (t) => lege(
          t,
          'build/plakate/auf_sendung.png',
          const Size(1200, 800),
          Stack(children: [
            const Positioned.fill(child: CustomPaint(painter: _Hinten())),
            ding('blech', 186, 716, 372, -0.05),
            ding('tuer', 1024, 738, 372),
            ding('telefon', 822, 750, 215),
            ding('kuebel', 352, 742, 210),
            const Positioned.fill(child: CustomPaint(painter: _Mikrofon())),
            ding('erbsen', 142, 800, 236),
            ding('dame', 1058, 786, 230),
            ding('glocke', 930, 792, 150),
            ding('schluessel', 300, 794, 140),
            const Positioned.fill(child: CustomPaint(painter: _Haende())),
          ])));
  testWidgets('Studio', (t) => lege(t, 'build/kulissen/auf_sendung_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Studio())));
}

Paint _v(int c) => Paint()..color = Color(c);
Paint _s(int c, double w) => _v(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Paint _lauf(Offset a, Offset b, List<int> c) => Paint()..shader = ui.Gradient.linear(a, b, [for (final x in c) Color(x)], [for (var i = 0; i < c.length; i++) i / (c.length - 1)]);

/// Das rote Licht mit den Wellen, dazu die Tischplatte.
class _Hinten extends CustomPainter {
  const _Hinten();

  @override
  void paint(Canvas c, Size g) {
    const m = Offset(600, 300);
    c.drawCircle(m, 292, Paint()..shader = ui.Gradient.radial(m, 292, const [Color(0xFFFF7A4A), Color(0xFFE0402C), Color(0xFFB3261E)], const [0.0, 0.6, 1]));
    for (var i = 0; i < 4; i++) {
      final r = 330.0 + i * 46;
      for (final (von, weit) in const [(-0.62, 0.92), (math.pi - 0.3, 0.92)]) {
        c.drawArc(Rect.fromCircle(center: m, radius: r), von, weit, false, _s(0xFFF2B04E, 13 - i * 2)..color = const Color(0xFFF2B04E).withValues(alpha: 0.95 - i * 0.2));
      }
    }
    c
      ..drawRRect(RRect.fromLTRBR(6, 724, 1194, 800, const Radius.circular(12)), _lauf(const Offset(0, 724), const Offset(0, 800), const [0xFF9A663B, 0xFF5B361C]))
      ..drawLine(const Offset(16, 727), const Offset(1184, 727), _s(0xFFD29A5E, 5));
  }

  @override
  bool shouldRepaint(_Hinten alt) => false;
}

class _Mikrofon extends CustomPainter {
  const _Mikrofon();

  @override
  void paint(Canvas c, Size g) {
    final kopf = RRect.fromRectAndRadius(const Rect.fromLTRB(484, 36, 716, 420), const Radius.circular(112));
    c
      ..drawRect(const Rect.fromLTRB(582, 410, 618, 760), _lauf(const Offset(582, 0), const Offset(618, 0), const [0xFF5E6872, 0xFFE9EEF2, 0xFF6E7882]))
      ..drawRRect(RRect.fromLTRBR(500, 736, 700, 770, const Radius.circular(17)), _v(0xFF2A3138))
      ..drawRRect(kopf.inflate(13), _v(0xFF20252B))
      ..drawRRect(kopf, _lauf(const Offset(484, 40), const Offset(716, 420), const [0xFFF7FAFC, 0xFFB7C1CA, 0xFF6E7882]))
      ..save()
      ..clipRRect(kopf);
    for (var y = 66.0; y < 400; y += 27) {
      if (y > 214 && y < 262) continue;
      c
        ..drawLine(Offset(506, y), Offset(694, y), _s(0xFF2A3138, 12))
        ..drawLine(Offset(506, y - 5), Offset(694, y - 5), _s(0x55FFFFFF, 2.5));
    }
    c
      ..drawRect(const Rect.fromLTRB(484, 214, 716, 262), _lauf(const Offset(0, 214), const Offset(0, 262), const [0xFFF6D48A, 0xFFB57F2C]))
      ..drawRect(const Rect.fromLTRB(588, 36, 612, 420), _lauf(const Offset(588, 0), const Offset(612, 0), const [0xFFFFFFFF, 0xFF8D98A3]))
      ..drawPath(Path()..addOval(const Rect.fromLTRB(498, 50, 548, 330)), _v(0x33FFFFFF))
      ..restore()
      ..drawCircle(const Offset(600, 238), 21, _v(0xFF20252B))
      ..drawCircle(const Offset(600, 238), 14, _v(0xFFFF5A3C))
      ..drawCircle(const Offset(595, 233), 4.5, _v(0xCCFFFFFF))
      ..drawRRect(RRect.fromLTRBR(556, 424, 644, 462, const Radius.circular(9)), _lauf(const Offset(556, 0), const Offset(644, 0), const [0xFF3A434C, 0xFF9AA5AF, 0xFF3A434C]));
  }

  @override
  bool shouldRepaint(_Mikrofon alt) => false;
}

/// Poldis Hände, in jeder eine halbe Kokosnuss, kurz bevor sie aufeinandertreffen.
class _Haende extends CustomPainter {
  const _Haende();

  @override
  void paint(Canvas c, Size g) {
    void hand() {
      // Ärmel, Manschette, Hand.
      final arm = Path()
        ..moveTo(286, 800)
        ..cubicTo(300, 716, 338, 664, 398, 634)
        ..lineTo(446, 708)
        ..cubicTo(420, 736, 410, 762, 406, 800)
        ..close();
      c
        ..drawPath(arm.shift(const Offset(6, 8)), _v(0x55000000))
        ..drawPath(arm, _lauf(const Offset(290, 700), const Offset(440, 780), const [0xFF3C7A58, 0xFF1F4A35]))
        ..drawPath(
            Path()
              ..moveTo(386, 634)
              ..lineTo(424, 612)
              ..lineTo(470, 690)
              ..lineTo(434, 714)
              ..close(),
            _v(0xFFF7F1E0))
        ..drawCircle(const Offset(436, 690), 5, _v(0xFFDFAE4C));
      // Die Nuss.
      const nuss = Offset(498, 596);
      c
        ..save()
        ..translate(nuss.dx, nuss.dy)
        ..rotate(0.28)
        ..drawPath(Path()..addArc(const Rect.fromLTRB(-104, -92, 96, 92), math.pi / 2, math.pi), _lauf(const Offset(-104, -60), const Offset(10, 80), const [0xFF8A5A34, 0xFF4A2A16]));
      for (var i = 0; i < 9; i++) {
        final a = math.pi / 2 + 0.25 + i * 0.33;
        c.drawLine(Offset(-4 + math.cos(a) * 60, math.sin(a) * 56), Offset(-4 + math.cos(a) * 90, math.sin(a) * 83), _s(0x66301808, 3.4));
      }
      c
        ..drawOval(const Rect.fromLTRB(-34, -92, 26, 92), _v(0xFF5B3820))
        ..drawOval(const Rect.fromLTRB(-29, -83, 22, 83), _v(0xFFFFFBF0))
        ..drawOval(const Rect.fromLTRB(-17, -60, 15, 60), _lauf(const Offset(-17, 0), const Offset(15, 0), const [0xFFD9CDB6, 0xFFF4ECD8]))
        ..restore();
      // Finger um die Schale.
      final haut = _lauf(const Offset(400, 560), const Offset(500, 700), const [0xFFF3C9A6, 0xFFD79E76]);
      c.drawPath(
          Path()
            ..moveTo(414, 622)
            ..cubicTo(400, 588, 392, 560, 412, 540)
            ..cubicTo(424, 556, 428, 580, 444, 596)
            ..cubicTo(470, 620, 486, 652, 480, 672)
            ..cubicTo(474, 696, 462, 702, 452, 692)
            ..close(),
          haut);
      for (final (von, bis) in const [(Offset(410, 556), Offset(446, 520)), (Offset(414, 584), Offset(462, 552)), (Offset(428, 612), Offset(474, 588)), (Offset(448, 642), Offset(486, 626))]) {
        c
          ..drawLine(von, bis, _s(0xFFB97F5A, 33))
          ..drawLine(von, bis, _s(0xFFEFC19C, 28))
          ..drawLine(bis + const Offset(-3, -5), bis + const Offset(3, -9), _s(0x88FFF0E0, 6));
      }
    }

    hand();
    c
      ..save()
      ..translate(1200, 0)
      ..scale(-1, 1);
    hand();
    c.restore();
    // Gleich macht es Klack.
    for (final (a, b) in const [(Offset(600, 520), Offset(600, 478)), (Offset(566, 528), Offset(548, 492)), (Offset(634, 528), Offset(652, 492)), (Offset(600, 674), Offset(600, 712)), (Offset(570, 666), Offset(554, 700)), (Offset(630, 666), Offset(646, 700))]) {
      c
        ..drawLine(a, b, _s(0xFF3A1A12, 16))
        ..drawLine(a, b, _s(0xFFFFE0A3, 9));
    }
  }

  @override
  bool shouldRepaint(_Haende alt) => false;
}

/// Studio 2 am Abend: gepolsterte Wand, die Scheibe zum Regieraum, das rote Licht.
class _Studio extends CustomPainter {
  const _Studio();

  @override
  void paint(Canvas c, Size g) {
    const boden = 690.0;
    c.drawRect(Offset.zero & g, _lauf(Offset.zero, const Offset(0, boden), const [0xFF2B1512, 0xFF5A2A1E]));
    for (var y = 0.0; y < boden; y += 92) {
      for (var x = ((y / 92).round().isEven ? 0.0 : -46.0); x < 1600; x += 92) {
        c
          ..drawPath(
              Path()
                ..moveTo(x, y + 46)
                ..lineTo(x + 46, y)
                ..lineTo(x + 92, y + 46)
                ..lineTo(x + 46, y + 92)
                ..close(),
              _s(0x44120605, 3))
          ..drawCircle(Offset(x + 46, y + 46), 4, _v(0x66E8A24A));
      }
    }
    // Die Scheibe.
    const scheibe = Rect.fromLTRB(90, 150, 620, 520);
    c
      ..drawRect(scheibe.inflate(18), _v(0xFF3A2010))
      ..drawRect(scheibe, _lauf(scheibe.topLeft, scheibe.bottomRight, const [0xFFF2B96A, 0xFF9A5A2A]));
    for (var i = 0; i < 3; i++) {
      final m = Offset(210.0 + i * 145, 320);
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 124, height: 236), const Radius.circular(8)), _v(0xFF4A3B34))
        ..drawCircle(m.translate(0, -52), 46, _v(0xFF2A1F1C))
        ..drawCircle(m.translate(0, -52), 32, _v(0xFF8E4A2B))
        ..drawCircle(m.translate(0, -52), 12, _v(0xFFF4EFE2))
        ..drawRect(Rect.fromCenter(center: m.translate(0, 50), width: 84, height: 40), _v(0xFFFFE0A3));
    }
    c
      ..drawPath(Path()..addPolygon(const [Offset(150, 150), Offset(250, 150), Offset(120, 520), Offset(90, 520), Offset(90, 330)], true), _v(0x33FFFFFF))
      ..drawRect(const Rect.fromLTRB(0, boden, 1600, 900), _lauf(const Offset(0, boden), const Offset(0, 900), const [0xFF6E4224, 0xFF2E190E]))
      ..drawRect(const Rect.fromLTRB(0, boden - 22, 1600, boden + 4), _v(0xFF1F0E0A));
    for (var i = -12; i <= 12; i++) {
      c.drawLine(Offset(800 + i * 110, boden + 4), Offset(800 + i * 230, 900), _s(0x44180A06, 4));
    }
    // Tür mit der Lampe darüber.
    const tuer = Rect.fromLTRB(1220, 230, 1430, boden - 6);
    c
      ..drawRect(tuer.inflate(14), _v(0xFF2A140C))
      ..drawRect(tuer, _lauf(tuer.topLeft, tuer.bottomLeft, const [0xFF7A4526, 0xFF4A2614]))
      ..drawCircle(const Offset(1325, 340), 44, _v(0xFF1B2A2A))
      ..drawCircle(const Offset(1325, 340), 44, _s(0xFFB98550, 7))
      ..drawCircle(const Offset(1246, 480), 9, _v(0xFFDFAE4C));
    const lampe = Rect.fromLTRB(1200, 92, 1450, 176);
    c
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(lampe.center, 720, const [Color(0x99FF4A2C), Color(0x00FF4A2C)]))
      ..drawRRect(RRect.fromRectAndRadius(lampe.inflate(9), const Radius.circular(16)), _v(0xFF1A0D0A))
      ..drawRRect(RRect.fromRectAndRadius(lampe, const Radius.circular(11)), _lauf(lampe.topLeft, lampe.bottomLeft, const [0xFFFF8A66, 0xFFD6281A]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(lampe.left + 14, lampe.top + 9, lampe.right - 14, lampe.top + 26), const Radius.circular(8)), _v(0x55FFFFFF))
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(const Offset(800, 400), 1000, const [Color(0x00000000), Color(0xBB0A0403)], const [0.4, 1]));
  }

  @override
  bool shouldRepaint(_Studio alt) => false;
}
