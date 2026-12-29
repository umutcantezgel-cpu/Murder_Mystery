import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../app/wartebild.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'raetselbuch.dart';
import 'runde.dart';
import 'schrank.dart';
import 'spieltisch.dart';
import 'stand.dart';
import 'turnier_seite.dart';
import 'verschicken.dart';
import 'werkstatt.dart';

/// Das Rätselkabinett (Route `/kabinett`): ein Schrank mit einer Schublade je Art, darin alle Rätsel der
/// Geschichte und frische aus der [Werkstatt]. Dazu jeden Tag fünf Aufgaben, für alle dieselben.
class KabinettSeite extends StatefulWidget {
  const KabinettSeite({super.key, this.fach, this.aufgabe, this.tag, this.turnier = false, this.leute, required this.zurueck});

  /// Gleich vor dieser Schublade (`?fach=lampen`).
  final String? fach;

  /// Eine geschickte Aufgabe ([Aufgabencode]).
  final String? aufgabe;

  /// Die Runde eines Tages, `heute` oder ein Datum.
  final String? tag;

  /// Gleich zur Aufstellung des Turniers (`?turnier=1`).
  final bool turnier;

  /// So viele treten dabei an, wenn es schon jemand gesagt hat (`?leute=5`, von der Abendkasse).
  final int? leute;
  final String zurueck;

  @override
  State<KabinettSeite> createState() => _KabinettSeiteState();
}

class _KabinettSeiteState extends State<KabinettSeite> with Inhaltholer<KabinettSeite> {
  ({Werkstatt werkstatt, Raetselbuch buch})? _da;
  bool _kaputt = false;
  String? _fach;
  Karte? _karte;
  late bool _turnier = widget.turnier;
  final _turnierSeite = GlobalKey<TurnierSeiteState>();

  /// Steht der Schrank schon da? Dann bleibt er hinter dem Tisch stehen, und auf dem Rückweg malt der Browser nur neu, was
  /// sich geändert hat.
  bool _schrank = false;

  /// Zählt die Aufgaben, damit jede einen frischen Tisch bekommt.
  int _nr = 0;
  final _zufall = math.Random();

  @override
  void initState() {
    super.initState();
    hole(_lade);
  }

  Future<void> _lade() async {
    final (w, b) = await (Werkstatt.laden(sprache.value), Raetselbuch.laden(sprache.value)).wait;
    if (!mounted) return;
    setState(() {
      _da = (werkstatt: w, buch: b);
      if (widget.aufgabe case final code?) {
        final a = Aufgabencode.lies(code, w.frische);
        _kaputt = a == null;
        if (a != null) _karte = FrischeKarte(a);
      } else if (widget.tag case final t?) {
        final tag = Nachtkalender.lies(t);
        _kaputt = tag == null;
        if (tag != null) _naechsteAus(tag);
      } else if (w.faecher.any((f) => f.art == widget.fach)) {
        _fach = widget.fach;
      }
    });
  }

  void _spiele(Karte k) => setState(() {
    _karte = k;
    _nr++;
  });

  /// Die erste offene Aufgabe der Runde. Sind alle gelöst, bleibt der Schrank stehen.
  bool _naechsteAus(DateTime tag) {
    final i = context.read<MetaStore>().kabinett.tag(Nachtkalender.schreibe(tag)).indexOf(0);
    if (i < 0) return false;
    _karte = FrischeKarte(Tagesrunde.vom(tag)[i], tag: tag, stelle: i);
    _nr++;
    return true;
  }

  void _frisch(String art, int stufe) => _spiele(FrischeKarte((art: art, stufe: stufe, saat: _zufall.nextInt(1 << 30))));

  /// Etwas, das lange nicht dran war: je seltener gelöst, desto eher.
  void _ueberrasche() {
    final stand = context.read<MetaStore>().kabinett, arten = [..._da!.werkstatt.frische]..shuffle(_zufall);
    arten.sort((a, b) => stand.frisch(a).compareTo(stand.frisch(b)));
    final art = arten[_zufall.nextInt(6)];
    _frisch(art, math.min(stand.offeneStufe(art), 1 + _zufall.nextInt(4)));
  }

