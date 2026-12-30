import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/schlupfloch.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/schlupfloch.dart';
import 'package:mordakte/handgriffe/schlupfloch_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void nichts(Schlupfsagt _) {}

void main() {
  group('Regeln', () {
    test('Die dünne Stelle steht zwischen zwei Strichen, das Komma dahinter gehört zum Wort davor', () {
      final s = Schlupfsatz(const {'text': '|Was jemand anhat|, wird nicht gezählt.'});
      expect(s.worte, ['Was', 'jemand', 'anhat,', 'wird', 'nicht', 'gezählt.']);
      expect(s.loch, {0, 1, 2});
      final m = Schlupfsatz(const {'text': 'Wer kommt, |bekommt Kuchen| und geht.'});
      expect(m.worte, ['Wer', 'kommt,', 'bekommt', 'Kuchen', 'und', 'geht.']);
      expect(m.loch, {2, 3});
    });

    test('Wer ein Stück nimmt, bekommt die Seite gezeigt, die es verbietet, aber nur beim ersten Mal', () {
      final s = SchlupfSpiel(schlupflochSzene)..beginne(nichts);
      expect((s.hand, s.seite), (0, 3));
      s.nimm(1, nichts);
      expect((s.hand, s.seite), (1, 2));
      s
        ..blaettere(0, nichts)
        ..nimm(0, nichts)
        ..nimm(1, nichts);
      expect(s.seite, 0);
    });

    test('Der falsche Satz wirft zurück, der richtige lässt durch, danach liegt das nächste Stück bereit', () {
      final gesagt = <Schlupfsagt>[], s = SchlupfSpiel(schlupflochSzene)..beginne(nichts);
      s.wirf(0, gesagt.add);
      expect((s.fehler, s.erledigt, s.fliegt), (1, 0, true));
      // Derselbe Fehler zählt nur einmal, und wer schnell ist, muss nicht warten.
      s.wirf(0, gesagt.add);
      expect(s.fehler, 1);
      s.wirf(1, gesagt.add);
      expect((s.sachen.first.durch, s.seiten[3].saetze[1].offen, s.erledigt), (true, true, 1));
      s.schritt(SchlupfSpiel.lesen + 0.1, gesagt.add);
      expect(s.hand, 1);
      expect(gesagt, [Schlupfsagt.prallt, Schlupfsagt.prallt, Schlupfsagt.durch, Schlupfsagt.nimmt]);
    });

    test('Drei Tipps: Seite, Satz, Wurf', () {
      final s = SchlupfSpiel(schlupflochSzene)
        ..beginne(nichts)
        ..nimm(1, nichts)
        ..tipp(nichts);
      expect((s.seite, s.glimmt), (0, 1));
      s.tipp(nichts);
      expect((s.glimmt, s.erledigt), (2, 0));
      s.tipp(nichts);
      expect((s.glimmt, s.erledigt, s.sachen[1].durch), (0, 1, true));
    });

    test('Nur mit Tipps kommt man durch', () {
      final s = SchlupfSpiel(schlupflochSzene)..beginne(nichts);
      for (var i = 0; i < 60 && !s.fertig; i++) {
        s
          ..tipp(nichts)
          ..schritt(2, nichts);
      }
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, lessThan(3));
    });
  });

  group('Szene', () {
    Future<List<HandgriffErgebnis>> auf(WidgetTester t, Size g) async {
      final da = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, schlupflochSzene, groesse: g, onFertig: da.add);
      return da;
    }

    SchlupfSpiel spiel(WidgetTester t) => (t.state(find.byType(Schlupfloch)) as dynamic).spiel as SchlupfSpiel;
    Schlupfplan plan(WidgetTester t) => (t.state(find.byType(Schlupfloch)) as dynamic).plan as Schlupfplan;
    double einheit(WidgetTester t) => (t.state(find.byType(Schlupfloch)) as dynamic).einheit as double;
    Offset satz(WidgetTester t, int n) => (t.state(find.byType(Schlupfloch)) as dynamic).satz(n) as Offset;

    for (final g in const [Size(390, 844), Size(844, 390), Size(1280, 720), Size(320, 568)]) {
      testWidgets('Antippen und ziehen, ${g.width.toInt()} breit', (t) async {
        final da = await auf(t, g), s = spiel(t), u = einheit(t);
        await warte(t, 6);
        // Erst auf den Satz tippen, der es verbietet: Es prallt ab.
        await t.tapAt(satz(t, 0) * u);
        await warte(t, 20);
        expect((s.fehler, s.erledigt), (1, 0));
        // Das erste Stück durch Antippen.
        await t.tapAt(satz(t, 1) * u);
        await warte(t, 2);
        expect(s.erledigt, 1);
        await warte(t, 80);
        expect(s.hand, 1);
        // Das zweite in der Hand, auf dem Reiter warten, dann auf den Satz ziehen.
        final f = await t.startGesture(plan(t).platz(1) * u);
        await f.moveTo((plan(t).platz(1) + const Offset(0, -2)) * u);
        await f.moveTo(plan(t).reiter[0].center * u);
        await warte(t, 10);
        expect(s.seite, 0);
        await f.moveTo((satz(t, 1) + Offset(0, plan(t).hoch ? 4.5 : 2.5)) * u);
        await warte(t, 2);
        await f.up();
        await warte(t, 2);
        expect(s.sachen[1].durch, isTrue);
        await warte(t, 80);
        // Zum letzten wischen.
        expect((s.hand, s.seite), (2, 2));
        final m = plan(t).blatt.center;
        await t.dragFrom((m + const Offset(-6, 0)) * u, const Offset(12, 0) * u);
        await warte(t, 10);
        expect(s.seite, 1);
        await t.tapAt(satz(t, 0) * u);
        await warte(t, 70);
        expect(s.fertig, isTrue);
        await t.tap(find.byKey(const Key('schlupfloch-fertig')));
        await warte(t, 4);
        expect(da.single.geschafft, isTrue);
      });
    }

    testWidgets('Nur mit der Taste E kommt man durch', (t) async {
      await auf(t, const Size(1280, 720));
      final s = spiel(t);
      await warte(t, 4);
      for (var i = 0; i < 160 && !s.fertig; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
        await warte(t, 4);
      }
      expect(s.fertig, isTrue);
    });
  });
}
