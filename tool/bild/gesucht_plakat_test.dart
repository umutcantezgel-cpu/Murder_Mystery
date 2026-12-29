// Malt Plakat und Hintergrund von „Gesucht!“ für die Startseite:
//   flutter test --no-pub tool/bild/gesucht_plakat_test.dart
//   →  build/plakate/gesucht.png (freigestellt, 1200 × 800) und build/kulissen/gesucht_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/gesucht/teile.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../test/gesucht/gesucht_hilfe.dart';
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
    final leute = gesichter().leute.values.toList();
    Widget person(LookDef l, double x, double y, double g, {double dreh = 0, PortraitStimmung s = PortraitStimmung.freundlich}) => Positioned(
      left: x - g / 2,
      top: y,
      child: Transform.rotate(angle: dreh, child: Portrait(look: l, size: g, background: false, stimmung: s)),
    );
    await male(
      t,
      'build/plakate/gesucht.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Strahlen())),
          person(leute[4].look, 235, 215, 430, dreh: -0.09, s: PortraitStimmung.erschrocken),
          person(leute[5].look, 965, 215, 430, dreh: 0.09, s: PortraitStimmung.erschrocken),
          person(leute[3].look, 600, 190, 560),
          const Positioned.fill(child: CustomPaint(painter: _Handy())),
          const Positioned.fill(child: CustomPaint(painter: _Tisch())),
        ],
      ),
    );
  });

  testWidgets('Die Wand auf dem Revier', (t) async {
    await male(t, 'build/kulissen/gesucht_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Revier()));
  });
}

/// Gelbe Strahlen, dazu Ausrufe links und rechts.
class _Strahlen extends CustomPainter {
  const _Strahlen();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 420);
    final p = Path();
    for (var i = 0; i < 18; i++) {
      final a = i * math.pi / 9, b = a + math.pi / 18;
      p
        ..moveTo(m.dx, m.dy)
        ..lineTo(m.dx + math.cos(a) * 760, m.dy + math.sin(a) * 760)
        ..lineTo(m.dx + math.cos(b) * 760, m.dy + math.sin(b) * 760)
        ..close();
    }
    c.drawPath(p, Paint()..shader = ui.Gradient.radial(m, 430, const [Color(0xCCFFCF66), Color(0x00FFCF66)]));
    // Was die beiden an den Seiten rufen, versteht kein Mensch.
    for (final (x, y, g, wort, dreh) in const [(118.0, 150.0, 118.0, '?!', -0.25), (1082.0, 150.0, 118.0, '!?', 0.25), (330.0, 90.0, 66.0, '!', -0.1), (872.0, 92.0, 66.0, '?', 0.12)]) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(dreh);
      final zipfel = Path()
        ..moveTo(-g * 0.22, g * 0.4)
        ..lineTo(x < 600 ? g * 0.42 : -g * 0.42, g * 0.95)
        ..lineTo(g * 0.26, g * 0.38)
        ..close();
      for (final (weg, farbe) in const [(Offset(5, 7), Color(0xFF4A2508)), (Offset.zero, Color(0xFFFFF6E0))]) {
        c
          ..drawOval(Rect.fromCenter(center: weg, width: g * 1.5, height: g * 1.16), Paint()..color = farbe)
          ..drawPath(zipfel.shift(weg), Paint()..color = farbe);
      }
      final tp = TextPainter(text: TextSpan(text: wort, style: MRohSchrift.titel.copyWith(fontSize: g * 0.8, height: 1, color: const Color(0xFFB3261E))), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Strahlen alt) => false;
}

