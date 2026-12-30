import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/klappbuch.dart';
import 'bild/radiobau.dart' show Radiomaler;
import 'handgriff.dart';
import 'klappbuch_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Ein Klappbuch: Kopf, Kostüm und Beine einzeln umblättern, bis jemand ganz er selbst ist ([KlappbuchSpiel]).
class Klappbuch extends StatefulWidget {
  const Klappbuch({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Klappbuch> createState() => _KlappbuchState();
}

class _KlappbuchState extends HandgriffZustand<Klappbuch> {
  late final _spiel = KlappbuchSpiel(widget.szene);

  /// Für Tests.
  KlappbuchSpiel get spiel => _spiel;
  Klappplan get plan => _plan!;

  Klappplan? _plan;
  Klappmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _klammer = false;
  int? _streifen;
  double _tempo = 0, _hellK = 0;
  final _hell = [0.0, 0.0, 0.0];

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

  LookDef _look(Klappfigur f) => switch (f.look) {
    final m? => LookDef.fromJson(m.cast<String, dynamic>()),
    _ => widget.leute?.call(f.kopf)?.look ?? LookDef(hair: const ['#3b2a20', '#8a8078', '#c9a55a', '#17131a', '#8e3b22', '#efece6'][f.nr % 6], gender: f.nr.isEven ? 'w' : 'm'),
  };

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Klappplan(frei, flaeche, _spiel), l = L.of(context);
    _maler?.dispose();
    _maler = Klappmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide), look: _look, spalten: [l.handgriff_klappbuch_wer, l.handgriff_klappbuch_als, l.handgriff_klappbuch_tut]);
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => Offset(_plan!.buch.right + 0.4, _plan!.buch.top - 0.8);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _zieht = false;
    _tempo = 0;
    if (_spiel.geschafft) return;
    _klammer = _plan!.klammer.inflate(1).contains(p);
    _streifen = _klammer ? null : _plan!.streifenBei(p);
  }

  @override
  void bewege(Offset p) {
    final alt = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    if (_klammer) {
      if (!_zieht && (p - _von).distance > 1.4) {
        _zieht = true;
        Haptics.selection();
      }
      return;
    }
    final s = _streifen;
    if (s == null) return;
    if (!_zieht) {
      if ((p.dx - _von.dx).abs() < 1.1) return;
      _zieht = true;
      _spiel.halte(s, an: true);
      _klinge('blatt', 0.3, 1.1 - 0.08 * s);
    }
    final d = (alt.dx - p.dx) / (_plan!.buch.width * 0.8);
    _tempo = _tempo * 0.6 + d * 0.4;
    _spiel.ziehe(s, d);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _streifen, zog = _zieht, k = _klammer;
    _streifen = null;
    _zieht = _klammer = false;
    if (k) {
      // Man tippt sie an oder trägt sie hin.
      if (!zog || _plan!.buch.inflate(4).contains(p)) _klammere();
      return;
    }
    if (s == null) return;
    if (zog) {
      _spiel.lasse(s, _tempo * 9);
      if (_spiel.gewendet < 5) setState(() {});
      return;
    }
    // Links am Rand blättert man zurück.
    if (_spiel.gewendet < 4) setState(() {});
    _spiel.blaettere(s, p.dx < _plan!.buch.left + _plan!.buch.width * 0.26 ? -1 : 1);
    Haptics.selection();
    _klinge('blatt', 0.35, 1.1 - 0.08 * s);
  }

  @override
  void verwerfe() {
    if (_streifen case final s? when _zieht) _spiel.lasse(s, 0);
    _streifen = null;
    _zieht = _klammer = false;
  }

  void _klammere() {
    final f = _spiel.figuren[_spiel.offen[0]];
    _hoere(_spiel.klammere(), figur: f);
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

  void _hoere(Klappding? was, {Klappfigur? figur}) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case null:
        return;
      case Klappding.gewendet:
        _klinge('blatt', 0.16, 1.35);
        return;
      case Klappding.passt || Klappding.alle:
        Haptics.medium();
        _klinge('stiftsitz', 0.6, 0.8);
        _klinge('ding_schnitt', 0.35, 1, 180);
        for (final (i, n) in const [0, 4, 7].indexed) {
          Klang.instanz.taste(60 + 2 * s.reihe.length + n, art: 'spieluhr', laut: 0.28, nach: Duration(milliseconds: 90 * i + 300));
        }
        zeigeEffekt(Offset(_plan!.mitte, _plan!.buch.center.dy), funkeln: true);
        if (figur != null) _sage(figur.ja, figur.wer);
        if (was == Klappding.alle) {
          ruheTasten();
          _klinge('bunt_applaus', 0.5, 1, 1700);
        }
      case Klappding.zwei || Klappding.keins:
        Haptics.light();
        _klinge('stiftfall', 0.45, 0.8, 120);
        final e = s.einwand();
        e != null ? _sage(e.text('text'), e.text('wer')) : melde(was == Klappding.zwei ? l.handgriff_klappbuch_zwei : l.handgriff_klappbuch_keins);
      case Klappding.geschafft:
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    verwerfe();
    _spiel.tipp();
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
    final nah = 1 - math.exp(-dt * 9), hier = !gedrueckt && !s.geschafft && (zeigerSichtbar || !_begonnen || !finger);
    for (var i = 0; i < 3; i++) {
      _hell[i] += ((hier && (!_begonnen || p.streifenBei(_zeiger) == i) ? 1 : 0.25) - _hell[i]) * nah;
    }
    _hellK += ((s.geschafft || !s.ruht ? 0 : (p.klammer.inflate(1).contains(_zeiger) && !finger ? 1 : 0.45)) - _hellK) * nah;
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = s.reihe.isNotEmpty || s.irrtum > 0 ? '' : (s.gewendet > 2 ? l.handgriff_klappbuch_klammer : widget.szene.text('anfang', l.handgriff_klappbuch_hilfe));
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_klappbuch_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.reihe.length}/${s.figuren.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Klappplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('klappbuch-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('klappbuch-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KlappbuchState z;

  static double _w(double t) => t <= 0 ? 0 : (t >= 1 ? 1 : t * t * (3 - 2 * t));

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Radiomaler.bild(c, m.grund, Offset.zero & p.g);
    final buehne = s.geschafft ? _w((s.seitEnde - 0.8) / 0.7) : 0.0;
    final wackelt = s.seitNein < 0.5 ? math.sin(s.seitNein * 40) * (1 - s.seitNein * 2) * 0.5 : 0.0;
    if (!s.geschafft) {
      c
        ..save()
        ..translate(wackelt, 0);
      for (final i in const [2, 1, 0]) {
        m.streifen(c, i);
      }
      for (var i = 0; i < 3; i++) {
        m.pfeile(c, i, z._hell[i]);
      }
      m.spirale(c);
      c.restore();
    }
    if (buehne > 0) m.vorhang(c, buehne);
    for (final f in s.figuren) {
      if (!f.fertig) continue;
      final n = s.reihe.indexOf(f.nr), flug = _w((f.seitFertig - 0.25) / 0.75), von = Offset(p.mitte, p.buch.bottom), da = p.platz[n];
      var o = Offset.lerp(von, da, flug)! - Offset(0, math.sin(flug * math.pi) * 5), g = p.k + (p.puppe - p.k) * flug, neig = math.sin(flug * math.pi) * -0.22, beuge = 0.0;
      if (buehne > 0) {
        o = Offset.lerp(o, p.ende[n], buehne)!;
        g += (p.gross - g) * buehne;
        final v = s.seitEnde - 1.7 - 0.1 * n;
        beuge = v > 0 && v < 1.1 ? math.sin(v / 1.1 * math.pi) : 0;
      } else if (flug >= 1) {
        final v = f.seitFertig - 1;
        if (v < 0.7) neig = math.sin(v * 18) * 0.12 * (1 - v / 0.7);
      }
      m.puppe(c, f, o, g, neig: neig + math.sin(t * 1.3 + n) * 0.012, beuge: beuge);
    }
    if (buehne < 1) {
      final rand = Offset(p.buch.right - (p.hoch ? 3 : 0.4), p.buch.center.dy), ruhe = p.klammer.center, k = s.seitKlammer;
      var o = z._klammer && z._zieht ? z._zeiger - Offset(0, z.finger ? 3 : 0) : ruhe, w = 0.0;
      if (k < 0.75) {
        final hin = _w(k / 0.14), weg = _w((k - 0.36) / 0.36);
        o = Offset.lerp(Offset.lerp(ruhe, rand, hin), ruhe, weg)! - Offset(0, math.sin(weg * math.pi) * 5);
        w = -math.pi / 2 * hin * (1 - weg) + (s.seitNein < 1 ? math.sin(weg * math.pi) * 2 : 0);
      }
      if (buehne == 0) m.klammer(c, o, w: w, hell: k < 0.75 ? 0 : z._hellK, t: t, gross: z._klammer ? 1.12 : 1);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
