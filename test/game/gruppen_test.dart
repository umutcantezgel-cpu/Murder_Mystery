// Wer beieinander steht, plaudert: Einteilung, Blick und Tätigkeit.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/scene/gruppen.dart';

void main() {
  Stehende f(String id, double x, double y, {bool steht = true}) => (id: id, x: x, y: y, steht: steht);
  bool gleich(Stehende a, Stehende b) => true;

  test('nur wer nah steht und nicht läuft, gehört zur Runde', () {
    final g = Gruppen()..stelle([f('a', 0, 0), f('b', 1, 0), f('c', 9, 9), f('d', 1, 1, steht: false)], gleich);
    expect(g.mitglieder('a'), ['a', 'b']);
    expect(g.inRunde('c'), isFalse);
    expect(g.inRunde('d'), isFalse);
    g.stelle([f('a', 0, 0), f('b', 1, 0)], (a, b) => false);
    expect(g.inRunde('a'), isFalse, reason: 'eine Wand trennt sie');
  });

  test('ein voller Saal zerfällt in kleine Runden', () {
    final alle = [for (var i = 0; i < 20; i++) f('p$i', (i % 5) * 2.0, (i ~/ 5) * 2.0)];
    final g = Gruppen()..stelle(alle, gleich);
    for (final p in alle) {
      expect(g.mitglieder(p.id).length, inInclusiveRange(1, Gruppen.groesste));
      for (final q in g.mitglieder(p.id)) {
        expect(g.mitglieder(q), g.mitglieder(p.id));
      }
    }
  });

  test('es redet höchstens einer, und niemand dreht der Kamera den Rücken zu', () {
    final g = Gruppen()..stelle([f('a', 0, 0), f('b', -1, -1), f('c', 1, 0)], gleich);
    final gesehen = <Taetigkeit>{};
    for (var t = 0.0; t < 200; t += 0.5) {
      final tun = [for (final id in ['a', 'b', 'c']) g.plausch(id, t)?.$1];
      expect(tun.where((x) => x == Taetigkeit.reden).length, lessThanOrEqualTo(1));
      gesehen.addAll(tun.nonNulls);
      for (final id in ['a', 'b', 'c']) {
        expect((g.blick(id, t) - Gruppen.kamera).abs(), lessThan(math.pi / 2));
      }
    }
    expect(gesehen, {Taetigkeit.reden, Taetigkeit.zuhoeren, Taetigkeit.lachen});
  });
}
