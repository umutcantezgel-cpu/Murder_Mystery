import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/tuchprobe.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/tuchprobe.dart';
import 'package:mordakte/handgriffe/tuchprobe_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Tuchding>[];
  setUp(gehoert.clear);

  /// Zieht die vordere Kante [weit] Einheiten nach rechts, so schnell wie [tempo].
  void zieh(TuchSpiel s, double weit, {double tempo = 16}) {
    final von = s.vorn;
    for (var x = 0.0; x < weit; x += tempo * 0.02) {
      s
        ..ziehe(von + Offset(x, 0))
        ..schritt(0.02, gehoert.add);
    }
    for (var i = 0; i < 40; i++) {
      s.schritt(0.02, gehoert.add);
    }
  }

  TuchSpiel neu() => TuchSpiel(tuchprobeSzene)..hand = const Offset(27, 22);
  const ab = Offset(10, 22);

  group('Regeln', () {
    test('zu genau einem Tuch passen alle Zettel', () {
      final s = neu();
      expect(s.gesucht.art, Tuchart.stola);
      expect(s.da, isNull);
      zieh(s, 20);
      expect(gehoert, isEmpty, reason: 'Ohne Tuch gibt es nichts zu spüren.');
    });

    test('je zwei Tücher fühlen sich verschieden an', () {
      for (final a in Tuchart.values) {
        for (final b in Tuchart.values) {
          if (a.index < b.index) expect(Tuchgefuehl.values.every((g) => a.wie(g) == b.wie(g)), isFalse, reason: '${a.name} ${b.name}');
        }
      }
    });

    test('langsam gezogen spürt die Hand alles, der Reihe nach', () {
      for (final t in Tuchart.values) {
        gehoert.clear();
        final s = TuchSpiel({
          ...tuchprobeSzene,
          'tuecher': [
            {'art': t.name, 'name': 'x'},
            {'art': t == Tuchart.stola ? 'boa' : 'stola', 'name': 'y'},
          ],
        })..hand = const Offset(27, 22);
        expect(s.nimm(0, ab), Tuchding.nimmt);
        final reihe = <Tuchgefuehl>[];
        final von = s.vorn;
        for (var x = 0.0; x < 44; x += 0.3) {
          s
            ..ziehe(von + Offset(x, 0))
            ..schritt(0.02, (d) => d == Tuchding.gespuert ? reihe.add(s.zuletzt!) : null);
        }
        expect(reihe, Tuchgefuehl.values, reason: t.name);
        expect(s.geschafft, t == Tuchart.stola);
      }
    });

    test('zu schnell ist nur Wind', () {
      final s = neu()..nimm(3, ab);
      zieh(s, 44, tempo: 90);
      expect(gehoert, contains(Tuchding.zuSchnell));
      expect(s.geschafft, isFalse);
      // Dasselbe Tuch noch einmal hinlegen geht immer.
      expect(s.nimm(3, ab), Tuchding.nimmt);
      zieh(s, 44);
      expect(gehoert, contains(Tuchding.gefunden));
      expect(s.ergebnis.guete, 3);
    });

    test('das falsche verrät sich, wenn es ganz vorbei ist', () {
      final s = neu()..nimm(0, ab);
      zieh(s, 24);
      expect(gehoert, isNot(contains(Tuchding.ganz)));
      expect(s.stand(s.da!, s.saetze[3]), isNull);
      zieh(s, 20);
      expect(gehoert, contains(Tuchding.ganz));
      expect(s.stand(s.da!, s.saetze[3]), isFalse);
      expect(s.stand(s.da!, s.saetze[1]), isTrue);
    });

    test('kein Faden reißt', () {
      final s = neu()..nimm(2, ab);
      for (var i = 0; i < 300; i++) {
        s
          ..ziehe(Offset(27 + 20 * (i % 60 - 30) / 30, 20 + 12 * (i % 37 - 18) / 18))
          ..schritt(0.02, gehoert.add);
      }
      for (final f in s.faeden) {
        for (var g = 1; g < f.length; g++) {
          expect((f[g] - f[g - 1]).distance, lessThan(TuchSpiel.glied * 2.2));
          expect(f[g].isFinite, isTrue);
        }
      }
    });

    test('nur mit Tipps', () {
      final s = neu();
      for (var i = 0; i < 6 && !s.geschafft; i++) {
        s.tipp(ab);
        for (var j = 0; j < 100; j++) {
          s.schritt(0.05, gehoert.add);
        }
      }
      expect(s.geschafft, isTrue);
      expect(s.fertig, isTrue);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, tuchprobeSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Tuchprobe)) as dynamic, s = z.spiel as TuchSpiel, plan = z.plan as Tuchplan, u = z.einheit as double;
      for (final f in plan.faecher) {
        expect(f.width * u, greaterThan(40));
        expect(f.bottom <= plan.g.height, isTrue);
      }
      expect(plan.tisch.bottom <= plan.g.height, isTrue);
      Future<void> zieh(TestGesture g, Offset von, double weit) async {
        for (var x = 0.0; x <= weit; x += 0.6) {
          await g.moveTo(von + Offset(x, 0) * plan.k * u);
          await t.pump(const Duration(milliseconds: 34));
        }
      }

      // Antippen legt das Tuch hin, dann zieht man irgendwo auf dem Tisch.
      await t.tapAt(plan.faecher[0].center * u);
      await warte(t, 12);
      expect(s.da!.nr, 0);
      final von = plan.welt(plan.anfang + const Offset(2, 4)) * u, g = await t.startGesture(von);
      await zieh(g, von, 45);
      await g.up();
      await warte(t, 6);
      expect(find.text('Das kitzelt.'), findsOneWidget);
      // Aus dem Fach gezogen geht es auch, und zwischendurch darf man absetzen.
      final h = await t.startGesture(plan.faecher[3].center * u), hin = plan.welt(Offset(8, plan.tief * 0.8)) * u;
      await h.moveTo(Offset.lerp(plan.faecher[3].center * u, hin, 0.5)!);
      await h.moveTo(hin);
      await t.pump(const Duration(milliseconds: 34));
      expect(s.da!.nr, 3);
      await zieh(h, hin, 20);
      await h.up();
      final j = await t.startGesture(hin);
      await zieh(j, hin, 28);
      await j.up();
      await warte(t, 60);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('tuchprobe-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('mit den Tasten', (t) async {
    await zeigeHandgriff(t, tuchprobeSzene, groesse: const Size(1280, 800));
    final s = (t.state(find.byType(Tuchprobe)) as dynamic).spiel as TuchSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 10));
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 10);
    expect(s.da!.nr, 0);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 80);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(s.bekannt(s.da!), isTrue);
    expect(t.takeException(), isNull);
  });
}
