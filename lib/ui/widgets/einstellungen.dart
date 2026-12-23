import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/rechner.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/mappe/assistent_formular.dart' show MPapierRegler;
import '../../stil/stil.dart';

/// Ton auf Papier: Kippschalter, darunter je ein Messingregler für Musik, Erzählerstimme,
/// Geräusche und Atmosphäre. Beim Loslassen des Geräuschreglers klingt ein Knopf in der
/// neuen Lautstärke; gespeichert wird erst dann. Steht im Profil und in der Pause.
class TonEinstellungen extends StatelessWidget {
  const TonEinstellungen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final k = Klang.instanz;
    return ListenableBuilder(
      listenable: Listenable.merge([k.an, k.lautstaerke, k.musikLautstaerke, k.stimmeLautstaerke]),
      builder: (context, _) {
        final an = k.an.value;
        final (effekte, atmosphaere) = k.lautstaerke.value;
        Widget regler(String titel, double wert, ValueChanged<double> setze, VoidCallback fertig) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(titel, style: MPapierSchrift.text.copyWith(color: an ? MRoh.tinte : MRoh.tinteLeise)),
                Semantics(
                  label: titel,
                  child: MPapierRegler(
                    child: Slider(
                      value: wert,
                      onChanged: an ? setze : null,
                      onChangeEnd: an ? (_) => fertig() : null,
                      semanticFormatterCallback: (v) => '${(v * 100).round()} %',
                    ),
                  ),
                ),
              ],
            );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.ton_titel, style: MPapierSchrift.ueberschrift)),
                MSchalter(
                  wert: an,
                  onChanged: (w) => unawaited(k.schalten(w)),
                  semantik: an ? l.ton_an : l.ton_aus,
                  symbolAn: Icons.volume_up_rounded,
                  symbolAus: Icons.volume_off_rounded,
                ),
              ],
            ),
            const SizedBox(height: MMass.s8),
            regler(l.ton_musik, k.musikLautstaerke.value, (v) => k.setzeLautstaerke(musik: v), () => k.setzeLautstaerke(speichern: true)),
            regler(l.ton_stimme, k.stimmeLautstaerke.value, (v) => k.setzeLautstaerke(stimme: v), () => k.setzeLautstaerke(speichern: true)),
            regler(l.ton_effekte, effekte, (v) => k.setzeLautstaerke(effekte: v), () {
              k.setzeLautstaerke(speichern: true);
              k.spiele('knopf');
            }),
            regler(l.ton_atmosphaere, atmosphaere, (v) => k.setzeLautstaerke(atmosphaere: v), () => k.setzeLautstaerke(speichern: true)),
          ],
        );
      },
    );
  }
}

/// Bildschirm auf Papier: Vollbild (nur am Rechner), weniger Bewegung, Größe der Oberfläche und die Tasten.
class BildschirmEinstellungen extends StatelessWidget {
  const BildschirmEinstellungen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final r = Rechner.instanz;
    final tasten = [
      (l.rechner_taste_pfeile, l.rechner_taste_kreuz, l.rechner_taste_waehlen),
      (l.rechner_taste_eingabe, 'A', l.rechner_taste_druecken),
      ('Esc', 'B', l.rechner_taste_zurueck),
      ('Pause', 'Start', l.rechner_taste_pause),
      ('W A S D', l.rechner_taste_stick, l.rechner_taste_laufen),
      ('E', 'A', l.rechner_taste_ansprechen),
      ('L', 'X', l.rechner_taste_liste),
      ('N', 'Y', l.rechner_taste_notizbuch),
      if (Rechner.aktiv) ('F11', null, l.rechner_vollbild),
    ];
    return ListenableBuilder(
      listenable: Listenable.merge([r.vollbild, r.groesse, r.ruhig]),
      builder: (context, _) {
        final stufe = Rechner.groessen.indexOf(r.groesse.value);
        Widget schalter(String titel, MSchalter s) => Padding(
              padding: const EdgeInsets.only(top: MMass.s8),
              child: Row(children: [Expanded(child: Text(titel, style: MPapierSchrift.text)), s]),
            );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.rechner_titel, style: MPapierSchrift.ueberschrift),
            if (Rechner.aktiv)
              schalter(
                l.rechner_vollbild,
                MSchalter(
                  wert: r.vollbild.value,
                  onChanged: (w) => unawaited(r.setzeVollbild(w)),
                  semantik: r.vollbild.value ? l.rechner_vollbild_an : l.rechner_vollbild_aus,
                  symbolAn: Icons.fullscreen_rounded,
                  symbolAus: Icons.fullscreen_exit_rounded,
                ),
              ),
            schalter(
              l.rechner_ruhig,
              MSchalter(
                wert: r.ruhig.value,
                onChanged: (w) => unawaited(r.setzeRuhig(w)),
                semantik: r.ruhig.value ? l.rechner_ruhig_an : l.rechner_ruhig_aus,
                symbolAn: Icons.self_improvement_rounded,
                symbolAus: Icons.directions_run_rounded,
              ),
            ),
            const SizedBox(height: MMass.s8),
            Text(l.rechner_groesse, style: MPapierSchrift.text),
            Semantics(
              label: l.rechner_groesse,
              child: MPapierRegler(
                child: Slider(
                  value: (stufe < 0 ? 1 : stufe).toDouble(),
                  max: Rechner.groessen.length - 1,
                  divisions: Rechner.groessen.length - 1,
                  onChanged: (v) => unawaited(r.setzeGroesse(Rechner.groessen[v.round()])),
                  semanticFormatterCallback: (v) => '${(Rechner.groessen[v.round()] * 100).round()} %',
                ),
              ),
            ),
            if (Eingabe.tastatur) ...[
              const SizedBox(height: MMass.s12),
              Text(l.rechner_tasten, style: MPapierSchrift.zwischentitel),
              const SizedBox(height: MMass.s8),
              for (final (taste, pad, wirkung) in tasten)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(width: 92, child: Align(alignment: Alignment.centerLeft, child: MTaste(taste, pad: pad))),
                      Expanded(child: Text(wirkung, style: MPapierSchrift.maschine.copyWith(fontSize: 14, color: MRoh.tinteLeise))),
                    ],
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
