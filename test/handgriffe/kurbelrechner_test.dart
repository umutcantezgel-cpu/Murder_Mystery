import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kurbelrechner.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kurbelrechner.dart';
import 'package:mordakte/handgriffe/kurbelrechner_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Rechending>[];
  void warten(RechenSpiel s, double sekunden) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, gehoert.add);
    }
  }

  void kurble(RechenSpiel s, int richtung, [int mal = 1]) {
    for (var i = 0; i < mal; i++) {
      gehoert.add(s.kurble(richtung)!);
      warten(s, 1);
    }
  }

  group('Regeln', () {
    setUp(gehoert.clear);

    test('jede Umdrehung zählt dazu, rückwärts zieht sie ab, und der Schlitten macht aus eins zehn', () {
      final s = RechenSpiel(kurbelrechnerSzene)..stelleAlle(1234);
      expect(s.stell, [4, 3, 2, 1, 0]);
      kurble(s, 1, 3);
      expect((s.werk, s.zaehler), (3702, 3));
      expect(s.schiebe(5), Rechending.geschoben);
      expect(s.schlitten, 2);
      kurble(s, 1);
      expect((s.werk, s.zaehler), (127102, 103));
      s.schiebe(1);
      kurble(s, -1, 2);
      expect((s.werk, s.zaehler), (102422, 83));
      expect(s.loesche(), Rechending.leer);
      expect((s.werk, s.zaehler), (0, 0));
      expect(s.loesche(), isNull);
    });

    test('weniger als nichts kann sie nicht, und auch nicht mehr als sieben Stellen', () {
      final s = RechenSpiel(kurbelrechnerSzene)..stelleAlle(5);
      expect(s.kurble(-1), Rechending.klemmt);
      s.drehe(-0.4, gehoert.add);
      expect(gehoert, [Rechending.klemmt]);
      expect(s.kurbel, -0.09);
      s.lasse();
      warten(s, 1);
      expect(s.ruht, isTrue);
      s
        ..stelleAlle(99999)
        ..schiebe(2);
      kurble(s, 1);
      expect(s.kurble(1), Rechending.klemmt);
      expect(s.werk, 9999900);
    });

    test('eine halbe Umdrehung fällt zurück oder läuft von selbst herum', () {
      final s = RechenSpiel(kurbelrechnerSzene)..stelleAlle(7);
      s
        ..drehe(0.3, gehoert.add)
        ..lasse();
      expect(s.stelle(0, 3), isNull, reason: 'Solange sie nicht unten steht, ist alles verriegelt.');
      expect(s.schiebe(1), isNull);
      warten(s, 1);
      expect((s.werk, s.kurbel), (0, 0.0));
      s
        ..drehe(0.4, gehoert.add)
        ..drehe(0.2, gehoert.add)
        ..lasse();
      warten(s, 1);
      expect((s.werk, s.kurbel), (7, 0.0));
      // Schnell getippt wird nachgeholt.
      s
        ..kurble(1)
        ..kurble(1)
        ..kurble(1);
      warten(s, 4);
      expect(s.werk, 28);
    });

    test('drei stimmen, auf einer fehlen zwei Cent', () {
      final s = RechenSpiel(kurbelrechnerSzene);
      expect(s.liegt, isNull);
      expect(s.lege(0), Rechending.gelegt);
      s.stelleAlle(9000);
      kurble(s, 1, 4);
      expect(gehoert.last, Rechending.stimmt);
      expect((s.gerechnet, s.zaehler), (1, 0));
      expect(s.lege(0), isNull);
      s
        ..lege(2)
        ..stelleAlle(1202)
        ..schiebe(1);
      expect(s.werk, 0);
      kurble(s, 1);
      expect(s.darfLegen(1), isTrue);
      s.schiebe(0);
      kurble(s, 1);
      expect(gehoert.last, Rechending.fehlt);
      expect(s.werk, 13222);
      expect(s.darfLegen(1), isFalse, reason: 'Den mit dem Fehler gibt man nicht mehr aus der Hand.');
      s.stelleAlle(13220);
      kurble(s, -1);
      expect(gehoert.last, Rechending.ganz);
      expect((s.werk, s.geschafft), (2, true));
      warten(s, 3);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('die Flasche wird erst voll und dann mit jedem Tag leerer', () {
      final s = RechenSpiel(kurbelrechnerFlasche);
      expect(s.liegt, 0);
      s.stelleAlle(600);
      kurble(s, 1);
      expect(gehoert.last, Rechending.voll);
      s
        ..stelleAlle(3)
        ..schiebe(1);
      kurble(s, -1, 9);
      expect((s.werk, s.zaehler), (330, -90));
      kurble(s, -1);
      expect(gehoert.last, Rechending.ganz);
      expect(s.werk, 300);
    });

    test('nur mit Tipps kommt man durch, auch wenn schon Unsinn darin steht', () {
      for (final szene in [kurbelrechnerSzene, kurbelrechnerFlasche]) {
        final s = RechenSpiel(szene)..stelleAlle(77);
        kurble(s, 1, 2);
        var n = 0;
        for (; n < 40 && !s.geschafft; n++) {
          s.tipp();
          warten(s, 1);
        }
        expect(s.geschafft, isTrue, reason: '${szene['id']}');
        expect(n, lessThan(14));
      }
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, kurbelrechnerSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Kurbelrechner)) as dynamic, s = z.spiel as RechenSpiel, p = z.plan as Rechenplan, u = z.einheit as double;
      Offset m(Offset q) => p.welt(q) * u;
      expect(find.text('Irgendwo fehlen zwei Cent.'), findsOneWidget);
      for (final r in p.zettel) {
        expect(p.blaetter.inflate(0.1).contains(r.topLeft) && p.blaetter.inflate(0.1).contains(r.bottomRight), isTrue);
        expect(r.overlaps(p.o & const Size(52, 44) * p.k), isFalse);
      }
      Future<void> schiebe(int stelle, int ziffer) async {
        final g = await t.startGesture(m(Offset(Rechenplan.spalte(stelle), Rechenplan.schieber(s.stell[stelle].toDouble()))));
        await g.moveTo(m(Offset(Rechenplan.spalte(stelle), Rechenplan.schieber(ziffer.toDouble()))));
        await warte(t, 1);
        await g.up();
        await warte(t, 2);
        expect(s.stell[stelle], ziffer);
      }

      // Mit dem Finger im Kreis, einmal ganz herum.
      Future<void> kreis(int richtung) async {
        final g = await t.startGesture(m(Rechenplan.griff(0)));
        for (var j = 1; j <= 20; j++) {
          await g.moveTo(m(Rechenplan.griff(richtung * j / 19.5)));
          await warte(t, 1);
        }
        await g.up();
        await warte(t, 10);
      }

      // Den ersten Zettel antippen, den falschen dann bis vor die Maschine ziehen.
      await t.tapAt(p.zettel[0].center * u);
      await warte(t, 4);
      expect(s.liegt, 0);
      expect(find.text('Stell oben 90,00 ein und kurble 4 Mal.'), findsOneWidget);
      final g = await t.startGesture(p.zettel[2].center * u);
      await g.moveTo(m(const Offset(20, 10)));
      await warte(t, 2);
      await g.up();
      await warte(t, 4);
      expect(s.liegt, 2);

      await schiebe(3, 1);
      await schiebe(2, 2);
      await schiebe(0, 2);
      await kreis(1);
      expect((s.werk, s.zaehler), (1202, 1));
      expect(find.text('Schieb unten den Schlitten weiter. Dann zählt jede Umdrehung zehn.'), findsOneWidget);
      await t.tapAt(m(Rechenplan.vor(0)));
      await warte(t, 6);
      expect(s.schlitten, 1);
      await t.tapAt(m(Rechenplan.plus));
      await warte(t, 20);
      expect(s.werk, 13222);
      expect(find.text('Das ist mehr als bezahlt.'), findsOneWidget);

      // Den Schlitten zieht man auch einfach zurück. Dann das Bezahlte einstellen und rückwärts.
      final h = await t.startGesture(m(const Offset(33, 41)));
      await h.moveTo(m(const Offset(28, 41)));
      await warte(t, 2);
      await h.up();
      await warte(t, 6);
      expect(s.schlitten, 0);
      await t.tapAt(m(Rechenplan.leeren));
      await warte(t, 4);
      expect(s.wert, 0);
      await schiebe(4, 1);
      await schiebe(3, 3);
      await schiebe(2, 2);
      await t.tapAt(m(Offset(Rechenplan.spalte(1), 6)));
      await t.tapAt(m(Offset(Rechenplan.spalte(1), 6)));
      await warte(t, 2);
      expect(s.wert, 13220);
      await kreis(-1);
      expect(s.werk, 2);
      expect(find.text('Zwei Cent!'), findsOneWidget);
      await warte(t, 50);
      await t.tap(find.byKey(const Key('kurbelrechner-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('Wer den Knopf hält, kurbelt immer weiter, bis es stimmt', (t) async {
    await zeigeHandgriff(t, kurbelrechnerSzene, groesse: const Size(390, 844));
    final z = t.state(find.byType(Kurbelrechner)) as dynamic, s = z.spiel as RechenSpiel, p = z.plan as Rechenplan, u = z.einheit as double;
    s
      ..lege(3)
      ..stelleAlle(300);
    final g = await t.startGesture(p.welt(Rechenplan.plus) * u);
    await warte(t, 300);
    expect(s.fertigGerechnet(3), isTrue);
    expect(s.werk, 3600, reason: 'Ist der Zettel fertig, hört sie auf.');
    await g.up();
    await warte(t, 3);
  });
}
