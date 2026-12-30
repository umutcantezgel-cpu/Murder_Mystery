import 'package:flutter/material.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/planbilder.dart';
import 'package:mordakte/handgriffe/bild/planrolle.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/planrolle.dart';
import 'package:mordakte/handgriffe/planrolle_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

PlanrolleSpiel _neu([Map<String, Object?> dazu = const {}]) => PlanrolleSpiel({...planrolleSzene, ...dazu});

/// Lässt die Uhr laufen und merkt sich, was gemeldet wurde.
List<Rollding> _lauf(PlanrolleSpiel s, double sek) {
  final da = <Rollding>[];
  for (var i = 0; i < sek * 20; i++) {
    s.schritt(0.05, (w, {plan, rohr, zahl = 0}) => da.add(w));
  }
  return da;
}

int _rohr(PlanrolleSpiel s, String id) => s.rohre.indexWhere((r) => r.id == id);

void main() {
  group('Regeln', () {
    test('Pläne und Röhren liegen durcheinander, aber alle sind da', () {
      final folgen = <String>{};
      for (var i = 0; i < 20; i++) {
        final s = _neu({'id': 'probe$i'});
        expect({for (final p in s.plaene) p.id}, hasLength(5));
        expect({for (final r in s.rohre) r.id}, {for (final p in s.plaene) p.id, 'nordfluegel'});
        folgen.add([for (final p in s.plaene) p.id].join());
      }
      expect(folgen.length, greaterThan(8));
    });

    test('losgelassen rollt sich das Blatt wieder zusammen', () {
      final s = _neu();
      expect(s.nimm(0), Rollding.genommen);
      _lauf(s, 0.5);
      s
        ..halte(an: true)
        ..ziehe(0.5);
      _lauf(s, 1);
      expect(s.offen, 0.5, reason: 'solange man hält, bleibt es');
      s.ziehe(0.6);
      expect(s.offen, 1);
      expect(_lauf(s, 0.2), [Rollding.offen]);
      s.halte(an: false);
      expect(_lauf(s, 0.8), isEmpty);
      expect(s.offen, 1, reason: 'einen Atemzug lang bleibt es liegen');
      expect(_lauf(s, 4), [Rollding.zu]);
      expect(s.offen, 0);
    });

    test('ein Gewicht rutscht mit, zwei halten', () {
      final s = _neu()..nimm(0);
      _lauf(s, 0.5);
      expect(s.lege(0), isNull, reason: 'auf einer Rolle liegt nichts');
      s.breite();
      _lauf(s, 1);
      expect(s.lege(0, ecke: 1), Rollding.beschwert);
      expect(s.gewichte[0].ecke, 1);
      _lauf(s, 3);
      expect(s.offen, inExclusiveRange(0.6, 1), reason: 'es zieht das Gewicht langsam mit');
      expect(_lauf(s, 8), [Rollding.rutscht, Rollding.zu]);
      expect(s.schwer, 0);
      s.breite();
      _lauf(s, 1);
      s.lege(0);
      expect(s.lege(1), Rollding.haelt);
      expect([for (final g in s.gewichte) g.ecke], [0, 1]);
      _lauf(s, 20);
      expect(s.offen, 1);
    });

    test('beim Einstecken rollt sich alles auf, und die Gewichte sind wieder frei', () {
      final s = _neu()..nimm(2);
      _lauf(s, 0.5);
      s.breite();
      _lauf(s, 1);
      s
        ..lege(0)
        ..lege(1);
      expect(s.stecke(_rohr(s, 'lager')), Rollding.steckt);
      expect((s.tisch, s.schwer, s.offen, s.fertige), (null, 0, 0.0, 1));
      // Eine Röhre antippen, in der etwas steckt: Man holt es wieder heraus.
      expect(s.stecke(_rohr(s, 'lager')), Rollding.genommen);
      expect(s.tisch!.nr, 2);
    });

    test('in jede Röhre passt nur einer, und in einer klappert es', () {
      final s = _neu()..nimm(0);
      expect(s.stecke(_rohr(s, 'nordfluegel')), Rollding.voll);
      expect(s.tisch!.nr, 0);
      final r = _rohr(s, 'zufahrt');
      s
        ..stecke(r)
        ..stecke(r, plan: 1);
      expect((s.in_(r)!.nr, s.plaene[0].ort), (1, Rollort.korb));
      expect(s.stecke(_rohr(s, 'lager')), Rollding.erst, reason: 'es liegt nichts auf dem Tisch');
    });

    test('was falsch steckt, kommt wieder heraus, was stimmt, bekommt einen Deckel', () {
      final s = _neu(), a = s.plaene[0], b = s.plaene[1];
      for (final p in s.plaene) {
        final ziel = p == a ? b.id : (p == b ? a.id : p.id);
        s.stecke(_rohr(s, ziel), plan: p.nr);
      }
      expect(_lauf(s, 2), [Rollding.falsch]);
      expect((s.irrtum, s.fertige, a.ort, b.ort), (1, 3, Rollort.korb, Rollort.korb));
      expect(s.nimm(2), isNull, reason: 'der Deckel ist drauf');
      s
        ..stecke(_rohr(s, a.id), plan: 0)
        ..stecke(_rohr(s, b.id), plan: 1);
      expect(_lauf(s, 2), [Rollding.alle]);
      expect(s.fertig, isFalse);
      expect(_lauf(s, 4), [Rollding.geschafft]);
      expect((s.fertig, s.ergebnis.guete), (true, 2));
    });

    test('mit Tipps kommt jeder durch', () {
      final s = _neu();
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        if (i % 60 == 0) s.tipp();
        s.schritt(0.05, (_, {plan, rohr, zahl = 0}) {});
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 5));
      // Auch wenn vorher alles falsch steckte.
      final x = _neu();
      for (final (i, p) in x.plaene.indexed) {
        x.stecke(_rohr(x, x.plaene[(i + 1) % 5].id), plan: p.nr);
      }
      for (var i = 0; i < 4000 && !x.fertig; i++) {
        if (i % 60 == 0) x.tipp();
        x.schritt(0.05, (_, {plan, rohr, zahl = 0}) {});
      }
      expect(x.fertig, isTrue);
    });

    test('auf jedem Schirm hat alles Platz', () {
      for (final (frei, g) in const [(Rect.fromLTRB(2, 22, 55, 107), Size(57, 123.5)), (Rect.fromLTRB(2, 11, 121, 45), Size(123.5, 57)), (Rect.fromLTRB(2, 9, 110, 53), Size(112, 63)), (Rect.fromLTRB(2, 13, 95, 60), Size(97, 73))]) {
        for (final n in const [1, 2, 3]) {
          final s = _neu({'rohre': [for (var i = 0; i < n; i++) {'id': 'leer$i', 'name': 'Leer $i'}]}), p = Rolltisch(frei, g, s), alles = Offset.zero & g;
          for (final r in [p.blatt, p.korb, p.ablage, p.regal, ...p.rohre]) {
            expect(alles.contains(r.topLeft) && r.right <= g.width && r.bottom < g.height * 0.83, isTrue, reason: '$g $r');
          }
          for (final (a, b) in [(p.blatt, p.korb), (p.blatt, p.regal), (p.korb, p.ablage), (p.korb, p.regal), (p.blatt, p.ablage)]) {
            expect(a.overlaps(b), isFalse, reason: '$g $a $b');
          }
          for (var i = 0; i < p.rohre.length; i++) {
            expect(p.rohrBei(p.rohre[i].center), i);
          }
          for (var i = 0; i < 5; i++) {
            expect(p.rolleBei(p.rollen[i]), i);
          }
          for (var i = 0; i < 2; i++) {
            expect(p.gewichtBei(p.ruhe[i]), i);
          }
          expect(p.blatt.width, greaterThan(g.width * (g.width > g.height ? 0.36 : 0.8)), reason: '$g: groß genug zum Ansehen');
        }
      }
    });

    test('was die Szene nennt, ist auch gezeichnet', () {
      for (final p in _neu().plaene) {
        expect((planbilder.containsKey(p.bild), planBlau(p.bild)), (true, false), reason: p.id);
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('Tablet', Size(1024, 768)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, planrolleSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Planrolle)) as dynamic, s = z.spiel as PlanrolleSpiel, p = z.plan as Rolltisch, u = z.einheit as double;
      Future<void> zieh(Offset von, Offset nach) async {
        final f = await t.startGesture(von * u);
        for (var d = 1; d <= 6; d++) {
          await f.moveTo(Offset.lerp(von, nach, d / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
      }

      await warte(t, 10);
      for (final (k, q) in s.plaene.indexed) {
        // Mal antippen, mal auf den Tisch tragen.
        k.isEven ? await t.tapAt(p.rollen[k] * u) : await zieh(p.rollen[k], p.blatt.center);
        await warte(t, 10);
        expect(s.tisch, q);
        await zieh(Offset(p.rand + 1.5, p.blatt.center.dy), Offset(p.rand + 1.5 + p.blatt.width, p.blatt.center.dy + 0.5));
        expect(s.offen, greaterThan(0.9));
        await t.tapAt(p.ruhe[0] * u);
        await warte(t, 2);
        await zieh(p.ruhe[1], p.ecke(1, 1));
        await warte(t, 10);
        expect((s.haelt, q.gesehen), (true, true));
        final ziel = p.rohre[_rohr(s, q.id)].center;
        // Mal die Röhre antippen, mal den Plan hintragen.
        k.isEven ? await t.tapAt(ziel * u) : await zieh(p.blatt.center, ziel);
        await warte(t, 4);
        expect(q.rohr, _rohr(s, q.id));
        await warte(t, 26);
      }
      await warte(t, 90);
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 0));
      await t.tap(find.byKey(const Key('planrolle-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, planrolleSzene, groesse: const Size(1600, 900));
    final z = t.state(find.byType(Planrolle)) as dynamic, s = z.spiel as PlanrolleSpiel, p = z.plan as Rolltisch;
    Future<void> hin(Offset ziel) async {
      for (var i = 0; i < 900; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.distance < 1.6) break;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await warte(t, 1);
        await t.sendKeyUpEvent(k);
      }
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(s.tisch, isNull, reason: 'der erste Druck zeigt nur den Zeiger');
    for (final (k, q) in s.plaene.indexed) {
      await hin(p.rollen[k]);
      await warte(t, 12);
      for (var n = 0; n < 6 && !s.haelt; n++) {
        await hin(Offset(p.rand + 1, p.blatt.center.dy));
        await warte(t, 14);
        await hin(p.ruhe[s.gewichte[0].ecke == null ? 0 : 1]);
        await warte(t, 2);
        if (s.schwer == 1) await hin(p.ruhe[1]);
      }
      expect(s.haelt, isTrue, reason: 'die Zeit reicht auch ohne Maus');
      await hin(p.rohre[_rohr(s, q.id)].center);
      await warte(t, 30);
    }
    await warte(t, 90);
    expect((s.fertig, s.irrtum), (true, 0));
  });
}
