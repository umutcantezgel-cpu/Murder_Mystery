import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/palette.dart' show parseHex;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/laufweg.dart';
import 'handgriff.dart';
import 'laufweg_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Mit dem Schuh in der Hand einen Weg nachklopfen, bis er klingt wie der, den jemand gehört hat ([LaufwegSpiel]).
class Laufweg extends StatefulWidget {
  const Laufweg({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Laufweg> createState() => _LaufwegState();
}

class _LaufwegState extends HandgriffZustand<Laufweg> {
  late final _spiel = LaufwegSpiel(widget.szene);

  /// Für Tests.
  LaufwegSpiel get spiel => _spiel;
  Laufplan get plan => _plan!;

  Laufplan? _plan;
  Laufmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;

  /// Wohin der Schuh will. Er geht nicht schneller, als man die Schritte auseinanderhalten kann.
  Feld? _will;
  double _takt = 0;
  bool _begonnen = false, _gehoert = false, _zieht = false, _ende = false;

  /// Welcher Streifen gerade klingt, und bei welchem Schritt er ist.
  String _spielt = '';
  bool _vomTelefon = false;
  double _bei = -1;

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
    final p = _plan = Laufplan(frei, flaeche, _spiel), look = widget.leute?.call(widget.szene.text('person'))?.look ?? const LookDef();
    _maler?.dispose();
    _maler = Laufmaler(p, dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), haar: parseHex(look.hair) ?? const Color(0xFF6B4A30), haut: parseHex(look.skin) ?? const Color(0xFFE8C4A8), kleid: parseHex(look.coat) ?? const Color(0xFF7E7ABB));
    if (!_begonnen) _zeiger = p.mitte(_spiel.tueren.first.feld);
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    _zieht = false;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel, plan = _plan!;
    if (plan.gehoert.contains(p)) return _spiele(s.gehoert, telefon: true);
    if (s.geschafft || s.geht) return;
    if (plan.eigen.contains(p)) return _eigenes.isEmpty ? null : _spiele(_eigenes, telefon: false);
    final t = plan.tuerBei(p), f = t?.feld ?? plan.treffer(p);
    if (f == null) return;
    _zieht = true;
    if (t != null && (!s.unterwegs || !s.amZiel)) {
      if (s.hier == t.feld && s.unterwegs) return;
      _will = null;
      _takt = 0.12;
      return _hoere(s.beginne(t));
    }
    if (!s.unterwegs) return melde(L.of(context).handgriff_laufweg_tuer);
    _setze(f);
  }

  String get _eigenes => LaufwegSpiel.hoerbar(_spiel.klang);

