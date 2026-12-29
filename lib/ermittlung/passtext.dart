import 'package:flutter/material.dart';

/// Die erste Stufe aus Schriftgröße und Zeilen, bei der [text] ganz in [platz] Breite und [hoehe] passt, sonst die letzte.
(double, int) passendeStufe(String text, TextStyle stil, List<(double, int)> stufen, {required double platz, double hoehe = double.infinity, required TextScaler skala}) {
  for (final (groesse, zeilen) in stufen) {
    final satz = TextPainter(text: TextSpan(text: text, style: stil.copyWith(fontSize: groesse)), textDirection: TextDirection.ltr, textScaler: skala, maxLines: zeilen)..layout(maxWidth: platz);
    final passt = !satz.didExceedMaxLines && satz.height <= hoehe;
    satz.dispose();
    if (passt) return (groesse, zeilen);
  }
  return stufen.last;
}

/// Text, der lieber kleiner wird, als am Ende abzureißen: nimmt die erste passende der [stufen] aus Schriftgröße und
/// Zeilen. Misst mit einem `LayoutBuilder`, gehört also nicht unter `IntrinsicHeight`.
class Passtext extends StatelessWidget {
  const Passtext(this.text, {super.key, required this.stil, required this.stufen, this.textAlign});
  final String text;
  final TextStyle stil;
  final List<(double, int)> stufen;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final (groesse, zeilen) = passendeStufe(text, DefaultTextStyle.of(context).style.merge(stil), stufen, platz: box.maxWidth, hoehe: box.maxHeight, skala: MediaQuery.textScalerOf(context));
          return Text(text, maxLines: zeilen, overflow: TextOverflow.ellipsis, textAlign: textAlign, style: stil.copyWith(fontSize: groesse));
        },
      );
}
