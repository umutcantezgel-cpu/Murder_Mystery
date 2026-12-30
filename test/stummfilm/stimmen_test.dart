// In den Mondschein-Lichtspielen redet jeder selbst: Wer in `content/stummfilm/` ein Gespräch ändert, muss es neu aufnehmen
// (`werkstatt/stimme.py stummfilm`), sonst bleibt es an der Stelle still.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/stummfilm/programm.dart';

void main() {
  String lies(String n) => File('content/stummfilm/$n.txt').readAsStringSync();
  final programm = Kinoprogramm.aus(lies('saal'), lies('noten'), lies('reste'), [for (var i = 1; i <= Kinoprogramm.anzahl; i++) lies('$i'.padLeft(2, '0'))], [for (var i = 1; i <= Kinoprogramm.anzahl; i++) lies('dreh${'$i'.padLeft(2, '0')}')]);

  for (final (s, ordner) in const [('de', ''), ('en', 'en/')]) {
    test('Jeder Satz im Kino ist eingesprochen ($s)', () {
      sprache.value = s;
      addTearDown(() => sprache.value = 'de');
      final band = Kapitelstimme.aus('stummfilm', File('assets/klang/stimme/${ordner}stummfilm/zeilen.band').readAsBytesSync());
      addTearDown(band.dispose);
      final reden = [
        for (final a in programm.abende) ...[...a.davor, ...a.danach, ...a.schluss],
      ];
      expect(reden.length, greaterThan(180));
      expect([for (final r in reden) if (!band.hat(r.wer, r.text.text)) '${r.wer}: ${r.text.text}'], isEmpty);
    });

    // Auf Englisch folgt der Dreh, sobald er aufgenommen ist.
    if (s == 'de') {
      test('Beim Dreh auch, samt allem, was Vilma zu den Klappen sagt ($s)', () {
        sprache.value = s;
        addTearDown(() => sprache.value = 'de');
        final band = Kapitelstimme.aus('stummfilm', File('assets/klang/stimme/${ordner}stummfilm/zeilen.band').readAsBytesSync());
        addTearDown(band.dispose);
        final reden = [
          for (final a in programm.drehtage) ...[
            for (final r in [...a.davor, ...a.danach, ...a.schluss]) (r.wer, r.text.text),
            for (final f in a.film) for (final k in f.klappen) ('vilma', k.sagt.text),
            for (final v in a.verdacht) ('', v.$2.text),
          ],
        ];
        expect(reden.length, greaterThan(270));
        expect([for (final r in reden) if (!band.hat(r.$1, r.$2)) '${r.$1}: ${r.$2}'], isEmpty);
      });
    }
  }
}
