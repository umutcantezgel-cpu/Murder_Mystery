import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../alibi/auftritt.dart' show Kopf;
import '../alibi/gemeinsam/leiste.dart' show Tischruf;
import '../ermittlung/bausteine.dart' show Wortkarte, ZuKnopf;
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/haptics.dart';
import 'am_schrank/krone.dart';
import 'am_schrank/teile.dart';
import 'am_schrank/werkbild.dart';
import 'bild/holz.dart';
import 'handbuchblatt.dart';
import 'mannschaft.dart';
import 'schrank.dart';
import 'tisch.dart';
import 'uhr.dart';
import 'vorrat.dart';
import 'werk.dart';

/// Solange die Uhr läuft: für eine Person der Schrank, für die anderen das Handbuch. Wer allein spielt, geht zwischen
/// beiden Zimmern hin und her.
class Hausspiel extends StatefulWidget {
  const Hausspiel({super.key, required this.tisch, required this.vorrat, required this.uhr, required this.ich, required this.onTu, required this.onZu, this.kopf, this.rufe = const [], this.onRuf, this.namen = const {}, this.gegner});
  final Haustisch tisch;
  final Unruhvorrat vorrat;
  final Schrankuhr uhr;

  /// Kennung der Person an diesem Gerät.
  final String ich;
  final void Function(int fach, Seite seite, List<int> was) onTu;
  final VoidCallback onZu;

  /// Die Leiste mit allen am Tisch, wo Platz dafür ist. Am Handy bleiben davon die [rufe].
  final Widget? kopf;
  final List<Tischruf> rufe;
  final ValueChanged<String>? onRuf;

  /// Wie die anderen heißen, je Kennung.
  final Map<String, String> namen;

  /// Die andere Mannschaft an ihrem Schrank, wenn es um die Wette geht.
  final (int, Haustisch)? gegner;

  @override
  State<Hausspiel> createState() => HausspielState();
}

class HausspielState extends State<Hausspiel> with SingleTickerProviderStateMixin {
  Haustisch get _t => widget.tisch;
  Schrank get _s => _t.schrank!;
  bool get _amSchrank => widget.ich == _t.amSchrank;

  int _fach = 0;
  bool _drueben = false;
  late Werk _seite = _seiten.firstOrNull ?? Werk.schnuere;

  /// Was beim Hereinkommen schon geschehen war. Gehört in `initState`: Der Tisch ändert sich, ohne ein neuer zu werden.
  late int _gesehen, _rest, _gegnerOffen, _gegnerFehler;
  final Set<int> _launen = {};
  final _knoten = FocusNode(debugLabel: 'Haus Unruh', skipTraversal: true);
  bool _dunkel = false, _kuckuck = false, _rufen = false;
  double _druck = 0;
  Offset? _finger;
  String? _ruf;
  Timer? _rufuhr, _lichtuhr, _vogeluhr;
  final List<Timer> _spaeter = [];
  late final _ruettel = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final List<String> _papagei = widget.vorrat.papagei(_t.sprache);

  /// Die Seiten, die an diesem Gerät liegen.
  List<Werk> get _seiten => _t.seitenVon(widget.ich);

  @override
  void initState() {
    super.initState();
    _gesehen = _t.letzte?.nr ?? 0;
    _rest = widget.uhr.rest.value;
    _gegnerOffen = widget.gegner?.$2.faecherOffen ?? 0;
    _gegnerFehler = widget.gegner?.$2.schrank?.fehler ?? 0;
    widget.uhr.rest.addListener(_tickt);
    _werke();
    _fach = math.max(0, _s.faecher.indexWhere((f) => !f.fertig));
  }

