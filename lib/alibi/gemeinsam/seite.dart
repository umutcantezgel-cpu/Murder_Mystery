import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../ermittlung/gemeinsam/zugfolge.dart';
import '../../geraet/wach_bleiben.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../meta/meta_store.dart';
import '../../puppenhaus/tage.dart';
import '../../stil/stil.dart';
import '../auftritt.dart';
import '../skizzenkarte.dart';
import '../spiel.dart';
import '../stand.dart';
import '../teile.dart';
import '../vorrat.dart';
import '../zeichen.dart';
import '../zeichenblatt.dart';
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
  const AlibirundeTisch({super.key, required this.runde, this.vorrat});
  final Ermittlungsrunde runde;
  final Alibivorrat? vorrat;

  @override
  State<AlibirundeTisch> createState() => AlibirundeTischState();
}

class AlibirundeTischState extends State<AlibirundeTisch> with SingleTickerProviderStateMixin {
  late final MetaStore _meta = context.read<MetaStore>();
  late final Ermittlungsrunde _r = widget.runde;
  late final RundenKapitel _lauf = _r.kapitel!;
  Alibivorrat? _vorrat;
  late Alibitisch tisch;
  Zugfolge? _folge;
  int _pos = 0, _fassung = 0;

  // Was nur dieses Gerät angeht: Jeder neue Schritt räumt es ab.
  int _schritt = -1;
  bool _gelesen = false, _gestempelt = false, _zaehlt = false, _gezaehlt = false, _karteOffen = false;
  int? _wahl;
  List<Offset>? _strich;

  /// So lange wartet man höflich, dann darf man die anderen überspringen.
  static const geduld = Duration(seconds: 25);
  Timer? _geduld;
  bool _ungeduldig = false;

  /// Welche Runde an diesem Gerät schon ausgezählt und aufgelöst wurde. Die Regeln sind da längst weiter.
  int _ausgezaehlt = -1, _aufgeloest = -1;
  final Set<Rundenart> _angesagt = {};
  bool _stelltAuf = false;
  int _runden = 3;
  Set<Rundenart> _arten = {...Rundenart.values};

  late final Mitschau _fremd = Mitschau(this);
  late final Vorzeichner _vorzeichner = Vorzeichner((p) => _r.winke(['zug', tisch.schritt, packe(glaette(p))]));
  ({String von, Alibiruf ruf})? _ruf;
  Timer? _rufUhr;

  String get _ich => _r.ich;
  Alibispiel? get spiel => tisch.spiel;

  @override
  void initState() {
    super.initState();
    Wachhalter.instanz.an();
    final stand = _meta.alibi;
    if (rundenWahl.contains(stand.runden)) _runden = stand.runden;
    if (stand.arten.isNotEmpty) _arten = stand.arten;
    if (widget.vorrat case final v?) {
      _setzDich(v);
    } else {
      unawaited(Alibivorrat.laden(sprache.value).then((v) {
        if (mounted) setState(() => _setzDich(v));
      }));
    }
  }

  @override
  void dispose() {
    _geduld?.cancel();
    _rufUhr?.cancel();
    _vorzeichner.halt();
    _fremd.dispose();
    Wachhalter.instanz.aus();
    _r.removeListener(_rundeNeu);
    if (_folge case final z?) {
      _r.verlasseSaal(z);
      z.dispose();
    }
    super.dispose();
  }

  void _setzDich(Alibivorrat v) {
    _vorrat = v;
    tisch = Alibitisch(vorrat: v);
    final alt = _meta.ermittlungsStand(rundenPlatz(_lauf.id));
    final z = _folge = _r.verhandle(
      darf: (z) {
        _hole();
        return tisch.darf(z);
      },
      bisher: (alt?['runde'] as Map?)?['lauf'] == _lauf.lauf ? Zugfolge.ausJson(alt!['zuege']) : const [],
    );
    _hole();
    z.addListener(_zuegeNeu);
    _r
      ..addListener(_rundeNeu)
      ..beiWink = _wink
      ..tut(RundenKapitel.alibi);
    _platziere();
    _raeumeAuf();
  }

  void _hole() {
    final z = _folge;
    if (z == null) return;
    if (_fassung != z.fassung) {
      _fassung = z.fassung;
      tisch = Alibitisch(vorrat: _vorrat!);
      _pos = 0;
    }
    z.zuege.skip(_pos).forEach(tisch.wende);
    _pos = z.laenge;
  }

