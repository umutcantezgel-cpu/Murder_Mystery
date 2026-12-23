import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geschichte/schattenriss.dart';
import '../klang/geschichte.dart' show Kapitelton;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/gespraechsbuehne.dart' show Gespraechsbuehne;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'bausteine.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'wand.dart';

/// Eine Stelle nach dem ersten Blick: was sich dort noch tun lässt.
class StellenFenster extends StatelessWidget {
  const StellenFenster({super.key, required this.stand, required this.stelle, required this.onGriff, required this.onZu});
  final ErmittlungsStand stand;
  final Stelle stelle;
  final void Function(Handgriff h) onGriff;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    return ErmittlungsFenster(titel: stelle.titel, onZu: onZu, kinder: [
      for (final z in stelle.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z.text, style: s.text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17))),
      for (final h in stand.handgriffe(stelle))
        WahlZeile(h.text, icon: h.raetsel == null ? Icons.pan_tool_alt_outlined : Icons.extension_outlined, erledigt: stand.griffGetan(stelle, h), onTap: () => onGriff(h)),
    ]);
  }
}

/// Gespräch mit einer Person: fragen, etwas zeigen, zur Rede stellen.
class GespraechsFenster extends StatelessWidget {
  const GespraechsFenster({super.key, required this.stand, required this.person, required this.sprecher, required this.onThema, required this.onZeigen, required this.onVerhoer, required this.onZu});
  final ErmittlungsStand stand;
  final String person;
  final Sprecher sprecher;
  final void Function(Thema t) onThema;
  final VoidCallback onZeigen;
  final void Function(Verhoer v) onVerhoer;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final themen = stand.themen(person);
    final verhoer = stand.verhoerMit(person);
    return ErmittlungsFenster(
      titel: sprecher.name,
      unter: sprecher.rolle,
      look: sprecher.look,
      stimmung: verhoer == null ? PortraitStimmung.freundlich : PortraitStimmung.misstrauisch,
      onZu: onZu,
      kinder: [
        for (final t in themen.where((t) => !stand.gefragt(t))) WahlZeile(t.frage, icon: Icons.chat_bubble_outline_rounded, onTap: () => onThema(t)),
        for (final t in themen.where(stand.gefragt)) WahlZeile(t.frage, erledigt: true, onTap: () => onThema(t)),
      ],
      knoepfe: [
        if (stand.gespraechMit(person) != null) MKnopf(text: l.ermittlung_zeigen, art: MKnopfArt.zweit, icon: Icons.back_hand_outlined, onPressed: onZeigen),
        if (verhoer != null) MKnopf(text: l.ermittlung_verhoer, art: MKnopfArt.gefahr, icon: Icons.gavel_rounded, onPressed: () => onVerhoer(verhoer)),
      ],
    );
  }
}

/// Eine Hilfe: Glühbirne und Satz.
class HilfeSatz extends StatelessWidget {
  const HilfeSatz(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: MMass.s12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: 2, right: MMass.s12), child: Icon(Icons.lightbulb_outline_rounded, size: 20, color: MFarben.von(context).akzent)),
            Expanded(child: Text(text, style: MSchrift.von(context).erzaehler.copyWith(fontSize: 18))),
          ],
        ),
      );
}

/// Was gerade schiefging; der Bildschirmleser sagt es an.
class Meldung extends StatelessWidget {
  const Meldung(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: MMass.s12),
        child: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const MSignalstrich(breite: 18),
              const SizedBox(width: MMass.s12),
              Expanded(child: Text(text, style: MSchrift.von(context).text.copyWith(color: MFarben.von(context).akzentHell))),
            ],
          ),
        ),
      );
}

/// Das Notizbuch: alles, was der Detektiv weiß. Mit [onWahl] sucht man etwas zum
/// Vorlegen aus; sonst kann man lesen, Schriftstücke prüfen und Fakten verbinden.
///
/// Am PC liegt links die Liste, rechts das aufgeschlagene Blatt, darunter die Plätze zum Verbinden.
/// Auf dem Handy ist jedes davon eine eigene Seite. Notizen lassen sich überall aufeinander ziehen.
class NotizbuchFenster extends StatefulWidget {
  const NotizbuchFenster({super.key, required this.stand, required this.onZu, required this.onErtrag, this.onWahl, this.frage, this.look, this.stimmung = PortraitStimmung.ruhig, this.sprecher, this.merk});
  final ErmittlungsStand stand;
  final VoidCallback onZu;
  final void Function(Ertrag e) onErtrag;
  final void Function(String fakt)? onWahl;

  /// Worum es beim Vorlegen geht und wem man es zeigt.
  final String? frage;
  final LookDef? look;
  final PortraitStimmung stimmung;

  /// Mit beiden hängt alles an der Fallwand, und die Liste ist der zweite Weg.
  final Sprecher? Function(String wer)? sprecher;
  final WandMerk? merk;