/// Das Handy quer vor der Stirn, von zwei Händen gehalten. Darauf die gesuchte Schnecke.
class _Handy extends CustomPainter {
  const _Handy();

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..translate(600, 312)
      ..rotate(-0.035);
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 430, height: 214), const Radius.circular(30));
    c
      ..drawRRect(r.shift(const Offset(6, 12)), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawRRect(r, Paint()..color = const Color(0xFF1B1D22))
      ..drawRRect(r.deflate(3), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFF5A5F69))
      ..drawRRect(r.deflate(15), Paint()..shader = ui.Gradient.linear(const Offset(0, -100), const Offset(0, 100), const [Color(0xFF55A862), Color(0xFF2C7440)]));
    _schnecke(c);
    // Die Hände greifen von beiden Seiten zu.
    for (final seite in const [-1.0, 1.0]) {
      c
        ..save()
        ..scale(seite, 1);
      const haut = Color(0xFF8A5A3C), dunkel = Color(0xFF6A4129);
      // Von der Schulter über den Ellbogen zur Hand.
      final arm = Path()
        ..moveTo(178, 322)
        ..quadraticBezierTo(318, 300, 306, 196)
        ..quadraticBezierTo(296, 96, 250, 40);
      final pinsel = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      c
        ..drawPath(arm, pinsel..strokeWidth = 98..color = const Color(0xFF7A3E1C))
        ..drawPath(arm, pinsel..strokeWidth = 90..color = const Color(0xFFB4632F))
        ..drawPath(arm.shift(const Offset(-14, -6)), pinsel..strokeWidth = 34..color = const Color(0x44F2A468))
        ..drawOval(Rect.fromCenter(center: const Offset(236, 0), width: 92, height: 124), Paint()..color = haut);
      for (var i = 0; i < 4; i++) {
        final f = RRect.fromRectAndRadius(Rect.fromLTWH(166, -56 + i * 29.0, 66, 25), const Radius.circular(13));
        c
          ..drawRRect(f, Paint()..color = haut)
          ..drawRRect(f, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = dunkel);
      }
      c.restore();
    }
    c.restore();
  }

  void _schnecke(Canvas c) {
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF3A230F);
    final leib = Path()
      ..moveTo(-116, 62)
      ..quadraticBezierTo(-40, 40, 52, 48)
      ..quadraticBezierTo(74, 30, 78, -18)
      ..quadraticBezierTo(104, -44, 122, -12)
      ..quadraticBezierTo(126, 44, 84, 66)
      ..close();
    c
      ..drawPath(leib, Paint()..color = const Color(0xFFF3D79A))
      ..drawPath(leib, strich)
      ..drawLine(const Offset(92, -34), const Offset(84, -66), strich)
      ..drawLine(const Offset(112, -32), const Offset(122, -64), strich)
      ..drawCircle(const Offset(84, -68), 8, Paint()..color = const Color(0xFF3A230F))
      ..drawCircle(const Offset(122, -66), 8, Paint()..color = const Color(0xFF3A230F))
      ..drawCircle(const Offset(-14, -8), 62, Paint()..color = const Color(0xFFE08A2B));
    final haus = Path();
    for (var i = 0; i <= 90; i++) {
      final a = i / 90 * math.pi * 5, g = 60 * (1 - i / 100);
      final p = Offset(-14 + math.cos(a) * g, -8 + math.sin(a) * g);
      i == 0 ? haus.moveTo(p.dx, p.dy) : haus.lineTo(p.dx, p.dy);
    }
    c
      ..drawPath(haus, strich)
      ..drawArc(const Rect.fromLTWH(96, 4, 22, 18), 0.3, 2.2, false, strich..strokeWidth = 4);
  }

  @override
  bool shouldRepaint(_Handy alt) => false;
}

/// Der Tisch davor, mit Karteikarten und einer Klingel.
class _Tisch extends CustomPainter {
  const _Tisch();

  @override
  void paint(Canvas c, Size s) {
    final z = math.Random(5);
    final platte = Path()
      ..moveTo(0, 660)
      ..quadraticBezierTo(600, 590, 1200, 660)
      ..lineTo(1200, 800)
      ..lineTo(0, 800)
      ..close();
    // Am Rechner steht das Plakat rechts im Bild: Der Tisch läuft links und rechts weich aus.
    c
      ..saveLayer(Offset.zero & s, Paint())
      ..drawPath(platte.shift(const Offset(0, -9)), Paint()..color = const Color(0xFFD9A05A))
      ..drawPath(platte, Paint()..shader = ui.Gradient.linear(const Offset(0, 620), const Offset(0, 800), const [Color(0xFFA8682F), Color(0xFF5E3414)]))
      ..save()
      ..clipPath(platte);
    for (var i = 0; i < 26; i++) {
      final y = 640 + z.nextDouble() * 160, x = z.nextDouble() * 1100;
      c.drawLine(Offset(x, y), Offset(x + 80 + z.nextDouble() * 220, y + 3), Paint()..strokeWidth = 2..color = const Color(0x33401C06));
    }
    c.restore();
    for (final (x, y, dreh, farbe) in const [(150.0, 716.0, -0.2, Color(0xFF8C2F2B)), (252.0, 736.0, 0.12, Color(0xFF2B6A8C)), (930.0, 736.0, -0.1, Color(0xFF4E7A35)), (1046.0, 712.0, 0.18, Color(0xFFB0397A))]) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 128, height: 78), const Radius.circular(5));
      c
        ..save()
        ..translate(x, y)
        ..rotate(dreh)
        ..drawRRect(r.shift(const Offset(4, 6)), Paint()..color = const Color(0x55000000))
        ..drawRRect(r, Paint()..color = const Color(0xFFF7EFDC))
        ..drawRect(const Rect.fromLTWH(-64, -30, 128, 13), Paint()..color = farbe);
      for (var i = 0; i < 3; i++) {
        c.drawRect(Rect.fromLTWH(-50, -6 + i * 13, 100 - i * 18, 4), Paint()..color = const Color(0x553A2414));
      }
      c.restore();
    }
    c
      ..drawRect(
        Offset.zero & s,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(Offset.zero, Offset(s.width, 0), const [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], const [0, 0.13, 0.87, 1]),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Tisch alt) => false;
}

