import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/comic.dart';
import 'package:mordakte/handgriffe/comic.dart';
import 'package:mordakte/handgriffe/comic_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

/// Klebt das nächste Bild ein.
void klebe(ComicSpiel s) {
  s.nimm(s.geklebt);
  expect(s.klebe(), isTrue);
}

/// Spielt das Bild nach, wie man es mit der Hand täte. [tempo] in Bildeinheiten je Sekunde.
Comicding? spiele(ComicSpiel s, {double tempo = 18}) {
  Comicding? zuletzt;
  void hoere(Comicding? d) => zuletzt = d ?? zuletzt;
  const dt = 1 / 60;
  switch (s.bild.motiv.griff) {
    case Antippen(:final mal):
      for (var i = 0; i < mal; i++) {
        hoere(s.druecke(const Offset(20, 15)));
        s.lasse();
      }
    case Halten(:final wo, :final sekunden):
      s.druecke(wo.center);
      for (var t = 0.0; t < sekunden + 0.1 && s.phase == Comicphase.spielen; t += dt) {
        hoere(s.schritt(dt));
      }
      s.lasse();
    case Reiben(:final wo):
      s.druecke(wo.center);
      for (var i = 0; i < 900 && s.phase == Comicphase.spielen; i++) {
        hoere(s.bewege(wo.center + Offset(math.sin(i * 0.2) * 9, math.cos(i * 0.09) * 6)));
        hoere(s.schritt(dt));
      }
      s.lasse();
    case Fuehren(:final zuege):
      for (final (a, b) in zuege) {
        s.druecke(a);
        final n = ((b - a).distance / tempo / dt).ceil();
        for (var i = 1; i <= n; i++) {
          hoere(s.bewege(Offset.lerp(a, b, i / n)!));
          hoere(s.schritt(dt));
        }
        s.lasse();
      }
  }
  return zuletzt;
}

void schaue(ComicSpiel s) {
  for (var i = 0; i < 200 && s.phase == Comicphase.schauen; i++) {
    s.schritt(1 / 60);
  }
}

