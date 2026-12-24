import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/ferne.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/quellen.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show fernNamen, gaesteNamen, musikDatei;
import 'package:mordakte_klang/src/musik/atmosphaeren.dart' show stereoAtmosphaeren;

void main() {
  test('Jede Atmosphäre hat ferne Laute, jeder Laut eine Datei, keiner kommt zweimal nacheinander', () {
    expect(FerneLaute.passend.keys.toSet(), {...stereoAtmosphaeren.keys, ...gaesteNamen});
    // Was die Regie sich wünscht, gibt es auch.
    expect(FerneLaute.passend.keys, containsAll({for (final a in akteKlang.values) a.atmosphaere, klangDetektei.atmosphaere, ...kapitelOrt.values, ...Klangquellen.raumklang.values}));
    expect({for (final l in FerneLaute.passend.values) ...l}, fernNamen.keys.toSet());
    final f = FerneLaute(zufall: Random(7));
    for (final a in FerneLaute.passend.keys) {
      expect(File('assets/klang/${musikDatei(a)}').existsSync(), isTrue, reason: a);
      // Wo ein ganzer Saal den Atem anhält, klingt auch von fern nichts.
      if (FerneLaute.passend[a]!.isEmpty) {
        expect(f.naechster(a), isNull, reason: a);
        continue;
      }
      String? zuvor;
      for (var i = 0; i < 30; i++) {
        final l = f.naechster(a)!;
        expect(File('assets/klang/musik/${l.datei}.ogg').existsSync(), isTrue, reason: l.datei);
        expect(l.lage.abs(), inInclusiveRange(0.25, 0.8));
        if (FerneLaute.passend[a]!.length > 1) expect(l.name, isNot(zuvor));
        zuvor = l.name;
      }
    }
    expect(f.naechster(null), isNull);
    expect(f.pause().inSeconds, inInclusiveRange(32, 90));
  });
}