  void _oeffne(String? art) {
    if (art != null) Klang.instanz.spiele('schublade', laut: 0.7);
    setState(() => _fach = art);
  }

  void _zu() => setState(() {
    // Nach einer geschickten Aufgabe liegt die passende Schublade offen.
    if (_karte case FrischeKarte(tag: null, :final art)) _fach ??= art;
    _karte = null;
  });

  /// Was nach dieser Karte kommt.
  VoidCallback? _danach(Karte k) {
    switch (k) {
      case FrischeKarte(:final DateTime tag):
        return () => setState(() {
          if (!_naechsteAus(tag)) _karte = null;
        });
      case FrischeKarte(:final aufgabe):
        return () => _frisch(aufgabe.art, math.min(aufgabe.stufe, context.read<MetaStore>().kabinett.offeneStufe(aufgabe.art)));
      case Geschichtskarte():
        final offen = _offen(k.art), stand = context.read<MetaStore>().kabinett, i = offen.indexWhere((o) => o.kennung == k.kennung);
        final n = [...offen.skip(i + 1), ...offen.take(math.max(i, 0))].where((o) => !stand.stempel.containsKey(o.kennung)).firstOrNull;
        return n == null ? null : () => _spiele(n);
    }
  }

  /// Karten aus Kapiteln, die schon gelöst sind.
  List<Geschichtskarte> _offen(String art) {
    final meta = context.read<MetaStore>();
    return [
      for (final k in _da!.buch.von(art))
        if (meta.ermittlungFertig(k.kapitel) != null || meta.kabinett.stempel.containsKey(k.kennung)) k,
    ];
  }

