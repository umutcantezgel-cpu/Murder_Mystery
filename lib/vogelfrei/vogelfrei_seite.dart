import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../alibi/stuhlreihe.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/vorrat.dart';
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'brett.dart' show Elsterfigur;
import 'einzeln.dart';
import 'flucht.dart';
import 'runde_seite.dart';
import 'stand.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'winterbild.dart';

/// Die Dame mit dem schweren Koffer.
const federlein = LookDef(coat: '#3B3F5C', skin: '#EBCDB4', hair: '#D8D4D0', hat: 'bun', gender: 'w', outfit: 'dress', clothing: 'Schwarzweißes Kleid mit blauem Schal', feature: 'nach hinten gebunden, runde Brille');

/// „Vogelfrei“ (Route `/vogelfrei`): eine Elster gegen die Bahnpolizei auf der großen Europakarte, allein oder zu mehreren.
class VogelfreiSeite extends StatefulWidget {
  const VogelfreiSeite({super.key, required this.zurueck, this.tag, this.heute, this.vorrat, this.leute, this.saat});
  final String zurueck;

  /// Öffnet gleich das Brett dieses Tages.
  final DateTime? tag;

  /// So viele sind es heute (von der Abendkasse).
  final int? heute;

  /// Nur für Tests und Bilder.
  final Fluchtvorrat? vorrat;
  final Alibivorrat? leute;
  final int? saat;

  @override
  State<VogelfreiSeite> createState() => VogelfreiSeiteState();
}

enum VogelWo { anfang, abende, vor, frei, partie, morgen, gruppe, runde }

class VogelfreiSeiteState extends State<VogelfreiSeite> with Inhaltholer<VogelfreiSeite> {
  static const _spiel = RundenKapitel(id: RundenKapitel.vogelfrei, lauf: 'reihum', mitgenommen: {}, merker: {});

  Fluchtvorrat? _v;
  Alibivorrat? _gaeste;
  List<Stuhl> _stuehle = [];
  VogelWo _wo = VogelWo.anfang;
  Partie? partie;
  List<List<Object?>> _bisher = const [];
  int _lauf = 0;
  Reihumrunde? runde;
  bool _weiter = false;
  late final MetaStore _meta = context.read<MetaStore>();
  Vogelstand get _stand => _meta.vogelfrei;
  late bool _elster;
  late int _figuren, _schlau;
  late Rundenwahl _wahl;

  @override
  void initState() {
    super.initState();
    final st = _stand;
    _elster = st.seiteElster;
    _figuren = st.figuren;
    _schlau = st.schlau;
    _wahl = (elster: -1, vorteil: st.vorteil, notizbuch: st.notizbuch);
    if ((widget.vorrat, widget.leute) case (final v?, final a?)) {
      _anfang(v, a);
    } else {
      hole(() async {
        final (v, a) = await (Fluchtvorrat.laden(sprache.value), Alibivorrat.laden(sprache.value)).wait;
        if (mounted) setState(() => _anfang(v, a));
      });
    }
  }

  void _anfang(Fluchtvorrat v, Alibivorrat a) {
    _v = v;
    _gaeste = a;
    _stuehle = Stuhlreihe.zuletzt(a, _meta.alibi.leute, mindestens: Flucht.mindestens, hoechstens: Flucht.hoechstens, heute: widget.heute);
    if (widget.tag case final t?) {
      final p = Partie.fuerTag(t), offen = _stand.offen;
      _oeffne(p, offen?.$1.tag == p.tag ? offen!.$2 : const []);
    } else if ((widget.heute ?? 1) > 1) {
      _wo = VogelWo.gruppe;
    }
  }

  @override
  void dispose() {
    for (final p in _stuehle) {
      p.name.dispose();
    }
    _raeume();
    super.dispose();
  }

  void _raeume() {
    if (runde case final r?) unawaited(r.verlassen());
    runde = null;
  }

  // --- Wege ------------------------------------------------------------------------

  void _geh(VogelWo wo) => setState(() => _wo = wo);

  void _oeffne(Partie p, [List<List<Object?>> bisher = const []]) {
    partie = p;
    _bisher = bisher;
    _lauf++;
    _wo = p.art == Partieart.abend && bisher.isEmpty ? VogelWo.vor : VogelWo.partie;
  }

  /// Nur für Bilder: gleich zu dieser Partie.
  void zeige(Partie p, [List<List<Object?>> bisher = const []]) => setState(() {
    _oeffne(p, bisher);
    _wo = VogelWo.partie;
  });

