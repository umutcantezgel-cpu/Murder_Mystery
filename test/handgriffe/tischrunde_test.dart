import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/tischrunde.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/tischrunde.dart';
import 'package:mordakte/handgriffe/tischrunde_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

TischrundeSpiel _neu([Map<String, Object?> dazu = const {}]) => TischrundeSpiel({...tischrundeSzene, ...dazu});

const _ring = {
  'liegt': 1,
  'stapel': '',
  'blaetter': [
    {'id': 'a', 'oben': 'Ende drei.', 'unten': 'Anfang eins.'},
    {'id': 'b', 'oben': 'Ende eins.', 'unten': 'Anfang zwei.'},
    {'id': 'c', 'oben': 'Ende zwei.', 'unten': 'Anfang drei.'},
  ],
};

void _still(Rundsagt was, {Rundblatt? blatt}) {}

List<Rundsagt> _lauf(TischrundeSpiel s, double sek) {
  final da = <Rundsagt>[];
  for (var t = 0.0; t < sek; t += 0.05) {
    s.schritt(0.05, (w, {blatt}) => da.add(w));
  }
  return da;
}

/// Liest mit einem Finger, der in Ruhe hinüberfährt.
List<Rundsagt> _lies(TischrundeSpiel s) {
  final da = <Rundsagt>[];
  for (var i = 0; i <= 12; i++) {
    s.zeige(i / 12);
    da.addAll(_lauf(s, 0.1));
  }
  return da;
}

