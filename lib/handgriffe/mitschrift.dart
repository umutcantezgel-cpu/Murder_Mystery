import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mitschrift.dart';
import 'handgriff.dart';
import 'mitschrift_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Mit dem Bleistift mitschreiben, solange etwas zu hören ist, und die Zettel vergleichen ([MitschriftSpiel]).
class Mitschreiben extends StatefulWidget {
  const Mitschreiben({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Mitschreiben> createState() => _MitschreibenState();
}

class _MitschreibenState extends HandgriffZustand<Mitschreiben> {
  late final _spiel = MitschriftSpiel(widget.szene);

  /// Für Tests.
  MitschriftSpiel get spiel => _spiel;
  Mitschriftplan get plan => _plan!;

  Mitschriftplan? _plan;
  Mitschriftmaler? _maler;
  Size? _groesse;
  Locale? _sprache;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _kreist = false, _versucht = false;

  /// Wie weit der Stift angehoben ist, wie laut es drüben gerade aussieht, und wie weit jemand schon aufgestanden ist.
  double _hoch = 1, _laut = 0, _steht = 0, _gestern = 0, _zuLang = 0, _kratzt = 0;

  /// Wo man gerade einen Kringel zieht.
  final _zug = <Offset>[];
  Offset? _stift;
  String _zeile = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _ruhe();
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    final sprache = Localizations.localeOf(context);
    if (_groesse == pixel && _sprache == sprache) return;
    _groesse = pixel;
    _sprache = sprache;
    final p = _plan = Mitschriftplan(frei, flaeche, _spiel);
    _maler?.dispose();
    _maler = Mitschriftmaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), heute: _spiel.vorlage.name.isEmpty ? L.of(context).handgriff_mitschrift_deiner : _spiel.vorlage.name);
    _stift = null;
    if (!_begonnen) _zeiger = _weiter;
  }

  bool get _schreibt => _spiel.phase == Mitphase.bereit || _spiel.phase == Mitphase.hoert;

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel;
    if (s.geschafft) return;
    if (_schreibt) {
      _hoere(s.druecke());
      return;
    }
    _kreist = true;
    _zug
      ..clear()
      ..add(p);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt || !_kreist) return;
    if ((p - _zug.last).distance > 0.4) {
      _zug.add(p);
      _kratze(0.25);
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    if (_schreibt) _spiel.lasse();
    if (!_kreist) return;
    _kreist = false;
    // Ein Tipp gilt dort, wo er ist, ein Kringel für das, was er umschließt.
    final r = _zug.fold(Rect.fromPoints(p, p), (r, q) => r.expandToInclude(Rect.fromPoints(q, q))), o = r.longestSide < 3 ? p : r.center;
    _zug.clear();
    for (var i = -1; i < _spiel.blaetter.length; i++) {
      if (_plan!.blatt(i).inflate(0.6).contains(o)) return _hoere(_spiel.kreise(i, _plan!.t(i, o.dx)));
    }
  }

  @override
  void verwerfe() {
    _kreist = false;
    _zug.clear();
    if (_schreibt) _spiel.lasse();
  }

  /// Wer nur mit der Tastatur spielt, hat den Zeiger gleich dort, wo es weitergeht.
  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  Offset get _weiter => _plan!.eigen.center;

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _kratze(double laut) {
    if (_kratzt > 0) return;
    _kratzt = 0.2;
    Klang.instanz.spiele('stift', laut: laut, tonhoehe: 0.95, streuung: 0.12, spuerbar: false);
  }

  void _ruhe() {
    if (_spiel.vorlage.klang.startsWith('quelle_')) Klang.instanz.dauertoene();
    Klang.instanz.einmalStopp();
  }

  void _toene(String klang, double laut) {
    if (klang.isEmpty) return;
    klang.startsWith('quelle_') ? Klang.instanz.dauertoene({klang: (laut: laut, tonhoehe: 1)}) : Klang.instanz.einmal(klang, laut: laut);
  }

  void _sag(String t) => melde(t.isEmpty ? null : t, wer: t.isEmpty ? null : widget.szene.text('wer'));

  void _hoere(Mitding? was) {
    if (was == null) return;
    final l = L.of(context), s = _spiel, sz = widget.szene;
    switch (was) {
      case Mitding.los:
        Haptics.light();
        _zeile = '';
        _versucht = true;
        _zuLang = 0;
        melde(null);
        _toene(s.vorlage.klang, 0.8);
      case Mitding.laut:
        _zuLang = 0;
        Haptics.selection();
        Klang.instanz.einmalStopp();
        _toene(s.vorlage.klang, 0.8);
      case Mitding.still:
        _zuLang = 0;
        _ruhe();
        _toene(sz.text('pausenklang'), 0.35);
      case Mitding.zeichen:
        Haptics.selection();
        _klinge('buntstift', 0.3, 1.2);
      case Mitding.zuviel || Mitding.luecke:
        _ruhe();
        Haptics.light();
        _klinge('zettel', 0.5, 0.9);
        _zeile = was == Mitding.zuviel ? l.handgriff_mitschrift_zuviel : l.handgriff_mitschrift_luecke;
        melde(null);
      case Mitding.gelungen:
        _ruhe();
        Haptics.medium();
        _klinge('zettel', 0.6);
        _klinge('hand_blatt', 0.4, 0.9, 260);
        final dann = sz.text('dann');
        if (dann.isNotEmpty) _sag(dann);
        for (final b in s.blaetter) {
          if (b.klang.isNotEmpty) _toene(b.klang, 0.5);
        }
      case Mitding.sucht:
        Klang.instanz.einmalStopp();
        _sag(sz.text('frage', l.handgriff_mitschrift_frage));
      case Mitding.gefunden || Mitding.geschafft:
        final z = s.ziele.firstWhere((z) => z.gefunden == 0);
        Haptics.medium();
        Klang.instanz.einmalStopp();
        _klinge('buntstift', 0.55, 0.9);
        Klang.instanz.taste(s.geschafft ? 76 : 69, art: 'klavier', laut: 0.3, nach: const Duration(milliseconds: 380));
        if (s.geschafft) {
          ruheTasten();
          _klinge('erfolg', 0.45, 1, 700);
        }
        _sag(z.text);
      case Mitding.schon:
        Haptics.selection();
      case Mitding.falsch:
        Haptics.light();
        _klinge('regung_taste', 0.4, 0.7);
        _sag(sz.text('falsch', l.handgriff_mitschrift_falsch));
      case Mitding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    _hoere(_spiel.tipp());
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    double zu(double a, double b, double v) => a + (b - a) * (1 - math.exp(-dt * v));
    _kratzt = math.max(0, _kratzt - dt);
    s.schritt(dt, _hoere);
    final j = s.jetzt, unten = s.vonSelbst ? (j?.laut ?? false) : s.stift;
    if (s.phase == Mitphase.hoert) {
      if (unten) _kratze(0.16);
      // Wer in der Stille weiterschreibt, wird einmal darauf hingewiesen.
      if (j != null && !j.laut && s.stift && !s.vonSelbst) {
        final war = _zuLang;
        _zuLang += dt;
        if (war < 0.55 && _zuLang >= 0.55) melde(L.of(context).handgriff_mitschrift_heb);
      }
    }
    _hoch = zu(_hoch, _schreibt && unten || _kreist ? 0 : 1, 18);
    // Drüben sieht man, was man hört: heute, und danach noch einmal gestern.
    final gestern = s.phase == Mitphase.zeigt ? s.blaetter.where((b) => b.klang.isNotEmpty).firstOrNull : null;
    final soll = j != null && j.laut
        ? MitschriftSpiel.lautstaerke(s.vorlage.klang, s.zeit - j.von, 3)
        : gestern != null
        ? MitschriftSpiel.lautstaerke(gestern.klang, s.seit, 3)
        : 0.0;
    _laut = zu(_laut, soll, 20);
    _gestern = zu(_gestern, gestern != null ? 1 : 0, 4);
    _steht = zu(_steht, j != null && !j.laut ? 1 : 0, 5);
    final ziel = _kreist
        ? _zeiger
        : _schreibt
        ? _maler!.punkt(-1, s.phase == Mitphase.bereit ? 0 : s.zeit)
        : p.hoch
        ? Offset(p.eigen.right - 12, p.eigen.top + 0.8)
        : Offset(p.eigen.right - 5, p.eigen.bottom - 1);
    _stift = _stift == null || s.phase == Mitphase.hoert ? ziel : Offset.lerp(_stift, ziel, 1 - math.exp(-dt * (_kreist ? 40 : 8)));
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = switch (s.phase) {
      Mitphase.bereit => _versucht ? _zeile : widget.szene.text('anfang', l.handgriff_mitschrift_hilfe),
      Mitphase.sucht => widget.szene.text('frage', l.handgriff_mitschrift_frage),
      _ => '',
    };
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_mitschrift_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      meldungUnten: g.height > g.width * 0.9 ? null : Mitschriftplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('mitschrift-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('mitschrift-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _MitschreibenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Mitschriftmaler.bild(c, m.grund, Offset.zero & p.g);
    c
      ..save()
      ..clipRect(p.szene);
    m.quelle(c, t, z._laut, z._steht);
    // Was gestern war, sieht man nur im Halbdunkel.
    if (z._gestern > 0.01) c.drawRect(p.szene, Paint()..color = Color.fromRGBO(16, 13, 30, 0.62 * z._gestern));
    c.restore();
    Mitschriftmaler.bild(c, m.vorn, p.szene);

    final zeigt = !z._schreibt, da = zeigt ? (s.geschafft ? 9.0 : s.seit) : 0.0;
    void blatt(int nr) {
      final b = p.blatt(nr), rein = nr < 0 ? 0.0 : 1 - Curves.easeOutCubic.transform(((da - 0.12 * nr) / 0.5).clamp(0.0, 1.0));
      if (rein >= 1) return;
      c
        ..save()
        ..translate(rein * p.g.width * 0.9, rein * 3);
      Mitschriftmaler.bild(c, m.zettel[nr + 1], Rect.fromLTWH(b.left - 1, b.top - 1, b.width + 2, b.height + 2));
      final v = nr < 0 ? s.vorlage : s.blaetter[nr];
      if (nr < 0) m.schrift(c, -1, s.striche);
      for (final (i, x) in v.zeichen.indexed) {
        final alt = nr < 0 ? (zeigt ? 9.0 : (s.phase == Mitphase.hoert ? (s.zeit - x) / 0.3 : 0.0)) : 9.0;
        // Beim Vorspielen leuchtet jeder Mond auf, wenn sein Wort kommt.
        final hell = nr >= 0 && s.phase == Mitphase.zeigt ? math.max(0.0, 1 - (s.seit - x).abs() / 0.3) : 0.0;
        m.mond(c, nr, i, x, alt, hell: hell);
      }
      c.restore();
    }

    blatt(-1);
    for (var i = 0; i < s.blaetter.length; i++) {
      blatt(i);
    }
    if (s.phase == Mitphase.hoert) {
      // Wo man gerade ist.
      final x = p.x(-1, s.zeit), b = p.eigen;
      c.drawLine(Offset(x, b.top + 0.6), Offset(x, b.bottom - 0.5), Paint()
        ..strokeWidth = 0.16
        ..color = const Color(0x55D2662F));
    }
    if (s.glimmt && s.offen.isNotEmpty && s.phase == Mitphase.sucht) m.kringel(c, m.umkreis(s.offen.first), 9, eckig: s.offen.first.von == null, farbe: Color.fromRGBO(255, 196, 107, 0.35 + 0.5 * puls));
    for (final x in s.ziele) {
      if (x.gefunden != null) m.kringel(c, m.umkreis(x), x.gefunden!, eckig: x.von == null);
    }
    if (z._zug.length > 1) {
      final w = Path()..addPolygon(z._zug, false);
      c.drawPath(w, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.42
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Mitschriftmaler.kreide);
    }
    // Die zweite Hand malt die Monde. Sie kommt, kurz bevor das Wort fällt.
    if (s.phase == Mitphase.hoert) {
      for (final (i, x) in s.vorlage.zeichen.indexed) {
        final d = s.zeit - x;
        if (d < -1.1 || d > 1) continue;
        final weg = d < 0 ? Curves.easeInOut.transform(math.min(1, (-d - 0.1).clamp(0.0, 1.0))) : Curves.easeInOut.transform(((d - 0.35) / 0.65).clamp(0.0, 1.0)), o = m.zeichenort(-1, i, x);
        m.stift(c, o + Offset(26 * weg, -9 * weg) + (d > 0 && d < 0.35 ? Offset.fromDirection(d * 18, 0.7) : Offset.zero), math.min(1, weg * 2), blauer: true);
      }
    }
    if (z._stift case final o? when !s.geschafft || z._hoch < 0.9) m.stift(c, o + Offset(0, z._schreibt && s.phase == Mitphase.bereit ? -0.4 * puls : 0), z._hoch);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
