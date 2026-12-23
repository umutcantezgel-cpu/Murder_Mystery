// Bildwerkstatt: alle Schattenrisse der Geschichte und das Eulenzeichen als PNG.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/schattenriss_bogen_test.dart  →  build/bild/schattenrisse.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geschichte/schattenriss.dart';

void main() {
  testWidgets('Schattenrissbogen', (t) async {
    const b = 200.0, h = b * 1.32, r = 16.0;
    final wer = schattenrisse.keys.toList();
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final breite = 5 * (b + r) + r;
    final hoehe = 3 * (h + r) + r;
    c.drawRect(Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0xFF3A2C22));
    void bild(int i, SchattenrissMaler m) {
      c.save();
      c.translate(r + (i % 5) * (b + r), r + (i ~/ 5) * (h + r));
      m.paint(c, const Size(b, h));
      c.restore();
    }

    for (var i = 0; i < wer.length; i++) {
      bild(i, SchattenrissMaler(schattenrisse[wer[i]], samen: i + 3));
    }
    bild(wer.length, SchattenrissMaler(schattenrisse['edmund'], halb: true));
    bild(wer.length + 1, SchattenrissMaler(schattenrisse['lucky'], halb: true));
    bild(wer.length + 2, const SchattenrissMaler(null, offen: true));
    await t.runAsync(() async {
      final bildchen = await rec.endRecording().toImage(breite.round(), hoehe.round());
      final png = await bildchen.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/schattenrisse.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