  @override
  void dispose() {
    widget.uhr.rest.removeListener(_tickt);
    if (_amSchrank) Klang.instanz.dauertoene();
    _ruettel.dispose();
    _knoten.dispose();
    for (final t in [?_rufuhr, ?_lichtuhr, ?_vogeluhr, ..._spaeter]) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(Hausspiel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final alt = oldWidget;
    if (alt.uhr != widget.uhr) {
      alt.uhr.rest.removeListener(_tickt);
      widget.uhr.rest.addListener(_tickt);
    }
    if (_t.letzte case final t? when t.nr != _gesehen) {
      _gesehen = t.nr;
      _geschehen(t);
    }
    if (widget.gegner case (final m, final g) when g.faecherOffen > _gegnerOffen) {
      _gegnerOffen = g.faecherOffen;
      _gegnerWeiter(m, g);
    } else if (widget.gegner case (_, final g) when (g.schrank?.fehler ?? 0) > _gegnerFehler) {
      _gegnerFehler = g.schrank!.fehler;
      Klang.instanz.spiele('unruh_drueben_fehler', laut: 0.6);
    }
    if (!_seiten.contains(_seite) && _seiten.isNotEmpty && !_t.seitenVon(widget.ich).contains(_seite)) _seite = _seiten.first;
  }

  void _nach(int ms, VoidCallback was) => _spaeter.add(Timer(Duration(milliseconds: ms), () {
    if (mounted) was();
  }));

  /// Was ein Handgriff bewirkt hat, hört und spürt man in beiden Zimmern.
  void _geschehen(Tat t) {
    final l = L.of(context), k = Klang.instanz, hier = _amSchrank && !_drueben;
    switch (t.antwort) {
      case Antwort.falsch:
        k.spiele('ruettel', laut: hier ? 1 : 0.6);
        Haptics.heavy();
        if (!MediaQuery.disableAnimationsOf(context)) unawaited(_ruettel.forward(from: 0));
        _sage(hier ? l.unruh_falsch : l.unruh_falsch_drueben);
      case Antwort.fertig:
        k
          ..spiele('schlossauf', laut: hier ? 1 : 0.6)
          ..spiele('tisch_glocke', laut: 0.5, nach: const Duration(milliseconds: 260));
        Haptics.medium();
        _sage(l.unruh_fach_offen(widget.vorrat.schranktitel(_s.faecher[t.fach].werk)));
        if (t.fach == _fach) {
          _nach(1100, () {
            final n = [for (var i = 1; i <= _s.faecher.length; i++) (t.fach + i) % _s.faecher.length].where((i) => !_s.faecher[i].fertig).firstOrNull;
            if (n == null || _fach != t.fach) return;
            setState(() => _fach = n);
            _haltFest();
          });
        }
      case Antwort.weiter:
        if (_s.faecher[t.fach].werk != Werk.maus) k.spiele(_s.faecher[t.fach].werk == Werk.hebel ? 'stufe' : 'rasten', laut: 0.8);
      case Antwort.nichts:
    }
  }

  /// Nebenan ging ein Fach auf. Das macht hier Ärger: abwechselnd Kuckuck, Licht und Wind.
  void _gegnerWeiter(int m, Haustisch g) {
    final l = L.of(context), n = g.faecherOffen, von = g.schrank!.faecher.length;
    if (n == von) return;
    Klang.instanz.spiele('unruh_drueben_fach', laut: 0.7);
    _nach(300, () => _sage(l.unruh_gegner_fach(Mannschaft.name(l, m), n, von)));
    _nach(2200, () => _kommt(const [Laune.kuckuck, Laune.licht, Laune.wind][(n - 1) % 3]));
  }

  void _sage(String text) {
    _rufuhr?.cancel();
    _rufuhr = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _ruf = null);
    });
    setState(() => _ruf = text);
  }

  // --- Was unterwegs dazwischenkommt ---

  void _tickt() {
    final jetzt = widget.uhr.rest.value, vorher = _rest;
    _rest = jetzt;
    _werke();
    if (jetzt >= vorher || vorher - jetzt > 5) return;
    if (!_amSchrank && jetzt <= 10 && jetzt > 0) Klang.instanz.spiele('ticken', laut: 0.9);
    for (final MapEntry(key: bei, value: laune) in _s.launen.entries) {
      if (bei > vorher || bei <= jetzt - 1 || !_launen.add(bei)) continue;
      _kommt(laune);
    }
  }

  /// Das Uhrwerk tickt dort, wo der Schrank steht: mit jedem Fehler schneller, in der letzten halben Minute drängt ein
  /// zweites Werk dazu. Wird die Zeit knapp, wacht auch die Musik auf.
  void _werke() {
    final uhr = widget.uhr, rest = uhr.rest.value, laeuft = uhr.laeuft && rest > 0, eile = (1 - rest / 30).clamp(0.0, 1.0);
    final druck = ((1 - rest / 100).clamp(0.0, 1.0) * 10).round() / 10;
    if (druck != _druck) Musikregie.instanz.spieldruck(_druck = druck);
    if (!_amSchrank) return;
    final nah = _drueben ? 0.45 : 1.0;
    Klang.instanz.dauertoene({
      if (laeuft) 'quelle_unruh_werk': (laut: 0.5 * nah, tonhoehe: uhr.tempo),
      if (laeuft && eile > 0) 'quelle_unruh_eile': (laut: (0.2 + 0.6 * eile) * nah, tonhoehe: uhr.tempo),
    });
  }

  void _kommt(Laune laune) {
    final l = L.of(context), k = Klang.instanz;
    switch (laune) {
      case Laune.licht:
        if (!_amSchrank) return;
        k.spiele('lampen_aus');
        _sage(l.unruh_licht_aus);
        setState(() => _dunkel = true);
        _lichtuhr?.cancel();
        _lichtuhr = Timer(const Duration(seconds: 9), () {
          if (!mounted) return;
          k.spiele('lampen_an');
          setState(() => _dunkel = false);
        });
      case Laune.wind:
        if (_amSchrank && !_drueben || _seiten.length < 2) return;
        k.spiele('regung_stoff');
        _sage(l.unruh_wind);
        for (var i = 1; i <= 4; i++) {
          _nach(i * 190, () {
            k.spiele('blatt', laut: 0.7);
            setState(() => _seite = _seiten[(_seiten.indexOf(_seite) + 1 + i % 2) % _seiten.length]);
          });
        }
      case Laune.kuckuck:
        setState(() => _kuckuck = true);
        _sage(widget.vorrat.stimme('kuckuck', 0));
        for (var i = 0; i < 3; i++) {
          k.spiele('unruh_kuckuck', nach: Duration(milliseconds: i * 1050), streuung: 0);
        }
        _vogeluhr?.cancel();
        _vogeluhr = Timer(const Duration(milliseconds: 3400), () {
          if (mounted) setState(() => _kuckuck = false);
        });
    }
  }

  // --- Handgriffe ---

  void _tu(int fach, Seite seite, List<int> was) {
    final f = _s.faecher[fach];
    // Bei den beiden Hebeln zählt der Augenblick, auf Tausendstel.
    widget.onTu(fach, seite, f.werk == Werk.hebel ? (seite == Seite.schrank ? [was.first, widget.uhr.genau] : [widget.uhr.genau]) : was);
  }

  void _geh() {
    for (var i = 0; i < 3; i++) {
      Klang.instanz.spiele('schritt_holz', varianten: 3, nach: Duration(milliseconds: i * 130), laut: 0.7);
    }
    setState(() => _drueben = !_drueben);
    _werke();
    _haltFest();
  }

  /// Verschwindet der gewählte Knopf mit seinem Fach oder Zimmer, hören die Tasten trotzdem weiter zu.
  void _haltFest() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && !_knoten.hasFocus && (ModalRoute.of(context)?.isCurrent ?? true)) FokusRahmen.waehle(_knoten);
  });

  void _blaettere(int um) {
    if (_seiten.length < 2) return;
    Klang.instanz.spiele('blatt', laut: 0.6);
    setState(() => _seite = _seiten[(_seiten.indexOf(_seite) + um) % _seiten.length]);
    _haltFest();
  }

  void _oeffne(int i) {
    if (i >= _s.faecher.length || i == _fach) return;
    Klang.instanz.spiele('schublade', laut: 0.5);
    setState(() => _fach = i);
    _haltFest();
  }

  /// Der Controller drückt dieselben Tasten: LB und RB sind Bild auf und ab, Y ist N.
  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final n = e.logicalKey.keyId - LogicalKeyboardKey.digit1.keyId, buch = !_amSchrank || _drueben;
    if (e.logicalKey == LogicalKeyboardKey.pageDown) {
      buch ? _blaettere(1) : _oeffne((_fach + 1) % _s.faecher.length);
    } else if (e.logicalKey == LogicalKeyboardKey.pageUp) {
      buch ? _blaettere(-1) : _oeffne((_fach - 1) % _s.faecher.length);
    } else if (_t.allein && (e.logicalKey == LogicalKeyboardKey.keyH || e.logicalKey == LogicalKeyboardKey.keyN)) {
      _geh();
    } else if (n >= 0 && n < 9 && !buch) {
      _oeffne(n);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // --- Bilder ---

  @override
  Widget build(BuildContext context) {
    final buch = !_amSchrank || _drueben;
    return SpielMusik(
      ort: unruhAmSchrank,
      child: Focus(
        focusNode: _knoten,
        autofocus: true,
        onKeyEvent: _taste,
        child: Scaffold(
          backgroundColor: const Color(0xFF150D08),
          body: Stack(
            children: [
              Positioned.fill(
                child: Stack(
                  children: [
                    // Wer allein spielt, findet auf beiden Seiten alles so vor, wie es war.
                    if (_amSchrank) _zimmer(context, offen: !buch, von: -1, _schrank(context)),
                    if (!_amSchrank || _t.allein) _zimmer(context, offen: buch, von: 1, _buch(context)),
                  ],
                ),
              ),
              if (_klein(context)) ..._zurufe(context, buch: buch),
              if (_ruf case final r?)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.paddingOf(context).bottom + 84,
                  child: IgnorePointer(child: Center(child: Hausruf(r))),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _klein(BuildContext context) => widget.rufe.isNotEmpty && !MRahmen.doppelseite(context);

  /// Am Handy: ein Knopf oben, darunter klappt auf, was man hinüberrufen kann.
  List<Widget> _zurufe(BuildContext context, {required bool buch}) {
    final oben = MediaQuery.paddingOf(context).top + 6, l = L.of(context);
    return [
      if (_rufen)
        Positioned.fill(
          child: GestureDetector(behavior: HitTestBehavior.opaque, excludeFromSemantics: true, onTap: () => setState(() => _rufen = false), child: const ColoredBox(color: Color(0x66000000))),
        ),
      Positioned(
        top: oben,
        left: buch ? null : 8,
        right: buch ? 62 : null,
        child: IconButton(
          key: const ValueKey('unruh-rufen'),
          tooltip: l.gemeinsam_rufen,
          isSelected: _rufen,
          style: IconButton.styleFrom(foregroundColor: Holz.bein, backgroundColor: const Color(0xCC1D1210), minimumSize: const Size.square(MMass.tippflaeche)),
          icon: Icon(_rufen ? Icons.close_rounded : Icons.chat_bubble_rounded, size: 22),
          onPressed: () => setState(() => _rufen = !_rufen),
        ),
      ),
      if (_rufen)
        Positioned(
          top: oben + 60,
          left: 12,
          right: 12,
          child: Wrap(
            alignment: buch ? WrapAlignment.end : WrapAlignment.start,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in widget.rufe)
                Wortkarte(r.text, key: ValueKey('ruf-${r.id}'), onTap: () {
                  setState(() => _rufen = false);
                  widget.onRuf?.call(r.id);
                }),
            ],
          ),
        ),
    ];
  }

  Widget _zimmer(BuildContext context, Widget kind, {required bool offen, required double von}) => Positioned.fill(
    child: ExcludeFocus(
      excluding: !offen,
      child: ExcludeSemantics(
        excluding: !offen,
        child: IgnorePointer(
          ignoring: !offen,
          child: AnimatedSlide(
            offset: Offset(offen ? 0 : von, 0),
            duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 280),
            curve: Curves.easeInOut,
            child: kind,
          ),
        ),
      ),
    ),
  );

  Widget _schrank(BuildContext context) {
    final breit = MRahmen.doppelseite(context), hoch = MediaQuery.sizeOf(context).height;
    final krone = Schrankkrone(aussen: _s.aussen, vorrat: widget.vorrat, rest: widget.uhr.rest, fehler: _s.fehler, hoechstens: _s.plan.fehler, kuckuck: _kuckuck);
    final werk = AnimatedBuilder(
      animation: _ruettel,
      builder: (context, kind) => Transform.translate(offset: Offset(math.sin(_ruettel.value * math.pi * 7) * 9 * (1 - _ruettel.value), 0), child: kind),
      child: _werk(context, breit),
    );
    return Stack(
      children: [
        const Positioned.fill(child: AlsBild(child: CustomPaint(painter: Holzflaeche(saat: 77, radius: 0), child: SizedBox.expand()))),
        SafeArea(
          child: breit
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
                  child: Row(
                    children: [
                      SizedBox(
                        width: math.min(460, MediaQuery.sizeOf(context).width * 0.38),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: math.min(250, hoch * 0.32), child: krone),
                            const SizedBox(height: 16),
                            Expanded(child: _faecher(context, breit: true)),
                            if (_t.allein) ...[const SizedBox(height: 10), _tuer(context)],
                            _tasten(context, buch: false),
                            if (widget.gegner case final g?) Padding(padding: const EdgeInsets.only(top: 10), child: _gegnerstand(context, g)),
                            if (widget.kopf case final k?) ...[const SizedBox(height: 12), k],
                          ],
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(child: Padding(padding: const EdgeInsets.only(top: 44), child: werk)),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(padding: const EdgeInsets.fromLTRB(10, 2, 10, 0), child: SizedBox(height: (hoch * 0.2).clamp(104, 168), width: double.infinity, child: krone)),
                    Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 8), child: werk)),
                    if (widget.gegner case final g?) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 6), child: _gegnerstand(context, g)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      child: Row(
                        children: [
                          Expanded(child: _faecher(context, breit: false)),
                          if (_t.allein) ...[const SizedBox(width: 8), _tuer(context, klein: true)],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        if (_dunkel)
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (e) => setState(() => _finger = e.localPosition),
              onPointerMove: (e) => setState(() => _finger = e.localPosition),
              onPointerHover: (e) => setState(() => _finger = e.localPosition),
              child: CustomPaint(key: const ValueKey('dunkel'), painter: _Funzel(_finger)),
            ),
          ),
        Positioned(top: MediaQuery.paddingOf(context).top + 6, right: 8, child: ZuKnopf(onZu: widget.onZu)),
      ],
    );
  }

  /// Das offene Fach, dahinter dunkles Holz, darüber, was man tun soll.
  Widget _werk(BuildContext context, bool breit) {
    final f = _s.faecher[_fach], v = widget.vorrat, s = MSchrift.von(context), leser = _t.allein || _t.ohneNetz ? null : [for (final id in _t.leser) if (_t.seitenVon(id).contains(f.werk)) widget.namen[id]].nonNulls.join(', ');
    return CustomPaint(
      painter: const Holzflaeche(saat: 7, versenkt: true),
      child: Padding(
        padding: EdgeInsets.fromLTRB(breit ? 26 : 12, breit ? 20 : 9, breit ? 26 : 12, breit ? 22 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(v.schranktitel(f.werk), maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: breit ? 32 : 22, height: 1.1, color: Holz.messingHell))),
                if (f.schritte > 1 && f.werk != Werk.papagei && f.werk != Werk.kommode) Lampenreihe(an: f.stand, von: f.schritte),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              leser == null || leser.isEmpty ? v.schranktext(f.werk) : '${v.schranktext(f.werk)} ${L.of(context).unruh_liest(leser)}',
              style: s.text.copyWith(fontSize: breit ? 19 : 15.5, height: 1.25, color: const Color(0xFFE9D9BD)),
            ),
            SizedBox(height: breit ? 14 : 8),
            Expanded(
              child: _Lupe(
                child: werkbild(
                  f,
                  key: ValueKey('werk-${_t.schritt}-$_fach'),
                  vorrat: v,
                  papagei: _papagei,
                  rest: widget.uhr.rest,
                  letzte: tatAn(_t, _fach),
                  onTu: (was) => _tu(_fach, Seite.schrank, was),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faecher(BuildContext context, {required bool breit}) {
    final v = widget.vorrat, l = L.of(context), s = MSchrift.von(context);
    Widget tuer(int i, Fach f) {
      final an = i == _fach, titel = v.schranktitel(f.werk);
      return Semantics(
        button: true,
        selected: an,
        label: f.fertig ? l.unruh_fach_offen(titel) : titel,
        excludeSemantics: true,
        onTap: () => _oeffne(i),
        child: MTipp(
          key: ValueKey('fach-$i'),
          onTap: () => _oeffne(i),
          child: AlsBild(
            rand: 3,
            child: CustomPaint(
              painter: _Fachtuer(i, an: an, offen: f.fertig),
              child: breit
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Icon(werkzeichen(f.werk), size: 28, color: an ? Holz.messingHell : const Color(0xFFD9C39B)),
                          const SizedBox(width: 14),
                          Expanded(child: Text(titel, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 21, height: 1.1, fontWeight: FontWeight.w700, color: an ? Holz.messingHell : const Color(0xFFE9D9BD)))),
                          const SizedBox(width: 30),
                        ],
                      ),
                    )
                  : Center(child: Padding(padding: const EdgeInsets.only(top: 8), child: Icon(werkzeichen(f.werk), size: 27, color: an ? Holz.messingHell : const Color(0xFFD9C39B)))),
            ),
          ),
        ),
      );
    }

    if (!breit) {
      return SizedBox(
        height: 58,
        child: Row(
          children: [
            for (final (i, f) in _s.faecher.indexed) ...[if (i > 0) const SizedBox(width: 6), Expanded(child: tuer(i, f))],
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final n = _s.faecher.length, h = ((box.maxHeight - (n - 1) * 8) / n).clamp(40.0, 66.0);
        return Column(
          children: [
            for (final (i, f) in _s.faecher.indexed) Padding(padding: EdgeInsets.only(top: i > 0 ? 8 : 0), child: SizedBox(height: h, child: tuer(i, f))),
          ],
        );
      },
    );
  }

  /// Eine schmale Zeile: wie weit die anderen sind.
  Widget _gegnerstand(BuildContext context, (int, Haustisch) gegner) {
    final (m, g) = gegner;
    final l = L.of(context), n = g.schrank!.faecher.length, zu = g.phase == Hausphase.danach && !g.geschafft;
    return Semantics(
      label: zu ? l.unruh_gegner_zu(Mannschaft.name(l, m)) : '${Mannschaft.name(l, m)}, ${l.unruh_offene_faecher(g.faecherOffen, n)}',
      excludeSemantics: true,
      child: SizedBox(
        height: 30,
        child: Row(
          children: [
            Kopf((look: Mannschaft.bilder[m], name: ''), Mannschaft.farben[m], groesse: 30, name: false),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                Mannschaft.name(l, m),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: MSchrift.von(context).text.copyWith(fontSize: 16.5, height: 1.1, fontWeight: FontWeight.w700, color: Mannschaft.farben[m]),
              ),
            ),
            if (zu) Icon(Icons.lock_rounded, size: 22, color: Mannschaft.farben[m]) else Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Lampenreihe(an: g.faecherOffen, von: n))),
          ],
        ),
      ),
    );
  }

  /// Allein: hinüber ins andere Zimmer.
  Widget _tuer(BuildContext context, {bool klein = false}) {
    final l = L.of(context), wohin = _drueben ? l.unruh_zum_schrank : l.unruh_zum_buch, bild = _drueben ? Icons.door_sliding_rounded : Icons.menu_book_rounded;
    if (!klein) return MKnopf(key: const ValueKey('hinueber'), text: wohin, icon: bild, breit: true, onPressed: _geh);
    return SizedBox(
      width: 84,
      height: 58,
      child: Beinknopf(key: const ValueKey('hinueber'), name: wohin, onTap: _geh, child: Icon(bild, size: 30, color: Holz.tinte)),
    );
  }

  /// Am Rechner und am Controller steht dabei, welche Taste was tut.
  Widget _tasten(BuildContext context, {required bool buch}) => ValueListenableBuilder(
    valueListenable: Eingabe.pad,
    builder: (context, pad, _) {
      if (!pad && !Eingabe.tastatur) return const SizedBox.shrink();
      final l = L.of(context), stil = MSchrift.von(context).text.copyWith(fontSize: 16, height: 1.2, color: const Color(0xFFE9D9BD));
      Widget paar(List<Widget> tasten, String text) => Row(mainAxisSize: MainAxisSize.min, children: [for (final t in tasten) Padding(padding: const EdgeInsets.only(right: 5), child: t), Text(text, style: stil)]);
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(
          spacing: 16,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: [
            if ((buch ? _seiten : _s.faecher).length > 1) paar([MTaste(l.unruh_taste_auf, pad: 'LB', hell: true), MTaste(l.unruh_taste_ab, pad: 'RB', hell: true)], buch ? l.unruh_taste_seite : l.unruh_taste_fach),
            if (_t.allein) paar([const MTaste('H', pad: 'Y', hell: true)], l.unruh_taste_zimmer),
          ],
        ),
      );
    },
  );

  Widget _buch(BuildContext context) {
    final i = _s.faecher.indexWhere((f) => f.werk == _seite), da = i >= 0;
    return Handbuchblatt(
      buch: _s.buch,
      vorrat: widget.vorrat,
      papagei: _papagei,
      seiten: _seiten,
      fremde: _t.allein ? const {} : {for (final id in _t.leser) if (id != widget.ich) for (final w in _t.seitenVon(id)) if (!_seiten.contains(w)) w: widget.namen[id] ?? ''},
      seite: _seite,
      onSeite: (w) {
        if (w != _seite) Klang.instanz.spiele('blatt', laut: 0.6);
        setState(() => _seite = w);
      },
      fach: da && _seite.zuZweit ? _s.faecher[i] : null,
      letzte: da ? tatAn(_t, i) : null,
      onTu: da && _seite.zuZweit ? (was) => _tu(i, Seite.buch, was) : null,
      offen: {for (final f in _s.faecher) if (f.fertig) f.werk},
      uhr: widget.uhr.rest,
      kopf: widget.kopf,
      rand: _klein(context) ? 54 : 0,
      fuss: MRahmen.doppelseite(context)
          ? Column(
              children: [
                if (_t.allein) _tuer(context),
                _tasten(context, buch: true),
                if (widget.gegner case final g?) Padding(padding: const EdgeInsets.only(top: 10), child: _gegnerstand(context, g)),
              ],
            )
          : (_t.allein ? _tuer(context) : (widget.gegner == null ? null : _gegnerstand(context, widget.gegner!))),
      onZu: widget.onZu,
    );
  }
}

