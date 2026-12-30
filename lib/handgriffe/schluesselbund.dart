import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/schluesselbund.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'schluesselbund_spiel.dart';
import 'zustand.dart';

/// Den richtigen Schlüssel am Bart erkennen, hineinstecken und herumdrehen ([SchluesselbundSpiel]).
class Schluesselbund extends StatefulWidget {
  const Schluesselbund({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Schluesselbund> createState() => _SchluesselbundState();
}

class _SchluesselbundState extends HandgriffZustand<Schluesselbund> {
  late final _spiel = SchluesselbundSpiel(widget.szene);

  /// Für Tests.
  SchluesselbundSpiel get spiel => _spiel;
  Bundplan get plan => _plan!;

  Bundplan? _plan;
  Bundmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _gedreht = false, _erklaert = false;

  /// Welchen Schlüssel man trägt, welchen man nur angetippt hat, und an welchem Schloss man dreht.
  Bundschluessel? _traegt, _gewaehlt;
  Schloss? _haelt, _tippt;
  double _winkel = 0, _klirrt = 99;

  late final _reihe = [..._spiel.schluessel]..sort((a, b) => b.lang.compareTo(a.lang));

  /// Wo die Spitze jedes Schlüssels ist, wenn er nicht hängt, und wie weit er schon in der Hand liegt.
  final _spitze = <Offset>[], _inHand = <double>[];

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
  Object? dingBei(Offset p) => _schluesselBei(p) ?? _schlossBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Bundplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Bundmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _spitze
      ..clear()
      ..addAll([for (final k in _spiel.schluessel) p.haken[k.nr] + Offset(0, p.lang(k))]);
    _inHand
      ..clear()
      ..addAll([for (final _ in _spiel.schluessel) 0]);
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter {
    final k = _spiel.amBund.firstOrNull;
    return k == null ? _plan!.loecher.first : _plan!.haken[k.nr] + Offset(0, _plan!.lang(k) * 0.6);
  }

  // ------------------------------------------------------------------- Finger

  Bundschluessel? _schluesselBei(Offset p) {
    Bundschluessel? k;
    var nah = 2.6;
    for (final x in _spiel.amBund) {
      final d = _plan!.abstand(x, p);
      if (d < nah) (k, nah) = (x, d);
    }
    return k;
  }

  Schloss? _schlossBei(Offset p) => _spiel.schloesser.where((s) => _plan!.zellen[s.nr].inflate(0.3).contains(p)).firstOrNull;

  /// Beim Ziehen liegt der Griff im Finger, und die Spitze zeigt zum Schloss.
  Offset get _ziel => _zeiger - Offset(0, Bundmaler.kurz - (finger ? 1.5 : 3));

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    _zieht = _gedreht = false;
    final s = _schlossBei(p);
    _haelt = s != null && s.drin != null && !s.offen ? s : null;
    _winkel = _haelt == null ? 0 : (p - _plan!.loecher[s!.nr]).direction;
    _tippt = s;
    _traegt = s == null ? _schluesselBei(p) : null;
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    if (_haelt case final s? when s.drin != null) {
      final v = p - _plan!.loecher[s.nr];
      if (v.distance < 0.7) return;
      var d = v.direction - _winkel;
      if (d > math.pi) d -= 2 * math.pi;
      if (d < -math.pi) d += 2 * math.pi;
      _winkel = v.direction;
      if ((p - _von).distance > 1) _gedreht = true;
      if (_gedreht && d.abs() < 1.6) _spiel.drehe(s, d, _hoere);
      return;
    }
    if (_traegt == null || _zieht || (p - _von).distance < 1.4) return;
    _zieht = true;
    _gewaehlt = null;
    _nimm(_traegt!);
  }

  void _nimm(Bundschluessel k) {
    _klirrt = 0;
    Haptics.selection();
    _klinge('eigen_schluessel', 0.45, 0.9 + 0.04 * k.nr);
    if (k.text.isNotEmpty) melde(k.text);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final h = _haelt, k = _traegt, s = _tippt, zog = _zieht, dreht = _gedreht;
    _haelt = _tippt = null;
    _traegt = null;
    _zieht = _gedreht = false;
    if (_spiel.geschafft) return;
    if (k != null) {
      if (zog) {
        final x = _schlossBei(_ziel) ?? _schlossBei(p);
        if (x != null) return _stecke(k, x);
        return _klinge('eigen_schluessel', 0.25, 1.1);
      }
      setState(() => _gewaehlt = _gewaehlt == k ? null : k);
      if (_gewaehlt != null) _nimm(k);
      return;
    }
    if (s == null || dreht) return;
    if (_gewaehlt case final g?) return _stecke(g, s);
    // Wer nur tippt, dreht auch, ein Stück nach dem anderen.
    if (h != null) return _spiel.drehe(h, 1.7, _hoere);
    Haptics.selection();
    if (s.text.isNotEmpty) melde(s.text);
  }

  void _stecke(Bundschluessel k, Schloss s) {
    setState(() => _gewaehlt = null);
    final was = _spiel.stecke(k, s);
    if (was != null) _hoere(was, s);
  }

  @override
  void verwerfe() {
    _haelt = _tippt = null;
    _traegt = null;
    _zieht = _gedreht = false;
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

  void _hoere(Bunddings was, Schloss s) {
    final t = L.of(context);
    void nein(String text) {
      Haptics.light();
      _klinge('regung_taste', 0.45, 0.6);
      _klinge('eigen_schluessel', 0.25, 1.1, 120);
      melde(text);
    }

    switch (was) {
      case Bunddings.passt:
        break;
      case Bunddings.steckt:
        Haptics.selection();
        _klinge('rasten', 0.5, 0.8);
        if (!_erklaert) melde(t.handgriff_schluesselbund_drehen);
        _erklaert = true;
      case Bunddings.rastet:
        _klinge('rasten', s.gang == Schlossgang.leise ? 0.22 : 0.42, s.gang == Schlossgang.schwer ? 0.65 : 1 + 0.2 * s.dreh);
        if (s.gang == Schlossgang.schwer) Haptics.selection();
        return;
      case Bunddings.zuDick:
        nein(t.handgriff_schluesselbund_dick);
      case Bunddings.zuDuenn:
        nein(t.handgriff_schluesselbund_duenn);
      case Bunddings.stift:
        nein(t.handgriff_schluesselbund_stift);
      case Bunddings.schlitz:
        nein(t.handgriff_schluesselbund_schlitz);
      case Bunddings.rund:
        nein(t.handgriff_schluesselbund_rund);
      case Bunddings.klemmt:
        Haptics.medium();
        _klinge('riegel', 0.4, 0.6);
        melde(s.stiel == Schluesselstiel.flach ? t.handgriff_schluesselbund_punkte : t.handgriff_schluesselbund_klemmt);
      case Bunddings.falschherum:
        Haptics.light();
        melde(t.handgriff_schluesselbund_andersherum);
      case Bunddings.zurueck:
        _klirrt = 0;
        _klinge('eigen_schluessel', 0.35);
      case Bunddings.offen:
        Haptics.medium();
        _klinge('schlossauf', 0.7, s.gang == Schlossgang.schwer ? 0.8 : 1);
        _klinge(switch (s.ort) {
          Schlossort.tor || Schlossort.garten => 'tuer_eisen',
          Schlossort.tuer || Schlossort.truhe || Schlossort.schrank => 'tuer_quietsch',
          _ => 'riegel',
        }, 0.4, 1, 260);
        zeigeEffekt(_plan!.loecher[s.nr], funkeln: true);
        melde(s.auf.isEmpty ? s.name : s.auf);
      case Bunddings.geschafft:
        ruheTasten();
        _klinge('erfolg', 0.45, 1, 400);
        final g = widget.szene.text('ganz');
        if (g.isNotEmpty) melde(g);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    _gewaehlt = null;
    final s = _spiel.tipp();
    if (s != null && _spiel.vorgemacht == null) _hoere(Bunddings.steckt, s);
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig;
    _klirrt += dt;
    s.schritt(dt, _hoere, gefasst: gedrueckt ? _haelt : null);
    for (final k in s.schluessel) {
      final i = k.nr, haelt = _traegt == k && _zieht, x = k.steckt;
      final ziel = haelt ? _ziel : (x != null ? p.loecher[x.nr] : p.haken[i] + Offset(0, p.lang(k) - (_gewaehlt == k ? 2 : 0)));
      _spitze[i] = Offset.lerp(_spitze[i], ziel, 1 - math.exp(-dt * (haelt ? 30 : 12)))!;
      _inHand[i] += ((haelt || x != null ? 1 : 0) - _inHand[i]) * (1 - math.exp(-dt * 13));
    }
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = _begonnen ? '' : widget.szene.text('anfang', l.handgriff_schluesselbund_hilfe);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_schluesselbund_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.offen}/${s.schloesser.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Bundplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('schluesselbund-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('schluesselbund-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SchluesselbundState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Bundmaler.bild(c, m.grund, Offset.zero & p.g);
    final hat = z._zieht ? z._traegt : z._gewaehlt, davor = z._zieht && z._traegt != null ? z._schlossBei(z._ziel) ?? z._schlossBei(z._zeiger) : null;
    for (final x in s.schloesser) {
      m.schloss(c, x, t, gefasst: z._haelt == x);
      if (x.drin != null && !x.offen && x.dreh < 0.12 && x.seitKlemmt > 90) m.pfeil(c, x, t, 0.55 + 0.45 * puls);
      if (hat == null || x.offen) continue;
      c.drawRect(
        p.zellen[x.nr],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = davor == x ? 0.6 : 0.3
          ..color = Color.fromRGBO(255, 214, 130, davor == x ? 0.95 : 0.3 + 0.3 * puls),
      );
    }
    m.ring(c, vorn: false);
    // Kurze Schlüssel hängen vor den langen, sonst verdeckt ein Stiel ihren Bart.
    for (final k in z._reihe) {
      if (k.steckt != null || z._inHand[k.nr] > 0.06) continue;
      final i = k.nr, w = 0.07 * math.sin(z._klirrt * 11 + i * 1.3) * math.exp(-2.2 * z._klirrt) + 0.012 * math.sin(t * 1.3 + i) + (k.seitNein < 1 ? 0.2 * math.sin(k.seitNein * 22) * (1 - k.seitNein) : 0);
      final hebt = p.haken[i].dy + p.lang(k) - z._spitze[i].dy;
      m.haengt(c, k, p.haken[i] - Offset(0, hebt.clamp(0, 3)), p.neigung[i] + w, glueht: z._gewaehlt == k ? 0.6 + 0.4 * puls : 0);
    }
    m.ring(c, vorn: true);
    // Was man in der Hand hat, und was gerade zurück an den Ring fliegt.
    for (final k in s.schluessel) {
      if (k.steckt != null || z._inHand[k.nr] <= 0.06) continue;
      m.inHand(c, k, z._spitze[k.nr], (1 - z._inHand[k.nr]) * math.pi * 0.9);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
