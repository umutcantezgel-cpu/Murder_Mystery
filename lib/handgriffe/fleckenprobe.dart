import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/fleckenprobe.dart';
import 'fleckenprobe_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Den gefundenen Fleck selbst noch einmal machen: Tippen tropft, Wischen reibt ein, Festhalten drückt auf ([FleckenSpiel]).
class Fleckenprobe extends StatefulWidget {
  const Fleckenprobe({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Fleckenprobe> createState() => _FleckenprobeState();
}

class _FleckenprobeState extends HandgriffZustand<Fleckenprobe> {
  late final _spiel = FleckenSpiel(widget.szene);

  /// Für Tests.
  FleckenSpiel get spiel => _spiel;
  Fleckenplan get plan => _plan!;

  Fleckenplan? _plan;
  Fleckenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _zeug = Offset.zero;
  bool _begonnen = false, _ende = false, _gezeigt = false;

  /// Wo der Finger auf dem Tuch aufgesetzt hat, wie lange er still liegt, und ob schon gewischt oder gedrückt wird.
  Offset? _ab, _letzt;
  double _haelt = 0, _jung = 1, _kipp = 0, _sagt = 0;
  bool _wischt = false, _gedrueckt = false;
  final _hell = <int, double>{};
  double _hellNeu = 0;
  int _striche = 0;
  final _gesehen = <int>{};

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
    final p = _plan = Fleckenplan(frei, flaeche, _spiel), l = L.of(context);
    _maler?.dispose();
    _maler = Fleckenmaler(
      p,
      _spiel,
      dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide),
      probe: l.handgriff_fleckenprobe_probe,
      arten: {Fleckart.getropft: l.handgriff_fleckenprobe_getropft, Fleckart.gerieben: l.handgriff_fleckenprobe_gerieben, Fleckart.gedrueckt: l.handgriff_fleckenprobe_gedrueckt},
    );
    if (!_begonnen) _zeiger = _weiter;
    _zeug = p.rast;
  }

