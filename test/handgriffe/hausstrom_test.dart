import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/hausstrom.dart';
import 'package:mordakte/handgriffe/bild/stromgeraete.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/hausstrom.dart';
import 'package:mordakte/handgriffe/hausstrom_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

/// Dreht [l] ganz heraus und wartet, bis sie wieder sitzt. Liefert, was dabei geschah.
List<Stromding> _dreh(HausstromSpiel s, Leitung l, {bool warten = true}) {
  final danach = <Stromding>[];
  void hoere(Stromding w, Leitung _) => w == Stromding.rastet ? null : danach.add(w);
  for (var i = 0; i < 60 && l.lage == Dreh.drin; i++) {
    s.drehe(l, -0.2, hoere);
  }
  for (var i = 0; i < 100 && warten; i++) {
    s.schritt(0.05, i * 0.05, hoere);
  }
  return danach;
}

void main() {
  group('Regeln', () {
    test('zu jedem Gerät gibt es ein Zimmer', () => expect(stromzimmer.keys.toSet(), Stromgeraet.values.toSet()));

    test('raten, herausdrehen, nachsehen', () {
      final s = HausstromSpiel(hausstromSzene);
      final [kuehl, lift, laterne, kessel, klingel] = s.leitungen;
      expect([for (final i in s.zimmer) s.leitungen[i].geraet.name].join(','), hausstromSzene['haus']);
      expect(s.haenge(laterne, kuehl), Stromding.haengt);
      expect(_dreh(s, kuehl), [Stromding.nein, Stromding.zurueck]);
      expect((s.irrtum, s.traeger(laterne), kuehl.dreh, kuehl.hell > 0.9), (1, null, 0, true));
      // Zwei Schilder tauschen den Platz.
      s
        ..haenge(kuehl, laterne)
        ..haenge(laterne, kuehl);
      expect(s.haenge(kuehl, kuehl), Stromding.haengt);
      expect((kuehl.schild, laterne.schild), (kuehl.nr, laterne.nr));
      expect(_dreh(s, kuehl), [Stromding.passt, Stromding.zurueck]);
      expect(s.haenge(lift, kuehl), isNull, reason: 'Was stimmt, bleibt hängen.');
      expect(_dreh(s, laterne), [Stromding.passt, Stromding.zurueck]);
      for (final l in [lift, kessel]) {
        s.haenge(l, l);
        _dreh(s, l);
      }
      // Ohne Schild darf man auch nachsehen, das kostet aber.
      expect(_dreh(s, klingel), [Stromding.gesehen, Stromding.zurueck]);
      expect((s.blicke, s.sucht, s.gefunden), (1, false, 4));
      s.haenge(klingel, klingel);
      expect(_dreh(s, klingel), [Stromding.passt, Stromding.zurueck, Stromding.zuletzt]);
      expect(_dreh(s, laterne), [Stromding.falsche, Stromding.zurueck]);
      expect(_dreh(s, lift), [Stromding.geschafft]);
      expect((s.fertig, lift.lage, lift.hell < 0.05), (true, Dreh.fort, true));
      expect(s.ergebnis.guete, 2);
    });

    test('rechts herum geht nichts auf', () {
      final s = HausstromSpiel(hausstromSzene), danach = <Stromding>[];
      for (var i = 0; i < 30; i++) {
        s.drehe(s.leitungen[2], 0.2, (w, _) => danach.add(w));
      }
      expect(danach, [Stromding.falschherum]);
      expect(s.leitungen[2].dreh, 0);
    });

    test('halb lose flackert es, und wer loslässt, findet sie wieder fest', () {
      final s = HausstromSpiel(hausstromSzene), l = s.leitungen[0];
      while (l.dreh < 0.8) {
        s.drehe(l, -0.2, (_, _) {});
      }
      final hell = <double>[];
      for (var i = 0; i < 40; i++) {
        s.schritt(0.05, i * 0.05, (_, _) {}, gefasst: l);
        hell.add(l.hell);
      }
      expect(hell.reduce(math.max) - hell.reduce(math.min), greaterThan(0.2));
      for (var i = 0; i < 160; i++) {
        s.schritt(0.05, i * 0.05, (_, _) {});
      }
      expect((l.dreh, l.lage), (0.0, Dreh.drin));
    });

    test('es ist nie mehr als eine draußen', () {
      final s = HausstromSpiel(hausstromSzene);
      _dreh(s, s.leitungen[0], warten: false);
      _dreh(s, s.leitungen[1], warten: false);
      expect([for (final l in s.leitungen) l.lage].take(2), [Dreh.zurueck, Dreh.draussen]);
    });

    test('nur mit Tipps', () {
      final s = HausstromSpiel(hausstromSzene);
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, i * 0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum, s.blicke), (true, 0, 0));
    });

    test('nichts liegt übereinander, und nichts steht am selben Platz wie im Kasten', () {
      final alle = [for (final g in Stromgeraet.values) {'geraet': g.name, 'name': g.name, 'zettel': 'x'}];
      for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63), Size(63, 112), Size(84, 84)]) {
        for (var n = 2; n <= 6; n++) {
          final s = HausstromSpiel({'leitungen': alle.take(n).toList()}), p = Stromplan(Rect.fromLTRB(2, g.height > g.width * 0.9 ? 22 : 9, g.width - 2, g.height - 2), g, s), grund = '$g $n';
          expect(s.zimmer.toSet(), hasLength(n));
          expect([for (final (i, z) in s.zimmer.indexed) if (i == z) i], isEmpty, reason: grund);
          expect(p.kasten.overlaps(p.haus), isFalse, reason: grund);
          for (final r in [...p.zellen, ...p.zeilen]) {
            expect((Offset.zero & g).inflate(0.1).contains(r.topLeft) && (Offset.zero & g).inflate(0.1).contains(r.bottomRight), isTrue, reason: grund);
          }
          for (var i = 0; i < n; i++) {
            expect(p.zettel(i).width, greaterThan(12), reason: grund);
            expect(p.zettel(i).overlaps(p.haken[i]), isFalse, reason: grund);
            expect(p.radius, greaterThan(g.width == g.height ? 1.4 : 2), reason: grund);
            expect(p.zimmer[i].shortestSide, greaterThan(g.width == g.height ? 4.5 : 7), reason: grund);
          }
        }
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, hausstromSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Hausstrom)) as dynamic, s = z.spiel as HausstromSpiel, p = z.plan as Stromplan, u = z.einheit as double;
      Future<void> ziehe(Offset von, Offset hin) async {
        final f = await t.startGesture(von * u);
        for (var k = 1; k <= 6; k++) {
          await f.moveTo(Offset.lerp(von, hin, k / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 2);
      }

      Future<void> drehe(Leitung l) async {
        final m = p.sicherungen[l.nr], f = await t.startGesture((m + Offset(p.radius, 0)) * u);
        for (var k = 1; k <= 60 && l.lage == Dreh.drin; k++) {
          await f.moveTo((m + Offset.fromDirection(-k * 0.25, p.radius)) * u);
          await t.pump(const Duration(milliseconds: 16));
        }
        await f.up();
        await warte(t, 80);
      }

      // Ein Zettel liest sich vor, wenn man ihn antippt.
      await t.tapAt(p.zettel(1).center * u);
      await warte(t, 2);
      expect(find.text('Geht hinauf und kommt nie an'), findsOneWidget);
      for (final l in s.leitungen) {
        // Die einen Schilder zieht man, die anderen tippt man an.
        if (l.nr.isEven) {
          await ziehe(p.platz(l).center, p.zeilen[l.nr].center);
        } else {
          await t.tapAt(p.zimmer[p.raum(l)].center * u);
          await warte(t, 2);
          await t.tapAt(p.zettel(l.nr).center * u);
          await warte(t, 2);
        }
        expect(l.schild, l.nr);
        if (l.nr == 3) {
          for (var i = 0; i < 4; i++) {
            await t.tapAt(p.sicherungen[l.nr] * u);
            await warte(t, 2);
          }
          await warte(t, 80);
        } else {
          await drehe(l);
        }
        expect((l.fest, l.lage), (true, Dreh.drin), reason: l.name);
      }
      expect(s.sucht, isTrue);
      await drehe(s.ziel!);
      expect((s.fertig, s.irrtum, s.blicke), (true, 0, 0));
      await t.tap(find.byKey(const Key('hausstrom-fertig')));
      await warte(t, 4);
      expect((ergebnis!.geschafft, ergebnis!.guete), (true, 3));
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, hausstromSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Hausstrom)) as dynamic, s = z.spiel as HausstromSpiel, p = z.plan as Stromplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        for (var i = 0; i < 80; i++) {
          final d = wert(ziel) - wert(z.zeiger as Offset);
          if (d.abs() < 1.2) break;
          final k = d < 0 ? minus : plus;
          await t.sendKeyDownEvent(k);
          await t.pump(Duration(milliseconds: d.abs() > 6 ? 50 : 16));
          await t.sendKeyUpEvent(k);
          await t.pump(const Duration(milliseconds: 16));
        }
      }
    }

    Future<void> druck() async {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
    }

    // Der erste Druck zeigt den Zeiger, und er steht schon auf dem ersten Schild.
    await druck();
    expect(z.zeigerSichtbar, isTrue);
    final l = s.leitungen[s.zimmer.first];
    await hin(p.zettel(l.nr).center);
    await druck();
    expect(l.schild, l.nr);
    await hin(p.sicherungen[l.nr]);
    for (var i = 0; i < 4; i++) {
      await druck();
    }
    expect(l.fest, isTrue);
  });
}