  void _zurueck() {
    if (_da == null) {
      context.go(widget.zurueck);
    } else if (_turnier) {
      unawaited(_turnierSeite.currentState?.zurueck());
    } else if (_karte != null) {
      _zu();
    } else if (_fach != null) {
      _oeffne(null);
    } else {
      context.go(widget.zurueck);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (weg, _) {
      if (!weg) _zurueck();
    },
    child: AkteThema(akte: 'kabinett', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final da = _da;
    if (da == null) return wartebild(() => context.go(widget.zurueck));
    final vorn = _vorn(da.werkstatt, da.buch);
    if (vorn == null) _schrank = true;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_schrank)
          Offstage(
            offstage: vorn != null,
            child: ExcludeFocus(
              excluding: vorn != null,
              child: TickerMode(enabled: vorn == null, child: _uebersicht(context, da.werkstatt, da.buch)),
            ),
          ),
        ?vorn,
      ],
    );
  }

  /// Was vor dem Schrank liegt: das Turnier, eine Aufgabe oder eine offene Schublade.
  Widget? _vorn(Werkstatt werkstatt, Raetselbuch buch) {
    if (_turnier) return TurnierSeite(key: _turnierSeite, werkstatt: werkstatt, leute: widget.leute, onZu: () => setState(() => _turnier = false));
    if (_karte case final k?) {
      return Spieltisch(key: ValueKey(_nr), karte: k, werkstatt: werkstatt, buch: buch, onZu: _zu, onNochmal: () => _spiele(k), onWeiter: _danach(k));
    }
    if (_fach case final art?) {
      return _Lade(
        key: ValueKey(art),
        fach: werkstatt.fach(art),
        samen: werkstatt.faecher.indexWhere((f) => f.art == art) + 3,
        frisch: werkstatt.frische.contains(art),
        karten: _offen(art),
        buch: buch,
        onKarte: _spiele,
        onFrisch: (stufe) => _frisch(art, stufe),
        onZu: () => _oeffne(null),
      );
    }
    return null;
  }

  /// Eine Schublade braucht frische Aufgaben oder Karten aus der Geschichte.
  static bool _gibtEs(Werkstatt w, Raetselbuch buch, Fach fach) => w.frische.contains(fach.art) || buch.von(fach.art).isNotEmpty;

  Widget _uebersicht(BuildContext context, Werkstatt w, Raetselbuch buch) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), stand = context.watch<MetaStore>().kabinett;
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l.kab_titel, style: s.titel.copyWith(fontSize: breit ? 58 : 36, height: 1.05))),
        const SizedBox(height: 4),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: Text(l.kab_unter, style: s.text.copyWith(fontSize: breit ? 21 : 17, height: 1.3))),
        const SizedBox(height: 6),
        Text(l.kab_stand(stand.stempel.length, buch.gesamt), style: s.text.copyWith(fontSize: breit ? 19 : 16, color: f.akzentHell)),
        const SizedBox(height: 10),
        _Raenge([for (final fach in w.faecher) if (_gibtEs(w, buch, fach)) stand.rang(fach.art, buch.gestempelt(stand, fach.art))], breit: breit),
        if (_kaputt) Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.kab_kaputt, style: s.text.copyWith(color: f.signal, fontSize: breit ? 19 : 16))),
      ],
    );
    final gaeste = [for (final p in w.leute.values) p.look];
    final zusammen = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Einladung(key: const ValueKey('kab-turnier'), titel: l.kab_turnier, text: l.kab_turnier_text, leute: [gaeste[3], gaeste[4], gaeste[2]], breit: breit, onTap: () => setState(() => _turnier = true)),
        const SizedBox(height: MMass.s8),
        _Einladung(key: const ValueKey('kab-wette'), titel: l.wette_titel, text: l.wette_kurz, leute: [gaeste[0], gaeste[5], gaeste[1]], handys: true, breit: breit, onTap: () => context.go(Routes.wettrundeTreffen)),
      ],
    );
    final heute = _heute(context, w, stand, breit), zu = ZuKnopf(onZu: () => context.go(widget.zurueck));
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: RollFlaeche(
          // Wer eine Schublade zumacht, steht wieder an derselben Stelle vor dem Schrank.
          key: const PageStorageKey('schrank'),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1480),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 48 : 12, rand.top + (breit ? 26 : 8), breit ? 48 : 12, rand.bottom + 36),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (breit)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [kopf, const SizedBox(height: MMass.s20), zusammen])),
                          const SizedBox(width: 40),
                          Expanded(child: heute),
                          const SizedBox(width: 8),
                          zu,
                        ],
                      )
                    else ...[
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: kopf), zu]),
                      const SizedBox(height: MMass.s24),
                      heute,
                      const SizedBox(height: MMass.s20),
                      zusammen,
                    ],
                    const SizedBox(height: MMass.s32),
                    Schrank(
                      laden: [
                        for (final fach in w.faecher)
                          if (_gibtEs(w, buch, fach))
                            () {
                              final g = buch.gestempelt(stand, fach.art);
                              return (fach: fach, gestempelt: g, gesamt: buch.von(fach.art).length, rang: stand.rang(fach.art, g));
                            }(),
                      ],
                      schild: (e) => l.kab_fach_stand(e.gestempelt, e.gesamt),
                      semantik: (e) => '${e.fach.name}. ${e.fach.text} ${l.kab_fach_stand(e.gestempelt, e.gesamt)}. ${rangWort(l, e.rang)}',
                      ueberraschung: l.kab_ueberraschung,
                      ueberraschungText: l.kab_ueberraschung_text,
                      onLade: (fach) => _oeffne(fach.art),
                      onUeberraschung: _ueberrasche,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Die Runde von heute auf ihrem Tablett.
  Widget _heute(BuildContext context, Werkstatt w, Kabinettstand stand, bool breit) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context);
    final heute = Nachtkalender.heute, t = Nachtkalender.schreibe(heute), stempel = stand.tag(t), fertig = stand.tagFertig(t), serie = Tagesrunde.serie(stand.tagFertig);
    void los() => setState(() => _naechsteAus(heute));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: MMass.s12,
          children: [
            Text(l.kab_tag_titel, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 26, height: 1.1)),
            Text(DateFormat.MMMMEEEEd(sprache.value).format(heute), style: s.marke.copyWith(fontSize: breit ? 18 : 15.5)),
          ],
        ),
        const SizedBox(height: 3),
        Text(fertig ? l.kab_tag_fertig : l.kab_tag_text, style: s.text.copyWith(fontSize: breit ? 19 : 16, height: 1.3)),
        if (serie > 1) Text(l.kab_tag_serie(serie), style: s.text.copyWith(fontSize: breit ? 19 : 16, color: f.akzentHell)),
        const SizedBox(height: MMass.s12),
        LayoutBuilder(
          // Ein zweiter Weg zum Knopf darunter: Vorgelesen wird nur der.
          builder: (context, box) => ExcludeSemantics(
            child: MTipp(
              onTap: fertig ? null : los,
              child: Tablett(dinge: [for (final a in Tagesrunde.vom(heute)) w.fach(a.art)], stempel: stempel, breite: math.min(box.maxWidth, 560)),
            ),
          ),
        ),
        const SizedBox(height: MMass.s16),
        if (!fertig)
          MKnopf(key: const ValueKey('kab-runde'), text: stempel.any((g) => g > 0) ? l.kab_tag_weiter(stempel.indexOf(0) + 1) : l.kab_tag_los, icon: Icons.extension_rounded, onPressed: los)
        else
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: MMass.s12,
            children: [
              Builder(
                builder: (knopf) => MKnopf(key: const ValueKey('kab-runde-teilen'), text: l.kab_tag_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(verschickeRunde(knopf, heute, stempel, stand.sekunden(t)))),
              ),
              Text(l.kab_zeit(uhrzeit(stand.sekunden(t))), style: s.text.copyWith(fontSize: breit ? 19 : 16)),
            ],
          ),
      ],
    );
  }
}

