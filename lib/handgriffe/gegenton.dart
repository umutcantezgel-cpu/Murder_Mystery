import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/gegenton.dart';
import 'gegenton_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Eine Tonspur unter die eigene Erinnerung schieben, bis sich beide auslöschen. Was übrig bleibt, ist wirklich passiert ([GegentonSpiel]).
class Gegenton extends StatefulWidget {
  const Gegenton({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Gegenton> createState() => _GegentonState();
}

enum _Griff { nichts, spur, pfeil, regler, knopf, rest }

class _GegentonState extends HandgriffZustand<Gegenton> {
  late final _spiel = GegentonSpiel(widget.szene);

  /// Für Tests.
  GegentonSpiel get spiel => _spiel;
  Gegenplan get plan => _plan!;

  Gegenplan? _plan;
  Gegenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _rechts = false;
  _Griff _griff = _Griff.nichts;
  double _haelt = 0, _hellSpur = 0, _hellRegler = 0, _hellKnopf = 0, _weg = 0, _wummert = 0, _rausch = 0;
  int? _drueber;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.einmalStopp();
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
    final p = _plan = Gegenplan(frei, flaeche, _spiel), l = L.of(context);
    _maler?.dispose();
    _maler = Gegenmaler(
      p,
      _spiel,
      dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide),
      oben: widget.szene.text('oben', l.handgriff_gegenton_oben),
      unten: widget.szene.text('unten', l.handgriff_gegenton_unten),
      uebrig: l.handgriff_gegenton_uebrig,
    );
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => Offset(_plan!.rest.center.dx, _plan!.band.bottom + 0.6);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    _griff = _Griff.nichts;
    _haelt = 0;
    final s = _spiel, t = _plan!;
    if (s.geschafft || s.hilft) return;
    if ((p - t.knopf).distance < t.knopfR + 1.6) {
      _griff = _Griff.knopf;
    } else if (t.rest.contains(p)) {
      _griff = _Griff.rest;
    } else if (!s.sitzt && t.regler.inflate(2).contains(p)) {
      _griff = _Griff.regler;
      s.stelle(t.wert(p.dx));
      Haptics.selection();
    } else if (!s.sitzt && (t.pfeil(false).contains(p) || t.pfeil(true).contains(p))) {
      _griff = _Griff.pfeil;
      _rechts = t.pfeil(true).contains(p);
    } else if (!s.sitzt && Rect.fromLTRB(t.ohr.left, t.ohr.top, t.band.right, t.band.bottom).contains(p)) {
      _griff = _Griff.spur;
      Haptics.selection();
    }
  }

  @override
  void bewege(Offset p) {
    final alt = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    if (_griff == _Griff.spur) {
      _spiel.schiebe((p.dx - alt.dx) / _plan!.k);
      if (!_begonnen) setState(() => _begonnen = true);
    }
    if (_griff == _Griff.regler) _spiel.stelle(_plan!.wert(p.dx));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final g = _griff, s = _spiel, t = _plan!;
    _griff = _Griff.nichts;
    switch (g) {
      case _Griff.nichts:
        return;
      case _Griff.pfeil:
        // Kurz getippt ist ein kleiner Schritt, gehalten läuft die Spur von selbst.
        if (_haelt < 0.25) s.schiebe(_rechts ? 2 : -2);
        _klinge('stift', 0.2, 1.3);
        _begonnen = true;
        _hoere(s.raste());
      case _Griff.spur || _Griff.regler:
        _hoere(s.raste());
      case _Griff.knopf:
        s.spiele();
        if (s.nadel == null) Klang.instanz.einmalStopp();
        _klinge('knopf', 0.4);
      case _Griff.rest:
        if (s.tippe(t.vonX(p.dx)) case (final was, final ton)) _hoere(was, ton: ton);
    }
    setState(() {});
  }

