import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/regiebuch.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'regiebuch_spiel.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Geheimzeichen im Souffleurbuch: Man findet heraus, was sie bedeuten, indem man es tut ([RegiebuchSpiel]).
class Regiebuch extends StatefulWidget {
  const Regiebuch({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Regiebuch> createState() => _RegiebuchState();
}

class _RegiebuchState extends HandgriffZustand<Regiebuch> {
  late final _spiel = RegiebuchSpiel(widget.szene);

  /// Für Tests.
  RegiebuchSpiel get spiel => _spiel;
  Regieplan get plan => _plan!;

  Regieplan? _plan;
  Regiemaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _los = Offset.zero;
  bool _ende = false;

  /// Was der Finger gerade hält.
  Regietat? _haelt;

  /// Wie voll der Blasebalg ist, wie weit das Seil gezogen ist, wie oft das Kissen schon geschüttelt wurde.
  double _luft = 0, _zug = 0, _wendeX = 0;
  int _wedel = 0, _richtung = 0;

  /// Wo Trichter und Kissen gerade sind, und wie schräg.
  final _lose = <Regietat, Offset>{};
  final _schraeg = <Regietat, double>{};

  /// Vorhang (1 ist zu), Auftritt, und wie lange die Uhr schon kippt.
  double _vorhang = 1, _auftritt = 0, _kippt = 1, _husten = 0;
  final _federn = <(Offset, Offset, double)>[];
  double _bisFeder = 0;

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
    final p = _plan = Regieplan(frei, flaeche);
    _maler?.dispose();
    _maler = Regiemaler(p, _spiel, dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    for (final t in const [Regietat.fluestern, Regietat.schnee]) {
      _lose[t] = p.mitte(t);
    }
    if (erst) _zeiger = p.buch.center;
  }

  Regietat? _an(Offset p) => Regietat.values.where((t) => _plan!.ding(t).inflate(0.2).contains(p)).firstOrNull;

  double get _zugweg => 5.5 * _plan!.k;

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _los = p;
    lebe();
    final s = _spiel;
    if (s.geschafft) return;
    s.eile();
    final t = _an(p);
    if (t == null) return;
    if (t != Regietat.warten && s.stoere(_hoere)) return;
    if (s.lage == Regielage.gelingt || s.lage == Regielage.misslingt) return;
    Haptics.selection();
    switch (t) {
      case Regietat.luft:
        _klinge('regung_stoff', 0.35, 0.8);
      case Regietat.warten:
        s.drehUhr(_hoere);
        return;
      case Regietat.fluestern:
        _klinge('tisch_blech', 0.16, 1.5);
      case Regietat.vorhang:
        _klinge('hand_riemen', 0.35, 0.8);
      case Regietat.schnee:
        _klinge('regung_stoff', 0.3, 1.2);
        _wedel = _richtung = 0;
        _wendeX = p.dx;
    }
    setState(() => _haelt = t);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    final s = _spiel, t = _plan!;
    switch (_haelt) {
      case Regietat.vorhang:
        _zug = (p.dy - _los.dy).clamp(0.0, _zugweg);
        if (_zug >= _zugweg && s.wartet) _tu(Regietat.vorhang);
      case Regietat.schnee:
        final d = p.dx - _wendeX;
        if (_richtung == 0 ? d.abs() > 2 : d * _richtung > 0) {
          if (_richtung == 0) _richtung = d.sign.toInt();
          _wendeX = p.dx;
        } else if (d.abs() > 2.6) {
          _richtung = -_richtung;
          _wendeX = p.dx;
          _wedel++;
          _klinge('regung_stoff', 0.3 + 0.06 * _wedel, 1 + 0.08 * _wedel);
          if (_wedel >= 4 && s.wartet) _tu(Regietat.schnee);
        }
      case Regietat.fluestern:
        if (s.wartet && (p - t.ohr - Offset(0, _heb)).distance < t.gross * 0.27) _tu(Regietat.fluestern);
      case Regietat.luft || Regietat.warten || null:
        break;
    }
  }

  /// Unter dem Finger sieht man nichts: Was man trägt, schwebt ein Stück darüber.
  double get _heb => finger ? 4.5 : 0;

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final h = _haelt, s = _spiel, l = L.of(context);
    if (h == null) return;
    setState(() => _haelt = null);
    if (h == Regietat.luft && _luft >= 0.95 && s.wartet) return _tu(Regietat.luft);
    if (!s.wartet || !kurz) return;
    melde(switch (h) {
      Regietat.luft => l.handgriff_regiebuch_halten,
      Regietat.fluestern => l.handgriff_regiebuch_ohr,
      Regietat.vorhang => l.handgriff_regiebuch_ziehen,
      _ => l.handgriff_regiebuch_schuetteln,
    });
  }

