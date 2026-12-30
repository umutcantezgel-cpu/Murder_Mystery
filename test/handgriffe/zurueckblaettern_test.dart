import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zurueckblaettern.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zurueckblaettern.dart';
import 'package:mordakte/handgriffe/zurueckblaettern_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void nichts(Damalssagt _) {}

void laufe(DamalsSpiel s, double sekunden, [void Function(Damalssagt)? sag]) {
  for (var i = 0; i < sekunden * 20; i++) {
    s.schritt(0.05, sag ?? nichts);
  }
}

void main() {
  group('Regeln', () {
    test('Erst dorthin, wo man hingesehen hat, dann zu ihm, und der Blick springt so oft zurück, wie es Sätze gibt', () {
      final gesagt = <Damalssagt>[], s = DamalsSpiel(zurueckblaetternSzene);
      s.sieh('teller', gesagt.add);
      expect((s.phase, s.blatt, gesagt.length), (Damalsphase.zu, null, 0));
      s.blaettere(gesagt.add);
      laufe(s, 1.2, gesagt.add);
      expect((s.phase, s.blatt!.bild), (Damalsphase.sucht, 'theke'));
      expect(gesagt, [Damalssagt.blaettert, Damalssagt.da]);
      s.sieh('teller', gesagt.add);
      expect((s.phase, s.fehler), (Damalsphase.zieht, 0));
      for (var i = 0; i < 2; i++) {
        s.sieh('frank', gesagt.add);
        expect(s.beiIhm, isTrue);
        laufe(s, 2, gesagt.add);
        expect((s.beiIhm, s.rufe, s.phase), (false, i + 1, Damalsphase.zieht));
      }
      s.sieh('frank', gesagt.add);
      laufe(s, 2, gesagt.add);
      expect((s.phase, s.erledigt, s.tuer, s.darfBlaettern), (Damalsphase.offen, 1, 1.0, true));
      expect(gesagt.skip(2), [Damalssagt.richtig, Damalssagt.dreht, Damalssagt.ruft, Damalssagt.dreht, Damalssagt.ruft, Damalssagt.dreht, Damalssagt.offen]);
    });

    test('Falsches zählt je Ding nur einmal, und wer sofort zu ihm sieht, bekommt es gesagt', () {
      final gesagt = <Damalssagt>[], s = DamalsSpiel(zurueckblaetternSzene)..blaettere(nichts);
      laufe(s, 1.2);
      s
        ..sieh('fenster', gesagt.add)
        ..sieh('fenster', gesagt.add)
        ..sieh('frank', gesagt.add);
      expect((s.fehler, s.phase), (2, Damalsphase.sucht));
      expect(gesagt, [Damalssagt.ansehen, Damalssagt.ansehen, Damalssagt.dochNicht]);
      // Die Tür öffnet sich ein Stück weiter mit jedem Mal, das man hinsieht.
      s
        ..sieh('teller', nichts)
        ..sieh('frank', nichts);
      laufe(s, 1);
      final erst = s.tuer;
      laufe(s, 1);
      expect(s.tuer, 0);
      s.sieh('frank', nichts);
      laufe(s, 1);
      expect(s.tuer, greaterThan(erst));
    });

    test('Der erste Tipp zeigt es, der zweite tut es, und so kommt man durch', () {
      final gesagt = <Damalssagt>[], s = DamalsSpiel(zurueckblaetternSzene);
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp(gesagt.add);
        laufe(s, 1, gesagt.add);
      }
      expect((s.geschafft, gesagt.last, s.fehler, s.ergebnis.guete), (true, Damalssagt.geschafft, 0, 1));
    });
  });

  group('Szene', () {
    Future<(DamalsSpiel, Damalsplan, double, dynamic, List<HandgriffErgebnis>)> auf(WidgetTester t, Size groesse) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zurueckblaetternSzene, groesse: groesse, onFertig: fertig.add);
      await warte(t, 3);
      final z = t.state(find.byType(Zurueckblaettern)) as dynamic;
      return (z.spiel as DamalsSpiel, z.plan as Damalsplan, z.einheit as double, z, fertig);
    }

    for (final (name, groesse) in const [('hochkant', Size(390, 844)), ('quer', Size(844, 390)), ('am PC', Size(1280, 800))]) {
      testWidgets('Mit dem Finger bis zum Ende, $name', (t) async {
        final (s, p, u, z, fertig) = await auf(t, groesse);
        final oben = Offset(p.seite.center.dx, p.seite.top + 6);
        for (final b in s.blaetter) {
          // Ein kleines Zupfen blättert noch nicht.
          var f = await t.startGesture(oben * u);
          await f.moveBy(const Offset(0, 14));
          await warte(t, 1);
          await f.up();
          await warte(t, 2);
          if (p.seite.height * u > 400) expect(s.darfBlaettern, isTrue);
          if (s.darfBlaettern) {
            f = await t.startGesture(oben * u);
            await f.moveBy(const Offset(0, 14));
            await f.moveBy(Offset(0, p.seite.height * 0.4 * u));
            await warte(t, 1);
            await f.up();
          }
          await warte(t, 24);
          expect((s.phase, s.blatt), (Damalsphase.sucht, b));
          await t.tapAt((z.ort(b.richtig.id) as Offset) * u);
          await warte(t, 3);
          expect(s.phase, Damalsphase.zieht);
          // Zu ihm ziehen: Der Finger bleibt liegen, aber der Kopf reißt sich los.
          f = await t.startGesture((z.ort(b.richtig.id) as Offset) * u);
          await f.moveTo((z.ort('frank') as Offset) * u);
          await warte(t, 4);
          expect(s.beiIhm, isTrue);
          await warte(t, 40);
          await f.moveBy(const Offset(2, 0));
          await warte(t, 2);
          expect((s.beiIhm, s.rufe), (false, 1));
          await f.up();
          for (var i = 0; i < b.ruft.length; i++) {
            await t.tapAt((z.ort('frank') as Offset) * u);
            await warte(t, 40);
          }
          expect((s.phase, s.erledigt), (Damalsphase.offen, b.nr + 1));
        }
        await warte(t, 120);
        expect(s.geschafft, isTrue);
        await t.tap(find.byKey(const Key('zurueckblaettern-fertig')));
        expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
      });
    }

    testWidgets('Was man nur ansieht, sagt etwas dazu', (t) async {
      final (s, p, u, z, _) = await auf(t, const Size(390, 844));
      await t.tapAt(p.seite.center * u);
      await warte(t, 24);
      await t.tapAt((z.ort('fenster') as Offset) * u);
      await warte(t, 3);
      expect(find.text('Der Sturm.'), findsOneWidget);
      expect((s.phase, s.fehler), (Damalsphase.sucht, 1));
    });

    for (final groesse in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets('Nur mit der Taste E, $groesse', (t) async {
        final (s, _, _, _, _) = await auf(t, groesse);
        for (var i = 0; i < 160 && !s.geschafft; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.keyE);
          await warte(t, 5);
        }
        expect(s.geschafft, isTrue);
      });
    }
  });
}
