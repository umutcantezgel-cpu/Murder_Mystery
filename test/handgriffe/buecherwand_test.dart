import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/buecherwand.dart';
import 'package:mordakte/handgriffe/buecherwand.dart';
import 'package:mordakte/handgriffe/buecherwand_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Wandding>[];
  void warten(WandSpiel s, double sekunden) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, gehoert.add);
    }
  }

  group('Regeln', () {
    setUp(gehoert.clear);

    test('jedes Fach ist voll, nichts steht auf etwas anderem, und alle mit Titel sind da', () {
      for (var saat = 0; saat < 60; saat++) {
        final s = WandSpiel({...buecherwandSzene, 'saat': saat});
        expect(s.baende.where((b) => b.titel.isNotEmpty).length, 9);
        expect([for (final z in s.ziele) z.titel], ['Unsere alten Wälder', 'Das Klavier von innen']);
        for (var f = 0; f < 4; f++) {
          for (var r = 0; r < s.reihen; r++) {
            final kanten = [
              for (final b in s.baende)
                if (b.feld == f && b.reihe == r) (b.links, b.links + b.breite),
              for (final d in s.dinge)
                if (d.feld == f && d.reihe == r) (d.x, d.x + d.breite),
            ]..sort((a, b) => a.$1.compareTo(b.$1));
            expect(kanten.first.$1, closeTo(f * WandSpiel.feldBreite + WandSpiel.rand, 0.01));
            expect(kanten.last.$2, lessThanOrEqualTo((f + 1) * WandSpiel.feldBreite - WandSpiel.rand + 0.01), reason: '$saat $f $r');
            for (var i = 1; i < kanten.length; i++) {
              expect(kanten[i].$1, closeTo(kanten[i - 1].$2, 0.01));
            }
          }
        }
      }
    });

    test('greifen kann man nur, was nah ist, sonst fährt die Leiter erst hin', () {
      final s = WandSpiel(buecherwandSzene), z = s.ziele.first;
      final fern = s.baende.firstWhere((b) => !s.nah(s.ort(b)) && b.titel.isNotEmpty && b != z);
      expect(s.zieh(fern), isNull);
      expect(s.raus, isNull);
      warten(s, 8);
      expect(gehoert, contains(Wandding.raus));
      expect(s.raus, fern);
      expect(s.steht, isTrue);
      // Wer weitergeht, stellt es zurück.
      gehoert.clear();
      s.gehe(Offset(fern.mitte > 50 ? 5 : 100, s.y));
      warten(s, 5);
      expect(gehoert, contains(Wandding.rein));
      expect(s.raus, isNull);
    });

    test('das richtige klemmt zweimal, und die Reihenfolge zählt', () {
      final s = WandSpiel(buecherwandSzene), erstes = s.ziele.first, zweites = s.ziele.last;
      s.gehe(s.neben(zweites));
      warten(s, 6);
      expect(s.zieh(zweites), Wandding.raus, reason: 'Nach dem zweiten hat noch niemand gefragt.');
      s.gehe(s.neben(erstes));
      warten(s, 6);
      expect([for (var i = 0; i < 3; i++) s.zieh(erstes)], [Wandding.klemmt, Wandding.klemmt, Wandding.gefunden]);
      expect(s.ziel, zweites);
      s.gehe(s.neben(zweites));
      warten(s, 6);
      expect([for (var i = 0; i < 3; i++) s.zieh(zweites)].last, Wandding.alle);
      warten(s, 4);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('die Leiter verdeckt nie, wonach man greift', () {
      for (var saat = 0; saat < 40; saat++) {
        final s = WandSpiel({...buecherwandSzene, 'saat': saat});
        for (final b in s.baende) {
          s
            ..raus = null
            ..gehe(s.neben(b));
          s.x = s.zielX;
          s.y = s.zielY;
          expect(s.nah(s.ort(b)), isTrue, reason: '$saat ${b.links} ${b.reihe}');
          expect((b.mitte - s.x).abs(), greaterThan(6));
        }
      }
    });

    test('nur mit Tipps kommt man durch', () {
      final s = WandSpiel(buecherwandSzene);
      var n = 0;
      for (; n < 30 && !s.geschafft; n++) {
        s.tipp();
        warten(s, 6);
      }
      expect(s.geschafft, isTrue);
      expect(n, lessThan(12));
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, buecherwandSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Buecherwand)) as dynamic, s = z.spiel as WandSpiel, p = z.plan as Buecherplan, u = z.einheit as double;
      Offset wo(Offset q) => p.flaeche(q, z.kamera as Offset) * u;
      expect(find.text('Eine Leiter, eine Laterne.'), findsOneWidget);
      expect(find.text('Such das Buch über Wälder.'), findsOneWidget);

      // Die Leiter mit dem Finger ein Stück nach links und hinauf.
      final vorher = Offset(s.x, s.y), g = await t.startGesture(Offset(groesse.width / 2, groesse.height / 2));
      for (var j = 1; j <= 6; j++) {
        await g.moveBy(Offset(-groesse.width / 30, -groesse.height / 40));
        await warte(t, 1);
      }
      await g.up();
      await warte(t, 40);
      expect(s.x, lessThan(vorher.dx - 4));
      expect(s.y, lessThan(vorher.dy - 4));

      // Hinfahren, indem man dorthin tippt, wo man hinwill. Dann dreimal ziehen.
      Future<void> hole(Band b) async {
        for (var i = 0; i < 12 && !s.nah(s.ort(b)); i++) {
          final sicht = p.sicht.deflate(6 * p.e), o = p.flaeche(s.neben(b), z.kamera as Offset);
          final wohin = Offset(o.dx.clamp(sicht.left, sicht.right), o.dy.clamp(sicht.top, sicht.bottom)), an = s.bei(p.wand(wohin, z.kamera as Offset));
          if (an == null || an == b) {
            await t.tapAt(wohin * u);
          } else {
            s.gehe(p.wand(wohin, z.kamera as Offset));
          }
          await warte(t, 60);
        }
        s.gehe(s.neben(b));
        await warte(t, 60);
        final zuvor = s.dran;
        await t.tapAt(wo(s.ort(b)));
        await warte(t, 6);
        expect(find.text('Es klemmt.'), findsOneWidget);
        // Ziehen geht auch.
        final h = await t.startGesture(wo(s.ort(b)));
        await h.moveBy(Offset(0, 6 * p.e * u));
        await warte(t, 1);
        await h.up();
        await warte(t, 6);
        await t.tapAt(wo(s.ort(b)));
        await warte(t, 6);
        expect(s.dran, isNot(zuvor));
      }

      await hole(s.ziele[0]);
      expect(find.text('Und jetzt das über Klaviere.'), findsOneWidget);
      await hole(s.ziele[1]);
      expect(find.text('Etwas segelt heraus.'), findsOneWidget);
      await warte(t, 80);
      await t.tap(find.byKey(const Key('buecherwand-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