  @override
  State<NotizbuchFenster> createState() => _NotizbuchFensterState();
}

class _NotizbuchFensterState extends State<NotizbuchFenster> {
  FaktArt? _art;
  String? _offen;

  /// Was gerade verbunden werden soll; auf dem Handy `null`, solange man nur liest.
  Set<String>? _verbinden;
  final Set<int> _zeilen = {};
  String? _meldung;

  ErmittlungsStand get stand => widget.stand;

  void _verbinde([Set<String>? was]) {
    final l = L.of(context);
    final fakten = was ?? _verbinden!;
    if (stand.fehltNoch(fakten)) {
      return setState(() {
        _verbinden = {...fakten};
        _meldung = l.ermittlung_fehlt_noch;
      });
    }
    final e = stand.verbinde(fakten);
    setState(() {
      _meldung = e == null ? l.ermittlung_passt_nicht : null;
      _verbinden = null;
    });
    if (e != null) widget.onErtrag(e);
  }

  void _legeDazu(String id) => setState(() {
        _meldung = null;
        (_verbinden ??= {}).add(id);
      });

  void _schlageAuf(String? id) {
    if (id != null) stand.gelesen(id);
    setState(() {
      _offen = id;
      _zeilen.clear();
      _meldung = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (widget.onWahl case final w?) {
      return ErmittlungsFenster(
        titel: widget.frage ?? l.ermittlung_womit,
        unter: l.ermittlung_womit,
        look: widget.look,
        stimmung: widget.stimmung,
        onZu: widget.onZu,
        oben: _filter(l),
        kinder: [
          if (stand.notizbuch.isEmpty) Text(l.ermittlung_notizbuch_leer, style: MSchrift.von(context).text),
          for (final x in _sicht) WahlZeile(x.titel, key: ValueKey('fakt-${x.id}'), icon: faktZeichen(x.art), unter: x.text.isEmpty ? null : x.text, onTap: () => w(x.id)),
        ],
      );
    }
    if (widget.merk case final m? when widget.sprecher != null && !m.liste) return _alsWand(l, m);
    return MRahmen.doppelseite(context) ? _doppelt(l) : _einfach(l);
  }

  List<Fakt> get _sicht => [for (final x in stand.notizbuch.reversed) if (_art == null || x.art == _art) x];

  Widget _filter(L l) => Padding(
        padding: const EdgeInsets.only(top: MMass.s12),
        child: Wrap(spacing: MMass.s8, runSpacing: MMass.s4, children: [
          for (final a in [null, ...FaktArt.values])
            if (a == null || stand.notizbuch.any((x) => x.art == a))
              Wortkarte(
                switch (a) { null => l.ermittlung_alles, FaktArt.ding => l.ermittlung_dinge, FaktArt.aussage => l.ermittlung_aussagen, FaktArt.schrift => l.ermittlung_schriften, FaktArt.gedanke => l.ermittlung_gedanken },
                gewaehlt: _art == a,
                onTap: () => setState(() => _art = a),
              ),
        ]),
      );

  /// Eine Notiz der Liste: antippen zum Lesen oder Dazulegen, ziehen zum Verbinden.
  Widget _notiz(Fakt x, {required bool gewaehlt, String? unter, required VoidCallback onTap}) => Ablage<String>(
        nimmt: (d) => d != x.id,
        onAblegen: (d) => _verbinde({d, x.id}),
        child: Ziehbar(
          data: x.id,
          schild: x.titel,
          child: WahlZeile(x.titel, key: ValueKey('fakt-${x.id}'), icon: faktZeichen(x.art), unter: unter, neu: stand.neu(x.id), gewaehlt: gewaehlt, onTap: onTap),
        ),
      );

  // --- Fallwand --------------------------------------------------------------------

  final _wand = GlobalKey<FallwandState>();

  /// Von dieser Karte geht ein Faden aus, die zweite wird noch gesucht.
  String? _faden;

  Widget _wechsel(L l, WandMerk m) => MKnopf(
        text: m.liste ? l.fallwand : l.ermittlung_liste,
        art: MKnopfArt.leise,
        icon: m.liste ? Icons.push_pin_outlined : Icons.format_list_bulleted_rounded,
        onPressed: () => setState(() {
          m.liste = !m.liste;
          _faden = _offen = _meldung = _verbinden = null;
        }),
      );

  bool? _spanne(Set<String> fakten) {
    final l = L.of(context);
    if (stand.fehltNoch(fakten)) {
      setState(() => _meldung = l.ermittlung_fehlt_noch);
      return null;
    }
    final e = stand.verbinde(fakten);
    setState(() {
      _offen = null;
      _meldung = e == null ? l.ermittlung_passt_nicht : null;
    });
    if (e == null) return false;
    Klang.instanz.spiele('stempel');
    // Erst zittert der Faden aus, dann kommt der Gedanke.
    Future.delayed(MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 720), () {
      if (mounted) widget.onErtrag(e);
    });
    return true;
  }

  void _karte(String id) {
    if (_faden case final von?) {
      setState(() => _faden = null);
      if (von != id) _wand.currentState?.verbinde(von, id);
      return;
    }
    Klang.instanz.spiele('blatt');
    _schlageAuf(_offen == id ? null : id);
  }

  Widget _alsWand(L l, WandMerk m) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final rand = MediaQuery.paddingOf(context);
    final offen = _offen == null ? null : stand.fakt(_offen!);
    final kopf = rand.top + (breit ? 112.0 : 84.0);
    final hoehe = MediaQuery.sizeOf(context).height;
    final hinweis = _faden != null ? l.ermittlung_faden_wohin : _meldung;
    return MFokusFang(
      onZurueck: () {
        if (_faden == null && _offen == null) return widget.onZu();
        setState(() => _faden = _offen = null);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          Fallwand(
            key: _wand,
            stand: stand,
            sprecher: widget.sprecher!,
            merk: m,
            offen: _offen,
            faden: _faden,
            oben: kopf,
            rechts: breit && offen != null ? 560 : 0,
            unten: !breit && offen != null ? hoehe * 0.5 : 0,
            onKarte: _karte,
            onVerbinde: _spanne,
          ),
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: SizedBox(
                height: kopf + 36,
                width: double.infinity,
                child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund, f.grund.withValues(alpha: 0.86), f.grund.withValues(alpha: 0)], stops: const [0, 0.6, 1]))),
              ),
            ),
          ),
          Positioned(
            left: breit ? 40 : MMass.s16,
            right: breit ? 90 : 64,
            top: rand.top + (breit ? 18 : 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Die Hilfen der Kapitel sprechen vom Notizbuch.
                      Text(l.ermittlung_notizbuch, style: s.knopf.copyWith(fontSize: breit ? 20 : 15, height: 1.1, color: f.akzentHell)),
                      Semantics(header: true, child: MGanzeWorte(l.fallwand, stil: s.titel.copyWith(fontSize: breit ? 52 : 32, height: 1.05))),
                    ],
                  ),
                ),
                SizedBox(width: breit ? MMass.s20 : MMass.s8),
                _wechsel(l, m),
              ],
            ),
          ),
          if (offen != null) breit ? _blattRechts(l, offen) : _blattUnten(l, offen, hoehe * 0.5),
          if (hinweis != null && (offen == null || _faden != null))
            Positioned(
              left: MMass.s16,
              right: MMass.s16,
              bottom: rand.bottom + MMass.s20,
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(color: _faden != null ? f.signal : f.flaecheHoch, shape: const MSchraege(), shadows: const [BoxShadow(color: Color(0x99000000), blurRadius: 18, offset: Offset(0, 6))]),
                    child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 32, 13), child: Text(hinweis, style: s.text.copyWith(color: _faden != null ? f.signalAuf : f.papier))),
                  ),
                ),
              ),
            ),
          Positioned(top: rand.top + (breit ? MMass.s20 : MMass.s8), right: breit ? MMass.s20 : MMass.s8, child: ZuKnopf(onZu: widget.onZu)),
        ],
      ),
    );
  }

  List<Widget> _blattKnoepfe(L l, Fakt offen) => [
        ?_pruefKnopf(l, offen),
        if (stand.notizbuch.length > 1)
          MKnopf(
            text: l.ermittlung_faden_spannen,
            art: _pruefKnopf(l, offen) == null ? MKnopfArt.haupt : MKnopfArt.zweit,
            icon: Icons.hub_outlined,
            onPressed: () => setState(() {
              _faden = offen.id;
              _offen = _meldung = null;
            }),
          ),
        MKnopf(text: l.ermittlung_schliessen, art: MKnopfArt.leise, onPressed: () => _schlageAuf(null)),
      ];

  Widget _blattRechts(L l, Fakt offen) {
    final f = MFarben.von(context);
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: 620,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: LinearGradient(colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.95), f.grund], stops: const [0, 0.14, 1])),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(104, 96, 40, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: RollFlaeche(
                    key: ValueKey('blatt-${offen.id}'),
                    padding: const EdgeInsets.only(right: MMass.s12, bottom: MMass.s20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      MGanzeWorte(offen.titel, stil: MSchrift.von(context).titel.copyWith(fontSize: 38)),
                      const SizedBox(height: MMass.s12),
                      ..._blatt(l, offen),
                      if (_meldung case final m?) Meldung(m),
                    ]),
                  ),
                ),
                const SizedBox(height: MMass.s12),
                Wrap(spacing: MMass.s12, runSpacing: MMass.s8, children: _blattKnoepfe(l, offen)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _blattUnten(L l, Fakt offen, double hoch) {
    final f = MFarben.von(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: hoch),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: f.grund,
            border: Border(top: BorderSide(color: f.signal, width: 4)),
            boxShadow: const [BoxShadow(color: Color(0xAA000000), blurRadius: 30, offset: Offset(0, -8))],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s12, MMass.s16, MMass.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: RollFlaeche(
                      key: ValueKey('blatt-${offen.id}'),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                        MGanzeWorte(offen.titel, stil: MSchrift.von(context).titel.copyWith(fontSize: 25)),
                        const SizedBox(height: MMass.s8),
                        ..._blatt(l, offen),
                      ]),
                    ),
                  ),
                  const SizedBox(height: MMass.s12),
                  Wrap(spacing: MMass.s8, runSpacing: MMass.s4, children: _blattKnoepfe(l, offen)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Handy: eine Seite nach der anderen ----------------------------------------

  Widget _einfach(L l) {
    final offen = _offen == null ? null : stand.fakt(_offen!);
    if (offen != null) {
      return ErmittlungsFenster(titel: offen.titel, onZu: () => _schlageAuf(null), kinder: _blatt(l, offen), knoepfe: [?_pruefKnopf(l, offen)]);
    }
    final verbinden = _verbinden;
    final genug = stand.notizbuch.length > 1;
    return ErmittlungsFenster(
      titel: l.ermittlung_notizbuch,
      unter: verbinden != null ? l.ermittlung_verbinden_anleitung : (genug ? l.ermittlung_ziehen : null),
      onZu: widget.onZu,
      oben: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        if (widget.merk case final m? when verbinden == null) Align(alignment: Alignment.centerLeft, child: _wechsel(l, m)),
        _filter(l),
        if (verbinden != null) _plaetze(l, verbinden),
        if (_meldung case final m?) Meldung(m),
      ]),
      kinder: [
        if (stand.notizbuch.isEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(l.ermittlung_notizbuch_leer, style: MSchrift.von(context).text)),
        for (final x in _sicht)
          _notiz(
            x,
            gewaehlt: verbinden?.contains(x.id) ?? false,
            unter: verbinden == null || x.text.isEmpty ? null : x.text,
            onTap: () {
              if (verbinden == null) return _schlageAuf(x.id);
              setState(() {
                _meldung = null;
                if (!verbinden.remove(x.id)) verbinden.add(x.id);
              });
            },
          ),
      ],
      knoepfe: [
        if (verbinden == null)
          MKnopf(text: l.ermittlung_verbinden, art: MKnopfArt.zweit, icon: Icons.hub_outlined, onPressed: genug ? () => setState(() => _verbinden = {}) : null)
        else ...[
          MKnopf(text: l.ermittlung_abbrechen, art: MKnopfArt.leise, onPressed: () => setState(() => _verbinden = _meldung = null)),
          MKnopf(text: l.ermittlung_passt_zusammen, icon: Icons.hub_outlined, onPressed: verbinden.length < 2 ? null : _verbinde),
        ],
      ],
    );
  }

  // --- PC: Liste und Blatt nebeneinander -----------------------------------------

  Widget _doppelt(L l) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final sicht = _sicht;
    final offen = (_offen == null ? null : stand.fakt(_offen!)) ?? sicht.firstOrNull;
    final verbinden = _verbinden ?? const <String>{};
    return MFokusFang(
      onZurueck: widget.onZu,
      child: ColoredBox(
        color: f.grund.withValues(alpha: 0.9),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(56, 36, 56, 36),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 460,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
                          const SizedBox(height: 10),
                          Semantics(header: true, child: MGanzeWorte(l.ermittlung_notizbuch, stil: s.titel.copyWith(fontSize: 52))),
                          if (widget.merk case final m?) Align(alignment: Alignment.centerLeft, child: _wechsel(l, m)),
                          _filter(l),
                          const SizedBox(height: MMass.s8),
                          Expanded(
                            child: sicht.isEmpty
                                ? Text(l.ermittlung_notizbuch_leer, style: s.text)
                                : RollFlaeche(
                                    padding: const EdgeInsets.only(right: MMass.s12, bottom: MMass.s16),
                                    child: Column(children: [for (final x in sicht) _notiz(x, gewaehlt: x.id == offen?.id, onTap: () => _schlageAuf(x.id))]),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 56),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: offen == null
                                ? const SizedBox.shrink()
                                : Align(
                                    alignment: Alignment.topLeft,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 760),
                                      child: RollFlaeche(
                                        key: ValueKey('blatt-${offen.id}'),
                                        padding: const EdgeInsets.only(top: 60, right: MMass.s20, bottom: MMass.s20),
                                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                          MGanzeWorte(offen.titel, stil: s.titel.copyWith(fontSize: 40)),
                                          const SizedBox(height: MMass.s12),
                                          ..._blatt(l, offen),
                                          const SizedBox(height: MMass.s16),
                                          Align(alignment: Alignment.centerLeft, child: _pruefKnopf(l, offen) ?? const SizedBox.shrink()),
                                        ]),
                                      ),
                                    ),
                                  ),
                          ),
                          if (stand.notizbuch.length > 1) _verbindung(l, verbinden, offen),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(top: MMass.s20, right: MMass.s20, child: ZuKnopf(onZu: widget.onZu)),
            ],
          ),
        ),
      ),
    );
  }

  /// Unten am PC: die Plätze zum Verbinden mit ihren Knöpfen.
  Widget _verbindung(L l, Set<String> verbinden, Fakt? offen) {
    final s = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(color: MFarben.von(context).linieStark),
        const SizedBox(height: MMass.s8),
        Text(l.ermittlung_faden, style: s.ueberschrift),
        Text(l.ermittlung_ziehen, style: s.leise.copyWith(fontSize: 16)),
        _plaetze(l, verbinden),
        if (_meldung case final m?) Meldung(m),
        const SizedBox(height: MMass.s12),
        Row(children: [
          MKnopf(text: l.ermittlung_passt_zusammen, icon: Icons.hub_outlined, onPressed: verbinden.length < 2 ? null : _verbinde),
          const SizedBox(width: MMass.s12),
          if (offen != null && !verbinden.contains(offen.id)) MKnopf(text: l.ermittlung_dazu, art: MKnopfArt.leise, icon: Icons.add_rounded, onPressed: () => _legeDazu(offen.id)),
        ]),
      ],
    );
  }

  /// Zwei Plätze, und einer mehr, sobald sie voll sind.
  Widget _plaetze(L l, Set<String> verbinden) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final voll = verbinden.toList();
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s12),
      child: Row(
        children: [
          for (var i = 0; i < math.max(2, voll.length); i++) ...[
            if (i > 0) Padding(padding: const EdgeInsets.symmetric(horizontal: MMass.s4), child: Icon(Icons.add_rounded, color: f.akzent)),
            Expanded(
              child: Ablage<String>(
                nimmt: (d) => !verbinden.contains(d),
                onAblegen: _legeDazu,
                child: InkWell(
                  onTap: i < voll.length ? () => setState(() => _verbinden = {...verbinden}..remove(voll[i])) : null,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.fromLTRB(12, 6, 22, 6),
                    decoration: ShapeDecoration(
                      color: i < voll.length ? Color.alphaBlend(f.akzentSchwach, f.flaecheHoch) : Colors.transparent,
                      shape: MSchraege(side: BorderSide(color: i < voll.length ? f.akzent : f.linieStark)),
                    ),
                    child: Text(
                      i < voll.length ? stand.fakt(voll[i])?.titel ?? '' : l.ermittlung_leerer_platz,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: i < voll.length ? s.text.copyWith(height: 1.2) : s.leise,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --- Ein Blatt -----------------------------------------------------------------

  List<Widget> _blatt(L l, Fakt x) {
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final p = x.pruefung;
    final pruefbar = stand.pruefbar(x.id);
    final riss = x.id.startsWith('riss_') ? x.id.substring(5) : null;
    return [
      if (x.text.isNotEmpty) Text(x.text, style: s.text.copyWith(fontSize: breit ? 21 : 18)),
      if (schattenrisse.containsKey(riss)) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Align(alignment: Alignment.centerLeft, child: Schattenriss(wer: riss!, breite: 220))),
      if (x.zeilen.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: MMass.s16),
          child: MBlatt(
            echt: true,
            samen: x.id.length * 7 + x.zeilen.length,
            knick: x.zeilen.length > 9,
            padding: EdgeInsets.symmetric(horizontal: breit ? 30 : 18, vertical: 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final (i, z) in x.zeilen.indexed) _schriftzeile(x, i, z, pruefbar)]),
          ),
        ),
      if (p != null && stand.geprueft(x.id)) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(p.text, style: s.erzaehler)),
      if (pruefbar) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Text(p!.frage, style: s.ueberschrift.copyWith(fontSize: breit ? 23 : 19))),
      if (_meldung case final m? when !breit) Meldung(m),
    ];
  }

  Widget? _pruefKnopf(L l, Fakt x) => !stand.pruefbar(x.id)
      ? null
      : MKnopf(
          text: l.ermittlung_anstreichen,
          icon: Icons.edit_outlined,
          onPressed: _zeilen.isEmpty
              ? null
              : () {
                  final e = stand.pruefe(x.id, _zeilen);
                  setState(() {
                    _meldung = e == null ? l.ermittlung_nicht_die_stelle : null;
                    _zeilen.clear();
                  });
                  if (e != null) widget.onErtrag(e);
                },
        );

  Widget _schriftzeile(Fakt x, int i, String z, bool pruefbar) {
    final angestrichen = _zeilen.contains(i) || ((x.pruefung?.loesung.contains(i) ?? false) && stand.geprueft(x.id));
    return Semantics(
      button: pruefbar,
      selected: angestrichen,
      child: MouseRegion(
        cursor: pruefbar ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: pruefbar ? () => setState(() => _zeilen.contains(i) ? _zeilen.remove(i) : _zeilen.add(i)) : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: pruefbar ? 40 : 0),
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: CustomPaint(
                painter: angestrichen ? const _Textmarker() : null,
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), child: Text(z, style: MDruckSchrift.maschine.copyWith(fontSize: MRahmen.doppelseite(context) ? 17 : 15))),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Strich mit dem Textmarker, freihändig.
class _Textmarker extends CustomPainter {
  const _Textmarker();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.24)
        ..lineTo(size.width, h * 0.14)
        ..lineTo(size.width - 5, h * 0.86)
        ..lineTo(3, h * 0.92)
        ..close(),
      Paint()..color = const Color(0x8CFFC531),
    );
  }

  @override
  bool shouldRepaint(_Textmarker alt) => false;
}

