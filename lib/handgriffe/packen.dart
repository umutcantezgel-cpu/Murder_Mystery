import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/packen.dart';
import 'bild/stoffe.dart';
import 'handgriff.dart';
import 'packen_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Wo ein Ding gerade zu sehen ist.
class _Lage {
  _Lage(this.o, this.k, this.w);

  Offset o;
  double k, w;
}

/// Einen Koffer packen: hineinziehen, drehen, das Kleine in die Lücken, und dann den Deckel zudrücken ([PackSpiel]).
class Packen extends StatefulWidget {
  const Packen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Packen> createState() => _PackenState();
}

class _PackenState extends HandgriffZustand<Packen> {
  late final _spiel = PackSpiel(widget.szene);

  /// Für Tests.
  PackSpiel get spiel => _spiel;
  Packplan get plan => _plan!;
  Offset ort(Packding d) => _lagen[d.nr].o;

  /// Eine Stelle, an der man das Ding wirklich zu fassen bekommt, auch wenn seine Mitte leer ist.
  Offset griffpunkt(Packding d) {
    final (b, h) = d.form.mass(d.dreh);
    final l = _lagen[d.nr], f = d.felder.map((f) => Offset(f.x + 0.5 - b / 2, f.y + 0.5 - h / 2)).reduce((p, q) => q.distance < p.distance - 0.01 ? q : p);
    return l.o + f * l.k;
  }

  /// Wohin der Finger muss, damit das dort gegriffene Ding mit seiner Mitte bei [m] ankommt.
  Offset fingerziel(Packding d, Offset m) => m + (griffpunkt(d) - ort(d)) / _lagen[d.nr].k * _plan!.k + Offset(0, _plan!.k * 0.7);

  Packplan? _plan;
  Packmaler? _maler;
  Stoffe? _stoffe;
  Size? _groesse;
  final _lagen = <_Lage>[], _daheim = <Offset>[];

  /// Wer oben liegt, steht hinten.
  final _reihe = <Packding>[];

  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  Packding? _hand;
  Packlage? _vorher;
  bool _begonnen = false, _ende = false, _kleines = false, _auf = true;
  double _deckel = Packplan.offen, _schwung = 0, _hebt = 0, _schloss = 0, _bis = 0;

  /// So weit springt der Deckel auf, je nachdem, wie oft man schon gedrückt hat.
  static const _auf0 = [0.4, 0.26, 0.14, 0.0];

