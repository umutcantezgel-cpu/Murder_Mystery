import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../alibi/auftritt.dart' show Kopf, Platz;
import '../../alibi/gemeinsam/am_tisch.dart';
import '../../alibi/gemeinsam/leiste.dart';
import '../../alibi/teile.dart' show Tischseite;
import '../../alibi/zeichen.dart' show stiftfarben;
import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../augenzeuge/tischrunde.dart' show Schritte;
import '../../bunterabend/ansagerin.dart';
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../ermittlung/zitat.dart';
import '../../gesucht/teile.dart' show Reglerreihe;
import '../../grosse_buehne/handblick.dart';
import '../../kabinett/siegerehrung.dart';
import '../../klang/klang.dart';
import '../../klang/regie.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../stammrunde/melden.dart' show spitze;
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../../ui/haptics.dart';
import '../../ui/widgets/portrait.dart';
import '../empfang.dart';
import '../gespraech.dart';
import '../stand.dart';
import '../teile.dart';
import '../vorrat.dart';
import 'gross.dart';
import 'tisch.dart';

/// „Hotel Sonderbar“ mit einem Gerät für jeden (Route `/hotel/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class HotelrundeSeite extends StatefulWidget {
  const HotelrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Hotelvorrat? vorrat;

  @override
  State<HotelrundeSeite> createState() => _HotelrundeSeiteState();
}

class _HotelrundeSeiteState extends State<HotelrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.hotel;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'hotel', child: HotelrundeTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.hotelTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class HotelrundeTisch extends StatefulWidget {
  const HotelrundeTisch({super.key, required this.runde, this.vorrat, this.neben});
  final Ermittlungsrunde runde;
  final Nebentisch? neben;
  final Hotelvorrat? vorrat;

  @override
  State<HotelrundeTisch> createState() => HotelrundeTischState();
}