/// Ziele des Kapitels mit Hilfen von vage bis deutlich.
class ZieleFenster extends StatelessWidget {
  const ZieleFenster({super.key, required this.stand, required this.onZu});
  final ErmittlungsStand stand;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final (da, alle) = stand.amRand;
    // Was offen ist, steht oben.
    final ziele = [...stand.ziele.where((z) => !stand.erreicht(z)), ...stand.ziele.where(stand.erreicht)];
    return ErmittlungsFenster(titel: stand.kapitel.titel, unter: l.ermittlung_ziele, onZu: onZu, breite: 720, kinder: [
      for (final z in ziele)
        Padding(
          padding: const EdgeInsets.only(top: MMass.s16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: DecoratedBox(
                decoration: ShapeDecoration(color: stand.erreicht(z) ? Colors.transparent : f.signal, shape: const MSchraege(schraege: 6)),
                child: SizedBox.square(dimension: 24, child: stand.erreicht(z) ? Icon(Icons.check_rounded, size: 22, color: f.papierLeise) : null),
              ),
            ),
            const SizedBox(width: MMass.s16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(z.text, style: s.text.copyWith(fontSize: stand.erreicht(z) ? 17 : (breit ? 22 : 19), height: 1.25, color: stand.erreicht(z) ? f.papierLeise : f.papier)),
                if (!stand.erreicht(z)) ...[
                  for (final h in stand.hilfen(z)) HilfeSatz(h),
                  if (stand.mehrHilfe(z))
                    MKnopf(text: stand.hilfen(z).isEmpty ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe, art: MKnopfArt.leise, icon: Icons.lightbulb_outline_rounded, onPressed: () => stand.hilf(z)),
                ],
              ]),
            ),
          ]),
        ),
      if (stand.offeneSchluesse > 0) Padding(padding: const EdgeInsets.only(top: MMass.s20), child: Text(l.ermittlung_offene_schluesse(stand.offeneSchluesse), style: s.leise.copyWith(fontSize: 17))),
      if (alle > 0) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(l.ermittlung_am_rand(da, alle), style: s.leise.copyWith(fontSize: 17))),
    ]);
  }
}

