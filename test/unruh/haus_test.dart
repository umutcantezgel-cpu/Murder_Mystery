import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart' show Zug;
import 'package:mordakte/unruh/handbuch.dart';
import 'package:mordakte/unruh/haus.dart';
import 'package:mordakte/unruh/schrank.dart';
import 'package:mordakte/unruh/tisch.dart';
import 'package:mordakte/unruh/werk.dart';
import 'package:mordakte/unruh/werke/ahnen.dart';
import 'package:mordakte/unruh/werke/glocke.dart';
import 'package:mordakte/unruh/werke/schnuere.dart';

/// Spielt einen Schrank bis zum Ende und gibt die Zahl der Handgriffe zurück.
int _oeffne(Schrank s) {
  var rest = s.sekunden, n = 0;
  while (!s.offen) {
    final (fach, seite, was) = s.naechster(rest)!;
    final f = s.faecher[fach];
    if (f is Glockenfach && f.halten) {
      for (var i = 0; i < 60 && !f.steht(rest); i++) {
        rest--;
      }
    }
    expect(f.darf(seite, was), isTrue, reason: '${s.plan.kennung} ${s.saat} ${f.werk}');
    expect(s.tu(fach, seite, was, rest), isIn([Antwort.weiter, Antwort.fertig]), reason: '${s.plan.kennung} ${s.saat} ${f.werk} $was');
    expect(++n, lessThan(200));
  }
  return n;
}

void main() {
  test('Jeder Schrank im Haus geht auf, verbunden und allein, und auch jeder frische', () {
    for (final p in Bauplan.haus) {
      for (var saat = 0; saat < 12; saat++) {
        _oeffne(Schrank(p, saat * 7919 + 3));
        final allein = Schrank(p, saat, verbunden: false);
        expect(allein.faecher.any((f) => f.werk.zuZweit), isFalse);
        expect(allein.faecher, isNotEmpty);
        _oeffne(allein);
      }
      expect(p.seiten, containsAll(p.werke));
    }
    for (var stufe = 1; stufe <= Bauplan.freieStufen; stufe++) {
      for (var saat = 0; saat < 80; saat++) {
        final s = Schrank(Bauplan.freier(stufe), saat);
        expect(s.faecher.length, s.plan.faecher);
        expect(s.sekunden, inInclusiveRange(150, 700), reason: '$stufe');
        _oeffne(s);
      }
    }
    _oeffne(Schrank(Bauplan.von('t2026-12-24')!, 5));
    expect(Bauplan.von('h25'), isNull);
    expect(Bauplan.von('x1'), isNull);
  });

  test('Die Regeln jeder Auflage sind eindeutig und kommen alle vor', () {
    final aussen = [for (final w in Wappentier.values) for (var k = 0; k < 5; k++) for (final s in [40, 41]) Aussen(schild: s, kerzen: k, wappen: w)];
    for (var auflage = 1; auflage < 200; auflage++) {
      final b = Handbuch(auflage);
      for (final MapEntry(key: n, value: regeln) in b.schnuere.regeln.entries) {
        for (final r in regeln) {
          if (r.zieh == Zieh.stelle) expect(r.wert, lessThan(n));
        }
        // Jeder denkbare Satz Schnüre führt zu einer Schnur, die es gibt.
        final w = Random(auflage);
        for (var i = 0; i < 40; i++) {
          final s = [for (var k = 0; k < n; k++) w.nextInt(Schnurbuch.farben)], a = aussen[w.nextInt(aussen.length)];
          expect(regeln[b.schnuere.welche(s, a)].ziel(s), inInclusiveRange(0, n - 1), reason: 'Auflage $auflage: $s');
        }
      }
      final leute = b.ahnen.leute;
      for (final a in leute) {
        expect(leute.where((x) => Ahnenbuch.passt(a.merkmale, a.gesicht, x.gesicht)), hasLength(1));
      }
      expect(b.lieder.lieder.map((l) => l.join()).toSet(), hasLength(8));
      expect(b.glocke.ziffern.toSet(), hasLength(4));
      expect(b.maus.gaenge.expand((g) => g.naegel).toSet(), hasLength(12));
      expect(b.brett.haken.toSet(), hasLength(12));
    }
  });

  test('Die Seiten des Handbuchs sind verteilt, und niemand sitzt ohne da', () {
    for (final p in Bauplan.haus) {
      for (var leser = 1; leser < 4; leser++) {
        final h = Schrank.verteile(p.seiten, leser, 9);
        expect(h.expand((s) => s).toSet(), p.seiten.toSet());
        expect(h.every((s) => s.isNotEmpty), isTrue, reason: p.kennung);
      }
    }
  });

  test('Zwei Tische gehen denselben Weg, auch wenn jemand geht, und Unerlaubtes ändert nichts', () {
    for (var saat = 0; saat < 60; saat++) {
      final w = Random(saat), a = Haustisch(), b = Haustisch(), zuege = <Zug>[];
      void tu(String von, List<Object?> was) {
        final z = (von: von, was: was), ja = a.darf(z);
        expect(a.wende(z), ja);
        if (ja) zuege.add(z);
      }

      List<Object?> sitz(List<String> wer) => ['sitz', for (final x in wer) [x, x.toUpperCase()]];
      for (var schrank = 0; schrank < 4; schrank++) {
        tu('a', sitz(['a', 'b', 'c']));
        tu('b', ['plan', a.schritt, 'h${1 + w.nextInt(24)}', w.nextInt(1 << 30), 'de', Haustisch.fassung, 'abc'[schrank % 3]]);
        expect(a.phase, Hausphase.vorher);
        if (w.nextBool()) tu('a', ['tausch', a.schritt, a.leser.first]);
        for (final (id, _) in [...a.sitze]) {
          tu(id, ['bereit', a.schritt]);
        }
        expect(a.phase, Hausphase.spielt);
        var rest = a.schrank!.sekunden;
        for (var i = 0; i < 400 && a.phase == Hausphase.spielt; i++) {
          rest = max(1, rest - w.nextInt(2));
          if (w.nextInt(90) == 0) {
            tu('a', sitz(a.sitze.length == 3 ? ['a', 'b'] : ['a', 'b', 'c']));
            if (a.phase == Hausphase.vorher) {
              for (final (id, _) in [...a.sitze]) {
                tu(id, ['bereit', a.schritt]);
              }
            }
            continue;
          }
          final (fach, seite, was) = a.schrank!.naechster(rest)!;
          final falsch = w.nextInt(25) == 0;
          final wer = seite == Seite.schrank ? a.amSchrank : a.leser[w.nextInt(a.leser.length)];
          // Vom falschen Platz aus geht nichts.
          tu(wer == 'a' ? 'b' : 'a', ['tu', a.schritt, a.taten(wer), fach, seite.index, rest, [99]]);
          tu(wer, ['tu', a.schritt, a.taten(wer), fach, seite.index, rest, falsch ? [for (final _ in was) 0] : was]);
        }
        if (a.phase == Hausphase.spielt) tu(a.amSchrank, ['aus', a.schritt]);
        expect(a.phase, Hausphase.danach);
        expect(a.sterne, a.geschafft ? inInclusiveRange(1, 3) : 0);
      }
      zuege.forEach(b.wende);
      expect((b.schritt, b.faecherOffen, b.rest, b.schrank!.fehler), (a.schritt, a.faecherOffen, a.rest, a.schrank!.fehler));
    }
  });
}
