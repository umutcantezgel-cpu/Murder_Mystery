import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zustellen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zustellen.dart';
import 'package:mordakte/handgriffe/zustellen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void _still(Zustellsagt was) {}

void _lauf(ZustellSpiel s, double sekunden, [Zustellmelder melde = _still]) {
  for (var i = 0; i < sekunden * 20; i++) {
    s.schritt(0.05, melde);
  }
}

void main() {
  group('Regeln', () {
    test('erst klingeln, dann stempeln, und nur der richtige bleibt drauf', () {
      final s = ZustellSpiel(zustellenSzene), da = <Zustellsagt>[];
      expect(s.stemple(1, da.add), isFalse);
      s.klingle(da.add);
      expect((s.spielt, s.klingel), (true, 0));
      _lauf(s, 1);
      s.klingle(da.add);
      expect(s.klingel, closeTo(1, 0.01), reason: 'solange etwas geschieht, klingelt man nicht noch einmal');
      _lauf(s, 5);
      s.klingle(da.add);
      expect(s.klingel, 0, reason: 'danach so oft man mag');
      expect(s.stemple(0, da.add), isFalse);
      expect(s.stemple(1, da.add), isFalse, reason: 'erst muss der falsche wieder ab');
      _lauf(s, 1.6);
      expect(s.drauf, isNull);
      expect(s.stemple(1, da.add), isTrue);
      expect((s.irrtum, s.fertige, s.stempel[1].bekannt, s.stempel[0].bekannt), (1, 1, true, false));
      expect(da, [Zustellsagt.erst, Zustellsagt.klingelt, Zustellsagt.klingelt, Zustellsagt.falsch, Zustellsagt.richtig]);
    });

    test('nach dem richtigen Stempel geht es zur nächsten Tür, auf Wunsch sofort', () {
      final s = ZustellSpiel(zustellenSzene)..klingle(_still);
      s.stemple(1, _still);
      _lauf(s, 1);
      expect((s.nr, s.unterwegs), (0, false));
      s.eile();
      _lauf(s, 0.2);
      expect(s.unterwegs, isTrue);
      expect(s.stemple(3, _still), isFalse, reason: 'im Gehen stempelt niemand');
      _lauf(s, 1.2);
      expect((s.nr, s.klingel, s.tuer.geklingelt), (1, -1, false));
    });

    test('am Ende die fremden Briefe', () {
      final s = ZustellSpiel(zustellenSzene), da = <Zustellsagt>[];
      for (var i = 0; i < 3; i++) {
        s
          ..klingle(_still)
          ..stemple(s.passend, _still);
        _lauf(s, 4, da.add);
      }
      expect(s.lage, Zustelllage.frage);
      expect(s.waehle(0, da.add), isFalse);
      expect(s.waehle(2, da.add), isTrue);
      expect(da, [Zustellsagt.weiter, Zustellsagt.weiter, Zustellsagt.frage, Zustellsagt.nein, Zustellsagt.geschafft]);
      expect((s.fertig, s.ergebnis.guete), (true, 3), reason: 'einmal daneben ist noch Gold');
    });

    test('ohne fremden Brief ist nach der letzten Tür Schluss, und Tipps führen bis dorthin', () {
      final s = ZustellSpiel({...zustellenSzene}..remove('frage'));
      for (var i = 0; i < 40 && !s.fertig; i++) {
        s.tipp(_still);
        _lauf(s, 1.5);
      }
      expect((s.fertig, s.irrtum), (true, 0));
    });

    test('jeder Vorfall hat sein eigenes Bild und seine eigene Farbe', () {
      expect({for (final v in Vorfall.values) v.zeichen}, hasLength(Vorfall.values.length));
      expect({for (final v in Vorfall.values) v.farbe}, hasLength(Vorfall.values.length));
    });
  });

  const formate = [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))];
  for (final (name, g) in formate) {
    testWidgets('alles hat Platz, und jeder Vorfall lässt sich ansehen: $name', (t) async {
      for (final n in const [2, 7]) {
        await zeigeHandgriff(t, {
          ...zustellenSzene,
          'tueren': [for (final v in Vorfall.values.take(n)) {'was': v.name, 'name': 'Familie Hollerbusch'}],
          'stempel': [for (final v in Vorfall.values.take(n == 2 ? 2 : 8)) {'was': v.name, 'wort': 'Empfänger verstorben'}],
        }, groesse: g, schluessel: Key('$n'));
        await warte(t, 3);
        final zustand = t.state(find.byType(Zustellen)) as dynamic, p = zustand.plan as Zustellplan, u = zustand.einheit as double, alles = Offset.zero & p.g;
        for (final (i, r) in p.plaetze.indexed) {
          expect(r.width * u, greaterThan(34), reason: '$n $i');
          expect(r.height * u, greaterThan(34), reason: '$n $i');
          expect(alles.contains(r.topLeft) && alles.contains(r.bottomRight) && !r.overlaps(p.brief) && !r.overlaps(p.haus), isTrue, reason: '$n $i');
          expect(p.plaetze.skip(i + 1).every((q) => !q.overlaps(r.deflate(0.01))), isTrue);
        }
        expect(p.haus.contains(p.klingel), isTrue);
        for (final r in p.klein) {
          expect(p.haus.inflate(0.1).contains(r.topLeft) && p.haus.inflate(0.1).contains(r.bottomRight), isTrue);
          expect(r.height * u, greaterThan(36));
        }
      }
      // Jeden einmal ganz geschehen lassen.
      for (final v in Vorfall.values) {
        await zeigeHandgriff(t, {
          'handgriff': 'zustellen',
          'titel': 'Probe',
          'tueren': [
            {'was': v.name, 'name': 'Probe'},
          ],
          'stempel': [
            {'was': v.name},
          ],
        }, groesse: g, schluessel: Key(v.name));
        await warte(t, 2);
        final zustand = t.state(find.byType(Zustellen)) as dynamic, p = zustand.plan as Zustellplan, u = zustand.einheit as double;
        await t.tapAt(p.klingel * u);
        await warte(t, 110);
        expect((zustand.spiel as ZustellSpiel).spielt, isFalse, reason: v.name);
        // Ohne fremden Brief ist danach Schluss.
        await t.tapAt(p.plaetze.single.center * u);
        await warte(t, 100);
        expect((zustand.spiel as ZustellSpiel).fertig, isTrue, reason: v.name);
        expect(find.byKey(const Key('zustellen-fertig')), findsOneWidget);
      }
    });

    testWidgets('klingeln und die Stempel auf die Briefe ziehen: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zustellenSzene, groesse: g, onFertig: fertig.add);
      await warte(t, 4);
      final zustand = t.state(find.byType(Zustellen)) as dynamic, spiel = zustand.spiel as ZustellSpiel, p = zustand.plan as Zustellplan, u = zustand.einheit as double;
      for (var tuer = 0; tuer < 3; tuer++) {
        expect(spiel.nr, tuer);
        await t.tapAt(p.haus.center * u);
        await warte(t, 20);
        final von = p.plaetze[spiel.passend].center;
        // Danebengelegt kommt er zurück.
        final daneben = await t.startGesture(von * u);
        await daneben.moveTo((von + const Offset(0, 3)) * u);
        await warte(t, 1);
        await daneben.moveTo(Offset(p.haus.center.dx, p.haus.top + 2) * u);
        await warte(t, 1);
        await daneben.up();
        await warte(t, 20);
        expect(spiel.drauf, isNull);
        final f = await t.startGesture(von * u);
        for (var i = 1; i <= 6; i++) {
          await f.moveTo(Offset.lerp(von, p.brief.center, i / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 10);
        expect(spiel.tueren[tuer].fertig, isTrue);
        await warte(t, 20);
        await t.tapAt(p.haus.center * u);
        await warte(t, 34);
      }
      expect(spiel.lage, Zustelllage.frage);
      await t.tapAt(p.klein[2].center * u);
      await warte(t, 30);
      await t.tap(find.byKey(const Key('zustellen-fertig')));
      await warte(t, 2);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('nur mit den Tasten: E klingelt, dann zu einem Stempel und E', (t) async {
    await zeigeHandgriff(t, zustellenSzene, groesse: const Size(1600, 900));
    await warte(t, 4);
    final zustand = t.state(find.byType(Zustellen)) as dynamic, spiel = zustand.spiel as ZustellSpiel, p = zustand.plan as Zustellplan;
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 4);
    expect(spiel.tuer.geklingelt, isTrue);
    final ziel = p.plaetze[spiel.passend];
    for (var i = 0; i < 300 && !ziel.deflate(1).contains(zustand.zeiger as Offset); i++) {
      final z = zustand.zeiger as Offset, d = ziel.center - z, taste = d.dx.abs() > ziel.width * 0.3 ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
      await t.sendKeyDownEvent(taste);
      await warte(t, 1);
      await t.sendKeyUpEvent(taste);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 12);
    expect(spiel.fertige, 1);
  });
}
