import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart';
import '../l10n/lookup.dart';
import '../rueckwaerts/buehne.dart';
import '../rueckwaerts/hausbild.dart' show zeichenFuer;
import '../rueckwaerts/nacht.dart';
import '../rueckwaerts/nachtspiel.dart' show Rollenzettel;
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'haende.dart';
import 'randseite.dart';
import 'tisch.dart';
import 'ton.dart';
import 'vorrat.dart' show Handstelle;

/// Was über der Karte liegt, solange man an einer Stelle zupackt, die zwei braucht.
class Haendefenster extends StatelessWidget {
  const Haendefenster({super.key, required this.v, required this.titel, required this.hilft, required this.onZu});
  final Vierhaendig v;

  /// Titel des Kapitels, er steht oben auf der Seite.
  final String titel;

  /// Wer hilft, wenn man allein ermittelt.
  final String hilft;
  final VoidCallback onZu;

  void _geh() {
    v.gehe();
    onZu();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: v, builder: _bild);

  Widget _bild(BuildContext context, Widget? _) {
    final l = L.of(context), t = v.tisch, n = t.nacht;
    final (satz, knoepfe) = switch (t.phase) {
      Handphase.frei => _anfang(l),
      Handphase.gerufen when v.dabei => (l.haende_wartet, [MKnopf(text: l.haende_spaeter, art: MKnopfArt.zweit, onPressed: _geh)]),
      Handphase.gerufen => (null, [MKnopf(text: l.haende_nicht, art: MKnopfArt.leise, onPressed: onZu), MKnopf(key: const ValueKey('haende-komme'), text: l.haende_komme, taste: 'E', icon: Icons.back_hand_rounded, onPressed: v.komme)]),
      _ when !v.dabei => (l.haende_besetzt(t.leute[0].$2, t.leute[1].$2), [MKnopf(text: l.haende_spaeter, art: MKnopfArt.zweit, onPressed: onZu)]),
      _ => (null, const <Widget>[]),
    };
    if (!v.dabei || t.phase == Handphase.frei || t.phase == Handphase.gerufen) return _zettel(context, satz, knoepfe);
    if (v.fort case final weg?) return _zettel(context, l.haende_weg(weg), [MKnopf(text: l.haende_spaeter, art: MKnopfArt.zweit, onPressed: _geh)]);
    if (t.phase == Handphase.spiel && n!.phase == Nachtphase.karte) return _rolle(context, n);
    if (v.schicht case final s? when !v.gefeiert) {
      return MFokusFang(
        key: ObjectKey(s),
        child: Aktenton(
          child: Nachtbuehne(
            schicht: s,
            namen: [for (final (_, name) in t.leute) name],
            wirt: s.auftrag.gesicht,
            onFertig: v.feiere,
            onRaus: _geh,
            onHilfe: v.hilfe,
            hilfe: l.haende_lassen,
          ),
        ),
      );
    }
    return _seite(context);
  }

  /// Noch hat niemand angepackt.
  (String, List<Widget>) _anfang(L l) {
    final r = v.runde, sonst = r == null ? 1 : r.imKapitel.where((m) => m.id != v.ich).length, weg = v.tisch.gegangen;
    final spaeter = MKnopf(text: l.haende_spaeter, art: MKnopfArt.leise, onPressed: onZu);
    if (weg != null && weg.allein == v.ich) return (l.haende_weg(weg.wer.$2), [spaeter, if (sonst > 0) MKnopf(text: l.haende_rufen, taste: 'E', icon: Icons.campaign_rounded, onPressed: v.rufe)]);
    if (r == null) return (l.haende_allein(hilft), [spaeter, MKnopf(key: const ValueKey('haende-los'), text: l.haende_hilft(hilft), taste: 'E', icon: Icons.back_hand_rounded, onPressed: v.rufe)]);
    if (sonst == 0) return (l.haende_keiner, [spaeter]);
    return (l.haende_zusammen, [spaeter, MKnopf(key: const ValueKey('haende-los'), text: l.haende_rufen, taste: 'E', icon: Icons.campaign_rounded, onPressed: v.rufe)]);
  }

  Widget _zettel(BuildContext context, String? satz, List<Widget> knoepfe) {
    final s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return ErmittlungsFenster(
      titel: v.stelle.name,
      onZu: v.tisch.phase != Handphase.frei && v.dabei ? _geh : onZu,
      knoepfe: knoepfe,
      kinder: [
        Text(v.stelle.anlass, style: s.text.copyWith(fontSize: breit ? 22 : 19, height: 1.4)),
        if (satz != null) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Text(satz, style: s.leise.copyWith(fontSize: breit ? 19 : 17, height: 1.35))),
      ],
    );
  }

  Widget _rolle(BuildContext context, Nachttisch n) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), ich = v.platz!, rolle = n.rolle(ich), art = v.stelle.art;
    final wartet = !n.fehlen.contains(ich), andere = v.tisch.leute[1 - ich].$2;
    return ErmittlungsFenster(
      key: ValueKey('haende-rolle-${v.tisch.anlauf}'),
      titel: v.stelle.name,
      onZu: _geh,
      knoepfe: [
        MKnopf(text: l.haende_spaeter, art: MKnopfArt.leise, onPressed: _geh),
        MKnopf(key: const ValueKey('haende-bereit'), text: wartet ? l.ein_wartet(andere) : l.haende_anpacken, taste: wartet ? null : 'E', icon: wartet ? Icons.hourglass_top_rounded : Icons.back_hand_rounded, onPressed: wartet ? null : v.bereit),
      ],
      kinder: [
        Aktenton(child: Rollenzettel(titel: v.vorrat.name(art), zeichen: zeichenFuer(art), text: v.vorrat.anleitung(art, rolle, akte: true))),
        Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(l.ein_andere(andere), style: s.leise.copyWith(fontSize: breit ? 19 : 17, height: 1.35))),
      ],
    );
  }

  Widget _seite(BuildContext context) {
    final l = L.of(context), t = v.tisch, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), offen = t.phase == Handphase.seite;
    final meine = t.wuensche[v.ich], andere = t.leute.where((x) => x.$1 != v.ich && x.$1 != Nachttisch.oma).firstOrNull;
    return ErmittlungsFenster(
      key: const ValueKey('haende-seite'),
      titel: l.haende_rand,
      breite: 700,
      onZu: offen ? null : onZu,
      knoepfe: [if (!offen) MKnopf(key: const ValueKey('haende-zu'), text: l.haende_zu, icon: Icons.menu_book_rounded, onPressed: onZu)],
      kinder: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 4, 8, MMass.s16), child: Randblatt(stelle: v.stelle, titel: titel, antwort: t.antwort, gestanden: context.read<MetaStore>().geloesteKapitel.contains(Handstelle.gestaendnis), gross: breit, schreibt: true)),
        if (offen) ...[
          Text(andere == null ? l.haende_frage_allein : l.haende_frage, style: s.ueberschrift.copyWith(fontSize: breit ? 24 : 20)),
          const SizedBox(height: MMass.s8),
          for (final (i, a) in v.stelle.antworten.indexed)
            WahlZeile(
              a.text,
              key: ValueKey('haende-wort-$i'),
              icon: Icons.edit_rounded,
              gewaehlt: meine == i,
              unter: andere != null && t.wuensche[andere.$1] == i ? andere.$2 : null,
              onTap: () => v.wort(i),
            ),
          if (andere != null) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.haende_einig, style: s.leise.copyWith(fontSize: 17))),
        ] else
          Text(l.haende_verzeiht, style: s.leise.copyWith(fontSize: breit ? 18 : 16)),
      ],
    );
  }
}
