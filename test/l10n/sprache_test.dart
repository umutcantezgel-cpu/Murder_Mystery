// Die zweite Sprache der Inhalte (`content/sprachen/`): Die Tafeln greifen beim Laden, die Kennungen
// bleiben, und in einer fertig übersetzten Akte steht kein deutscher Text mehr.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte_core/sprache.dart';

/// Vollständig übersetzte Akten je Sprache.
const fertig = {
  'en': [
    'ravensmoor',
    'schlosskeller',
    'gewoelbe',
    'nachtexpress',
    'blue_palm',
    'sendeschluss',
    'abendfrieden',
    'siegel',
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sprache.value = 'de');

  test(
    'auf Deutsch liest die App das Bündel selbst',
    () => expect(identical(inhalte(rootBundle), rootBundle), isTrue),
  );

  test('Dateien ohne Tafel bleiben, wie sie sind', () {
    expect(Sprachtafel.akteVon('content/scenarios/ravensmoor.json'), isNull);
    expect(
      Sprachtafel.akteVon('content/party/zusatz/ravensmoor/abstecher.json'),
      'ravensmoor',
    );
    expect(
      Sprachtafel.akteVon('content/party/basis-ui/texte/ui-finale.json'),
      Sprachtafel.gemeinsam,
    );
    expect(
      Sprachtafel.akteVon('content/karten/mordakte.json'),
      Sprachtafel.gemeinsam,
    );
  });

  for (final MapEntry(key: kuerzel, value: akten) in fertig.entries) {
    for (final akte in akten) {
      test(
        '$akte auf $kuerzel: gleiche Figuren, Pfade und Regeln, andere Texte',
        () async {
          final de = await PartyDaten.laden(rootBundle, fall: akte);
          sprache.value = kuerzel;
          final andere = await PartyDaten.laden(rootBundle, fall: akte);
          expect(andere.kanon.pfade, de.kanon.pfade);
          expect(
            [for (final f in andere.kanon.figuren) f['id']],
            [for (final f in de.kanon.figuren) f['id']],
          );
          expect(
            andere.kanon.fall['untertitel'],
            isNot(de.kanon.fall['untertitel']),
          );
          expect(
            andere.texte.sammlung.bausteine.keys,
            de.texte.sammlung.bausteine.keys,
          );
          final felder = jsonDecode(
            await rootBundle.loadString('content/sprachen/felder.json'),
          ) as Map;
          final eigennamen = RegExp(
            (felder['eigennamen'] as List)
                .cast<String>()
                .map(RegExp.escape)
                .join('|'),
          );
          final deutsch = [
            for (final b in andere.texte.sammlung.bausteine.entries)
              if (RegExp('[äöüßÄÖÜ„]')
                  .hasMatch(b.value.replaceAll(eigennamen, '')))
                '${b.key}: ${b.value}',
          ];
          expect(deutsch, isEmpty);
          final karten = await ladeKartenKatalog();
          expect(karten.karten, isNotEmpty);
        },
      );
    }
  }
}
