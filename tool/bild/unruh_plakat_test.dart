// Malt Plakat und Hintergrund vom „Haus Unruh“ für die Startseite:
//   flutter test --no-pub tool/bild/unruh_plakat_test.dart
//   →  build/plakate/unruh.png (freigestellt, 1200 × 800) und build/kulissen/unruh_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/pfade.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte/unruh/am_schrank/krone.dart' show Uhrziffern;
import 'package:mordakte/unruh/am_schrank/teile.dart' show Knopfgrund;
import 'package:mordakte/unruh/bild/geheimzeichen.dart';
import 'package:mordakte/unruh/bild/holz.dart';
import 'package:mordakte/unruh/hausplan.dart' show Schrankbild;
import 'package:mordakte/unruh/zwillinge.dart';

import '../../test/party_widgets/hilfe.dart';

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
    await male(
      t,
      'build/plakate/unruh.png',
      const Size(1200, 800),
      const Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _Zimmer())),
          Positioned.fill(
            child: ClipPath(
              clipper: _Seite(links: true),
              child: Stack(children: [Positioned(left: 168, top: 96, child: Portrait(look: anselmUnruh, size: 470, background: false))]),
            ),
          ),
          Positioned.fill(
            child: ClipPath(
              clipper: _Seite(links: false),
              child: Stack(children: [Positioned(left: 562, top: 96, child: Portrait(look: wilhelmineUnruh, size: 470, background: false))]),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _Vorn())),
          Positioned(left: 476, top: 566, width: 248, height: 92, child: Uhrziffern(42)),
        ],
      ),
    );
  });

  testWidgets('Hinter der Wand', (t) async {
    await male(t, 'build/kulissen/unruh_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Haus()));
  });
}

const _m = Offset(600, 370), _r = 330.0;

/// Kopf und Schultern bleiben auf ihrer Seite der Wand, unten rundet sie der Kreis ab.
class _Seite extends CustomClipper<Path> {
  const _Seite({required this.links});
  final bool links;

  @override
  Path getClip(Size s) {
    final kreis = Path()
      ..addOval(Rect.fromCircle(center: _m, radius: _r))
      ..addRect(Rect.fromLTRB(_m.dx - _r, 0, _m.dx + _r, _m.dy));
    return verschneide(PathOperation.intersect, kreis, Path()..addRect(links ? const Rect.fromLTRB(0, 0, 586, 800) : const Rect.fromLTRB(614, 0, 1200, 800)));
  }

  @override
  bool shouldReclip(_Seite alt) => false;
}

void _tapete(Canvas c, Rect r, Color farbe) {
  c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [Color.lerp(farbe, Colors.white, 0.18)!, Color.lerp(farbe, Colors.black, 0.2)!]));
  final p = Paint()
    ..color = const Color(0x2EFFE9C8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  for (var y = 0; y * 58 < r.height; y++) {
    for (var x = 0; x * 58 < r.width + 58; x++) {
      final o = r.topLeft + Offset(x * 58 + (y.isOdd ? 29 : 0), y * 58 + 26);
      c
        ..drawArc(Rect.fromCenter(center: o, width: 24, height: 30), math.pi, math.pi, false, p)
        ..drawLine(o, o + const Offset(0, 17), p);
    }
  }
}

/// Zwei Zimmer in einem Kreis, links Holz, rechts Tapete, dazwischen die Wand.
class _Zimmer extends CustomPainter {
  const _Zimmer();

  @override
  void paint(Canvas c, Size s) {
    final kreis = Rect.fromCircle(center: _m, radius: _r);
    c
      ..save()
      ..clipPath(Path()..addOval(kreis));
    maleHolz(c, Rect.fromLTRB(kreis.left, kreis.top, _m.dx, kreis.bottom), saat: 9, von: Holz.hell, bis: Holz.dunkel);
    c.drawCircle(const Offset(400, 250), 300, Paint()..shader = ui.Gradient.radial(const Offset(400, 250), 300, const [Color(0x88FFD07A), Color(0x00FFD07A)]));
    _tapete(c, Rect.fromLTRB(_m.dx, kreis.top, kreis.right, kreis.bottom), const Color(0xFF7A5AA0));
    c
      ..drawCircle(const Offset(800, 250), 300, Paint()..shader = ui.Gradient.radial(const Offset(800, 250), 300, const [Color(0x66FFE2B0), Color(0x00FFE2B0)]))
      ..restore()
      ..drawCircle(_m, _r, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xCCF9E2AA));
    // Die Wand im Schnitt: Putz, Latten, Putz.
    final wand = Rect.fromLTRB(584, kreis.top - 26, 616, kreis.bottom);
    c
      ..drawRect(wand, Paint()..color = const Color(0xFFE9DCC2))
      ..drawRect(wand.deflate(7), Paint()..color = const Color(0xFFB07A4A));
    for (var y = wand.top + 12; y < wand.bottom - 20; y += 30) {
      c.drawRect(Rect.fromLTWH(wand.left + 7, y, 18, 4), Paint()..color = const Color(0xFF6B4526));
    }
    c.drawRect(wand, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFF3B2416));
  }

  @override
  bool shouldRepaint(_Zimmer alt) => false;
}

