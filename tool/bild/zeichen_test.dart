import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

/// Malt die Figur für das Zeichen von Mordakte, freigestellt: `build/zeichen/figur.png` (1024 × 1024).
/// `tool/store/zeichen.mjs` setzt daraus App-Symbole und Startbilder und liest `tool/store/bild/figur.webp`:
///   flutter test tool/bild/zeichen_test.dart
///   ffmpeg -y -i build/zeichen/figur.png -c:v libwebp -quality 92 tool/store/bild/figur.webp
///   node tool/store/icons.mjs && node tool/steam/icons.mjs
/// Neu laufen lassen, wenn sich die Büsten ändern.
void main() {
  test('Figur für das Zeichen', () async {
    final look = const Gesicht(weich: true, haut: 4, haar: 0, frisur: 'locken').look(mantel: '#7A1B2B', hut: 'fedora');
    final rec = ui.PictureRecorder();
    PortraitPainter(look: look, background: false).paint(Canvas(rec), const Size(1024, 1024));
    final b = await rec.endRecording().toImage(1024, 1024);
    File('build/zeichen/figur.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
  });
}
