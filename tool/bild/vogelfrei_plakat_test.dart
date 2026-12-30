// Malt Plakat und Hintergrund von „Vogelfrei“ für die Startseite:
//   flutter test --no-pub tool/bild/vogelfrei_plakat_test.dart
//   →  build/plakate/vogelfrei.png (freigestellt, 1200 × 800) und build/kulissen/vogelfrei_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/halle.dart' show maleElster;
import 'package:mordakte/elstern/karte.dart';
import 'package:mordakte/elstern/teile.dart' show Bahn;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte/vogelfrei/brett.dart';
import 'package:mordakte/vogelfrei/winterbild.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/vogelfrei/vogel_hilfe.dart';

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
    final v = fluchtvorrat();
    Widget person(int wer, double x, double y, double g, {double dreh = 0, PortraitStimmung s = PortraitStimmung.misstrauisch}) => Positioned(
      left: x - g / 2,
      top: y,
      child: Transform.rotate(angle: dreh, child: Portrait(look: v.figuren[wer].look, size: g, background: false, stimmung: s)),
    );
    Widget kopf(int wer, double x, double y, double g) => Positioned(left: x - g / 2, top: y - g * 1.3, child: Figurkopf(v.figuren[wer], groesse: g));
    await male(
      t,
      'build/plakate/vogelfrei.png',
      const Size(1200, 800),
      Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Mond())),
          Positioned.fill(
            child: ClipPath(
              clipper: const _Fenster(),
              child: Stack(
                children: [
                  person(3, 196, 150, 430, dreh: -0.04),
                  person(0, 1010, 150, 430, dreh: 0.04),
                  person(1, 388, 96, 420, s: PortraitStimmung.erschrocken),
                  person(4, 822, 96, 420, s: PortraitStimmung.erschrocken),
                ],
              ),
            ),
          ),
          // Die Karte liegt schräg auf dem Tisch.
          Positioned(
            left: 20,
            top: 470,
            width: 1160,
            height: 300,
            child: ClipPath(
              clipper: const _Schraeg(),
              child: Stack(
                children: [
                  Positioned.fill(child: FittedBox(fit: BoxFit.cover, alignment: const Alignment(0, -0.12), child: SizedBox.fromSize(size: Europakarte.feld, child: CustomPaint(painter: Kartenmaler(v.europa, namen: false))))),
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF1C0F0A).withValues(alpha: 0.28), Colors.transparent, const Color(0xFF1C0F0A).withValues(alpha: 0.22)])))),
                ],
              ),
            ),
          ),
          const Positioned.fill(child: CustomPaint(painter: _Vogel())),
          kopf(1, 236, 690, 104),
          kopf(3, 860, 620, 96),
          kopf(0, 1050, 742, 108),
        ],
      ),
    );
  });

  testWidgets('Der Wartesaal', (t) async {
    await male(t, 'build/kulissen/vogelfrei_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: Saalmaler(vogel: false, koffer: true)));
  });
}

/// Ein Winterfenster mit Mond hinter allen.
class _Mond extends CustomPainter {
  const _Mond();

  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTRB(40, 14, 1160, 620);
    final fenster = _Fenster.form, w = math.Random(9);
    c
      ..save()
      ..clipRRect(fenster)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF17265E), Color(0xFF4C7AB8), Color(0xFFBFD8EE)], const [0, 0.62, 1]))
      ..drawCircle(const Offset(602, 200), 176, Paint()..color = const Color(0x33FFF3CF))
      ..drawCircle(const Offset(602, 200), 146, Paint()..color = const Color(0xFFFFF3CF))
      ..drawCircle(const Offset(560, 160), 24, Paint()..color = const Color(0x22A08040))
      ..drawCircle(const Offset(652, 238), 34, Paint()..color = const Color(0x22A08040));
    for (var i = 0; i < 90; i++) {
      c.drawCircle(Offset(r.left + w.nextDouble() * r.width, r.top + w.nextDouble() * r.height), 2 + w.nextDouble() * 4.5, Paint()..color = const Color(0xDDFFFFFF));
    }
    c
      ..restore()
      ..drawRRect(fenster, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..color = const Color(0xFFF2B24C));
  }

  @override
  bool shouldRepaint(_Mond alt) => false;
}

class _Fenster extends CustomClipper<Path> {
  const _Fenster();
  static final form = RRect.fromRectAndCorners(const Rect.fromLTRB(40, 14, 1160, 620), topLeft: const Radius.circular(300), topRight: const Radius.circular(300));

  @override
  Path getClip(Size s) => Path()..addRRect(form.deflate(5));

  @override
  bool shouldReclip(_Fenster alt) => false;
}

class _Schraeg extends CustomClipper<Path> {
  const _Schraeg();

  @override
  Path getClip(Size s) => Path()..addPolygon([Offset(s.width * 0.09, 0), Offset(s.width * 0.91, 0), Offset(s.width, s.height), Offset(0, s.height)], true);

  @override
  bool shouldReclip(_Schraeg alt) => false;
}

/// Der Vogel auf seinem Messingfuß, mitten auf der Karte.
class _Vogel extends CustomPainter {
  const _Vogel();

  @override
  void paint(Canvas c, Size s) {
    final rand = Path()..addPolygon(const [Offset(124.4, 470), Offset(1075.6, 470), Offset(1180, 770), Offset(20, 770)], true);
    c
      ..drawPath(rand, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF8C5A2E))
      ..drawOval(Rect.fromCenter(center: const Offset(622, 690), width: 250, height: 52), Paint()
        ..color = const Color(0x88000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10))
      ..drawOval(Rect.fromCenter(center: const Offset(616, 682), width: 200, height: 52), Paint()..color = const Color(0xFF9A6A1E))
      ..drawOval(Rect.fromCenter(center: const Offset(616, 670), width: 200, height: 52), Paint()..color = Bahn.gold)
      ..save()
      ..translate(616, 664)
      ..scale(3.7);
    maleElster(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_Vogel alt) => false;
}
