import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mime.dart';
import 'bild/zuzweit.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';
import 'zuzweit_spiel.dart';

/// Ein Fest voller Leute, die sich nicht trauen: ansprechen, hinüberführen, zusammenbringen ([ZuzweitSpiel]).
class Zuzweit extends StatefulWidget {
  const Zuzweit({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Zuzweit> createState() => _ZuzweitState();
}

class _ZuzweitState extends HandgriffZustand<Zuzweit> {
  late final _spiel = ZuzweitSpiel(widget.szene);

  /// Für Tests.
  ZuzweitSpiel get spiel => _spiel;
  Festplan get plan => _plan!;

  Festplan? _plan;
  Festmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _ende = false;
  int? _fuehrt;
  final _ort = <int, Offset>{};
  late final _seitWann = List.filled(_spiel.gaeste.length, 0.0), _schild = List.filled(_spiel.gaeste.length, 0.0), _licht = List.filled(_spiel.gaeste.length, 0.0);
  double _kipp = 0, _kette = 0;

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

  LookDef _look(Festgast g) => g.aussehen == null ? widget.leute?.call(g.id)?.look ?? const LookDef() : LookDef.fromJson(g.aussehen!);

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Festplan(frei, flaeche, _spiel.gaeste.length);
    _maler?.dispose();
    _maler = Festmaler(p, _spiel, _look, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    _ort.clear();
    if (erst) _zeiger = _weiter;
  }

  Offset get _weiter => Offset(_plan!.bild.center.dx, _plan!.bild.top + 2);

  int? _gastBei(Offset p, {int? ausser}) {
    for (final g in [..._spiel.gaeste]..sort((a, b) => b.platz.compareTo(a.platz))) {
      if (g.nr != ausser && _plan!.feld(g.platz).contains(p)) return g.nr;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    if (_spiel.lage != Festlage.frei || _spiel.geschafft) return;
    if (_gastBei(p) case final i?) {
      Haptics.selection();
      setState(() => _fuehrt = i);
    }
  }

  @override
  void bewege(Offset p) {
    _kipp += (p.dx - _zeiger.dx) * 0.05;
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final f = _fuehrt;
    if (f == null) return;
    setState(() => _fuehrt = null);
    if (kurz) return _spiel.sprich(f, _hoere);
    if (_gastBei(p, ausser: f) case final i? when !_spiel.gaeste[f].zuZweit) _spiel.fuehre(f, i, _hoere);
  }

  @override
  void verwerfe() => _fuehrt = null;

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Festsagt was, {required Festgast gast, required Festgast mit}) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Festsagt.sagt:
        _klinge('regung_stoff', 0.3, 0.9 + 0.05 * (gast.nr % 5));
        melde(gast.text);
      case Festsagt.redet:
        ruheTasten();
        Haptics.light();
        _klinge('regung_stoff', 0.35);
        _klinge('eigen_raeusper', 0.4, 0.9 + 0.06 * (gast.nr % 4), 600);
        melde(l.handgriff_zuzweit_redet);
      case Festsagt.lacht:
        Haptics.medium();
        _klinge('eigen_kicher', 0.45);
        for (final (i, t) in const [0, 4, 7, 11, 12].indexed) {
          Klang.instanz.taste(57 + s.paare * 2 + t, art: 'spieluhr', laut: 0.2, nach: Duration(milliseconds: 90 * i));
        }
        zeigeEffekt(_mitte(gast.platz), funkeln: true);
        melde(gast.gut.isEmpty ? l.handgriff_zuzweit_gut : gast.gut);
      case Festsagt.peinlich:
        Haptics.light();
        _klinge('regung_stuhl', 0.3);
        final eigene = widget.szene.worte('daneben');
        melde(gast.falsch.isNotEmpty ? gast.falsch : (eigene.isNotEmpty ? eigene[(s.irrtum - 1) % eigene.length] : [l.handgriff_zuzweit_falsch1, l.handgriff_zuzweit_falsch2, l.handgriff_zuzweit_falsch3][(s.irrtum - 1) % 3]));
      case Festsagt.geschafft:
        melde(null);
        _klinge('bunt_applaus', 0.35);
    }
    setState(() {});
  }