  @override
  void verwerfe() => _haelt = null;

  void _tu(Regietat t) {
    _haelt = null;
    _spiel.tu(t, _hoere);
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _plan!.buch.center;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Regiesagt was, {Regietat? tat}) {
    final l = L.of(context), s = _spiel;
    switch (was) {
      case Regiesagt.zeile:
        Vorleser.lies(context, s.jetzt.text, wer: widget.szene.text('stimme'));
      case Regiesagt.zeichen:
        melde(s.dran.gelernt || s.dran.text.isEmpty ? null : s.dran.text);
        _klinge('feder', 0.3, 1.1);
        if (s.dran.tat == Regietat.warten) _klinge('kino_lacht', 0.5);
      case Regiesagt.uhr:
        _kippt = 0;
        _klinge('hand_kiste', 0.3, 1.5);
        melde(l.handgriff_regiebuch_haende);
      case Regiesagt.stoert:
        Haptics.light();
        _klinge('regung_glas', 0.25, 1.3);
        melde(l.handgriff_regiebuch_gestoert);
      case Regiesagt.gelernt || Regiesagt.richtig:
        Haptics.medium();
        ruheTasten();
        _wirkung(tat!, true);
        for (final (i, n) in const [0, 4, 7].indexed) {
          Klang.instanz.taste(65 + s.zeile % 4 * 2 + n, art: 'spieluhr', laut: 0.2, nach: Duration(milliseconds: 80 * i));
        }
        zeigeEffekt(_plan!.rahmen.center, funkeln: true);
        melde(was == Regiesagt.richtig ? null : (s.dran.gut.isEmpty ? _heisst(tat) : s.dran.gut));
      case Regiesagt.falsch:
        Haptics.light();
        ruheTasten();
        _wirkung(tat!, false);
        final eigene = widget.szene['falsch'];
        melde(eigene is Map && eigene[tat.name] is String ? eigene[tat.name]! as String : _daneben(tat));
      case Regiesagt.weiter:
        _klinge('blatt', 0.4);
        _auftritt = 0;
        melde(null);
      case Regiesagt.geschafft:
        Haptics.medium();
        melde(null);
        _klinge('bunt_applaus', 0.5);
        _klinge('bunt_vorhang_auf', 0.4, 1, 200);
    }
    setState(() {});
  }

  void _wirkung(Regietat t, bool gut) {
    switch (t) {
      case Regietat.luft:
        _klinge('eigen_schnief', 0.4, 0.7);
        _klinge('eigen_seufzt', 0.35, 1, 700);
      case Regietat.warten:
        if (!gut) {
          _husten = 1.2;
          _klinge('probe_husten', 0.5);
        }
      case Regietat.fluestern:
        _klinge('kino_raunt', 0.4, 1.2);
      case Regietat.vorhang:
        _klinge('bunt_vorhang_zu', 0.6);
        if (!gut) _klinge('bunt_vorhang_auf', 0.5, 1, 1300);
      case Regietat.schnee:
        for (var i = 0; i < 6; i++) {
          Klang.instanz.taste(84 - const [0, 5, 3, 8, 7, 12][i], art: 'spieluhr', laut: 0.12, nach: Duration(milliseconds: 130 * i));
        }
    }
  }

