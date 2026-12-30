import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../abend/online/qr_bild.dart';
import '../geraet/fernseher.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';

/// Legt [text] in die Zwischenablage. `false`, wenn der Browser es nicht erlaubt.
Future<bool> inDieAblage(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  } catch (e) {
    debugPrint('KOPIEREN fehler $e');
    return false;
  }
}

/// Kopiert [text] und sagt es mit [meldung]. Lässt der Browser das nicht zu, steht der Text
/// in einem Fenster zum Markieren: Ein Knopf, nach dem nichts passiert, sieht kaputt aus.
Future<void> kopiereMitMeldung(BuildContext context, String text, String meldung) async {
  if (Fernseher.ist) return amHandyAbholen(context, text);
  final melder = ScaffoldMessenger.of(context);
  if (await inDieAblage(text)) {
    melder.showSnackBar(SnackBar(content: Text(meldung)));
    return;
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => MKarteikartenDialog(
      titel: L.of(context).kopieren_selbst_titel,
      inhalt: SelbstKopieren(text),
      aktionen: [MKnopf(text: L.of(context).common_close, onPressed: () => Navigator.of(context).pop())],
    ),
  );
}

/// Vom Fernseher schickt niemand etwas weiter, und eine Zwischenablage nützt dort nichts. Steckt in [text] eine Adresse,
/// führt das Quadrat dorthin, sonst enthält es den Text selbst.
Future<void> amHandyAbholen(BuildContext context, String text) {
  final adresse = RegExp(r'https?://\S+').firstMatch(text)?.group(0);
  return showDialog<void>(
    context: context,
    builder: (context) => MKarteikartenDialog(
      titel: L.of(context).fernseher_abholen,
      inhalt: Row(
        children: [
          QrBild(daten: adresse ?? text, semantik: L.of(context).fernseher_qr, groesse: 190),
          const SizedBox(width: MMass.s20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(L.of(context).fernseher_abholen_text, style: MPapierSchrift.text),
                const SizedBox(height: MMass.s12),
                Text(text, maxLines: 6, overflow: TextOverflow.ellipsis, style: MPapierSchrift.maschine.copyWith(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
      aktionen: [MKnopf(text: L.of(context).common_close, onPressed: () => Navigator.of(context).pop())],
    ),
  );
}

/// Ein Text zum Markieren und Kopieren, wenn es der Knopf nicht kann.
class SelbstKopieren extends StatelessWidget {
  const SelbstKopieren(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(L.of(context).kopieren_selbst, style: MPapierSchrift.text),
      const SizedBox(height: MMass.s12),
      SelectableText(text, style: MPapierSchrift.maschine.copyWith(fontSize: 15)),
    ],
  );
}
