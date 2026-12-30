import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../grosse_buehne/nachlauf.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../klang/durchsage.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../puppenhaus/tage.dart';
import '../../stammrunde/melden.dart';
import '../../stil/stil.dart';
import '../auftritt.dart';
import '../skizzenkarte.dart';
import '../spiel.dart';
import '../stand.dart';
import '../teile.dart';
import '../vorrat.dart';
import '../zeichen.dart';
import '../zeichenblatt.dart';
import 'am_tisch.dart';
import 'gross.dart';
import 'leiste.dart';
import 'tisch.dart';
import 'zuschauen.dart';

/// „Das falsche Alibi“ mit einem Gerät für jeden (Route `/alibi/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class AlibirundeSeite extends StatefulWidget {
  const AlibirundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Alibivorrat? vorrat;

  @override
  State<AlibirundeSeite> createState() => _AlibirundeSeiteState();
}

class _AlibirundeSeiteState extends State<AlibirundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.alibi;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'alibi', child: AlibirundeTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.alibirundeTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class AlibirundeTisch extends StatefulWidget {
  const AlibirundeTisch({super.key, required this.runde, this.vorrat, this.neben});
  final Ermittlungsrunde runde;
  final Nebentisch? neben;
  final Alibivorrat? vorrat;

  @override
  State<AlibirundeTisch> createState() => AlibirundeTischState();
}

