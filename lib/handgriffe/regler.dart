import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/mischpult.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'regler_spiel.dart';
import 'zustand.dart';

/// Ein Mischpult, eine Uhr und ein Regler, der lange nicht mehr oben war ([ReglerSpiel]).
class Reglerfahrt extends StatefulWidget {
  const Reglerfahrt({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Reglerfahrt> createState() => _ReglerState();
}

class _ReglerState extends HandgriffZustand<Reglerfahrt> {
  late final _spiel = ReglerSpiel(widget.szene);

  /// Für Tests.
  ReglerSpiel get spiel => _spiel;
  Pultplan? _plan;
  ui.Image? _bild;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;
  double _rast = 0, _laut = -1;

  List<String> get _schilder => switch (widget.szene.worte('schilder')) {
    final s when s.isNotEmpty => s,
    _ => const ['1', '2', '3', '4', '5'],
  };

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _bild?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 20;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Pultplan(frei, _schilder.length), d = math.min(dichte, 2.0);
    _zeiger = p.griff(0);
    _bild?.dispose();
    _bild = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Mischpult.pult(c, flaeche, p, _schilder);
    });
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    // Der Weg ist schmal, darum gilt auch, was daneben liegt.
    if (zeigerSichtbar || _spiel.geschafft || (p.dx - _plan!.schlitze.last).abs() > math.max(rand * 1.4, 9 * _plan!.m) || !_plan!.feld.inflate(rand).contains(p)) return;
    _fass();
  }

  void _fass() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.fass();
    lebe();
  }

  @override
  void bewege(Offset p) {
    final d = p - _zeiger;
    _zeiger = p;
    if (zeigerSichtbar && !gedrueckt) {
      if (!_begonnen) setState(() => _begonnen = true);
      _spiel.schiebe(-d.dy / _plan!.weg);
      // Der Zeiger selbst bleibt liegen, bewegt wird der Regler.
      _zeiger = _plan!.feld.center;
      return lebe();
    }
    if (_spiel.inHand) _spiel.schiebe(-d.dy / _plan!.weg);
  }

  @override
  void lasse(Offset p, {required bool kurz}) => _spiel.lasse();

  @override
  void verwerfe() => _spiel.lasse();

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig, von = _spiel.stand;
    for (final was in _spiel.schritt(dt)) {
      switch (was) {
        case Reglerereignis.tick:
          Klang.instanz.spiele('ticken', laut: 0.4);
        case Reglerereignis.hoert:
          if (widget.szene.text('hoert') case final t when t.isNotEmpty) melde(t);
        case Reglerereignis.pfeift:
          Haptics.heavy();
          Klang.instanz.einmal('szene_rueckkopplung', laut: 0.4);
          melde(widget.szene.text('pfeift', L.of(context).handgriff_regler_pfeift));
        case Reglerereignis.nochmal:
          Haptics.medium();
          melde(widget.szene.text('nochmal', L.of(context).handgriff_regler_nochmal));
        case Reglerereignis.geschafft:
          ruheTasten();
          Haptics.heavy();
          Klang.instanz.einmal('szene_rotlicht', laut: 0.5);
          melde(null);
      }
    }
    // Er rastet nicht, er rupft.
    if ((_rast += (_spiel.stand - von).abs()) > 0.06) {
      _rast = 0;
      Haptics.selection();
      Klang.instanz.spiele('stock', laut: 0.12, tonhoehe: 1.8, spuerbar: false);
    }
    // Man hört, was die Nadel zeigt.
    final laut = (_spiel.nadel * 0.9).clamp(0.0, 1.0);
    if ((laut - _laut).abs() > 0.03) {
      _laut = laut;
      Klang.instanz.dauertoene({if (laut > 0.03) 'quelle_schlafatem': (laut: laut, tonhoehe: 1.12)});
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return !_spiel.fertig;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    melde(L.of(context).handgriff_regler_tipp);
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
      meldung: meldung ?? (_begonnen ? null : l.handgriff_regler_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('regler-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('regler-flaeche'), cursor: SystemMouseCursors.resizeUpDown, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ReglerState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, m = p.m, t = z.zeit.value;
    c
      ..drawImageRect(z._bild!, Rect.fromLTWH(0, 0, z._bild!.width.toDouble(), z._bild!.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Mischpult.nadel(c, p, spiel);
    Mischpult.sekundenzeiger(c, p, spiel.sekunde);
    final o = p.griff(spiel.stand) + Offset(math.sin(t * 61) * 0.18 * spiel.last * m, 0);
    if (!z._begonnen || z.zeigerSichtbar && !spiel.geschafft) {
      final k = 0.5 + 0.5 * math.sin(t * 4), licht = Color.fromRGBO(255, 226, 170, 0.3 + 0.4 * k);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 8.4 * m, height: 11.2 * m), Radius.circular(2 * m)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.45 * m..color = licht);
      if (!z._begonnen) {
        final y = o.dy - (10 + 1.6 * k) * m;
        c.drawPath(Path()..addPolygon([Offset(o.dx - 1.9 * m, y), Offset(o.dx, y - 2.6 * m), Offset(o.dx + 1.9 * m, y)], true), Paint()..color = licht);
      }
    }
    Mischpult.griff(c, o, m, druck: spiel.inHand ? 1 : 0);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