class HotelrundeTischState extends State<HotelrundeTisch> with Inhaltholer<HotelrundeTisch>, AmTisch<HotelrundeTisch, Gaestetisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  String get spielId => RundenKapitel.hotel;
  @override
  Gaestetisch neuerTisch() => Gaestetisch(Gaestetisch.regeln(_v!), imProgramm: neben != null);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'gut', text: l.alibi_ruf_gut),
    (id: 'was', text: l.alibi_ruf_was),
    (id: 'nie', text: l.alibi_ruf_nie),
    (id: 'aha', text: l.alibi_ruf_aha),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  /// Vor dem ersten Fragen und am Schluss liest Herr Leise vor.
  @override
  Duration get geduldsfaden => Duration(seconds: tisch.phase == Spaetphase.fragen && tisch.gefragt.isNotEmpty ? 25 : 45);

  Hotelvorrat? _v;
  bool _stelltAuf = false;
  int _zimmerzahl = 3;

  /// Die Erklärung, die hier angetippt, aber noch nicht abgegeben ist.
  int? _wahl;
  /// Der Anfang der Seite: Kommt eine neue Antwort, rückt sie wieder ins Bild, auch wenn man gerade weiter unten nachliest.
  final _anfang = GlobalKey();
  late final stimme = Ansagerin(band: 'hotel', stimme: 'leise');

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      _setzDazu();
    } else {
      hole(() async {
        final v = await Hotelvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        _setzDazu();
      });
    }
  }

  void _setzDazu() {
    setzDich();
    // Was hier schon jemand kennt, kommt erst dran, wenn alles andere erzählt ist.
    if (neben == null) ziehFrei(['kennt', for (var nr = 1; nr <= Hotelstand.zimmer; nr++) if (meta.hotel.bekannt(nr)) nr - 1]);
  }

  @override
  void dispose() {
    stimme.dispose();
    super.dispose();
  }

  Zimmer get _z => _v!.zimmer[tisch.nr];

  /// Herr Leise sitzt in dem Gerät, das eingeladen hat, damit er in einem Zimmer nicht aus jedem Handy redet.
  bool get _redetHier => runde.fuehrtKlang || Musikregie.instanz.gastHoert.value;

  @override
  Object? stelle() => (tisch.phase, tisch.runde, tisch.gefragt.length, tisch.klingeln.length, tisch.leute.isEmpty);

  @override
  void geaendert(Object? vorher) {
    if (vorher == stelle()) return;
    final (alt, altesZimmer, fragen, klingeln, _) = vorher! as (Spaetphase, int, int, int, bool);
    final t = tisch, k = Klang.instanz, l = L.of(context);
    if (t.phase == Spaetphase.fragen && (altesZimmer != t.runde || alt == Spaetphase.ende)) {
      _stelltAuf = false;
      _wahl = null;
      k.spiele('eigen_schluessel', varianten: 2);
      if (_redetHier) stimme.sag([_z.raetsel], warte: const Duration(milliseconds: 1100));
      return;
    }
    if (t.klingeln.length > klingeln) {
      k.spiele('tisch_glocke', varianten: 2);
      Haptics.medium();
    }
    if (t.gefragt.length > fragen) {
      _antwortet(k, l);
      if (!_raet) _nachOben();
    }
    // Wer eben selbst geklingelt hat, soll die Erklärungen sehen.
    if (_raet && (t.klingeln.length > klingeln || alt != t.phase)) _nachOben();
    if (alt == t.phase) return;
    switch (t.phase) {
      case Spaetphase.fragen:
      case Spaetphase.letzte:
        if (_redetHier) stimme.sag([l.hotel_nun], warte: Duration(milliseconds: t.gefragt.length > fragen ? 4200 : 600));
      case Spaetphase.aufloesung:
        final gut = t.tipps[t.platz(meineId)] == 0, nr = _z.nummer;
        k.spiele(gut ? 'erfolg' : 'blatt', laut: 0.8);
        if (_redetHier) stimme.sag([_z.loesung], warte: const Duration(milliseconds: 1500));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!meta.hotel.erzaehlt(nr)) meta.hotel.merkeErzaehlt(nr);
        });
      case Spaetphase.ende:
        stimme.still();
        k.spiele('bunt_tusch', laut: 0.8);
        if (neben != null) return;
        final rang = t.rangfolge;
        insBuch(
          [for (final m in rang) (m.id, m.name)],
          sieger: spitze(rang, (m) => m.punkte),
          glanz: {Glanz.spuernase: spitze(rang, (m) => m.richtige), Glanz.zunge: spitze(rang, (m) => m.funde)},
        );
    }
  }

  void _nachOben() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final wo = _anfang.currentContext;
    if (wo == null || !wo.mounted) return;
    if (Scrollable.maybeOf(wo)?.position case final p? when p.pixels > 0) p.animateTo(0, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  });

  void _antwortet(Klang k, L l) {
    final f = _z.fragen[tisch.gefragt.last.frage];
    switch (f.antwort) {
      case Antwort.ja:
        k.spiele('tisch_glocke', varianten: 2, laut: 0.8);
      case Antwort.nein:
        k.spiele('klopfen', varianten: 2, laut: 0.8);
      case Antwort.egal:
        k.spiele('blatt', varianten: 4, laut: 0.7);
    }
    if (_neuImBuch != null) {
      k.spiele('stift', laut: 0.7, nach: const Duration(milliseconds: 380));
      Haptics.medium();
    }
    if (_redetHier) stimme.sag(['${_wort(l, f.antwort)}.', ?f.dazu], warte: const Duration(milliseconds: 500));
  }

  String _wort(L l, Antwort a) => switch (a) { Antwort.ja => l.hotel_ja, Antwort.nein => l.hotel_nein, Antwort.egal => l.hotel_egal };

  /// Der Fund, den die letzte Frage gebracht hat, falls er neu war.
  int? get _neuImBuch {
    final letzte = tisch.gefragt.last.frage, fund = _z.fragen[letzte].fund;
    return fund == null || tisch.gefragt.any((g) => g.frage != letzte && _z.fragen[g.frage].fund == fund) ? null : fund;
  }

  @override
  void neuerSchritt() {}

  void los() => ziehFrei(['los', math.Random().nextInt(1 << 30), _zimmerzahl, tisch.fassung]);
  void klingle() => ziehFrei(['klingel', tisch.runde]);
  void sage() {
    if (_wahl case final i?) {
      ziehFrei(['tipp', tisch.runde, i]);
      _nachOben();
    }
  }

  // Für die große Bühne (`gross.dart`).
  Zimmer get zimmer => _z;
  int? get neuImBuch => _neuImBuch;
  String get marke => _marke;
  String antwortwort(L l, Antwort a) => _wort(l, a);
  Widget kopf(int i, double groesse) => Kopf(_platz(tisch.leute[i]), stiftVon(tisch.leute[i].id), groesse: groesse, name: false);

  Platz _platz(Spaetgast m) => (look: lookVon(m.id), name: m.name);
  int? get _ich => tisch.platz(meineId);

  /// Ob dieses Gerät gerade eine der Erklärungen auswählen darf.
  bool get _raet => switch (_ich) { final i? => !tisch.tipps.containsKey(i) && (tisch.phase == Spaetphase.letzte || tisch.phase == Spaetphase.fragen && tisch.klingeln.containsKey(i)), null => false };
  String get _marke => neben?.marke ?? '${zimmername(L.of(context), _z.nummer)} · ${L.of(context).spaet_nummer(tisch.runde + 1, tisch.zimmerzahl)}';

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Hotelsaal(this));
    return MZurueck(onZurueck: raus, child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.hotel_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.spaet_ruht, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Spaetphase.fragen || Spaetphase.letzte => _amPult(context),
      Spaetphase.aufloesung => _aufloesung(context),
      Spaetphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, Set<int> dran = const {}, Set<int> fertig = const {}, required List<Widget> knoepfe, required Widget child}) {
    final l = L.of(context), t = tisch;
    return Tischseite(
      key: key,
      marke: marke ?? _marke,
      titel: titel,
      text: text,
      onZu: raus,
      kopf: tischkopf(
        context,
        Tischleiste(
          leute: [for (final m in t.leute) _platz(m)],
          da: [for (final m in t.leute) t.sitzt(m.id)],
          dran: dran,
          fertig: fertig,
          blase: leistenruf(context),
          rufe: runde.einGeraet ? const [] : zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: [
        if (ungeduldig && t.laeuft && _ich != null && !t.fehlen.contains(_ich)) MKnopf(key: const ValueKey('spaet-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);

  Widget _halle(BuildContext context, {Regung? regung, PortraitStimmung stimmung = PortraitStimmung.freundlich, double? hoehe}) => ClipRRect(
    borderRadius: BorderRadius.circular(MMass.r6),
    child: SizedBox(
      height: hoehe ?? (MRahmen.doppelseite(context) ? 280 : (MediaQuery.sizeOf(context).height * 0.2).clamp(118, 190)),
      child: ListenableBuilder(listenable: stimme, builder: (context, _) => Empfang(regung: regung, stimmung: stimmung, spricht: stimme.redet)),
    ),
  );

  /// Der Portier und was er sagt: untereinander, auf dem quer gehaltenen Handy nebeneinander.
  Widget _amTresen(BuildContext context, Widget halle, Widget sagt) => MediaQuery.sizeOf(context).height < 480 && !MRahmen.doppelseite(context)
      ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 250, child: halle), const SizedBox(width: 14), Expanded(child: sagt)])
      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [halle, const SizedBox(height: 10), sagt]);

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Gaestetisch.mindestens, text = _text(context);
    return Tischseite(
      key: const ValueKey('spaet-tisch'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.hotel_titel,
      text: fuehrt ? l.spaet_unter : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('spaet-los'), text: l.spaet_hin, icon: Icons.room_service_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _halle(context),
          const SizedBox(height: MMass.s16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 108 : 70)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.gemeinsam_ab_zwei, style: text.copyWith(fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s16),
          Schritte([l.spaet_1, l.spaet_2, l.spaet_3]),
          if (fuehrt) ...[
            const SizedBox(height: MMass.s16),
            Reglerreihe(titel: l.spaet_wie_viele, kennung: 'zimmer', werte: Gaestetisch.runden, jetzt: _zimmerzahl, wort: (n) => '$n', onWahl: (n) => setState(() => _zimmerzahl = n)),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _amPult(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich, breit = MRahmen.doppelseite(context), text = _text(context), f = MFarben.von(context);
    final frage = t.gefragt.lastOrNull, q = frage == null ? null : _z.fragen[frage.frage];
    final gesagt = t.tipps.containsKey(ich), raet = _raet, fragt = !raet && t.phase == Spaetphase.fragen && t.dran == ich;
    final neu = frage == null ? null : _neuImBuch;
    return _seite(
      context,
      key: ValueKey('spaet-zimmer-${t.runde}'),
      titel: _z.titel,
      dran: t.phase == Spaetphase.fragen ? {t.dran} : const {},
      fertig: {...t.klingeln.keys, ...t.tipps.keys},
      knoepfe: [
        if (raet)
          MKnopf(key: const ValueKey('spaet-sagen'), text: l.hotel_sagen, icon: Icons.key_rounded, gross: true, onPressed: _wahl == null ? null : sage)
        else if (ich != null && !gesagt)
          MKnopf(key: const ValueKey('spaet-klingel'), text: '${l.spaet_klingeln} ${l.spaet_punkte(t.wert)}', icon: Icons.notifications_active_rounded, gross: true, art: fragt ? MKnopfArt.zweit : MKnopfArt.haupt, onPressed: klingle),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(key: _anfang),
          if (raet) ...[
            // Wer eine Erklärung sucht, braucht die Geschichte und keinen Portier.
            Text(l.hotel_nun, style: _ueber(context)),
            const SizedBox(height: 4),
            Text(_z.raetsel, style: text),
            if (t.phase == Spaetphase.letzte && !t.klingeln.containsKey(ich)) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.spaet_letzte, style: text.copyWith(color: f.akzentHell))),
            const SizedBox(height: 12),
            _erklaerungen(context),
          ] else if (!schautHoch) ...[
            _amTresen(
              context,
              _halle(context, regung: q == null ? null : (zahl: t.runde * 100 + t.gefragt.length, antwort: q.antwort), stimmung: neu != null ? PortraitStimmung.erschrocken : (q?.antwort == Antwort.nein ? PortraitStimmung.ruhig : PortraitStimmung.freundlich)),
              q == null
                  ? Sprechzettel(key: const ValueKey('spaet-raetsel'), text: _z.raetsel, spitze: 0.41, gross: true)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Kopf(_platz(t.leute[frage!.wer]), stiftVon(t.leute[frage.wer].id), groesse: breit ? 60 : 44, name: false),
                            const SizedBox(width: 10),
                            Expanded(child: Text(zitat(l, q.text), style: text.copyWith(fontWeight: FontWeight.w700))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Sprechzettel(key: const ValueKey('spaet-antwort'), kopf: '${_wort(l, q.antwort)}.', text: q.dazu ?? '', notiz: neu == null ? null : l.hotel_notiert(_z.funde[neu]), spitze: 0.41),
                      ],
                    ),
            ),
          ],
          if (t.klingeln.isNotEmpty) _geklingelt(context),
          const SizedBox(height: MMass.s16),
          if (fragt) ...[
            Text(runde.einGeraet ? l.reihum_dran(t.leute[t.dran].name) : l.spaet_du_fragst, style: _ueber(context)),
            const SizedBox(height: 10),
            for (final i in t.angebot) Padding(padding: const EdgeInsets.only(bottom: 8), child: Fragekarte(key: ValueKey('spaet-frage-$i'), frage: _z.fragen[i], gestellt: false, neu: _z.fragen[i].nach.isNotEmpty, onTap: () => zieh('frag', i))),
          ] else if (!raet)
            _wartet(context, gesagt: gesagt),
          const SizedBox(height: MMass.s16),
          if (q != null) ...[
            Gaestebuch(zimmer: _z, funde: t.funde),
            const SizedBox(height: MMass.s16),
            if (!raet) ...[
              Text(l.spaet_geschichte, style: _ueber(context)),
              const SizedBox(height: 6),
              Text(_z.raetsel, style: text),
              const SizedBox(height: MMass.s16),
            ],
            Text(l.spaet_bisher, style: _ueber(context)),
            const SizedBox(height: 4),
            for (final g in t.gefragt.reversed) _zeile(context, g, text, f),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _zeile(BuildContext context, ({int frage, int wer}) g, TextStyle text, MFarben f) {
    final q = _z.fragen[g.frage], breit = MRahmen.doppelseite(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: f.linie))),
      child: Row(
        children: [
          Container(
            width: breit ? 78 : 64,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(color: Antwortschild.farbe(q.antwort), borderRadius: BorderRadius.circular(6)),
            child: Text(Antwortschild.wort(L.of(context), q.antwort), style: text.copyWith(fontSize: text.fontSize! - 2, height: 1.1, fontWeight: FontWeight.w800, color: const Color(0xFFFFF6E0))),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(q.dazu == null ? q.text : '${q.text} ${q.dazu}', style: text.copyWith(fontSize: text.fontSize! - 1))),
        ],
      ),
    );
  }

  /// Wer schon geklingelt hat: Das sehen alle, denn ab jetzt ist Warten teuer.
  Widget _geklingelt(BuildContext context) {
    final l = L.of(context), t = tisch;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_rounded, size: 22, color: Color(0xFFFFD98A)),
          const SizedBox(width: 8),
          Expanded(child: Text(l.spaet_geklingelt(t.klingeln.length, [for (final i in t.klingeln.keys) t.leute[i].name].join(', ')), key: const ValueKey('spaet-geklingelt'), style: _text(context).copyWith(color: const Color(0xFFFFD98A)))),
        ],
      ),
    );
  }

  /// Was andere gerade tun, solange man selbst nichts zu tun hat, außer zu klingeln.
  Widget _wartet(BuildContext context, {required bool gesagt}) {
    final l = L.of(context), t = tisch, m = t.leute[t.dran], breit = MRahmen.doppelseite(context), text = _text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (gesagt)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(Icons.mark_email_read_rounded, size: 30, color: Color(0xFFFFD98A)),
                const SizedBox(width: 10),
                Expanded(child: Text(l.spaet_abgegeben, key: const ValueKey('spaet-abgegeben'), style: text.copyWith(fontWeight: FontWeight.w700))),
              ],
            ),
          ),
        if (t.phase == Spaetphase.letzte)
          Text(l.spaet_wartet, style: text)
        else
          Row(
            children: [
              Kopf(_platz(m), stiftVon(m.id), groesse: breit ? 60 : 44, name: false),
              const SizedBox(width: 10),
              Expanded(child: Text(l.spaet_fragt(m.name), style: text)),
            ],
          ),
      ],
    );
  }

  /// Die vier Erklärungen, wie allein am Pult für jedes Zimmer anders gemischt.
  Widget _erklaerungen(BuildContext context) {
    final f = MFarben.von(context), g = Gespraech(_z), text = _text(context);
    void waehle(int i) {
      Klang.instanz.spiele('rasten', laut: 0.6);
      setState(() => _wahl = i);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, i) in g.erklaerungen.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              button: true,
              selected: _wahl == i,
              label: g.erklaerung(i),
              excludeSemantics: true,
              onTap: () => waehle(i),
              child: MTipp(
                // Der Schlüssel verrät nur die Stelle, nicht, welche stimmt.
                key: ValueKey('spaet-erklaerung-$n'),
                onTap: () => waehle(i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(color: _wahl == i ? f.akzent : f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: _wahl == i ? f.akzentHell : f.linieStark, width: _wahl == i ? 2 : 1.2)),
                  child: Text(g.erklaerung(i), style: _wahl == i ? text.copyWith(color: f.akzentAuf, fontWeight: FontWeight.w700) : text),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _aufloesung(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich, g = Gespraech(_z), text = _text(context), schon = ich != null && t.bereit(ich);
    final falsche = [for (var i = 1; i <= _z.falsch.length; i++) if (t.tipps.containsValue(i)) i], stumme = [for (final i in t.anwesend) if (!t.tipps.containsKey(i)) i];
    return _seite(
      context,
      key: ValueKey('spaet-loesung-${t.runde}'),
      titel: l.hotel_so_wars,
      fertig: {for (final i in t.anwesend) if (t.bereit(i)) i},
      knoepfe: [
        if (ich != null) MKnopf(key: const ValueKey('spaet-weiter'), text: schon ? l.unruh_warte : (t.letztesZimmer ? l.ermittlung_weiter : l.spaet_naechstes), icon: Icons.arrow_forward_rounded, gross: true, onPressed: schon ? null : () => zieh('bereit')),
      ],
      child: schautHoch ? _blick(context) : Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _amTresen(context, _halle(context), Sprechzettel(text: _z.loesung, spitze: 0.41, gross: true)),
          const SizedBox(height: MMass.s16),
          _gruppe(context, 0, g.erklaerung(0), null),
          for (final i in falsche) _gruppe(context, i, g.erklaerung(i), _z.falsch[i - 1].antwort),
          if (stumme.isNotEmpty) ...[
            Text(l.spaet_ohne, style: text),
            const SizedBox(height: 6),
            _koepfe(context, stumme),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// Die Bühne erzählt, wie es war. Hier steht nur, was es einem selbst gebracht hat.
  Widget _blick(BuildContext context) => switch (_ich) {
    final i? => Handblick(ich: _platz(tisch.leute[i]), farbe: stiftVon(meineId), dazu: tisch.leute[i].dazu ?? 0, punkte: neben == null ? tisch.leute[i].punkte : null),
    null => const SizedBox.shrink(),
  };

  /// Eine Erklärung und alle, die an sie geglaubt haben.
  Widget _gruppe(BuildContext context, int i, String erklaerung, String? antwort) {
    final l = L.of(context), t = tisch, f = MFarben.von(context), gut = i == 0, text = _text(context), wer = [for (final e in t.tipps.entries) if (e.value == i) e.key];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 12),
      decoration: BoxDecoration(color: gut ? const Color(0xFF1C4A34) : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: gut ? const Color(0xFF9FE08A) : f.linieStark, width: gut ? 2 : 1.2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(gut ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 26, color: gut ? const Color(0xFF9FE08A) : const Color(0xFFE08A7A), semanticLabel: gut ? l.spaet_richtig : l.hotel_nein),
              const SizedBox(width: 10),
              Expanded(child: Text(erklaerung, style: text.copyWith(fontWeight: gut ? FontWeight.w700 : FontWeight.w400))),
            ],
          ),
          if (antwort != null) Padding(padding: const EdgeInsets.only(left: 36, top: 4), child: Text(antwort, style: text.copyWith(color: f.akzentHell, fontStyle: FontStyle.italic))),
          const SizedBox(height: 10),
          if (wer.isEmpty) Padding(padding: const EdgeInsets.only(left: 36), child: Text(l.spaet_niemand, style: text)) else _koepfe(context, wer),
        ],
      ),
    );
  }

  Widget _koepfe(BuildContext context, List<int> wer) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context), text = _text(context);
    return Wrap(
      spacing: 14,
      runSpacing: 10,
      children: [
        for (final i in wer)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Kopf(_platz(t.leute[i]), stiftVon(t.leute[i].id), groesse: breit ? 56 : 44, name: false),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.leute[i].name, style: text.copyWith(height: 1.15, fontWeight: FontWeight.w700)),
                  Text('+ ${l.kab_turnier_punkte(t.leute[i].dazu ?? 0)}', style: text.copyWith(height: 1.15, fontSize: text.fontSize! - 1.5)),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), text = _text(context), wissen = spitze(rang, (m) => m.richtige), fragen = spitze(rang, (m) => m.funde), gleichauf = rang.length > 1 && rang[0].punkte == rang[1].punkte;
    return _seite(
      context,
      key: const ValueKey('spaet-ende'),
      marke: l.hotel_titel,
      titel: gleichauf ? l.hotel_tee_ende : l.kab_turnier_sieg(rang.first.name),
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('spaet-nochmal'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: t.sitze.length < Gaestetisch.mindestens ? null : los),
          MKnopf(text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        MKnopf(key: const ValueKey('spaet-raus'), text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
        children: [
          LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final m in rang.take(3)) (lookVon(m.id), m.name)], breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s20),
          for (final (i, m) in rang.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                        for (final (wer, wofuer) in [(wissen, l.spaet_ehre_wissen), (fragen, l.spaet_ehre_fragen)])
                          if (wer.contains(i)) Text(wofuer, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l.kab_turnier_punkte(m.punkte), style: text),
                ],
              ),
            ),
          pokalzeile,
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}
