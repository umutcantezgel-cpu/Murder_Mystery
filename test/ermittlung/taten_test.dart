// Was der Text von den Leuten erzählt, tun sie auch: Jeder Eintrag gehört zu einer Begrüßung, die es gibt,
// die Figur kann es, und solange das Gespräch noch aussteht, sieht man es in der Welt.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show WahlOption;
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/taten.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/scene/sitzgelegenheit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Jede Tat gehört zu einem Gespräch, und die Figur kann sie', () async {
    final alle = await Ermittlungen.verzeichnis();
    for (final MapEntry(key: kapitel, value: leute) in taten.entries) {
      final g = await alle.lade(kapitel, mitgenommen: const {});
      final gespraeche = {for (final x in g.kapitel.gespraeche) x.id}, personen = {for (final x in g.kapitel.gespraeche) x.id.split('#').first};
      final merkmale = {
        for (final e in g.kapitel.ereignisse) ...['ereignis:${e.id}', for (final o in e.wahl?.optionen ?? const <WahlOption>[]) 'wahl:${e.id}=${o.id}'],
      };
      for (final MapEntry(key: id, value: t) in leute.entries) {
        if (id.split('@') case [final person, final seit]) {
          // Was jemand tut, seit etwas geschehen ist.
          expect(personen, contains(person), reason: '$kapitel: $id');
          expect(merkmale, contains(seit), reason: '$kapitel: $id');
        } else {
          expect(gespraeche, contains(id), reason: kapitel);
        }
        expect(t.tut != null || t.traegt != null || t.sitzt != null || t.kniet, isTrue, reason: '$kapitel: $id tut nichts');
        if (t.tut case final tut?) expect(Taetigkeit.values.asNameMap(), contains(tut), reason: '$kapitel: $id');
        if (t.sitzt case final auf?) expect(Sitzgelegenheit.values.asNameMap(), contains(auf), reason: '$kapitel: $id');
        if (t.traegt case final last?) expect(Last.values.asNameMap(), contains(last), reason: '$kapitel: $id');
      }
    }
  });

  test('Walter trinkt seinen Kaffee, bis man ihn anspricht', () async {
    final g = await (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {});
    final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
    addTearDown(karte.dispose);
    final walter = karte.figurenAnsicht().npcs.map((n) => n.id).firstWhere((id) => karte.spieltGerade(id) == 'tasse');
    karte.halte(still: true, spricht: 'walter');
    expect(karte.spieltGerade(walter), isNull, reason: 'Im Gespräch redet er mit den Händen');
    karte.halte(still: false);
    // In einer Szene hört er zu, wenn er dazugehört.
    karte.rede('marlies', unter: const {'marlies', 'walter'});
    expect(karte.spieltGerade(walter), 'zuhoeren');
    karte.rede(null, unter: const {});
    expect(karte.spieltGerade(walter), 'tasse');
  });

  test('Wer im Schlaf kein Wort sagt, schläft auch weiter, wenn man sich über ihn beugt', () async {
    final alle = await Ermittlungen.verzeichnis();
    Future<(ErmittlungsStand, ErmittlungsKarte)> lade(String kapitel) async {
      final g = await alle.lade(kapitel, mitgenommen: const {});
      final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      addTearDown(karte.dispose);
      return (stand, karte);
    }

    List<String?> tun(ErmittlungsKarte k) => [for (final n in k.figurenAnsicht().npcs) k.spieltGerade(n.id)];
    final (stand, karte) = await lade('abendfrieden_06');
    expect(schlaeftFest(stand, 'gisela'), isTrue);
    expect(schlaeftFest(stand, 'tarek'), isFalse);
    final schlafend = tun(karte).where((t) => t == 'schlafen').length;
    karte.halte(still: true, spricht: 'gisela');
    expect(tun(karte).where((t) => t == 'schlafen'), hasLength(schlafend));
    // Der Burgwart antwortet, also ist er dann wach.
    final (burg, _) = await lade('gewoelbe_06');
    expect(schlaeftFest(burg, 'burgwart'), isFalse);
  });
}