void main() {
  group('Regeln', () {
    test('was liegt, was in der Hand ist, und wie viele Sätze es sind', () {
      final s = _neu();
      expect((s.gelegt, s.links.id, s.saetze, s.ganz), (2, 'a', 3, 0));
      expect(s.stapel, [4, 2, 3], reason: 'so, wie es `stapel` sagt');
      expect((s.stumm(0), s.stumm(1), s.stumm(4)), (true, false, true));
      expect(_neu({'stapel': ''}).stapel..sort(), [2, 3, 4]);
    });

    test('gelesen wird von links nach rechts, mit einer Pause in der Mitte', () {
      final s = _neu()..lege(2, _still);
      expect(_lies(s), [Rundsagt.anfang, Rundsagt.ende, Rundsagt.passt]);
      expect((s.lage, s.gelegt), (Rundlage.passt, 2));
      expect(_lauf(s, 1.3), [Rundsagt.weiter]);
      expect((s.gelegt, s.links.id, s.probe, s.ganz, s.irrtum), (3, 'b', null, 1, 0));
      expect(s.stapel, [4, 3]);
    });

    test('springen gilt nicht, und wer loslässt, fängt von vorn an', () {
      final s = _neu()..lege(2, _still);
      s.zeige(0.9);
      expect(_lauf(s, 1), isEmpty);
      s
        ..zeige(0.3)
        ..schritt(0.3, _still)
        ..lass();
      expect(s.lesen, greaterThan(0.2));
      _lauf(s, 1);
      expect((s.lesen, s.lage), (0, Rundlage.sucht));
    });

    test('Tauschen kostet nichts, falsch gelesen schon', () {
      final s = _neu()..lege(4, _still)..lege(3, _still);
      expect((s.probe, s.irrtum), (3, 0));
      s.nimm();
      expect(s.probe, null);
      s.lege(4, _still);
      expect(_lies(s).last, Rundsagt.falsch);
      expect((s.irrtum, s.lege(2, _still)), (1, false), reason: 'erst kommt es zurück');
      _lauf(s, 2);
      expect((s.lage, s.probe, s.stapel.length, s.lege(2, _still)), (Rundlage.sucht, null, 3, true));
    });

    test('ist der letzte Rand umgeknickt, ist nach dem letzten Blatt Schluss', () {
      final s = _neu();
      for (final i in const [2, 3, 4]) {
        s.lege(i, _still);
        _lies(s);
        _lauf(s, 1.3);
      }
      expect((s.geschafft, s.ringschluss, s.ganz), (true, false, 3));
      expect(_lauf(s, 4), [Rundsagt.geschafft]);
      expect((s.fertig, s.ergebnis.guete), (true, 3));
    });

    test('sonst fehlt noch der Satz vom letzten zum ersten', () {
      final s = _neu(_ring);
      expect(s.saetze, 3);
      for (final i in const [1, 2]) {
        s.lege(i, _still);
        _lies(s);
        _lauf(s, 1.3);
      }
      expect((s.geschafft, s.ringschluss, s.links.id, s.rechts!.id), (false, true, 'c', 'a'));
      _lies(s);
      expect(_lauf(s, 1.3), [Rundsagt.schluss]);
      expect((s.geschafft, s.ganz, s.irrtum), (true, 3, 0));
    });

    test('Tipps bringen es zu Ende, auch wenn etwas Falsches daliegt', () {
      final s = _neu(_ring)..lege(2, _still);
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        if (i % 7 == 0) s.tipp(1.5, _still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum), (true, 0));
      expect(s.tipps, greaterThanOrEqualTo(3));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final n in const [4, 9]) {
        const lang = 'Und wegen Swantje lache ich hier, jeden Donnerstag, wenn die Zeitung kommt. Jutta';
        await zeigeHandgriff(t, {...tischrundeSzene, 'liegt': 1, 'stapel': '', 'blaetter': [for (var i = 0; i < n; i++) {'id': '$i', 'oben': lang, 'unten': lang}]}, groesse: g, schluessel: Key('$n'));
        final p = (t.state(find.byType(Tischrunde)) as dynamic).plan as Rundenplan, u = (t.state(find.byType(Tischrunde)) as dynamic).einheit as double, alles = Offset.zero & p.g, teile = [p.raum, p.nah, p.hand];
        for (final (i, a) in teile.indexed) {
          expect(alles.contains(a.topLeft) && alles.contains(a.bottomRight), isTrue, reason: '$n $i');
          for (final b in teile.skip(i + 1)) {
            expect(a.overlaps(b), isFalse, reason: '$n $i');
          }
        }
        for (final r in p.faecher) {
          expect(r.width * u, greaterThan(34), reason: '$n: breit genug für einen Finger');
          expect(p.hand.inflate(0.1).contains(r.topLeft) && p.hand.inflate(0.1).contains(r.bottomRight), isTrue, reason: '$n');
        }
        for (final m in [p.links, p.rechts]) {
          expect(p.nah.contains(p.lage(m).topLeft) && p.nah.contains(p.lage(m).bottomRight), isTrue, reason: '$n');
        }
        for (final (i, (o, w)) in p.plaetze.indexed) {
          final aussen = o + Offset.fromDirection(w, p.stuhl);
          expect(p.raum.contains(aussen), isTrue, reason: '$n: Stuhl $i steht auf dem Teppich');
          for (final (o2, _) in p.plaetze.skip(i + 1)) {
            expect((o - o2).distance, greaterThan(p.stuhl), reason: '$n: zwei Stühle ineinander');
          }
        }
        expect((p.weg(p.von), p.weg(p.nach)), (0, 1));
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, tischrundeSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Tischrunde)) as dynamic, s = z.spiel as TischrundeSpiel, p = z.plan as Rundenplan, u = z.einheit as double;
      Offset fach(int i) => p.faecher[s.faecher.indexOf(i)].center;
      Future<void> zieh(Offset a, Offset b) async {
        final f = await t.startGesture(a * u);
        for (var i = 1; i <= 5; i++) {
          await f.moveTo(Offset.lerp(a, b, i / 5)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 3);
      }

      Future<void> lies() async {
        final f = await t.startGesture(p.von * u);
        for (var i = 1; i <= 16; i++) {
          await f.moveTo(Offset.lerp(p.von, p.nach, i / 16)! * u);
          await warte(t, 2);
        }
        await f.up();
        await warte(t, 2);
      }

      // Hingelegt, wieder weggenommen, getauscht, falsch gelesen.
      await zieh(fach(4), p.rechts);
      expect(s.probe, 4);
      await zieh(p.rechts + const Offset(0, 4), p.hand.center);
      expect(s.probe, null);
      await t.tapAt(fach(3) * u);
      await warte(t, 6);
      expect(s.probe, 3);
      await lies();
      expect((s.irrtum, s.lage), (1, Rundlage.falsch));
      await warte(t, 60);
      expect(s.probe, null);
      // Richtig gelesen.
      await zieh(fach(2), p.rechts);
      await lies();
      await warte(t, 30);
      expect((s.gelegt, s.ganz, s.irrtum), (3, 1, 1));
      // Antippen liest von selbst vor, links wie rechts.
      for (final (i, wo) in [(3, p.links + const Offset(0, 5)), (4, p.rechts + const Offset(2, 4))]) {
        await t.tapAt(fach(i) * u);
        await warte(t, 10);
        await t.tapAt(wo * u);
        await warte(t, 150);
        expect(s.gelegt, i + 1);
      }
      await warte(t, 80);
      await t.tap(find.byKey(const Key('tischrunde-fertig')));
      await t.pump();
      expect((fertig.single.geschafft, fertig.single.guete), (true, 2));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('nur mit Tasten, bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, tischrundeSzene, groesse: const Size(1600, 900), onFertig: fertig.add);
    final z = t.state(find.byType(Tischrunde)) as dynamic, s = z.spiel as TischrundeSpiel, p = z.plan as Rundenplan;
    Future<void> geh(Offset ziel) async {
      for (var i = 0; i < 500; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.dx.abs() < 1.4 && d.dy.abs() < 1.4) break;
        final waag = d.dx.abs() > d.dy.abs(), x = waag ? d.dx : d.dy;
        final k = waag ? (x > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (x > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await t.pump(Duration(milliseconds: math.min(50, (x.abs() * 14).round())));
        await t.sendKeyUpEvent(k);
        await t.pump(const Duration(milliseconds: 10));
      }
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    for (final i in const [2, 3, 4]) {
      await geh(p.faecher[s.faecher.indexOf(i)].center);
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 10);
      expect(s.probe, i);
      // Einmal hinüberfahren, sonst nur drücken.
      await geh(p.von);
      if (i == 2) {
        await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
        await geh(p.nach);
        await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      } else {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      }
      await warte(t, 150);
      expect(s.gelegt, i + 1);
    }
    await warte(t, 80);
    await t.tap(find.byKey(const Key('tischrunde-fertig')));
    await t.pump();
    expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
  });
}
