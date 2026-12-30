import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kopfhoerer.dart';
import 'package:mordakte/handgriffe/bild/kopfhoerer_orte.dart';
import 'package:mordakte/handgriffe/bild/stift.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kopfhoerer.dart';
import 'package:mordakte/handgriffe/kopfhoerer_spiel.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

import 'probe.dart';
import 'szenen.dart';

void _hoer(KopfhoererSpiel s, double sekunden, [List<Hoerding>? was]) {
  for (var i = 0; i < sekunden * 20; i++) {
    s.schritt(0.05, (w, _) => was?.add(w));
  }
}

void main() {
  group('Regeln', () {
    test('erst hören, dann kleben', () {
      final s = KopfhoererSpiel(kopfhoererSzene), foyer = s.kanaele[0], studio = s.kanaele[1];
      expect([for (final b in s.bilder) b.kanal!.zahl], ['9', '3', '12', '8', '5']);
      expect(s.klebe(s.bild(foyer), foyer), Hoerding.zuerst);
      expect(s.stecke(foyer), Hoerding.steckt);
      expect(s.klebe(s.bild(foyer), foyer), Hoerding.zuerst);
      final was = <Hoerding>[];
      _hoer(s, 3, was);
      expect(was, [Hoerding.gehoert]);
      expect(s.klebe(s.bild(studio), foyer), Hoerding.nein);
      expect((s.irrtum, foyer.fest), (1, false));
      expect(s.klebe(s.bild(foyer), foyer), Hoerding.passt);
      expect(s.klebe(s.bild(foyer), studio), isNull);
      expect(s.stecke(null), Hoerding.zieht);
      expect(s.pegel, 0);
    });

    test('Wackelkontakt und leise Leute', () {
      final s = KopfhoererSpiel(kopfhoererSzene), berg = s.kanaele[2], kabine = s.kanaele[4];
      s.stecke(berg);
      _hoer(s, 4);
      expect(berg.gehoert, 0);
      final was = <Hoerding>[];
      s.drehe(berg.recht);
      _hoer(s, 1, was);
      expect(was, [Hoerding.klar]);
      expect(berg.gehoert, greaterThan(0.9));
      s.stecke(kabine);
      _hoer(s, 4);
      expect(kabine.gehoert, 0);
      s.stelle(0.8);
      _hoer(s, 1);
      expect(kabine.gehoert, greaterThan(0.9));
    });

    test('nur mit Tipps', () {
      final s = KopfhoererSpiel(kopfhoererSzene);
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum), (true, 0));
    });

    test('jeder Ort hat ein Bild, und seine Nadel zuckt anders als alle anderen', () {
      expect(hoerbilder.keys.toSet(), Hoerort.values.toSet());
      final schleifen = {for (final f in Directory('assets/klang').listSync(recursive: true)) f.uri.pathSegments.last};
      List<double> kurve(Hoerort o) => [for (var i = 0; i < 70; i++) o.pegel(i * 0.1)];
      for (final a in Hoerort.values) {
        if (a.schleife.isNotEmpty) expect(schleifen, contains('${a.schleife}.ogg'));
        for (final x in a.schlaege) {
          expect(x.klang.isEmpty || geraeuschNamen.containsKey(x.klang), isTrue, reason: x.klang);
          expect(x.ab + x.dauer, lessThan(a.takt), reason: a.name);
        }
        expect(kurve(a).reduce(math.max), inInclusiveRange(0.3, 1.1), reason: a.name);
        for (final b in Hoerort.values) {
          if (a.index >= b.index) continue;
          final x = kurve(a), y = kurve(b);
          expect([for (var i = 0; i < x.length; i++) (x[i] - y[i]).abs()].reduce((a, b) => a + b) / x.length, greaterThan(0.08), reason: '${a.name} ${b.name}');
        }
      }
    });

    test('jeder Ort lässt sich malen, breit und schmal, zu jeder Zeit', () {
      for (final o in Hoerort.values) {
        for (final r in const [Rect.fromLTRB(-5.2, -9.9, 5.2, 1.1), Rect.fromLTRB(-13, -9.9, 13, 1.1)]) {
          rastere(const Size(60, 40), (c) {
            hoerbilder[o]!.fest(Stift(c, 3), r);
            for (var t = 0.0; t < o.takt; t += 0.13) {
              hoerbilder[o]!.lebt(Hoerlage(c, r, o, t));
            }
          }).dispose();
        }
      }
    });

    test('alles hat Platz', () {
      Map<String, Object?> szene(int n, int leer) => {
        'regler': [
          for (var i = 0; i < n; i++) {'nr': '$i', 'ort': Hoerort.values[i].name, 'name': 'Ort $i'},
        ],
        'leer': [
          for (var i = n; i < n + leer; i++) {'ort': Hoerort.values[i].name, 'name': 'Ort $i'},
        ],
      };
      for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63), Size(63, 112), Size(84, 84)]) {
        for (final (n, leer) in const [(2, 0), (3, 0), (4, 0), (5, 0), (5, 1), (6, 0), (6, 2)]) {
          final s = KopfhoererSpiel(szene(n, leer)), p = Hoerplan(Rect.fromLTRB(2, g.height > g.width * 0.9 ? 22 : 9, g.width - 2, g.height - 2), g, s), grund = '$g $n $leer';
          expect(s.bilder.every((b) => b.kanal == null || b.kanal!.nr != b.nr), isTrue, reason: grund);
          for (final r in p.orte) {
            expect(r.width > 9.5 && r.height > (g.width == g.height ? 7 : 8.5), isTrue, reason: '$grund $r');
            expect(r.overlaps(p.geraet) || r.overlaps(p.pult), isFalse, reason: grund);
          }
          for (final k in s.kanaele) {
            final f = p.felder[k.nr], b = p.buchsen[k.nr], z = p.zuege[k.nr];
            expect(f.lang, greaterThan(g.width == g.height ? 4.5 : 9.5), reason: grund);
            expect(z.contains(b - Offset(p.radius, p.radius)) && z.contains(b + Offset(p.radius, p.radius)), isTrue, reason: grund);
            expect(f.mitte.dx + 1.4 < p.schlitze[k.nr].x - 1.2, isTrue, reason: grund);
          }
          expect(p.kopf.left > p.park.dx + 1 && p.park.dx > p.knopf.dx + p.knopfradius + 1, isTrue, reason: '$grund ${p.park} ${p.kopf} ${p.knopf}');
        }
      }
    });
  });

  Future<void> ziehe(WidgetTester t, Offset von, Offset hin, double u) async {
    final f = await t.startGesture(von * u);
    for (var i = 1; i <= 8; i++) {
      await f.moveTo(Offset.lerp(von, hin, i / 8)! * u);
      await warte(t, 1);
    }
    await f.up();
    await warte(t, 8);
  }

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, kopfhoererSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Kopfhoerer)) as dynamic, s = z.spiel as KopfhoererSpiel, p = z.plan as Hoerplan, u = z.einheit as double;
      for (final k in s.kanaele) {
        final b = p.buchsen[k.nr];
        // Die einen steckt man um, die anderen tippt man an.
        if (k.nr.isEven) {
          await ziehe(t, p.stecker, b + const Offset(0, 1), u);
        } else {
          await t.tapAt(b * u);
          await warte(t, 8);
        }
        expect(s.steckt, k, reason: k.name);
        if (k.wackelt) {
          final f = await t.startGesture((b + const Offset(2.2, 0)) * u);
          for (var i = 1; i <= 80 && s.klar(k) < 0.95; i++) {
            await f.moveTo((b + Offset.fromDirection(i * 0.12, 2.2)) * u);
            await t.pump(const Duration(milliseconds: 16));
          }
          await f.up();
          expect(s.steckt, k);
          expect(s.klar(k), greaterThan(0.9));
        }
        for (var i = 0; k.leise && s.staerke(k) < 0.75 && i < 5; i++) {
          await t.tapAt(p.knopf * u);
          await warte(t, 2);
        }
        await warte(t, 62);
        expect(find.text(k.text), findsOneWidget, reason: k.name);
        final d = p.daheim[s.bild(k).nr].mitte;
        k.nr.isEven ? await t.tapAt(d * u) : await ziehe(t, d, p.felder[k.nr].mitte, u);
        await warte(t, 4);
        expect(k.fest, isTrue, reason: k.name);
      }
      await warte(t, 40);
      expect((s.fertig, s.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('kopfhoerer-fertig')));
      await warte(t, 4);
      expect((ergebnis!.geschafft, ergebnis!.guete), (true, 3));
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, kopfhoererSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Kopfhoerer)) as dynamic, s = z.spiel as KopfhoererSpiel, p = z.plan as Hoerplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        for (var i = 0; i < 80; i++) {
          final d = wert(ziel) - wert(z.zeiger as Offset);
          if (d.abs() < 1) break;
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
      await warte(t, 8);
    }

    // Der erste Druck steckt den Kopfhörer in die erste Buchse.
    await druck();
    expect((z.zeigerSichtbar, s.steckt), (true, s.kanaele[0]));
    await warte(t, 30);
    await hin(p.zellen[s.bild(s.kanaele[0]).nr].center);
    await druck();
    expect(s.kanaele[0].fest, isTrue);
    final berg = s.kanaele[2];
    await hin(p.buchsen[2]);
    for (var i = 0; i < 8 && s.klar(berg) < 0.9; i++) {
      await druck();
    }
    expect(s.steckt, berg);
    expect(s.klar(berg), greaterThan(0.9));
  });
}
