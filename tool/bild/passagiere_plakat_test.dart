// Malt Plakat und Hintergrund von „Blinde Passagiere“ für die Startseite:
//   flutter test --no-pub tool/bild/passagiere_plakat_test.dart
//   →  build/plakate/passagiere.png (freigestellt, 1200 × 800) und build/kulissen/passagiere_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/passagiere/schiff.dart';
import 'package:mordakte/passagiere/vorrat.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/pfade.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/party_widgets/hilfe.dart';
import '../../test/passagiere/passagier_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  Future<void> male(WidgetTester t, String datei, Size groesse, Widget bild) async {
    final rahmen = GlobalKey();
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), color: Colors.transparent, home: RepaintBoundary(key: rahmen, child: Material(type: MaterialType.transparency, child: bild))));
    await t.pump(const Duration(milliseconds: 100));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      b.dispose();
    });
  }

  testWidgets('Plakat', (t) async {
    final v = passagiervorrat();
    LookDef wer(String vorname) => v.leute.firstWhere((p) => p.vorname == vorname).look;
    Widget person(LookDef l, double x, double y, double g, [PortraitStimmung s = PortraitStimmung.freundlich]) => Positioned(left: x - g / 2, top: y, child: Portrait(look: l, size: g, background: false, stimmung: s));
    await male(
      t,
      'build/plakate/passagiere.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Bullauge())),
          person(wer('Henny'), 372, 214, 372),
          person(wer('Nepomuk'), 200, 262, 356, PortraitStimmung.erschrocken),
          const Positioned.fill(child: CustomPaint(painter: _Kofferdeckel())),
          person(wer('Mieke'), 958, 226, 372, PortraitStimmung.erschrocken),
          const Positioned.fill(child: CustomPaint(painter: _Koffer())),
          person(kapitaenin, 626, 62, 548),
          const Positioned.fill(child: CustomPaint(painter: _Tisch())),
        ],
      ),
    );
  });

  testWidgets('Die Kormoran im Hafen', (t) async {
    await male(t, 'build/kulissen/passagiere_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: Schiffbild(hafen: true)));
  });
}

/// Ein großes Bullauge, dahinter Abendhimmel und Meer.
class _Bullauge extends CustomPainter {
  const _Bullauge();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 356), aussen = Rect.fromLTRB(62, 30, 1138, 690);
    final messing = Paint()..shader = ui.Gradient.linear(aussen.topLeft, aussen.bottomRight, const [Color(0xFFFFE9AE), Color(0xFFD29B3C), Color(0xFF8A5A1E), Color(0xFFE8BE62)], const [0, 0.35, 0.7, 1]);
    c
      ..drawOval(aussen.shift(const Offset(0, 14)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16))
      ..drawOval(aussen, messing)
      ..drawOval(aussen.deflate(5), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0x88FFF6D8));
    final innen = aussen.deflate(44);
    c
      ..save()
      ..clipPath(Path()..addOval(innen))
      ..drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topCenter, Offset(m.dx, 520), const [Color(0xFF0C2B45), Color(0xFF2F6A78), Color(0xFFF0A868)], const [0, 0.5, 1]))
      ..drawCircle(const Offset(330, 170), 62, Paint()..color = const Color(0x33FFF0C8))
      ..drawCircle(const Offset(330, 170), 34, Paint()..color = const Color(0xFFFFF0C8))
      ..drawRect(Rect.fromLTRB(innen.left, 500, innen.right, innen.bottom), Paint()..shader = ui.Gradient.linear(const Offset(0, 500), const Offset(0, 660), const [Color(0xFF1F6470), Color(0xFF062029)]));
    final z = math.Random(4);
    for (var i = 0; i < 40; i++) {
      c.drawCircle(Offset(120 + z.nextDouble() * 960, 80 + z.nextDouble() * 230), 0.9 + z.nextDouble() * 1.6, Paint()..color = const Color(0xCCFFF6DC));
    }
    for (var i = 0; i < 46; i++) {
      final y = 506 + z.nextDouble() * 150, x = 100 + z.nextDouble() * 980, w = 14 + (y - 500) * 0.3;
      c.drawLine(Offset(x, y), Offset(x + w, y), Paint()..color = const Color(0x55FFE3B0)..strokeWidth = 2.2..strokeCap = StrokeCap.round);
    }
    c
      ..drawOval(innen, Paint()..shader = ui.Gradient.radial(m, 560, const [Color(0x00000000), Color(0x00000000), Color(0x99041218)], const [0, 0.66, 1]))
      ..restore()
      ..drawOval(innen, Paint()..style = PaintingStyle.stroke..strokeWidth = 7..color = const Color(0xFF6D4513));
    for (var i = 0; i < 16; i++) {
      final w = i * math.pi / 8 + 0.1, o = m + Offset(math.cos(w) * (aussen.width / 2 - 23), 4 + math.sin(w) * (aussen.height / 2 - 23));
      c
        ..drawCircle(o + const Offset(1, 3), 11, Paint()..color = const Color(0x66361F06))
        ..drawCircle(o, 11, Paint()..color = const Color(0xFFF4D27C))
        ..drawCircle(o - const Offset(3, 3), 4, Paint()..color = const Color(0xFFFFF4CF));
    }
  }

  @override
  bool shouldRepaint(_Bullauge alt) => false;
}

