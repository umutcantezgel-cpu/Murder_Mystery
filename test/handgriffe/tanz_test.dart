import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/tanz.dart';
import 'package:mordakte/handgriffe/tanz_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  TanzSpiel neu() => TanzSpiel(tanzSzene);
  List<Tanzereignis> lauf(TanzSpiel s, double sekunden) => [
    for (var i = 0; i < sekunden / 0.02; i++)
      for (final (w, _) in s.schritt(0.02)) w,
  ];
  void bisDran(TanzSpiel s) {
    lauf(s, 0.6);
    s.weiter();
    while (s.phase != Tanzphase.dran) {
      s.schritt(0.02);
    }
  }

  /// Tanzt die laufende Figur, jeden Schritt um [ab] Schläge neben dem Takt.
  List<Tanzereignis> tanze(TanzSpiel s, {double ab = 0}) {
    final alles = <Tanzereignis>[];
    for (var i = 0; i < 4000 && s.phase == Tanzphase.dran; i++) {
      alles.addAll([for (final (w, _) in s.schritt(0.02)) w]);
      final z = s.ziel;
      if (z == null || s.uhr < z + ab) continue;
      s.tritt();
    }
    return alles;
  }

  group('Regeln', () {
    test('erst wird vorgetanzt, dann ist man dran', () {
      final s = neu();
      expect(s.phase, Tanzphase.ansage);
      final was = lauf(s, 9);
      expect(was.where((w) => w == Tanzereignis.vor), hasLength(4));
      expect(s.phase, Tanzphase.dran);
    });

    test('im Takt sitzt jeder Schritt', () {
      final s = neu();
      bisDran(s);
      final was = tanze(s);
      expect(was.where((w) => w == Tanzereignis.genau), hasLength(4));
      expect(was, contains(Tanzereignis.gelobt));
      expect(s.fehler, 0);
      lauf(s, 6);
      expect(s.stand, 1);
    });

    test('die Musik wartet auf den, der trödelt, aber dann tanzt man es noch einmal', () {
      final s = neu();
      bisDran(s);
      lauf(s, 20);
      expect(s.naechster, 0);
      expect(s.uhr, lessThan(1));
      s.tritt();
      // Auf den ersten Schritt darf man warten, so lange man will.
      expect(s.imTakt, 1);
      for (var i = 0; i < 3; i++) {
        while (s.ziel == null || s.uhr < s.ziel! + 0.3) {
          s.schritt(0.02);
        }
        lauf(s, 2);
        s.tritt();
      }
      final was = lauf(s, 1.5);
      expect(was, contains(Tanzereignis.nochmal));
      lauf(s, 4);
      expect((s.stand, s.versuch, s.phase), (0, 1, Tanzphase.dran));
      // Beim zweiten Mal reicht es immer.
      for (var i = 0; i < 4; i++) {
        while (s.ziel == null) {
          s.schritt(0.02);
        }
        lauf(s, 3);
        s.tritt();
      }
      expect(lauf(s, 1.5), contains(Tanzereignis.gelobt));
    });

    test('zu früh und mit dem falschen Fuß stolpert man', () {
      final s = neu();
      bisDran(s);
      s.tritt();
      expect((s.fehler, s.naechster), (1, 0));
      while (s.uhr < 0) {
        s.schritt(0.02);
      }
      s.seitStolpern = 9;
      s.tritt(seite: -1);
      expect((s.fehler, s.naechster), (2, 0));
      s.tritt(seite: 1);
      expect(s.naechster, 1);
    });

    test('eine Verbeugung dauert', () {
      final s = neu();
      s
        ..stand = 1
        ..phase = Tanzphase.dran
        ..naechster = 5
        ..uhr = 5;
      s.tritt();
      lauf(s, 0.3);
      s.hoch();
      expect(lauf(s, 0.02), contains(Tanzereignis.zukurz));
      expect(s.naechster, 5);
      s.tritt();
      lauf(s, 1);
      expect(s.naechster, 6);
    });

    test('mit Tipps geht es von allein', () {
      final s = neu();
      for (var i = 0; i < 400 && !s.geschafft; i++) {
        if (!s.gefuehrt) s.tipp();
        lauf(s, 1);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });

    test('jeder Schritt liegt im Feld, und jeder Fuß woanders als der vorige', () {
      for (final bahn in const ['gerade', 'bogen', 'kreis', 'acht']) {
        for (final feld in const [Rect.fromLTWH(4, 12, 98, 36), Rect.fromLTWH(3, 16, 48, 84), Rect.fromLTWH(6, 15, 104, 22)]) {
          final f = Tanzfigur({'id': 'x', 'bahn': bahn, 'schritte': 'r,l,-,r,l,-,r,l,r,l,r,l,h,-,r,l,-,v'.split(',')}), w = Tanzweg(f, feld, feld.shortestSide < 30 ? 0.6 : 1);
          Offset? vor;
          for (var i = 0; i < w.tritte.length; i++) {
            final t = w.tritte[i];
            for (final x in [t.links, t.rechts].nonNulls) {
              expect(feld.inflate(5).contains(x.ort), isTrue, reason: '$bahn $feld $i ${x.ort}');
            }
            if (!f.schritte[i].geht) continue;
            if (vor != null) expect((w.ziel(i) - vor).distance, greaterThan(3.5), reason: '$bahn $feld $i');
            vor = w.ziel(i);
          }
        }
      }
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('PC', Size(1280, 720))]) {
    testWidgets('$name: der ganze Tanz mit dem Finger', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, tanzSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(Tanz)) as dynamic;
      final spiel = z.spiel as TanzSpiel;
      for (var i = 0; i < 4000 && !spiel.fertig; i++) {
        await t.pump(const Duration(milliseconds: 20));
        final ziel = spiel.ziel;
        if (ziel == null || spiel.uhr < ziel) continue;
        final p = ((z.weg as Tanzweg).ziel(ziel)) * (z.einheit as double);
        if (spiel.jetzt == Tanzschritt.verbeugung) {
          final g = await t.startGesture(p);
          await t.pump(const Duration(milliseconds: 20));
          for (var k = 0; k < 60; k++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await g.up();
        } else {
          await t.tapAt(p);
        }
      }
      expect(spiel.fertig, isTrue, reason: '${spiel.stand} ${spiel.phase} ${spiel.naechster} ${spiel.uhr} ${spiel.fehler} ${spiel.beugt}');
      expect(spiel.ergebnis.guete, 3);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(const Key('tanz-fertig')));
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('mit den Pfeiltasten tanzen die Füße', (t) async {
    await zeigeHandgriff(t, tanzSzene, groesse: const Size(1280, 720));
    final spiel = (t.state(find.byType(Tanz)) as dynamic).spiel as TanzSpiel;
    for (var i = 0; i < 4000 && !spiel.fertig; i++) {
      await t.pump(const Duration(milliseconds: 20));
      final ziel = spiel.ziel;
      if (ziel == null || spiel.uhr < ziel) continue;
      final k = switch (spiel.jetzt!) {
        Tanzschritt.links => LogicalKeyboardKey.arrowLeft,
        Tanzschritt.rechts => LogicalKeyboardKey.arrowRight,
        Tanzschritt.huepfer => LogicalKeyboardKey.arrowUp,
        _ => LogicalKeyboardKey.space,
      };
      await t.sendKeyDownEvent(k);
      if (spiel.jetzt == Tanzschritt.verbeugung) {
        for (var n = 0; n < 60; n++) {
          await t.pump(const Duration(milliseconds: 20));
        }
      }
      await t.sendKeyUpEvent(k);
    }
    expect(spiel.fertig, isTrue);
    expect(spiel.fehler, 0);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
