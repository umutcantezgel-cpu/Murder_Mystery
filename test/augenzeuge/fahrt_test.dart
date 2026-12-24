import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/augenzeuge/fahrt.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/stand.dart';
import 'package:mordakte/augenzeuge/tischrunde.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/augenzeuge/zugbild.dart';

void main() {
  final roh = jsonDecode(File('content/augenzeuge/vorrat.json').readAsStringSync()) as Map<String, dynamic>;

  test('Jedes Teil hat in beiden Sprachen einen eigenen Namen', () {
    for (final sprache in ['de', 'en']) {
      final v = Zeugenvorrat(roh, sprache);
      for (final w in [true, false]) {
        for (final g in Griff.values) {
          final namen = [for (var i = 0; i < g.teile; i++) if (!(w && g == Griff.haare && i == 6)) v.teil(g, i, weiblich: w)];
          expect(namen.toSet().length, namen.length, reason: '$sprache ${g.name}: $namen');
          expect(v.griff(g, weiblich: w), isNotEmpty);
        }
      }
      expect(v.vorgaben.toSet().length, v.vorgaben.length);
      for (var n = 0; n <= Gesicht.hoechstens; n++) {
        expect(v.urteil(n), isNotEmpty);
      }
    }
  });

  test('Dieselbe Zahl gibt denselben Zug, und jede Frage hat genau eine richtige Antwort', () {
    for (final zug in Zugart.values) {
      for (var saat = 0; saat < 300; saat++) {
        final a = Fahrt(zug, saat), b = Fahrt(zug, saat);
        expect(a.fahrten, hasLength(Fahrt.jeFahrt));
        for (final (i, v) in a.fahrten.indexed) {
          expect(v.fenster, b.fahrten[i].fenster);
          expect(v.auswahl, b.fahrten[i].auswahl);
          expect(v.art == Frageart.bauen, i.isEven);
          if (v.art == Frageart.bauen) continue;
          expect(v.auswahl.toSet().length, v.auswahl.length);
          final imZug = [for (final (n, g) in v.auswahl.indexed) if (v.fenster.any((x) => g.treffer(x) == Gesicht.hoechstens)) n];
          if (v.art == Frageart.erkennen) {
            expect(imZug, [v.richtig], reason: '$zug $saat');
          } else {
            expect(imZug, hasLength(v.auswahl.length - 1));
            expect(imZug, isNot(contains(v.richtig)));
          }
        }
      }
    }
  });

  test('Der Zug des Tages wechselt von Tag zu Tag', () {
    final tage = [for (var t = 1; t < 29; t++) '2026-12-${'$t'.padLeft(2, '0')}'];
    expect({for (final t in tage) Fahrt(Zugart.eil, Fahrt.saatVon(t)).fahrten.first.ziel.kennung}.length, greaterThan(25));
  });

  test('Gesichter reisen als kurze Kennung, und Unfug kommt nicht durch', () {
    final w = math.Random(3);
    for (var i = 0; i < 400; i++) {
      final g = Gesicht.zufall(w);
      expect(Gesicht.lies(g.kennung), g);
      expect(g.treffer(g), Gesicht.hoechstens);
      expect(g.fast(w, 3).treffer(g), Gesicht.hoechstens - 3);
      // Der Anfang im Baukasten verrät höchstens, was ohnehin jeder sieht.
      expect((Gesicht.anfang(g).weiblich, Gesicht.anfang(g).haut), (g.weiblich, g.haut));
    }
    for (final unfug in [null, 7, '', 'w', 'x000000000', 'w900000000', 'w090000000', 'w0000000001']) {
      expect(Gesicht.lies(unfug), isNull, reason: '$unfug');
    }
  });

  test('Der Zug kommt von rechts, zeigt jedes Fenster in der Mitte und fährt links hinaus', () {
    for (final zug in Zugart.values) {
      for (final (b, w) in [(360.0, 300.0), (1300.0, 640.0)]) {
        for (var n = 1; n < 5; n++) {
          final p = Fahrplan(zug, fenster: n, breite: b, wagen: w);
          expect(p.ort(0), greaterThanOrEqualTo(b));
          expect(p.ort(p.dauer) + w * (n + 2), lessThan(0));
          for (final (i, t) in p.blicke.indexed) {
            expect(p.ort(t) + w * (i + 1.5), closeTo(b / 2, 1), reason: '$zug, Fenster $i');
          }
          // Nie rückwärts.
          var x = p.ort(0);
          for (var t = 0.0; t < p.dauer; t += 0.05) {
            expect(p.ort(t), lessThan(x + 0.5), reason: '$zug bei $t');
            x = p.ort(t);
          }
          expect(p.dauer, lessThan(24));
        }
      }
    }
  });

  test('Am Tisch kommt eine Regel erst wieder, wenn alle dran waren', () {
    var gehabt = <int>[];
    final gesehen = <int>[];
    for (var spiel = 0; spiel < 6; spiel++) {
      final s = Vorgabenstapel(30, gehabt, math.Random(spiel));
      gesehen.addAll([for (var i = 0; i < 5; i++) s.zieh()]);
      gehabt = s.gehabt;
    }
    expect(gesehen.toSet(), hasLength(30));
    expect(Vorgabenstapel(30, gehabt, math.Random(9)).zieh(), inInclusiveRange(0, 29));
  });

  test('Der Spielstand behält die beste Fahrt und vom Zug des Tages das erste Ergebnis', () {
    var j = <String, Object?>{};
    Augenzeugenstand stand() => Augenzeugenstand(jsonDecode(jsonEncode(j)) as Map<String, Object?>, (n) => j = n);
    stand().merkeFahrt(Zugart.nacht, 22);
    stand().merkeFahrt(Zugart.nacht, 13);
    stand().merkeTag('2026-12-24', 30);
    stand().merkeTag('2026-12-24', 32);
    expect((stand().beste(Zugart.nacht), stand().tag('2026-12-24'), stand().tag('2026-12-25')), (22, 30, null));
    expect(stand().sterne, 2 + 3);
  });
}
