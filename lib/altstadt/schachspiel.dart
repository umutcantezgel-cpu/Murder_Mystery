import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../schach/brett_ansicht.dart';
import '../schach/denken.dart';
import '../schach/figuren_bild.dart';
import '../schach/regeln.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'leben.dart';
import 'schach.dart';

/// Am Schachbrett in der Altstadt: eine Partie mit [wer] oder, bei Berta am Kiosk, die Aufgaben aus dem Rätselheft.
class Schachspiel extends StatefulWidget {
  const Schachspiel({super.key, required this.leben, required this.wer, required this.onZu, this.stimmen, this.zufall});
  final Stadtleben leben;
  final String wer;
  final VoidCallback onZu;

  /// Wer gegenübersitzt, redet laut. Was man selbst fragt, liest man selbst.
  final Szenenstimmen? stimmen;

  /// Für Tests: So ist jede Partie dieselbe.
  final math.Random? zufall;

  @override
  State<Schachspiel> createState() => SchachspielState();
}

class SchachspielState extends State<Schachspiel> {
  Schachheft? heft;
  Schachpartie? partie;

  /// Die Aufgabe aus dem Rätselheft: das Brett, wie viele Züge noch bleiben.
  Brett? _aufgabe;
  int _rest = 0, _nummer = 0;

  final _brett = GlobalKey<SchachbrettState>();
  int _stand = 0, _reihe = 0;
  bool _denkt = false, _hilfe = false, _aus = false;

  /// Was gerade gesagt wird, eine Zeile nach der anderen.
  final List<String> _saetze = [];
  Zug? _rat;
  PortraitStimmung _miene = PortraitStimmung.ruhig;
  bool _spricht = false;
  Timer? _mund;

  /// Mit wem man redet: am Kiosk mit der Frau, der das Rätselheft gehört.
  String get _gegner => _amKiosk ? heft!.heft['wer'] as String : widget.wer;

  Schachstand get _schach => widget.leben.stand.schach;
  bool get _amKiosk => widget.wer == Schachheft.kiosk;
  Brett? get brett => partie?.brett ?? _aufgabe;

