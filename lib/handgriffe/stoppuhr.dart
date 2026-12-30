import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/stoppuhr.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'stoppuhr_spiel.dart';
import 'zustand.dart';

/// Mit der Stoppuhr messen, wie weit eine Wand voller Uhren hinterhergeht, und nach wem sie sich richtet ([StoppuhrSpiel]).
class Stoppuhr extends StatefulWidget {
  const Stoppuhr({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Stoppuhr> createState() => _StoppuhrState();
}

class _StoppuhrState extends HandgriffZustand<Stoppuhr> {
  late final _spiel = StoppuhrSpiel(widget.szene);

  /// Für Tests.
  StoppuhrSpiel get spiel => _spiel;
  Wandplan get plan => _plan!;

  Wandplan? _plan;
  Size? _groesse;
  ui.Image? _raum;
  late final _arten = {for (final w in _spiel.werke) w.art};

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Was gesagt wird, sobald die letzte Meldung verschwunden ist.
  String? _danach;

  // Sanfte Übergänge. Ein Puls läuft von eins nach null.
  final _puls = <String, double>{};
  double _alle = 0, _druck = 0, _faden = 0, _zeigt = 0, _nadel = 0, _raus = 0;
  late final _auf = {for (final w in _spiel.werke) w.id: 0.0};
  Offset _woher = Offset.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raum?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Object? get getippt => switch (_spiel.glimmt) { final id? => _spiel.werk(id), _ => null };

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raum?.dispose();
    final p = _plan = Wandplan(frei, flaeche, _arten), k = einheit * math.min(dichte, 2.0);
    _raum = rastere(flaeche * k, (c) {
      c.scale(k);
      Wandmaler.raum(c, p, _arten);
    });
    if (!_begonnen) _zeiger = p.ort[_spiel.werke.first.art]!.center;
  }

  /// Was bei [p] steht. Daneben zählt noch ein fingerbreiter Rand.
  Schlagwerk? _bei(Offset p) {
    Schlagwerk? aus;
    var am = rand * 0.8;
    for (final w in _spiel.werke) {
      final r = _plan!.ort[w.art]!, d = (p - Offset(p.dx.clamp(r.left, r.right), p.dy.clamp(r.top, r.bottom))).distance;
      if (d < am) (aus, am) = (w, d);
    }
    return aus;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    // Hier zählt der Augenblick, in dem der Finger aufkommt.
    if (_spiel.phase == Stoppphase.messen) {
      if (_bei(p) case final w?) _hoere(_spiel.druecke(w.id), w);
    }
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    if (!kurz || _spiel.phase != Stoppphase.frage || _gerade) {
      _gerade = false;
      return;
    }
    if (_bei(p) case final w?) _hoere(_spiel.druecke(w.id), w);
  }

  /// Dieser Finger hat eben die letzte Messung beendet und antwortet noch nicht.
  bool _gerade = false;

  void _schlage(Schlagwerk w) {
    _puls[w.id] = 1;
    final k = Klang.instanz;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, streuung: 0, spuerbar: false);
    switch (w.art) {
      case 'kirche':
        klinge('turmglocke', 0.5);
      case 'telefon':
        k.taste(88, laut: 0.4);
      case 'kuckuck':
        klinge('unruh_kuckuck', 0.45);
      case 'radio':
        for (final (i, m) in const [72, 81, 77, 76].indexed) {
          k.taste(m, laut: 0.34, nach: Duration(milliseconds: i * 150));
        }
      case 'mond':
        k.taste(69, art: 'spieluhr', laut: 0.5);
      case 'standuhr':
        klinge('glocke', 0.4, 0.7);
      default:
        klinge('regung_uhr', 0.5, 1.2);
    }
    // Mit dem Vorbild schlagen auch alle kleinen Uhren an der Wand.
    if (w.nach == _spiel.werk(_spiel.wand).nach && _alle < 0.9) {
      _alle = 1;
      klinge('glocke', 0.22, 1.3);
    }
  }