/// Räume der Karte zum schnellen Wechseln: wer dort ist und ob es noch etwas gibt.
class OrteFenster extends StatelessWidget {
  const OrteFenster({super.key, required this.raeume, required this.onGeh, required this.onZu});
  final List<({String id, String name, bool hier, List<Sprecher> leute, List<({String name, VoidCallback los})> wege, bool offen})> raeume;
  final void Function(String raum) onGeh;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget raum(({String id, String name, bool hier, List<Sprecher> leute, List<({String name, VoidCallback los})> wege, bool offen}) r) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            WahlZeile(
              r.name,
              icon: r.hier ? Icons.my_location_rounded : Icons.place_outlined,
              unter: r.leute.isEmpty ? null : r.leute.map((p) => p.name).join(', '),
              neu: r.offen,
              gewaehlt: r.hier,
              hinten: r.leute.isEmpty
                  ? null
                  : ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.only(left: MMass.s8),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          for (final p in r.leute.take(3)) Align(widthFactor: 0.72, child: MPortrait(look: p.look, groesse: 44, akzent: sprecherFarbe(p.look))),
                        ]),
                      ),
                    ),
              onTap: r.hier ? null : () => onGeh(r.id),
            ),
            if (r.wege.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: MMass.s32, top: MMass.s4),
                child: Wrap(spacing: MMass.s8, children: [for (final w in r.wege) MKnopf(text: w.name, art: MKnopfArt.leise, onPressed: w.los)]),
              ),
          ],
        );
    final breit = MRahmen.doppelseite(context) && raeume.length > 5;
    return ErmittlungsFenster(titel: l.ermittlung_wohin, onZu: onZu, breite: breit ? 1000 : 620, kinder: [
      if (!breit)
        for (final r in raeume) raum(r)
      else
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final seite in [0, 1]) ...[
            if (seite == 1) const SizedBox(width: MMass.s20),
            Expanded(child: Column(children: [for (final (i, r) in raeume.indexed) if (i % 2 == seite) raum(r)])),
          ],
        ]),
    ]);
  }
}

