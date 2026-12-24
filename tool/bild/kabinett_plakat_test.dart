// Malt Plakat und Hintergrund des Rätselkabinetts für die Startseite:
//   flutter test --no-pub tool/bild/kabinett_plakat_test.dart
//   →  build/plakate/kabinett.png (freigestellt, 1200 × 800) und build/kulissen/kabinett_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/kabinett/schrank.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final w = Werkstatt(jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, 'de');
  const raenge = [3, 1, 2, 0, 3, 2, 1, 3, 0, 2, 1, 3, 2];

  /// Auf den Schildern stehen römische Zahlen: Das Bild gilt für jede Sprache.
  Widget schrank(List<String> arten) => Schrank(
    laden: [for (final (i, a) in arten.indexed) (fach: w.fach(a), gestempelt: i, gesamt: 0, rang: raenge[i % raenge.length])],
    name: (e) => const ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI', 'XII', 'XIII', 'XIV', 'XV', 'XVI', 'XVII', 'XVIII', 'XIX', 'XX', 'XXI', 'XXII', 'XXIII', 'XXIV', 'XXV', 'XXVI', 'XXVII'][e.gestempelt],
    schild: (_) => '',
    semantik: (_) => '',
    ueberraschung: '?',
    ueberraschungText: '',
    onLade: (_) {},
    onUeberraschung: () {},
  );

  Future<void> male(WidgetTester t, String datei, Size g, Widget bild) async {
    final rahmen = GlobalKey();
    t.view.physicalSize = g;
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
      'build/plakate/kabinett.png',
      const Size(1200, 800),
      Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(top: 14, width: 990, child: schrank(const ['nahaufnahme', 'schloss', 'lampen', 'reihe', 'tresor', 'klavier', 'scheibe', 'tathergang', 'dietrich'])),
          Positioned(bottom: 14, child: Tablett(dinge: [for (final a in const ['gitter', 'magnet', 'auswahl', 'fernrohr', 'brief']) w.fach(a)], stempel: const [3, 3, 2, 0, 0], breite: 830)),
        ],
      ),
    );
  });

  testWidgets('Schrank am Abend', (t) async {
    await male(
      t,
      'build/kulissen/kabinett_1.png',
      const Size(1600, 900),
      ShaderMask(
        blendMode: BlendMode.modulate,
        shaderCallback: (r) => const RadialGradient(center: Alignment(0.35, -0.25), radius: 1.15, colors: [Color(0xFFFFDDA8), Color(0xFF8E6338), Color(0xFF2B190E)], stops: [0, 0.5, 1]).createShader(r),
        child: Stack(
          children: [
            Positioned(left: -140, top: -60, width: 1420, child: Transform.scale(scale: 1.32, alignment: Alignment.topLeft, child: schrank([for (final f in w.faecher.take(27)) f.art]))),
          ],
        ),
      ),
    );
  });
}
