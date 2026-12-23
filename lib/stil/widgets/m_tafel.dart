import 'package:flutter/material.dart';

import '../mappe/blatt.dart';

/// Tafel für zusammengehörige Inhalte ([MBlatt] mit weniger Knöpfen).
class MTafel extends StatelessWidget {
  const MTafel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.akzent,
    this.hervorgehoben = false,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Farbiger linker Rand (z. B. Farbcode einer Figur).
  final Color? akzent;

  /// Hellere Fläche und stärkere Linie (z. B. gewählte Karte).
  final bool hervorgehoben;

  @override
  Widget build(BuildContext context) => MBlatt(padding: padding, randFarbe: akzent, hervorgehoben: hervorgehoben, child: child);
}
