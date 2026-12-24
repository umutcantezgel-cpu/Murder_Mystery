import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/bilderreihe.dart';
import 'package:mordakte/handgriffe/bild/reihe_toene.dart';
import 'package:mordakte/handgriffe/bilderreihe.dart';
import 'package:mordakte/handgriffe/bilderreihe_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/klang/huellen.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Bis das Band steht. Sagt, wie viele Geräusche zu hören waren.
int _bisStille(BilderreiheSpiel s) {
  final gehoert = <int>{};
  for (var i = 0; i < 3000 && s.laeuft; i++) {
    if (s.hoert case final h?) gehoert.add(h.stelle);
    s.schritt(1 / 60);
  }
  expect(s.laeuft, isFalse);
  return gehoert.length;
}

void _ordne(BilderreiheSpiel s) {
  for (var i = 0; i < s.bilder.length; i++) {
    s
      ..halte(i, i)
      ..lege();
  }
}

void main() {
  setUpAll(echteSchriften);

  test('Jedes Motiv hat ein Geräusch, das es gibt', () {
    for (final m in Reihentoene.motive) {
      final b = Reihenbild({'id': m, 'text': 'x'});
      if (!const ['ruf', 'halt'].contains(m)) expect(b.klang, isNotEmpty, reason: m);
      for (final k in b.klang) {
        expect(huellen, contains(k.datei), reason: m);
      }
      expect(b.dauer, inInclusiveRange(0.9, 3.0), reason: m);
      if (b.klang.isNotEmpty) expect(b.welle.any((w) => w > 0.2), isTrue, reason: m);
    }
  });

  test('Das Vorspiel spielt alles in der richtigen Reihenfolge und zählt nicht als Versuch', () {
    final s = BilderreiheSpiel({...hoerfolgeSzene, 'vorspiel': true});
    expect(s.vorspiel && s.laeuft, isTrue);
    expect(_bisStille(s), 5);
    expect((s.vorspiel, s.geschafft, s.fehler, s.stolper), (false, false, 0, null));
    expect(s.richtig, 0);
  });

  test('Das Band stolpert beim ersten falschen Geräusch', () {
    final s = BilderreiheSpiel(hoerfolgeSzene);
    _ordne(s);
    s
      ..halte(3, 4)
      ..lege()
      ..spieleAb();
    expect(_bisStille(s), 4);
    expect((s.stolper, s.fehler, s.geschafft), (3, 1, false));
    _ordne(s);
    s.spieleAb();
    expect(_bisStille(s), 5);
    expect((s.stolper, s.geschafft), (null, true));
  });

  test('Wer das Band anhält, verliert nichts', () {
    final s = BilderreiheSpiel(hoerfolgeSzene)..spieleAb();
    s
      ..schritt(0.1)
      ..halteAn();
    expect((s.laeuft, s.fehler, s.geschafft), (false, 0, false));
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: anhören, ordnen, abspielen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, {...hoerfolgeSzene, 'vorspiel': true}, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(BilderOrdnen)) as dynamic, s = zustand.spiel as BilderreiheSpiel, plan = zustand.plan as Reihenplan, u = zustand.einheit as double;
      Future<void> stille() async {
        for (var i = 0; i < 900 && s.laeuft; i++) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await warte(t);
      }

      expect(s.laeuft && s.vorspiel, isTrue);
      await stille();
      for (var i = 0; i < 5; i++) {
        final o = plan.platz(i) * u, g = plan.art.ganz * plan.mass * u;
        expect((Offset.zero & groesse).contains(o - Offset(g.width / 2, g.height / 2)), isTrue);
        expect((Offset.zero & groesse).contains(o + Offset(g.width / 2, g.height / 2)), isTrue);
        expect(g.shortestSide, greaterThan(44));
      }
      // Antippen heißt anhören, und danach steht da, was es war.
      await t.tapAt(plan.platz(0) * u);
      await warte(t, 80);
      expect(find.text(s.bilder[s.folge.first].text), findsOneWidget);
      expect(find.byKey(const Key('bilder-pruefen')), findsNothing);
      for (var i = 0; i < 5; i++) {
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
          await t.pump();
          await stille();
          expect(find.text('So herum erschrickt keiner.'), findsOneWidget);
        }
      }
      expect(s.folge, [0, 1, 2, 3, 4]);
      await t.tap(find.byKey(const Key('bilder-pruefen')));
      await t.pump();
      await stille();
      await warte(t, 60);
      await t.tap(find.byKey(const Key('bilder-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Mit der Eingabetaste hört man ein Geräusch', (t) async {
    await zeigeHandgriff(t, hoerfolgeSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(BilderOrdnen)) as dynamic).spiel as BilderreiheSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 50));
    expect(s.gesehen, {s.folge.first});
    await t.pumpWidget(const SizedBox());
  });
}
