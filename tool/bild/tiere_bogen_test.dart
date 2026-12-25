// Zeigt die Tiere im Freien, je Art sitzend, unterwegs und (Vögel) im Flug, zweimal so groß wie im Spiel.
//   [WAS=dohle,igel] flutter test --no-pub tool/bild/tiere_bogen_test.dart     # build/bild/tiere.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/kleintiere.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';

void main() {
  test('Tiere', () async {
    final was = Platform.environment['WAS']?.split(',') ?? const ['taube', 'spatz', 'dohle', 'rotkehlchen', 'moewe', 'eichhorn', 'hase', 'maus', 'springmaus', 'eidechse', 'frosch', 'igel'];
    const breit = 60.0, hoch = 46.0, s = 4.0, spalten = 7;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)
      ..scale(s)
      ..drawRect(Rect.fromLTWH(0, 0, breit * spalten, hoch * was.length), Paint()..color = const Color(0xFF5C6655));
    for (final (i, a) in was.indexed) {
      for (final (j, (tut, schritt)) in const [('sitzt', 0.0), ('sitzt', 0.0), ('laeuft', 0.15), ('laeuft', 0.4), ('fliegt', 0.0), ('fliegt', 0.0), ('kugel', 0.0)].indexed) {
        Kleintiere.male(c, Offset((j + 0.5) * breit, (i + 1) * hoch - 8), Kleines('t', a, 0, 0, tut: tut, schritt: schritt, z: tut == 'fliegt' ? 0.3 : 0), j * 0.83);
      }
    }
    final b = await rec.endRecording().toImage((breit * spalten * s).round(), (hoch * was.length * s).round());
    File('build/bild/tiere.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
  });
}
