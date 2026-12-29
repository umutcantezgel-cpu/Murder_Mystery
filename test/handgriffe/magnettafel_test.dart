import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/magnettafel.dart';
import 'package:mordakte/handgriffe/magnettafel.dart';
import 'package:mordakte/handgriffe/magnettafel_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    MagnettafelSpiel neu() => MagnettafelSpiel(magnettafelSzene);

    /// Lässt [sekunden] vergehen, zählt, was geschah, und hält alle [takt] Sekunden etwas fest.
    Map<Tafelding, int> warte(MagnettafelSpiel s, double sekunden, {double takt = 0}) {
      final was = <Tafelding, int>{};
      var her = 0.0;
      for (var i = 0; i < sekunden * 60; i++) {
        if (s.schritt(1 / 60) case (final d, _)) was[d] = (was[d] ?? 0) + 1;
        her += 1 / 60;
        if (takt > 0 && her >= takt) {
          her = 0;
          s.halte();
        }
      }
      return was;
    }

    test('nur was eine Spur hat, liegt unten', () {
      final s = neu();
      expect(s.lose.toSet(), {0, 2, 3, 4});
      expect(s.stand, 2);
      expect(s.nimm(1), isFalse);
    });

    test('ein falscher rutscht ab, ein richtiger bleibt, und auf einem Platz ist nur Platz für einen', () {
      final s = neu();
      expect(s.haenge(0, 1), Tafelding.besetzt);
      expect(s.haenge(0, 4), Tafelding.rutscht);
      expect(warte(s, 2)[Tafelding.liegt], 1);
      expect(s.platz[0], isNull);
      expect(s.haenge(0, 0), Tafelding.sitzt);
      warte(s, 3);
      expect(s.haengt(0), isTrue);
    });

    test('einen falschen kann man wieder abnehmen, bevor er fällt', () {
      final s = neu();
      s.haenge(3, 4);
      expect(s.nimm(3), isTrue);
      expect(s.haenge(4, 4), Tafelding.sitzt);
    });

    test('hängen alle, wird getanzt, und wer festhält, verliert keinen', () {
      final s = neu();
      Tafelding? was;
      for (final i in [...s.lose]) {
        was = s.haenge(i, i);
      }
      expect(was, Tafelding.tanz);
      expect(s.tanzt, isTrue);
      final alles = warte(s, 12, takt: 0.5);
      expect(alles[Tafelding.liegt], isNull);
      expect(alles[Tafelding.fertig], 1);
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('wer zusieht, muss neu aufhängen, aber getanzt wird nur einmal', () {
      final s = neu();
      for (final i in [...s.lose]) {
        s.haenge(i, i);
      }
      final alles = warte(s, 14);
      expect(alles[Tafelding.liegt], greaterThan(2));
      expect(alles[Tafelding.vorbei], 1);
      expect(s.tanzt, isFalse);
      Tafelding? was;
      for (final i in [...s.lose]) {
        was = s.haenge(i, i);
      }
      expect(was, Tafelding.fertig);
      expect(s.geschafft, isTrue);
    });

    test('Tipps allein führen ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
        warte(s, 2);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180))]) {
    testWidgets('$name: Magnete ziehen, falsch, richtig, festhalten', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, magnettafelSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Magnettafel)) as dynamic, spiel = zustand.spiel as MagnettafelSpiel, plan = zustand.plan as Tafelplan, u = zustand.einheit as double;
      Offset da(int i) => (zustand.ort(i) as Offset) * u;
      Future<void> haenge(int i, int p) async {
        final g = await t.startGesture(da(i));
        await t.pump(const Duration(milliseconds: 50));
        await g.moveTo((plan.platz(p).center + Offset(0, plan.zettel.height * 0.4)) * u);
        await warte(t, 3);
        await g.up();
        await warte(t, 2);
      }

      // Alles, was unten liegt, ist zu sehen, und keiner liegt ganz auf einem anderen.
      for (final i in spiel.lose) {
        expect((Offset.zero & groesse).contains(da(i)), isTrue);
        for (final k in spiel.lose) {
          if (k != i) expect((da(k) - da(i)).distance, greaterThan(plan.zettel.height * plan.unten * 0.7 * u));
        }
      }
      await haenge(0, 4);
      expect(find.text('Da ist Sahne!'), findsOneWidget);
      await warte(t, 40);
      expect(spiel.platz[0], isNull);
      // Antippen, dann den Platz antippen, geht auch.
      await t.tapAt(da(0));
      await warte(t, 3);
      await t.tapAt(plan.platz(0).center * u);
      await warte(t, 3);
      expect(spiel.haengt(0), isTrue);
      for (final i in const [2, 3, 4]) {
        await haenge(i, i);
      }
      expect(spiel.tanzt, isTrue);
      for (var k = 0; k < 400 && spiel.tanzt; k++) {
        await warte(t, 1);
        for (var i = 0; i < spiel.zettel.length; i++) {
          if (spiel.rutsch[i] > 0.15) {
            await t.tapAt(da(i));
            break;
          }
        }
      }
      expect(spiel.gefallen, 0);
      expect(spiel.geschafft, isTrue);
      await warte(t, 50);
      await t.tap(find.byKey(const Key('magnettafel-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('mit Tasten: beim Tanzen hält eine Taste, was am weitesten unten ist', (t) async {
    await zeigeHandgriff(t, magnettafelSzene, groesse: const Size(1440, 810));
    final spiel = (t.state(find.byType(Magnettafel)) as dynamic).spiel as MagnettafelSpiel;
    for (final i in [...spiel.lose]) {
      spiel.haenge(i, i);
    }
    for (var k = 0; k < 400 && spiel.tanzt; k++) {
      await warte(t, 1);
      if (k % 6 == 0) await t.sendKeyEvent(LogicalKeyboardKey.enter);
    }
    expect(spiel.gefallen, 0);
    expect(spiel.geschafft, isTrue);
    await warte(t, 50);
  });
}
