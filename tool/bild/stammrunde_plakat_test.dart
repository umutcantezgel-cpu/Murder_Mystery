// Malt Plakat und Hintergrund der „Stammrunde“ für die Startseite:
//   flutter test --no-pub tool/bild/stammrunde_plakat_test.dart
//   →  build/plakate/stammrunde.png (freigestellt, 1200 × 800) und build/kulissen/stammrunde_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/maulwurf/vorrat.dart';
import 'package:mordakte/stammrunde/pokal.dart';
import 'package:mordakte/stammrunde/stand.dart';
import 'package:mordakte/stammrunde/zimmermaler.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/maulwurf/maulwurf_hilfe.dart';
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
    final leute = Grossetafel(vorratVonPlatte('de').alibi, maulwurfvorrat('de')).leute;
    Widget person(String wer, double x, double y, double g, {double dreh = 0, PortraitStimmung s = PortraitStimmung.freundlich}) => Positioned(
      left: x - g / 2,
      top: y,
      child: Transform.rotate(angle: dreh, child: Portrait(look: leute[wer]!.look, size: g, background: false, stimmung: s)),
    );
    const pokal = 336.0;
    await male(
      t,
      'build/plakate/stammrunde.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Schein())),
          const Positioned.fill(child: CustomPaint(painter: _Konfetti())),
          person('elfi', 402, 118, 470, dreh: -0.03),
          person('didi', 782, 118, 470, dreh: 0.03),
          person('carlotta', 196, 186, 430, dreh: -0.05),
          person('fridolin', 996, 186, 430, dreh: 0.05),
          const Positioned.fill(child: CustomPaint(painter: _Tisch())),
          const Positioned(left: 600 - pokal / 2, top: 690 - pokal * Pokalbild.form, child: CustomPaint(size: Size(pokal, pokal * Pokalbild.form), painter: Pokalmaler(7, ''))),
        ],
      ),
    );
  });

  testWidgets('Das Hinterzimmer', (t) async {
    const da = {Vorhaben.dreiSpiele, Vorhaben.gemeinsam, Vorhaben.fuenf, Vorhaben.vierHaende, Vorhaben.wandern, Vorhaben.zehn, Vorhaben.sechsSpiele, Vorhaben.acht, Vorhaben.spaet, Vorhaben.anfang};
    await male(
      t,
      'build/kulissen/stammrunde_1.png',
      const Size(1600, 900),
      const Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: Zimmermaler(da))),
          Positioned.fill(child: CustomPaint(painter: Tischmaler(da))),
        ],
      ),
    );
  });
}

/// Warmes Licht hinter allen, wie von der Lampe über dem Tisch.
class _Schein extends CustomPainter {
  const _Schein();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 392);
    final oval = Rect.fromCenter(center: m, width: 1150, height: 700);
    c
      ..clipRect(const Rect.fromLTRB(0, 0, 1200, 690))
      ..drawOval(oval, Paint()..shader = ui.Gradient.radial(m, 575, const [Color(0xFFFFF3C4), Color(0xF5F0BE5E), Color(0xE0C2553A)], const [0, 0.48, 1]))
      ..save()
      ..clipPath(Path()..addOval(oval));
    for (var i = 0; i < 24; i += 2) {
      final a = i * math.pi / 12, b = a + math.pi / 12;
      c.drawPath(Path()..addPolygon([m, m + Offset(math.cos(a), math.sin(a)) * 700, m + Offset(math.cos(b), math.sin(b)) * 700], true), Paint()..color = const Color(0x24FFF6D8));
    }
    c
      ..restore()
      ..drawOval(oval, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xCCFFF3CF));
  }

  @override
  bool shouldRepaint(_Schein alt) => false;
}

/// Der Tisch mit der roten Decke, dem Buch und zwei Würfeln.
class _Tisch extends CustomPainter {
  const _Tisch();

  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(40, 580, 1160, 742);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0, 12)), const Radius.circular(12)), Paint()
        ..color = const Color(0x77000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFD9483A), Color(0xFF8E2420)]))
      ..drawRect(Rect.fromLTWH(r.left + 6, r.top, r.width - 12, 5), Paint()..color = const Color(0x55FFE9C8))
      ..drawRect(Rect.fromLTWH(r.left, r.bottom - 42, r.width, 10), Paint()..color = const Color(0xCCF2D9A0));
    for (var x = r.left + 12; x < r.right - 6; x += 22) {
      c.drawLine(Offset(x, r.bottom - 2), Offset(x, r.bottom + 14), Paint()
        ..color = const Color(0xFFF2D9A0)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round);
    }
    // Das aufgeschlagene Protokollbuch.
    c
      ..save()
      ..translate(262, 640)
      ..rotate(-0.05);
    for (final (dx, spiegel) in [(-96.0, false), (4.0, true)]) {
      final blatt = RRect.fromRectAndRadius(Rect.fromLTWH(dx, -38, 92, 76), const Radius.circular(4));
      c
        ..drawRRect(blatt.shift(const Offset(3, 7)), Paint()..color = const Color(0x66000000))
        ..drawRRect(blatt, Paint()..color = spiegel ? const Color(0xFFFFF6DE) : const Color(0xFFF2E3BF));
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(dx + 12, -24.0 + i * 12), Offset(dx + (i == 4 ? 48 : 80), -24.0 + i * 12), Paint()
          ..color = const Color(0xAA3A4F78)
          ..strokeWidth = 3);
      }
    }
    c
      ..drawLine(const Offset(62, 16), const Offset(128, -34), Paint()
        ..color = const Color(0xFF1D3E45)
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round)
      ..drawLine(const Offset(62, 16), const Offset(54, 22), Paint()
        ..color = const Color(0xFFE0B252)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round)
      ..restore();
    for (final (o, dreh, augen) in [(const Offset(866, 646), 0.2, 5), (const Offset(938, 664), -0.3, 3)]) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(dreh)
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-25, -20, 54, 54), const Radius.circular(9)), Paint()..color = const Color(0x55000000))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-27, -27, 54, 54), const Radius.circular(9)), Paint()..color = const Color(0xFFFFF6DE));
      for (final p in [Offset.zero, const Offset(-14, -14), const Offset(14, 14), const Offset(14, -14), const Offset(-14, 14)].take(augen)) {
        c.drawCircle(p, 5, Paint()..color = const Color(0xFF3A2416));
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Tisch alt) => false;
}

class _Konfetti extends CustomPainter {
  const _Konfetti();

  @override
  void paint(Canvas c, Size s) {
    const farben = [Color(0xFFE2503E), Color(0xFF2E8C86), Color(0xFFFFF3CF), Color(0xFFF2C14E), Color(0xFF35618E)];
    final w = math.Random(11);
    for (var i = 0; i < 90; i++) {
      final a = -math.pi * w.nextDouble(), weit = 190 + w.nextDouble() * 330, o = const Offset(600, 380) + Offset(math.cos(a) * weit * 1.25, math.sin(a) * weit * 0.86);
      if (o.dy < 20) continue;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w.nextDouble() * math.pi)
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: 9 + w.nextDouble() * 9, height: 6 + w.nextDouble() * 4), Paint()..color = farben[i % farben.length])
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Konfetti alt) => false;
}
