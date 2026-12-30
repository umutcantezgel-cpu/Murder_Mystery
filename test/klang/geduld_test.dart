import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/geduld.dart';

void main() {
  test('Was nicht zu holen war, wird mit jedem Mal seltener verlangt', () {
    var jetzt = DateTime(2026);
    final g = Geduld(uhr: () => jetzt);
    var anfragen = 0;
    // Zehn Minuten lang will die Uhr zehnmal in der Sekunde ticken.
    for (var i = 0; i < 6000; i++) {
      if (g.darf('uhr.ogg')) {
        anfragen++;
        g.scheitert('uhr.ogg');
      }
      jetzt = jetzt.add(const Duration(milliseconds: 100));
    }
    expect(anfragen, inInclusiveRange(5, 9));
    expect(g.darf('regen.ogg'), isTrue, reason: 'andere Dateien sind nicht betroffen');
    g.klappt('uhr.ogg');
    expect(g.darf('uhr.ogg'), isTrue);
  });
}
