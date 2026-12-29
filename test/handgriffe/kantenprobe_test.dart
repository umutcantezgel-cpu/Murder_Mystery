import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kantenprobe.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kantenprobe.dart';
import 'package:mordakte/handgriffe/kantenprobe_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  void laufe(KantenSpiel s, [double sekunden = 2]) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, (_) {});
    }
  }

  Kantending? trenne(KantenSpiel s, Kantenart w) {
    expect(s.nimm(w), isTrue);
    laufe(s, 1);
    Kantending? was;
    for (var x = 0.02; x <= 1.02; x += 0.02) {
      was = s.fahre(x, 0) ?? was;
    }
    laufe(s, 1);
    return was;
  }

  group('Regeln', () {
    test('je zwei Werkzeuge lassen sich auseinanderhalten', () {
      for (final a in Kantenart.values) {
        for (final b in Kantenart.values) {
          if (a == b) continue;
          final u = KantenSpiel.unterschied(a, b), zurueck = KantenSpiel.unterschied(b, a);
          expect(u, isNot(zurueck), reason: '${a.name} ${b.name}');
          switch (u) {
            case Kantenunterschied.hopser:
              expect(b.hopser, isTrue);
            case Kantenunterschied.keinHopser:
              expect(a.hopser, isTrue, reason: '${a.name} ${b.name}');
            case Kantenunterschied.falte:
              expect(b.falte, isTrue);
            case Kantenunterschied.zuGlatt:
              expect(a.pelz, greaterThan(b.pelz));
            case _:
              break;
          }
        }
      }
    });

    test('jede Kante bleibt nahe an der Linie, und gerade heißt gerade', () {
      for (final a in Kantenart.values) {
        final f = Kantenform(a, 3), w = [for (var x = 0.0; x <= 60; x += 0.1) f.tiefe(x)];
        expect(w.every((y) => y.isFinite && y.abs() < 2.8), isTrue, reason: a.name);
        if (a.gerade && !a.zaehne) expect(w.every((y) => y.abs() < 0.62), isTrue, reason: a.name);
        if (!a.gerade && a != Kantenart.wasser) expect(w.any((y) => y.abs() > 0.9), isTrue, reason: a.name);
      }
      expect(Kantenform(Kantenart.schere, 3).schnitte.length, greaterThan(3));
    });

    test('erst eine Probe, dann der Vergleich, und falsch sagt warum', () {
      final s = KantenSpiel(kantenprobeSzene);
      expect(s.fahre(0.1, 0), isNull, reason: 'Ohne Werkzeug passiert nichts.');
      expect(s.lege(Kantenart.schere), Kantending.ohneProbe);
      expect(trenne(s, Kantenart.hand), Kantending.probe);
      expect(s.lege(Kantenart.hand), Kantending.anders);
      expect(KantenSpiel.unterschied(s.jetzt!.art, Kantenart.hand), Kantenunterschied.zuPelzig);
      expect(s.nimm(Kantenart.schere), isFalse, reason: 'Solange die Probe unter der Lupe liegt.');
      laufe(s);
      expect(s.daneben, isNull);
      trenne(s, Kantenart.schere);
      expect(s.lege(Kantenart.schere), Kantending.passt);
      expect(s.gezeigt.art, Kantenart.schere);
      laufe(s);
      expect(s.gezeigt.art, Kantenart.lineal);
      expect(s.fehler, 1);
    });

    test('es geht nur weiter, wo das Papier noch zusammenhängt', () {
      final s = KantenSpiel(kantenprobeSzene)..nimm(Kantenart.hand);
      expect(s.fahre(0.8, 0), isNull);
      expect(s.fort, 0);
      s.fahre(0.2, 2);
      expect(s.fort, 0.2);
      s.fahre(0.1, 2);
      expect(s.fort, 0.2, reason: 'Zurück geht nichts mehr zusammen.');
      s.nimm(Kantenart.schere);
      expect(s.fort, 0);
    });

    test('zum Schluss noch einmal dasselbe, Zettel für Zettel', () {
      final s = KantenSpiel(kantenprobeSzene);
      trenne(s, Kantenart.schere);
      s.lege(Kantenart.schere);
      laufe(s);
      trenne(s, Kantenart.lineal);
      expect(s.lege(Kantenart.lineal), Kantending.alle);
      expect(s.wiederholt, isTrue);
      laufe(s);
      expect(s.nimm(Kantenart.schere), isFalse);
      expect(trenne(s, Kantenart.lineal), Kantending.zettel);
      expect(trenne(s, Kantenart.lineal), Kantending.letzter);
      laufe(s, 3);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('nur mit Tipps', () {
      final s = KantenSpiel(kantenprobeSzene);
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
        laufe(s);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, lessThan(3));
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, kantenprobeSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Kantenprobe)) as dynamic, s = z.spiel as KantenSpiel, plan = z.plan as Kantenplan, u = z.einheit as double;
      for (final (i, f) in plan.faecher.indexed) {
        expect(f.right <= plan.g.width && f.bottom <= plan.g.height, isTrue);
        expect(math.min(f.width, f.height) * u, greaterThan(44), reason: 'Fach $i ist groß genug für einen Finger.');
        expect(plan.karte(i).contains(plan.geraet(i)), isFalse);
      }
      Future<void> zieh(Kantenart w) async {
        final i = s.werkzeuge.indexOf(w), g = await t.startGesture(plan.geraet(i) * u);
        await t.pump(const Duration(milliseconds: 20));
        await g.moveTo((plan.punkt(0) - const Offset(1, 0)) * u);
        for (var x = 0.0; x < 1.06; x += 0.05) {
          await g.moveTo(plan.punkt(x) * u);
          await t.pump(const Duration(milliseconds: 16));
        }
        await g.up();
        await warte(t, 24);
        expect(s.proben, contains(w));
      }

      await zieh(Kantenart.lineal);
      await zieh(Kantenart.schere);
      // Die Probe selbst unter die Lupe ziehen.
      final g = await t.startGesture(plan.karte(s.werkzeuge.indexOf(Kantenart.schere)).center * u);
      for (var i = 1; i <= 6; i++) {
        await g.moveTo(Offset.lerp(plan.karte(s.werkzeuge.indexOf(Kantenart.schere)).center, plan.neues.center, i / 6)! * u);
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      expect(s.kanten[0].erkannt, isTrue);
      await warte(t, 40);
      await t.tapAt(plan.karte(s.werkzeuge.indexOf(Kantenart.lineal)).center * u);
      expect(s.wiederholt, isTrue);
      await warte(t, 40);
      for (var i = 0; i < 2; i++) {
        await t.dragFrom(plan.punkt(0) * u, Offset(plan.blatt.width * 1.05 * u, 0));
        await warte(t, 30);
        expect(s.gemacht, i + 1);
      }
      await warte(t, 60);
      await t.tap(find.byKey(const Key('kantenprobe-fertig')));
      await warte(t, 4);
      expect(ergebnis?.geschafft, isTrue);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('mit den Tasten, das Papier trennt sich beim Halten', (t) async {
    await zeigeHandgriff(t, kantenprobeSzene, groesse: const Size(1280, 800));
    final s = (t.state(find.byType(Kantenprobe)) as dynamic).spiel as KantenSpiel, plan = (t.state(find.byType(Kantenprobe)) as dynamic).plan as Kantenplan;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(s.werkzeug, s.werkzeuge.first);
    expect(plan.hoch, isFalse);
    final maus = await t.createGesture(kind: PointerDeviceKind.mouse);
    await maus.addPointer(location: Offset.zero);
    await warte(t, 2);
    expect(t.takeException(), isNull);
  });
}
