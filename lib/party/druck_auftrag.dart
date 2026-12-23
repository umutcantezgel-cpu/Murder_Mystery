import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../stil/stil.dart';

/// Eine Person, deren Heft sich einzeln senden lässt: ihr Bild und der Knopf dazu.
typedef HeftVon = ({LookDef? look, Color? farbe, Widget knopf});

/// Der Druckauftrag: vorn die eine Datei mit allem, dann die Teile, darunter die Hefte für jede
/// Person mit ihrem Gesicht. Gemeinsam für Kammerspiel und Druckspiel.
class DruckAuftrag extends StatelessWidget {
  const DruckAuftrag({super.key, required this.titel, required this.hinweis, this.alles, this.teile = const [], this.jePerson, this.jePersonHinweis, this.hefte = const [], this.dazu = const []});

  final String titel, hinweis;
  final Widget? alles;
  final List<Widget> teile;
  final String? jePerson, jePersonHinweis;
  final List<HeftVon> hefte;

  /// Weitere Abschnitte ganz unten.
  final List<Widget> dazu;

  @override
  Widget build(BuildContext context) {
    final t = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
        const SizedBox(height: MMass.s8),
        Semantics(header: true, child: MGanzeWorte(titel, stil: t.ueberschrift.copyWith(fontSize: 32, height: 1.1), minimum: 18)),
        const SizedBox(height: MMass.s8),
        Text(hinweis, style: t.text),
        if (alles case final a?) ...[const SizedBox(height: MMass.s16), Align(alignment: Alignment.centerLeft, child: a)],
        if (teile.isNotEmpty) ...[const SizedBox(height: MMass.s16), Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: teile)],
        if (jePerson case final p?) ...[
          const SizedBox(height: MMass.s32),
          Semantics(header: true, child: MGanzeWorte(p, stil: t.zwischentitel.copyWith(fontSize: 23), minimum: 16)),
          if (jePersonHinweis case final h?) ...[const SizedBox(height: MMass.s4), Text(h, style: t.leise)],
          const SizedBox(height: MMass.s12),
          Wrap(
            spacing: MMass.s16,
            runSpacing: MMass.s12,
            children: [
              for (final h in hefte)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (h.look case final look?) ...[MPortrait(look: look, groesse: 48, akzent: h.farbe), const SizedBox(width: MMass.s4)],
                    Flexible(child: h.knopf),
                  ],
                ),
            ],
          ),
        ],
        ...dazu,
      ],
    );
  }
}
