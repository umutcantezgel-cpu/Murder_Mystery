// Fertige kleine Plakate für die Startseite, ohne Schrift: `build/plakate_klein/<akte>.png` (440 × 625).
// Danach tool/bild/plakate_klein.sh. Neu laufen lassen, wenn sich Kulisse 1 oder die Figuren eines Plakats ändern.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/filmplakat.dart';

void main() {
  final alle = [for (final f in Directory('assets/kulissen').listSync()) ?RegExp(r'/([a-z_]+)_1\.webp$').firstMatch(f.path)?.group(1)]..sort();
  for (final akte in alle) {
    testWidgets('Plakat $akte', (t) async {
      const breite = Plakatkunst.klein, hoehe = breite * Filmplakat.verhaeltnis;
      t.view.physicalSize = const Size(breite, hoehe) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      final rahmen = GlobalKey();
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: rahmen,
            child: ClipRect(child: Plakatkunst(akte: akte, breite: breite, fertig: false)),
          ),
        ),
      );
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(() async {
        final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final png = await bild.toByteData(format: ui.ImageByteFormat.png);
        File('build/plakate_klein/$akte.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    });
  }
}
