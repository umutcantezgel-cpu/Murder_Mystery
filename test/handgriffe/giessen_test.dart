import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/giessen.dart';
import 'package:mordakte/handgriffe/giessen_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Gießt [sekunden] lang dorthin, wo [wo] hinzeigt, oder bis alles satt ist.
Set<Giessereignis> _giesse(GiessSpiel s, double sekunden, Offset Function(double t) wo) {
  final was = <Giessereignis>{};
  for (var t = 0.0; t < sekunden && !s.satt; t += 0.04) {
    s
      ..ziele(wo(t))
      ..giesse(true);
    was.addAll(s.schritt(0.04));
  }
  s.giesse(false);
  return was;
}

void main() {
  setUpAll(echteSchriften);

  test('Wer im Kreis gießt, macht die Erde satt, und das Wasser legt frei, was darin steckt', () {
    final s = GiessSpiel(giessSzene), hut = s.funde.first, schild = s.funde[1];
    expect(hut.frei, isFalse);
    expect(schild.frei, isTrue);
    final was = _giesse(s, 25, (t) => Offset.fromDirection(t * 0.9, 0.55));
    expect(was, containsAll([Giessereignis.zerfallen, Giessereignis.satt]));
    expect(was, isNot(contains(Giessereignis.ueberlaufen)));
    expect(s.funde.every((f) => f.frei), isTrue);
    for (var i = 0; i < 100; i++) {
      s.schritt(0.04);
    }
    expect(s.kraft, 1);
    expect(s.fertig, isFalse);
    s
      ..nimm(hut)
      ..nimm(schild);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
    expect(s.ergebnis.gefunden, {'giessen', 'hut', 'schild'});
  });

  test('Immer auf dieselbe Stelle am Rand läuft über, macht nicht satt, und das Spiel sagt es', () {
    final s = GiessSpiel(giessSzene);
    expect(_giesse(s, 30, (t) => const Offset(0.8, 0.2)), containsAll([Giessereignis.ueberlaufen, Giessereignis.woanders, Giessereignis.leer]));
    expect(s.satt, isFalse);
  });

  test('Neben den Topf zählt nicht', () {
    final s = GiessSpiel(giessSzene);
    expect(_giesse(s, 3, (t) => const Offset(1.3, 0)), contains(Giessereignis.daneben));
    expect(s.feucht, 0);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: selbst gießen, dann mit Tipps bis zum Schluss', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, giessSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final z = t.state(find.byType(Giessen)) as dynamic, spiel = z.spiel as GiessSpiel, u = z.einheit as double;
      final g = await t.startGesture((z.plan.ort(const Offset(0.3, 0.3)) as Offset) * u);
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await g.up();
      expect(spiel.feucht, greaterThan(0.05));
      for (var i = 0; i < 12 && !spiel.satt; i++) {
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        for (var k = 0; k < 160; k++) {
          await t.pump(const Duration(milliseconds: 40));
        }
      }
      await warte(t, 30);
      for (final f in spiel.funde.where((f) => f.noetig)) {
        await t.tapAt((z.plan.griff(f) as Rect).center * u);
        await warte(t, 8);
        await t.tap(find.byKey(const Key('handgriff-knopf')));
        await warte(t, 8);
      }
      await warte(t, 60);
      await t.tap(find.byKey(const Key('giessen-fertig')));
      await warte(t, 8);
      await t.tap(find.byKey(const Key('handgriff-knopf')));
      await warte(t, 2);
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.gefunden, containsAll({'giessen', 'hut', 'schild'}));
    });
  }

  testWidgets('Mit Tasten: Pfeile zielen, E gehalten gießt, E auf einem Fund hebt ihn auf', (t) async {
    await zeigeHandgriff(t, giessSzene, groesse: const Size(1280, 720), onFertig: (_) {});
    final z = t.state(find.byType(Giessen)) as dynamic, spiel = z.spiel as GiessSpiel;
    final vorher = spiel.ziel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
    await warte(t, 6);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
    expect(spiel.ziel.dx, lessThan(vorher.dx));
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
    for (var i = 0; i < 50; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(spiel.feucht, greaterThan(0.04));
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
    await warte(t, 20);
    expect(spiel.strom, 0);
    // Zum Schild: Die Pfeile bringen den Zeiger hin, in der Nähe rastet er ein.
    final schild = spiel.funde[1];
    for (var i = 0; i < 90; i++) {
      final hin = (z.plan.griff(schild) as Rect).center - (z.zeiger as Offset);
      if (hin.distance < 2) break;
      final taste = hin.dx.abs() > hin.dy.abs() ? (hin.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (hin.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
      await t.sendKeyDownEvent(taste);
      await t.pump(const Duration(milliseconds: 40));
      await t.sendKeyUpEvent(taste);
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
    await t.pump(const Duration(milliseconds: 40));
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
    await warte(t, 8);
    expect(find.byKey(const Key('handgriff-knopf')), findsOneWidget);
  });
}
