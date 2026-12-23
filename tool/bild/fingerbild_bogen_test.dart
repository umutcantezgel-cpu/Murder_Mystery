// Bildwerkstatt: Fingerabdrücke verschiedener Personen nebeneinander.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/fingerbild_bogen_test.dart  →  build/bild/fingerbild.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fingerbild.dart';

void main() {
  test('bogen', () async {
    const spalten = 8, reihen = 3, kante = 250.0;
    final r = ui.PictureRecorder(), c = Canvas(r)..drawColor(const Color(0xFFF1EBDD), BlendMode.src);
    final uhr = Stopwatch()..start();
    for (var i = 0; i < spalten * reihen; i++) {
      final f = Fingerbild(i * 7919 + 13, muster: i < 8 ? Fingermuster.values[i % 4] : null);
      c
        ..save()
        ..translate((i % spalten + 0.5) * kante, (i ~/ spalten + 0.5) * kante * 1.35)
        ..scale(kante * 0.46);
      Fingerbild.male(c, f.linien(), const Color(0xFF26211F));
      c.restore();
    }
    // ignore: avoid_print
    print('je Abdruck ${uhr.elapsedMilliseconds / spalten / reihen} ms');
    final b = await r.endRecording().toImage((spalten * kante).round(), (reihen * kante * 1.35).round());
    final png = await b.toByteData(format: ui.ImageByteFormat.png);
    File('build/bild/fingerbild.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}
