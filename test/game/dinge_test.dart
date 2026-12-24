// Dinge der Spielwelt, die man selbst benutzt: Möbel gehen auf und bleiben
// offen, Türen lassen sich abschließen und aufschließen.
import 'package:flame/game.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  (ProbeSzene, MordakteGame) spiel(String akte, (double, double) start) {
    final s = ProbeSzene(klassenDaten(akte), start: start);
    addTearDown(s.dispose);
    return (s, MordakteGame(session: s)..onGameResize(Vector2(844, 390)));
  }

  void lauf(MordakteGame g, double sekunden) {
    for (var t = 0.0; t < sekunden; t += 1 / 60) {
      g.update(1 / 60);
    }
  }

  test('Ein Möbel geht auf, bleibt offen und geht wieder zu', () {
    final (s, g) = spiel('ravensmoor', (12.5, 5.0));
    lauf(g, 0.2);
    expect(g.dingGrad(10, 2), 0);
    s.dinge[(10, 2)] = DingStand.offen;
    lauf(g, 0.3);
    expect(g.dingGrad(10, 2), inExclusiveRange(0, 1));
    lauf(g, 1);
    expect(g.dingGrad(10, 2), 1);
    s.dinge.clear();
    lauf(g, 1);
    expect(g.dingGrad(10, 2), 0);
  });

  test('Ein geladener Spielstand zeigt offene Möbel sofort offen', () {
    final (s, g) = spiel('ravensmoor', (12.5, 5.0));
    s.dinge[(10, 2)] = DingStand.offen;
    lauf(g, 0.05);
    expect(g.dingGrad(10, 2), 1);
  });

  test('Antippen führt hin und benutzt das Möbel', () {
    final (s, g) = spiel('ravensmoor', (12.5, 5.0));
    s.benutzbar[(10, 2)] = 'Öffnen';
    lauf(g, 6);
    expect(g.tippen(g.worldToScreen(10.5, 2.5, 0.5)), isTrue);
    lauf(g, 6);
    expect(s.benutzt, [(10, 2)]);
    expect(g.target.value?.label, 'Öffnen');
  });

  test('Unterwegs zum angetippten Möbel fasst die Taste keine Tür an, an der der Weg vorbeiführt', () {
    final (s, g) = spiel('ravensmoor', (13.5, 6.3));
    s.benutzbar[(10, 2)] = 'Öffnen';
    // Die Tür liegt direkt neben dem Detektiv und wäre sonst gemeint.
    s.benutzbar[(13, 7)] = 'Schließen';
    lauf(g, 6);
    expect(g.target.value?.label, 'Schließen');
    expect(g.tippen(g.worldToScreen(10.5, 2.5, 0.5)), isTrue);
    g.triggerAction();
    expect(s.benutzt, isEmpty);
    lauf(g, 6);
    expect(s.benutzt, [(10, 2)]);
  });

  test('Eine abgeschlossene Tür sperrt den Weg, eine aufgeschlossene nicht', () {
    // Küche und Keller hängen nur an dieser einen Tür.
    final (s, g) = spiel('ravensmoor', (23.5, 3.5));
    lauf(g, 6);
    final keller = g.worldToScreen(26.5, 3.5);
    s.dinge[(24, 3)] = DingStand.verschlossen;
    lauf(g, 0.1);
    expect(g.tippen(keller), isFalse);
    s.benutzbar[(24, 3)] = 'Aufschließen';
    lauf(g, 0.1);
    expect(g.target.value?.label, 'Aufschließen');
    g.triggerAction();
    expect(s.benutzt, [(24, 3)]);
    s.dinge.remove((24, 3));
    lauf(g, 0.1);
    expect(g.tippen(keller), isTrue);
  });
}
