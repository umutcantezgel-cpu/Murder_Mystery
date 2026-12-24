import 'package:flutter/material.dart';

import '../../ui/als_bild.dart';
import '../kino.dart';
import '../tokens.dart';

/// Hintergrund aller Seiten: ein Raum der Spielwelt in der Farbe der Akte.
///
/// Welcher Raum und wie hell er steht, sagt [MKulisse]. Links (am Handy unten) wird das Bild
/// dunkel, damit Schrift ohne Papier darauf steht.
class MHintergrund extends StatelessWidget {
  const MHintergrund({super.key, this.szene = false, required this.child});

  final Widget child;

  /// Filmszene: Das Bild steht überall gleich hell, der Text bringt seinen Verlauf selbst mit.
  final bool szene;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final k = MKulisse.von(context);
    final offen = (k?.offen ?? 0.35).clamp(0.0, 1.0);
    final breit = MediaQuery.sizeOf(context).width >= 1100;
    Color nacht(double dicht) => f.grund.withValues(alpha: (dicht + (1 - dicht) * (1 - offen) * 0.72).clamp(0, 1));
    final raum = Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: f.grund),
        Kulissenbild(akte: k?.akte ?? f.akte, bild: k?.bild ?? 1),
        // Die Farbe des Films liegt über dem ganzen Bild.
        ColoredBox(color: f.nachtOben.withValues(alpha: 0.34 - 0.2 * offen)),
        if (szene)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [nacht(0.5), nacht(0.06), nacht(0.06), nacht(0.6)],
                stops: const [0, 0.3, 0.6, 1],
              ),
            ),
          )
        else
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: breit
                  ? LinearGradient(colors: [nacht(0.94), nacht(0.82), nacht(0.42), nacht(0.12)], stops: const [0, 0.3, 0.62, 1])
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [nacht(0.3), nacht(0.46), nacht(0.88), nacht(0.97)],
                      stops: const [0, 0.22, 0.55, 1],
                    ),
            ),
          ),
        if (breit && !szene)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [f.grund.withValues(alpha: 0.1), f.grund.withValues(alpha: 0), nacht(0.5)],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
      ],
    );
    // Fünf Schichten in Größe der Seite: Im Browser liegen sie zusammen als ein Bild bereit.
    return Stack(fit: StackFit.expand, children: [AlsBild(child: raum), child]);
  }
}
