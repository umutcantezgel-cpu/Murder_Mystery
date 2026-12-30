import 'package:flutter/material.dart';

import '../../geraet/fernseher.dart';
import '../../l10n/lookup.dart';
import '../eingabe.dart';
import '../tokens.dart';
import 'm_fokus_fang.dart';

/// Eine Taste der Tastatur als kleines getipptes Kästchen, auf Papier oder [hell] über der Szene.
/// Spielt jemand mit dem Controller, steht dort dessen Knopf [pad].
class MTaste extends StatelessWidget {
  const MTaste(this.text, {super.key, this.pad, this.hell = false, this.farbe});

  final String text;

  /// Knopf am Controller mit derselben Wirkung.
  final String? pad;
  final bool hell;

  /// Andere Tinte, etwa auf Zeitungspapier.
  final Color? farbe;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([Eingabe.pad, Eingabe.fernbedienung, if (Fernseher.ist) FocusManager.instance]),
    builder: (context, _) {
      final knopf = Eingabe.pad.value ? pad : null;
      if (!Eingabe.fernbedienung.value || knopf == null) return _kasten(knopf ?? text);
      return switch (knopf) {
        'A' => _kasten('OK'),
        'B' => _kasten(null),
        // Wer in einer Szene steht, hält für X die OK-Taste gedrückt (`Steuergeraet`).
        'X' when MFokus.szeneVorn => _kasten(L.of(context).taste_ok_halten),
        // Alles andere gibt es nur auf manchen Fernbedienungen (bunte Tasten, Programm hoch und runter). Mit dem Kreuz
        // kommt man auch hin.
        _ => const SizedBox.shrink(),
      };
    },
  );

  /// Ohne [wort] der Pfeil der Zurück-Taste.
  Widget _kasten(String? wort) {
    final farbe = this.farbe ?? (hell ? MRoh.messingHell : MRoh.tinte);
    final strich = BorderSide(color: farbe.withValues(alpha: 0.4));
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 22),
        padding: const EdgeInsets.fromLTRB(6, 2, 6, 3),
        decoration: BoxDecoration(
          color: hell ? const Color(0x99100E14) : farbe.withValues(alpha: 0.06),
          border: Border(left: strich, top: strich, right: strich, bottom: strich.copyWith(width: 2.5)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: wort == null
            ? Icon(Icons.undo_rounded, size: 14, color: farbe)
            : Text(
                wort,
                textAlign: TextAlign.center,
                style: MRohSchrift.schreibmaschine.copyWith(fontSize: 12, height: 1.1, color: farbe),
              ),
      ),
    );
  }
}
