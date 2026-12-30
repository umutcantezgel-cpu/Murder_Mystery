import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mime.dart' show Haltung;
import 'bild/waescheleine.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'waescheleine_spiel.dart';
import 'zustand.dart';

/// Scherenschnitte aus dem Sand ziehen und jeden vor das richtige Zelt hängen ([LeinenSpiel]).
class Waescheleine extends StatefulWidget {
  const Waescheleine({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Waescheleine> createState() => _WaescheleineState();
}

class _WaescheleineState extends HandgriffZustand<Waescheleine> {
  late final _spiel = LeinenSpiel(widget.szene);

  /// Für Tests.
  LeinenSpiel get spiel => _spiel;
  Leinenplan get plan => _plan!;
  Offset haengtBei(int gast) => _haengend(gast).center;

  Leinenplan? _plan;
  Leinenmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _druck = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false;
  Leinenbild? _griff;

  final _orte = <Offset>[], _mass = <double>[], _heben = <double>[], _winkel = <double>[];
  final _haltung = <Haltung?>[];

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.4, const Duration(milliseconds: 700));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz
      ..musikWeichen(1, const Duration(milliseconds: 1200))
      ..einmalStopp();
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  LookDef? _look(int i) {
    final j = widget.szene.liste('leute')[i];
    if (j['aussehen'] case final Map<dynamic, dynamic> a) return LookDef.fromJson(a.cast<String, dynamic>());
    return widget.leute?.call(_spiel.leute[i].id)?.look;
  }

  static double _schief(int i) => ((i * 0.618 + 0.21) % 1 - 0.5) * 0.44;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel || _spiel.leute.isEmpty) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Leinenplan(frei, flaeche, _spiel.leute.length, _spiel.bilder.length);
    _maler?.dispose();
    _maler = Leinenmaler(p, _spiel, _look, dichte: math.min(einheit * math.min(dichte, 2.3), 2600 / flaeche.longestSide));
    _haltung
      ..clear()
      ..addAll([for (final _ in _spiel.leute) null]);
    for (final (l, v) in [(_mass, 1.0), (_heben, 0.0)]) {
      l
        ..clear()
        ..addAll([for (final _ in _spiel.bilder) v]);
    }
    _orte
      ..clear()
      ..addAll([for (final r in p.plaetze) r.center]);
    _winkel
      ..clear()
      ..addAll([for (final b in _spiel.bilder) _schief(b.nr)]);
    if (erst) _zeiger = _naechstes;
  }

  // ------------------------------------------------------------------- Finger

  Rect _haengend(int gast) => Rect.fromCenter(center: _plan!.haken(gast, 0) + Offset(0, _plan!.bild * 0.625), width: _plan!.bild, height: _plan!.bild * 1.25);
  Leinenbild? _bildBei(Offset p) => _spiel.phase != Leinenphase.haengen ? null : _spiel.liegen.where((b) => _plan!.plaetze[b.nr].contains(p)).firstOrNull;
  Leinengast? _gastBei(Offset p) => _spiel.leute.where((q) => _plan!.zellen[q.nr].contains(p)).firstOrNull;

  /// Unter dem Finger sieht man nichts, darum schwebt das Bild darüber.
  Offset get _schwebt => _zeiger - Offset(0, finger ? _plan!.karte * 0.8 : (zeigerSichtbar ? _plan!.karte * 0.5 : _plan!.karte * 0.3));

  @override
  Object? dingBei(Offset p) => _plan == null ? null : _bildBei(p) ?? _gastBei(p);

  @override
  void druecke(Offset p) {
    _zeiger = _druck = p;
    _zieht = false;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    _griff = _bildBei(p);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
    final b = _griff;
    if (!gedrueckt || b == null || _zieht || (p - _druck).distance < 1.4) return;
    _zieht = true;
    if (_spiel.hand != b) _spiel.nimm(b, _hoere);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final s = _spiel, b = _griff, zog = _zieht, bei = _schwebt;
    _zeiger = p;
    _griff = null;
    _zieht = false;
    lebe();
    if (s.fliegt || s.geschafft) return;
    if (s.phase == Leinenphase.wenden) {
      final q = _gastBei(p) ?? _gastBei(_druck);
      final d = q == null ? null : s.bild(q);
      return d == null ? null : s.wende(d, _hoere);
    }
    if (zog && b != null) {
      final q = _gastBei(p) ?? _gastBei(bei);
      return q != null ? s.haenge(b, q, _hoere) : s.lege(_hoere);
    }
    if (b != null) {
      if (b != s.hand) return s.nimm(b, _hoere);
      return s.umdrehen ? s.herum(_hoere) : s.lege(_hoere);
    }
    final q = _gastBei(p), h = s.hand;
    if (q == null) return s.lege(_hoere);
    h != null && s.bild(q)?.haengt != true ? s.haenge(h, q, _hoere) : s.rede(q, _hoere);
  }

  @override
  void verwerfe() {
    _griff = null;
    _zieht = false;
  }

  /// Wo es weitergeht: ein Bild, das noch keiner angefasst hat, oder jemand, dem man dieses hier noch nicht gezeigt hat.
  Offset get _naechstes {
    final s = _spiel, p = _plan!;
    if (s.phase == Leinenphase.wenden) {
      final b = s.leute.where((q) => s.bild(q)?.vorn ?? false).firstOrNull;
      return _haengend(b?.nr ?? 0).center;
    }
    if (s.hand case final h?) {
      final q = s.leute.where((q) => !h.probiert.contains(q.nr) && s.bild(q)?.haengt != true).firstOrNull ?? s.gast(h);
      return p.zellen[q.nr].center + Offset(0, p.zellen[q.nr].height * 0.2);
    }
    return s.liegen.isEmpty ? p.g.center(Offset.zero) : p.plaetze[s.liegen.first.nr].center;
  }

  /// Wer nur mit Tasten spielt, hat den Zeiger gleich dort, wo es weitergeht.
  void _folge() {
    if (zeigerSichtbar && !_spiel.geschafft) _zeiger = _naechstes;
  }

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _folge();
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _sag(String t, [Leinengast? q]) => melde(t.isEmpty ? null : t, wer: t.isEmpty ? null : q?.id);

  void _hoere(Leinensagt was) {
    final l = L.of(context), s = _spiel, b = s.zuletzt, q = s.wer;
    switch (was) {
      case Leinensagt.gewendet:
        Haptics.medium();
        _klinge('hand_tuch', 0.4, 1.3);
        _klinge('blatt', 0.5, 0.9, 90);
        _sag(b!.text);
        _folge();
      case Leinensagt.boe:
        Haptics.heavy();
        ruheTasten();
        Klang.instanz.einmal('szene_zettelwind', laut: 0.6);
        for (var i = 0; i < 4; i++) {
          _klinge('hand_klemme', 0.3, 0.9 + i * 0.08, 120 + i * 170);
          _klinge('hand_blatt', 0.3, 0.85 + i * 0.1, 300 + i * 240);
        }
        _sag(widget.szene.text('boe', l.handgriff_waescheleine_boe));
      case Leinensagt.landet:
        _klinge('hand_koerner', 0.4);
        _folge();
      case Leinensagt.nimmt:
        Haptics.selection();
        _klinge('hand_koerner', b!.seit == 0 ? 0.45 : 0.12);
        _klinge('hand_blatt', 0.4, 1.15, 80);
        _sag(b.text);
        ruheTasten();
        _folge();
      case Leinensagt.legt:
        _klinge('hand_blatt', 0.25, 0.9);
        _folge();
      case Leinensagt.herum:
        Haptics.selection();
        _klinge('blatt', 0.45, b!.vorn ? 1.1 : 0.95);
      case Leinensagt.passt:
        Haptics.medium();
        _klinge('hand_klemme', 0.55);
        _klinge('hand_klemme', 0.5, 1.12, 190);
        final n = s.erledigt;
        Klang.instanz.taste((s.ernst ? const [57, 60, 64, 65, 69, 72, 76, 77] : const [60, 64, 67, 69, 72, 76, 79, 84])[math.min(n - 1, 7)], art: 'klavier', laut: 0.3, nach: const Duration(milliseconds: 240));
        zeigeEffekt(_haengend(q!.nr).center, funkeln: !s.ernst);
        _sag(q.dank, q);
        ruheTasten();
        _folge();
      case Leinensagt.nein:
        Haptics.light();
        _klinge('regung_stoff', 0.4, 0.8);
        final t = q!.nein.isNotEmpty ? q.nein : q.vor;
        _sag(t.isEmpty ? l.handgriff_waescheleine_nein : t, t.isEmpty ? null : q);
        ruheTasten();
        _folge();
      case Leinensagt.redet:
        Haptics.selection();
        _sag(q!.vor.isEmpty ? q.name : q.vor, q.vor.isEmpty ? null : q);
      case Leinensagt.tipp:
        _klinge('blatt', 0.35);
        _folge();
      case Leinensagt.geschafft:
        ruheTasten();
        _klinge('erfolg', 0.4, 1, 900);
    }
  }

  void _tipp() {
    _begonnen = true;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  static const _zuEnde = 1.7;

  @override
  bool schritt(double dt) {
    final s = _spiel, m = _maler, p = _plan;
    if (p == null || m == null) return true;
    (Leinenphase, int, bool) merke() => (s.phase, s.erledigt, s.geschafft && s.seit > _zuEnde);
    final vorher = merke();
    double weich(double v) => 1 - math.exp(-dt * v);
    s.schritt(dt, _hoere);
    final hand = s.hand, zieht = _zieht || !finger;
    for (final b in s.bilder) {
      final i = b.nr, haelt = b == hand;
      final nah = haelt && zieht && _gastBei(_zeiger) != null;
      final o = !haelt ? p.plaetze[i].center : (zieht ? _schwebt : p.plaetze[i].center - Offset(0, p.karte * 0.14));
      _orte[i] = Offset.lerp(_orte[i], o, weich(haelt && _zieht ? 28 : 10))!;
      _mass[i] += ((haelt ? (nah ? p.bild / p.karte * 1.1 : (zieht ? 1.3 : 1.16)) : 1) - _mass[i]) * weich(10);
      _heben[i] += ((haelt ? 1 : 0) - _heben[i]) * weich(12);
      _winkel[i] += ((haelt ? 0.03 * math.sin(zeit.value * 3) : _schief(i)) - _winkel[i]) * weich(9);
    }
    final gezeigt = hand != null && zieht ? _orte[hand.nr] : null, bei = gezeigt == null ? null : _gastBei(_zeiger) ?? _gastBei(gezeigt);
    for (final q in s.leute) {
      final h = m.haltung(q.nr, zeit.value, naht: gezeigt, nah: bei == q), alt = _haltung[q.nr];
      _haltung[q.nr] = alt == null ? h : (Haltung.mische(alt, h, weich(9))..miene = h.miene..mund = h.mund..lid = h.lid);
    }
    if (vorher != merke()) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final sonst = !_begonnen
        ? widget.szene.text('anfang', s.umdrehen ? l.handgriff_waescheleine_wind : l.handgriff_waescheleine_anfang)
        : s.phase == Leinenphase.haengen && s.umdrehen && s.erledigt == 0 && s.hand == null
        ? widget.szene.text('wieder', l.handgriff_waescheleine_wieder)
        : null;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_waescheleine_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.erledigt}/${s.bilder.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Leinenplan.teil,
      meldung: meldung ?? sonst,
      fertig: s.geschafft && s.seit > _zuEnde ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('waescheleine-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('waescheleine-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _WaescheleineState z;

  @override
  void paint(Canvas c, Size size) {
    if (z._maler == null) return;
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, puls = 0.5 + 0.5 * math.sin(t * 4), hand = s.hand;
    final ziel = hand != null && (z._zieht || !z.finger) ? z._gastBei(z._zeiger) : null;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Leinenmaler.bild(c, m.grund, Offset.zero & p.g);
    for (final (k, r) in p.reihe.indexed) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(0, 0, p.g.width, r.bottom - Leinenplan.wall + 1.2));
      for (final q in s.leute) {
        if (p.reiheVon(q.nr) != k) continue;
        final f = p.zellen[q.nr];
        if (s.glimmtBei == q || ziel == q) {
          final o = Rect.fromCenter(center: f.center + Offset(0, f.height * 0.2), width: f.width * 1.3, height: f.height * 0.9);
          c.drawOval(o, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(255, 210, 120, s.glimmtBei == q ? 0.45 + 0.4 * puls : 0.4), const Color(0x00FFD278)]).createShader(o));
        }
        m.person(c, q.nr, z._haltung[q.nr] ?? m.haltung(q.nr, t));
      }
      c.restore();
      Leinenmaler.bild(c, m.waelle[k], Rect.fromLTWH(0, r.bottom - Leinenplan.wall - 1, r.width, Leinenplan.wall + 2));
      m.seil(c, k, t);
      for (final q in s.leute) {
        if (p.reiheVon(q.nr) != k) continue;
        final b = s.bild(q);
        if (b != null && (b.haengt || s.phase == Leinenphase.wenden)) {
          m.anDerLeine(c, b, p.haken(q.nr, t), t, glimmt: s.glimmt == b ? 0.4 + 0.6 * puls : 0);
        } else {
          m.leereKlammern(c, q.nr, t);
        }
      }
    }
    if (s.phase == Leinenphase.haengen) {
      for (final b in s.liegen) {
        if (b == hand) continue;
        final o = z._orte[b.nr];
        m
          ..lose(c, b, o, z._mass[b.nr], z._winkel[b.nr], heben: z._heben[b.nr], glimmt: s.glimmt == b ? 0.4 + 0.6 * puls : 0)
          ..sandAuf(c, b, p.plaetze[b.nr], da: s.umdrehen ? (s.seit * 1.6).clamp(0.0, 1.0) : 1);
      }
    }
    if (s.fliegt) {
      for (final b in s.bilder) {
        m.fliegt(c, b, p.haken(s.gast(b).nr, t), p.plaetze[b.nr].center, z._winkel[b.nr]);
      }
    }
    m.wehen(c, t);
    if (!z._begonnen && !s.umdrehen && s.liegen.isNotEmpty) maleTippRing(c, p.plaetze[s.liegen.first.nr].center, t, r: 5);
    if (!z._begonnen && s.umdrehen) maleTippRing(c, z._haengend(0).center, t, r: 5);
    if (hand != null) {
      final o = z._orte[hand.nr];
      if (hand.frei) m.sandAuf(c, hand, p.plaetze[hand.nr]);
      m
        ..lose(c, hand, o, z._mass[hand.nr], z._winkel[hand.nr], heben: z._heben[hand.nr], glimmt: s.glimmt == hand ? 0.4 + 0.6 * puls : 0)
        ..rieselt(c, hand, o);
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
