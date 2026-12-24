import 'dart:math' as math;
import 'dart:ui' show Offset;

/// Eine Schnecke in zwölf Strichen, damit das Blatt aussieht wie am Tisch.
List<Offset> schneckenstrich(int i) {
  List<Offset> bogen(double x, double y, double r, double von, double bis, {double enger = 0}) => [
    for (var k = 0; k <= 30; k++)
      if (von + (bis - von) * k / 30 case final w) Offset(x + (r - enger * k / 30) * math.cos(w), y + (r - enger * k / 30) * math.sin(w)),
  ];
  return switch (i) {
    0 => bogen(0.52, 0.52, 0.26, 0.4, 9.2, enger: 0.2),
    1 => [const Offset(0.12, 0.8), const Offset(0.3, 0.83), const Offset(0.6, 0.83), const Offset(0.9, 0.79)],
    2 => [const Offset(0.29, 0.66), const Offset(0.2, 0.6), const Offset(0.16, 0.46), const Offset(0.14, 0.36)],
    3 => [const Offset(0.14, 0.36), const Offset(0.09, 0.3), const Offset(0.06, 0.36), const Offset(0.05, 0.5), const Offset(0.09, 0.7), const Offset(0.12, 0.8)],
    4 => [const Offset(0.13, 0.35), const Offset(0.16, 0.2)],
    5 => [const Offset(0.08, 0.32), const Offset(0.05, 0.18)],
    6 => bogen(0.16, 0.18, 0.018, 0, 6.3),
    7 => bogen(0.05, 0.16, 0.018, 0, 6.3),
    8 => bogen(0.82, 0.2, 0.09, 0, 6.3),
    9 => [const Offset(0.05, 0.92), const Offset(0.3, 0.9), const Offset(0.55, 0.93), const Offset(0.95, 0.9)],
    10 => [const Offset(0.76, 0.9), const Offset(0.74, 0.82), const Offset(0.78, 0.76)],
    _ => [Offset(0.1 + 0.07 * (i - 10), 0.97), Offset(0.12 + 0.07 * (i - 10), 0.92)],
  };
}
