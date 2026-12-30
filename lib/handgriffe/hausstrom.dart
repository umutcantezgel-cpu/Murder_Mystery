import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/hausstrom.dart';
import 'handgriff.dart';
import 'hausstrom_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Sicherungen herausdrehen und nachsehen, wo im Haus das Licht ausgeht ([HausstromSpiel]).
class Hausstrom extends StatefulWidget {
  const Hausstrom({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Hausstrom> createState() => _HausstromState();
}

class _HausstromState extends HandgriffZustand<Hausstrom> {
  late final _spiel = HausstromSpiel(widget.szene);

  /// Für Tests.
  HausstromSpiel get spiel => _spiel;
  Stromplan get plan => _plan!;

  Stromplan? _plan;
  Strommaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _von = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _erklaert = false;

  /// Welches Schild man trägt, welches man nur angetippt hat, welche Sicherung man hält, und auf welchem Zettel der Finger liegt.
  Leitung? _traegt, _gewaehlt, _haelt, _liest;
  double _winkel = 0;

  /// Wo jedes Schild gerade ist und wie hoch man es hebt.
  final _orte = <Rect>[], _hebt = <double>[];
  String _laut = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Object? dingBei(Offset p) => _sicherungBei(p) ?? _schildBei(p) ?? _zeileBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Stromplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Strommaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    _orte
      ..clear()
      ..addAll([for (final l in _spiel.leitungen) p.platz(l)]);
    _hebt
      ..clear()
      ..addAll([for (final _ in _spiel.leitungen) 0]);
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter {
    final s = _spiel, p = _plan!;
    if (s.sucht) return p.sicherungen.first;
    final frei = s.zimmer.map((n) => s.leitungen[n]).where((l) => s.traeger(l) == null).firstOrNull;
    return frei == null ? p.sicherungen.first : p.daheim[p.raum(frei)].center;
  }

  // ------------------------------------------------------------------- Finger

  int? _zeileBei(Offset p) {
    for (final (i, r) in _plan!.zeilen.indexed) {
      if (r.inflate(0.1).contains(p)) return i;
    }
    return null;
  }

  Leitung? _sicherungBei(Offset p) {
    for (final (i, m) in _plan!.sicherungen.indexed) {
      if ((p - m).distance < _plan!.radius * 1.35) return _spiel.leitungen[i];
    }
    return null;
  }

  /// Ein Schild nimmt man am Haken oder irgendwo in seinem Zimmer.
  Leitung? _schildBei(Offset p) {
    for (final l in _spiel.leitungen) {
      if (_spiel.sucht || l.fest && _spiel.traeger(l) == l) continue;
      final t = _spiel.traeger(l);
      if (t == null ? _plan!.zellen[_plan!.raum(l)].contains(p) : _plan!.haken[t.nr].inflate(0.8).contains(p)) return l;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    _zeiger = _von = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    _zieht = false;
    _haelt = _sicherungBei(p);
    _winkel = _haelt == null ? 0 : (p - _plan!.sicherungen[_haelt!.nr]).direction;
    _traegt = _haelt == null ? _schildBei(p) : null;
    final z = _zeileBei(p);
    _liest = _haelt == null && _traegt == null && z != null ? _spiel.leitungen[z] : null;
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    if (_haelt case final l?) {
      final v = p - _plan!.sicherungen[l.nr];
      if (v.distance < 0.7) return;
      var d = v.direction - _winkel;
      if (d > math.pi) d -= 2 * math.pi;
      if (d < -math.pi) d += 2 * math.pi;
      _winkel = v.direction;
      if ((p - _von).distance > 1) _zieht = true;
      // Wer quer über die Mitte fährt, dreht nicht.
      if (_zieht && d.abs() < 1.6) _spiel.drehe(l, d, _hoere);
      return;
    }
    if (_traegt == null || _zieht || (p - _von).distance < 1.4) return;
    _zieht = true;
    _gewaehlt = null;
    Haptics.selection();
    _klinge('hand_sicherungraus', 0.6, 1.05);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final h = _haelt, s = _traegt, l = _liest, zog = _zieht;
    _haelt = _traegt = _liest = null;
    _zieht = false;
    if (_spiel.geschafft) return;
    if (h != null) {
      if (zog) return;
      if (_gewaehlt case final g?) return _haenge(g, h);
      // Wer nur tippt, dreht auch, ein Stück nach dem anderen.
      return _spiel.drehe(h, -HausstromSpiel.ganz * 0.26, _hoere);
    }
    if (s != null) {
      final z = _zeileBei(p) ?? _zeileBei(_orte[s.nr].center);
      if (zog) return _haenge(s, z == null ? null : _spiel.leitungen[z]);
      if (_gewaehlt case final g? when g != s && _spiel.traeger(s) != null) return _haenge(g, _spiel.traeger(s));
      Haptics.selection();
      _klinge('hand_sicherungraus', 0.45, 1.15);
      return setState(() => _gewaehlt = _gewaehlt == s ? null : s);
    }
    if (l == null) return;
    if (_gewaehlt case final g?) return _haenge(g, l);
    Haptics.selection();
    melde(l.zettel);
  }

  void _haenge(Leitung s, Leitung? an) {
    setState(() => _gewaehlt = null);
    final was = _spiel.haenge(s, an);
    if (was != null) _hoere(was, an ?? s);
  }

  @override
  void verwerfe() {
    _haelt = _traegt = _liest = null;
    _zieht = false;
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

  void _hoere(Stromding was, Leitung l) {
    final t = L.of(context), s = _spiel;
    switch (was) {
      case Stromding.rastet:
        _klinge('rasten', 0.35, 0.9 + 0.3 * l.dreh);
        if (l.dreh > HausstromSpiel.lose) Haptics.selection();
        return;
      case Stromding.falschherum:
        Haptics.light();
        melde(t.handgriff_hausstrom_andersherum);
      case Stromding.haengt:
        Haptics.selection();
        _klinge('hand_sicherung', 0.8);
        if (!_erklaert) melde(t.handgriff_hausstrom_drehen);
        _erklaert = true;
      case Stromding.heim:
        _klinge('hand_sicherung', 0.45, 0.9);
      case Stromding.gesehen:
        _aus(l);
      case Stromding.passt:
        _aus(l);
        Klang.instanz.taste(const [60, 64, 67, 72, 76, 79][math.min(s.gefunden - 1, 5)], art: 'klavier', laut: 0.34, nach: const Duration(milliseconds: 260));
        zeigeEffekt(_plan!.haken[l.nr].center, funkeln: true);
      case Stromding.nein:
        _aus(l);
        _klinge('regung_taste', 0.4, 0.7, 260);
      case Stromding.zurueck:
        _klinge('rasten', 0.3, 0.8);
        _klinge('licht', 0.3, 1.2, 420);
        return;
      case Stromding.zuletzt:
        Haptics.medium();
        _klinge('stufe', 0.4);
        melde(widget.szene.text('frage', t.handgriff_hausstrom_zuletzt));
      case Stromding.falsche:
        _aus(l, widget.szene.text('falsch', t.handgriff_hausstrom_falsch));
      case Stromding.geschafft:
        ruheTasten();
        Haptics.medium();
        if (s.ziel != null) _klinge('licht', 0.6, 0.7);
        _klinge('erfolg', 0.45, 1, 300);
        zeigeEffekt(_plan!.sicherungen[l.nr], funkeln: true);
        final g = widget.szene.text('ganz');
        if (g.isNotEmpty) melde(g);
    }
    setState(() {});
    lebe();
  }

  void _aus(Leitung l, [String? text]) {
    Haptics.medium();
    _klinge('licht', 0.6, 0.7);
    melde(text ?? (l.aus.isEmpty ? l.name : l.aus));
  }

  /// Was noch läuft, hört man leise.
  void _toene() {
    final an = {
      for (final l in _spiel.leitungen)
        if (l.geraet.klang.isNotEmpty && l.hell > 0.5) l.geraet.klang,
    };
    final k = an.join();
    if (k == _laut) return;
    _laut = k;
    Klang.instanz.dauertoene({for (final n in an) n: (laut: 0.09, tonhoehe: 1)});
  }

  void _tipp() {
    _begonnen = true;
    _gewaehlt = null;
    final s = _spiel, vorher = s.leitungen.where((l) => l.schild == l.nr).length, l = s.tipp();
    if (l != null && s.leitungen.where((l) => l.schild == l.nr).length > vorher) _hoere(Stromding.haengt, l);
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final fertig = s.fertig;
    s.schritt(dt, zeit.value, _hoere, gefasst: gedrueckt ? _haelt : null);
    for (final l in s.leitungen) {
      final i = l.nr, haelt = _traegt == l && _zieht, ziel = haelt ? Rect.fromCenter(center: _zeiger - Offset(0, finger ? 3.4 : 0), width: p.haken.first.width, height: p.haken.first.height) : p.platz(l), k = 1 - math.exp(-dt * (haelt ? 30 : 10));
      _orte[i] = Rect.lerp(_orte[i], ziel, k)!;
      _hebt[i] += ((haelt || _gewaehlt == l ? 1 : 0) - _hebt[i]) * (1 - math.exp(-dt * 12));
    }
    _toene();
    if (s.fertig && !fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = _begonnen ? '' : widget.szene.text('anfang', l.handgriff_hausstrom_hilfe);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_hausstrom_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.gefunden}/${s.leitungen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Stromplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('hausstrom-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('hausstrom-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _HausstromState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Strommaler.bild(c, m.grund, Offset.zero & p.g);
    for (var i = 0; i < p.zimmer.length; i++) {
      m.zimmer(c, i, t);
    }
    // Wohin das Schild kann, das man gerade hat.
    final hat = z._zieht ? z._traegt : z._gewaehlt;
    if (hat != null) {
      final davor = z._zieht ? z._zeileBei(z._zeiger) ?? z._zeileBei(z._orte[hat.nr].center) : null;
      for (final l in s.leitungen) {
        if (l.fest) continue;
        c.drawRRect(
          RRect.fromRectAndRadius(p.zeilen[l.nr].deflate(0.25), const Radius.circular(0.6)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = davor == l.nr ? 0.5 : 0.25
            ..color = Color.fromRGBO(255, 214, 130, davor == l.nr ? 0.95 : 0.25 + 0.25 * puls),
        );
      }
    }
    for (final l in s.leitungen) {
      if (l == z._traegt || l == z._gewaehlt) continue;
      _schild(c, s, l, t, z._begonnen ? 0 : 0.6 * puls);
    }
    for (var i = 0; i < p.sicherungen.length; i++) {
      final l = s.leitungen[i];
      m.sicherung(c, i, gefasst: z._haelt == l);
      // Links herum: solange niemand weiß, wie es geht, oder wenn alle Schilder hängen und eine draußen bleiben soll.
      final dran = l.lage == Dreh.drin && (s.vorgemacht == l || !l.gesehen && l.schild != null || z._haelt == l && l.dreh == 0);
      if (dran) m.pfeil(c, i, t, 0.55 + 0.45 * puls);
    }
    for (final l in [z._gewaehlt, z._traegt]) {
      if (l != null) _schild(c, s, l, t, 0);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  void _schild(Canvas c, HausstromSpiel s, Leitung l, double t, double glueht) {
    final fest = l.fest && s.traeger(l) == l, n = l.seitNein;
    Strommaler.schild(
      c,
      z._orte[l.nr],
      l.name,
      fest: fest ? (l.seitFest * 3).clamp(0.0, 1.0) : 0,
      hebt: z._hebt[l.nr],
      dreh: n < 0.9 ? 0.5 * math.sin(n * 16) * (1 - n / 0.9) : (z._traegt == l && z._zieht ? 0.03 * math.sin(t * 5) : 0),
      glueht: fest && l.seitFest < 1 ? 1 - l.seitFest : (s.traeger(l) == null && !s.sucht ? glueht : 0),
    );
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
