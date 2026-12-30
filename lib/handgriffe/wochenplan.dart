import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/geraet.dart' show maleText;
import 'bild/stift.dart' show rastere;
import 'bild/wochenplan.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'wochenplan_spiel.dart';
import 'zustand.dart';

/// Was darunter und was darüber lag, auf seinen Tag im Dienstplan legen und ausradierte Sterne freireiben ([WochenplanSpiel]).
class Wochenplan extends StatefulWidget {
  const Wochenplan({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Wochenplan> createState() => _WochenplanState();
}

enum _Griff { nichts, fund, stift, legen }

class _WochenplanState extends HandgriffZustand<Wochenplan> {
  late final _spiel = WochenplanSpiel(widget.szene);

  /// Für Tests.
  WochenplanSpiel get spiel => _spiel;
  Wochenbogen get plan => _plan!;

  Wochenbogen? _plan;
  Wochenmaler? _maler;
  Size? _groesse;
  Locale? _sprache;
  Offset _zeiger = Offset.zero, _anfang = Offset.zero;
  _Griff _griff = _Griff.nichts;
  bool _begonnen = false, _ende = false, _reibt = false, _gerieben = false;

  /// Wo der Bleistift gerade ist. Er kommt angeflogen, wenn man ihn braucht.
  Offset? _stift;

  /// Was der Bleistift schon geschwärzt hat, und der Strich, der gerade entsteht, in Kästchen.
  ui.Image? _maske;
  final _zug = <Offset>[], _zacken = <Offset>[], _wartet = <Plantag>[];
  double _bei = 0;
  final _liegtSeit = <Planfund, double>{}, _sternSeit = <Plantag, double>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _maske?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    final l = L.of(context), sprache = Localizations.localeOf(context);
    if (_groesse == pixel && _sprache == sprache) return;
    _groesse = pixel;
    _sprache = sprache;
    final p = _plan = Wochenbogen(frei, flaeche, _spiel), m = widget.szene['mitte'] as Map? ?? const {};
    _maler?.dispose();
    _maler = Wochenmaler(
      p,
      (kopf: l.handgriff_wochenplan_kopf, tage: l.handgriff_wochenplan_tage.split(','), monate: l.handgriff_wochenplan_monate.split(',')),
      dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide),
      stapel: widget.szene.text('stapel', 'schnee'),
      mitte: '${m['bild'] ?? ''}',
      mittename: '${m['name'] ?? ''}',
    );
    _stift = null;
    // Die Maske bleibt, sie wird nur anders groß gezeigt.
    if (!_begonnen) _zeiger = p.ort(p.schichten.first);
  }

  // ------------------------------------------------------------------- Finger

  int? _fundBei(Offset p) {
    for (var i = 0; i < _spiel.funde.length; i++) {
      if (!_spiel.funde[i].liegt && (p - _plan!.ort(i)).distance < math.max(4.6, _plan!.gross * 0.62)) return i;
    }
    return null;
  }

  Plantag? _tagBei(Offset p) => _spiel.bei(_plan!.aufNetz(p));

  @override
  void druecke(Offset p) {
    _zeiger = _anfang = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel;
    _griff = _Griff.nichts;
    _reibt = false;
    if (s.geschafft) return;
    if (_fundBei(p) case final i?) {
      _griff = _Griff.fund;
      if (s.hand != i) _hoere(s.nimm(i));
    } else if (_tagBei(p) != null) {
      _griff = s.hand != null ? _Griff.legen : _Griff.stift;
    } else if (s.hand != null) {
      s.lassLiegen();
      melde(null);
    }
  }

