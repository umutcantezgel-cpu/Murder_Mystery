import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/bunterabend/zwischen.dart';

import 'mitspieler.dart';

void main() {
  final de = vorratVonPlatte('de').regeln, en = vorratVonPlatte('en').regeln;
  final namen = ['Ada', 'Ben', 'Cem', 'Dora', 'Emil', 'Fee', 'Gus', 'Hanne'];
  List<Object?> sitz(Iterable<String> wer) => ['sitz', for (final n in wer) [n.toLowerCase(), n]];
  List<Object?> los(int saat, {int laenge = 0, int folge = -1}) => ['los', saat, laenge, 1, <String>[], <int>[], <int>[], <String>[], <int>[], de.fassung, 'de', folge, 0];

  test('Ein kurzer Abend zu dritt: erst eine Frage, dann große Nummern, die letzte zählt doppelt', () {
    expect(en.fassung, de.fassung, reason: 'beide Sprachen haben dasselbe Programm');
    final t = Buntertisch(de), w = math.Random(3);
    bool tut(String von, List<Object?> was) => t.wende((von: von, was: was));
    tut('ada', sitz(['Ada']));
    expect(tut('ada', los(5)), isFalse, reason: 'allein ist es nur eine Probe');
    tut('ada', sitz(namen.take(3)));
    expect(tut('ada', los(5)), isTrue);
    expect((t.programm.length, t.programm.first, t.phase, t.andereFassung), (5, Nummernart.vonuns, Buntphase.ansage, false));
    for (final wer in ['ada', 'ben', 'cem']) {
      tut(wer, ['bereit', t.schritt]);
    }
    expect(t.phase, Buntphase.zwischen);
    expect(tut('ada', ['antwort', t.schritt, 3]), isFalse, reason: 'so viele sind es nicht');
    tut('ada', ['antwort', t.schritt, 1]);
    expect(tut('ada', ['antwort', t.schritt, 2]), isFalse, reason: 'gesagt ist gesagt');
    tut('ben', ['antwort', t.schritt, 2]);
    tut('cem', ['antwort', t.schritt, 1]);
    expect((t.phase, t.leute[1].stimmen), (Buntphase.aufloesung, 2));
    expect([for (final p in t.leute) p.punkte], [2, 1, 2]);
    var vorher = 0;
    while (t.laeuft) {
      if (t.phase == Buntphase.tafel) {
        final verteilt = t.leute.fold(0, (n, p) => n + p.punkte) - vorher;
        if (t.letzte) expect(verteilt.isEven, isTrue);
        expect(t.vorn[t.nr], isNotEmpty);
      }
      vorher = t.leute.fold(0, (n, p) => n + p.punkte);
      for (final wer in ['ada', 'ben', 'cem']) {
        if (zugFuer(t, wer, w) case final z?) tut(wer, z);
      }
    }
    expect((t.vorn.length, t.nummernlauf), (5, 3));
  });

  test('Auch wenn dauernd jemand kommt und geht, läuft jeder Abend durch, und überall steht dasselbe', () {
    final gesehen = <Nummernart>{};
    var groesster = 0;
    for (var saat = 0; saat < 250; saat++) {
      final w = math.Random(saat), a = Buntertisch(de), b = Buntertisch(en), folge = saat % 5 == 0 ? saat ~/ 5 % de.faelle.length : -1, laenge = folge >= 0 ? Abendlaenge.staffel.index : w.nextInt(3), unruhe = saat.isEven ? 12 : 60;
      var da = namen.take(2 + w.nextInt(7)).toList(), liste = <Object?>[];
      String bild(Buntertisch t) => [t.schritt, t.phase, t.nr, t.nummernlauf, t.nummer?.schritt, t.umgestellt, t.frage, t.lage, t.hinten, t.ort, t.funde, t.verdacht, ...t.programm, for (final p in t.leute) (p.id, p.punkte, p.siege, p.klein, p.stimmen)].join(',');
      bool zug(String von, List<Object?> was) {
        // So wie er über die Leitung geht.
        final z = (von: von.toLowerCase(), was: (jsonDecode(jsonEncode(was)) as List).cast<Object?>());
        expect(b.darf(z), a.darf(z));
        final gilt = a.wende(z);
        expect(b.wende(z), gilt);
        expect(bild(b), bild(a));
        if (gilt) liste.add([z.von, ...z.was]);
        return gilt;
      }

      zug('Ada', sitz(da));
      expect(zug(da.first, los(saat, laenge: laenge, folge: folge)), isTrue);
      var schritte = 0;
      while (a.laeuft) {
        if (++schritte > 20000) fail('Abend $saat hängt in ${a.phase} bei ${a.programm} ${a.nr}, es fehlen ${a.fehlen}');
        if (w.nextInt(unruhe) == 0) {
          final wer = namen[w.nextInt(namen.length)];
          da = da.contains(wer) ? [for (final n in da) if (n != wer) n] : ([...da, wer]..sort());
          if (da.isEmpty) da = ['Ada', 'Ben'];
          zug(da.first, sitz(da));
        }
        if (a.ruht || da.length < 2) {
          da = namen.take(2 + w.nextInt(3)).toList();
          zug(da.first, sitz(da));
        }
        final wer = da[w.nextInt(da.length)].toLowerCase();
        if (w.nextInt(20) == 0) {
          zug(wer, a.phase == Buntphase.nummer ? ['n', a.nummernlauf, 'ohne', a.nummer!.schritt] : ['ohne', a.schritt]);
        } else if (zugFuer(a, wer, w) case final z?) {
          expect(zug(wer, z), isTrue);
        }
      }
      gesehen.addAll(a.programm);
      expect(a.nr, a.programm.length - 1);
      expect(a.leute.every((p) => p.punkte <= a.hoechstpunkte), isTrue);
      groesster = math.max(groesster, [for (final z in liste) jsonEncode(z).length].reduce(math.max));
      // Wer später dazukommt, spielt die ganze Liste nach und landet an derselben Stelle.
      final neu = Buntertisch(de);
      for (final z in liste) {
        neu.wende((von: (z! as List).first as String, was: (z as List).skip(1).cast<Object?>().toList()));
      }
      expect(bild(neu), bild(a));
    }
    expect(gesehen, Nummernart.values.toSet());
    expect(groesster, lessThan(10000), reason: 'jeder Zug muss in eine Nachricht passen, die ganze Liste geht in Stücken');
  });

  test('Hinter dem Vorhang: Wer eine Nummer gewinnt, findet etwas, und Zeigen, Schweigen und der richtige Verdacht zählen', () {
    final namenDa = namen.take(3).toList(), t = Buntertisch(de), w = math.Random(8);
    bool tut(String von, List<Object?> was) => t.wende((von: von, was: was));
    tut('ada', sitz(namenDa));
    expect(tut('ada', los(5, laenge: Abendlaenge.staffel.index, folge: 0)), isTrue);
    expect((t.phase, t.folge, t.programm.length), (Buntphase.vorspiel, 0, 6));
    var gezeigt = 0;
    while (t.laeuft) {
      switch (t.phase) {
        case Buntphase.kulisse:
          final wer = t.hinten!, andere = ['ada', 'ben', 'cem'].firstWhere((n) => n != wer), punkte = t.leute[t.platz(wer)!].punkte;
          expect(tut(andere, ['schau', t.schritt, t.offeneOrte.first]), isFalse, reason: 'nur wer gewonnen hat');
          expect(tut(wer, ['zeig', t.schritt, 1]), isFalse, reason: 'erst schauen');
          expect(tut(wer, ['schau', t.schritt, t.offeneOrte.first]), isTrue);
          final zeigen = t.funde.length.isEven;
          expect(tut(wer, ['zeig', t.schritt, zeigen ? 1 : 0]), isTrue);
          expect((t.funde.last.wer, t.funde.last.gezeigt, t.phase == Buntphase.fund), (wer, zeigen, zeigen));
          expect(t.leute[t.platz(wer)!].punkte, punkte + (zeigen ? 1 : 0));
          if (zeigen) gezeigt++;
        case Buntphase.verdacht:
          final vorher = [for (final p in t.leute) p.punkte], tat = t.fall!.tat;
          expect(tut('ada', ['verdacht', t.schritt, t.fall!.leute]), isFalse, reason: 'so viele sind es nicht');
          tut('ada', ['verdacht', t.schritt, tat]);
          tut('ben', ['verdacht', t.schritt, (tat + 1) % 5]);
          tut('cem', ['verdacht', t.schritt, tat]);
          expect(t.phase, Buntphase.gestaendnis);
          expect([for (final (i, p) in t.leute.indexed) p.punkte - vorher[i]], [Buntertisch.richtigPunkte, 0, Buntertisch.richtigPunkte]);
        case final jetzt:
          for (final wer in ['ada', 'ben', 'cem']) {
            if (t.phase != jetzt) break;
            if (zugFuer(t, wer, w) case final z?) tut(wer, z);
          }
      }
    }
    expect((t.funde.length, gezeigt, {for (final f in t.funde) f.ort}.length), (6, 3, 6));
  });

  test('Punkte fürs Näherkommen, fürs Einigsein und für die Plätze', () {
    expect(naechste({'a': 0, 'b': 4, 'c': 4, 'd': 9}, genauZaehlt: true), {'a': 4, 'b': 2, 'c': 2, 'd': 0});
    expect(naechste({'a': 5, 'b': 7}), {'a': 3, 'b': 1});
    final kennung = ['a', 'b', 'c', 'd'];
    expect(einig({'a': 1, 'b': 1, 'c': 0}, (p) => kennung[p]), isA<({Map<String, int> punkte, Set<int> gewaehlt})>().having((e) => e.punkte, 'Punkte', {'a': 2, 'b': 3, 'c': 0}).having((e) => e.gewaehlt, 'gewählt', {1}));
    expect(einig({'a': 1, 'b': 2, 'c': 0}, (p) => kennung[p]).gewaehlt, isEmpty, reason: 'jede Person meint jemand anderen');
    expect(platzpunkte({'a': 12, 'b': 7, 'c': 7, 'd': 0, 'e': -1}), {'a': 5, 'b': 3, 'c': 3, 'd': 1, 'e': 1});
  });
}
