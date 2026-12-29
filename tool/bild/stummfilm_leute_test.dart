// Zeigt alle Leute vom Kino: flutter test --no-pub tool/bild/stummfilm_leute_test.dart  →  build/stummfilm/leute.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/gesichter.dart';

void main() {
  testWidgets('Leute', (t) async {
    final alle = [...gesichter.keys, 'edison'];
    final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(1.5);
    for (final (z, offen) in const [0.0, 0.8].indexed) {
      for (final (i, wer) in alle.indexed) {
        c.save();
        c.translate(i * 180.0, z * 250.0);
        c.clipRect(const Rect.fromLTWH(0, 0, 178, 248));
        c.drawColor(const Color(0xFFC98B5A), BlendMode.src);
        c.translate(89, 122);
        maleGesicht(c, wer, offen: offen, lid: z == 1 && i.isOdd ? 1 : 0, matt: z == 1 && i % 3 == 0 ? 1 : 0);
        c.restore();
      }
    }
    final bild = rec.endRecording();
    await t.runAsync(() async {
      final img = await bild.toImage((alle.length * 270), 750);
      File('build/stummfilm/leute.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
