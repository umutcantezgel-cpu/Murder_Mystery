import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show PropDef;

import '../iso_math.dart';

/// Ein Platz zum Sitzen: Wer auf der Kachel eines Stuhls steht, sitzt darauf und
/// schaut, wohin der Stuhl schaut. Ein Kapitel stellt die Person dafür einfach
/// auf die Kachel des Möbels.
class Sitzplatz {
  const Sitzplatz(this.blick, this.hoehe, this._rand, {required this.davor, this.versatz = Offset.zero, this.lehnenhoehe = 1.4});

  /// Blickrichtung in der Welt (Winkel wie bei den Figuren).
  final double blick;

  /// Höhe der Sitzfläche in Bildpunkten bei Zoom 1.
  final double hoehe;

  /// Die Lehne steht zum Betrachter: Erst die Figur malen, dann das Möbel.
  final bool davor;

  /// Wie weit neben der Mitte der Kachel man sitzt, in Bildpunkten bei Zoom 1.
  final Offset versatz;

  /// Bis hierhin gehört, was hinter der Lehne steht, noch zu ihr. Am Schultisch läge sonst der Tisch vor dem Kopf.
  final double lehnenhoehe;

  /// Wo die Lehne steht: ihr Abstand vom vorderen und vom rechten Rand der Kachel, von vorn gesehen.
  final (double, double) _rand;
  static const _lehnen = {'klappstuhl': (0.56, 0.8), 'korbsessel': (0.55, 0.85), 'deckensessel': (0.55, 0.85), 'chair': (0.74, 0.83), 'sofa': (0.68, 1.0), 'theatersitze': (0.6, 0.98), 'frisierstuhl': (0.72, 0.8), 'schul_tisch': (0.9, 0.75)};

  /// Was von einem Sitzplatz mit der Lehne zum Betrachter vor der Figur steht: die
  /// Lehne und alles, was näher ist. Kachel [x], [y].
  Path lehne(int x, int y) {
    // Entlang der Blickrichtung liegt die Lehne hinter der Hüfte.
    final ost = blick == math.pi;
    Offset p(double u, double v, double z) => ost ? Iso.toScreen(x + v, y + 1 - u, z) : Iso.toScreen(x + u, y + v, z);
    // Neben der Lehne bleibt die Sitzfläche hinter der Figur.
    final z = hoehe / Iso.unitZ;
    final (v, u) = _rand;
    return Path()..addPolygon([p(-0.1, v, z), p(-0.1, v, lehnenhoehe), p(u, v, lehnenhoehe), p(u, v, z), p(1.1, v, z), p(1.1, 1.1, 0), p(-0.1, 1.1, 0)], true);
  }

  /// Höhe der Sitzflächen in Kachelhöhen. Was hier fehlt, etwa ein Stuhl mit
  /// einer Tuba darauf, ist kein freier Platz.
  static const _gestalten = {'klappstuhl': 0.4, 'korbsessel': 0.38, 'deckensessel': 0.38, 'party_bank': 0.31, 'schemel': 0.36, 'theatersitze': 0.32, 'schiffsbank': 0.42, 'frisierstuhl': 0.42, 'schul_tisch': 0.29};
  static const _arten = {'chair': 0.35, 'armchair': 0.38, 'sofa': 0.38, 'seat': 0.38, 'party_bank': 0.31, 'bar_stool': 0.52};

  /// Ohne Lehne: Hier sieht man auch von hinten die ganze Figur.
  static const hocker = {'schemel', 'bar_stool', 'schiffsbank'};

  /// Der Platz auf [p], gemalt mit [east] und [rueck] (siehe `PropPainter.paint`).
  static Sitzplatz? auf(PropDef p, {required bool east, required bool rueck}) {
    final z = p.gestalt == null ? _arten[p.type] : _gestalten[p.gestalt];
    if (z == null) return null;
    final form = p.gestalt ?? p.type;
    // Im Theater schauen alle Reihen zur Bühne, und auf eine Kachel passen zwei Plätze.
    if (form == 'theatersitze') return Sitzplatz(-math.pi / 2, z * Iso.unitZ, _lehnen[form]!, davor: true, versatz: Iso.toScreen(-0.24, 0));
    // In der Schule schauen alle zur Tafel, und der Stuhl steht am vorderen Rand der Kachel.
    if (form == 'schul_tisch') return Sitzplatz(-math.pi / 2, z * Iso.unitZ, _lehnen[form]!, davor: true, versatz: Iso.toScreen(0, 0.27), lehnenhoehe: 0.63);
    // Die Bank dreht sich nicht um.
    if (form == 'party_bank') rueck = false;
    final blick = east ? (rueck ? math.pi : 0.0) : (rueck ? -math.pi / 2 : math.pi / 2);
    return Sitzplatz(blick, z * Iso.unitZ, _lehnen[form] ?? const (0.68, 0.9), davor: rueck && !hocker.contains(form));
  }
}
