import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';

import '../alibi/stuhlreihe.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/vorrat.dart';
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' hide Gast;
import '../passagiere/teile.dart' show Blatt, papierschrift;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stammrunde/melden.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'ablaeufe.dart';
import 'aufgabe.dart';
import 'bilder.dart';
import 'buehne.dart';
import 'dienst.dart';
import 'klaenge.dart';
import 'pinsel.dart';
import 'spielwerk.dart';
import 'stand.dart';
import 'vorrat.dart';
import 'werk.dart';
import 'zeugnis.dart';

enum ButlerWo { anfang, abende, vor, dienst, nach, schluss, uebung, reihum, duell, runde, ehrung }

/// „Der Butler war’s!“ (Route `/butler`): winzige Aufgaben im Sekundentakt, allein, reihum oder im Duell.
class ButlerSeite extends StatefulWidget {
  const ButlerSeite({super.key, required this.zurueck, this.tag, this.heute, this.duell = false, this.vorrat, this.leute, this.saat});
  final String zurueck;

  /// Öffnet gleich den Dienst dieses Tages.
  final DateTime? tag;

  /// So viele sind es heute (von der Abendkasse).
  final int? heute;
  final bool duell;

  /// Nur für Tests und Bilder.
  final Butlervorrat? vorrat;
  final Alibivorrat? leute;
  final int? saat;

  @override
  State<ButlerSeite> createState() => ButlerSeiteState();
}

class ButlerSeiteState extends State<ButlerSeite> with Inhaltholer<ButlerSeite> {
  Butlervorrat? _v;
  Alibivorrat? _gaeste;
  List<Stuhl> _stuehle = [], _zwei = [];
  ButlerWo _wo = ButlerWo.anfang;
  late final _z = math.Random(widget.saat);
  late final MetaStore _meta = context.read<MetaStore>();
  Butlerstand get _stand => _meta.butler;

  /// Der Abend, um den es gerade geht.
  int _abend = 0;
  Dienst? dienst;
  bool _rekord = false;
  Spielwerk? werk;
  Ablauf? _gruppe;
  List<(String gast, String name)> _spieler = const [];

  @override
  void initState() {
    super.initState();
    if ((widget.vorrat, widget.leute) case (final v?, final a?)) {
      _anfang(v, a);
    } else {
      hole(() async {
        final (v, a) = await (Butlervorrat.laden(sprache.value), Alibivorrat.laden(sprache.value)).wait;
        if (mounted) setState(() => _anfang(v, a));
      });
    }
  }

  void _anfang(Butlervorrat v, Alibivorrat a) {
    _v = v;
    _gaeste = a;
    final gemerkt = _meta.alibi.leute;
    _stuehle = Stuhlreihe.zuletzt(a, gemerkt, mindestens: 2, hoechstens: 8, heute: widget.heute);
    _zwei = Stuhlreihe.zuletzt(a, gemerkt, mindestens: 2, hoechstens: 2, heute: 2);
    if (widget.tag != null) {
      _wo = ButlerWo.vor;
    } else if (widget.duell) {
      _wo = ButlerWo.duell;
    } else if ((widget.heute ?? 1) > 1) {
      _wo = ButlerWo.reihum;
    }
    _tagesdienst = widget.tag;
  }

  /// Auf der Seite davor geht es um diesen Tag, sonst um [_abend].
  DateTime? _tagesdienst;

  @override
  void dispose() {
    for (final p in [..._stuehle, ..._zwei]) {
      p.name.dispose();
    }
    super.dispose();
  }

  // --- Wege ------------------------------------------------------------------------

  void _geh(ButlerWo wo) => setState(() => _wo = wo);

  /// Nur für Bilder: gleich auf diese Seite.
  void geh(ButlerWo wo, {int abend = 0, Dienst? mit, Ablauf? gruppe, List<(String, String)>? spieler}) => setState(() {
    _wo = wo;
    _abend = abend;
    dienst = mit ?? dienst;
    _gruppe = gruppe ?? _gruppe;
    _spieler = spieler ?? _spieler;
  });

