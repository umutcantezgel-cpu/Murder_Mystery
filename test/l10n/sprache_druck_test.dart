// Der Druck passt auch in der übersetzten Fassung auf seine Seiten: Der Satz wirft, wenn ein Text nicht passt.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/erzaehlerakte_druck.dart';
import 'package:mordakte/party/kammer_laden.dart';
import 'package:mordakte_core/mordakte_core.dart' show FallCode;
import 'package:mordakte_core/party_druck.dart';

import 'sprache_test.dart' show fertig;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sprache.value = 'de');

  for (final MapEntry(key: kuerzel, value: akten) in fertig.entries) {
    for (final akte in akten) {
      test('$akte: Druckfassung auf $kuerzel', () async {
        sprache.value = kuerzel;
        final d = await PartyDaten.laden(rootBundle, fall: akte);
        if (!(d.akte?.hat('druckspiel') ?? false)) return markTestSkipped('$akte hat keine Druckfassung');
        Future<Uint8List> schrift(String name) async => (await rootBundle.load('assets/fonts/$name')).buffer.asUint8List();
        final stil = DruckStil(
          regular: await schrift('Inter-Regular.ttf'),
          fett: await schrift('Inter-Bold.ttf'),
          schreibmaschine: await schrift('SpecialElite-Regular.ttf'),
        );
        final b = d.kanon.besetzungJson;
        for (final rollen in {b['minRollen'] as int, b['maxRollen'] as int}) {
          for (final pfad in d.kanon.pfade) {
            final satz = DruckSatz.aus(d.kanon, d.texte, FallCode.fuerPfad(pfad, d.kanon.pfade), rollen: rollen, detektiv: 'w', rundendauerMinuten: 30);
            final datei = await druckAlles(DruckKontext(d.kanon, d.texte, satz, stil, diashow: d.diashow));
            expect(datei.bytes, isNotEmpty);
            final ziel = Platform.environment['DRUCK_ZIEL'];
            if (ziel != null) File('$ziel/${akte}_${pfad}_$rollen.pdf').writeAsBytesSync(datei.bytes);
          }
        }
      }, timeout: const Timeout(Duration(minutes: 5)));
    }

    test('Erzählerakte und langer Abend auf $kuerzel: kein deutscher Text, und die Akte passt auf ihre Seiten', () async {
      sprache.value = kuerzel;
      final d = await PartyDaten.laden(rootBundle, fall: 'schlosskeller');
      for (final einfluss in [false, true]) {
        final k = await erzaehlerakteKontext(d, einfluss: einfluss, rollen: d.kanon.besetzungJson['maxRollen'] as int);
        final datei = await erzaehlerakteDatei(k!);
        expect(datei.bytes, isNotEmpty);
        final ziel = Platform.environment['DRUCK_ZIEL'];
        if (ziel != null) File('$ziel/erzaehlerakte_$einfluss.pdf').writeAsBytesSync(datei.bytes);
      }
      for (final datei in ['party/schlosskeller/erzaehlerakte', 'welt/schlosskeller/vorspiel_morgen', 'welt/schlosskeller/erkundung', 'welt/schlosskeller/langfassung']) {
        final j = jsonDecode(await inhalte(rootBundle).loadString('content/$datei.json')) as Map;
        final text = jsonEncode({...j}..remove('hinweis')).replaceAll(RegExp('"(art|zustand|hinweis|name@de)":"[^"]*"'), '');
        expect(RegExp('"[^"]*[äöüßÄÖÜ„][^"]*"').allMatches(text).map((m) => m[0]), isEmpty, reason: datei);
      }
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('Kammerspiel auf $kuerzel: kein deutscher Text, und jede Personenzahl passt auf ihre Seiten', () async {
      sprache.value = kuerzel;
      final felder = jsonDecode(await rootBundle.loadString('content/sprachen/felder.json')) as Map;
      final eigennamen = RegExp((felder['eigennamen'] as List).cast<String>().map(RegExp.escape).join('|'));
      for (final d in kammerInhaltDateien) {
        final text = await inhalte(rootBundle).loadString('$kammerInhaltOrdner/$d');
        expect(RegExp('[^"]*[äöüßÄÖÜ„][^"]*').allMatches(text.replaceAll(eigennamen, '')).map((m) => m[0]), isEmpty, reason: d);
      }
      final (:inhalt, :stil) = await kammerGrundlageLaden();
      for (var personen = inhalt.fall.personenMin; personen <= inhalt.fall.personenMax; personen++) {
        final k = KammerKontext(inhalt, personen: personen, stil: stil, detektiv: personen.isEven ? 'w' : 'm');
        expect((await kammerAlles(k)).bytes, isNotEmpty);
        if (personen == inhalt.fall.personenMax) expect(await kammerEinzeldateien(k), isNotEmpty);
      }
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