/// Der Weg zum Spielen mit anderen: drei Stammgäste, die schon warten, reihum an einem Gerät oder jeder am eigenen.
class _Einladung extends StatelessWidget {
  const _Einladung({super.key, required this.titel, required this.text, required this.leute, this.handys = false, required this.breit, required this.onTap});
  final String titel, text;
  final List<LookDef> leute;
  final bool handys, breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context), f = MFarben.von(context), d = breit ? 68.0 : 54.0, b = handys ? d * 0.62 : d;
    return Semantics(
      button: true,
      label: '$titel. $text',
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 620),
          padding: EdgeInsets.fromLTRB(breit ? 16 : 12, 12, 12, 12),
          decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.5)),
          child: Row(
            children: [
              AlsBild(
                rand: 3,
                child: SizedBox(
                  width: d * 2.1,
                  height: d,
                  child: Stack(
                    children: [
                      for (final (i, look) in leute.indexed)
                        Positioned(
                          left: handys ? d * 0.07 + i * d * 0.67 : i * d * 0.55,
                          child: Transform.rotate(
                            angle: handys ? (i - 1) * 0.12 : 0,
                            child: Container(
                              width: b,
                              height: d,
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.center,
                              decoration: handys ? BoxDecoration(color: f.grund, borderRadius: BorderRadius.circular(7)) : BoxDecoration(shape: BoxShape.circle, color: f.grund),
                              foregroundDecoration: handys
                                  ? BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: knaufFarben[3 - i], width: 3))
                                  : BoxDecoration(shape: BoxShape.circle, border: Border.all(color: knaufFarben[3 - i], width: 2.5)),
                              child: OverflowBox(maxWidth: d, maxHeight: d, child: MPortrait(look: look, groesse: d, rahmen: false, kreis: !handys)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)),
                    const SizedBox(height: 2),
                    Text(text, style: s.text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: f.akzent, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

/// Was die Knäufe bedeuten, und wie viele Schubladen schon so weit sind.
class _Raenge extends StatelessWidget {
  const _Raenge(this.raenge, {required this.breit});
  final List<int> raenge;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (var r = 0; r < 4; r++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 15, height: 15, decoration: BoxDecoration(shape: BoxShape.circle, color: knaufFarben[r], border: Border.all(color: f.linieStark))),
              const SizedBox(width: 6),
              Text('${rangWort(l, r)}: ${raenge.where((x) => x == r).length}', style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 15.5)),
            ],
          ),
      ],
    );
  }
}

/// Eine offene Schublade: links, was sie ist und eine frische Aufgabe, rechts die Karten der Geschichte.
class _Lade extends StatefulWidget {
  const _Lade({super.key, required this.fach, required this.samen, required this.frisch, required this.karten, required this.buch, required this.onKarte, required this.onFrisch, required this.onZu});
  final Fach fach;
  final int samen;
  final bool frisch;
  final List<Geschichtskarte> karten;
  final Raetselbuch buch;
  final ValueChanged<Karte> onKarte;
  final ValueChanged<int> onFrisch;
  final VoidCallback onZu;

  @override
  State<_Lade> createState() => _LadeState();
}

class _LadeState extends State<_Lade> {
  static const _schwung = 24;
  int? _stufe;

  /// Wie viele Karten daliegen: Wer eine löst, findet die Schublade danach so wieder, wie sie war.
  late final _platz = 'karten-${widget.fach.art}';
  late int _zeige = PageStorage.maybeOf(context)?.readState(context, identifier: '$_platz-zahl') as int? ?? _schwung;

  void _mehr() {
    setState(() => _zeige += _schwung * 2);
    PageStorage.maybeOf(context)?.writeState(context, _zeige, identifier: '$_platz-zahl');
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), stand = context.watch<MetaStore>().kabinett;
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), art = widget.fach.art;
    final gesamt = widget.buch.von(art).length, g = widget.buch.gestempelt(stand, art), rang = stand.rang(art, g), zu = gesamt - widget.karten.length;
    final offeneStufe = stand.offeneStufe(art), stufe = math.min(_stufe ?? offeneStufe, offeneStufe), text = s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3);
    final titel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(widget.fach.name, style: s.titel.copyWith(fontSize: breit ? 50 : 34, height: 1.05)))),
        const SizedBox(height: 4),
        Text(widget.fach.text, style: text),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, color: knaufFarben[rang], border: Border.all(color: f.linieStark))),
            const SizedBox(width: 8),
            Flexible(child: Text([rangWort(l, rang), if (stand.frisch(art) > 0) l.kab_geloest_mal(stand.frisch(art))].join(' · '), style: text.copyWith(color: f.akzentHell))),
          ],
        ),
      ],
    );
    final bild = Lade(name: widget.fach.name, stand: l.kab_fach_stand(g, gesamt), dinge: [(widget.fach.was, hexFarbe(widget.fach.farbe))], rang: rang, breite: breit ? 300 : 124, samen: widget.samen);
    final frisch = !widget.frisch
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.kab_frisch, style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 24, height: 1.1)),
              const SizedBox(height: 3),
              Text(l.kab_frisch_text, style: text),
              const SizedBox(height: MMass.s12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (var n = 1; n <= Werkstatt.stufen; n++) _Stufe(nr: n, offen: n <= offeneStufe, gewaehlt: n == stufe, onTap: () => setState(() => _stufe = n))],
              ),
              const SizedBox(height: MMass.s16),
              MKnopf(key: const ValueKey('kab-frisch'), text: l.kab_frisch, icon: Icons.auto_awesome_rounded, onPressed: () => widget.onFrisch(stufe)),
            ],
          );
    final karten = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.kab_geschichte, style: s.ueberschrift.copyWith(fontSize: breit ? 30 : 24, height: 1.1)),
        const SizedBox(height: 3),
        Text(zu > 0 ? l.kab_verschlossen(zu) : l.kab_alle_da, style: text),
        const SizedBox(height: MMass.s16),
        LayoutBuilder(
          builder: (context, box) {
            final spalten = math.max(1, (box.maxWidth + 12) ~/ 260), b = (box.maxWidth - (spalten - 1) * 12) / spalten;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final k in widget.karten.take(_zeige)) SizedBox(width: b, child: _Raetselkarte(karte: k, kapitel: widget.buch.kapitel.titel(k.kapitel), guete: stand.stempel[k.kennung] ?? 0, onTap: () => widget.onKarte(k))),
              ],
            );
          },
        ),
        if (widget.karten.length > _zeige)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s16),
            child: MKnopf(text: l.kab_mehr(widget.karten.length - _zeige), art: MKnopfArt.zweit, icon: Icons.expand_more_rounded, onPressed: _mehr),
          ),
      ],
    );
    final zuKnopf = ZuKnopf(onZu: widget.onZu);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: breit
            ? Padding(
                padding: EdgeInsets.only(top: rand.top),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 440,
                      child: RollFlaeche(
                        padding: const EdgeInsets.fromLTRB(48, 26, 24, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [titel, const SizedBox(height: MMass.s24), bild, if (frisch != null) ...[const SizedBox(height: MMass.s32), frisch]],
                        ),
                      ),
                    ),
                    Expanded(child: RollFlaeche(key: PageStorageKey(_platz), padding: const EdgeInsets.fromLTRB(24, 32, 24, 36), child: karten)),
                    Padding(padding: const EdgeInsets.only(top: 20, right: 24), child: zuKnopf),
                  ],
                ),
              )
            : RollFlaeche(
                key: PageStorageKey(_platz),
                padding: EdgeInsets.fromLTRB(16, rand.top + 8, 16, rand.bottom + 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(alignment: Alignment.centerRight, child: zuKnopf),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [bild, const SizedBox(width: 16), Expanded(child: titel)]),
                    if (frisch != null) ...[const SizedBox(height: MMass.s24), frisch],
                    const SizedBox(height: MMass.s32),
                    karten,
                  ],
                ),
              ),
      ),
    );
  }
}

