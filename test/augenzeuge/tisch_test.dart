import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/augenzeuge/gemeinsam/tisch.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';

void main() {
  final vorrat = Zeugenvorrat(jsonDecode(File('content/augenzeuge/vorrat.json').readAsStringSync()) as Map<String, dynamic>, 'de');
  final namen = ['Ada', 'Ben', 'Cem', 'Dora', 'Emil', 'Fee', 'Gus', 'Hanne'];

  List<Object?> sitz(Iterable<String> wer) => ['sitz', for (final n in wer) [n.toLowerCase(), n]];
  List<Object?> los(int saat, {int male = 1}) => ['los', saat, male, 90, const <int>[], Zeugentisch.fassung(vorrat)];

  test('Eine Runde zu dritt: Punkte fürs Bauen und der Schnitt fürs Beschreiben', () {
    final t = Zeugentisch(vorrat: vorrat);
    bool tut(String von, List<Object?> was) => t.wende((von: von, was: was));
    expect(tut('ada', sitz(['Ada'])), isTrue);
    expect(tut('ada', los(5)), isFalse, reason: 'allein geht es nicht');
    tut('ada', sitz(namen.take(3)));
    expect(tut('ada', los(5)), isTrue);
    final zeuge = t.zeuge, andere = [for (final m in t.leute) if (m.id != zeuge) m.id];
    expect(tut(andere.first, ['gesehen', t.schritt]), isFalse);
    final regel = t.vorgabe;
    expect(tut(zeuge, ['andere', t.schritt]), isTrue);
    expect(t.vorgabe, isNot(regel));
    expect(tut(zeuge, ['gesehen', t.schritt]), isTrue);
    final genau = t.ziel, daneben = genau.fast(math.Random(1), 4);
    expect(tut(zeuge, ['bild', t.schritt, genau.kennung]), isFalse, reason: 'wer beschreibt, baut nicht');
    expect(tut(andere[0], ['bild', t.schritt, Gesicht(weiblich: !genau.weiblich, haut: genau.haut, teile: List.filled(8, 0)).kennung]), isFalse);
    expect(tut(andere[0], ['bild', t.schritt, genau.kennung]), isTrue);
    expect(tut(andere[0], ['bild', t.schritt, daneben.kennung]), isFalse, reason: 'abgegeben ist abgegeben');
    expect(tut(andere[1], ['bild', t.schritt, daneben.kennung]), isTrue);
    expect(t.phase, Zeugenphase.galerie);
    int punkte(String id) => t.leute[t.platz(id)!].punkte;
    expect((punkte(andere[0]), punkte(andere[1]), punkte(zeuge)), (8, 4, 6));
    for (final m in [...t.leute]) {
      tut(m.id, ['fertig', t.schritt]);
    }
    expect((t.phase, t.runde), (Zeugenphase.zug, 1));
    expect(t.zeuge, isNot(zeuge));
  });

  test('Auch wenn dauernd jemand kommt und geht, bleibt das Spiel nie stehen und überall steht dasselbe', () {
    for (var saat = 0; saat < 300; saat++) {
      final w = math.Random(saat), a = Zeugentisch(vorrat: vorrat), b = Zeugentisch(vorrat: Zeugenvorrat(jsonDecode(File('content/augenzeuge/vorrat.json').readAsStringSync()) as Map<String, dynamic>, 'en'));
      var da = namen.take(2 + w.nextInt(6)).toList();
      void zug(String von, List<Object?> was) {
        final z = (von: von.toLowerCase(), was: was);
        expect(b.darf(z), a.darf(z));
        expect(b.wende(z), a.wende(z));
        expect((b.schritt, b.phase, b.runde, b.vorgabe, [for (final m in b.leute) m.punkte].join(',')), (a.schritt, a.phase, a.runde, a.vorgabe, [for (final m in a.leute) m.punkte].join(',')));
      }

      zug('Ada', sitz(da));
      zug(da.first, los(saat, male: 1 + w.nextInt(2)));
      var schritte = 0;
      while (a.laeuft) {
        if (++schritte > 2000) fail('Spiel $saat hängt in ${a.phase}, es fehlen ${a.fehlen}');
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
        final wer = da[w.nextInt(da.length)], nr = a.schritt;
        switch (a.phase) {
          case Zeugenphase.zug:
            zug(wer, [w.nextInt(8) == 0 ? 'ohne' : (w.nextInt(4) == 0 ? 'andere' : 'gesehen'), nr]);
          case Zeugenphase.bauen:
            zug(wer, w.nextInt(8) == 0 ? ['ohne', nr] : ['bild', nr, a.ziel.fast(w, w.nextInt(6)).kennung]);
          case Zeugenphase.galerie:
            zug(wer, [w.nextInt(8) == 0 ? 'ohne' : 'fertig', nr]);
          case Zeugenphase.ende:
        }
      }
      expect(a.leute.every((m) => m.punkte <= a.hoechstpunkte), isTrue);
      expect(a.album.every((r) => !r.bilder.containsKey(r.zeuge)), isTrue);
    }
  });
}
