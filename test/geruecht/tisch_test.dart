// Die Regeln von „Das Gerücht“: Zettel wandern, Teile gehen verloren, und wer geht, hält niemanden auf.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geruecht/kritzelei.dart';
import 'package:mordakte/geruecht/teile.dart' show Geruechtekueche;
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/geruecht/vorrat.dart';

import '../bunterabend/mitspieler.dart' show zugFuer;

Geruechtvorrat vorrat(String sprache) => Geruechtvorrat(jsonDecode(File('content/geruecht/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

void main() {
  final de = vorrat('de'), en = vorrat('en');

  Geruechttisch tisch(int leute, {int runden = 1, int saat = 5, int geraete = 0}) {
    final t = Geruechttisch(de.fassung);
    t.wende((von: 'p0', was: ['sitz', for (var i = 0; i < leute; i++) ['p$i', 'P$i']]));
    expect(t.wende((von: 'p0', was: ['los', saat, runden, 60, geraete, de.fassung])), isTrue);
    return t;
  }

  test('Aus den Bausteinen werden ganze Sätze in beiden Sprachen', () {
    final wer = [for (var i = 0; i < de.fassung[0]; i++) de.teil(0, i)].indexOf('die Gräfin'), tut = [for (var i = 0; i < de.fassung[1]; i++) de.teil(1, i)].indexOf('spielt Geige'), wo = [for (var i = 0; i < de.fassung[2]; i++) de.teil(2, i)].indexOf('auf dem Mond');
    expect(de.satz(Satz(wer, tut, wo)), 'Die Gräfin spielt auf dem Mond Geige');
    expect(en.satz(Satz(wer, tut, wo)), 'The countess is playing the violin on the moon');
    expect(en.fassung, de.fassung);
    final gib = Geruechtvorrat.geber(de.fassung, math.Random(1)), saetze = [for (var i = 0; i < 42; i++) gib()];
    expect({for (final s in saetze) s.wer}.length, 42, reason: 'nichts kommt zweimal, bevor nicht alles dran war');
  });

  test('Auf jeder Walze stehen acht verschiedene Dinge, das richtige ist dabei und drei sehen ihm ähnlich', () {
    for (var saat = 0; saat < 200; saat++) {
      final w = math.Random(saat), s = Satz(w.nextInt(42), w.nextInt(42), w.nextInt(42)), a = de.auswahl(s, saat);
      for (final (i, r) in s.teile.indexed) {
        expect(a[i].toSet().length, 8);
        expect(a[i], contains(r));
        expect(a[i].where((x) => x ~/ 6 == r ~/ 6).length, 4);
      }
    }
  });

  test('Eine Zeichnung passt durch die Leitung, auch eine sehr volle, und kommt so an, wie sie war', () {
    final b = Geruechtekueche.bilder.first, hin = Kritzelei.lies(jsonDecode(jsonEncode(b.alsJson())))!;
    expect(hin.striche.length, b.striche.length);
    expect((hin.striche[1].punkte[2] - b.striche[1].punkte[2]).distance, lessThan(0.001));
    final w = math.Random(2);
    final voll = Kritzelei([for (var i = 0; i < 150; i++) (farbe: i % 6, dick: i % 3, punkte: [for (var k = 0; k < 90; k++) Offset(0.5 + 0.4 * math.sin(i + k * 0.13), 0.5 + 0.4 * math.cos(k * 0.21 + w.nextDouble() * 0.01))])]);
    final j = voll.alsJson();
    expect(jsonEncode(j).length, lessThan(12000));
    expect(Kritzelei.lies(j)!.striche.length, 150);
    for (final schlecht in [
      [[9, 0, 'aaaa']],
      [[0, 0, 'aaa']],
      [[0, 0, 'A--?']],
      [[0, 0, '']],
      'x',
    ]) {
      expect(Kritzelei.lies(schlecht), isNull);
    }
    expect(b.bis(0).istLeer, isTrue);
    expect(b.bis(0.5).laenge, closeTo(b.laenge / 2, 0.15));
  });

  test('Jeder Zettel geht durch verschiedene Hände, alle sind immer zugleich beschäftigt, und es hört mit Raten auf', () {
    for (var n = 2; n <= 8; n++) {
      final t = tisch(n), k = t.zettel.first.weg.length;
      expect((t.zettel.length, k.isEven), (n, true));
      for (var s = 0; s < k; s++) {
        expect({for (final z in t.zettel) z.weg[s]}.length, n);
      }
      if (n > 3) expect({...t.zettel.first.weg}.length, k);
    }
    for (var n = 3; n <= 8; n++) {
      final t = tisch(n, geraete: 1);
      expect((t.zettel.length, {...t.zettel.single.weg}.length, t.zettel.single.weg.length.isEven), (1, n, true));
    }
  });

  test('Ganze Spiele mit zwei bis acht Leuten gehen zu Ende, die Punkte stimmen', () {
    for (var n = 2; n <= 8; n++) {
      for (final geraete in [0, if (n > 2) 1]) {
        final w = math.Random(n), t = tisch(n, runden: 2, saat: n, geraete: geraete);
        var zuege = 0;
        while (t.laeuft) {
          var ging = false;
          for (final p in [...t.leute]) {
            if (zugFuer(t, p.id, w) case final was?) {
              final nr = t.schritt;
              // Alles muss durch JSON passen, denn so reist es.
              expect(t.wende((von: p.id, was: (jsonDecode(jsonEncode(was)) as List).cast())), isTrue);
              ging = true;
              if (t.schritt != nr) break;
            }
          }
          expect(ging && zuege++ < 2000, isTrue, reason: 'hängt in ${t.phase}');
        }
        expect(t.seiten.length, 2);
        expect(t.leute.fold(0, (a, p) => a + p.punkte), 2 * t.heil + t.leute.fold(0, (a, p) => a + p.stimmen));
        expect(t.haette, 2 * t.zettel.length * t.zettel.first.weg.length ~/ 2 * 3);
        for (final s in t.seiten) {
          expect(s.zettel.eintraege[s.station].bild, isNotNull);
        }
      }
    }
  });

  test('Wer mittendrin geht, hinterlässt eine Lücke, und der Satz geht unverändert weiter', () {
    final t = tisch(4), w = math.Random(1), weg = 'p2', seiner = t.aufgabe(weg)!, satz = t.zettel[seiner].anfang;
    for (final p in ['p0', 'p1', 'p3']) {
      t.wende((von: p, was: zugFuer(t, p, w)!));
    }
    expect(t.phase, Geruechtphase.zeichnen);
    expect(t.fehlen, [2]);
    t.wende((von: 'p0', was: ['sitz', ['p0', 'P0'], ['p1', 'P1'], ['p3', 'P3']]));
    expect(t.phase, Geruechtphase.raten);
    expect(t.zettel[seiner].eintraege.single.fehlt, isTrue);
    // Wer diesen Zettel bekommt, hat nichts zu raten.
    expect(t.fehlen.length, 2);
    while (t.phase == Geruechtphase.raten) {
      final p = t.leute[t.fehlen.first].id;
      t.wende((von: p, was: zugFuer(t, p, w)!));
    }
    expect(t.phase, Geruechtphase.zeichnen);
    expect(t.zettel[seiner].satzVor(2), satz);
    // Und niemand kommt am Zug von jemand anderem vorbei, wenn er selbst noch fehlt.
    expect(t.darf((von: t.leute[t.fehlen.first].id, was: ['ohne', t.schritt])), isFalse);
  });

  test('Beim Vorlesen deckt nur eine Person auf, und für das eigene Bild kann niemand stimmen', () {
    final t = tisch(4), w = math.Random(3);
    while (t.phase != Geruechtphase.lesen) {
      final p = t.leute[t.fehlen.first].id;
      t.wende((von: p, was: zugFuer(t, p, w)!));
    }
    final liest = t.vorleser;
    expect(t.darf((von: 'p${(liest + 1) % 4}', was: ['weiter', t.schritt])), isFalse);
    while (t.phase == Geruechtphase.lesen) {
      expect(t.wende((von: 'p${t.vorleser}', was: ['weiter', t.schritt])), isTrue);
    }
    expect(t.phase, Geruechtphase.wahl);
    final eigenes = t.bilder.firstWhere((b) => t.zettel[b.zettel].eintraege[b.station].wer == 0);
    expect(t.darf((von: 'p0', was: ['wahl', t.schritt, eigenes.zettel, eigenes.station])), isFalse);
    expect(t.bilderFuer('p0').length, t.bilder.length - 2);
  });
}
