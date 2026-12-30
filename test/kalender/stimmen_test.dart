// Bruno Kolb und die Leute aus der Altstadt lesen den Abreißkalender vor. Wer an `tool/kalender/funde.txt` etwas ändert, muss es
// neu aufnehmen (`werkstatt/stimme.py kalender`), sonst bleibt es da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/kalender/vorrat.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

void main() {
  for (final s in ['de', 'en']) {
    test('Zu jedem Fundstück reden Kolb und die drei, die es vermissen ($s)', () {
      final band = Kapitelstimme.aus('kalender', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}kalender/zeilen.band').readAsBytesSync());
      final alle = [
        for (final f in Kalenderblaetter(jsonDecode(File('content/kalender/blaetter.json').readAsStringSync()) as Map<String, dynamic>, s).funde) ...[
          ('kolb', f.text),
          for (final p in f.leute) (p.wer, p.text),
          ('kolb', f.warum),
        ],
      ];
      expect(alle.length, greaterThanOrEqualTo(240));
      expect([for (final (wer, t) in alle) if (!band.hat(wer, t)) (wer, t)], isEmpty, reason: s);
      band.dispose();
    });
  }
}
