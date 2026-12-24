import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ohrenzeuge/band.dart';
import 'package:mordakte/ohrenzeuge/kisten.dart';
import 'package:mordakte/ohrenzeuge/wuerfel.dart';

/// Gewürfelte Bänder: Jedes geht auf, bleibt kurz genug, und dieselbe Zahl gibt dasselbe Band.
void main() {
  final kisten = [for (final (i, n) in Kisten.namen.indexed) Kisten.lies(File('content/ohrenzeuge/$n.txt').readAsStringSync(), i)];

  void pruefe(Kiste k, Band b) {
    final t = Tonband(k, b);
    expect(t.spuren.length, inInclusiveRange(2, 6), reason: b.id);
    expect(t.dauer, inInclusiveRange(10000, 62000), reason: b.id);
    expect(b.fragen.length, inInclusiveRange(2, 4), reason: b.id);
    for (final f in b.fragen) {
      final namen = [for (final a in f.antworten) a.text.de];
      expect(namen.toSet().length, namen.length, reason: '${b.id}: ${f.text.de} $namen');
      if (f.art == Frageart.wahl) expect(f.antworten.length, inInclusiveRange(2, 4), reason: b.id);
    }
  }

  test('ein Jahr Bänder des Tages', () {
    var raeume = <String>{};
    for (var i = 0; i < 366; i++) {
      final (k, b) = LoseBaender.desTages(kisten, DateTime(2026, 12, 1 + i));
      pruefe(k, b);
      raeume = {...raeume, k.id};
    }
    expect(raeume, hasLength(LoseBaender.raeume));
  });

  test('siebenhundert lose Bänder', () {
    for (var saat = 0; saat < 100; saat++) {
      for (var schwer = 1; schwer <= 7; schwer++) {
        final (k, b) = LoseBaender.lose(kisten, saat, schwer);
        pruefe(k, b);
        expect(LoseBaender.lose(kisten, saat, schwer).$2.zeilen, b.zeilen);
        if (Platform.environment['ZEIGE'] != null && saat < 2) {
          // ignore: avoid_print
          print('${b.id} ${k.id} ${b.tempo} ${b.zeilen.join(' / ')}\n   ${[for (final f in b.fragen) '${f.text.de} ${f.art == Frageart.wahl ? f.antworten[f.richtig].text.de : f.art == Frageart.reihe ? [for (final a in f.antworten) a.text.de] : f.richtig}'].join('\n   ')}');
        }
      }
    }
  });
}
