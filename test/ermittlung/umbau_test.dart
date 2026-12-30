// Was sich an einem Ort im Lauf der Geschichte ändert, steht auch auf der Karte: Unter der Plane im Schrebergarten
// liegt ein Becken, nach dem Sturm sieht man es, und Jutta schwimmt darin ihre drei Bahnen.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/umbau.dart';
import 'package:mordakte/game/scene/becken.dart';
import 'package:mordakte/game/scene/kleintiere.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(ErmittlungsStand, ErmittlungsKarte)> lade(String kapitel) async {
    final g = await (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {});
    final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
    addTearDown(karte.dispose);
    return (stand, karte);
  }

  Becken becken(ErmittlungsKarte k) => Becken.aus(k.scenario!.map.props).single;

  test('Jeder Umbau passt an seinen Ort, und niemand steht darin, der nicht schwimmen will', () async {
    for (final MapEntry(key: kapitel, value: liste) in umbauten.entries) {
      final (stand, karte) = await lade(kapitel);
      final merkmale = {for (final e in stand.kapitel.ereignisse) 'ereignis:${e.id}'};
      for (final u in liste) {
        if (u.ab case final ab?) expect(merkmale, contains(ab), reason: kapitel);
        final raeume = {for (final (x, y) in u.kacheln) karte.daten.kanon.graph.raumAn(x + 0.5, y + 0.5)?.id};
        expect(raeume, hasLength(1), reason: '$kapitel: ${u.id} liegt in einem einzigen Raum');
        expect(raeume.single, isNotNull);
        for (final (was, x, y) in u.treibt) {
          expect(Kleintiere.arten, contains(was));
          expect(u.kacheln, contains((x.floor(), y.floor())), reason: '$kapitel: $was treibt an Land');
        }
      }
      if (liste.any((u) => u.art == null)) continue;
      final feld = becken(karte).feld;
      for (final n in karte.figurenAnsicht().npcs) {
        expect(feld.contains(Offset(n.x, n.y)), isFalse, reason: '$kapitel: ${n.id} steht im Wasser');
      }
      for (final s in stand.kapitel.stellen) {
        if (karte.platz(s.platz) case (final x, final y)) expect(feld.contains(Offset(x, y)), isFalse, reason: '$kapitel: ${s.id} liegt im Wasser');
      }
    }
  });

  test('Der Sturm deckt das Becken auf: Vorher geht man um die Plane herum, danach ist Wasser darin', () async {
    final (stand, karte) = await lade('abendfrieden_03');
    expect(karte.raster.canStand(17.5, 23.5, Tuning.playerRadius), isFalse);
    expect(becken(karte).tiefe(18, 23.5), 0);
    final vorher = karte.scenario!.id;
    stand.geschieht(stand.kapitel.ereignisse.firstWhere((e) => e.id == 'e_leuchtet'));
    expect(karte.scenario!.id, isNot(vorher), reason: 'Der Renderer merkt sonst nichts davon');
    expect(karte.ebenenSzenarien, containsAll([vorher, karte.scenario!.id]), reason: 'und blendet hinüber');
    expect(becken(karte).tiefe(18, 23.5), greaterThan(0.3));
    expect(karte.kleines.map((k) => k.art), contains('badeente'));
    final (_, danach) = await lade('abendfrieden_04');
    expect(danach.raster.canStand(17.5, 23.5, Tuning.playerRadius), isTrue, reason: 'Hineinwaten darf man');
    final (_, winter) = await lade('abendfrieden_08');
    expect(becken(winter).tiefe(18, 23.5), 0, reason: 'Das Eis trägt');
  });

  test('Jutta schwimmt von der ersten Zeile an, bis man sich entschieden hat', () async {
    final (stand, karte) = await lade('abendfrieden_06');
    NpcView jutta() => karte.figurenAnsicht().npcs.firstWhere((n) => n.id == karte.daten.npcKennung['jutta']);
    expect(karte.spieltGerade(jutta().id), isNot('schwimmen'));
    final e = stand.kapitel.ereignisse.firstWhere((e) => e.id == 'e_bahnen');
    stand.geschieht(e);
    expect(karte.spieltGerade(jutta().id), 'schwimmen');
    expect(becken(karte).tiefe(jutta().x, jutta().y), greaterThan(0));
    stand.waehle(e, e.wahl!.optionen.first);
    expect(karte.spieltGerade(jutta().id), 'keine');
  });

  test('Eine Bahn führt von Wand zu Wand und bleibt im Wasser', () {
    for (final feld in const [Rect.fromLTWH(17, 22, 2, 4), Rect.fromLTWH(3, 4, 6, 3)]) {
      final b = Becken(feld);
      Offset? vorher;
      var kleinste = double.infinity, groesste = 0.0;
      for (var t = 0.0; t < 40; t += 0.05) {
        final (:ort, :blick, :zug) = b.bahn(t);
        expect(feld.deflate(0.3).contains(ort), isTrue, reason: '$t');
        expect(blick.isFinite && zug >= 0 && zug < 1, isTrue);
        final s = feld.height > feld.width ? ort.dy - feld.top : ort.dx - feld.left;
        if (s < kleinste) kleinste = s;
        if (s > groesste) groesste = s;
        if (vorher != null) expect((ort - vorher).distance, lessThan(0.3), reason: 'Bei $t springt sie');
        vorher = ort;
      }
      expect(groesste - kleinste, greaterThan((feld.height > feld.width ? feld.height : feld.width) - 1.5));
    }
  });
}
