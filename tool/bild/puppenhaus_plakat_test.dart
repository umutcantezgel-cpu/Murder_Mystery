// Malt Plakat und Hintergrund des Puppenhauses für die Startseite:
//   flutter test --no-pub tool/bild/puppenhaus_plakat_test.dart
//   →  build/plakate/puppenhaus.png (freigestellt, 1200 × 800) und build/kulissen/puppenhaus_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/puppenhaus/buehne.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/puppenhaus/haus_bild.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/schriften.dart';

/// Die hinteren Häuser stehen im Halbdunkel.
const _halbdunkel = ColorFilter.matrix([
  0.5, 0.03, 0.03, 0, 0, //
  0.03, 0.46, 0.03, 0, 0,
  0.03, 0.03, 0.56, 0, 0,
  0, 0, 0, 1, 0,
]);

void main() {
  setUpAll(ladeSchriften);

  Future<void> lege(WidgetTester t, String datei, Size g, Widget bild) async {
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    final rahmen = GlobalKey();
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildMordakteTheme(),
      locale: const Locale('de'),
      supportedLocales: L.supportedLocales,
      localizationsDelegates: L.localizationsDelegates,
      home: RepaintBoundary(key: rahmen, child: bild),
    ));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }

  testWidgets('Plakat', (t) async {
    final welt = Puppenwelt.lies((jsonDecode(File('content/puppenhaus/haeuser.json').readAsStringSync()) as Map).cast(), const {});
    Puppenhaus haus(String id) => welt.haeuser.firstWhere((h) => h.id == id);
    Widget hinten(String id, {double? links, double? rechts}) => Positioned(
          left: links,
          right: rechts,
          bottom: 0,
          width: 500,
          height: 500 * Hausmass.hoehe / Hausmass.breite,
          child: ColorFiltered(colorFilter: _halbdunkel, child: HausBild(id: id, arten: haus(id).arten, tueren: haus(id).tueren)),
        );
    // Wer hier wo sitzt, sagt nichts über eine Nacht im Spiel.
    await lege(
      t,
      'build/plakate/puppenhaus.png',
      const Size(1200, 800),
      Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            hinten('theater', links: 6),
            hinten('burg', rechts: 6),
            Positioned(
              left: 265,
              top: 8,
              width: 670,
              child: PuppenBuehne(
                welt: welt,
                haus: haus('villa'),
                wege: const [
                  [0],
                  [1],
                  [2],
                  [3],
                  [5],
                  [2],
                ],
                zeit: 0,
                ding: 1,
                ort: 4,
                brett: false,
                schilder: false,
              ),
            ),
          ],
        ),
      ),
    );
  });

  testWidgets('Dachboden', (t) => lege(t, 'build/kulissen/puppenhaus_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Dachboden())));
}

/// Ein Dachboden bei Nacht, in dem die Häuser stehen.
class _Dachboden extends CustomPainter {
  const _Dachboden();

  @override
  void paint(Canvas c, Size g) {
    final wuerfel = math.Random(7);
    Paint voll(Color f) => Paint()..color = f;
    const boden = 610.0;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, boden), const [Color(0xFF3B2438), Color(0xFF5B3450)]));
    // Tapete mit Streifen und kleinen Blüten.
    for (var x = 0.0; x < g.width; x += 92) {
      c.drawRect(Rect.fromLTWH(x, 0, 46, boden), voll(const Color(0x14FFD9B0)));
      for (var y = 40.0 + (x / 92).round() % 2 * 44; y < boden; y += 88) {
        for (var i = 0; i < 5; i++) {
          final w = i * math.pi * 2 / 5;
          c.drawCircle(Offset(x + 69 + math.cos(w) * 7, y + math.sin(w) * 7), 4.6, voll(const Color(0x30F1B6A0)));
        }
        c.drawCircle(Offset(x + 69, y), 3.4, voll(const Color(0x50FFD98A)));
      }
    }
    // Rundes Fenster mit Mond.
    const fenster = Offset(985, 205);
    c.drawCircle(fenster, 136, voll(const Color(0xFF24141F)));
    c.drawCircle(fenster, 122, voll(const Color(0xFFB98A5A)));
    c.drawCircle(fenster, 106, Paint()..shader = ui.Gradient.linear(fenster - const Offset(0, 106), fenster + const Offset(0, 106), const [Color(0xFF16254C), Color(0xFF3A5A8C)]));
    for (var i = 0; i < 26; i++) {
      final w = wuerfel.nextDouble() * math.pi * 2, r = 98 * math.sqrt(wuerfel.nextDouble());
      c.drawCircle(fenster + Offset(math.cos(w), math.sin(w)) * r, 0.8 + wuerfel.nextDouble() * 1.6, voll(const Color(0xCCFFF3D6)));
    }
    c.drawCircle(fenster + const Offset(30, -26), 34, voll(const Color(0xFFFFF0C8)));
    c.drawCircle(fenster + const Offset(18, -34), 5, voll(const Color(0x30A08050)));
    c.drawCircle(fenster + const Offset(42, -16), 7, voll(const Color(0x30A08050)));
    final sprosse = Paint()
      ..color = const Color(0xFFB98A5A)
      ..strokeWidth = 10;
    c.drawLine(fenster - const Offset(106, 0), fenster + const Offset(106, 0), sprosse);
    c.drawLine(fenster - const Offset(0, 106), fenster + const Offset(0, 106), sprosse);
    // Dielen.
    c.drawRect(Rect.fromLTRB(0, boden, g.width, g.height), Paint()..shader = ui.Gradient.linear(const Offset(0, boden), Offset(0, g.height), const [Color(0xFF6A412C), Color(0xFF8F5B38)]));
    final fuge = Paint()
      ..color = const Color(0x66331A12)
      ..strokeWidth = 3;
    for (var i = -14; i <= 14; i++) {
      c.drawLine(Offset(800 + i * 86, boden), Offset(800 + i * 190, g.height), fuge);
    }
    c.drawRect(Rect.fromLTWH(0, boden - 26, g.width, 30), voll(const Color(0xFF3A2018)));
    // Mondlicht auf dem Boden.
    c.drawPath(
      Path()
        ..moveTo(900, 700)
        ..lineTo(1090, 690)
        ..lineTo(1000, 862)
        ..lineTo(740, 874)
        ..close(),
      Paint()
        ..color = const Color(0x30BFD4FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    // Dachschräge mit Sparren.
    for (final s in const [1.0, -1.0]) {
      c.save();
      if (s < 0) {
        c.translate(g.width, 0);
        c.scale(-1, 1);
      }
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(620, 0)
          ..lineTo(0, 430)
          ..close(),
        voll(const Color(0xFF2B1822)),
      );
      final sparren = Paint()
        ..color = const Color(0xFF6D4431)
        ..strokeWidth = 34;
      c.drawLine(const Offset(660, -20), const Offset(-30, 458), sparren);
      c.drawLine(
          const Offset(656, -34),
          const Offset(-34, 444),
          Paint()
            ..color = const Color(0xFF8C5A3E)
            ..strokeWidth = 7);
      for (var i = 0; i < 3; i++) {
        c.drawLine(
            Offset(420.0 - i * 190, -10),
            Offset(480.0 - i * 190, 120.0 + i * 130),
            Paint()
              ..color = const Color(0xFF54331F)
              ..strokeWidth = 20);
      }
      c.restore();
    }
    // Truhe und Kisten.
    void kiste(Rect r, Color farbe) {
      c.drawRect(r.shift(const Offset(12, 10)), voll(const Color(0x55100808)));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), voll(farbe));
      c.drawRect(Rect.fromLTWH(r.left, r.top + r.height * 0.34, r.width, 9), voll(const Color(0x66331A12)));
      for (final x in [0.16, 0.8]) {
        c.drawRect(Rect.fromLTWH(r.left + r.width * x, r.top, 13, r.height), voll(const Color(0xFFC79A55)));
      }
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(r.center.dx, r.top + r.height * 0.36), width: 28, height: 34), const Radius.circular(5)), voll(const Color(0xFFE2B866)));
    }

    kiste(const Rect.fromLTWH(70, 520, 330, 190), const Color(0xFF7C3B34));
    kiste(const Rect.fromLTWH(1330, 560, 230, 160), const Color(0xFF3E5E62));
    kiste(const Rect.fromLTWH(1364, 440, 170, 118), const Color(0xFF8A5E3A));
    // Glühbirne am Kabel.
    c.drawLine(
        const Offset(640, 0),
        const Offset(640, 150),
        Paint()
          ..color = const Color(0xFF1C1016)
          ..strokeWidth = 5);
    c.drawCircle(const Offset(640, 178), 420, Paint()..shader = ui.Gradient.radial(const Offset(640, 178), 420, const [Color(0x70FFD58A), Color(0x00FFD58A)]));
    c.drawCircle(const Offset(640, 178), 26, voll(const Color(0xFFFFEDC0)));
    c.drawRect(const Rect.fromLTWH(628, 138, 24, 20), voll(const Color(0xFFB98A5A)));
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(const Offset(800, 430), 980, const [Color(0x00000000), Color(0x00000000), Color(0x99100A10)], const [0, 0.55, 1]));
  }

  @override
  bool shouldRepaint(_Dachboden alt) => false;
}
