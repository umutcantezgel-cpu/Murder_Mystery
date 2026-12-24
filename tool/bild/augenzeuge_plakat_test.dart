// Malt Plakat und Hintergrund von „Der Augenzeuge“ für die Startseite:
//   flutter test --no-pub tool/bild/augenzeuge_plakat_test.dart
//   →  build/plakate/augenzeuge.png (freigestellt, 1200 × 800) und build/kulissen/augenzeuge_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/augenzeuge/baukasten.dart';
import 'package:mordakte/augenzeuge/fahrt.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/zugbild.dart';
import 'package:mordakte/stil/stil.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  Gesicht g(String kennung) => Gesicht.lies(kennung)!;

  Future<void> male(WidgetTester t, String datei, Size groesse, Widget bild, {double nach = 0.1}) async {
    final rahmen = GlobalKey();
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), color: Colors.transparent, home: RepaintBoundary(key: rahmen, child: Material(type: MaterialType.transparency, child: bild))));
    await t.pump();
    await t.pump(Duration(milliseconds: (nach * 1000).round()));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      b.dispose();
    });
  }

  // Oben ein Hut, in der Mitte ein Gesicht, unten eine Jacke: Drei Leute ergeben ein Phantombild.
  final streifen = [(g('w400200000'), 0.0, 0.355, -16.0, -1.6), (g('m122012640'), 0.355, 0.62, 13.0, 1.1), (g('w251000532'), 0.62, 1.0, -7.0, -0.7)];

  Widget phantombild(double b) => SizedBox(
    width: b + 60,
    height: b + 60,
    child: Stack(
      children: [
        for (final (wer, von, bis, x, grad) in streifen)
          Positioned(
            left: 30 + x,
            top: 30 + von * b + (von == 0 ? -10 : von < 0.5 ? 0 : 10),
            child: Transform.rotate(
              angle: grad * math.pi / 180,
              child: DecoratedBox(
                decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 14, offset: Offset(0, 7))]),
                child: ClipRect(
                  child: SizedBox(
                    width: b,
                    height: (bis - von) * b,
                    child: OverflowBox(alignment: Alignment.topLeft, maxHeight: b * 1.2, maxWidth: b, child: Transform.translate(offset: Offset(0, -von * b), child: Abzug(wer, breite: b))),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  testWidgets('Plakat', (t) async {
    const w = 470.0, h = 588.0;
    await male(
      t,
      'build/plakate/augenzeuge.png',
      const Size(1200, 800),
      Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 70,
            // Der Lichtschein auf dem Schotter bleibt weg, unter den Rädern ist das Plakat zu Ende.
            height: h * 0.89,
            child: ClipRect(child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(colors: [Color(0x00FFFFFF), Colors.white, Colors.white, Color(0x00FFFFFF)], stops: [0, 0.09, 0.91, 1]).createShader(r),
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxWidth: w * 3,
                maxHeight: h,
                child: Row(
                  children: [
                    for (final (i, k) in ['m052112330', 'm000000000', 'w135101063'].indexed) SizedBox(width: w, height: h, child: Zugfenster(g(k), nummer: i + 1)),
                  ],
                ),
              ),
            )),
          ),
          Positioned(left: 600 - 305, top: 130, child: phantombild(550)),
        ],
      ),
    );
  });

  testWidgets('Am Bahnübergang', (t) async {
    final leute = ['m052112330', 'w135101063', 'm122012640'].map(g).toList();
    final plan = Fahrplan(Zugart.bummel, fenster: 3, breite: 1600, wagen: 720);
    await male(
      t,
      'build/kulissen/augenzeuge_1.png',
      const Size(1600, 900),
      Bahnuebergang(zug: Zugart.bummel, fenster: leute, faehrt: true, onVorbei: () {}, breite: 1600, hoehe: 900),
      nach: plan.blicke[1] + Zugart.bummel.blick / 2 + 0.3,
    );
  });
}
