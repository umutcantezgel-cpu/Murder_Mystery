import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/faustbank.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'faust_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Jemandem mit verbundenen Augen etwas in die Faust geben und daran ziehen ([FaustSpiel]).
class FaustSzene extends StatefulWidget {
  const FaustSzene({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<FaustSzene> createState() => _FaustSzeneState();
}

class _FaustSzeneState extends HandgriffZustand<FaustSzene> {
  late final _spiel = FaustSpiel(widget.szene);

  /// Für Tests.
  FaustSpiel get spiel => _spiel;
  Faustplan get plan => _plan!;
  Offset get faustOrt => _faust;
  Offset get endeOrt => _ende;

  Faustplan? _plan;
  Mime? _mime;
  ui.Image? _raum, _tisch;
  final _bilder = <String, ui.Image>{};
  late final _orte = {for (final d in _spiel.dinge) d.id: Offset.zero};
  late final _da = {for (final d in _spiel.dinge) d.id: 1.0};
  Size? _groesse;
  double _dichte = 2;
  Offset _zeiger = Offset.zero, _griff = Offset.zero, _faust = Offset.zero, _ende = Offset.zero;

  /// Das Ding, das man gerade hinüberträgt, und ob man das Ende festhält.
  String? _hand;
  bool _haelt = false, _begonnen = false, _fertigKarte = false, _falsch = false;

  /// Wie weit die Hand geschlossen ist, wie weit er sich zurücklehnt, ein Ruck nach vorn, und wie lange er schon redet.
  double _zu = 0, _lehnt = 0, _stoss = 0, _redet = 9;
  Haltung? _von, _zuletzt;
  double _ueber = 1;

  static const _luft = 1.5, _tuchfarbe = Color(0xFF7FA3C4);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    _mime?.dispose();
    for (final b in [?_raum, ?_tisch, ..._bilder.values]) {
      b.dispose();
    }
    _bilder.clear();
  }

  @override
  Object? dingBei(Offset p) => _spiel.phase == Faustphase.waehlen ? _dingBei(p) : null;

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => _spiel.phase == Faustphase.waehlen ? 46 : 26;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Faustplan(frei, flaeche, _spiel.dinge.length), d = _dichte = math.min(dichte, 2.0);
    _wegDamit();
    _mime = Mime(widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef(), p.breite, einheit * d);
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Faustbank.raum(c, p);
    });
    _tisch = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Faustbank.tisch(c, p);
    });
    for (final (i, x) in _spiel.dinge.indexed) {
      _orte[x.id] = p.platz(i);
    }
    _zeiger = p.platz(0);
    _faust = _mime!.imBild(p.faust, p.ecke, p.breite);
    _ende = _ruht;
  }

  ui.Image _bild(int i) => _bilder[_spiel.dinge[i].id] ??= () {
    final x = _spiel.dinge[i], m = _plan!.mass * einheit * _dichte;
    return rastere(Size(Faustplan.stueck.width + 2 * _luft, Faustplan.stueck.height + 2 * _luft) * m, (c) {
      c
        ..scale(m)
        ..translate(Faustplan.stueck.width / 2 + _luft, 6 + _luft);
      Faustbank.gelegt(c, x.form, Faustbank.farbe(x.form, x.farbe), i);
    });
  }();

  /// Dort hängt das lose Ende, wenn niemand daran zieht.
  Offset get _ruht => _faust + _plan!.richtung * (_plan!.schlaff * 0.86) + (_plan!.hoch ? const Offset(2.4, 0) : const Offset(-1, 4.4));

  /// Wo die Faust ist, ohne dass sie sich bewegt: Von hier zählt der Zug.
  Offset get _fest => _mime!.imBild(_plan!.faust, _plan!.ecke, _plan!.breite);

  Haltung get _haltung {
    final p = _plan!, s = _spiel, t = zeit.value, r = p.richtung, kampf = s.phase == Faustphase.kampf;
    final w = _ende - _faust, winkel = _zu > 0.5 && w.distance > 1 ? math.atan2(w.dx, -w.dy) : (p.hoch ? math.pi : math.pi / 2);
    final weg = r * (_stoss * 7 - _lehnt * 4.5) + Offset(0, math.sin(t * 1.7) * 0.3);
    final o = p.faust + r * (kampf ? s.lage * 4 - 1 : s.zug.clamp(0.0, 1.3) * 3) - weg;
    final h = ruhe(_mime!, t)
      ..lid = 0
      ..weg = weg
      ..b = o
      ..hb = Hand.mische(Hand.offen.mit(w: winkel, d: -1, spreiz: 0.5 + 0.3 * math.sin(t * 2.6)), Hand.faust.mit(w: winkel, d: -1), _zu)
      ..eb = p.hoch ? const Offset(0.8, 0.5) : const Offset(0.4, 0.9)
      ..kopf = 0.03 * math.sin(t * 0.9);
    switch (s.phase) {
      case Faustphase.halten:
        h
          ..nick = 0.5
          ..kopf = 0.09
          ..miene = s.zug > FaustSpiel.greift ? 'schief' : 'ruhig';
      case Faustphase.sagt:
        h.miene = s.ding!.miene.isNotEmpty && !_falsch ? s.ding!.miene : (_falsch ? 'schief' : 'staunt');
        if (_falsch) h.kopfweg = Offset(math.sin(_redet * 14) * 2.4 * math.max(0, 1 - _redet), 0);
      case Faustphase.kampf:
        h
          ..a = o + (p.hoch ? const Offset(-8, -6) : const Offset(-10, 1.4))
          ..ha = Hand.faust.mit(w: winkel)
          ..ea = p.hoch ? const Offset(0.8, 0.5) : const Offset(0.1, 1)
          ..kopf = (p.hoch ? 0.05 : -0.12) * _lehnt + math.sin(t * 31) * 0.012 * _lehnt
          ..nick = -0.4 * _lehnt
          ..miene = _lehnt > 0.62 ? 'boese' : 'schief';
      case Faustphase.fertig:
        h
          ..nick = 0.8
          ..miene = widget.szene.text('miene', 'traurig');
      case Faustphase.waehlen:
    }
    if (_redet < 1.3 && s.phase != Faustphase.fertig) h.mund = 0.55 * math.sin(_redet * 10).abs();
    return _zuletzt = _von == null || _ueber >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_ueber));
  }

  void _wechsle() {
    _von = _zuletzt;
    _ueber = 0;
  }

  int? _dingBei(Offset p) {
    final g = Faustplan.stueck * _plan!.mass;
    for (final (i, d) in _spiel.dinge.indexed) {
      if (d.gestrichen || d.id == _spiel.inDerFaust) continue;
      final o = p - _plan!.platz(i) - Offset(0, 1.4 * _plan!.mass);
      if (o.dx.abs() < g.width / 2 + 1 && o.dy.abs() < g.height / 2 + 1) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    lebe();
    final s = _spiel;
    if (s.phase == Faustphase.waehlen || s.phase == Faustphase.halten && !zeigerSichtbar && s.zug == 0 && _dingBei(p) != null) {
      if (_dingBei(p) case final i?) {
        final d = s.dinge[i];
        if (!s.zweites && d.probiert) {
          // Was er schon hatte, sagt er noch einmal.
          return melde(d.text);
        }
        s.nimmZurueck();
        _hand = d.id;
        _griff = _plan!.platz(i) - p;
        Haptics.selection();
        Klang.instanz.spiele('regung_stoff', laut: 0.3);
      }
      return;
    }
    if (s.phase == Faustphase.halten || s.phase == Faustphase.kampf) {
      _haelt = true;
      _griff = zeigerSichtbar ? Offset.zero : _ende - p;
      Haptics.selection();
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_hand != null && (gezogen || zeigerSichtbar) && (p - _faust).distance < 8) _uebergib();
    if (_hand != null || _haelt) lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_hand != null && (kurz || (p - _faust).distance < 14)) {
      _uebergib();
      if (!zeigerSichtbar) _haelt = false;
    }
    if (!zeigerSichtbar) verwerfe();
  }

  @override
  void verwerfe() {
    _hand = null;
    _haelt = false;
  }

  /// Er bekommt es in die Hand und macht sie zu. Das andere Ende hat man selbst.
  void _uebergib() {
    final id = _hand!;
    _hand = null;
    if (!_spiel.gib(id)) return;
    _wechsle();
    _da[id] = 0;
    _falsch = false;
    _ende = _ruht;
    _haelt = true;
    _griff = zeigerSichtbar ? Offset.zero : _ende - _zeiger;
    if (zeigerSichtbar) _zeiger = _ende;
    Haptics.medium();
    Klang.instanz.spiele('regung_stoff', laut: 0.6);
    melde(null);
    setState(() {});
  }

  @override
  bool schritt(double dt) {
    final p = _plan;
    if (p == null) return true;
    final s = _spiel, vorher = s.phase, l = L.of(context);
    _redet += dt;
    _ueber = math.min(1, _ueber + dt / 0.22);
    double hin(double von, double ziel, double tempo) => von + (ziel - von) * (1 - math.exp(-dt * tempo));
    _zu = hin(_zu, s.inDerFaust != null ? 1 : 0, 14);
    _lehnt = hin(_lehnt, s.phase == Faustphase.kampf ? s.will : 0, 8);
    _stoss = hin(_stoss, 0, 5);
    _faust = _mime!.imBild(_haltung.b + _haltung.weg, p.ecke, p.breite);
    if (s.inDerFaust != null) {
      final ziel = _haelt ? _zeiger + _griff : _ruht;
      _ende = Offset.lerp(_ende, ziel, 1 - math.exp(-dt * (_haelt ? 26 : 9)))!;
      s.ziehe(_haelt ? ((_ende - _fest).distance - p.schlaff) / p.weg : 0);
    }
    for (final (i, d) in s.dinge.indexed) {
      final f = 1 - math.exp(-dt * (_hand == d.id ? 30 : 11));
      _orte[d.id] = Offset.lerp(_orte[d.id], _hand == d.id ? _zeiger + _griff : p.platz(i), f)!;
      if (d.id != s.inDerFaust) _da[d.id] = math.min(1, _da[d.id]! + dt * 6);
    }
    for (final was in s.schritt(dt)) {
      switch (was) {
        case Faustereignis.fuehlt:
          Haptics.light();
          Klang.instanz.spiele('regung_stoff', laut: 0.45, tonhoehe: 0.9);
        case Faustereignis.gesagt:
          _sage(s.ding!.text);
          Klang.instanz.spiele('knopf', laut: 0.3);
        case Faustereignis.falsch:
          _falsch = true;
          _sage(s.ding!.falsch.isEmpty ? l.handgriff_faust_falsch : s.ding!.falsch);
          Klang.instanz.spiele('ruettel', laut: 0.25);
        case Faustereignis.los:
          for (final d in s.dinge) {
            if (_da[d.id] == 0) _orte[d.id] = _faust;
          }
          _loslassen();
        case Faustereignis.alle:
          melde(widget.szene.text('danach', l.handgriff_faust_nochmal));
          Klang.instanz.spiele('blatt', laut: 0.4);
        case Faustereignis.kampf:
          Haptics.heavy();
          _redet = 0;
          Klang.instanz.spiele('regung_stuhl', laut: 0.7);
          melde(widget.szene.text('kampf', l.handgriff_faust_kampf));
        case Faustereignis.ruck:
          Haptics.light();
          Klang.instanz.spiele('regung_stuhl', laut: 0.4, tonhoehe: 1.1);
        case Faustereignis.wankt:
          Haptics.medium();
          Klang.instanz.spiele('regung_stoff', laut: 0.6, tonhoehe: 1.3);
        case Faustereignis.gerissen:
          for (final d in s.dinge) {
            if (_da[d.id] == 0) _orte[d.id] = _ende;
          }
          _stoss = 0.8;
          _loslassen();
          Haptics.heavy();
          Klang.instanz.spiele('regung_stuhl', laut: 0.7);
          melde(widget.szene.text('reisst', l.handgriff_faust_reisst));
        case Faustereignis.entglitten || Faustereignis.gekippt:
          final weg = was == Faustereignis.entglitten;
          _stoss = weg ? -1 : 1.2;
          Haptics.heavy();
          Klang.instanz.spiele(weg ? 'regung_stoff' : 'regung_stuhl', laut: 0.8, tonhoehe: weg ? 0.8 : 0.9);
          melde(weg ? widget.szene.text('entgleitet', l.handgriff_faust_entgleitet) : widget.szene.text('kippt', l.handgriff_faust_kippt));
          if (!zeigerSichtbar) _haelt = false;
          _ende = _ruht;
          if (zeigerSichtbar) _zeiger = _ende;
        case Faustereignis.geschafft:
          Haptics.heavy();
          Klang.instanz.spiele('glocke', laut: 0.35, tonhoehe: 1.2);
          zeigeEffekt(_faust, funkeln: true);
          _haelt = false;
          ruheTasten();
          melde(widget.szene.text('haelt').isEmpty ? null : widget.szene.text('haelt'));
      }
    }
    if (s.phase != vorher) {
      _wechsle();
      setState(() {});
    }
    return true;
  }

  void _loslassen() {
    _haelt = false;
    _hand = null;
    if (zeigerSichtbar) {
      final i = _spiel.dinge.indexWhere(_spiel.darf);
      if (i >= 0) _zeiger = _plan!.platz(i);
    }
  }

  void _sage(String t) {
    _redet = 0;
    if (t.isNotEmpty) melde(t);
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), was = _spiel.tipp();
    melde(switch (was) {
      'probier' => l.handgriff_faust_tipp_probier,
      'weniger' => l.handgriff_faust_tipp_weniger,
      'dies' => l.handgriff_faust_tipp_dies,
      'zieh' => l.handgriff_faust_tipp_zieh,
      'halte' => l.handgriff_faust_tipp_halte,
      _ => meldung,
    });
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _fertigKarte = true);

  String? get _hinweis {
    final l = L.of(context), s = _spiel;
    if (!_begonnen) return widget.szene.text('anfang', l.handgriff_faust_hilfe);
    return switch (s.phase) {
      Faustphase.waehlen when s.zweites => widget.szene.text('danach', l.handgriff_faust_nochmal),
      Faustphase.halten when s.fest == 0 && s.dinge.every((d) => !d.probiert) => l.handgriff_faust_zieh,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = _spiel, n = s.dinge.length;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_faust_auftrag),
      stand: s.zweites ? null : l.handgriff_stand(s.dinge.where((d) => d.probiert).length, n),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? _hinweis,
      fertig: s.geschafft ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('faust-fertig')) : null,
      auflage: _fertigKarte ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('faust-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _FaustSzeneState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, voll(z._raum!), ganz, fein);
    final h = z._haltung, m = z._mime!.masse, k = p.breite / 100 * m.mass;

    void ding(int i) {
      final d = s.dinge[i], da = z._da[d.id]!, b = z._bild(i), o = z._orte[d.id]!, traegt = z._hand == d.id, blass = d.gestrichen || !s.zweites && d.probiert && d.id != s.inDerFaust;
      if (da > 0.02) {
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(da * (traegt ? 1.08 : 1));
        if (z.zeigerSichtbar && s.phase == Faustphase.waehlen && z._dingBei(z._zeiger) == i && s.darf(d)) {
          c.drawOval(Rect.fromCenter(center: Offset.zero, width: 17 * p.mass, height: 13 * p.mass), Paint()..color = const Color(0x40FFD682));
        }
        final r = Rect.fromLTWH(-(Faustplan.stueck.width / 2 + _FaustSzeneState._luft) * p.mass, -(6 + _FaustSzeneState._luft) * p.mass, (Faustplan.stueck.width + 2 * _FaustSzeneState._luft) * p.mass, (Faustplan.stueck.height + 2 * _FaustSzeneState._luft) * p.mass);
        c.drawImageRect(b, voll(b), r, blass ? (Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, d.gestrichen ? 0.25 : 0.62)) : fein);
        c.restore();
      }
      if (!traegt) Faustbank.wort(c, d.name, p.platz(i) + Offset(0, 7.9 * p.mass), 16 * p.mass, 2.5 * p.mass, d.gestrichen ? const Color(0x5E3A2C1E) : const Color(0xFF3A2C1E));
    }

    final gibt = s.ding, richtung = z._ende - z._faust;
    z._mime!.male(c, p.ecke, p.breite, h, binde: _FaustSzeneState._tuchfarbe, davor: () {
      // Tisch, Tuch und Band liegen zwischen Leib und Händen.
      c
        ..save()
        ..translate(-h.weg.dx, -h.weg.dy)
        ..translate(50, 50)
        ..scale(1 / k)
        ..translate(-p.ecke.dx - p.breite / 2, -p.ecke.dy - m.hoch * p.breite / 100)
        ..drawImageRect(z._tisch!, voll(z._tisch!), ganz, fein);
      for (var i = 0; i < s.dinge.length; i++) {
        if (s.dinge[i].id != z._hand) ding(i);
      }
      if (gibt != null) _band(c, p, s, gibt, t);
      c.restore();
    });
    if (gibt != null && z._zu > 0.3) {
      _ring(c, z._faust, s, k);
      // Die eigene Hand hält das andere Ende.
      if (z._haelt || s.phase == Faustphase.fertig) {
        c
          ..save()
          ..translate(z._ende.dx, z._ende.dy)
          ..scale(k);
        Mime.hand(c, Offset.zero, Hand.faust.mit(w: math.atan2(-richtung.dx, richtung.dy)));
        c.restore();
      } else {
        maleTippRing(c, z._ende, t, r: 5);
      }
    }
    for (final (i, d) in s.dinge.indexed) {
      if (d.id == z._hand) ding(i);
    }
    if (z.zeigerSichtbar && gibt == null) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _band(Canvas c, Faustplan p, FaustSpiel s, Faustding d, double t) {
    final a = z._faust, e = z._ende, v = e - a, l = math.max(v.distance, 0.01), r = v / l, q = Offset(-r.dy, r.dx), f = Faustbank.farbe(d.form, d.farbe), m = p.breite / 46;
    final lose = math.max(0.0, p.schlaff - l), haengt = (p.hoch ? const Offset(1, 0) : const Offset(0, 1)) * lose * 1.1;
    final zittert = s.phase == Faustphase.kampf ? 0.16 + 0.3 * s.kraft * s.zug.clamp(0.0, 1.0) : 0.05;
    final punkte = [
      for (var i = 0; i <= 24; i++)
        () {
          final u = i / 24, b = 4 * u * (1 - u);
          return Offset.lerp(a, e, u)! + haengt * b + q * (math.sin(t * 38 + u * 9) * zittert * b * (lose > 0 ? 0 : 1));
        }(),
    ];
    // Was hinter der eigenen Hand übrig ist, baumelt.
    final unten = p.hoch ? Offset(math.sin(t * 2.1) * 0.8, 1) : Offset(0.3 + math.sin(t * 2.1) * 0.3, 1), rest = <Offset>[for (var i = 0; i <= 8; i++) e + (r * 5 + q * math.sin(i * 0.5) * 0.7) * (i / 8) + unten * 3.4 * math.pow(i / 8, 2).toDouble()];
    Faustbank.strang(c, [a - r * 2.6, a], d.form, f, m: m);
    final bis = Faustbank.strang(c, punkte, d.form, f, m: m);
    Faustbank.strang(c, rest, d.form, f, m: m, ab: bis);
    final w = rest.last - rest[rest.length - 2];
    Faustbank.ende(c, rest.last, math.atan2(w.dy, w.dx), d.form, f, m: m);
    if (s.phase != Faustphase.kampf) return;
    // Der Knoten in der Mitte, und zwei Striche, zwischen denen er bleiben soll.
    const spanne = 0.36;
    final wild = s.lage.abs() > FaustSpiel.mitte, strich = wild ? const Color(0xFFFFB347) : const Color(0xE6FFFFFF);
    for (final x in const [-1.0, 1.0]) {
      final o = Offset.lerp(a, e, 0.5 + x * spanne * FaustSpiel.mitte)!;
      for (final y in const [-1.0, 1.0]) {
        final von = o + q * y * 3.2 * m, nach = o + q * y * 6 * m;
        c
          ..drawLine(von, nach, Paint()..strokeWidth = 1.1 * m..strokeCap = StrokeCap.round..color = const Color(0x99140C06))
          ..drawLine(von, nach, Paint()..strokeWidth = 0.6 * m..strokeCap = StrokeCap.round..color = strich);
      }
    }
    final o = Offset.lerp(a, e, 0.5 + s.lage * spanne)!;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(math.atan2(r.dy, r.dx))
      ..scale(m);
    Paint farbe(Color f) => Paint()..color = f;
    const gelb = Color(0xFFF2C230), rand = Color(0xFF6B4A08);
    for (final y in const [-1.0, 1.0]) {
      final z = Path()
        ..moveTo(0, 0)
        ..lineTo(-1.4, 4.6 * y)
        ..lineTo(0.2, 3.9 * y)
        ..lineTo(1.6, 4.8 * y)
        ..close();
      c
        ..drawPath(z, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..strokeJoin = StrokeJoin.round..color = rand)
        ..drawPath(z, farbe(gelb));
    }
    final kn = Rect.fromCenter(center: Offset.zero, width: 3, height: 4.4);
    c
      ..drawOval(kn.inflate(0.3), farbe(rand))
      ..drawOval(kn, farbe(const Color(0xFFFFD75A)))
      ..restore();
  }

  /// Wie lange er schon fühlt oder dagegenhält.
  void _ring(Canvas c, Offset o, FaustSpiel s, double k) {
    if (s.fest <= 0 || s.phase == Faustphase.fertig || s.phase == Faustphase.sagt) return;
    final r = Rect.fromCircle(center: o, radius: 11.5 * k);
    c
      ..drawArc(r, 0, 2 * math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5 * k..color = const Color(0x66140C06))
      ..drawArc(r, -math.pi / 2, 2 * math.pi * s.fest, false, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 1.3 * k..color = const Color(0xFFFFD682));
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
