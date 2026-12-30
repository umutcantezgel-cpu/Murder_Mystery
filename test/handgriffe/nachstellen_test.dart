import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/nachstellen.dart';
import 'package:mordakte/handgriffe/nachstellen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

NachstellSpiel _neu([List<Map<String, Object?>>? leute]) => NachstellSpiel({if (leute == null) ...nachstellenSzene else 'gestaendnisse': leute});

Map<String, Object?> _person(String art) => {'art': art, 'name': art, 'sagt': 'Ich.', 'leise': 'Sacht.', 'laut': 'Fest.', 'grund': 'Nein.', 'ende': 'Schade.'};

/// Hält bis [kraft], lässt los und wartet, bis es ausgestanden ist.
List<Nachstellsagt> _versuch(NachstellSpiel s, double kraft) {
  final hoert = <Nachstellsagt>[];
  s.halte(hoert.add);
  while (s.kraft < kraft) {
    s.schritt(0.01, hoert.add);
  }
  s.lasse(hoert.add);
  while (s.lage == Nachstellage.wirkt) {
    s.schritt(0.02, hoert.add);
  }
  return hoert;
}

void _warte(NachstellSpiel s, double sekunden, [Nachstellmelder? melde]) {
  for (var t = 0.0; t < sekunden; t += 0.02) {
    s.schritt(0.02, melde ?? (_) {});
  }
}

