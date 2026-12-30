import 'dart:async';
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
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../grosse_buehne/saalseiten.dart';
import '../../kabinett/siegerehrung.dart';
import '../../klang/durchsage.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../stammrunde/melden.dart';
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../bilder.dart';
import '../buehne.dart';
import '../klaenge.dart';
import '../spielwerk.dart' hide Platz;
import '../streich.dart';
import '../vorrat.dart';
import 'gross.dart';
import 'hauben.dart';
import 'lauf.dart';
import 'tisch.dart';

/// „Großer Empfang“ mit einem Gerät für jeden (Route `/butler/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class EmpfangSeite extends StatefulWidget {
  const EmpfangSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Butlervorrat? vorrat;

  @override
  State<EmpfangSeite> createState() => _EmpfangSeiteState();
}

class _EmpfangSeiteState extends State<EmpfangSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.butler;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'butler', child: EmpfangTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.butlerTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class EmpfangTisch extends StatefulWidget {
  const EmpfangTisch({super.key, required this.runde, this.vorrat});
  final Ermittlungsrunde runde;
  final Butlervorrat? vorrat;

  @override
  State<EmpfangTisch> createState() => EmpfangTischState();
}

class EmpfangTischState extends State<EmpfangTisch> with Inhaltholer<EmpfangTisch>, AmTisch<EmpfangTisch, Empfangstisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.butler;
  @override
  Empfangstisch neuerTisch() => Empfangstisch(vorrat: _vorrat!);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'applaus', text: l.bunt_ruf_applaus),
    (id: 'bravo', text: l.bunt_ruf_bravo),
    (id: 'buh', text: l.bunt_ruf_buh),
    (id: 'schnell', text: l.alibi_ruf_schnell),
    (id: 'haltung', text: l.emp_ruf_haltung),
    (id: 'rache', text: l.emp_ruf_rache),
  ];

  Butlervorrat? _vorrat;
  bool _stelltAuf = false, _lang = false, _streiche = true;
  Streich? _gewaehlt;

  Empfangslauf? lauf;
  Spielwerk? werk;

  /// Womit eben noch gedient wurde. Danach spielt seine Musik weiter, und auf der Bühne bleibt sein Bild stehen.
  Spielwerk? gedient;
  Timer? _uhr;
  bool _ruhte = false;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _vorrat = v;
      setzDich();
    } else {
      hole(() async {
        final v = await Butlervorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _vorrat = v);
        setzDich();
      });
    }
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  Butlervorrat get vorrat => _vorrat!;

  // --- Was von selbst geschieht -----------------------------------------------------

  @override
  Object? stelle() => (tisch.phase, tisch.laeuft);

  @override
  void geaendert(Object? vorher) {
    // Kommt jemand zurück, läuft die Uhr wieder an.
    if (tisch.ruht != _ruhte) {
      _ruhte = tisch.ruht;
      _stelleUhr();
    }
    if (vorher == (tisch.phase, tisch.laeuft)) return;
    final ich = tisch.diener(meineId);
    switch (tisch.phase) {
      case Empfangsphase.gang:
        _stelltAuf = false;
        Klang.instanz.spiele(tisch.haupt ? 'butler_gong' : 'butler_schneller', laut: 0.6);
      case Empfangsphase.klingel:
        break;
      case Empfangsphase.hauben:
        // Auf der Bühne klirrt es für alle, am Handy nur für einen selbst.
        Klang.instanz.spiele('hand_topfdeckel', laut: 0.7);
        if (ich?.dazu != null && !schautHoch) Klang.instanz.spiele(ich!.dazu! > 0 ? 'butler_gelungen' : 'butler_klirr', laut: 0.6);
      case Empfangsphase.streich:
        if (tisch.schelm == meineId) Klang.instanz.spiele('eigen_kicher', laut: 0.7);
      case Empfangsphase.ende:
        Klang.instanz.spiele('bunt_jubel', laut: 0.8);
        final rang = tisch.rangfolge;
        if (ich != null) meta.butler.merkeEmpfang();
        insBuch(
          [for (final t in rang) (t.id, t.name)],
          sieger: spitze(rang, (t) => t.punkte).take(1),
          glanz: {Glanz.flink: spitze(rang, (t) => t.flink), Glanz.sauber: spitze(rang, (t) => t.gespielt == 0 ? 0 : t.geschafft * 100 ~/ t.gespielt)},
        );
    }
  }

  @override
  void neuerSchritt() {
    _gewaehlt = null;
    if (werk case final w?) gedient = w..halte();
    if (tisch.phase == Empfangsphase.gang) gedient = null;
    lauf = null;
    werk = null;
    _stelleUhr();
    // Das Handy hat geschlafen und ist wieder da.
    if (tisch.phase == Empfangsphase.klingel && !runde.buehne && (tisch.diener(meineId)?.schlaeft ?? false)) scheduleMicrotask(() => mounted ? ziehFrei(['da']) : null);
  }

  /// Jedes Gerät zählt mit. Wer die Liste führt, sagt zuerst Bescheid; schläft dieses Gerät, tut es gleich darauf ein anderes.
  void _stelleUhr() {
    _uhr?.cancel();
    if (!tisch.laeuft || tisch.ruht || tisch.andereFassung) return;
    final schritt = tisch.schritt, frist = Duration(milliseconds: (tisch.frist * 1000).round());
    _uhr = Timer(folge.leitet() ? frist : frist + const Duration(milliseconds: 2600), () {
      if (!mounted || tisch.schritt != schritt || !tisch.laeuft) return;
      zieh('weiter');
      _stelleUhr();
    });
  }

  void los() {
    final (g, k) = _lang ? Empfangstisch.lang : Empfangstisch.kurz;
    ziehFrei(['los', math.Random().nextInt(1 << 30), g, k, _streiche, Empfangstisch.fassung()]);
  }

  /// Das Spielwerk für die laufende Klingel, einmal je Schritt.
  Spielwerk dienst(L l) {
    if (werk case final w?) return w;
    final buehne = runde.buehne, sacht = !buehne && meta.butler.gemaechlich;
    final neu = lauf = Empfangslauf(tisch, l, ich: buehne ? null : meineId, gemaechlich: sacht);
    return werk = Spielwerk(neu, gemaechlich: sacht, zuschauer: buehne);
  }

  void _gedient() {
    final e = lauf?.ergebnis;
    if (e == null || tisch.phase != Empfangsphase.klingel || tisch.ergebnisse.containsKey(meineId)) return;
    meta.butler.merkeGelernt(lauf!.id, e.gut);
    zieh('fertig', e.gut, e.ms);
    setState(() {});
  }

  String nameVon(String id) => tisch.diener(id)?.name ?? '';
  String namen(Iterable<int> plaetze) => [for (final i in plaetze) tisch.leute[i].name].join(', ');
  Widget kopfVon(String id, double groesse, {bool name = false}) => Kopf((look: lookVon(id), name: nameVon(id)), stiftVon(id), groesse: groesse, name: name);
  Platz _platz(Diener t) => (look: lookVon(t.id), name: t.name);

  /// Wofür es zuletzt etwas gab, eine Zeile je Punkt.
  List<String> gruende(L l, String id) => switch (tisch.abrechnung[id]) {
    null => [l.emp_verpasst],
    final a => [
      a.geschafft ? l.emp_geschafft : l.emp_daneben,
      if (a.flink) l.emp_plus_flink,
      if (a.standhaft) l.emp_plus_standhaft,
      if (a.hereingelegt) l.emp_plus_gelungen,
    ],
  };

  // --- Seiten ------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_vorrat == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    final l = L.of(context), w = _dient ? dienst(l) : gedient, seite = runde.buehne ? Empfangssaal(this) : (_spielt ? _klingel(context, w!) : mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
    // Zwischen zwei Klingeln läuft die Musik des Dienstes weiter, erst zum nächsten Gang spielt wieder die Hauskapelle.
    return MZurueck(
      key: const ValueKey('empfang'),
      // An den Glocken fragt die Bühne selbst nach, ob man wirklich gehen will.
      onZurueck: () => _spielt ? null : raus(),
      child: Sprechbaender(namen: [if (runde.fuehrtKlang) 'butler'], child: w == null || !tisch.laeuft ? seite : Dienstton(werk: w, child: seite)),
    );
  }

  bool get _dient => tisch.laeuft && !tisch.ruht && !tisch.andereFassung && tisch.phase == Empfangsphase.klingel;

  /// Gerade klingelt es, und ich habe noch nicht abgegeben.
  bool get _spielt => _dient && !_stelltAuf && tisch.platz(meineId) != null && !tisch.ergebnisse.containsKey(meineId) && lauf?.ergebnis == null;

  Widget _klingel(BuildContext context, Spielwerk w) => mitZuruf(context, Butlerbuehne(key: ObjectKey(w), werk: w, streich: lauf!.streich, gruppe: true, onEnde: _gedient, onRaus: raus));

  Widget _inhalt(BuildContext context) {
    final l = L.of(context);
    if (tisch.andereFassung) return meldung(context, titel: l.emp_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (tisch.ruht) return meldung(context, titel: l.alibi_ruht, text: l.emp_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (tisch.phase) {
      Empfangsphase.gang => _gang(context),
      Empfangsphase.klingel => _wartet(context),
      Empfangsphase.hauben => _hauben(context),
      Empfangsphase.streich => tisch.schelm == meineId ? _meinStreich(context) : _heckt(context),
      Empfangsphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, List<Widget> knoepfe = const [], bool rollt = true, required Widget child}) {
    final l = L.of(context), t = tisch, fehlen = t.fehlen, klingelt = t.phase == Empfangsphase.klingel;
    return Tischseite(
      key: key,
      marke: marke ?? (t.haupt ? l.emp_titel : l.emp_gang_von(t.gang + 1, t.gaenge)),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: raus,
      kopf: tischkopf(
        context,
        Tischleiste(
          leute: [for (final d in t.leute) _platz(d)],
          da: [for (final d in t.leute) t.sitzt(d.id) && !d.schlaeft],
          dran: t.phase == Empfangsphase.gang || t.phase == Empfangsphase.streich ? fehlen.toSet() : const {},
          fertig: klingelt ? {for (final (i, d) in t.leute.indexed) if (t.ergebnisse.containsKey(d.id)) i} : const {},
          blase: leistenruf(context),
          rufe: zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: knoepfe,
      child: child,
    );
  }

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 21 : 17, height: 1.3);

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Empfangstisch.mindestens, ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15);
    int klingeln((int, int) x) => x.$1 * x.$2 + 1;
    return Tischseite(
      key: const ValueKey('empfang-tisch'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.emp_titel,
      text: fuehrt ? l.emp_text : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('empfang-los'), text: l.emp_los, icon: Icons.notifications_active_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.gemeinsam_ab_zwei, style: _text(context).copyWith(fontWeight: FontWeight.w700, color: f.akzentHell)),
          const SizedBox(height: MMass.s20),
          Schritte([l.emp_1, l.emp_2, l.emp_3]),
          if (fuehrt) ...[
            const SizedBox(height: MMass.s16),
            Text(l.emp_laenge, style: ueber),
            const SizedBox(height: MMass.s8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (key, name, an) in [('kurz', l.emp_kurz(klingeln(Empfangstisch.kurz)), false), ('lang', l.emp_lang(klingeln(Empfangstisch.lang)), true)])
                  Semantics(
                    selected: _lang == an,
                    child: MKnopf(key: ValueKey('empfang-$key'), text: name, art: _lang == an ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => setState(() => _lang = an)),
                  ),
              ],
            ),
            const SizedBox(height: MMass.s12),
            _haken(context, 'empfang-streiche', l.emp_streiche, l.emp_streiche_text, _streiche, () => setState(() => _streiche = !_streiche)),
          ],
          // Wer mehr Zeit braucht, bekommt sie, ohne dass es die anderen etwas kostet.
          _haken(context, 'empfang-gemaechlich', l.but_gemaechlich, l.emp_gemaechlich_text, meta.butler.gemaechlich, () => setState(() => meta.butler.merkeGemaechlich(!meta.butler.gemaechlich))),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _haken(BuildContext context, String key, String titel, String text, bool an, VoidCallback onTap) => Semantics(
    toggled: an,
    button: true,
    label: '$titel. $text',
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      key: ValueKey(key),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        child: Row(
          children: [
            Icon(an ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 30, color: MFarben.von(context).akzent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(titel, style: _text(context).copyWith(fontWeight: FontWeight.w700)), Text(text, style: _text(context).copyWith(fontSize: _text(context).fontSize! - 2))],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _gang(BuildContext context) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context), dran = t.waehler == meineId, wer = t.waehler;
    if (wer == null) {
      return _seite(
        context,
        key: ValueKey('empfang-gang-${t.gang}'),
        titel: gangname(l, t),
        text: t.haupt ? l.emp_haupt_text : null,
        rollt: false,
        child: Center(child: Haubenbild(farbe: stiftVon(meineId), breite: breit ? 420 : 280)),
      );
    }
    return _seite(
      context,
      key: ValueKey('empfang-gang-${t.gang}'),
      titel: dran ? l.emp_waehle : l.emp_waehlt(nameVon(wer)),
      text: dran ? l.emp_waehle_text(gangname(l, t)) : (t.gang == 0 ? l.emp_waehlt_erst : l.emp_waehlt_text),
      child: !dran && schautHoch ? _meinStand : LayoutBuilder(
        builder: (context, box) {
          final spalten = box.maxWidth > 620 ? 3 : 1, b = (box.maxWidth - 14 * (spalten - 1)) / spalten;
          return Wrap(
            spacing: 14,
            runSpacing: 12,
            children: [
              for (final (i, z) in t.zurWahl.indexed)
                SizedBox(
                  width: b,
                  child: Opacity(
                    opacity: dran ? 1 : 0.75,
                    child: MTipp(
                      key: ValueKey('empfang-zimmer-$i'),
                      onTap: dran ? () => zieh('zimmer', i) : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Butlerbild(malt: (c, r) => maleZimmerkarte(c, r, z), hoehe: spalten == 1 ? 170 : 260, beschreibung: _zimmername(z)),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(_zimmername(z), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).ueberschrift.copyWith(fontSize: breit ? 25 : 20, height: 1.15)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _zimmername(int z) => _vorrat!.zimmername(z);

  Widget _wartet(BuildContext context) {
    final l = L.of(context), e = lauf?.ergebnis;
    return _seite(
      context,
      key: ValueKey('empfang-wartet-${tisch.nr}'),
      titel: e == null ? l.emp_laeuft : (e.gut ? l.emp_geschafft : l.emp_daneben),
      text: tisch.fehlen.isEmpty ? null : l.gemeinsam_fehlt(namen(tisch.fehlen)),
      rollt: false,
      child: Center(child: Haubenbild(farbe: stiftVon(meineId), breite: MRahmen.doppelseite(context) ? 420 : 280)),
    );
  }

  Widget _hauben(BuildContext context) {
    final l = L.of(context), t = tisch, ich = t.diener(meineId), a = t.abrechnung[meineId], breit = MRahmen.doppelseite(context), f = MFarben.von(context);
    return _seite(
      context,
      key: ValueKey('empfang-hauben-${t.nr}'),
      titel: ich == null ? l.emp_titel : gruende(l, meineId).first,
      text: t.haupt ? null : t.vorrat.auftraege[t.aufgabe]!.befehl,
      child: Column(
        children: [
          if (ich != null) Haubenbild(key: ValueKey('empfang-haube-${t.nr}'), auf: a != null, gut: a?.geschafft, krone: a?.flink ?? false, farbe: stiftVon(meineId), breite: breit ? 300 : 210, nach: const Duration(milliseconds: 260)),
          if (ich?.dazu case final n? when n > 0) Text('+$n', key: const ValueKey('empfang-dazu'), style: MSchrift.von(context).titel.copyWith(fontSize: breit ? 60 : 46, height: 1, color: f.akzent)),
          for (final g in ich == null ? const <String>[] : gruende(l, meineId).skip(1)) Padding(padding: const EdgeInsets.only(top: 4), child: Text(g, textAlign: TextAlign.center, style: _text(context).copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(height: MMass.s16),
          // Hängt eine Bühne an der Wand, steht alles andere dort.
          if (!schautHoch) _punkte(context, t.rangfolge),
        ],
      ),
    );
  }

  Widget _punkte(BuildContext context, List<Diener> wer) => Punkteschienen(
    leute: [for (final t in wer) (look: lookVon(t.id), name: t.name, punkte: t.punkte, dazu: t.dazu ?? 0, zusatz: null)],
    hoechstens: math.max(tisch.anzahl + 4, tisch.leute.fold(0, (m, t) => math.max(m, t.punkte))),
    schrift: _text(context).copyWith(height: 1.2),
  );

  Widget _meinStreich(BuildContext context) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context), f = MFarben.von(context), wahl = _gewaehlt ?? t.streichwahl.first;
    return _seite(
      context,
      key: ValueKey('empfang-streich-${t.nr}'),
      titel: l.emp_dein_streich,
      text: l.emp_dein_streich_text,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final s in t.streichwahl)
                Flexible(
                  child: Semantics(
                    selected: s == wahl,
                    child: MTipp(
                      key: ValueKey('streich-${s.name}'),
                      onTap: () => setState(() => _gewaehlt = s),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: breit ? 190 : 118),
                          child: Column(
                            children: [
                              AspectRatio(aspectRatio: 1, child: CustomPaint(painter: Streichmaler(s, f.akzent, gewaehlt: s == wahl))),
                              const SizedBox(height: 4),
                              FittedBox(fit: BoxFit.scaleDown, child: Text(l.emp_streich_name(s.name), style: _text(context).copyWith(fontWeight: FontWeight.w700, color: s == wahl ? f.akzentHell : null))),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: MMass.s16),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final d in t.opfer)
                MTipp(
                  key: ValueKey('opfer-${d.id}'),
                  onTap: () => zieh('streich', d.id, (_gewaehlt ?? t.streichwahl.first).name),
                  child: Padding(padding: const EdgeInsets.all(6), child: kopfVon(d.id, breit ? 128 : 84, name: true)),
                ),
            ],
          ),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  /// Oben auf der Bühne ist etwas zu sehen, in der Hand steht nur, was mich angeht.
  Widget get _meinStand => handblick(punkte: tisch.diener(meineId)?.punkte, platz: tisch.platz(meineId) == null ? null : tisch.rangfolge.indexWhere((d) => d.id == meineId) + 1);

  Widget _heckt(BuildContext context) {
    final l = L.of(context), wer = tisch.schelm ?? '';
    return _seite(
      context,
      key: ValueKey('empfang-heckt-${tisch.nr}'),
      titel: l.emp_heckt(nameVon(wer)),
      text: tisch.opfer.any((d) => d.id == meineId) ? l.emp_heckt_text : l.emp_heckt_sicher,
      child: schautHoch
          ? _meinStand
          : Column(
              children: [
                kopfVon(wer, MRahmen.doppelseite(context) ? 200 : 120),
                const SizedBox(height: MMass.s16),
                _punkte(context, tisch.rangfolge),
              ],
            ),
    );
  }

  /// Wofür jemand in Erinnerung bleibt.
  List<String> ehren(L l, Diener d) {
    bool vorn(int Function(Diener) wert) => wert(d) > 0 && tisch.leute.every((x) => wert(x) <= wert(d)) && tisch.leute.where((x) => wert(x) == wert(d)).length <= math.max(1, tisch.leute.length ~/ 4);
    return [
      if (vorn((x) => x.flink)) l.emp_ehre_flink(d.flink),
      if (d.gespielt >= 6 && d.geschafft == d.gespielt) l.emp_ehre_weste,
      if (vorn((x) => x.gelungen)) l.emp_ehre_schelm,
      if (vorn((x) => x.standhaft)) l.emp_ehre_standhaft,
    ].take(2).toList();
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = _text(context);
    return _seite(
      context,
      key: const ValueKey('empfang-ende'),
      marke: l.emp_titel,
      titel: l.kab_turnier_sieg(rang.first.name),
      text: l.emp_ende_text,
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('empfang-nochmal'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: t.sitze.length < Empfangstisch.mindestens ? null : los),
          MKnopf(key: const ValueKey('empfang-anders'), text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        MKnopf(text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
        children: [
          LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final d in rang.take(3)) (lookVon(d.id), d.name)], breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s20),
          for (final (i, d) in rang.indexed)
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
                        Text(d.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                        for (final e in ehren(l, d)) Text(e, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l.kab_turnier_punkte(d.punkte), style: text),
                ],
              ),
            ),
          SizedBox(height: breit ? MMass.s24 : MMass.s16),
          pokalzeile,
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Eine Karte mit einem Streich; die gewählte hat einen Rand.
class Streichmaler extends CustomPainter {
  const Streichmaler(this.streich, this.rand, {this.gewaehlt = false});
  final Streich streich;
  final Color rand;
  final bool gewaehlt;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero);
    if (gewaehlt) c.drawRRect(RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.width * 0.14)), Paint()..color = rand);
    maleStreichkarte(c, streich, m, 1.3, s.width / (gewaehlt ? 104 : 100));
  }

  @override
  bool shouldRepaint(Streichmaler alt) => alt.streich != streich || alt.gewaehlt != gewaehlt || alt.rand != rand;
}
