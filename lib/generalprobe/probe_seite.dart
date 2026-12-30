import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/wartebild.dart';
import '../bunterabend/ansagerin.dart';
import '../bunterabend/buehne.dart';
import '../bunterabend/nummer.dart';
import '../bunterabend/nummern/butler.dart';
import '../bunterabend/nummern/ergebnis.dart' show Auftauchend;
import '../bunterabend/nummern/loesung.dart';
import '../bunterabend/vorrat.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/klang.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'maeuse.dart' show Mausding;
import 'probe.dart';
import 'saal.dart';
import 'vorrat.dart';

/// „Die Generalprobe“ (Route `/generalprobe`): die kurzen Nummern des bunten Abends für eine Person, vor einem Saal
/// voller Mäuse. Jeden Tag gibt es ein Programm, das überall gleich ist.
class GeneralprobeSeite extends StatefulWidget {
  const GeneralprobeSeite({super.key, required this.zurueck, this.tag, this.vorrat, this.abend});
  final String zurueck;

  /// Das Programm dieses Tages statt des heutigen, etwa aus einer verschickten Kritik.
  final DateTime? tag;

  /// Nur für Tests und Bilder.
  final Probenvorrat? vorrat;
  final Bunterabendvorrat? abend;

  @override
  State<GeneralprobeSeite> createState() => GeneralprobeSeiteState();
}

enum _Wo { zettel, ansage, nummer, ergebnis, schluss }

class GeneralprobeSeiteState extends State<GeneralprobeSeite> with Inhaltholer<GeneralprobeSeite> {
  Probenvorrat? _v;
  Bunterabendvorrat? _abend;
  _Wo _wo = _Wo.zettel;
  Probe? probe;

  /// Die Antwort auf die Nummer, die gerade läuft oder eben lief.
  int? _antwort;
  int _nr = 0, _lauf = 0;
  bool _glasWeg = false;
  Timer? _gleich;

  /// Wer mit dieser Probe zum ersten Mal gekommen ist.
  List<Stammgast> _neue = const [];
  String? _gast;
  final _philomena = Ansagerin();
  final _zufall = math.Random();

  MetaStore get _meta => context.read<MetaStore>();
  String get _tag => Nachtkalender.schreibe(widget.tag ?? Nachtkalender.heute);

  @override
  void initState() {
    super.initState();
    if ((widget.vorrat, widget.abend) case (final v?, final a?)) {
      _v = v;
      _abend = a;
    } else {
      hole(() async {
        final (v, a) = await (Probenvorrat.laden(sprache.value), Bunterabendvorrat.laden(sprache.value)).wait;
        if (!mounted) return;
        setState(() {
          _v = v;
          _abend = a;
        });
        if (_wo == _Wo.zettel) _philomena.sag([_begruessung(L.of(context))], warte: const Duration(milliseconds: 900));
      });
    }
  }

  @override
  void dispose() {
    _gleich?.cancel();
    _philomena.dispose();
    super.dispose();
  }

  String _begruessung(L l) => switch (_meta.bunterabend) { final s when s.probentag(_tag) != null => l.probe_schon, final s when s.proben > 0 => l.probe_wieder, _ => l.probe_gruss };

  // --- Ablauf ----------------------------------------------------------------------

  void beginne(Probenplan plan) {
    probe = Probe(plan);
    _nr = 0;
    plan.uebung ? _auf() : _sagAn();
  }

  void _frei() => beginne(Probenplan.frei(_zufall.nextInt(0x3fffffff), 1 + math.min(2, _meta.bunterabend.proben ~/ 3)));
  void _uebe(Nummernart art) => beginne(Probenplan.uebung(art, _zufall.nextInt(0x3fffffff), 1 + math.min(2, (_meta.bunterabend.bester(art) ?? 0) ~/ 40)));

  void _sagAn() {
    final p = probe!;
    Klang.instanz.spiele('bunt_tusch', laut: 0.7);
    _philomena.sag([_abend!.ansage(p.art, p.saat)], warte: const Duration(milliseconds: 1100));
    setState(() => _wo = _Wo.ansage);
  }

  /// Der Vorhang geht auf.
  void _auf() {
    _philomena.still();
    setState(() {
      _nr = probe!.nr;
      _antwort = null;
      _glasWeg = false;
      _lauf++;
      _wo = _Wo.nummer;
    });
  }

