import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/augen.dart';
import 'package:mordakte/handgriffe/augen_spiel.dart';
import 'package:mordakte/handgriffe/bild/augen.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  Augending ding(AugenSpiel s, String id) => s.dinge.firstWhere((d) => d.id == id);

  group('Regeln', () {
    AugenSpiel neu() => AugenSpiel(augenSzene);

    test('nur was fehlt, zählt', () {
      final s = neu();
      expect(s.gesucht.map((d) => d.id), ['oeffner', 'soldat', 'brief']);
      expect(s.tippe(null), Augenfund.leer);
      expect(s.fehler, 0);
      expect(s.tippe(ding(s, 'hirsch')), Augenfund.da);
      expect(s.fehler, 1);
      expect(s.tippe(ding(s, 'soldat')), Augenfund.gefunden);
      expect(s.tippe(ding(s, 'soldat')), isNull);
      expect(s.tippe(ding(s, 'brief')), Augenfund.gefunden);
      expect(s.tippe(ding(s, 'oeffner')), Augenfund.fertig);
      expect(s.fertig, isFalse);
      s.schritt(1.6);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('der erste Tipp zeigt die Stelle, der zweite tippt sie an', () {
      final s = neu();
      expect(s.tipp(), isNull);
      expect(s.gezeigt?.id, 'oeffner');
      expect(s.tipp(), Augenfund.gefunden);
      expect(s.gezeigt, isNull);
      for (var i = 0; i < 8 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180)), ('Kleines Handy', Size(360, 640))]) {
    testWidgets('$name: Augen zu, Augen auf, antippen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, augenSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Augen)) as dynamic, spiel = zustand.spiel as AugenSpiel, plan = zustand.plan as Augenplan, u = zustand.einheit as double;
      final raum = Offset.zero & plan.flaeche;
      for (final d in spiel.gesucht) {
        final r = plan.stellen[d.id]!;
        expect(raum.contains(r.topLeft) && raum.contains(r.bottomRight), isTrue, reason: d.id);
        expect(plan.bei(r.center), d);
        // Der Knopf mit dem Auge verdeckt nichts, was gesucht wird.
        expect(r.inflate(4).contains(plan.auge), isFalse);
      }

      // Gedrückt halten: Die Augen gehen zu, und beim Loslassen gilt es nicht als Antwort.
      final g = await t.startGesture(plan.stellen['oeffner']!.center * u);
      await warte(t, 16);
      expect(zustand.tiefe as double, 2);
      await g.moveTo(plan.stellen['brief']!.center * u);
      await warte(t, 4);
      await g.up();
      await warte(t, 10);
      expect(zustand.tiefe as double, 0);
      expect(spiel.gefunden, isEmpty);

      await t.tapAt(plan.stellen['hirsch']!.center * u);
      await warte(t, 2);
      expect(find.text('Er ist noch da.'), findsOneWidget);
      await t.tapAt(plan.stellen['oeffner']!.center * u);
      await warte(t, 2);
      expect(find.text('Hier lag der Brieföffner.'), findsOneWidget);

      // Mit dem Knopf bleiben sie zu. Zeigen darf man auch in der Erinnerung.
      await t.tapAt(plan.auge * u);
      await warte(t, 16);
      expect(zustand.tiefe as double, 2);
      await t.tapAt(plan.stellen['soldat']!.center * u);
      await warte(t, 2);
      expect(spiel.gefunden.last.id, 'soldat');
      await t.tapAt(plan.auge * u);
      await warte(t, 16);
      expect(zustand.tiefe as double, 0);

      await t.tapAt(plan.stellen['brief']!.center * u);
      await warte(t, 40);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('augen-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('mit Tasten: Eingabe halten schließt die Augen', (t) async {
    await zeigeHandgriff(t, augenSzene, groesse: const Size(1440, 810));
    final zustand = t.state(find.byType(Augen)) as dynamic, spiel = zustand.spiel as AugenSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 1);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 16);
    expect(zustand.tiefe as double, 2);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 10);
    expect(zustand.tiefe as double, 0);
    expect(spiel.gefunden, isEmpty);
  });

  testWidgets('Tablett: jedes Feld liegt frei auf dem Bildschirm', (t) async {
    const was = ['schluessel', 'uhr', 'brille', 'schere', 'koffer', 'strohhut', 'krone', 'telefon', 'rose', 'tasse', 'zinnsoldat', 'glocke'];
    final szene = {
      'handgriff': 'augen',
      'titel': 'Das Tablett',
      'ort': 'tablett',
      'felder': 20,
      'dinge': [for (final (i, w) in was.indexed) {'id': w, 'was': w, 'platz': i + 8, 'dreh': 20, if (i == 0) 'wann': 'damals', if (i == 1) 'wann': 'jetzt'}],
    };
    for (final g in const [Size(390, 844), Size(844, 390), Size(1440, 810)]) {
      await zeigeHandgriff(t, szene, groesse: g);
      final plan = (t.state(find.byType(Augen)) as dynamic).plan as Augenplan;
      for (final d in plan.dinge) {
        final r = plan.stellen[d.id]!;
        expect(r.bottom, lessThan(plan.flaeche.height));
        expect(r.width, greaterThan(5.4));
        expect((r.center - plan.auge).distance, greaterThan(7), reason: '$g ${d.id}');
        expect(plan.bei(r.center), d);
      }
      await t.pumpWidget(const SizedBox());
    }
  });
}
