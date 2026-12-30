import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/treppenhaus.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'treppenhaus_spiel.dart';
import 'zustand.dart';

/// Von Tür zu Tür: lauschen, durch den Briefschlitz schauen und jedem bringen, was ihm gehört ([TreppenhausSpiel]).
class Treppenhaus extends StatefulWidget {
  const Treppenhaus({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Treppenhaus> createState() => _TreppenhausState();
}

class _TreppenhausState extends HandgriffZustand<Treppenhaus> {
  late final _spiel = TreppenhausSpiel(widget.szene);

  /// Für Tests.
  TreppenhausSpiel get spiel => _spiel;
  Treppenplan get plan => _plan!;

  Treppenplan? _plan;
  Treppenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false;

  /// Das Ding am Finger, und das, das man gerade aus der Nähe ansieht.
  int? _zieht, _liest;
  double _liestNoch = 0;

  /// Mitte, Größe und Drehung aller Dinge.
  final _lage = <int, (Offset, double, double)>{};
  late final _auf = List.filled(_spiel.tueren.length, 0.0), _licht = List.filled(_spiel.tueren.length, 0.0);

  /// Der Takt hinter der Tür: 1 ist gerade jetzt.
  double _takt = 0, _bisTon = 0;
  int _ton = 0;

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
    final p = _plan = Treppenplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Treppenmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    _lage.clear();
    if (erst) _zeiger = _weiter;
  }

  Offset get _weiter => Offset(_plan!.stufe.center.dx, _plan!.stufe.top - 0.4);

  int? _dingBei(Offset p) {
    for (final (i, r) in _plan!.plaetze.indexed) {
      if (r.contains(p) && _spiel.dinge[i].haengt == null) return i;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (s.geschafft || s.lage != Treppenlage.frei) return;
    _liest = null;
    if (_dingBei(p) case final i?) {
      Haptics.selection();
      s.lass();
      _klinge('hand_blatt', 0.35, 1.2);
      setState(() => _zieht = i);
    } else {
      _anDieTuer(p);
    }
  }

  /// Oben legt man das Ohr an, unten drückt man die Klappe hoch.
  void _anDieTuer(Offset p, {double? allein}) {
    final t = _plan!.tuerBei(p), s = _spiel;
    if (t == null) return s.lass();
    final unten = _plan!.amSchlitz(t, p);
    if ((unten ? s.guckt : s.lauscht) != t) {
      Haptics.selection();
      if (unten) _klinge('hand_briefschlitz', 0.6);
      _ton = 0;
      _bisTon = 0.12;
    }
    unten ? s.schaue(t, allein: allein) : s.horche(t, allein: allein);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (gedrueckt && _zieht == null && (_spiel.lauscht != null || _spiel.guckt != null)) _anDieTuer(p);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (_zieht case final z?) {
      setState(() => _zieht = null);
      if (kurz) {
        _liest = z;
        _liestNoch = 3.2;
        if (s.dinge[z].text.isNotEmpty) melde(s.dinge[z].text);
      } else if (_plan!.tuerBei(p) case final t?) {
        s.bring(z, t, _hoere);
      }
      return;
    }
    if (s.lauscht == null && s.guckt == null) return;
    kurz ? _anDieTuer(p, allein: 2.4) : s.lass();
  }

  @override
  void verwerfe() {
    _zieht = null;
    _spiel.lass();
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

  void _hoere(Treppensagt was, {required Wohnungstuer tuer}) {
    final l = L.of(context);
    switch (was) {
      case Treppensagt.hoert:
        if (tuer.hoert.isNotEmpty) melde(tuer.hoert);
      case Treppensagt.sieht:
        if (tuer.sieht.isNotEmpty) melde(tuer.sieht);
      case Treppensagt.klopft:
        Haptics.light();
        for (var i = 0; i < 3; i++) {
          _klinge('klopfen', 0.4, 1.05 + 0.04 * i, 120 * i);
        }
        _klinge('tuer', 0.35, 1.2, 480);
        melde(null);
      case Treppensagt.nimmt:
        Haptics.medium();
        ruheTasten();
        for (final (i, n) in const [0, 4, 7, 12].indexed) {
          Klang.instanz.taste(62 + _spiel.verteilt * 2 + n, art: 'spieluhr', laut: 0.2, nach: Duration(milliseconds: 90 * i));
        }
        zeigeEffekt(_plan!.haken(tuer.nr), funkeln: true);
        melde(tuer.gut.isEmpty ? l.handgriff_treppenhaus_gut : tuer.gut);
      case Treppensagt.falsch:
        Haptics.light();
        ruheTasten();
        _klinge('hand_blatt', 0.5, 0.8);
        _klinge('tuer', 0.5, 0.9, 250);
        melde(tuer.falsch.isEmpty ? l.handgriff_treppenhaus_falsch : tuer.falsch);
      case Treppensagt.geschafft:
        Haptics.medium();
        for (var i = 0; i < _spiel.tueren.length; i++) {
          _klinge('klopfen', 0.25, 0.9 + 0.1 * i, 160 * i);
        }
    }
    setState(() {});
  }

  void _tipp() {
    _zieht = _liest = null;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  /// Was hinter der Tür zu hören ist, Schritt für Schritt.
  void _spieleTakt(double dt) {
    _takt = math.max(0, _takt - dt * 3.2);
    final s = _spiel;
    if (s.lauscht == null) return;
    final t = s.tueren[s.lauscht!];
    if (t.klang.isEmpty || (_bisTon -= dt) > 0) return;
    _bisTon += 0.42;
    final k = t.klang[_ton++ % t.klang.length], laut = 0.24 + 0.3 * t.ohr;
    if (k == '_') return;
    _takt = 1;
    final note = int.tryParse(k);
    note == null ? _klinge(k, laut) : Klang.instanz.taste(note, art: 'klavier', laut: laut * 0.8);
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.verteilt);
    s.schritt(dt, _hoere);
    _spieleTakt(dt);
    if (_liest != null && (_liestNoch -= dt) <= 0) _liest = null;
    double hin(double von, double nach, double tempo) => von < nach ? math.min(nach, von + dt * tempo) : math.max(nach, von - dt * tempo);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    for (var i = 0; i < s.tueren.length; i++) {
      final dran = s.tuer == i, auf = dran && (s.lage == Treppenlage.oeffnet && s.seit > 0.3 || s.lage == Treppenlage.nimmt && s.seit < 0.55 || s.lage == Treppenlage.zurueck && s.seit < 0.3);
      _auf[i] = hin(_auf[i], auf ? 1 : 0, 4.4);
      _licht[i] = hin(_licht[i], s.lauscht == i || s.guckt == i || _auf[i] > 0 || s.dinge.any((d) => d.haengt == i) ? 1 : 0.1, 3);
    }
    for (var i = 0; i < s.dinge.length; i++) {
      final (o, g, w) = _ziel(i);
      final alt = _lage[i];
      if (alt == null) {
        _lage[i] = (o, g, w);
        continue;
      }
      final t = _zieht == i && gezogen ? 26.0 : (s.ding == i ? 7.5 : 9.0);
      _lage[i] = (Offset(zu(alt.$1.dx, o.dx, t), zu(alt.$1.dy, o.dy, t)), zu(alt.$2, g, 10), zu(alt.$3, w, 9));
    }
    if (vorher != (s.fertig, s.lage, s.verteilt)) setState(() {});
    return true;
  }

  (Offset, double, double) _ziel(int i) {
    final p = _plan!, s = _spiel, d = s.dinge[i], r = p.plaetze[i];
    if (_zieht == i && gezogen && gedrueckt) return (_zeiger - Offset(0, finger ? 4.5 : 0), p.dingGross * 0.86, -0.05);
    if (s.ding == i && s.lage == Treppenlage.oeffnet) {
      final t = p.tueren[s.tuer!];
      return (Offset(t.right - t.width * 0.34, t.top + t.height * 0.6), p.dingKlein * 0.9, 0.06);
    }
    if (d.haengt case final t?) return (p.haken(t), p.dingKlein, 0.03 * math.sin(i * 2.7));
    if (s.ding == i && s.lage == Treppenlage.zurueck && s.seit < 0.35) return (r.center - const Offset(0, 9), p.dingGross * 0.8, 2.6);
    if (_liest == i) {
      final g = math.min(p.g.width * 0.6, p.haus.height * 0.62);
      return (Offset(r.center.dx.clamp(p.haus.left + g / 2, p.haus.right - g / 2), p.haus.bottom - g * 0.4), g, 0);
    }
    final hoch = _zieht == i || !finger && !gedrueckt && r.contains(_zeiger);
    return (r.center - Offset(0, hoch ? 0.9 : 0), p.dingGross, 0.04 * math.sin(i * 1.9 + 0.5));
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : s.verteilt == 0 && s.irrtum == 0
        ? widget.szene.text('anfang', l.handgriff_treppenhaus_anfang)
        : l.handgriff_treppenhaus_weiter;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_treppenhaus_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.verteilt}/${s.dinge.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Treppenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('treppenhaus-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('treppenhaus-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TreppenhausState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    final ueber = z._zieht != null && z.gezogen || !z.finger && !z.gedrueckt ? p.tuerBei(z._zeiger) : null;
    for (var i = 0; i < s.tueren.length; i++) {
      final jubelt = s.geschafft ? math.max(0.0, math.sin(t * 6 + i)) : 0.0;
      m.tuer(c, i, licht: z._licht[i], takt: s.lauscht == i ? z._takt : jubelt, auf: z._auf[i], klappe: s.tueren[i].klappe, hell: ueber == i && s.lage == Treppenlage.frei ? (z._zieht != null ? 1 : 0.5) : 0, nimmt: s.lage == Treppenlage.nimmt);
    }
    void ding(int i, {double schatten = 0.5}) {
      final l = z._lage[i];
      if (l == null) return;
      final (o, g, w) = l;
      m.ding(c, i, o, g, w: w, schatten: schatten);
    }

    for (final d in s.dinge) {
      if (d.haengt == null) continue;
      ding(d.nr);
      if ((z._lage[d.nr]!.$1 - p.haken(d.haengt!)).distance < 0.6) m.nadel(c, p.haken(d.haengt!) - Offset(0, p.dingKlein * 0.36));
    }
    for (var i = 0; i < s.tueren.length; i++) {
      if (s.lauscht == i) m.wellen(c, i, s.tueren[i].ohr, z._takt, t);
      m.blick(c, i, Curves.easeOut.transform(s.tueren[i].klappe), t);
    }
    final oben = z._zieht ?? s.ding ?? z._liest;
    for (final d in s.dinge) {
      if (d.haengt == null && d.nr != oben) ding(d.nr);
    }
    if (oben != null && s.dinge[oben].haengt == null) ding(oben, schatten: 1.6);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
