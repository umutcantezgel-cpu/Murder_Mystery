import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/passagiere/aussage.dart';
import 'package:mordakte/passagiere/beruf.dart';
import 'package:mordakte/passagiere/tisch.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

Set<Merkmal> merkmale(int p) => {for (final m in Merkmal.values) if ((p * 7 + m.index * 3) % 5 < 2) m};

void main() {
  for (final (name, v) in [
    ('sechs', const Vorgabe(plaetze: 6, tricks: [Trick.schwindler], berufe: [Beruf.pianist, Beruf.buchhalter, Beruf.gouvernante, Beruf.sterndeuter, Beruf.zoellner, Beruf.lotse, Beruf.schneider, Beruf.taenzer])),
    ('acht', Vorgabe(plaetze: 8, tricks: const [Trick.schwindler, Trick.nachahmer], berufe: Beruf.values.take(10).toList())),
    ('neun', Vorgabe(plaetze: 9, tricks: const [Trick.schwindler, Trick.schwindler], seekrank: 1, berufe: Beruf.values.skip(3).take(11).toList())),
    ('zehn', Vorgabe(plaetze: 10, tricks: const [Trick.schwindler, Trick.fluesterer, Trick.nachahmer], stumme: 1, berufe: Beruf.values.skip(8).take(12).toList())),
    ('elf', Vorgabe(plaetze: 11, tricks: const [Trick.zwilling, Trick.zwilling, Trick.fluesterer, Trick.schwindler], berufe: Beruf.values.skip(8).take(14).toList())),
    ('zwoelf', Vorgabe(plaetze: 12, tricks: const [Trick.baron, Trick.nachahmer, Trick.schwindler, Trick.treuherz], seekrank: 1, vielleicht: true, berufe: Beruf.values.skip(6).take(16).toList())),
  ]) {
    test('Jeder Tisch hat genau eine Lösung: $name', () {
      final uhr = Stopwatch()..start();
      var gehoert = 0;
      const wieoft = 25;
      for (var saat = 0; saat < wieoft; saat++) {
        final t = loseTisch(v, RngRandom(Rng(saat)), kartei: 48, merkmale: merkmale);
        final rest = t.uebrig([for (final a in t.aussagen) ?a]);
        expect({for (final s in rest) s.blind}, {maske(t.blinde)});
        expect(rest, contains(t.wahrheit));
        expect(t.leute.toSet(), hasLength(v.plaetze));
        final w = math.Random(saat), reihe = [for (final a in t.aussagen) ?a]..shuffle(w);
        for (var k = 1; k <= reihe.length; k++) {
          if ({for (final s in t.uebrig(reihe.take(k))) s.blind}.length == 1) {
            gehoert += k;
            break;
          }
        }
      }
      print('$name: ${uhr.elapsedMilliseconds / wieoft} ms, gelöst nach ${gehoert / wieoft} von ${v.plaetze}');
    });
  }
}