void main() {
  group('Regeln', () {
    test('Der Gong weckt alle, auch ganz sacht', () {
      final s = _neu(), hoert = _versuch(s, 0.05);
      expect(hoert, containsAll([Nachstellsagt.wach, Nachstellsagt.sacht, Nachstellsagt.klar]));
      expect(hoert, isNot(contains(Nachstellsagt.faellt)));
      expect((s.leute.first.fertig, s.leute.first.wahr), (true, false));
    });

    test('Den Gong erst fest geschlagen, dann muss er noch einmal sacht sein', () {
      final s = _neu();
      expect(_versuch(s, 0.95), contains(Nachstellsagt.kraeftig));
      expect((s.lage, s.leute.first.fertig), (Nachstellage.bereit, false));
      _versuch(s, 0.1);
      expect(s.leute.first.fertig, isTrue);
    });

    test('Schreien zählt erst, wenn man es leise und laut gehört hat', () {
      final s = _neu()..waehle(4, (_) {});
      expect(_versuch(s, 0.2), isNot(contains(Nachstellsagt.wach)));
      expect(s.dran.fertig, isFalse);
      expect(_versuch(s, 0.9), contains(Nachstellsagt.wach));
      expect(s.leute[4].fertig, isTrue);
    });

    test('Bei der Uhr zählt, wie lange man hält, und sie läuft nicht zurück', () {
      final s = _neu()..waehle(2, (_) {});
      s.halte((_) {});
      _warte(s, 2);
      s.lasse((_) {});
      final weit = s.dran.weit;
      _warte(s, 1);
      expect(s.dran.weit, weit);
      s.halte((_) {});
      _warte(s, NachstellSpiel.dauer);
      expect(s.leute[2].fertig, isTrue);
    });

    test('Losgelassen rutschen die Kisten zurück', () {
      final s = _neu()..waehle(3, (_) {}), hoert = <Nachstellsagt>[];
      s.halte(hoert.add);
      _warte(s, 2.2, hoert.add);
      expect(hoert.where((h) => h == Nachstellsagt.kiste), hasLength(3));
      s.lasse(hoert.add);
      expect(hoert.last, Nachstellsagt.zurueck);
      _warte(s, 2);
      expect(s.dran.weit, 0);
      s.halte((_) {});
      _warte(s, NachstellSpiel.dauer + 0.1);
      expect(s.leute[3].fertig, isTrue);
    });

    test('Der Ball trifft nur dazwischen: zu sacht fällt nichts, zu fest wachen alle auf', () {
      final s = _neu([_person('ball'), _person('gong')]);
      expect(_versuch(s, 0.3), contains(Nachstellsagt.sacht));
      expect(_versuch(s, 0.95), containsAll([Nachstellsagt.wach, Nachstellsagt.faellt, Nachstellsagt.kraeftig]));
      expect(s.dran.fertig, isFalse);
      final gut = _versuch(s, 0.7);
      expect(gut, containsAll([Nachstellsagt.faellt, Nachstellsagt.wahr]));
      expect(gut, isNot(contains(Nachstellsagt.wach)));
      expect(s.leute.first.wahr, isTrue);
    });

    test('Danach ist die nächste Person dran, und wer fertig ist, kommt nicht wieder', () {
      final s = _neu();
      _versuch(s, 0.1);
      _warte(s, 3);
      expect((s.nr, s.lage), (1, Nachstellage.bereit));
      expect(s.waehle(0, (_) {}), isFalse);
      expect(s.waehle(3, (_) {}), isTrue);
    });

    test('Die Tipps allein führen zum Ziel', () {
      final s = _neu([_person('ball'), _person('schreien'), {..._person('kisten'), 'zahl': 5}, _person('teppich'), _person('pusten')]);
      var n = 0;
      for (var i = 0; i < 6000 && !s.fertig; i++) {
        if (s.lage == Nachstellage.bereit) {
          s.tipp((_) {});
          n++;
        }
        s.schritt(0.05, (_) {});
      }
      expect(s.fertig, isTrue);
      expect(n, lessThan(14));
      expect(s.ergebnis.guete, 1);
    });
  });

  group('Bedienung', () {
    for (final g in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
      testWidgets('Mit dem Finger, $g', (t) async {
        HandgriffErgebnis? e;
        await zeigeHandgriff(t, nachstellenSzene, groesse: g, onFertig: (x) => e = x);
        await warte(t, 4);
        final z = t.state(find.byType(Nachstellen)) as dynamic, s = z.spiel as NachstellSpiel, o = t.getTopLeft(find.byKey(const Key('nachstellen-flaeche'))), u = z.einheit as double;
        Offset an(Offset p) => o + p * u;
        // Mit der Gräfin anfangen.
        await t.tapAt(an((z.plan.zettel as List<Rect>)[4].center));
        await warte(t, 2);
        expect(s.nr, 4);
        for (var i = 0; i < 40 && !s.fertig; i++) {
          final a = s.dran.art, fest = a.dauert ? 9.0 : (s.dran.sahLeise || !a.leise ? 0.9 : 0.15), nr = s.nr;
          final f = await t.startGesture(an(z.plan.griff as Offset));
          for (var k = 0; k < 200 && s.lage == Nachstellage.haelt && s.kraft < fest; k++) {
            await warte(t, 1);
          }
          await f.up();
          for (var k = 0; k < 400 && (s.lage == Nachstellage.wirkt || s.lage == Nachstellage.klar); k++) {
            await warte(t, 1);
          }
          expect(s.fertig || s.lage == Nachstellage.bereit, isTrue, reason: '$nr');
        }
        expect(s.fertig, isTrue);
        await warte(t, 20);
        await t.tap(find.byKey(const Key('nachstellen-fertig')));
        await warte(t, 4);
        expect((e?.geschafft, e?.guete), (true, 3));
      });
    }

    testWidgets('Nur mit Tasten: halten und loslassen', (t) async {
      await zeigeHandgriff(t, nachstellenSzene);
      await warte(t, 4);
      final s = (t.state(find.byType(Nachstellen)) as dynamic).spiel as NachstellSpiel;
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await warte(t, 6);
      expect(s.lage, Nachstellage.haelt);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await warte(t, 1);
      expect(s.lage, Nachstellage.wirkt);
      await warte(t, 60);
      expect(s.leute.first.fertig, isTrue);
    });

    testWidgets('Ein Klick irgendwohin unterbricht die Hilfe nicht', (t) async {
      await zeigeHandgriff(t, nachstellenSzene);
      await warte(t, 4);
      final z = t.state(find.byType(Nachstellen)) as dynamic, s = z.spiel as NachstellSpiel, u = z.einheit as double, o = t.getTopLeft(find.byKey(const Key('nachstellen-flaeche')));
      s
        ..waehle(3, (_) {})
        ..tipp((_) {})
        ..tipp((_) {});
      await warte(t, 10);
      await t.tapAt(o + (z.plan.griff as Offset) * u);
      await warte(t, 90);
      expect(s.leute[3].fertig, isTrue);
    });
  });
}
