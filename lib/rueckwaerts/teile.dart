import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'album.dart';
import 'stand.dart';
import 'vorrat.dart';

enum Nachtart { nacht, tag, frei }

/// Was eine Gruppe als Nächstes spielt.
typedef Nachtwahl = ({Nachtart art, int nr, int stufe});

String stufenname(L l, int stufe) => switch (stufe) { 0 => l.ein_stufe_0, 1 => l.ein_stufe_1, 2 => l.ein_stufe_2, _ => l.ein_stufe_3 };

/// Eine Zeile, hinter der es weitergeht: links ein Zeichen oder das Ding dieser Nacht.
class Nachttuer extends StatelessWidget {
  const Nachttuer({super.key, required this.titel, required this.text, required this.onTap, this.icon, this.ding, this.sterne, this.aktiv = false});
  final String titel, text;
  final IconData? icon;
  final int? ding, sterne;
  final bool aktiv;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), zu = onTap == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        enabled: !zu,
        selected: aktiv,
        child: MTipp(
          onTap: onTap,
          child: Opacity(
            opacity: zu ? 0.55 : 1,
            child: Container(
              padding: EdgeInsets.fromLTRB(14, breit ? 11 : 9, 12, breit ? 12 : 10),
              decoration: BoxDecoration(color: aktiv ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(8), border: Border.all(color: aktiv ? f.akzent : f.akzent.withValues(alpha: 0.5), width: aktiv ? 3 : 1.6)),
              child: Row(
                children: [
                  if (ding case final n? when !zu)
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: AlsBild(feinheit: 2, child: CustomPaint(size: const Size.square(52), painter: Dingbild(n, grund: f.flaecheHoch))))
                  else
                    Container(width: 48, height: 48, decoration: BoxDecoration(color: f.akzent, shape: BoxShape.circle), alignment: Alignment.center, child: Icon(zu ? Icons.lock_rounded : icon, color: f.akzentAuf, size: 27)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 24 : 20, height: 1.15)), if (text.isNotEmpty) Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25))],
                    ),
                  ),
                  if (sterne case final n?) Sterne(n, groesse: breit ? 26 : 22),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Reihe von Schwierigkeiten zum Antippen.
class Stufenreihe extends StatelessWidget {
  const Stufenreihe({super.key, required this.stufe, required this.onStufe});
  final int stufe;
  final ValueChanged<int> onStufe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.ein_wie_schwer, style: s.ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 26 : 21, height: 1.15)),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < 4; i++)
              Semantics(selected: i == stufe, child: MKnopf(key: ValueKey('nacht-stufe-$i'), text: stufenname(l, i), art: i == stufe ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => onStufe(i))),
          ],
        ),
      ],
    );
  }
}

/// Welche Nacht, der Auftrag des Tages oder irgendein Haus.
class Nachtauswahl extends StatelessWidget {
  const Nachtauswahl({super.key, required this.vorrat, required this.stand, required this.wahl, required this.onWahl});
  final Nachtvorrat vorrat;
  final Nachtstand stand;
  final Nachtwahl wahl;
  final ValueChanged<Nachtwahl> onWahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.ein_wahl_nacht, style: s.ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15)),
        const SizedBox(height: MMass.s12),
        for (var i = 0; i < Nachtvorrat.naechte; i++)
          if (stand.offen(i))
            Nachttuer(
              key: ValueKey('nacht-wahl-nr-$i'),
              ding: i,
              titel: '${i + 1}. ${vorrat.titel(i)}',
              text: vorrat.ding(i),
              sterne: stand.sterneFuer(i) > 0 ? stand.sterneFuer(i) : null,
              aktiv: wahl.art == Nachtart.nacht && wahl.nr == i,
              onTap: () => onWahl((art: Nachtart.nacht, nr: i, stufe: wahl.stufe)),
            ),
        Nachttuer(key: const ValueKey('nacht-wahl-tag'), icon: Icons.today_rounded, titel: l.ein_tag, text: l.ein_tag_text, aktiv: wahl.art == Nachtart.tag, onTap: () => onWahl((art: Nachtart.tag, nr: 0, stufe: wahl.stufe))),
        Nachttuer(key: const ValueKey('nacht-wahl-frei'), icon: Icons.casino_rounded, titel: l.ein_frei, text: l.ein_frei_text, aktiv: wahl.art == Nachtart.frei, onTap: () => onWahl((art: Nachtart.frei, nr: 0, stufe: wahl.stufe))),
        if (wahl.art == Nachtart.frei) Stufenreihe(stufe: wahl.stufe, onStufe: (i) => onWahl((art: Nachtart.frei, nr: 0, stufe: i))),
      ],
    );
  }
}