  @override
  void verwerfe() {
    if (_griff == _Griff.spur || _griff == _Griff.regler) _hoere(_spiel.raste());
    _griff = _Griff.nichts;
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

  /// Die Nadel kommt an einem Geräusch vorbei: Man hört, was davon noch übrig ist.
  void _spielt(Tonstueck t, double laut) {
    if (laut < 0.06) return;
    if (t.ruf.isNotEmpty) Vorleser.lies(context, t.ruf, wer: t.wer.isEmpty ? null : t.wer);
    if (t.klang.isEmpty) return;
    final l = math.min(1.0, laut * 0.9);
    t.klang.startsWith('szene_') || t.klang.startsWith('fern_') ? Klang.instanz.einmal(t.klang, laut: l) : _klinge(t.klang, l);
  }

  void _hoere(Gegending? was, {Tonstueck? ton}) {
    final l = L.of(context);
    switch (was) {
      case null:
        return;
      case Gegending.fast:
        Haptics.light();
        _klinge('stiftsitz', 0.45, 1.1);
        melde(l.handgriff_gegenton_laut);
      case Gegending.sitzt:
        Haptics.medium();
        ruheTasten();
        _begonnen = true;
        _klinge('stiftsitz', 0.6, 0.8);
        for (final (i, n) in const [12, 7, 4, 0].indexed) {
          Klang.instanz.taste(60 + n, art: 'spieluhr', laut: 0.24, nach: Duration(milliseconds: 90 * i));
        }
        melde(l.handgriff_gegenton_sitzt);
      case Gegending.echt || Gegending.alle:
        Haptics.light();
        _klinge('stiftsitz', 0.6, 1);
        Klang.instanz.taste(64 + 3 * _spiel.gefunden, art: 'spieluhr', laut: 0.3);
        if (ton != null) {
          final r = _plan!.rest;
          zeigeEffekt(Offset(_plan!.zuX(ton.um + ton.lang / 2), r.center.dy), funkeln: true);
          if (_spiel.nadel == null && ton.ruf.isEmpty) _spielt(ton, 0.8);
          if (ton.text.isNotEmpty) melde(ton.text);
        }
      case Gegending.band:
        Haptics.light();
        _klinge('stiftfall', 0.45, 0.8);
        if (ton != null) melde(ton.text.isEmpty ? l.handgriff_gegenton_band : ton.text);
      case Gegending.erst:
        _klinge('stiftfall', 0.35, 1);
        melde(l.handgriff_gegenton_erst);
      case Gegending.geschafft:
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
    final fertig = s.fertig, vor = s.versatz;
    if (gedrueckt && _griff == _Griff.pfeil) {
      _haelt += dt;
      if (_haelt > 0.25) s.schiebe((_rechts ? 1 : -1) * dt * 16);
    }
    s.schritt(dt, _hoere, _spielt);
    // Beim Schieben knistert es, je näher, desto leiser.
    _rausch += (s.versatz - vor).abs();
    if (_rausch > 3.5) {
      _rausch = 0;
      _klinge('stift', 0.06 + 0.12 * math.min(1, s.versatz.abs() / 30), 0.8 + 0.4 * math.min(1, s.versatz.abs() / 40));
    }
    final nah = 1 - math.exp(-dt * 9), hier = !gedrueckt && !s.geschafft && !s.hilft, zeigt = hier && !finger;
    final aufSpur = Rect.fromLTRB(p.ohr.left, p.ohr.top, p.band.right, p.band.bottom).contains(_zeiger);
    _hellSpur += ((s.sitzt ? 0 : (_griff == _Griff.spur ? 1 : (!_begonnen ? 0.6 + 0.4 * math.sin(zeit.value * 4) : (zeigt && aufSpur ? 0.8 : 0.3)))) - _hellSpur) * nah;
    _hellRegler += ((s.sitzt ? 0 : (_griff == _Griff.regler || s.versatz == 0 ? 1 : (zeigt && p.regler.inflate(2).contains(_zeiger) ? 0.8 : 0))) - _hellRegler) * nah;
    _hellKnopf += ((zeigt && (_zeiger - p.knopf).distance < p.knopfR + 1.6 ? 1 : 0) - _hellKnopf) * nah;
    _weg += ((s.sitzt ? 1 : 0) - _weg) * (1 - math.exp(-dt * 3));
    _wummert += ((s.nadel != null ? 1 : 0) - _wummert) * nah;
    _drueber = s.sitzt && zeigt && p.rest.contains(_zeiger) ? s.echte.where((t) => !t.gefunden && t.bei(p.vonX(_zeiger.dx))).firstOrNull?.nr : null;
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
    final zeile = s.geschafft || s.gefunden > 0 ? '' : (s.sitzt ? l.handgriff_gegenton_sitzt : (s.versatz == 0 ? l.handgriff_gegenton_laut : (_begonnen ? l.handgriff_gegenton_hilfe : widget.szene.text('anfang', l.handgriff_gegenton_hilfe))));
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_gegenton_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.gefunden}/${s.echte.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Gegenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('gegenton-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('gegenton-flaeche'), maler: () => _Maler(this, l.handgriff_gegenton_echt, widget.szene.text('unten', l.handgriff_gegenton_unten))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.echt, this.band) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _GegentonState z;
  final String echt, band;

  static double _w(double t) => t <= 0 ? 0 : (t >= 1 ? 1 : t * t * (3 - 2 * t));

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    m.boden(c);
    m.spuren(c, hell: z._hellSpur, weg: z._weg, t: t);
    if (!s.sitzt) {
      for (final r in const [false, true]) {
        m.pfeil(c, r, z._griff == _Griff.pfeil && z._rechts == r ? 1 : 0.75);
      }
    }
    // Was vom Band kam, bekommt ein blaues Schildchen, sobald es weg ist.
    if (s.sitzt) {
      var reihe = 0;
      for (final (i, x) in s.vomBand.indexed) {
        final y = x.lang > 60 ? 0.15 : (reihe++).isEven ? 0.62 : 0.36;
        m.schild(c, x, p.band, _w((s.seitSitz - 0.4 - 0.25 * i) / 0.3), farbe: Gegenmaler.blau, y: p.band.top + p.band.height * y);
      }
    }
    final n = s.nadel;
    m.uebrig(
      c,
      hell: !s.sitzt
          ? null
          : (x) => s.echte.any((e) => e.bei(x, 0.4) && (e.gefunden || e.nr == z._drueber || n != null && n >= e.um && n <= e.um + e.lang + 6)) ? 1.0 : 0.0,
    );
    for (final (i, e) in s.echte.toList().indexed) {
      if (e.gefunden) m.schild(c, e, p.rest, _w(e.seit / 0.25), farbe: Gegenmaler.gold, y: p.rest.top + p.rest.height * (i.isEven ? 0.86 : 0.3));
    }
    if (n != null) m.nadel(c, n);
    m
      ..kasten(c, hell: z._hellKnopf, hellRegler: z._hellRegler * (0.65 + 0.35 * math.sin(t * 5)), wummert: z._wummert, zeit: t)
      ..liste(c, _w((s.seitEnde - 0.7) / 0.7), echt, band);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
