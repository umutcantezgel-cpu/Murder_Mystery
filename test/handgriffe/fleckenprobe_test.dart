import 'package:flutter/material.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fleckenprobe.dart';
import 'package:mordakte/handgriffe/fleckenprobe.dart';
import 'package:mordakte/handgriffe/fleckenprobe_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

FleckenSpiel _neu([Map<String, Object?> dazu = const {}]) => FleckenSpiel({...fleckenprobeSzene, ...dazu});

/// Lässt die Uhr laufen und merkt sich, was gemeldet wurde.
List<Fleckding> _lauf(FleckenSpiel s, double sek) {
  final da = <Fleckding>[];
  for (var i = 0; i < sek * 20; i++) {
    s.schritt(0.05, (w, {fund, zeug}) => da.add(w));
  }
  return da;
}

void _mache(FleckenSpiel s, int zeug, Fleckart art) {
  s.nimm(zeug);
  switch (art) {
    case Fleckart.getropft:
      for (var i = 0; i < 3; i++) {
        expect(s.tropfe(Offset(0.3 + 0.2 * i, 0.5)), isTrue);
      }
    case Fleckart.gerieben:
      for (var i = 0; i < 10; i++) {
        expect(s.wische(Offset(0.3 + 0.2 * (i % 2), 0.4), Offset(0.3 + 0.2 * ((i + 1) % 2), 0.4), neu: i == 0), isTrue);
      }
    case Fleckart.gedrueckt:
      expect(s.druecke(const Offset(0.5, 0.5)), isTrue);
  }
}