  @override
  void dispose() {
    _maler?.dispose();
    _stoffe?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  bool get springt => !_spiel.voll;

  @override
  Object? get getippt => _spiel.zeigt?.$1;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    _stoffe?.dispose();
    final p = _plan = Packplan(frei, flaeche, _spiel), px = math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide), st = _stoffe = Stoffe((p.k / 10 * px * 1.6).clamp(2.4, 12));
    _maler = Packmaler(p, _spiel, st, dichte: px, zettel: widget.szene.text('zettel'));
    if (_reihe.isEmpty) _reihe.addAll(_spiel.dinge);
    _daheim
      ..clear()
      ..addAll(p.daheim);
    _lagen
      ..clear()
      ..addAll([for (final d in _spiel.dinge) d.drin ? _Lage(p.mitte(d, d.x, d.y, d.dreh), p.k, d.dreh * math.pi / 2) : _Lage(p.daheim[d.nr], p.klein, d.dreh * math.pi / 2)]);
    if (!_begonnen) _zeiger = p.tisch.center;
    if (_spiel.voll) {
      _auf = false;
      _deckel = _auf0[_spiel.gedrueckt];
    }
  }

  /// Das Ding unter dem Finger. Draußen darf man etwas danebengreifen.
  Packding? _bei(Offset p) {
    final plan = _plan!;
    if (plan.kasten.contains(p)) {
      final e = (p - plan.kasten.topLeft) / plan.k, d = _spiel.bei(e.dx.floor(), e.dy.floor());
      if (d != null) return d;
    }
    Packding? bestes;
    var nah = plan.klein * 0.5 + 1.5;
    for (final d in _reihe.reversed) {
      if (d.drin) continue;
      final l = _lagen[d.nr];
      final (b, h) = d.form.mass(d.dreh);
      for (final f in d.felder) {
        final m = l.o + Offset(f.x + 0.5 - b / 2, f.y + 0.5 - h / 2) * plan.klein, e = math.max((p - m).dx.abs(), (p - m).dy.abs());
        if (e < nah - 0.01) {
          nah = e;
          bestes = d;
        }
      }
      if (nah <= plan.klein * 0.5) break;
    }
    return bestes;
  }

  /// Unter dem Finger sieht man nichts, also schwebt das Ding ein wenig höher.
  Offset get _hoeher => finger ? Offset(0, -_plan!.k * 0.7) : Offset.zero;
  Offset _mitteInHand(Offset p) => p - _griff * _plan!.k + _hoeher;

  Packlage? _ziel(Packding d, Offset p) {
    final e = _plan!.ecke(d, _mitteInHand(p), d.dreh);
    return _spiel.platz(d, e.dx, e.dy, d.dreh);
  }

  bool _ueberKoffer(Offset p) => _plan!.aussen.inflate(1).contains(_mitteInHand(p));

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    if (_spiel.geschafft) return;
    if (_spiel.voll) {
      if (_plan!.aussen.inflate(3).contains(p) && !_auf && _bis <= 0) _hoere(_spiel.druecke());
      return;
    }
    final d = _hand = _bei(p);
    if (d == null) return;
    final l = _lagen[d.nr];
    _griff = (p - l.o) / l.k;
    _vorher = d.drin ? (x: d.x, y: d.y, dreh: d.dreh) : null;
    _reihe
      ..remove(d)
      ..add(d);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    final d = _hand;
    if (d == null || !gedrueckt || !gezogen) return;
    if (d.drin || _hebt == 0) _hoere(_spiel.nimm(d));
    _hebt = 1;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final d = _hand;
    _hand = null;
    if (d == null) return;
    final gehoben = _hebt > 0;
    _hebt = 0;
    if (!gehoben) {
      if (kurz) _tippe(d);
      return;
    }
    if (_ueberKoffer(p)) {
      _hoere(_spiel.lege(d, _ziel(d, p)), d);
      // Passt es nicht, liegt es wieder dort, wo es vorher war.
      if (!d.drin && !d.nein && _vorher != null && _spiel.passt(d, _vorher!.x, _vorher!.y, _vorher!.dreh) && d.dreh == _vorher!.dreh) _spiel.lege(d, _vorher);
    } else {
      final m = _mitteInHand(p);
      final t = _plan!.tisch;
      final (b, h) = d.form.mass(d.dreh);
      final r = Offset(b * _plan!.klein / 2, h * _plan!.klein / 2);
      if (t.inflate(3).contains(m)) _daheim[d.nr] = Offset(m.dx.clamp(t.left + r.dx, math.max(t.left + r.dx, t.right - r.dx)), m.dy.clamp(t.top + r.dy, math.max(t.top + r.dy, t.bottom - r.dy)));
      Klang.instanz.spiele('hand_tuch', laut: 0.3, tonhoehe: 0.9, spuerbar: false);
    }
    setState(() {});
  }

  void _tippe(Packding d) {
    if (d.klein) {
      _kleines = true;
      if (d.drin) {
        _hoere(_spiel.nimm(d));
      } else {
        _hoere(_spiel.hopse(d), d);
      }
    } else {
      _hoere(_spiel.drehe(d));
    }
    setState(() {});
  }

  /// Rad oder die Taste R drehen, was man hält oder worauf man zeigt.
  void _dreheHier() {
    if (_spiel.voll) return;
    final d = _hand ?? _bei(_zeiger);
    if (d == null || d.klein) return;
    if (_hand == d && gedrueckt) {
      // Man hält es weiter an derselben Stelle.
      _griff = Offset(-_griff.dy, _griff.dx);
    }
    _hoere(_spiel.drehe(d));
    lebe();
    setState(() {});
  }

  final _radUhr = Stopwatch();
  void _rad(double d) {
    if (_radUhr.isRunning && _radUhr.elapsedMilliseconds < 180) return;
    _radUhr
      ..reset()
      ..start();
    _dreheHier();
  }

  @override
  bool taste(KeyEvent e) {
    if (e.logicalKey != LogicalKeyboardKey.keyR) return false;
    if (e is KeyDownEvent) _dreheHier();
    return true;
  }

  @override
  void verwerfe() {
    final d = _hand;
    _hand = null;
    _hebt = 0;
    if (d != null && !d.drin && _vorher != null && _spiel.passt(d, _vorher!.x, _vorher!.y, _vorher!.dreh)) _spiel.lege(d, _vorher);
    lebe();
  }

  static const _weich = {'hemd', 'pullover', 'hose', 'tuch', 'schal', 'socken', 'hut', 'teddy'};

  void _hoere(Packereignis? was, [Packding? d]) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => k.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);
    final weich = d == null || _weich.contains(d.was);
    switch (was) {
      case Packereignis.genommen:
        Haptics.selection();
        klinge('regung_stoff', 0.4, 1.15);
      case Packereignis.gedreht:
        Haptics.selection();
        klinge('regung_stoff', 0.35, 1.3);
      case Packereignis.klemmt:
        Haptics.light();
        klinge('hand_kiste', 0.3, 1.4);
        melde(l.handgriff_packen_klemmt);
      case Packereignis.passtNicht:
        Haptics.light();
        klinge('hand_kiste', 0.35, 1.2);
        melde(l.handgriff_packen_passt);
      case Packereignis.nein:
        Haptics.light();
        klinge('hand_kiste', 0.4, 0.9);
        melde(d!.text.isNotEmpty ? d.text : l.handgriff_packen_nein);
      case Packereignis.drin || Packereignis.voll:
        Haptics.light();
        klinge(weich ? 'hand_tuch' : 'hand_kiste', weich ? 0.6 : 0.4, d?.klein ?? false ? 1.1 + 0.03 * (s.drin % 12) : (weich ? 0.95 : 1.5));
        final eigen = d != null && !d.gesagt ? d.text : '';
        // Bei elf Paar Socken genügt es, wenn man es einmal liest.
        for (final e in s.dinge) {
          if (e == d || (eigen.isNotEmpty && e.text == eigen)) e.gesagt = true;
        }
        if (was == Packereignis.voll) {
          _bis = 0.7;
          k.taste(76, art: 'klavier', laut: 0.35, nach: const Duration(milliseconds: 260));
          klinge('ding_koffer', 0.5, 1, 700);
          melde(szene.text('voll', l.handgriff_packen_voll));
        } else if (eigen.isNotEmpty) {
          melde(eigen);
        }
      case Packereignis.deckel:
        Haptics.medium();
        _schwung = -5.6;
        klinge('hand_kiste', 0.6, 0.8);
        klinge('regung_stoff', 0.4, 0.8, 90);
        melde(s.gedrueckt == 1 ? l.handgriff_packen_auf : l.handgriff_packen_fast);
      case Packereignis.zu:
        Haptics.heavy();
        _schwung = -5.6;
        klinge('hand_kiste', 0.7, 0.7);
        klinge('hand_schnalle', 0.7, 1, 420);
        klinge('hand_schnalle', 0.7, 1.12, 720);
        klinge('erfolg', 0.35, 1, 1100);
        ruheTasten();
        melde(szene.text('ganz', l.handgriff_packen_ganz));
      case Packereignis.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (_bis > 0) return;
    final s = _spiel, warZeigen = s.zeigt?.$1, was = s.tipp();
    if (was != null) {
      _hoere(was, warZeigen);
    } else if (!s.geschafft) {
      melde(s.zeigt == null ? L.of(context).handgriff_packen_tipp : L.of(context).handgriff_packen_hier);
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final zu = s.fertig;
    s.schritt(dt, _hoere);
    var lebt = false;
    for (final d in s.dinge) {
      final l = _lagen[d.nr], traegt = _hand == d && _hebt > 0, inne = d.drin && !traegt;
      final zk = traegt || inne ? p.k : p.klein, zw = d.dreh * math.pi / 2;
      l.k += (zk - l.k) * math.min(1, dt * 14);
      final zo = traegt ? _zeiger - _griff * l.k + _hoeher : (inne ? p.mitte(d, d.x, d.y, d.dreh) : _daheim[d.nr]);
      l.o = Offset.lerp(l.o, zo, math.min(1, dt * (traegt ? 30 : 12)))!;
      final dw = (zw - l.w + math.pi) % (2 * math.pi) - math.pi;
      l.w += dw * math.min(1, dt * 14);
      if (traegt || (l.o - zo).distance > 0.02 || dw.abs() > 0.005 || (zk - l.k).abs() > 0.01) lebt = true;
    }
    if (_bis > 0) {
      _bis -= dt;
      lebt = true;
      if (_bis <= 0) _auf = false;
    }
    if (!_auf) {
      final ziel = _auf0[s.gedrueckt.clamp(0, 3)];
      // Eine Feder: Was drin ist, drückt dagegen.
      _schwung += ((ziel - _deckel) * (_deckel > 0.6 ? 26 : 70) - _schwung * (_deckel > 0.6 ? 8 : 9)) * dt;
      _deckel += _schwung * dt;
      if (_deckel < 0.012) {
        _deckel = 0.012;
        if (_schwung < 0) _schwung = -_schwung * 0.2;
      }
      if (_schwung.abs() > 0.01 || (_deckel - ziel).abs() > 0.02) lebt = true;
    }
    if (s.geschafft && _schloss < 1) {
      if (s.seit > 0.42) _schloss = math.min(1, _schloss + dt / 0.55);
      lebt = true;
    }
    if (zu != s.fertig) setState(() {});
    return lebt || !s.fertig || s.zeigt != null;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final los = l.handgriff_packen_los, klein = s.dinge.any((d) => d.klein && !d.nein) ? l.handgriff_packen_klein : '';
    final zeile = s.voll ? (s.gedrueckt == 0 ? l.handgriff_packen_voll : '') : (!_begonnen ? widget.szene.text('anfang', los) : (s.drin == 0 ? los : (s.drin < 3 && !_kleines ? klein : '')));
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_packen_auftrag),
      stand: s.voll ? null : '${s.drin} / ${s.noetig.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Packplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('packen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('packen-flaeche'), maler: () => _Maler(this), onRad: _rad),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _PackenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value, hand = z._hebt > 0 ? z._hand : null;
    final g = m.grund;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(g, Rect.fromLTWH(0, 0, g.width.toDouble(), g.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = ui.FilterQuality.medium);
    void eins(Packding d) {
      final l = z._lagen[d.nr];
      m.ding(c, d.nr, l.o, l.k, l.w, hebt: d == hand ? 1 : 0);
    }

    if (z._auf) m.deckel(c, z._deckel);
    // Was wandert, liegt immer über dem, was schon drin ist.
    for (final d in z._reihe) {
      if (d.drin && d != hand) eins(d);
    }
    if (hand != null && !hand.nein) {
      if (z._ziel(hand, z._zeiger) case final l? when z._ueberKoffer(z._zeiger)) {
        c.drawPath(m.felder(hand, l), Paint()..color = const Color(0x59FFE08A));
        m.rand(c, hand, l, const Color(0xF2FFE9A8), 0.5);
      }
    }
    if (s.zeigt case (final d, final l)) {
      final a = 0.5 + 0.5 * math.sin(t * 5);
      c.drawPath(m.felder(d, l), Paint()..color = Color.fromRGBO(255, 214, 130, 0.22 + 0.2 * a));
      m.rand(c, d, l, const Color(0xFFFFE08A), 0.6);
      if (d != hand) maleTippRing(c, z._lagen[d.nr].o, t, r: p.klein * 1.6 + 2);
    }
    for (final d in z._reihe) {
      if (!d.drin && d != hand) eins(d);
    }
    if (!z._auf) m.deckel(c, z._deckel);
    if (s.geschafft) m.schnallen(c, z._schloss);
    if (hand != null) eins(hand);
    if (s.voll && !z._auf && !s.geschafft && (s.gedrueckt == 0 || s.hilfe > 0)) maleTippRing(c, p.kasten.center, t, r: p.k * 1.6);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
