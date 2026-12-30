// Die zweite Sprache der Inhalte (`content/sprachen/`): Die Tafeln greifen beim Laden, die Kennungen
// bleiben, und in einer fertig übersetzten Akte steht kein deutscher Text mehr.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/session/scenario_repository.dart';
import 'package:mordakte_core/sprache.dart';

/// Vollständig übersetzte Akten je Sprache.
const fertig = {
  'en': ['ravensmoor', 'schlosskeller', 'gewoelbe', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sprache.value = 'de');

  test('auf Deutsch liest die App das Bündel selbst', () => expect(identical(inhalte(rootBundle), rootBundle), isTrue));

  test('Oberfläche: jeder Schlüssel ist auf Englisch da, mit allen Zweigen seiner Auswahl', () {
    Map<String, Object?> arb(String s) => jsonDecode(File('lib/l10n/app_$s.arb').readAsStringSync()) as Map<String, Object?>;
    final de = arb('de'), en = arb('en');
    Set<String> zweige(String t) => t.contains(', select,') ? {for (final m in RegExp(r'(\w+)\{').allMatches(t)) m[1]!} : const {};
    expect([for (final k in de.keys) if (!k.startsWith('@') && !en.containsKey(k)) k], isEmpty);
    // Kommt eine Übersetzung ohne Auswahl aus, braucht sie die Zweige nicht.
    expect([
      for (final e in en.entries)
        if (e.value case final String t when !e.key.startsWith('@') && t.contains(', select,'))
          for (final z in zweige(de[e.key] as String? ?? '').difference(zweige(t))) '${e.key}: $z',
    ], isEmpty);
  });

  test('Dateien ohne Tafel bleiben, wie sie sind', () {
    expect(Sprachtafel.akteVon('content/scenarios/ravensmoor.json'), isNull);
    expect(Sprachtafel.akteVon('content/party/zusatz/ravensmoor/abstecher.json'), 'ravensmoor');
    expect(Sprachtafel.akteVon('content/party/basis-ui/texte/ui-finale.json'), Sprachtafel.gemeinsam);
    expect(Sprachtafel.akteVon('content/karten/mordakte.json'), Sprachtafel.gemeinsam);
  });

  test('klassische Fälle: jeder Text ist auf Englisch da und folgt der Sprache der App', () async {
    final faelle = (await ScenarioRepository.load()).scenarios;
    expect(faelle.keys, unorderedEquals(['ravensmoor', 'nachtexpress', 'blue_palm']));
    for (final id in faelle.keys) {
      final roh = jsonDecode(await rootBundle.loadString('content/scenarios/$id.json')) as Map<String, Object?>;
      final ohne = <String>[];
      void suche(Object? j) {
        if (j case {'de': final String de} when de.isNotEmpty && j['en'] == null) ohne.add('$id: $de');
        if (j is Map) j.values.forEach(suche);
        if (j is List) j.forEach(suche);
      }

      suche(await mitUebersetzungen(roh, rootBundle));
      expect(ohne, isEmpty);
    }
    final ort = faelle['ravensmoor']!.map.rooms.first.name;
    expect(ort.resolve(), 'Bibliothek');
    sprache.value = 'en';
    expect(ort.resolve(), 'Library');
  });

  for (final MapEntry(key: kuerzel, value: akten) in fertig.entries) {
    for (final akte in akten) {
      test('$akte auf $kuerzel: gleiche Figuren, Pfade und Regeln, andere Texte', () async {
        final de = await PartyDaten.laden(rootBundle, fall: akte);
        sprache.value = kuerzel;
        final andere = await PartyDaten.laden(rootBundle, fall: akte);
        expect(andere.kanon.pfade, de.kanon.pfade);
        expect([for (final f in andere.kanon.figuren) f['id']], [for (final f in de.kanon.figuren) f['id']]);
        expect(andere.kanon.fall['untertitel'], isNot(de.kanon.fall['untertitel']));
        String moebel(PartyDaten d) => [for (final e in d.kanon.graph.einrichtung.values) '${e.id}: ${e.urname}'].join('\n');
        expect(moebel(andere), moebel(de), reason: 'die Szene zeichnet Möbel nach ihrem deutschen Namen');
        expect(andere.texte.sammlung.bausteine.keys, de.texte.sammlung.bausteine.keys);
        final felder = jsonDecode(await rootBundle.loadString('content/sprachen/felder.json')) as Map;
        final eigennamen = RegExp((felder['eigennamen'] as List).cast<String>().map(RegExp.escape).join('|'));
        final deutsch = [
          for (final b in andere.texte.sammlung.bausteine.entries)
            if (RegExp('[äöüßÄÖÜ„]').hasMatch(b.value.replaceAll(eigennamen, ''))) '${b.key}: ${b.value}',
        ];
        expect(deutsch, isEmpty);
        final karten = await ladeKartenKatalog();
        expect(karten.karten, isNotEmpty);
      });
    }
  }
}
