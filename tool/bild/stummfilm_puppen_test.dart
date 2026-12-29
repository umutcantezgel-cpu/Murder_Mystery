// Zeigt die Papierfiguren der Stummfilme: flutter test --no-pub tool/bild/stummfilm_puppen_test.dart  →  build/stummfilm/puppen.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/puppen.dart';
import 'package:mordakte/stummfilm/schatten.dart';

void main() {
  testWidgets('Bogen', (t) async {
    final namen = puppen.keys.toList(), was = (Platform.environment['HALTUNG'] ?? 'steht,geht,laeuft,schleicht,erschrickt,verbeugt,tanzt,springt').split(',');
    const b = 170.0, h = 190.0;
    final g = Size(b * was.length, h * namen.length);
    final rec = ui.PictureRecorder(), c = Canvas(rec);
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFFE9D9B0));
    for (final (y, n) in namen.indexed) {
      for (final (x, w) in was.indexed) {
        c.save();
        c.translate(x * b + b / 2, y * h + h - 16);
        c.drawLine(const Offset(-70, 0), const Offset(70, 0), Paint()..color = const Color(0x55000000));
        c.scale(1.45);
        male(c, puppen[n]!, haltung(w, 0.35), wehen: w == 'laeuft' || w == 'springt' ? 0.9 : w == 'geht' ? 0.3 : 0, zeit: 0.4);
        c.restore();
      }
    }
    final bild = rec.endRecording();
    await t.runAsync(() async {
      final i = await bild.toImage(g.width.round(), g.height.round());
      File('build/stummfilm/puppen.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
