import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kleiderstange.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kleiderstange.dart';
import 'package:mordakte/handgriffe/kleiderstange_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Stangending>[];
  setUp(gehoert.clear);
  void laufe(StangenSpiel s, [double sekunden = 2]) {
    for (var i = 0; i < sekunden * 50; i++) {
      s.schritt(0.02, gehoert.add);
    }
  }

  group('Regeln', () {
    test('jedes Schildchen hat genau eine Zeile, eines keine', () {
      final s = StangenSpiel(kleiderstangeSzene);
      expect(s.gesamt, 4);
      expect(s.rest.name, 'Briefträger');
      expect(s.haengen, hasLength(4));
      expect(s.stecke(0), isNull, reason: 'Erst eines in die Hand nehmen.');
    });

    test('um den offenen Bügel wird Platz', () {
      final s = StangenSpiel(kleiderstangeSzene)..luecke = 0.2;
      for (final h in s.haengen) {
        expect(s.zeige(h), Stangending.zeigt);
        laufe(s, 3);
        for (final (i, x) in s.haengen.indexed) {
          expect(s.lage[i], inInclusiveRange(-0.01, 1.01));
          if (x != h) expect((s.lage[i] - s.lage[s.haengen.indexOf(h)]).abs(), greaterThan(0.18));
        }
        for (var i = 1; i < s.lage.length; i++) {
          expect(s.lage[i], greaterThan(s.lage[i - 1]), reason: 'Bügel überholen sich nicht.');
        }
      }
    });

    test('falsch bleibt in der Hand, das letzte dreht sich um', () {
      final s = StangenSpiel(kleiderstangeSzene);
      s.zeige(s.schilder[0]);
      expect(s.offen!.nr, 0);
      expect(s.stecke(0), Stangending.falsch);
      expect(s.offen!.nr, 0);
      expect(s.stecke(2), Stangending.steckt);
      expect(s.offen, isNull);
      expect(s.zeige(s.schilder[0]), isNull, reason: 'Das steckt schon.');
      s.zeige(s.schilder[4]);
      for (var z = 0; z < 3; z++) {
        expect(s.stecke(z), z == 2 ? Stangending.voll : Stangending.falsch);
      }
      s.zeige(s.schilder[1]);
      expect(s.stecke(1), Stangending.steckt);
      s.zeige(s.schilder[3]);
      expect(s.stecke(1), Stangending.steckt);
      expect(s.schilder[3].platz, 1);
      s.zeige(s.schilder[2]);
      expect(s.stecke(0), Stangending.gefunden);
      expect(s.offen, s.rest);
      laufe(s);
      expect(s.fertig, isTrue);
      expect(gehoert, [Stangending.fertig]);
      expect(s.ergebnis.guete, 2);
    });

    test('nichts schaukelt sich auf', () {
      final s = StangenSpiel(kleiderstangeSzene);
      for (var i = 0; i < 400; i++) {
        s
          ..zeige(s.haengen[i % 4])
          ..schritt(0.02, gehoert.add);
        for (final w in s.winkel) {
          expect(w.abs(), lessThanOrEqualTo(0.6));
        }
      }
      laufe(s, 6);
      expect(s.winkel.every((w) => w.abs() < 0.08), isTrue);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, kleiderstangeSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Kleiderstange)) as dynamic, s = z.spiel as StangenSpiel, plan = z.plan as Stangenplan, u = z.einheit as double;
      expect(plan.karte.bottom <= plan.g.height && plan.quittung.bottom <= plan.g.height, isTrue);
      expect(plan.raum.overlaps(plan.karte) || plan.quittung.overlaps(plan.karte) || plan.raum.overlaps(plan.quittung), isFalse);
      Offset an(int i) => (plan.haken(s.lage[i]) + Offset(0, 8 * plan.m)) * u;
      // Mit dem Finger die Stange entlang, dann hängt am Ende der letzte offen da.
      final g = await t.startGesture(an(0));
      for (var x = 0.0; x <= 1; x += 0.05) {
        await g.moveTo((plan.haken(x) + Offset(0, 8 * plan.m)) * u);
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(s.offen!.nr, 3);
      // Und in einem Zug weiter auf die Quittung.
      await g.moveTo(plan.karte.center * u);
      await g.moveTo(plan.zeilen[1].center * u);
      await t.pump(const Duration(milliseconds: 16));
      await g.up();
      await warte(t, 10);
      expect(s.schilder[3].sitzt, 1);
      // Das vom Boden passt nirgends.
      await t.tapAt(plan.amBoden * u);
      await warte(t, 10);
      expect(s.offen, s.rest);
      await t.dragFrom(plan.karte.center * u, (plan.zeilen[0].center - plan.karte.center) * u);
      await warte(t, 4);
      expect(s.fehler, 1);
      expect(find.text('Das passt da nicht hin.'), findsOneWidget);
      for (final i in [0, 1, 2]) {
        await t.tapAt(an(i));
        await warte(t, 12);
        expect(s.offen!.nr, i);
        // Antippen der Zeile genügt.
        await t.tapAt(plan.zeilen[s.offen!.zu!].center * u);
        await warte(t, 8);
        expect(s.schilder[i].sitzt, s.schilder[i].zu);
      }
      expect(find.text('Der Briefträger ist übrig.'), findsOneWidget);
      await warte(t, 60);
      await t.tap(find.byKey(const Key('kleiderstange-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('mit den Tasten', (t) async {
    await zeigeHandgriff(t, kleiderstangeSzene, groesse: const Size(1280, 800));
    final s = (t.state(find.byType(Kleiderstange)) as dynamic).spiel as StangenSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 10);
    expect(s.offen!.nr, 0);
    expect(t.takeException(), isNull);
  });
}
