import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kasten.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'sicherungen_spiel.dart';
import 'zustand.dart';

/// Am Sicherungskasten ausprobieren, was zusammen laufen darf, bevor es knallt ([SicherungenSpiel]).
class Sicherungskasten extends StatefulWidget {
  const Sicherungskasten({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Sicherungskasten> createState() => _SicherungskastenState();
}

class _SicherungskastenState extends HandgriffZustand<Sicherungskasten> {
  late final _spiel = SicherungenSpiel(widget.szene);

  /// Für Tests.
  SicherungenSpiel get spiel => _spiel;
  Kastenplan get plan => _plan;
  late final _knall = [for (final f in widget.szene['knall'] as List? ?? const []) '$f'];
  late final _stellung = List.filled(_spiel.verbraucher.length, 0.0), _glanz = List.filled(_spiel.verbraucher.length, 0.0);
  late Kastenplan _plan;
  ui.Image? _wand;
  Size? _groesse;
  bool _begonnen = false, _ende = false, _dreht = false;
  double _hell = 0, _laut = -1, _winkel = 0;
  Offset _maus = Offset.zero;

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _wand?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _maus;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Kastenplan(frei, flaeche, _spiel.verbraucher.length);
    _maus = _plan.schalter(0);
    final d = math.min(dichte, 2.0);
    _wand?.dispose();
    _wand = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Kastenbild.wand(c, flaeche, _plan, _spiel);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void druecke(Offset p) {
    _maus = p;
    _dreht = (p - _plan.sicherung).distance < _plan.sockel * 1.8;
    _winkel = (p - _plan.sicherung).direction;
  }

  @override
  void bewege(Offset p) {
    _maus = p;
    if (!gedrueckt || !_dreht || _spiel.heil) return;
    final w = (p - _plan.sicherung).direction;
    var d = w - _winkel;
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    _winkel = w;
    _schraube(d);
  }

  void _schraube(double w) {
    final vorher = _spiel.gedreht;
    _spiel.drehe(w);
    if ((vorher * 9).floor() != (_spiel.gedreht * 9).floor()) Klang.instanz.spiele('rasten', laut: 0.4);
    if (vorher < 0.5 && _spiel.gedreht >= 0.5) Haptics.light();
    if (_spiel.heil) {
      Haptics.medium();
      Klang.instanz.spiele('stufe', laut: 0.7);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (!kurz || _spiel.geschafft) return;
    if (_dreht) {
      // Wer nur tippt, dreht auch, ein Stück nach dem anderen.
      if (!_spiel.heil) _schraube(math.pi * 0.62);
      return;
    }
    final i = _plan.bei(p);
    if (i == null) return;
    if (!_begonnen) setState(() => _begonnen = true);
    Haptics.light();
    Klang.instanz.spiele('schalter', laut: 0.7);
    final text = _spiel.schalte(i);
    if (text != null && text.isNotEmpty) melde(text);
    setState(() {});
  }

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    switch (_spiel.schritt(dt)) {
      case Stromereignis.knall:
        Haptics.heavy();
        Klang.instanz.spiele('knall', laut: 0.6);
        melde(_knall.isEmpty ? L.of(context).handgriff_sicherungen_knall : _knall[(_spiel.geknallt - 1) % _knall.length]);
      case Stromereignis.geschafft:
        ruheTasten();
        Haptics.medium();
        Klang.instanz.spiele('stock', laut: 0.7);
        zeigeEffekt(_plan.anzeige, funkeln: true);
      case Stromereignis.nichts:
    }
    var hell = 0.0;
    for (var i = 0; i < _stellung.length; i++) {
      _stellung[i] += ((_spiel.an[i] ? 1 : 0) - _stellung[i]) * math.min(1, dt * 16);
      _glanz[i] += ((_spiel.leuchtet(i) ? 1 : 0) - _glanz[i]) * math.min(1, dt * (_spiel.heil ? 7 : 30));
      hell += _glanz[i] * (_spiel.verbraucher[i].id == 'treppe' ? 0.6 : 0.13);
    }
    _hell += (math.min(1, hell) - _hell) * math.min(1, dt * 9);
    final laut = _spiel.strom == 0 ? 0.0 : (0.08 + 0.022 * _spiel.strom).clamp(0.0, 0.5);
    if ((laut - _laut).abs() > 0.03) {
      _laut = laut;
      laut == 0 ? Klang.instanz.dauertoene() : Klang.instanz.dauertoene({'quelle_brummen': (laut: laut, tonhoehe: 1)});
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (!_spiel.heil) {
      melde(L.of(context).handgriff_sicherungen_drehen);
    } else {
      _spiel.tipp();
    }
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      stand: '${_spiel.laufen}/${_spiel.anzahl}',
      meldung: meldung ?? (_begonnen ? null : l.handgriff_sicherungen_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('sicherungen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('sicherungen-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SicherungskastenState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan, w = z._wand!, t = ruhig ? 0.0 : z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(w, Rect.fromLTWH(0, 0, w.width.toDouble(), w.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    Kastenbild.nadel(c, p, spiel, t);
    Kastenbild.licht(c, z.flaeche, p, z._hell, t);
    for (var i = 0; i < p.zahl; i++) {
      Kastenbild.schild(c, p, i, spiel.verbraucher[i].id, z._glanz[i], t);
      Kastenbild.schalter(c, p, i, z._stellung[i], blick: z.zeigerSichtbar && p.bei(z._maus) == i);
    }
    Kastenbild.sicherung(c, p, spiel, t);
    final g = spiel.gezeigt;
    if (g != null) maleTippRing(c, p.schalter(g), t, r: 7 * p.m);
    if (!ruhig) Kastenbild.blitz(c, z.flaeche, spiel.seitKnall);
    Kastenbild.funken(c, p, ruhig ? 9 : spiel.seitKnall);
    if (z.zeigerSichtbar && p.bei(z._maus) == null) maleZeiger(c, z._maus);
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