  void _hoere(Stoppding? was, [Schlagwerk? w]) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context);
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    switch (was) {
      case Stoppding.los:
        Haptics.medium();
        klinge('regung_stoppuhr', 0.7);
        _druck = 1;
        _woher = _plan!.ort[w!.art]!.center;
        melde(null);
      case Stoppding.gestoppt:
      case Stoppding.alle:
        Haptics.medium();
        klinge('regung_stoppuhr', 0.7, 0.9);
        _druck = 1;
        final neu = w == null || _spiel.bekannt[w.id] == null ? null : w;
        if (neu != null) {
          zeigeEffekt(_plan!.schild(neu.art), funkeln: true);
          sage(neu.text);
        }
        if (was == Stoppding.alle) {
          klinge('erfolg', 0.3);
          _gerade = gedrueckt;
          _danach = szene.text('gleich');
        }
      case Stoppding.daneben:
        klinge('stufe', 0.3, 1.3);
        zeigeEffekt(_zeiger);
        melde(l.handgriff_stoppuhr_daneben);
      case Stoppding.vergessen:
        klinge('regung_stoppuhr', 0.4, 0.7);
        melde(l.handgriff_stoppuhr_vergessen);
      case Stoppding.ja:
        Haptics.medium();
        klinge('erfolg', 0.4);
        _danach = null;
        zeigeEffekt(_plan!.ort[w!.art]!.center, funkeln: true);
        sage(szene.text('ja'));
        ruheTasten();
      case Stoppding.nein:
        klinge('stufe', 0.4, 0.7);
        _danach = null;
        melde(w!.nein.isEmpty ? szene.text('nein', l.handgriff_stoppuhr_nein) : w.nein);
      case Stoppding.selbst:
        klinge('stufe', 0.4, 0.7);
        _danach = null;
        melde(szene.text('selbst', l.handgriff_stoppuhr_selbst));
      case Stoppding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), war = _spiel.glimmt, was = _spiel.tipp();
    if (was == null && _spiel.glimmt != null) melde(_spiel.phase == Stoppphase.frage ? l.handgriff_stoppuhr_tipp_wem : l.handgriff_stoppuhr_tipp);
    _hoere(was, war == null ? null : _spiel.werk(war));
    _gerade = false;
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig, lief = s.laeuft;
    for (final w in s.schritt(dt, _hoere)) {
      _schlage(w);
    }
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    for (final w in s.werke) {
      _puls[w.id] = math.max(0, (_puls[w.id] ?? 0) - dt / 1.3);
      _auf[w.id] = hin(_auf[w.id]!, s.bekannt.containsKey(w.id) && (w != s.werke.first || s.bekannt.length > 1) ? 1 : 0, 9);
      if (w.art == 'kuckuck') _raus = hin(_raus, _puls[w.id]! > 0.12 ? 1 : 0, 14);
    }
    _alle = math.max(0, _alle - dt / 1.3);
    _druck = math.max(0, _druck - dt * 5);
    _faden = hin(_faden, s.laeuft == null ? 0 : 1, 12);
    _zeigt = hin(_zeigt, s.geschafft ? 1 : 0, 2.2);
    _nadel = s.laeuft == null ? hin(_nadel, s.zeigt, 14) : s.zeigt;
    if (meldung == null && _danach != null) {
      final t = _danach!;
      _danach = null;
      if (t.isNotEmpty) melde(t);
    }
    if (zu != s.fertig || lief != s.laeuft) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt.
  String _zeile(L l) => switch (_spiel.phase) {
    Stoppphase.messen when !_begonnen => widget.szene.text('anfang', l.handgriff_stoppuhr_hilfe),
    Stoppphase.messen => _spiel.laeuft == null ? l.handgriff_stoppuhr_start : l.handgriff_stoppuhr_laeuft,
    Stoppphase.frage => widget.szene.text('frage'),
    Stoppphase.geschafft => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_stoppuhr_auftrag),
      stand: s.phase == Stoppphase.messen ? '${s.bekannt.length - 1} / ${s.werke.length - 1}' : null,
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Wandplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('stoppuhr-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('stoppuhr-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _StoppuhrState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, raum = z._raum!;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(raum, Rect.fromLTWH(0, 0, raum.width.toDouble(), raum.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    // Zwischen zwei Schlägen vergeht die Viertelstunde im Flug.
    final flug = Curves.easeInOut.transform(((s.t - (s.laenge - 2.2)) / 2.2).clamp(0.0, 1.0)), minuten = 15 * (s.runde + 1 + flug);
    double puls(String art) => z._puls[s.werke.where((w) => w.art == art).firstOrNull?.id] ?? 0;
    for (final (i, (m, r, _)) in p.kleine.indexed) {
      Wandmaler.zeiger(c, m + Offset(0.16 * r * math.sin(t * 40 + i) * z._alle, 0), r * 0.76, minuten);
    }
    for (final (i, (m, r, _)) in p.kleine.indexed) {
      if (i.isEven) Wandmaler.wellen(c, m, r, z._alle);
    }
    for (final w in s.werke) {
      final a = puls(w.art);
      switch (w.art) {
        case 'kirche':
          Wandmaler.glocke(c, p, a, t);
        case 'kuckuck':
          Wandmaler.kuckuck(c, p, z._raus, t);
        case 'standuhr':
          Wandmaler.pendel(c, p, t);
        case 'radio':
          Wandmaler.radiolicht(c, p, a, t);
        case 'telefon':
          Wandmaler.schirm(c, p, a, minuten);
      }
      if (p.blatt(w.art) case (final m, final r)) Wandmaler.zeiger(c, m, r, minuten, farbe: w.art == 'mond' ? const Color(0xFFFFF3CF) : const Color(0xFF2A2230));
      final r = p.ort[w.art]!, m = w.art == 'kirche' ? Offset(r.center.dx + 1.6 * p.k, r.top + r.height * 0.48) : r.center;
      Wandmaler.wellen(c, m, w.art == 'standuhr' ? 6 * p.k : r.shortestSide * 0.5, a);
    }
    // Wem alle nachlaufen.
    if (z._zeigt > 0.02) {
      final wem = s.werk(s.wem), ziel = p.ort[wem.art]!.center;
      for (final w in s.werke) {
        if (w != wem && (w.nach == wem.nach || w.id == s.von)) Wandmaler.faden(c, p.ort[w.art]!.center, ziel, z._zeigt);
      }
      for (final (i, x) in p.kleine.indexed) {
        if (i % 3 == 0 && s.wand == s.wem) Wandmaler.faden(c, x.$1, ziel, z._zeigt * 0.6);
      }
    }
    Wandmaler.faden(c, z._woher, p.stopp - Offset(0, p.stoppR), z._faden);
    Wandmaler.stoppuhr(c, p, z._nadel, laeuft: s.laeuft != null, druck: z._druck);
    for (final w in s.werke) {
      Wandmaler.sekunden(c, p.schild(w.art), s.bekannt[w.id] ?? 0, z._auf[w.id]!, p.k);
    }
    if (s.glimmt case final id?) maleTippRing(c, p.ort[s.werk(id).art]!.center, t, r: 8 * p.k);
    if (!z._begonnen) maleTippRing(c, p.ort[s.werke.first.art]!.center, t, r: 10 * p.k);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
