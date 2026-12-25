import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/kabinett/gemeinsam/tisch.dart';
import 'package:mordakte/kabinett/werkstatt.dart';

void main() {
  final roh = jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, frische = Werkstatt(roh, 'de').frische;
  final namen = ['Ada', 'Ben', 'Cem', 'Dora', 'Emil', 'Fee', 'Gus', 'Hanne'];

  List<Object?> sitz(Iterable<String> wer) => ['sitz', for (final n in wer) [n.toLowerCase(), n]];
  List<Object?> los(int saat, {int runden = 3, int stufe = 1}) => ['los', saat, runden, stufe, true, Wetttisch(frische: frische).fassung];

  test('Beide Sprachen haben dieselben Schubladen, und keine davon ist zum Hinhören', () {
    final t = Wetttisch(frische: frische);
    expect(Wetttisch(frische: Werkstatt(roh, 'en').frische).fassung, t.fassung);
    expect(Wetttisch.ungeeignet.difference(frische.toSet()), isEmpty, reason: 'kein Tippfehler in der Liste');
    expect(t.arten.length, greaterThan(20));
  });

  test('Eine Runde zu dritt: Schublade, lösen, Punkte', () {
    final t = Wetttisch(frische: frische);
    bool tut(String von, List<Object?> was) => t.wende((von: von, was: was));
    tut('ada', sitz(['Ada']));
    expect(tut('ada', los(5)), isFalse, reason: 'allein geht es nicht');
    tut('ada', sitz(namen.take(3)));
    expect(tut('ada', los(5)), isTrue);
    final erste = t.waehlt, andere = [for (final m in t.leute) if (m.id != erste) m.id];
    expect(tut(andere[0], ['lade', t.schritt, 0]), isFalse);
    expect(tut(erste, ['lade', t.schritt, 3]), isFalse);
    final art = t.auswahl[1];
    expect(tut(erste, ['lade', t.schritt, 1]), isTrue);
    expect((t.phase, t.aufgabe.art, t.gefunden), (Wettphase.loesen, art, false));
    expect(tut(erste, ['geloest', t.schritt, 3, 40]), isTrue);
    expect(tut(erste, ['geloest', t.schritt, 3, 10]), isFalse, reason: 'fertig ist fertig');
    expect((t.gefunden, t.fehlen.length), (true, 2));
    expect(tut(andere[0], ['ohne', t.schritt]), isFalse, reason: 'wer noch knobelt, drängelt nicht');
    tut(andere[0], ['geloest', t.schritt, 1, 25]);
    tut(andere[1], ['geloest', t.schritt, 0, 60]);
    int punkte(String id) => t.leute[t.platz(id)!].punkte;
    expect(t.phase, Wettphase.stand);
    expect((punkte(erste), punkte(andere[0]), punkte(andere[1])), (4, 3, 0));
    expect((t.leute[t.platz(erste)!].sauber, t.leute[t.platz(andere[0])!].siege), (1, 1));
    for (final m in [...t.leute]) {
      tut(m.id, ['fertig', t.schritt]);
    }
    expect((t.phase, t.runde, t.waehlt), (Wettphase.aussuchen, 1, andere[1]), reason: 'wer hinten liegt, sucht aus');
    expect(t.auswahl, isNot(contains(art)));
  });

  test('Auch wenn dauernd jemand kommt und geht, bleibt das Spiel nie stehen und überall steht dasselbe', () {
    for (var saat = 0; saat < 300; saat++) {
      final w = math.Random(saat), a = Wetttisch(frische: frische), b = Wetttisch(frische: [...frische]);
      var da = namen.take(2 + w.nextInt(7)).toList();
      String bild(Wetttisch t) => [t.schritt, t.phase, t.runde, if (t.laeuft) ...[t.waehlt, t.auswahl], if (t.phase == Wettphase.loesen) t.aufgabe, for (final m in t.leute) (m.id, m.punkte, m.sekunden)].join(',');
      void zug(String von, List<Object?> was) {
        final z = (von: von.toLowerCase(), was: was);
        expect(b.darf(z), a.darf(z));
        expect(b.wende(z), a.wende(z));
        expect(bild(b), bild(a));
      }

      zug('Ada', sitz(da));
      zug(da.first, los(saat, runden: const [3, 5, 7][w.nextInt(3)], stufe: const [1, 3, 4][w.nextInt(3)]));
      var schritte = 0;
      while (a.laeuft) {
        if (++schritte > 3000) fail('Spiel $saat hängt in ${a.phase}, es fehlen ${a.fehlen}');
        if (w.nextInt(9) == 0) {
          final wer = namen[w.nextInt(namen.length)];
          da = da.contains(wer) ? [for (final n in da) if (n != wer) n] : ([...da, wer]..sort());
          if (da.isEmpty) da = ['Ada', 'Ben'];
          zug(da.first, sitz(da));
        }
        if (a.ruht) {
          da = namen.take(3).toList();
          zug(da.first, sitz(da));
        }
        if (!a.laeuft) break;
        final wer = da[w.nextInt(da.length)], nr = a.schritt, ohne = w.nextInt(8) == 0;
        switch (a.phase) {
          case Wettphase.aussuchen:
            zug(wer, ohne ? ['ohne', nr] : ['lade', nr, w.nextInt(3)]);
          case Wettphase.loesen:
            zug(wer, ohne ? ['ohne', nr] : ['geloest', nr, w.nextInt(4), 1 + w.nextInt(120)]);
          case Wettphase.stand:
            zug(wer, [ohne ? 'ohne' : 'fertig', nr]);
          case Wettphase.ende:
        }
      }
      expect(a.leute.every((m) => m.punkte <= a.hoechstpunkte), isTrue);
    }
  });
}
