import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/planrolle.dart';
import 'handgriff.dart';
import 'planrolle_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Zusammengerollte Pläne aufziehen, beschweren, ansehen und in die richtige Röhre stecken ([PlanrolleSpiel]).
class Planrolle extends StatefulWidget {
  const Planrolle({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Planrolle> createState() => _PlanrolleState();
}

/// Was unter dem Finger liegt.
enum _Griff { nichts, blatt, trage, rolle, gewicht, rohr }

class _PlanrolleState extends HandgriffZustand<Planrolle> {
  late final _spiel = PlanrolleSpiel(widget.szene);

  /// Für Tests.
  PlanrolleSpiel get spiel => _spiel;
  Rolltisch get plan => _plan!;

  Rolltisch? _plan;
  Rollmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _beschwert = false;
  _Griff _griff = _Griff.nichts;
  int _nr = 0;
  double _raschel = 0, _knistert = 0;

  /// Woher eine Rolle auf den Tisch oder in die Röhre fliegt, wenn man sie getragen hat.
  final _start = <int, Offset>{};
  final _hellRolle = <int, double>{}, _hellRohr = <int, double>{}, _hellSchwer = <int, double>{};
  double _hellBlatt = 0;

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
    final p = _plan = Rolltisch(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Rollmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => Offset(_plan!.korb.center.dx, _plan!.korb.top - 0.6);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    lebe();
    _zieht = false;
    _griff = _Griff.nichts;
    final s = _spiel, t = _plan!;
    if (s.geschafft || s.hilft) return;
    if (t.gewichtBei(p) case final i?) {
      _griff = _Griff.gewicht;
      _nr = i;
    } else if (t.aufBlatt(p)) {
      _griff = _Griff.blatt;
    } else if (t.rolleBei(p) case final i?) {
      _griff = _Griff.rolle;
      _nr = i;
    } else if (t.rohrBei(p) case final i?) {
      _griff = _Griff.rohr;
      _nr = i;
    }
  }

  @override
  void bewege(Offset p) {
    final alt = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt || _griff == _Griff.nichts || _griff == _Griff.rohr) return;
    if (!_zieht) {
      final d = p - _von;
      if (d.distance < 1.2) return;
      _zieht = true;
      Haptics.selection();
      if (_griff == _Griff.blatt) {
        // Quer zieht man das Blatt auf, längs nimmt man es mit.
        if (d.dy.abs() > d.dx.abs() * 1.3 || _spiel.haelt) {
          _griff = _Griff.trage;
          _klinge('hand_blatt', 0.35);
        } else {
          _spiel.halte(an: true);
        }
      } else if (_griff == _Griff.gewicht && _spiel.gewichte[_nr].ecke != null) {
        _spiel.nimmWeg(_nr);
      }
    }
    if (_griff == _Griff.blatt) _spiel.ziehe((p.dx - alt.dx) / _plan!.blatt.width);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final g = _griff, zog = _zieht, s = _spiel, t = _plan!, ziel = t.rohrBei(p, 1.2);
    _griff = _Griff.nichts;
    _zieht = false;
    switch (g) {
      case _Griff.nichts:
        return;
      case _Griff.blatt:
        if (zog) {
          s.halte(an: false);
          if (ziel != null && !t.blatt.contains(p)) _stecke(ziel);
        } else {
          s.breite();
          _klinge('blatt', 0.4, 0.8);
        }
      case _Griff.trage:
        if (ziel != null) {
          _start[s.tisch!.nr] = p;
          _stecke(ziel);
        }
      case _Griff.rolle:
        if (!zog) {
          _start.remove(_nr);
          _hoere(s.nimm(_nr));
        } else if (ziel != null) {
          _start[_nr] = p;
          _stecke(ziel, plan: _nr);
        } else if (t.blatt.inflate(4).contains(p)) {
          _start[_nr] = p;
          _hoere(s.nimm(_nr));
        }
      case _Griff.gewicht:
        if (!zog && s.gewichte[_nr].ecke != null) return;
        if (zog && !t.blatt.inflate(5).contains(p)) return;
        _hoere(s.lege(_nr, ecke: zog ? (p.dy < t.blatt.center.dy ? 0 : 1) : null));
      case _Griff.rohr:
        _stecke(_nr);
    }
    setState(() {});
  }

  @override
  void verwerfe() {
    if (_griff == _Griff.blatt && _zieht) _spiel.halte(an: false);
    _griff = _Griff.nichts;
    _zieht = false;
  }

  void _stecke(int rohr, {int? plan}) => _hoere(_spiel.stecke(rohr, plan: plan), rohr: _spiel.rohre[rohr]);

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Rollding? was, {Rollplan? plan, Rollrohr? rohr, int zahl = 0}) {
    final l = L.of(context);
    switch (was) {
      case null:
        return;
      case Rollding.genommen:
        _begonnen = true;
        Haptics.selection();
        ruheTasten();
        _klinge('hand_blatt', 0.4, 0.9);
      case Rollding.offen:
        _klinge('hand_rolleauf', 0.7);
        if (plan != null && plan.text.isNotEmpty) melde(plan.text, wer: plan.wer.isEmpty ? null : plan.wer);
      case Rollding.zu:
        _klinge('hand_rollezu', 0.7);
      case Rollding.beschwert || Rollding.haelt:
        Haptics.light();
        _klinge('stiftsitz', 0.55, was == Rollding.haelt ? 0.6 : 0.7);
        if (was == Rollding.haelt) _beschwert = true;
      case Rollding.rutscht:
        Haptics.light();
        _klinge('stiftfall', 0.5, 0.7);
        _klinge('hand_rollezu', 0.8, 1.1, 90);
        melde(l.handgriff_planrolle_rutscht);
      case Rollding.steckt:
        Haptics.light();
        _klinge('hand_blatt', 0.4, 1.3);
        _klinge('blatt', 0.35, 1.3, 700);
        _klinge('stiftsitz', 0.4, 1.1, 1000);
      case Rollding.voll:
        Haptics.light();
        _klappere();
        melde(rohr == null || rohr.klappert.isEmpty ? l.handgriff_planrolle_voll : rohr.klappert);
      case Rollding.erst:
        melde(l.handgriff_planrolle_erst);
      case Rollding.falsch:
        Haptics.medium();
        _klinge('stiftfall', 0.6, 0.6);
        _klinge('hand_blatt', 0.5, 1, 160);
        melde(zahl == 1 ? l.handgriff_planrolle_falsch1 : (zahl == 2 ? l.handgriff_planrolle_falsch2 : l.handgriff_planrolle_falschmehr));
      case Rollding.alle:
        Haptics.medium();
        for (final (i, n) in const [0, 4, 7, 12].indexed) {
          Klang.instanz.taste(60 + n, art: 'spieluhr', laut: 0.28, nach: Duration(milliseconds: 100 * i));
        }
      case Rollding.geschafft:
    }
    setState(() {});
    lebe();
  }

