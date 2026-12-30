import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'schrank.dart';
import 'werkstatt.dart';

/// Drei Schubladen zum Aussuchen, mit Schild und einem Satz dazu. Am Rechner nebeneinander, am Handy untereinander.
class Ladenwahl extends StatelessWidget {
  const Ladenwahl({super.key, required this.werkstatt, required this.auswahl, required this.kennung, required this.onWahl, this.marken, this.worte = true});
  final Werkstatt werkstatt;
  final List<String> auswahl;

  /// Vor der Nummer im Schlüssel, etwa `turnier-lade`.
  final String kennung;
  final ValueChanged<int> onWahl;

  /// Was auf der Schublade klebt, je Nummer.
  final Widget? Function(int)? marken;

  /// Unter jeder Schublade ein Satz. Auf der großen Bühne steht er schon auf den Handys.
  final bool worte;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return LayoutBuilder(
      builder: (context, box) {
        final neben = box.maxWidth > 560, b = neben ? (box.maxWidth - 2 * 20) / 3 : math.min(box.maxWidth * 0.4, 230.0);
        Widget lade(int i, Fach fach) {
          final bild = Lade(name: fach.name, stand: '', dinge: [(fach.was, hexFarbe(fach.farbe))], rang: i + 1, breite: b, samen: i + 9);
          final marke = marken?.call(i);
          return marke == null ? bild : Stack(clipBehavior: Clip.none, children: [bild, Positioned(left: 0, right: 0, bottom: 4, child: marke)]);
        }

        return Wrap(
          spacing: 20,
          runSpacing: 14,
          children: [
            for (final (i, art) in auswahl.indexed)
              if (werkstatt.fach(art) case final fach)
                Semantics(
                  key: ValueKey('$kennung-$i'),
                  button: true,
                  label: '${fach.name}. ${fach.text}',
                  excludeSemantics: true,
                  onTap: () => onWahl(i),
                  child: SizedBox(
                    width: neben ? b : box.maxWidth,
                    child: MTipp(
                      onTap: () => onWahl(i),
                      child: neben
                          ? Column(
                              children: [
                                lade(i, fach),
                                if (worte) ...[
                                  const SizedBox(height: 10),
                                  Text(fach.text, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.25)),
                                ],
                              ],
                            )
                          : Row(
                              children: [
                                lade(i, fach),
                                const SizedBox(width: 14),
                                Expanded(child: Text(fach.text, style: s.text.copyWith(fontSize: 18, height: 1.3))),
                              ],
                            ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
