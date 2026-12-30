import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/papagei.dart';
import 'handgriff.dart';
import 'papagei_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein Papagei macht mehrere Leute durcheinander nach. Man gibt ihm Zucker, fängt seine Wörter und findet heraus, wer so redet ([PapageiSpiel]).
class Papagei extends StatefulWidget {
  const Papagei({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Papagei> createState() => _PapageiState();
}

class _PapageiState extends HandgriffZustand<Papagei> {
  late final _spiel = PapageiSpiel(widget.szene);

  /// Für Tests.
  PapageiSpiel get spiel => _spiel;
  Papageienplan get plan => _plan!;

  /// Wo eine Feder gerade ist.
  Offset wo(Papafeder f) => _lage(f).$1;

  Papageienplan? _plan;
  Papageienmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false;

  /// Von wo eine Feder auf die Schnur fliegt und wie sie da gedreht war.
  final _ab = <Papafeder, (Offset, double)>{};

  /// Das Stück Zucker in der Hand; [_wirft]: Es fliegt von selbst zum Schnabel.
  Offset? _zucker, _wurf;
  double _wirft = 0;

  /// Was der Vogel gerade tut.
  double _kopf = 0, _schnabel = 0, _flattert = 0, _schuettelt = 0, _nickt = 0, _blinzelt = 0, _bisBlinzeln = 2, _kuckuck = 0, _dinge = 1, _kaut = 0;
  late final _haube = List.filled(_spiel.stimmen.length, 0.0);
  final _schnur = <int, double>{};
  Offset _blick = Offset.zero, _strauss = Offset.zero;
  int? _falsch;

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
    final p = _plan = Papageienplan(Rect.fromLTRB(frei.left, frei.top, frei.right, frei.bottom), flaeche, _spiel);
    _maler?.dispose();
    _maler = Papageienmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    if (erst) _zeiger = _weiter;
  }

  Offset get _weiter => _plan!.schale + const Offset(-6, -5);

  // -------------------------------------------------------------------- Lagen

  /// Ort, Drehung und Größe einer Feder.
  (Offset, double, double) _lage(Papafeder f) {
    final p = _plan!, m = _maler!, ziel = p.plaetze[f.platz].center, liegt = 0.05 * math.sin(f.platz * 2.4 + 1);
    switch (f.lage) {
      case Papalage.schnabel:
        return (p.schnabel, 0, 0);
      case Papalage.luft:
        // Erst ein Hüpfer aus dem Schnabel, dann schaukelt sie herunter.
        final u = (f.seit / PapageiSpiel.flug).clamp(0.0, 1.0), q = 1 - (1 - u) * (1 - u), a = p.schnabel, r = 1 - u;
        final x = a.dx + (ziel.dx - a.dx) * q + math.sin(u * 11 + f.platz) * 4.4 * r * math.min(1, u * 4) + (p.hoch ? 9 : 3) * math.sin(math.pi * math.min(1, u * 1.4)) * r, y = a.dy + (ziel.dy - a.dy) * u * u * (3 - 2 * u) - math.sin(math.pi * math.min(1, u * 1.6)) * (p.hoch ? 4.6 : 6) * r;
        return (Offset(x, y), liegt + math.cos(u * 11 + f.platz) * 0.42 * r * math.min(1, u * 4), 0.35 + 0.65 * math.min(1, f.seit / 0.3));
      case Papalage.liegt:
        final z = f.zuckt < 0.4 ? math.sin(f.zuckt * 45) * (0.4 - f.zuckt) * 2.4 : 0.0;
        return (ziel + Offset(z, 0), liegt + z * 0.05, 1);
      case Papalage.schnur:
        final v = f.stimme!, i = _platzAuf(f), o = m.haengt(_spiel.jetzt.indexOf(v), v, i), t = Curves.easeOutCubic.transform((f.seit / 0.34).clamp(0.0, 1.0)), k = m.mass[v]!;
        final (von, w) = _ab[f] ?? (o, 0.0);
        return (Offset.lerp(von, o, t)! + Offset(0, -2.4 * math.sin(math.pi * t)), w * (1 - t) + 0.02 * math.sin(zeit.value * 1.6 + i * 1.3) * t, 1 + (k - 1) * t);
      case Papalage.weg:
        return (_ab[f]?.$1 ?? ziel, f.seit * 2, 1);
    }
  }

  int _platzAuf(Papafeder f) {
    for (final e in _spiel.schnur.entries) {
      if (identical(e.value, f)) return e.key.$2;
    }
    return f.folge;
  }

  Papafeder? _federBei(Offset p) {
    Papafeder? nah;
    var best = double.infinity;
    for (final f in _spiel.federn) {
      if (f.lage != Papalage.luft && f.lage != Papalage.liegt) continue;
      final (o, _, k) = _lage(f);
      final g = _maler!.federn[(f.stimme ?? -1, f.wort)]!.groesse * k, mehr = f.lage == Papalage.luft ? 1.7 : 0.35;
      final d = p - o;
      if (d.dx.abs() > g.width / 2 + mehr || d.dy.abs() > g.height / 2 + mehr) continue;
      // In der Luft geht vor, sie liegt oben.
      final fern = d.distance + (f.lage == Papalage.luft ? 0 : 20);
      if (fern < best) {
        best = fern;
        nah = f;
      }
    }
    return nah;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel, t = _plan!;
    if (s.hilft) return;
    switch (s.dran) {
      case Papadran.zucker:
        if ((p - t.schale).distance < 6.2) {
          if (_wurf != null) return;
          Haptics.selection();
          _klinge('stiftsitz', 0.35, 1.5);
          setState(() => _zucker = p);
          return;
        }
        _lies(p);
      case Papadran.worte:
        final f = _federBei(p);
        if (f == null) return;
        final (o, w, _) = _lage(f);
        _ab[f] = (o, w);
        s.nimm(f, _hoere);
      case Papadran.dinge:
        for (final (i, v) in s.jetzt.indexed) {
          if (!t.schnuere[i].contains(p) || s.stimmen[v].erkannt) continue;
          if (s.greife(v)) {
            Haptics.selection();
            _klinge('hand_feder', 0.4, 1.2);
            _strauss = p;
          }
          setState(() {});
          return;
        }
        if (s.hand != null && _dingBei(p) != null) return;
        _lies(p);
      case Papadran.pause || Papadran.fertig:
        _lies(p);
    }
  }

  int? _dingBei(Offset p) {
    final i = _plan!.dinge.indexWhere((r) => r.contains(p));
    return i < 0 ? null : _spiel.dinge[i];
  }

  /// Ein Ding antippen sagt, was man darüber weiß.
  void _lies(Offset p) {
    final d = _dingBei(p);
    if (d == null) return;
    final v = _spiel.stimmen[d];
    Haptics.selection();
    _klinge('blatt', 0.3);
    melde(v.erkannt ? v.satz : (v.text.isEmpty ? v.name : v.text));
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (_zucker != null && gedrueckt) {
      _zucker = p;
      if ((p - _plan!.schnabel).distance < 3.6) _frisst();
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (_zucker case final z?) {
      // Wer nur tippt oder zu früh loslässt, wirft. Er fängt gut.
      setState(() {
        _wurf = z;
        _zucker = null;
        _wirft = 0;
      });
      return;
    }
    if (s.dran != Papadran.dinge || s.hand == null) return;
    final d = _dingBei(p);
    if (d == null) return;
    if (s.stimmen[d].erkannt) return _lies(p);
    s.stecke(d, _hoere);
  }

  void _frisst() {
    _zucker = _wurf = null;
    if (!_spiel.gibZucker()) return;
    _hoere(Papasagt.zucker);
  }

  @override
  void verwerfe() => _zucker = null;

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  static const _lagen = [48, 60, 53, 65, 57, 69, 50, 62], _schritte = [0, 2, 4, 2, 5, 7, 4];

  void _hoere(Papasagt was, {Papafeder? feder, Papastimme? stimme, int? ding}) {
    final l = L.of(context);
    switch (was) {
      case Papasagt.zucker:
        Haptics.light();
        _kaut = 0.9;
        _klinge('stiftfall', 0.4, 1.7);
        _klinge('stiftfall', 0.3, 1.9, 180);
        _flattert = 1;
        _klinge('hand_feder', 0.45, 1, 120);
      case Papasagt.wort:
        // Jede Stimme hat ihre Tonlage, er selbst kräht.
        final v = feder!.stimme;
        if (v == null) {
          _klinge('unruh_kraechz', 0.35, 1.1);
          if (RegExp('^(kuckuck|cuckoo)', caseSensitive: false).hasMatch(feder.wort)) {
            _kuckuck = 1.6;
            _klinge('unruh_kuckuck', 0.4, 1, 350);
          }
        } else {
          Klang.instanz.taste(_lagen[v % 8] + 12 + _schritte[feder.folge % 7], art: 'spieluhr', laut: 0.2);
          _klinge('sache_vogel', 0.1, 0.62 + 0.12 * (v % 5));
        }
      case Papasagt.passt:
        Haptics.selection();
        _klinge('hand_feder', 0.32, 1.3);
        _klinge('stiftsitz', 0.4, 1.35, 260);
        if (feder!.lage == Papalage.luft) zeigeEffekt(_ab[feder]?.$1 ?? _lage(feder).$1, funkeln: true);
      case Papasagt.frueh:
        Haptics.light();
        _klinge('stiftfall', 0.35, 0.9);
        melde(l.handgriff_papagei_frueh);
      case Papasagt.eigen:
        Haptics.selection();
        _klinge('unruh_kraechz', 0.3, 1.25);
        melde(l.handgriff_papagei_eigen);
      case Papasagt.satz:
        Haptics.medium();
        for (final (i, n) in const [0, 4, 7].indexed) {
          Klang.instanz.taste(_lagen[stimme!.nr % 8] + 12 + n, art: 'spieluhr', laut: 0.22, nach: Duration(milliseconds: 240 + 90 * i));
        }
        melde(stimme!.satz);
      case Papasagt.dinge:
        ruheTasten();
        _klinge('schublade', 0.4, 0.9, 500);
      case Papasagt.hand:
        break;
      case Papasagt.falsch:
        Haptics.light();
        _schuettelt = 1;
        _falsch = ding;
        _klinge('unruh_kraechz', 0.4, 0.9);
        melde(widget.szene.text('falsch', l.handgriff_papagei_falsch));
      case Papasagt.richtig:
        Haptics.medium();
        ruheTasten();
        _nickt = 1;
        _klinge('stiftsitz', 0.6, 0.9);
        for (final (i, n) in [0, 4, 7, if (_spiel.geschafft) 12].indexed) {
          Klang.instanz.taste(60 + n, art: 'spieluhr', laut: 0.24, nach: Duration(milliseconds: 90 * i));
        }
        if (_spiel.geschafft) _flattert = 1;
        final i = _spiel.dinge.indexOf(stimme!.nr);
        zeigeEffekt(_plan!.dinge[i].center, funkeln: true);
        melde(stimme.gut.isEmpty ? l.handgriff_papagei_richtig : stimme.gut);
      case Papasagt.runde:
        _zeiger = zeigerSichtbar ? _weiter : _zeiger;
      case Papasagt.geschafft:
    }
    setState(() {});
  }

  void _tipp() {
    _zucker = _wurf = null;
    for (final f in _spiel.federn) {
      if (f.lage == Papalage.luft || f.lage == Papalage.liegt) _ab.remove(f);
    }
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig, dran = s.dran;
    // Wo eine Feder war, bevor die Hilfe sie nimmt.
    if (s.hilft) {
      for (final f in s.federn) {
        if (f.lage == Papalage.luft || f.lage == Papalage.liegt) {
          final (o, w, _) = _lage(f);
          _ab[f] = (o, w);
        }
      }
    }
    s.schritt(dt, _hoere);
    if (_wurf case final w?) {
      _wirft += dt * 3.2;
      if (_wirft >= 1) {
        _frisst();
      } else {
        _wurf = w;
      }
    }
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    final spricht = s.dran == Papadran.worte && s.redet != null && s.seitWort < 0.4;
    _kaut = math.max(0.0, _kaut - dt);
    _schnabel = zu(_schnabel, spricht ? 0.5 + 0.5 * math.sin(s.seitWort * 24).abs() : (_kaut > 0 ? 0.45 * math.sin(zeit.value * 22).abs() : (_zucker != null || _wurf != null ? 0.7 : 0)), 26);
    _flattert = math.max(0, _flattert - dt * 0.9);
    _schuettelt = math.max(0, _schuettelt - dt * 1.5);
    _nickt = math.max(0, _nickt - dt * 1.2);
    _kuckuck = math.max(0, _kuckuck - dt);
    _bisBlinzeln -= dt;
    if (_bisBlinzeln < 0) _bisBlinzeln = 1.6 + 2.6 * (0.5 + 0.5 * math.sin(zeit.value * 7.7));
    _blinzelt = zu(_blinzelt, _bisBlinzeln < 0.13 ? 1 : 0, 40);
    // Er sieht dem Zucker nach, dem Finger, oder dem Wort, das ihm gerade entwischt ist.
    final fliegt = s.federn.where((f) => f.lage == Papalage.luft && f.seit < 1).lastOrNull;
    final ziel = _zucker ?? (fliegt != null ? _lage(fliegt).$1 : (!finger || gedrueckt || s.dran == Papadran.dinge ? _zeiger : p.schnabel + Offset(8, 3 * math.sin(zeit.value * 0.7))));
    final d = ziel - (p.fuss + const Offset(0.2, -0.86) * p.k), b = d.distance < 0.1 ? Offset.zero : d / d.distance;
    _blick += (b - _blick) * (1 - math.exp(-dt * 9));
    final kopf = 0.2 * _blick.dy.clamp(-0.8, 1.0) + 0.045 * math.sin(zeit.value * 1.3) + (spricht ? 0.1 * math.sin(s.seitWort * 16) : 0) + _nickt * 0.34 * math.sin(_nickt * 15).abs();
    _kopf = zu(_kopf, kopf + _schuettelt * 0.36 * math.sin(zeit.value * 21), 14);
    for (var i = 0; i < _haube.length; i++) {
      final hell = s.redet == i || s.hand == i || s.geschafft && s.dran != Papadran.zucker;
      _haube[i] = zu(_haube[i], hell ? 1 : (s.jetzt.contains(i) && s.dran == Papadran.worte ? 0.32 : 0.1), 12);
    }
    for (final v in s.jetzt) {
      final da = s.dran == Papadran.zucker || s.dran == Papadran.worte || s.dran == Papadran.dinge && !s.stimmen[v].erkannt && s.hand != v;
      _schnur[v] = zu(_schnur[v] ?? 0, da ? 1 : 0, 12);
    }
    // Zum Reden fegt er alles von der Theke, danach schiebt man es wieder hin.
    final her = s.dran == Papadran.worte ? 0.0 : 1.0;
    _dinge = her > _dinge ? math.min(1.0, _dinge + dt * 1.6) : math.max(0.0, _dinge - dt * 2.6);
    _strauss += ((s.hand == null ? _strauss : _zeiger) - _strauss) * (1 - math.exp(-dt * 24));
    if (s.fertig != fertig || s.dran != dran) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = switch (s.dran) {
      Papadran.zucker => s.runde == 0 ? widget.szene.text('anfang', l.handgriff_papagei_zucker) : l.handgriff_papagei_mehr,
      Papadran.worte => l.handgriff_papagei_fangen,
      Papadran.dinge => s.hand == null ? l.handgriff_papagei_dinge : l.handgriff_papagei_wohin,
      _ => '',
    };
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_papagei_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erkannt}/${s.stimmen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Papageienplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('papagei-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('papagei-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _PapageiState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, hier = z.finger && !z.gedrueckt ? null : z._zeiger;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    m
      ..kuckuck(c, math.min(z._kuckuck * 4, (1.6 - z._kuckuck) * 6).clamp(0.0, 1.0))
      ..papagei(c, kopf: z._kopf, schnabel: z._schnabel, haube: z._haube, flattert: z._flattert, blinzelt: z._blinzelt, blick: z._blick, zeit: t);
    // Die Dinge auf der Theke.
    if (z._dinge > 0) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(p.theke.left + 0.8, p.schnuere.last.bottom - 3, p.theke.right - 0.8, p.theke.bottom));
      final n = p.dinge.length;
      for (var i = 0; i < n; i++) {
        final v = s.dinge[i], her = ((z._dinge * (1 + 0.12 * n) - 0.12 * i)).clamp(0.0, 1.0);
        final waehlt = s.hand != null && !s.stimmen[v].erkannt;
        m.ding(c, i, her, hell: waehlt ? (hier != null && p.dinge[i].contains(hier) ? 1 : 0.3 + 0.2 * math.sin(t * 4 - i)) : 0, zeit: t, schuettelt: z._falsch == v ? z._schuettelt : 0);
      }
      c.restore();
    }
    // Die Schnüre und was darauf steckt.
    for (final (i, v) in s.jetzt.indexed) {
      final da = z._schnur[v] ?? 0, st = s.stimmen[v];
      m.schnur(c, i, v, da, hell: s.dran == Papadran.dinge && !st.erkannt ? 0.6 + 0.4 * math.sin(t * 4 - i) : (s.redet == v ? 0.7 : 0), zeit: t);
      if (da <= 0.02) continue;
      for (var j = 0; j < st.steckt; j++) {
        final f = s.schnur[(v, j)]!;
        final (o, w, k) = z._lage(f);
        m.feder(c, f, o, k: k, w: w, alpha: da);
        if (f.seit > 0.3 && da > 0.6) Papageienmaler.klammerchen(c, m.haengt(i, v, j) - Offset(0, 0.42 * 5.6 * k + 0.3));
      }
    }
    // Was liegt, was fliegt und was verpufft.
    for (final luft in const [false, true]) {
      for (final f in s.federn) {
        if (luft ? f.lage != Papalage.luft : (f.lage != Papalage.liegt && f.lage != Papalage.weg)) continue;
        final (o, w, k) = z._lage(f);
        final weg = f.lage == Papalage.weg ? f.seit / 0.45 : (s.dran == Papadran.worte ? 0.0 : s.seit / 0.4);
        if (weg >= 1) continue;
        final nah = hier != null && !weg.isNegative && identical(z._federBei(hier), f);
        m.feder(c, f, o - Offset(0, 5 * weg), k: k * (1 - 0.6 * weg), w: w, alpha: 1 - weg, hell: nah ? 1 : 0);
      }
    }
    // Was man in der Hand hat.
    if (s.hand case final h?) m.strauss(c, h, z._strauss + const Offset(0, 1.5), 6.4, zeit: t);
    if (z._zucker case final o?) Papageienmaler.zucker(c, o + const Offset(0, -1), 0.2 + 0.1 * math.sin(t * 5));
    if (z._wurf case final o?) {
      final u = z._wirft.clamp(0.0, 1.0);
      Papageienmaler.zucker(c, Offset.lerp(o, p.schnabel, u)! - Offset(0, 7 * math.sin(math.pi * u)), u * 7);
    }
    if (s.dran == Papadran.zucker && z._zucker == null && z._wurf == null && z._dinge > 0.8) maleTippRing(c, p.schale + const Offset(0, -0.6), t, r: 5.4);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
