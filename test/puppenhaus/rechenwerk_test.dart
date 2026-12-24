import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/puppenhaus/bauer.dart';
import 'package:mordakte/puppenhaus/code.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/puppenhaus/loeser.dart';
import 'package:mordakte/puppenhaus/nacht.dart';
import 'package:mordakte/puppenhaus/tage.dart';

Map<String, Object?> _lies(String datei) => (jsonDecode(File('content/puppenhaus/$datei.json').readAsStringSync()) as Map).cast();

Puppenwelt _welt(String sprache) {
  app.sprache.value = sprache;
  return Puppenwelt.lies(_lies('haeuser'), _lies('naechte'), tage: jsonDecode(File('content/puppenhaus/tage.json').readAsStringSync()) as List);
}

void main() {
  tearDown(() => app.sprache.value = 'de');

  test('Jede Nacht hat genau eine Lösung, und nur der Dieb lügt, und nur über die Tat', () {
    final welt = _welt('de');
    expect(welt.haeuser, hasLength(6));
    for (final h in welt.haeuser) {
      expect(h.naechte, hasLength(16), reason: h.id);
      expect(h.naechte.toSet(), hasLength(16), reason: h.id);
      for (final (i, code) in h.naechte.indexed) {
        final n = welt.nacht(code), wo = '${h.id} ${i + 1}';
        // Das Lesen prüft schon, dass genau einer übrig bleibt.
        expect(n, isNotNull, reason: wo);
        expect(n!.haus, h.nr, reason: wo);
        expect([for (var p = 0; p < n.puppen; p++) if (n.wege[p][n.zeit] == n.ort) p], [n.dieb], reason: wo);
        final gelogen = [for (final s in n.saetze) if (stimmt(s, n.wege, dieb: n.dieb, zeit: n.zeit) == false) s];
        expect(gelogen, isNotEmpty, reason: wo);
        expect(gelogen.every((s) => s.wer == n.dieb && s.betrifft(n.zeit)), isTrue, reason: wo);
        for (var p = 0; p < n.puppen; p++) {
          expect(n.saetze.any((s) => s.wer == p), isTrue, reason: '$wo: Puppe $p schweigt');
          // Jeder Tipp braucht einen Beweis aus wenigen Sätzen.
          if (p != n.dieb) expect(entlastung(n, p), isNotEmpty, reason: '$wo: Puppe $p');
        }
      }
    }
  });

  test('Jeder Tag hat seine Nacht: ein Jahr lang verschieden, montags leichter als sonntags', () {
    final welt = _welt('de');
    expect(welt.tage.length % 7, 0, reason: 'sonst wandern die Wochentage');
    expect(welt.tage.toSet(), hasLength(welt.tage.length));
    final puppen = {for (var t = 1; t <= 7; t++) t: <int>{}};
    for (var i = 0; i < welt.tage.length; i++) {
      final tag = DateTime(2027, 3, 1 + i), n = welt.nachtVom(tag);
      expect(n, isNotNull, reason: '$tag');
      puppen[tag.weekday]!.add(n!.puppen);
    }
    expect((puppen[DateTime.monday], puppen[DateTime.sunday]).toString(), '({4}, {6})');
    expect(Nachtkalender.stelle(DateTime(2027, 3), welt.tage.length), Nachtkalender.stelle(DateTime(2028, 2, 28), welt.tage.length));
  });

  test('Der Kalender nimmt nur Tage, die es gibt und die schon da sind', () {
    Nachtkalender.uhr = () => DateTime(2027, 3, 1, 0, 1);
    addTearDown(() => Nachtkalender.uhr = DateTime.now);
    expect(Nachtkalender.lies('heute'), DateTime(2027, 3));
    expect(Nachtkalender.lies('2027-02-28'), DateTime(2027, 2, 28));
    for (final t in ['2027-03-02', '2027-02-30', '2026-11-30', '2027-2-1', 'gestern', '']) {
      expect(Nachtkalender.lies(t), isNull, reason: t);
    }
    expect(Nachtkalender.serie({}), 0);
    expect(Nachtkalender.serie({'tag.2027-02-28': 1, 'tag.2027-02-27': 3, 'tag.2027-02-25': 3}), 2);
    expect(Nachtkalender.serie({'tag.2027-03-01': 1, 'tag.2027-02-28': 1}), 2);
    expect(Nachtkalender.serie({'tag.2027-02-27': 3}), 0);
  });

  for (final sprache in ['de', 'en']) {
    test('Alle Sätze lassen sich sagen ($sprache)', () async {
      final welt = _welt(sprache), l = await L.delegate.load(Locale(sprache));
      for (final h in welt.haeuser) {
        final e = Erzaehler(l, welt, h);
        for (final code in h.naechte) {
          final n = welt.nacht(code)!;
          // Dazu jede Art einmal, auch wenn sie in den mitgelieferten Nächten fehlt.
          for (final t in [e.tat(n), for (final s in n.saetze) e.satz(s), for (final a in Art.values) e.satz(Satz(a.spur ? -1 : 0, a, t: 1, a: 3, b: 2))]) {
            expect(t, isNot(anyOf(contains('null'), contains('{'), contains('  '))), reason: t);
            expect(t, matches(RegExp(r'^[A-ZÄÖÜ].*[.!?]$')), reason: t);
          }
        }
      }
    });
  }

  test('Ein Code kommt heil an; ein verstümmelter wird abgelehnt', () {
    final welt = _welt('de'), code = welt.haeuser.last.naechte.last, n = welt.nacht(code)!;
    expect(Nachtcode.schreibe(n), code);
    expect(code, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
    expect(welt.nacht(code.substring(0, code.length - 4)), isNull);
    expect(welt.nacht(''), isNull);
    expect(welt.nacht('Unfug!'), isNull);
    for (var i = 0; i < code.length; i += 7) {
      final kaputt = code.replaceRange(i, i + 1, code[i] == 'A' ? 'B' : 'A');
      final da = welt.nacht(kaputt);
      // Fällt der Fehler nicht auf, muss es trotzdem eine spielbare Nacht sein.
      if (da != null) expect(verdaechtig(puppen: da.puppen, tueren: da.tueren, ort: da.ort, wann: da.wann, saetze: da.saetze), [da.dieb]);
    }
  });

  test('Gleiche Zahl, gleiche Nacht', () {
    final h = _welt('de').haeuser[1];
    String code(int saat) => Nachtcode.schreibe(wuerfleNacht(saat, haus: h.nr, tueren: h.tueren, stufe: 1, dinge: h.dinge.length));
    expect(code(5), code(5));
    expect(code(5), isNot(code(6)));
  });
}
