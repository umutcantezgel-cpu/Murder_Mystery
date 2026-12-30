import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/knuell.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'knuell_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Zerknüllte Briefanfänge glatt streichen und den Satz darin finden, der stimmt ([KnuellSpiel]).
class Knuellpapiere extends StatefulWidget {
  const Knuellpapiere({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Knuellpapiere> createState() => _KnuellpapiereState();
}

class _KnuellpapiereState extends HandgriffZustand<Knuellpapiere> {
  late final _spiel = KnuellSpiel(widget.szene);

  /// Für Tests.
  KnuellSpiel get spiel => _spiel;
  Knuellplan get plan => _plan!;
  Knuellplan? _plan;
  ui.Image? _tisch, _bogen;
  List<ui.Image> _seiten = [];
  Map<int, ui.Image> _streifen = {};
  late final _netze = [for (var i = 0; i < _spiel.blaetter.length; i++) Knuellnetz(311 + i * 97)];
  late List<ui.Vertices?> _knaeuel = List.filled(_spiel.blaetter.length, null);

  /// Wo jeder Satz gerade liegt, im großen Brief gemessen, und wie weit er schon vom Blatt zum Brief unterwegs ist.
  final _orte = <int, Offset>{}, _flug = <int, double>{};
  Size? _groesse;
  double? _schriftgrad;
  double _dichte = 2;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;

  /// Wie weit das Blatt vom Tisch in die Mitte gewandert ist, und das, was gerade weggeworfen wird.
  double _kommt = 0, _ordnung = 0, _zuckt = 0, _ruhe = 0, _strich = 1;
  int? _letzterStrich;
  ({int blatt, double t})? _wurf;
  bool _begonnen = false, _ende = false, _gesagtRiss = false, _gesagtGegen = false, _gesagtLies = false, _gesagtOrdne = false;

  static const _luft = 1.5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = MediaQuery.textScalerOf(context).scale(1);
    if (s != _schriftgrad) _groesse = null;
    _schriftgrad = s;
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_tisch, ?_bogen, ..._seiten, ..._streifen.values]) {
      b.dispose();
    }
    for (final v in _knaeuel) {
      v?.dispose();
    }
    _seiten = [];
    _streifen = {};
    _knaeuel = List.filled(_spiel.blaetter.length, null);
  }

  @override
  Object? dingBei(Offset p) => _spiel.phase != Knuellphase.ordnen ? _knaeuelBei(p) : _zeileBei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 40;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Knuellplan(frei, flaeche, _spiel, _schriftgrad ?? 1), d = _dichte = math.min(dichte, 2);
    _spiel.hoch = p.blatt.height / p.blatt.width;
    _wegDamit();
    ui.Image bild(Size g, void Function(Canvas c) male) => rastere(g * einheit * d, (c) {
      c
        ..scale(einheit * d)
        ..translate(g.width / 2, g.height / 2);
      male(c);
    });
    _tisch = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Knuellmaler.tisch(c, p);
    });
    _bogen = bild(p.raum.size + const Offset(_luft * 2, _luft * 2), (c) => Knuellmaler.bogen(c, p));
    _seiten = [for (var i = 0; i < _spiel.blaetter.length; i++) bild(p.blatt, (c) => Knuellmaler.seite(c, p, i))];
    _streifen = {for (final (k, i) in p.schritte.indexed) i: bild(Size(p.breite + _luft * 2, p.hoehen[k] + _luft * 2), (c) => Knuellmaler.streifen(c, p, i))};
    _orte.addAll(p.imBrief(_spiel.folge));
    if (!_begonnen) _zeiger = p.platz(0);
  }

  Size get _px => Size(_seiten.first.width.toDouble(), _seiten.first.height.toDouble());

  /// Das zusammengeknüllte Blatt [i], wie es auf dem Tisch liegt. Es ändert sich nicht, darum gibt es das nur einmal.
  ui.Vertices _knaeuelVon(int i) => _knaeuel[i] ??= _netze[i].baue(Knuellblatt(const {}, fremd: true), blatt: _plan!.blatt, ball: _plan!.ball, px: _px, auf: 0);

  int? _knaeuelBei(Offset p) {
    int? bei;
    var nah = math.max(_plan!.ball * 1.35, 24 / einheit);
    for (final (k, i) in _spiel.plaetze.indexed) {
      final d = (p - _plan!.platz(k)).distance;
      if (_spiel.blaetter[i].erledigt || d > nah) continue;
      nah = d;
      bei = i;
    }
    return bei;
  }

  int? _satzBei(Offset p) {
    final k = _spiel.blatt!, o = p - _plan!.mitte;
    int? bei;
    var nah = 2.6;
    for (final (i, z) in _plan!.zeilen[_spiel.offen!].saetze.indexed) {
      if (k.gestrichen.contains(i)) continue;
      final r = Rect.fromLTRB(-_plan!.blatt.width / 2, z.first.top, _plan!.blatt.width / 2, z.last.bottom), d = r.contains(o) ? 0.0 : math.max(r.top - o.dy, o.dy - r.bottom);
      if (o.dx.abs() > _plan!.blatt.width / 2 || d > nah) continue;
      nah = d;
      bei = i;
    }
    return bei;
  }

  int? _zeileBei(Offset p) {
    for (final i in _spiel.folge) {
      final d = p - (_orte[i] ?? Offset.zero), h = _plan!.hoehen[_plan!.schritte.indexOf(i)];
      if (d.dx.abs() < _plan!.breite / 2 + 1 && d.dy.abs() < h / 2 + _plan!.luecke / 2) return i;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    _ruhe = 0;
    lebe();
    if (_spiel.phase == Knuellphase.ordnen && _ordnung > 0.8) {
      if (_zeileBei(p) case final i? when _spiel.beweglich(i)) {
        _griff = _orte[i]! - p;
        _spiel.halte(i, _spiel.folge.indexOf(i));
        Haptics.selection();
        Klang.instanz.spiele('blatt', laut: 0.3, tonhoehe: 1.3, spuerbar: false);
      }
    }
  }

  @override
  void bewege(Offset p) {
    final a = _zeiger;
    _zeiger = p;
    lebe();
    if (!gedrueckt) return;
    final plan = _plan!;
    switch (_spiel.phase) {
      case Knuellphase.ziehen when _kommt > 0.7:
        final war = _spiel.blatt!.auf;
        _spiel.ziehe(plan.imBlatt(a), plan.imBlatt(p));
        final ist = _spiel.blatt!.auf;
        if (ist > war) _ruhe = 0;
        if ((ist * 7).floor() != (war * 7).floor()) Klang.instanz.spiele('hand_blatt', laut: 0.45, tonhoehe: 0.8 + ist * 0.4, spuerbar: false);
        if (_spiel.phase == Knuellphase.glaetten) Haptics.light();
      case Knuellphase.glaetten:
        final war = _spiel.blatt!.falte;
        _spiel.streiche(plan.imBlatt(a), plan.imBlatt(p));
        if (_spiel.blatt!.falte < war) _ruhe = 0;
        if ((p - a).distance > 0.4) streicht();
        if (_spiel.gegen > 0.3 && !_gesagtGegen) {
          _gesagtGegen = true;
          melde(widget.szene.text('gegen', L.of(context).handgriff_knuell_gegen));
        }
        if (_spiel.phase == Knuellphase.lesen) _glatt();
      case Knuellphase.ordnen:
        if (_spiel.gehoben case final h?) {
          _orte[h] = p + _griff;
          _spiel.halte(h, _platzFuer(h));
        }
      default:
    }
  }

  /// An welchem Platz der gehobene Satz jetzt am nächsten läge.
  int _platzFuer(int satz) {
    final y = _orte[satz]!.dy, ohne = [..._spiel.folge]..remove(satz);
    var platz = 0;
    for (final (k, _) in ohne.indexed) {
      final o = _plan!.imBrief([...ohne]..insert(k + 1, satz))[ohne[k]]!;
      if (y > o.dy) platz = k + 1;
    }
    return platz;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    switch (_spiel.phase) {
      case Knuellphase.tisch when _wurf == null || _wurf!.t > 0.5:
        if (_knaeuelBei(p) case final i? when kurz) _nimm(i);
      case Knuellphase.lesen when kurz && _spiel.blatt!.falte < 0.06:
        if (_spiel.blatt!.fremd) {
          if (((p - _plan!.mitte).dx.abs() < _plan!.blatt.width / 2) && ((p - _plan!.mitte).dy.abs() < _plan!.blatt.height / 2)) _wegMitDem();
        } else if (_satzBei(p) case final i?) {
          _waehle(i);
        }
      case Knuellphase.ordnen when _spiel.gehoben != null:
        if (_spiel.stelle()) {
          Haptics.light();
          Klang.instanz.spiele('zettel', laut: 0.4);
        }
      default:
    }
    lebe();
  }

  @override
  void verwerfe() => _spiel.stelle();

  void _nimm(int i) {
    _spiel.nimm(i);
    _kommt = 0;
    _ruhe = 0;
    Haptics.selection();
    Klang.instanz.spiele('blatt', laut: 0.5, tonhoehe: 0.8);
    setState(() {});
  }

  /// Eben ist das Blatt glatt geworden.
  void _glatt() {
    Haptics.medium();
    Klang.instanz.spiele('zettel', laut: 0.5);
    if (_spiel.blatt!.fremd) {
      melde(_spiel.blatt!.gut);
    } else if (!_gesagtLies) {
      _gesagtLies = true;
      melde(L.of(context).handgriff_knuell_lies);
    }
    setState(() {});
  }

  void _wegMitDem() {
    final i = _spiel.offen!;
    _spiel.beiseite();
    _wirfWeg(i);
  }

  void _wirfWeg(int i) {
    _wurf = (blatt: i, t: 0);
    Klang.instanz.spiele('hand_blatt', laut: 0.6, tonhoehe: 0.75);
    if (_spiel.phase == Knuellphase.fertig || _spiel.phase == Knuellphase.ordnen) ruheTasten();
    setState(() {});
    lebe();
  }

  void _waehle(int i) {
    final nr = _spiel.offen!, k = _spiel.blatt!, s = k.saetze[i];
    if (_spiel.waehle(i)) {
      Haptics.medium();
      Klang.instanz.spiele('faden_reisst', laut: 0.35, tonhoehe: 1.2);
      zeigeEffekt(_plan!.mitte + _plan!.zeilen[nr].saetze[i].first.centerLeft + const Offset(2, 0), funkeln: true);
      _flug[nr] = 0;
      _orte[nr] = _plan!.imBrief(_spiel.folge)[nr]!;
      _wirfWeg(nr);
    } else {
      _gestrichen(i);
    }
    melde(s.sagt.isEmpty ? null : s.sagt);
  }

  void _gestrichen(int i) {
    Haptics.light();
    Klang.instanz.spiele('stift', laut: 0.6);
    _letzterStrich = i;
    _strich = 0;
    _zuckt = 1;
  }

  void _lies() {
    Haptics.selection();
    melde(null);
    _spiel.lies();
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), nr = _spiel.offen, k = _spiel.blatt, gestrichen = {...?k?.gestrichen}, saetze = _spiel.folge.length;
    switch (_spiel.tipp()) {
      case Knuellphase.tisch:
        _kommt = 0;
        Klang.instanz.spiele('blatt', laut: 0.5, tonhoehe: 0.8);
        melde(l.handgriff_knuell_tipp_ziehen);
      case Knuellphase.ziehen:
        _kommt = 1;
        Klang.instanz.spiele('hand_blatt', laut: 0.6);
        melde(l.handgriff_knuell_tipp_glaetten);
      case Knuellphase.glaetten:
        streicht();
        k!.fremd ? melde(k.gut) : melde(l.handgriff_knuell_tipp_lesen);
      case Knuellphase.lesen:
        if (_spiel.folge.length > saetze || k!.fremd) {
          if (!k!.fremd) {
            _flug[nr!] = 0;
            _orte[nr] = _plan!.imBrief(_spiel.folge)[nr]!;
            melde(k.gut);
          }
          _wirfWeg(nr!);
        } else {
          _gestrichen(k.gestrichen.difference(gestrichen).first);
          melde(l.handgriff_knuell_tipp_lesen);
        }
      case Knuellphase.ordnen:
        Klang.instanz.spiele('zettel', laut: 0.4);
        if (_spiel.phase == Knuellphase.ordnen) melde(l.handgriff_knuell_tipp_ordnen);
      default:
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final phase = _spiel.phase, fest = _spiel.fest, zu = _spiel.fertig, ruhig = MediaQuery.disableAnimationsOf(context);
    var lebt = false;
    double hin(double a, double b, double k) {
      final n = a + (b - a) * (1 - math.exp(-dt * (ruhig ? 30 : k)));
      if ((n - b).abs() < 0.002) return b;
      lebt = true;
      return n;
    }

    if (_spiel.schritt(dt)) {
      Haptics.heavy();
      Klang.instanz.spiele('faden_reisst', laut: 0.7, tonhoehe: 0.8);
      if (!_gesagtRiss) {
        _gesagtRiss = true;
        melde(widget.szene.text('reisst', L.of(context).handgriff_knuell_riss));
      }
    }
    _kommt = hin(_kommt, _spiel.offen == null ? 0 : 1, 8);
    _zuckt = hin(_zuckt, 0, 3);
    if (_strich < 1) {
      _strich = math.min(1, _strich + dt * 2.6);
      lebt = true;
    }
    if (_wurf case (:final blatt, :final t)?) {
      _wurf = t >= 1 ? null : (blatt: blatt, t: math.min(1, t + dt / (ruhig ? 0.2 : 0.75)));
      lebt = true;
    }
    for (final MapEntry(key: i, value: t) in _flug.entries.toList()) {
      if (t < 1) {
        _flug[i] = math.min(1, t + dt / (ruhig ? 0.1 : 0.7));
        lebt = true;
        if (_flug[i] == 1) Klang.instanz.spiele('zettel', laut: 0.3, spuerbar: false);
      }
    }
    final gross = _spiel.phase.index >= Knuellphase.ordnen.index && _wurf == null && _flug.values.every((t) => t >= 1);
    if (gross && _ordnung == 0) {
      if (!_gesagtOrdne && !_spiel.geschafft) {
        _gesagtOrdne = true;
        melde(L.of(context).handgriff_knuell_ordne);
      }
      setState(() {});
    }
    _ordnung = hin(_ordnung, gross ? 1 : 0, 5);
    final soll = _plan!.imBrief(_spiel.sicht);
    for (final i in _spiel.folge) {
      if (i == _spiel.gehoben) continue;
      final a = _orte[i] ?? soll[i]!, b = soll[i]!;
      _orte[i] = Offset(hin(a.dx, b.dx, 14), hin(a.dy, b.dy, 14));
    }
    if (_spiel.phase == Knuellphase.vorlesen && (phase != Knuellphase.vorlesen || _spiel.fest != fest || meldung == null) && _spiel.folge[_spiel.fest] == _spiel.fest) {
      final satz = _spiel.blaetter[_spiel.fest].satz;
      if (meldung != satz) melde(satz);
    }
    if (phase == Knuellphase.vorlesen && _spiel.phase == Knuellphase.ordnen) {
      Haptics.medium();
      Klang.instanz.spiele('stock', laut: 0.4);
      _zuckt = 1;
      final frueh = _spiel.blaetter[_spiel.stockt!].frueh;
      melde(frueh.isEmpty ? L.of(context).handgriff_knuell_stockt : frueh);
    }
    if (_spiel.fest != fest) Klang.instanz.spiele('stiftsitz', laut: 0.3, spuerbar: false);
    if (_spiel.geschafft && phase != Knuellphase.fertig) {
      Haptics.medium();
      Klang.instanz.spiele('feder', laut: 0.6);
      // Unten wird jetzt unterschrieben.
      melde(null);
    }
    if (_spiel.phase != phase || _spiel.fertig != zu) setState(() {});
    _ruhe += dt;
    // Wer nicht weiß, wohin mit den Händen, sieht nach einer Weile Pfeile.
    final zeigt = _spiel.phase == Knuellphase.ziehen || _spiel.phase == Knuellphase.glaetten;
    return lebt || zeigt || _spiel.phase == Knuellphase.lesen && _spiel.blatt!.falte > 0.002 || _spiel.phase == Knuellphase.vorlesen || _spiel.geschafft && !_spiel.fertig;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: _spiel.phase.index < Knuellphase.ordnen.index ? '${_spiel.erledigt} / ${_spiel.blaetter.length}' : null,
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft || _spiel.phase == Knuellphase.vorlesen ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_knuell_hilfe)),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('knuell-fertig'))
          : _spiel.phase == Knuellphase.ordnen && _ordnung > 0
          ? HandgriffFertig(l.handgriff_knuell_vorlesen, _lies, schluessel: const Key('knuell-lies'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('knuell-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KnuellpapiereState z;
  final bool ruhig;

  KnuellSpiel get spiel => z._spiel;
  Knuellplan get p => z._plan!;

  void _bild(Canvas c, ui.Image b, Offset o, {double k = 1, double dreht = 0}) {
    final d = k / (z.einheit * z._dichte);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreht)
      ..scale(d)
      ..drawImage(b, Offset(-b.width / 2, -b.height / 2), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  void _netz(Canvas c, int i, ui.Vertices v) {
    final s = ui.ImageShader(z._seiten[i], TileMode.clamp, TileMode.clamp, Matrix4.identity().storage, filterQuality: FilterQuality.medium);
    c.drawVertices(v, BlendMode.modulate, Paint()..shader = s);
    s.dispose();
  }

  @override
  void paint(Canvas c, Size size) {
    final t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(z._tisch!, Offset.zero & Size(z._tisch!.width.toDouble(), z._tisch!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..scale(z.einheit);
    for (final (k, i) in spiel.plaetze.indexed) {
      final b = spiel.blaetter[i];
      if (b.erledigt || i == spiel.offen) continue;
      final o = p.platz(k), hebt = !ruhig && spiel.phase == Knuellphase.tisch && (z._zeiger - o).distance < p.ball && !z.finger ? 0.5 : 0.0;
      c
        ..save()
        ..translate(o.dx, o.dy - hebt);
      _ballSchatten(c, hebt);
      _netz(c, i, z._knaeuelVon(i));
      c.restore();
    }
    Knuellmaler.rotstift(c, p, ruhig ? 0 : math.sin(z._zuckt * math.pi) * (1 - z._ordnung));
    _brief(c);
    if (spiel.offen case final i?) _offenes(c, i, t);
    if (z._wurf case final w?) _wurf(c, w.blatt, w.t);
    _fliegende(c);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _ballSchatten(Canvas c, double hebt) => c.drawOval(
    Rect.fromCenter(center: Offset(0.9 + hebt, 1.4 + hebt * 1.6), width: p.ball * 2.1, height: p.ball * 1.9),
    Paint()
      ..color = const Color(0x771A0E08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
  );

  void _offenes(Canvas c, int i, double t) {
    final b = spiel.blaetter[i], platz = p.platz(spiel.plaetze.indexOf(i)), k = Curves.easeOut.transform(z._kommt), o = Offset.lerp(platz, p.mitte, k)!, glatt = spiel.phase == Knuellphase.lesen;
    c
      ..save()
      ..translate(o.dx, o.dy);
    Knuellmaler.schatten(c, p, b, b.auf, hebt: math.sin(k * math.pi) * 2);
    final v = z._netze[i].baue(b, blatt: p.blatt, ball: p.ball * (1 + 0.5 * k), px: z._px);
    _netz(c, i, v);
    v.dispose();
    if (b.auf >= 1) {
      for (var n = 0; n < math.min(b.risse, 5); n++) {
        Knuellmaler.band(c, p, i, n);
      }
    }
    if (glatt && !b.fremd) {
      final zeilen = p.zeilen[i].saetze;
      if (z.zeigerSichtbar || !z.finger) {
        if (z._satzBei(z._zeiger) case final n?) {
          final r = zeilen[n].reduce((a, e) => a.expandToInclude(e));
          c.drawRRect(RRect.fromRectAndRadius(r.inflate(1), const Radius.circular(1)), Paint()..color = const Color(0x44F2C74E));
        }
      }
      for (final n in b.gestrichen) {
        Knuellmaler.strich(c, zeilen[n], n == z._letzterStrich ? z._strich : 1);
      }
    }
    if (z._ruhe > 2.2 && k > 0.95 && !z.gedrueckt || z._ruhe > 5) {
      final a = ((z._ruhe - 2.2) / 0.6).clamp(0.0, 1.0);
      if (spiel.phase == Knuellphase.ziehen) Knuellmaler.pfeile(c, p.ball * 1.5 + p.blatt.width * 0.24 * (1 + b.auf), ruhig ? 0.8 : t, a);
      if (spiel.phase == Knuellphase.glaetten) Knuellmaler.pfeile(c, p.blatt.shortestSide * 0.46, ruhig ? 0.8 : t, a);
    }
    c.restore();
  }

  /// Was ausgedient hat, wird wieder zum Knäuel und fliegt vom Tisch.
  void _wurf(Canvas c, int i, double t) {
    final b = spiel.blaetter[i], zu = (t / 0.4).clamp(0.0, 1.0), weg = Curves.easeIn.transform(((t - 0.3) / 0.7).clamp(0.0, 1.0));
    final o = Offset.lerp(p.mitte, Offset(p.hoch ? p.g.width + 8 : -9, p.mitte.dy - p.g.height * 0.1), weg)! - Offset(0, math.sin(weg * math.pi) * 9);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(weg * 3);
    final v = z._netze[i].baue(_zerknuellt, blatt: p.blatt, ball: p.ball * 1.3, px: z._px, auf: 1 - Curves.easeInOut.transform(zu));
    if (weg < 0.1) Knuellmaler.schatten(c, p, _zerknuellt, 1 - zu);
    if (b.erledigt) _netz(c, i, v);
    v.dispose();
    c.restore();
  }

  static final _zerknuellt = Knuellblatt(const {}, fremd: true);

  void _brief(Canvas c) {
    final a = z._ordnung;
    if (spiel.folge.isEmpty && a == 0 && spiel.saetze < 1) return;
    final (m, k) = p.brief(Curves.easeInOut.transform(a));
    _bild(c, z._bogen!, m, k: k, dreht: (p.hoch ? -0.04 : 0.05) * (1 - a));
    final gelesen = spiel.zeile;
    for (final i in [...spiel.folge.where((i) => i != spiel.gehoben), ?spiel.gehoben]) {
      if ((z._flug[i] ?? 1) < 1) continue;
      final hoch = i == spiel.gehoben, o = p.zu(z._orte[i]!, Curves.easeInOut.transform(a)), stockt = spiel.stockt == i;
      if (hoch) {
        final h = p.hoehen[p.schritte.indexOf(i)];
        c.drawRect(
          Rect.fromCenter(center: o + const Offset(1.2, 2), width: p.breite, height: h),
          Paint()
            ..color = const Color(0x55201008)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
        );
      }
      _bild(c, z._streifen[i]!, o - (hoch ? const Offset(0, 0.6) : Offset.zero), k: k, dreht: hoch ? 0.012 : math.sin(i * 2.3 + 1) * 0.012 * (1 - (spiel.folge.indexOf(i) < spiel.fest || spiel.geschafft ? 1 : 0)));
      final r = Rect.fromCenter(center: o, width: p.breite * k, height: p.hoehen[p.schritte.indexOf(i)] * k);
      if (stockt) {
        c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.5), const Radius.circular(0.8)), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = Knuellmaler.rot);
      }
      // Der Finger, der beim Vorlesen mitgeht.
      if (gelesen case (final f, final t)? when spiel.folge[f] == i) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left + 1, r.bottom - 1.1, (r.width - 2) * t, 0.7), const Radius.circular(0.35)), Paint()..color = const Color(0xCCDE8A3C));
      }
    }
    if (spiel.geschafft) {
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..scale(k);
      Knuellmaler.unterschrift(c, p, spiel.szene.text('unterschrift'), Curves.easeInOut.transform((spiel.vorbei / 1.1).clamp(0.0, 1.0)));
      c.restore();
    }
  }

  /// Der richtige Satz löst sich vom Blatt und segelt zum Brief.
  void _fliegende(Canvas c) {
    for (final MapEntry(key: i, value: t) in z._flug.entries) {
      if (t >= 1) continue;
      final b = spiel.blaetter[i], n = b.saetze.indexWhere((s) => s.stimmt), r = p.zeilen[i].saetze[n].reduce((a, e) => a.expandToInclude(e)), u = Curves.easeInOutCubic.transform(t);
      final (_, k) = p.brief(0);
      final ziel = p.zu(z._orte[i]!, 0), voll = math.min(1.0, p.blatt.width / p.breite);
      _bild(c, z._streifen[i]!, Offset.lerp(p.mitte + Offset(0, r.center.dy), ziel, u)! - Offset(0, math.sin(u * math.pi) * 5), k: voll + (k - voll) * u, dreht: math.sin(u * math.pi) * 0.12);
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