  /// Wer die Liste führt, schreibt auf, wer am Tisch sitzt, auch wenn jemand kommt oder geht.
  void _platziere() {
    final z = _folge!;
    if (!z.leitet()) return;
    _hole();
    final wer = [(_ich, _r.ichName), for (final m in _r.imKapitel) (m.id, m.name)]..sort((a, b) => a.$1.compareTo(b.$1));
    if (!listEquals(wer, tisch.sitze)) z.ziehe(['sitz', for (final (id, name) in wer) [id, name]]);
  }

  void _rundeNeu() {
    if (!mounted) return;
    _platziere();
    setState(() {});
  }

  void _zuegeNeu() {
    if (!mounted) return;
    final vorher = (spiel, spiel?.runde, spiel?.phase, spiel?.zug);
    _hole();
    final s = spiel;
    _meta.merkeErmittlung(rundenPlatz(_lauf.id), s == null || s.phase == Alibiphase.ende ? null : {'runde': {'lauf': _lauf.lauf}, 'zuege': _folge!.alsJson()});
    if (s != null) {
      if (!identical(s, vorher.$1)) {
        _ausgezaehlt = _aufgeloest = -1;
        _angesagt.clear();
        _stelltAuf = false;
        Klang.instanz.spiele('vorhang', laut: 0.6);
      } else if (s.phase != vorher.$3) {
        _phaseNeu(s, vorher.$3!);
      }
      if (s.phase == Alibiphase.zeichnen && (s.phase != vorher.$3 || s.zug != vorher.$4) && s.leute[s.zeichnet].gast == _ich) Klang.instanz.spiele('glocke', laut: 0.7);
    }
    _raeumeAuf();
    setState(() {});
  }

  void _phaseNeu(Alibispiel s, Alibiphase alt) {
    switch (s.phase) {
      case Alibiphase.stand when alt != Alibiphase.stand:
        _meta.alibi.merkeGehabt(s.gehabt);
        if (s.r.motiv != null) unawaited(Skizzenbuch.klebeEin(_blatt(s)));
      case Alibiphase.ende:
        Klang.instanz.spiele('erfolg', laut: 0.8);
        _meta.alibi.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
      case Alibiphase.karten || Alibiphase.beraten:
        Klang.instanz.spiele('blatt', laut: 0.7);
      default:
    }
  }

  Skizzenblattstand _blatt(Alibispiel s) {
    final (t, m) = s.r.motiv!;
    return Skizzenblattstand(motiv: s.vorrat.motive[t].motive[m], leute: [for (final p in s.leute) ('', p.name)], falsch: s.r.falsch, striche: [...s.r.striche]);
  }

  void _raeumeAuf() {
    for (final t in spiel?.leute ?? const <Teilnehmer>[]) {
      t.look = _look(t.gast);
    }
    if (_schritt == tisch.schritt) return;
    _schritt = tisch.schritt;
    _gelesen = _gestempelt = _zaehlt = _gezaehlt = _karteOffen = _ungeduldig = false;
    _wahl = null;
    _strich = null;
    _vorzeichner.halt();
    _fremd.leere();
    _geduld?.cancel();
    _geduld = Timer(geduld, () => setState(() => _ungeduldig = true));
  }

  // --- Was nur jetzt zählt ---------------------------------------------------------

  void _wink(String von, Object? was) {
    if (!mounted) return;
    switch (was) {
      case ['zug', final int schritt, final String punkte] when schritt == tisch.schritt && tisch.platz(von) == spiel?.zeichnet && spiel?.phase == Alibiphase.zeichnen:
        if (punkte.isEmpty || Alibitisch.lesbar(punkte)) _fremd.empfange(entpacke(punkte));
      case ['drei', final int schritt] when schritt == tisch.schritt && spiel?.phase == Alibiphase.fragen && !_zaehlt:
        setState(() => _zaehlt = true);
      case ['ruf', final String ruf]:
        if (Alibiruf.values.asNameMap()[ruf] case final r?) _zeigeRuf(von, r);
    }
  }

