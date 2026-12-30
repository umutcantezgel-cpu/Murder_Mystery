import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/zuruf.dart';
import 'package:mordakte/handgriffe/zuruf_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  ZurufSpiel neu() => ZurufSpiel(zurufSzene);
  List<Zurufereignis> lauf(ZurufSpiel s, double sekunden) => [
    for (var i = 0; i < sekunden / 0.02; i++)
      for (final (w, _) in s.schritt(0.02)) w,
  ];
  void bis(ZurufSpiel s, {required bool wind}) {
    for (var i = 0; i < 2000 && s.stuermt != wind; i++) {
      s.schritt(0.02);
    }
  }

  /// Ruft [i] mit voller Lunge, in den Wind oder in die Stille.
  List<Zurufereignis> ruf(ZurufSpiel s, int i, {bool wind = false}) {
    s
      ..waehle(i)
      ..atme();
    lauf(s, 1.1);
    bis(s, wind: wind);
    s.rufeHinueber();
    return lauf(s, 3);
  }

  group('Regeln', () {
    test('nur ohne E und I kommt ein Wort hinüber', () {
      final s = neu();
      expect([for (final r in s.rufe) for (final w in r.worte) if (w.verliert == 0) w.id], ['graf', 'saal']);
      final was = ruf(s, 1);
      expect(was, contains(Zurufereignis.verstanden));
      expect(was, isNot(contains(Zurufereignis.platsch)));
      s.weiter();
      expect((s.stand, s.wahl, s.fehler), (1, null, 0));
    });

    test('jeder Buchstabe, der nicht trägt, platscht, und das Wort ist verbraucht', () {
      final s = neu();
      final was = ruf(s, 0);
      expect(was.where((w) => w == Zurufereignis.platsch), hasLength(4));
      expect(was, contains(Zurufereignis.falsch));
      s.weiter();
      expect((s.stand, s.wahl), (0, null));
      expect(s.vergeblich, {0});
      s.waehle(0);
      expect(s.wahl, null);
    });

    test('in den Wind gerufen ist nichts verloren', () {
      final s = neu();
      expect(ruf(s, 1, wind: true), contains(Zurufereignis.verweht));
      s.weiter();
      expect((s.stand, s.wahl), (0, 1));
      expect(s.vergeblich, isEmpty);
    });

    test('mit halber Luft kommt gar nichts an', () {
      final s = neu();
      s
        ..waehle(1)
        ..atme();
      lauf(s, 0.4);
      s.rufeHinueber();
      expect(lauf(s, 3), contains(Zurufereignis.leise));
      s.weiter();
      expect(s.stand, 0);
      expect(s.vergeblich, isEmpty);
    });

    test('ohne Wort holt niemand Luft, und ewig hält sie keiner an', () {
      final s = neu()..atme();
      expect(s.phase, Zurufphase.waehlen);
      s
        ..waehle(1)
        ..atme();
      expect(lauf(s, 7), contains(Zurufereignis.ausgeatmet));
      expect(s.phase, Zurufphase.waehlen);
    });

    test('jede Runde hat eine Pause, die lang genug ist', () {
      for (final wind in const [0.4, 0.55, 0.68]) {
        for (final saat in const [1, 7, 23]) {
          final s = ZurufSpiel({...zurufSzene, 'wind': wind, 'saat': saat});
          var still = 0.0, laengste = 0.0;
          for (var i = 0; i < 5000; i++) {
            s.schritt(0.02);
            still = s.stuermt ? 0 : still + 0.02;
            if (still > laengste) laengste = still;
          }
          expect(laengste, greaterThan(1.1), reason: '$wind $saat');
        }
      }
    });

    test('mit Tipps bleibt nur das richtige Wort', () {
      final s = neu();
      while (!s.geschafft) {
        s
          ..tipp()
          ..tipp();
        ruf(s, s.wahl!);
        s.weiter();
      }
      lauf(s, 2);
      expect((s.fertig, s.fehler, s.ergebnis.guete), (true, 0, 1));
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('PC', Size(1280, 720))]) {
    testWidgets('$name: alles hinüberrufen mit dem Finger', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, zurufSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(ZurufSzene)) as dynamic;
      final spiel = z.spiel as ZurufSpiel;
      for (var r = 0; r < 2; r++) {
        final i = spiel.ruf.worte.indexWhere((w) => w.richtig), u = z.einheit as double;
        final g = await t.startGesture((z.zettel as List<Rect>)[i].center * u);
        for (var k = 0; k < 900 && (spiel.luft < 1 || spiel.stuermt); k++) {
          await t.pump(const Duration(milliseconds: 20));
        }
        await g.up();
        for (var k = 0; k < 160; k++) {
          await t.pump(const Duration(milliseconds: 20));
        }
        expect(spiel.verstanden, isTrue);
        await t.tapAt((z.mund as Offset) * u);
        await t.pump(const Duration(milliseconds: 200));
        expect(spiel.stand, r + 1);
      }
      for (var k = 0; k < 90; k++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.tap(find.byKey(const Key('zuruf-fertig')));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Weiter').last);
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('mit Pfeiltasten und Leertaste', (t) async {
    await zeigeHandgriff(t, zurufSzene, groesse: const Size(1280, 720));
    final spiel = (t.state(find.byType(ZurufSzene)) as dynamic).spiel as ZurufSpiel;
    for (var r = 0; r < 2; r++) {
      for (var k = 0; k < 6 && !(spiel.wort?.richtig ?? false); k++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      }
      await t.sendKeyDownEvent(LogicalKeyboardKey.space);
      for (var k = 0; k < 900 && (spiel.luft < 1 || spiel.stuermt); k++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.sendKeyUpEvent(LogicalKeyboardKey.space);
      for (var k = 0; k < 160; k++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      expect(spiel.stand, r + 1);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