/// Die Korkwand auf dem Revier bei Nacht, darüber eine grüne Lampe.
class _Revier extends CustomPainter {
  const _Revier();

  @override
  void paint(Canvas c, Size s) {
    final z = math.Random(11);
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, s.height), const [Color(0xFF5B3316), Color(0xFF2A1508)]));
    c
      ..save()
      ..translate(90, 70);
    const Korkmaler().paint(c, const Size(1420, 700));
    c.restore();
    // Viele alte Steckbriefe, mit Köpfen, die niemand mehr erkennt.
    final faden = <Offset>[];
    for (var i = 0; i < 21; i++) {
      final x = 175 + (i % 7) * 205 + z.nextDouble() * 34 - 17, y = 175 + (i ~/ 7) * 222 + z.nextDouble() * 30 - 15;
      c
        ..save()
        ..translate(x, y)
        ..rotate((z.nextDouble() - 0.5) * 0.24);
      final papier = Color.lerp(const Color(0xFFF1DFB8), const Color(0xFFD2AC6C), z.nextDouble())!, tinte = const Color(0xFF4A2A12);
      final r = Rect.fromCenter(center: Offset.zero, width: 142, height: 184);
      c
        ..drawRect(r.shift(const Offset(5, 8)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
        ..drawRect(r, Paint()..color = papier)
        ..drawRect(const Rect.fromLTWH(-54, -80, 108, 16), Paint()..color = tinte)
        ..drawRect(const Rect.fromLTWH(-46, -54, 92, 86), Paint()..color = const Color(0x55886030));
      c.save();
      c.clipRect(const Rect.fromLTWH(-46, -54, 92, 86));
      final kopf = Paint()..color = tinte.withValues(alpha: 0.8);
      c
        ..drawOval(Rect.fromCenter(center: const Offset(0, -14), width: 40, height: 48), kopf)
        ..drawOval(Rect.fromCenter(center: const Offset(0, 40), width: 88, height: 66), kopf);
      switch (i % 4) {
        case 0:
          c
            ..drawRect(const Rect.fromLTWH(-32, -34, 64, 6), kopf)
            ..drawRect(const Rect.fromLTWH(-18, -52, 36, 20), kopf);
        case 1:
          c.drawCircle(const Offset(0, -42), 12, kopf);
        case 2:
          c.drawOval(Rect.fromCenter(center: const Offset(4, -34), width: 58, height: 16), kopf);
      }
      c.restore();
      for (final (y, b) in const [(44.0, 100.0), (56.0, 78.0), (72.0, 56.0)]) {
        c.drawRect(Rect.fromCenter(center: Offset(0, y), width: b, height: y > 70 ? 11 : 5), Paint()..color = tinte.withValues(alpha: 0.6));
      }
      c.restore();
      if (i % 3 != 1) faden.add(Offset(x, y - 82));
    }
    final rot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = const Color(0xFFC2281F);
    for (var i = 1; i < faden.length; i++) {
      c.drawLine(faden[i - 1], faden[i], rot);
    }
    for (final p in faden) {
      c
        ..drawCircle(p, 9, Paint()..color = const Color(0xFFD9362B))
        ..drawCircle(p - const Offset(3, 3), 3, Paint()..color = const Color(0xCCFFFFFF));
    }
    // Das Licht der Lampe, ringsum Nacht.
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.radial(const Offset(800, 300), 900, const [Color(0x00000000), Color(0x55100600), Color(0xE0100600)], const [0.2, 0.55, 1]));
    final schirm = Path()
      ..moveTo(690, 0)
      ..lineTo(910, 0)
      ..quadraticBezierTo(960, 40, 985, 92)
      ..lineTo(615, 92)
      ..quadraticBezierTo(640, 40, 690, 0)
      ..close();
    c
      ..drawPath(schirm, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 92), const [Color(0xFF0E4A3D), Color(0xFF2A9A7C)]))
      ..drawOval(Rect.fromCenter(center: const Offset(800, 92), width: 370, height: 26), Paint()..color = const Color(0xFFFFEDB8));
  }

  @override
  bool shouldRepaint(_Revier alt) => false;
}
