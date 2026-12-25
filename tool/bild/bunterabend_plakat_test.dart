// Malt Plakat und Hintergrund vom „Bunten Abend“ für die Startseite:
//   flutter test --no-pub tool/bild/bunterabend_plakat_test.dart
//   →  build/plakate/bunterabend.png (freigestellt, 1200 × 800) und build/kulissen/bunterabend_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/buehne.dart';
import 'package:mordakte/bunterabend/nummern/glas.dart';
import 'package:mordakte/bunterabend/nummern/zwoelf.dart';
import 'package:mordakte/bunterabend/vorrat.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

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
      'build/plakate/bunterabend.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Licht())),
          // Was der Abend zu bieten hat, steht hinter ihr.
          Positioned(left: 285, top: 330, width: 270, height: 270, child: Transform.rotate(angle: -0.12, child: Zeigerblatt(umlauf: Umlauf(1), zeiger: const [(Color(0xFF2F6FB0), 700), (Color(0xFFB03A2E), -90)]))),
          Positioned(left: 680, top: 365, width: 215, height: 250, child: Transform.rotate(angle: 0.09, child: Glasbild(Glas(3)))),
          const Positioned(left: 600 - 270, top: 90, child: Portrait(look: philomena, size: 540, background: false)),
          const Positioned.fill(child: CustomPaint(painter: _Rampe())),
        ],
      ),
    );
  });

  testWidgets('Der Saal, bevor es losgeht', (t) async {
    await male(
      t,
      'build/kulissen/bunterabend_1.png',
      const Size(1600, 900),
      const Stack(
        children: [
          Positioned(left: 0, right: 0, top: 0, child: Buehne(hoehe: 760, leer: true)),
          Positioned.fill(child: CustomPaint(painter: _Saal())),
        ],
      ),
    );
  });
}

/// Der Scheinwerfer hinter der Ansagerin, nach außen verlaufend.
class _Licht extends CustomPainter {
  const _Licht();

  @override
  void paint(Canvas c, Size s) {
    const m = Offset(600, 370);
    c
      ..clipRect(const Rect.fromLTRB(0, 0, 1200, 640))
      ..drawCircle(m, 330, Paint()..shader = ui.Gradient.radial(m, 330, const [Color(0xCCFFE9B8), Color(0x99FFD27F), Color(0x66E8A9C8)], const [0, 0.7, 1]))
      ..drawCircle(
        m,
        330,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xB3FFF3D6),
      );
    // Konfetti.
    final w = math.Random(12);
    const farben = [Color(0xFFFFCB5C), Color(0xFFD9482F), Color(0xFF6CC4B8), Color(0xFFE8A9C8), Color(0xFFF7F3EA)];
    for (var i = 0; i < 70; i++) {
      final r = 150 + w.nextDouble() * 330, a = w.nextDouble() * math.pi * 2, o = m + Offset(math.cos(a) * r * 1.05, math.sin(a) * r * 0.85);
      if (o.dy > 640) continue;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w.nextDouble() * 3)
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: 8 + w.nextDouble() * 8, height: 6 + w.nextDouble() * 5), Paint()..color = farben[w.nextInt(farben.length)])
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Licht alt) => false;
}

/// Mikrofon und Rampe vor der Ansagerin.
class _Rampe extends CustomPainter {
  const _Rampe();

  @override
  void paint(Canvas c, Size s) {
    c
      ..clipRect(const Rect.fromLTRB(0, 0, 1200, 690))
      ..saveLayer(Offset.zero & s, Paint())
      ..save()
      ..translate(0, 30);
    const Rampenmaler().paint(c, const Size(1200, 660));
    c
      ..restore()
      ..drawRect(Offset.zero & s, Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(const Offset(180, 0), const Offset(1020, 0), const [Color(0x00FFFFFF), Colors.white, Colors.white, Color(0x00FFFFFF)], const [0, 0.14, 0.86, 1]))
      ..restore();
  }

  @override
  bool shouldRepaint(_Rampe alt) => false;
}

/// Die ersten beiden Reihen, noch leer.
class _Saal extends CustomPainter {
  const _Saal();

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTRB(0, 756, 1600, 900), Paint()..shader = ui.Gradient.linear(const Offset(0, 756), const Offset(0, 900), const [Color(0xFF1E0D18), Color(0xFF0C060A)]));
    for (final (y, b, farbe, versatz) in const [(742.0, 132.0, Color(0xFF551B3E), 30.0), (806.0, 158.0, Color(0xFF3C122B), -40.0)]) {
      for (var x = -b + versatz; x < 1600; x += b * 1.12) {
        final lehne = RRect.fromRectAndCorners(Rect.fromLTWH(x, y, b, 220), topLeft: Radius.circular(b * 0.32), topRight: Radius.circular(b * 0.32));
        c
          ..drawRRect(lehne, Paint()..color = const Color(0xFF8A5A26))
          ..drawRRect(lehne.deflate(b * 0.045), Paint()..shader = ui.Gradient.linear(Offset(x, y), Offset(x, y + 150), [Color.lerp(farbe, Colors.white, 0.16)!, farbe]))
          ..drawCircle(Offset(x + b / 2, y + b * 0.3), b * 0.03, Paint()..color = const Color(0xFF8A5A26));
      }
    }
  }

  @override
  bool shouldRepaint(_Saal alt) => false;
}