/// Eine Stufe zum Auswählen.
class _Stufe extends StatelessWidget {
  const _Stufe({required this.nr, required this.offen, required this.gewaehlt, required this.onTap});
  final int nr;
  final bool offen, gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return Semantics(
      key: ValueKey('stufe-$nr'),
      button: true,
      enabled: offen,
      selected: gewaehlt,
      label: offen ? l.kab_stufe(nr) : l.kab_stufe_zu(nr),
      excludeSemantics: true,
      onTap: offen ? onTap : null,
      child: MTipp(
        onTap: offen ? onTap : null,
        child: Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: gewaehlt ? f.akzent : f.flaeche, border: Border.all(color: offen ? f.akzent : f.linieStark, width: 2)),
          child: offen
              ? Text('$nr', style: MSchrift.von(context).ueberschrift.copyWith(fontSize: 24, height: 1, color: gewaehlt ? f.grund : f.papier))
              : Icon(Icons.lock_rounded, size: 19, color: f.papierLeise),
        ),
      ),
    );
  }
}

/// Eine Karteikarte: Titel des Rätsels, aus welchem Kapitel, und der Stempel.
class _Raetselkarte extends StatelessWidget {
  const _Raetselkarte({required this.karte, required this.kapitel, required this.guete, required this.onTap});
  final Geschichtskarte karte;
  final String kapitel;
  final int guete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), stil = AkteStil.fuer(karte.kapitel.substring(0, karte.kapitel.lastIndexOf('_')));
    return Semantics(
      button: true,
      label: '${karte.titel}. $kapitel. ${guete == 0 ? l.kab_ungestempelt : stempelWort(l, guete)}',
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: AlsBild(
          rand: 6,
          child: Container(
            constraints: const BoxConstraints(minHeight: 116),
            decoration: BoxDecoration(
              color: MDruck.karteikarte,
              border: Border(top: BorderSide(color: Color.lerp(stil.hintergrund, stil.akzent, 0.4)!, width: 6)),
              boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 6, offset: Offset(1, 3))],
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 9, 12, 42),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(karte.titel, style: MDruckSchrift.text.copyWith(fontSize: 18, height: 1.15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(kapitel, style: MDruckSchrift.leise),
                    ],
                  ),
                ),
                if (guete > 0) Positioned(right: 14, bottom: 9, child: MStempel(text: stempelWort(l, guete), farbe: stempelTinte(guete), groesse: 14, winkel: -0.07)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
