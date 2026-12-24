import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/labor.dart';
import 'package:mordakte/handgriffe/chemie.dart';
import 'package:mordakte/handgriffe/chemie_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Wiederholt [was] sechzigmal je Sekunde, bis etwas passiert, höchstens [sek] Sekunden lang.
Laborereignis _bis(Laborereignis Function(double dt) was, {double sek = 20}) {
  for (var t = 0.0; t < sek; t += 1 / 60) {
    final e = was(1 / 60);
    if (e != Laborereignis.nichts) return e;
  }
  return Laborereignis.nichts;
}

ChemieSpiel _ab(int stand) {
  final s = ChemieSpiel(chemieSzene);
  if (stand > 0) _bis(s.giesse);
  if (stand > 1) {
    _bis((dt) => s.erhitze(0.6, dt));
    s.zurueck();
  }
  if (stand > 2) {
    _bis(s.tropfe);
    s.zurueck();
  }
  for (var i = 0; i < 20 && stand > 3; i++) {
    s
      ..zaehle()
      ..schritt(0.6);
  }
  expect(s.stand, stand);
  return s;
}

void main() {
  setUpAll(echteSchriften);

  test('Erst der Tee, dann die Flamme, und das Papier ganz zuletzt', () {
    final s = _ab(0);
    expect(s.fasse(Labording.glas).schritt!.frueh, 'Leer wird es nur schwarz.');
    expect(s.fasse(Labording.papier).was, Laborereignis.zufrueh);
    expect(s.fasse(Labording.tee).was, Laborereignis.nichts);
    expect(s.erhitze(0.6, 1), Laborereignis.nichts);
    expect(s.waerme, 0);
    expect(_bis(s.giesse), Laborereignis.getan);
    // Der Tee ist drin, das leere Gläschen interessiert niemanden mehr.
    expect(s.fasse(Labording.tee), (was: Laborereignis.nichts, schritt: null));
  });

  test('Zu weit weg wird es nie warm, zu nah kocht es über', () {
    final a = _ab(1);
    expect(_bis((dt) => a.erhitze(0.1, dt)), Laborereignis.nichts);
    expect(a.zurueck(), Laborereignis.nichts, reason: 'kalt zurückgestellt ist nichts gewonnen');
    expect(_bis((dt) => a.erhitze(0.5, dt)), Laborereignis.soweit);
    expect(a.zurueck(), Laborereignis.getan);
    final b = _ab(1);
    expect(_bis((dt) => b.erhitze(1, dt)), Laborereignis.soweit);
    expect(_bis((dt) => b.erhitze(1, dt)), Laborereignis.brodelt);
    expect(b.waerme, lessThan(ChemieSpiel.warm));
    expect(b.stand, 1);
  });

  test('Ein Tropfen ist einer, zwei sind einer zu viel', () {
    final s = _ab(2);
    expect(s.zurueck(), Laborereignis.nichts);
    expect(_bis(s.tropfe), Laborereignis.soweit);
    expect(_bis(s.tropfe), Laborereignis.zuviel);
    expect((s.stand, s.tee, s.waerme, s.gefallen), (0, 0.0, 0.0, 0));
    expect(_bis(s.giesse), Laborereignis.getan);
  });

  test('Bis zwanzig, langsam, und dann das Papier', () {
    final s = _ab(3);
    expect(s.zaehle(), Laborereignis.gezaehlt);
    s.schritt(0.2);
    expect(s.zaehle(), Laborereignis.hastig);
    expect(s.gezaehlt, 1);
    // Wer die Hand liegen lässt, zählt auch.
    var e = Laborereignis.nichts;
    for (var i = 0; i < 60 * 20 && e != Laborereignis.getan; i++) {
      s.schritt(1 / 60);
      e = s.halte(1 / 60);
      expect(e, isNot(Laborereignis.hastig));
    }
    expect(e, Laborereignis.getan);
    expect(s.gezaehlt, 20);
    s.tauche(0.5);
    expect(s.zurueck(), Laborereignis.nichts);
    expect(_bis(s.tauche), Laborereignis.soweit);
    expect(s.zurueck(), Laborereignis.getan);
    expect(s.geschafft, isTrue);
  });

  for (final gross in const [Size(390, 844), Size(1280, 720), Size(320, 568)]) {
    testWidgets('Die Probe mit ruhiger Hand, ${gross.width.round()}', (t) async {
      HandgriffErgebnis? raus;
      await zeigeHandgriff(t, chemieSzene, groesse: gross, onFertig: (e) => raus = e);
      final z = t.state(find.byType(Chemie)) as dynamic, spiel = z.spiel as ChemieSpiel, plan = z.plan as Laborplan, u = z.einheit as double;
      Offset schirm(Offset p) => plan.weg(p) * u;
      await t.tapAt(schirm(plan.ruhe(Labording.flasche)));
      await warte(t, 2);
      expect(find.text('Erst warm.'), findsOneWidget);

      Future<TestGesture> trage(Labording d, Offset ziel) async {
        final von = plan.ruhe(d), g = await t.startGesture(schirm(von));
        for (var i = 1; i <= 8; i++) {
          await g.moveTo(schirm(Offset.lerp(von, ziel, i / 8)!));
          await t.pump(const Duration(milliseconds: 40));
        }
        return g;
      }

      Future<void> warteBis(bool Function() da) async {
        for (var i = 0; i < 600 && !da(); i++) {
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(da(), isTrue);
      }

      var g = await trage(Labording.tee, plan.ziel(Probe.tee));
      await warteBis(() => spiel.stand == 1);
      await g.up();
      await warte(t, 10);
      g = await trage(Labording.glas, plan.ziel(Probe.flamme));
      await warteBis(() => spiel.waerme >= ChemieSpiel.warm);
      await g.up();
      await warte(t, 10);
      expect(spiel.stand, 2);
      g = await trage(Labording.flasche, plan.ziel(Probe.tropfen));
      await warteBis(() => spiel.gefallen == 1);
      await g.moveTo(schirm(plan.ruhe(Labording.flasche)));
      await warteBis(() => spiel.stand == 3);
      await g.up();
      await warte(t, 10);
      // Die Hand liegt still am Glas, und es zählt.
      g = await t.startGesture(schirm(plan.ruhe(Labording.glas)));
      await warteBis(() => spiel.stand == 4);
      await g.up();
      await warte(t, 2);
      expect(find.text('Zwanzig.'), findsOneWidget);
      g = await trage(Labording.papier, plan.ziel(Probe.papier));
      await warteBis(() => spiel.nass >= 1);
      await g.moveTo(schirm(plan.rand - const Offset(0, 9)));
      await warteBis(() => spiel.geschafft);
      await g.up();
      expect(spiel.fehler, 1);
      await warteBis(() => spiel.fertig);
      await t.pump();
      await t.tap(find.byKey(const Key('chemie-fertig')));
      expect(raus?.gefunden, {'probe'});
      expect(raus?.guete, 2);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Wer nur tippt, kommt auch ans Ziel', (t) async {
    await zeigeHandgriff(t, chemieSzene);
    final z = t.state(find.byType(Chemie)) as dynamic, spiel = z.spiel as ChemieSpiel, plan = z.plan as Laborplan, u = z.einheit as double;
    for (var i = 0; i < 80 && !spiel.geschafft; i++) {
      final jetzt = spiel.jetzt!.was;
      await t.tapAt(plan.weg(plan.ruhe(jetzt.ding)) * u);
      await warte(t, jetzt == Probe.zaehlen ? 12 : 60);
    }
    expect(spiel.geschafft, isTrue);
    expect(spiel.fehler, 0);
    await t.pumpWidget(const SizedBox());
  });
}
