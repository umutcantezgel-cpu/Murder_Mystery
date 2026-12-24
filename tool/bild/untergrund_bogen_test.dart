// Bildwerkstatt: alle Untergründe der Nahaufnahme.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/untergrund_bogen_test.dart
//   →  build/bild/untergrund.png   (WAS=teppich,sand für eine Auswahl, QUER=1 wie am PC)
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/untergrund.dart';

void main() {
  testWidgets('Bogen', (t) async {
    final wahl = Platform.environment['WAS']?.split(',') ?? [...untergruende, ...einfassungen];
    final quer = Platform.environment['QUER'] == '1';
    final u = quer ? 6.0 : 4.0, b = quer ? 105.0 : 80.0, h = quer ? 59.0 : 100.0;
    final spalten = quer ? 3 : math.min(wahl.length, 6), zeilen = (wahl.length / spalten).ceil();
    final r = ui.PictureRecorder(), c = Canvas(r);
    final uhr = Stopwatch();
    for (final (i, w) in wahl.indexed) {
      c.save();
      c.translate(i % spalten * b * u, i ~/ spalten * h * u);
      c.scale(u);
      c.clipRect(Rect.fromLTWH(0, 0, b, h));
      uhr
        ..reset()
        ..start();
      final g = Untergrund(c, Size(b, h), 5 + i);
      if (einfassungen.contains(w)) {
        g.male(const {'schublade': 'papier', 'koffer': 'samt', 'kiste': 'leinen', 'kamin': 'asche', 'ofen': 'asche', 'grube': 'erde'}[w]!);
        g.fasse(w);
      } else {
        g.male(w);
      }
      debugPrint('$w ${uhr.elapsedMilliseconds} ms');
      c.restore();
    }
    await t.runAsync(() async {
      final img = await r.endRecording().toImage((spalten * b * u).round(), (zeilen * h * u).round());
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/untergrund.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
