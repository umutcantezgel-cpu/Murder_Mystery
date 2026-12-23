import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart' show UhrAktion;

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/sitzung.dart';
import '../stil/stil.dart';
import '../ui/widgets/einstellungen.dart';

/// Wie es nach der Pause weitergeht.
enum PauseWahl {
  /// Der Abend geht an derselben Stelle weiter.
  weiter,

  /// Zurück in die Detektei; der Abend bleibt gespeichert.
  spaeter,

  /// Der Abend endet ohne Belohnung und wird gelöscht (schon bestätigt).
  abbrechen,
}

/// Die Pause des Abends (Solo und reihum) als Karteikarte: Ton, am breiten Bildschirm auch
/// Vollbild, Größe und Tasten, darunter die Ausgänge. Solange sie offen ist, stehen die
/// Rundenuhr und die Erzählerstimme. Wegtippen gilt als Weiterspielen.
Future<PauseWahl> zeigePause(BuildContext context, PartySitzung sitzung) async {
  Klang.instanz.spiele('blatt', laut: 0.7);
  final uhrLief = sitzung.uhrInPhase && sitzung.uhrSteuerbar && sitzung.uhr.laeuft;
  if (uhrLief) sitzung.uhrAktion(UhrAktion.pause);
  Klang.instanz.stimmeAnhalten(true);
  final wahl = await showDialog<PauseWahl>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        builder: (_) => _PauseKarte(solo: sitzung.solo),
      ) ??
      PauseWahl.weiter;
  if (wahl == PauseWahl.weiter) {
    Klang.instanz.stimmeAnhalten(false);
    if (uhrLief && !sitzung.uhr.laeuft) sitzung.uhrAktion(UhrAktion.weiter);
  }
  return wahl;
}

class _PauseKarte extends StatelessWidget {
  const _PauseKarte({required this.solo});

  final bool solo;

  Future<void> _abbrechen(BuildContext context) async {
    final l = L.of(context);
    final ja = await frageKarteikarte(
      context,
      titel: l.abend_abbrechen_titel,
      text: l.abend_abbrechen_text,
      ja: l.abend_abbrechen_ja,
      nein: l.abend_abbrechen_nein,
      gefaehrlich: true,
    );
    if (context.mounted) Navigator.of(context).pop(ja ? PauseWahl.abbrechen : PauseWahl.weiter);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final breit = MRahmen.doppelseite(context);
    void schliesse(PauseWahl w) => Navigator.of(context).pop(w);
    // Nebeneinander steht „Weiterspielen“ rechts, untereinander (am Handy) oben.
    final knoepfe = [
      MKnopf(text: l.abend_abbrechen, art: MKnopfArt.zweit, breit: !breit, onPressed: () => unawaited(_abbrechen(context))),
      MKnopf(text: l.abend_pause_verlassen, art: MKnopfArt.zweit, breit: !breit, onPressed: () => schliesse(PauseWahl.spaeter)),
      MKnopf(text: l.abend_abbrechen_nein, breit: !breit, onPressed: () => schliesse(PauseWahl.weiter)),
    ];
    return MKarteikartenDialog(
      titel: l.abend_pause,
      text: solo ? l.abend_pause_text_solo : l.abend_pause_text,
      hoechstBreite: breit ? 920 : 520,
      inhalt: breit
          ? const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: TonEinstellungen()),
                SizedBox(width: MMass.s32),
                Expanded(child: BildschirmEinstellungen()),
              ],
            )
          : const HandyEinstellungen(),
      linien: false,
      aktionen: breit ? knoepfe : knoepfe.reversed.toList(),
    );
  }
}
