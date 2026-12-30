import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../grosse_buehne/finale.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/nachlauf.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../grosse_buehne/tafel.dart';
import '../../klang/durchsage.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../auftritt.dart';
import '../spiel.dart';
import '../teile.dart';
import '../zeichen.dart';
import '../zeichenblatt.dart';
import '../vorrat.dart';
import 'seite.dart' show AlibirundeTischState;
import 'tisch.dart';

/// „Das falsche Alibi“ auf dem großen Bildschirm: die Frage, die alle hören, das Blatt, auf dem gerade gezeichnet wird,
/// und die Auszählung. Welche Karte jemand hat, steht nur auf dem Handy.
class Alibisaal extends StatelessWidget {
  const Alibisaal(this.a, {super.key});
  final AlibirundeTischState a;
  Alibitisch get t => a.tisch;

  /// So lange bleiben der Stempel und die Auflösung stehen, bevor es auf allen Geräten weitergeht.
  static const stempelzeit = Duration(milliseconds: 5200), ratezeit = Duration(milliseconds: 5200);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = a.spiel;
    if (s == null) return a.saalaufstellung(context, titel: l.alibi_titel, unter: l.saal_unter, mindestens: Alibispiel.mindestens, schritte: [l.alibi_verhoer_text, l.alibi_skizze_text, l.alibi_geschichten_text]);
    if (t.andereFassung) return a.saalhinweis(context, titel: l.alibi_titel, text: l.alibi_fassung);
    if (t.ruht) return a.saalhinweis(context, titel: l.alibi_ruht, text: l.alibi_ruht_text);
    return switch (s.phase) {
      Alibiphase.karten => _karten(context, s),
      Alibiphase.fragen => _frage(context, s),
      Alibiphase.zeichnen => _zeichnen(context, s),
      Alibiphase.beraten => _beraten(context, s),
      Alibiphase.raten || Alibiphase.stand when !a.ausgezaehlt(s) => _auszaehlung(context, s),
      Alibiphase.raten => _raten(context, s),
      Alibiphase.stand when s.r.enttarnt && s.r.geraten != null && !a.aufgeloest(s) => _raten(context, s),
      Alibiphase.stand => _stand(context, s),
      _ => _ende(context, s),
    };
  }

  Widget _seite(BuildContext context, Alibispiel s, {required String key, String? marke, required String titel, String? text, bool dran = false, bool fertig = false, bool vorher = false, required Widget child}) {
    final fehlen = t.fehlen;
    return a.saal(
      context,
      key: ValueKey('saal-$key-${s.runde}'),
      marke: a.neben?.marke ?? marke ?? rundenmarke(L.of(context), s),
      titel: titel,
      text: text,
      reihe: a.saalreihe(
        [for (final p in s.leute) (p.gast, p.name)],
        dran: dran ? fehlen.toSet() : const {},
        fertig: fertig ? {for (final i in s.r.reihe) if (!fehlen.contains(i)) i} : const {},
        // Unten stehen die neuen Punkte erst, wenn oben alles aufgelöst ist.
        dazu: (i) => '${s.leute[i].punkte - (vorher && s.phase == Alibiphase.stand ? s.leute[i].dazu.lastOrNull ?? 0 : 0)}',
      ),
      child: child,
    );
  }

  Widget _karten(BuildContext context, Alibispiel s) {
    final l = L.of(context), f = MFarben.von(context);
    return _seite(
      context,
      s,
      key: 'karten',
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: artname(l, s.r.art),
      text: t.mitgenommen == null ? l.saal_alibi_karten : l.alibi_neu_gemischt(t.mitgenommen!),
      fertig: true,
      child: Row(
        children: [
          SizedBox(width: 320, child: Icon(artbild(s.r.art), size: 260, color: f.akzent)),
          const SizedBox(width: 40),
          Expanded(
            child: Center(
              child: Saalschritte(switch (s.r.art) {
                Rundenart.verhoer => [l.alibi_verhoer_1, l.alibi_verhoer_2, l.alibi_verhoer_3],
                Rundenart.geschichten => [l.alibi_geschichten_1, l.alibi_geschichten_2, l.alibi_geschichten_3],
                Rundenart.skizze => [l.alibi_skizze_1, l.alibi_skizze_2, l.alibi_skizze_3],
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _frage(BuildContext context, Alibispiel s) {
    final (:wen, :karte) = s.jetzt;
    final l = L.of(context), leute = s.plaetze, mach = karte.art == Kartenart.mach, wer = wen == null ? '' : s.leute[wen].name;
    return _seite(
      context,
      s,
      key: 'frage',
      titel: wen == null ? l.alibi_alle : (mach ? l.alibi_mach_an(wer) : l.alibi_frage_an(wer)),
      text: wen == null ? l.alibi_alle_text : (mach ? l.saal_alibi_macht(wer) : l.saal_alibi_antworte(wer)),
      dran: true,
      child: Row(
        children: [
          SizedBox(
            width: 380,
            child: Center(
              child: a.zaehlt
                  ? AufDrei(key: ValueKey('saal-drei-${s.frage}'), groesse: 330, onJetzt: () {})
                  : wen == null
                  ? FittedBox(child: SizedBox(width: 420, child: Wrap(spacing: 12, runSpacing: 10, alignment: WrapAlignment.center, children: [for (final (i, p) in leute.indexed) if (!s.leer.contains(i)) Kopf(p, stiftfarben[i], groesse: 118, name: false)])))
                  : FittedBox(child: Kopf(leute[wen], stiftfarben[wen], groesse: 320, name: false)),
            ),
          ),
          const SizedBox(width: 54),
          Expanded(child: Center(child: Durchsage(zeilen: [('protokoll', karte.text)], child: _Saalfrage(karte)))),
        ],
      ),
    );
  }

  Widget _zeichnen(BuildContext context, Alibispiel s) {
    final l = L.of(context);
    return _seite(
      context,
      s,
      key: 'zeichnen',
      marke: '${artname(l, s.r.art)} · ${l.alibi_strich_nr(s.zug + 1, s.zuege)}',
      titel: l.alibi_zeichnet(s.leute[s.zeichnet].name),
      text: l.saal_alibi_strich,
      dran: true,
      child: _blatt((breite) => Zeichenblatt(breite: breite, striche: s.r.striche, farben: stiftfarben, stift: stiftfarben[s.zeichnet], fremd: a.fremd)),
    );
  }

  /// So groß, wie das Papier in den Platz passt.
  Widget _blatt(Widget Function(double breite) baue) => LayoutBuilder(builder: (context, box) => Center(child: baue(math.min(box.maxWidth, (box.maxHeight - 6) / Skizze.hoch))));

  Widget _beraten(BuildContext context, Alibispiel s) {
    final l = L.of(context), skizze = s.r.art == Rundenart.skizze;
    return _seite(
      context,
      s,
      key: 'beraten',
      titel: l.alibi_beraten,
      text: l.saal_alibi_stimmt,
      fertig: true,
      child: Row(
        children: [
          Expanded(child: skizze ? _blatt((breite) => Zeichenblatt(breite: breite, striche: s.r.striche, farben: stiftfarben)) : _tisch(Tafelrunde(leute: s.plaetze, mitte: Icon(Icons.how_to_vote_rounded, size: 230, color: MFarben.von(context).akzent)))),
          const SizedBox(width: 50),
          Bedenkzeit(key: ValueKey('saal-uhr-${s.runde}'), sekunden: skizze ? 90 : 120, groesse: 330, haelt: false),
          const SizedBox(width: 30),
        ],
      ),
    );
  }

  /// Der runde Tisch ist für hohe Seiten gemacht; hier wird er als Ganzes eingepasst.
  static Widget _tisch(Widget tafelrunde) => Center(
    child: FittedBox(
      child: Builder(builder: (context) => MediaQuery(data: MediaQuery.of(context).copyWith(size: const Size(860, 600)), child: SizedBox(width: 860, child: tafelrunde))),
    ),
  );

  Widget _auszaehlung(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name, da = a.gestempelt;
    return _seite(
      context,
      s,
      key: 'auszaehlung',
      titel: !da ? l.alibi_zaehlen : (r.enttarnt ? l.alibi_erwischt(name) : l.alibi_entkommen(name)),
      text: da ? s.protokoll : null,
      vorher: true,
      child: Nachlauf(
        key: ValueKey('saal-nachlauf-${s.runde}'),
        dauer: AlibirundeTischState.zaehldauer(s) + stempelzeit,
        onUm: () => a.nachAuszaehlung(s.runde),
        child: Durchsage(
          zeilen: [if (da) ('protokoll', s.protokoll)],
          child: _tisch(Auszaehlung(leute: s.plaetze, stimmen: r.stimmen, beschuldigt: r.beschuldigt, falsch: r.falsch, onFertig: a.stemple)),
        ),
      ),
    );
  }

  Widget _raten(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name, g = r.geraten;
    final tafel = Center(child: Lupe(faktor: 1.35, alignment: Alignment.center, child: Ratetafel(s)));
    return _seite(
      context,
      s,
      key: g == null ? 'raten' : 'geraten',
      titel: l.alibi_raet(name),
      text: g != null ? s.schlusssatz : l.alibi_raet_noch(name),
      dran: g == null,
      vorher: true,
      child: g == null ? tafel : Nachlauf(key: ValueKey('saal-geraten-${s.runde}'), dauer: ratezeit, onUm: () => a.nachAufloesung(s.runde), child: tafel),
    );
  }

  Widget _stand(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r;
    final tafel = Rangtafel(
      [
        for (final p in s.rangfolge)
          (platz: (look: p.look, name: p.name), farbe: a.stiftVon(p.gast), punkte: p.punkte, dazu: p.dazu.lastOrNull ?? 0, zusatz: p == s.leute[r.falsch] ? l.alibi_schild : null),
      ],
      key: ValueKey('stand-${s.runde}'),
      hoechstens: math.max(6, s.runden * Alibispiel.fuersEntkommen),
    );
    return _seite(
      context,
      s,
      key: 'stand',
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: l.kab_turnier_stand,
      text: '${wasEsWar(l, s)} ${s.schlusssatz}',
      fertig: true,
      child: r.motiv == null
          ? tafel
          : Row(children: [SizedBox(width: 460, child: _blatt((breite) => Zeichenblatt(breite: breite, striche: r.striche, farben: stiftfarben))), const SizedBox(width: 40), Expanded(child: tafel)]),
    );
  }

  Widget _ende(BuildContext context, Alibispiel s) {
    final l = L.of(context), rang = s.rangfolge, titel = s.titel;
    return Leinwand(
      onZu: a.raus,
      child: Finale(
        key: const ValueKey('saal-ende'),
        marke: l.alibi_titel,
        titel: l.kab_turnier_sieg(rang.first.name),
        spruch: Builder(builder: (context) => Text(l.alibi_ende_text, textAlign: TextAlign.center, style: Saalschrift.von(context).text)),
        rang: [
          for (final p in rang)
            (platz: (look: p.look, name: p.name), farbe: a.stiftVon(p.gast), punkte: p.punkte, ehren: [if (s.vorrat.titel[titel[p]] case final e?) '${e.name}: ${e.fuer}']),
        ],
      ),
    );
  }
}

/// Die Frage auf ihrem Zettel, so groß wie die halbe Leinwand.
class _Saalfrage extends StatelessWidget {
  const _Saalfrage(this.karte);
  final Fragekarte karte;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
    child: Transform.rotate(
      key: ValueKey(karte.text),
      angle: -0.012,
      child: Container(
        padding: const EdgeInsets.fromLTRB(44, 46, 44, 50),
        decoration: const BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.all(Radius.circular(4)), boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 20, offset: Offset(0, 10))]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(switch (karte.art) { Kartenart.frage => Icons.help_rounded, Kartenart.mach => Icons.sign_language_rounded, Kartenart.drei => Icons.groups_rounded }, size: 62, color: MDruck.rot),
            const SizedBox(height: 18),
            Text(karte.text, key: const ValueKey('saal-frage'), style: MDruckSchrift.text.copyWith(fontSize: 46, height: 1.24, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    ),
  );
}
