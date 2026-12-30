// Notburga Zapf spricht selbst. Wer in `content/maulwurf/vorrat.json` unter `zentrale` etwas ändert, muss sie neu
// aufnehmen (`werkstatt/stimme.py maulwurf`), sonst bleibt sie da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

void main() {
  final zentrale = (jsonDecode(File('content/maulwurf/vorrat.json').readAsStringSync()) as Map)['zentrale'] as Map;
  for (final s in ['de', 'en']) {
    test('Die Nachtzentrale sagt alles, was von ihr auf dem Bildschirm steht ($s)', () {
      final band = Kapitelstimme.aus('maulwurf', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}maulwurf/zeilen.band').readAsBytesSync());
      final alle = [for (final liste in zentrale.values) for (final x in liste as List) (x as Map)[s] as String];
      expect(alle.length, greaterThan(30));
      expect([for (final t in alle) if (!band.hat('zapf', t)) t], isEmpty, reason: s);
      band.dispose();
    });
  }
}
