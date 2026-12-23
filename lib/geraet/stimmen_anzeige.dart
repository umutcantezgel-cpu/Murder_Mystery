import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'stimmlager.dart';

/// Eine Zeile über einem Kapitel, solange seine Stimmen noch nicht alle auf dem
/// Gerät liegen: wie weit sie sind, und ein Knopf zum Laden oder Anhalten.
/// Danach, am PC und im Web nimmt sie keinen Platz ein.
class StimmenZeile extends StatelessWidget {
  StimmenZeile({super.key, required this.kapitel, Stimmlager? lager}) : lager = lager ?? Stimmlager.instanz;

  final String kapitel;
  final Stimmlager lager;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: lager,
        builder: (context, _) {
          final stand = lager.stand(kapitel);
          if (stand == null || stand.da >= stand.gesamt) return const SizedBox.shrink();
          final l = L.of(context);
          final s = MSchrift.von(context);
          final text = _hindernis(l, stand) ?? (stand.laeuft ? l.stimmen_laeuft(_mb(stand.da), _mb(stand.gesamt)) : l.stimmen_fehlen);
          return Padding(
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(text, style: s.leise)),
                    const SizedBox(width: MMass.s8),
                    stand.laeuft
                        ? MKnopf(text: l.stimmen_anhalten, art: MKnopfArt.leise, onPressed: lager.anhalten)
                        : MKnopf(text: l.stimmen_laden, art: MKnopfArt.leise, onPressed: () => lager.holen(kapitel)),
                  ],
                ),
                if (stand.laeuft) _Balken(stand),
              ],
            ),
          );
        },
      );
}

/// Karte im Profil: alle nachgeladenen Stimmen laden, anhalten oder löschen und
/// das Laden von selbst abschalten. Gibt es nichts nachzuladen, fehlt sie.
class StimmenKarte extends StatelessWidget {
  StimmenKarte({super.key, Stimmlager? lager}) : lager = lager ?? Stimmlager.instanz;

  final Stimmlager lager;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: lager,
        builder: (context, _) {
          final stand = lager.gesamt;
          if (stand == null) return const SizedBox.shrink();
          final l = L.of(context);
          final s = MSchrift.von(context);
          final hindernis = _hindernis(l, stand);
          return Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: MTafel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.stimmen_titel, style: s.ueberschrift),
                  const SizedBox(height: MMass.s8),
                  Text(l.stimmen_hinweis, style: s.text),
                  const SizedBox(height: MMass.s12),
                  Row(
                    children: [
                      Expanded(child: ExcludeSemantics(child: Text(l.stimmen_von_selbst, style: s.text))),
                      const SizedBox(width: MMass.s8),
                      MSchalter(wert: lager.erlaubt, onChanged: (w) => unawaited(lager.erlauben(w)), semantik: l.stimmen_von_selbst),
                    ],
                  ),
                  const SizedBox(height: MMass.s12),
                  Text(l.stimmen_stand(_mb(stand.da), _mb(stand.gesamt)), style: s.leise),
                  _Balken(stand),
                  if (hindernis != null) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(hindernis, style: s.leise)),
                  const SizedBox(height: MMass.s12),
                  Wrap(
                    spacing: MMass.s12,
                    runSpacing: MMass.s8,
                    children: [
                      if (stand.laeuft)
                        MKnopf(text: l.stimmen_anhalten, art: MKnopfArt.zweit, icon: Icons.pause_rounded, onPressed: lager.anhalten)
                      else if (stand.da < stand.gesamt)
                        MKnopf(text: l.stimmen_alle_laden, art: MKnopfArt.zweit, icon: Icons.download_rounded, onPressed: lager.allesLaden),
                      if (stand.da > 0)
                        MKnopf(text: l.stimmen_loeschen, art: MKnopfArt.leise, icon: Icons.delete_outline_rounded, onPressed: () => unawaited(lager.leeren())),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
}

double _mb(int bytes) => bytes / 1e6;

String? _hindernis(L l, StimmStand stand) => switch (stand.hindernis) {
      StimmHindernis.netz => l.stimmen_kein_netz,
      StimmHindernis.speicher => l.stimmen_kein_platz,
      null => null,
    };

class _Balken extends StatelessWidget {
  const _Balken(this.stand);

  final StimmStand stand;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s4),
      child: ExcludeSemantics(
        child: LinearProgressIndicator(
          value: stand.da / stand.gesamt,
          minHeight: 4,
          color: f.akzent,
          backgroundColor: f.papierLeise.withValues(alpha: 0.25),
        ),
      ),
    );
  }
}