  void gib(int antwort) {
    final p = probe;
    if (p == null || _antwort != null || _wo != _Wo.nummer) return;
    setState(() => _antwort = antwort);
    p.gib(antwort);
    if (p.fertig) _merke(p);
    // Einen Augenblick lang steht noch da, was herauskam.
    _gleich = Timer(Duration(milliseconds: p.plan.nummern[_nr] == Nummernart.butler ? 0 : 1100), () {
      if (!mounted) return;
      final n = Probe.maeuseFuer(p.beifall[p.plan.nummern[_nr]]!);
      // So viele Pfoten, wie Mäuse wach sind. Ist es keine, hustet wenigstens jemand.
      n > 0 ? Klang.instanz.einmal('probe_pfoten$n', laut: 0.3 + 0.045 * n) : Klang.instanz.spiele('probe_husten', varianten: 2, laut: 0.5);
      setState(() => _wo = _Wo.ergebnis);
    });
  }

  void _merke(Probe p) {
    final stand = _meta.bunterabend, vorher = stand.maeuse, zaehlt = !p.plan.uebung && (p.plan.tag == null || stand.probentag(p.plan.tag!) == null);
    _neue = zaehlt ? [for (final g in _v!.gaeste) if (g.ab > vorher && g.ab <= vorher + p.maeuse) g] : const [];
    stand.merkeProbe(p);
  }

  void _weiter() {
    if (!probe!.fertig) return _sagAn();
    final l = L.of(context), guete = Probe.guete(probe!.maeuse, probe!.plaetze);
    switch (guete) {
      case _ when probe!.maeuse == 0:
        Klang.instanz.spiele('probe_husten', varianten: 2, laut: 0.55);
      case 4:
        Klang.instanz.spiele('probe_jubel', laut: 0.95);
      default:
        Klang.instanz.einmal('probe_pfoten_saal${guete < 2 ? 1 : 2}', laut: 0.5 + 0.12 * guete);
    }
    _philomena.sag([_schlusswort(l, guete)], warte: const Duration(milliseconds: 1900));
    setState(() => _wo = _Wo.schluss);
  }

  String _schlusswort(L l, int guete) => [l.probe_ende_0, l.probe_ende_1, l.probe_ende_2, l.probe_ende_3, l.probe_ende_4][guete];

  void _zumZettel() {
    _philomena.still();
    _gleich?.cancel();
    if (probe case final p? when p.fertig || p.plan.uebung) probe = null;
    setState(() => _wo = _Wo.zettel);
  }

