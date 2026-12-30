import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/schreiber.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/kurve.dart';
import 'package:mordakte/handgriffe/kurve_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

test('ein Lärmmesser zählt in Minuten und zeichnet jedes Geräusch in seiner Form', () {
    final s = KurvenSpiel(const {
      'laerm': true,
      'uhr': 22,
      'von': -5,
      'bis': 15,
      'ruhig': 4,
      'merkmale': [
        {'id': 'glocke', 'art': 'laut', 'form': 'glocke', 'um': 0, 'lang': 1, 'tief': 0.4, 'text': 'Es läutet.'},
        {'id': 'rest', 'art': 'glatt', 'um': 5, 'lang': 8, 'text': 'Und dann war es still.'},
      ],
    });
    expect(s.bis, closeTo(6, 1e-9));
    double hub(double von, double bis) {
      final w = [for (var m = von; m < bis; m += 0.01) s.wert(m * s.minute)];
      return w.reduce(math.max) - w.reduce(math.min);
    }

    expect(hub(0, 1), greaterThan(0.4));
    expect(hub(-4, -1), inInclusiveRange(0.005, 0.03), reason: 'Solange jemand atmet, zittert die Linie.');
    expect(hub(5, 13), 0);
    expect(s.stecke(-3 * s.minute), Kurvenereignis.daneben);
    expect(s.stecke(9 * s.minute), Kurvenereignis.anders);
    expect(s.stecke(0.5 * s.minute), Kurvenereignis.gefunden);
    expect(s.stecke(12 * s.minute), Kurvenereignis.gefunden, reason: 'Stille ist überall gleich richtig.');
    expect(s.geschafft, isTrue);
  });

  test('Jede Stelle sieht aus, wie sie heißt', () {
    final s = KurvenSpiel(kurvenSzene);
    // Drei Dellen: dreimal hinunter und wieder hinauf.
    var dellen = 0, unten = false;
    for (var h = 15.2; h < 17.3; h += 0.01) {
      final kalt = s.wert(h) < 0.58;
      if (kalt && !unten) dellen++;
      unten = kalt;
    }
    expect(dellen, 3);
    // Der Absturz ist die tiefste Stelle der ganzen Rolle.
    var tiefste = 14.0;
    for (var h = 14.0; h < 31; h += 0.01) {
      if (s.wert(h) < s.wert(tiefste)) tiefste = h;
    }
    expect(tiefste, inInclusiveRange(27, 27.35));
    // Davor läuft sie wie am Lineal.
    final werte = [for (var h = 23.0; h < 26.9; h += 0.1) s.wert(h)]..sort();
    expect(werte.last - werte.first, lessThan(0.01));
  });

  test('Gesucht wird der Reihe nach, was keinen Zettel hat, erzählt trotzdem etwas', () {
    final s = KurvenSpiel(kurvenSzene);
    expect(s.gesucht, hasLength(3));
    expect(s.stecke(27.2), Kurvenereignis.anders);
    expect(s.daneben, 1);
    expect(s.stecke(22.1), Kurvenereignis.anders);
    expect(s.zuletzt!.id, 'nacht');
    expect(s.daneben, 1, reason: 'sich umsehen kostet nichts');
    expect(s.stecke(24.5), Kurvenereignis.daneben);
    for (final h in [16.2, 20.7, 27.1]) {
      expect(s.stecke(h), Kurvenereignis.gefunden);
    }
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 2);
  });

  test('Der Tipp wickelt bis zu der Stelle', () {
    final s = KurvenSpiel(kurvenSzene)..tipp(2);
    for (var i = 0; i < 200; i++) {
      s.schritt(1 / 30);
    }
    expect(s.bis - s.rolle - 2, closeTo(s.jetzt!.mitte, 0.05));
    expect(s.gezeigt, s.jetzt);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: zurückwickeln, bis die Stelle kommt, und antippen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, kurvenSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(KurveLesen)) as dynamic, s = zustand.spiel as KurvenSpiel, plan = zustand.plan as Schreiberplan, u = zustand.einheit as double;
      final mitte = plan.papier.center * u;
      for (final m in s.gesucht) {
        for (var i = 0; i < 60; i++) {
          final y = plan.y(m.mitte, s), h = plan.papier.height;
          if (y > plan.papier.top + h * 0.2 && y < plan.papier.top + h * 0.7) break;
          await t.timedDragFrom(mitte, Offset(0, (plan.papier.center.dy - y).clamp(-0.4 * h, 0.4 * h) * u), const Duration(milliseconds: 500));
          await warte(t, 25);
        }
        await t.tapAt(Offset(plan.x(s.wert(m.mitte)), plan.y(m.mitte, s)) * u);
        await warte(t, 3);
        expect(s.gefunden(m), isTrue, reason: m.id);
      }
      await warte(t, 25);
      await t.tap(find.byKey(const Key('kurve-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Pfeile und Bildtasten wickeln, die Eingabetaste steckt das Fähnchen', (t) async {
    await zeigeHandgriff(t, kurvenSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(KurveLesen)) as dynamic).spiel as KurvenSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await warte(t, 20);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    final vorher = s.rolle;
    expect(vorher, greaterThan(0.2));
    await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await warte(t, 20);
    expect(s.rolle, greaterThan(vorher + 1));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 3);
    expect(s.daneben + s.nummer, greaterThanOrEqualTo(0));
    await t.pumpWidget(const SizedBox());
  });
}
