// Willibald Zwirn spricht selbst, auch was er an den Rand geschrieben hat. Wer an `tool/stammrunde/zwirn.txt` oder `randnotizen.txt`
// etwas ändert, muss ihn neu aufnehmen (`werkstatt/stimme.py stammrunde`), sonst bleibt er da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

void main() {
  final v = jsonDecode(File('content/stammrunde/vorrat.json').readAsStringSync()) as Map<String, dynamic>;
  for (final (i, s) in ['de', 'en'].indexed) {
    test('Der Schriftführer sagt alles, was von ihm dasteht ($s)', () {
      final band = Kapitelstimme.aus('stammrunde', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}stammrunde/zeilen.band').readAsBytesSync());
      final alle = [
        for (final liste in (v['zwirn'] as Map).values) for (final x in liste as List) (x as List)[i] as String,
        for (final n in v['notizen'] as List) ((n as Map)['text'] as List)[i] as String,
      ];
      expect(alle.length, greaterThan(28));
      expect([for (final t in alle) if (!band.hat('zwirn', t)) t], isEmpty, reason: s);
      band.dispose();
    });
  }
}
