import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

/// Philomena klatscht dreimal etwas vor, jedes Mal ein wenig mehr.
class Klatschtakt {
  Klatschtakt(int saat, {int stufe = 2}) : achtel = 230 + Rng(saat ^ 0x5a17).nextInt(6) * 14 {
    final w = RngRandom(Rng(saat)), schwer = stufe.clamp(1, 3);
    for (var r = 0; r < runden; r++) {
      muster.add(_muster(2 + schwer + r, schwer, w, muster.lastOrNull));
    }
  }
  static const runden = 3;

  /// So viele Millisekunden dauert ein Achtel.
  final int achtel;

  /// Je Runde die Abstände zwischen zwei Klatschern, in Achteln.
  final List<List<int>> muster = [];

  /// Wann in der Runde geklatscht wird, vom ersten Klatscher an.
  List<int> zeiten(int runde) => muster[runde].fold([0], (alle, a) => alle..add(alle.last + a * achtel));

  static const _figuren = [
    [
      [2],
      [1, 1],
      [4],
    ],
    [
      [2],
      [1, 1],
      [4],
      [3, 1],
    ],
    [
      [2],
      [1, 1],
      [3, 1],
      [1, 2, 1],
      [3],
      [1, 1],
    ],
  ];

  static List<int> _muster(int n, int schwer, math.Random w, List<int>? davor) {
    final figuren = _figuren[schwer - 1];
    for (var versuch = 0; ; versuch++) {
      final m = <int>[];
      while (m.length < n) {
        m.addAll(figuren[w.nextInt(figuren.length)]);
      }
      if (versuch > 400) return [for (var i = 0; i < n; i++) i.isEven ? 2 : 1];
      if (m.length != n || m.toSet().length < 2 || m.fold(0, (s, a) => s + a) > 2 * n + 3) continue;
      // Dreimal dasselbe hintereinander hört sich nach nichts an, und so aufhören wie eben auch nicht.
      if ([for (var i = 2; i < n; i++) m[i] == m[i - 1] && m[i] == m[i - 2]].contains(true)) continue;
      if (davor != null && [for (var i = 0; i < davor.length; i++) m[i] == davor[i]].every((x) => x)) continue;
      return m;
    }
  }

  /// Ein Klatscher, der nie kam, zählt so viel. Ab [genau] und [fast] gibt es ein freundliches Wort.
  static const fehlt = 400, genau = 45, fast = 110, hoechstens = 999;

  /// Wie weit die Abstände im Schnitt danebenlagen, in Millisekunden. Gezählt wird immer vom Klatscher davor aus:
  /// Wer sich einmal vertut, muss nicht den Rest der Runde dafür bezahlen.
  static int daneben(Iterable<int> fehler) => fehler.isEmpty ? hoechstens : math.min(hoechstens, (fehler.fold(0, (s, f) => s + math.min(fehlt, f.abs())) / fehler.length).round());
}
