import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'ahnung.dart';
import 'brett.dart';
import 'flucht.dart';
import 'teile.dart';
import 'vorrat.dart';

/// Brett und Bedienung für eine Seite. Woher die Züge der anderen kommen, ist ihr gleich: vom Programm, von einem anderen
/// Gerät oder von den Leuten nebenan.
class Spieltisch extends StatefulWidget {
  const Spieltisch({super.key, required this.vorrat, required this.t, required this.elster, required this.eigene, required this.onZug, required this.onZu, this.notizbuch = false, this.wartet, this.rat, this.fertigText, this.onZeitung, this.kopf, this.liest = false, this.zeitungOben = false, this.plaene = const {}, this.onPlan});
  final Fluchtvorrat vorrat;
  final Flucht t;

  /// Sitzt hier die Elster? Sonst schaut die Polizei auf das Brett.
  final bool elster;

  /// Welche Figuren hier geführt werden dürfen.
  final Set<int> eigene;
  final void Function(List<Object?> was) onZug;
  final VoidCallback onZu;

  /// Darf man sich anzeigen lassen, wo sie sein könnte?
  final bool notizbuch;

  /// Was dasteht, solange die andere Seite am Zug ist.
  final String? wartet;

  /// Ein Hinweis für die ersten Runden.
  final String? rat;
  final String? fertigText;

  /// Sagt Bescheid, solange die Zeitung aufgeschlagen ist.
  final ValueChanged<bool>? onZeitung;

  /// An einem gemeinsamen Gerät entsteht der Tisch der Polizei erst nach dem Zug der Elster: Dann liegt die Zeitung gleich da.
  final bool liest;

  /// Hängt eine Bühne an der Wand, liegt die Zeitung dort und nicht auf dem Handy.
  final bool zeitungOben;

  /// Wohin die anderen gerade überlegen zu fahren, und was man selbst überlegt.
  final Map<int, Reiseplan> plaene;
  final void Function(int figur, Reiseplan? plan)? onPlan;

  /// Steht am eigenen Gerät über der Bedienung: wer mitspielt.
  final Widget? kopf;

  @override
  State<Spieltisch> createState() => SpieltischState();
}

class SpieltischState extends State<Spieltisch> {
  late final _ahnung = Ahnung(widget.t);
  int _schritt = -1, _tage = 0, _antworten = 0, _figur = 0;

  // Was gerade angetippt ist und noch nicht gilt.
  String? _wahl, _extra;
  Kniff? _kniff;
  bool _greift = true, _notizen = false;
  (String, String)? _linie;

  /// Was man auf der Karte gerade aussucht, wenn es kein Reiseziel ist.
  _Suche _sucht = _Suche.nichts;
  bool _zeitungOffen = false;
  Timer? _weiter;

  Flucht get t => widget.t;
  bool get _dran => t.laeuft && !t.ruht && (widget.elster ? t.phase == Fluchtphase.elster : t.phase == Fluchtphase.polizei && widget.eigene.isNotEmpty);

  @override
  void initState() {
    super.initState();
    _tage = t.tage.length;
    _antworten = _zahl;
    _raeumeAuf();
    _zeitungOffen = widget.liest && !widget.zeitungOben && !widget.elster && t.phase == Fluchtphase.polizei && t.gefahren.isEmpty && t.gekonnt.isEmpty;
  }

  @override
  void dispose() {
    _weiter?.cancel();
    super.dispose();
  }

  int get _zahl => t.tage.fold(0, (n, m) => n + m.auskuenfte.length);

