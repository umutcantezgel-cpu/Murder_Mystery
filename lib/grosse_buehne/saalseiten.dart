import 'package:flutter/material.dart';

import '../alibi/gemeinsam/am_tisch.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'aufstellung.dart';
import 'handblick.dart';
import 'leinwand.dart';

/// Seiten, die auf der großen Bühne in jedem Spiel gleich aussehen.
extension Saalseiten on AmTisch {
  /// Auf dem Handy, während oben etwas zu sehen ist: das eigene Gesicht und, was nur diese Person angeht.
  Widget handblick({int? dazu, int? punkte, int? platz, String? zeile, List<String> ehren = const [], bool blick = true}) =>
      Handblick(ich: (look: runde.ichLook, name: runde.ichName), farbe: stiftVon(meineId), dazu: dazu, punkte: punkte, platz: platz, zeile: zeile, ehren: ehren, blick: blick);

  /// Wenn gerade nicht gespielt werden kann, etwa weil zu wenige da sind. Der Code steht groß daneben.
  Widget saalhinweis(BuildContext context, {String? marke, required String titel, required String text}) => saal(
    context,
    key: const ValueKey('saal-hinweis'),
    marke: marke ?? neben?.marke,
    titel: titel,
    text: text,
    child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Eintrittskarte(runde, ziel: neben == null ? spielId : null))),
  );

  /// Bevor es losgeht: der Code, alle, die schon da sind, und in der Mitte [bild] oder die Regeln in drei Schritten.
  Widget saalaufstellung(BuildContext context, {required String titel, required String unter, required int mindestens, Widget? bild, List<String> schritte = const []}) {
    final l = L.of(context), sitze = tisch.sitze;
    return Leinwand(
      onZu: raus,
      child: Builder(
        builder: (context) => Saalaufstellung(
          key: const ValueKey('saal-aufstellung'),
          runde: runde,
          ziel: spielId,
          titel: titel,
          unter: unter,
          leute: [for (final (id, name) in sitze) ((look: lookVon(id), name: name), stiftVon(id))],
          hinweis: sitze.isEmpty ? l.saal_niemand : (sitze.length < mindestens ? l.saal_noch_leute(mindestens - sitze.length) : l.saal_stellt_ein(wirt)),
          bild: bild ?? Saalschritte(schritte),
        ),
      ),
    );
  }
}

/// Die Regeln in großen Zeilen mit Nummern.
class Saalschritte extends StatelessWidget {
  const Saalschritte(this.schritte, {super.key});
  final List<String> schritte;

  @override
  Widget build(BuildContext context) {
    final s = Saalschrift.von(context), f = MFarben.von(context);
    return LayoutBuilder(
      builder: (context, box) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: box.maxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, text) in schritte.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: f.akzent),
                        child: Text('${i + 1}', style: MRohSchrift.titel.copyWith(fontSize: 38, height: 1, color: f.grund)),
                      ),
                      const SizedBox(width: 22),
                      Expanded(child: Padding(padding: const EdgeInsets.only(top: 6), child: Text(text, style: s.text.copyWith(fontSize: 31)))),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
