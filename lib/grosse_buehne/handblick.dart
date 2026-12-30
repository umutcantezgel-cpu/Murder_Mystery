import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Was auf dem Handy steht, während auf der großen Bühne etwas zu sehen ist: das eigene Gesicht, die eigenen Punkte
/// und die Bitte, hochzuschauen. Alles andere steht dort.
class Handblick extends StatelessWidget {
  const Handblick({super.key, required this.ich, required this.farbe, this.punkte, this.dazu, this.platz, this.zeile, this.ehren = const [], this.blick = true});
  final Platz ich;
  final Color farbe;
  final int? punkte, dazu, platz;

  /// Das eigene Ergebnis oder ein Satz, der nur für diese Person gilt.
  final String? zeile;
  final List<String> ehren;

  /// Steht oben gerade etwas, das man sehen will?
  final bool blick;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final gross = s.titel.copyWith(fontSize: breit ? 46 : 38, height: 1.1, color: f.akzent), text = s.text.copyWith(fontSize: breit ? 22 : 19, height: 1.3);
    return Column(
      children: [
        if (blick) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(40), border: Border.all(color: f.akzent, width: 2)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(child: Icon(Icons.tv_rounded, size: 30, color: f.akzentHell)),
                const SizedBox(width: 12),
                Flexible(child: Text(l.saal_blick, key: const ValueKey('saal-blick'), style: s.ueberschrift.copyWith(fontSize: breit ? 25 : 21, height: 1.15))),
              ],
            ),
          ),
          const SizedBox(height: MMass.s24),
        ],
        Kopf(ich, farbe, groesse: breit ? 180 : 146),
        const SizedBox(height: MMass.s12),
        if (zeile case final z?) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(z, key: const ValueKey('saal-ergebnis'), textAlign: TextAlign.center, style: text.copyWith(fontWeight: FontWeight.w700))),
        if (dazu case final d?) Text(l.saal_dazu(d), key: const ValueKey('saal-dazu'), textAlign: TextAlign.center, style: gross),
        if (platz case final p?) Text(l.saal_platz(p), textAlign: TextAlign.center, style: dazu == null ? gross : text),
        if (punkte case final p?) Text(l.kab_turnier_punkte(p), textAlign: TextAlign.center, style: text),
        for (final e in ehren) Padding(padding: const EdgeInsets.only(top: 6), child: Text(e, textAlign: TextAlign.center, style: text.copyWith(color: f.akzentHell))),
        const SizedBox(height: MMass.s24),
      ],
    );
  }
}
