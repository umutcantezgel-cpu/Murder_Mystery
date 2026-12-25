// Leben im Freien: In den Kapiteln mit Hof, Garten oder Straße wohnen Tiere. Sie stehen auf freiem Boden oder auf
// einem Möbel, gehen einem aus dem Weg, kommen wieder und ändern nichts am Fall.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/scene/kleintiere.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/game/tiere.dart';
import 'package:mordakte_core/mordakte_core.dart' show dist;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Draußen wohnt jemand, und im Winter schläft der Igel', () async {
    final alle = await Ermittlungen.verzeichnis();
    final gezaehlt = <String, int>{};
    var kapitelMit = 0;
    for (final kapitel in alle.kapitel) {
      final g = await alle.lade(kapitel, mitgenommen: const {});
      final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      final vorher = '${stand.alsJson()}', raeume = [for (final r in karte.scenario!.map.rooms) if (r.outdoor) r];
      List<Kleines> tiere() => [for (final k in karte.kleines) if (k.id.startsWith('tier/')) k];
      if (tiere().isNotEmpty) kapitelMit++;
      for (final t in tiere()) {
        expect(Kleintiere.arten, contains(t.art));
        gezaehlt[t.art] = (gezaehlt[t.art] ?? 0) + 1;
        expect(raeume.any((r) => t.x >= r.x && t.x < r.x + r.w && t.y >= r.y && t.y < r.y + r.h), isTrue, reason: '$kapitel: ${t.id} ist nicht draußen');
        if (t.stuetze == null) expect(karte.raster.canStand(t.x, t.y, 0.1), isTrue, reason: '$kapitel: ${t.id} steckt in etwas');
        if (g.daten.szenario.theme.verschneit) expect(t.art, isNot(anyOf('igel', 'frosch', 'eidechse')), reason: kapitel);
      }
      for (var i = 0; i < 40; i++) {
        karte.szenenSchritt(0.05);
      }
      expect('${stand.alsJson()}', vorher, reason: kapitel);
      karte.dispose();
    }
    // ignore: avoid_print
    print('$kapitelMit Kapitel mit Tieren: $gezaehlt');
    expect(kapitelMit, greaterThan(70));
  });

  test('Sie weichen aus, kommen wieder und trauen sich zu dem, der still bleibt', () async {
    final alle = await Ermittlungen.verzeichnis();
    final gesehen = <String>{};
    for (final kapitel in ['ravensmoor_01', 'abendfrieden_01', 'siegel_01', 'geschichte_24', 'sendeschluss_01', 'gewoelbe_01', 'blue_palm_01']) {
      final daten = (await alle.lade(kapitel, mitgenommen: const {})).daten, karte = ErmittlungsKarte(daten, ErmittlungsStand((await alle.lade(kapitel, mitgenommen: const {})).kapitel), onZiel: ({stelle, person}) {});
      final welt = karte.scenario!, tiere = Freilandtiere(welt, karte.raster, samen: 7, schnee: welt.theme.verschneit);
      final zahl = tiere.zahl;
      expect(zahl, greaterThan(0), reason: kapitel);
      for (final t in [...tiere.bilder]) {
        final jetzt = tiere.bilder.where((k) => k.id == t.id).firstOrNull;
        if (jetzt == null) continue;
        // Mitten hinein: Nach drei Sekunden steht keiner mehr auf den Füßen des Detektivs, außer dem Igel.
        for (var i = 0; i < 60; i++) {
          tiere.schritt(0.05, jetzt.x + i * 0.004, jetzt.y);
          gesehen.addAll([for (final k in tiere.bilder) '${k.art} ${k.tut}']);
        }
        final danach = tiere.bilder.where((k) => k.id == t.id).firstOrNull;
        if (t.art == 'igel') {
          expect(danach?.tut, 'kugel');
        } else if (danach != null) {
          expect(dist(danach.x, danach.y, jetzt.x, jetzt.y), greaterThan(0.6), reason: '$kapitel: ${t.id}');
        }
      }
      // Weit weg sind nach einer Minute alle wieder da.
      for (var i = 0; i < 1400; i++) {
        tiere.schritt(0.05, -40, -40);
      }
      expect(tiere.bilder.length, zahl, reason: kapitel);
      // Wer sich hinsetzt und wartet, bekommt Besuch.
      final (x, y) = (tiere.bilder.first.x, tiere.bilder.first.y);
      var naechstes = double.infinity;
      for (var i = 0; i < 1400; i++) {
        tiere.schritt(0.05, x, y);
        if (i > 200) naechstes = [naechstes, for (final k in tiere.bilder) if (k.tut == 'sitzt') dist(k.x, k.y, x, y)].reduce((a, b) => a < b ? a : b);
      }
      expect(naechstes, lessThan(3.2), reason: kapitel);
      karte.dispose();
    }
    expect(gesehen, containsAll(['dohle fliegt', 'spatz fliegt', 'frosch laeuft', 'igel kugel', 'eidechse laeuft', 'eichhorn laeuft']));
  });
}
