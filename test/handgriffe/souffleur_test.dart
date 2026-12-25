import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/souffleur.dart';
import 'package:mordakte/handgriffe/souffleur.dart';
import 'package:mordakte/handgriffe/souffleur_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

const dt = 1 / 60;

/// Lässt die Zeit laufen und sagt, was dabei geschah.
List<Souffleurding> laufe(SouffleurSpiel s, double sekunden, {bool an = false}) => [
  for (var t = 0.0; t < sekunden; t += dt)
    ?s.schritt(dt, an: an),
];

void main() {
  SouffleurSpiel neu() => SouffleurSpiel(souffleurSzene);

  /// Flüstert Karte [i], bis etwas geschieht.
  Souffleurding? fluestere(SouffleurSpiel s, int i) {
    s.nimm(i);
    for (var t = 0.0; t < 5; t += dt) {
      if (s.schritt(dt, an: true) case final d?) return d;
    }
    return null;
  }

  test('jede Karte liegt genau einmal im Kasten, und zwar nicht in der richtigen Reihenfolge', () {
    final s = neu();
    expect([...s.stapel]..sort(), [0, 1, 2, 3]);
    expect(s.stapel, isNot([0, 1, 2, 3]));
    expect(s.stapel.first, isNot(0));
    expect(s.stapel, neu().stapel, reason: 'für alle gleich');
  });

  test('wer sieht, was gespielt wird, bringt alle Sätze ans Ohr und schweigt in der Pause', () {
    final s = neu();
    for (var i = 0; i < 4; i++) {
      expect(s.lage, Souffleurlage.wartet);
      expect(fluestere(s, i), Souffleurding.sitzt, reason: s.karten[i].id);
      expect(s.liegt(i), isFalse);
      expect(laufe(s, 5), [i == 3 ? Souffleurding.ende : i == 2 ? Souffleurding.pause : Souffleurding.weiter]);
      if (i == 2) expect(laufe(s, 5), [Souffleurding.weiter]);
    }
    expect(s.geschafft, isTrue);
    expect(s.fertig, isTrue);
    expect((s.ergebnis.geschafft, s.ergebnis.guete), (true, 3));
  });

  test('den falschen Satz hört man auf der Bühne schon nach ein paar Wörtern, und er bleibt liegen', () {
    final s = neu();
    expect(fluestere(s, 1), Souffleurding.falsch);
    expect(s.t, 0);
    expect(s.zuletzt!.falsch, 'Zu laut für hier.');
    expect((s.nummer, s.lage, s.hand, s.liegt(1)), (0, Souffleurlage.verneint, null, true));
    expect(laufe(s, 2), [Souffleurding.weiter]);
    expect(s.lage, Souffleurlage.wartet);
  });

  test('wer die richtige Karte schon in der Hand hat, muss das Kopfschütteln nicht abwarten', () {
    final s = neu();
    fluestere(s, 1);
    s.nimm(0);
    expect((s.lage, s.hand), (Souffleurlage.wartet, 0));
    expect(fluestere(s, 0), Souffleurding.sitzt);
  });

  test('verliert man das Ohr, verweht das Geflüsterte langsam', () {
    final s = neu()..nimm(0);
    laufe(s, 0.8, an: true);
    final t = s.t;
    expect(t, greaterThan(0.3));
    laufe(s, 0.5);
    expect(s.t, inInclusiveRange(t - 0.13, t - 0.05));
    laufe(s, 9);
    expect(s.t, 0);
  });

  test('während jemand spricht, nimmt man keine Karte', () {
    final s = neu();
    fluestere(s, 0);
    s.nimm(1);
    expect(s.hand, isNull);
  });

  test('in der Pause fehlt kein Satz: Wer flüstert, bekommt einen Finger auf den Lippen zu sehen, und sie fängt von vorn an', () {
    final s = neu();
    for (var i = 0; i < 3; i++) {
      fluestere(s, i);
      laufe(s, 5);
    }
    expect(s.lage, Souffleurlage.pause);
    laufe(s, 1);
    s.nimm(3);
    expect(laufe(s, 0.4, an: true), [Souffleurding.psst]);
    expect((s.gestoert, s.hand, s.liegt(3)), (1, null, true));
    expect(laufe(s, 4), isEmpty);
    expect(laufe(s, 1), [Souffleurding.weiter]);
    fluestere(s, 3);
    laufe(s, 5);
    expect(s.ergebnis.guete, 3, reason: 'Einmal darf man das.');
  });

  test('nur mit Tipps kommt man auch ans Ende, und in der Pause gibt es nichts zu verraten', () {
    final s = neu();
    for (var i = 0; i < 4; i++) {
      s.tipp();
      expect(s.glimmt, i);
      s.tipp();
      expect(laufe(s, 5), contains(Souffleurding.sitzt));
      laufe(s, 5);
      if (s.lage == Souffleurlage.pause) {
        final n = s.tipps;
        s.tipp();
        expect(s.tipps, n);
        laufe(s, 5);
      }
    }
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 1);
  });

  test('auf jedem Bildschirm liegen alle Karten auf der Pappe, keine auf einer anderen und keine auf der Bühne', () {
    for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63), Size(72, 98), Size(50, 88)]) {
      for (var n = 3; n <= 8; n++) {
        final p = Buehnenplan(Rect.fromLTRB(2, g.height * 0.14, g.width - 2, g.height * 0.86), g, n), r = [for (var i = 0; i < n; i++) Rect.fromCenter(center: p.platz(i), width: p.karte.width, height: p.karte.height)];
        for (final (i, a) in r.indexed) {
          expect(p.kasten.inflate(0.1).contains(a.topLeft) && p.kasten.inflate(0.1).contains(a.bottomRight), isTrue, reason: '$g $n $i');
          expect(a.overlaps(p.buehne), isFalse, reason: '$g $n $i');
          expect(a.height, greaterThan(3), reason: '$g $n $i');
          for (final b in r.skip(i + 1)) {
            expect(a.overlaps(b), isFalse, reason: '$g $n $i');
          }
        }
      }
    }
  });

  group('auf dem Schirm', () {
    Future<(dynamic, List<int>)> los(WidgetTester t, {Size schirm = const Size(390, 844), bool ruhig = false}) async {
      final fertig = <int>[];
      await zeigeHandgriff(t, souffleurSzene, groesse: schirm, ruhig: ruhig, onFertig: (e) => fertig.add(e.guete));
      return (t.state(find.byType(Souffleur)) as dynamic, fertig);
    }

    Future<void> bis(WidgetTester t, bool Function() da, [int n = 200]) async {
      for (var i = 0; i < n && !da(); i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(da(), isTrue);
    }

    for (final (name, schirm, ruhig) in const [('hochkant', Size(390, 844), false), ('quer', Size(844, 390), false), ('am PC ohne Bewegung', Size(1280, 720), true)]) {
      testWidgets('mit dem Finger bis zum Ende, $name', (t) async {
        final (z, fertig) = await los(t, schirm: schirm, ruhig: ruhig);
        final s = z.spiel as SouffleurSpiel, u = z.einheit as double;
        Offset platz(int i) => (z.plan as Buehnenplan).platz(s.stapel.indexOf(i)) * u;
        Future<void> fluestere(int i) async {
          final f = await t.startGesture(platz(i)), n = s.nummer;
          for (var k = 0; k < 160 && s.nummer == n && s.lage == Souffleurlage.wartet; k++) {
            await f.moveTo((z.ohr as Offset) * u);
            await t.pump(const Duration(milliseconds: 50));
          }
          await f.up();
        }

        await t.tapAt(platz(2));
        await warte(t, 4);
        expect(find.text('Zwei Flügel gehen auf.'), findsOneWidget);
        await fluestere(1);
        expect((s.falsch, s.nummer), (1, 0));
        await warte(t, 1);
        expect(find.text('Zu laut für hier.'), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await fluestere(i);
          expect(s.lage, Souffleurlage.spricht, reason: '$i');
          await bis(t, () => s.lage != Souffleurlage.spricht);
          if (s.lage == Souffleurlage.pause) {
            expect(find.text('Dann setz dich zu mir.'), findsNothing);
            await bis(t, () => s.lage == Souffleurlage.wartet);
          }
        }
        expect(s.gestoert, 0);
        await bis(t, () => s.fertig);
        await warte(t, 4);
        await t.tap(find.byKey(const Key('souffleur-fertig')));
        expect(fertig, [3]);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
      });
    }

    testWidgets('nur mit Tasten: Karte nehmen, zum Ohr gehen, gedrückt halten', (t) async {
      final (z, fertig) = await los(t, schirm: const Size(1280, 720));
      final s = z.spiel as SouffleurSpiel;
      final an = <LogicalKeyboardKey>{};
      Future<void> gehe(Offset Function() ziel, bool Function() da) async {
        for (var i = 0; i < 400 && !da(); i++) {
          final d = ziel() - (z.zeiger as Offset);
          for (final (k, will) in [(LogicalKeyboardKey.arrowRight, d.dx > 1.5), (LogicalKeyboardKey.arrowLeft, d.dx < -1.5), (LogicalKeyboardKey.arrowDown, d.dy > 1.5), (LogicalKeyboardKey.arrowUp, d.dy < -1.5)]) {
            if (will && an.add(k)) await t.sendKeyDownEvent(k);
            if (!will && an.remove(k)) await t.sendKeyUpEvent(k);
          }
          await t.pump(const Duration(milliseconds: 50));
        }
        for (final k in [...an]) {
          an.remove(k);
          await t.sendKeyUpEvent(k);
        }
        expect(da(), isTrue);
      }

      for (var i = 0; i < 4; i++) {
        final platz = (z.plan as Buehnenplan).platz(s.stapel.indexOf(i));
        await gehe(() => platz, () => ((z.zeiger as Offset) - platz).distance < 3);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump(const Duration(milliseconds: 50));
        expect(s.hand, i);
        await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
        await gehe(() => z.ohr as Offset, () => s.lage == Souffleurlage.spricht);
        await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await bis(t, () => s.lage == Souffleurlage.wartet || s.geschafft, 400);
      }
      await bis(t, () => s.fertig);
      await warte(t, 4);
      await t.tap(find.byKey(const Key('souffleur-fertig')));
      expect(fertig, [3]);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  });
}