void _buch(Canvas c, Rect r) {
  for (final d in [-1, 1]) {
    final seite = Path()
      ..moveTo(r.center.dx, r.top + 14)
      ..quadraticBezierTo(r.center.dx + d * r.width * 0.25, r.top - 14, r.center.dx + d * r.width / 2, r.top + 8)
      ..lineTo(r.center.dx + d * r.width / 2, r.bottom - 12)
      ..quadraticBezierTo(r.center.dx + d * r.width * 0.25, r.bottom - 34, r.center.dx, r.bottom)
      ..close();
    c
      ..drawPath(seite.shift(const Offset(0, 9)), Paint()..color = const Color(0xFF8E2F2A))
      ..drawPath(seite, Paint()..shader = ui.Gradient.linear(r.center, Offset(r.center.dx + d * r.width / 2, r.center.dy), const [Color(0xFFD9CCAE), Color(0xFFFBF4E2)], const [0, 0.35]))
      ..drawPath(seite, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFF3B2416));
  }
}

/// Vorn liegt, was jeder in der Hand hat: vier Tasten, die Uhr, das Handbuch.
class _Vorn extends CustomPainter {
  const _Vorn();

  @override
  void paint(Canvas c, Size s) {
    for (final (i, z) in const [14, 6, 20].indexed) {
      c
        ..save()
        ..translate(236 + i * 70, 566 + i * 14)
        ..rotate(-0.12 + i * 0.04);
      const Knopfgrund().paint(c, const Size.square(78));
      maleZeichen(c, const Rect.fromLTWH(17, 17, 44, 44), z, Holz.tinte);
      c.restore();
    }
    const buch = Rect.fromLTWH(706, 556, 236, 122);
    _buch(c, buch);
    for (var i = 0; i < 4; i++) {
      final y = 584.0 + i * 20;
      c
        ..drawLine(Offset(726, y), Offset(802, y + 3), Paint()..color = const Color(0xAA2B4A8C)..strokeWidth = 4..strokeCap = StrokeCap.round)
        ..drawLine(Offset(846, y + 3), Offset(916, y), Paint()..color = const Color(0xAA2B4A8C)..strokeWidth = 4..strokeCap = StrokeCap.round);
    }
    const uhr = Rect.fromLTRB(462, 552, 738, 672);
    c
      ..drawRRect(RRect.fromRectAndRadius(uhr.shift(const Offset(0, 8)), const Radius.circular(20)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10))
      ..drawRRect(RRect.fromRectAndRadius(uhr, const Radius.circular(20)), messing(uhr))
      ..drawRRect(RRect.fromRectAndRadius(uhr.deflate(10), const Radius.circular(12)), Paint()..color = const Color(0xFF120B07));
    for (final o in [uhr.topLeft + const Offset(9, 9), uhr.topRight + const Offset(-9, 9), uhr.bottomLeft + const Offset(9, -9), uhr.bottomRight + const Offset(-9, -9)]) {
      maleSchraube(c, o, 4);
    }
  }

  @override
  bool shouldRepaint(_Vorn alt) => false;
}

/// Das Haus im Schnitt: links steht ein Schrank, aus dem Licht fällt, rechts liegt das Handbuch unter einer Lampe.
class _Haus extends CustomPainter {
  const _Haus();

