import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/zustellen.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';
import 'zustellen_spiel.dart';

/// Klingeln, hinsehen, stempeln ([ZustellSpiel]).
class Zustellen extends StatefulWidget {
  const Zustellen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Zustellen> createState() => _ZustellenState();
}

class _ZustellenState extends HandgriffZustand<Zustellen> {
  late final _spiel = ZustellSpiel(widget.szene);

  /// Für Tests.
  ZustellSpiel get spiel => _spiel;
  Zustellplan get plan => _plan!;

  Zustellplan? _plan;
  Zustellmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false, _geuebt = false;

  /// Der Stempel in der Hand und wo man ihn hält.
  int? _haelt;
  Offset _hand = Offset.zero, _griff = Offset.zero;

  /// Ein Stempel ist unterwegs zum Brief und wieder zurück.
  ({int nr, Offset von})? _flug;
  double _fliegt = 0, _zug = 0, _weg = 0, _da = 0;
  bool _gedrueckt = false;

  String? get _wer => widget.szene.text('wer').isEmpty ? null : widget.szene.text('wer');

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
    final p = _plan = Zustellplan(frei, flaeche, _spiel.stempel.length, _spiel.tueren.length);
    _maler?.dispose();
    _maler = Zustellmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    if (erst) _zeiger = p.klingel;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    final s = _spiel, plan = _plan!;
    if (s.lage != Zustelllage.tuer || s.unterwegs) return;
    if (s.gestempelt) {
      s.eile();
      return;
    }
    if (_flug != null || s.drauf != null) return;
    final i = plan.plaetze.indexWhere((r) => r.contains(p));
    if (i >= 0) {
      Haptics.selection();
      _klinge('hand_kiste', 0.25, 1.4);
      setState(() {
        _haelt = i;
        _griff = p - plan.stand(i);
        _hand = plan.stand(i);
      });
    } else if (plan.haus.contains(p)) {
      s.klingle(_hoere);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (_haelt == null) return;
    // In der Hand sitzt der Stempel etwas über dem Finger, damit man sieht, wohin er kommt.
    _hand = p - _griff - Offset(0, finger && gezogen ? 3 : 0);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final s = _spiel, plan = _plan!, i = _haelt;
    if (s.lage == Zustelllage.frage) {
      final t = plan.klein.indexWhere((r) => r.contains(p));
      if (kurz && t >= 0) s.waehle(t, _hoere);
      return;
    }
    if (i == null) return;
    setState(() => _haelt = null);
    if (kurz || plan.brief.inflate(4).contains(_hand) || plan.brief.inflate(2).contains(p)) _druecke(i, _hand);
  }

  @override
  void verwerfe() => setState(() => _haelt = null);

