import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kerzen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kerzen.dart';
import 'package:mordakte/handgriffe/kerzen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void _still(Kerzensagt was, Nachtkerze? k) {}

KerzenSpiel _neu() => KerzenSpiel(kerbkerzenSzene);

void main() {
  group('Regeln', () {
    test('jede Kerze weiß, wie lange sie brennt, auch über Mitternacht', () {
      final s = _neu();
      expect([for (final k in s.kerzen) k.brennt], [180, 140, 60, 30]);
      expect([for (final k in s.kerzen) s.fehlt(k)], [3, 140 / 60, 1, 0.5]);
      expect((s.strom, s.hell, s.uhr), (140, false, 90));
      s.drehe(30, _still);
      expect((s.fehlt(s.kerzen[3]), s.uhr), (0, 60));
      s.drehe(120, _still);
      expect((s.uhr, s.hell), (23 * 60, true), reason: 'vor dem Gewitter brennt noch das Licht');
      s.drehe(999, _still);
      expect(s.zurueck, s.grenze);
      s.drehe(-9999, _still);
      expect(s.zurueck, 0);
    });

    test('zu früh und zu spät gelöscht brennt sie weiter, genau dann bleibt sie ganz', () {
      final s = _neu(), da = <Kerzensagt>[];
      void hoere(Kerzensagt w, Nachtkerze? k) => w == Kerzensagt.tick ? null : da.add(w);
      expect(s.loesche(3, hoere), isFalse);
      s.drehe(45, hoere);
      expect(s.loesche(3, hoere), isFalse);
      s.drehe(-12, hoere);
      expect(s.loesche(3, hoere), isTrue, reason: 'drei Minuten daneben sieht man nicht');
      expect((da, s.irrtum, s.zurueck), (da, 2, 30.0));
      expect(da, [Kerzensagt.frueh, Kerzensagt.spaet, Kerzensagt.ganz]);
      s.drehe(-30, hoere);
      expect(s.fehlt(s.kerzen[3]), 0, reason: 'gelöscht bleibt gelöscht');
      expect(s.loesche(3, hoere), isFalse);
    });

    test('die Knöpfe rasten auf fünf Minuten', () {
      final s = _neu()..drehe(7, _still);
      s.schritt5(1, _still);
      expect(s.zurueck, 10);
      s.schritt5(1, _still);
      expect(s.zurueck, 15);
      s.schritt5(-1, _still);
      expect(s.zurueck, 10);
    });

    test('sind alle ganz, läuft der Abend noch einmal richtig herum', () {
      final s = _neu(), da = <Kerzensagt>[];
      for (final i in const [3, 2, 1, 0]) {
        s
          ..drehe(s.kerzen[i].brennt - s.zurueck, _still)
          ..loesche(i, _still);
      }
      expect((s.geschafft, s.fertig), (true, false));
      for (var i = 0; i < 400 && !s.fertig; i++) {
        s.schritt(0.05, (w, k) => da.add(w));
      }
      expect(da, [Kerzensagt.vorwaerts, Kerzensagt.licht, Kerzensagt.brennt, Kerzensagt.brennt, Kerzensagt.dunkel, Kerzensagt.brennt, Kerzensagt.brennt, Kerzensagt.geschafft]);
      expect((s.zurueck, s.fehlt(s.kerzen[0]), s.ergebnis.guete), (0, 3, 3));
    });

    test('mit Tipps dreht sich die Uhr von selbst', () {
      final s = _neu();
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp(_still);
        for (var k = 0; k < 80; k++) {
          s.schritt(0.05, _still);
        }
      }
      expect((s.geschafft, s.irrtum, s.tipps), (true, 0, 8));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final n in const [2, 5]) {
        await zeigeHandgriff(t, {
          ...kerbkerzenSzene,
          'kerzen': [for (var i = 0; i < n; i++) {'um': '${20 + i ~/ 2}:${i.isEven ? 30 : 45}', 'halter': const ['leuchter', 'tasse', 'griff', 'laterne', 'teller'][i], 'name': 'Schlafzimmer von Lady Constance', 'zeit': 'zwanzig vor zwölf'}],
        }, groesse: g, schluessel: Key('$n'));
        await warte(t, 3);
        final zustand = t.state(find.byType(Kerzen)) as dynamic, p = zustand.plan as Kerzenplan, u = zustand.einheit as double, alles = Offset.zero & p.g;
        expect(p.kh * u, greaterThan(11), reason: 'die Kerben muss man zählen können');
        expect(p.knopf * u, greaterThan(20));
        final uhr = Rect.fromCircle(center: p.uhr, radius: p.radius);
        for (var i = 0; i <= n; i++) {
          expect(p.feld(i).overlaps(uhr), isFalse, reason: '$n $i');
          expect(alles.contains(p.feld(i).topLeft) && alles.contains(p.feld(i).bottomRight), isTrue);
        }
        for (final k in p.knoepfe) {
          expect((k - p.uhr).distance, greaterThan(p.knopf + p.radius));
          expect(alles.contains(k + Offset(p.knopf, p.knopf)) && alles.contains(k - Offset(p.knopf, p.knopf)), isTrue);
        }
      }
    });

    testWidgets('mit dem Finger am Zifferblatt drehen und löschen: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, kerbkerzenSzene, groesse: g, onFertig: fertig.add);
      await warte(t, 4);
      final zustand = t.state(find.byType(Kerzen)) as dynamic, spiel = zustand.spiel as KerzenSpiel, p = zustand.plan as Kerzenplan, u = zustand.einheit as double;
      await t.tapAt(p.feld(2).center * u);
      await warte(t, 2);
      expect((spiel.irrtum, spiel.ganze), (1, 0), reason: 'die brennt noch');
      for (final i in const [3, 2, 1, 0]) {
        final k = spiel.kerzen[i];
        var w = 0.0;
        final f = await t.startGesture((p.uhr + Offset(p.radius * 0.8, 0)) * u);
        while (spiel.zurueck < k.brennt - 1) {
          w -= math.min(0.5, (k.brennt - spiel.zurueck) / 60 * 2 * math.pi);
          await f.moveTo((p.uhr + Offset.fromDirection(w, p.radius * 0.8)) * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 2);
        await t.tapAt(p.feld(i + 1).center * u);
        await warte(t, 4);
        expect(k.da, isTrue, reason: k.name);
      }
      await warte(t, 200);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('kerzen-fertig')));
      await warte(t, 2);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('nur mit den Tasten: der linke Knopf dreht zurück', (t) async {
    await zeigeHandgriff(t, kerbkerzenSzene, groesse: const Size(1600, 900));
    await warte(t, 4);
    final zustand = t.state(find.byType(Kerzen)) as dynamic, spiel = zustand.spiel as KerzenSpiel, p = zustand.plan as Kerzenplan;
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(spiel.zurueck, 5, reason: 'ein Druck, fünf Minuten');
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
    for (var i = 0; i < 100 && spiel.zurueck < 27; i++) {
      await warte(t, 1);
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
    expect(spiel.zurueck, inInclusiveRange(27, 33));
    for (final (taste, da) in [
      (LogicalKeyboardKey.arrowUp, () => (zustand.zeiger as Offset).dy < p.boden - 4),
      (LogicalKeyboardKey.arrowLeft, () => (zustand.zeiger as Offset).dx < p.x[4] + 1),
    ]) {
      for (var i = 0; i < 200 && !da(); i++) {
        await t.sendKeyDownEvent(taste);
        await warte(t, 1);
        await t.sendKeyUpEvent(taste);
      }
    }
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(spiel.kerzen[3].da, isTrue);
  });
}
