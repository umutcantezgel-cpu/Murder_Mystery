import 'package:flutter/material.dart';

import '../../alibi/auftritt.dart' show Kopf, Platz;
import '../../stil/stil.dart';

/// Eine Zeile nach einer kurzen Nummer: wer, was abgegeben wurde und was es bringt.
typedef Ergebnis = ({Platz platz, Color farbe, String wert, int dazu, bool vorn});

class Ergebniszeilen extends StatelessWidget {
  const Ergebniszeilen(this.zeilen, {super.key});
  final List<Ergebnis> zeilen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), text = s.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.2);
    return Column(
      children: [
        for (final (i, z) in zeilen.indexed)
          Auftauchend(
            nach: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
              decoration: BoxDecoration(color: z.vorn ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: z.vorn ? f.akzent : f.linie, width: 1.5)),
              child: Row(
                children: [
                  Kopf(z.platz, z.farbe, groesse: breit ? 56 : 42, name: false),
                  const SizedBox(width: 12),
                  Expanded(child: Text(z.platz.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.copyWith(fontWeight: FontWeight.w700))),
                  Text(z.wert, style: text),
                  SizedBox(width: 48, child: Text('+${z.dazu}', textAlign: TextAlign.end, style: s.ueberschrift.copyWith(fontSize: 25, height: 1, color: z.dazu > 0 ? f.akzent : f.papierLeise))),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Kommt ein wenig später als das Stück davor.
class Auftauchend extends StatelessWidget {
  const Auftauchend({super.key, required this.nach, required this.child});
  final int nach;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final wann = 0.12 * nach / (1 + 0.12 * nach);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + 130 * nach),
      curve: Interval(wann, 1, curve: Curves.easeOutBack),
      builder: (context, t, kind) => Transform.translate(offset: Offset(0, 26 * (1 - t)), child: Opacity(opacity: t.clamp(0, 1), child: kind)),
      child: child,
    );
  }
}
