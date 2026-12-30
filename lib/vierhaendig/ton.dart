import 'package:flutter/widgets.dart';

import '../stil/stil.dart';

/// Die Aufgaben kommen aus einer blauen Nacht. Im Kapitel liegen sie über einem Haus mit eigenem Licht: Hier nimmt das
/// Blau die dunkle Farbe der Akte an, während Gold, Rot und Haut bleiben, wie sie sind.
class Aktenton extends StatelessWidget {
  const Aktenton({super.key, required this.child});
  final Widget child;

  /// Aus Blau wird Grau, alles andere ändert sich kaum.
  static const _grau = [
    [0.784, 0.098, 0.171],
    [-0.237, 1.272, -0.066],
    [-0.136, 0.778, 0.162],
  ];

  /// Wie viel Nachtblau in einer Farbe steckt: Das Blau der Wände zählt eins, Gold und Rot zählen null.
  static const _blau = [-0.004016, -0.002302, 0.01323];
  static const _wand = 42.0;

  static ColorFilter fuer(Color grund) {
    final c = [grund.r, grund.g, grund.b], hell = (c[0] + c[1] + c[2]) / 3;
    // Wohin die Wand von Grau aus noch muss, damit sie zur Akte gehört.
    final weg = [for (final x in c) hell == 0 ? 0.0 : ((x / hell - 1) * 0.5 * _wand).clamp(-13.0, 13.0)];
    return ColorFilter.matrix([
      for (final (i, zeile) in _grau.indexed) ...[for (final (j, x) in zeile.indexed) x + weg[i] * _blau[j], 0, 0],
      0, 0, 0, 1, 0, //
    ]);
  }

  @override
  Widget build(BuildContext context) => ColorFiltered(colorFilter: fuer(MFarben.von(context).grund), child: child);
}