void main() {
  group('Regeln', () {
    test('ohne etwas in der Hand passiert nichts', () {
      final s = _neu();
      expect((s.tropfe(Offset.zero), s.druecke(Offset.zero), s.wische(Offset.zero, Offset.zero), s.wechsle()), (false, false, false, false));
      expect(_lauf(s, 4), isEmpty);
    });

    test('das richtige Zeug auf die richtige Art', () {
      final s = _neu();
      _mache(s, 0, Fleckart.gerieben);
      expect(_lauf(s, 0.6), isEmpty, reason: 'erst, wenn einen Augenblick Ruhe ist');
      expect(_lauf(s, 1.4), [Fleckding.passt]);
      expect((s.fund.id, s.fund.geklaert, s.frei), ('handschuh', true, false));
      expect(_lauf(s, 2), [Fleckding.frisch]);
      expect((s.fund.id, s.tuch.length, s.irrtum), ('boden', 0, 0));
    });

    test('was falsch ist, sagt das Spiel genau', () {
      for (final (zeug, art, was) in const [(1, Fleckart.gerieben, Fleckding.stoff), (0, Fleckart.getropft, Fleckding.art), (1, Fleckart.gedrueckt, Fleckding.beides)]) {
        final s = _neu();
        _mache(s, zeug, art);
        expect(_lauf(s, 2.2), [was]);
        expect((s.irrtum, s.fund.geklaert), (1, false));
        expect(_lauf(s, 1.5), [Fleckding.frisch]);
        expect((s.tuch.length, s.frei), (0, true));
      }
    });

    test('zu wenig ist kein Fehler', () {
      final s = _neu()..nimm(1);
      s.tropfe(const Offset(0.5, 0.5));
      expect(_lauf(s, 5), [Fleckding.mehr]);
      expect(s.irrtum, 0);
      s
        ..tropfe(const Offset(0.4, 0.5))
        ..tropfe(const Offset(0.6, 0.5));
      expect(_lauf(s, 2.2), [Fleckding.beides]);
    });

    test('ein Fleck aus zweien braucht beide, in jeder Reihenfolge', () {
      for (final dreh in const [false, true]) {
        final s = _neu()..zeige(2);
        const teile = [(1, Fleckart.gedrueckt), (0, Fleckart.getropft)];
        final (z1, a1) = teile[dreh ? 1 : 0];
        final (z2, a2) = teile[dreh ? 0 : 1];
        _mache(s, z1, a1);
        expect(_lauf(s, 5), [Fleckding.noch], reason: 'das sagt es nur einmal');
        expect((s.irrtum, s.frei), (0, true));
        _mache(s, z2, a2);
        expect(_lauf(s, 2.2), [Fleckding.passt]);
      }
    });

    test('solange der Finger auf dem Tuch ist, wird nicht verglichen', () {
      final s = _neu();
      _mache(s, 0, Fleckart.gerieben);
      for (var i = 0; i < 100; i++) {
        s.schritt(0.05, (w, {fund, zeug}) => fail('$w'), haelt: true);
      }
      expect(_lauf(s, 2.2), [Fleckding.passt]);
    });

    test('wer weiterkleckert, während die Lupe fährt, bekommt noch kein Urteil', () {
      final s = _neu()..zeige(2);
      _mache(s, 1, Fleckart.gedrueckt);
      expect(_lauf(s, 1.2), isEmpty);
      expect((s.lupe != null, s.frei), (true, true));
      _mache(s, 0, Fleckart.getropft);
      expect(s.lupe, isNull);
      expect(_lauf(s, 2.2), [Fleckding.passt]);
    });

    test('eine frische Serviette gibt es jederzeit, ein anderer Fund bringt sie mit', () {
      final s = _neu();
      _mache(s, 1, Fleckart.getropft);
      expect(s.wechsle(), isTrue);
      expect((s.tuch.length, s.irrtum), (0, 0));
      _mache(s, 1, Fleckart.getropft);
      expect(s.zeige(1), isTrue);
      expect((s.tuch.length, s.fund.id), (0, 'boden'));
    });

    test('Tipps machen es vor, auch wenn schon etwas Falsches daliegt', () {
      final s = _neu();
      _mache(s, 1, Fleckart.getropft);
      final da = <Fleckding>[];
      for (var i = 0; i < 12 && !s.geschafft; i++) {
        s.tipp();
        da.addAll(_lauf(s, 6));
      }
      expect((s.geschafft, s.irrtum, s.tipps), (true, 0, 4));
      expect(da.where((d) => d == Fleckding.passt || d == Fleckding.alle), [Fleckding.passt, Fleckding.passt, Fleckding.alle]);
      _lauf(s, 2);
      expect((s.fertig, s.ergebnis.guete), (true, 1));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final n in const [2, 6]) {
        final zeug = [for (var i = 0; i < n; i++) {'id': 'z$i', 'name': 'Schuhcreme', 'bild': 'glas'}];
        await zeigeHandgriff(t, {...fleckenprobeSzene, 'zeug': zeug, 'flecken': [for (var i = 0; i < 4; i++) {'id': 'f$i', 'name': 'Die Aktentasche', 'grund': 'leder', 'teile': ['z0:getropft']}]}, groesse: g, schluessel: Key('$n'));
        final p = (t.state(find.byType(Fleckenprobe)) as dynamic).plan as Fleckenplan, alles = Offset.zero & p.g, teile = [...p.reiter, p.fund, p.tuch, p.regal];
        for (final (i, a) in teile.indexed) {
          expect(alles.contains(a.topLeft) && alles.contains(a.bottomRight), isTrue, reason: '$n $i');
          for (final b in teile.skip(i + 1)) {
            expect(a.deflate(0.01).overlaps(b.deflate(0.01)), isFalse, reason: '$n $i');
          }
        }
        for (final f in p.faecher) {
          expect(p.regal.contains(f.topLeft) && p.regal.contains(f.bottomRight), isTrue, reason: '$n');
          expect(f.shortestSide, greaterThan(4.4), reason: '$n: groß genug für einen Finger');
        }
        expect((p.fund.width - p.tuch.width).abs() + (p.fund.height - p.tuch.height).abs(), lessThan(0.001));
        expect(p.tuch.height, greaterThan(13));
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, fleckenprobeSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Fleckenprobe)) as dynamic, s = z.spiel as FleckenSpiel, p = z.plan as Fleckenplan, u = z.einheit as double;
      await t.tapAt(p.tuch.center * u);
      await warte(t, 2);
      expect((s.tuch.length, s.irrtum), (0, 0), reason: 'mit leerer Hand kleckert man nicht');
      while (!s.geschafft) {
        for (final w in s.fund.teile) {
          if (s.hand != w.zeug) await t.tapAt(p.faecher[w.zeug].center * u);
          await warte(t, 3);
          switch (w.art) {
            case Fleckart.getropft:
              for (final (o, _) in w.punkte.take(3)) {
                await t.tapAt(p.zu(o) * u);
                await warte(t, 4);
              }
            case Fleckart.gerieben:
              final f = await t.startGesture(p.zu(const Offset(0.3, 0.4)) * u);
              for (var i = 1; i < 26; i++) {
                await f.moveTo(p.zu(Offset(0.3 + 0.2 * (i % 2), 0.4 + 0.008 * i)) * u);
                await warte(t, 1);
              }
              await f.up();
            case Fleckart.gedrueckt:
              final f = await t.startGesture(p.zu(const Offset(0.5, 0.5)) * u);
              await warte(t, 16);
              await f.up();
              await warte(t, 2);
              expect(s.tuch.last.punkte, hasLength(1), reason: 'beim Loslassen tropft es nicht auch noch');
          }
        }
        final vor = s.geklaert;
        for (var i = 0; i < 90 && (s.geklaert == vor || !s.frei) && !s.geschafft; i++) {
          await warte(t, 1);
        }
        expect(s.geklaert, vor + 1);
      }
      await warte(t, 40);
      expect((s.fertig, s.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('fleckenprobe-fertig')));
      await warte(t, 4);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, fleckenprobeSzene, groesse: const Size(1600, 900));
    final z = t.state(find.byType(Fleckenprobe)) as dynamic, s = z.spiel as FleckenSpiel, p = z.plan as Fleckenplan;
    Future<void> hin(Offset ziel, {bool druck = true}) async {
      for (var i = 0; i < 900; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.distance < 1.6) break;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await warte(t, 1);
        await t.sendKeyUpEvent(k);
      }
      if (druck) await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect((s.hand, s.tuch.length), (null, 0), reason: 'der erste Druck zeigt nur den Zeiger');
    while (!s.geschafft) {
      for (final w in s.fund.teile) {
        if (s.hand != w.zeug) await hin(p.faecher[w.zeug].center);
        await hin(p.tuch.center, druck: false);
        switch (w.art) {
          case Fleckart.getropft:
            for (var i = 0; i < 3; i++) {
              await t.sendKeyEvent(LogicalKeyboardKey.keyE);
              await warte(t, 3);
            }
          case Fleckart.gerieben:
            await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
            for (var i = 0; i < 6; i++) {
              final k = i.isEven ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft;
              await t.sendKeyDownEvent(k);
              await warte(t, 5);
              await t.sendKeyUpEvent(k);
            }
            await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
          case Fleckart.gedrueckt:
            await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
            await warte(t, 16);
            await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
        }
        await warte(t, 2);
      }
      final vor = s.geklaert;
      for (var i = 0; i < 90 && (s.geklaert == vor || !s.frei) && !s.geschafft; i++) {
        await warte(t, 1);
      }
      expect((s.geklaert, s.irrtum), (vor + 1, 0));
    }
    await warte(t, 40);
    expect(s.fertig, isTrue);
  });
}
