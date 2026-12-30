// Der Erzähler liest die Abende, Madame Contenance ruft die Befehle, und hinter der Tür redet jemand. Wer an `tool/butler/abende.txt`,
// `schluss.txt`, an einem Befehl in `aufgaben.txt` oder an den belauschten Sätzen in `worte.txt` etwas ändert, nimmt es neu auf
// (`werkstatt/stimme.py butler`), sonst bleibt es da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

void main() {
  for (final (i, s) in ['de', 'en'].indexed) {
    test('Die Abende, alle Befehle und die Stimmen hinter der Tür sind aufgenommen ($s)', () {
      final band = Kapitelstimme.aus('butler', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}butler/zeilen.band').readAsBytesSync());
      final v = jsonDecode(File('content/butler/vorrat.json').readAsStringSync()) as Map;
      final alle = <(String?, String)>[
        for (final Map a in (v['abende'] as List).cast()) for (final k in ['vor', 'gut', 'schlecht']) (null, a[k][i] as String),
        for (final t in (v['schluss'] as Map)['text'] as List) (null, t[i] as String),
        for (final Map a in (v['aufgaben'] as Map).values.cast()) ('contenance', a['befehl'][i] as String),
        for (final t in (v['worte'] as Map)['lauschen'] as List) ('tuer', t[i] as String),
      ];
      expect(alle.length, greaterThanOrEqualTo(95));
      expect([for (final (wer, t) in alle) if (!band.hat(wer, t)) (wer, t)], isEmpty, reason: s);
      band.dispose();
    });
  }
}
