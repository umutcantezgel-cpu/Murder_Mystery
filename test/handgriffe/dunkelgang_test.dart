import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/dunkelgang.dart';
import 'package:mordakte/handgriffe/dunkelgang.dart';
import 'package:mordakte/handgriffe/dunkelgang_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

const dt = 1 / 60;

/// Lässt die Zeit laufen und sagt, was dabei geschah.
List<Gangding> laufe(DunkelgangSpiel s, double sekunden) => [
  for (var t = 0.0; t < sekunden; t += dt)
    ?s.schritt(dt),
];

/// Geht, bis der nächste Handgriff dran ist.
void gehe(DunkelgangSpiel s, int schritte) {
  for (var i = 0; i < schritte; i++) {
    expect(s.tritt(s.links), isNotNull, reason: 'Schritt ${s.getan + 1}');
    laufe(s, 0.4);
  }
}

Gangding? ziehe(DunkelgangSpiel s, Offset von, Offset nach, {int n = 20}) {
  Gangding? zuletzt;
  s.druecke(von);
  for (var i = 1; i <= n && zuletzt == null; i++) {
    zuletzt = s.ziehe(Offset.lerp(von, nach, (i - 1) / n)!, Offset.lerp(von, nach, i / n)!);
  }
  return zuletzt;
}

void bisKlappe(DunkelgangSpiel s) {
  gehe(s, DunkelgangSpiel.bisKlappe);
  laufe(s, 1);
  expect(s.stueck, Gangstueck.klappe);
}

void bisStoss(DunkelgangSpiel s) {
  bisKlappe(s);
  expect(ziehe(s, const Offset(0.5, 1), const Offset(0.5, 0.2)), Gangding.knall);
}

void bisLicht(DunkelgangSpiel s) {
  bisStoss(s);
  expect(laufe(s, 4), containsAllInOrder([Gangding.kommt, Gangding.stoss]));
  expect(s.tritt(false), Gangding.gefangen);
  laufe(s, 1);
}

void bisGurt(DunkelgangSpiel s) {
  bisLicht(s);
  expect(ziehe(s, const Offset(1, 0.5), const Offset(0, 0.5)), Gangding.gefunden);
  laufe(s, 0.6);
  gehe(s, 4);
  expect(laufe(s, 1.4), contains(Gangding.ruf));
}

void bisGreifen(DunkelgangSpiel s) {
  bisGurt(s);
  for (var i = 0; i < DunkelgangSpiel.rucke; i++) {
    expect(ziehe(s, const Offset(0.6, 0.6), const Offset(0, 0.6)), Gangding.riss);
  }
  laufe(s, 1);
  expect(s.stueck, Gangstueck.greifen);
}

void bisSchluessel(DunkelgangSpiel s) {
  bisGreifen(s);
  s.druecke(Offset.zero);
  expect(s.fuehre(DunkelgangSpiel.leuchter), Gangding.schlag);
  laufe(s, 2.6);
}

