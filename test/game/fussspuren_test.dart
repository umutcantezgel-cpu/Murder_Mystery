// Leuchtende Fußspuren der Rückblende: folgen dem Weg, verblassen, und nach
// einem Neustart bleibt nichts Altes liegen.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/fussspuren.dart';

void main() {
  test('Abdrücke folgen dem Weg und verblassen', () {
    final s = Fussspuren();
    for (var i = 0; i <= 30; i++) {
      s.merke('a', i * 0.1, 0, i / 30);
    }
    expect(s.anzahl('a'), (3 / Fussspuren.schritt).floor());
    s.merke('a', 3, 0, 1 + Fussspuren.dauer);
    expect(s.anzahl('a'), 0);
  });

  test('ein Sprung oder eine zurückgestellte Uhr räumt die Spur ab', () {
    final s = Fussspuren()
      ..merke('a', 0, 0, 0)
      ..merke('a', 2, 0, 1);
    expect(s.anzahl('a'), greaterThan(0));
    s.merke('a', 12, 9, 1.1);
    expect(s.anzahl('a'), 0);
    s
      ..merke('a', 13, 9, 1.2)
      ..merke('a', 13.1, 9, 0);
    expect(s.anzahl('a'), 0);
  });
}
