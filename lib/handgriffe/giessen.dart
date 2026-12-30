import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/blumentopf.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart' show farbeAus, rastere;
import 'giessen_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine vertrocknete Pflanze gießen und sehen, was das Wasser freispült ([GiessSpiel]).
class Giessen extends StatefulWidget {
  const Giessen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Giessen> createState() => _GiessState();
}

class _GiessState extends HandgriffZustand<Giessen> {
  late final _spiel = GiessSpiel(widget.szene);

  /// Für Tests.
  GiessSpiel get spiel => _spiel;
  Topfplan get plan => _plan!;
  Topfplan? _plan;
  ui.Image? _raum, _trocken, _nass, _blatt, _kanne, _klumpen;
  (Float32List, Float32List)? _gitter;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  Topffund? _fasst, _fund;
  bool _begonnen = false, _ende = false;

  /// Auf welcher Seite des Strahls die Kanne schwebt: 1 rechts, -1 links.
  double _seite = 1, _seiteSoll = 1, _klang = -1;

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _werfWeg();
    _spiel.dispose();
    super.dispose();
  }

  void _werfWeg() {
    for (final b in [_raum, _trocken, _nass, _blatt, _kanne, _klumpen]) {
      b?.dispose();
    }
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 30;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final alt = _plan, p = _plan = Topfplan(frei), d = math.min(dichte, 2.0) * einheit;
    _zeiger = alt == null ? p.ort(_spiel.ziel) : p.ort(alt.erde(_zeiger));
    _werfWeg();
    _raum = rastere(pixel * math.min(dichte, 2), (c) {
      c.scale(d);
      Blumentopf.raum(c, flaeche, p);
    });
    final g = Size(p.rx * 2, p.ry * 2);
    ui.Image erde({required bool nass}) => rastere(g * d, (c) {
      c.scale(d);
      Blumentopf.erde(c, g, p.m, nass: nass);
    });
    _trocken = erde(nass: false);
    _nass = erde(nass: true);
    _gitter = Blumentopf.gitter(p, Size(_nass!.width.toDouble(), _nass!.height.toDouble()));
    final b = p.m * d * 0.75;
    _blatt = rastere(Size(11 * b, 7 * b), (c) {
      c
        ..scale(b)
        ..translate(0.5, 3.5);
      Blumentopf.blaettchen(c);
    });
    final k = p.m * d;
    _kanne = rastere(Size(34 * k, 30 * k), (c) {
      c
        ..scale(k)
        ..translate(3, 13);
      Blumentopf.kanne(c);
    });
    _klumpen = rastere(Size(5 * 2 * k, 3.6 * 2 * k), (c) {
      c
        ..scale(2 * k)
        ..translate(2.5, 1.8);
      maleFundstueck(c, 'erdklumpen', 4, farbe: const Color(0xFF8A6E50));
    });
  }

  /// Wohin das Wasser fällt, wenn der Finger bei [p] liegt: ein Stück darüber, damit man es sieht.
  /// Wer auf die Erde drückt, trifft sie auch.
  Offset _ziel(Offset p) {
    final hier = _plan!.erde(p), z = finger ? _plan!.erde(p - Offset(0, 4.5 * _plan!.m)) : hier;
    return hier.distance <= 1 && z.distance > 0.92 ? z / z.distance * 0.92 : z;
  }

  Topffund? _bei(Offset p) {
    Topffund? naechster;
    var weit = double.infinity;
    for (final f in _spiel.funde) {
      if (!f.greifbar) continue;
      final r = _plan!.griff(f), d = (r.center - p).distance;
      if (r.inflate(finger ? rand * 0.4 : 0.6 * _plan!.m).contains(p) && d < weit) {
        naechster = f;
        weit = d;
      }
    }
    return naechster;
  }

  Offset? _getippt;

  @override
  Object? get getippt => _getippt;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  bool get springt => _spiel.satt;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    _fasst = _bei(p);
    if (_fasst == null && !_spiel.satt) {
      _spiel
        ..ziele(_ziel(p))
        ..giesse(true);
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!_spiel.hilft || gedrueckt) _spiel.ziele(_ziel(p));
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _spiel.giesse(false);
    final f = _fasst;
    _fasst = null;
    if (f != null && _bei(p) == f) _nimm(f);
  }

  @override
  void verwerfe() {
    _fasst = null;
    _spiel.giesse(false);
  }

  void _nimm(Topffund f) {
    Haptics.medium();
    Klang.instanz.spiele('erfolg', laut: 0.5);
    ruheTasten();
    melde(null);
    setState(() => _fund = f);
  }

  void _sichere() {
    final f = _fund!;
    Klang.instanz.spiele('stempel', laut: 0.6);
    _spiel.nimm(f);
    zeigeEffekt(_plan!.griff(f).center, funkeln: true);
    setState(() => _fund = null);
  }

  @override
  bool schritt(double dt) {
    final l = L.of(context), fertig = _spiel.fertig;
    if (_fund != null || _ende) return false;
    for (final was in _spiel.schritt(dt)) {
      switch (was) {
        case Giessereignis.daneben:
          melde(l.handgriff_giessen_daneben);
        case Giessereignis.ueberlaufen:
          Haptics.light();
          Klang.instanz.spiele('hand_platsch', laut: 0.35, tonhoehe: 1.3);
          melde(l.handgriff_giessen_ueber);
        case Giessereignis.woanders:
          zeigeEffekt(_plan!.ort(_spiel.trockenste));
          melde(l.handgriff_giessen_tipp);
        case Giessereignis.leer:
          melde(l.handgriff_giessen_leer);
        case Giessereignis.zerfallen:
          Haptics.light();
          Klang.instanz.spiele('hand_platsch', laut: 0.3, tonhoehe: 1.7);
        case Giessereignis.satt:
          Haptics.medium();
          Klang.instanz.spiele('erfolg', laut: 0.6);
          melde(_spiel.alles ? null : l.handgriff_giessen_satt);
      }
    }
    if (_spiel.hilft) _zeiger = _plan!.ort(_spiel.ziel);
    // Mit Platz daneben kommt die Kanne von außen und verdeckt die Pflanze nicht. Auf einem schmalen Bild kommt sie von innen.
    final aussen = flaeche.width > _plan!.rx * 3.2;
    if (_spiel.ziel.dx.abs() > 0.2) _seiteSoll = (_spiel.ziel.dx > 0) == aussen ? 1 : -1;
    _seite += (_seiteSoll - _seite).clamp(-dt * 6, dt * 6);
    final laut = _spiel.strom < 0.05 ? 0.0 : 0.3 + 0.35 * _spiel.strom, hell = _spiel.trifft ? 1.15 - 0.25 * math.min(1.0, _spiel.steht * 12) : 1.4;
    if ((laut + hell - _klang).abs() > 0.05) {
      _klang = laut + hell;
      Klang.instanz.dauertoene({if (laut > 0) 'quelle_brunnen': (laut: laut, tonhoehe: hell)});
    }
    if (_spiel.fertig && !fertig) {
      zeigeEffekt(_plan!.ort(const Offset(0, -0.5)) - Offset(0, 22 * _plan!.m), funkeln: true);
      setState(() {});
    }
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), f = _spiel.tipp();
    _getippt = f == null ? null : _plan!.griff(f).center;
    if (_getippt case final p?) zeigeEffekt(p);
    melde(_spiel.satt ? l.handgriff_giessen_tipp_fund : l.handgriff_giessen_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), fund = _fund;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      stand: _spiel.funde.isEmpty ? null : l.handgriff_stand(_spiel.funde.where((f) => f.gefunden).length, _spiel.funde.length),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.fertig ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      tasten: [HandgriffTaste(l.handgriff_tasten_zielen), HandgriffTaste.druck(_spiel.satt ? l.handgriff_tasten_nehmen : l.handgriff_tasten_giessen)],
      meldung: meldung ?? (_begonnen ? null : l.handgriff_giessen_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('giessen-fertig'), nochWas: _spiel.funde.any((f) => f.greifbar)) : null,
      auflage: fund != null
          ? HandgriffAuflage(
              key: ValueKey(fund.id),
              titel: fund.angaben.text('name', fund.angaben.text('titel')),
              text: fund.angaben.text('text'),
              bild: FundBild(fund.was, 3, farbe: farbeAus(fund.angaben.text('farbe'))),
              knopf: l.handgriff_sichern,
              onKnopf: _sichere,
            )
          : _ende
          ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis))
          : null,
      szene: spielflaeche(flaechenKey: const Key('giessen-flaeche'), cursor: SystemMouseCursors.precise, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _GiessState z;

  static Rect _ganz(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value, glatt = Paint()..filterQuality = FilterQuality.medium;
    c
      ..drawImageRect(z._raum!, _ganz(z._raum!), Offset.zero & size, glatt)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..save()
      ..clipPath(Path()..addOval(p.boden))
      ..drawImageRect(z._trocken!, _ganz(z._trocken!), p.boden, glatt)
      ..restore();
    Blumentopf.feucht(c, p, spiel, z._nass!, z._gitter!, t);
    // Vom Rand fällt ein Schatten auf die Erde.
    c
      ..save()
      ..clipPath(Path()..addOval(p.boden))
      ..drawOval(p.boden.inflate(0.6 * m).shift(Offset(0.8 * m, 1.1 * m)), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4 * m..color = const Color(0x44180A04))
      ..restore();
    Blumentopf.bahnen(c, p, spiel.ueber);
    final trifft = spiel.trifft, nach = p.ort(spiel.ziel);
    // Was hinten liegt, zuerst. Die Pflanze wächst hinter der Mitte.
    final dinge = <(double, VoidCallback)>[
      for (final k in spiel.klumpen) (k.ort.dy, () => Blumentopf.klumpen(c, p, k, z._klumpen!)),
      for (final f in spiel.funde) (f.ort.dy + 0.01, () => Blumentopf.fund(c, p, f, t)),
      (-0.5, () => Blumentopf.pflanze(c, p, spiel.kraft, z._blatt!, t)),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, male) in dinge) {
      male();
    }
    if (!spiel.satt || spiel.kipp > 0) {
      final an = z._fasst != null || z._bei(z._zeiger) != null;
      if (spiel.strom < 0.05 && !z.finger && !an) {
        c.drawOval(Rect.fromCenter(center: nach, width: 6 * m, height: 2.7 * m), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3 * m..color = Color.fromRGBO(255, 240, 205, (trifft ? 0.5 : 0.2) + 0.2 * math.sin(t * 4)));
      }
      // Beim Holen verschwindet die Kanne kurz zur Seite.
      final fort = math.sin(spiel.holt.clamp(0.0, 1.0) * math.pi), k = Curves.easeInOut.transform(spiel.kipp), s = z._seite, brause = nach + Offset(3.2 * s * m + fort * 70 * m * s, (-13 - 2 * (1 - k)) * m + math.sin(t * 1.6) * 0.2 * m);
      if (spiel.strom > 0) Blumentopf.strahl(c, p, brause, nach, spiel.strom, t, trifft: trifft);
      c
        ..save()
        ..translate(brause.dx, brause.dy)
        ..scale(s.abs() < 0.08 ? 0.08 : s, 1)
        ..rotate(0.12 - 0.62 * k)
        ..drawImageRect(z._kanne!, _ganz(z._kanne!), Rect.fromLTWH(-3 * m, -13 * m, 34 * m, 30 * m), glatt)
        ..restore();
    }
    if (z.zeigerSichtbar && (spiel.satt && (!spiel.fertig || spiel.funde.any((f) => f.greifbar)) || z._bei(z._zeiger) != null)) maleZeiger(c, z._zeiger, an: z._bei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
