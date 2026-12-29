import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/milchglas.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/milchglas.dart';
import 'package:mordakte/handgriffe/milchglas_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  MilchglasSpiel neu() => MilchglasSpiel(milchglasSzene);

  /// Lässt die Uhr laufen und merkt sich, was dabei geschieht.
  List<Glasding> laufe(MilchglasSpiel s, double sekunden) => [for (var t = 0.0; t < sekunden; t += 0.05) ?s.schritt(0.05)];

  /// Alle antippen, bis nur noch einer dasteht.
  void leere(MilchglasSpiel s) {
    for (var i = 0; s.phase == Glasphase.gedraenge && i < 20; i++) {
      final x = s.leute.firstWhere((x) => !x.weg && !x.geht);
      s
        ..fass(x, x.x)
        ..lass(kurz: true);
      laufe(s, 1.6);
    }
  }

  void wische(MilchglasSpiel s) {
    for (var y = 0.0; y <= 1 && s.phase == Glasphase.wischen; y += 0.1) {
      for (var x = 0.0; x <= 1 && s.phase == Glasphase.wischen; x += 0.1) {
        s.wisch(x, y, 0.13, 0.1);
      }
    }
  }

  group('Regeln', () {
    test('wer angefasst wird, ruft einmal; ein Stück geschoben kommt er zurück', () {
      final s = neu(), a = s.leute.first;
      expect(s.fass(a, a.x), Glasding.ruft);
      s.zieh(a.x + 0.1);
      expect(s.lass(), isNull);
      laufe(s, 1);
      expect(a.x, closeTo(a.platz, 0.01));
      expect(s.fass(a, a.x), isNull, reason: 'Gerufen hat er schon.');
      s.zieh(a.x - 0.3);
      expect(s.lass(), Glasding.geht);
      laufe(s, 1.6);
      expect(a.weg, isTrue);
      expect(s.gegangen, 1);
    });

    test('wer gemeint ist, geht nicht', () {
      final s = neu();
      expect(s.fass(s.bleibt, 0.5), isNull);
      s.zieh(0.9);
      expect(s.lass(), Glasding.bleibt);
      laufe(s, 1);
      expect(s.bleibt.x, closeTo(0.5, 0.01));
      expect(s.fehler, 1);
    });

    test('Milo schaut noch einmal herein, dann ist die Scheibe beschlagen', () {
      final s = neu(), milo = s.leute.last;
      final alles = <Glasding>[];
      for (final x in s.leute.reversed) {
        s
          ..fass(x, x.x)
          ..lass(kurz: true);
        alles.addAll(laufe(s, 1.6));
      }
      expect(alles, [Glasding.wieder]);
      expect(milo.weg, isFalse);
      s
        ..fass(milo, milo.x)
        ..lass(kurz: true);
      expect(laufe(s, 1.6), [Glasding.allein]);
      expect(s.phase, Glasphase.wischen);
    });

    test('erst wischen, dann sehen, dann flüstern', () {
      final s = neu();
      leere(s);
      expect(s.wisch(0.5, 0.5, 0.13, 0.1), isNull);
      wische(s);
      expect(s.phase, Glasphase.fluestern);
      expect(s.fluestere(1), isNull, reason: 'Noch sieht man, wie es damals war.');
      expect(laufe(s, MilchglasSpiel.damals + 0.2), [Glasding.heute]);
      expect(s.fluestere(0), Glasding.falsch);
      expect(s.fluestere(0), isNull);
      expect(s.fluestere(1), Glasding.richtig);
      expect(s.fertig, isFalse);
      expect(laufe(s, MilchglasSpiel.stille + 0.2), [Glasding.fertig]);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 2);
    });

    test('allein mit Tipps kommt man auch ans Ziel', () {
      final s = neu();
      for (var i = 0; !s.geschafft && i < 60; i++) {
        s.tipp();
        laufe(s, 1.6);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('Tablet', Size(810, 1080)), ('PC', Size(1366, 768))]) {
    testWidgets('$name: schieben, wischen, flüstern', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, milchglasSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Milchglas)) as dynamic, s = z.spiel as MilchglasSpiel, p = z.plan as Glasplan, u = z.einheit as double;
      final r = p.scheibe;
      for (var i = 0; s.phase == Glasphase.gedraenge && i < 8; i++) {
        final x = s.leute.firstWhere((x) => !x.weg && !x.geht), o = p.fuss(x.x) - Offset(0, r.height * 0.3);
        if (i.isEven) {
          await t.tapAt(o * u);
        } else {
          await t.timedDragFrom(o * u, Offset(r.width * (x.x < 0.5 ? -0.5 : 0.5) * u, 0), const Duration(milliseconds: 300));
        }
        await warte(t, 16);
      }
      expect(s.phase, Glasphase.wischen);
      expect(find.text('Jetzt steht nur noch eine da.'), findsOneWidget);
      final g = await t.startGesture(r.topLeft * u);
      for (var i = 0; i <= 80 && s.phase == Glasphase.wischen; i++) {
        final v = i / 8, hin = (v % 2 - 1).abs();
        await g.moveTo(Offset(r.right - r.width * hin, r.top + r.height * v / 10) * u);
        await t.pump(const Duration(milliseconds: 20));
      }
      await g.up();
      expect(s.phase, Glasphase.fluestern);
      await warte(t, 100);
      expect(s.heute, isTrue);
      // Ein falscher Zettel, dann einer daneben fallen gelassen, dann der richtige.
      await t.dragFrom(p.zettel(0).center * u, (p.ohr - p.zettel(0).center) * u);
      await warte(t, 4);
      expect(s.zerknuellt, [true, false, false]);
      await t.dragFrom(p.zettel(1).center * u, Offset(0, 4 * u));
      await warte(t, 10);
      expect(s.geschafft, isFalse);
      await t.dragFrom(p.zettel(1).center * u, (p.ohr - p.zettel(1).center) * u);
      await warte(t, 80);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('milchglas-fertig')));
      await warte(t, 2);
      expect(ergebnis?.geschafft, isTrue);
    });
  }
}
