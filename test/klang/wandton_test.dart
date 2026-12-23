import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/wandton.dart';

void main() {
  test('Der letzte Faden eines Kapitels endet in Dur, die davor bleiben offen', () {
    for (final gesamt in [1, 2, 3, 5, 9]) {
      expect(Wandton.melodie(gesamt, gesamt).last.$2, 78, reason: '$gesamt Fäden');
      for (var i = 1; i < gesamt; i++) {
        expect(Wandton.melodie(i, gesamt).last.$2, isNot(78), reason: 'Faden $i von $gesamt');
      }
    }
  });

  test('Benachbarte Karten haben verschiedene Töne', () {
    for (var i = 1; i < 60; i++) {
      expect(Wandton.note(i), isNot(Wandton.note(i + 1)));
    }
  });
}
