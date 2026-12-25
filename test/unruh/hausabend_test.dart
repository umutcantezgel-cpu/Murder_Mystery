import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart' show Zug;
import 'package:mordakte/unruh/hausabend.dart';
import 'package:mordakte/unruh/tisch.dart';

import 'hilfe.dart';

void main() {
  final namen = ['ada', 'ben', 'cem', 'dora', 'emil', 'fee', 'gus', 'hanne'];
  List<Object?> sitz(Iterable<String> wer) => ['sitz', for (final n in wer) [n, n.toUpperCase()]];
  List<Object?> plan(Hausabend t, String was, List<List<String>> teams, {int saat = 7}) => ['plan', t.schritt, was, saat, 'de', Haustisch.fassung, teams];

  test('Um die Wette: gemeinsam los, wer zuerst offen hat, gewinnt, und die anderen hören auf', () {
    final t = Hausabend();
    bool tut(String von, List<Object?> was) => t.wende((von: von, was: was));
    tut('', sitz(namen.take(5)));
    expect(tut('ada', plan(t, 'h4', [['ada', 'ben', 'cem', 'dora', 'emil']])), isFalse, reason: 'fünf passen nicht an einen Schrank');
    expect(tut('ada', plan(t, 'h4', [['ada', 'ben', 'cem'], ['dora']])), isFalse, reason: 'jemand fehlt');
    expect(tut('ada', plan(t, 'h4', [['ada', 'ben', 'cem', 'emil'], ['dora']])), isFalse, reason: 'allein ist keine Mannschaft');
    expect(tut('ada', plan(t, 'h4', [['ada', 'ben', 'cem'], ['dora', 'emil']])), isTrue);
    final [a, b] = t.tische;
    expect((a.amSchrank, b.amSchrank, t.mannschaft('emil')), ('ada', 'dora', 1));
    expect([for (final f in a.schrank!.faecher) f.werk], [for (final f in b.schrank!.faecher) f.werk], reason: 'beide haben denselben Schrank');
    expect('${a.schrank!.naechster(200)}', '${b.schrank!.naechster(200)}');
    for (final wer in ['ada', 'ben', 'cem', 'dora']) {
      tut(wer, abendgriff(t, wer, 200)!);
    }
    expect((a.phase, b.phase), (Hausphase.vorher, Hausphase.vorher), reason: 'Emil ist noch nicht so weit');
    tut('emil', abendgriff(t, 'emil', 200)!);
    expect((a.phase, b.phase), (Hausphase.spielt, Hausphase.spielt));
    expect(tut('ada', ['h', t.lauf, 1, 'tu', b.schritt, 0, 0, 0, 200, [0]]), isFalse, reason: 'an den fremden Schrank geht niemand');
    while (t.phase == Abendstand.laeuft) {
      final wer = ['dora', 'emil'].firstWhere((x) => abendgriff(t, x, 150) != null);
      tut(wer, abendgriff(t, wer, 150)!);
    }
    expect((t.phase, t.sieger, b.geschafft, a.phase, a.geschafft), (Abendstand.danach, 1, true, Hausphase.danach, false));
    expect(t.punkte, {'ada': 1, 'ben': 1, 'cem': 1, 'dora': 5, 'emil': 5});
    // Beim nächsten Mal steht jemand anderes vorn.
    expect(t.stelleAuf([['ada', 'ben', 'cem'], ['dora', 'emil']]), [['ben', 'ada', 'cem'], ['emil', 'dora']]);
  });

  test('Klemmt ein Schrank, spielt die andere Mannschaft weiter; wer allein übrig ist, geht hinüber', () {
    final t = Hausabend();
    bool tut(String von, List<Object?> was) => t.wende((von: von, was: was));
    tut('', sitz(namen.take(4)));
    tut('ada', plan(t, 'f2', [['ada', 'ben'], ['cem', 'dora']]));
    for (final wer in namen.take(4)) {
      tut(wer, abendgriff(t, wer, 200)!);
    }
    tut('ada', ['h', t.lauf, 0, 'aus', t.tische[0].schritt]);
    expect((t.phase, t.tische[0].phase, t.tische[1].phase), (Abendstand.laeuft, Hausphase.danach, Hausphase.spielt));
    tut('cem', ['h', t.lauf, 1, 'aus', t.tische[1].schritt]);
    expect((t.phase, t.sieger), (Abendstand.danach, null));

    tut('ada', plan(t, 'f2', [['ada', 'ben'], ['cem', 'dora']]));
    for (final wer in namen.take(4)) {
      tut(wer, abendgriff(t, wer, 200)!);
    }
    tut('', sitz(['ada', 'ben', 'cem']));
    expect((t.mannschaft('cem'), t.tische[0].sitze.length, t.tische[1].phase, t.phase), (0, 3, Hausphase.danach, Abendstand.laeuft));
    tut('', sitz(['ada', 'ben', 'cem', 'emil']));
    expect((t.mannschaft('emil'), t.tische[0].sitze.length), (0, 4));
    tut('', sitz(['ada', 'ben', 'cem', 'emil', 'fee']));
    expect(t.mannschaft('fee'), isNull, reason: 'kein Platz mehr, sie sieht zu');
  });

  test('Auch wenn dauernd jemand kommt und geht, hängt kein Abend, und überall steht dasselbe', () {
    for (final programm in [false, true]) {
      for (var saat = 0; saat < 150; saat++) {
        final w = Random(saat), a = Hausabend(imProgramm: programm), b = Hausabend(imProgramm: programm), zuege = <Zug>[], unruhe = saat.isEven ? 15 : 80;
        void tut(String von, List<Object?> was) {
          final z = (von: von, was: jsonDecode(jsonEncode(was)) as List<Object?>), ja = a.darf(z);
          expect(a.wende(z), ja);
          if (ja) zuege.add(z);
        }

        var da = namen.take(2 + w.nextInt(7)).toList();
        tut('', sitz(da));
        for (var runde = 0; runde < (programm ? 1 : 3); runde++) {
          if (a.sitze.length < 2) tut('', sitz(da = namen.take(2).toList()));
          final n = a.sitze.length;
          tut(da.first, plan(a, 'f${1 + w.nextInt(4)}', a.mische(zwei: n > 4 || n == 4 && w.nextBool(), saat: w.nextInt(1000)), saat: w.nextInt(1 << 30)));
          expect(a.phase, Abendstand.laeuft);
          var rest = 150;
          for (var i = 0; a.laeuft; i++) {
            expect(i, lessThan(3000), reason: 'Saat $saat hängt: ${a.phase} ${[for (final t in a.tische) (t.phase, t.sitze.length, t.fehlen)]}');
            if (w.nextInt(unruhe) == 0) {
              da = [...namen]..shuffle(w);
              da = (da.take(1 + w.nextInt(8)).toList())..sort();
              tut('', sitz(da));
              if (a.phase == Abendstand.laeuft) expect({for (final t in a.tische) for (final (id, _) in t.sitze) id}.every(da.contains), isTrue);
              expect([for (final t in a.tische) ...t.sitze].length, {for (final t in a.tische) ...t.sitze}.length, reason: 'niemand sitzt an zwei Schränken');
              continue;
            }
            if (a.ruht) {
              tut('', sitz(da = namen.take(2 + w.nextInt(3)).toList()));
              continue;
            }
            final wer = da[w.nextInt(da.length)];
            if (a.phase == Abendstand.danach) {
              tut(wer, [a.bereit(wer) && w.nextInt(5) == 0 ? 'ohne' : 'bereit', a.schritt]);
              continue;
            }
            rest = max(20, rest - (w.nextInt(6) == 0 ? 1 : 0));
            final m = a.mannschaft(wer);
            if (m != null && w.nextInt(200) == 0) {
              tut(wer, ['h', a.lauf, m, 'aus', a.tische[m].schritt]);
            } else if (abendgriff(a, wer, rest) case final z?) {
              tut(wer, z);
            }
          }
          expect(a.punkte.values.every((p) => a.sieger == null ? p < 5 : p > 0), isTrue);
        }
        zuege.forEach(b.wende);
        String bild(Hausabend t) => [t.phase, t.schritt, t.lauf, t.sieger, t.punkte, for (final x in t.tische) (x.schritt, x.phase, x.sitze, x.faecherOffen, x.schrank!.fehler)].join('|');
        expect(bild(b), bild(a));
      }
    }
  });
}
