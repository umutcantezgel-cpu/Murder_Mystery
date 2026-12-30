import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../geraet/wach_bleiben.dart';
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stammrunde/melden.dart';
import '../stil/stil.dart';
import 'auftritt.dart';
import 'skizzenbuch.dart';
import 'skizzenkarte.dart';
import 'spiel.dart';
import 'stand.dart';
import 'stuhlreihe.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zeichen.dart';
import 'zeichenblatt.dart';

/// „Das falsche Alibi“ (Route `/alibi`): drei bis acht Leute, ein Gerät. Die Regeln stehen in [Alibispiel].
class AlibiSeite extends StatefulWidget {
  const AlibiSeite({super.key, required this.zurueck, this.leute, this.saat, this.vorrat});
  final String zurueck;

  /// So viele sind es heute (`?leute=5`, von der Abendkasse).
  final int? leute;

  /// Nur für Tests und Bilder: immer dasselbe Spiel.
  final int? saat;
  final Alibivorrat? vorrat;

  @override
  State<AlibiSeite> createState() => AlibiSeiteState();
}

class AlibiSeiteState extends State<AlibiSeite> with Inhaltholer<AlibiSeite>, WachBleiben {
  Alibivorrat? _vorrat;
  List<Stuhl> _stuehle = [];
  int _runden = 3;
  Set<Rundenart> _arten = {...Rundenart.values};
  Alibispiel? spiel;
  List<Skizzenblattstand> _buch = const [];
  bool _imBuch = false;

  // Was auf der gerade offenen Seite schon geschehen ist. Jeder Schritt räumt es ab ([_schritt]).

  /// Die Karte lag offen, die Zählung läuft, sie ist durch, jemand hat sich zum Abstimmen gemeldet, der Stempel sitzt.
  bool _gelesen = false, _zaehlt = false, _gezaehlt = false, _bereit = false, _gestempelt = false;
  List<Offset>? _strich;
  int? _wahl;

