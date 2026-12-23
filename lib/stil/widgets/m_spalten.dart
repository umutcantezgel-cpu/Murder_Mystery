import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;

import '../tokens.dart';

/// [kinder] nebeneinander in Spalten, sobald die Seite breit genug ist (PC, Fernseher), sonst
/// untereinander. Gelesen wird zeilenweise, auch vom Bildschirmleser: links, rechts, darunter links.
class MSpalten extends StatelessWidget {
  const MSpalten({super.key, required this.kinder, this.spalten = 2, this.ab = 760, this.mindestens = 2, this.abstand = MMass.s16});

  final List<Widget> kinder;
  final int spalten;

  /// Schmaler als das bleibt es bei einer Spalte.
  final double ab;

  /// Weniger Kinder als das stehen immer untereinander.
  final int mindestens;

  /// Zwischen den Spalten. Den Abstand nach unten bringen die Kinder selbst mit.
  final double abstand;

  @override
  Widget build(BuildContext context) {
    final untereinander = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: kinder);
    if (kinder.length < mindestens) return untereinander;
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < ab
          ? untereinander
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var spalte = 0; spalte < spalten; spalte++) ...[
                  if (spalte > 0) SizedBox(width: abstand),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = spalte; i < kinder.length; i += spalten) Semantics(sortKey: OrdinalSortKey(i.toDouble()), child: kinder[i]),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
