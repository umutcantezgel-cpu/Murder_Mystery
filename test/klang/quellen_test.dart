import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/quellen.dart';
import 'package:mordakte_core/mordakte_core.dart' show TileGrid;

import '../party_widgets/hilfe.dart';

void main() {
  test('Jede Klangquelle ist gebacken', () {
    for (final name in [...Klangquellen.dinge.values, ...Klangquellen.raeume.values]) {
      expect(File('assets/klang/musik/$name.ogg').existsSync(), isTrue, reason: name);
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
}