/// Eine Entscheidung. Schließen gibt es nicht: Die Geschichte wartet.
class WahlFenster extends StatelessWidget {
  const WahlFenster({super.key, required this.wahl, required this.onWahl, this.marke, this.look, this.gewaehlt, this.hinten, this.unten = const [], this.aktionen = const []});
  final Wahl wahl;

  /// Kleine Zeile über der Frage; ohne Angabe „Deine Entscheidung“.
  final String? marke;

  /// Wer auf die Antwort wartet.
  final LookDef? look;
  final void Function(WahlOption o) onWahl;

  /// Wofür man selbst gestimmt hat, wenn eine Runde entscheidet, und wer noch dafür ist.
  final String? gewaehlt;
  final Widget? Function(WahlOption o)? hinten;
  final List<Widget> unten;
  final List<Widget> aktionen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final breit = MRahmen.doppelseite(context);
    return MFokusFang(
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: ColoredBox(color: f.grund.withValues(alpha: 0.62))),
          MFilmszene(
            durchsichtig: true,
            marke: marke ?? L.of(context).ermittlung_entscheidung,
            titel: wahl.frage,
            textBreite: 1100,
            aktionen: aktionen,
            figuren: look == null ? null : Gespraechsbuehne(sprecher: look!, farbe: sprecherFarbe(look!), stimmung: PortraitStimmung.misstrauisch),
            text: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              for (final o in wahl.optionen)
                WahlZeile(o.text, icon: Icons.call_split_rounded, gewaehlt: gewaehlt == o.id, hinten: hinten?.call(o), stil: MSchrift.von(context).erzaehler.copyWith(fontSize: breit ? 24 : 19), onTap: () => onWahl(o)),
              ...unten,
            ]),
          ),
        ],
      ),
    );
  }
}

