import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show KeyEvent, KeyUpEvent, LogicalKeyboardKey;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../geschichte/schattenriss.dart';
import '../klang/geschichte.dart' show Kapitelton;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart' show PortraitStimmung;
import 'bausteine.dart';
import 'kapitel.dart';
import 'plan.dart';
import 'stand.dart';
import 'vorlegen.dart';
import 'wand.dart';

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
  const NotizbuchFenster({super.key, required this.stand, required this.onZu, required this.onErtrag, this.onWahl, this.frage, this.look, this.stimmung = PortraitStimmung.ruhig, this.gezeigt, this.zuerst, this.sprecher, this.merk});
  final ErmittlungsStand stand;
  final VoidCallback onZu;
  final void Function(Ertrag e) onErtrag;
  final void Function(String fakt)? onWahl;

  /// Worum es beim Vorlegen geht und wem man es zeigt.
  final String? frage;
  final LookDef? look;
  final PortraitStimmung stimmung;

  /// Hat die Person das schon gesehen?
  final bool Function(String fakt)? gezeigt;

  /// Beim Vorlegen: die Karte, die zuerst vorn liegt.
  final String? zuerst;

  /// Mit beiden hängt alles an der Fallwand, und die Liste ist der zweite Weg.
  final Sprecher? Function(String wer)? sprecher;
  final WandMerk? merk;

  @override
  State<NotizbuchFenster> createState() => _NotizbuchFensterState();
}

class _NotizbuchFensterState extends State<NotizbuchFenster> {
  FaktArt? _art;
  String? _offen;

  /// Beim Vorlegen lieber die Liste statt der Karten in der Hand.
  bool _alsListe = false;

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
      final sprecher = widget.sprecher, look = widget.look;
      // Der Bildschirmleser und sehr große Schrift bekommen die Liste, alle anderen die Karten.
      final karten = sprecher != null && look != null && _sicht.isNotEmpty && !MediaQuery.accessibleNavigationOf(context) && MediaQuery.textScalerOf(context).scale(10) <= 15 && MediaQuery.sizeOf(context).height >= 520;
      final knopf = !karten ? null : MKnopf(
        text: _alsListe ? l.ermittlung_karten : l.ermittlung_liste,
        art: MKnopfArt.leise,
        icon: _alsListe ? Icons.style_outlined : Icons.format_list_bulleted_rounded,
        onPressed: () => setState(() => _alsListe = !_alsListe),
      );
      if (karten && !_alsListe) {
        return VorlegenFenster(
          stand: stand,
          fakten: _sicht,
          frage: widget.frage ?? l.ermittlung_womit,
          look: look,
          stimmung: widget.stimmung,
          sprecher: sprecher,
          gezeigt: widget.gezeigt,
          zuerst: widget.zuerst,
          filter: stand.notizbuch.length > 8 ? _filter(l) : null,
          wechsel: stand.notizbuch.length > 8 ? knopf : null,
          onWahl: w,
          onZu: widget.onZu,
        );
      }
      return ErmittlungsFenster(
        titel: widget.frage ?? l.ermittlung_womit,
        unter: l.ermittlung_womit,
        look: widget.look,
        stimmung: widget.stimmung,
        onZu: widget.onZu,
        oben: Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: MMass.s8, children: [_filter(l), ?knopf]),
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

