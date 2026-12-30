// Malt Plakat und Hintergrund von „Die Elstern“ für die Startseite:
//   flutter test --no-pub tool/bild/elstern_plakat_test.dart
//   →  build/plakate/elstern.png (freigestellt, 1200 × 800) und build/kulissen/elstern_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/bande.dart';
import 'package:mordakte/elstern/halle.dart';
import 'package:mordakte/elstern/steckbrief.dart';
import 'package:mordakte/elstern/teile.dart';
import 'package:mordakte/elstern/zeichenbild.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

import '../../test/elstern/elstern_hilfe.dart';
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
    final v = elsternvorrat();
    Widget person(int nr, int fenster, PortraitStimmung s) {
      final e = v.bande[nr], r = _Wagen.fenster[fenster];
      return Positioned.fromRect(
        rect: r,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: OverflowBox(maxWidth: 300, maxHeight: 300, alignment: Alignment.bottomCenter, child: Portrait(look: aussehen(e.zeichen, weiblich: e.weiblich, haut: hautVon(e), kleidung: nr * 37), size: r.width * 1.24, background: false, stimmung: s)),
        ),
      );
    }

    await male(
      t,
      'build/plakate/elstern.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Uhr())),
          const Positioned.fill(child: CustomPaint(painter: _Wagen())),
          person(0, 0, PortraitStimmung.freundlich),
          person(3, 1, PortraitStimmung.erschrocken),
          person(4, 2, PortraitStimmung.freundlich),
          const Positioned.fill(child: CustomPaint(painter: _Vorn())),
        ],
      ),
    );
  });

  testWidgets('Hintergrund', (t) async => male(t, 'build/kulissen/elstern_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: Hallenbild(elster: false))));
}

/// Die Bahnhofsuhr als Mond, zwei nach zwölf.
class _Uhr extends CustomPainter {
  const _Uhr();
  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 318), r = 300.0;
    c
      ..drawCircle(m, r, Paint()..color = const Color(0xFF12162A))
      ..drawCircle(m, r - 20, Paint()..shader = ui.Gradient.radial(m, r - 20, [const Color(0xFFFFF6DC), const Color(0xFFF6DFA2)]));
    for (var i = 0; i < 60; i++) {
      final a = i * math.pi / 30, d = Offset(math.sin(a), -math.cos(a)), dick = i % 5 == 0;
      c.drawLine(m + d * 266, m + d * (dick ? (i % 15 == 0 ? 196 : 214) : 250), Paint()..strokeWidth = dick ? 17 : 5..color = const Color(0xFF14172A));
    }
    void zeiger(double anteil, double lang, double breit, Color f) {
      final a = anteil * math.pi * 2, d = Offset(math.sin(a), -math.cos(a));
      c.drawLine(m - d * 30, m + d * lang, Paint()..strokeWidth = breit..color = f);
    }

    zeiger(10.6 / 12, 150, 26, const Color(0xFF14172A));
    zeiger(9.5 / 60, 235, 18, const Color(0xFF14172A));
  }

  @override
  bool shouldRepaint(_Uhr alt) => false;
}

/// Ein Schlafwagen mit vier hellen Fenstern.
class _Wagen extends CustomPainter {
  const _Wagen();
  static const fenster = [Rect.fromLTWH(78, 398, 206, 214), Rect.fromLTWH(730, 398, 190, 214), Rect.fromLTWH(956, 398, 190, 214)];

  @override
  void paint(Canvas c, Size s) {
    const kasten = Rect.fromLTRB(36, 348, 1180, 706);
    final gold = Paint()..color = Bahn.gold;
    // Räder
    for (final x in [170.0, 306.0, 910.0, 1046.0]) {
      c
        ..drawCircle(Offset(x, 726), 46, Paint()..color = const Color(0xFF12162A))
        ..drawCircle(Offset(x, 726), 32, Paint()..color = const Color(0xFF3A4568))
        ..drawCircle(Offset(x, 726), 11, gold);
    }
    c
      ..drawRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(14, 318, 1196, 372), topLeft: const Radius.circular(40), topRight: const Radius.circular(40)), Paint()..color = const Color(0xFF12162A))
      ..drawRRect(RRect.fromRectAndRadius(kasten, const Radius.circular(18)), Paint()..shader = ui.Gradient.linear(kasten.topCenter, kasten.bottomCenter, [const Color(0xFF2B57A6), const Color(0xFF193264)]))
      ..drawRect(const Rect.fromLTRB(36, 372, 1180, 382), gold)
      ..drawRect(const Rect.fromLTRB(36, 630, 1180, 640), gold)
      ..drawRect(const Rect.fromLTRB(36, 652, 1180, 656), gold);
    for (final f in fenster) {
      c
        ..drawRRect(RRect.fromRectAndRadius(f.inflate(10), const Radius.circular(24)), gold)
        ..drawRRect(RRect.fromRectAndRadius(f, const Radius.circular(16)), Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, [const Color(0xFFFFE9B4), const Color(0xFFF0B963)]))
        // Das Rollo, halb heruntergezogen
        ..drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(f.left, f.top, f.width, 26), topLeft: const Radius.circular(16), topRight: const Radius.circular(16)), Paint()..color = Bahn.rot);
    }
  }

  @override
  bool shouldRepaint(_Wagen alt) => false;
}

/// Ganz vorn: die Elster mit der roten Mütze auf den Koffern.
class _Vorn extends CustomPainter {
  const _Vorn();
  @override
  void paint(Canvas c, Size s) {
    c.drawOval(const Rect.fromLTWH(380, 736, 460, 44), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    maleKoffer(c, const Rect.fromLTWH(410, 640, 400, 122), const Color(0xFF8E4A28), kleber: const [Color(0xFF4FA3A5), Color(0xFFE2B13C), Color(0xFFF3EDDD)]);
    maleKoffer(c, const Rect.fromLTWH(456, 548, 306, 96), const Color(0xFFC8402E), kleber: const [Color(0xFFF3EDDD), Color(0xFF3568B8)]);
    void stueck(double x, double y, double mal, double dreh, void Function() tu) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(dreh)
        ..scale(mal);
      tu();
      c.restore();
    }

    stueck(806, 614, 1.62, 0.04, () => maleZeichen(c, Zeichen.gepaeck, 2));
    stueck(262, 604, 1.7, -0.06, () => maleZeichen(c, Zeichen.gepaeck, 0));
    stueck(588, 552, 4.1, 0, () => maleElster(c, muetze: true, schnabel: 1));
    stueck(196, 120, 1.5, -0.7, () => maleFeder(c));
    stueck(968, 214, 1.15, 0.6, () => maleFeder(c));
  }

  @override
  bool shouldRepaint(_Vorn alt) => false;
}
