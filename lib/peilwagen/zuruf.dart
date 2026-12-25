import 'package:flutter/material.dart';

import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'leute.dart';
import 'nacht.dart';

/// Jemand redet dazwischen: kleines Gesicht, ein Satz.
class Zwischenruf extends StatelessWidget {
  const Zwischenruf({super.key, required this.rede, required this.name, required this.onZu});
  final Rede rede;
  final String name;
  final VoidCallback? onZu;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return GestureDetector(
      onTap: onZu,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xF20E171C), borderRadius: BorderRadius.circular(MMass.r14), border: Border.all(color: f.akzent)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Portrait(look: aussehen(rede.wer), size: breit ? 84 : 58, circle: true),
                const SizedBox(width: 12),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(name, style: s.marke.copyWith(fontSize: breit ? 17 : 14, color: f.akzentHell)),
                        Text(rede.text.text, style: s.text.copyWith(fontSize: breit ? 21 : 16.5, height: 1.25, color: const Color(0xFFFFF3D6))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Zettel oben auf dem Plan: was als Nächstes kommt.
class Anleitung extends StatelessWidget {
  const Anleitung(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: const Color(0xF2FFE2A0), borderRadius: BorderRadius.circular(MMass.r14)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(text, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 16, height: 1.22, color: const Color(0xFF2B1D10))),
    ),
  );
}

/// Macht den Knopf darin für [waehleKnopf] auffindbar.
class Knopfplatz extends StatelessWidget {
  const Knopfplatz(this.platz, this.knopf, {super.key});
  final FocusNode platz;
  final Widget knopf;

  @override
  Widget build(BuildContext context) => Focus(focusNode: platz, canRequestFocus: false, skipTraversal: true, child: knopf);
}

/// Setzt die Wahl auf den Knopf an diesem [platz].
void waehleKnopf(FocusNode platz) {
  if (platz.descendants.where((n) => n.canRequestFocus && !n.skipTraversal).firstOrNull case final n?) FokusRahmen.waehle(n);
}