  @override
  void paint(Canvas c, Size s) {
    const boden = 742.0;
    _tapete(c, const Rect.fromLTRB(0, 0, 800, boden), const Color(0xFF6E3F2C));
    _tapete(c, const Rect.fromLTRB(800, 0, 1600, boden), const Color(0xFF4F3870));
    maleHolz(c, const Rect.fromLTRB(0, boden, 1600, 900), saat: 4, quer: true, von: Holz.mitte, bis: Holz.tief);
    for (var i = 1; i < 4; i++) {
      c.drawLine(Offset(0, boden + i * i * 14), Offset(1600, boden + i * i * 14), Paint()..color = const Color(0x66140B05)..strokeWidth = 3);
    }
    for (final x in const [0.0, 800.0]) {
      final leiste = Rect.fromLTRB(x, boden - 34, x + 800, boden);
      c
        ..drawRect(leiste, Paint()..shader = ui.Gradient.linear(leiste.topCenter, leiste.bottomCenter, const [Holz.glanz, Holz.mitte]))
        ..drawLine(leiste.topLeft, leiste.topRight, Paint()..color = const Color(0x99140B05)..strokeWidth = 3);
    }
    // Drei Schränke, der mittlere offen.
    for (final (x, y, b, saat, offen) in const [(20.0, 214.0, 250.0, 3, false), (520.0, 230.0, 240.0, 7, false), (222.0, 108.0, 340.0, 5, true)]) {
      c
        ..save()
        ..translate(x, y);
      Schrankbild(saat, offen: offen).paint(c, Size(b, 780 - y));
      c.restore();
    }
    const licht = Offset(392, 470);
    c.drawCircle(licht, 420, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(licht, 420, const [Color(0x55FFCB6B), Color(0x00FFCB6B)]));
    // Der Schreibtisch nebenan.
    final platte = Rect.fromLTWH(960, 560, 520, 30);
    for (final x in const [990.0, 1410.0]) {
      maleHolz(c, Rect.fromLTRB(x, 588, x + 42, 790), saat: 2, von: Holz.mitte, bis: Holz.dunkel);
    }
    maleHolz(c, Rect.fromLTRB(1010, 588, 1440, 640), saat: 8, quer: true, von: Holz.mitte, bis: Holz.dunkel);
    maleHolz(c, platte, radius: 5, saat: 6, quer: true, von: Holz.glanz, bis: Holz.hell);
    _buch(c, const Rect.fromLTWH(1060, 486, 250, 82));
    // Ein Regal voller Handbücher.
    final z = math.Random(5);
    for (final y in const [214.0, 356.0]) {
      var x = 984.0;
      while (x < 1330) {
        final b = 22.0 + z.nextInt(18), h = 78.0 + z.nextInt(34), f = const [Color(0xFF8E2F2A), Color(0xFF2E5B57), Color(0xFFB98A3A), Color(0xFF3B4C7A), Color(0xFFE4D6B8)][z.nextInt(5)];
        c
          ..drawRect(Rect.fromLTWH(x, y - h, b, h), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + b, 0), [Color.lerp(f, Colors.white, 0.12)!, Color.lerp(f, Colors.black, 0.25)!]))
          ..drawRect(Rect.fromLTWH(x + 4, y - h + 12, b - 8, 4), Paint()..color = const Color(0x99F9E2AA));
        x += b + 2;
      }
      maleHolz(c, Rect.fromLTWH(960, y, 400, 16), saat: 3, quer: true, von: Holz.glanz, bis: Holz.mitte);
    }
    // Die Lampe.
    const o = Offset(1408, 420);
    c
      ..drawLine(const Offset(1408, 440), const Offset(1408, 556), Paint()..color = Holz.messing..strokeWidth = 9)
      ..drawOval(Rect.fromCenter(center: const Offset(1408, 558), width: 96, height: 18), Paint()..color = Holz.messingTief)
      ..drawPath(Path()..addPolygon(const [Offset(1366, 372), Offset(1450, 372), Offset(1484, 448), Offset(1332, 448)], true), Paint()..shader = ui.Gradient.linear(const Offset(1408, 372), const Offset(1408, 448), const [Color(0xFF3F8A63), Color(0xFFBFE8B0)]))
      ..drawCircle(o.translate(0, 60), 380, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o.translate(0, 60), 380, const [Color(0x66FFE2A8), Color(0x00FFE2A8)]));
    // Die Wand dazwischen, quer durch das ganze Haus.
    const wand = Rect.fromLTRB(776, 0, 824, boden + 40);
    c
      ..drawRect(wand, Paint()..color = const Color(0xFFD9CBAE))
      ..drawRect(wand.deflate(11), Paint()..color = const Color(0xFF8A5C36));
    for (var y = 20.0; y < 760; y += 44) {
      c.drawRect(Rect.fromLTWH(787, y, 26, 7), Paint()..color = const Color(0xFF4A2E1A));
    }
    c
      ..drawRect(wand, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF24150C))
      // Zu den Rändern hin wird es Nacht.
      ..drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.radial(const Offset(800, 420), 980, const [Color(0x00140D1C), Color(0x33140D1C), Color(0xCC140D1C)], const [0, 0.55, 1]));
  }

  @override
  bool shouldRepaint(_Haus alt) => false;
}