  void _klappere() {
    for (var i = 0; i < 4; i++) {
      _klinge('tisch_blech', 0.4, 0.9 + 0.12 * (i % 3), 90 * i);
    }
  }

  void _tipp() {
    _begonnen = true;
    verwerfe();
    _spiel.tipp();
    _klinge('hand_blatt', 0.35);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig, vor = s.offen, ende = s.seitEnde, rest = s.rest, auf = [for (final q in s.plaene) q.seitDeckel < 0.15];
    s
      ..geduld = zeigerSichtbar ? 2.6 : 1.1
      ..schritt(dt, _hoere);
    // Papier raschelt, solange es sich bewegt.
    _raschel += (s.offen - vor).abs();
    _knistert -= dt;
    if (_raschel > 0.14 && _knistert <= 0) {
      _klinge('blatt', 0.12 + 0.1 * _raschel, 0.8 + 0.3 * s.offen);
      _raschel = 0;
      _knistert = 0.12;
    }
    for (final q in s.plaene) {
      if (!q.fest || !auf[q.nr] || q.seitDeckel < 0.15) continue;
      _klinge('ding_korken', 0.5, 0.9 + 0.06 * q.nr);
      zeigeEffekt(p.rohre[q.rohr!].centerRight, funkeln: true);
    }
    if (s.geschafft) {
      if (rest != null && ende < 1.5 && s.seitEnde >= 1.5) {
        _klappere();
        Haptics.medium();
      }
    }
    final nah = 1 - math.exp(-dt * 9), hier = !gedrueckt && !s.geschafft && !s.hilft, zeigt = hier && !finger, liegt = s.tisch;
    void hell(Map<int, double> m, int i, double ziel) => m[i] = (m[i] ?? 0) + (ziel - (m[i] ?? 0)) * nah;
    for (final q in s.plaene) {
      hell(_hellRolle, q.nr, !hier || q.ort != Rollort.korb ? 0 : (zeigt && p.rolleBei(_zeiger) == q.nr ? 1 : (liegt == null ? 0.45 : 0)));
    }
    final traegt = _zieht && (_griff == _Griff.trage || _griff == _Griff.rolle);
    for (final r in s.rohre) {
      final drueber = p.rohrBei(_zeiger, traegt ? 1.2 : 0.4) == r.nr;
      hell(_hellRohr, r.nr, drueber && (traegt || zeigt) ? 1 : (hier && liegt != null && liegt.gesehen && s.haelt ? 0.4 : 0));
    }
    for (var i = 0; i < s.gewichte.length; i++) {
      final frei = s.gewichte[i].ecke == null;
      hell(_hellSchwer, i, hier && frei && s.offen > 0.72 ? 1 : (zeigt && frei && p.gewichtBei(_zeiger) == i ? 0.7 : 0));
    }
    _hellBlatt += ((hier && liegt != null && !s.haelt && s.offen < 0.4 ? 1 : 0) - _hellBlatt) * nah;
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  String _zeile(L l) {
    final s = _spiel;
    if (s.geschafft || s.fertige > 1) return '';
    if (s.tisch == null) return _begonnen ? '' : widget.szene.text('anfang', l.handgriff_planrolle_hilfe);
    if (s.haelt) return s.fertige == 0 ? l.handgriff_planrolle_rohr : '';
    return s.tisch!.gesehen && !_beschwert ? l.handgriff_planrolle_beschwere : (s.gezogen < 2 ? l.handgriff_planrolle_zieh : '');
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_planrolle_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.fertige}/${s.plaene.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Rolltisch.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('planrolle-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('planrolle-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _PlanrolleState z;

  static double _w(double t) => t <= 0 ? 0 : (t >= 1 ? 1 : t * t * (3 - 2 * t));
  static double _zw(double a, double b, double t) => a + (b - a) * t;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, b = p.blatt;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    m.boden(c);
    final gross = m.rest(0), amTisch = Offset(b.left + gross * 0.55, b.center.dy), langTisch = b.height + 0.3;
    double neigung(int nr) => 0.05 * math.sin(nr * 2.3 + 1);

    // Die Röhren und was darin steckt.
    final rest = s.rest;
    for (final r in s.rohre) {
      if (s.geschafft && r == rest && s.seitEnde > 0.9) continue;
      final rk = r.seitRuettel < 0.6 ? math.sin(r.seitRuettel * 52) * 0.05 * (1 - r.seitRuettel / 0.6) : 0.0;
      m.rohr(c, r.nr, hell: z._hellRohr[r.nr] ?? 0, winkel: rk);
      final q = s.in_(r.nr);
      if (q == null || q.seit < 0.75) continue;
      m.inhalt(c, r.nr, q, _w((q.seit - 0.75) / 0.35), q.fest ? _w(q.seitDeckel / 0.22) : 0);
    }

    // Der Plan auf dem Tisch.
    final q = s.tisch, traegt = z._griff == _Griff.trage && z._zieht;
    if (q != null && q.seit >= 0.4 && !traegt) m.blatt(c, q, s.offen, hell: z._hellBlatt * (0.5 + 0.3 * math.sin(t * 4)));
    for (final x in s.plaene) {
      if (x.ort == Rollort.rohr && x.vorher == Rollort.tisch && x.seit < 0.3) m.blatt(c, x, x.offenVorher * (1 - _w(x.seit / 0.3)));
    }
    m.leiste(c);
    if (q != null && q.seit >= 0.4 && !traegt && s.offen < 0.4 && !s.hilft) m.pfeil(c, Offset(b.left + b.width * s.offen + gross * 2.4 + 1, b.center.dy), t, z._hellBlatt);

    // Rollen im Korb und unterwegs.
    for (final x in s.plaene) {
      final da = p.rollen[x.nr], lk = p.laenge, rk = p.dicke, ne = neigung(x.nr);
      if (z._griff == _Griff.rolle && z._zieht && z._nr == x.nr) continue;
      switch (x.ort) {
        case Rollort.korb:
          final f = _w(x.seit / 0.55);
          if (x.vorher == Rollort.korb || f >= 1) {
            m.rolle(c, x, da, lk, rk, neig: ne, hell: z._hellRolle[x.nr] ?? 0);
            continue;
          }
          final vomRohr = x.vorher == Rollort.rohr, von = vomRohr ? p.rohre[x.ausRohr!].centerRight : amTisch;
          final lv = vomRohr ? p.rohre[x.ausRohr!].width * 0.8 : langTisch, rv = vomRohr ? p.rohre[x.ausRohr!].height * 0.3 : gross;
          m.rolle(c, x, Offset.lerp(von, da, f)! - Offset(0, math.sin(f * math.pi) * 4), _zw(lv, lk, f), _zw(rv, rk, f), neig: _zw(vomRohr ? -math.pi / 2 : 0, ne, f), hub: math.sin(f * math.pi) * 1.4);
        case Rollort.tisch:
          if (x.seit >= 0.4 || traegt) continue;
          final f = _w(x.seit / 0.4), vomRohr = x.vorher == Rollort.rohr, von = z._start[x.nr] ?? (vomRohr ? p.rohre[x.ausRohr!].centerRight : da);
          m.rolle(c, x, Offset.lerp(von, amTisch, f)! - Offset(0, math.sin(f * math.pi) * 3), _zw(lk, langTisch, f), _zw(rk, gross, f), neig: _zw(vomRohr ? -math.pi / 2 : ne, 0, f), hub: math.sin(f * math.pi) * 1.6, band: f < 0.7);
        case Rollort.rohr:
          final vomTisch = x.vorher == Rollort.tisch;
          if (x.seit >= 0.75 || vomTisch && x.seit < 0.3) continue;
          final f = _w((x.seit - (vomTisch ? 0.3 : 0)) / (vomTisch ? 0.45 : 0.75)), r = p.rohre[x.rohr!], lr = r.width * 0.8, ziel = Offset(r.right - r.height * 0.16 + lr / 2 + 1, r.center.dy);
          final von = z._start[x.nr] ?? (vomTisch ? amTisch : da);
          m.rolle(c, x, Offset.lerp(von, ziel, f)! - Offset(0, math.sin(f * math.pi) * 3), _zw(vomTisch ? langTisch : lk, lr, f), _zw(vomTisch ? gross : rk, r.height * 0.3, f), neig: _zw(vomTisch ? 0 : ne, -math.pi / 2, f), hub: math.sin(f * math.pi) * 1.6);
      }
    }

    // Die Gewichte.
    for (final (i, g) in s.gewichte.indexed) {
      if (z._griff == _Griff.gewicht && z._zieht && z._nr == i) continue;
      final ziel = p.gewicht(i), f = _w(g.seit / 0.28);
      final von = g.ecke != null ? p.ruhe[i] : ziel, o = g.seit > 1 ? ziel : Offset.lerp(von, ziel, f)! - Offset(0, math.sin(f * math.pi) * (g.ecke != null ? 3 : 0));
      m.gewicht(c, i, o, hell: (z._hellSchwer[i] ?? 0) * (0.6 + 0.3 * math.sin(t * 6)), hub: g.ecke != null ? math.sin(f * math.pi) : 0);
    }

    // Was man in der Hand hat.
    if (z._zieht) {
      final o = z._zeiger - Offset(0, z.finger ? 4 : 0);
      if (z._griff == _Griff.gewicht) m.gewicht(c, z._nr, o, hub: 1.4);
      if (z._griff == _Griff.rolle) m.rolle(c, s.plaene[z._nr], o, p.laenge * 1.08, p.dicke * 1.08, neig: 0.12, hub: 1.6);
      if (traegt && q != null) m.rolle(c, q, o, p.laenge * 1.3, p.dicke * 1.3, neig: 0.12, hub: 1.8);
    }

    // Die Röhre, die übrig bleibt, kommt nach vorn. In ihr klappert etwas.
    if (s.geschafft && rest != null && s.seitEnde > 0.9) {
      final f = _w((s.seitEnde - 0.9) / 0.5), v = s.seitEnde - 1.5, r = p.rohre[rest.nr], w = v > 0 && v < 1.1 ? math.sin(v * 46) * 0.09 * (1 - v / 1.1) : 0.0;
      c.drawRect(Offset.zero & p.g, Paint()..color = Color.fromRGBO(20, 12, 6, 0.45 * f));
      m.rohr(c, rest.nr, mitte: Offset.lerp(r.center, Offset(p.hoch ? p.g.width / 2 : b.center.dx, b.center.dy), f), gross: _zw(1, math.min(2, (p.hoch ? p.g.width - 6 : b.width) / r.width), f), winkel: w - 0.05 * f, hell: f);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
