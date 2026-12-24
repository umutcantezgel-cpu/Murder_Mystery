import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'party_stil.dart';
import 'sitzung.dart';

/// Rückblick auf die Entscheidungen des Abends, erst in der Auflösung zu zeigen: was gewählt
/// wurde, ob es die heiße Spur war, und sonst, welche es gewesen wäre und warum.
///
/// Daraus werden die Punkte am Ende und das bessere der beiden richtigen Enden. Ohne diesen
/// Rückblick bliebe eine Zahl stehen, die sich niemand erklären kann.
class Spurenweg extends StatelessWidget {
  const Spurenweg({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final s = sitzung, spiel = s.spiel, solo = s.solo ? 'ja' : 'nein';
    final wege = [
      for (final e in spiel.ermittlung.entscheidungen)
        if (spiel.gewaehlt[e.id] case final wahl?) (e, wahl, spiel.ermittlung.istRichtig(e.id, wahl, s.pfad) || spiel.geklaert(e.id)),
    ];
    if (wege.isEmpty) return const SizedBox.shrink();
    final meister = _meisterAb(spiel);
    return MBlatt(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(oberflaeche.spurenweg_titel(solo), style: MPapierSchrift.ueberschrift),
          Text(
            [
              oberflaeche.spurenweg_zahl('${spiel.punkte}', '${spiel.ermittlung.entscheidungen.length}'),
              if (meister != null) oberflaeche.spurenweg_meister(solo, '$meister'),
            ].join(' '),
            style: MPapierSchrift.leise,
          ),
          const SizedBox(height: MMass.s16),
          MSpalten(
            spalten: 3,
            abstand: MMass.s24,
            kinder: [for (final (e, wahl, heiss) in wege) _Weg(sitzung: s, entscheidung: e, wahl: wahl, heiss: heiss)],
          ),
        ],
      ),
    );
  }

  /// Ab wie vielen heißen Spuren das beste Ende wartet; `null`, wenn es erreicht ist.
  static int? _meisterAb(Spiel spiel) {
    final ab = [for (final r in spiel.enden.regeln) if (r.richtig) r.punkteVon].fold(0, (a, b) => a > b ? a : b);
    return spiel.ende.richtig && spiel.endwert >= ab ? null : ab;
  }
}

class _Weg extends StatelessWidget {
  const _Weg({required this.sitzung, required this.entscheidung, required this.wahl, required this.heiss});

  final PartySitzung sitzung;
  final Entscheidung entscheidung;
  final String wahl;
  final bool heiss;

  static const _gruen = Color(0xFF5CC98A);

  @override
  Widget build(BuildContext context) {
    final e = entscheidung, pfad = sitzung.pfad, besser = e.option(e.richtig[pfad]!);
    // Das Gesicht zur heißen Spur: So bleibt hängen, wen man beim nächsten Mal fragt.
    final person = besser.ziel['person'];
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1, right: MMass.s8),
            child: Icon(heiss ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: heiss ? _gruen : MPapierSchrift.leise.color),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(e.frage, style: MPapierSchrift.zwischentitel.copyWith(color: context.farben.akzent)),
                const SizedBox(height: 2),
                Text(heiss ? oberflaeche.spurenweg_heiss(e.option(wahl).text) : e.option(wahl).text, style: MPapierSchrift.text),
                if (!heiss) ...[
                  const SizedBox(height: MMass.s8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (person != null) ...[
                        ExcludeSemantics(child: MPortrait(look: sitzung.figurAussehen(person), groesse: 44, akzent: sitzung.figurFarbe(person))),
                        const SizedBox(width: MMass.s12),
                      ],
                      Expanded(
                        child: Text(
                          [oberflaeche.spurenweg_besser(besser.text), ?e.begruendungFuer(pfad)?.text].join(' '),
                          style: MPapierSchrift.leise,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