  @override
  void didUpdateWidget(Spieltisch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_schritt != t.schritt) _raeumeAuf();
    if (_tage != t.tage.length) {
      _tage = t.tage.length;
      // Die Elster weiß selbst am besten, was sie getan hat. Sie liest nur, was über einen Diebstahl geschrieben wird.
      _zeitungOffen = !widget.zeitungOben && t.phase == Fluchtphase.polizei && (!widget.elster || t.tage.last.diebstahl.isNotEmpty);
      if (_zeitungOffen) {
        Klang.instanz.spiele('blatt', laut: 0.8);
        widget.onZeitung?.call(true);
      }
    }
    if (_antworten != _zahl) {
      _antworten = _zahl;
      _naechsteFigur();
    }
  }

  void _raeumeAuf() {
    _schritt = t.schritt;
    _wahl = _extra = null;
    _kniff = null;
    _linie = null;
    _greift = true;
    _sucht = _Suche.nichts;
    if (t.phase == Fluchtphase.polizei && widget.eigene.isNotEmpty) _figur = widget.eigene.reduce(math.min);
  }

  /// Ist eine Figur fertig, kommt nach einem Blick auf ihre Antwort die nächste.
  void _naechsteFigur() {
    if (widget.elster || t.phase != Fluchtphase.polizei) return;
    _weiter?.cancel();
    _weiter = Timer(const Duration(milliseconds: 1100), () {
      if (!mounted || !t.gefahren.contains(_figur) || _sucht != _Suche.nichts) return;
      final n = t.steht.length, dran = [for (var i = 1; i <= n; i++) (_figur + i) % n].where((f) => widget.eigene.contains(f) && !t.gefahren.contains(f)).firstOrNull;
      if (dran != null) setState(() => _nimm(dran));
    });
  }

  void _nimm(int f) {
    _figur = f;
    _wahl = null;
    _linie = null;
    _sucht = _Suche.nichts;
  }

  // --- Was man antippen kann -------------------------------------------------------

  Set<String> get _nah {
    if (!_dran || _sucht != _Suche.nichts) return const {};
    if (widget.elster) return t.nacht == 1 || t.springt || _kniff == Kniff.untertauchen ? const {} : t.fluchtwege(t.ort).toSet();
    return t.gefahren.contains(_figur) ? const {} : t.dienstwege(_figur).toSet();
  }

  Set<String> get _fern {
    if (!_dran || _sucht != _Suche.nichts) return const {};
    final nah = _nah;
    if (widget.elster) {
      if (t.nacht == 1 || t.springt || t.karten < 1 || _kniff == Kniff.untertauchen || _kniff == Kniff.fahrkarte) return const {};
      return {for (final u in nah) ...t.fluchtwege(u)}..removeAll({...nah, t.ort});
    }
    if (nah.isEmpty || t.figur(_figur) != Figur.lok) return const {};
    return {for (final u in nah) for (final z in t.netz.nachbarn(u)) if (t.darfFahren(_figur, z, u)) z}..removeAll({...nah, t.steht[_figur]});
  }

  Set<String> get _frei {
    if (!_dran) return const {};
    if (_sucht == _Suche.feder) return {for (final s in t.netz.lage.keys) if (s != _wahl && !t.steht.contains(s)) s};
    if (_sucht == _Suche.telegramm) return {for (final s in t.netz.lage.keys) if (!t.steht.contains(s)) s};
    if (_sucht != _Suche.nichts || !widget.elster) return const {};
    return t.nacht == 1 ? t.anfaenge.toSet() : t.springt ? t.spruenge.toSet() : const {};
  }

  Set<(String, String)> get _linien => _dran && _sucht == _Suche.schranke ? {for (final (a, b, _) in t.netz.strecken) if (!t.schranken.contains(Flucht.strecke(a, b))) Flucht.strecke(a, b)} : const {};

  /// Über welche Stadt es mit zwei Strecken geht: für die Elster möglichst weit weg von allen.
  String _ueber(String ziel) {
    final von = widget.elster ? t.ort : t.steht[_figur], wege = [for (final u in _nah) if (widget.elster ? t.fluchtwege(u).contains(ziel) : t.darfFahren(_figur, ziel, u)) u];
    if (_nah.contains(ziel) || wege.isEmpty) return '';
    double wert(String u) => widget.elster ? t.steht.map((s) => t.abstand(s, u)).reduce(math.min).toDouble() : -t.netz.entfernung(von, u);
    return wege.reduce((a, b) => wert(b) > wert(a) ? b : a);
  }

  void _stadt(String s) {
    if (!_dran) return;
    Klang.instanz.spiele('rasten', laut: 0.35);
    setState(() {
      if (_sucht == _Suche.feder || _sucht == _Suche.telegramm) {
        _extra = s;
        return;
      }
      // Noch einmal auf dieselbe Stadt heißt: los.
      if (_wahl == s) return _fahre();
      _wahl = s;
      _extra = null;
      _greift = true;
      if (_kniff case final k? when !_kniffGeht(k)) _kniff = null;
      if (_kniff == Kniff.taube) _extra = _opfer.firstOrNull;
      _sagPlan();
    });
  }

  /// Die anderen von der Polizei sehen, was man gerade überlegt.
  void _sagPlan() {
    if (widget.elster || t.gefahren.contains(_figur)) return;
    final w = _wahl;
    widget.onPlan?.call(_figur, w == null || w == t.steht[_figur] ? null : (stadt: w, ueber: _ueber(w)));
  }

  // --- Die Elster ------------------------------------------------------------------

  bool get _hierLiegtWas => _wahl != null && !t.springt && t.ziele.contains(_wahl);
  List<String> get _opfer => _wahl == null ? const [] : [for (final z in t.ziele) if (z != _wahl && t.netz.verbunden(_wahl!, z) && !t.steht.contains(z)) z];
  bool get _stiehlt => _hierLiegtWas && _greift && _kniff != Kniff.taube;

  bool _kniffGeht(Kniff k) => switch (k) {
    Kniff.untertauchen => true,
    Kniff.taube => _opfer.isNotEmpty,
    Kniff.zeitung => _hierLiegtWas && _greift,
    Kniff.fahrkarte => _wahl != null && _nah.contains(_wahl),
    Kniff.maske || Kniff.feder => _wahl != null,
  };

  void _kniffTipp(Kniff k) => setState(() {
    Klang.instanz.spiele('karte', laut: 0.5);
    _sucht = _Suche.nichts;
    if (_kniff == k) {
      if (k == Kniff.untertauchen) _wahl = null;
      _kniff = null;
      _extra = null;
      return;
    }
    if (_kniff == Kniff.untertauchen) _wahl = null;
    _kniff = k;
    _extra = null;
    if (k == Kniff.untertauchen) _wahl = t.ort;
    if (k == Kniff.taube) _extra = _opfer.firstOrNull;
    if (k == Kniff.feder) _sucht = _Suche.feder;
  });

  List<Object?>? get _flug {
    final z = _wahl;
    if (z == null) return null;
    if (_kniff == Kniff.feder && _extra == null) return null;
    final was = ['flieg', t.schritt, z, _kniff == Kniff.untertauchen || t.nacht == 1 || t.springt ? '' : _ueber(z), _stiehlt ? 1 : 0, _kniff?.name ?? '', _extra ?? ''];
    return t.darfFliegen(z, ueber: was[3] as String, stiehlt: _stiehlt, kniff: was[5] as String, extra: was[6] as String) ? was : null;
  }

  void _fahre() {
    if (widget.elster) {
      if (_flug case final f?) widget.onZug(f);
      return;
    }
    if (t.gefahren.contains(_figur)) return;
    final z = _wahl ?? t.steht[_figur], ueber = z == t.steht[_figur] ? '' : _ueber(z);
    if (t.darfFahren(_figur, z, ueber)) widget.onZug(['fahr', t.schritt, _figur, z, ueber]);
  }

  void _kann(Object? was) {
    widget.onZug(['kann', t.schritt, _figur, was]);
    setState(() {
      _sucht = _Suche.nichts;
      _extra = null;
      _linie = null;
    });
  }

  // --- Bild ------------------------------------------------------------------------

  Set<String> get _blick {
    if (t.phase == Fluchtphase.ende) return const {};
    if (_dran && _sucht == _Suche.nichts) {
      // Alles, wohin es heute gehen kann, soll zu sehen sein, ohne an der Karte zu ziehen.
      Set<String> rundum(String s, {required bool zwei}) => {s, ...t.netz.nachbarn(s), if (zwei) for (final n in t.netz.nachbarn(s)) ...t.netz.nachbarn(n)};
      if (widget.elster) return t.nacht == 1 ? t.offeneZiele.toSet() : t.springt ? _frei : rundum(t.ort, zwei: t.karten > 0);
      if (!t.gefahren.contains(_figur)) return rundum(t.steht[_figur], zwei: t.figur(_figur) == Figur.lok && t.vorrat[_figur] > 0);
    }
    return const {};
  }

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    _ahnung.lies();
    final brett = Brett(
      vorrat: widget.vorrat,
      t: t,
      blick: _blick,
      onStadt: _stadt,
      onLinie: (s) => setState(() => _linie = s),
      lage: Brettlage(
        nacht: t.phase == Fluchtphase.elster,
        elster: widget.elster && t.weg.isNotEmpty ? t.ort : null,
        weg: widget.elster ? t.weg : const [],
        nah: _nah,
        fern: _fern,
        frei: _frei,
        wahl: _sucht == _Suche.nichts ? _wahl : _extra,
        ueber: widget.elster && _wahl != null && _sucht == _Suche.nichts && _fern.contains(_wahl) ? _ueber(_wahl!) : null,
        linien: _linien,
        linie: _linie,
        ahnung: _notizen && !widget.elster ? _ahnung.jetzt : const {},
        aktiv: widget.elster || t.phase != Fluchtphase.polizei ? null : _figur,
        feder: _kniff == Kniff.feder && _sucht == _Suche.nichts ? _extra : null,
        plaene: widget.elster ? const {} : widget.plaene,
      ),
    );
    final kopf = Kopfleiste(t, elstersicht: widget.elster);
    final zu = ZuKnopf(onZu: widget.onZu);
    final tafel = _tafel(context);
    final Widget seite = breit
        ? Row(
            children: [
              Expanded(child: Stack(children: [Positioned.fill(child: brett), Positioned(left: 16, top: 16 + rand.top, right: 16, child: kopf)])),
              SizedBox(
                width: 430,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12 + rand.top, 20, 16 + rand.bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(alignment: Alignment.centerRight, child: zu),
                      ?widget.kopf,
                      Expanded(child: Center(child: SingleChildScrollView(child: tafel.$1))),
                      const SizedBox(height: 12),
                      ...tafel.$2,
                    ],
                  ),
                ),
              ),
            ],
          )
        : Column(
            children: [
              Padding(padding: EdgeInsets.fromLTRB(12, 6 + rand.top, 6, 6), child: Row(children: [Expanded(child: kopf), zu])),
              Expanded(child: brett),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.46),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14, 10, 14, 10 + rand.bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [?widget.kopf, Flexible(child: SingleChildScrollView(child: tafel.$1)), const SizedBox(height: 10), ...tafel.$2],
                  ),
                ),
              ),
            ],
          );
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: Stack(
        children: [
          ExcludeFocus(excluding: _zeitungOffen, child: seite),
          if (_zeitungOffen) Positioned.fill(child: _zeitung(context)),
        ],
      ),
    );
  }

  Widget _zeitung(BuildContext context) => TweenAnimationBuilder(
    key: ValueKey('zeitung-${t.tage.length}'),
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
    duration: const Duration(milliseconds: 460),
    curve: Curves.easeOutCubic,
    builder: (context, x, kind) => ColoredBox(color: Color.fromRGBO(8, 10, 22, 0.62 * x), child: Transform.translate(offset: Offset(0, 60 * (1 - x)), child: Opacity(opacity: x, child: kind))),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(angle: -0.012, child: Fruehpost(t: t, vorrat: widget.vorrat)),
              const SizedBox(height: 18),
              MKnopf(key: const ValueKey('vogel-zeitung-zu'), text: L.of(context).vog_ans_brett, icon: Icons.map_rounded, gross: true, onPressed: () {
                setState(() => _zeitungOffen = false);
                widget.onZeitung?.call(false);
              }),
            ],
          ),
        ),
      ),
    ),
  );

  (Widget, List<Widget>) _tafel(BuildContext context) {
    if (!_dran) return (_warten(context), const []);
    return widget.elster ? _elstertafel(context) : _polizeitafel(context);
  }

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16, height: 1.3);
  TextStyle _gross(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 27 : 21, height: 1.15);

  Widget _rat(BuildContext context) => widget.rat == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.lightbulb_rounded, size: 22, color: MFarben.von(context).akzent), const SizedBox(width: 8), Expanded(child: Text(widget.rat!, style: _text(context)))]),
        );

  Widget _warten(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (widget.wartet case final w?) Text(w, style: _gross(context), textAlign: TextAlign.center),
      ..._antwortliste(context),
    ],
  );

  /// Was heute schon zu hören war, das Neueste oben.
  List<Widget> _antwortliste(BuildContext context) {
    if (t.tage.isEmpty || t.phase != Fluchtphase.polizei) return const [];
    final l = L.of(context), m = t.tage.last, davor = _zahl - m.auskuenfte.length;
    return [
      if (m.fast != null)
        Durchsage(
          zeilen: [(null, widget.vorrat.satz('fast', t.saat + m.nacht))],
          // Erst rollt die Tür, dann wird davon erzählt.
          nach: const Duration(milliseconds: 2300),
          ruhe: const Duration(minutes: 2),
          child: Padding(padding: const EdgeInsets.only(top: 10), child: Text(widget.vorrat.satz('fast', t.saat + m.nacht), style: _text(context).copyWith(fontWeight: FontWeight.w700, color: MFarben.von(context).akzent))),
        ),
      for (final (i, a) in m.auskuenfte.indexed.toList().reversed.take(4))
        Padding(
          key: ValueKey('antwort-${m.nacht}-$i'),
          padding: const EdgeInsets.only(top: 8),
          child: Meldung(wer: widget.vorrat.figuren[t.plan.figuren[a.figur]], text: auskunft(l, widget.vorrat, t, a, t.saat + davor + i)),
        ),
    ];
  }

  (Widget, List<Widget>) _polizeitafel(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, breit = MRahmen.doppelseite(context), f = _figur, wer = v.figuren[t.plan.figuren[f]];
    final alle = widget.eigene.every(t.gefahren.contains), alleDa = alle && t.gefahren.length == t.steht.length, faehrt = !t.gefahren.contains(f);
    final kann = wer.art != Figur.lok && t.vorrat[f] > 0 && !t.gekonnt.contains(f) && !t.springt;
    final spur = wer.art != Figur.dackel || t.darfKoennen(f, '');
    final oben = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _rat(context),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < t.steht.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Opacity(
                  opacity: widget.eigene.contains(i) ? 1 : 0.45,
                  child: MTipp(
                    key: ValueKey('vogel-figur-$i'),
                    onTap: widget.eigene.contains(i)
                        ? () {
                            // Wer selbst wählt, wird nicht gleich wieder weitergeschickt.
                            _weiter?.cancel();
                            setState(() => _nimm(i));
                          }
                        : null,
                    child: Semantics(button: true, selected: i == f, label: v.figuren[t.plan.figuren[i]].name, child: Figurkopf(v.figuren[t.plan.figuren[i]], groesse: breit ? 60 : 48, spitze: false, aktiv: i == f, fertig: t.gefahren.contains(i))),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          switch (_sucht) {
            _Suche.schranke => l.vog_sucht_linie,
            _Suche.telegramm => l.vog_sucht_stadt,
            _ => faehrt ? l.vog_steht(wer.vorname, v.stadt(t.steht[f])) : (alleDa ? l.vog_alle_da : l.vog_ist_da(wer.vorname, v.stadt(t.steht[f]))),
          },
          style: _gross(context),
          textAlign: TextAlign.center,
        ),
        ..._antwortliste(context),
      ],
    );
    if (_sucht != _Suche.nichts) {
      final s = _sucht == _Suche.schranke;
      return (
        oben,
        [
          MFussleiste(
            children: [
              MKnopf(key: const ValueKey('vogel-doch-nicht'), text: l.vog_doch_nicht, art: MKnopfArt.zweit, onPressed: () => setState(() => _nimm(f))),
              MKnopf(
                key: const ValueKey('vogel-frag'),
                text: s ? l.vog_schranke_zu : (_extra == null ? l.vog_telegramm : l.vog_telegramm_nach(v.stadt(_extra!))),
                icon: figuricons[wer.art.index],
                onPressed: s ? (_linie == null ? null : () => _kann([_linie!.$1, _linie!.$2])) : (_extra == null ? null : () => _kann(_extra)),
              ),
            ],
          ),
        ],
      );
    }
    void koenne() => switch (wer.art) {
      Figur.schranke => setState(() => _sucht = _Suche.schranke),
      Figur.telegraf => setState(() => _sucht = _Suche.telegramm),
      _ => _kann(''),
    };
    return (
      oben,
      [
        MFussleiste(
          children: [
            if (kann) MKnopf(key: const ValueKey('vogel-kann'), text: '${wer.kann} (${t.vorrat[f]})', icon: figuricons[wer.art.index], art: MKnopfArt.zweit, onPressed: spur ? koenne : null),
            if (_wahl != null && faehrt)
              MKnopf(key: const ValueKey('vogel-fahr'), text: _nah.contains(_wahl) ? l.vog_nach(v.stadt(_wahl!)) : l.vog_sonderzug(v.stadt(_wahl!)), icon: Icons.train_rounded, onPressed: _fahre)
            else if (faehrt)
              MKnopf(key: const ValueKey('vogel-bleib'), text: l.vog_bleiben, icon: Icons.hourglass_bottom_rounded, art: MKnopfArt.zweit, onPressed: _fahre),
            if (alle && t.gemeldet.isEmpty || alle && !t.einGeraet) MKnopf(key: const ValueKey('vogel-fertig'), text: widget.fertigText ?? (alleDa ? l.vog_nacht_werden : l.vog_fertig_heute), icon: alleDa ? Icons.nightlight_round : Icons.check_rounded, onPressed: () => widget.onZug(['fertig', t.schritt])),
          ],
        ),
        if (widget.notizbuch)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(child: Tippmarke(key: const ValueKey('vogel-notizbuch'), text: l.vog_notizbuch, icon: Icons.menu_book_rounded, aktiv: _notizen, onTap: () => setState(() => _notizen = !_notizen))),
          ),
      ],
    );
  }

  (Widget, List<Widget>) _elstertafel(BuildContext context) {
    final l = L.of(context), v = widget.vorrat, z = _wahl, breit = MRahmen.doppelseite(context);
    final nahDran = z == null ? 0 : t.steht.where((s) => t.abstand(s, z) <= 1).length;
    final titel = switch ((_sucht, z)) {
      (_Suche.feder, _) => l.vog_sucht_feder,
      (_, _) when t.springt => z == null ? l.vog_spring : v.stadt(z),
      (_, null) => t.nacht == 1 ? l.vog_erster : l.vog_wohin(v.stadt(t.ort)),
      (_, final z?) => v.stadt(z),
    };
    final kniffe = t.nacht == 1 || t.springt ? const <Kniff>[] : t.kniffe;
    final oben = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _rat(context),
        Text(titel, style: _gross(context), textAlign: TextAlign.center),
        if (t.springt && z == null) Text(l.vog_spring_text, style: _text(context), textAlign: TextAlign.center),
        if (nahDran > 0 && _sucht == _Suche.nichts)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, size: 21, color: MFarben.von(context).akzent),
                const SizedBox(width: 6),
                Flexible(child: Text(l.vog_gefahr(nahDran), style: _text(context))),
              ],
            ),
          ),
        if (_hierLiegtWas && _sucht == _Suche.nichts && _kniff != Kniff.taube && t.nacht > 1) ...[
          const SizedBox(height: 8),
          Center(child: Tippmarke(key: const ValueKey('vogel-greift'), text: l.vog_zugreifen(v.europa.staedte[z]!.beute.name), icon: _greift ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, aktiv: _greift, onTap: () => setState(() {
            _greift = !_greift;
            if (_kniff == Kniff.zeitung) _kniff = null;
          }))),
        ],
        if (kniffe.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(l.vog_aermel, style: _text(context).copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [for (final k in kniffe) Tippmarke(key: ValueKey('vogel-kniff-${k.name}'), text: kniffname(l, k), icon: kunstgriff(k), aktiv: _kniff == k, onTap: _kniffGeht(k) || _kniff == k ? () => _kniffTipp(k) : null)],
          ),
          if (_kniff case final k?) Padding(padding: const EdgeInsets.only(top: 6), child: Text(knifftext(l, k), style: _text(context), textAlign: TextAlign.center)),
        ],
        if (_kniff == Kniff.taube && _opfer.length > 1) ...[
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (final o in _opfer) Tippmarke(key: ValueKey('vogel-opfer-$o'), text: v.stadt(o), aktiv: _extra == o, onTap: () => setState(() => _extra = o))]),
        ],
        if (!breit && z == null && _sucht == _Suche.nichts && t.nacht > 1 && !t.springt) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.vog_karten(t.karten), style: _text(context), textAlign: TextAlign.center)),
        if (breit && _sucht == _Suche.nichts && t.nacht > 1 && !t.springt) Padding(padding: const EdgeInsets.only(top: 12), child: Text(l.vog_karten(t.karten), style: _text(context), textAlign: TextAlign.center)),
      ],
    );
    if (_sucht == _Suche.feder) {
      return (
        oben,
        [
          MFussleiste(
            children: [
              MKnopf(key: const ValueKey('vogel-doch-nicht'), text: l.vog_doch_nicht, art: MKnopfArt.zweit, onPressed: () => _kniffTipp(Kniff.feder)),
              MKnopf(key: const ValueKey('vogel-feder'), text: _extra == null ? l.vog_feder_wo : l.vog_feder_nach(v.stadt(_extra!)), icon: Icons.edit_location_alt_rounded, onPressed: _extra == null ? null : () => setState(() => _sucht = _Suche.nichts)),
            ],
          ),
        ],
      );
    }
    final f = _flug, zwei = f != null && f[3] != '';
    return (
      oben,
      [
        MKnopf(
          key: const ValueKey('vogel-los'),
          gross: true,
          breit: true,
          text: z == null ? l.vog_waehle : t.nacht == 1 ? l.vog_erster_los(v.stadt(z)) : _kniff == Kniff.untertauchen ? l.vog_k_tauch : t.springt ? l.vog_spring_los(v.stadt(z)) : _stiehlt ? l.vog_nach_greif(v.stadt(z)) : zwei ? l.vog_nachtzug(v.stadt(z)) : l.vog_nach(v.stadt(z)),
          icon: zwei ? Icons.nightlight_round : Icons.train_rounded,
          onPressed: f == null ? null : _fahre,
        ),
      ],
    );
  }
}

enum _Suche { nichts, schranke, telegramm, feder }
