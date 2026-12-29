import 'dart:math' as math;
import 'dart:ui' show Offset, Path;

/// Etwas, das man aus schwarzem Papier schneidet: ein Umriss in einem Feld von 100 mal 125, einmal herum im Uhrzeigersinn.
/// [ecken]: Nummern der Punkte, an denen der Schnitt einen Knick macht. [luft]: Schlitze und Löcher im Inneren, die beim Herausfallen aufgehen.
class Scherenmotiv {
  const Scherenmotiv(this.punkte, {this.ecken = const {}, this.luft = const []});

  final List<(double, double)> punkte;
  final Set<int> ecken;
  final List<Papierluft> luft;

  static const breit = 100.0, hoch = 125.0;

  Path get pfad {
    final p = [for (final (x, y) in punkte) Offset(x, y)], n = p.length, weg = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n; i++) {
      final a = p[(i - 1 + n) % n], b = p[i], c = p[(i + 1) % n], d = p[(i + 2) % n];
      final k1 = ecken.contains(i) ? b + (c - b) / 3 : b + (c - a) / 6, k2 = ecken.contains((i + 1) % n) ? c - (c - b) / 3 : c - (d - b) / 6;
      weg.cubicTo(k1.dx, k1.dy, k2.dx, k2.dy, c.dx, c.dy);
    }
    return weg..close();
  }

  /// Der Umriss in gleich großen Schritten von [je].
  List<Offset> umriss(double je) {
    final m = pfad.computeMetrics().first, n = (m.length / je).round();
    return [for (var i = 0; i < n; i++) m.getTangentForOffset(m.length * i / n)!.position];
  }

  static const alle = <String, Scherenmotiv>{
    // Eine junge Frau mit hochgestecktem Haar und einem Kopfhörer.
    'hedda': Scherenmotiv(
      [
        (62, 125), (80, 119), (75, 108), (63, 99), (57, 92), (56, 85), (59, 81.6), (66, 80.6), (69.6, 77.4), (69, 73.4), //
        (71.6, 70.8), (70.6, 68.4), (72.6, 66.2), (71.4, 62.4), (77.6, 59.6), (76, 56.4), (70.8, 48), (70, 43.4), (71, 37), (69.6, 31), //
        (73, 24), (66, 14), (55, 9.6), (51, 6.6), (45, 6.8), (42, 9.6), (35, 9), (27, 3), (16, 5), (10, 14), //
        (13, 24), (20, 28.6), (18, 38), (20, 50), (26, 60), (33, 67), (35.6, 77), (34.6, 88), (26, 97), (12, 106), //
        (6, 118), (22, 124), (42, 119),
      ],
      ecken: {1, 40},
      luft: [Papierluft([(44.6, 9.4), (42, 24), (43, 38)], breit: 1), Papierluft([(43.6, 38.6), (49.6, 41), (50.6, 49), (46.6, 54.6), (39.4, 53), (37.4, 45), (43.6, 38.6)], breit: 1.1), Papierluft([(31, 25), (24, 29), (20.6, 28.4)], breit: 0.8)],
    ),
    'katze': Scherenmotiv(
      [
        (30, 118), (32, 100), (29, 84), (31, 66), (40, 54), (44, 46), (39, 38), (40, 27), (38, 12), (49, 20), //
        (60, 20), (70, 11), (70, 27), (73, 36), (68, 46), (63, 51), (67, 64), (70, 82), (71, 104), (78, 110), //
        (79, 118), (58, 119.6), (44, 119), (20, 121), (8, 112), (7, 98), (15, 92), (20, 98), (16, 108), (22, 112),
      ],
      ecken: {8, 11, 20, 0},
      luft: [Papierluft([(46, 33), (50, 31), (53, 34)], breit: 1.2), Papierluft([(60, 34), (63, 31), (67, 33)], breit: 1.2), Papierluft([(62, 118), (63, 102)], breit: 1)],
    ),
    'ente': Scherenmotiv(
      [
        (18, 86), (8, 72), (4, 58), (16, 64), (30, 66), (44, 62), (54, 54), (57, 44), (56, 32), (63, 22), //
        (75, 21), (84, 28), (85, 35), (97, 40), (96, 44), (84, 45), (79, 52), (80, 62), (84, 74), (80, 88), (66, 98), (44, 101), (28, 96),
      ],
      ecken: {2, 13, 14},
      luft: [Papierluft([(28, 78), (42, 84), (58, 80), (66, 70)], breit: 1.2), Papierluft([(73, 31), (74.6, 31.4)], breit: 2.6)],
    ),
    'teekanne': Scherenmotiv(
      [
        (32, 106), (20, 94), (17, 78), (21, 64), (12, 66), (3, 58), (3, 44), (12, 35), (25, 38), (31, 47), //
        (39, 42), (46, 40), (45, 34), (50, 29), (55, 34), (54, 40), (62, 42), (70, 48), (75, 56), (82, 50), //
        (87, 38), (96, 34), (97, 40), (92, 50), (86, 68), (78, 80), (76, 94), (66, 106),
      ],
      ecken: {0, 21, 22, 27, 11, 15},
      luft: [Papierluft([(20, 58), (11, 58), (9, 50), (14, 43), (22, 45), (25, 52)], breit: 3.4), Papierluft([(33, 48), (50, 45.6), (67, 49.6)], breit: 1)],
    ),
    'glocke': Scherenmotiv(
      [
        (12, 98), (22, 88), (26, 66), (30, 44), (40, 32), (45, 30), (42, 22), (50, 14), (58, 22), (55, 30), //
        (60, 32), (70, 44), (74, 66), (78, 88), (88, 98), (62, 99), (58, 109), (50, 112), (42, 109), (38, 99),
      ],
      ecken: {0, 14, 15, 19, 5, 9},
      luft: [Papierluft([(27, 80), (50, 83), (73, 80)], breit: 1.4), Papierluft([(49, 21), (51, 21)], breit: 3.6)],
    ),
    'fisch': Scherenmotiv(
      [
        (4, 40), (16, 48), (26, 58), (38, 46), (52, 40), (56, 30), (68, 34), (72, 44), (88, 54), (97, 66), //
        (93, 72), (84, 80), (70, 86), (62, 98), (54, 88), (38, 82), (26, 72), (14, 84), (4, 92), (10, 66),
      ],
      ecken: {0, 5, 9, 13, 18},
      luft: [Papierluft([(82, 60), (83.6, 60)], breit: 4), Papierluft([(70, 52), (66, 64), (71, 78)], breit: 1.2), Papierluft([(56, 56), (52, 64), (56, 74)], breit: 1), Papierluft([(44, 57), (41, 64), (44, 71)], breit: 1)],
    ),
    'tanne': Scherenmotiv(
      [
        (50, 6), (58, 22), (68, 36), (61, 37), (70, 54), (80, 66), (71, 67), (80, 86), (92, 100), (56, 100), //
        (56, 116), (44, 116), (44, 100), (8, 100), (20, 86), (29, 67), (20, 66), (30, 54), (39, 37), (32, 36), (42, 22),
      ],
      ecken: {0, 2, 3, 5, 6, 8, 9, 10, 11, 12, 13, 15, 16, 18, 19},
      luft: [Papierluft([(49.4, 26), (50.6, 26)], breit: 3), Papierluft([(41, 50), (42, 50.4)], breit: 3.4), Papierluft([(59, 58), (60, 58.4)], breit: 3.4), Papierluft([(36, 82), (37, 82.4)], breit: 3.8), Papierluft([(62, 86), (63, 86.4)], breit: 3.8)],
    ),
    'schluessel': Scherenmotiv(
      [
        (45, 56), (32, 50), (25, 36), (30, 21), (43, 12), (57, 12), (70, 21), (75, 36), (68, 50), (55, 56), //
        (55, 92), (72, 92), (72, 98), (64, 99), (64, 103), (74, 104), (74, 112), (55, 112), (54, 118), (46, 118),
      ],
      ecken: {0, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19},
      luft: [Papierluft([(50, 24), (60, 29), (62, 38), (50, 44), (38, 38), (40, 29), (50, 24)], breit: 3), Papierluft([(46, 62), (54, 62)], breit: 1.2)],
    ),
  };
}

/// Ein Schlitz im Papier.
class Papierluft {
  const Papierluft(this.punkte, {required this.breit});

  final List<(double, double)> punkte;
  final double breit;

  Path get pfad {
    final p = [for (final (x, y) in punkte) Offset(x, y)], weg = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 0; i < p.length - 1; i++) {
      final a = p[math.max(0, i - 1)], b = p[i], c = p[i + 1], d = p[math.min(p.length - 1, i + 2)], k1 = b + (c - a) / 6, k2 = c - (d - b) / 6;
      weg.cubicTo(k1.dx, k1.dy, k2.dx, k2.dy, c.dx, c.dy);
    }
    return weg;
  }
}
