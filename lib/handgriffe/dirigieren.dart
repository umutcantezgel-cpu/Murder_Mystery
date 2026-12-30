import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/dirigieren.dart';
import 'dirigieren_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Den Liederkranz dirigieren, der nur mit Liedern antwortet ([DirigierSpiel]).
class Dirigieren extends StatefulWidget {
  const Dirigieren({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Dirigieren> createState() => _DirigierenState();
}

class _DirigierenState extends HandgriffZustand<Dirigieren> {
  late final _spiel = DirigierSpiel(widget.szene);

  /// Für Tests.
  DirigierSpiel get spiel => _spiel;
  Dirigierplan get plan => _plan!;

  /// Der Punkt, zu dem der Taktstock als Nächstes muss.
  Offset get ziel => _punkte[_spiel.taktteil(_spiel.schlag)];
  List<Offset> get _punkte => _plan!.punkte(_spiel.lied?.takt ?? 4);

  Dirigierplan? _plan;
  Dirigiermaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false, _geuebt = false;
  double _frageDa = 0, _nebel = 0;
  int _letztes = -1;
  String? _bild;
  final _spur = <Offset>[];

  String? get _wer => widget.szene.text('wer').isEmpty ? null : widget.szene.text('wer');

  @override
  void initState() {
    super.initState();
    // Fünf Herren summen leise. Die Musik tritt zurück.
    Klang.instanz.musikWeichen(0.12, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  LookDef? _leiter() {
    if (widget.szene['aussehen'] case final Map<dynamic, dynamic> j) return LookDef.fromJson(j.cast<String, dynamic>());
    return _wer == null ? null : widget.leute?.call(_wer!)?.look;
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Dirigierplan(frei, flaeche, _spiel.blaetter.length);
    _maler?.dispose();
    _maler = Dirigiermaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), leiter: _leiter());
    if (erst) _zeiger = p.blaetter.first.center;
  }

  // ------------------------------------------------------------------- Finger

  bool _trifft(Offset p) {
    final s = _spiel;
    if (s.lage != Chorlage.dirigieren || s.vonSelbst || s.schlag >= s.ziel) return false;
    return (p - ziel).distance < _plan!.punktR * 1.5 && s.schlage(_hoere);
  }

  int _blattBei(Offset p) => _plan!.blaetter.indexWhere((r) => r.inflate(0.3).contains(p));

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    _spiel.eile();
    _spur.clear();
    _trifft(p);
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    _spur.add(p);
    if (_spur.length > 14) _spur.removeAt(0);
    // Auch ein schneller Strich geht nicht am Punkt vorbei.
    final n = math.max(1, (p - von).distance ~/ 1.5);
    for (var i = 1; i <= n; i++) {
      if (_trifft(Offset.lerp(von, p, i / n)!)) break;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    _spur.clear();
    final i = _blattBei(p);
    if (kurz && i >= 0 && !_spiel.vonSelbst) _spiel.waehle(i, _hoere);
  }

  @override
  void verwerfe() => _spur.clear();

  /// Mit Tasten springt der Zeiger von selbst dorthin, wo es weitergeht.
  void _folge() {
    if (!zeigerSichtbar) return;
    final s = _spiel;
    if (s.lage == Chorlage.dirigieren && s.schlag < s.ziel) _zeiger = ziel;
    if (s.lage != Chorlage.waehlen) return;
    // Zum nächsten Blatt nach dem, das zuletzt dran war.
    final n = s.blaetter.length, offen = [for (var i = 1; i <= n; i++) (_letztes + i) % n].where((i) => !s.blaetter[i].fertig);
    if (offen.isNotEmpty) _zeiger = _plan!.blaetter[offen.first].center;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _folge();
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  double _sagt(String text, String sonst) {
    final t = text.isEmpty ? sonst : text, wer = text.isEmpty ? null : _wer;
    melde(t, wer: wer);
    return (Vorleser.dauer(context, t, wer: wer)?.inMilliseconds ?? t.length * 52) / 1000 + 0.6;
  }

  /// Die Töne eines Schlags, vierstimmig, so schnell wie die Hand zuletzt war.
  void _summe(int n) {
    final s = _spiel;
    for (final (nach, _, stimmen) in s.lied!.imSchlag(n)) {
      for (final (i, laut) in const [0.5, 0.26, 0.28, 0.42].indexed) {
        Klang.instanz.taste(stimmen[i], art: 'summen', laut: laut, lage: const [-0.35, 0.3, -0.1, 0.5][i], nach: Duration(milliseconds: (nach * s.tempo * 1000).round() + 6 * i));
      }
    }
  }

  void _hoere(Chorsagt was) {
    final l = L.of(context), s = _spiel, p = _plan!;
    switch (was) {
      case Chorsagt.frage:
        ruheTasten();
        _frageDa = 0;
        _klinge('zettel', 0.4);
        melde(null);
        _folge();
      case Chorsagt.blatt:
        ruheTasten();
        Haptics.selection();
        _klinge('hand_blatt', 0.5);
        if (!_geuebt) melde(l.handgriff_dirigieren_punkte);
        _letztes = s.blatt!;
        _bild = s.blaetter[s.blatt!].lied;
        _nebel = 0;
        _folge();
      case Chorsagt.schlag:
        Haptics.light();
        _geuebt = _geuebt || s.schlag > 3;
        if (s.schlag == 5) melde(null);
        _summe(s.schlag - 1);
        zeigeEffekt(_punkte[s.taktteil(s.schlag - 1)]);
        _folge();
      case Chorsagt.schnell:
        _sagt(widget.szene.text('schnell'), l.handgriff_dirigieren_schnell);
      case Chorsagt.licht:
        for (var i = 0; i < 7; i++) {
          _klinge(i.isEven ? 'regung_fuss' : 'regung_stoff', i.isEven ? 0.4 : 0.14, 0.9 + 0.04 * i, 380 * i);
        }
        melde(l.handgriff_dirigieren_licht);
      case Chorsagt.ertappt:
        Haptics.medium();
        ruheTasten();
        _klinge('eigen_pfiff', 0.4);
        _klinge('eigen_raeusper', 0.4, 0.9, 350);
        _sagt(widget.szene.text('ertappt'), l.handgriff_dirigieren_ertappt);
        _folge();
      case Chorsagt.weiter:
        melde(l.handgriff_dirigieren_weiter);
        _folge();
      case Chorsagt.richtig:
        ruheTasten();
        zeigeEffekt(p.blaetter[s.blatt!].center, funkeln: true);
        final g = s.frage.gut;
        melde(g.isEmpty ? null : g);
        s.bleibt = math.max(2.4, (Vorleser.dauer(context, g)?.inMilliseconds ?? g.length * 52) / 1000 + 0.6);
      case Chorsagt.falsch:
        ruheTasten();
        Haptics.light();
        _klinge('eigen_raeusper', 0.5);
        _klinge('eigen_raeusper', 0.35, 1.2, 420);
        s.bleibt = math.max(1.9, _sagt(widget.szene.text('falsch'), l.handgriff_dirigieren_falsch) * 0.75);
      case Chorsagt.geschafft:
        melde(null);
        Haptics.medium();
        // Zum Schluss ein Akkord, ganz leise.
        for (final (i, m) in const [43, 50, 55, 59].indexed) {
          Klang.instanz.taste(m, art: 'summen', laut: 0.36, nach: Duration(milliseconds: 90 * i));
        }
    }
  }

  void _tipp() {
    final s = _spiel, erst = s.glimmt == null && !s.passt;
    s.tipp(_hoere);
    if (erst && s.glimmt != null) melde(L.of(context).handgriff_dirigieren_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null || s.fragen.isEmpty) return true;
    (Chorlage, int, int, bool) merke() => (s.lage, s.nr, s.erledigt, s.seitEnde > 0.8);
    final vorher = merke();
    s.schritt(dt, _hoere);
    _frageDa = math.min(1, _frageDa + dt * 2.4);
    final soll = s.lage == Chorlage.nickt || s.lage == Chorlage.schuettelt ? 1.0 : (s.lage == Chorlage.dirigieren ? s.bild : 0.0);
    _nebel += (soll - _nebel).clamp(-dt * 1.4, dt * 1.4);
    if (vorher != merke()) {
      if (s.lage == Chorlage.waehlen) _folge();
      setState(() {});
    }
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_dirigieren_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.fragen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Dirigierplan.teil,
      meldung: meldung ?? (_geuebt ? null : l.handgriff_dirigieren_anfang),
      fertig: s.fertig && s.seitEnde > 0.8 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('dirigieren-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('dirigieren-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DirigierenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 5);
    if (s.fragen.isEmpty) return;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Dirigiermaler.bild(c, m.grund, Offset.zero & p.g);
    m.schiff(c, t, nebelDa: z._nebel, lied: z._bild);
    if (!s.fertig) m.frage(c, s.frage.text, Curves.easeOut.transform(z._frageDa));
    bool titel(int i) => !s.stumm || s.blaetter[i].gehoert;
    m
      ..pult(c, t, titel: s.blatt != null && titel(s.blatt!))
      ..punkte(c, t, puls: puls);
    for (var i = 0; i < s.blaetter.length; i++) {
      m.blatt(c, i, t, titel: titel(i), glimmt: s.glimmt == i ? 0.5 + 0.5 * puls : 0);
    }
    if (s.lage == Chorlage.dirigieren) {
      final frei = z.zeigerSichtbar || p.feld.contains(z._zeiger);
      final spitze = s.vonSelbst || !frei ? _selbst(s, p) : z._zeiger;
      m.stock(c, spitze, z._spur);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar && s.lage != Chorlage.dirigieren) maleZeiger(c, z._zeiger);
    c.restore();
  }

  /// Führt die Hilfe, geht der Stock von Punkt zu Punkt.
  Offset _selbst(DirigierSpiel s, Dirigierplan p) {
    final o = p.punkte(s.lied!.takt);
    if (s.schlag == 0) return o[s.taktteil(0)] + Offset(p.punktR * 2, p.punktR * 2);
    return Offset.lerp(o[s.taktteil(s.schlag - 1)], o[s.taktteil(s.schlag)], s.vonSelbst ? Curves.easeIn.transform((s.seitSchlag / 0.44).clamp(0, 1)) : 0)!;
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
