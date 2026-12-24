// Das erste Bild eines Kapitels: Der Detektiv steht auf niemandem und verdeckt niemanden genau hinter sich.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('In jedem Kapitel fängt der Detektiv neben den Leuten an', () async {
    final alle = await Ermittlungen.verzeichnis();
    final drauf = <String>[], verdeckt = <String>[];
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: const {});
      final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht);
      final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
      for (final p in karte.figurenAnsicht().npcs) {
        final dx = karte.wo.dx - p.x, dy = karte.wo.dy - p.y;
        if (dx.abs() < 0.6 && dy.abs() < 0.6) drauf.add('$id: ${p.id}');
        if (dx > 0.4 && dy > 0.4 && dx < 1.9 && dy < 1.9 && (dx - dy).abs() < 0.5) verdeckt.add('$id: ${p.id}');
      }
      await karte.dispose();
      s.dispose();
    }
    expect(drauf, isEmpty);
    expect(verdeckt, isEmpty);
  });
}