/// Der Bericht auf echtem Papier: Lücken antippen und mit Wörtern aus dem Fall füllen, oder die
/// Wörter gleich in die Lücken ziehen.
class BerichtFenster extends StatefulWidget {
  const BerichtFenster({super.key, required this.stand, required this.onRichtig, required this.onZu});
  final ErmittlungsStand stand;
  final VoidCallback onRichtig, onZu;

  @override
  State<BerichtFenster> createState() => _BerichtFensterState();
}

class _BerichtFensterState extends State<BerichtFenster> {
  late String? _luecke = _ersteFreie;
  String? _meldung;

  static final _marke = RegExp(r'\{([a-z0-9_]+)\}');

  /// Die erste leere Lücke in der Reihenfolge, in der man liest.
  String? get _ersteFreie => [
        for (final satz in widget.stand.kapitel.bericht!.saetze) ..._marke.allMatches(satz).map((m) => m.group(1)!),
      ].where((k) => widget.stand.eingesetzt(k) == null).firstOrNull;

  void _setze(String luecke, int wort) => setState(() {
        widget.stand.setzeEin(luecke, wort);
        _meldung = null;
        _luecke = _ersteFreie;
      });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final stand = widget.stand;
    final b = stand.kapitel.bericht!;
    final hilfen = stand.hilfenGelesen('bericht');
    final breit = MRahmen.doppelseite(context);
    return ErmittlungsFenster(
      titel: b.titel,
      unter: l.ermittlung_bericht_anleitung,
      breite: 860,
      onZu: widget.onZu,
      kinder: [
        const SizedBox(height: MMass.s8),
        MBlatt(
          echt: true,
          klammer: true,
          samen: b.titel.length,
          padding: EdgeInsets.fromLTRB(breit ? 40 : 18, 34, breit ? 40 : 18, 26),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final satz in b.saetze)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s12),
                child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  for (final (i, teil) in _teile(satz).indexed)
                    if (i.isEven)
                      for (final w in teil.split(' ').where((w) => w.isNotEmpty)) Text('$w ', style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17))
                    else
                      _feld(teil, b, breit),
                ]),
              ),
          ]),
        ),
        if (_meldung case final m?) Meldung(m),
        for (final h in b.hilfen.take(hilfen)) HilfeSatz(h),
      ],
      unten: _luecke == null ? null : _woerter(b, _luecke!),
      knoepfe: [
        if (hilfen < b.hilfen.length) MKnopf(text: hilfen == 0 ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe, art: MKnopfArt.leise, onPressed: () => stand.hilfGelesen('bericht')),
        MKnopf(
          text: l.ermittlung_einreichen,
          icon: Icons.task_alt_rounded,
          onPressed: !stand.berichtVoll
              ? null
              : () {
                  final falsch = stand.reicheEin();
                  if (falsch == 0) {
                    Kapitelton.bericht();
                    return widget.onRichtig();
                  }
                  Kapitelton.daneben();
                  setState(() => _meldung = l.ermittlung_bericht_falsch(falsch));
                },
        ),
      ],
    );
  }

  /// Die Wörter zur offenen Lücke bleiben unter dem Blatt stehen.
  Widget _woerter(Bericht b, String offen) {
    final liste = b.luecken[offen]!.liste;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.26),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: MMass.s12),
        child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [
          for (final (i, w) in widget.stand.woerter(liste))
            Ziehbar(
              data: (liste: liste, wort: i),
              schild: w.text,
              child: Wortkarte(w.text, gewaehlt: widget.stand.eingesetzt(offen) == i, onTap: () => _setze(offen, i)),
            ),
        ]),
      ),
    );
  }

  static List<String> _teile(String satz) {
    final aus = <String>[];
    var ab = 0;
    for (final m in _marke.allMatches(satz)) {
      aus
        ..add(satz.substring(ab, m.start))
        ..add(m.group(1)!);
      ab = m.end;
    }
    return aus..add(satz.substring(ab));
  }

  Widget _feld(String luecke, Bericht b, bool breit) {
    final i = widget.stand.eingesetzt(luecke);
    final liste = b.luecken[luecke]!.liste;
    final wort = i == null ? null : b.listen[liste]![i].text;
    final offen = _luecke == luecke;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      child: Ablage<({String liste, int wort})>(
        nimmt: (d) => d.liste == liste,
        onAblegen: (d) => _setze(luecke, d.wort),
        child: Material(
          color: offen ? const Color(0x73FFC531) : MDruck.tinte.withValues(alpha: wort == null ? 0.07 : 0),
          shape: Border(bottom: BorderSide(color: offen ? MDruck.rot : MDruck.tinteLeise, width: offen ? 2.4 : 1.4)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('luecke-$luecke'),
            onTap: () => setState(() => _luecke = offen ? null : luecke),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40, minWidth: 92),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(wort ?? ' ', semanticsLabel: wort ?? L.of(context).ermittlung_luecke, textAlign: TextAlign.center, style: MDruckSchrift.hand.copyWith(fontSize: breit ? 27 : 23)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Das Kapitel ist geschafft: Titel wie am Ende eines Films, darunter gehen die Sterne auf.
class EndeFenster extends StatelessWidget {
  const EndeFenster({super.key, required this.stand, required this.onWeiter, required this.onZurueck, this.onRadio, this.hinweis});
  final ErmittlungsStand stand;

  /// Nächstes Kapitel; `null`, wenn es keines gibt.
  final VoidCallback? onWeiter;

  /// Nach einer Akte läuft erst das Nachtradio, dann geht es weiter.
  final VoidCallback? onRadio;
  final VoidCallback onZurueck;

  /// Was die Runde gerade abwartet.
  final String? hinweis;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final (da, alle) = stand.amRand;
    const schatten = [Shadow(color: Color(0xCC000000), blurRadius: 18)];
    Widget stern(int i) => TweenAnimationBuilder<double>(
          tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
          duration: Duration(milliseconds: 700 + 350 * i),
          curve: Interval(0.35 + 0.12 * i, 1, curve: Curves.elasticOut),
          builder: (context, t, kind) => Transform.scale(scale: t.clamp(0, 1.3), child: kind),
          child: Icon(i < stand.sterne ? Icons.star_rounded : Icons.star_outline_rounded, size: breit ? 96 : 68, color: i < stand.sterne ? f.akzent : f.papierLeise.withValues(alpha: 0.5), shadows: schatten),
        );
    return MFokusFang(
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: ColoredBox(color: f.grund.withValues(alpha: 0.74))),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: breit ? 80 : MMass.s20, vertical: MMass.s24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 2 * MMass.s24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1000),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const MSignalstrich(breite: 70, hoehe: 9),
                          const SizedBox(height: MMass.s16),
                          Semantics(header: true, child: MGanzeWorte(l.ermittlung_geschafft(stand.kapitel.titel), textAlign: TextAlign.center, minimum: 24, stil: s.titel.copyWith(fontSize: breit ? 84 : 44, height: 1, shadows: schatten))),
                          const SizedBox(height: MMass.s20),
                          Semantics(label: l.ermittlung_sterne(stand.sterne), child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 3; i++) stern(i)])),
                          const SizedBox(height: MMass.s16),
                          Text(l.ermittlung_dauer((stand.sekunden / 60).round()), textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 19)),
                          if (alle > 0) Text(l.ermittlung_am_rand(da, alle), textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 19)),
                          if (hinweis case final h?) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(h, textAlign: TextAlign.center, style: s.erzaehler)),
                          const SizedBox(height: MMass.s32),
                          Wrap(
                            spacing: MMass.s16,
                            runSpacing: MMass.s12,
                            alignment: WrapAlignment.center,
                            children: [
                              MKnopf(text: l.ermittlung_zur_uebersicht, art: onWeiter == null && onRadio == null ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: onZurueck),
                              if (onRadio != null)
                                MKnopf(text: l.geschichte_einschalten, icon: Icons.radio_rounded, onPressed: onRadio)
                              else if (onWeiter != null)
                                MKnopf(text: l.ermittlung_naechstes, icon: Icons.chevron_right_rounded, onPressed: onWeiter),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
