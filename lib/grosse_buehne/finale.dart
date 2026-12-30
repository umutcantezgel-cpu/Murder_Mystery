import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../kabinett/siegerehrung.dart' show Treppchen;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'konfetti.dart';
import 'leinwand.dart';

/// Wer am Ende wo steht, und wofür jemand in Erinnerung bleibt.
typedef Ehrenplatz = ({Platz platz, Color farbe, int punkte, List<String> ehren});

/// Der Schluss auf der Leinwand: das Treppchen, daneben alle anderen, und von der Decke fällt Papier.
class Finale extends StatelessWidget {
  const Finale({super.key, this.marke, required this.titel, this.spruch, required this.rang, this.podest = true});
  final String? marke;
  final String titel;
  final Widget? spruch;

  /// Die Besten zuerst.
  final List<Ehrenplatz> rang;

  /// Aus, wenn alle zusammen gewonnen oder verloren haben.
  final bool podest;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = Saalschrift.von(context);
    return Stack(
      children: [
        Saalseite(
          marke: marke,
          titel: titel,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (podest)
                Expanded(
                  flex: 6,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (spruch case final x?) ...[x, const SizedBox(height: 18)],
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => Align(
                            alignment: Alignment.bottomCenter,
                            child: FittedBox(child: Treppchen(rang: [for (final p in rang.take(3)) (p.platz.look, p.platz.name)], breite: 720)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (podest) const SizedBox(width: 44),
              Expanded(
                flex: 5,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final h = math.min(112.0, box.maxHeight / math.max(1, rang.length));
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!podest) ?spruch,
                        for (final (i, p) in rang.indexed)
                          SizedBox(
                            height: h,
                            child: Row(
                              children: [
                                SizedBox(width: 56, child: Text('${i + 1}', style: s.titel.copyWith(fontSize: h * 0.42, color: f.papierLeise))),
                                Kopf(p.platz, p.farbe, groesse: h * 0.72, name: false),
                                const SizedBox(width: 18),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.platz.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.fett.copyWith(fontSize: math.min(32, h * 0.34), height: 1.1)),
                                      if (p.ehren.isNotEmpty) Text(p.ehren.join(p.ehren.first.endsWith('.') ? ' ' : ', '), maxLines: h > 90 ? 2 : 1, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: math.min(23, h * 0.24), height: 1.15, color: f.akzentHell)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Text(l.kab_turnier_punkte(p.punkte), style: s.fett.copyWith(fontSize: math.min(30, h * 0.32))),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Positioned.fill(child: Konfetti(farben: [f.akzent, f.akzentHell, const Color(0xFFD9482F), const Color(0xFF6CC4B8), const Color(0xFFB9588F), const Color(0xFFFFF6E0)])),
      ],
    );
  }
}