  /// Von der aufgeschlagenen Karte, sonst von der, auf der man gerade steht, geht ein Faden aus. Hängt er schon, endet er hier.
  void _fadenMitTaste() {
    final hier = _wand.currentState?.imFokus, von = _faden == null ? _offen ?? hier : hier;
    if (von == null || stand.notizbuch.length < 2) return;
    if (_faden != null) return _karte(von);
    setState(() {
      _faden = von;
      _offen = _meldung = null;
    });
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
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.keyF): _fadenMitTaste, const SingleActivator(LogicalKeyboardKey.keyL): _fadenMitTaste},
      child: MFokusFang(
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
          if (breit && Eingabe.tastatur && _faden == null && offen == null && stand.notizbuch.length > 1)
            Positioned(
              left: 40,
              bottom: rand.bottom + MMass.s16,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      const MTaste('E', pad: 'A', hell: true),
                      const SizedBox(width: MMass.s8),
                      Text(l.ermittlung_wand_lesen, style: s.leise),
                      const SizedBox(width: MMass.s20),
                      const MTaste('F', pad: 'X', hell: true),
                      const SizedBox(width: MMass.s8),
                      Text(l.ermittlung_faden_spannen, style: s.leise),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(top: rand.top + (breit ? MMass.s20 : MMass.s8), right: breit ? MMass.s20 : MMass.s8, child: ZuKnopf(onZu: widget.onZu)),
        ],
      ),
      ),
    );
  }

  List<Widget> _blattKnoepfe(L l, Fakt offen) => [
        ?_pruefKnopf(l, offen),
        if (stand.notizbuch.length > 1)
          MKnopf(
            text: l.ermittlung_faden_spannen,
            taste: 'F',
            pad: 'X',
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
      ]),
      meldung: _meldung == null ? null : Meldung(_meldung!),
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

  /// Zwei Plätze, und einer mehr, sobald sie voll sind. Am Handy stehen höchstens zwei nebeneinander, am PC
  /// drei: Bei mehr wird jeder Platz so schmal, dass von der Notiz das Ende fehlt.
  Widget _plaetze(L l, Set<String> verbinden) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final voll = verbinden.toList();
    final zahl = math.max(2, voll.length), jeReihe = breit && zahl <= 3 ? zahl : 2;
    Widget platz(int i) => Ablage<String>(
          nimmt: (d) => !verbinden.contains(d),
          onAblegen: _legeDazu,
          child: InkWell(
            onTap: i < voll.length ? () => setState(() => _verbinden = {...verbinden}..remove(voll[i])) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.fromLTRB(12, 6, breit ? 22 : 18, 6),
              decoration: ShapeDecoration(
                color: i < voll.length ? Color.alphaBlend(f.akzentSchwach, f.flaecheHoch) : Colors.transparent,
                shape: MSchraege(side: BorderSide(color: i < voll.length ? f.akzent : f.linieStark)),
              ),
              child: Text(
                i < voll.length ? stand.fakt(voll[i])?.titel ?? '' : l.ermittlung_leerer_platz,
                maxLines: breit ? 3 : 4,
                overflow: TextOverflow.ellipsis,
                style: i < voll.length ? s.text.copyWith(height: 1.2, fontSize: breit ? null : 14) : s.leise,
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < zahl; r += jeReihe)
            Padding(
              padding: EdgeInsets.only(top: r == 0 ? 0 : MMass.s8),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = r; i < r + jeReihe; i++) ...[
                      if (i > r) Padding(padding: const EdgeInsets.symmetric(horizontal: MMass.s4), child: Icon(Icons.add_rounded, color: i < zahl ? f.akzent : Colors.transparent)),
                      Expanded(child: i < zahl ? platz(i) : const SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
            ),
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
    final riss = rissZu(x.id);
    return [
      if (x.text.isNotEmpty) Text(x.text, style: s.text.copyWith(fontSize: breit ? 21 : 18)),
      if (riss != null) Padding(padding: const EdgeInsets.only(top: MMass.s16), child: Align(alignment: Alignment.centerLeft, child: Schattenriss(wer: riss, breite: 220))),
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
      child: Material(
        type: MaterialType.transparency,
        // Auch mit den Pfeilen zu wählen, wie jeder Knopf.
        child: InkWell(
          mouseCursor: pruefbar ? SystemMouseCursors.click : MouseCursor.defer,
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

/// Räume der Karte zum schnellen Wechseln: wer dort ist und ob es noch etwas gibt. Mit [plan] liegt
/// der Grundriss auf dem Tisch, und die Liste ist der zweite Weg.
class OrteFenster extends StatefulWidget {
  const OrteFenster({super.key, required this.raeume, required this.onGeh, required this.onZu, this.plan});
  final List<OrtEintrag> raeume;
  final void Function(String raum) onGeh;
  final VoidCallback onZu;
  final PlanDaten? plan;

  @override
  State<OrteFenster> createState() => _OrteFensterState();
}

class _OrteFensterState extends State<OrteFenster> {
  /// Gilt, bis man die App schließt.
  static bool _liste = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final OrteFenster(:raeume, :onGeh, :onZu, :plan) = widget;
    final mitPlan = plan != null && !MediaQuery.accessibleNavigationOf(context) && MediaQuery.textScalerOf(context).scale(10) <= 15 && MediaQuery.sizeOf(context).height >= 520;
    final wechsel = !mitPlan ? null : MKnopf(
      text: _liste ? l.ermittlung_plan : l.ermittlung_liste,
      art: MKnopfArt.leise,
      icon: _liste ? Icons.map_outlined : Icons.format_list_bulleted_rounded,
      onPressed: () => setState(() => _liste = !_liste),
    );
    if (mitPlan && !_liste) return PlanFenster(raeume: raeume, daten: plan, onGeh: onGeh, onZu: onZu, wechsel: wechsel);
    Widget raum(OrtEintrag r) => Column(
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
    return ErmittlungsFenster(titel: l.ermittlung_wohin, onZu: onZu, oben: wechsel == null ? null : Align(alignment: Alignment.centerLeft, child: wechsel), breite: breit ? 1000 : 620, kinder: [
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

/// Der Bericht auf echtem Papier: Lücken antippen und mit Wörtern aus dem Fall füllen, oder die
/// Wörter gleich in die Lücken ziehen.
class BerichtFenster extends StatefulWidget {
  const BerichtFenster({super.key, required this.stand, required this.onRichtig, required this.onZu});
  final ErmittlungsStand stand;
  final VoidCallback onRichtig, onZu;

  @override
  State<BerichtFenster> createState() => _BerichtFensterState();
}

class _BerichtFensterState extends State<BerichtFenster> with SingleTickerProviderStateMixin {
  late String? _luecke = _ersteFreie;
  String? _meldung;

  final _felder = <String, GlobalKey>{};
  final _knoten = <String, FocusNode>{};
  final _woerterFokus = FocusNode(debugLabel: 'Wörter', canRequestFocus: false, skipTraversal: true);

  /// Falsch ausgefüllt: Das Blatt schüttelt den Kopf.
  late final _nein = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  /// Alles richtig: Der Stempel sitzt, und erst dann geht es weiter.
  Timer? _gestempelt;

  @override
  void initState() {
    super.initState();
    MFokus.alsAnfang(_woerterFokus);
    // Erst nimmt das Fenster den Fokus, dann geht er zu den Wörtern.
    WidgetsBinding.instance.addPostFrameCallback((_) => scheduleMicrotask(_springe));
  }

  @override
  void dispose() {
    _gestempelt?.cancel();
    _nein.dispose();
    _woerterFokus.dispose();
    for (final k in _knoten.values) {
      k.dispose();
    }
    super.dispose();
  }

  void _reicheEin() {
    final l = L.of(context);
    final falsch = widget.stand.reicheEin();
    if (falsch == 0) {
      Kapitelton.bericht();
      if (MBewegung.ruhig(context)) return widget.onRichtig();
      Haptics.medium();
      return setState(() {
        _luecke = _meldung = null;
        _gestempelt = Timer(const Duration(milliseconds: 1700), widget.onRichtig);
      });
    }
    Kapitelton.daneben();
    if (!MBewegung.ruhig(context)) _nein.forward(from: 0);
    setState(() => _meldung = l.ermittlung_bericht_falsch(falsch));
  }

  static final _marke = RegExp(r'\{([^{}]+)\}');

  /// Alle Lücken in der Reihenfolge, in der man liest.
  late final _alleLuecken = [for (final satz in widget.stand.kapitel.bericht!.saetze) ..._marke.allMatches(satz).map((m) => m.group(1)!)];

  /// Die erste leere Lücke in der Reihenfolge, in der man liest.
  String? get _ersteFreie => _naechsteFreie(null);

  /// Die nächste leere Lücke hinter [nach]: Wer in der Mitte anfängt, soll nicht nach oben gerissen werden.
  /// Erst wenn dahinter alles voll ist, geht es von vorn weiter.
  String? _naechsteFreie(String? nach) {
    final alle = _alleLuecken;
    final ab = nach == null ? 0 : alle.indexOf(nach) + 1;
    return [...alle.skip(ab), ...alle.take(ab)].where((k) => widget.stand.eingesetzt(k) == null).firstOrNull;
  }

  void _setze(String luecke, int wort) {
    setState(() {
      widget.stand.setzeEin(luecke, wort);
      _meldung = null;
      _luecke = _naechsteFreie(luecke);
    });
    _zurLuecke();
  }

  /// Ein zweiter Druck auf die offene Lücke schließt sie wieder. Mit Tasten führt er zu ihren Wörtern: Dort will man hin.
  void _waehle(String luecke) {
    if (_luecke == luecke && FokusRahmen.sichtbar) return _zurLuecke();
    setState(() => _luecke = _luecke == luecke ? null : luecke);
    if (_luecke != null) _zurLuecke();
  }

  void _zurLuecke() => WidgetsBinding.instance.addPostFrameCallback((_) => _springe());

  /// Mit den Pfeilen geht es von Lücke zu Lücke und an keiner vorbei: links und rechts, wie man liest, hoch und runter in die
  /// nächste Zeile. Dort liegt sie selten genau darunter. `null`, wenn in dieser Richtung keine mehr kommt.
  String? _nachbar(String luecke, TraversalDirection r) {
    final orte = {for (final MapEntry(:key, :value) in _felder.entries) if (value.currentContext?.findRenderObject() case final RenderBox b when b.hasSize) key: b.localToGlobal(b.size.center(Offset.zero))};
    final hier = orte[luecke];
    if (hier == null) return null;
    final alle = _alleLuecken, n = alle.indexOf(luecke);
    if (r == TraversalDirection.left) return n > 0 ? alle[n - 1] : null;
    if (r == TraversalDirection.right) return n + 1 < alle.length ? alle[n + 1] : null;
    final vor = r == TraversalDirection.down ? 1 : -1;
    double weit(Offset o) => (o.dy - hier.dy) * vor;
    final dahin = [for (final e in orte.entries) if (weit(e.value) > 12) e]..sort((a, b) => weit(a.value).compareTo(weit(b.value)));
    if (dahin.isEmpty) return null;
    final zeile = [for (final e in dahin) if (weit(e.value) < weit(dahin.first.value) + 12) e]..sort((a, b) => (a.value.dx - hier.dx).abs().compareTo((b.value.dx - hier.dx).abs()));
    return zeile.first.key;
  }

  KeyEventResult _pfeil(String luecke, KeyEvent e) {
    final ziel = e is KeyUpEvent
        ? null
        : switch (e.logicalKey) {
            LogicalKeyboardKey.arrowLeft => _nachbar(luecke, TraversalDirection.left),
            LogicalKeyboardKey.arrowRight => _nachbar(luecke, TraversalDirection.right),
            LogicalKeyboardKey.arrowUp => _nachbar(luecke, TraversalDirection.up),
            LogicalKeyboardKey.arrowDown => _nachbar(luecke, TraversalDirection.down),
            _ => null,
          };
    if (ziel == null) return KeyEventResult.ignored;
    FokusRahmen.zeigen();
    FokusRahmen.waehle(_knoten[ziel]);
    if (_felder[ziel]?.currentContext case final feld?) unawaited(Scrollable.ensureVisible(feld, alignment: 0.5, duration: MBewegung.schnell(context), curve: Curves.easeOut));
    return KeyEventResult.handled;
  }

  /// Rollt die offene Lücke ins Bild. Am Controller springt die Auswahl zu ihren Wörtern, sonst führen die Pfeile
  /// erst durch alle Lücken darunter; ist das Blatt voll, zum Abschließen.
  void _springe() {
    if (!mounted) return;
    final feld = _felder[_luecke]?.currentContext;
    if (feld != null) {
      for (final art in const [ScrollPositionAlignmentPolicy.keepVisibleAtEnd, ScrollPositionAlignmentPolicy.keepVisibleAtStart]) {
        Scrollable.ensureVisible(feld, alignmentPolicy: art, duration: MBewegung.schnell(context), curve: Curves.easeOut);
      }
    }
    if (!FokusRahmen.sichtbar) return;
    final blatt = _felder.values.firstOrNull?.currentContext;
    if (_luecke != null) {
      FokusRahmen.waehle(_woerterFokus.traversalDescendants.firstOrNull);
    } else if (blatt != null) {
      FokusRahmen.waehle(MFokus.hauptknopf(FocusScope.of(blatt, createDependency: false), szene: false));
    }
  }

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
        AnimatedBuilder(
          animation: _nein,
          builder: (context, blatt) => Transform.translate(offset: Offset(math.sin(_nein.value * math.pi * 6) * 10 * (1 - _nein.value), 0), child: blatt),
          child: Stack(
            alignment: const Alignment(0.55, 0.5),
            children: [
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
                            for (final w in teil.split(' ').skip(i > 0 ? 1 : 0).where((w) => w.isNotEmpty)) Text('$w ', style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17))
                          else
                            // Punkt und Komma bleiben an der Lücke, sonst stehen sie allein in der nächsten Zeile.
                            switch (_teile(satz)[i + 1].split(' ').first) {
                              '' => _feld(teil, b, breit),
                              final zeichen => Row(mainAxisSize: MainAxisSize.min, children: [
                                Flexible(child: _feld(teil, b, breit, am: true)),
                                Text('$zeichen ', style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17)),
                              ]),
                            },
                      ]),
                    ),
                ]),
              ),
              if (_gestempelt != null) IgnorePointer(child: MStempel(text: l.verdict_stamp_solid.toUpperCase(), farbe: MDruck.rot, semantik: l.verdict_stamp_solid, groesse: breit ? 74 : 46, winkel: -0.16, aufschlagen: true)),
            ],
          ),
        ),
        for (final h in b.hilfen.take(hilfen)) HilfeSatz(h),
      ],
      meldung: _meldung == null ? null : Meldung(_meldung!),
      unten: _luecke == null ? null : _woerter(b, _luecke!),
      knoepfe: [
        if (hilfen < b.hilfen.length) MKnopf(text: stand.siegelHeil ? l.siegel_hilfe : (hilfen == 0 ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe), art: MKnopfArt.leise, onPressed: () => stand.hilfGelesen('bericht')),
        MKnopf(
          text: l.ermittlung_einreichen,
          icon: Icons.task_alt_rounded,
          onPressed: !stand.berichtVoll || _gestempelt != null ? null : _reicheEin,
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
        child: Focus(
          focusNode: _woerterFokus,
          child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [
            for (final (i, w) in widget.stand.woerter(liste))
              Ziehbar(
                data: (liste: liste, wort: i),
                schild: w.text,
                child: Wortkarte(w.text, gewaehlt: widget.stand.eingesetzt(offen) == i, onTap: () => _setze(offen, i)),
              ),
          ]),
        ),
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

  /// Mit [am] folgt gleich ein Satzzeichen.
  Widget _feld(String luecke, Bericht b, bool breit, {bool am = false}) {
    final i = widget.stand.eingesetzt(luecke);
    final liste = b.luecken[luecke]!.liste;
    final wort = i == null ? null : b.listen[liste]![i].text;
    final offen = _luecke == luecke;
    return Padding(
      key: _felder.putIfAbsent(luecke, GlobalKey.new),
      padding: EdgeInsets.fromLTRB(3, 2, am ? 0 : 3, 2),
      child: Ablage<({String liste, int wort})>(
        nimmt: (d) => d.liste == liste,
        onAblegen: (d) => _setze(luecke, d.wort),
        child: Material(
          color: offen ? const Color(0x73FFC531) : MDruck.tinte.withValues(alpha: wort == null ? 0.07 : 0),
          shape: Border(bottom: BorderSide(color: offen ? MDruck.rot : MDruck.tinteLeise, width: offen ? 2.4 : 1.4)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('luecke-$luecke'),
            focusNode: _knoten.putIfAbsent(luecke, () => FocusNode(debugLabel: 'Lücke $luecke', onKeyEvent: (_, e) => _pfeil(luecke, e))),
            onTap: () => _waehle(luecke),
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
