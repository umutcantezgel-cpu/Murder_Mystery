import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/zeitung/ausgabe.dart';
import 'package:mordakte/zeitung/faelschung.dart';
import 'package:mordakte/zeitung/kreuzwort.dart';
import 'package:mordakte/zeitung/stand.dart';

void main() {
  final roh = (jsonDecode(File('content/zeitung/blatt.json').readAsStringSync()) as Map).cast<String, Object?>();

  for (final sprache in const ['de', 'en']) {
    test('Ein Jahr und ein Monat Zeitung ($sprache): jedes Gitter stimmt, nichts wiederholt sich von einem Tag auf den anderen', () {
      final v = Blattvorrat(roh, sprache), schluesse = <String>{}, aufmacher = <String, int>{};
      Ausgabe? davor;
      for (var i = 0; i < 396; i++) {
        final tag = DateTime(2026, 12, 1 + i), a = Ausgabe.vom(tag, v), k = a.kreuzwort;
        expect(a.nummer, i + 1);
        // Jedes Wort steht so im Gitter, wie es gehört, und keine zwei liegen aufeinander.
        for (final (w, e) in k.eintraege.indexed) {
          expect([for (final f in k.felder[w]) k.loesung[f]].join(), e.karte.gitter, reason: '$tag');
        }
        expect(k.eintraege.map((e) => e.karte.gitter).toSet().length, k.eintraege.length, reason: '$tag');
        expect(k.eintraege.length, greaterThanOrEqualTo(10), reason: '$tag');
        expect(k.woerterVon.values.every((w) => w.isNotEmpty && w.length <= 2), isTrue);
        expect([for (final f in k.schlussfelder) k.loesung[f]].join(), k.schluss.gitter, reason: '$tag');
        expect(k.schlussfelder.toSet().length, k.schluss.gitter.length);
        expect(k.eintraege.map((e) => e.karte.gitter), isNot(contains(k.schluss.gitter)), reason: 'Das Lösungswort steht schon im Gitter, $tag');
        // Die Unterschiede liegen weit genug auseinander, um sie zu treffen.
        expect(a.bild.unterschiede, hasLength(tag.weekday == DateTime.monday ? 5 : (tag.weekday == DateTime.sunday ? 9 : 7)));
        for (final (n, u) in a.bild.unterschiede.indexed) {
          expect(a.bild.treffer(u.mitte, const {}), n, reason: '$tag');
        }
        expect((a.kurz.length, a.anzeigen.length), (4, 5), reason: '$tag');
        expect(a.zweite.titel, isNot(a.aufmacher.titel), reason: '$tag');
        expect(fundstuecke.keys, containsAll([?a.aufmacher.ding, ?a.zweite.ding]));
        if (davor != null) {
          expect(a.aufmacher.titel, isNot(anyOf(davor.aufmacher.titel, davor.zweite.titel)), reason: '$tag');
          expect(a.kreuzwort.eintraege.map((e) => e.karte.gitter).toSet().intersection(davor.kreuzwort.eintraege.map((e) => e.karte.gitter).toSet()), isEmpty, reason: '$tag');
          expect(Ausgabe.gestern(tag, v).wort, davor.kreuzwort.schluss.wort);
        }
        schluesse.add(k.schluss.gitter);
        aufmacher.update(a.aufmacher.titel, (n) => n + 1, ifAbsent: () => 1);
        davor = a;
      }
      expect(schluesse.length, greaterThan(30));
      expect(aufmacher.values.reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(14));
    }, timeout: const Timeout(Duration(minutes: 4)));
  }

  test('An Festtagen hat die Zeitung ihren eigenen Aufmacher', () {
    final v = Blattvorrat(roh, 'de');
    expect(Ausgabe.vom(DateTime(2026, 12, 24), v).aufmacher.titel, 'Heute Abend brennt in jedem Fenster ein Licht');
    expect(Ausgabe.vom(DateTime(2027, 12, 24), v).aufmacher.titel, 'Heute Abend brennt in jedem Fenster ein Licht');
    expect(Ausgabe.vom(DateTime(2028, 2, 29), v).aufmacher.titel, 'Heute gibt es nicht, sagt das Rathaus');
  });

  test('Über die Detektei steht nur, was schon geschehen ist', () {
    final v = Blattvorrat(roh, 'de');
    String am(int tag, Set<String> geloest) => Ausgabe.vom(DateTime(2026, 12, tag), v, geloest: geloest).detektei;
    expect({for (var t = 1; t < 29; t++) am(t, const {})}, hasLength(1));
    final mitAkte = {for (var t = 1; t < 29; t++) am(t, const {'schlosskeller_09'})};
    expect(mitAkte, hasLength(2));
    expect(mitAkte.where((t) => t.contains('Schlosskeller')), hasLength(1));
  });

  test('Umlaute stehen im Gitter als zwei Buchstaben', () {
    expect([for (final w in const ['Türöffner', 'Straße', 'Äpfel']) Kreuzwort.gitterform(w)], ['TUEROEFFNER', 'STRASSE', 'AEPFEL']);
  });

  test('Original und Fälschung: Neben allem ist kein Treffer, und gefunden ist gefunden', () {
    final b = Faelschung.baue(5);
    expect(b.treffer(const Offset(-40, -40), const {}), isNull);
    expect(b.treffer(b.unterschiede.first.mitte, const {0}), isNull);
  });

  test('Der Stand behält den besseren Stempel, die erste Zeit und die Schnipsel', () {
    final m = MetaStore.memory(), vorher = m.sterneGesamt;
    m.zeitung.merkeKreuzwort('2026-12-24', 2, 300);
    m.zeitung.merkeKreuzwort('2026-12-24', 3, 40);
    m.zeitung.merkeKreuzwort('2026-12-24', 1, 10);
    expect((m.zeitung.kreuzwort('2026-12-24'), m.zeitung.sekundenKreuzwort('2026-12-24'), m.zeitung.gelesen('2026-12-24')), (3, 300, false));
    expect(m.sterneGesamt - vorher, 1);
    m.zeitung.merkeBild('2026-12-24', 3, 80);
    expect((m.zeitung.gelesen('2026-12-24'), m.sterneGesamt - vorher), (true, 3));
    m.zeitung.merkeEntwurf('2026-12-24', 'de', 'AB..C', 1, 77);
    for (final nr in const [4, 9, 4]) {
      m.zeitung.schneideAus(nr);
    }
    expect((m.zeitung.entwurf('2026-12-24', 'de'), m.zeitung.entwurf('2026-12-24', 'en')), (('AB..C', 1, 77), ('', 0, 0)));
    expect(m.zeitung.schnipsel, [4, 9]);
    final stand = abzeichenStand(m, kapitel: const []);
    expect((stand[Abzeichen.abonnent], stand[Abzeichen.schnipsel]), ((da: 1, von: 10), (da: 2, von: 25)));
  });

  test('Kaputte Stände werden übergangen', () {
    final s = Zeitungsstand({
      'tage': {'2026-12-24': [3, 1], '2026-12-23': 'x', '2026-12-22': [1, 2, 3, 4]},
      'entwurf': {'a': 3},
      'schnipsel': ['x', 2],
    });
    expect((s.kreuzwort('2026-12-24'), s.kreuzwort('2026-12-22'), s.schnipsel.length), (0, 1, 1));
  });
}
