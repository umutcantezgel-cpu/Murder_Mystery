// Malt Plakat und Hintergrund von „Maulwurf im Haus“ für die Startseite:
//   flutter test --no-pub tool/bild/maulwurf_plakat_test.dart
//   →  build/plakate/maulwurf.png (freigestellt, 1200 × 800) und build/kulissen/maulwurf_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/maulwurf/nachtbild.dart';
import 'package:mordakte/maulwurf/vorrat.dart';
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
    Widget person(String wer, double x, double y, double g, {double dreh = 0, PortraitStimmung s = PortraitStimmung.misstrauisch}) => Positioned(
      left: x - g / 2,
      top: y,
      child: Transform.rotate(angle: dreh, child: Portrait(look: leute[wer]!.look, size: g, background: false, stimmung: s)),
    );
    await male(
      t,
      'build/plakate/maulwurf.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Kegel())),
          person('hugo', 424, 118, 460),
          person('klara', 776, 118, 460, s: PortraitStimmung.erschrocken),
          person('alwine', 200, 196, 400, dreh: -0.04),
          person('juri', 972, 196, 400, dreh: 0.03),
          const Positioned.fill(child: CustomPaint(painter: _Vorn())),
        ],
      ),
    );
  });

  testWidgets('Das Büro bei Nacht', (t) async {
    await male(t, 'build/kulissen/maulwurf_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: Parkettmaler(schaut: false)));
  });
}

/// Laternenlicht hinter allen.
class _Kegel extends CustomPainter {
  const _Kegel();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 372);
    final oval = Rect.fromCenter(center: m, width: 1150, height: 690);
    c
      ..clipRect(const Rect.fromLTRB(0, 0, 1200, 690))
      ..drawOval(oval, Paint()..shader = ui.Gradient.radial(m, 575, const [Color(0xFFFFEFB4), Color(0xF2F2C25C), Color(0xE08A9A3A)], const [0, 0.5, 1]))
      ..drawOval(oval, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xCCFFF3CF));
    malLaterne(c, const Offset(600, 590), 570, an: true, stark: false, eisen: const Color(0xFF2B3518));
  }

  @override
  bool shouldRepaint(_Kegel alt) => false;
}

/// Der Tisch bricht auf, und jemand mit Hut schaut heraus.
class _Vorn extends CustomPainter {
  const _Vorn();

  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(40, 566, 1160, 742);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0, 12)), const Radius.circular(12)), Paint()
        ..color = const Color(0x77000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14))
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFFB37B3E), Color(0xFF6B4220)]));
    // Fischgrät wie im Büro.
    const hoch = 44.0, lang = 88.0;
    for (var z = 0; z < 5; z++) {
      for (var x = r.left - lang + (z.isOdd ? lang : 0); x < r.right + lang; x += lang) {
        final links = (((x - r.left) / lang).round() + z).isEven, y = r.top + z * hoch - 20;
        final stab = links ? [Offset(x, y), Offset(x + lang, y + hoch), Offset(x + lang, y + hoch * 1.5), Offset(x, y + hoch * 0.5)] : [Offset(x, y + hoch), Offset(x + lang, y), Offset(x + lang, y + hoch * 0.5), Offset(x, y + hoch * 1.5)];
        c
          ..drawPath(Path()..addPolygon(stab, true), Paint()..color = (links ? const Color(0xFFFFD9A0) : const Color(0xFF5A3514)).withValues(alpha: 0.2))
          ..drawLine(stab[0], stab[1], Paint()
            ..color = const Color(0x663A2210)
            ..strokeWidth = 2.4);
      }
    }
    c
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, 5), Paint()..color = const Color(0x66FFF0CC))
      ..drawRect(Rect.fromLTWH(r.left, r.bottom - 24, r.width, 24), Paint()..color = const Color(0x55000000))
      ..restore();
    // Bretter fliegen beiseite.
    final w = math.Random(5);
    for (var i = 0; i < 9; i++) {
      final a = -math.pi * (0.06 + 0.88 * i / 8), weit = 232 + w.nextDouble() * 46, m = const Offset(600, 690) + Offset(math.cos(a) * weit, math.sin(a) * weit * 0.78);
      if ((i - 4).abs() < 2) continue;
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(a + w.nextDouble() * 0.9 - 0.4);
      final brett = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 74 + w.nextDouble() * 26, height: 25), const Radius.circular(3));
      c
        ..drawRRect(brett.shift(const Offset(3, 6)), Paint()..color = const Color(0x55000000))
        ..drawRRect(brett, Paint()..color = i.isEven ? const Color(0xFFD29A58) : const Color(0xFF9A6430))
        ..drawRRect(brett, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x883A2210))
        ..restore();
    }
    malHuegel(c, const Offset(600, 748), 520, schaut: true);
  }

  @override
  bool shouldRepaint(_Vorn alt) => false;
}