/// Eine kurze Meldung unten im Bild.
class Hausruf extends StatelessWidget {
  const Hausruf(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 520),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
      decoration: BoxDecoration(color: const Color(0xF2221710), borderRadius: BorderRadius.circular(10), border: Border.all(color: Holz.messing, width: 1.5)),
      child: Text(text, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 18, height: 1.25, color: Holz.bein)),
    ),
  );
}

/// Die Tür eines Fachs mit seiner Lampe.
class _Fachtuer extends CustomPainter {
  const _Fachtuer(this.nr, {required this.an, required this.offen});
  final int nr;
  final bool an, offen;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, breit = s.width > 140;
    if (an) c.drawRRect(RRect.fromRectAndRadius(r.inflate(2.5), const Radius.circular(8)), messing(r));
    maleHolz(c, r, radius: 6, saat: 50 + nr, quer: true, von: an ? Holz.hell : Holz.mitte, bis: an ? Holz.mitte : Holz.dunkel);
    maleKante(c, r, radius: 6);
    if (breit) maleKante(c, r.deflate(7), radius: 4, breite: 1.4, versenkt: true);
    maleLampe(c, breit ? Offset(r.right - 26, r.center.dy) : Offset(r.center.dx, 11), breit ? 7 : 4.5, Holz.lampeAn, an: offen);
  }

  @override
  bool shouldRepaint(_Fachtuer alt) => alt.an != an || alt.offen != offen;
}