  @override
  void bewege(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (_griff == _Griff.fund || _griff == _Griff.legen) {
      final t = _tagBei(p);
      if (t != null && t != _tagBei(von)) Haptics.selection();
    }
    if (_griff != _Griff.stift) return;
    if (!_reibt) {
      if ((p - _anfang).distance < _plan!.zelle.shortestSide * 0.22) return;
      _reibt = true;
      _zug
        ..clear()
        ..add(_plan!.aufNetz(_anfang));
    }
    _reibe(_plan!.aufNetz(p));
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final war = _griff, s = _spiel;
    _griff = _Griff.nichts;
    switch (war) {
      case _Griff.fund when !kurz && (p - _anfang).distance > 3:
        final t = _tagBei(p);
        if (t != null && s.hand != null) {
          _hoere(s.lege(t), t);
        } else {
          s.lassLiegen();
        }
      case _Griff.legen:
        final t = _tagBei(p);
        if (t != null && s.hand != null) _hoere(s.lege(t), t);
      case _Griff.stift when _reibt:
        _backe(_zug);
        _zug.clear();
      case _Griff.stift:
        if (_tagBei(p) case final t?) _hoere(s.tippe(t), t);
      case _:
        break;
    }
    _reibt = false;
  }

  @override
  void verwerfe() {
    if (_reibt) _backe(_zug);
    _zug.clear();
    _griff = _Griff.nichts;
    _reibt = false;
  }

  final _kratzt = Stopwatch();

  void _reibe(Offset q) {
    final von = _zug.last, neu = _spiel.reibe(von, q, hoch: _plan!.zelle.height / _plan!.zelle.width);
    _gerieben = true;
    _zug.add(q);
    if (_zug.length > 60) {
      _backe(_zug);
      _zug
        ..clear()
        ..add(q);
    }
    if ((q - von).distance > 0.03) _kratze();
    _entdecke(neu);
  }

  void _kratze() {
    if (_kratzt.isRunning && _kratzt.elapsedMilliseconds < 190) return;
    _kratzt
      ..reset()
      ..start();
    Klang.instanz.spiele('stift', laut: 0.45, tonhoehe: 0.82, streuung: 0.12, spuerbar: false);
  }

  void _entdecke(List<(Planding, Plantag)> neu) {
    for (final (was, t) in neu) {
      // Damit man alles ganz sieht, wird der Rest des Kästchens mit ein paar Zacken gefüllt.
      if (was != Planding.letzter && !_wartet.contains(t)) _wartet.add(t);
      _hoere(was, t);
    }
  }

  /// Legt einen Strich zu dem, was schon da ist.
  void _backe(List<Offset> zug) {
    if (zug.isEmpty) return;
    final n = _plan!.netz.inflate(0.4), alt = _maske, k = _maler!.dichteNetz;
    _maske = rastere(n.size * k, (c) {
      c.scale(k);
      if (alt != null) c.drawImageRect(alt, Offset.zero & Size(alt.width.toDouble(), alt.height.toDouble()), Offset.zero & n.size, Paint()..filterQuality = FilterQuality.medium);
      c.translate(-n.left, -n.top);
      _maler!.zug(c, zug);
    });
    alt?.dispose();
  }

  /// Wer nur mit der Tastatur spielt, hat den Zeiger gleich dort, wo es weitergeht.
  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  Offset get _weiter {
    final s = _spiel, p = _plan!;
    if (s.hand != null) return p.kasten(s.tage[s.tage.length ~/ 2]).center;
    for (var i = 0; i < s.funde.length; i++) {
      if (!s.funde[i].liegt) return p.ort(i);
    }
    return p.kasten(s.offen.firstOrNull ?? s.tage[s.tage.length ~/ 2]).center;
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);
  void _ton(int note, [int nach = 0, double laut = 0.34]) => Klang.instanz.taste(note, art: 'klavier', laut: laut, nach: Duration(milliseconds: nach));

  /// Jeder Stern bringt den nächsten Ton von „Morgen kommt der Weihnachtsmann“ mit. Auf Englisch ist es das Lied vom kleinen Stern.
  static const _lied = [60, 60, 67, 67, 69, 69, 67, 65, 65, 64, 64, 62, 62, 60];

