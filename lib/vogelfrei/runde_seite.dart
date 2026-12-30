import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/weiterreichen.dart';
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../grosse_buehne/saalseiten.dart';
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'brett.dart' show Reiseplan;
import 'flucht.dart';
import 'gross.dart';
import 'klaenge.dart';
import 'rueckblick.dart';
import 'spieltisch.dart';
import 'teile.dart';
import 'vorrat.dart';

/// „Vogelfrei“ mit einem Gerät für jeden (Route `/vogelfrei/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class VogelrundeSeite extends StatefulWidget {
  const VogelrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Fluchtvorrat? vorrat;

  @override
  State<VogelrundeSeite> createState() => _VogelrundeSeiteState();
}

class _VogelrundeSeiteState extends State<VogelrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.vogelfrei;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'vogelfrei', child: Sprechbaender(namen: const ['vogelfrei'], child: Vogeltisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.vogelfreiTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

/// Wie es eine Gruppe spielen möchte.
typedef Rundenwahl = ({int elster, int vorteil, bool notizbuch});

class Vogeltisch extends StatefulWidget {
  const Vogeltisch({super.key, required this.runde, this.vorrat, this.start, this.onRaus, this.saat});
  final Ermittlungsrunde runde;
  final Fluchtvorrat? vorrat;

  /// Damit geht es an einem gemeinsamen Gerät sofort los.
  final Rundenwahl? start;
  final VoidCallback? onRaus;

  /// Nur für Tests und Bilder.
  final int? saat;

  @override
  State<Vogeltisch> createState() => VogeltischState();
}

/// So viele Figuren stehen auf dem Brett, wenn so viele Leute die Polizei spielen: jeder führt eine oder mehrere.
int figurenzahl(int polizei) => switch (polizei) { 1 || 3 => 3, 2 || 4 => 4, _ => 5 };

class VogeltischState extends State<Vogeltisch> with Inhaltholer<Vogeltisch>, AmTisch<Vogeltisch, Flucht> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.vogelfrei;
  @override
  Flucht neuerTisch() => Flucht(_v!.europa.netz, _v!.fassung);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'hierher', text: l.vog_ruf_hierher),
    (id: 'norden', text: l.vog_ruf_norden),
    (id: 'sueden', text: l.vog_ruf_sueden),
    (id: 'spur', text: l.vog_ruf_spur),
    (id: 'feder', text: l.vog_ruf_feder),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  /// Hier wird geplant und geredet.
  @override
  Duration get geduldsfaden => const Duration(minutes: 3);

  Fluchtvorrat? _v;
  bool _stelltAuf = false, _film = false;

  /// Wer die Elster ist (-1: das Los entscheidet), wer es leichter hat und ob das Notizbuch erlaubt ist.
  late int _elster = widget.start?.elster ?? -1, _vorteil = widget.start?.vorteil ?? meta.vogelfrei.vorteil;
  late bool _notizbuch = widget.start?.notizbuch ?? meta.vogelfrei.notizbuch;
  (int, int)? _uebernommen;
  Timer? _uhr;

  Fluchtvorrat get vorrat => _v!;

  /// Läuft schon der Rückblick?
  bool get film => _film;

  /// Wohin die Polizei gerade überlegt zu fahren. Das sehen alle außer der Elster, und die Bühne.
  Map<int, Reiseplan> plaene = {};

  void _plane(int figur, Reiseplan? plan) {
    runde.winke(['plant', tisch.schritt, figur, plan?.stadt, plan?.ueber]);
    _merkePlan(figur, plan);
  }

  void _merkePlan(int figur, Reiseplan? plan) => setState(() => plaene = {for (final e in plaene.entries) if (e.key != figur) e.key: e.value, figur: ?plan});

  @override
  void wink(String von, List<Object?> was) {
    if (was case ['plant', final int schritt, final int figur, final String? stadt, final String? ueber] when schritt == tisch.schritt && tisch.phase == Fluchtphase.polizei) {
      // Jede Person plant nur mit den eigenen Figuren. Die Elster hat keine und behält ihre Wege für sich.
      final platz = tisch.platz(von);
      if (platz == null || platz == tisch.elster || !tisch.figurenVon(platz).contains(figur)) return;
      final lage = tisch.netz.lage;
      if (stadt == null) return _merkePlan(figur, null);
      if (lage.containsKey(stadt) && (ueber == null || ueber.isEmpty || lage.containsKey(ueber))) _merkePlan(figur, (stadt: stadt, ueber: ueber ?? ''));
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      _setz();
    } else {
      hole(() async {
        final v = await Fluchtvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        _setz();
      });
    }
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _setz() {
    setzDich();
    if (widget.start != null && !tisch.laeuft) los();
    if (runde.einGeraet) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _gib() : null);
  }

  @override
  void raus() => widget.onRaus == null ? super.raus() : widget.onRaus!();

  @override
  Object? stelle() => (tisch.spiel, tisch.phase, tisch.nacht, tisch.entwischt, tisch.gefahren.length, tisch.gekonnt.fold(0, (n, f) => n | 1 << f));

  @override
  void geaendert(Object? vorher) {
    if (vorher == stelle()) return;
    final t = tisch, klang = schautHoch ? null : Klang.instanz;
    final (int spiel, Fluchtphase phase, int _, int fluchten, int gefahren, int gekonnt) = vorher! as (int, Fluchtphase, int, int, int, int);
    _gib();
    if (spiel != t.spiel) {
      _stelltAuf = _film = false;
      _uhr?.cancel();
      klang?.spiele('karte', laut: 0.7);
    } else if (t.phase == Fluchtphase.ende && phase != Fluchtphase.ende) {
      final e = t.elsterSiegt;
      klang?.spiele(e ? 'pech' : 'erfolg', laut: 0.8);
      _uhr = Timer(Duration(milliseconds: runde.buehne ? 4200 : 1600), () => mounted ? setState(() => _film = true) : null);
      // Wer gewonnen hat, steht vorn.
      final reihe = [if (e) t.elster, ...t.polizei, if (!e) t.elster];
      insBuch([for (final i in reihe) t.leute[i]], sieger: e ? const [0] : [for (var n = 0; n < t.polizei.length; n++) n]);
    } else if (t.entwischt != fluchten) {
      klang?.spiele('vogel_entwischt', laut: 0.9);
    } else if (schautHoch || klingtNachKoennen(t, {for (var f = 0; f < t.steht.length; f++) if (gekonnt & 1 << f != 0) f})) {
      // Das hört man schon.
    } else if (t.gefahren.length > gefahren) {
      klang?.spiele('rasten', laut: 0.45);
    }
    final n = t.nacht / t.plan.naechte, b = t.gemeldeteBeute / t.plan.beute;
    Musikregie.instanz.spieldruck(t.laeuft ? (0.15 + 0.5 * math.max(n, b)).clamp(0.0, 1.0) : 0);
  }

  @override
  void neuerSchritt() => plaene = {};

  void los() {
    final w = math.Random(widget.saat), n = tisch.sitze.length;
    final figuren = ([for (final f in Figur.values) f.index]..shuffle(w)).take(figurenzahl(n - 1)).toList()..sort();
    scheduleMicrotask(() => meta.vogelfrei.merkeRunde(vorteil: _vorteil, notizbuch: _notizbuch));
    ziehFrei(['los', w.nextInt(1 << 30), Fluchtplan.fuer(figuren, vorteil: _vorteil).alsListe(), runde.einGeraet ? 1 : 0, _elster < n ? _elster : -1, _v!.fassung]);
  }

  // --- Ein Gerät für alle -----------------------------------------------------------

  /// Die Polizei spielt offen in der Mitte, dafür muss niemand etwas bestätigen.
  void _gib() {
    if (runde case final Reihumrunde r when tisch.phase == Fluchtphase.polizei && tisch.leute.isNotEmpty) r.gibWeiter(tisch.leute[tisch.polizei.first].$1);
  }

  /// Die Elster zieht heimlich: Dafür bekommt sie das Gerät in die Hand.
  bool get _verdeckt => runde.einGeraet && tisch.phase == Fluchtphase.elster && _uebernommen != (tisch.spiel, tisch.nacht);

  // --- Seiten -----------------------------------------------------------------------

  List<Platz> get _leute => [for (final (id, name) in tisch.leute) (look: lookVon(id), name: name)];
  int? get _ich => tisch.platz(meineId);

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Vogelsaal(this));
    return MZurueck(onZurueck: raus, child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich;
    if (t.andereFassung) return meldung(context, titel: l.vog_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.vog_ruht_text, zeichen: Icons.event_seat_rounded);
    if (_verdeckt) return _weiterreichen(context);
    if (t.phase == Fluchtphase.ende && schautHoch) return _endeAmHandy(context);
    if (t.phase == Fluchtphase.ende && _film) return rueckblick(context);
    final elster = t.phase == Fluchtphase.elster && runde.einGeraet || !runde.einGeraet && ich == t.elster;
    final name = t.leute[t.elster].$2;
    return Spieltisch(
      key: ValueKey('vogel-tisch-${t.spiel}-$elster'),
      vorrat: _v!,
      t: t,
      elster: elster,
      eigene: elster || ich == null || t.gemeldet.contains(ich) ? const {} : runde.einGeraet ? {for (var i = 0; i < t.steht.length; i++) i} : t.figurenVon(ich).toSet(),
      onZug: (was) => ziehFrei(was),
      onZu: raus,
      liest: runde.einGeraet,
      zeitungOben: schautHoch,
      plaene: plaene,
      onPlan: _plane,
      notizbuch: _notizbuch,
      wartet: !t.laeuft
          ? ausgangstitel(l, t)
          : t.phase == Fluchtphase.elster
          ? l.vog_elster_zieht(name)
          : elster
          ? l.vog_polizei_zieht
          : l.vog_wartet_auf([for (final i in t.fehlen) t.leute[i].$2].join(', ')),
      kopf: runde.einGeraet
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tischleiste(leute: _leute, da: [for (final m in t.leute) t.sitzt(m.$1)], dran: {if (t.phase == Fluchtphase.elster) t.elster}, fertig: t.phase == Fluchtphase.polizei ? {...t.gemeldet} : const {}, blase: leistenruf(context), rufe: zurufe(l), onRuf: rufe),
                  if (ungeduldig && t.phase == Fluchtphase.polizei && ich != null && !t.fehlen.contains(ich)) MKnopf(key: const ValueKey('vogel-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
                ],
              ),
            ),
    );
  }

  Widget _weiterreichen(BuildContext context) {
    final l = L.of(context), t = tisch;
    final (id, name) = t.leute[t.elster];
    return Tischseite(
      key: ValueKey('vogel-reihum-${t.nacht}'),
      marke: l.vog_nacht_von(t.nacht, t.plan.naechte),
      titel: l.vog_ist_elster(name),
      text: l.alibi_weg(name),
      rollt: false,
      onZu: raus,
      knoepfe: [
        MKnopf(
          key: const ValueKey('reihum-ich'),
          text: l.alibi_bin_ich(name),
          icon: Icons.person_rounded,
          gross: true,
          onPressed: () {
            Klang.instanz.spiele('zettel_weiter', varianten: 3, laut: 0.6);
            setState(() => _uebernommen = (t.spiel, t.nacht));
            (runde as Reihumrunde).gibWeiter(id);
          },
        ),
      ],
      child: Weiterreichen(leute: _leute, zu: t.elster, ausser: null),
    );
  }

  /// Der Film läuft auf der Bühne. Hier steht, wie es für einen selbst ausging.
  Widget _endeAmHandy(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich;
    return Tischseite(
      key: ValueKey('vogel-ende-${t.spiel}'),
      marke: l.vog_titel,
      titel: ausgangstitel(l, t),
      text: ausgangssatz(l, t, _v!),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('vogel-nochmal'), text: l.vog_nochmal, icon: Icons.replay_rounded, gross: true, onPressed: () => setState(() => _stelltAuf = true))],
      child: Column(
        children: [
          const SizedBox(height: MMass.s16),
          handblick(zeile: ich == null ? null : ((ich == t.elster) == t.elsterSiegt ? l.saal_gewonnen : l.saal_vog_verloren)),
          pokalzeile,
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// [saal]: ohne Knöpfe, für den großen Bildschirm.
  Widget rueckblick(BuildContext context, {bool saal = false}) {
    final l = L.of(context), t = tisch, s = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16, height: 1.3);
    return Rueckblick(
      vorrat: _v!,
      t: t,
      saal: saal,
      titel: ausgangstitel(l, t),
      onZu: raus,
      schluss: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ausgangssatz(l, t, _v!), style: s.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Schlusszahlen(t: t, vorrat: _v!),
          if (!saal) pokalzeile,
        ],
      ),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('vogel-nochmal'), text: l.vog_nochmal, icon: Icons.replay_rounded, gross: true, onPressed: () => setState(() => _stelltAuf = true))],
    );
  }

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), n = tisch.sitze.length, fehlt = n < Flucht.mindestens;
    final leute = [for (final (id, name) in tisch.sitze) (look: lookVon(id), name: name)];
    return Tischseite(
      key: const ValueKey('vogel-aufstellung'),
      marke: runde.einGeraet ? l.reihum_titel : '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.vog_titel,
      text: fuehrt ? l.vog_unter : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('vogel-start'), text: l.vog_hin, icon: Icons.map_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 12, runSpacing: 10, children: [for (final (i, p) in leute.indexed) Kopf(p, stiftfarben[i % stiftfarben.length], groesse: breit ? 104 : 70)]),
          const SizedBox(height: MMass.s16),
          Schritte([l.vog_1, l.vog_2, l.vog_3]),
          const SizedBox(height: MMass.s16),
          if (fuehrt)
            Rundenoptionen(
              leute: [for (final p in leute) p.name],
              wahl: (elster: _elster < n ? _elster : -1, vorteil: _vorteil, notizbuch: _notizbuch),
              onWahl: (w) => setState(() {
                _elster = w.elster;
                _vorteil = w.vorteil;
                _notizbuch = w.notizbuch;
              }),
            ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Wer die Elster ist, wer es leichter haben soll und ob das Notizbuch auf dem Tisch liegt.
class Rundenoptionen extends StatelessWidget {
  const Rundenoptionen({super.key, required this.leute, required this.wahl, required this.onWahl});
  final List<String> leute;
  final Rundenwahl wahl;
  final ValueChanged<Rundenwahl> onWahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), ueber = MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
    Widget reihe(String titel, List<Widget> kinder) => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(titel, style: ueber), const SizedBox(height: MMass.s8), Wrap(spacing: 8, runSpacing: 8, children: kinder)]),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        reihe(l.vog_wer_elster, [
          Tippmarke(key: const ValueKey('vogel-wer-los'), text: l.vog_das_los, icon: Icons.casino_rounded, aktiv: wahl.elster < 0, onTap: () => onWahl((elster: -1, vorteil: wahl.vorteil, notizbuch: wahl.notizbuch))),
          for (final (i, name) in leute.indexed) Tippmarke(key: ValueKey('vogel-wer-$i'), text: name, aktiv: wahl.elster == i, onTap: () => onWahl((elster: i, vorteil: wahl.vorteil, notizbuch: wahl.notizbuch))),
        ]),
        reihe(l.vog_leichter, [
          for (final (x, text) in [(1, l.vog_leicht_elster), (0, l.vog_leicht_niemand), (-1, l.vog_leicht_polizei)]) Tippmarke(key: ValueKey('vogel-vorteil-$x'), text: text, aktiv: wahl.vorteil == x, onTap: () => onWahl((elster: wahl.elster, vorteil: x, notizbuch: wahl.notizbuch))),
        ]),
        Tippmarke(
          key: const ValueKey('vogel-mit-notizbuch'),
          text: l.vog_mit_notizbuch,
          icon: wahl.notizbuch ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
          aktiv: wahl.notizbuch,
          onTap: () => onWahl((elster: wahl.elster, vorteil: wahl.vorteil, notizbuch: !wahl.notizbuch)),
        ),
      ],
    );
  }
}
