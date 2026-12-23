// Jede Figur auf der Karte hat in jeder Akte ihre eigene Renderer-Kennung.
// Früher trugen in drei Akten zwei Figuren dieselbe (zum Beispiel Ärztin und
// Gärtner): Eine fehlte dann im Bild, und wer sie antippte, sprach die andere an.
import 'dart:io';

import 'package:mordakte_core/mordakte_core.dart';
import 'package:test/test.dart';

import 'kanon_hilfe.dart';

void main() {
  final ordner = [
    for (final d in Directory('$repoWurzel/content/party').listSync().whereType<Directory>())
      if (File('${d.path}/raeume.json').existsSync()) d.path,
  ]..sort();

  for (final pfad in ordner) {
    final fall = pfad.split(Platform.pathSeparator).last;
    test('$fall: Kennungen sind eindeutig, Name und Ort passen zur Person', () {
      final k = Kanon.lade((p) => leseJson('$pfad/$p'));
      final darstellung = leseJson('$pfad/setting.json')['darstellung'] as Map?;
      final vorlage = leseJson('$repoWurzel/${darstellung?['vorlage'] ?? 'content/scenarios/ravensmoor.json'}');
      final kennungen = partyNpcKennungen(k, vorlage);
      expect(kennungen.values.toSet(), hasLength(kennungen.length));

      final suspects = {for (final s in ScenarioDef.fromJson(partySzenarioJson(k, vorlage)).suspects) s.id: s};
      expect(suspects.keys.toSet(), kennungen.values.toSet());
      // Querverweise der Vorlage bleiben gültig.
      expect(suspects.keys, containsAll([for (final s in vorlage['suspects'] as List) (s as Map)['id']]));
      for (final MapEntry(key: person, value: id) in kennungen.entries) {
        final f = k.figur(person)!;
        final ort = k.graph.orte[f['ermittlungsOrt'] as String]!;
        expect((suspects[id]!.x, suspects[id]!.y), (ort.x.floor(), ort.y.floor()), reason: person);
      }
    });
  }
}