  void _setze(Feld? f) {
    if (f == _spiel.hier) f = null;
    // Eine Tür, an der man nur vorbeikommt, ist noch kein Ziel.
    _will = f;
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt || !_zieht || !_spiel.unterwegs || _spiel.geht) return;
    lebe();
    final f = _plan!.treffer(p);
    if (f != null) _setze(f);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    // Wer nur tippt, lässt den Schuh allein hingehen.
    if (!kurz && _zieht && _will != null && _plan!.treffer(p) != _will) _will = null;
    _zieht = false;
  }

  @override
  void verwerfe() {
    _will = null;
    _zieht = false;
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _boden(String a, {double laut = 1, int nr = 0}) {
    final h = nr.isEven ? 1.0 : 0.94;
    final (String, double, double)? n = switch (a) {
      'p' => ('schritt_holz', 0.8, 1.1),
      't' => ('schritt_teppich', 0.7, 0.9),
      's' => ('schritt_stein', 0.8, 1.15),
      'd' => ('diele', 0.7, 0.9),
      'w' => ('hand_platsch', 0.5, 1.2),
      'g' => ('hand_eisen', 0.5, 1.3),
      'k' => ('ding_kiste', 0.8, 0.8),
      'u' => ('schritt_nass', 0.9, 1),
      _ => null,
    };
    if (n != null) _klinge(n.$1, n.$2 * laut, n.$3 * h);
  }

  void _spiele(String k, {required bool telefon}) {
    _spielt = k;
    _vomTelefon = telefon;
    _bei = -0.6;
    if (telefon) _gehoert = true;
    Haptics.selection();
    _klinge('rasten', 0.3, telefon ? 0.9 : 1.2);
    setState(() {});
  }

  void _hoere(Laufklang was) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Laufklang.start:
        _spielt = '';
        Haptics.selection();
        _klinge('regung_fuss', 0.3, 1.1);
      case Laufklang.schritt || Laufklang.ziel:
        final a = s.klangAuf(s.hier!);
        a == '.' ? Haptics.selection() : Haptics.light();
        _boden(a, nr: s.hin.length + s.heim.length);
        if (was == Laufklang.ziel) {
          _klinge('gang_absatz', 0.25, 0.9, 330);
          if (!s.geht && !_kehrt) melde(l.handgriff_laufweg_kehrt);
          _kehrt = true;
        }
      case Laufklang.zurueck:
        Haptics.selection();
        _klinge('regung_stoff', 0.14, 1.3);
      case Laufklang.erstziel:
        _will = null;
        melde(l.handgriff_laufweg_erst);
      case Laufklang.imweg:
        _will = null;
        Haptics.light();
        _klinge('hand_kiste', 0.24, 1.2);
      case Laufklang.passt:
        Haptics.medium();
        _spiele(_eigenes, telefon: false);
        Klang.instanz.taste(67, art: 'klavier', laut: 0.34, nach: const Duration(milliseconds: 400));
        final w = _bemerkung(), f = widget.szene.text('fehlt', l.handgriff_laufweg_fehlt(s.offen!.name));
        melde(w == null ? f : '$w $f');
      case Laufklang.richtig:
        ruheTasten();
        Haptics.medium();
        _klinge('erfolg', 0.4, 1, 300);
        melde(_bemerkung() ?? l.handgriff_laufweg_gut);
      case Laufklang.falsch:
        Haptics.light();
        _klinge('regung_fuss', 0.3, 0.8);
        final k = _eigenes.split('|');
        melde(_bemerkung() ?? l.handgriff_laufweg_anders(LaufwegSpiel.schritte(k.first), LaufwegSpiel.schritte(k.last)));
      case Laufklang.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  bool _kehrt = false;

  /// Was man zu genau diesem Weg denkt, wenn das Kapitel etwas dazu sagt.
  String? _bemerkung() {
    final s = _spiel, von = s.tuer(s.hin.first)?.nr, nach = s.tuer(s.hier!)?.nr;
    for (final w in widget.szene.liste('wege')) {
      if (w.ganz('von') == von && w.ganz('nach') == nach && (w.text('klang').isEmpty || w.text('klang') == _eigenes)) return w.text('text');
    }
    return null;
  }

  void _tipp() {
    final l = L.of(context), s = _spiel;
    _begonnen = true;
    _will = null;
    s.tipp();
    if (!s.geht) melde(s.offen != null || s.hilfe == 1 ? l.handgriff_laufweg_tippvon : l.handgriff_laufweg_tippnach);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, zu = s.fertig;
    if (_spielt.isNotEmpty) {
      final war = _bei.floor();
      _bei += dt * 2.9 * (_bei >= 0 && _bei < _spielt.length && _spielt[_bei.floor()] == '|' ? 0.55 : 1);
      final i = _bei.floor();
      if (i != war && i >= 0) {
        if (i >= _spielt.length) {
          _spielt = '';
          _bei = -1;
        } else {
          _boden(_spielt[i], laut: _vomTelefon ? 0.75 : 0.9, nr: i);
        }
      }
    }
    s.schritt(dt, _hoere);
    _takt -= dt;
    if (_will != null && _takt <= 0 && s.unterwegs && !s.geht) {
      final n = s.naechstes(_will!);
      if (n == null) {
        _will = null;
      } else {
        final was = s.geh(n);
        _takt = was == Laufklang.ziel ? 0.55 : 0.15;
        // Am Ziel bleibt man stehen, dann erst geht es weiter.
        if (was == Laufklang.ziel) _will = null;
        was == null ? _will = null : _hoere(was);
        if (_will == s.hier) _will = null;
      }
    }
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_laufweg_hilfe)
        : s.probiert.isEmpty && !s.unterwegs
        ? (_gehoert ? l.handgriff_laufweg_tuer : l.handgriff_laufweg_hilfe)
        : '';
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_laufweg_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Laufplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('laufweg-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('laufweg-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _LaufwegState z;

  static double _richtung(Feld a, Feld b) => math.atan2(b.$1 - a.$1 + 0.0, a.$2 - b.$2 + 0.0);

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    for (final d in s.winkt) {
      m
        ..leuchten(c, p.tuerschild(d), t)
        ..leuchten(c, p.flaeche(d.feld), t);
    }
    m.ziel(c, t, da: s.amZiel);
    final weg = [...s.hin, ...s.heim.skip(1)], n = s.hin.length;
    for (var i = 0; i < weg.length; i++) {
      final heim = i >= n, w = i + 1 < weg.length ? _richtung(weg[i], weg[i + 1]) : (i > 0 ? _richtung(weg[i - 1], weg[i]) : (p.oben(s.tuer(weg[i])!) ? math.pi : 0.0));
      m.abdruck(c, weg[i], w, i, heim: heim, da: i == weg.length - 1 ? math.min(1, s.seit / 0.14) : 1, blass: s.verklungen);
    }
    if (s.hier case final h? when !s.verklungen) {
      // Der Schuh kommt mit dem Absatz zuerst auf.
      final da = weg.length > 1 ? weg[weg.length - 2] : h, um = Curves.easeOut.transform(math.min(1, s.seit / 0.14)), o = Offset.lerp(p.mitte(da), p.mitte(h), um)!;
      final kehrt = s.heim.length == 1, w = weg.length > 1 ? _richtung(da, h) : (p.oben(s.tuer(h)!) ? math.pi : 0.0);
      final hoch = s.geschafft ? 0.0 : (s.seit < 0.14 ? math.sin(um * math.pi) : (s.seit < 0.3 ? 0.0 : math.min(1.0, (s.seit - 0.3) * 4) * (0.5 + 0.08 * math.sin(t * 3))));
      m.schuh(c, o, w + (kehrt ? math.pi * Curves.easeInOut.transform(((s.seit - 0.25) / 0.35).clamp(0, 1)) : 0), hoch);
    }
    String zahl(String k) => k.split('|').map(LaufwegSpiel.schritte).join(' + ');
    final eigen = z._eigenes, laengste = math.max(s.gehoert.length, eigen.length), auf = s.verklungen || s.geschafft, passt = s.passt != null;
    m
      ..streifen(c, p.gehoert, s.gehoert, telefon: true, laengste: laengste, zahl: auf || passt ? zahl(s.gehoert) : '', laeuft: z._spielt.isNotEmpty && z._vomTelefon ? z._bei : -1, gut: passt)
      ..streifen(c, p.eigen, eigen, telefon: false, laengste: laengste, zahl: auf && eigen.isNotEmpty ? zahl(eigen) : '', laeuft: z._spielt.isNotEmpty && !z._vomTelefon ? z._bei : -1, gut: auf && eigen == s.gehoert, leer: eigen.isEmpty || !auf, puls: auf ? 0 : math.max(0, 1 - s.seit / 0.2));
    if (!z._gehoert && !s.unterwegs && s.probiert.isEmpty) maleTippRing(c, p.knopf(p.gehoert).center, t, r: p.gehoert.height * 0.46);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler oldDelegate) => true;
}