  /// Es wird offen gezeigt statt geheim abgestimmt.
  bool _offen = false;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _setzeAn(v);
    } else {
      hole(() async {
        final v = await Alibivorrat.laden(sprache.value);
        if (mounted) setState(() => _setzeAn(v));
      });
    }
    unawaited(_liesBuch());
  }

  void _setzeAn(Alibivorrat v) {
    _vorrat = v;
    final stand = context.read<MetaStore>().alibi;
    _stuehle = Stuhlreihe.zuletzt(v, stand.leute, mindestens: Alibispiel.mindestens, hoechstens: Alibispiel.hoechstens, heute: widget.leute);
    if (rundenWahl.contains(stand.runden)) _runden = stand.runden;
    if (stand.arten.isNotEmpty) _arten = stand.arten;
  }

  Future<void> _liesBuch() async {
    final b = await Skizzenbuch.lies();
    if (mounted) setState(() => _buch = b);
  }

  @override
  void dispose() {
    for (final p in _stuehle) {
      p.name.dispose();
    }
    super.dispose();
  }

  /// Tut etwas im Spiel und räumt auf, was zur alten Seite gehörte.
  void _schritt(VoidCallback tue) => setState(() {
    tue();
    _gelesen = _zaehlt = _gezaehlt = _bereit = _gestempelt = false;
    _strich = null;
    _wahl = null;
  });

  // --- Aufstellen ---

  void los() {
    MFokus.loslassen();
    final leute = Stuhlreihe.leute(_vorrat!, _stuehle), stand = context.read<MetaStore>().alibi;
    stand.merkeTisch(leute, _runden, _arten);
    Klang.instanz.spiele('vorhang', laut: 0.6);
    _schritt(() {
      _offen = false;
      spiel = Alibispiel(
        leute: [for (final (g, n) in leute) Teilnehmer(g, n, _vorrat!.leute[g]!.look)],
        runden: _runden,
        arten: _arten,
        vorrat: _vorrat!,
        saat: widget.saat ?? math.Random().nextInt(1 << 30),
        gehabt: stand.gehabt,
      );
    });
  }

  // --- Der Weg hinaus ---

  Future<void> _zurueck() async {
    final s = spiel;
    if (_imBuch) return setState(() => _imBuch = false);
    if (s == null) return context.go(widget.zurueck);
    if (s.phase == Alibiphase.ende) return _schritt(() => spiel = null);
    final l = L.of(context);
    final ja = await frageKarteikarte(context, titel: l.alibi_abbruch, text: l.alibi_abbruch_text, ja: l.alibi_abbruch_ja, nein: l.alibi_abbruch_nein, gefaehrlich: true);
    if (ja && mounted) _schritt(() => spiel = null);
  }

  /// Die Runde ist gewertet: merken, was dran war, und die Skizze ins Buch kleben.
  void _rundeVorbei(Alibispiel s) {
    context.read<MetaStore>().alibi.merkeGehabt(s.gehabt);
    if (s.r.motiv != null) unawaited(Skizzenbuch.klebeEin(_blatt(s)).then((_) => _liesBuch()));
  }

  Skizzenblattstand _blatt(Alibispiel s) {
    final (t, m) = s.r.motiv!;
    return Skizzenblattstand(motiv: s.vorrat.motive[t].motive[m], leute: [for (final p in s.leute) (p.gast, p.name)], falsch: s.r.falsch, striche: [...s.r.striche]);
  }

  void _weiterNachStand(Alibispiel s) {
    _schritt(s.weiter);
    if (s.phase != Alibiphase.ende) return;
    Klang.instanz.spiele('erfolg', laut: 0.8);
    final meta = context.read<MetaStore>(), rang = s.rangfolge;
    meta.alibi.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
    meldeRunde(meta, spiel: 'alibi', leute: [for (final t in rang) (name: t.name, look: t.look)], sieger: spitze(rang, (t) => t.punkte).take(1), glanz: alibiglanz(rang));
  }

  // --- Seiten ---

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: () => unawaited(_zurueck()),
    child: AkteThema(akte: 'alibi', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final s = spiel;
    if (_vorrat == null) return wartebild(() => unawaited(_zurueck()));
    if (_imBuch) return SkizzenbuchSeite(blaetter: _buch, vorrat: _vorrat!, onZu: () => setState(() => _imBuch = false));
    if (s == null) return _aufstellung(context);
    return switch (s.phase) {
      Alibiphase.ansage => _ansage(context, s),
      Alibiphase.karten => _karte(context, s),
      Alibiphase.fragen => _frage(context, s),
      Alibiphase.zeichnen => _zeichnen(context, s),
      Alibiphase.beraten => _beraten(context, s),
      Alibiphase.stimmen => _stimmen(context, s),
      Alibiphase.auftritt => _auftritt(context, s),
      Alibiphase.raten => _raten(context, s),
      Alibiphase.stand => _stand(context, s),
      Alibiphase.ende => _ende(context, s),
    };
  }

  Widget _seite({Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) =>
      Tischseite(key: key, marke: marke, titel: titel, text: text, knoepfe: knoepfe, rollt: rollt, onZu: () => unawaited(_zurueck()), child: child);

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), ueber = MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
    return _seite(
      titel: l.alibi_titel,
      text: l.alibi_unter,
      knoepfe: [
        if (_buch.isNotEmpty) MKnopf(key: const ValueKey('alibi-buch'), text: l.alibi_buch, art: MKnopfArt.zweit, icon: Icons.menu_book_rounded, onPressed: () => setState(() => _imBuch = true)),
        MKnopf(key: const ValueKey('alibi-los'), text: l.alibi_los, icon: Icons.how_to_reg_rounded, onPressed: _arten.isEmpty ? null : los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MKnopf(key: const ValueKey('alibi-jeder'), text: l.alibi_jeder, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: () => context.go(Routes.alibirundeTreffen)),
          const SizedBox(height: MMass.s20),
          Text(l.alibi_wer, style: ueber),
          const SizedBox(height: MMass.s12),
          Stuhlreihe(stuehle: _stuehle, vorrat: _vorrat!, mindestens: Alibispiel.mindestens, hoechstens: Alibispiel.hoechstens, onNeu: () => setState(() {})),
          const SizedBox(height: MMass.s24),
          Spielwahl(leute: _stuehle.length, runden: _runden, arten: _arten, onRunden: (n) => setState(() => _runden = n), onArten: (a) => setState(() => _arten = a)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _ansage(BuildContext context, Alibispiel s) {
    final l = L.of(context);
    return _seite(
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: artname(l, s.r.art),
      knoepfe: [MKnopf(key: const ValueKey('alibi-austeilen'), text: l.alibi_austeilen, icon: Icons.style_rounded, gross: true, onPressed: () => _schritt(s.beginne))],
      child: Rundenansage(s.r.art),
    );
  }

  Widget _karte(BuildContext context, Alibispiel s) {
    final l = L.of(context), wer = s.leute[s.dran], letzte = s.dran + 1 >= s.leute.length;
    return _seite(
      key: ValueKey('alibi-karte-${s.dran}'),
      marke: rundenmarke(l, s),
      titel: wer.name,
      text: l.alibi_weg(wer.name),
      rollt: false,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-gemerkt'),
          text: !_gelesen ? l.alibi_erst_ansehen : (letzte ? l.alibi_gemerkt_letzte : l.alibi_gemerkt(s.leute[s.dran + 1].name)),
          icon: _gelesen ? Icons.arrow_forward_rounded : Icons.touch_app_rounded,
          onPressed: _gelesen ? () => _schritt(s.gemerkt) : null,
        ),
      ],
      child: Geheimblatt(
        s,
        s.dran,
        onGesehen: () {
          if (mounted && !_gelesen) setState(() => _gelesen = true);
        },
      ),
    );
  }

  Widget _frage(BuildContext context, Alibispiel s) {
    final (:wen, :karte) = s.jetzt;
    final l = L.of(context), alle = wen == null;
    final weiter = MKnopf(key: const ValueKey('alibi-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: () => _schritt(s.naechsteFrage));
    return _seite(
      key: ValueKey('alibi-frage-${s.runde}-${s.frage}'),
      marke: rundenmarke(l, s),
      titel: alle ? l.alibi_alle : (karte.art == Kartenart.mach ? l.alibi_mach_an(s.leute[wen].name) : l.alibi_frage_an(s.leute[wen].name)),
      text: alle ? l.alibi_alle_text : (karte.art == Kartenart.mach ? l.alibi_laut_mach : l.alibi_laut),
      knoepfe: [
        if (s.genug && !_zaehlt) MKnopf(key: const ValueKey('alibi-genug'), text: l.alibi_genug, art: MKnopfArt.zweit, icon: Icons.how_to_vote_rounded, onPressed: () => _schritt(s.genugGefragt)),
        if (!_zaehlt) MKnopf(key: const ValueKey('alibi-andere'), text: l.alibi_andere, art: MKnopfArt.zweit, icon: Icons.cached_rounded, onPressed: () => setState(s.andereFrage)),
        if (alle && !_zaehlt)
          MKnopf(key: const ValueKey('alibi-drei'), text: l.alibi_auf_drei, icon: Icons.back_hand_rounded, onPressed: () => setState(() => _zaehlt = true))
        else if (!alle || _gezaehlt)
          weiter
        else
          MKnopf(text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: null),
      ],
      child: Frageblatt(s, zaehlt: _zaehlt, onJetzt: () => setState(() => _gezaehlt = true)),
    );
  }

  Widget _zeichnen(BuildContext context, Alibispiel s) {
    final l = L.of(context), wer = s.zeichnet, p = _strich, naechste = s.zug + 1 >= s.zuege ? null : s.leute[s.r.reihe[(s.zug + 1) % s.leute.length]];
    return _seite(
      key: const ValueKey('alibi-zeichnen'),
      marke: '${artname(l, s.r.art)} · ${l.alibi_strich_nr(s.zug + 1, s.zuege)}',
      titel: l.alibi_zeichnet(s.leute[wer].name),
      text: l.alibi_ein_strich,
      rollt: false,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-radieren'), text: l.alibi_radieren, art: MKnopfArt.zweit, icon: Icons.undo_rounded, onPressed: p == null ? null : () => setState(() => _strich = null)),
        MKnopf(
          key: const ValueKey('alibi-strich'),
          text: naechste == null ? l.alibi_bild_fertig : l.alibi_strich_weiter(naechste.name),
          icon: Icons.arrow_forward_rounded,
          onPressed: p == null ? null : () => _schritt(() => s.zeichne(p)),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: Zeichenblatt(
            breite: math.min(box.maxWidth, (box.maxHeight - 12) / Skizze.hoch),
            striche: [...s.r.striche, if (p != null) (wer: wer, punkte: p)],
            farben: stiftfarben,
            stift: stiftfarben[wer],
            onStrich: p != null ? null : (punkte) => setState(() => _strich = punkte),
          ),
        ),
      ),
    );
  }

  Widget _beraten(BuildContext context, Alibispiel s) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), skizze = s.r.art == Rundenart.skizze;
    if (_zaehlt) {
      return _seite(
        key: const ValueKey('alibi-zeigen'),
        marke: rundenmarke(l, s),
        titel: l.alibi_beraten,
        text: l.alibi_zeigen_text,
        knoepfe: [
          MKnopf(
            key: const ValueKey('alibi-gezeigt'),
            text: l.alibi_weiter,
            icon: Icons.arrow_forward_rounded,
            onPressed: !_gezaehlt
                ? null
                : () => _schritt(() {
                    _offen = true;
                    s.stimmtAb();
                  }),
          ),
        ],
        child: Tafelrunde(leute: s.plaetze, mitte: AufDrei(groesse: breit ? 230 : 124, onJetzt: () => setState(() => _gezaehlt = true))),
      );
    }
    final uhr = Bedenkzeit(sekunden: skizze ? 90 : 120, groesse: skizze ? (breit ? 120 : 92) : (breit ? 210 : 124));
    return _seite(
      key: const ValueKey('alibi-beraten'),
      marke: rundenmarke(l, s),
      titel: l.alibi_beraten,
      text: skizze ? l.alibi_beraten_skizze : l.alibi_beraten_text,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-zeigt'), text: l.alibi_zeigen, art: MKnopfArt.zweit, icon: Icons.back_hand_rounded, onPressed: () => setState(() => _zaehlt = true)),
        MKnopf(
          key: const ValueKey('alibi-abstimmen'),
          text: l.alibi_abstimmen,
          icon: Icons.how_to_vote_rounded,
          onPressed: () => _schritt(() {
            _offen = false;
            s.stimmtAb();
          }),
        ),
      ],
      child: skizze
          ? LayoutBuilder(
              builder: (context, box) => box.maxWidth > 620
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Skizzenansicht(s, breite: box.maxWidth - 150)), const SizedBox(width: 24), uhr])
                  : Skizzenansicht(s, breite: math.min(box.maxWidth, 420), uhr: uhr),
            )
          : Tafelrunde(leute: s.plaetze, mitte: uhr),
    );
  }

  Widget _stimmen(BuildContext context, Alibispiel s) {
    final l = L.of(context), wer = s.leute[s.dran], breit = MRahmen.doppelseite(context), w = _wahl;
    if (!_offen && !_bereit) {
      return _seite(
        key: ValueKey('alibi-stimme-${s.dran}'),
        marke: rundenmarke(l, s),
        titel: l.alibi_stimmt_ab(wer.name),
        text: l.alibi_weg(wer.name),
        knoepfe: [MKnopf(key: const ValueKey('alibi-ich'), text: l.alibi_bin_ich(wer.name), icon: Icons.person_rounded, gross: true, onPressed: () => setState(() => _bereit = true))],
        child: Padding(padding: EdgeInsets.only(top: breit ? 40 : 12), child: Center(child: Kopf(s.plaetze[s.dran], stiftfarben[s.dran], groesse: breit ? 320 : 220, name: false))),
      );
    }
    return _seite(
      key: ValueKey('alibi-wahl-${s.dran}'),
      marke: rundenmarke(l, s),
      titel: _offen ? l.alibi_zeigt_auf(wer.name) : wer.name,
      text: _offen ? null : l.alibi_stimme_text,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-einwerfen'),
          text: _offen ? l.alibi_weiter : l.alibi_einwerfen,
          icon: _offen ? Icons.arrow_forward_rounded : Icons.how_to_vote_rounded,
          onPressed: w == null
              ? null
              : () {
                  Klang.instanz.spiele('zettel', laut: 0.7);
                  _schritt(() => s.stimme(w));
                },
        ),
      ],
      child: Verdachtswahl(s, ohne: s.dran, wahl: w, onWahl: (i) => setState(() => _wahl = i)),
    );
  }

  Widget _auftritt(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name;
    return _seite(
      key: const ValueKey('alibi-auftritt'),
      marke: rundenmarke(l, s),
      titel: !_gestempelt ? l.alibi_zaehlen : (r.enttarnt ? l.alibi_erwischt(name) : l.alibi_entkommen(name)),
      text: _gestempelt ? s.protokoll : null,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-nach-auftritt'),
          text: _gestempelt && r.enttarnt ? l.alibi_raet(name) : l.alibi_weiter,
          icon: Icons.arrow_forward_rounded,
          onPressed: !_gestempelt
              ? null
              : () => _schritt(() {
                  s.nachDemAuftritt();
                  if (s.phase == Alibiphase.stand) _rundeVorbei(s);
                }),
        ),
      ],
      child: Durchsage(
        zeilen: [if (_gestempelt) ('protokoll', s.protokoll)],
        child: Auszaehlung(
          leute: s.plaetze,
          stimmen: r.stimmen,
          beschuldigt: r.beschuldigt,
          falsch: r.falsch,
          onFertig: () {
            if (mounted && !_gestempelt) setState(() => _gestempelt = true);
          },
        ),
      ),
    );
  }

  Widget _raten(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name, g = r.geraten;
    return _seite(
      key: const ValueKey('alibi-raten'),
      marke: rundenmarke(l, s),
      titel: l.alibi_raet(name),
      text: g != null ? s.schlusssatz : (r.motiv == null ? l.alibi_raet_ort : l.alibi_raet_motiv),
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-geraten'),
          text: l.alibi_weiter,
          icon: Icons.arrow_forward_rounded,
          onPressed: g == null
              ? null
              : () => _schritt(() {
                  s.nachDemRaten();
                  _rundeVorbei(s);
                }),
        ),
      ],
      child: Ratetafel(s, onRate: (i) => setState(() => s.rate(i))),
    );
  }

  Widget _stand(BuildContext context, Alibispiel s) {
    final l = L.of(context), letzte = s.runde + 1 >= s.runden;
    return _seite(
      key: const ValueKey('alibi-stand'),
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: l.kab_turnier_stand,
      text: s.schlusssatz,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-naechste'), text: letzte ? l.kab_turnier_zum_ende : l.kab_turnier_naechste, icon: letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded, onPressed: () => _weiterNachStand(s)),
      ],
      child: Punkteblatt(s, onVerschicken: () => unawaited(zeigeSkizze(context, _blatt(s)))),
    );
  }

  Widget _ende(BuildContext context, Alibispiel s) {
    final l = L.of(context);
    return _seite(
      key: const ValueKey('alibi-ende'),
      marke: l.alibi_titel,
      titel: l.kab_turnier_sieg(s.rangfolge.first.name),
      text: l.alibi_ende_text,
      knoepfe: [
        MKnopf(key: const ValueKey('alibi-revanche'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: los),
        ErgebnisTeilen(s),
        MKnopf(key: const ValueKey('alibi-tisch'), text: l.alibi_neuer_tisch, art: MKnopfArt.leise, onPressed: () => _schritt(() => spiel = null)),
      ],
      child: Column(children: [Ehrenblatt(s), const Pokalzeile()]),
    );
  }
}