  /// Nur für Bilder: gleich auf diese Seite.
  void geh(VogelWo wo, [int abend = 0]) => setState(() {
    if (wo == VogelWo.vor) partie = Partie.fuerAbend(_v!.abende[abend]);
    _wo = wo;
  });

  void _zurueck() {
    switch (_wo) {
      case VogelWo.anfang:
        context.go(widget.zurueck);
      case VogelWo.vor:
        _geh(VogelWo.abende);
      case VogelWo.partie:
        _geh(partie!.art == Partieart.abend ? VogelWo.abende : partie!.art == Partieart.frei ? VogelWo.frei : VogelWo.anfang);
      default:
        _geh(VogelWo.anfang);
    }
  }

  void _freiesBrett() {
    _stand.merkeWahl(elster: _elster, figuren: _figuren, schlau: _schlau);
    setState(() => _oeffne(Partie.frei(saat: math.Random(widget.saat).nextInt(1 << 30), elster: _elster, figuren: _figuren, schlau: _schlau)));
  }

  bool get _unterbrochen => (_meta.ermittlungsStand(rundenPlatz(_spiel.id))?['runde'] as Map?)?['lauf'] == _spiel.lauf;

  void _runde({bool weiter = false}) {
    MFokus.loslassen();
    final alibi = _meta.alibi, leute = weiter ? alibi.tischVon(_spiel.id) : Stuhlreihe.leute(_gaeste!, _stuehle);
    if (!weiter) {
      alibi.merkeTisch(leute, alibi.runden, alibi.arten, spiel: _spiel.id);
      _meta.merkeErmittlung(rundenPlatz(_spiel.id), null);
    }
    _weiter = weiter;
    Klang.instanz.spiele('blatt', laut: 0.7);
    setState(() {
      runde = Reihumrunde([for (final (i, (gast, name)) in leute.indexed) (id: 'platz$i', name: name, look: _gaeste!.leute[gast]!.look)], spiel: _spiel);
      _wo = VogelWo.runde;
    });
  }