  void _zurueck() {
    if (_wo != _Wo.zettel) return _zumZettel();
    _philomena.still();
    context.go(widget.zurueck);
  }

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final v = _v;
    if (v == null) return AkteThema(akte: 'bunterabend', child: wartebild(() => context.go(widget.zurueck)));
    if (_wo == _Wo.nummer && probe!.plan.nummern[_nr] == Nummernart.butler) return _vorhang(AkteThema(akte: 'butler', child: _klingelt()));
    return _vorhang(
      MZurueck(
        onZurueck: _zurueck,
        child: AkteThema(
          akte: 'bunterabend',
          child: Builder(
            builder: (context) => switch (_wo) {
              _Wo.zettel => _zettel(context, v),
              _Wo.ansage => SpielMusik(ort: bunteAnsage, child: _ansage(context)),
              _Wo.nummer => _nummer(context),
              _Wo.ergebnis => _ergebnis(context, v),
              _Wo.schluss => _schluss(context, v),
            },
          ),
        ),
      ),
    );
  }

  Widget _vorhang(Widget child) => Vorhangwechsel(akt: switch (_wo) { _Wo.nummer => _lauf, _Wo.schluss => 'schluss', _ => null }, child: child);

  Widget _klingelt() {
    final p = probe!, stand = _meta.butler;
    return Butlernummer(
      key: ValueKey('probe-butler-$_lauf'),
      vorrat: _abend!.butler,
      saat: p.plan.saatFuer(_nr),
      stufe: p.plan.stufe,
      kennt: (id) => stand.konnte(id) > 0,
      gemaechlich: stand.gemaechlich,
      laut: true,
      onRaus: _zumZettel,
      onFertig: (lauf) {
        stand.merkeRunde(lauf.ergebnis);
        gib(lauf.antwort);
      },
    );
  }

  Widget _seite(BuildContext context, {required Key key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) =>
      Tischseite(key: key, marke: marke, titel: titel, text: text, rollt: rollt, onZu: _zurueck, knoepfe: knoepfe, child: child);

  String _nummernmarke(L l, int nr) => probe!.plan.uebung ? l.probe_uebung : l.probe_nr(nr + 1, probe!.plan.nummern.length);

  List<Mausding> _stamm(Probenvorrat v, int maeuse) => [for (final g in v.gaeste) if (g.ab <= maeuse) g.hat];

  Widget _zettel(BuildContext context, Probenvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().bunterabend, breit = MRahmen.doppelseite(context), s = MSchrift.von(context);
    final heute = Probenplan.fuerTag(_tag), war = stand.probentag(_tag), mitten = probe, ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3);
    final gast = _gast == null ? null : v.gaeste.firstWhere((g) => g.id == _gast), naechster = v.naechster(stand.maeuse);
    return _seite(
      context,
      key: const ValueKey('probe-zettel'),
      marke: l.bunt_titel,
      titel: l.probe_titel,
      text: l.probe_unter,
      knoepfe: [
        if (mitten != null)
          MKnopf(key: const ValueKey('probe-weiter'), text: l.probe_weiter(mitten.nr + 1), gross: true, icon: Icons.play_arrow_rounded, onPressed: _sagAn)
        else if (war == null)
          MKnopf(key: const ValueKey('probe-los'), text: l.probe_los, gross: true, icon: Icons.theater_comedy_rounded, onPressed: () => beginne(heute)),
        MKnopf(key: const ValueKey('probe-frei'), text: l.probe_frei, gross: mitten == null && war != null, art: mitten == null && war != null ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.casino_rounded, onPressed: _frei),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Buehne(hoehe: breit ? 270 : 190, ansagerin: _philomena),
          Ansagekarte(_begruessung(l)),
          const SizedBox(height: MMass.s24),
          Probenzettel(
            titel: widget.tag == null || _tag == Nachtkalender.schreibe(Nachtkalender.heute) ? l.probe_heute : l.probe_tag_vom(DateFormat.MMMMd(sprache.value).format(DateTime.parse(_tag))),
            nummern: heute.nummern,
            beifall: war,
          ),
          const SizedBox(height: MMass.s32),
          Text(l.probe_einzeln, style: ueber),
          const SizedBox(height: 4),
          Text(l.probe_einzeln_text, style: text),
          const SizedBox(height: MMass.s12),
          LayoutBuilder(
            builder: (context, box) {
              final spalten = box.maxWidth > 620 ? 4 : 2, b = (box.maxWidth - 10 * (spalten - 1)) / spalten;
              return Wrap(spacing: 10, runSpacing: 10, children: [for (final art in probenNummern) SizedBox(width: b, child: _uebungskarte(context, art, stand.bester(art)))]);
            },
          ),
          const SizedBox(height: MMass.s32),
          Text(l.probe_stamm, style: ueber),
          const SizedBox(height: 4),
          Text(naechster == null ? l.probe_stamm_alle : l.probe_stamm_bis(naechster.ab - stand.maeuse), style: text),
          const SizedBox(height: MMass.s12),
          LayoutBuilder(
            builder: (context, box) {
              final spalten = box.maxWidth > 620 ? 6 : 4, b = (box.maxWidth - 8 * (spalten - 1)) / spalten;
              return Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final g in v.gaeste)
                    Semantics(
                      button: true,
                      selected: g.id == _gast,
                      label: g.ab <= stand.maeuse ? g.name : l.probe_stamm_wer,
                      excludeSemantics: true,
                      child: InkWell(
                        key: ValueKey('probe-gast-${g.id}'),
                        borderRadius: BorderRadius.circular(MMass.r6),
                        onTap: () {
                          Klang.instanz.spiele('blatt', laut: 0.4);
                          setState(() => _gast = g.id == _gast ? null : g.id);
                        },
                        child: DecoratedBox(
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: g.id == _gast ? MFarben.von(context).akzent : Colors.transparent, width: 2)),
                          child: Padding(padding: const EdgeInsets.all(3), child: Stammplatz(g, bekannt: g.ab <= stand.maeuse, breite: b - 10)),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          if (gast != null) ...[const SizedBox(height: MMass.s12), Gastkarte(gast, bekannt: gast.ab <= stand.maeuse)],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _uebungskarte(BuildContext context, Nummernart art, int? beste) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return Material(
      color: f.flaeche,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r6), side: BorderSide(color: f.linie, width: 1.5)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('probe-uebe-${art.name}'),
        onTap: () => _uebe(art),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(art.zeichen, color: f.akzent, size: breit ? 34 : 28),
              const SizedBox(height: 7),
              Text(art.titel(l), maxLines: 2, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(beste == null ? l.probe_nie : l.probe_von_zehn(Probe.maeuseFuer(beste)), style: s.text.copyWith(fontSize: breit ? 17 : 15, height: 1.2, color: f.papierLeise)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ansage(BuildContext context) {
    final l = L.of(context), p = probe!, breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: ValueKey('probe-ansage-${p.nr}'),
      marke: _nummernmarke(l, p.nr),
      titel: p.art.titel(l),
      knoepfe: [MKnopf(key: const ValueKey('probe-auf'), text: l.probe_auf, gross: true, icon: Icons.theater_comedy_rounded, onPressed: _auf)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Buehne(hoehe: breit ? 290 : 210, ansagerin: _philomena),
          Ansagekarte(_abend!.ansage(p.art, p.saat)),
          const SizedBox(height: MMass.s24),
          Probenzettel(titel: l.bunt_programm, nummern: p.plan.nummern, beifall: [...p.beifall.values], jetzt: p.nr),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _nummer(BuildContext context) {
    final l = L.of(context), p = probe!, art = p.plan.nummern[_nr], saat = p.plan.saatFuer(_nr), fertig = _antwort != null;
    final (titel, text) = spielfrage(l, art, saat: saat, glasWeg: _glasWeg);
    return _seite(
      context,
      key: ValueKey('probe-nummer-$_lauf'),
      marke: _nummernmarke(l, _nr),
      titel: fertig ? abgabewort(l, art, _antwort!) : titel,
      text: fertig ? null : text,
      knoepfe: const [],
      rollt: false,
      child: spielfeld(art, key: ValueKey('probe-feld-$_lauf'), saat: saat, stufe: p.plan.stufe, look: detektivAussehen(_meta), fertig: fertig, onAntwort: gib, onWeg: () => setState(() => _glasWeg = true)),
    );
  }

  Widget _ergebnis(BuildContext context, Probenvorrat v) {
    final l = L.of(context), p = probe!, art = p.plan.nummern[_nr], saat = p.plan.saatFuer(_nr), breit = MRahmen.doppelseite(context), n = Probe.maeuseFuer(p.beifall[art]!);
    final (:titel, text: _, :bild) = loesung(l, art, [(look: detektivAussehen(_meta), farbe: stiftfarben[0], saat: saat, antwort: _antwort!)], saat: saat, stufe: p.plan.stufe, einGeraet: false, breit: breit);
    final s = MSchrift.von(context), f = MFarben.von(context);
    return _seite(
      context,
      key: ValueKey('probe-ergebnis-$_lauf'),
      marke: _nummernmarke(l, _nr),
      titel: art == Nummernart.glas ? titel : abgabewort(l, art, _antwort!),
      text: art == Nummernart.glas ? l.probe_getippt(_antwort!) : null,
      knoepfe: [
        if (p.plan.uebung) ...[
          MKnopf(key: const ValueKey('probe-nochmal'), text: l.probe_nochmal, gross: true, icon: Icons.replay_rounded, onPressed: () => _uebe(art)),
          MKnopf(key: const ValueKey('probe-zurueck'), text: l.probe_zettel, art: MKnopfArt.zweit, icon: Icons.receipt_long_rounded, onPressed: _zumZettel),
        ] else
          MKnopf(key: const ValueKey('probe-weiter'), text: p.fertig ? l.probe_schluss : l.abend_weiter, gross: true, icon: p.fertig ? Icons.celebration_rounded : Icons.arrow_forward_rounded, onPressed: _weiter),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          Text(beifallswort(l, n), key: const ValueKey('probe-beifall'), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 24, height: 1.15, color: f.akzent)),
          const SizedBox(height: MMass.s12),
          Mausreihe(key: ValueKey('probe-reihe-$_lauf'), klatschen: n, saat: saat, stamm: _stamm(v, _meta.bunterabend.maeuse)),
          const SizedBox(height: MMass.s24),
          Center(child: bild),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _schluss(BuildContext context, Probenvorrat v) {
    final l = L.of(context), p = probe!, breit = MRahmen.doppelseite(context), guete = Probe.guete(p.maeuse, p.plaetze), stand = l.probe_ergebnis(p.maeuse, p.plaetze), tag = p.plan.tag;
    final s = MSchrift.von(context);
    return _seite(
      context,
      key: ValueKey('probe-schluss-$_lauf'),
      marke: tag == null ? l.probe_frei : l.probe_tag_vom(DateFormat.MMMMd(sprache.value).format(DateTime.parse(tag))),
      titel: stand,
      text: _schlusswort(l, guete),
      knoepfe: [
        MKnopf(key: const ValueKey('probe-frei'), text: l.probe_frei, gross: true, icon: Icons.casino_rounded, onPressed: _frei),
        Builder(
          builder: (knopf) => MKnopf(key: const ValueKey('probe-teilen'), text: l.probe_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(gibWeiter(knopf, _zumWeitersagen(l, p), betreff: l.probe_titel))),
        ),
        MKnopf(key: const ValueKey('probe-zurueck'), text: l.probe_zettel, art: MKnopfArt.leise, icon: Icons.receipt_long_rounded, onPressed: _zumZettel),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(image: true, label: stand, child: Saalbild(key: ValueKey('probe-saal-$_lauf'), maeuse: p.maeuse, saat: p.plan.saat, stamm: _stamm(v, _meta.bunterabend.maeuse))),
          const SizedBox(height: MMass.s24),
          for (final g in _neue) ...[
            Text(l.probe_neu, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
            const SizedBox(height: MMass.s8),
            Auftauchend(nach: 4, child: Gastkarte(g, bekannt: true)),
            const SizedBox(height: MMass.s24),
          ],
          Kaeseblatt(vorrat: v, kritik: v.kritik(p), stand: stand),
          const SizedBox(height: MMass.s24),
          Probenzettel(titel: l.bunt_programm, nummern: p.plan.nummern, beifall: [...p.beifall.values]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// Je Nummer ein Balken, so hoch wie der Beifall. Was drankam, verrät das nicht.
  String _zumWeitersagen(L l, Probe p) {
    final tag = p.plan.tag;
    if (tag == null) return '${l.probe_teilen_frei(p.maeuse, p.plaetze)}\n${spielAdresse('/generalprobe')}';
    const balken = '▁▂▃▄▅▆▇█';
    final muster = [for (final b in p.beifall.values) balken[(b * (balken.length - 1) / 100).round()]].join();
    return '${l.probe_teilen_heute(DateFormat.MMMMd(sprache.value).format(DateTime.parse(tag)), muster, p.maeuse, p.plaetze)}\n${spielAdresse('/generalprobe?tag=$tag')}';
  }
}

/// Der Programmzettel einer Probe. Hinter jeder gespielten Nummer steht, wie viele Mäuse geklatscht haben.
class Probenzettel extends StatelessWidget {
  const Probenzettel({super.key, required this.titel, required this.nummern, this.beifall, this.jetzt});
  final String titel;
  final List<Nummernart> nummern;
  final List<int>? beifall;
  final int? jetzt;

  static const _pflaume = Color(0xFF7A2859);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), text = MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, height: 1.2, color: MDruck.tinte), da = beifall ?? const <int>[];
    return AlsBild(
      rand: 14,
      child: Container(
        decoration: const BoxDecoration(color: MDruck.karteikarte, boxShadow: [BoxShadow(color: Color(0x73000000), blurRadius: 12, offset: Offset(0, 5))]),
        padding: const EdgeInsets.all(7),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: _pflaume, width: 1.6)),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Column(
            children: [
              Text(titel, textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: breit ? 32 : 26, height: 1.05, color: _pflaume)),
              const SizedBox(height: 10),
              for (final (i, n) in nummern.indexed)
                MergeSemantics(
                  child: Container(
                    color: i == jetzt ? const Color(0xFFFFE3A0) : null,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                    child: Row(
                      children: [
                        SizedBox(width: 28, child: Icon(n.zeichen, size: text.fontSize! + 4, color: _pflaume)),
                        const SizedBox(width: 6),
                        Expanded(child: Text(n.titel(l), style: i == jetzt ? text.copyWith(fontWeight: FontWeight.w700) : text)),
                        if (i < da.length) Text(l.probe_von_zehn(Probe.maeuseFuer(da[i])), style: text.copyWith(fontWeight: FontWeight.w700, color: Probe.maeuseFuer(da[i]) >= 8 ? MDruck.rot : MDruck.tinteLeiseKlar)),
                      ],
                    ),
                  ),
                ),
              if (da.length == nummern.length) ...[
                const SizedBox(height: 6),
                Text(l.probe_ergebnis(da.fold(0, (s, b) => s + Probe.maeuseFuer(b)), nummern.length * Probe.jeNummer), style: text.copyWith(fontWeight: FontWeight.w700, color: _pflaume)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Wer da sitzt, mit ein paar Worten.
class Gastkarte extends StatelessWidget {
  const Gastkarte(this.gast, {super.key, required this.bekannt});
  final Stammgast gast;
  final bool bekannt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return Container(
      key: ValueKey('probe-gastkarte-${gast.id}'),
      decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.akzent, width: 1.5)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Stammplatz(gast, bekannt: bekannt, breite: breit ? 120 : 88),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bekannt ? gast.name : l.probe_stamm_wer, style: s.ueberschrift.copyWith(fontSize: breit ? 27 : 21, height: 1.12)),
                if (bekannt) ...[const SizedBox(height: 6), Text(gast.text, style: s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3))],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