void main() {
  group('Regeln', () {
    test('Auf dem Stapel liegt jedes Bild einmal, und nicht schon in der richtigen Reihenfolge', () {
      final s = ComicSpiel(comicSzene);
      expect([...s.stapel]..sort(), [0, 1, 2, 3, 4, 5]);
      expect(s.stapel, isNot([0, 1, 2, 3, 4, 5]));
    });

    test('Nur das nächste Bild klebt, alle anderen kommen zurück auf den Stapel', () {
      final s = ComicSpiel(comicSzene)..nimm(3);
      expect(s.klebe(), isFalse);
      expect(s.phase, Comicphase.waehlen);
      expect(s.gewaehlt, isNull);
      expect(s.fehler, 1);
      klebe(s);
      expect(s.phase, Comicphase.spielen);
      expect(s.bild.id, 'brief');
    });

    test('Jedes Motiv lässt sich mit der Hand zu Ende spielen', () {
      for (final m in Comicmotiv.values) {
        final s = ComicSpiel({
          'id': m.name,
          'bilder': [
            {'id': 'a', 'was': m.name, 'text': 'A'},
            {'id': 'b', 'was': 'brief', 'text': 'B'},
          ],
        });
        klebe(s);
        expect(spiele(s), Comicding.geschafft, reason: m.name);
        expect(s.phase, Comicphase.schauen, reason: m.name);
        expect(s.quietscher, 0, reason: m.name);
        schaue(s);
        expect(s.geklebt, 1, reason: m.name);
      }
    });

    test('Eine ganze Geschichte gibt drei Punkte, und ein falsches Bild ist noch keiner weniger', () {
      final s = ComicSpiel(comicSzene)..nimm(5);
      s.klebe();
      while (!s.geschafft) {
        klebe(s);
        spiele(s);
        schaue(s);
      }
      expect(s.ergebnis.geschafft, isTrue);
      expect(s.ergebnis.guete, 3);
      expect(s.bild.id, 'karl');
      expect(s.fertig, isFalse);
      for (var i = 0; i < 200; i++) {
        s.schritt(1 / 60);
      }
      expect(s.fertig, isTrue);
    });

    test('Die Tür quietscht nur, wenn man reißt, und geht dann ein Stück zurück', () {
      final s = ComicSpiel(comicSzene)..geklebt = 3;
      klebe(s);
      expect(s.bild.motiv, Comicmotiv.tuer);
      s.druecke(const Offset(12, 16));
      for (var i = 1; i <= 8; i++) {
        s.bewege(Offset(12 + i * 1.0, 16));
        s.schritt(1 / 60);
      }
      expect(s.quietscher, greaterThan(0));
      expect(s.phase, Comicphase.spielen);
      s.lasse();
      s.druecke(s.ort!);
      final war = s.t;
      for (var i = 0; i < 600 && s.phase == Comicphase.spielen; i++) {
        s.bewege(s.ort! + const Offset(0.2, 0));
        s.schritt(1 / 60);
      }
      expect(s.t, greaterThan(war));
      expect(s.phase, Comicphase.schauen);
    });

    test('Wer zu früh loslässt, verliert beim Halten nur langsam', () {
      final s = ComicSpiel(comicSzene)..geklebt = 4;
      klebe(s);
      s.druecke(const Offset(20, 15));
      for (var i = 0; i < 60; i++) {
        s.schritt(1 / 60);
      }
      final war = s.t;
      s.lasse();
      for (var i = 0; i < 30; i++) {
        s.schritt(1 / 60);
      }
      expect(s.t, lessThan(war));
      expect(s.t, greaterThan(war * 0.4));
    });

    test('Weit neben der Spur geschieht nichts, und zurück geht es auch nicht', () {
      final s = ComicSpiel(comicSzene);
      klebe(s);
      s.druecke(const Offset(2, 28));
      s.bewege(const Offset(2, 5));
      expect(s.t, 0);
      s
        ..lasse()
        ..druecke(const Offset(20, 17))
        ..bewege(const Offset(20, 11));
      final war = s.t;
      expect(war, closeTo(0.5, 0.01));
      s.bewege(const Offset(20, 16));
      expect(s.t, war);
    });

    test('Mit Tipps allein kommt man durch', () {
      final s = ComicSpiel(comicSzene);
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
        for (var k = 0; k < 240 && s.phase != Comicphase.waehlen && !s.geschafft && (s.selbst || s.phase == Comicphase.schauen); k++) {
          s.schritt(1 / 60);
        }
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  test('Bilder liegen auf jedem Schirm frei, gleich groß und nicht übereinander', () {
    for (final (g, frei) in const [
      (Size(57, 123.5), Rect.fromLTRB(2.3, 15.2, 54.7, 107)),
      (Size(123.5, 57), Rect.fromLTRB(2.3, 15.2, 121, 40.6)),
      (Size(112, 63), Rect.fromLTRB(1.4, 9.1, 110.6, 53)),
      (Size(66, 107), Rect.fromLTRB(1.8, 12, 64, 92)),
    ]) {
      for (var n = 3; n <= 8; n++) {
        final p = Comicplan(frei, g, n);
        for (final liste in [p.feld, p.lose]) {
          expect(liste, hasLength(n));
          for (final (i, a) in liste.indexed) {
            expect(a.width / a.height, closeTo(4 / 3, 0.001));
            expect(a.width, greaterThan(9), reason: '$g $n');
            expect((Offset.zero & g).contains(a.topLeft) && (Offset.zero & g).contains(a.bottomRight), isTrue);
            for (final b in liste.skip(i + 1)) {
              expect(a.overlaps(b), isFalse, reason: '$g $n');
            }
          }
        }
        expect(p.feld.any((a) => p.lose.any(a.overlaps)), isFalse);
        expect(p.spielt.width, greaterThan(p.ansicht.width * 0.99));
      }
    }
  });

  group('Szene', () {
    Future<(dynamic, List<int>)> los(WidgetTester t, {Size schirm = const Size(390, 844)}) async {
      final fertig = <int>[];
      await zeigeHandgriff(t, comicSzene, groesse: schirm, onFertig: (e) => fertig.add(e.guete));
      await warte(t, 14);
      return (t.state(find.byType(Comicseite)) as dynamic, fertig);
    }

    testWidgets('Erst ansehen, dann einkleben, und ein falsches Bild sagt, was fehlt', (t) async {
      final (z, _) = await los(t);
      final s = z.spiel as ComicSpiel, p = z.plan as Comicplan, u = z.einheit as double;
      await t.tapAt(p.lose[s.stapel.indexOf(2)].center * u);
      await warte(t, 14);
      expect(s.gewaehlt, 2);
      await t.tap(find.byKey(const Key('comic-kleben')));
      await warte(t, 2);
      expect(find.text('Erst der Staub.'), findsOneWidget);
      expect(s.geklebt, 0);
      await t.tapAt(p.lose[s.stapel.indexOf(0)].center * u);
      await warte(t, 14);
      await t.tapAt(p.ansicht.center * u);
      await warte(t, 14);
      expect(s.phase, Comicphase.spielen);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });

    testWidgets('Ein Bild lässt sich auch gleich auf die Seite ziehen', (t) async {
      final (z, _) = await los(t);
      final s = z.spiel as ComicSpiel, p = z.plan as Comicplan, u = z.einheit as double;
      final von = p.lose[s.stapel.indexOf(0)].center * u;
      await t.dragFrom(von, p.feld[0].center * u - von);
      await warte(t, 14);
      expect(s.phase, Comicphase.spielen);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });

    testWidgets('Mit den Tasten: Pfeil und Druck ziehen den Brief heraus, ohne den Anfang zu suchen', (t) async {
      final (z, _) = await los(t, schirm: const Size(1280, 720));
      final s = z.spiel as ComicSpiel, p = z.plan as Comicplan, u = z.einheit as double;
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      await t.pump(const Duration(milliseconds: 50));
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
      await t.tapAt(p.lose[s.stapel.indexOf(0)].center * u);
      await warte(t, 14);
      await t.tap(find.byKey(const Key('comic-kleben')));
      await warte(t, 14);
      expect(s.phase, Comicphase.spielen);
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      for (var i = 0; i < 80 && s.phase == Comicphase.spielen; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      expect(s.phase, isNot(Comicphase.spielen));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });

    testWidgets('Tipp für Tipp bis zum Ende, und das Ergebnis kommt an', (t) async {
      final (z, fertig) = await los(t, schirm: const Size(844, 390));
      final s = z.spiel as ComicSpiel;
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        final knopf = find.text('Tipp');
        if (knopf.evaluate().isNotEmpty) await t.tap(knopf, warnIfMissed: false);
        await warte(t, 14);
      }
      expect(s.geschafft, isTrue);
      for (var i = 0; i < 80 && !s.fertig; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await warte(t, 14);
      await t.tap(find.byKey(const Key('comic-fertig')));
      expect(fertig, [1]);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  });
}
