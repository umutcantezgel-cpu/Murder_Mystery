import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/stand.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart' show Zug;

void main() {
  final roh = jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>;
  final de = Alibivorrat(roh, 'de'), en = Alibivorrat(roh, 'en');
  final strich = packe(const [Offset(0.1, 0.1), Offset(0.5, 0.4)]);

  /// Alles, was auf dem Tisch liegt, unabhängig von der Sprache.
  String bild(Alibitisch t) => [
    t.schritt,
    t.mitgenommen,
    if (t.spiel case final s?) ...[s.phase, s.runde, s.frage, s.zug, s.r.falsch, s.r.richtig, s.r.reihe, s.r.rollen, s.r.auswahl, s.r.stimmen, s.r.striche.length, s.leer, [for (final l in s.leute) (l.gast, l.dazu)]],
  ].join('|');

  List<Object?> sitz(Iterable<String> wer) => ['sitz', for (final w in wer) [w, w.toUpperCase()]];
  List<Object?> los(int saat, {int runden = 3, List<String> arten = const ['verhoer', 'skizze', 'geschichten']}) => ['los', saat, runden, arten, const <Object?>[], Alibitisch.fassung(de)];

  test('Ein deutsches und ein englisches Gerät kommen mit denselben Zügen zum selben Ergebnis, egal wer kommt, geht oder drängelt', () {
    var beendet = 0, neu = 0, spaet = 0;
    for (var saat = 0; saat < 300; saat++) {
      final zufall = Random(saat), a = Alibitisch(vorrat: de), b = Alibitisch(vorrat: en), da = {for (var i = 0; i < 3 + zufall.nextInt(6); i++) 'p$i'};
      bool zug(String von, List<Object?> was) {
        // Unterwegs wird aus jedem Zug Text.
        final Zug hin = (von: von, was: was), an = (von: von, was: jsonDecode(jsonEncode(was)) as List<Object?>);
        final ging = a.wende(hin);
        expect(b.wende(an), ging);
        expect(bild(b), bild(a));
        return ging;
      }

      expect(zug('p0', los(saat)), isFalse, reason: 'noch sitzt niemand');
      expect(zug('p0', sitz(da)), isTrue);
      expect(zug('p0', los(saat, arten: const ['quatsch'])), isFalse);
      expect(zug('fremd', los(saat)), isFalse);
      expect(zug('p0', los(saat)), isTrue);
      var i = 0;
      while (a.spiel!.phase != Alibiphase.ende && i++ < 4000) {
        final s = a.spiel!;
        // Manchmal steht jemand auf oder setzt sich dazu.
        if (zufall.nextInt(60) == 0) {
          final wer = 'p${zufall.nextInt(9)}';
          da.contains(wer) && da.length > 1 ? da.remove(wer) : da.add(wer);
          if (da.length <= 8) zug('p0', sitz(da.toList()..sort()));
          if (da.length > 8) da.remove(wer);
          if (a.mitgenommen != null) neu++;
          continue;
        }
        if (a.ruht) {
          final vorher = bild(a);
          for (final x in da) {
            expect(zug(x, ['fertig', a.schritt]) || zug(x, ['weiter', a.schritt]), isFalse, reason: 'zu zweit ruht das Spiel');
          }
          expect(bild(a), vorher);
          da.add('p${zufall.nextInt(8)}');
          zug('p0', sitz(da.toList()..sort()));
          continue;
        }
        expect(s.leer.contains(s.r.falsch) && s.phase.index < Alibiphase.stimmen.index, isFalse, reason: 'ohne falsches Alibi gibt es nichts zu finden');
        // Nur bei einer Karte für alle gibt es niemanden, auf den der Tisch wartet.
        expect(a.fehlen.isEmpty, s.phase == Alibiphase.fragen && s.jetzt.wen == null, reason: '${s.phase}');
        final wer = da.elementAt(zufall.nextInt(da.length)), nr = a.schritt;
        switch (s.phase) {
          case Alibiphase.karten || Alibiphase.stand:
            zug(wer, [zufall.nextInt(12) == 0 ? 'ohne' : 'fertig', nr]);
          case Alibiphase.fragen:
            zug(wer, [const ['weiter', 'weiter', 'weiter', 'andere', 'genug'][zufall.nextInt(5)], nr]);
          case Alibiphase.zeichnen:
            expect(zug(wer, ['strich', nr, 'Unfug!']), isFalse);
            zug(wer, zufall.nextInt(12) == 0 ? ['ohne', nr] : ['strich', nr, strich]);
          case Alibiphase.beraten:
            expect(zug(wer, ['stimme', nr, wer]), isFalse, reason: 'niemand verdächtigt sich selbst');
            zug(wer, zufall.nextInt(12) == 0 ? ['ohne', nr] : ['stimme', nr, da.elementAt(zufall.nextInt(da.length))]);
          case Alibiphase.raten:
            zug(wer, zufall.nextInt(6) == 0 ? ['ohne', nr] : ['rate', nr, s.r.auswahl[zufall.nextInt(8)]]);
          default:
            fail('${s.phase} gibt es an vielen Geräten nicht');
        }
        if (a.schritt != nr && zug(wer, ['weiter', nr])) fail('ein Zug zu einem alten Schritt gilt nicht mehr');
      }
      final s = a.spiel!;
      if (s.phase == Alibiphase.ende) beendet++;
      if (s.leute.length > 3 && s.leute.any((t) => t.dazu.length != s.runden)) fail('Jede Runde steht bei allen: ${[for (final t in s.leute) t.dazu]}');
      if (s.leute.last.dazu.take(1).firstOrNull == 0) spaet++;
      expect(zug(da.first, los(saat + 1)), da.length >= 3, reason: 'die Revanche');
    }
    expect(beendet, 300);
    expect(neu, greaterThan(5));
    expect(spaet, greaterThan(20));
  });

  test('Ein anderer Vorrat fällt auf, und wer zusieht, kann nichts verderben', () {
    final t = Alibitisch(vorrat: de)..wende((von: 'a', was: sitz(['a', 'b', 'c'])));
    t.wende((von: 'a', was: ['los', 1, 3, ['skizze'], const <Object?>[], '7.7']));
    expect(t.andereFassung, isTrue);
    expect(t.wende((von: 'a', was: sitz(['a', 'b', 'c', 'd']))), isTrue);
    expect((t.platz('d'), t.dabei('d')), (3, false));
    expect(t.wende((von: 'd', was: ['fertig', t.schritt])), isFalse);
    for (final w in ['a', 'b', 'c']) {
      expect(t.wende((von: w, was: ['fertig', t.schritt])), isTrue);
    }
    expect(t.spiel!.phase, Alibiphase.zeichnen);
    expect(t.spiel!.zuege, 9);
    expect(t.wende((von: 'd', was: ['strich', t.schritt, strich])), isFalse);
  });
}
