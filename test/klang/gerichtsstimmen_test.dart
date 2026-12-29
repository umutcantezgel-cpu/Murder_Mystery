// „Vor Gericht“ spricht jede Zeile, die nicht die eigene ist: Wer an den Texten einer Verhandlung etwas
// ändert, muss sie neu aufnehmen (`werkstatt/stimme.py gericht`), sonst bleibt es an der Stelle still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/klang/klang.dart';

/// Alle Zeilen einer Verhandlung: wer, deutsch, englisch.
Iterable<(String?, String, String)> _zeilen(Map<String, Object?> v) sync* {
  Iterable<(String?, String, String)> liste(Object? l) => [
    for (final z in (l as List?) ?? const [])
      if (z case [final String? wer, final String de, final String en]) (wer, de, en),
  ];
  for (final szene in (v['szenen']! as Map).values) {
    yield* liste(szene);
  }
  for (final h in (v['halbe']! as List).cast<Map<String, Object?>>()) {
    yield* liste(h['auftakt']);
    for (final satz in ['satz', 'falsch']) {
      if (h[satz] case [final String de, final String en]) yield ('anklage', de, en);
    }
    for (final a in (h['antworten']! as List).cast<Map<String, Object?>>()) {
      yield* liste(a['zeilen']);
    }
  }
  for (final z in (v['zeugen']! as List).cast<Map<String, Object?>>()) {
    yield* liste(z['auftakt']);
    for (final f in (z['fragen']! as List).cast<Map<String, Object?>>()) {
      yield* liste(f['zeilen']);
    }
  }
  for (final x in [...v['saetze']! as List, ...v['urteile']! as List]) {
    yield* liste((x as Map)['zeilen']);
  }
}

void main() {
  final akten = [
    for (final f in Directory('content/verhandlung').listSync().whereType<File>())
      if (f.path.endsWith('.json') && !f.path.endsWith('index.json')) f.uri.pathSegments.last.split('.').first,
  ]..sort();

  for (final akte in akten) {
    test('Gericht, $akte: Jede Zeile ist eingesprochen', () {
      final alle = _zeilen(jsonDecode(File('content/verhandlung/$akte.json').readAsStringSync()) as Map<String, Object?>).where((z) => z.$1 != 'ich').toList();
      expect(alle.length, greaterThan(80));
      for (final (nr, ordner) in ['', 'en/'].indexed) {
        final band = Kapitelstimme.aus('gericht_$akte', File('assets/klang/stimme/${ordner}gericht_$akte/zeilen.band').readAsBytesSync());
        expect([for (final (wer, de, en) in alle) if (!band.hat(wer, nr == 0 ? de : en)) '$wer: ${nr == 0 ? de : en}'], isEmpty, reason: ordner);
        band.dispose();
      }
    });
  }

  test('Die Geräusche in den Verhandlungen gibt es alle', () {
    final plan = jsonDecode(File('packages/mordakte_klang/werkstatt/kapitelklang.json').readAsStringSync()) as Map<String, Object?>;
    var zahl = 0;
    for (final akte in akten) {
      final text = File('content/verhandlung/$akte.json').readAsStringSync().replaceAll(r'\"', '"');
      for (final g in (plan['gericht_$akte']! as List).cast<Map<String, Object?>>()) {
        expect(Klang.szenenDatei(g['klang']! as String), isNotNull, reason: '${g['klang']}');
        // Steht der Satz nicht mehr da, klingt es auch nicht mehr.
        for (final s in ['de', 'en']) {
          expect(text, contains(g[s]! as String), reason: akte);
        }
        zahl++;
      }
    }
    expect(zahl, greaterThan(50));
  });
}