void main() {
  group('Regeln', () {
    test('der falsche Fuß kommt nicht vom Fleck, der richtige zählt', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      expect(s.tritt(false), Gangding.stolpert);
      expect(s.getan, 0);
      laufe(s, 0.4);
      expect(s.tritt(true), Gangding.schritt);
      expect(s.tritt(false), isNull, reason: 'So schnell hebt niemand den anderen Fuß');
      laufe(s, 0.4);
      expect(s.tritt(true), Gangding.stolpert);
      expect(s.getan, 1);
      s.dispose();
    });

    test('nach sechs Schritten steht man vor der Klappe, und sie fällt zurück, wenn man loslässt', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisKlappe(s);
      expect(s.tritt(true), isNull);
      expect(ziehe(s, const Offset(0.5, 1), const Offset(0.5, 0.7)), isNull);
      expect(s.t, closeTo(0.45, 0.01));
      s.lasse();
      laufe(s, 1);
      expect(s.t, 0);
      expect(s.dunkel, isFalse);
      s.dispose();
    });

    test('ist die Klappe oben, geht das Licht aus, und jemand rennt herein', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisStoss(s);
      expect(s.dunkel, isTrue);
      expect(laufe(s, 4), containsAllInOrder([Gangding.kommt, Gangding.stoss]));
      expect(s.tritt(true), isNull, reason: 'Links fällt man nur noch schiefer');
      expect(s.tritt(false), Gangding.gefangen);
      expect(s.getan, 6);
      s.dispose();
    });

    test('wer sich nicht fängt, fängt sich trotzdem', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisStoss(s);
      expect(laufe(s, 9), containsAllInOrder([Gangding.stoss, Gangding.gefangen]));
      expect(s.stueck, Gangstueck.licht);
      s.dispose();
    });

    test('das Licht findet man in der Richtung, in der es liegt', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisLicht(s);
      ziehe(s, const Offset(0, 0.5), const Offset(1, 0.5));
      expect(s.teil, 0);
      expect(s.dreh, greaterThan(1));
      s.lasse();
      expect(ziehe(s, const Offset(1, 0.5), const Offset(0, 0.5)), Gangding.gefunden);
      s.dispose();
    });

    test('der achte Schritt meldet sich, nach dem zehnten hält jemand den Gurt fest', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisLicht(s);
      ziehe(s, const Offset(1, 0.5), const Offset(0, 0.5));
      laufe(s, 0.6);
      gehe(s, 1);
      expect(s.tritt(s.links), Gangding.acht);
      laufe(s, 0.4);
      gehe(s, 2);
      expect(s.getan, DunkelgangSpiel.schritte);
      expect(s.stueck, Gangstueck.gurt);
      s.dispose();
    });

    test('der Gurt reißt erst beim dritten Ruck, ein halber zählt nicht', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisGurt(s);
      expect(ziehe(s, const Offset(0.6, 0.6), const Offset(0.45, 0.6)), isNull);
      s.lasse();
      laufe(s, 0.5);
      expect((s.t, s.risse), (0, 0));
      for (var i = 1; i <= 3; i++) {
        expect(ziehe(s, const Offset(0.6, 0.6), const Offset(0, 0.6)), Gangding.riss);
        expect(s.risse, i);
        expect(s.stueck, i < 3 ? Gangstueck.gurt : Gangstueck.greifen);
      }
      s.dispose();
    });

    test('wonach man auch greift, es ist nicht da, bis auf eines', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisGreifen(s);
      s.druecke(Offset.zero);
      for (final (i, d) in DunkelgangSpiel.dinge.indexed) {
        expect(s.fuehre(d), Gangding.fort);
        expect(s.fort.length, i + 1);
      }
      expect(s.stueck, Gangstueck.greifen);
      expect(s.fuehre(DunkelgangSpiel.leuchter), Gangding.schlag);
      expect(s.kerzenAus, isTrue);
      s.dispose();
    });

    test('auch wer gar nicht greift, hat am Ende den Leuchter in der Hand', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisGreifen(s);
      expect(laufe(s, 12), contains(Gangding.schlag));
      s.dispose();
    });

    test('Bund abreißen, laufen, ins Brot damit und die Hand halten, bis es hell wird', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisSchluessel(s);
      expect(ziehe(s, const Offset(0.5, 0.5), const Offset(0.5, 1)), Gangding.reisst);
      laufe(s, 0.6);
      gehe(s, DunkelgangSpiel.zurueck);
      laufe(s, 1);
      expect(s.stueck, Gangstueck.brot);
      s.druecke(Offset.zero);
      expect(s.fuehre(const Offset(0.3, 0.3)), isNull);
      expect(s.fuehre(const Offset(0.05, 0.02)), Gangding.brot);
      laufe(s, 1);
      s.druecke(Offset.zero);
      laufe(s, 1.3);
      expect(s.geschafft, isFalse);
      final halb = s.t;
      s.lasse();
      laufe(s, 0.5);
      expect(s.t, lessThan(halb), reason: 'Losgelassen wird es wieder dunkler');
      s.druecke(Offset.zero);
      expect(laufe(s, 3), contains(Gangding.ende));
      laufe(s, 2);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
      s.dispose();
    });

    test('Tipps allein führen bis ans Ende', () {
      final s = DunkelgangSpiel(dunkelgangSzene);
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        laufe(s, 3);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
      s.dispose();
    });
  });

  test('die Kamera geht nie zurück, und was auf der Anrichte steht, trifft der Finger', () {
    for (var i = 0; i < 100; i++) {
      expect(Gangmaler.tiefe((i + 1) / 10), greaterThanOrEqualTo(Gangmaler.tiefe(i / 10)));
    }
    for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63)]) {
      final s = DunkelgangSpiel(dunkelgangSzene);
      bisGreifen(s);
      final b = Gangmaler.blick(g, Gangstand(spiel: s, zeit: 0, hell: 0, schein: 1, blitz: 0, zuckt: 0, fuss: 0));
      final o = b.ort(DunkelgangSpiel.leuchter.dx, DunkelgangSpiel.leuchter.dy, Gangmaler.anrichte + 0.1), z = b.zurueck(o, Gangmaler.anrichte + 0.1);
      expect((Offset.zero & g).deflate(6).contains(o), isTrue, reason: '$g');
      expect((z - DunkelgangSpiel.leuchter).distance, lessThan(0.001));
      s.dispose();
    }
  });

  group('auf dem Schirm', () {
    Future<(dynamic, List<int>)> los(WidgetTester t, {Size schirm = const Size(390, 844), bool ruhig = false}) async {
      final fertig = <int>[];
      await zeigeHandgriff(t, dunkelgangSzene, groesse: schirm, ruhig: ruhig, onFertig: (e) => fertig.add(e.guete));
      return (t.state(find.byType(Dunkelgang)) as dynamic, fertig);
    }

    /// Bis der Handgriff wechselt, höchstens [n] Zehntelsekunden.
    Future<void> bis(WidgetTester t, bool Function() da, [int n = 200]) async {
      for (var i = 0; i < n && !da(); i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(da(), isTrue);
    }

    for (final (name, schirm, ruhig) in const [('hochkant', Size(390, 844), false), ('quer', Size(844, 390), false), ('am PC ohne Bewegung', Size(1280, 720), true)]) {
      testWidgets('mit dem Finger bis zum Ende, $name', (t) async {
        final (z, fertig) = await los(t, schirm: schirm, ruhig: ruhig);
        final s = z.spiel as DunkelgangSpiel, k = schirm.shortestSide;
        Offset am(double x, double y) => Offset(schirm.width * x, schirm.height * y);
        Future<void> tritt() async {
          await bis(t, () => s.geht);
          await t.tapAt(am(s.links ? 0.3 : 0.7, 0.6));
          await warte(t, 8);
        }

        Future<void> zieh(Offset a, Offset weg) async {
          final f = await t.startGesture(a);
          for (var i = 1; i <= 16; i++) {
            await f.moveTo(a + weg * (i / 16));
            await t.pump(const Duration(milliseconds: 20));
          }
          await f.up();
          await warte(t, 2);
        }

        for (var i = 0; i < 6; i++) {
          await tritt();
        }
        await bis(t, () => s.stueck == Gangstueck.klappe && !s.wartet);
        await zieh(am(0.5, 0.75), Offset(0, -0.72 * k));
        await bis(t, () => s.kipp > 0);
        await t.tapAt(am(0.7, 0.6));
        await bis(t, () => s.stueck == Gangstueck.licht && !s.wartet);
        await zieh(am(0.5, 0.5) + Offset(k * 0.45, 0), Offset(-0.9 * k, 0));
        expect(s.teil, 1);
        for (var i = 0; i < 4; i++) {
          await tritt();
        }
        await bis(t, () => s.stueck == Gangstueck.gurt && !s.wartet);
        for (var i = 0; i < 3; i++) {
          await zieh(am(0.5, 0.5) + Offset(k * 0.2, 0), Offset(-0.5 * k, 0));
        }
        await bis(t, () => s.stueck == Gangstueck.greifen && !s.wartet);
        final u = z.einheit as double, b = z.blick as Gangblick, hand = b.ort(s.hand.dx, s.hand.dy, Gangmaler.anrichte + 0.1) * u;
        await zieh(hand, b.ort(DunkelgangSpiel.leuchter.dx, DunkelgangSpiel.leuchter.dy, Gangmaler.anrichte + 0.1) * u - hand);
        expect(s.kerzenAus, isTrue);
        await bis(t, () => s.stueck == Gangstueck.schluessel && !s.wartet);
        await zieh(am(0.5, 0.4), Offset(0, 0.45 * k));
        for (var i = 0; i < 6; i++) {
          await tritt();
        }
        await bis(t, () => s.stueck == Gangstueck.brot && !s.wartet);
        final brot = Gangmaler.brotOrt(z.blick as Gangblick) * u, bund = brot + s.hand * k;
        await zieh(bund, brot - bund);
        expect(s.teil, 1);
        await bis(t, () => !s.wartet);
        final f = await t.startGesture(am(0.5, 0.6));
        await bis(t, () => s.geschafft);
        await f.up();
        await bis(t, () => s.fertig);
        await warte(t, 14);
        await t.tap(find.byKey(const Key('dunkelgang-fertig')));
        expect(fertig, [3]);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
      });
    }

    testWidgets('nur mit Tasten', (t) async {
      final (z, fertig) = await los(t, schirm: const Size(1280, 720));
      final s = z.spiel as DunkelgangSpiel;
      Future<void> taste(LogicalKeyboardKey k, {int halten = 1}) async {
        await t.sendKeyDownEvent(k);
        await warte(t, halten);
        await t.sendKeyUpEvent(k);
        await t.pump(const Duration(milliseconds: 50));
      }

      Future<void> zieh(LogicalKeyboardKey k, bool Function() da) async {
        for (var i = 0; i < 6 && !da(); i++) {
          await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
          await t.sendKeyDownEvent(k);
          for (var j = 0; j < 80 && !da(); j++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          await t.sendKeyUpEvent(k);
          await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
          await warte(t, 2);
        }
        expect(da(), isTrue, reason: '${s.stueck}');
      }

      Future<void> geh(bool Function() da) async {
        for (var i = 0; i < 60 && !da(); i++) {
          await taste(LogicalKeyboardKey.enter);
          await warte(t, 6);
        }
        expect(da(), isTrue, reason: '${s.stueck}');
      }

      await taste(LogicalKeyboardKey.arrowRight);
      await geh(() => s.stueck == Gangstueck.klappe && !s.wartet);
      expect(s.stolperer, 0);
      await zieh(LogicalKeyboardKey.arrowUp, () => s.dunkel);
      await bis(t, () => s.kipp > 0);
      await geh(() => s.stueck == Gangstueck.licht && !s.wartet);
      await zieh(LogicalKeyboardKey.arrowLeft, () => s.teil == 1);
      await geh(() => s.stueck == Gangstueck.gurt && !s.wartet);
      await zieh(LogicalKeyboardKey.arrowLeft, () => s.risse == 1);
      await zieh(LogicalKeyboardKey.arrowLeft, () => s.risse == 2);
      await zieh(LogicalKeyboardKey.arrowLeft, () => s.risse == 3);
      await bis(t, () => s.kerzenAus, 400);
      await bis(t, () => !s.wartet);
      await zieh(LogicalKeyboardKey.arrowDown, () => s.teil == 1);
      await geh(() => s.stueck == Gangstueck.brot && !s.wartet);
      s.tipp();
      await bis(t, () => s.teil == 1 && !s.wartet);
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await bis(t, () => s.geschafft);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await bis(t, () => s.fertig);
      await warte(t, 14);
      await t.tap(find.byKey(const Key('dunkelgang-fertig')));
      expect(fertig, [3]);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  });
}
