// Der Erzähler liest die Winterabende, Emil Blatt ruft die Zeitung aus. Wer an `tool/vogelfrei/abende.txt`, an den Schlagzeilen in
// `saetze.txt` oder an den Sätzen `vog_…` der Zeitung etwas ändert, nimmt es neu auf (`werkstatt/stimme.py vogelfrei`), sonst bleibt es da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

void main() {
  Object? json(String pfad) => jsonDecode(File(pfad).readAsStringSync());

  for (final (i, s) in ['de', 'en'].indexed) {
    test('Die Abende im Wartesaal und die ganze Morgenzeitung haben eine Stimme ($s)', () {
      final band = Kapitelstimme.aus('vogelfrei', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}vogelfrei/zeilen.band').readAsBytesSync());
      final v = json('content/vogelfrei/vorrat.json')! as Map, l = json('lib/l10n/app_$s.arb')! as Map, saetze = v['saetze'] as Map;
      final staedte = ((json('content/elstern/vorrat.json')! as Map)['staedte'] as Map).values;
      final alle = <(String?, String)>[
        for (final Map a in (v['abende'] as List).cast()) for (final k in ['vor', 'gut', 'schlecht']) (null, a[k][i] as String),
        for (final t in (v['morgen'] as Map)['text'] as List) (null, t[i] as String),
        for (final t in saetze['fast'] as List) (null, t[i] as String),
        for (final k in ['ruhig', 'dieb', 'sprung']) for (final t in saetze['zeitung $k'] as List) ('emil', t[i] as String),
        for (final Map x in staedte.cast()) ('emil', (l['vog_fehlt'] as String).replaceAll('{stadt}', x['name'][i] as String).replaceAll('{was}', x['beute']['name'][i] as String)),
        for (final k in ['nebel', 'bahn', 'schiff', 'nachtzug', 'nirgends', 'sprung']) ('emil', l['vog_s_$k'] as String),
        for (final r in ['nord', 'nordost', 'ost', 'suedost', 'sued', 'suedwest', 'west', 'nordwest']) ('emil', (l['vog_s_richtung'] as String).replaceAll('{richtung}', l['els_$r'] as String)),
        for (final w in ['sturm', 'schnee', 'nebel', 'mond']) ('emil', (l['vog_vorhersage'] as String).replaceAll('{was}', l['vog_w_${w}_text'] as String)),
      ];
      expect(alle.length, greaterThanOrEqualTo(130));
      expect([for (final (wer, t) in alle) if (!band.hat(wer, t)) (wer, t)], isEmpty, reason: s);
      band.dispose();
    });
  }
}
