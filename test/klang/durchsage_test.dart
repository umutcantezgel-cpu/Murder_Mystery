// An drei Spieltischen redet jemand mit. Wer dort Fragen, Vorgaben, Urteile oder Aufträge ändert, muss sie neu aufnehmen
// (`werkstatt/stimme.py tisch`), sonst bleiben sie stumm.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/durchsage.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

Map<String, dynamic> _json(String pfad) => jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final alibi = _json('content/alibi/vorrat.json'), zeuge = _json('content/augenzeuge/vorrat.json'), gesucht = _json('content/gesucht/vorrat.json');
  for (final s in ['de', 'en']) {
    test('Protokoll, Schaffner und Fahndung sagen alles, was auf dem Tisch liegt ($s)', () {
      final band = Kapitelstimme.aus('tisch', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}tisch/zeilen.band').readAsBytesSync()), t = _json('lib/l10n/app_$s.arb');
      List<String> liste(Object? was) => [for (final x in was! as List) (x as Map)[s] as String];
      final alle = [
        for (final art in (alibi['fragen'] as Map).values) for (final x in liste(art)) ('protokoll', x),
        for (final art in (alibi['protokoll'] as Map).values) for (final x in liste(art)) if (!x.contains('{')) ('protokoll', x),
        for (final x in liste(zeuge['gesucht'])) ('schaffner', '${t['zeuge_gesucht']}: $x'),
        for (final x in liste(zeuge['vorgaben'])) ('schaffner', x),
        for (final art in (zeuge['urteil'] as Map).values) for (final x in liste(art)) ('schaffner', x),
        for (final x in liste(gesucht['auftraege'])) ('fahndung', x),
        for (final x in liste(gesucht['zuletzt'])) ('fahndung', '${(t['gesucht_zuletzt'] as String).replaceAll('{wo}', x)}.'),
        for (final x in liste(gesucht['belohnung'])) ('fahndung', '${t['gesucht_belohnung']}: $x.'),
      ];
      expect(alle.length, greaterThan(280));
      expect([for (final (wer, x) in alle) if (!band.hat(wer, x)) '$wer: $x'], isEmpty, reason: s);
      band.dispose();
    });
  }

  testWidgets('Die Durchsage spricht, was neu dasteht, und schweigt, wenn die Seite geht', (tester) async {
    Durchsage.auchImTest = true;
    addTearDown(() {
      Durchsage.auchImTest = false;
      Durchsage.vergiss();
    });
    var text = 'Alle flüstern.';
    late StateSetter setze;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, s) {
            setze = s;
            return text.isEmpty ? const SizedBox() : Durchsage(zeilen: [('fahndung', text)], child: Text(text));
          },
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Alle flüstern.'), findsOneWidget);
    setze(() => text = 'Setzt euch auf eure Hände.');
    await tester.pump();
    setze(() => text = '');
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
