// Zeichnet, woraus tool/steam/bilder.mjs die Bilder der Shopseite setzt: je Akte eine Büste,
// freigestellt, und Brandts halben Schattenriss. Aufruf: flutter test tool/steam/figuren.dart
// Ergebnis: build/steam/<akte>.png und build/steam/haelfte.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geschichte/haelfte_bild.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

/// Wer für seine Akte im Bild steht. Die Auswahl sagt nichts über Täter.
const _leute = {
  'schlosskeller': 'emine',
  'gewoelbe': 'kamil',
  'ravensmoor': 'aerztin',
  'nachtexpress': 'conductor',
  'blue_palm': 'viv',
  'sendeschluss': 'enzo',
  'abendfrieden': 'hilde',
  'siegel': 'idris',
};

void main() {
  test('Figuren', () async {
    Directory('build/steam').createSync(recursive: true);
    Future<void> schreibe(String name, ui.Picture p, int b, int h) async {
      final bild = await p.toImage(b, h);
      File('build/steam/$name.png').writeAsBytesSync((await bild.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    }

    for (final MapEntry(key: akte, value: wer) in _leute.entries) {
      final j = jsonDecode(File('content/party/$akte/figuren.json').readAsStringSync()) as Map<String, dynamic>;
      final f = (j['figuren'] as List).cast<Map<String, dynamic>>().firstWhere((f) => f['id'] == wer);
      final rec = ui.PictureRecorder();
      PortraitPainter(look: LookDef.fromJson(renderLook(f.cast<String, Object?>())), background: false).paint(Canvas(rec), const Size(1100, 1100));
      await schreibe(akte, rec.endRecording(), 1100, 1100);
    }
    final rec = ui.PictureRecorder();
    const HaelfteMaler(faden: false).paint(Canvas(rec), const Size(1500, 1600));
    await schreibe('haelfte', rec.endRecording(), 1500, 1600);
  });
}
