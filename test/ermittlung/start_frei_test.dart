// Der Anfang eines Kapitels: Der Detektiv kommt durch eine Tür herein, geht um Möbel und Leute herum und
// steht dann auf niemandem und verdeckt niemanden genau hinter sich.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('In jedem Kapitel fängt der Detektiv neben den Leuten an', () async {
    final alle = await Ermittlungen.verzeichnis();
    final drauf = <String>[], verdeckt = <String>[], gestossen = <String>[], ohneWeg = <String>[];
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: const {});
      final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht);
      final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
      final tuer = karte.wo;
      karte
        ..halte(still: true)
        ..trittEin();
      for (var i = 0; i < 160; i++) {
        karte.szenenSchritt(0.05);
        final o = karte.wo;
        if (!karte.raster.canStand(o.dx, o.dy, 0.1)) gestossen.add('$id: Wand bei $o');
        for (final p in karte.figurenAnsicht().npcs) {
          if (p.alive && (Offset(p.x, p.y) - o).distance < 0.5) gestossen.add('$id: ${p.id}');
        }
      }
      if ((karte.wo - tuer).distance < 1.5) ohneWeg.add(id);
      for (final p in karte.figurenAnsicht().npcs) {
        final dx = karte.wo.dx - p.x, dy = karte.wo.dy - p.y;
        if (dx.abs() < 0.6 && dy.abs() < 0.6) drauf.add('$id: ${p.id}');
        if (dx > 0.4 && dy > 0.4 && dx < 1.9 && dy < 1.9 && (dx - dy).abs() < 0.5) verdeckt.add('$id: ${p.id}');
      }
      await karte.dispose();
      s.dispose();
    }
    expect(gestossen.toSet(), isEmpty);
    // Wo es so eng ist oder die Leute im Weg stehen, steht man gleich da.
    expect(ohneWeg.length, lessThan(alle.kapitel.length ~/ 8), reason: ohneWeg.join(', '));
    expect(drauf, isEmpty);
    expect(verdeckt, isEmpty);
  });
}
