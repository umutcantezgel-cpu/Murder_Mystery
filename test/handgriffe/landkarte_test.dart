import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/landkarte.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/landkarte.dart';
import 'package:mordakte/handgriffe/landkarte_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  LandkarteSpiel neu() => LandkarteSpiel(landkarteSzene);

  /// Fährt bis ans Ende und sagt, was dabei geschah.
  List<Kartending> fahr(LandkarteSpiel s) {
    final aus = <Kartending>[], z = s.das(s.unterwegs!);
    s.fahr(z.weg.last);
    for (var i = 0; i < 400 && s.unterwegs != null; i++) {
      s.schritt(0.05, (was, _) => aus.add(was));
    }
    return aus;
  }

  group('Regeln', () {
    test('auf dem Schild steht nur, was man zum Lesen braucht', () {
      expect([for (final z in neu().zeichen) z.name], ['Eisenbahn', 'Wanderweg', 'Schutzhütte', 'Materialseilbahn', 'Badesee']);
    });

    test('jedes Zeichen gehört an genau einen Platz', () {
      final s = neu();
      expect(s.leg(const Offset(20, 40)), isNull, reason: 'Die Hand ist leer.');
      s.nimm('bahn');
      expect(s.leg(const Offset(52, 49)), Kartending.falsch, reason: 'Da ist der See.');
      expect(s.hand, isNull);
      s.nimm('bahn');
      expect(s.leg(const Offset(60, 54)), Kartending.leer);
      expect(s.leg(const Offset(64, 19)), Kartending.los);
      expect(s.nimm('ente'), isNull, reason: 'Erst fährt der Zug.');
      s.schritt(0.5, (_, _) {});
      expect(s.weg, 0, reason: 'Ohne Finger fährt er nicht.');
      expect(fahr(s), [Kartending.da]);
      expect(s.farbe.length, greaterThan(10));
      s.nimm('haus');
      expect(s.leg(const Offset(22, 32)), Kartending.eins);
      expect(s.hand, 'haus');
      expect(s.leg(const Offset(23, 32)), Kartending.leer, reason: 'Dasselbe noch einmal.');
      expect(s.leg(const Offset(40, 24)), Kartending.da);
    });

    test('das übrige Zeichen gehört an die Kante, auch als erstes', () {
      final s = neu();
      s.nimm('kasten');
      expect(s.leg(const Offset(30, 30)), Kartending.nirgends);
      s.nimm('kasten');
      expect(s.leg(const Offset(30, 1)), Kartending.kante);
      expect(s.zieh(1), isNull, reason: 'Noch klemmt nichts.');
      s.nimm('ente');
      expect(s.leg(const Offset(52, 48)), Kartending.da);
      s.nimm('haus');
      s
        ..leg(const Offset(22, 32))
        ..leg(const Offset(40, 24));
      s.nimm('weg');
      expect(s.leg(const Offset(31, 49)), Kartending.los);
      expect(fahr(s), [Kartending.da]);
      s.nimm('bahn');
      s.leg(const Offset(65, 18));
      expect(fahr(s), [Kartending.alle]);
      expect(s.zieh(0.5), isNull);
      expect(s.zieh(0.2), isNull);
      expect(s.fetzen, 0.5, reason: 'Er rutscht nicht wieder hinauf.');
      expect(s.zieh(1.2), Kartending.fetzen);
      expect(s.ergebnis.guete, 3);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = neu();
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        for (var k = 0; k < 20; k++) {
          s.schritt(0.05, (_, _) {});
        }
      }
      expect(s.geschafft, isTrue);
      expect(s.fehler, 0);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, landkarteSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Landkarte)) as dynamic, s = z.spiel as LandkarteSpiel, p = z.plan as Kartenplan, u = z.einheit as double;
      expect(find.text('Fast alles ist verblasst.'), findsOneWidget);
      for (final (i, r) in p.schilder.indexed) {
        expect((Offset.zero & p.g).contains(r.topLeft) && (Offset.zero & p.g).contains(r.bottomRight), isTrue);
        expect(r.overlaps(p.bild), isFalse, reason: 'Schild $i');
      }
      Future<TestGesture> zieh(String id, Offset nach) async {
        final g = await t.startGesture(p.schilder[s.zeichen.indexWhere((x) => x.id == id)].center * u);
        await warte(t, 1);
        for (var i = 1; i <= 4; i++) {
          await g.moveTo(Offset.lerp(p.schilder[s.zeichen.indexWhere((x) => x.id == id)].center, p.zu(nach), i / 4)! * u);
          await warte(t, 1);
        }
        return g;
      }

      // Mit dem Zug in der Hand auf die Schiene, und ohne loszulassen bis ins Dorf.
      final bahn = s.das('bahn'), g = await zieh('bahn', bahn.weg.first);
      expect(s.unterwegs, 'bahn');
      for (var x = 0.0; x <= bahn.lang + 6; x += 2) {
        await g.moveTo(p.zu(bahn.bei(x)) * u);
        await warte(t, 3);
      }
      await g.up();
      await warte(t, 2);
      expect(s.fertige, {'bahn'});
      expect(find.text('Endstation.'), findsOneWidget);

      // Erst das Schild antippen, dann die Karte.
      await t.tapAt(p.schilder[4].center * u);
      await warte(t, 2);
      await t.tapAt(p.zu(const Offset(52, 49)) * u);
      await warte(t, 2);
      expect(s.fertige, {'bahn', 'ente'});
      await t.tapAt(p.schilder[2].center * u);
      await warte(t, 1);
      for (final o in s.das('haus').orte) {
        await t.tapAt(p.zu(o) * u);
        await warte(t, 1);
      }
      expect(s.fertige.length, 3);

      // Danebengelegt fällt es zurück.
      await (await zieh('kasten', const Offset(30, 34))).up();
      await warte(t, 2);
      expect(find.text('Hier fährt nichts mit Kästchen.'), findsOneWidget);
      expect(s.hand, isNull);

      // Der Wanderer geht auch, wenn man nur das Ende antippt.
      await t.tapAt(p.schilder[1].center * u);
      await warte(t, 1);
      await t.tapAt(p.zu(s.das('weg').weg.first) * u);
      await warte(t, 2);
      await t.tapAt(p.zu(s.das('weg').weg.last) * u);
      await warte(t, 80);
      expect(s.nurRest, isTrue);
      await (await zieh('kasten', const Offset(30, 0))).up();
      await warte(t, 40);
      expect(s.alle, isTrue);
      final oben = z.fetzenort as Offset, h = await t.startGesture(p.zu(oben + const Offset(0, 2)) * u);
      for (var i = 1; i < 14; i++) {
        await h.moveTo(p.zu(oben + Offset(0, 2.0 + i)) * u);
        await warte(t, 1);
      }
      await h.up();
      expect(s.geschafft, isTrue);
      await warte(t, 70);
      await t.tap(find.byKey(const Key('landkarte-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
