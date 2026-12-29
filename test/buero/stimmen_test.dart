// Im Büro redet jeder selbst: Wer an `content/buero/besuche.json` etwas ändert, muss es neu aufnehmen
// (`werkstatt/stimme.py buero`), sonst bleibt es an der Stelle still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/buero/besuch.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/klang/klang.dart';
import 'package:mordakte/l10n/sprache.dart';

void main() {
  final roh = jsonDecode(File('content/buero/besuche.json').readAsStringSync()) as Map<String, Object?>;

  for (final (s, ordner) in const [('de', ''), ('en', 'en/')]) {
    test('Jeder Satz im Büro ist eingesprochen ($s)', () {
      sprache.value = s;
      addTearDown(() => sprache.value = 'de');
      final buch = Besuchsbuch.lies(roh);
      final haus = [
        for (final p in buch.leute.values)
          for (final a in p.alltag) ...a.saetze,
        for (final w in buch.wuensche) ...[(wer: w.wer, text: w.bitte), (wer: w.wer, text: w.dank)],
      ];
      final besuch = [
        for (final b in buch.besuche) ...[...b.saetze, for (final a in b.antworten) ...a.saetze],
      ];
      for (final (name, saetze) in [('buero', haus), ('buero_besuch', besuch)]) {
        final band = Kapitelstimme.aus(name, File('assets/klang/stimme/$ordner$name/zeilen.band').readAsBytesSync());
        expect(saetze.length, greaterThan(150));
        expect([for (final z in saetze) if (z.wer != 'du' && !band.hat(z.wer, z.text)) '${z.wer}: ${z.text}'], isEmpty, reason: '$ordner$name');
        band.dispose();
      }
    });
  }

  test('Die Geräusche der Besuche gibt es, und ihre Sätze stehen noch da', () {
    final plan = jsonDecode(File('packages/mordakte_klang/werkstatt/kapitelklang.json').readAsStringSync()) as Map<String, Object?>;
    final text = File('content/buero/besuche.json').readAsStringSync().replaceAll(r'\"', '"');
    final liste = (plan['buero_besuch']! as List).cast<Map<String, Object?>>();
    expect(liste.length, greaterThan(40));
    for (final g in liste) {
      expect(Klang.szenenDatei(g['klang']! as String), isNotNull, reason: '${g['klang']}');
      for (final s in ['de', 'en']) {
        expect(text, contains(g[s]! as String));
      }
    }
  });

  test('Je voller das Büro, desto mehr spielen mit; im Gespräch wird es leiser', () {
    final leer = kapitelKlang('buero', Kapitelszene.erkunden, tag: true), voll = kapitelKlang('buero', Kapitelszene.erkunden, tag: true, druck: 1);
    final rede = kapitelKlang('buero', Kapitelszene.gespraech, tag: true, druck: 1);
    expect({leer.musik, voll.musik, rede.musik}, {'spiel_buero'});
    expect((leer.zweispurig, leer.spannung), (true, 0));
    expect(voll.spannung, greaterThan(0.8));
    expect(rede.pegel, lessThan(voll.pegel));
  });
}
