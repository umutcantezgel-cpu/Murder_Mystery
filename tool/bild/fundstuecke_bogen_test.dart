// Bildwerkstatt: alle Gegenstände der Nahaufnahme auf einem Bogen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/fundstuecke_bogen_test.dart
//   →  build/bild/fundstuecke.png   (WAS=knopf,ring oder WAS=griffstuecke für eine Auswahl, GROSS=2)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/griffstuecke.dart';
import 'package:mordakte/handgriffe/bild/stift.dart';

void main() {
  testWidgets('Bogen', (t) async {
    final wahl = switch (Platform.environment['WAS']) {
      null => fundstuecke.keys.toList(),
      'griffstuecke' => griffstuecke.keys.toList(),
      final w => w.split(','),
    };
    final u = 9.0 * (double.tryParse(Platform.environment['GROSS'] ?? '') ?? 1);
    final feld = 24 * u, spalten = wahl.length < 8 ? wahl.length : 8, zeilen = (wahl.length / spalten).ceil();
    final b = (spalten * feld).ceil(), h = (zeilen * feld).ceil();
    final r = ui.PictureRecorder(), c = Canvas(r);
    c.drawRect(Rect.fromLTWH(0, 0, b.toDouble(), h.toDouble()), Paint()..color = const Color(0xFF8A6A48));
    for (final (i, w) in wahl.indexed) {
      c.save();
      c.translate((i % spalten + 0.5) * feld, (i ~/ spalten + 0.5) * feld);
      c.scale(u);
      if (griffstuecke[w] case final g?) {
        c.scale(0.46);
        g.male(Stift(c, i * 7 + 3));
      } else {
        maleFundstueck(c, w, i * 7 + 3);
      }
      c.restore();
    }
    await t.runAsync(() async {
      final img = await r.endRecording().toImage(b, h);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/fundstuecke.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
