import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/herauslocken.dart';
import 'package:mordakte/handgriffe/herauslocken_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

HerauslockSpiel _neu() => HerauslockSpiel(herauslockenSzene);

void _warte(HerauslockSpiel s, double sekunden, [Lockmelder? melde]) {
  for (var t = 0.0; t < sekunden; t += 0.02) {
    s.schritt(0.02, melde ?? (_) {});
  }
}

/// Nimmt Karte [i], geht zu Tür [j] und tut es, wie es sich gehört.
List<Locksagt> _versuch(HerauslockSpiel s, int i, int j) {
  final hoert = <Locksagt>[];
  if (s.hand != i) s.nimm(i, hoert.add);
  s.geh(j, hoert.add);
  s.halte(hoert.add);
  for (var k = 0; k < 400 && s.lage == Locklage.davor; k++) {
    if (s.zahl < s.nimmt!.zahl && s.seitTipp > 0.2) s.tippe(hoert.add);
    if (s.lage == Locklage.davor) s.wedle(1, hoert.add);
    if (s.lage == Locklage.davor) s.schritt(0.02, hoert.add);
  }
  while (s.lage == Locklage.wartet) {
    s.schritt(0.02, hoert.add);
  }
  return hoert;
}

void main() {
  group('Regeln', () {
    test('Mit leeren Händen horcht man, und das kostet keine Zeit', () {
      final s = _neu(), hoert = <Locksagt>[];
      s.geh(2, hoert.add);
      expect((hoert.single, s.lage, s.uhr, s.tueren[2].gelauscht), (Locksagt.lauscht, Locklage.strasse, 17 * 60 + 40, true));
    });

    test('Jede Karte holt genau eine Person heraus, dann ist sie verbraucht', () {
      final s = _neu();
      for (var j = 0; j < s.tueren.length; j++) {
        expect(_versuch(s, s.fuer(j), j).last, Locksagt.kommt, reason: '$j');
        expect((s.tueren[j].offen, s.mittel[s.fuer(j)].fertig), (true, true));
        expect(s.nimm(s.fuer(j), (_) {}), isFalse);
        _warte(s, 3);
      }
      expect((s.fertig, s.fehler, s.uhr, s.ergebnis.guete), (true, 0, 17 * 60 + 52, 3));
    });

    test('Das Falsche kostet drei Minuten, und die Karte behält man', () {
      final s = _neu(), hoert = _versuch(s, 1, 0);
      expect(hoert, contains(Locksagt.nein));
      expect((s.tueren[0].offen, s.hand, s.fehler, s.uhr), (false, 1, 1, 17 * 60 + 43));
    });

    test('Um sechs schlägt es einmal, und man darf weitermachen', () {
      final s = _neu(), hoert = <Locksagt>[];
      for (var i = 0; i < 9; i++) {
        hoert.addAll(_versuch(s, 1, 0));
      }
      expect(hoert.where((x) => x == Locksagt.sechs), hasLength(1));
      expect((s.uhr, s.zuSpaet), (18 * 60, true));
      expect(_versuch(s, 0, 0).last, Locksagt.kommt);
    });

    test('Zu kurz gerufen hört niemand', () {
      final s = _neu()..nimm(0, (_) {}), hoert = <Locksagt>[];
      s
        ..geh(0, (_) {})
        ..halte(hoert.add);
      _warte(s, 0.3);
      s.lasse(hoert.add);
      expect(hoert, [Locksagt.tut, Locksagt.zuleise]);
      expect((s.lage, s.vergangen), (Locklage.davor, 0));
    });

    test('Zweimal Bellen ist nur ein Hund', () {
      final s = _neu()..nimm(2, (_) {}), hoert = <Locksagt>[];
      s.geh(2, (_) {});
      for (var i = 0; i < 2; i++) {
        s.tippe(hoert.add);
        _warte(s, 0.2);
      }
      _warte(s, 1.2, hoert.add);
      expect(hoert.last, Locksagt.verzaehlt);
      expect((s.lage, s.zahl), (Locklage.davor, 0));
    });

    test('Auf halbem Weg darf man es sich anders überlegen', () {
      final s = _neu()..nimm(2, (_) {});
      s
        ..geh(2, (_) {})
        ..nimm(2, (_) {});
      expect((s.lage, s.hand, s.tuer, s.fehler), (Locklage.strasse, null, null, 0));
    });

    test('Der erste Tipp zeigt, was zusammengehört, der zweite tut es', () {
      final s = _neu()..tipp((_) {});
      expect(s.glimmt, (tuer: 0, mittel: 0));
      s.tipp((_) {});
      _warte(s, 6);
      expect(s.erledigt, 1);
    });
  });

  group('Mit dem Finger', () {
    for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1536, 864))]) {
      testWidgets(name, (t) async {
        HandgriffErgebnis? raus;
        await zeigeHandgriff(t, herauslockenSzene, groesse: groesse, onFertig: (e) => raus = e);
        final z = t.state(find.byType(Herauslocken)) as dynamic, s = z.spiel as HerauslockSpiel, u = z.einheit as double;
        for (var j = 0; j < s.tueren.length; j++) {
          await t.tapAt((z.plan.karten[s.fuer(j)] as Rect).center * u);
          await warte(t, 2);
          await t.tapAt((z.plan.haeuser[j].tuer as Rect).center * u);
          await warte(t, 2);
          expect((s.lage, s.tuer), (Locklage.davor, j));
          final m = z.plan.mitte as Offset, art = s.nimmt!.art, zahl = s.nimmt!.zahl;
          if (art.tippt) {
            for (var i = 0; i < zahl; i++) {
              await t.tapAt(m * u);
              await warte(t, 2);
            }
          } else {
            final f = await t.startGesture(m * u);
            for (var i = 0; i < 40 && s.lage == Locklage.davor; i++) {
              if (art == Lockart.duft) await f.moveTo((m + Offset(i.isEven ? 7 : -7, 0)) * u);
              await warte(t, 1);
            }
            await f.up();
          }
          for (var i = 0; i < 80 && (s.lage != Locklage.strasse && !s.fertig); i++) {
            await warte(t, 2);
          }
          expect(s.erledigt, j + 1, reason: '$art');
        }
        await warte(t, 15);
        await t.tap(find.byKey(const Key('herauslocken-fertig')));
        await warte(t, 2);
        expect((raus?.geschafft, raus?.guete), (true, 3));
      });
    }

    testWidgets('Eine Karte lässt sich auch bis vor die Tür ziehen', (t) async {
      await zeigeHandgriff(t, herauslockenSzene, groesse: const Size(390, 844));
      final z = t.state(find.byType(Herauslocken)) as dynamic, s = z.spiel as HerauslockSpiel, u = z.einheit as double;
      final f = await t.startGesture((z.plan.karten[1] as Rect).center * u);
      await warte(t, 2);
      await f.moveTo((z.plan.haeuser[1].tuer as Rect).center * u);
      await warte(t, 2);
      await f.up();
      await warte(t, 1);
      expect((s.lage, s.hand, s.tuer), (Locklage.davor, 1, 1));
    });
  });

  testWidgets('Nur mit Tasten: horchen, Karte nehmen, hingehen, tun', (t) async {
    await zeigeHandgriff(t, herauslockenSzene, groesse: const Size(1536, 864));
    final s = (t.state(find.byType(Herauslocken)) as dynamic).spiel as HerauslockSpiel;
    for (var i = 0; i < 400 && s.erledigt < 1; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await warte(t, s.lage == Locklage.davor && s.nimmt!.art.haelt ? 14 : 1);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
    }
    expect(s.erledigt, greaterThan(0));
  });

  testWidgets('Nur mit Tipps kommt man auch durch', (t) async {
    await zeigeHandgriff(t, herauslockenSzene, groesse: const Size(390, 844));
    final s = (t.state(find.byType(Herauslocken)) as dynamic).spiel as HerauslockSpiel;
    for (var i = 0; i < 300 && !s.fertig; i++) {
      await t.tap(find.text('Tipp'), warnIfMissed: false);
      await warte(t, 5);
    }
    expect(s.fertig, isTrue);
  });
}
