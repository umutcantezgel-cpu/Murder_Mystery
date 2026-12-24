import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/bilderreihe.dart';
import 'package:mordakte/handgriffe/bilderreihe.dart';
import 'package:mordakte/handgriffe/bilderreihe_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

  test('Am Anfang hängt keins richtig, egal wie die Szene heißt', () {
    for (var n = 3; n <= 9; n++) {
      for (var k = 0; k < 40; k++) {
        final s = BilderreiheSpiel({'id': 'probe$k', 'bilder': [for (var i = 0; i < n; i++) {'id': 'loch'}]});
        expect(s.richtig, 0, reason: '$n Bilder, $k');
        expect({...s.folge}, hasLength(n));
      }
    }
  });

  test('Die anderen machen Platz, aber erst beim Loslassen gilt es', () {
    final s = BilderreiheSpiel(bilderreiheSzene), vorher = [...s.folge], h = vorher.first;
    expect(s.halte(h, 3), isTrue);
    expect(s.halte(h, 3), isFalse);
    expect(s.sicht[3], h);
    expect(s.folge, vorher);
    s.lasse();
    expect(s.sicht, vorher);
    s.halte(h, 3);
    expect(s.lege(), isTrue);
    expect(s.folge[3], h);
    expect(s.pruefe(), isFalse);
    expect(s.fehler, 1);
  });

  test('Mit Tipps kommt man immer ans Ziel, danach läuft das Daumenkino', () {
    final s = BilderreiheSpiel(bilderreiheSzene);
    for (var i = 0; i < 9; i++) {
      if (s.tipp() case final p?) {
        s
          ..halte(p, p)
          ..lege();
      }
    }
    expect(s.tipp(), isNull);
    expect(s.pruefe(), isTrue);
    expect(s.ergebnis.guete, 1);
    final kino = <int>{};
    for (var t = 0; t < 600 && !s.fertig; t++) {
      s.schritt(1 / 60);
      kino.add(s.kino);
    }
    expect(s.fertig, isTrue);
    expect(kino, containsAll([0, 1, 2, 3, 4, 5]));
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: ansehen, ziehen, prüfen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, bilderreiheSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(BilderOrdnen)) as dynamic, s = zustand.spiel as BilderreiheSpiel, plan = zustand.plan as Reihenplan, u = zustand.einheit as double;
      // Alle Plätze sind auf dem Schirm und groß genug für einen Finger.
      for (var i = 0; i < 6; i++) {
        final o = plan.platz(i) * u, g = plan.art.ganz * plan.mass * u;
        expect((Offset.zero & groesse).contains(o - Offset(g.width / 2, g.height / 2)), isTrue);
        expect((Offset.zero & groesse).contains(o + Offset(g.width / 2, g.height / 2)), isTrue);
        expect(g.shortestSide, greaterThan(44));
      }
      // Ansehen, und noch einmal tippen legt es zurück.
      await t.tapAt(plan.platz(0) * u);
      await warte(t);
      expect(find.text(s.bilder[s.folge.first].text), findsOneWidget);
      await t.tapAt(plan.mitte * u);
      await warte(t);
      expect(find.byKey(const Key('bilder-pruefen')), findsNothing);
      for (var i = 0; i < 6; i++) {
        if (s.folge[i] == i) continue;
        final von = plan.platz(s.folge.indexOf(i)), g = await t.startGesture(von * u);
        for (var k = 0.25; k <= 1; k += 0.25) {
          await g.moveTo(Offset.lerp(von, plan.platz(i), k)! * u);
          await t.pump(const Duration(milliseconds: 40));
        }
        await g.up();
        await warte(t);
        if (i == 0) {
          await t.tap(find.byKey(const Key('bilder-pruefen')));
          await warte(t);
          expect(find.text('Die Hecke wird kleiner.'), findsOneWidget);
        }
      }
      expect(s.folge, [0, 1, 2, 3, 4, 5]);
      await t.tap(find.byKey(const Key('bilder-pruefen')));
      await warte(t, 120);
      await t.tap(find.byKey(const Key('bilder-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Mit der Eingabetaste holt man ein Bild heran', (t) async {
    await zeigeHandgriff(t, bilderreiheSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(BilderOrdnen)) as dynamic).spiel as BilderreiheSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 50));
    expect(s.gesehen, {s.folge.first});
    await t.pumpWidget(const SizedBox());
  });
}