class _Kofferdeckel extends CustomPainter {
  const _Kofferdeckel();

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..translate(968, 402)
      ..rotate(0.07);
    final r = RRect.fromRectAndRadius(const Rect.fromLTRB(-176, -206, 176, 120), const Radius.circular(26));
    c
      ..drawRRect(r.shift(const Offset(4, 10)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawRRect(r, Paint()..color = const Color(0xFF7A4522))
      ..drawRRect(r.deflate(14), Paint()..shader = ui.Gradient.linear(const Offset(0, -200), const Offset(0, 120), const [Color(0xFFB9CFC4), Color(0xFF5F8D86)]))
      ..restore();
  }

  @override
  bool shouldRepaint(_Kofferdeckel alt) => false;
}

/// Ein Schrankkoffer mit Aufklebern, in dem jemand mitfährt.
class _Koffer extends CustomPainter {
  const _Koffer();

  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(780, 470, 1158, 740);
    final rund = RRect.fromRectAndRadius(r, const Radius.circular(18));
    c
      ..drawRRect(rund.shift(const Offset(3, 12)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawRRect(rund, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFC07A42), Color(0xFF8E5029), Color(0xFF5E3017)], const [0, 0.55, 1]));
    for (final x in const [850.0, 1064.0]) {
      c
        ..drawRect(Rect.fromLTWH(x, 470, 26, 270), Paint()..color = const Color(0xFF4B2611))
        ..drawRect(Rect.fromLTWH(x + 3, 470, 3, 270), Paint()..color = const Color(0x44FFD9A8))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 6, 500, 38, 30), const Radius.circular(5)), Paint()..color = const Color(0xFFE2B95F))
        ..drawRect(Rect.fromLTWH(x + 6, 508, 14, 14), Paint()..color = const Color(0xFF4B2611));
    }
    for (final (x, y, a, b) in const [(780.0, 470.0, 1, 1), (1158.0, 470.0, -1, 1), (780.0, 740.0, 1, -1), (1158.0, 740.0, -1, -1)]) {
      c.drawPath(Path()..moveTo(x, y)..lineTo(x + 46.0 * a, y)..quadraticBezierTo(x + 40.0 * a, y + 40.0 * b, x, y + 46.0 * b)..close(), Paint()..color = const Color(0xFFE2B95F));
    }
    void kleber(Offset o, double w, void Function() bild) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w);
      bild();
      c.restore();
    }

    kleber(const Offset(970, 566), -0.1, () {
      c
        ..drawCircle(Offset.zero, 43, Paint()..color = const Color(0xFFFFF3DC))
        ..drawCircle(Offset.zero, 37, Paint()..color = const Color(0xFF1B6A74))
        ..drawPath(Path()..addPolygon(const [Offset(0, -26), Offset(20, 8), Offset(0, 8)], true), Paint()..color = const Color(0xFFFFF3DC))
        ..drawPath(Path()..addPolygon(const [Offset(-4, -18), Offset(-4, 8), Offset(-19, 8)], true), Paint()..color = const Color(0xFFF2C14E))
        ..drawPath(Path()..moveTo(-25, 13)..lineTo(25, 13)..quadraticBezierTo(14, 26, 0, 26)..quadraticBezierTo(-14, 26, -25, 13)..close(), Paint()..color = const Color(0xFFD9533C));
    });
    kleber(const Offset(1112, 634), 0.12, () {
      c
        ..drawRect(const Rect.fromLTWH(-34, -26, 68, 52), Paint()..color = const Color(0xFFFFF3DC))
        ..drawRect(const Rect.fromLTWH(-29, -21, 58, 42), Paint()..color = const Color(0xFFF0A868))
        ..drawCircle(const Offset(9, -2), 11, Paint()..color = const Color(0xFFFFF0C8))
        ..drawPath(Path()..addPolygon(const [Offset(-29, 21), Offset(-9, -8), Offset(12, 21)], true), Paint()..color = const Color(0xFF14525B));
    });
    kleber(const Offset(958, 672), 0.06, () {
      c
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-48, -20, 96, 40), const Radius.circular(20)), Paint()..color = const Color(0xFFD9533C))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-43, -15, 86, 30), const Radius.circular(15)), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0xFFFFF3DC));
      for (var i = -2; i <= 2; i++) {
        c.drawCircle(Offset(i * 15.0, 0), 3.4, Paint()..color = const Color(0xFFFFF3DC));
      }
    });
  }

  @override
  bool shouldRepaint(_Koffer alt) => false;
}

/// Vorn das Tischtuch, Teller, eine Glosche und eine Fahrkarte, die nicht stimmt.
class _Tisch extends CustomPainter {
  const _Tisch();