  Offset get _weiter => Offset(_plan!.tuch.center.dx, _plan!.regal.top - 0.8);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    _ab = null;
    final s = _spiel, t = _plan!;
    if (!s.frei) return;
    for (final (i, f) in t.faecher.indexed) {
      if (!f.contains(p)) continue;
      if (s.nimm(i)) _nimmt(i);
      return;
    }
    for (final (i, r) in t.reiter.indexed) {
      if (!r.inflate(0.6).contains(p)) continue;
      if (s.zeige(i)) {
        Haptics.selection();
        _klinge('blatt', 0.35);
        ruheTasten();
        setState(() {});
      }
      return;
    }
    if (s.tuch.isNotEmpty && (p - t.frisch).distance < 2.8) {
      if (s.wechsle()) _klinge('hand_blatt', 0.4);
      setState(() {});
      return;
    }
    if (!t.tuch.contains(p)) return;
    if (s.hand == null) {
      Haptics.light();
      melde(L.of(context).handgriff_fleckenprobe_hilfe);
      return;
    }
    _ab = _letzt = p;
    _haelt = 0;
    _wischt = _gedrueckt = false;
  }

  void _nimmt(int i) {
    Haptics.selection();
    _klinge('knopf', 0.35, 1.1);
    _begonnen = true;
    final z = _spiel.zeug[i];
    if (_gesehen.add(i) && z.text.isNotEmpty) {
      melde(z.text);
    } else if (!_gezeigt) {
      melde(L.of(context).handgriff_fleckenprobe_wie);
    }
    setState(() {});
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    final ab = _ab, t = _plan!;
    if (!gedrueckt || ab == null || _gedrueckt) return;
    if (!_wischt && (p - ab).distance < 1.7) return;
    final drin = t.tuch.contains(p);
    if (!_wischt) {
      _wischt = _gezeigt = true;
      _spiel.wische(t.von(ab), t.von(p), neu: true);
      _letzt = p;
    } else if (!drin) {
      _letzt = null;
    } else if (_letzt == null) {
      _spiel.wische(t.von(p), t.von(p), neu: true);
      _letzt = p;
    } else if ((p - _letzt!).distance > 0.5) {
      _spiel.wische(t.von(_letzt!), t.von(p));
      if (++_striche % 9 == 0) _klinge('stift', 0.12, 0.7 + 0.1 * (_striche ~/ 9 % 3));
      _letzt = p;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final ab = _ab;
    _ab = null;
    if (ab == null || _wischt || _gedrueckt) return;
    _tropfen(ab);
  }

  void _tropfen(Offset p) {
    if (!_spiel.tropfe(_plan!.von(p), 0.8 + 0.5 * math.Random(_spiel.tuch.length * 31 + (p.dx * 90).round()).nextDouble())) return;
    _gezeigt = true;
    _jung = 0;
    Haptics.selection();
    _klinge('hand_platsch', 0.22, 1.5 + 0.06 * (_spiel.tuch.last.punkte.length % 4));
    setState(() {});
  }

  @override
  void verwerfe() => _ab = null;

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Fleckding was, {Fleckfund? fund, Fleckzeug? zeug}) {
    final l = L.of(context);
    void falsch(String t) {
      Haptics.light();
      _klinge('stiftfall', 0.45, 0.8);
      melde(t);
    }

    switch (was) {
      case Fleckding.zeug:
        break;
      case Fleckding.tropfen:
        _jung = 0;
        _klinge('hand_platsch', 0.2, 1.6);
      case Fleckding.wischen:
        _klinge('stift', 0.12, 0.8);
      case Fleckding.druck:
        _jung = 0;
        _klinge('stiftsitz', 0.5, 0.7);
      case Fleckding.mehr:
        melde(l.handgriff_fleckenprobe_mehr);
      case Fleckding.stoff:
        falsch(l.handgriff_fleckenprobe_stoff);
      case Fleckding.art:
        falsch(l.handgriff_fleckenprobe_art);
      case Fleckding.beides:
        falsch(l.handgriff_fleckenprobe_beides);
      case Fleckding.noch:
        Haptics.light();
        _klinge('stiftsitz', 0.5, 1.1);
        melde(l.handgriff_fleckenprobe_noch);
      case Fleckding.passt || Fleckding.alle:
        Haptics.medium();
        ruheTasten();
        _klinge('stiftsitz', 0.6, 0.9);
        for (final (i, n) in [0, 4, 7, if (was == Fleckding.alle) 12].indexed) {
          Klang.instanz.taste(60 + n, art: 'spieluhr', laut: 0.24, nach: Duration(milliseconds: 90 * i));
        }
        zeigeEffekt(_plan!.zu(const Offset(0.5, 0.5), _plan!.fund), funkeln: true);
        melde(fund!.text.isEmpty ? l.handgriff_fleckenprobe_passt : fund.text);
      case Fleckding.frisch:
        _klinge('hand_blatt', 0.35);
      case Fleckding.geschafft:
    }
    setState(() {});
  }

  void _tipp() {
    _begonnen = _gezeigt = true;
    _ab = null;
    _spiel.tipp();
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig, hand = s.hand;
    if (gedrueckt && _ab != null && !_wischt && !_gedrueckt) {
      _haelt += dt;
      if (_haelt >= FleckenSpiel.halten) {
        _gedrueckt = _gezeigt = true;
        if (s.druecke(p.von(_ab!))) {
          _jung = 0;
          Haptics.medium();
          _klinge('stiftsitz', 0.55, 0.7);
        }
      }
    }
    s.schritt(dt, _hoere, haelt: gedrueckt && _ab != null);
    if (s.hand != hand && s.hand != null) _gesehen.add(s.hand!);
    final nah = 1 - math.exp(-dt * 12), hier = s.frei && !gedrueckt && !finger;
    _jung = math.min(1, _jung + dt * 6);
    // Das Zeug folgt dem Finger, sonst wartet es am Rand.
    final vor = s.vor, aufTuch = p.tuch.contains(_zeiger), ziel = vor != null ? p.zu(vor) : (gedrueckt && _ab != null || hier && aufTuch ? _zeiger : p.rast + Offset(0, 0.3 * math.sin(zeit.value * 2)));
    _zeug += (ziel - _zeug) * (vor != null || gedrueckt ? 1 - math.exp(-dt * 26) : nah);
    // Zum Tropfen neigt man es, zum Reiben nur ein wenig, zum Drücken gar nicht.
    final tropft = gedrueckt && _ab != null && !_wischt && !_gedrueckt || vor != null && s.vorArt == Fleckart.getropft;
    _kipp += ((tropft ? 1 : 0) - _kipp) * (1 - math.exp(-dt * (tropft ? 22 : 9)));
    for (final (i, f) in p.faecher.indexed) {
      _hell[i] = (_hell[i] ?? 0) + ((s.hand == i ? 0.9 : (hier && f.contains(_zeiger) ? 0.7 : (s.hand == null && !_begonnen ? 0.35 + 0.25 * math.sin(zeit.value * 4 - i) : 0))) - (_hell[i] ?? 0)) * nah;
    }
    _hellNeu += ((s.tuch.isNotEmpty && s.frei ? 1 : 0) - _hellNeu) * nah;
    _sagt += ((s.fund.geklaert ? 1 : 0) - _sagt) * nah;
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft ? '' : (s.hand == null ? widget.szene.text('anfang', l.handgriff_fleckenprobe_hilfe) : (!_gezeigt || s.geklaert == 0 ? l.handgriff_fleckenprobe_wie : ''));
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_fleckenprobe_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.geklaert}/${s.flecken.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Fleckenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('fleckenprobe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('fleckenprobe-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _FleckenprobeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    for (var i = 0; i < p.reiter.length; i++) {
      m.reiter(c, i, an: i == s.an, hell: !z.finger && p.reiter[i].contains(z._zeiger) ? 1 : 0);
    }
    m
      ..fund(c, s.an, p.fund)
      ..schild(c, s.fund.name, p.fund.topLeft + const Offset(1, 0.9));
    if (s.fund.geklaert) {
      m.loesung(c, s.fund, z._sagt);
      Fleckenmaler.haken(c, p.fund.topRight + const Offset(-3, 3), 2, math.min(1, s.fund.seit / 0.3));
    }
    // Ein frisches Tuch rutscht von der Seite herein.
    final neu = (1 - s.seitTuch / 0.32).clamp(0.0, 1.0);
    c
      ..save()
      ..clipRect(p.tuch.inflate(0.1))
      ..translate(p.tuch.width * neu * neu, 0);
    m
      ..tuch(c, jung: z._jung)
      ..schild(c, m.probe, p.tuch.topLeft + const Offset(1, 0.9), papier: const Color(0xFFD9E4EA))
      ..neu(c, z._hellNeu);
    c.restore();
    for (var i = 0; i < p.faecher.length; i++) {
      m.fach(c, i, leer: s.hand == i, hell: z._hell[i] ?? 0, zeit: t);
    }
    if (s.lupe case final l?) m.lupe(c, l);
    if (s.hand case final h? when s.lupe == null && !s.geschafft) {
      final druck = z.gedrueckt && z._ab != null && !z._wischt;
      if (druck && !z._gedrueckt && z._haelt > 0.12) {
        c.drawArc(
          Rect.fromCircle(center: z._ab!, radius: p.k * 0.17),
          -1.57,
          6.283 * (z._haelt / FleckenSpiel.halten).clamp(0.0, 1.0),
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5
            ..color = const Color(0xCCFFFFFF),
        );
      }
      // Geneigt sitzt die Öffnung am Finger, sonst der Boden.
      const gross = 9.6;
      final b = s.zeug[h].bild, w = Fleckenmaler.neigung(b) * z._kipp - 0.12, o = Fleckenmaler.muendung(b, gross) * z._kipp, d = Offset(o.dx * math.cos(w) - o.dy * math.sin(w), o.dx * math.sin(w) + o.dy * math.cos(w));
      Fleckenmaler.zeug(c, b, m.farbe(h), z._zeug - d + Offset(0, z._gedrueckt && druck ? 0 : -1.6), gross, kipp: w, zeit: t);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
