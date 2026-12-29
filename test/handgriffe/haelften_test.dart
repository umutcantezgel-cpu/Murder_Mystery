import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/haelften.dart';
import 'package:mordakte/handgriffe/haelften.dart';
import 'package:mordakte/handgriffe/haelften_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <(Haelftending, int)>[];
  void warten(HaelftenSpiel s, double sekunden) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, (d, z) => gehoert.add((d, z)));
    }
  }

  group('Regeln', () {
    setUp(gehoert.clear);

    test('auf dem Papier stehen weder Anführungszeichen noch Pünktchen', () {
      expect(Satzpaar.blank('„Geh nicht an Bord …“'), 'Geh nicht an Bord');
      expect(Satzpaar.blank('“… except the violin.”'), 'except the violin.');
      expect(Satzpaar.blank('Karten spielen.'), 'Karten spielen.');
      final s = HaelftenSpiel(haelftenSzene)..lege(1, 0);
      expect(s.satz(0), 'Ich komme nicht von der Heizung.');
    });

    test('keine Hälfte liegt am Anfang neben ihrer eigenen', () {
      for (var saat = 0; saat < 200; saat++) {
        final s = HaelftenSpiel({...haelftenSzene, 'saat': saat});
        expect({...s.stapel}.length, 4);
        for (var i = 0; i < 4; i++) {
          expect(s.stapel[i], isNot(i), reason: '$saat');
        }
      }
    });

    test('das Licht zeigt, was stimmt, und nur das bleibt liegen', () {
      final s = HaelftenSpiel(haelftenSzene);
      expect(s.leuchte(), isNull);
      expect(s.lege(0, 0), Haelftending.gelegt);
      expect(s.lege(2, 1), Haelftending.gelegt);
      expect(s.lege(3, 1), Haelftending.getauscht, reason: 'Die alte liegt wieder auf dem Tisch.');
      expect(s.zeileVon(2), isNull);
      expect(s.nimm(3), Haelftending.abgelegt);
      s
        ..lege(2, 1)
        ..lege(1, 2);
      expect(s.lege(3, 3), Haelftending.vollstaendig);
      expect(s.leuchte(), Haelftending.licht);
      expect(s.lege(1, 1), isNull);
      warten(s, 6);
      expect(gehoert, [(Haelftending.naht, 0), (Haelftending.spalt, 1), (Haelftending.spalt, 2), (Haelftending.naht, 3), (Haelftending.zurueck, 0)]);
      expect(s.an, [0, null, null, 3]);
      expect(s.fest, [true, false, false, true]);
      expect(s.nimm(0), isNull);
      s
        ..lege(2, 1)
        ..lege(1, 2)
        // Zwei, die schon liegen, tauschen.
        ..lege(1, 1);
      expect(s.an, [0, 1, 2, 3]);
      expect(s.leuchte(), Haelftending.licht);
      warten(s, 9);
      expect(s.fertig, isTrue);
      expect(gehoert.last.$1, Haelftending.fertig);
      expect(s.ergebnis.guete, 3);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = HaelftenSpiel(haelftenSzene)..lege(3, 0);
      for (var i = 0; i < 20 && !s.geschafft; i++) {
        s.tipp();
        warten(s, 5);
      }
      expect(s.geschafft, isTrue);
      expect(gehoert.any((x) => x.$1 == Haelftending.spalt), isFalse);
    });

    test('wo die Schnitte nicht passen, bleibt ein Keil, sonst nichts', () {
      final p = Haelftenplan(const Rect.fromLTWH(0, 16, 57, 100), const Size(57, 123.5), 6);
      for (var z = 0; z < 6; z++) {
        final l = p.haelfte(z, links: true).shift(p.links(z));
        for (var r = 0; r < 6; r++) {
          final q = p.haelfte(r, links: false).shift(p.rechts(z, r)), y = p.y(z);
          expect(p.keil(z, r), z == r ? 0 : greaterThan(0.1));
          // Nirgends liegt eine Hälfte auf der anderen, außer am Zacken.
          for (var j = -9; j < 1; j++) {
            for (var x = -4.0; x < 6; x += 0.11) {
              final o = Offset(p.kasten.center.dx + x, y + p.hoehe * j / 20);
              expect(l.contains(o) && q.contains(o), isFalse, reason: '$z $r $o');
            }
          }
        }
        expect(p.kasten.contains(p.rechts(z, (z + 1) % 6) + Offset(p.breit / 2, 0)), isTrue);
      }
      expect(p.klein, greaterThan(0.8));
      expect(p.ablage.bottom, lessThan(95));
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, haelftenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Haelften)) as dynamic, s = z.spiel as HaelftenSpiel, p = z.plan as Haelftenplan, u = z.einheit as double;
      Offset wo(int r) => p.lose[s.stapel.indexOf(r)];
      expect(find.text('Vier Blätter liegen da.'), findsOneWidget);
      expect(p.kasten.overlaps(p.ablage), isFalse);
      Future<void> zieh(Offset von, Offset nach) async {
        final g = await t.startGesture(von * u);
        for (var j = 1; j <= 5; j++) {
          await g.moveTo(Offset.lerp(von, nach, j / 5)! * u);
          await warte(t, 1);
        }
        await g.up();
        await warte(t, 12);
      }

      await zieh(wo(1), p.rechts(0, 0));
      expect(find.text('„Ich komme nicht von der Heizung.“'), findsOneWidget);
      // Noch einmal: Die beiden tauschen, und danach geht es auch nur mit Tippen.
      await zieh(wo(0), p.rechts(1, 1));
      await zieh(p.rechts(1, 0), p.rechts(0, 0));
      expect(s.an.take(2), [0, 1]);
      await t.tapAt(wo(3) * u);
      await warte(t, 3);
      expect(find.text('„… wenig hier.“'), findsOneWidget);
      await t.tapAt(p.links(2) * u);
      await warte(t, 12);
      await zieh(wo(2), p.rechts(3, 3));
      expect(s.alleDran, isTrue);
      await warte(t, 20);
      await t.tapAt((p.kette + Offset(0, p.kettenlaenge)) * u);
      for (var i = 0; i < 400 && (s.phase != Haelftenphase.legen || s.stimmt == 0); i++) {
        await warte(t, 1);
      }
      await warte(t, 2);
      expect(find.text('Da stolpert etwas.'), findsOneWidget);
      expect(s.fest, [true, true, false, false]);
      await warte(t, 20);
      await zieh(wo(2), p.rechts(2, 2));
      await zieh(wo(3), p.rechts(3, 3));
      await warte(t, 20);
      final griff = p.kette + Offset(0, p.kettenlaenge);
      await zieh(griff, griff + Offset(0, 6 * p.k));
      for (var i = 0; i < 400 && !s.fertig; i++) {
        await warte(t, 1);
      }
      await warte(t, 3);
      expect(find.text('So war es gemeint.'), findsOneWidget);
      await t.tap(find.byKey(const Key('haelften-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
