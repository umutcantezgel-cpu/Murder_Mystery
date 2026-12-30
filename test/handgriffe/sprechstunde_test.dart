import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/sprechstunde.dart';
import 'package:mordakte/handgriffe/sprechstunde_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

SprechSpiel _neu() => SprechSpiel(sprechstundeSzene);

void _warte(SprechSpiel s, double sekunden, [void Function(Sprechsagt)? sag]) {
  for (var t = 0.0; t < sekunden; t += 0.02) {
    s.schritt(0.02, sag ?? (_) {});
  }
}

void main() {
  group('Regeln', () {
    test('Wer lange genug horcht, findet etwas', () {
      final s = _neu(), hoert = <Sprechsagt>[];
      s.untersuche(Sprechort.lunge, hoert.add);
      _warte(s, 1.3, hoert.add);
      expect(hoert, [Sprechsagt.horcht]);
      expect(s.gast.gesehen, isEmpty);
      _warte(s, 0.4, hoert.add);
      expect((hoert.last, s.fehler), (Sprechsagt.befund, 0));
      expect(s.gast.gesehen, {Sprechort.lunge});
    });

    test('Wo es nichts gibt, horcht man auch nicht', () {
      final s = _neu()..untersuche(Sprechort.bauch, (_) => fail('Silas hat keinen Bauchbefund'));
      expect(s.ort, isNull);
    });

    test('Die richtige Karte bleibt hängen, und der Nächste setzt sich', () {
      final s = _neu()..blaettere(1, (_) {}), hoert = <Sprechsagt>[];
      s.hefte(hoert.add);
      expect((hoert.single, s.gast.karte, s.karten[1].fertig, s.karte), (Sprechsagt.passt, 1, true, 2));
      _warte(s, 2);
      expect((s.sitzt, s.davor), (1, 0));
    });

    test('Dieselbe falsche Karte zählt bei demselben Patienten nur einmal', () {
      final s = _neu(), hoert = <Sprechsagt>[];
      s
        ..hefte(hoert.add)
        ..hefte(hoert.add);
      expect(hoert, [Sprechsagt.nein, Sprechsagt.nein]);
      expect((s.fehler, s.gast.karte), (1, null));
    });

    test('Beim Blättern kommen nur Karten, die noch niemand hat', () {
      final s = _neu()
        ..blaettere(1, (_) {})
        ..hefte((_) {});
      final da = <int>{};
      for (var i = 0; i < 9; i++) {
        s.blaettere(-1, (_) {});
        da.add(s.karte);
      }
      expect(da, {0, 2, 3});
    });

    test('Drei Tipps geben eine Karte ab', () {
      final s = _neu()..tipp((_) {});
      expect((s.glimmt, s.gemeint, s.sitzt), (0, 2, 0));
      s.tipp((_) {});
      expect(s.sitzt, 2);
      s.tipp((_) {});
      expect((s.erledigt, s.glimmt), (1, null));
    });
  });

  group('Mit dem Finger', () {
    for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1536, 864))]) {
      testWidgets(name, (t) async {
        HandgriffErgebnis? raus;
        await zeigeHandgriff(t, sprechstundeSzene, groesse: groesse, onFertig: (e) => raus = e);
        final z = t.state(find.byType(Sprechstunde)) as dynamic, s = z.spiel as SprechSpiel, u = z.einheit as double;
        await warte(t, 16);
        while (!s.fertig) {
          final g = s.gast, da = s.sitzt;
          for (final b in g.befunde) {
            await t.tapAt((z.stelle(b.ort) as Offset) * u);
            await warte(t, 2);
            expect(s.ort, b.ort, reason: g.name);
            await warte(t, 34);
            expect(g.gesehen, contains(b.ort));
          }
          for (var i = 0; i < 6 && s.karten[s.karte].wem != g.wer; i++) {
            await t.tapAt((z.plan.vor as Rect).center * u);
            await warte(t, 1);
          }
          await t.tapAt((z.plan.heften as Rect).center * u);
          await warte(t, 1);
          expect(g.karte, isNotNull, reason: g.name);
          for (var i = 0; i < 80 && !s.fertig && (s.sitzt == da || !s.sitztFest); i++) {
            await warte(t, 1);
          }
        }
        await warte(t, 30);
        await t.tap(find.byKey(const Key('sprechstunde-fertig')));
        await warte(t, 2);
        expect((raus?.geschafft, raus?.guete), (true, 3));
      });
    }

    testWidgets('Hörrohr und Lupe lassen sich ziehen, die Karte auch', (t) async {
      await zeigeHandgriff(t, sprechstundeSzene, groesse: const Size(390, 844));
      final z = t.state(find.byType(Sprechstunde)) as dynamic, s = z.spiel as SprechSpiel, u = z.einheit as double;
      Future<void> zieh(Offset von, Offset nach) async {
        final f = await t.startGesture(von * u);
        await warte(t, 1);
        for (var i = 1; i <= 8; i++) {
          await f.moveTo(Offset.lerp(von, nach, i / 8)! * u);
          await warte(t, 1);
        }
        await warte(t, 34);
        await f.up();
        await warte(t, 1);
      }

      await warte(t, 16);
      await zieh((z.plan.rohr as Rect).center, (z.stelle(Sprechort.lunge) as Offset) + const Offset(0.5, 3.4));
      expect(s.gast.gesehen, {Sprechort.lunge});
      await zieh((z.plan.lupe as Rect).center, (z.stelle(Sprechort.ohr) as Offset) + const Offset(0, 3.4));
      expect(s.gast.gesehen, {Sprechort.lunge, Sprechort.ohr});
      s.blaettere(1, (_) {});
      await zieh((z.plan.karte as Rect).topLeft + const Offset(6, 3), (z.plan.bild as Rect).center);
      expect(s.erledigt, 1);
    });
  });

  testWidgets('Nur mit Tasten: Wer immer nur E drückt, kommt auch durch', (t) async {
    await zeigeHandgriff(t, sprechstundeSzene, groesse: const Size(1536, 864));
    final s = (t.state(find.byType(Sprechstunde)) as dynamic).spiel as SprechSpiel;
    for (var i = 0; i < 80 && !s.fertig; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 14);
    }
    expect(s.fertig, isTrue);
  });

  testWidgets('Nur mit Tipps kommt man auch durch', (t) async {
    await zeigeHandgriff(t, sprechstundeSzene, groesse: const Size(390, 844));
    final s = (t.state(find.byType(Sprechstunde)) as dynamic).spiel as SprechSpiel;
    for (var i = 0; i < 60 && !s.fertig; i++) {
      await t.tap(find.text('Tipp'), warnIfMissed: false);
      await warte(t, 5);
    }
    expect(s.fertig, isTrue);
  });
}
