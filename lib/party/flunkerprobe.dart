import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'sitzung.dart';

/// Wer allein ermittelt, hört die Aussagen der Nacht und kann jede anzweifeln
/// ([PartySitzung.zweifeln]). Erst die Auflösung zeigt, ob das Gespür stimmte: Wer geflunkert hat
/// und durchschaut wurde, rückt mit der Wahrheit heraus. Wer damit durchkam, behält sie für sich;
/// so bleibt für den nächsten Abend etwas zu holen.
class Flunkerprobe extends StatelessWidget {
  const Flunkerprobe({super.key, required this.sitzung});

  final PartySitzung sitzung;

  /// Gab es in diesem Abend überhaupt etwas zu durchschauen?
  static bool gibtEs(PartySitzung s) => proben(s).any((p) => p.wahrheit != null);

  /// Alles, was für das Gespür zählt: jede Flunkerei und jede zu Unrecht angezweifelte Aussage.
  /// `wahrheit` steht nur bei Flunkereien.
  static List<({String wer, String gesagt, String? wahrheit, bool gezweifelt})> proben(PartySitzung s) {
    final flunkereien = <String, ({String wer, String gesagt, String? wahrheit, bool gezweifelt})>{};
    final gestimmt = <({String wer, String gesagt, String? wahrheit, bool gezweifelt})>[];
    for (final g in s.soloNotizen) {
      final gezweifelt = s.zweifelt(g.id), luegen = _luegen(g);
      for (final id in luegen) {
        final l = s.daten.texte.luege(id)!;
        flunkereien[id] = (
          wer: g.rolle,
          gesagt: l['behauptung'] as String,
          wahrheit: l['wahrheit'] as String,
          gezweifelt: gezweifelt || (flunkereien[id]?.gezweifelt ?? false),
        );
      }
      if (gezweifelt && luegen.isEmpty) gestimmt.add((wer: g.rolle, gesagt: g.preisgaben.first.text, wahrheit: null, gezweifelt: true));
    }
    return [...flunkereien.values.where((p) => p.gezweifelt), ...flunkereien.values.where((p) => !p.gezweifelt), ...gestimmt];
  }

  static List<String> _luegen(BotGespraech g) => [for (final p in g.preisgaben) if (p.quelle.startsWith('luege:')) p.quelle.substring('luege:'.length)];

  @override
  Widget build(BuildContext context) {
    final alle = proben(sitzung), flunkereien = [for (final p in alle) if (p.wahrheit != null) p];
    if (flunkereien.isEmpty) return const SizedBox.shrink();
    final durchschaut = flunkereien.where((p) => p.gezweifelt).length;
    return MBlatt(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(oberflaeche.flunkern_titel, style: MPapierSchrift.ueberschrift),
          Text(
            [
              oberflaeche.flunkern_zahl(durchschaut, flunkereien.length),
              if (durchschaut < flunkereien.length) oberflaeche.flunkern_geheimnis,
            ].join(' '),
            style: MPapierSchrift.leise,
          ),
          const SizedBox(height: MMass.s16),
          MSpalten(spalten: 3, abstand: MMass.s24, kinder: [for (final p in alle) _Probe(sitzung: sitzung, probe: p)]),
        ],
      ),
    );
  }
}

class _Probe extends StatelessWidget {
  const _Probe({required this.sitzung, required this.probe});

  final PartySitzung sitzung;
  final ({String wer, String gesagt, String? wahrheit, bool gezweifelt}) probe;

  @override
  Widget build(BuildContext context) {
    final p = probe, durchschaut = p.wahrheit != null && p.gezweifelt;
    final urteil = durchschaut
        ? oberflaeche.flunkern_durchschaut
        : p.wahrheit != null
            ? oberflaeche.flunkern_davongekommen
            : oberflaeche.flunkern_gestimmt;
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: MPortrait(look: sitzung.figurAussehen(p.wer), groesse: 56, akzent: sitzung.figurFarbe(p.wer))),
          const SizedBox(width: MMass.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${sitzung.figurName(p.wer)}: $urteil', style: MPapierSchrift.zwischentitel.copyWith(color: durchschaut ? const Color(0xFF5CC98A) : MPapierSchrift.leise.color)),
                const SizedBox(height: 2),
                Text(oberflaeche.common_zitat(p.gesagt), style: MPapierSchrift.kursiv.copyWith(fontSize: 17)),
                if (durchschaut) ...[const SizedBox(height: MMass.s4), Text(p.wahrheit!, style: MPapierSchrift.text)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
