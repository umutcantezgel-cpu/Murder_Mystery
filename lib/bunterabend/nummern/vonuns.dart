import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../alibi/auftritt.dart' show Kopf, Platz;
import '../../kabinett/siegerehrung.dart' show Brustbild;
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../buehne.dart';
import 'ergebnis.dart';

/// Eine Frage und alle Gesichter zum Antippen.
class VonunsWahl extends StatelessWidget {
  const VonunsWahl({super.key, required this.frage, required this.leute, required this.gewaehlt, required this.onWahl});
  final String frage;
  final List<Platz> leute;
  final int? gewaehlt;

  /// `null`, sobald die eigene Stimme steht.
  final ValueChanged<int>? onWahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        final viele = box.maxWidth > 620 ? 4 : (leute.length > 4 ? 3 : 2), spalten = math.min(viele, leute.length), b = math.min(210.0, (box.maxWidth - 10 * (spalten - 1)) / spalten);
        return Column(
          children: [
            Ansagekarte(frage, zipfel: false),
            const SizedBox(height: MMass.s20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (i, p) in leute.indexed)
                  Semantics(
                    key: ValueKey('vonuns-$i'),
                    button: onWahl != null,
                    selected: i == gewaehlt,
                    label: p.name,
                    excludeSemantics: true,
                    onTap: onWahl == null ? null : () => onWahl!(i),
                    child: MTipp(
                      onTap: onWahl == null ? null : () => onWahl!(i),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: gewaehlt == null || gewaehlt == i ? 1 : 0.42,
                        child: Column(
                          children: [
                            Brustbild(p.look, breite: b, hoehe: b * (leute.length > 4 ? 0.9 : 1)),
                            Container(
                              width: b,
                              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
                              color: i == gewaehlt ? f.akzent : f.flaeche,
                              child: Text(p.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w700, color: i == gewaehlt ? f.akzentAuf : null)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Wer gemeint war, darunter alle, die auf diese Person gezeigt haben.
class VonunsErgebnis extends StatelessWidget {
  const VonunsErgebnis({super.key, required this.frage, required this.leute, required this.farben, required this.stimmen, required this.gewaehlt});
  final String frage;
  final List<Platz> leute;
  final List<Color> farben;

  /// Wer auf wen gezeigt hat, beides als Platz.
  final Map<int, int> stimmen;
  final Set<int> gewaehlt;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final zahl = {for (var i = 0; i < leute.length; i++) i: stimmen.values.where((x) => x == i).length};
    final reihe = [for (var i = 0; i < leute.length; i++) if (zahl[i]! > 0) i]..sort((a, b) => zahl[b]! - zahl[a]!);
    return Column(
      children: [
        Ansagekarte(frage, zipfel: false),
        const SizedBox(height: MMass.s16),
        for (final (nr, i) in reihe.indexed)
          Auftauchend(
            nach: nr * 2,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: gewaehlt.contains(i) ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: gewaehlt.contains(i) ? f.akzent : f.linie, width: gewaehlt.contains(i) ? 2.5 : 1.5)),
              child: Row(
                children: [
                  Brustbild(leute[i].look, breite: breit ? 110 : 78, hoehe: breit ? 110 : 78),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(leute[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)),
                        const SizedBox(height: 6),
                        Wrap(spacing: 4, runSpacing: 4, children: [for (final e in stimmen.entries) if (e.value == i) Kopf(leute[e.key], farben[e.key], groesse: breit ? 48 : 36, name: false)]),
                      ],
                    ),
                  ),
                  Text('${zahl[i]}', semanticsLabel: l.kab_turnier_punkte(zahl[i]!), style: s.titel.copyWith(fontSize: 44, height: 1, color: gewaehlt.contains(i) ? f.akzent : f.papierLeise)),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
