import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../karten/widgets/karten_ansicht.dart';
import '../../karten/widgets/karten_hand.dart';
import '../../stil/stil.dart';
import '../karten_figur.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import 'npc_karte.dart';

/// Frage vor einem Abstecher: Name, Hinweis auf Freiwilligkeit und Kosten, auf
/// Wunsch eine Abstecher-Karte (kostenlos). Erst „Erkunden“ beginnt den Weg.
/// Der Ort bleibt darüber zu sehen.
class AbstecherBestaetigung extends StatefulWidget {
  const AbstecherBestaetigung({super.key, required this.sitzung, required this.ort, required this.onAbbruch, required this.onLos});

  final PartySitzung sitzung;
  final AbstecherOrt ort;
  final VoidCallback onAbbruch;

  /// Beginnt die Erkundung; [karte] ist die eingesetzte Abstecher-Karte oder null.
  final ValueChanged<String?> onLos;

  @override
  State<AbstecherBestaetigung> createState() => _AbstecherBestaetigungState();
}

class _AbstecherBestaetigungState extends State<AbstecherBestaetigung> {
  String? _karte;

  PartySitzung get s => widget.sitzung;

  @override
  Widget build(BuildContext context) {
    const p = ZugParameter();
    final karten = kartenDerArt(s.vorrat, const {KartenArt.abstecher});
    final eingesetzt = karten.contains(_karte) ? _karte : null;
    final def = karten.isEmpty ? null : s.vorrat.karte(karten.first);
    final t = context.schrift;
    final breit = MRahmen.doppelseite(context);
    final hand = !s.hatKarten
        ? null
        : KartenHand(
            vorrat: s.vorrat,
            aktiv: karten,
            gewaehlt: {?eingesetzt},
            hinweis: def == null ? null : KartenTexte.erkundenKarte(def.titel),
            figurVon: s.kartenFigur,
            onTipp: (k) {
              if (k.art != KartenArt.abstecher || !s.vorrat.verfuegbar(k.id)) return;
              setState(() => _karte = _karte == k.id ? null : k.id);
            },
          );
    return MFilmszene(
      durchsichtig: true,
      marke: KartenTexte.erkundenMarke,
      ueberKnoepfen: breit ? hand : null,
      aktionen: [
        MKnopf(text: KartenTexte.erkundenLos, icon: Icons.explore_rounded, onPressed: () => widget.onLos(eingesetzt)),
        MKnopf(text: KartenTexte.erkundenNein, art: MKnopfArt.zweit, onPressed: widget.onAbbruch),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          OrtZeile(name: widget.ort.name),
          const SizedBox(height: MMass.s12),
          Text(KartenTexte.erkundenText, style: t.text),
          const SizedBox(height: MMass.s8),
          Text(KartenTexte.erkundenKosten(p.abstecher, p.abstecherPechZeit), style: t.maschine.copyWith(color: context.farben.akzentHell)),
          if (hand != null && !breit) ...[const SizedBox(height: MMass.s16), hand],
        ],
      ),
    );
  }
}

/// Fund eines Abstechers: Ort und Nebenfund (Stimmung, nie ein Hinweis zum Fall),
/// wie der Fund einer Entscheidung ([FundKarte]).
class AbstecherFundKarte extends StatelessWidget {
  const AbstecherFundKarte({super.key, required this.sitzung, required this.ort, required this.text, required this.onGelesen, this.wurf});

  final PartySitzung sitzung;
  final AbstecherOrt ort;
  final String text;
  final VoidCallback onGelesen;
  final Wurf? wurf;

  @override
  Widget build(BuildContext context) {
    final raum = sitzung.kanon.graph.orte[ort.ort]?.raum;
    final raumName = raum == null ? null : sitzung.kanon.graph.raeume[raum]?.anzeigename;
    return FundSzene(
      sitzung: sitzung,
      // Die Marke in Versalien bleibt: Tests und Browserproben suchen sie so.
      marke: KartenTexte.erkundenFund.toUpperCase(),
      wurf: wurf,
      onGelesen: onGelesen,
      kopf: OrtZeile(name: ort.name, unter: raumName != null && raumName != ort.name ? raumName : null),
      saetze: [text],
    );
  }
}
