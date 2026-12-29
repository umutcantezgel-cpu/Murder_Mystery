// Zeigt die Kulissen der Stummfilme: flutter test --no-pub tool/bild/stummfilm_kulissen_test.dart  →  build/stummfilm/kulissen.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/kulissen.dart';
import 'package:mordakte/stummfilm/puppen.dart';
import 'package:mordakte/stummfilm/schatten.dart';

void main() {
  testWidgets('Bogen', (t) async {
    const wo = {
      'dach': 'nacht', 'gasse': 'nacht', 'salon': 'gold', 'oper': 'rot', 'museum': 'sepia', 'bahnhof': 'gold', 'zug': 'lila', 'hafen': 'gruen', 'prater': 'rosa', //
      'wald': 'gruen', 'burg': 'nacht', 'turm': 'gold', 'keller': 'lila', 'himmel': 'rosa', 'atelier': 'gold', 'gericht': 'sepia', 'bruecke': 'nacht', 'kanal': 'gruen',
    };
    const n = 3;
    final g = Size(n * 410, (wo.length / n).ceil() * 310);
    final rec = ui.PictureRecorder(), c = Canvas(rec);
    for (final (i, e) in wo.entries.indexed) {
      c.save();
      c.translate((i % n) * 410, (i ~/ n) * 310);
      c.clipRect(Offset.zero & buehne);
      final p = Papier(filmtoene[e.value]!);
      maleHimmel(c, e.key, p);
      maleFern(c, e.key, p);
      maleMitte(c, e.key, p);
      maleBewegt(c, e.key, p, 3.3);
      maleNah(c, e.key, p);
      final namen = puppen.keys.toList();
      for (final (x, w) in const [(140.0, 'geht'), (250.0, 'zeigt')]) {
        c.save();
        c.translate(x, boden);
        if (x > 200) c.scale(-1, 1);
        male(c, puppen[namen[(i + (x > 200 ? 3 : 0)) % namen.length]]!, haltung(w, 0.3), wehen: 0.2);
        c.restore();
      }
      c.restore();
    }
    final bild = rec.endRecording();
    await t.runAsync(() async {
      final i = await bild.toImage(g.width.round(), g.height.round());
      File('build/stummfilm/kulissen.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