  void _zurueck() => switch (_wo) {
    ButlerWo.anfang => context.go(widget.zurueck),
    ButlerWo.vor when _tagesdienst == null => _geh(ButlerWo.abende),
    ButlerWo.nach when dienst!.plan.art == Dienstart.uebung => _geh(ButlerWo.uebung),
    ButlerWo.nach when dienst!.plan.art == Dienstart.abend => _geh(ButlerWo.abende),
    ButlerWo.ehrung => _geh(_gruppe is Duelllauf ? ButlerWo.duell : ButlerWo.reihum),
    _ => _geh(ButlerWo.anfang),
  };

  void _zumAbend(int nr) => setState(() {
    _tagesdienst = null;
    _abend = nr;
    _wo = ButlerWo.vor;
  });

  void _beginne(Dienstplan plan) {
    final d = Dienst(plan), st = _stand;
    setState(() {
      dienst = d;
      _gruppe = null;
      werk = Spielwerk(Dienstlauf(d, _v!, L.of(context), kennt: (id) => st.konnte(id) > 0), gemaechlich: st.gemaechlich);
      _wo = ButlerWo.dienst;
    });
  }

  int get _neueSaat => _z.nextInt(1 << 30);

  void _dienstZuEnde() {
    final d = dienst!;
    _rekord = d.plan.art == Dienstart.ohneende && d.geschafft > _stand.rekord;
    _stand.merke(d);
    Klang.instanz.spiele(d.sterne > 0 || _rekord ? 'bunt_applaus' : 'eigen_seufzt', laut: 0.7);
    setState(() {
      werk = null;
      _wo = ButlerWo.nach;
    });
  }

  void _abgebrochen() {
    setState(() {
      werk = null;
      final d = _gruppe == null ? dienst : null;
      _wo = _wo == ButlerWo.runde
          ? (_gruppe is Duelllauf ? ButlerWo.duell : ButlerWo.reihum)
          : switch (d?.plan.art) { Dienstart.uebung => ButlerWo.uebung, Dienstart.abend => ButlerWo.abende, _ => ButlerWo.anfang };
    });
  }

  void _spieleGruppe({required bool duell}) {
    MFokus.loslassen();
    final leute = Stuhlreihe.leute(_gaeste!, duell ? _zwei : _stuehle), namen = [for (final (_, n) in leute) n], l = L.of(context);
    // Zwei Namen vom Duell sollen die große Runde nicht vergessen lassen.
    if (!duell) _meta.alibi.merkeTisch(leute, _meta.alibi.runden, _meta.alibi.arten, spiel: 'butler');
    final Ablauf a = duell ? Duelllauf(namen, _v!, l, _neueSaat) : Reihumlauf(namen, _v!, l, _neueSaat);
    setState(() {
      _spieler = leute;
      _gruppe = a;
      werk = Spielwerk(a, gemaechlich: _stand.gemaechlich);
      _wo = ButlerWo.runde;
    });
  }

  void _gruppeZuEnde() {
    final a = _gruppe!;
    final (sieger, ergebnis) = switch (a) { final Duelllauf d => (d.sieger, d.ergebnis), final Reihumlauf r => (r.sieger, r.ergebnis), _ => (0, const <(String, bool)>[]) };
    _stand.merkeRunde(ergebnis);
    meldeRunde(_meta, spiel: 'butler', leute: [for (final (g, n) in _spieler) (name: n, look: _gaeste!.leute[g]!.look)], sieger: [sieger]);
    Klang.instanz.spiele('bunt_jubel', laut: 0.7);
    setState(() {
      werk = null;
      _wo = ButlerWo.ehrung;
    });
  }