class AlibirundeTischState extends State<AlibirundeTisch> with Inhaltholer<AlibirundeTisch>, SingleTickerProviderStateMixin, AmTisch<AlibirundeTisch, Alibitisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  String get spielId => RundenKapitel.alibi;
  @override
  Alibitisch neuerTisch() => Alibitisch(vorrat: _vorrat!);
  @override
  List<Tischruf> zurufe(L l) => [for (final r in Alibiruf.values) (id: r.name, text: r.text(l))];
  Alibivorrat? _vorrat;

  // Was nur dieses Gerät angeht: Jeder neue Schritt räumt es ab.
  bool _gelesen = false, _gestempelt = false, _zaehlt = false, _gezaehlt = false, _karteOffen = false;
  int? _wahl;
  List<Offset>? _strich;

  /// Welche Runde an diesem Gerät schon ausgezählt und aufgelöst wurde. Die Regeln sind da längst weiter.
  int _ausgezaehlt = -1, _aufgeloest = -1;
  final Set<Rundenart> _angesagt = {};
  bool _stelltAuf = false;
  int _runden = 3;
  Set<Rundenart> _arten = {...Rundenart.values};

  late final Mitschau _fremd = Mitschau(this);
  late final Vorzeichner _vorzeichner = Vorzeichner((p) => runde.winke(['zug', tisch.schritt, packe(glaette(p))]));

  Alibispiel? get spiel => tisch.spiel;

  @override
  void initState() {
    super.initState();
    final stand = meta.alibi;
    if (rundenWahl.contains(stand.runden)) _runden = stand.runden;
    if (stand.arten.isNotEmpty) _arten = stand.arten;
    if (widget.vorrat case final v?) {
      _vorrat = v;
      setzDich();
    } else {
      hole(() async {
        final v = await Alibivorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _vorrat = v);
        setzDich();
      });
    }
  }

  @override
  void dispose() {
    _vorzeichner.halt();
    _fremd.dispose();
    super.dispose();
  }

  @override
  Object? stelle() => (spiel, spiel?.runde, spiel?.phase, spiel?.zug);

  @override
  void geaendert(Object? vorher) {
    final s = spiel;
    if (s == null) return;
    _gesichter();
    final (alt, _, phase, zug) = vorher! as (Alibispiel?, int?, Alibiphase?, int?);
    if (!identical(s, alt)) {
      _ausgezaehlt = _aufgeloest = -1;
      _angesagt.clear();
      _stelltAuf = false;
      Klang.instanz.spiele('vorhang', laut: 0.6);
    } else if (s.phase != phase) {
      _phaseNeu(s, phase!);
    }
    if (s.phase == Alibiphase.zeichnen && (s.phase != phase || s.zug != zug) && s.leute[s.zeichnet].gast == meineId) Klang.instanz.spiele('glocke', laut: 0.7);
  }

  void _phaseNeu(Alibispiel s, Alibiphase alt) {
    switch (s.phase) {
      case Alibiphase.stand when runde.buehne:
        // Die Bühne merkt sich nichts, sie zeigt nur.
        if (s.r.geraten case final g?) Klang.instanz.spiele(g == s.r.richtig ? 'erfolg' : 'pech', laut: 0.8);
      case Alibiphase.stand when alt != Alibiphase.stand:
        meta.alibi.merkeGehabt(s.gehabt);
        if (s.r.motiv != null) unawaited(Skizzenbuch.klebeEin(_blatt(s)));
      case Alibiphase.ende:
        Klang.instanz.spiele('erfolg', laut: 0.8);
        if (!runde.buehne) meta.alibi.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
        final rang = s.rangfolge;
        insBuch([for (final t in rang) (t.gast, t.name)], sieger: spitze(rang, (t) => t.punkte).take(1), glanz: alibiglanz(rang));
      case Alibiphase.karten || Alibiphase.beraten:
        Klang.instanz.spiele('blatt', laut: 0.7);
      default:
    }
  }

  Skizzenblattstand _blatt(Alibispiel s) {
    final (t, m) = s.r.motiv!;
    return Skizzenblattstand(motiv: s.vorrat.motive[t].motive[m], leute: [for (final p in s.leute) ('', p.name)], falsch: s.r.falsch, striche: [...s.r.striche]);
  }

  void _gesichter() {
    for (final t in spiel?.leute ?? const <Teilnehmer>[]) {
      t.look = lookVon(t.gast);
    }
  }

  @override
  void neuerSchritt() {
    _gesichter();
    _gelesen = _gestempelt = _zaehlt = _gezaehlt = _karteOffen = false;
    _wahl = null;
    _strich = null;
    _vorzeichner.halt();
    _fremd.leere();
  }

  // --- Was nur jetzt zählt ---------------------------------------------------------

  @override
  void wink(String von, List<Object?> was) {
    switch (was) {
      case ['zug', final int schritt, final String punkte] when schritt == tisch.schritt && tisch.platz(von) == spiel?.zeichnet && spiel?.phase == Alibiphase.zeichnen:
        if (punkte.isEmpty || Alibitisch.lesbar(punkte)) _fremd.empfange(entpacke(punkte));
      case ['drei', final int schritt] when schritt == tisch.schritt && spiel?.phase == Alibiphase.fragen && !_zaehlt:
        setState(() => _zaehlt = true);
    }
  }

  void _drei() {
    runde.winke(['drei', tisch.schritt]);
    setState(() => _zaehlt = true);
  }

  // --- Züge ------------------------------------------------------------------------

  void los() {
    meta.alibi.merkeTisch(meta.alibi.leute, _runden, _arten);
    ziehFrei(['los', math.Random().nextInt(1 << 30), _runden, [for (final a in _arten) a.name], [...meta.alibi.gehabt], Alibitisch.fassung(_vorrat!)]);
  }

  String _namen(Alibispiel s, Iterable<int> plaetze) => [for (final i in plaetze) s.leute[i].name].join(', ');

  // --- Mit der großen Bühne (`gross.dart`) --------------------------------------------

  Mitschau get fremd => _fremd;
  bool get zaehlt => _zaehlt;

  /// Oben wird gezählt und aufgelöst, unten wartet man so lange. Danach geht es auf allen Geräten von selbst weiter.
  bool get gestempelt => _gestempelt;
  bool ausgezaehlt(Alibispiel s) => _ausgezaehlt >= s.runde;
  bool aufgeloest(Alibispiel s) => _aufgeloest >= s.runde;

  /// Bis der letzte Faden steckt und der Stempel fällt.
  static Duration zaehldauer(Alibispiel s) => Duration(milliseconds: 620 * s.r.stimmen.nonNulls.length + 900);

  void stemple() {
    if (mounted && !_gestempelt) setState(() => _gestempelt = true);
  }

  void nachAuszaehlung(int runde) {
    if (mounted && _ausgezaehlt < runde) setState(() => _ausgezaehlt = runde);
  }

  void nachAufloesung(int runde) {
    if (mounted && _aufgeloest < runde) setState(() => _aufgeloest = runde);
  }

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_vorrat == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Alibisaal(this));
    final s = spiel;
    return MZurueck(
      onZurueck: _karteOffen ? () => setState(() => _karteOffen = false) : raus,
      child: mitZuruf(context, s == null || _stelltAuf ? _aufstellung(context) : _inhalt(context, s)),
    );
  }

  Widget _inhalt(BuildContext context, Alibispiel s) {
    if (tisch.andereFassung) return meldung(context, titel: L.of(context).alibi_titel, text: L.of(context).alibi_fassung, zeichen: Icons.system_update_rounded);
    if (tisch.ruht) return meldung(context, titel: L.of(context).alibi_ruht, text: L.of(context).alibi_ruht_text, zeichen: Icons.event_seat_rounded);
    final ich = tisch.platz(meineId), dabei = tisch.dabei(meineId);
    if (_karteOffen && dabei) return _karte(context, s, ich!, noch: true);
    return switch (s.phase) {
      Alibiphase.karten when !dabei => _seite(context, s, titel: artname(L.of(context), s.r.art), text: L.of(context).alibi_zuschauen, knoepfe: const [], child: Rundenansage(s.r.art)),
      // Am gemeinsamen Gerät haben die Regeln schon alle zusammen gelesen.
      Alibiphase.karten when runde.einGeraet || _angesagt.contains(s.r.art) || tisch.fertig(meineId) => _karte(context, s, ich!),
      Alibiphase.karten => _ansage(context, s),
      Alibiphase.fragen => _frage(context, s, ich, dabei),
      Alibiphase.zeichnen => _zeichnen(context, s, ich, dabei),
      Alibiphase.beraten => _beraten(context, s, ich, dabei),
      Alibiphase.raten || Alibiphase.stand when _ausgezaehlt < s.runde => _auftritt(context, s),
      Alibiphase.raten => _raten(context, s, ich),
      Alibiphase.stand when s.r.enttarnt && s.r.geraten != null && _aufgeloest < s.runde => _raten(context, s, ich),
      Alibiphase.stand => _stand(context, s, ich),
      _ => _ende(context, s),
    };
  }

  Widget _seite(
    BuildContext context,
    Alibispiel s, {
    Key? key,
    String? marke,
    required String titel,
    String? text,
    required List<Widget> knoepfe,
    bool rollt = true,
    bool wartetAuch = true,
    required Widget child,
  }) {
    final l = L.of(context), fehlen = tisch.fehlen, ich = tisch.platz(meineId);
    return Tischseite(
      key: key,
      marke: neben?.marke ?? marke ?? rundenmarke(l, s),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: raus,
      kopf: tischkopf(
        context,
        Tischleiste(
          leute: s.plaetze,
          da: [for (var i = 0; i < s.leute.length; i++) !s.leer.contains(i)],
          // Wer zeichnet oder antwortet, ist dran; sonst zeigt der Haken, wer schon so weit ist.
          dran: s.phase == Alibiphase.zeichnen || s.phase == Alibiphase.fragen || s.phase == Alibiphase.raten ? fehlen.toSet() : const {},
          fertig: s.phase == Alibiphase.karten || s.phase == Alibiphase.beraten || s.phase == Alibiphase.stand ? {for (final i in s.r.reihe) if (!fehlen.contains(i)) i} : const {},
          blase: leistenruf(context),
          rufe: zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: [
        if (wartetAuch && ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich) && s.phase != Alibiphase.fragen)
          MKnopf(key: const ValueKey('alibi-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), text = MSchrift.von(context).text, breit = MRahmen.doppelseite(context), fehlen = Alibispiel.mindestens - tisch.sitze.length;
    return Tischseite(
      key: const ValueKey('alibi-runde-tisch'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.alibi_titel,
      text: fuehrt ? l.alibi_jeder_text : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [
        if (fuehrt) MKnopf(key: const ValueKey('alibi-los'), text: l.alibi_los, icon: Icons.how_to_reg_rounded, onPressed: fehlen > 0 || _arten.isEmpty ? null : los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74),
            ],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlen > 0) Text(l.alibi_noch(fehlen), style: text.copyWith(fontSize: breit ? 20 : 17, fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s20),
          if (fuehrt)
            Spielwahl(leute: math.max(Alibispiel.mindestens, tisch.sitze.length), runden: _runden, arten: _arten, onRunden: (n) => setState(() => _runden = n), onArten: (a) => setState(() => _arten = a))
          else
            for (final a in Rundenart.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Icon(artbild(a), size: 32, color: MFarben.von(context).akzent),
                    const SizedBox(width: 14),
                    Expanded(child: Text(switch (a) { Rundenart.verhoer => l.alibi_verhoer_text, Rundenart.geschichten => l.alibi_geschichten_text, Rundenart.skizze => l.alibi_skizze_text }, style: text.copyWith(fontSize: breit ? 20 : 17, height: 1.3))),
                  ],
                ),
              ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _ansage(BuildContext context, Alibispiel s) {
    final l = L.of(context);
    return _seite(
      context,
      s,
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: artname(l, s.r.art),
      text: tisch.mitgenommen == null ? null : l.alibi_neu_gemischt(tisch.mitgenommen!),
      wartetAuch: false,
      knoepfe: [MKnopf(key: const ValueKey('alibi-karte-holen'), text: l.alibi_karte_zeigen, icon: Icons.style_rounded, gross: true, onPressed: () => setState(() => _angesagt.add(s.r.art)))],
      child: Rundenansage(s.r.art),
    );
  }

  /// Die eigene Karte: beim Austeilen und, mit [noch], jederzeit wieder.
  Widget _karte(BuildContext context, Alibispiel s, int ich, {bool noch = false}) {
    final l = L.of(context), wartet = !noch && tisch.fertig(meineId);
    return _seite(
      context,
      s,
      key: ValueKey('alibi-karte-$noch'),
      titel: l.alibi_deine_karte,
      text: wartet ? l.gemeinsam_fehlt(_namen(s, tisch.fehlen)) : (tisch.mitgenommen != null && !noch ? l.alibi_neu_gemischt(tisch.mitgenommen!) : l.alibi_deine_karte_text),
      rollt: false,
      knoepfe: [
        if (noch)
          MKnopf(key: const ValueKey('alibi-karte-zu'), text: l.alibi_karte_weg, icon: Icons.arrow_back_rounded, onPressed: () => setState(() => _karteOffen = false))
        else if (!wartet)
          MKnopf(
            key: const ValueKey('alibi-gemerkt'),
            text: _gelesen ? l.alibi_du_gemerkt : l.alibi_erst_ansehen,
            icon: _gelesen ? Icons.check_rounded : Icons.touch_app_rounded,
            onPressed: _gelesen ? () => zieh('fertig') : null,
          ),
      ],
      child: Geheimblatt(
        s,
        ich,
        onGesehen: () {
          if (mounted && !_gelesen) setState(() => _gelesen = true);
        },
      ),
    );
  }

  Widget _meineKarte(L l) => MKnopf(key: const ValueKey('alibi-meine-karte'), text: l.alibi_meine_karte, art: MKnopfArt.leise, icon: Icons.style_rounded, onPressed: () => setState(() => _karteOffen = true));

  Widget _frage(BuildContext context, Alibispiel s, int? ich, bool dabei) {
    final (:wen, :karte) = s.jetzt;
    final l = L.of(context), alle = wen == null, meine = wen == ich && ich != null, mach = karte.art == Kartenart.mach, du = meine && !runde.einGeraet;
    void weiter() => zieh('weiter');
    return _seite(
      context,
      s,
      key: ValueKey('alibi-frage-${s.runde}-${s.frage}'),
      titel: alle ? l.alibi_alle : (du ? (mach ? l.alibi_du_mach : l.alibi_du_dran) : (mach ? l.alibi_mach_an(s.leute[wen].name) : l.alibi_frage_an(s.leute[wen].name))),
      text: !dabei ? l.alibi_zuschauen : (alle ? l.alibi_alle_text : (du ? (mach ? l.alibi_du_vormachen : l.alibi_du_antworte) : (runde.einGeraet ? (mach ? l.alibi_laut_mach : l.alibi_laut) : l.alibi_hoer_zu))),
      knoepfe: !dabei
          ? const []
          : [
              if (!_zaehlt && !runde.einGeraet) _meineKarte(l),
              if (s.genug && !_zaehlt) MKnopf(key: const ValueKey('alibi-genug'), text: l.alibi_genug, art: MKnopfArt.leise, icon: Icons.how_to_vote_rounded, onPressed: () => zieh('genug')),
              if (!_zaehlt && (alle || meine)) MKnopf(key: const ValueKey('alibi-andere'), text: l.alibi_andere, art: MKnopfArt.leise, icon: Icons.cached_rounded, onPressed: () => zieh('andere')),
              if (alle && !_zaehlt)
                MKnopf(key: const ValueKey('alibi-drei'), text: l.alibi_auf_drei, icon: Icons.back_hand_rounded, onPressed: _drei)
              else if (alle)
                MKnopf(key: const ValueKey('alibi-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: _gezaehlt ? weiter : null)
              else if (meine)
                MKnopf(key: const ValueKey('alibi-weiter'), text: mach ? l.alibi_vorgemacht : l.alibi_geantwortet, icon: Icons.check_rounded, onPressed: weiter)
              else if (ungeduldig)
                MKnopf(key: const ValueKey('alibi-weiter'), text: l.alibi_weiter, art: MKnopfArt.zweit, icon: Icons.arrow_forward_rounded, onPressed: weiter),
            ],
      child: schautHoch && !alle && !meine ? handblick() : Frageblatt(s, zaehlt: _zaehlt, onJetzt: () => setState(() => _gezaehlt = true)),
    );
  }

  Widget _zeichnen(BuildContext context, Alibispiel s, int? ich, bool dabei) {
    final l = L.of(context), wer = s.zeichnet, p = _strich, meiner = wer == ich;
    final gleich = s.zug + 1 < s.zuege && s.r.reihe[(s.zug + 1) % s.r.reihe.length] == ich;
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-zeichnen'),
      marke: '${artname(l, s.r.art)} · ${l.alibi_strich_nr(s.zug + 1, s.zuege)}',
      titel: meiner && !runde.einGeraet ? l.alibi_du_zeichnest : l.alibi_zeichnet(s.leute[wer].name),
      text: meiner ? l.alibi_ein_strich : (gleich ? l.alibi_gleich_du : (dabei ? l.alibi_schau_zu : l.alibi_zuschauen)),
      rollt: false,
      knoepfe: [
        if (dabei && !runde.einGeraet) _meineKarte(l),
        if (meiner) ...[
          MKnopf(
            key: const ValueKey('alibi-radieren'),
            text: l.alibi_radieren,
            art: MKnopfArt.zweit,
            icon: Icons.undo_rounded,
            onPressed: p == null
                ? null
                : () {
                    _vorzeichner.fertig(const []);
                    setState(() => _strich = null);
                  },
          ),
          MKnopf(key: const ValueKey('alibi-strich'), text: l.alibi_strich_ab, icon: Icons.check_rounded, onPressed: p == null ? null : () => zieh('strich', packe(p))),
        ],
      ],
      child: schautHoch && !meiner ? SingleChildScrollView(child: handblick()) : LayoutBuilder(
        builder: (context, box) => Center(
          child: Zeichenblatt(
            breite: math.min(box.maxWidth, (box.maxHeight - 12) / Skizze.hoch),
            striche: [...s.r.striche, if (meiner && p != null) (wer: wer, punkte: p)],
            farben: stiftfarben,
            stift: stiftfarben[wer],
            fremd: meiner ? null : _fremd,
            onZug: meiner ? _vorzeichner.zieht : null,
            onStrich: !meiner || p != null
                ? null
                : (punkte) {
                    _vorzeichner.fertig(punkte);
                    setState(() => _strich = punkte);
                  },
          ),
        ),
      ),
    );
  }

  Widget _beraten(BuildContext context, Alibispiel s, int? ich, bool dabei) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), skizze = s.r.art == Rundenart.skizze, gewaehlt = dabei && s.r.stimmen[ich!] != null, w = _wahl;
    if (!dabei || gewaehlt) {
      return _seite(
        context,
        s,
        key: const ValueKey('alibi-urne'),
        titel: dabei ? l.alibi_urne : l.alibi_beraten,
        text: dabei ? l.gemeinsam_fehlt(_namen(s, tisch.fehlen)) : l.alibi_zuschauen,
        knoepfe: const [],
        child: schautHoch ? handblick() : skizze
            ? LayoutBuilder(builder: (context, box) => Skizzenansicht(s, breite: math.min(box.maxWidth, breit ? 620 : 420)))
            : Tafelrunde(leute: s.plaetze, mitte: Icon(Icons.how_to_vote_rounded, size: breit ? 130 : 84, color: MFarben.von(context).akzent)),
      );
    }
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-beraten'),
      titel: runde.einGeraet ? l.alibi_stimmt_ab(runde.ichName) : l.alibi_beraten,
      text: runde.einGeraet ? null : (skizze ? l.alibi_beraten_skizze : l.alibi_beraten_text),
      knoepfe: [
        _meineKarte(l),
        MKnopf(
          key: const ValueKey('alibi-einwerfen'),
          text: l.alibi_einwerfen,
          icon: Icons.how_to_vote_rounded,
          onPressed: w == null
              ? null
              : () {
                  Klang.instanz.spiele('zettel', laut: 0.7);
                  zieh('stimme', s.leute[w].gast);
                },
        ),
      ],
      child: Column(
        children: [
          // Am gemeinsamen Gerät ist vorher schon beraten worden.
          if (!runde.einGeraet) ...[Bedenkzeit(key: ValueKey('uhr-${s.runde}'), sekunden: skizze ? 90 : 120, groesse: breit ? 130 : 92), const SizedBox(height: MMass.s16)],
          Verdachtswahl(s, ohne: ich!, wahl: w, onWahl: (i) => setState(() => _wahl = i)),
        ],
      ),
    );
  }

  Widget _auftritt(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name;
    if (schautHoch) {
      return _seite(
        context,
        s,
        key: ValueKey('alibi-auftritt-${s.runde}'),
        titel: l.alibi_zaehlen,
        text: l.saal_gleich,
        wartetAuch: false,
        knoepfe: const [],
        child: Nachlauf(key: ValueKey('nachlauf-${s.runde}'), dauer: zaehldauer(s) + Alibisaal.stempelzeit, onUm: () => nachAuszaehlung(s.runde), child: handblick()),
      );
    }
    return _seite(
      context,
      s,
      key: ValueKey('alibi-auftritt-${s.runde}'),
      titel: !_gestempelt ? l.alibi_zaehlen : (r.enttarnt ? l.alibi_erwischt(name) : l.alibi_entkommen(name)),
      text: _gestempelt ? s.protokoll : null,
      wartetAuch: false,
      knoepfe: [
        MKnopf(
          key: const ValueKey('alibi-nach-auftritt'),
          text: _gestempelt && r.enttarnt && (runde.einGeraet || r.falsch != tisch.platz(meineId)) ? l.alibi_raet(name) : (_gestempelt && r.enttarnt ? l.alibi_du_raetst : l.alibi_weiter),
          icon: Icons.arrow_forward_rounded,
          onPressed: _gestempelt ? () => setState(() => _ausgezaehlt = s.runde) : null,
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

  Widget _raten(BuildContext context, Alibispiel s, int? ich) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name, g = r.geraten, ichRate = ich == r.falsch;
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-raten'),
      titel: ichRate && !runde.einGeraet ? l.alibi_du_raetst : l.alibi_raet(name),
      text: g != null ? s.schlusssatz : (ichRate ? (r.motiv == null ? l.alibi_raet_ort : l.alibi_raet_motiv) : l.alibi_raet_noch(name)),
      wartetAuch: g == null,
      knoepfe: [
        if (g != null && !schautHoch) MKnopf(key: const ValueKey('alibi-geraten'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: () => setState(() => _aufgeloest = s.runde)),
      ],
      child: !schautHoch
          ? Ratetafel(s, onRate: ichRate && g == null ? (i) => zieh('rate', i) : null)
          : g != null
          ? Nachlauf(key: ValueKey('geraten-${s.runde}'), dauer: Alibisaal.ratezeit, onUm: () => nachAufloesung(s.runde), child: handblick())
          : ichRate
          ? Ratetafel(s, onRate: (i) => zieh('rate', i))
          : handblick(),
    );
  }

  Widget _stand(BuildContext context, Alibispiel s, int? ich) {
    final l = L.of(context), letzte = s.runde + 1 >= s.runden, bereit = tisch.fertig(meineId);
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-stand'),
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: l.kab_turnier_stand,
      text: bereit ? l.gemeinsam_fehlt(_namen(s, tisch.fehlen)) : s.schlusssatz,
      knoepfe: [
        if (ich != null && !bereit)
          MKnopf(key: const ValueKey('alibi-naechste'), text: neben != null ? l.abend_weiter : letzte ? l.kab_turnier_zum_ende : l.kab_turnier_naechste, icon: neben != null ? Icons.arrow_forward_rounded : letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded, onPressed: () => zieh('fertig')),
      ],
      child: schautHoch
          ? Column(
              children: [
                handblick(dazu: ich == null ? null : s.leute[ich].dazu.lastOrNull ?? 0, punkte: neben == null && ich != null ? s.leute[ich].punkte : null),
                if (s.r.motiv != null) MKnopf(key: const ValueKey('alibi-verschicken'), text: l.alibi_karte_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(zeigeSkizze(context, _blatt(s)))),
              ],
            )
          : Punkteblatt(s, onVerschicken: () => unawaited(zeigeSkizze(context, _blatt(s)))),
    );
  }

  Widget _ende(BuildContext context, Alibispiel s) {
    final l = L.of(context);
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-ende'),
      marke: l.alibi_titel,
      titel: l.kab_turnier_sieg(s.rangfolge.first.name),
      text: l.alibi_ende_text,
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('alibi-revanche'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: tisch.sitze.length < Alibispiel.mindestens ? null : los),
          MKnopf(key: const ValueKey('alibi-tisch'), text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        ErgebnisTeilen(s),
        MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(children: [Ehrenblatt(s), pokalzeile]),
    );
  }
}
