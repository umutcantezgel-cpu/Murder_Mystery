import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/quellen.dart';
import 'package:mordakte_core/mordakte_core.dart' show TileGrid;
import 'package:mordakte_klang/mordakte_klang.dart' show musikDatei;

import '../party_widgets/hilfe.dart';

void main() {
  test('Jede Klangquelle ist gebacken', () {
    final geraete = [for (final k in kapitelGeraete.values) for (final (_, g) in k) ...g.values];
    for (final name in {...Klangquellen.dinge.values, ...Klangquellen.gestalten.values, ...Klangquellen.raeume.values, ...Klangquellen.musik, ...geraete}.nonNulls) {
      expect(File('assets/klang/${musikDatei(name)}').existsSync(), isTrue, reason: name);
    }
  });

  test('Der Kamin in Ravensmoor wird leiser mit dem Weg, durch die Wand und zur Seite', () {
    final karte = TileGrid(akteDaten('ravensmoor').szenario.map);
    final orte = Klangquellen.orte(karte);
    final (name, x, y) = orte.firstWhere((o) => o.$1 == 'quelle_kamin');
    // Nur dieser eine Kamin, ohne die beiden anderen im Haus.
    final einer = [(name, x, y)];
    Ortsklang? bei(double dx, double dy) => Klangquellen.anStelle(karte, einer, x + dx, y + dy)[name];
    expect(bei(0, 0)!.laut, 1);
    expect(bei(Klangquellen.reichweite, 0), isNull);

    // Rundum gibt es freie Sicht und Wände; mit Sicht ist es immer lauter.
    final frei = <double>[], verdeckt = <double>[];
    for (final (dx, dy) in [(3.0, 0.0), (-3.0, 0.0), (0.0, 3.0), (0.0, -3.0)]) {
      (karte.lineOfSight(x + dx, y + dy, x, y) ? frei : verdeckt).add(bei(dx, dy)?.laut ?? 0);
    }
    expect(frei, isNotEmpty);
    expect(verdeckt, isNotEmpty);
    expect(frei.first, inExclusiveRange(verdeckt.first, 1));

    // Wer links vom Kamin steht (kleineres x), hört ihn rechts.
    expect(bei(-1, 0)!.lage, greaterThan(0));
    expect(bei(1, 0)!.lage, lessThan(0));
  });

  test('Zwei gleiche Dinge klingen als eines, das nähere', () {
    final karte = TileGrid(akteDaten('blue_palm').szenario.map);
    final neon = Klangquellen.orte(karte).where((o) => o.$1 == 'quelle_neon').toList();
    expect(neon.length, greaterThan(1));
    final (_, x, y) = neon.first;
    expect(Klangquellen.anStelle(karte, neon, x, y), {'quelle_neon': (laut: 1.0, lage: 0.0)});
  });

  test('Die Gestalt geht der Art vor: Jukebox statt Kühlung, die Kamera schweigt', () {
    Set<String> klingt(String akte, [Map<String, String?> geraete = const {}]) => {for (final (name, _, _) in Klangquellen.orte(TileGrid(akteDaten(akte).szenario.map), geraete)) name};
    expect(klingt('blue_palm'), containsAll(['quelle_jukebox', 'quelle_waschmaschine', 'quelle_trockner']));
    final studio = TileGrid(akteDaten('sendeschluss').szenario.map), laut = {for (final (_, x, y) in Klangquellen.orte(studio)) (x, y)};
    final kameras = studio.map.props.where((p) => p.gestalt == 'kamera');
    expect(kameras, isNotEmpty);
    expect(kameras.where((p) => laut.contains((p.x + 0.5, p.y + 0.5))), isEmpty);
    expect(klingt('abendfrieden'), containsAll(['quelle_bienen', 'quelle_regentonne']));
    expect(klingt('siegel'), contains('quelle_generator'));
    expect(klingt('siegel'), isNot(contains('quelle_grammophon')));
  });

  test('Im Kapitel laufen die Geräte, wie die Geschichte es erzählt', () {
    Set<String> klingt(String kapitel, [Set<String> weiss = const {}]) => {for (final (name, _, _) in Klangquellen.orte(TileGrid(akteDaten('siegel').szenario.map), geraeteStand(kapitel, weiss.contains))) name};
    expect(klingt('siegel_02'), isNot(contains('quelle_generator')));
    expect(klingt('siegel_06', {'ereignis:e_sturm2', 'ereignis:e_wind'}), containsAll(['quelle_grammophon', 'quelle_kurbel']));
    expect(klingt('siegel_06', {'ereignis:e_sturm2', 'ereignis:e_wind', 'ereignis:e_ruhe'}), isNot(contains('quelle_grammophon')));
    // Jedes Merkmal gibt es im Kapitel.
    for (final MapEntry(key: kapitel, value: liste) in kapitelGeraete.entries) {
      final trenner = kapitel.lastIndexOf('_'), akte = kapitel.substring(0, trenner), nr = kapitel.substring(trenner + 1);
      for (final merkmal in [for (final (m, _) in liste) ...?m?.split('+')]) {
        for (final kennung in merkmal.replaceFirst(RegExp('^(ereignis|raetsel|thema|griff):'), '').split('.')) {
          expect(File('content/ermittlung/$akte/$nr.json').readAsStringSync(), contains('"$kennung"'), reason: '$kapitel $merkmal');
        }
      }
    }
  });

  test('Jedes klingende Möbelstück steht in seinem Kapitel, und sein Geräusch ist gebacken', () {
    for (final MapEntry(key: ort, value: (klang, _)) in kapitelDinge.entries) {
      final [kapitel, ding] = ort.split('/');
      final trenner = kapitel.lastIndexOf('_');
      final k = jsonDecode(File('content/ermittlung/${kapitel.substring(0, trenner)}/${kapitel.substring(trenner + 1)}.json').readAsStringSync()) as Map;
      expect([for (final d in k['dinge'] as List) (d as Map)['id']], contains(ding), reason: ort);
      expect(File('assets/klang/${musikDatei(klang)}').existsSync(), isTrue, reason: klang);
    }
  });
}