  // --- Seiten -----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'butler',
    child: Sprechbaender(
      namen: const ['butler'],
      child: Builder(
        builder: (context) {
          if (_v == null) return wartebild(() => context.go(widget.zurueck));
          if (_wo == ButlerWo.dienst || _wo == ButlerWo.runde) return _buehne(context);
          return MZurueck(
            onZurueck: _zurueck,
            child: switch (_wo) {
              ButlerWo.abende => _abende(context),
              ButlerWo.vor => _vor(context),
              ButlerWo.nach => _nach(context),
              ButlerWo.schluss => _schluss(context),
              ButlerWo.uebung => _uebung(context),
              ButlerWo.reihum => _leute(context, duell: false),
              ButlerWo.duell => _leute(context, duell: true),
              ButlerWo.ehrung => _ehrung(context),
              _ => _start(context),
            },
          );
        },
      ),
    ),
  );

  Widget _buehne(BuildContext context) {
    final gruppe = _wo == ButlerWo.runde, l = L.of(context);
    return Dienstton(
      werk: werk!,
      child: Butlerbuehne(
        key: ObjectKey(werk),
        werk: werk!,
        onEnde: gruppe ? _gruppeZuEnde : _dienstZuEnde,
        onRaus: _abgebrochen,
        duellbrett: switch (_gruppe) {
          final Duelllauf d when gruppe => (c, ganz, ich, brett) => maleDuellbrett(
            c,
            ganz,
            punkte: d.punkte,
            zuletzt: d.zuletzt,
            namen: d.namen,
            ich: ich,
            ziel: Duelllauf.ziel,
            satz: switch (d.zuletzt) { null => '', final z when z[0] == z[1] && z[0] > 0 => l.but_beide, final z => [l.but_du_nicht, l.but_du_auch, l.but_du_schneller][z[ich]] },
            zimmername: brett.satz,
            t: brett.t,
          ),
          _ => null,
        },
      ),
    );
  }

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);
  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);

  Widget _start(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().butler, heute = Nachtkalender.heute, tagsterne = st.tag(Nachtkalender.schreibe(heute));
    void zumTag() => setState(() {
      _tagesdienst = heute;
      _wo = ButlerWo.vor;
    });
    return Tischseite(
      key: const ValueKey('butler-start-seite'),
      titel: l.but_titel,
      text: l.but_unter,
      onZu: _zurueck,
      knoepfe: [
        if (st.abend < Butlerstand.abendzahl)
          MKnopf(key: const ValueKey('butler-abend'), text: st.abend == 0 ? l.but_erster : l.but_naechster, icon: Icons.notifications_active_rounded, gross: true, onPressed: () => _zumAbend(st.abend))
        else if (tagsterne == null)
          MKnopf(key: const ValueKey('butler-heute'), text: l.but_tag, icon: Icons.today_rounded, gross: true, onPressed: zumTag)
        else
          MKnopf(key: const ValueKey('butler-weiter-dienen'), text: l.but_ohneende, icon: Icons.all_inclusive_rounded, gross: true, onPressed: () => _beginne(Dienstplan.ohneEnde(_neueSaat))),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Butlerbild(malt: st.ende ? (c, r) => maleSims(c, r, 11) : maleEmpfang, hoehe: st.ende ? 150 : 210, beschreibung: l.but_titel),
          const SizedBox(height: MMass.s20),
          _Tuer(schluessel: 'butler-abende', icon: Icons.notifications_active_rounded, titel: l.but_abende, text: l.but_abende_text(st.abend, Butlerstand.abendzahl), onTap: () => _geh(ButlerWo.abende)),
          _Tuer(schluessel: 'butler-tag', icon: Icons.today_rounded, titel: l.but_tag, text: tagsterne == null ? l.but_tag_text : l.but_tag_fertig, sterne: tagsterne, onTap: zumTag),
          _Tuer(schluessel: 'butler-ohneende', icon: Icons.all_inclusive_rounded, titel: l.but_ohneende, text: st.rekord == 0 ? l.but_ohneende_text : l.but_ohneende_rekord(st.rekord), onTap: () => _beginne(Dienstplan.ohneEnde(_neueSaat))),
          _Tuer(schluessel: 'butler-empfang', icon: Icons.phonelink_ring_rounded, titel: l.emp_titel, text: l.emp_unter, onTap: () => context.go(Routes.butlerTreffen)),
          _Tuer(schluessel: 'butler-reihum', icon: Icons.groups_rounded, titel: l.but_reihum, text: l.but_reihum_text, onTap: () => _geh(ButlerWo.reihum)),
          _Tuer(schluessel: 'butler-duell', icon: Icons.sports_mma_rounded, titel: l.but_duell, text: l.but_duell_text, onTap: () => _geh(ButlerWo.duell)),
          _Tuer(schluessel: 'butler-uebung', icon: Icons.fitness_center_rounded, titel: l.but_uebung, text: l.but_uebung_text(st.gekonnt, kleine.length), onTap: () => _geh(ButlerWo.uebung)),
          _gemaechlich(context, st),
          const SizedBox(height: MMass.s16),
          Schritte([l.but_1, l.but_2, l.but_3]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// Für alle, denen fünf Sekunden zu kurz sind.
  Widget _gemaechlich(BuildContext context, Butlerstand st) {
    final l = L.of(context), f = MFarben.von(context), an = st.gemaechlich;
    return Semantics(
      toggled: an,
      button: true,
      label: '${l.but_gemaechlich}. ${l.but_gemaechlich_text}',
      excludeSemantics: true,
      onTap: () => _stand.merkeGemaechlich(!an),
      child: MTipp(
        key: const ValueKey('butler-gemaechlich'),
        onTap: () => _stand.merkeGemaechlich(!an),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(an ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 30, color: f.akzent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(l.but_gemaechlich, style: _text(context).copyWith(fontWeight: FontWeight.w700)), Text(l.but_gemaechlich_text, style: _text(context).copyWith(fontSize: _text(context).fontSize! - 2))],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _abende(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().butler;
    return Tischseite(
      key: const ValueKey('butler-abende-seite'),
      marke: l.but_titel,
      titel: l.but_abende,
      text: l.but_abende_unter,
      onZu: _zurueck,
      knoepfe: [
        if (st.abend < Butlerstand.abendzahl)
          MKnopf(key: const ValueKey('butler-abend'), text: st.abend == 0 ? l.but_erster : l.but_naechster, icon: Icons.notifications_active_rounded, gross: true, onPressed: () => _zumAbend(st.abend))
        else
          MKnopf(key: const ValueKey('butler-schluss'), text: l.but_schluss, icon: Icons.auto_stories_rounded, gross: true, onPressed: () => _geh(ButlerWo.schluss)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Butlerbild(malt: (c, r) => maleSims(c, r, math.max(0, st.abend - 1)), hoehe: 130, beschreibung: l.but_abende_unter),
          const SizedBox(height: MMass.s16),
          for (final a in _v!.abende)
            _Tuer(
              schluessel: 'butler-abend-${a.nr}',
              icon: a.nr > st.abend ? Icons.lock_rounded : null,
              gast: a.wirt,
              titel: a.nr > st.abend ? l.but_abend_nr(a.nr + 1) : '${a.nr + 1}. ${a.titel}',
              text: a.nr > st.abend ? l.but_abend_zu : a.wer,
              sterne: a.nr < st.abend ? st.sterneFuer(a.nr) : null,
              onTap: a.nr > st.abend ? null : () => _zumAbend(a.nr),
            ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _vor(BuildContext context) {
    final l = L.of(context), tag = _tagesdienst;
    if (tag != null) {
      final p = Dienstplan.fuerTag(tag), v = _v!;
      return Tischseite(
        key: const ValueKey('butler-tag-seite'),
        marke: l.but_titel,
        titel: l.but_tag,
        text: DateFormat.MMMMEEEEd(sprache.value).format(tag),
        onZu: _zurueck,
        knoepfe: [MKnopf(key: const ValueKey('butler-los'), text: l.but_an_die_glocken, icon: Icons.notifications_active_rounded, gross: true, onPressed: () => _beginne(p))],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Butlerbild(malt: (c, r) => maleWirt(c, r, gaeste[p.saat % gaeste.length], p.saat), beschreibung: v.leute[p.saat % gaeste.length]),
            const SizedBox(height: MMass.s16),
            Text(v.leute[p.saat % gaeste.length], style: _ueber(context)),
            const SizedBox(height: MMass.s8),
            Blatt(child: Text(l.but_tag_schein, style: papierschrift(context))),
            const SizedBox(height: MMass.s24),
          ],
        ),
      );
    }
    final a = _v!.abende[_abend], hilfe = _stand.versuche >= 2 && _stand.abend == _abend;
    return Tischseite(
      key: ValueKey('butler-vor-$_abend'),
      marke: l.but_abend_nr(_abend + 1),
      titel: a.titel,
      onZu: _zurueck,
      knoepfe: [
        if (hilfe) _hilfe(l),
        MKnopf(key: const ValueKey('butler-los'), text: l.but_an_die_glocken, icon: Icons.notifications_active_rounded, gross: true, onPressed: () => _beginne(Dienstplan.fuerAbend(a, _stand.versuche))),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Butlerbild(malt: (c, r) => maleWirt(c, r, a.wirt, a.nr), beschreibung: a.wer),
          const SizedBox(height: MMass.s12),
          Text(a.wer, style: _ueber(context)),
          const SizedBox(height: MMass.s8),
          Durchsage(zeilen: [(null, a.vor)], ruhe: const Duration(minutes: 10), child: Blatt(child: Text(a.vor, style: papierschrift(context)))),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _hilfe(L l) => MKnopf(
    key: const ValueKey('butler-hilfe'),
    text: l.but_hilfe,
    art: MKnopfArt.zweit,
    icon: Icons.cleaning_services_rounded,
    onPressed: () {
      _stand.ueberspringe(_abend);
      Klang.instanz.spiele('gang_socke');
      _weiterNach(_abend);
    },
  );

  void _weiterNach(int nr) => nr + 1 < Butlerstand.abendzahl ? _zumAbend(nr + 1) : _geh(ButlerWo.schluss);

  Widget _nach(BuildContext context) {
    final l = L.of(context), d = dienst!, p = d.plan, v = _v!, a = p.art == Dienstart.abend ? v.abende[p.abend] : null, gut = d.sterne > 0;
    final marke = switch (p.art) {
      Dienstart.abend => a!.titel,
      Dienstart.tag => '${l.but_tag}, ${DateFormat.MMMMd(sprache.value).format(DateTime.parse(p.tag!))}',
      Dienstart.ohneende => l.but_ohneende,
      Dienstart.uebung => l.but_uebung,
    };
    final zeugnis = Zeugnisangaben.fuer(d, v, marke: marke);
    void nochmal() => _beginne(switch (p.art) { Dienstart.ohneende => Dienstplan.ohneEnde(_neueSaat), Dienstart.uebung => Dienstplan.uebung(p.aufgaben!.single, _neueSaat), Dienstart.abend => Dienstplan.fuerAbend(a!, _stand.versuche), Dienstart.tag => p });
    return Tischseite(
      key: const ValueKey('butler-nach-seite'),
      marke: marke,
      titel: _rekord ? l.but_rekord_neu : l.but_geschafft(d.geschafft),
      text: _rekord ? l.but_geschafft(d.geschafft) : (d.endlos ? null : l.but_flecken(d.flecken)),
      onZu: _zurueck,
      knoepfe: [
        if (p.art == Dienstart.tag)
          Builder(
            builder: (knopf) => MKnopf(
              key: const ValueKey('butler-tag-teilen'),
              text: l.vog_verschicken,
              art: MKnopfArt.zweit,
              icon: Icons.ios_share_rounded,
              onPressed: () => unawaited(gibWeiter(knopf, '${l.but_teilen_tag(DateFormat.MMMMd(sprache.value).format(DateTime.parse(p.tag!)), [for (final (_, gut) in d.ergebnis) gut ? '●' : '○'].join())}\n${spielAdresse('/butler?tag=${p.tag}')}', betreff: l.but_titel)),
            ),
          ),
        if (a != null && !gut && _stand.versuche >= 2 && _stand.abend == a.nr) _hilfe(l),
        MKnopf(key: const ValueKey('butler-nochmal'), text: l.but_nochmal, icon: Icons.replay_rounded, gross: !gut || a == null, art: gut && a != null ? MKnopfArt.zweit : MKnopfArt.haupt, onPressed: nochmal),
        if (a != null && gut) MKnopf(key: const ValueKey('butler-naechster'), text: l.but_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => _weiterNach(a.nr)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (a != null) ...[
            Butlerbild(malt: (c, r) => maleAnklage(c, r, a.wirt, a.nr, gut: gut), beschreibung: gut ? a.gut : a.schlecht),
            const SizedBox(height: MMass.s12),
            // Erst der Beifall, dann die Geschichte.
            Durchsage(
              zeilen: [(null, gut ? a.gut : a.schlecht)],
              nach: const Duration(milliseconds: 1400),
              ruhe: const Duration(minutes: 3),
              child: Blatt(child: Text(gut ? a.gut : a.schlecht, style: papierschrift(context))),
            ),
            const SizedBox(height: MMass.s12),
            if (gut && a.ding.isNotEmpty)
              Row(
                children: [
                  SizedBox(width: 62, height: 56, child: CustomPaint(painter: _Fundbild(a.nr))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.but_vermisst(a.ding), style: _text(context).copyWith(fontWeight: FontWeight.w700))),
                ],
              ),
            const SizedBox(height: MMass.s12),
          ],
          if (!d.endlos) Center(child: Sterne(d.sterne, groesse: 38)),
          const SizedBox(height: MMass.s16),
          Center(child: LayoutBuilder(builder: (context, box) => Zeugniskarte(zeugnis, breite: math.min(box.maxWidth, MRahmen.doppelseite(context) ? 380 : 330)))),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _schluss(BuildContext context) {
    final l = L.of(context), s = _v!.schluss;
    if (!_stand.ende) scheduleMicrotask(() => _stand.merkeEnde());
    return Tischseite(
      key: const ValueKey('butler-schluss-seite'),
      marke: _v!.abende.last.titel,
      titel: s.titel,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('butler-schluss-zu'), text: l.but_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => _geh(ButlerWo.anfang))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Butlerbild(malt: maleSchluss, hoehe: 230, beschreibung: s.titel),
          const SizedBox(height: MMass.s16),
          Durchsage(
            zeilen: [for (final t in s.text) (null, t)],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final t in s.text) Padding(padding: const EdgeInsets.only(bottom: 12), child: Blatt(child: Text(t, style: papierschrift(context))))],
            ),
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _uebung(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().butler, breit = MRahmen.doppelseite(context);
    return Tischseite(
      key: const ValueKey('butler-uebung-seite'),
      marke: l.but_titel,
      titel: l.but_uebung,
      text: l.but_uebung_unter,
      onZu: _zurueck,
      knoepfe: const [],
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s24),
        child: LayoutBuilder(
          builder: (context, box) {
            final n = math.max(2, (box.maxWidth / (breit ? 190 : 170)).floor()), b = (box.maxWidth - (n - 1) * 10) / n;
            return Wrap(
              spacing: 10,
              runSpacing: 12,
              children: [
                for (final id in kleine)
                  _Aufgabenkarte(
                    id: id,
                    breite: b,
                    vorrat: _v!,
                    offen: st.gesehen(id),
                    stand: !st.gesehen(id) ? l.but_unbekannt : (st.reihe(id) > 0 ? l.but_reihe(st.reihe(id)) : (st.konnte(id) > 0 ? '' : l.but_nie)),
                    onTap: () => _beginne(Dienstplan.uebung(id, _neueSaat)),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _leute(BuildContext context, {required bool duell}) {
    final l = L.of(context), quer = MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;
    return Tischseite(
      key: ValueKey(duell ? 'butler-duell-seite' : 'butler-reihum-seite'),
      marke: l.but_titel,
      titel: duell ? l.but_duell : l.but_reihum,
      text: duell ? l.but_duell_unter : l.but_reihum_unter,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('butler-gruppe-los'), text: l.but_an_die_glocken, icon: Icons.notifications_active_rounded, gross: true, onPressed: () => _spieleGruppe(duell: duell))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (duell) ...[Text(quer || Eingabe.tastatur ? l.but_duell_tasten : l.but_duell_tisch, style: _text(context)), const SizedBox(height: MMass.s16)],
          Text(l.but_wer, style: _ueber(context)),
          const SizedBox(height: MMass.s12),
          Stuhlreihe(key: ValueKey(duell), stuehle: duell ? _zwei : _stuehle, vorrat: _gaeste!, mindestens: 2, hoechstens: duell ? 2 : 8, onNeu: () => setState(() {})),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _ehrung(BuildContext context) {
    final l = L.of(context), g = _gruppe!, duell = g is Duelllauf, rang = switch (g) { final Reihumlauf r => r.rang, final Duelllauf d => [d.sieger, 1 - d.sieger], _ => const <int>[0] }, gross = MRahmen.doppelseite(context) ? 190.0 : 150.0;
    final (gast, name) = _spieler[rang.first];
    return Tischseite(
      key: const ValueKey('butler-ehrung'),
      marke: duell ? l.but_duell : l.but_reihum,
      titel: duell ? l.but_duell_sieg(name) : l.but_sieger(name),
      text: duell ? l.but_punkte(g.punkte[g.sieger], g.punkte[1 - g.sieger]) : l.but_sieger_text,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('butler-revanche'), text: l.but_revanche, icon: Icons.replay_rounded, gross: true, onPressed: () => _spieleGruppe(duell: duell))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Brustbild(_gaeste!.leute[gast]!.look, breite: gross, hoehe: gross)),
          const SizedBox(height: MMass.s16),
          if (g case final Reihumlauf r)
            for (final (platz, i) in rang.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(width: 34, child: Text('${platz + 1}.', style: _ueber(context))),
                    Brustbild(_gaeste!.leute[_spieler[i].$1]!.look, breite: 46, hoehe: 46),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_spieler[i].$2, style: _ueber(context).copyWith(fontSize: 21))),
                    Text(l.but_geschafft(r.geschafft[i]), style: _text(context)),
                  ],
                ),
              ),
          const SizedBox(height: MMass.s12),
          const Pokalzeile(spiel: 'butler'),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

class _Fundbild extends CustomPainter {
  const _Fundbild(this.nr);
  final int nr;

  @override
  void paint(Canvas c, Size s) => maleFundstueck(c, nr, Offset(s.width / 2, s.height - 2), s.height / 62);

  @override
  bool shouldRepaint(_Fundbild alt) => alt.nr != nr;
}

/// Eine Zeile, die irgendwohin führt.
class _Tuer extends StatelessWidget {
  const _Tuer({required this.schluessel, required this.icon, required this.titel, required this.text, required this.onTap, this.sterne, this.gast});
  final String schluessel, titel, text;

  /// Ohne Zeichen steht hier das Gesicht von [gast].
  final IconData? icon;
  final Gast? gast;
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
                  if (icon == null && gast != null)
                    ClipOval(child: SizedBox.square(dimension: 50, child: AlsBild(feinheit: 2, child: CustomPaint(painter: _Gesicht(gast!, f.flaecheHoch)))))
                  else
                    Container(width: 46, height: 46, decoration: BoxDecoration(color: f.akzent, shape: BoxShape.circle), alignment: Alignment.center, child: Icon(icon, color: f.akzentAuf, size: 27)),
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

class _Gesicht extends CustomPainter {
  const _Gesicht(this.wer, this.grund);
  final Gast wer;
  final Color grund;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, fuell(Color.lerp(grund, Colors.white, 0.35)!));
    gast(c, wer, Offset(s.width / 2, s.height * 0.6), gross: s.height / 150);
  }

  @override
  bool shouldRepaint(_Gesicht alt) => alt.wer != wer || alt.grund != grund;
}

/// Eine Aufgabe im Übungsraum, mitten im Spiel festgehalten.
class _Aufgabenkarte extends StatelessWidget {
  const _Aufgabenkarte({required this.id, required this.breite, required this.vorrat, required this.offen, required this.stand, required this.onTap});
  final String id, stand;
  final double breite;
  final Butlervorrat vorrat;
  final bool offen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), a = vorrat.auftraege[id]!, s = MSchrift.von(context);
    return SizedBox(
      width: breite,
      child: Semantics(
        button: true,
        enabled: offen,
        label: offen ? '${a.befehl} ${a.wie} $stand' : stand,
        excludeSemantics: true,
        child: MTipp(
          key: ValueKey('butler-uebe-$id'),
          onTap: offen ? onTap : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: breite,
                  child: offen
                      ? AlsBild(child: CustomPaint(painter: _Szene(id, vorrat)))
                      : ColoredBox(color: f.flaeche.withValues(alpha: 0.7), child: Icon(Icons.notifications_off_rounded, size: breite * 0.3, color: f.akzent.withValues(alpha: 0.4))),
                ),
              ),
              const SizedBox(height: 5),
              Text(offen ? a.befehl : stand, style: offen ? s.ueberschrift.copyWith(fontSize: 18, height: 1.1) : s.text.copyWith(fontSize: 15, height: 1.2)),
              if (offen && stand.isNotEmpty) Text(stand, style: s.text.copyWith(fontSize: 14.5, height: 1.2, color: f.akzentHell)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Szene extends CustomPainter {
  const _Szene(this.id, this.vorrat);
  final String id;
  final Butlervorrat vorrat;

  @override
  void paint(Canvas c, Size s) {
    final a = baue(id, (schwer: 1, z: math.Random(5), worte: vorrat.worte)), h = Hand();
    for (var i = 0; i < 80 && a.offen; i++) {
      a.vergeht(1 / 60, h);
    }
    c.clipRect(Offset.zero & s);
    c.scale(s.width / 400);
    const r = Rect.fromLTWH(0, 0, 400, 400);
    a.maleHinten(c, r);
    a.male(c, r);
  }

  @override
  bool shouldRepaint(_Szene alt) => alt.id != id;
}
