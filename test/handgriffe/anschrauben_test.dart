import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/anschrauben.dart';
import 'package:mordakte/handgriffe/anschrauben_spiel.dart';
import 'package:mordakte/handgriffe/bild/anschrauben.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

SchraubSpiel _neu([Map<String, Object?> dazu = const {}]) => SchraubSpiel({...anschraubenSzene, ...dazu});

void _still(Schraubsagt was, {Schraubort? ort, Schraubschild? schild, int? schraube}) {}

/// Dreht beide Schrauben ganz hinein und sammelt, was dabei geschieht.
List<Schraubsagt> _fest(SchraubSpiel s, int ort) {
  final da = <Schraubsagt>[];
  for (final i in const [0, 1]) {
    s.drehe(ort, i, 9, (w, {ort, schild, schraube}) => da.add(w));
  }
  return da;
}

void main() {
  group('Regeln', () {
    test('ansehen, dann hineinhören, immer nur in eine Leitung', () {
      final s = _neu();
      expect((s.sieh(1, _still), s.sieh(1, _still), s.an), (true, false, 1));
      s
        ..stecke(1, _still)
        ..stecke(0, _still);
      expect([for (final o in s.orte) o.steckt], [true, false, false, false]);
      s.stecke(0, _still);
      expect(s.orte.any((o) => o.steckt), isFalse);
    });

    test('erst mit beiden Schrauben zeigt sich, ob es stimmt', () {
      final s = _neu();
      expect(s.setze(1, _still), isFalse, reason: 'ohne Schild in der Hand');
      s.nimm(0, _still);
      expect((s.setze(1, _still), s.hand, s.wo(0), s.fest), (true, null, 1, 0));
      s.drehe(1, 0, 9, _still);
      expect((s.fest, s.irrtum), (0, 0));
      expect(_fest(s, 1), [Schraubsagt.dreht, Schraubsagt.schraube, Schraubsagt.richtig]);
      expect((s.fest, s.orte[1].fest, s.irrtum), (1, true, 0));
      expect(s.nimm(0, _still), isFalse, reason: 'fest ist fest');
    });

    test('falsch verbunden fällt ab und kostet einen Irrtum', () {
      final s = _neu()..nimm(0, _still)..setze(2, _still);
      expect(_fest(s, 2).last, Schraubsagt.falsch);
      expect((s.irrtum, s.wo(0), s.orte[2].locker, s.fest), (1, null, true, 0));
      s
        ..nimm(0, _still)
        ..setze(1, _still);
      _fest(s, 1);
      expect(s.orte[1].fest, isTrue);
    });

    test('lockere Schilder lassen sich tauschen, halb feste nicht', () {
      final s = _neu()..nimm(0, _still)..setze(2, _still)..nimm(1, _still);
      expect((s.setze(2, _still), s.wo(0), s.wo(1)), (true, null, 2));
      expect((s.nimm(1, _still), s.hand, s.orte[2].schild), (true, 1, null));
      s
        ..setze(2, _still)
        ..drehe(2, 0, 1, _still)
        ..nimm(0, _still);
      expect((s.setze(2, _still), s.hand, s.wo(1)), (false, 0, 2));
      s
        ..lege()
        ..drehe(2, 0, -1, _still);
      expect(s.nimm(1, _still), isTrue, reason: 'zurückgedreht ist wieder locker');
    });

    test('die Leitung ohne Namen bleibt übrig', () {
      final s = _neu();
      for (final v in s.noetig) {
        s
          ..nimm(v.nr, _still)
          ..setze(v.ort, _still);
        _fest(s, v.ort);
      }
      final da = <Schraubsagt>[];
      for (var i = 0; i < 40; i++) {
        s.schritt(0.05, (w, {ort, schild, schraube}) => da.add(w));
      }
      expect(da, [Schraubsagt.geschafft]);
      expect((s.geschafft, s.fertig, s.orte.last.fest, s.ergebnis.guete), (true, true, false, 3));
    });

    test('Tipps bringen es zu Ende, auch wenn etwas Falsches hängt', () {
      final s = _neu()..nimm(1, _still)..setze(0, _still)..drehe(0, 0, 1, _still)..sieh(0, _still);
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        if (i % 7 == 0) s.tipp(_still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 3));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final n in const [3, 6]) {
        await zeigeHandgriff(t, {
          ...anschraubenSzene,
          'orte': [for (var i = 0; i < n; i++) {'id': '$i', 'spur': 'watte', 'text': 'Watte.'}],
          'schilder': [for (var i = 0; i < n; i++) {'id': '$i', 'ort': '$i', 'name': 'Rosalinde'}],
        }, groesse: g, schluessel: Key('$n'));
        final p = (t.state(find.byType(Anschrauben)) as dynamic).plan as Schraubplan, alles = Offset.zero & p.g, teile = [p.pult, p.lupe, p.ablage];
        for (final (i, a) in teile.indexed) {
          expect(alles.contains(a.topLeft) && alles.contains(a.bottomRight), isTrue, reason: '$n $i');
          for (final b in teile.skip(i + 1)) {
            expect(a.overlaps(b), isFalse, reason: '$n $i');
          }
        }
        for (final r in [...p.schilder, ...p.spalten]) {
          expect(r.shortestSide, greaterThan(4), reason: '$n: groß genug für einen Finger');
        }
        for (var i = 0; i < n; i++) {
          expect(p.spalten[i].contains(p.fleck(i).topLeft) && p.spalten[i].contains(p.fleck(i).bottomRight), isTrue, reason: '$n $i');
          expect(p.fleck(i).top, greaterThan(p.buchse(i).dy + 2), reason: '$n: unter der Buchse');
          expect(p.fleck(i).bottom, lessThan(p.ruht(i).dy + 0.1), reason: '$n: der Stecker verdeckt den Namen nicht');
        }
        expect(p.lupe.contains(p.gross.topLeft) && p.lupe.contains(p.gross.bottomRight), isTrue, reason: '$n');
        expect((p.schraube(0) - p.schraube(1)).distance, greaterThan(10), reason: '$n: zwei Schrauben, zwei Finger breit auseinander');
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, anschraubenSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Anschrauben)) as dynamic, s = z.spiel as SchraubSpiel, p = z.plan as Schraubplan, u = z.einheit as double;
      Offset stecker(int i) => p.ruht(i) + const Offset(0, 5);
      // Ansehen, hineinhören, wieder heraus.
      await t.tapAt(stecker(1) * u);
      await warte(t, 3);
      expect((s.an, s.orte[1].steckt), (1, false));
      expect(find.text('Die Schnur ist mit dem Lineal gekürzt.'), findsOneWidget);
      await t.tapAt(stecker(1) * u);
      await warte(t, 3);
      expect(s.orte[1].steckt, isTrue);
      expect(find.text('Es tickt genau im Takt.'), findsOneWidget);
      // Ein anderer wird zur Buchse gezogen.
      final f = await t.startGesture(stecker(0) * u);
      for (var i = 1; i <= 5; i++) {
        await f.moveTo(Offset.lerp(stecker(0), p.buchse(0), i / 5)! * u);
        await warte(t, 1);
      }
      await f.up();
      await warte(t, 3);
      expect((s.an, s.orte[0].steckt, s.orte[1].steckt), (0, true, false));

      Future<void> haenge(int schild, Offset wohin, {bool zieh = true}) async {
        final a = p.schilder[schild].center;
        if (zieh) {
          final f = await t.startGesture(a * u);
          for (var i = 1; i <= 5; i++) {
            await f.moveTo(Offset.lerp(a, wohin, i / 5)! * u);
            await warte(t, 1);
          }
          await f.up();
        } else {
          await t.tapAt(a * u);
          await warte(t, 2);
          expect(s.hand, schild);
          await t.tapAt(wohin * u);
        }
        await warte(t, 5);
      }

      // Falsch: gedrückt halten, bis beide Schrauben sitzen.
      await haenge(0, p.fleck(2).center);
      expect((s.wo(0), s.an), (2, 2));
      for (final i in const [0, 1]) {
        final f = await t.startGesture(p.schraube(i) * u);
        await warte(t, 44);
        await f.up();
        await warte(t, 1);
      }
      expect((s.irrtum, s.wo(0), s.fest), (1, null, 0));
      await warte(t, 10);
      // Richtig: im Kreis drehen.
      await haenge(0, p.fleck(1).center, zieh: false);
      expect(s.wo(0), 1);
      for (final i in const [0, 1]) {
        final m = p.schraube(i), f = await t.startGesture((m + const Offset(2.4, 0)) * u);
        for (var w = 0.0; w < 19; w += 0.6) {
          await f.moveTo((m + Offset.fromDirection(w, 2.4)) * u);
          await t.pump(const Duration(milliseconds: 16));
        }
        await f.up();
        await warte(t, 1);
      }
      expect((s.fest, s.irrtum), (1, 1), reason: 'fünfzig Millisekunden je Runde reichen, wenn man kreist');
      expect(find.text('Auf die Sekunde.'), findsOneWidget);
      // Ein lockeres Schild hängt um, und Schrauben gehen auch mit Tippen fest.
      await haenge(2, p.fleck(2).center);
      final um = await t.startGesture(p.fleck(2).center * u);
      for (var i = 1; i <= 5; i++) {
        await um.moveTo(Offset.lerp(p.fleck(2).center, p.fleck(0).center, i / 5)! * u);
        await warte(t, 1);
      }
      await um.up();
      await warte(t, 5);
      expect((s.wo(2), s.orte[2].schild), (0, null));
      for (final i in const [0, 1]) {
        for (var k = 0; k < 8; k++) {
          await t.tapAt(p.schraube(i) * u);
          await warte(t, 1);
        }
      }
      expect(s.fest, 2);
      // Das letzte direkt in die Nahaufnahme.
      await t.tapAt(stecker(2) * u);
      await warte(t, 3);
      await haenge(1, p.gross.center);
      expect(s.wo(1), 2);
      for (final i in const [0, 1]) {
        final f = await t.startGesture(p.schraube(i) * u);
        await warte(t, 44);
        await f.up();
        await warte(t, 1);
      }
      expect(s.geschafft, isTrue);
      await warte(t, 40);
      expect(s.an, 3, reason: 'zum Schluss sieht man die Leitung ohne Namen');
      await t.tap(find.byKey(const Key('anschrauben-fertig')));
      await t.pump();
      expect((fertig.single.geschafft, fertig.single.guete), (true, 2));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('ein losgelassenes Schild kommt aufs Tablett zurück', (t) async {
    await zeigeHandgriff(t, anschraubenSzene);
    final z = t.state(find.byType(Anschrauben)) as dynamic, s = z.spiel as SchraubSpiel, p = z.plan as Schraubplan, u = z.einheit as double;
    final f = await t.startGesture(p.schilder[1].center * u);
    await f.moveBy(const Offset(0, 60));
    await warte(t, 2);
    expect(s.hand, 1);
    await f.up();
    await warte(t, 5);
    expect((s.hand, s.wo(1)), (null, null));
    await t.tapAt(p.schilder[1].center * u);
    await warte(t, 2);
    await t.tapAt(p.schilder[0].center * u);
    await warte(t, 2);
    expect(s.hand, 0, reason: 'das andere genommen');
    await t.tapAt(p.schilder[0].center * u);
    await warte(t, 2);
    expect(s.hand, isNull, reason: 'noch einmal angetippt, wieder hingelegt');
  });

  testWidgets('nur mit Tasten, bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, anschraubenSzene, groesse: const Size(1600, 900), onFertig: fertig.add);
    final z = t.state(find.byType(Anschrauben)) as dynamic, s = z.spiel as SchraubSpiel, p = z.plan as Schraubplan;
    Future<void> geh(Offset ziel) async {
      for (final waag in const [true, false]) {
        for (var i = 0; i < 400; i++) {
          final d = ziel - (z.zeiger as Offset), x = waag ? d.dx : d.dy;
          if (x.abs() < 1.6) break;
          final k = waag ? (x > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (x > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
          await t.sendKeyDownEvent(k);
          await t.pump(Duration(milliseconds: math.min(50, (x.abs() * 14).round())));
          await t.sendKeyUpEvent(k);
          await t.pump(const Duration(milliseconds: 10));
        }
      }
    }

    Future<void> druck([int n = 1]) async {
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await warte(t, n);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
    }

    await druck();
    for (final v in s.noetig) {
      await geh(p.schilder[v.nr].center);
      await druck();
      expect(s.hand, v.nr);
      await geh(p.fleck(v.ort).center);
      await druck();
      expect(s.wo(v.nr), v.ort);
      // Der Zeiger springt von selbst zu den Schrauben.
      expect(((z.zeiger as Offset) - p.schraube(0)).distance, lessThan(0.1));
      await druck(46);
      expect(((z.zeiger as Offset) - p.schraube(1)).distance, lessThan(0.1));
      await druck(46);
      expect(s.orte[v.ort].fest, isTrue);
    }
    await warte(t, 40);
    await t.tap(find.byKey(const Key('anschrauben-fertig')));
    await t.pump();
    expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
  });
}
