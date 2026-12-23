import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_ganze_worte.dart';
import '../widgets/m_knopf.dart';
import 'blatt.dart';

/// Rückfrage als Tafel über der abgedunkelten Seite. Knöpfe unten rechts.
/// Der Bildschirmleser liest Titel und Text als Dialog.
class MKarteikartenDialog extends StatelessWidget {
  const MKarteikartenDialog({super.key, required this.titel, this.text, this.inhalt, this.aktionen = const [], this.stempel, this.hoechstBreite = 520});

  final String titel;
  final String? text;

  /// Eigener Inhalt unter dem Text.
  final Widget? inhalt;
  final List<Widget> aktionen;

  /// Stempel oben rechts (z. B. „Vertraulich“).
  final String? stempel;

  /// Breiter wird die Karte nicht, auch wenn Platz ist.
  final double hoechstBreite;

  @override
  Widget build(BuildContext context) {
    final breite = MediaQuery.sizeOf(context).width;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: titel,
      child: Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: const RoundedRectangleBorder(),
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(horizontal: breite < 400 ? 14 : 40, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: hoechstBreite),
          child: MBlatt(
            stempel: stempel,
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
            child: Builder(
              builder: (context) {
                final s = MSchrift.von(context);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
                    const SizedBox(height: 12),
                    MGanzeWorte(titel, stil: s.ueberschrift.copyWith(fontSize: 32), minimum: 18),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (text != null) Text(text!, style: s.text),
                            if (inhalt != null) ...[const SizedBox(height: 12), inhalt!],
                          ],
                        ),
                      ),
                    ),
                    if (aktionen.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 8, children: aktionen),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Zeigt eine [MKarteikartenDialog]-Rückfrage mit zwei Knöpfen und liefert
/// `true` für [ja], `false` für [nein] (auch beim Wegtippen).
Future<bool> frageKarteikarte(
  BuildContext context, {
  required String titel,
  String? text,
  required String ja,
  required String nein,
  bool gefaehrlich = false,
}) async {
  Klang.instanz.spiele('blatt', laut: 0.7);
  final antwort = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.74),
    builder: (context) => MKarteikartenDialog(
      titel: titel,
      text: text,
      aktionen: [
        MKnopf(text: nein, art: MKnopfArt.zweit, onPressed: () => Navigator.of(context).pop(false)),
        MKnopf(text: ja, art: gefaehrlich ? MKnopfArt.gefahr : MKnopfArt.haupt, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  return antwort ?? false;
}
