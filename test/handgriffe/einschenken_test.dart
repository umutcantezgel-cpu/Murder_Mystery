import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/theke.dart';
import 'package:mordakte/handgriffe/einschenken_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Schenkt eine Tasse ein, bis sie [bis] erreicht hat, und wartet dann.
List<Einschenkereignis> _schenke(EinschenkSpiel s, int i, double bis) {
  final was = <Einschenkereignis>[];
  for (var k = 0; k < 2000 && s.tassen[i].stand < bis; k++) {
    s.neige(0.7);
    was.addAll(s.schritt(0.02, unter: i));
  }
  s.neige(0);
  for (var k = 0; k < 60; k++) {
    was.addAll(s.schritt(0.02, unter: i));
  }
  return was;
}

void main() {
  setUpAll(echteSchriften);

  test('Zwei Tassen bis zum Strich, ohne einen Tropfen daneben', () {
    final s = EinschenkSpiel(einschenkSzene);
    expect(_schenke(s, 0, 0.67), [Einschenkereignis.gut]);
    expect(s.naechste, 1);
    expect(_schenke(s, 1, 0.87), [Einschenkereignis.gut, Einschenkereignis.geschafft]);
    expect(s.daneben, 0);
    expect(s.ergebnis.guete, 3);
  });

  test('Zu voll: abtrinken, bis es stimmt', () {
    final s = EinschenkSpiel(einschenkSzene);
    expect(s.schluck(0), isFalse);
    expect(_schenke(s, 0, 0.95), [Einschenkereignis.zuVoll]);
    expect(s.tassen[0].gut, isFalse);
    while (s.schluck(0)) {}
    expect(s.schritt(0.02), [Einschenkereignis.gut]);
  });

  test('Daneben geht daneben, und leicht geneigt läuft noch nichts', () {
    final s = EinschenkSpiel(einschenkSzene)..neige(0.15);
    for (var k = 0; k < 50; k++) {
      expect(s.schritt(0.02), isEmpty);
    }
    s.neige(1);
    final was = [for (var k = 0; k < 40; k++) ...s.schritt(0.02)];
    expect(was, contains(Einschenkereignis.verschuettet));
    expect(s.tassen.every((t) => t.stand == 0), isTrue);
  });

  test('Je leerer die Kanne, desto weiter muss man sie neigen', () {
    final s = EinschenkSpiel(einschenkSzene), voll = s.schwelle;
    _schenke(s, 0, 0.68);
    expect(s.schwelle, greaterThan(voll + 0.05));
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: selbst einschenken, dann mit Tipps bis zum Schluss', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, einschenkSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (frei, u) = freieFlaeche(t);
      final p = Thekenplan(frei, 2, Gefaess.becher);
      final g = await t.startGesture(Offset(p.tassen[0].center.dx, p.tuelle - 6 * p.m) * u);
      await t.pump(const Duration(milliseconds: 50));
      await g.moveBy(Offset(0, 11 * p.m * u));
      await warte(t, 12);
      await g.up();
      await warte(t, 12);
      for (var i = 0; i < 400 && find.byKey(const Key('einschenken-fertig')).evaluate().isEmpty; i++) {
        if (i % 20 == 0 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('handgriff-tipp')));
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.tap(find.byKey(const Key('einschenken-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Daneben geschenkt: Marcy reicht den Lappen', (t) async {
    await zeigeHandgriff(t, einschenkSzene, groesse: const Size(1280, 720));
    final (frei, u) = freieFlaeche(t);
    final p = Thekenplan(frei, 2, Gefaess.becher);
    final g = await t.startGesture(Offset(frei.center.dx, p.tuelle) * u);
    // Die Kanne hängt am Finger, nicht am Tisch: erst zur Seite, dann neigen.
    await g.moveBy(Offset(-30 * p.m * u, 0));
    await g.moveBy(Offset(0, 15 * p.m * u));
    await warte(t, 10);
    expect(find.text('Marcy reicht dir einen Lappen.'), findsOneWidget);
    await g.up();
  });

  testWidgets('PC: mit den Tasten', (t) async {
    await zeigeHandgriff(t, einschenkSzene, groesse: const Size(1280, 720));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 50));
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 30);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 4);
    expect(t.takeException(), isNull);
  });
}
