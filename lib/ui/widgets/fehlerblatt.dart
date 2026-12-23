import 'package:flutter/material.dart';

import '../../l10n/lookup.dart';
import '../../stil/stil.dart';

/// Steht im fertigen Spiel dort, wo ein Baustein beim Aufbau gescheitert ist, statt der grauen
/// Fläche von Flutter. Passt sich jedem Platz an, auch ohne Sprache oder Thema darüber.
class Fehlerblatt extends StatelessWidget {
  const Fehlerblatt({super.key});

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<L>(context, L);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LimitedBox(
        maxWidth: 360,
        maxHeight: 200,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            width: 340,
            padding: const EdgeInsets.all(MMass.s16),
            decoration: BoxDecoration(color: MRoh.papier, border: Border.all(color: MRoh.tinteLeise.withValues(alpha: .4))),
            child: Row(
              children: [
                const Icon(Icons.report_gmailerrorred_rounded, size: 32, color: MRoh.tinte),
                if (l != null) ...[
                  const SizedBox(width: MMass.s12),
                  Expanded(child: Text(l.fehler_blatt, style: MPapierSchrift.text.copyWith(decoration: TextDecoration.none))),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
