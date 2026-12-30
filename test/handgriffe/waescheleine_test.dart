import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/waescheleine.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/waescheleine.dart';
import 'package:mordakte/handgriffe/waescheleine_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void nichts(Leinensagt _) {}

void main() {
  group('Regeln', () {
    Leinenbild von(LeinenSpiel s, String wer) => s.bilder.firstWhere((b) => b.wer == wer);

    test('Vor dem falschen Zelt bleibt es in der Hand, vor dem richtigen hängt es', () {
      final gesagt = <Leinensagt>[], s = LeinenSpiel(waescheleineSzene), pip = von(s, 'pip');
      s
        ..nimm(pip, gesagt.add)
        ..haenge(pip, s.leute.first, gesagt.add);
      expect((s.hand, pip.haengt, s.fehler, s.leute.first.laune), (pip, false, 1, Leinenlaune.nein));
      s.haenge(pip, s.gast(pip), gesagt.add);
      expect((s.hand, pip.haengt, s.erledigt), (null, true, 1));
      expect(gesagt, [Leinensagt.nimmt, Leinensagt.nein, Leinensagt.passt]);
      for (final b in s.bilder) {
        s.haenge(b, s.gast(b), gesagt.add);
      }
      expect((s.geschafft, gesagt.last, s.ergebnis.guete), (true, Leinensagt.geschafft, 3));
    });

    test('Erst wenn alle umgedreht sind, kommt die Böe, und dann liegt die Schrift oben', () {
      final gesagt = <Leinensagt>[], s = LeinenSpiel(rueckseitenSzene);
      for (final b in s.bilder.skip(1)) {
        s.wende(b, gesagt.add);
      }
      for (var i = 0; i < 100; i++) {
        s.schritt(0.1, gesagt.add);
      }
      expect((s.phase, s.erledigt), (Leinenphase.wenden, 3));
      // Noch einmal antippen liest nur noch einmal.
      s
        ..wende(s.bilder[1], gesagt.add)
        ..wende(s.bilder[0], gesagt.add);
      expect((s.erledigt, gesagt.length), (4, 5));
      for (var i = 0; i < 80; i++) {
        s.schritt(0.1, gesagt.add);
      }
      expect(gesagt.skip(5), [Leinensagt.boe, Leinensagt.landet]);
      expect((s.phase, s.erledigt, s.bilder.every((b) => !b.vorn && !b.frei)), (Leinenphase.haengen, 0, true));
    });

    test('Wer in der Hand nachsieht, wer es ist, sieht das Gesicht, und beim Weglegen liegt die Schrift wieder oben', () {
      final s = LeinenSpiel(rueckseitenSzene);
      for (final b in s.bilder) {
        s.wende(b, nichts);
      }
      for (var i = 0; i < 90; i++) {
        s.schritt(0.1, nichts);
      }
      final b = s.bilder.first;
      s
        ..nimm(b, nichts)
        ..herum(nichts);
      expect((b.vorn, s.geschaut), (true, 1));
      s.lege(nichts);
      expect((b.vorn, s.hand), (false, null));
      s
        ..nimm(b, nichts)
        ..herum(nichts)
        ..nimm(s.bilder[1], nichts);
      expect(b.vorn, isFalse);
      s.haenge(b, s.gast(b), nichts);
      expect((b.haengt, b.vorn), (true, false));
    });

    test('Der erste Tipp zeigt es, der zweite tut es, und so kommt man durch', () {
      for (final szene in [waescheleineSzene, rueckseitenSzene]) {
        final s = LeinenSpiel(szene)..tipp(nichts);
        expect((s.glimmt, s.erledigt), (s.bilder.first, 0));
        s.tipp(nichts);
        expect(s.erledigt, 1);
        for (var i = 0; i < 200 && !s.geschafft; i++) {
          s
            ..tipp(nichts)
            ..schritt(0.1, nichts);
        }
        expect(s.geschafft, isTrue);
        expect(s.ergebnis.guete, lessThan(3));
      }
    });
  });

  group('Szene', () {
    Future<(LeinenSpiel, Leinenplan, double, dynamic, List<HandgriffErgebnis>)> auf(WidgetTester t, Map<String, Object?> szene, Size g) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, szene, groesse: g, onFertig: fertig.add);
      await warte(t, 3);
      final z = t.state(find.byType(Waescheleine)) as dynamic;
      return (z.spiel as LeinenSpiel, z.plan as Leinenplan, z.einheit as double, z, fertig);
    }

    for (final g in const [Size(390, 844), Size(844, 390), Size(1280, 800), Size(320, 568)]) {
      testWidgets('Ziehen und Antippen, $g', (t) async {
        final (s, p, u, _, fertig) = await auf(t, waescheleineSzene, g);
        // Antippen nimmt es in die Hand, noch ein Tipp hängt es auf.
        final b = s.bilder.first;
        await t.tapAt(p.plaetze[b.nr].center * u);
        await warte(t, 4);
        expect(s.hand, b);
        expect(find.text('Ein Pflaster auf der Nase.'), findsOneWidget);
        await t.tapAt(p.zellen[s.gast(b).nr].center * u);
        await warte(t, 4);
        expect((b.haengt, s.hand), (true, null));
        for (final b in s.bilder.skip(1)) {
          final f = await t.startGesture(p.plaetze[b.nr].center * u);
          await f.moveBy(const Offset(0, -20));
          await f.moveTo(p.zellen[s.gast(b).nr].center * u);
          await warte(t, 3);
          await f.up();
          await warte(t, 3);
          expect(b.haengt, isTrue);
        }
        await warte(t, 45);
        await t.tap(find.byKey(const Key('waescheleine-fertig')));
        await warte(t, 3);
        expect(fertig.single.guete, 3);
      });
    }

    testWidgets('Wer ein Bild wieder in den Sand fallen lässt, hat nichts falsch gemacht, und wer jemanden antippt, hört ihm zu', (t) async {
      final (s, p, u, _, _) = await auf(t, waescheleineSzene, const Size(390, 844));
      final f = await t.startGesture(p.plaetze[1].center * u);
      await f.moveBy(const Offset(0, -20));
      await f.moveBy(const Offset(10, 60));
      await warte(t, 2);
      await f.up();
      await warte(t, 3);
      expect((s.hand, s.fehler, s.bilder[1].haengt), (null, 0, false));
      await t.tapAt(p.zellen[0].center * u);
      await warte(t, 3);
      expect(find.text('Ich habe gelacht.'), findsOneWidget);
    });

    testWidgets('Umdrehen, die Böe abwarten, wieder aufhängen', (t) async {
      final (s, p, u, z, fertig) = await auf(t, rueckseitenSzene, const Size(390, 844));
      for (final q in s.leute) {
        await t.tapAt((z.haengtBei(q.nr) as Offset) * u);
        await warte(t, 3);
        expect(find.text(s.bild(q)!.text), findsOneWidget);
      }
      await warte(t, 170);
      expect(s.phase, Leinenphase.haengen);
      for (final b in s.bilder) {
        await t.tapAt(p.plaetze[b.nr].center * u);
        await warte(t, 3);
        // Noch einmal darauf: Man sieht, wer es ist.
        if (b.nr == 0) {
          await t.tapAt(p.plaetze[b.nr].center * u);
          await warte(t, 3);
          expect(b.vorn, isTrue);
        }
        await t.tapAt(p.zellen[s.gast(b).nr].center * u);
        await warte(t, 3);
      }
      await warte(t, 45);
      expect(s.geschafft, isTrue);
      await t.tap(find.byKey(const Key('waescheleine-fertig')));
      expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
    });

    for (final szene in [waescheleineSzene, rueckseitenSzene]) {
      testWidgets('Nur mit der Taste E: ${szene['id']}', (t) async {
        final (s, _, _, _, _) = await auf(t, szene, const Size(1280, 800));
        for (var i = 0; i < 160 && !s.geschafft; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.keyE);
          await warte(t, 3);
        }
        expect(s.geschafft, isTrue);
      });
    }
  });
}