  // --- Seiten -----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'vogelfrei',
    child: Sprechbaender(
      namen: const ['vogelfrei'],
      child: Builder(
        builder: (context) {
          if (_v == null) return wartebild(() => context.go(widget.zurueck));
          final seite = switch (_wo) {
            VogelWo.anfang => _start(context),
            VogelWo.abende => _abende(context),
            VogelWo.vor => _vor(context),
            VogelWo.frei => _frei(context),
            VogelWo.partie => _partie(context),
            VogelWo.morgen => _morgen(context),
            VogelWo.gruppe => _gruppe(context),
            VogelWo.runde => Vogeltisch(
              key: ObjectKey(runde),
              runde: runde!,
              vorrat: _v,
              start: _weiter ? null : _wahl,
              saat: widget.saat,
              onRaus: () => setState(() {
                _raeume();
                _wo = VogelWo.gruppe;
              }),
            ),
          };
          return _wo == VogelWo.runde ? seite : MZurueck(onZurueck: _zurueck, child: seite);
        },
      ),
    ),
  );

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);
  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);

  Widget _start(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().vogelfrei, heute = Nachtkalender.heute, tag = Nachtkalender.schreibe(heute), tagsterne = st.tag(tag), offen = st.offen;
    return Tischseite(
      key: const ValueKey('vogel-start-seite'),
      titel: l.vog_titel,
      text: l.vog_unter,
      onZu: _zurueck,
      knoepfe: [
        if (offen case (final p, final z)?)
          MKnopf(key: const ValueKey('vogel-weiter'), text: l.vog_weiter, icon: Icons.play_arrow_rounded, gross: true, onPressed: () => setState(() => _oeffne(p, z)))
        else
          if (st.abend < Vogelstand.abendzahl)
            MKnopf(key: const ValueKey('vogel-abend'), text: st.abend == 0 ? l.vog_erster_abend : l.vog_naechster_abend, icon: Icons.ac_unit_rounded, gross: true, onPressed: () => setState(() => _oeffne(Partie.fuerAbend(_v!.abende[st.abend]))))
          else if (tagsterne == null)
            MKnopf(key: const ValueKey('vogel-heute'), text: l.vog_tag, icon: Icons.today_rounded, gross: true, onPressed: () => setState(() => _oeffne(Partie.fuerTag(heute))))
          else
            MKnopf(key: const ValueKey('vogel-frei-start'), text: l.vog_frei, icon: Icons.casino_rounded, gross: true, onPressed: () => _geh(VogelWo.frei)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wartesaal(vogel: !st.ende, koffer: !st.ende),
          const SizedBox(height: MMass.s20),
          _Tuer(schluessel: 'vogel-abende', icon: Icons.ac_unit_rounded, titel: l.vog_abende, text: l.vog_abende_text(st.abend, Vogelstand.abendzahl), onTap: () => _geh(VogelWo.abende), sterne: null),
          _Tuer(
            schluessel: 'vogel-tag',
            icon: Icons.today_rounded,
            titel: l.vog_tag,
            text: tagsterne == null ? (Partie.fuerTag(heute).elster ? l.vog_tag_elster : l.vog_tag_polizei) : l.vog_tag_fertig,
            sterne: tagsterne,
            onTap: () => setState(() => _oeffne(Partie.fuerTag(heute), offen?.$1.tag == tag ? offen!.$2 : const [])),
          ),
          _Tuer(schluessel: 'vogel-frei', icon: Icons.casino_rounded, titel: l.vog_frei, text: l.vog_frei_text, onTap: () => _geh(VogelWo.frei), sterne: null),
          _Tuer(schluessel: 'vogel-gruppe', icon: Icons.groups_rounded, titel: l.vog_gruppe, text: l.vog_gruppe_text, onTap: () => _geh(VogelWo.gruppe), sterne: null),
          const SizedBox(height: MMass.s16),
          Schritte([l.vog_1, l.vog_2, l.vog_3]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _abende(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().vogelfrei;
    return Tischseite(
      key: const ValueKey('vogel-abende-seite'),
      marke: l.vog_titel,
      titel: l.vog_abende,
      text: l.vog_abende_unter,
      onZu: _zurueck,
      knoepfe: [
        if (st.abend < Vogelstand.abendzahl) MKnopf(key: const ValueKey('vogel-abend'), text: st.abend == 0 ? l.vog_erster_abend : l.vog_naechster_abend, icon: Icons.ac_unit_rounded, gross: true, onPressed: () => setState(() => _oeffne(Partie.fuerAbend(_v!.abende[st.abend])))),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final a in _v!.abende)
            _Tuer(
              schluessel: 'vogel-abend-${a.nr}',
              icon: a.nr > st.abend ? Icons.lock_rounded : (a.elster ? null : Icons.local_police_rounded),
              titel: a.nr > st.abend ? l.vog_abend_nr(a.nr + 1) : '${a.nr + 1}. ${a.titel}',
              text: a.nr > st.abend ? l.vog_abend_zu : (a.elster ? l.vog_du_elster(a.wer) : l.vog_du_polizei(a.wer)),
              sterne: a.nr < st.abend ? st.sterneFuer(a.nr) : null,
              onTap: a.nr > st.abend ? null : () => setState(() => _oeffne(Partie.fuerAbend(a))),
            ),
          if (st.ende) _Tuer(schluessel: 'vogel-morgen', icon: Icons.wb_twilight_rounded, titel: _v!.morgen.titel, text: l.vog_nachlesen, onTap: () => _geh(VogelWo.morgen), sterne: null),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _vor(BuildContext context) {
    final l = L.of(context), a = _v!.abende[partie!.abend], f = _v!.figuren.where((x) => x.name == a.wer).firstOrNull, g = MRahmen.doppelseite(context) ? 92.0 : 66.0;
    return Tischseite(
      key: ValueKey('vogel-vor-${a.nr}'),
      marke: l.vog_abend_nr(a.nr + 1),
      titel: a.titel,
      onZu: _zurueck,
      knoepfe: [
        MKnopf(
          key: const ValueKey('vogel-ans-brett'),
          text: l.vog_ans_brett,
          icon: Icons.map_rounded,
          gross: true,
          onPressed: () {
            Klang.instanz.spiele('karte', laut: 0.6);
            _geh(VogelWo.partie);
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Wartesaal(hoehe: 0.46),
          const SizedBox(height: MMass.s16),
          Durchsage(zeilen: [(null, a.vor)], ruhe: const Duration(minutes: 5), child: Blatt(child: Text(a.vor, style: papierschrift(context)))),
          const SizedBox(height: MMass.s16),
          Row(
            children: [
              if (f != null || a.wer.contains('Feder') || a.wer.contains('Feather')) ...[AlsBild(child: Portrait(look: f?.look ?? federlein, size: g, circle: true, stimmung: PortraitStimmung.freundlich)), const SizedBox(width: 14)] else ...[Icon(Icons.groups_rounded, size: g * 0.8, color: MFarben.von(context).akzent), const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(a.wer, style: _ueber(context)), Text(a.elster ? l.vog_seite_elster(a.plan.beute, a.plan.naechte) : l.vog_seite_polizei(a.plan.figuren.length, a.plan.beute), style: _text(context))],
                ),
              ),
            ],
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _frei(BuildContext context) {
    final l = L.of(context);
    Widget reihe(String titel, List<Widget> kinder) => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(titel, style: _ueber(context)), const SizedBox(height: MMass.s8), Wrap(spacing: 8, runSpacing: 8, children: kinder)]),
    );
    return Tischseite(
      key: const ValueKey('vogel-frei-seite'),
      marke: l.vog_titel,
      titel: l.vog_frei,
      text: l.vog_frei_text,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('vogel-frei-los'), text: l.vog_ans_brett, icon: Icons.map_rounded, gross: true, onPressed: _freiesBrett)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          reihe(l.vog_deine_seite, [
            Tippmarke(key: const ValueKey('vogel-seite-polizei'), text: l.vog_polizei, icon: Icons.local_police_rounded, aktiv: !_elster, onTap: () => setState(() => _elster = false)),
            Tippmarke(key: const ValueKey('vogel-seite-elster'), text: l.vog_elster, bild: const AlsBild(feinheit: 2, child: Elsterfigur(groesse: 30)), aktiv: _elster, onTap: () => setState(() => _elster = true)),
          ]),
          reihe(l.vog_wie_viele, [for (final n in const [3, 4, 5]) Tippmarke(key: ValueKey('vogel-zahl-$n'), text: '$n', icon: Icons.person_pin_circle_rounded, aktiv: _figuren == n, onTap: () => setState(() => _figuren = n))]),
          reihe(l.vog_wie_schlau, [for (final (i, t) in [l.vog_schlau_0, l.vog_schlau_1, l.vog_schlau_2, l.vog_schlau_3].indexed) Tippmarke(key: ValueKey('vogel-schlau-$i'), text: t, aktiv: _schlau == i, onTap: () => setState(() => _schlau = i))]),
        ],
      ),
    );
  }

  Widget _gruppe(BuildContext context) {
    final l = L.of(context);
    return Tischseite(
      key: const ValueKey('vogel-gruppe-seite'),
      marke: l.vog_titel,
      titel: l.vog_gruppe,
      text: l.vog_gruppe_unter,
      onZu: _zurueck,
      knoepfe: [
        if (_unterbrochen) MKnopf(key: const ValueKey('reihum-weiterspielen'), text: l.reihum_weiter, icon: Icons.play_arrow_rounded, art: MKnopfArt.zweit, onPressed: () => _runde(weiter: true)),
        MKnopf(key: const ValueKey('vogel-start'), text: l.vog_hin, icon: Icons.map_rounded, gross: true, onPressed: _runde),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MKnopf(key: const ValueKey('vogel-jeder'), text: l.alibi_jeder, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: () => context.go(Routes.vogelfreiTreffen)),
          const SizedBox(height: MMass.s20),
          Text(l.reihum_titel, style: _ueber(context)),
          const SizedBox(height: MMass.s4),
          Text(l.vog_ein_text, style: _text(context)),
          const SizedBox(height: MMass.s12),
          Stuhlreihe(stuehle: _stuehle, vorrat: _gaeste!, mindestens: Flucht.mindestens, hoechstens: Flucht.hoechstens, onNeu: () => setState(() => _wahl = (elster: _wahl.elster < _stuehle.length ? _wahl.elster : -1, vorteil: _wahl.vorteil, notizbuch: _wahl.notizbuch))),
          const SizedBox(height: MMass.s20),
          ListenableBuilder(
            listenable: Listenable.merge([for (final p in _stuehle) p.name]),
            builder: (context, _) => Rundenoptionen(leute: [for (final (_, name) in Stuhlreihe.leute(_gaeste!, _stuehle)) name], wahl: _wahl, onWahl: (w) => setState(() => _wahl = w)),
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _partie(BuildContext context) {
    final l = L.of(context), p = partie!, a = p.art == Partieart.abend ? _v!.abende[p.abend] : null;
    return Einzelpartie(
      key: ValueKey('partie-$_lauf'),
      vorrat: _v!,
      partie: p,
      bisher: _bisher,
      gegenueber: a?.wer ?? (p.elster ? l.vog_polizei : l.vog_elster),
      onZu: _zurueck,
      onZug: (zuege) => _stand.merkeLauf(p, zuege),
      onEnde: (t, sterne) => _stand.merke(p, sterne),
      nachwort: (t) => a == null ? null : (t.sterneFuer(elster: p.elster) > 0 ? a.gut : a.schlecht),
      knoepfe: (context, t) => [
        if (p.art == Partieart.tag)
          Builder(
            builder: (knopf) => MKnopf(
              key: const ValueKey('vogel-verschicken'),
              text: l.vog_verschicken,
              art: MKnopfArt.zweit,
              icon: Icons.ios_share_rounded,
              onPressed: () {
                final sterne = t.sterneFuer(elster: p.elster), tag = DateTime.parse(p.tag!);
                unawaited(gibWeiter(knopf, '${l.vog_teilen(DateFormat.MMMMd(sprache.value).format(tag), p.elster ? l.vog_elster : l.vog_polizei, [for (var i = 0; i < 3; i++) i < sterne ? '★' : '☆'].join(), t.nacht)}\n${spielAdresse('/vogelfrei?tag=${p.tag}')}', betreff: l.vog_titel));
              },
            ),
          ),
        MKnopf(
          key: const ValueKey('vogel-nochmal'),
          text: p.art == Partieart.frei ? l.vog_neues_brett : l.vog_nochmal,
          art: MKnopfArt.zweit,
          icon: Icons.replay_rounded,
          onPressed: () => p.art == Partieart.frei
              ? _freiesBrett()
              : setState(() {
                  _oeffne(p);
                  _wo = VogelWo.partie;
                }),
        ),
        if (a != null)
          MKnopf(
            key: const ValueKey('vogel-naechster'),
            text: l.abend_weiter,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => a.nr + 1 < Vogelstand.abendzahl ? setState(() => _oeffne(Partie.fuerAbend(_v!.abende[a.nr + 1]))) : _geh(VogelWo.morgen),
          )
        else
          MKnopf(key: const ValueKey('vogel-fertig-zurueck'), text: l.abend_weiter, icon: Icons.arrow_forward_rounded, onPressed: _zurueck),
      ],
    );
  }

  Widget _morgen(BuildContext context) {
    final l = L.of(context), m = _v!.morgen;
    if (!_stand.ende) scheduleMicrotask(() => _stand.merkeEnde());
    return Tischseite(
      key: const ValueKey('vogel-morgen-seite'),
      marke: l.vog_titel,
      titel: m.titel,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('vogel-morgen-zu'), text: l.abend_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => _geh(VogelWo.anfang))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Wartesaal(vogel: false, koffer: false),
          const SizedBox(height: MMass.s16),
          Durchsage(
            zeilen: [for (final t in m.text) (null, t)],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final t in m.text) Padding(padding: const EdgeInsets.only(bottom: 12), child: Blatt(child: Text(t, style: papierschrift(context))))],
            ),
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Eine Zeile, die irgendwohin führt.
class _Tuer extends StatelessWidget {
  const _Tuer({required this.schluessel, required this.icon, required this.titel, required this.text, required this.onTap, required this.sterne});
  final String schluessel, titel, text;

  /// Ohne Zeichen steht hier die Elster.
  final IconData? icon;
  final VoidCallback? onTap;
  final int? sterne;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), zu = onTap == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        enabled: !zu,
        child: MTipp(
          key: ValueKey(schluessel),
          onTap: onTap,
          child: Opacity(
            opacity: zu ? 0.55 : 1,
            child: Container(
              padding: EdgeInsets.fromLTRB(14, breit ? 12 : 10, 12, breit ? 13 : 11),
              decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(6), border: Border.all(color: f.akzent.withValues(alpha: 0.55), width: 1.6)),
              child: Row(
                children: [
                  Container(width: 46, height: 46, decoration: BoxDecoration(color: f.akzent, shape: BoxShape.circle), alignment: Alignment.center, child: icon == null ? const AlsBild(feinheit: 2, child: Elsterfigur(groesse: 40)) : Icon(icon, color: f.akzentAuf, size: 27)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 24 : 20, height: 1.15)), Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25))],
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
