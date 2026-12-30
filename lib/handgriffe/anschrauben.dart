import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'anschrauben_spiel.dart';
import 'bild/anschrauben.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein altes Schaltpult, an dem die Namen fehlen: Stecker ansehen, hineinhören, Schilder anschrauben ([SchraubSpiel]).
class Anschrauben extends StatefulWidget {
  const Anschrauben({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Anschrauben> createState() => _AnschraubenState();
}

class _AnschraubenState extends HandgriffZustand<Anschrauben> {
  late final _spiel = SchraubSpiel(widget.szene);

  /// Für Tests.
  SchraubSpiel get spiel => _spiel;
  Schraubplan get plan => _plan!;

  Schraubplan? _plan;
  Schraubmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false;

  /// Das Schild in der Hand kam gerade erst vom Tablett.
  bool _frisch = false;

  /// Welche Schraube gedreht wird, und wo der Finger darum herum zuletzt war.
  int? _dreht, _stecker;
  double? _winkel;
  double _seitDruck = 0, _seitDreh = 9, _wackelt = 0;

  /// Wo jedes Schild gerade ist: Mitte, Höhe, Drehung.
  final _lage = <int, (Offset, double, double)>{};
  late final _hoch = List.filled(_spiel.orte.length, 0.0), _licht = List.filled(_spiel.orte.length, 0.0);

  /// In der Nahaufnahme: aufgeblendet, und ein Schild, das gerade abfällt.
  double _auf = 0, _faellt = 9;
  int? _ab, _abOrt;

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
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Schraubplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Schraubmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    _lage.clear();
    if (erst) _zeiger = _weiter;
  }

  Offset get _weiter => _plan!.pult.bottomCenter + const Offset(0, 0.4);

  int? _ortBei(Offset p) {
    final i = _plan!.spalten.indexWhere((r) => r.contains(p));
    return i < 0 ? null : i;
  }

  /// Wohin ein Schild gehört, das man hier loslässt: die Spalte darunter oder die Nahaufnahme.
  int? _zielBei(Offset p) => _ortBei(p) ?? (_plan!.lupe.contains(p) ? _spiel.an : null);

  int? _schildBei(Offset p) {
    for (final (i, r) in _plan!.schilder.indexed) {
      if (r.contains(p) && _spiel.wo(i) == null) return i;
    }
    return null;
  }

  /// Das lockere Schild in der Nahaufnahme.
  Schraubort? get _locker {
    final a = _spiel.an;
    return a != null && _spiel.orte[a].schild != null && !_spiel.orte[a].fest ? _spiel.orte[a] : null;
  }

  int? _schraubeBei(Offset p) {
    final o = _locker, t = _plan!;
    if (o == null || _spiel.hand != null) return null;
    final nah = [for (var i = 0; i < 2; i++) if (o.schrauben[i] < 1 && (p - t.schraube(i)).distance < math.max(t.gross.height * 0.62, rand)) i]..sort((a, b) => (p - t.schraube(a)).distance.compareTo((p - t.schraube(b)).distance));
    return nah.firstOrNull;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _seitDruck = 0;
    lebe();
    final s = _spiel, t = _plan!;
    if (!s.frei) return;
    if (_schraubeBei(p) case final i?) {
      Haptics.selection();
      setState(() {
        _dreht = i;
        _winkel = null;
      });
      return;
    }
    if (_schildBei(p) case final i?) {
      if (s.hand == i) return;
      _frisch = s.nimm(i, _hoere);
      return;
    }
    if (s.hand != null) return;
    // Ein lockeres Schild lässt sich wieder abnehmen.
    if (_locker case final o? when t.gross.contains(p)) {
      _frisch = s.nimm(o.schild!, _hoere);
      return;
    }
    final i = _ortBei(p);
    if (i == null) return;
    final o = s.orte[i];
    if (o.schild != null && !o.fest && o.locker && t.fleck(i).inflate(0.8).contains(p)) {
      _frisch = s.nimm(o.schild!, _hoere);
      return;
    }
    if (p.dy > t.fleck(i).bottom || (p - t.buchse(i)).distance < 3) setState(() => _stecker = i);
  }

  @override
  void bewege(Offset p) {
    final vor = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    if (_dreht case final i?) {
      // Wer mit dem Finger im Kreis fährt, dreht so schnell, wie er fährt.
      final m = _plan!.schraube(i), d = p - m;
      if (d.distance < 1.4) return;
      final w = d.direction, alt = _winkel ?? (vor - m).direction;
      _winkel = w;
      var um = w - alt;
      if (um > math.pi) um -= 2 * math.pi;
      if (um < -math.pi) um += 2 * math.pi;
      if (um > 0) _schraube(i, um / (2 * math.pi));
      return;
    }
    if (_stecker case final i?) {
      final a = _plan!.ruht(i).dy, b = _plan!.buchse(i).dy;
      if (gezogen) _hoch[i] = ((a - (p.dy - 5)) / (a - b)).clamp(0.0, 0.62);
    }
  }

  void _schraube(int i, double um) {
    final a = _spiel.an;
    if (a == null || _spiel.orte[a].schild == null) return setState(() => _dreht = null);
    _spiel.drehe(a, i, um, _hoere);
    if (_dreht == i && (_spiel.orte[a].schild == null || _spiel.orte[a].schrauben[i] >= 1)) setState(() => _dreht = null);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, t = _plan!;
    if (_dreht case final i?) {
      setState(() => _dreht = null);
      if (kurz) _schraube(i, 0.4);
      return;
    }
    final st = _stecker;
    if (st != null) setState(() => _stecker = null);
    if (!s.frei) return;
    if (s.hand case final h?) {
      final z = _zielBei(p), frisch = _frisch;
      _frisch = false;
      if (z != null && !(frisch && kurz)) {
        if (s.orte[z].fest) {
          s.sieh(z, _hoere);
        } else if (!s.setze(z, _hoere)) {
          melde(L.of(context).handgriff_anschrauben_besetzt);
        }
        return;
      }
      // Angetippt bleibt es in der Hand, bis man sagt, wohin.
      if (frisch && kurz || kurz && _schildBei(p) != h && !t.ablage.contains(p)) return;
      _klinge('stiftsitz', 0.3, 1.2);
      setState(s.lege);
      return;
    }
    final i = st ?? _ortBei(p);
    if (i != null) {
      if (!kurz && st != null) {
        if (!s.orte[i].steckt && _hoch[i] > 0.4) {
          s
            ..sieh(i, _still)
            ..stecke(i, _hoere, hinein: true);
        } else if (s.orte[i].steckt && _hoch[i] < 0.4) {
          s.stecke(i, _hoere, hinein: false);
          _klinge('hand_steckerraus', 0.6);
        }
        return;
      }
      if (!kurz && !t.spalten[i].contains(p)) return;
      // Einmal tippen: ansehen. Noch einmal: hineinhören.
      if (!s.sieh(i, _hoere)) _steckeUm(i);
      return;
    }
    if (kurz && s.an != null && t.lupe.contains(p) && p.dy < t.gross.top) _steckeUm(s.an!);
  }

  void _steckeUm(int i) {
    final o = _spiel.orte[i];
    if (o.steckt) _klinge('hand_steckerraus', 0.6);
    _spiel.stecke(i, _hoere);
  }

  @override
  void verwerfe() {
    _dreht = _stecker = null;
    _frisch = false;
    _spiel.lege();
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

  static void _still(Schraubsagt was, {Schraubort? ort, Schraubschild? schild, int? schraube}) {}

  void _hoere(Schraubsagt was, {Schraubort? ort, Schraubschild? schild, int? schraube}) {
    final l = L.of(context);
    switch (was) {
      case Schraubsagt.platz:
        Haptics.selection();
        _auf = 0;
        _klinge('regung_stoff', 0.3, 1.2);
        melde(ort!.fest && ort.schild != null ? _spiel.schilder[ort.schild!].gut : ort.text);
      case Schraubsagt.hoert:
        Haptics.light();
        _klinge('hand_steckerrein', 0.7);
        for (final (i, n) in ort!.klang.split(',').where((n) => n.isNotEmpty).indexed) {
          _klinge(n, 0.5, 1, 260 + 420 * i);
        }
        if (ort.hoert.isNotEmpty) melde(ort.hoert);
      case Schraubsagt.schild:
        Haptics.selection();
        _klinge('hand_eisen', 0.18, 1.7);
        if (schild!.text.isNotEmpty) melde(schild.text);
      case Schraubsagt.sitzt:
        Haptics.light();
        _klinge('stiftsitz', 0.45, 0.9);
        // Jetzt zählen die Schrauben, nicht mehr, wer das war.
        melde(null);
        if (zeigerSichtbar && !_spiel.hilft) {
          ruheTasten();
          _zeiger = _plan!.schraube(0);
        }
      case Schraubsagt.dreht:
        _seitDreh = 0;
        _klinge('hand_schraube', 0.28, 0.9 + 0.5 * (ort!.schrauben[schraube!]));
      case Schraubsagt.schraube:
        Haptics.light();
        _klinge('rasten', 0.55, 1.1);
        if (zeigerSichtbar && !_spiel.hilft && !ort!.zu) {
          ruheTasten();
          _zeiger = _plan!.schraube(1 - schraube!);
        }
      case Schraubsagt.falsch:
        Haptics.medium();
        ruheTasten();
        _ab = schild!.nr;
        _abOrt = ort!.nr;
        _faellt = 0;
        _wackelt = 1;
        _klinge('scheppern', 0.35, 1.5, 160);
        _klinge('stiftfall', 0.4, 1, 420);
        melde(widget.szene.text('falsch', l.handgriff_anschrauben_falsch));
      case Schraubsagt.richtig:
        Haptics.medium();
        ruheTasten();
        if (zeigerSichtbar) _zeiger = _weiter;
        _klinge('laterne_an', 0.4, 1.3, 120);
        for (final (i, n) in [0, 7, if (_spiel.geschafft) ...[12, 16]].indexed) {
          Klang.instanz.taste(64 + n, art: 'spieluhr', laut: 0.24, nach: Duration(milliseconds: 140 + 100 * i));
        }
        zeigeEffekt(_plan!.lampe(ort!.nr), funkeln: true);
        melde(schild!.gut.isEmpty ? l.handgriff_anschrauben_richtig : schild.gut);
      case Schraubsagt.geschafft:
        // Bleibt eine Leitung ohne Namen, sieht man sie sich zum Schluss noch einmal an.
        if (_spiel.orte.where((o) => !o.fest).firstOrNull case final o?) {
          _spiel.an = o.nr;
          _auf = 0;
          _klinge('telefon', 0.25);
        }
    }
    setState(() {});
  }

  void _tipp() {
    _dreht = _stecker = null;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig, half = s.hilft;
    _seitDruck += dt;
    _seitDreh += dt;
    _faellt += dt;
    _wackelt = math.max(0, _wackelt - dt * 1.8);
    if (_dreht case final i? when gedrueckt && _seitDruck > 0.16) _schraube(i, dt * 1.5);
    s.schritt(dt, _hoere);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    _auf = math.min(1, _auf + dt * 4);
    for (final o in s.orte) {
      if (_stecker != o.nr || !gezogen) _hoch[o.nr] = o.steckt ? math.min(1, _hoch[o.nr] + dt * 3.6) : math.max(0, _hoch[o.nr] - dt * 3.6);
      // Am Ende blinkt nur noch die Leitung, die keinen Namen hat.
      final an = o.fest ? 1.0 : (s.geschafft ? 0.5 + 0.5 * math.sin(s.seitEnde * 7 - 1.5) : (o.steckt && _hoch[o.nr] > 0.9 ? (o.seitSteckt < 0.6 ? (o.seitSteckt * 14 % 2 < 1 ? 0.3 : 1.0) : 0.85) : 0.0));
      _licht[o.nr] = zu(_licht[o.nr], an, 16);
    }
    for (final v in s.schilder) {
      final alt = _lage[v.nr];
      final (ort, h, w) = _ziel(v.nr);
      if (alt == null) {
        _lage[v.nr] = (ort, h, w);
        continue;
      }
      final hand = s.hand == v.nr && gedrueckt, tempo = hand ? 30.0 : 11.0;
      _lage[v.nr] = (Offset(zu(alt.$1.dx, ort.dx, tempo), zu(alt.$1.dy, ort.dy, tempo)), zu(alt.$2, h, 14), zu(alt.$3, w, 9));
    }
    if (s.fertig != fertig || s.hilft != half) setState(() {});
    return true;
  }

  /// Wohin ein Schild will.
  (Offset, double, double) _ziel(int i) {
    final p = _plan!, m = _maler!, s = _spiel, w = s.wo(i);
    if (s.hand == i) {
      if (gedrueckt || !finger) return (_zeiger + Offset(0, finger ? -3.4 : 0), math.min(6.4, m.passend(p.schilder[i]).height), -0.05);
      final r = m.passend(p.schilder[i]);
      return (r.center - const Offset(0, 1), r.height * 1.12, -0.04);
    }
    if (w != null) {
      final o = s.orte[w];
      return (p.fleck(w).center, p.fleck(w).height, _schief(o));
    }
    final r = m.passend(p.schilder[i]);
    return (r.center, r.height, 0.03 * math.sin(i * 2.1 + 1));
  }

  /// Ein lockeres Schild hängt schief, bis die Schrauben es halten.
  double _schief(Schraubort o) => o.fest ? 0 : (o.schrauben[0] >= o.schrauben[1] ? 1 : -1) * 0.075 * (1 - math.min(1, o.schrauben[0] * 0.5 + o.schrauben[1] * 0.5 + 0.2 * (o.schrauben[0] - o.schrauben[1]).abs()));

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : s.an == null
        ? widget.szene.text('anfang', l.handgriff_anschrauben_ansehen)
        : s.hand != null
        ? l.handgriff_anschrauben_wohin
        : _locker != null
        ? l.handgriff_anschrauben_drehen
        : l.handgriff_anschrauben_welches;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_anschrauben_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.fest}/${s.noetig.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Schraubplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('anschrauben-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('anschrauben-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _AnschraubenState z;

  Rect _rect((Offset, double, double) l) => Rect.fromCenter(center: l.$1, width: l.$2 * Schraubplan.form, height: l.$2);

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, hier = z.finger && !z.gedrueckt ? null : z._zeiger;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    final ueber = hier == null ? null : z._ortBei(hier);
    if (s.an case final a?) m.rahmen(c, a, t);
    // Wo man das Schild hinhalten kann.
    if (s.hand != null) {
      for (final o in s.orte) {
        if (!o.fest) m.leuchte(c, p.fleck(o.nr), ueber == o.nr ? 1 : 0.35 + 0.2 * math.sin(t * 4 - o.nr * 0.5));
      }
    }
    for (final o in s.orte) {
      m.lampe(c, o.nr, z._licht[o.nr], fest: o.fest || s.geschafft);
      final i = o.schild, l = i == null ? null : z._lage[i];
      if (l != null) m.schild(c, i!, _rect(l), w: l.$3, dreh: _dreh(o, _rect(l)), schrauben: o.schrauben);
    }
    for (final o in s.orte) {
      m.klein(c, o.nr, z._hoch[o.nr], hell: s.hand == null && s.frei && ueber == o.nr && s.an != o.nr ? 1 : 0);
    }
    // Die Nahaufnahme.
    int? zieher;
    if (s.an case final a?) {
      final o = s.orte[a];
      m.nah(c, a, z._auf, t);
      if (s.hand != null && !o.fest) m.leuchte(c, p.gross, hier != null && p.lupe.contains(hier) ? 1 : 0.35 + 0.2 * math.sin(t * 4));
      if (o.schild case final i?) {
        final w = z._schief(o) + (z._seitDreh < 0.3 ? 0.012 * math.sin(t * 60) : 0);
        m.schild(c, i, p.gross, w: w, dreh: _dreh(o, p.gross), schrauben: o.schrauben);
        if (!o.fest) {
          for (var j = 0; j < 2; j++) {
            if (o.schrauben[j] >= 1) continue;
            final dran = z._dreht == j || s.hilft && (j == 0 || o.schrauben[0] >= 1), nah = !dran && z._dreht == null && !s.hilft && hier != null && z._schraubeBei(hier) == j;
            if (z._dreht == null && !s.hilft && !nah && (j == 0 || o.schrauben[0] >= 1)) maleTippRing(c, p.schraube(j), t, r: p.gross.height * 0.62);
            if (dran || nah) zieher = j;
          }
        }
      } else if (z._ab != null && z._abOrt == a && z._faellt < 0.7) {
        final f = z._faellt;
        c
          ..save()
          ..clipRRect(RRect.fromRectAndRadius(p.lupe.deflate(0.7), const Radius.circular(1.1)));
        m.schild(c, z._ab!, p.gross.shift(Offset(f * 3, 60 * f * f)), w: 0.075 + f * 1.4);
        c.restore();
      }
    } else {
      m.leer(c, t);
    }
    // Was auf dem Tablett liegt, und das in der Hand zuletzt.
    for (final hand in const [false, true]) {
      for (final v in s.schilder) {
        if ((s.hand == v.nr) != hand || s.wo(v.nr) != null) continue;
        final l = z._lage[v.nr];
        if (l == null) continue;
        final r = _rect(l);
        c.drawRRect(RRect.fromRectAndRadius(r.shift(hand ? const Offset(0.7, 1.4) : const Offset(0.2, 0.45)), Radius.circular(r.height * 0.14)), Paint()..color = Color.fromRGBO(0, 0, 0, hand ? 0.3 : 0.45));
        m.schild(c, v.nr, r, w: l.$3 + (z._ab == v.nr ? 0.3 * z._wackelt * math.sin(t * 30) : 0), hell: hand ? 1 : (s.frei && hier != null && z._schildBei(hier) == v.nr ? 0.8 : 0));
      }
    }
    if (zieher != null) m.zieher(c, p.schraube(zieher), p.gross.height * 0.17, s.orte[s.an!].schrauben[zieher]);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  /// Ein halb angeschraubtes Schild pendelt um die Schraube, die besser hält.
  static Offset _dreh(Schraubort o, Rect r) => Offset(o.schrauben[0] >= o.schrauben[1] ? r.left + r.height * 0.3 : r.right - r.height * 0.3, r.center.dy);

  @override
  bool shouldRepaint(_Maler alt) => true;
}
