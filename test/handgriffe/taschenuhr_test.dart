import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/taschenuhr.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/taschenuhr.dart';
import 'package:mordakte/handgriffe/taschenuhr_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Dreht die Feder mit [tempo], höchstens zwanzig Sekunden lang.
int _entspanne(TaschenuhrSpiel s, double tempo) {
  var eilig = 0;
  for (var t = 0.0; t < 20 && s.feder > 0; t += 1 / 60) {
    if (s.dreheFeder(tempo / 60, 1 / 60) == Uhrereignis.zuschnell) eilig++;
    s.schritt(1 / 60);
  }
  return eilig;
}

void main() {
  setUpAll(echteSchriften);

  test('Alles hat seine Reihenfolge', () {
    final s = TaschenuhrSpiel(taschenuhrSzene);
    expect(s.hebeDeckel(1, neu: true), Uhrereignis.zufrueh);
    expect(s.dreheSchraube(0, 9, neu: true), Uhrereignis.zufrueh);
    expect(s.fasseWerk(), Uhrereignis.zufrueh);
    expect(s.dreheFeder(1, 1), Uhrereignis.nichts);
    expect(s.fehler, 3);
    expect(s.jetzt, Uhrschritt.krone);
    expect(s.zieheKrone(1), Uhrereignis.geschafft);
    expect(s.tickt, isFalse);
    expect(s.hebeDeckel(1), Uhrereignis.geschafft);
    expect(s.dreheSchraube(0, 9), Uhrereignis.nichts);
    expect(_entspanne(s, 6), 0);
    expect(s.dreheSchraube(0, 9), Uhrereignis.schraube);
    expect(s.dreheSchraube(1, 9), Uhrereignis.schraube);
    expect(s.dreheSchraube(2, 9), Uhrereignis.geschafft);
    expect(s.legeWerk(), Uhrereignis.geschafft);
    expect(s.geschafft, isTrue);
  });

  test('Wer die Feder hetzt, dem läuft sie davon', () {
    TaschenuhrSpiel neu() => TaschenuhrSpiel(taschenuhrSzene)
      ..zieheKrone(1)
      ..hebeDeckel(1);
    final ruhig = neu(), eilig = neu();
    expect(_entspanne(ruhig, 7), 0);
    expect(ruhig.feder, 0);
    expect(_entspanne(eilig, 24), greaterThan(3));
    expect(eilig.feder, greaterThan(0.3));
    // Rückwärts gibt es nicht.
    final s = neu();
    expect(s.dreheFeder(-3, 1), Uhrereignis.nichts);
    expect(s.feder, 1);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: ziehen, hebeln, drehen, schrauben, herausheben', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, taschenuhrSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(UhrOeffnen)) as dynamic, s = zustand.spiel as TaschenuhrSpiel, plan = zustand.plan as Uhrplan, u = zustand.einheit as double, m = plan.m;
      Future<void> ziehe(Offset von, Offset nach) async {
        final g = await t.startGesture(von * u);
        for (var i = 1; i <= 10; i++) {
          await g.moveTo(Offset.lerp(von, nach, i / 10)! * u);
          await t.pump(const Duration(milliseconds: 30));
        }
        await g.up();
        await t.pump(const Duration(milliseconds: 50));
      }

      Future<void> kreise(Offset o, double r, bool Function() bis) async {
        final g = await t.startGesture((o + Offset(r, 0)) * u);
        for (var w = 0.0; w > -60 && !bis(); w -= 0.25) {
          await g.moveTo((o + Offset.fromDirection(w, r)) * u);
          await t.pump(const Duration(milliseconds: 40));
        }
        await g.up();
        await t.pump(const Duration(milliseconds: 50));
      }

      await ziehe(plan.krone, plan.krone - Offset(0, 9 * m));
      expect(s.tickt, isFalse);
      await ziehe(plan.kerbe, plan.kerbe + Offset(-16 * m, 0));
      expect(s.jetzt, Uhrschritt.feder);
      await kreise(plan.sperrrad, 4 * m, () => s.feder == 0);
      expect(s.jetzt, Uhrschritt.schrauben);
      for (var i = 0; i < 3; i++) {
        await kreise(plan.schraube(i), 1.6 * m, () => s.schrauben[i] >= 1);
      }
      expect(s.jetzt, Uhrschritt.werk);
      // Daneben gelegt springt es zurück.
      await ziehe(plan.uhr, plan.uhr - Offset(0, 4 * m));
      expect(s.gehoben, isFalse);
      await ziehe(plan.uhr, plan.werkplatz);
      expect(s.gehoben, isTrue);
      await warte(t, 25);
      await t.tap(find.byKey(const Key('taschenuhr-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Antippen genügt auch', (t) async {
    await zeigeHandgriff(t, taschenuhrSzene);
    final zustand = t.state(find.byType(UhrOeffnen)) as dynamic, s = zustand.spiel as TaschenuhrSpiel, plan = zustand.plan as Uhrplan, u = zustand.einheit as double;
    Future<void> tippe(Offset o, int n) async {
      for (var i = 0; i < n; i++) {
        await t.tapAt(o * u);
        await warte(t, 3);
      }
    }

    await tippe(plan.krone, 2);
    await tippe(plan.kerbe, 3);
    await tippe(plan.sperrrad, 12);
    expect(s.feder, 0);
    for (var i = 0; i < 3; i++) {
      await tippe(plan.schraube(i), 3);
    }
    await tippe(plan.uhr, 1);
    expect(s.gehoben, isTrue);
    expect(s.fehler, 0);
    await warte(t, 25);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('PC: mit Pfeilen und Eingabetaste', (t) async {
    await zeigeHandgriff(t, taschenuhrSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(UhrOeffnen)) as dynamic).spiel as TaschenuhrSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 50));
    expect(s.fehler, 1, reason: 'der Deckel war noch nicht dran, und beim ersten Anfassen schimpft niemand');
    await t.pumpWidget(const SizedBox());
  });
}
