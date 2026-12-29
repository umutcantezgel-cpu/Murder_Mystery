// Zeigt die Räume im Lichtspielhaus: flutter test --no-pub tool/bild/stummfilm_orte_test.dart  →  build/stummfilm/orte.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/orte.dart';

import '../../test/schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  testWidgets('Orte', (t) async {
    final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(1.6);
    for (final (i, o) in Ort.values.indexed) {
      c.save();
      c.translate(i % 3 * 404, i ~/ 3 * 264);
      Ortsbild(o).paint(c, const Size(400, 260));
      c.restore();
    }
    final bild = rec.endRecording();
    await t.runAsync(() async {
      final img = await bild.toImage(1940, 846);
      File('build/stummfilm/orte.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
