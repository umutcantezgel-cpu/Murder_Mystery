import 'dart:ui' show Offset;

import 'umrisse.g.dart';

/// Die wirkliche Form eines Dings in seinem Rechteck, als Raster aus 16 mal 16 Feldern. Eine Harke
/// ist ein dünner Stiel mit Zinken und kein großes Rechteck: Was daneben liegt, bleibt frei.
class Umriss {
  Umriss._(String felder) : _zeilen = [for (var i = 0; i < seite; i++) int.parse(felder.substring(i * 4, i * 4 + 4), radix: 16)];

  /// Felder je Seite.
  static const seite = 16;

  final List<int> _zeilen;

  /// Ist an ([u], [v]) etwas? Beide laufen im Rechteck des Dings von -1 bis 1.
  bool an(double u, double v) {
    final x = ((u + 1) / 2 * seite).floor(), y = ((v + 1) / 2 * seite).floor();
    return x >= 0 && x < seite && y >= 0 && y < seite && _zeilen[y] >> (seite - 1 - x) & 1 == 1;
  }

  static final _gelesen = <String, Umriss?>{};

  /// Der Umriss von [was]; null, wenn das Ding sein Rechteck ohnehin fast ausfüllt.
  static Umriss? von(String was) => _gelesen.putIfAbsent(was, () => switch (umrisse[was]) { null => null, final f => Umriss._(f) });

  static final _proben = <String, List<Offset>>{};

  /// Punkte, die gleichmäßig über [was] verteilt auf dem Ding liegen (von -1 bis 1).
  static List<Offset> proben(String was) => _proben.putIfAbsent(was, () {
    final u = von(was);
    final alle = [
      for (var y = 0; y < 7; y++)
        for (var x = 0; x < 7; x++) Offset((x + 0.5) / 3.5 - 1, (y + 0.5) / 3.5 - 1),
    ];
    final drauf = [for (final p in alle) if (u?.an(p.dx, p.dy) ?? true) p];
    // Ein schmales Ding trifft kaum einen der Punkte. Dann zählt es wie sein Rechteck.
    return drauf.length < 5 ? alle : drauf;
  });
}