  @override
  void paint(Canvas c, Size s) {
    const platte = Rect.fromLTRB(30, 588, 880, 716);
    final tuch = Path()
      ..moveTo(platte.left, platte.center.dy)
      ..arcTo(platte, math.pi, -math.pi, false)
      ..lineTo(platte.right - 14, 764);
    for (var i = 0; i < 10; i++) {
      final x = platte.right - 14 - i * 82.2;
      tuch.quadraticBezierTo(x - 41, i.isEven ? 790 : 752, x - 82.2, 768);
    }
    tuch.close();
    c
      ..drawPath(tuch.shift(const Offset(0, 8)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawPath(tuch, Paint()..shader = ui.Gradient.linear(const Offset(0, 650), const Offset(0, 780), const [Color(0xFFF1E5C8), Color(0xFFBFA97C)]));
    for (var i = 1; i < 16; i++) {
      final x = platte.left + i * 53.0, t = (x - platte.center.dx) / (platte.width / 2), y = platte.center.dy + math.sqrt(math.max(0, 1 - t * t)) * platte.height / 2;
      c.drawLine(Offset(x, y), Offset(x + t * 8, 772), Paint()..color = const Color(0x33806A3E)..strokeWidth = 5);
    }
    c
      ..drawOval(platte, Paint()..shader = ui.Gradient.radial(platte.center, 430, const [Color(0xFFFFFDF6), Color(0xFFFAF0DA)]))
      ..drawOval(platte.deflate(9), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0x88E2B95F));
    void teller(double x, double y, double g) {
      final o = Rect.fromCenter(center: Offset(x, y), width: 150 * g, height: 40 * g);
      c
        ..drawOval(o.shift(Offset(0, 7 * g)), Paint()..color = const Color(0x33000000))
        ..drawOval(o, Paint()..color = const Color(0xFFFFFFFF))
        ..drawOval(o.deflate(5 * g), Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4 * g..color = const Color(0xFF2C7F8C))
        ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 96 * g, height: 23 * g), Paint()..color = const Color(0xFFF1ECE0));
    }

    teller(170, 640, 1);
    teller(716, 636, 0.94);
    // Die silberne Haube in der Mitte
    final h = Rect.fromCenter(center: const Offset(420, 640), width: 230, height: 196);
    c
      ..drawOval(Rect.fromCenter(center: const Offset(420, 652), width: 296, height: 52), Paint()..color = const Color(0x44000000))
      ..drawOval(Rect.fromCenter(center: const Offset(420, 643), width: 290, height: 48), Paint()..shader = ui.Gradient.linear(const Offset(276, 0), const Offset(566, 0), const [Color(0xFF8B999E), Color(0xFFF4F8F9), Color(0xFF9FABB0)], const [0, 0.4, 1]))
      ..drawArc(h, math.pi, math.pi, true, Paint()..shader = ui.Gradient.linear(h.topLeft, h.centerRight, const [Color(0xFF9FB0B6), Color(0xFFFFFFFF), Color(0xFFA9B7BC), Color(0xFF6C7C83)], const [0, 0.32, 0.6, 1]))
      ..drawOval(Rect.fromCenter(center: const Offset(420, 640), width: 230, height: 30), Paint()..color = const Color(0xFF7F8E94))
      ..drawCircle(const Offset(420, 536), 13, Paint()..color = const Color(0xFFE2B95F))
      ..drawCircle(const Offset(416, 532), 4.4, Paint()..color = const Color(0xFFFFF4CF))
      ..drawArc(h.deflate(22), 3.5, 0.75, false, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 9..color = const Color(0xBBFFFFFF));
    // Die Karte mit dem Fragezeichen
    c
      ..save()
      ..translate(604, 676)
      ..rotate(-0.13);
    const k = Rect.fromLTWH(-118, -50, 236, 100);
    var karte = Path()..addRect(k);
    for (var i = 0; i < 7; i++) {
      for (final x in [k.left, k.right]) {
        karte = verschneide(PathOperation.difference, karte, Path()..addOval(Rect.fromCircle(center: Offset(x, k.top + 8 + i * 14), radius: 5)));
      }
    }
    c
      ..drawPath(karte.shift(const Offset(3, 9)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawPath(karte, Paint()..color = const Color(0xFFF7E3A4))
      ..drawRect(k.deflate(12), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = const Color(0xFF2C7F8C))
      ..drawLine(const Offset(46, -38), const Offset(46, 38), Paint()..color = const Color(0xFF2C7F8C)..strokeWidth = 2.4);
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(-90, -20.0 + i * 19), Offset(20.0 - i * 24, -20.0 + i * 19), Paint()..color = const Color(0xAA14323A)..strokeWidth = 6..strokeCap = StrokeCap.round);
    }
    final frage = TextPainter(text: TextSpan(text: '?', style: MRohSchrift.titel.copyWith(fontSize: 74, height: 1, color: const Color(0xFFC93A28))), textDirection: TextDirection.ltr)..layout();
    frage.paint(c, Offset(76 - frage.width / 2, -frage.height / 2));
    c.restore();
  }

  @override
  bool shouldRepaint(_Tisch alt) => false;
}
