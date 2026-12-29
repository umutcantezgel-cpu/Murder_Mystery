// Zeigt eine Filmszene als Bogen: FOLGE=1 SZENE=2 BILDER=16 flutter test --no-pub tool/bild/stummfilm_szene_test.dart
//   →  build/stummfilm/szene_1_2.png. Ohne SZENE alle Szenen der Folge untereinander.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stummfilm/abend.dart';
import 'package:mordakte/stummfilm/filmbild.dart';

void main() {
  final u = Platform.environment, nr = int.parse(u['FOLGE'] ?? '1'), n = int.parse(u['BILDER'] ?? '6');
  testWidgets('Folge $nr', (t) async {
    final a = Abend.lies(nr, File('content/stummfilm/${'$nr'.padLeft(2, '0')}.txt').readAsStringSync());
    final szenen = u['SZENE'] == null ? a.film : [a.film[int.parse(u['SZENE']!) - 1]];
    const spalten = 6, s = 0.62;
    final zeilen = (n / spalten).ceil();
    final g = Size(spalten * 404 * s, szenen.length * (zeilen * 304.0 + 6) * s);
    final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(s);
    for (final (y, sz) in szenen.indexed) {
      final f = Filmbild(sz, schaerfe: 1.3);
      for (var i = 0; i < n; i++) {
        c.save();
        c.translate((i % spalten) * 404, y * (zeilen * 304.0 + 6) + (i ~/ spalten) * 304);
        f.male(c, 1.5 + (sz.laenge - 3) * i / (n - 1));
        c.restore();
      }
    }
    final bild = rec.endRecording();
    await t.runAsync(() async {
      final i = await bild.toImage(g.width.round(), g.height.round());
      File('build/stummfilm/szene_$nr${u['SZENE'] == null ? '' : '_${u['SZENE']}'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
