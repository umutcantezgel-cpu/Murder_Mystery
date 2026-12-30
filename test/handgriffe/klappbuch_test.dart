import 'package:flutter/material.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/klappbuch.dart';
import 'package:mordakte/handgriffe/bild/klappkostueme.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/klappbuch.dart';
import 'package:mordakte/handgriffe/klappbuch_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

KlappbuchSpiel _neu([Map<String, Object?> dazu = const {}]) => KlappbuchSpiel({...klappbuchSzene, ...dazu});
void _still(Klappding _, {Klappfigur? figur}) {}
void _ruhe(KlappbuchSpiel s, [double sek = 4]) {
  for (var i = 0; i < sek * 20; i++) {
    s.schritt(0.05, _still);
  }
}

/// Blättert den Streifen [i], bis die Figur [f] obenauf liegt.
void _zu(KlappbuchSpiel s, int i, int f) {
  for (var n = 0; n < 12 && s.streifen[i].offen != f; n++) {
    s.blaettere(i, 1);
  }
  expect(s.streifen[i].offen, f);
}

void main() {
  group('Regeln', () {
    test('am Anfang passt nichts, aber alles ist da', () {
      for (var i = 0; i < 40; i++) {
        final s = _neu({'id': 'probe$i'});
        for (final x in s.streifen) {
          expect({...x.blatt}, {0, 1, 2, 3});
        }
        expect(s.offen.toSet(), hasLength(3), reason: '$i');
      }
    });

    test('blättern geht in beide Richtungen und im Kreis', () {
      final s = _neu(), x = s.streifen[1], da = x.offen;
      for (var i = 0; i < 4; i++) {
        s.blaettere(1, 1);
      }
      expect(x.offen, da);
      s.blaettere(1, -1);
      expect(x.offen, x.blatt[3]);
      _ruhe(s);
      expect((s.ruht, x.lage), (true, 3.0));
    });

    test('ein halb umgeschlagenes Blatt fällt dorthin, wohin es wollte', () {
      final s = _neu(), x = s.streifen[0];
      s.halte(0, an: true);
      s.ziehe(0, 0.4);
      expect(s.lasse(0, 0), isFalse);
      _ruhe(s);
      expect(x.lage, 0);
      s.halte(0, an: true);
      s.ziehe(0, 0.4);
      expect(s.lasse(0, 0.3), isTrue, reason: 'mit Schwung geht es weiter');
      _ruhe(s);
      expect(x.lage, 1);
      s.ziehe(0, 1);
      expect(x.lage, 1, reason: 'nur wer festhält, blättert');
    });

    test('die Klammer sagt, wie viel schon stimmt', () {
      final s = _neu();
      expect(s.klammere(), Klappding.keins);
      _zu(s, 1, s.offen[0]);
      if (s.offen[2] == s.offen[0]) s.blaettere(2, 1);
      expect(s.klammere(), Klappding.zwei);
      _zu(s, 2, s.offen[0]);
      expect(s.klammere(), Klappding.passt);
      expect((s.irrtum, s.uebrig, s.figuren[s.reihe.single].fertig), (2, 3, true));
      for (final x in s.streifen) {
        expect(x.blatt, isNot(contains(s.reihe.single)));
      }
      expect(s.offen.toSet().length, greaterThan(1), reason: 'die nächste Figur liegt nicht schon fertig da');
    });

    test('auf eine besonders naheliegende Verwechslung gibt es eine Antwort', () {
      final s = _neu();
      _zu(s, 0, 2);
      _zu(s, 1, 3);
      expect(s.einwand()?['wer'], 'milo');
      _zu(s, 1, 2);
      expect(s.einwand(), isNull);
    });

    test('alle Figuren kommen heraus, am Ende verbeugen sie sich', () {
      for (var n = 2; n <= 4; n++) {
        final s = _neu({'figuren': (klappbuchSzene['figuren']! as List).take(n).toList()}), da = <Klappding>[];
        Klappding? was;
        while (!s.geschafft) {
          final f = s.offen[0];
          _zu(s, 1, f);
          _zu(s, 2, f);
          was = s.klammere();
          _ruhe(s, 1);
        }
        expect((was, s.fertig), (Klappding.alle, false));
        expect(s.klammere(), isNull);
        for (var i = 0; i < 100; i++) {
          s.schritt(0.05, (w, {figur}) => da.add(w));
        }
        expect((s.fertig, s.ergebnis.guete), (true, 3));
        expect(da, [Klappding.geschafft]);
      }
    });

    test('mit Tipps kommt jeder durch', () {
      final s = _neu();
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 4));
    });

    test('auf jedem Schirm hat alles Platz', () {
      for (final (frei, g) in const [(Rect.fromLTRB(2, 22, 55, 107), Size(57, 123.5)), (Rect.fromLTRB(2, 11, 121, 45), Size(123.5, 57)), (Rect.fromLTRB(2, 9, 110, 53), Size(112, 63)), (Rect.fromLTRB(2, 13, 95, 60), Size(97, 73))]) {
        final p = Klappplan(frei, g, _neu()), alles = Offset.zero & g;
        for (final r in [p.buch, p.klammer, p.regal]) {
          expect(alles.contains(r.topLeft) && r.right <= g.width && r.bottom < g.height * 0.83, isTrue, reason: '$g $r');
        }
        expect(p.buch.overlaps(p.klammer) || p.regal.overlaps(p.klammer) || p.buch.overlaps(p.regal), isFalse, reason: '$g');
        for (var i = 0; i < 3; i++) {
          expect(p.streifenBei(p.streifen(i).center), i);
        }
        expect(p.mitte - 14 * p.k, greaterThan(p.buch.left + 12), reason: '$g: links steht noch Text');
        for (final o in [...p.platz, ...p.ende]) {
          expect(alles.contains(o), isTrue, reason: '$g');
        }
      }
    });

    test('was die Szene nennt, ist auch gemalt', () {
      for (final f in _neu().figuren) {
        expect((klappkleider.containsKey(f.kleid), klappbeine.containsKey(f.beine)), (true, true), reason: f.id);
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('Tablet', Size(1024, 768)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger wischen: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, klappbuchSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Klappbuch)) as dynamic, s = z.spiel as KlappbuchSpiel, p = z.plan as Klappplan, u = z.einheit as double;
      await warte(t, 10);
      for (var k = 0; k < 6 && !s.geschafft; k++) {
        for (final i in const [1, 2]) {
          for (var n = 0; n < 8 && s.streifen[i].offen != s.offen[0]; n++) {
            final r = p.streifen(i), f = await t.startGesture(Offset(r.right - 4, r.center.dy) * u);
            for (var d = 1; d <= 6; d++) {
              await f.moveTo(Offset(r.right - 4 - r.width * 0.1 * d, r.center.dy) * u);
              await warte(t, 1);
            }
            await f.up();
            await warte(t, 16);
          }
        }
        // Die Klammer hinüberziehen.
        final f = await t.startGesture(p.klammer.center * u);
        for (var d = 1; d <= 4; d++) {
          await f.moveTo(Offset.lerp(p.klammer.center, p.buch.center, d / 4)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 24);
      }
      await warte(t, 80);
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 0));
      await t.tap(find.byKey(const Key('klappbuch-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, klappbuchSzene, groesse: const Size(1600, 900));
    final z = t.state(find.byType(Klappbuch)) as dynamic, s = z.spiel as KlappbuchSpiel, p = z.plan as Klappplan;
    Future<void> hin(Offset ziel) async {
      for (var i = 0; i < 900; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.distance < 1.6) break;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await warte(t, 1);
        await t.sendKeyUpEvent(k);
      }
    }

    final vorher = s.offen;
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(s.offen, vorher, reason: 'der erste Druck zeigt nur den Zeiger');
    for (var k = 0; k < 6 && !s.geschafft; k++) {
      for (final i in const [1, 2]) {
        if (s.streifen[i].offen == s.offen[0]) continue;
        await hin(p.streifen(i).center);
        for (var n = 0; n < 8 && s.streifen[i].offen != s.offen[0]; n++) {
          await t.sendKeyEvent(LogicalKeyboardKey.keyE);
          await warte(t, 12);
        }
      }
      await hin(p.klammer.center);
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 24);
    }
    await warte(t, 80);
    expect((s.fertig, s.irrtum), (true, 0));
  });
}