  void _zeigeRuf(String von, Alibiruf ruf) {
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.6);
    setState(() => _ruf = (von: von, ruf: ruf));
    _rufUhr?.cancel();
    _rufUhr = Timer(const Duration(milliseconds: 3600), () => setState(() => _ruf = null));
  }

  void _rufe(Alibiruf ruf) {
    _r.winke(['ruf', ruf.name]);
    _zeigeRuf(_ich, ruf);
  }

  void _drei() {
    _r.winke(['drei', tisch.schritt]);
    setState(() => _zaehlt = true);
  }

  // --- Züge ------------------------------------------------------------------------

  /// Mehrere ziehen zugleich, darum bleibt die Liste an jedem Zug dran, bis er steht oder zu spät kommt.
  void _zieh(String was, [Object? mit]) => _folge!.bestehe([was, tisch.schritt, ?mit]);

  void los() {
    _meta.alibi.merkeTisch(_meta.alibi.leute, _runden, _arten);
    _folge!.bestehe(['los', math.Random().nextInt(1 << 30), _runden, [for (final a in _arten) a.name], [..._meta.alibi.gehabt], Alibitisch.fassung(_vorrat!)]);
  }

  bool get _fuehrt => _r.gastgeber || _folge!.leitet();

  void _raus() => context.go(Routes.gemeinsam);

  // --- Wer ist wer -----------------------------------------------------------------

  LookDef _look(String id) => id == _ich ? _r.ichLook : _r.wer(id)?.look ?? const LookDef();
  String _namen(Alibispiel s, Iterable<int> plaetze) => [for (final i in plaetze) s.leute[i].name].join(', ');

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_vorrat == null) return Scaffold(backgroundColor: MFarben.von(context).grund);
    final s = spiel;
    return MZurueck(
      onZurueck: _karteOffen ? () => setState(() => _karteOffen = false) : _raus,
      child: Stack(
        children: [
          Positioned.fill(child: s == null || _stelltAuf ? _aufstellung(context) : _inhalt(context, s)),
          // Am Rechner steht der Zuruf in der Leiste, am Handy ist dort kein Platz.
          if (_ruf case final r? when !MRahmen.doppelseite(context))
            Positioned(
              top: MediaQuery.paddingOf(context).top + 12,
              left: 16,
              right: 76,
              child: IgnorePointer(child: Align(alignment: Alignment.topLeft, child: _blase(context, r))),
            ),
        ],
      ),
    );
  }

  Widget _blase(BuildContext context, ({String von, Alibiruf ruf}) r, {double groesse = 52}) => Zurufblase(key: ObjectKey(r), look: _look(r.von), farbe: _stift(r.von), groesse: groesse, text: L.of(context).alibi_ruft(r.von == _ich ? _r.ichName : _r.nameVon(r.von), r.ruf.text(L.of(context))));

  Color _stift(String id) => stiftfarben[(tisch.platz(id) ?? tisch.sitze.indexWhere((s) => s.$1 == id)).clamp(0, stiftfarben.length - 1)];

  Widget _inhalt(BuildContext context, Alibispiel s) {
    if (tisch.andereFassung) return _meldung(context, L.of(context).alibi_fassung, Icons.system_update_rounded);
    if (tisch.ruht) return _meldung(context, L.of(context).alibi_ruht_text, Icons.event_seat_rounded, titel: L.of(context).alibi_ruht);
    final ich = tisch.platz(_ich), dabei = tisch.dabei(_ich);
    if (_karteOffen && dabei) return _karte(context, s, ich!, noch: true);
    return switch (s.phase) {
      Alibiphase.karten when !dabei => _seite(context, s, titel: artname(L.of(context), s.r.art), text: L.of(context).alibi_zuschauen, knoepfe: const [], child: Rundenansage(s.r.art)),
      Alibiphase.karten when _angesagt.contains(s.r.art) || tisch.fertig(_ich) => _karte(context, s, ich!),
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
    final l = L.of(context), fehlen = tisch.fehlen, ich = tisch.platz(_ich);
    return Tischseite(
      key: key,
      marke: marke ?? rundenmarke(l, s),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: _raus,
      kopf: _kopf(
        context,
        Tischleiste(
          leute: s.plaetze,
          da: [for (var i = 0; i < s.leute.length; i++) !s.leer.contains(i)],
          // Wer zeichnet oder antwortet, ist dran; sonst zeigt der Haken, wer schon so weit ist.
          dran: s.phase == Alibiphase.zeichnen || s.phase == Alibiphase.fragen || s.phase == Alibiphase.raten ? fehlen.toSet() : const {},
          fertig: s.phase == Alibiphase.karten || s.phase == Alibiphase.beraten || s.phase == Alibiphase.stand ? {for (final i in s.r.reihe) if (!fehlen.contains(i)) i} : const {},
          blase: switch (_ruf) { final r? when MRahmen.doppelseite(context) => _blase(context, r, groesse: 40), _ => null },
          onRuf: _rufe,
        ),
      ),
      knoepfe: [
        if (wartetAuch && _ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich) && s.phase != Alibiphase.fragen)
          MKnopf(key: const ValueKey('alibi-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => _zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  Widget _kopf(BuildContext context, Widget leiste) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final gast in _r.gastgeber ? _r.gruppe.klopfendeJetzt : const []) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: KlopfZettel(runde: _r, gast: gast)),
      if (!_r.verbunden) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: RundenZettel(text: L.of(context).online_fehler_relay, icon: Icons.cloud_off_rounded)),
      leiste,
    ],
  );

  Widget _meldung(BuildContext context, String text, IconData zeichen, {String? titel}) {
    final f = MFarben.von(context);
    return Tischseite(
      titel: titel ?? L.of(context).alibi_titel,
      text: text,
      onZu: _raus,
      kopf: _kopf(context, const SizedBox.shrink()),
      knoepfe: [MKnopf(text: L.of(context).gemeinsam_runde, art: MKnopfArt.zweit, icon: Icons.groups_rounded, onPressed: _raus)],
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 40), child: Icon(zeichen, size: 120, color: f.akzent)),
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), text = MSchrift.von(context).text, breit = MRahmen.doppelseite(context), fehlen = Alibispiel.mindestens - tisch.sitze.length;
    final wirt = _r.gastgeber ? _r.ichName : _r.gastgeberName;
    return Tischseite(
      key: const ValueKey('alibi-runde-tisch'),
      marke: '${l.gemeinsam_code} ${_r.codeSchoen}',
      titel: l.alibi_titel,
      text: _fuehrt ? l.alibi_jeder_text : l.alibi_stellt_auf(wirt.isEmpty ? _r.mitspieler.firstOrNull?.name ?? '' : wirt),
      onZu: _raus,
      kopf: _kopf(context, const SizedBox.shrink()),
      knoepfe: [
        if (_fuehrt) MKnopf(key: const ValueKey('alibi-los'), text: l.alibi_los, icon: Icons.how_to_reg_rounded, onPressed: fehlen > 0 || _arten.isEmpty ? null : los),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: _look(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74),
            ],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlen > 0) Text(l.alibi_noch(fehlen), style: text.copyWith(fontSize: breit ? 20 : 17, fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s20),
          if (_fuehrt)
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
    final l = L.of(context), wartet = !noch && tisch.fertig(_ich);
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
            onPressed: _gelesen ? () => _zieh('fertig') : null,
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
    final l = L.of(context), alle = wen == null, meine = wen == ich && ich != null, mach = karte.art == Kartenart.mach;
    void weiter() => _zieh('weiter');
    return _seite(
      context,
      s,
      key: ValueKey('alibi-frage-${s.runde}-${s.frage}'),
      titel: alle ? l.alibi_alle : (meine ? (mach ? l.alibi_du_mach : l.alibi_du_dran) : (mach ? l.alibi_mach_an(s.leute[wen].name) : l.alibi_frage_an(s.leute[wen].name))),
      text: !dabei ? l.alibi_zuschauen : (alle ? l.alibi_alle_text : (meine ? (mach ? l.alibi_du_vormachen : l.alibi_du_antworte) : l.alibi_hoer_zu)),
      knoepfe: !dabei
          ? const []
          : [
              if (!_zaehlt) _meineKarte(l),
              if (s.genug && !_zaehlt) MKnopf(key: const ValueKey('alibi-genug'), text: l.alibi_genug, art: MKnopfArt.leise, icon: Icons.how_to_vote_rounded, onPressed: () => _zieh('genug')),
              if (!_zaehlt && (alle || meine)) MKnopf(key: const ValueKey('alibi-andere'), text: l.alibi_andere, art: MKnopfArt.leise, icon: Icons.cached_rounded, onPressed: () => _zieh('andere')),
              if (alle && !_zaehlt)
                MKnopf(key: const ValueKey('alibi-drei'), text: l.alibi_auf_drei, icon: Icons.back_hand_rounded, onPressed: _drei)
              else if (alle)
                MKnopf(key: const ValueKey('alibi-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: _gezaehlt ? weiter : null)
              else if (meine)
                MKnopf(key: const ValueKey('alibi-weiter'), text: mach ? l.alibi_vorgemacht : l.alibi_geantwortet, icon: Icons.check_rounded, onPressed: weiter)
              else if (_ungeduldig)
                MKnopf(key: const ValueKey('alibi-weiter'), text: l.alibi_weiter, art: MKnopfArt.zweit, icon: Icons.arrow_forward_rounded, onPressed: weiter),
            ],
      child: Frageblatt(s, zaehlt: _zaehlt, onJetzt: () => setState(() => _gezaehlt = true)),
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
      titel: meiner ? l.alibi_du_zeichnest : l.alibi_zeichnet(s.leute[wer].name),
      text: meiner ? l.alibi_ein_strich : (gleich ? l.alibi_gleich_du : (dabei ? l.alibi_schau_zu : l.alibi_zuschauen)),
      rollt: false,
      knoepfe: [
        if (dabei) _meineKarte(l),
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
          MKnopf(key: const ValueKey('alibi-strich'), text: l.alibi_strich_ab, icon: Icons.check_rounded, onPressed: p == null ? null : () => _zieh('strich', packe(p))),
        ],
      ],
      child: LayoutBuilder(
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
        child: skizze
            ? LayoutBuilder(builder: (context, box) => Skizzenansicht(s, breite: math.min(box.maxWidth, breit ? 620 : 420)))
            : Tafelrunde(leute: s.plaetze, mitte: Icon(Icons.how_to_vote_rounded, size: breit ? 130 : 84, color: MFarben.von(context).akzent)),
      );
    }
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-beraten'),
      titel: l.alibi_beraten,
      text: skizze ? l.alibi_beraten_skizze : l.alibi_beraten_text,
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
                  _zieh('stimme', s.leute[w].gast);
                },
        ),
      ],
      child: Column(
        children: [
          Bedenkzeit(key: ValueKey('uhr-${s.runde}'), sekunden: skizze ? 90 : 120, groesse: breit ? 130 : 92),
          const SizedBox(height: MMass.s16),
          Verdachtswahl(s, ohne: ich!, wahl: w, onWahl: (i) => setState(() => _wahl = i)),
        ],
      ),
    );
  }

  Widget _auftritt(BuildContext context, Alibispiel s) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name;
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
          text: _gestempelt && r.enttarnt && r.falsch != tisch.platz(_ich) ? l.alibi_raet(name) : (_gestempelt && r.enttarnt ? l.alibi_du_raetst : l.alibi_weiter),
          icon: Icons.arrow_forward_rounded,
          onPressed: _gestempelt ? () => setState(() => _ausgezaehlt = s.runde) : null,
        ),
      ],
      child: Auszaehlung(
        leute: s.plaetze,
        stimmen: r.stimmen,
        beschuldigt: r.beschuldigt,
        falsch: r.falsch,
        onFertig: () {
          if (mounted && !_gestempelt) setState(() => _gestempelt = true);
        },
      ),
    );
  }

  Widget _raten(BuildContext context, Alibispiel s, int? ich) {
    final l = L.of(context), r = s.r, name = s.leute[r.falsch].name, g = r.geraten, ichRate = ich == r.falsch;
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-raten'),
      titel: ichRate ? l.alibi_du_raetst : l.alibi_raet(name),
      text: g != null ? s.schlusssatz : (ichRate ? (r.motiv == null ? l.alibi_raet_ort : l.alibi_raet_motiv) : l.alibi_raet_noch(name)),
      wartetAuch: g == null,
      knoepfe: [
        if (g != null) MKnopf(key: const ValueKey('alibi-geraten'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, onPressed: () => setState(() => _aufgeloest = s.runde)),
      ],
      child: Ratetafel(s, onRate: ichRate && g == null ? (i) => _zieh('rate', i) : null),
    );
  }

  Widget _stand(BuildContext context, Alibispiel s, int? ich) {
    final l = L.of(context), letzte = s.runde + 1 >= s.runden, bereit = tisch.fertig(_ich);
    return _seite(
      context,
      s,
      key: const ValueKey('alibi-stand'),
      marke: l.kab_turnier_runde(s.runde + 1, s.runden),
      titel: l.kab_turnier_stand,
      text: bereit ? l.gemeinsam_fehlt(_namen(s, tisch.fehlen)) : s.schlusssatz,
      knoepfe: [
        if (ich != null && !bereit)
          MKnopf(key: const ValueKey('alibi-naechste'), text: letzte ? l.kab_turnier_zum_ende : l.kab_turnier_naechste, icon: letzte ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded, onPressed: () => _zieh('fertig')),
      ],
      child: Punkteblatt(s, onVerschicken: () => unawaited(zeigeSkizze(context, _blatt(s)))),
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
        if (_fuehrt) ...[
          MKnopf(key: const ValueKey('alibi-revanche'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: tisch.sitze.length < Alibispiel.mindestens ? null : los),
          MKnopf(key: const ValueKey('alibi-tisch'), text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        ErgebnisTeilen(s),
        MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: _raus),
      ],
      child: Ehrenblatt(s),
    );
  }
}
