import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/ferne.dart';
import 'package:mordakte/klang/geschichte.dart';
import 'package:mordakte/klang/regie.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show fernNamen;

void main() {
  test('Jede Atmosphäre hat ferne Laute, jeder Laut eine Datei, keiner kommt zweimal nacheinander', () {
    final atmosphaeren = {for (final a in akteKlang.values) a.atmosphaere, klangDetektei.atmosphaere, 'atmo_regen', 'atmo_morgen', ...kapitelOrt.values};
    expect(FerneLaute.passend.keys.toSet(), atmosphaeren);
    expect({for (final l in FerneLaute.passend.values) ...l}, fernNamen.keys.toSet());
    final f = FerneLaute(zufall: Random(7));
    for (final a in FerneLaute.passend.keys) {
      expect(File('assets/klang/musik/$a.ogg').existsSync(), isTrue, reason: a);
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