  /// Der Zug, den der Rat gerade zeigt.
  Zug? get ratFuer => _rat;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final h = await Schachheft.laden();
    if (!mounted) return;
    setState(() => heft = h);
    _amKiosk ? _neueAufgabe() : _neuePartie();
  }

  /// Wer mit Tasten spielt, hat das Brett gleich unter den Fingern.
  void _zumBrett() => WidgetsBinding.instance.addPostFrameCallback((_) => _brett.currentState?.fokus.requestFocus());

  /// Was die Taste E tut, solange auf dem Brett nichts zu ziehen ist: weiter zuhören oder noch einmal von vorn.
  VoidCallback? get _naechstes => _saetze.length > 1
      ? _weiter
      : !_aus || _amKiosk && _heftLeer
      ? null
      : (_amKiosk ? _neueAufgabe : _neuePartie);

  @override
  void dispose() {
    _mund?.cancel();
    super.dispose();
  }

  // --- Reden -------------------------------------------------------------------------------

  void _sage(List<String> saetze, {PortraitStimmung? miene}) {
    if (saetze.isEmpty) return;
    setState(() {
      _saetze
        ..clear()
        ..addAll(saetze);
      if (miene != null) _miene = miene;
    });
    _rede();
  }

  void _rede() {
    _mund?.cancel();
    final s = _saetze.first;
    setState(() => _spricht = !s.startsWith('# ') && !s.startsWith('> '));
    s.startsWith('> ') ? widget.stimmen?.sprich('ich', s.substring(2)) : widget.stimmen?.sprich(_spricht ? _gegner : '', _spricht ? s : s.substring(2));
    _mund = Timer(Duration(milliseconds: 500 + s.length * 45), () {
      if (mounted) setState(() => _spricht = false);
    });
  }

  void _weiter() {
    if (_saetze.length < 2) return;
    setState(() => _saetze.removeAt(0));
    _rede();
  }

  // --- Partie ------------------------------------------------------------------------------

  void _neuePartie() {
    final p = partie = Schachpartie(heft!.gegner[widget.wer]!, _schach);
    setState(() {
      _aus = false;
      _rat = null;
      _stand++;
    });
    _sage([p.gegner.satz('start', _schach.gespielt(widget.wer))], miene: PortraitStimmung.freundlich);
    _zumBrett();
    // Auf den Kopf gestellt sitzt niemand gern: Das Brett dreht sich mit der Farbe.
    if (!p.amZug) unawaited(_antworte());
  }

  Future<void> _zug(Zug z) async {
    if (_amKiosk) return _loese(z);
    final p = partie!;
    _fuehre(p, z);
    if (_aus) return;
    await _antworte();
  }

  void _fuehre(Schachpartie p, Zug z) {
    final ich = p.amZug, satz = p.ziehe(z);
    Klang.instanz.spiele('figur', laut: 0.7);
    setState(() {
      _stand++;
      _rat = null;
    });
    if (satz != null) _sage([satz], miene: ich ? PortraitStimmung.erschrocken : PortraitStimmung.freundlich);
    if (p.ausgang != Ausgang.laeuft) _schluss(p);
    widget.leben.gesichert();
  }

  Future<void> _antworte() async {
    final p = partie!, uhr = Stopwatch()..start();
    setState(() => _denkt = true);
    if (_reihe++ % 6 == 4) _sage([p.gegner.satz('denkt', _reihe)], miene: PortraitStimmung.ruhig);
    final z = await Denker(p.brett, p.gegner.weise, widget.zufall).denke(pause: () => Future<void>.delayed(Duration.zero));
    // Niemand zieht, ehe der andere die Hand vom Brett genommen hat.
    final warte = 850 - uhr.elapsedMilliseconds;
    if (warte > 0) await Future<void>.delayed(Duration(milliseconds: warte));
    if (!mounted || !identical(p, partie) || z == null || p.ausgang != Ausgang.laeuft) return;
    setState(() => _denkt = false);
    _fuehre(p, z);
  }

  void _schluss(Schachpartie p) {
    final gewonnen = p.ausgang == Ausgang.matt && p.brett.weiss != p.weiss, remis = p.ausgang != Ausgang.matt;
    final saetze = p.beende();
    Klang.instanz.spiele(gewonnen ? 'erfolg' : 'glocke', laut: 0.6);
    setState(() => _aus = true);
    _sage(saetze, miene: gewonnen || remis ? PortraitStimmung.freundlich : PortraitStimmung.ruhig);
  }

  void _zurueck() {
    final p = partie!;
    p.zurueck();
    Klang.instanz.spiele('figur', laut: 0.5);
    setState(() {
      _stand++;
      _rat = null;
    });
    _sage([p.gegner.satz('zurueck', 0)], miene: PortraitStimmung.freundlich);
    widget.leben.gesichert();
  }

  void _gibAuf() {
    final p = partie!;
    _schach.partie = null;
    setState(() => _aus = true);
    _sage([p.gegner.satz('aufgegeben', 0)], miene: PortraitStimmung.freundlich);
    widget.leben.gesichert();
  }

  /// Erst zeigt der Rat nur die Figur, beim zweiten Mal auch, wohin.
  Future<void> _frageRat() async {
    final b = brett!;
    if (_denkt || _aus) return;
    if (_rat case final r? when r.von != r.nach) return;
    setState(() => _denkt = true);
    final Zug? z;
    if (_amKiosk) {
      z = erzwingtMatt(b, _rest).firstOrNull;
    } else {
      z = await Denker(b, Schachgegner.rat, widget.zufall).denke(pause: () => Future<void>.delayed(Duration.zero));
    }
    if (!mounted) return;
    setState(() {
      _denkt = false;
      if (z != null) _rat = _rat == null && _amKiosk ? Zug.von(z.von, z.von) : z;
    });
    if (!_amKiosk) _sage([partie!.gegner.satz('rat', _reihe++)], miene: PortraitStimmung.freundlich);
  }

  // --- Rätselheft --------------------------------------------------------------------------

  bool get _heftLeer => _schach.geloest >= heft!.aufgaben.length;

  void _neueAufgabe() {
    final h = heft!, n = math.min(_schach.geloest, h.aufgaben.length - 1);
    if (_heftLeer) {
      _stelleAuf(n);
      setState(() => _aus = true);
      return _sage([h.heftSatz('fertig', 0)], miene: PortraitStimmung.freundlich);
    }
    _stelleAuf(n);
    _sage([n == 13 ? h.heftSatz('vierzehn', 0) : h.heftSatz('start', n)], miene: PortraitStimmung.freundlich);
  }

  void _stelleAuf(int n) {
    final a = heft!.aufgaben[n];
    setState(() {
      _aufgabe = Brett.aus(a.fen);
      _nummer = n + 1;
      _rest = a.matt;
      _aus = false;
      _rat = null;
      _denkt = false;
      _stand++;
    });
    _zumBrett();
  }

  Future<void> _loese(Zug z) async {
    final b = _aufgabe!, h = heft!, stimmt = fuehrtZumMatt(b, z, _rest);
    b.ziehe(z);
    Klang.instanz.spiele('figur', laut: 0.7);
    setState(() {
      _stand++;
      _rat = null;
      _denkt = true;
    });
    if (b.ausgang == Ausgang.matt) {
      _schach.geloest++;
      widget.leben.gesichert();
      Klang.instanz.spiele('erfolg', laut: 0.6);
      setState(() {
        _aus = true;
        _denkt = false;
      });
      return _sage([h.heftSatz('richtig', _schach.geloest)], miene: PortraitStimmung.freundlich);
    }
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted || !identical(b, _aufgabe)) return;
    if (!stimmt) {
      _sage([h.heftSatz('falsch', _reihe++)], miene: PortraitStimmung.misstrauisch);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (mounted && identical(b, _aufgabe)) _stelleAuf(_schach.geloest);
      return;
    }
    _rest--;
    // Er wehrt sich, so lange es geht.
    final antworten = b.zuege();
    final zaeh = [for (final a in antworten) if (_rest < 2 || !b.probiere(a, () => erzwingbar(b, _rest - 1))!) a];
    b.ziehe((zaeh.isEmpty ? antworten : zaeh).first);
    Klang.instanz.spiele('figur', laut: 0.6);
    setState(() {
      _stand++;
      _denkt = false;
    });
  }

  // --- Aufbau ------------------------------------------------------------------------------

  KeyEventResult _taste(FocusNode n, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.keyN when brett != null:
        unawaited(_frageRat());
      case LogicalKeyboardKey.keyR when partie?.kannZurueck ?? false:
        if (!_denkt && !_aus) _zurueck();
      case LogicalKeyboardKey.keyL:
        // Zwischen Brett und Knöpfen hin und her, auch mit dem Controller (X).
        final b = _brett.currentState?.fokus;
        b == null || !b.hasPrimaryFocus ? b?.requestFocus() : b.nextFocus();
      case final k when SchachbrettState.druck(k) && _naechstes != null && (_brett.currentState?.fokus.hasPrimaryFocus ?? false):
        _naechstes!();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _zurueckTaste() => _hilfe ? setState(() => _hilfe = false) : widget.onZu();

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), b = brett;
    return Actions(
      actions: {MZurueckIntent: CallbackAction<MZurueckIntent>(onInvoke: (_) => _zurueckTaste())},
      child: Focus(
        skipTraversal: true,
        canRequestFocus: false,
        onKeyEvent: _taste,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: f.grund, child: const Kulissenbild(akte: 'altstadt', bild: 1)),
            ColoredBox(color: f.grund.withValues(alpha: 0.8)),
            if (b != null)
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, platz) => platz.maxWidth > platz.maxHeight * 1.05 ? _quer(context, platz, b) : _hoch(context, platz, b),
                ),
              ),
            if (_hilfe) Positioned.fill(child: _hilfeTafel(context)),
          ],
        ),
      ),
    );
  }

  Widget _quer(BuildContext context, BoxConstraints platz, Brett b) {
    final rand = platz.maxHeight < 480 ? MMass.s8 : MMass.s24;
    return Padding(
      padding: EdgeInsets.all(rand),
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, p) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: p.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _gegenueber(context, bild: platz.maxHeight < 480 ? 72 : (platz.maxHeight * 0.3).clamp(150, 300)),
                      Padding(padding: const EdgeInsets.symmetric(vertical: MMass.s12), child: _lage(context, b)),
                      _knoepfe(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: rand),
          _rahmen(b, math.min(platz.maxHeight - 2 * rand, platz.maxWidth * 0.62)),
        ],
      ),
    );
  }

  Widget _hoch(BuildContext context, BoxConstraints platz, Brett b) => SingleChildScrollView(
    padding: const EdgeInsets.all(MMass.s12),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: platz.maxHeight - 2 * MMass.s12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _gegenueber(context, bild: 92),
          Padding(padding: const EdgeInsets.symmetric(vertical: MMass.s12), child: Center(child: _rahmen(b, math.min(platz.maxWidth - 2 * MMass.s12, platz.maxHeight * 0.6)))),
          _lage(context, b),
          const SizedBox(height: MMass.s12),
          _knoepfe(context),
        ],
      ),
    ),
  );

  /// Das Brett in seinem Holzkasten.
  Widget _rahmen(Brett b, double seite) {
    final l = L.of(context), kante = seite * 0.026;
    return Container(
      width: seite,
      height: seite,
      padding: EdgeInsets.all(kante),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kante * 0.7),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF6E4329), Color(0xFF3B2115), Color(0xFF54321F)]),
        boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 30, offset: Offset(0, 14))],
      ),
      child: Schachbrett(
        key: _brett,
        brett: b,
        stand: _stand,
        weissUnten: partie?.weiss ?? true,
        rat: _rat,
        onZug: _denkt || _aus || !(partie?.amZug ?? true) ? null : (z) => unawaited(_zug(z)),
        onGewaehlt: _erklaere,
        ruht: _naechstes != null,
        beschreibung: '${l.schach_brett}. ${_dran(l)}',
        name: (f, weiss, feld) => l.schach_stein(f.name, weiss ? 'weiss' : 'schwarz', feld),
        verwandeln: l.schach_verwandeln,
      ),
    );
  }

  /// Timo erklärt jede Figur, wenn man sie zum ersten Mal anfasst.
  void _erklaere(Figur f) {
    if (widget.wer != 'timo' || !_schach.gelernt.add(f.name)) return;
    _sage([heft!.lehre[f]!], miene: PortraitStimmung.freundlich);
  }

  String _dran(L l) {
    final p = partie;
    if (p == null) return _heftLeer ? '' : l.schach_matt_in(_rest);
    final name = widget.leben.stadt.leute[widget.wer]!.name;
    if (_aus) {
      return switch (p.ausgang) {
        Ausgang.matt => p.brett.weiss == p.weiss ? l.schach_matt_verloren(name) : l.schach_matt_gewonnen,
        Ausgang.patt => l.schach_patt,
        Ausgang.zuwenig => l.schach_zuwenig,
        Ausgang.dreimal => l.schach_dreimal,
        Ausgang.lange => l.schach_lange,
        Ausgang.laeuft => l.schach_abgebrochen,
      };
    }
    if (_denkt && !p.amZug) return l.schach_denkt(name);
    return p.brett.schach && p.amZug ? l.schach_im_schach : l.schach_dran(p.weiss ? 'weiss' : 'schwarz');
  }

  Widget _gegenueber(BuildContext context, {required double bild}) {
    final f = MFarben.von(context), t = MSchrift.von(context), l = L.of(context);
    final m = widget.leben.stadt.leute[widget.wer]!, klein = bild < 100;
    final satz = _saetze.firstOrNull ?? '', erzaehlt = satz.startsWith('# '), ich = satz.startsWith('> ');
    final mehr = _saetze.length > 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(MMass.r10),
            child: ColoredBox(
              color: f.flaecheHoch,
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.stimmen]),
                builder: (_, _) {
                  final band = !ich && !erzaehlt && (widget.stimmen?.hat(_gegner, satz) ?? false);
                  return LebendesPortrait(look: m.look, size: bild, spricht: band ? widget.stimmen!.klingt(_gegner, satz) : _spricht, stimmung: _miene, kante: f.akzent, accent: f.akzent);
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: MMass.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_amKiosk ? l.schach_ecke : m.name, style: t.zwischentitel.copyWith(color: f.akzentHell)),
              if (!klein) Text(_amKiosk ? l.schach_nummer(_nummer, heft!.aufgaben.length) : heft!.gegner[widget.wer]!.art, style: t.leise),
              const SizedBox(height: MMass.s4),
              MTipp(
                onTap: mehr ? _weiter : null,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: klein ? 50 : 96),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      ich || erzaehlt ? satz.substring(2) : satz,
                      key: const ValueKey('schach-satz'),
                      style: MRohSchrift.erzaehler.copyWith(
                        color: erzaehlt ? f.papierLeise : (ich ? f.akzentHell : f.papier),
                        fontSize: klein ? 16 : 22,
                        height: 1.34,
                        fontStyle: erzaehlt ? MKlareSchrift.kursive : FontStyle.normal,
                      ),
                    ),
                  ),
                ),
              ),
              if (mehr) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: MKnopf(key: const ValueKey('schach-weiter'), text: l.beschattung_weiter, icon: Icons.chevron_right_rounded, taste: 'E', onPressed: _weiter)),
            ],
          ),
        ),
      ],
    );
  }

  /// Wer am Zug ist, und was jeder schon geschlagen hat.
  Widget _lage(BuildContext context, Brett b) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), p = partie;
    final bilanz = p == null ? null : _schach.mit(widget.wer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_dran(l), key: const ValueKey('schach-dran'), style: t.text.copyWith(fontSize: 19, fontWeight: FontWeight.w600, color: _aus ? f.akzentHell : f.papier)),
        if (p != null) ...[
          const SizedBox(height: MMass.s8),
          SizedBox(height: 26, width: double.infinity, child: CustomPaint(painter: _Beute(b, _stand))),
          if (_schach.gespielt(widget.wer) > 0)
            Padding(
              padding: const EdgeInsets.only(top: MMass.s4),
              child: Text(l.schach_bilanz(bilanz![0], bilanz[1], bilanz[2]), style: t.leise),
            ),
        ],
      ],
    );
  }

  Widget _knoepfe(BuildContext context) {
    final l = L.of(context), p = partie, frei = !_denkt && !_aus;
    final reden = _saetze.length > 1;
    return Wrap(
      spacing: MMass.s8,
      runSpacing: MMass.s8,
      children: [
        if (_aus && !(_amKiosk && _heftLeer))
          MKnopf(
            key: const ValueKey('schach-noch'),
            text: _amKiosk ? l.schach_naechste : l.schach_noch,
            icon: Icons.replay_rounded,
            art: reden ? MKnopfArt.zweit : MKnopfArt.haupt,
            taste: reden ? null : 'E',
            onPressed: _amKiosk ? _neueAufgabe : _neuePartie,
          ),
        if (!_aus) MKnopf(key: const ValueKey('schach-rat'), text: l.schach_rat, icon: Icons.lightbulb_outline_rounded, art: MKnopfArt.zweit, taste: 'N', onPressed: frei ? () => unawaited(_frageRat()) : null),
        if (p != null && !_aus) MKnopf(key: const ValueKey('schach-zurueck'), text: l.schach_zurueck, icon: Icons.undo_rounded, art: MKnopfArt.zweit, taste: 'R', onPressed: frei && p.kannZurueck ? _zurueck : null),
        MKnopf(key: const ValueKey('schach-hilfe'), text: l.schach_figuren, icon: Icons.menu_book_rounded, art: MKnopfArt.zweit, onPressed: () => setState(() => _hilfe = true)),
        if (p != null && !_aus && p.brett.verlauf.length > 1) MKnopf(key: const ValueKey('schach-aufgeben'), text: l.schach_aufgeben, icon: Icons.flag_outlined, art: MKnopfArt.leise, onPressed: frei ? _gibAuf : null),
        MKnopf(key: const ValueKey('schach-auf'), text: _aus || _amKiosk ? l.schach_aufstehen : l.schach_stehen_lassen, icon: Icons.directions_walk_rounded, art: MKnopfArt.leise, taste: 'Esc', onPressed: widget.onZu),
      ],
    );
  }

  Widget _hilfeTafel(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    return ColoredBox(
      color: const Color(0xB3000000),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 640),
          margin: const EdgeInsets.all(MMass.s16),
          padding: const EdgeInsets.all(MMass.s16),
          decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: f.akzent, width: 2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.schach_figuren, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                      const SizedBox(height: MMass.s8),
                      for (final fig in Figur.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: MMass.s8),
                          child: Row(
                            children: [
                              SizedBox.square(dimension: 48, child: CustomPaint(painter: _Stein(fig))),
                              const SizedBox(width: MMass.s12),
                              Expanded(child: Text(heft!.lehre[fig]!, style: t.text.copyWith(fontSize: 17, height: 1.35))),
                            ],
                          ),
                        ),
                      Text(l.schach_sonderregeln, style: t.text.copyWith(fontSize: 17, height: 1.4)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: MMass.s12),
              MFokusFang(child: MKnopf(key: const ValueKey('schach-hilfe-zu'), text: l.beschattung_weiter, breit: true, onPressed: () => setState(() => _hilfe = false))),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stein extends CustomPainter {
  const _Stein(this.f);
  final Figur f;

  @override
  void paint(Canvas canvas, Size size) => Figurenbild.male(canvas, Offset.zero & size, f, weiss: true);

  @override
  bool shouldRepaint(_Stein oldDelegate) => f != oldDelegate.f;
}

/// Die geschlagenen Figuren, erst die weißen, dann die schwarzen.
class _Beute extends CustomPainter {
  const _Beute(this.b, this.stand);
  final Brett b;
  final int stand;

  @override
  void paint(Canvas canvas, Size size) {
    var x = -4.0;
    for (final weiss in const [true, false]) {
      final da = [for (final _ in Figur.values) 0];
      for (var i = 0; i < 64; i++) {
        if (!b.leer(i) && b.istWeiss(i) == weiss) da[b.figur(i)!.index]++;
      }
      for (final (i, voll) in const [8, 2, 2, 2, 1, 1].indexed) {
        for (var n = da[i]; n < voll; n++) {
          Figurenbild.male(canvas, Rect.fromLTWH(x, 0, 26, 26), Figur.values[i], weiss: weiss);
          x += i == 0 ? 11 : 16;
        }
      }
      if (x > 0) x += 14;
    }
  }

  @override
  bool shouldRepaint(_Beute oldDelegate) => stand != oldDelegate.stand || !identical(b, oldDelegate.b);
}
