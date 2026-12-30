import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf;
import '../grosse_buehne/leinwand.dart';
import '../grosse_buehne/saalseiten.dart';
import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import 'am_schrank/krone.dart' show Uhrziffern;
import 'am_schrank/teile.dart' show Lampenreihe;
import 'ergebnis.dart';
import 'hausabend.dart';
import 'hausplan.dart';
import 'mannschaft.dart';
import 'runde.dart' show UnruhrundeTischState;
import 'tisch.dart';
import 'uhr.dart';
import 'unruh_seite.dart' show schranktitel;

/// „Das Haus Unruh“ auf dem großen Bildschirm: der Schrank von außen, seine Lampen und die Uhr. Was daran klemmt, sieht
/// nur, wer davorsteht, und wie man es löst, nur, wer das Handbuch hat.
class Unruhsaal extends StatelessWidget {
  const Unruhsaal(this.a, {super.key});
  final UnruhrundeTischState a;
  Hausabend get t => a.tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.unruh_titel, text: l.alibi_fassung);
    if (t.ruht && t.phase != Abendstand.leer) return a.saalhinweis(context, titel: l.unruh_ruht, text: l.unruh_ruht_text);
    return switch (t.phase) {
      Abendstand.leer => a.saalaufstellung(context, titel: l.unruh_titel, unter: l.saal_unter, mindestens: Hausabend.mindestens, schritte: [l.unruh_so_1, l.unruh_so_2, l.unruh_so_3]),
      Abendstand.laeuft => _spielt(context),
      Abendstand.danach => _danach(context),
    };
  }

  String _marke(L l) => a.neben?.marke ?? schranktitel(l, a.vorrat, t.tische.first.schrank!.plan);

  Widget _spielt(BuildContext context) {
    final l = L.of(context), vorher = t.tische.every((x) => x.phase == Hausphase.vorher), vorn = {for (final (i, s) in t.sitze.indexed) if (t.tische.any((x) => x.amSchrank == s.$1)) i};
    return a.saal(
      context,
      key: ValueKey('saal-schrank-${t.lauf}'),
      marke: _marke(l),
      titel: vorher ? l.unruh_titel : (t.wettlauf ? l.saal_unruh_wette : l.saal_unruh_los),
      text: vorher ? l.saal_unruh_vorher : l.saal_unruh_redet,
      reihe: a.saalreihe(t.sitze, dran: vorher ? const {} : vorn, fertig: vorher ? {for (final (i, s) in t.sitze.indexed) if (t.tische.any((x) => x.bereit(s.$1))) i} : const {}),
      child: _schraenke(context),
    );
  }

  Widget _schraenke(BuildContext context) => Row(
    children: [
      for (final (m, x) in t.tische.indexed) ...[
        if (m > 0) const SizedBox(width: 44),
        Expanded(child: Saalschrank(x, uhr: a.saaluhr(m), farbe: Mannschaft.farben[m], titel: t.wettlauf ? Mannschaft.name(L.of(context), m) : null, leute: [for (final (id, _) in x.sitze) a.karte(id)], hell: t.phase == Abendstand.danach && t.sieger == m, breit: !t.wettlauf)),
      ],
    ],
  );

  Widget _danach(BuildContext context) {
    final l = L.of(context), sieger = t.sieger, schau = t.tische[sieger ?? 0], v = a.vorrat, saat = schau.schrank!.saat;
    return a.saal(
      context,
      key: ValueKey('saal-danach-${t.lauf}'),
      marke: _marke(l),
      titel: !t.wettlauf ? Hausergebnis.titel(l, schau) : (sieger == null ? l.unruh_beide_zu : l.saal_unruh_sieg(Mannschaft.name(l, sieger))),
      text: !t.wettlauf ? Hausergebnis.text(schau, v) : (sieger == null ? v.stimme('zu', saat) : null),
      reihe: a.saalreihe(t.sitze, fertig: a.neben == null ? const {} : {for (var i = 0; i < t.sitze.length; i++) if (!t.fehlen.contains(i)) i}),
      child: _schraenke(context),
    );
  }
}

/// Ein Schrank mit seiner Uhr und seinen Lampen, daneben, wer davorsteht und wer liest.
class Saalschrank extends StatelessWidget {
  const Saalschrank(this.tisch, {super.key, required this.uhr, required this.farbe, this.titel, required this.leute, this.hell = false, this.breit = false});
  final Haustisch tisch;
  final Schrankuhr uhr;
  final Color farbe;
  final String? titel;
  final List<Kartenplatz> leute;
  final bool hell, breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = tisch, s = Saalschrift.von(context), f = MFarben.von(context), n = t.schrank!.faecher.length, laeuft = t.phase == Hausphase.spielt, vorher = t.phase == Hausphase.vorher;
    final stand = switch (t.phase) {
      Hausphase.vorher => l.unruh_noch_nicht_da,
      Hausphase.danach when t.geschafft => l.unruh_rest(Schrankuhr.zeige(t.rest)),
      Hausphase.danach when t.schrank!.zu => l.unruh_klemmt_kurz,
      _ => l.unruh_offene_faecher(t.faecherOffen, n),
    };
    final schrank = AspectRatio(aspectRatio: 0.8, child: CustomPaint(painter: Schrankbild(t.schrank!.plan.nummer ?? 3, offen: t.geschafft)));
    final daten = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: breit ? 150 : 104,
          child: laeuft ? ValueListenableBuilder(valueListenable: uhr.rest, builder: (context, r, _) => Uhrziffern(r, key: const ValueKey('saal-uhr'))) : (t.geschafft ? FittedBox(child: Sterne(t.sterne, groesse: 90)) : Uhrziffern(t.rest)),
        ),
        const SizedBox(height: 18),
        SizedBox(height: breit ? 64 : 48, child: FittedBox(child: Lampenreihe(an: t.faecherOffen, von: n))),
        const SizedBox(height: 10),
        Text(stand, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.text),
        Text(vorher ? '' : l.unruh_fehlerzahl(t.schrank!.fehler), key: const ValueKey('saal-fehler'), style: s.text.copyWith(color: t.schrank!.fehler > 0 ? const Color(0xFFFF9C80) : f.papierLeise)),
        const SizedBox(height: 14),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in leute)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    child: Column(
                      children: [
                        Kopf(p.platz, p.farbe, groesse: p.id == t.amSchrank ? 112 : 88),
                        if (p.id == t.amSchrank) Text(l.unruh_steht_vorn, style: s.text.copyWith(fontSize: 22, color: farbe)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: hell ? farbe : f.linie, width: hell ? 5 : 1.5)),
      child: Column(
        children: [
          if (titel case final x?) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(x, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueber.copyWith(color: farbe))),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(flex: breit ? 5 : 4, child: Center(child: schrank)),
                SizedBox(width: breit ? 60 : 16),
                Flexible(flex: 6, child: daten),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
