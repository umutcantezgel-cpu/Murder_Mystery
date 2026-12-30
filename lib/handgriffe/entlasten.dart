import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/entlasten.dart';
import 'bild/radiobau.dart' show Radiomaler;
import 'entlasten_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Jemanden entlasten, ganz wörtlich: Jeder Verdacht verliert sein Gewicht, bis die Waage den Verdächtigen wieder absetzt ([EntlastenSpiel]).
class Entlasten extends StatefulWidget {
  const Entlasten({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Entlasten> createState() => _EntlastenState();
}

class _EntlastenState extends HandgriffZustand<Entlasten> {
  late final _spiel = EntlastenSpiel(widget.szene);

  /// Für Tests.
  EntlastenSpiel get spiel => _spiel;
  Waagenplan get plan => _plan!;

  Waagenplan? _plan;
  Waagenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _streicht = false;

  /// Was man trägt, was man nur angetippt hat, und über welchem Verdacht man gerade ist.
  Entlastung? _traegt, _gewaehlt;
  Verdachtslast? _ueber;
  final _lage = <int, Offset>{}, _platz = <Offset>[], _hebt = <double>[], _hell = <double>[];
  double _name = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Waagenplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Waagenmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _platz
      ..clear()
      ..addAll([for (final z in p.zellen) z.center]);
    _lage
      ..clear()
      ..addAll({for (final l in _spiel.lasten) l.nr: p.liegt(l)});
    if (_hebt.isEmpty) {
      _hebt.addAll([for (final _ in _spiel.gegen) 0]);
      _hell.addAll([for (final _ in _spiel.lasten) 0]);
    }
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => _spiel.phase == Wiegephase.streichen ? _plan!.name.center : Offset(_plan!.feld.center.dx, _plan!.feld.top);

  /// Wo ein Verdacht gerade auf der Schale steht.
  Offset ort(Verdachtslast l) => _plan!.schale(links: true) + (_lage[l.nr] ?? _plan!.liegt(l));

  // ------------------------------------------------------------------- Finger

  Verdachtslast? _lastBei(Offset p, [double weit = 0.8]) {
    Verdachtslast? nah;
    var d = double.infinity;
    for (final l in _spiel.lasten) {
      if (l.weg) continue;
      final k = _plan!.kasten(l, ort(l)), e = (k.center - p).distance;
      if (k.inflate(weit).contains(p) && e < d) {
        nah = l;
        d = e;
      }
    }
    return nah;
  }

  Entlastung? _gegenBei(Offset p) => _spiel.phase != Wiegephase.wiegen ? null : _spiel.gegen.where((g) => !g.weg && _plan!.zellen[g.nr].contains(p)).firstOrNull;

  /// Die Mitte des Dings, das am Finger hängt.
  Offset get _hand => _zeiger - Offset(0, finger ? 3.4 : 0);

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _zieht = false;
    _traegt = _gegenBei(p);
    _streicht = _spiel.phase == Wiegephase.streichen && _plan!.name.inflate(2.5).contains(p);
  }

  @override
  void bewege(Offset p) {
    final alt = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    if (_streicht) {
      if (!_zieht && (p - _von).distance < 1.2) return;
      final n = _plan!.name;
      double x(Offset o) => (o.dx - n.left) / n.width;
      if (!n.inflate(4).contains(p)) return;
      if (!_zieht) {
        _zieht = true;
        _klinge('stift', 0.5, 0.9);
      }
      if ((p.dx - alt.dx).abs() > 0.4 && _spiel.strichBis < 0.95) _klinge('stift', 0.12, 1.1);
      _hoere(_spiel.streiche(x(alt), x(p)));
      return;
    }
    final t = _traegt;
    if (t == null) return;
    if (!_zieht) {
      if ((p - _von).distance < 1.3) return;
      _zieht = true;
      _gewaehlt = null;
      Haptics.selection();
      _klinge('stift', 0.3, 1.2);
      _sage(t.text, t.wer);
    }
    final u = _lastBei(_hand);
    if (u != _ueber) {
      _ueber = u;
      if (u != null) {
        Haptics.selection();
        melde(u.text);
      }
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final t = _traegt, zog = _zieht, u = _ueber, streicht = _streicht;
    _traegt = null;
    _ueber = null;
    _zieht = _streicht = false;
    if (streicht) {
      if (!zog) _spiel.zieheDurch();
      return;
    }
    if (t != null && zog) {
      final l = u ?? _lastBei(p);
      if (l != null) _lege(t, l);
      return;
    }
    if (t != null) {
      Haptics.selection();
      _klinge('stift', 0.3, 1.2);
      _sage(t.text, t.wer);
      setState(() => _gewaehlt = _gewaehlt == t ? null : t);
      return;
    }
    if (_spiel.phase != Wiegephase.wiegen) return;
    if (_lastBei(p) case final l?) {
      if (_gewaehlt case final g?) {
        _lege(g, l);
      } else {
        Haptics.selection();
        melde(l.text);
      }
    } else if (_plan!.schale(links: false).translate(0, -5) - p case final d when d.distance < 8) {
      _spiel.schwung += 1.2;
      Haptics.selection();
      _klinge('stiftsitz', 0.3, 1.5);
      // Wer angestupst wird, beschwert sich.
      if (widget.szene.liste('wackelt').firstOrNull case final w?) _sage(w.text('text'), w.text('wer'));
    }
  }

  void _lege(Entlastung g, Verdachtslast l) {
    setState(() => _gewaehlt = null);
    _hoere(_spiel.lege(g, l), last: l, mit: g);
  }

  @override
  void verwerfe() {
    _traegt = null;
    _ueber = null;
    _zieht = _streicht = false;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);
  void _sage(String t, String w) => t.isEmpty ? null : melde(t, wer: w.isEmpty ? null : w);

  void _hoere(Wiegeding? was, {Verdachtslast? last, Entlastung? mit}) {
    final l = L.of(context), s = _spiel, p = _plan!;
    switch (was) {
      case null:
        return;
      case Wiegeding.leicht || Wiegeding.alle:
        Haptics.medium();
        _klinge('hand_waagekippt', 0.7);
        // Mit jedem Verdacht weniger klingt es ein Stück heller.
        for (final (i, n) in const [0, 4, 7].indexed) {
          Klang.instanz.taste(60 + 2 * (s.lasten.length - s.uebrig) + n, art: 'spieluhr', laut: 0.3, nach: Duration(milliseconds: 90 * i + 120));
        }
        zeigeEffekt(p.kasten(last!, ort(last)).center, funkeln: true);
        last.leicht.isEmpty ? melde(l.handgriff_entlasten_leicht) : _sage(last.leicht, last.wer);
        if (was == Wiegeding.alle) {
          _klinge('hand_gewicht', 0.7, 0.8, 700);
          if (zeigerSichtbar) _zeiger = _weiter;
        }
      case Wiegeding.falsch:
        Haptics.light();
        _klinge('hand_gewicht', 0.5, 1.15);
        final w = widget.szene.liste('wackelt');
        if (w.isEmpty) {
          melde(l.handgriff_entlasten_falsch);
        } else {
          final z = w[(s.irrtum - 1) % w.length];
          _sage(z.text('text'), z.text('wer'));
        }
      case Wiegeding.nichts:
        Haptics.light();
        _klinge('stiftfall', 0.3, 1.6);
        mit!.falsch.isEmpty ? melde(l.handgriff_entlasten_nichts) : _sage(mit.falsch, mit.wer);
      case Wiegeding.gestrichen:
        ruheTasten();
        Haptics.medium();
        _klinge('stift', 0.6, 0.8);
        _klinge('erfolg', 0.45, 1, 500);
        for (var i = 0; i < s.rest.length; i++) {
          _klinge('stift', 0.3, 1.1 + 0.05 * i, 300 + 900 * i);
        }
        melde(null);
      case Wiegeding.geschafft:
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    _gewaehlt = null;
    verwerfe();
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig;
    s.schritt(dt, _hoere);
    double nah(double v) => 1 - math.exp(-dt * v);
    for (final l in s.lasten) {
      // Wer gerade davonfliegt, bleibt, wo er war.
      if (!l.weg) _lage[l.nr] = Offset.lerp(_lage[l.nr], p.liegt(l), nah(7))!;
      _hell[l.nr] += ((_ueber == l || _gewaehlt != null && !l.weg ? (_ueber == l ? 1 : 0.35) : 0) - _hell[l.nr]) * nah(12);
    }
    for (final g in s.gegen) {
      final traegt = _traegt == g && _zieht;
      _platz[g.nr] = Offset.lerp(_platz[g.nr], traegt ? _hand : p.zellen[g.nr].center, nah(traegt ? 26 : 11))!;
      _hebt[g.nr] += ((traegt || _gewaehlt == g ? 1 : 0) - _hebt[g.nr]) * nah(12);
    }
    _name += ((s.phase == Wiegephase.wiegen ? 0 : 1) - _name) * nah(3);
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  String _zeile(L l) => switch (_spiel.phase) {
    Wiegephase.wiegen when _spiel.uebrig == _spiel.lasten.length && _spiel.irrtum == 0 => widget.szene.text('anfang', l.handgriff_entlasten_hilfe),
    Wiegephase.streichen => l.handgriff_entlasten_streichen,
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_entlasten_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.getan}/${s.insgesamt}',
      meldungUnten: g.height > g.width * 0.9 ? null : Waagenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('entlasten-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('entlasten-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _EntlastenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Radiomaler.bild(c, m.grund, Offset.zero & p.g);
    m
      ..name(c, z._name, t, wartet: s.phase == Wiegephase.streichen)
      ..rest(c)
      ..waage(c, t)
      ..figur(c, p.schale(links: false), ((s.winkel + 1) / 2).clamp(0.0, 1.0), t);
    for (final l in s.lasten) {
      if (!l.weg) m.last(c, l, z.ort(l), t, leuchtet: z._hell[l.nr]);
    }
    for (final l in s.lasten) {
      if (l.weg) m.last(c, l, z.ort(l), t);
    }
    final da = 1 - z._name;
    for (final g in s.gegen) {
      if (g.weg || g == z._traegt && z._zieht || da < 0.02) continue;
      final n = g.seitNein < 0.6 ? math.sin(g.seitNein * 34) * (1 - g.seitNein / 0.6) : 0.0;
      m.gegen(c, g, z._platz[g.nr] + Offset(n, 0), hebt: z._hebt[g.nr], deckt: da);
    }
    if (z._traegt case final g? when z._zieht) m.gegen(c, g, z._platz[g.nr], hebt: z._hebt[g.nr], traegt: true);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
