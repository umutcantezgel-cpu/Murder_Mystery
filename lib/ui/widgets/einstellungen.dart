import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/protokoll.dart' if (dart.library.js_interop) '../../app/protokoll_web.dart';
import '../../app/rechner.dart';
import '../../klang/klang.dart';
import '../../klang/klangtext.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';

/// Kopf eines Abschnitts der Einstellungen: groß geschrieben, rechts was dazugehört, darunter eine Linie.
class EinstellungsKopf extends StatelessWidget {
  const EinstellungsKopf(this.text, {super.key, this.rechts});

  final String text;
  final Widget? rechts;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Semantics(header: true, child: MGanzeWorte(text, stil: MSchrift.von(context).ueberschrift, minimum: 18))),
                ?rechts,
              ],
            ),
            const SizedBox(height: MMass.s4),
            ColoredBox(color: MFarben.von(context).linieStark, child: const SizedBox(height: 1)),
          ],
        ),
      );
}

/// Ton: der Schalter im Kopf, darunter je ein Pegel für Musik, Erzählerstimme, Geräusche und
/// Atmosphäre. Beim Loslassen des Geräuschreglers klingt ein Knopf in der neuen Lautstärke;
/// gespeichert wird erst dann. Steht im Profil und in der Pause.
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
        void sichern(double _) => k.setzeLautstaerke(speichern: true);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EinstellungsKopf(
              l.ton_titel,
              rechts: MSchalter(
                wert: an,
                onChanged: (w) => unawaited(k.schalten(w)),
                semantik: an ? l.ton_an : l.ton_aus,
                symbolAn: Icons.volume_up_rounded,
                symbolAus: Icons.volume_off_rounded,
              ),
            ),
            for (final (titel, wert, setze, fertig) in <(String, double, ValueChanged<double>, ValueChanged<double>)>[
              (l.ton_musik, k.musikLautstaerke.value, (v) => k.setzeLautstaerke(musik: v), sichern),
              (l.ton_stimme, k.stimmeLautstaerke.value, (v) => k.setzeLautstaerke(stimme: v), sichern),
              (l.ton_effekte, effekte, (v) => k.setzeLautstaerke(effekte: v), (v) {
                sichern(v);
                k.spiele('knopf');
              }),
              (l.ton_atmosphaere, atmosphaere, (v) => k.setzeLautstaerke(atmosphaere: v), sichern),
            ])
              MReglerZeile(text: titel, wert: wert, onChanged: an ? setze : null, onChangeEnd: an ? fertig : null),
            const SizedBox(height: MMass.s4),
            const KlangtextSchalter(),
          ],
        );
      },
    );
  }
}

/// Alles, was am Handy einzustellen ist: Ton und „Klare Schrift“.
class HandyEinstellungen extends StatelessWidget {
  const HandyEinstellungen({super.key});

  @override
  Widget build(BuildContext context) => const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [TonEinstellungen(), KlareSchriftSchalter()],
      );
}

/// „Klare Schrift“ als Zeile. Steht am Rechner in [BildschirmEinstellungen], am Handy unter dem Ton.
class KlareSchriftSchalter extends StatelessWidget {
  const KlareSchriftSchalter({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return ValueListenableBuilder(
      valueListenable: MKlareSchrift.schalter,
      builder: (context, an, _) => MSchalterZeile(
        key: const ValueKey('klare-schrift'),
        text: l.klare_schrift,
        wert: an,
        onChanged: (w) => unawaited(Rechner.instanz.setzeKlareSchrift(w)),
        semantik: an ? l.klare_schrift_an : l.klare_schrift_aus,
        symbolAn: Icons.title_rounded,
        symbolAus: Icons.draw_rounded,
      ),
    );
  }
}

/// Bildschirm: Vollbild (am Rechner und im Browser), weniger Bewegung, Größe der Oberfläche und die Tasten.
class BildschirmEinstellungen extends StatelessWidget {
  const BildschirmEinstellungen({super.key, this.protokoll = false});

  /// Zeigt am Rechner unten den Weg zum Fehlerprotokoll. Nur im Profil: In der Pause wäre es im Weg.
  final bool protokoll;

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
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EinstellungsKopf(l.rechner_titel),
            if (Rechner.kannVollbild)
              MSchalterZeile(
                text: l.rechner_vollbild,
                wert: r.vollbild.value,
                onChanged: (w) => unawaited(r.setzeVollbild(w)),
                semantik: r.vollbild.value ? l.rechner_vollbild_an : l.rechner_vollbild_aus,
                symbolAn: Icons.fullscreen_rounded,
                symbolAus: Icons.fullscreen_exit_rounded,
              ),
            MSchalterZeile(
              text: l.rechner_ruhig,
              wert: r.ruhig.value,
              onChanged: (w) => unawaited(r.setzeRuhig(w)),
              semantik: r.ruhig.value ? l.rechner_ruhig_an : l.rechner_ruhig_aus,
              symbolAn: Icons.self_improvement_rounded,
              symbolAus: Icons.directions_run_rounded,
            ),
            const KlareSchriftSchalter(),
            MReglerZeile(
              text: l.rechner_groesse,
              wert: (stufe < 0 ? 1 : stufe).toDouble(),
              max: Rechner.groessen.length - 1,
              stufen: Rechner.groessen.length - 1,
              onChanged: (v) => unawaited(r.setzeGroesse(Rechner.groessen[v.round()])),
              anzeige: (v) => '${(Rechner.groessen[v.round()] * 100).round()} %',
            ),
            if (Eingabe.tastatur) ...[
              const SizedBox(height: MMass.s24),
              EinstellungsKopf(l.rechner_tasten),
              for (final (taste, pad, wirkung) in tasten)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(width: 92, child: Align(alignment: Alignment.centerLeft, child: MTaste(taste, pad: pad))),
                      Expanded(child: Text(wirkung, style: MPapierSchrift.leise)),
                    ],
                  ),
                ),
            ],
            if (protokoll && Rechner.aktiv) ...[
              const SizedBox(height: MMass.s12),
              Text(l.protokoll_text, style: MPapierSchrift.leise),
              const SizedBox(height: MMass.s8),
              Align(
                alignment: Alignment.centerLeft,
                child: MKnopf(
                  text: l.protokoll_zeigen,
                  art: MKnopfArt.zweit,
                  icon: Icons.folder_open_rounded,
                  onPressed: () => unawaited(Protokoll.zeigen()),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
