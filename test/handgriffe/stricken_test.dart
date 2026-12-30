import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/stricken.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/stricken.dart';
import 'package:mordakte/handgriffe/stricken_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void _still(Stricksagt was, Strickstueck? s) {}

StrickenSpiel _neu() => StrickenSpiel(strickenSzene);

/// Läuft, bis [genug] stimmt oder die Zeit um ist, und sagt, was dabei zu hören war.
List<Stricksagt> _lauf(StrickenSpiel s, double dauer, [bool Function()? genug]) {
  final da = <Stricksagt>[];
  for (var t = 0.0; t < dauer && !(genug?.call() ?? false); t += 0.05) {
    s.schritt(0.05, (was, _) {
      if (was != Stricksagt.masche && was != Stricksagt.reihe) da.add(was);
    });
  }
  return da;
}

void _bis(StrickenSpiel s, int maschen) => _lauf(s, 60, () => (s.probe?.maschen.length ?? 0) >= maschen);

/// Blättert zu der Karte mit dieser Machart.
void _karte(StrickenSpiel s, Machart art) {
  for (var i = 0; i < 9 && s.jetzt.art != art; i++) {
    s.blaettere(_still);
  }
  expect(s.jetzt.art, art);
}

void main() {
  group('Regeln', () {
    test('locker und fest liegen am Abstand der Hand', () {
      final s = _neu();
      _karte(s, Machart.fest);
      s
        ..zug = 0.2
        ..greif('rosa', _still);
      _bis(s, 24);
      s.los(_still);
      expect(_lauf(s, 1.5), [Stricksagt.karte, Stricksagt.anders].skip(s.irrtum == 1 ? 1 : 0).toList());
      expect((s.lage, s.gleicht, s.irrtum), (Stricklage.daneben, 0, 1), reason: 'das ist das lockere Stück');
      _lauf(s, 6, () => s.lage == Stricklage.still);
      expect(s.probe, isNull, reason: 'aufgeribbelt');
      s
        ..zug = 0.9
        ..greif('rosa', _still);
      _bis(s, 24);
      s.los(_still);
      expect(_lauf(s, 1.5), [Stricksagt.passt]);
      expect((s.jetzt.da, s.geschaffte), (true, 1));
    });

    test('kurz loslassen lässt eine Masche fallen, ganz loslassen beendet das Stück', () {
      final s = _neu();
      _karte(s, Machart.gefallen);
      s.greif('rosa', _still);
      _bis(s, 12);
      s.los(_still);
      expect(_lauf(s, 0.6), isEmpty, reason: 'noch wartet die Nadel');
      final da = <Stricksagt>[];
      expect(s.greif(null, (w, _) => da.add(w)), isTrue);
      expect(da, [Stricksagt.faellt]);
      _bis(s, 16);
      s.los(_still);
      expect(_lauf(s, 1.5), [Stricksagt.passt]);
    });

    test('elf Reihen am Stück, aber nur mit ruhiger Hand', () {
      final s = _neu();
      _karte(s, Machart.gleich);
      s.greif('weiss', _still);
      _bis(s, 40);
      s.zug = 1;
      _lauf(s, 20, () => s.lage != Stricklage.strickt);
      expect((s.lage, s.probe!.voll, s.probe!.gleichmaessig, s.irrtum), (Stricklage.daneben, 11, false, 0), reason: 'wer wackelt, hat es verstanden und übt nur noch');
      _lauf(s, 9, () => s.lage == Stricklage.still);
      s
        ..zug = 0.6
        ..greif('weiss', _still);
      final da = _lauf(s, 20, () => s.lage != Stricklage.strickt);
      expect(da, [Stricksagt.passt], reason: 'nach elf Reihen ist von selbst Schluss');
      expect(s.lage, Stricklage.passt);
    });

    test('eine halbe Reihe, falsche Wolle, zu kurz', () {
      final s = _neu();
      _karte(s, Machart.halb);
      s.greif('rosa', _still);
      _bis(s, 6);
      s.los(_still);
      expect(_lauf(s, 1.5), [Stricksagt.farbe]);
      _lauf(s, 6, () => s.lage == Stricklage.still);
      s.greif('weiss', _still);
      _bis(s, 2);
      s.los(_still);
      expect(_lauf(s, 1.3), [Stricksagt.kurz]);
      expect(s.irrtum, 1, reason: 'kaum angefangen zählt nicht als Fehler');
      _lauf(s, 6, () => s.lage == Stricklage.still);
      s.greif('weiss', _still);
      _bis(s, 6);
      s.los(_still);
      expect(_lauf(s, 1.5), [Stricksagt.passt]);
    });

    test('ein anderes Knäuel fängt neu an', () {
      final s = _neu()..greif('rosa', _still);
      _bis(s, 8);
      s.los(_still);
      expect(s.greif('weiss', _still), isTrue);
      expect((s.probe!.garn, s.probe!.maschen.length), ('weiss', 0));
    });

    test('die Karten liegen nicht wie der Schal, und man darf blättern', () {
      final s = _neu();
      expect(s.stapel, isNot([0, 1, 2, 3, 4]));
      expect(s.stapel, isNot([4, 3, 2, 1, 0]));
      final alle = {for (var i = 0; i < 5; i++) (s..blaettere(_still)).jetzt.nr};
      expect(alle, {0, 1, 2, 3, 4});
      s.greif('rosa', _still);
      expect(s.blaettere(_still), isFalse, reason: 'nicht mitten in der Reihe');
    });

    test('mit Tipps strickt es sich vor', () {
      final s = _neu();
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s
          ..tipp(_still)
          ..los(_still);
        _lauf(s, 6, () => s.lage == Stricklage.still);
      }
      _lauf(s, 1);
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 10));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      await zeigeHandgriff(t, strickenSzene, groesse: g);
      await warte(t, 3);
      final zustand = t.state(find.byType(Stricken)) as dynamic, p = zustand.plan as Strickplan, u = zustand.einheit as double;
      expect(p.schal.overlaps(p.karte), isFalse);
      for (final k in p.knaeuel) {
        final r = Rect.fromCircle(center: k, radius: p.radius);
        expect((Offset.zero & p.g).contains(r.bottomRight) && !r.overlaps(p.schal) && !r.overlaps(p.karte), isTrue);
        expect(p.radius * u, greaterThan(20));
      }
      for (var i = 0; i < 5; i++) {
        expect(p.feld(i).height * u, greaterThan(24), reason: '$i');
      }
      // Auch elf lockere Reihen enden über den Knäueln.
      expect(p.nadel.dy + 11 * Strickplan.reihenhoehe(0.5) * p.m, lessThan(p.knaeuel.first.dy - p.radius));
      expect((p.zug(p.knaeuel.first), p.zug(p.nadel)), (1.0, 0.0));
    });

    testWidgets('mit dem Finger alle fünf Stücke: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, strickenSzene, groesse: g, onFertig: fertig.add);
      await warte(t, 4);
      final zustand = t.state(find.byType(Stricken)) as dynamic, spiel = zustand.spiel as StrickenSpiel, p = zustand.plan as Strickplan, u = zustand.einheit as double;
      await t.tapAt(p.feld(2).center * u);
      await warte(t, 2);
      expect(find.text('Eine gefallene Masche'), findsOneWidget);
      final erste = spiel.jetzt;
      await t.tapAt(p.karte.center * u);
      await warte(t, 2);
      expect(spiel.jetzt, isNot(erste));
      final weit = (p.knaeuel.first.dy - p.nadel.dy) * 0.96;
      for (var k = 0; k < 5; k++) {
        final j = spiel.jetzt, hand = p.nadel + Offset(4, weit * (j.art == Machart.locker ? 0.4 : 0.92));
        var f = await t.startGesture(p.knaeuel[j.garn == 'rosa' ? 0 : 1] * u);
        await f.moveTo(hand * u);
        Future<void> bis(int n) async {
          for (var i = 0; i < 400 && spiel.lage == Stricklage.strickt && spiel.probe!.maschen.length < n; i++) {
            await warte(t, 1);
          }
        }

        if (j.art == Machart.gefallen) {
          await bis(12);
          await f.up();
          await warte(t, 5);
          f = await t.startGesture(hand * u);
        }
        await bis(j.art == Machart.halb ? 5 : (j.art == Machart.gleich ? 999 : 28));
        await f.up();
        await warte(t, 30);
        expect(j.da, isTrue, reason: '${j.name}: ${spiel.lage} ${spiel.probe?.maschen.length} ${spiel.probe?.zug}');
        await warte(t, 45);
      }
      await warte(t, 20);
      expect((spiel.fertig, spiel.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('stricken-fertig')));
      await warte(t, 2);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, strickenSzene, groesse: const Size(1600, 900));
    await warte(t, 4);
    final zustand = t.state(find.byType(Stricken)) as dynamic, spiel = zustand.spiel as StrickenSpiel;
    expect(spiel.jetzt.art, Machart.fest);
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
    for (var i = 0; i < 200 && (spiel.probe?.maschen.length ?? 0) < 24; i++) {
      await warte(t, 1);
    }
    expect(spiel.probe?.garn, 'rosa', reason: 'gedrückt halten nimmt gleich das erste Knäuel');
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
    await warte(t, 90);
    expect(spiel.geschaffte, 1);
    // Mit den Pfeilen nach oben wird es locker.
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
    for (var i = 0; i < 90 && spiel.zug > 0.1; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      await warte(t, 1);
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    }
    expect(spiel.zug, lessThan(0.4));
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
  });
}