  void _tipp() {
    _fuehrt = null;
    final s = _spiel;
    s.tipp(_hoere);
    if (s.zeigt != null) melde(L.of(context).handgriff_zuzweit_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  Offset _mitte(int platz) => (_plan!.ort(platz) + _plan!.ort(platz ^ 1)) / 2 + Offset(0, _plan!.breite * 0.5);

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.paare);
    s.schritt(dt, _hoere);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    _kipp = zu(_kipp, 0, 7).clamp(-0.4, 0.4);
    _kette = zu(_kette, s.paare / math.max(1, s.gaeste.length ~/ 2), 2.4);
    for (final g in s.gaeste) {
      final i = g.nr, traegt = _fuehrt == i && gezogen && gedrueckt && !g.zuZweit, ziel = traegt ? _zeiger - Offset(0, p.breite * 0.55 + (finger ? 4 : 0)) : p.ort(g.platz), alt = _ort[i] ?? ziel;
      _ort[i] = Offset(zu(alt.dx, ziel.dx, traegt ? 24 : 5.5), zu(alt.dy, ziel.dy, traegt ? 24 : 5.5));
      if (g.bekannt) {
        _seitWann[i] += dt;
        _schild[i] = math.min(1, _schild[i] + dt * 4);
      }
      if (g.zuZweit) _licht[i] = math.min(1, _licht[i] + dt * 1.6);
    }
    if (vorher != (s.fertig, s.lage, s.paare)) setState(() {});
    return true;
  }