  void _druecke(int i, Offset von) {
    _flug = (nr: i, von: von);
    _fliegt = 0;
    _gedrueckt = false;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      final s = _spiel, p = _plan!;
      setState(() => zeigerSichtbar = true);
      _zeiger = s.lage == Zustelllage.frage ? p.klein.first.center : (s.tuer.geklingelt ? p.plaetze.first.center : p.klingel);
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  /// Was wann zu hören ist, in Sekunden nach dem Klingeln.
  static const _takte = <Vorfall, List<(double, String, double, double)>>{
    Vorfall.umzug: [(0.35, 'glocke', 0.12, 0.9), (0.7, 'knarz', 0.4, 0.9), (1.7, 'ding_fenster', 0.4, 1)],
    Vorfall.zurueck: [(0.6, 'ding_poch', 0.3, 1.3), (1.2, 'hand_blatt', 0.5, 1.2), (1.65, 'hand_blatt', 0.4, 0.9), (2.4, 'hand_blatt', 0.6, 1.4), (3.5, 'blatt', 0.5, 0.8), (3.75, 'eigen_deckel', 0.35, 1.2), (4.3, 'eigen_raeusper', 0.35, 1.2)],
    Vorfall.trauer: [(1.9, 'glocke', 0.2, 0.8), (2.8, 'regung_stoff', 0.35, 0.9), (3.5, 'eigen_seufzt', 0.25, 0.9)],
    Vorfall.porto: [(0.5, 'knarz', 0.35, 1.1), (1.5, 'regung_stoff', 0.4, 1), (2.1, 'regung_stoff', 0.4, 1.15), (3.5, 'eigen_kleingeld', 0.3, 1.4)],
    Vorfall.hund: [(0.6, 'tuer', 0.35, 1.2), (2.1, 'hand_blatt', 0.5, 1), (2.6, 'hand_blatt', 0.3, 1.2), (3.2, 'hand_blatt', 0.3, 0.9)],
    Vorfall.reise: [(0.75, 'eigen_zeitung', 0.5, 1), (2.32, 'hand_platsch', 0.35, 0.7)],
    Vorfall.verwischt: [(0.5, 'knarz', 0.35, 1), (1.4, 'blatt', 0.4, 1), (2.1, 'blatt', 0.4, 1.2), (3.8, 'eigen_seufzt', 0.35, 1.15)],
    Vorfall.schlaf: [(0.95, 'ding_fenster', 0.5, 0.8), (1.9, 'eigen_seufzt', 0.5, 0.7), (4.1, 'ding_fenster', 0.5, 0.7)],
  };

  void _hoere(Zustellsagt was) {
    final l = L.of(context), s = _spiel, p = _plan!;
    switch (was) {
      case Zustellsagt.klingelt:
        _geuebt = true;
        _zug = 1;
        Haptics.light();
        _klinge('glocke', 0.5, s.tuer.was == Vorfall.trauer ? 0.82 : 0.94 + 0.05 * (s.nr % 4));
        if (s.tuer.was == Vorfall.hund) Klang.instanz.einmal('szene_bellen', laut: 0.5);
        melde(s.tuer.klingelt.isEmpty ? null : s.tuer.klingelt, wer: _wer);
      case Zustellsagt.erst:
        ruheTasten();
        _klinge('eigen_raeusper', 0.4);
        melde(l.handgriff_zustellen_erst);
      case Zustellsagt.richtig:
        ruheTasten();
        for (final (i, t) in const [0, 4, 7].indexed) {
          Klang.instanz.taste(60 + s.fertige * 2 + t, art: 'spieluhr', laut: 0.2, nach: Duration(milliseconds: 220 + 90 * i));
        }
        zeigeEffekt(p.druck, funkeln: true);
        final x = s.stempel[s.drauf!], satz = s.tuer.danach.isEmpty ? x.wort : s.tuer.danach;
        melde(satz.isEmpty ? null : satz, wer: s.tuer.danach.isEmpty ? null : _wer);
        s.bleibt = math.max(2.6, (Vorleser.dauer(context, satz, wer: s.tuer.danach.isEmpty ? null : _wer)?.inMilliseconds ?? satz.length * 52) / 1000 + 0.5);
      case Zustellsagt.falsch:
        ruheTasten();
        Haptics.light();
        _klinge('eigen_raeusper', 0.4, 1, 260);
        final f = s.stempel[s.drauf!].falsch;
        melde(f.isEmpty ? l.handgriff_zustellen_falsch : f, wer: f.isEmpty ? null : _wer);
      case Zustellsagt.weiter:
        melde(null);
        _weg = 0;
        _klinge('regung_fuss', 0.4, 0.9, 120);
        _klinge('regung_fuss', 0.4, 1, 420);
        _klinge('regung_fuss', 0.4, 0.94, 720);
      case Zustellsagt.frage:
        _weg = 0;
        _klinge('hand_blatt', 0.5);
        final t = s.frage!.text('text');
        melde(t.isEmpty ? l.handgriff_zustellen_frage : t, wer: t.isEmpty ? null : _wer);
        if (zeigerSichtbar) _zeiger = p.klein.first.center;
      case Zustellsagt.nein:
        Haptics.light();
        _klinge('eigen_raeusper', 0.4);
        final t = s.frage!.text('nein');
        melde(t.isEmpty ? l.handgriff_zustellen_nein : t, wer: t.isEmpty ? null : _wer);
      case Zustellsagt.geschafft:
        melde(null);
        if (s.glimmt case final i? when s.frage != null) zeigeEffekt(p.klein[i].center, funkeln: true);
        Haptics.medium();
        _klinge('glocke', 0.35, 1.1);
        for (final (i, t) in const [0, 4, 7, 12].indexed) {
          Klang.instanz.taste(62 + t, art: 'spieluhr', laut: 0.22, nach: Duration(milliseconds: 200 + 110 * i));
        }
    }
  }

  void _tipp() {
    _geuebt = true;
    final s = _spiel;
    if (s.lage == Zustelllage.tuer && s.tuer.geklingelt && s.glimmt != null && s.drauf == null && !s.unterwegs) {
      // Der zweite Tipp nimmt den Stempel selbst in die Hand.
      s.tipps++;
      if (_flug == null) _druecke(s.glimmt!, _plan!.stand(s.glimmt!));
    } else {
      final vorher = s.glimmt;
      s.tipp(_hoere);
      if (vorher == null && s.glimmt != null && !s.fertig) melde(s.lage == Zustelllage.frage ? L.of(context).handgriff_zustellen_tipptuer : L.of(context).handgriff_zustellen_tipp);
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null) return true;
    final vorher = (s.lage, s.fertige, s.nr, s.seitEnde > 0.8), e = s.klingel;
    s.schritt(dt, _hoere);
    if (s.klingel > e && e >= 0) {
      for (final (t, n, laut, hoehe) in _takte[s.tuer.was]!) {
        if (e < t && s.klingel >= t) _klinge(n, laut, hoehe);
      }
    }
    _zug = math.max(0, _zug - dt * 3.4);
    _da = s.lage == Zustelllage.tuer ? 0 : math.min(1.4, _da + dt * 0.8);
    if (s.gestempelt && s.seitDruck > s.bleibt - 0.5) _weg = math.min(1, _weg + dt * 2.2);
    if (_flug != null) {
      _fliegt += dt;
      if (_fliegt >= 0.24 && !_gedrueckt) {
        _gedrueckt = true;
        Haptics.medium();
        if (s.tuer.geklingelt) _klinge('stempel', 0.6, 0.96);
        s.stemple(_flug!.nr, _hoere);
      }
      if (_fliegt > 0.72) setState(() => _flug = null);
    }
    if (vorher != (s.lage, s.fertige, s.nr, s.seitEnde > 0.8)) setState(() {});
    return true;
  }

  /// Wo der fliegende Stempel gerade ist, und wie hoch über dem Brief.
  (Offset, double) get _flugort {
    final f = _flug!, p = _plan!, ziel = p.druck + Offset(0, p.druckR * 0.7), t = _fliegt;
    if (t < 0.24) {
      final x = Curves.easeIn.transform(t / 0.24);
      return (Offset.lerp(f.von, ziel, x)!, math.sin(x * math.pi) + 0.5 * (1 - x));
    }
    if (t < 0.36) return (ziel, 0);
    final x = Curves.easeInOut.transform(((t - 0.36) / 0.36).clamp(0, 1));
    return (Offset.lerp(ziel, p.stand(f.nr), x)!, math.sin(x * math.pi));
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_zustellen_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.fertig ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.fertige}/${s.tueren.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Zustellplan.teil,
      meldung: meldung ?? (_geuebt ? null : l.handgriff_zustellen_anfang),
      fertig: s.fertig && s.seitEnde > 0.8 ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zustellen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zustellen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZustellenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.6 + 0.4 * math.sin(t * 5);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Zustellmaler.bild(c, m.grund, Offset.zero & p.g);
    if (s.lage == Zustelllage.tuer) {
      final x = Curves.easeInOut.transform(s.gang.clamp(0, 1)) * p.haus.width;
      m.haus(c, s.nr, s.unterwegs ? s.tuer.was.dauer + 1 : s.klingel, t, dx: -x, zug: math.sin(z._zug * math.pi).abs(), glimmt: s.tuer.geklingelt || s.unterwegs ? 0 : puls * 0.8);
      if (x > 0) m.haus(c, s.nr + 1, -1, t, dx: p.haus.width - x);
      m
        ..schnee(c, t, -x - s.nr * p.haus.width)
        ..brief(c, s.unterwegs ? s.nr + 1 : s.nr, s.unterwegs ? 1 - s.gang : z._weg);
      if (s.drauf case final i?) {
        final da = s.tuer.fertig ? 1 - z._weg : (1 - (s.seitDruck - 1.0) / 0.5).clamp(0.0, 1.0);
        if (da > 0) m.abdruck(c, s.stempel[i].was, p.druck + Offset(0, z._weg * z._weg * p.brief.height * 0.9), p.druckR, -0.16, da);
      }
    } else {
      for (var i = 0; i < s.tueren.length; i++) {
        m.klein(c, i, t, glimmt: s.glimmt == i ? (s.fertig ? 1 : puls) : 0, da: Curves.easeOut.transform((z._da * 2 - i * 0.12).clamp(0, 1)));
      }
      if (s.frage != null) m.halbe(c, z._da, t);
    }
    for (var i = 0; i < s.stempel.length; i++) {
      if (i == z._haelt || i == z._flug?.nr) continue;
      m.stempel(c, i, p.stand(i), glimmt: s.lage == Zustelllage.tuer && s.glimmt == i ? puls : 0, blass: s.lage != Zustelllage.tuer && s.stempel[i].was != s.gefragtOderNichts);
    }
    if (z._haelt case final i?) m.stempel(c, i, z._hand, hoch: 1);
    if (z._flug case final f?) {
      final (o, h) = z._flugort;
      m.stempel(c, f.nr, o, hoch: h);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