  void _hoere(Planding? was, [Plantag? t]) {
    if (was == null) return;
    final l = L.of(context), s = _spiel, p = _plan!;
    switch (was) {
      case Planding.nimmt:
        Haptics.selection();
        _klinge('hand_tuch', 0.5, 1.1);
        melde(s.funde[s.hand!].text);
      case Planding.falsch:
        Haptics.light();
        _klinge('hand_kiste', 0.4, 0.9);
        melde(s.funde[s.hand!].falsch.isEmpty ? l.handgriff_wochenplan_falsch : s.funde[s.hand!].falsch);
      case Planding.liegt || Planding.alleliegen:
        final f = s.funde.lastWhere((f) => f.tag == t);
        _liegtSeit[f] = zeit.value;
        Haptics.medium();
        _klinge('zettel', 0.6);
        _klinge('hand_blatt', 0.3, 0.8, 160);
        _ton(64, 200);
        melde(was == Planding.alleliegen ? l.handgriff_wochenplan_reib : null);
        if (zeigerSichtbar) _zeiger = _weiter;
      case Planding.stern:
        Haptics.medium();
        _sternSeit[t!] = zeit.value;
        _ton(_lied[(s.sterne - 1) % _lied.length]);
        zeigeEffekt(p.kasten(t).center, funkeln: true);
        if (s.sterne == 1) melde(widget.szene.text('stern', l.handgriff_wochenplan_stern));
      case Planding.kritzel:
        Haptics.selection();
        _klinge('feder', 0.4, 1.4);
      case Planding.leer:
        Haptics.selection();
      case Planding.letzter:
        if (_liegtSeit.length < s.funde.length) _liegtSeit[s.funde.lastWhere((f) => f.tag == t)] = zeit.value;
        Haptics.medium();
        _ton(72, 260);
        melde(l.handgriff_wochenplan_letzter);
      case Planding.reibt:
        _gerieben = true;
        if (!_wartet.contains(t)) _wartet.add(t!);
      case Planding.offen:
        melde(l.handgriff_wochenplan_offen);
      case Planding.erst:
        melde(l.handgriff_wochenplan_erst);
      case Planding.vorbei || Planding.niemand || Planding.andere || Planding.besternt:
        Haptics.light();
        _klinge('tippen', 0.4, 0.7);
        melde(switch (was) {
          Planding.vorbei => l.handgriff_wochenplan_vorbei,
          Planding.niemand => l.handgriff_wochenplan_niemand,
          Planding.andere => l.handgriff_wochenplan_andere(t!.wer!),
          _ => widget.szene.text('stern', l.handgriff_wochenplan_stern),
        });
      case Planding.geschafft:
        ruheTasten();
        Haptics.heavy();
        _klinge('buntstift', 0.5, 0.9, 500);
        _klinge('erfolg', 0.45, 1, 700);
        melde(null);
      case Planding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    final s = _spiel, was = s.tipp();
    if (was == Planding.reibt) {
      // Gleich eine ganze Woche auf einmal.
      final y = s.offen.first.y;
      for (final t in s.offen.where((t) => t.y == y)) {
        _hoere(Planding.reibt, t);
      }
    } else if (was == Planding.letzter && s.glimmt == s.loesung && s.alleLiegen && _liegtSeit.length == s.funde.length) {
      melde(L.of(context).handgriff_wochenplan_letzter);
    } else {
      _hoere(was, was == Planding.nimmt ? null : s.gewaehlt ?? s.funde.lastWhere((f) => f.liegt).tag);
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    if (_wartet.isNotEmpty) {
      final z = WochenplanSpiel.zacken(_wartet.first), von = _bei.floor();
      _bei += dt * 30;
      for (var i = von; i <= math.min(_bei.floor(), z.length - 1); i++) {
        if (_zacken.length > i) continue;
        final a = _zacken.isEmpty ? z[i] : _zacken.last;
        _zacken.add(z[i]);
        _kratze();
        _entdecke(s.reibe(a, z[i], hoch: p.zelle.height / p.zelle.width));
      }
      if (_bei >= z.length) {
        // Sollten die Zacken einmal nicht reichen, reibt der Stift noch einmal quer darüber.
        final t = _wartet.first;
        if (!t.gerieben) _entdecke(s.reibe(Offset(t.x + 0.1, t.y + 0.5), Offset(t.x + 0.9, t.y + 0.5), hoch: p.zelle.height / p.zelle.width));
        _backe(_zacken);
        _zacken.clear();
        _wartet.removeAt(0);
        _bei = 0;
      }
    }
    s.schritt(dt, _hoere);
    final ziel = _zacken.isNotEmpty
        ? p.vomNetz(_zacken.last)
        : _reibt
        ? _zeiger
        : p.ruhe;
    final war = _stift ?? p.ruhe;
    _stift = Offset.lerp(war, ziel, 1 - math.exp(-dt * (_reibt || _zacken.isNotEmpty ? 34 : 7)))!;
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_wochenplan_hilfe)
        : s.hand != null
        ? s.funde[s.hand!].text
        : s.letzter
        ? l.handgriff_wochenplan_letzter
        : s.alleLiegen
        ? (_gerieben ? '' : l.handgriff_wochenplan_reib)
        : l.handgriff_wochenplan_hilfe;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_wochenplan_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Wochenbogen.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('wochenplan-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('wochenplan-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _WochenplanState z;

  static Rect _ganz(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, w = z._maler!, m = p.m, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(w.grund, _ganz(w.grund), Offset.zero & p.g, fein);

    // Was der Bleistift geschwärzt hat.
    final n = p.netz.inflate(0.4);
    if (z._maske != null || z._zug.isNotEmpty || z._zacken.isNotEmpty) {
      c
        ..saveLayer(n, Paint())
        ..clipRect(n);
      if (z._maske case final b?) c.drawImageRect(b, _ganz(b), n, fein);
      w
        ..zug(c, z._zug)
        ..zug(c, z._zacken);
      c
        ..drawImageRect(w.graphit, _ganz(w.graphit), n, Paint()..filterQuality = FilterQuality.medium..blendMode = BlendMode.srcIn)
        ..restore();
    }
    for (final MapEntry(key: tag, value: seit) in z._sternSeit.entries) {
      w.sternAn(c, tag, t - seit);
    }
    // Tage, die ausscheiden, einer nach dem anderen, vom Fund aus.
    for (final (i, tag) in s.tage.indexed) {
      var da = 0.0;
      for (final MapEntry(key: f, value: seit) in z._liegtSeit.entries) {
        final j = s.tage.indexOf(f.tag);
        if (f.davor ? i < j : i > j) da = math.max(da, ((t - seit - 0.3 - (i - j).abs() * 0.05) / 0.25).clamp(0.0, 1.0));
      }
      if (da > 0) w.weg(c, tag, da);
    }

    final puls = 0.5 + 0.5 * math.sin(t * 4.4), hand = s.hand;
    void rahmen(Plantag tag, double a) => c.drawRRect(
      RRect.fromRectAndRadius(p.kasten(tag).inflate(0.2), Radius.circular(0.8 * m)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7 * m
        ..color = Wochenmaler.gold.withValues(alpha: a),
    );
    if (s.glimmt case final g?) rahmen(g, 0.55 + 0.45 * puls);

    // Im Haufen: Was noch steckt, wackelt ein wenig, solange man es nicht hat.
    final gross = p.gross, zieht = z.gedrueckt && z._griff == _Griff.fund && hand != null && (z._zeiger - z._anfang).distance > 1.2;
    for (final i in p.schichten) {
      final o = p.ort(i);
      if (i < 0) {
        final da = s.geschafft ? Curves.easeInOutCubic.transform((s.seit / 0.7).clamp(0.0, 1.0)) : 0.0;
        if (da < 1) w.schild(c, w.mittename, o + Offset(0, gross * 0.5 + 0.6 * m));
        if (da == 0) w.ding(c, i, o, gross, dreh: -0.12);
        continue;
      }
      final f = s.funde[i];
      if (f.liegt || (zieht && hand == i)) continue;
      final dran = hand == i;
      if (dran || !z._begonnen) c.drawCircle(o, gross * 0.62, Paint()..color = Wochenmaler.gold.withValues(alpha: dran ? 0.5 : 0.16 + 0.2 * puls));
      w
        ..ding(c, i, o + Offset(0, dran ? -0.8 * m : 0), gross * (dran ? 1.08 : 1), dreh: 0.1 * (i.isEven ? 1 : -1) + (z._begonnen ? 0 : 0.05 * math.sin(t * 3 + i * 2)))
        ..schild(c, f.name, o + Offset(0, gross * 0.5 + 0.6 * m), dunkel: dran);
    }

    // Was schon auf seinem Tag liegt. Es rutscht zur Seite, damit man die Zahl noch lesen kann.
    for (final MapEntry(key: f, value: seit) in z._liegtSeit.entries) {
      final k = p.kasten(f.tag), da = Curves.easeOutBack.transform(((t - seit) / 0.35).clamp(0.0, 1.0));
      w.ding(c, s.funde.indexOf(f), k.center + Offset(k.width * 0.12, k.height * 0.1), k.shortestSide * (1.5 - 0.45 * da), dreh: 0.2 * (1 - da));
    }

    if (s.gewaehlt case final g?) {
      final k = p.kasten(g), da = Curves.easeInOutCubic.transform((s.seit / 0.7).clamp(0.0, 1.0)), o = Offset.lerp(p.ort(-1), k.center + Offset(k.width * 0.16, k.height * 0.04), da)! - Offset(0, math.sin(da * math.pi) * 9 * m);
      w
        ..kringel(c, g, ((s.seit - 0.55) / 0.6).clamp(0.0, 1.0))
        ..ding(c, -1, o, gross + (k.shortestSide * 0.86 - gross) * da, dreh: -0.12 + da * 6.28);
    }

    _stift(c, w, p);

    // Unterm Finger sieht man nichts: Der Tag steht deshalb groß darüber.
    if (hand != null && z.gedrueckt && (zieht || z._griff == _Griff.legen)) {
      final tag = z._tagBei(z._zeiger);
      if (tag != null) rahmen(tag, 1);
      w.ding(c, hand, z._zeiger, gross, dreh: 0.08 * math.sin(t * 5));
      if (tag != null) {
        final o = Offset(z._zeiger.dx.clamp(8 * m, p.g.width - 8 * m), math.max(4 * m, z._zeiger.dy - gross * 0.6 - 4.2 * m)), r = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 13 * m, height: 5.4 * m), Radius.circular(2.7 * m));
        c
          ..drawRRect(r.shift(Offset(0.2, 0.5) * m), Paint()..color = const Color(0x66100804))
          ..drawRRect(r, Paint()..color = const Color(0xFFFBF4E2));
        maleText(c, '${w.worte.tage[tag.x]} ${tag.zahl}', o, 3.2 * m, Wochenmaler.tinte, dick: FontWeight.w800);
      }
    } else if (hand != null && z.zeigerSichtbar) {
      w.ding(c, hand, z._zeiger, gross * 0.8);
    }

    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  void _stift(Canvas c, Wochenmaler w, Wochenbogen p) {
    final o = z._stift ?? p.ruhe, m = p.m, fern = ((o - p.ruhe).distance / (8 * m)).clamp(0.0, 1.0);
    // In Ruhe liegt er waagerecht in der Kopfzeile, die Spitze links. In der Hand steht die Spitze genau dort, wo er reibt.
    final winkel = math.pi + (2.42 - math.pi) * fern, lang = 15 * m, spitze = o - Offset(4.6 * m, 0) * (1 - fern), ende = spitze - Offset.fromDirection(winkel, 12.4 * m), nagel = Offset(p.blatt.right - 1.6 * m, p.blatt.top + 1.5 * m);
    c
      ..drawPath(
        Path()
          ..moveTo(nagel.dx, nagel.dy)
          ..quadraticBezierTo((nagel.dx + ende.dx) / 2 + 2 * m, math.max(nagel.dy, ende.dy) + 5 * m * (1 - 0.6 * fern), ende.dx, ende.dy),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.32 * m
          ..color = const Color(0xFFB08A5A),
      )
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..rotate(winkel)
      ..drawImageRect(w.stift, _ganz(w.stift), Rect.fromCenter(center: Offset(-6.2 * m, 0), width: lang * 1.1, height: lang * 0.25), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