/// Alles schwarz bis auf einen Lichtkegel unter dem Finger.
class _Funzel extends CustomPainter {
  const _Funzel(this.o);
  final Offset? o;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, mitte = o ?? Offset(s.width / 2, s.height * 0.55), g = math.min(s.shortestSide * 0.3, 190.0);
    c.drawRect(r, Paint()..shader = RadialGradient(colors: const [Color(0x33000000), Color(0x77000000), Color(0xF8000000)], stops: const [0, 0.55, 1]).createShader(Rect.fromCircle(center: mitte, radius: g)));
  }

  @override
  bool shouldRepaint(_Funzel alt) => alt.o != o;
}

/// Auf großen Schirmen wächst das Werk mit, statt klein in der Mitte zu sitzen. Am Handy ändert sich nichts.
class _Lupe extends StatelessWidget {
  const _Lupe({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final k = math.min(box.maxWidth / 600, box.maxHeight / 430).clamp(1.0, 2.0);
      final m = MediaQuery.of(context);
      return FittedBox(
        child: SizedBox(
          width: box.maxWidth / k,
          height: box.maxHeight / k,
          // Fertig abgelegte Bilder (AlsBild) richten sich hiernach und bleiben so auch vergrößert scharf.
          child: MediaQuery(data: m.copyWith(devicePixelRatio: m.devicePixelRatio * k), child: child),
        ),
      );
    },
  );
}
