import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kuerzen.dart';
import 'package:mordakte/handgriffe/kuerzen.dart';
import 'package:mordakte/handgriffe/kuerzen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    KuerzenSpiel neu([Map<String, Object?> mehr = const {}]) => KuerzenSpiel({...kuerzenSzene, ...mehr});

    Kuerzding? warte(KuerzenSpiel s, double sekunden) {
      Kuerzding? was;
      for (var i = 0; i < sekunden * 60; i++) {
        was = s.schritt(1 / 60) ?? was;
      }
      return was;
    }

    test('der kurze Satz steckt im langen, auch mit anderen Satzzeichen', () {
      final w = Meldesatz.zerlege('Seine Hand, Chef, rutscht dann ganz langsam von der Lehne.', 'Seine Hand rutscht von der Lehne.');
      expect([for (final x in w) ?x.kurz].join(' '), 'Seine Hand rutscht von der Lehne.');
      expect([for (final x in w) if (x.kurz == null) x.wort], ['Chef,', 'dann', 'ganz', 'langsam']);
    });

    test('nur der nächste Satz lässt sich nehmen', () {
      final s = neu();
      expect(s.nimm(2), Kuerzding.frueh);
      expect(s.hand, isNull);
      expect(s.nimm(0), Kuerzding.genommen);
      expect(s.nimm(1), isNull);
    });

    test('fehlt ein wichtiges Wort, wird gefragt, und es steht wieder da', () {
      final s = neu()..nimm(0);
      final wichtig = s.saetze[0].worte.indexWhere((w) => w.kurz != null);
      expect(s.streich(wichtig), Kuerzding.gefragt);
      expect(s.streich(wichtig), isNull);
      expect(warte(s, 1), Kuerzding.zurueck);
      expect(s.frage, isNull);
      expect(s.weg, isEmpty);
    });

    test('alles gestrichen, gesagt, und in der Mitte bricht die Leitung ab', () {
      final s = neu();
      final was = <Kuerzding?>[];
      for (var i = 0; i < s.saetze.length; i++) {
        expect(s.nimm(i), Kuerzding.genommen);
        for (final n in [...s.zuviel]) {
          was.add(s.streich(n));
        }
        expect(was.last, Kuerzding.kurz);
        was.add(warte(s, 2));
        if (s.phase == Kuerzphase.weg) {
          expect(s.nimm(i + 1), isNull);
          was.addAll([s.klopf(), s.klopf(), s.klopf()]);
          expect(was.last, Kuerzding.wieder);
        }
      }
      expect(was.where((x) => x == Kuerzding.klopf), hasLength(2));
      expect(was.last, Kuerzding.fertig);
      expect(s.fertig, isFalse);
      warte(s, 2.5);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('ohne Text dazu bricht nichts ab', () {
      final s = neu({'weg': ''});
      for (var i = 0; i < 3; i++) {
        s.nimm(i);
        [...s.zuviel].forEach(s.streich);
        warte(s, 2);
        expect(s.phase, isNot(Kuerzphase.weg));
      }
      expect(s.geschafft, isTrue);
    });

    test('mit beliebig darf jeder Zettel zuerst dran sein, aber keiner zweimal', () {
      final s = neu({'beliebig': true, 'weg': ''});
      final letzter = s.saetze.length - 1;
      expect(s.nimm(letzter), Kuerzding.genommen);
      [...s.zuviel].forEach(s.streich);
      expect(warte(s, 2), Kuerzding.gesagt);
      expect(s.durch, [letzter]);
      expect(s.offen(letzter), isFalse);
      expect(s.nimm(letzter), isNull);
      expect(s.uebrig, isNot(contains(letzter)));
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
        warte(s, 2);
      }
      expect(s.geschafft, isTrue);
      expect({...s.durch}, hasLength(s.saetze.length));
      expect(s.fehler, 0);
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
    testWidgets('$name: Zettel nehmen, streichen, klopfen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, kuerzenSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Kuerzen)) as dynamic, spiel = zustand.spiel as KuerzenSpiel, plan = zustand.plan as Kuerzplan, u = zustand.einheit as double;
      await t.tapAt(plan.zettel(spiel.stapel.indexOf(1)).$1.center * u);
      await warte(t, 3);
      expect(find.text('An wessen Stelle?'), findsOneWidget);
      for (var n = 0; n < spiel.saetze.length; n++) {
        await t.tapAt(plan.zettel(spiel.stapel.indexOf(n)).$1.center * u);
        await warte(t, 6);
        expect(spiel.hand, n);
        if (n == 0) expect(find.text('Kürzer!'), findsOneWidget);
        for (final (k, w) in [...spiel.zuviel].indexed) {
          final r = zustand.wort(w) as Rect;
          expect(plan.gross.contains(r.topLeft) && plan.gross.contains(r.bottomRight), isTrue);
          if (k.isEven) {
            await t.tapAt(r.center * u);
          } else {
            final g = await t.startGesture((r.centerLeft + const Offset(0.4, 0)) * u);
            await g.moveTo((r.centerRight - const Offset(0.4, 0)) * u);
            await g.up();
          }
          await warte(t, 1);
        }
        expect(spiel.phase, Kuerzphase.sagt);
        await warte(t, 80);
        if (n == 0) expect(find.text('Er klickt.'), findsOneWidget);
        if (spiel.phase == Kuerzphase.weg) {
          for (var k = 0; k < 3; k++) {
            await t.tapAt((plan.apparat - const Offset(0, 6)) * u);
            await warte(t, 2);
          }
          expect(find.text('Na endlich.'), findsOneWidget);
        }
      }
      await warte(t, 50);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('kuerzen-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  for (final ort in const ['halle', 'amt', 'besuch']) {
    testWidgets('ohne Telefon: $ort', (t) async {
      for (final groesse in const [Size(390, 844), Size(844, 390)]) {
        await zeigeHandgriff(t, {...kuerzenSzene, 'ort': ort, 'beliebig': true, 'stumm': ort == 'halle', 'weg': '', 'streich': 'Weg damit.'}, groesse: groesse);
        final zustand = t.state(find.byType(Kuerzen)) as dynamic, spiel = zustand.spiel as KuerzenSpiel, plan = zustand.plan as Kuerzplan, u = zustand.einheit as double;
        for (final n in [...spiel.stapel]) {
          await t.tapAt(plan.zettel(spiel.stapel.indexOf(n)).$1.center * u);
          await warte(t, 6);
          expect(spiel.hand, n);
          expect(find.text('Weg damit.'), findsOneWidget);
          for (final w in [...spiel.zuviel]) {
            await t.tapAt((zustand.wort(w) as Rect).center * u);
            await warte(t, 1);
          }
          await warte(t, 80);
          expect(spiel.phase, isNot(Kuerzphase.weg));
        }
        await warte(t, 50);
        expect(spiel.fertig, isTrue);
        await t.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('ein langer Strich nimmt gleich mehrere Wörter mit, auch die falschen', (t) async {
    await zeigeHandgriff(t, kuerzenSzene, groesse: const Size(390, 844));
    final zustand = t.state(find.byType(Kuerzen)) as dynamic, spiel = zustand.spiel as KuerzenSpiel, plan = zustand.plan as Kuerzplan, u = zustand.einheit as double;
    await t.tapAt(plan.zettel(spiel.stapel.indexOf(0)).$1.center * u);
    await warte(t, 6);
    final a = zustand.wort(0) as Rect, b = zustand.wort(1) as Rect;
    final g = await t.startGesture(a.centerLeft * u);
    await g.moveTo(Offset(b.right, a.center.dy) * u);
    await g.up();
    await warte(t, 1);
    expect(spiel.weg, contains(0));
    expect(spiel.frage, 1);
    expect(find.text('Da fehlt etwas.'), findsOneWidget);
    await warte(t, 60);
    expect(spiel.frage, isNull);
  });

  testWidgets('mit Tasten: nehmen und streichen', (t) async {
    await zeigeHandgriff(t, kuerzenSzene, groesse: const Size(1440, 810));
    final zustand = t.state(find.byType(Kuerzen)) as dynamic, spiel = zustand.spiel as KuerzenSpiel;
    Future<void> hin(Offset ziel) async {
      for (final (taste, weit) in [
        (LogicalKeyboardKey.arrowRight, () => ziel.dx - (zustand.zeiger as Offset).dx),
        (LogicalKeyboardKey.arrowLeft, () => (zustand.zeiger as Offset).dx - ziel.dx),
        (LogicalKeyboardKey.arrowDown, () => ziel.dy - (zustand.zeiger as Offset).dy),
        (LogicalKeyboardKey.arrowUp, () => (zustand.zeiger as Offset).dy - ziel.dy),
      ]) {
        if (weit() < 1.5) continue;
        await t.sendKeyDownEvent(taste);
        for (var i = 0; i < 80 && weit() > 1.5; i++) {
          await t.pump(const Duration(milliseconds: 30));
        }
        await t.sendKeyUpEvent(taste);
      }
    }

    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await warte(t, 1);
    await hin((zustand.plan as Kuerzplan).zettel(spiel.stapel.indexOf(0)).$1.center);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 8);
    expect(spiel.hand, 0);
    await hin((zustand.wort(0) as Rect).center);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(spiel.weg, contains(0));
    await warte(t, 60);
  });
}
