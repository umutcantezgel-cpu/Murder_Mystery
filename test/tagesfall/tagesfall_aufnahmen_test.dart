// Der „Fall des Tages“ hat zu jedem Text eine Aufnahme, in beiden Sprachen. Schlägt an, wenn sich ein
// Text ändert: Dann schweigt der Erzähler dort, bis neu aufgenommen ist (packages/mordakte_klang/werkstatt/stimme.py).
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/klang/tagesfall_stimme.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/tagesfall/tagesfall.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    sprache.value = 'de';
    Aufnahmen.instanz.sprache = 'de';
  });

  for (final s in ['de', 'en']) {
    test('Jeder kurze Fall ist aufgenommen: $s', () async {
      sprache.value = s;
      final aufnahmen = Aufnahmen.instanz;
      await aufnahmen.laden();
      aufnahmen.sprache = s;
      final faelle = await Tagesfall.laden();
      final stumm = [
        for (final f in faelle)
          for (final (kennung, text) in [
            ...TagesfallStimme.fall(f.id, titel: f.titel, text: f.text, frage: f.frage, leute: [for (final p in f.personen) (p.name, p.beschreibung, p.aussage)]),
            ...TagesfallStimme.tipp(f.id, f.tipp),
            ...TagesfallStimme.loesung(f.id, f.erklaerung),
          ])
            if (aufnahmen.datei('tagesfall', kennung, text) == null) kennung,
      ];
      expect(stumm, isEmpty);
    });
  }
}