  String _heisst(Regietat t) {
    final l = L.of(context);
    return switch (t) {
      Regietat.luft => l.handgriff_regiebuch_luft,
      Regietat.warten => l.handgriff_regiebuch_warten,
      Regietat.fluestern => l.handgriff_regiebuch_fluestern,
      Regietat.vorhang => l.handgriff_regiebuch_vorhang,
      Regietat.schnee => l.handgriff_regiebuch_schnee,
    };
  }

  String _daneben(Regietat t) {
    final l = L.of(context);
    return switch (t) {
      Regietat.luft => l.handgriff_regiebuch_luft_falsch,
      Regietat.warten => l.handgriff_regiebuch_warten_falsch,
      Regietat.fluestern => l.handgriff_regiebuch_fluestern_falsch,
      Regietat.vorhang => l.handgriff_regiebuch_vorhang_falsch,
      Regietat.schnee => l.handgriff_regiebuch_schnee_falsch,
    };
  }

  void _tipp() {
    _haelt = null;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  bool get _solZu {
    final s = _spiel;
    return switch (s.lage) {
      Regielage.misslingt => s.tat == Regietat.vorhang && s.seit < 1.3,
      Regielage.gelingt => s.tat == Regietat.vorhang || s.seit > RegiebuchSpiel.nachspiel(s.tat!, true) - 0.36 && s.zeile + 1 < s.zeilen.length && s.zeilen[s.zeile + 1].bild != s.jetzt.bild,
      _ => false,
    };
  }

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.uhrLaeuft, s.zeile);
    s.schritt(dt, _hoere);
    double hin(double von, double nach, double tempo) => von < nach ? math.min(nach, von + dt * tempo) : math.max(nach, von - dt * tempo);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    _vorhang = hin(_vorhang, _solZu ? 1 : 0, 2.9);
    if (_vorhang < 0.5) _auftritt = math.min(1, _auftritt + dt * 1.9);
    _kippt = math.min(1, _kippt + dt * 2.6);
    _husten = math.max(0, _husten - dt);
    // Der Blasebalg füllt sich, solange man hält.
    final halt = _haelt == Regietat.luft && gedrueckt;
    _luft = halt ? math.min(1, _luft + dt / 1.05) : math.max(0, _luft - dt * 3);
    if (_haelt != Regietat.vorhang || !gedrueckt) _zug = zu(_zug, 0, 9);
    for (final t in _lose.keys.toList()) {
      final traegt = _haelt == t && gedrueckt, ziel = traegt ? _zeiger - Offset(0, _heb) : p.mitte(t), alt = _lose[t]!;
      final o = _lose[t] = Offset(zu(alt.dx, ziel.dx, traegt ? 26 : 9), zu(alt.dy, ziel.dy, traegt ? 26 : 9));
      _schraeg[t] = zu(_schraeg[t] ?? 0, traegt ? ((o.dx - alt.dx) / math.max(dt, 0.001) * 0.012).clamp(-0.7, 0.7) : 0, 12);
    }
    if (_haelt == Regietat.schnee && _wedel > 0 && (_bisFeder -= dt) <= 0) {
      _bisFeder = 0.07;
      final w = _federn.length * 2.4;
      _federn.add((_lose[Regietat.schnee]!, Offset(6 * math.cos(w), -3 + 4 * math.sin(w)), 0));
    }
    for (var i = _federn.length - 1; i >= 0; i--) {
      final (o, v, a) = _federn[i];
      a > 1.2 ? _federn.removeAt(i) : _federn[i] = (o + v * dt, v + Offset(-v.dx * dt, 6 * dt), a + dt);
    }
    if (vorher != (s.fertig, s.lage, s.uhrLaeuft, s.zeile)) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = !s.wartet
        ? (s.lage == Regielage.spricht && s.zeile == 0 ? widget.szene.text('anfang', l.handgriff_regiebuch_anfang) : '')
        : s.uhrLaeuft
        ? l.handgriff_regiebuch_haende
        : s.dran.gelernt
        ? l.handgriff_regiebuch_kennst
        : s.dran.text.isEmpty
        ? l.handgriff_regiebuch_probier
        : s.dran.text;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_regiebuch_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.geschafft ? s.zeilen.length : s.zeile}/${s.zeilen.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Regieplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('regiebuch-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('regiebuch-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _RegiebuchState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, tat = s.tat, wirkt = s.lage == Regielage.gelingt || s.lage == Regielage.misslingt, gut = s.lage == Regielage.gelingt;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    double huegel(double von, double bis) => s.seit <= von || s.seit >= bis ? 0 : math.sin(math.pi * (s.seit - von) / (bis - von));
    final spricht = s.lage == Regielage.spricht && z._auftritt >= 1, fluester = wirkt && tat == Regietat.fluestern;
    final wort = fluester && s.seit > 0.45 ? (gut && s.jetzt.wort.isNotEmpty ? s.jetzt.wort : '${s.jetzt.letztes}?') : '';
    m.buehne(
      c,
      zeile: s.jetzt,
      mund: spricht || wort.isNotEmpty && s.seit < 1.3 ? 1 : 0,
      blick: s.wartet || fluester || wirkt && !gut ? 1 : 0,
      dick: z._haelt == Regietat.luft && s.wartet ? z._luft * 0.5 : (wirkt && tat == Regietat.luft ? huegel(-0.5, 1.3) : 0),
      neigt: fluester ? -0.16 * huegel(0, 1.2) : (wirkt && !gut ? 0.05 * math.sin(s.seit * 7) * math.exp(-s.seit) : 0),
      kommt: s.geschafft ? 1 : z._auftritt,
      vorhang: z._vorhang,
      zeit: t,
      schnee: wirkt && tat == Regietat.schnee ? s.seit : null,
      lacht: s.geschafft
          ? 1
          : s.dran.tat != Regietat.warten || s.lage == Regielage.spricht
          ? 0
          : s.uhrLaeuft
          ? 1 - s.zeitUhr / RegiebuchSpiel.sand
          : (gut ? 0 : 1),
      huestelt: z._husten,
      verbeugt: s.geschafft,
      wort: wort,
    );
    final auf = s.lage == Regielage.spricht ? 0.0 : (s.wartet && tat == null ? math.min(1.0, s.seit * 3.4) : 1.0);
    m.buch(c, math.min(s.zeile, s.zeilen.length - 1), bis: s.gesprochen, auf: auf, zeit: t);
    double hell(Regietat d) => z._haelt == d
        ? 1
        : !z.finger && !z.gedrueckt && p.ding(d).contains(z._zeiger)
        ? 0.7
        : 0;
    final nimmt = z._haelt;
    m
      ..balg(c, z._luft, hell: hell(Regietat.luft))
      ..uhr(c, lauf: s.uhrLaeuft ? s.zeitUhr / RegiebuchSpiel.sand : null, kippt: Curves.easeInOut.transform(z._kippt), hell: hell(Regietat.warten))
      ..seil(c, z._zug, hell: hell(Regietat.vorhang));
    for (final d in const [Regietat.fluestern, Regietat.schnee]) {
      if (nimmt != d) m.lose(c, d, z._lose[d]!, w: z._schraeg[d] ?? 0, hell: hell(d));
    }
    for (final q in s.zeichen) {
      if (q.gelernt && (s.merken || q.erinnert)) m.gelernt(c, q.tat, q.form);
    }
    if (nimmt == Regietat.fluestern) maleTippRing(c, p.ohr, t, r: p.gross * 0.16);
    if (nimmt == Regietat.fluestern || nimmt == Regietat.schnee) m.lose(c, nimmt!, z._lose[nimmt]!, w: z._schraeg[nimmt] ?? 0, k: nimmt == Regietat.fluestern ? 0.86 : 1, hell: 1, imFach: false);
    m.federn(c, [for (final (i, (o, _, a)) in z._federn.indexed) (o, i * 1.3 + a * 3, (1.2 - a).clamp(0.0, 1.0))]);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