  /// Wie jemand gerade dasteht.
  Haltung _haltung(Festgast g, Mime m, double t) {
    final s = _spiel, i = g.nr, zeit = t + i * 0.83, r = ruhe(m, zeit), hin = g.platz.isEven ? 1.0 : -1.0;
    if (_fuehrt == i && gezogen && gedrueckt && !g.zuZweit) {
      return Haltung(a: Offset(20, 58 + 2 * math.sin(t * 9)), b: Offset(80, 58 - 2 * math.sin(t * 9)))
        ..ha = Hand.offen.mit(w: -0.5)
        ..hb = Hand.offen.mit(w: 0.5, d: -1)
        ..ea = const Offset(0.9, 0.5)
        ..eb = const Offset(0.9, 0.5)
        ..miene = 'staunt';
    }
    if (s.a == i || s.b == i) {
      switch (s.lage) {
        case Festlage.redet:
          return r
            ..kopf = 0.05 * hin
            ..kopfweg = Offset(1.4 * hin * math.sin(t * 2.4).abs(), 0)
            ..miene = s.seit > 0.7 ? 'schief' : 'ruhig';
        case Festlage.lacht:
          return r
            ..weg = Offset(1.6 * hin, -3.6 * math.sin(s.seit * 7).abs() * math.exp(-s.seit * 0.9))
            ..mund = 0.5 + 0.5 * math.sin(s.seit * 16)
            ..kopf = 0.07 * hin
            ..miene = 'froh';
        case Festlage.peinlich:
          final x = math.min(1.0, s.seit * 2.5);
          return r
            ..weg = Offset(-3 * hin * x, 0)
            ..kopf = -0.09 * hin * x
            ..miene = s.a == i ? 'hoch' : 'schief';
        case Festlage.frei:
          break;
      }
    }
    if (g.zuZweit) {
      // Zwei, die sich gefunden haben, wiegen sich im selben Takt.
      final w = math.sin(t * 2.2 + (g.platz ~/ 2));
      return r
        ..weg = Offset(1.4 * w + 1.4 * hin, 0.8 * w.abs())
        ..kopf = 0.05 * hin + 0.03 * w
        ..mund = math.max(0, 0.7 * math.sin(t * 5 + i * 2))
        ..miene = 'froh';
    }
    if (!g.bekannt) return r;
    final dauer = gestendauer(g.geste), u = _seitWann[i] % (dauer + 1.3);
    if (u > dauer + 0.35) return r;
    // Im Gedränge sieht man nur bis zur Brust: Was tiefer geschieht, rückt herauf.
    Offset hoch(Offset o) => o.dy > 66 ? Offset(o.dx, 66 + (o.dy - 66) * 0.42) : o;
    final h = geste(g.geste, math.min(u, dauer), m);
    h
      ..a = hoch(h.a)
      ..b = hoch(h.b);
    return u < 0.3 ? Haltung.mische(r, h, u / 0.3) : (u > dauer ? Haltung.mische(h, r, (u - dauer) / 0.35) : h);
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
      auftrag: widget.szene.text('auftrag', l.handgriff_zuzweit_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.paare}/${s.gaeste.length ~/ 2}',
      meldungUnten: g.height > g.width * 0.9 ? null : Festplan.teil,
      meldung: meldung ?? (s.geschafft || s.gaeste.where((g) => g.bekannt).length > 2 ? null : widget.szene.text('anfang', l.handgriff_zuzweit_anfang)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('zuzweit-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('zuzweit-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ZuzweitState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, traegt = z._fuehrt != null && z.gezogen && z.gedrueckt ? z._fuehrt : null;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.bild.deflate(0.2), const Radius.circular(1.3)));
    m.kette(c, z._kette, t);
    final unter = traegt == null ? null : z._gastBei(z._zeiger, ausser: traegt);
    for (var r = 0; r < p.reihen; r++) {
      // Je weiter hinten, desto dunkler.
      if (r > 0) c.drawRect(p.bild, Paint()..color = const Color(0x1C0A0C1C));
      final hier = [for (final g in s.gaeste) if (p.reihe(g.platz) == r && g.nr != traegt) g];
      for (final g in hier) {
        if (g.platz.isEven && g.zuZweit) m.schein(c, z._mitte(g.platz), z._licht[g.nr], t);
        if (g.nr == unter && !g.zuZweit || s.zeigt == g.nr || s.zeigt == g.partner && g.partner >= 0) m.schein(c, z._ort[g.nr]! + Offset(0, p.breite * 0.5), 0.6 + 0.3 * math.sin(t * 5), t);
      }
      for (final g in hier) {
        m.gast(c, g.nr, z._ort[g.nr] ?? p.ort(g.platz), z._haltung(g, m.leute[g.nr], t));
      }
      m.dunst(c, r);
      for (final g in hier) {
        final o = z._ort[g.nr] ?? p.ort(g.platz);
        m.name(c, g.name, Offset(o.dx, math.min(o.dy + p.breite * 0.91, p.bild.bottom - 1.6)), Curves.easeOutBack.transform(z._schild[g.nr]), hell: g.zuZweit);
      }
    }
    if (s.a != null && s.lage != Festlage.frei) {
      final a = s.gaeste[s.a!], b = s.gaeste[s.b!], x = s.seit;
      double da(double ab) => Curves.easeOutBack.transform(((x - ab) * 4).clamp(0.0, 1.0));
      final oa = z._ort[a.nr]!, ob = z._ort[b.nr]!;
      switch (s.lage) {
        case Festlage.redet:
          m
            ..blase(c, oa, '?', da(0.35), a.platz.isEven)
            ..blase(c, ob, '…', da(0.8), b.platz.isEven);
        case Festlage.lacht:
          m
            ..blase(c, oa, '!', da(0), a.platz.isEven)
            ..blase(c, ob, '!', da(0.15), b.platz.isEven);
        case Festlage.peinlich:
          m.blase(c, ob, '…', da(0), b.platz.isEven);
        case Festlage.frei:
          break;
      }
    }
    c.restore();
    if (traegt != null) {
      final g = s.gaeste[traegt];
      m
        ..beine(c, traegt, z._ort[traegt]!, t, z._kipp)
        ..gast(c, traegt, z._ort[traegt]!, z._haltung(g, m.leute[traegt], t), w: z._kipp)
        ..name(c, g.name, z._ort[traegt]! + Offset(0, p.breite * 0.9), z._schild[traegt]);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
