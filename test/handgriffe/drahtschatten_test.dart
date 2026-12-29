import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/drahtschatten.dart';
import 'package:mordakte/handgriffe/drahtmotive.dart';
import 'package:mordakte/handgriffe/drahtschatten.dart';
import 'package:mordakte/handgriffe/drahtschatten_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  test('jedes Motiv passt in den Lichtkreis und ist von der Seite ein Knäuel', () {
    for (final m in Drahtmotive.alle.keys) {
      final alle = [for (final z in Drahtmotive.knaeuel(m)) ...z];
      for (final p in alle) {
        expect(math.sqrt(p.x * p.x + p.y * p.y), lessThan(13.5), reason: m);
        expect(p.x.isFinite && p.y.isFinite && p.z.abs() < 12.5, isTrue, reason: m);
      }
      // Von der Seite liegt kaum etwas da, wo es von vorn liegt.
      final weg = [for (final p in alle) (Drahtmotive.dreh(p, 1.2, 0.5).x - p.x).abs() + (Drahtmotive.dreh(p, 1.2, 0.5).y - p.y).abs()];
      expect(weg.reduce((a, b) => a + b) / weg.length, greaterThan(4), reason: m);
      // Und gerade davor genau das Bild.
      expect(Drahtmotive.dreh(alle.first, 0, 0).x, alle.first.x);
    }
  });

  group('Regeln', () {
    DrahtschattenSpiel neu([Map<String, Object?> mehr = const {}]) => DrahtschattenSpiel({...drahtschattenSzene, ...mehr});

    Drahtding? warte(DrahtschattenSpiel s, double sekunden) {
      Drahtding? was;
      for (var i = 0; i < sekunden * 60; i++) {
        was = s.schritt(1 / 60) ?? was;
      }
      return was;
    }

    /// Dreht Knäuel [i] in kleinen Schritten, bis man es erkennt.
    Drahtding? loese(DrahtschattenSpiel s, int i) {
      s.nimm(i);
      for (var k = 0; k < 200; k++) {
        final (a, b) = s.rest(i);
        if (s.drehe(-a.clamp(-0.05, 0.05), -b.clamp(-0.05, 0.05)) case final was?) {
          s.los();
          return was;
        }
      }
      return null;
    }

    test('am Anfang ist jedes weit weg vom Bild', () {
      final s = neu();
      for (var i = 0; i < s.figuren.length; i++) {
        expect(s.weit(i), greaterThan(DrahtschattenSpiel.fang * 2));
      }
    });

    test('nah genug losgelassen, dreht sich der Draht das letzte Stück selbst, weit weg nicht', () {
      final s = neu();
      s.nimm(0);
      expect(warte(s, 3), isNull);
      s
        ..gier[0] = 0.2
        ..nick[0] = -0.1;
      expect(warte(s, 1.5), Drahtding.erkannt);
      expect(s.erkannt, [0]);
    });

    test('von hinten gilt es auch', () {
      final s = neu();
      s.nimm(1);
      s
        ..gier[1] = math.pi - 0.2
        ..nick[1] = 0;
      expect(warte(s, 1.5), Drahtding.erkannt);
    });

    test('alle erkannt, dann ordnen, und der Stempel sagt, was zu früh kommt', () {
      final s = neu();
      for (final i in const [3, 0, 2, 1]) {
        expect(loese(s, i), Drahtding.erkannt);
        warte(s, 3);
      }
      expect(s.blatt, [3, 0, 2, 1]);
      expect(s.ordnet, isTrue);
      expect(s.stempel(), Drahtding.falsch);
      expect(s.falsch, 3);
      s.ziehe(0, 3);
      expect(s.blatt, [0, 2, 1, 3]);
      expect(s.falsch, isNull);
      expect(s.stempel(), Drahtding.falsch);
      expect(s.falsch, 2);
      s.ziehe(1, 2);
      expect(s.stempel(), Drahtding.fertig);
      expect(s.ergebnis.guete, 2);
    });

    test('ohne Ordnen ist nach dem letzten Bild Schluss', () {
      final s = neu({'ordnen': false});
      Drahtding? was;
      for (var i = 0; i < s.figuren.length; i++) {
        loese(s, i);
        was = warte(s, 3);
      }
      expect(was, Drahtding.fertig);
      expect(s.ergebnis.guete, 3);
    });

    test('Tipps allein führen ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        warte(s, 3);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180))]) {
    testWidgets('$name: Knäuel nehmen, drehen, ordnen, stempeln', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, drahtschattenSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Drahtschatten)) as dynamic, spiel = zustand.spiel as DrahtschattenSpiel, plan = zustand.plan as Drahtplan, u = zustand.einheit as double;
      for (final (n, i) in [...spiel.tisch].indexed) {
        await t.tapAt(plan.knaeuel(n) * u);
        await warte(t, 2);
        expect(spiel.hand, i);
        final g = await t.startGesture(plan.licht * u);
        for (var k = 0; k < 60 && !spiel.erkannt.contains(i); k++) {
          final (a, b) = spiel.rest(i);
          await g.moveBy(Offset(-a.clamp(-0.1, 0.1) / 0.046, -b.clamp(-0.1, 0.1) / 0.046) * u);
          await t.pump(const Duration(milliseconds: 20));
        }
        await g.up();
        expect(spiel.erkannt, contains(i));
        if (i == 0) expect(find.text('Der Hammer.'), findsOneWidget);
        await warte(t, 60);
      }
      expect(spiel.ordnet, isTrue);
      await warte(t, 20);
      // Jede Zeile an ihren Platz ziehen, die letzte durch Antippen.
      for (var n = 0; n < spiel.blatt.length; n++) {
        final her = spiel.blatt.indexOf(n);
        if (her == n) continue;
        final von = plan.zeile(plan.gross, her).center * u, nach = plan.zeile(plan.gross, n).center * u;
        if (n == 2) {
          await t.tapAt(von);
          await warte(t, 3);
          await t.tapAt(nach);
        } else {
          final g = await t.startGesture(von);
          await warte(t, 1);
          await g.moveTo(Offset.lerp(von, nach, 0.5)!);
          await warte(t, 1);
          await g.moveTo(nach);
          await warte(t, 2);
          await g.up();
        }
        await warte(t, 4);
      }
      expect(spiel.blatt, [0, 1, 2, 3]);
      await t.tapAt((plan.stempel - const Offset(0, 5)) * u);
      await warte(t, 50);
      expect(spiel.geschafft, isTrue);
      await t.tap(find.byKey(const Key('drahtschatten-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('mit Tasten: nehmen, halten und mit den Pfeilen drehen', (t) async {
    await zeigeHandgriff(t, drahtschattenSzene, groesse: const Size(1440, 810));
    final spiel = (t.state(find.byType(Drahtschatten)) as dynamic).spiel as DrahtschattenSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await warte(t, 2);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(spiel.hand, isNotNull);
    final i = spiel.hand!, vorher = spiel.gier[i];
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 6);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(spiel.gier[i], isNot(closeTo(vorher, 0.05)));
    await warte(t, 60);
  });
}
