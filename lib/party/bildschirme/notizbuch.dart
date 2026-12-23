import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/stil.dart';
import '../sitzung.dart';
import 'befragung.dart';
import 'einfluss_teile.dart';
import 'ermittlungsbogen.dart';
import 'moment.dart' show EinflussDarstellung, MomentKopf, momentTexte;
import 'solo_gespraeche.dart';

/// Das Notizbuch: ein Notizblock mit den gehörten Sprechblasen bzw. den
/// Antworten aus den Befragungen, den Funden je Entscheidung und dem Würfelprotokoll.
Future<void> zeigeNotizbuch(BuildContext context, PartySitzung s) => showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (c) => MKarteiFenster(
        art: PapierArt.notiz,
        titel: s.ui('ui.karte.notizbuch'),
        neigung: 0.003,
        inhalt: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (s.funde.isEmpty && s.soloNotizen.isEmpty && s.befragungsNotizen.isEmpty && s.erzaehlerNotizen.isEmpty && !_einflussNotizen(s))
              Text(s.ui('ui.karte.notizbuch_leer'), style: MPapierSchrift.leise),
            // Modell befragung (A-051): die Antworten, die die App auf die Fragen des Detektivs gab.
            if (s.befragungsNotizen.isNotEmpty) ...[
              MGanzwortText(s.ui('ui.befragung.notizen'), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
              const SizedBox(height: 10),
              for (final (i, k) in s.befragungsNotizen.indexed) Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BefragungsKarte(sitzung: s, karte: k, nr: i),
              ),
            ],
            // E-044: was der Erzähler zum Rundenstart für unbesetzte Gäste sprach, wortgleich.
            if (s.erzaehlerNotizen.isNotEmpty) ...[
              MGanzwortText(s.ui('ui.befragung.erzaehler_notizen'), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
              const SizedBox(height: 10),
              for (final k in s.erzaehlerNotizen) Padding(
                key: ValueKey('erzaehlt-$k'),
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(s.text(k), style: MPapierSchrift.kursiv),
              ),
            ],
            if (s.soloNotizen.isNotEmpty) ...[
              MGanzwortText(s.ui('ui.solo.notizen'), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
              const SizedBox(height: 10),
              for (final g in s.soloNotizen) Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BotSprechblase(sitzung: s, gespraech: g),
              ),
            ],
            for (final f in s.funde.entries) ...[
              Text(s.spiel.ermittlung.entscheidung(f.key).frage, style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot)),
              for (final a in f.value) Padding(padding: const EdgeInsets.only(top: 4, bottom: 8), child: Text(a.text, style: MPapierSchrift.text)),
              const SizedBox(height: 4),
            ],
            // „Dein Moment“: ausgepackte Fakten (§3.6), sie zählen wie ein Fund.
            if (s.einflussLage case final lage?) AusgepacktListe(folgen: lage.folgen, ermittlung: s.spiel.ermittlung, darstellung: EinflussDarstellung.sitzung(s)),
            // „Dein Moment“: gezeigte Randnotizen (Auspacken, Zusatzfunde, Nachfragen).
            if (s.einflussLage case final lage? when lage.randnotizen.isNotEmpty) ...[
              const SizedBox(height: 8),
              MomentKopf(momentTexte(c).einfluss_randnotiz),
              for (final n in lage.randnotizen) RandnotizAnsicht(id: n, ermittlung: s.spiel.ermittlung, darstellung: EinflussDarstellung.sitzung(s)),
            ],
            if (s.mitWuerfel) ...[
              const SizedBox(height: 12),
              MGanzwortText(s.ui('ui.zug.protokoll'), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
              const SizedBox(height: 4),
              if (s.wuerfe.isEmpty) Text(s.ui('ui.zug.kein_wurf'), style: MPapierSchrift.leise),
              for (final w in s.wuerfe) Text(
                w.vonHand
                    ? '${w.id} · ${w.stufe.wort} · ${L.of(c).selbst_protokoll}'
                    : '${w.id} · ${w.stufe.wort} · ${w.a} + ${w.b} + ${w.mod}${w.garantie ? ' · ${s.ui('ui.zug.garantie_kurz')}' : ''}',
                style: MPapierSchrift.maschine.copyWith(fontSize: 13),
              ),
            ],
          ],
        ),
        aktionen: [
          ErmittlungsbogenKnopf(sitzung: s),
          MKnopf(text: s.ui('ui.allgemein.zurueck'), art: MKnopfArt.zweit, onPressed: () => Navigator.of(c).pop()),
        ],
      ),
    );

/// Stehen Einträge von „Dein Moment“ im Notizbuch (ausgepackte Fakten, Randnotizen)?
bool _einflussNotizen(PartySitzung s) {
  final lage = s.einflussLage;
  return lage != null && (lage.randnotizen.isNotEmpty || AusgepacktListe.eintraege(lage.folgen, s.spiel.ermittlung).isNotEmpty);
}
