import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/schleifbank.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'schleifen_spiel.dart';
import 'zustand.dart';

/// Ein Schleifstein mit Pedal und eine Schere, die nie wieder etwas abschneiden soll ([SchleifenSpiel]).
class Schleifstein extends StatefulWidget {
  const Schleifstein({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Schleifstein> createState() => _SchleifenState();
}

class _SchleifenState extends HandgriffZustand<Schleifstein> {
  late final _spiel = SchleifenSpiel(widget.szene);

  /// Für Tests.
  SchleifenSpiel get spiel => _spiel;
  Schleifplan? _plan;
  ui.Image? _raum, _rad;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _haelt = false, _getreten = false;
  double _seitKreisch = 9, _seitTasten = 0;

  @override
  void dispose() {
    _raum?.dispose();
    _rad?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 26;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Schleifplan(frei), d = math.min(dichte, 2.0);
    if (_zeiger == Offset.zero) _zeiger = p.scheitel - Offset(0, 9 * p.m);
    _raum?.dispose();
    _rad?.dispose();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Schleifbank.raum(c, flaeche, p);
    });
    final r = p.radius * einheit * d;
    _rad = rastere(Size.square(r * 2 + 2), (c) {
      c.translate(r + 1, r + 1);
      Schleifbank.rad(c, r);
    });
  }

  void _tritt() {
    Haptics.medium();
    Klang.instanz.spiele('stufe', laut: 0.6, tonhoehe: 1.1);
    _spiel.tritt();
    if (!_getreten) setState(() => _getreten = true);
    lebe();
  }

  @override
  void druecke(Offset p) {
    final von = _zeiger;
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    if (_spiel.geschafft) return;
    // Mit Tasten führen die Pfeile die Schere, die Eingabe tritt das Pedal.
    if (zeigerSichtbar && p == von || _plan!.pedal.inflate(rand * 0.6).contains(p) || p.dy > _plan!.nabe.dy + _plan!.radius * 0.5) return _tritt();
    _haelt = true;
    lebe();
  }

  @override
  void bewege(Offset p) {
    final d = p - _zeiger;
    _zeiger = p;
    final tasten = zeigerSichtbar && !gedrueckt;
    if (!_haelt && !tasten) return;
    final lang = _plan!.klinge;
    _spiel.schiebe(d.dx / lang, -d.dy / (lang * 0.62));
    if (tasten) {
      _seitTasten = 0;
      // Der Zeiger selbst bleibt liegen, bewegt wird die Schere.
      _zeiger = _plan!.scheitel;
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) => verwerfe();

  @override
  void verwerfe() {
    _haelt = false;
    if (!zeigerSichtbar) _spiel.lasse();
  }

  @override
  bool schritt(double dt) {
    final l = L.of(context), fertig = _spiel.fertig;
    _seitKreisch += dt;
    if (zeigerSichtbar && _spiel.inHand && !_haelt && (_seitTasten += dt) > 6) _spiel.lasse();
    for (final was in _spiel.schritt(dt)) {
      switch (was) {
        case Schleifereignis.langsam:
          melde(l.handgriff_schleifen_langsam);
        case Schleifereignis.wechsel:
          _haelt = false;
          _spiel.lasse();
          Haptics.medium();
          Klang.instanz.spiele('regung_schere', laut: 0.7);
          if (widget.szene.text('wechsel') case final t when t.isNotEmpty) melde(t);
        case Schleifereignis.geschafft:
          _haelt = false;
          ruheTasten();
          Haptics.heavy();
          Klang.instanz.spiele('regung_schere', laut: 0.6, tonhoehe: 0.8);
          melde(null);
      }
    }
    if (_spiel.funkt) {
      Haptics.selection();
      if (_seitKreisch > 4.6) {
        _seitKreisch = 0;
        Klang.instanz.einmal('szene_kreischt', laut: 0.45);
      }
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return _spiel.tempo > 0 || _haelt || _spiel.hoch < 1 || _spiel.dreht || !_spiel.fertig;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    melde(L.of(context).handgriff_schleifen_tipp);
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
      meldung: meldung ?? (_spiel.geschafft ? null : _getreten ? (_begonnen && _spiel.anteil == 0 ? l.handgriff_schleifen_schere : null) : l.handgriff_schleifen_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('schleifen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('schleifen-flaeche'), cursor: _haelt ? SystemMouseCursors.grabbing : SystemMouseCursors.grab, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SchleifenState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value, rad = z._rad!, glatt = Paint()..filterQuality = FilterQuality.medium;
    c
      ..drawImageRect(z._raum!, Rect.fromLTWH(0, 0, z._raum!.width.toDouble(), z._raum!.height.toDouble()), Offset.zero & size, glatt)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    // Ein laufender Stein eiert ein wenig.
    c
      ..save()
      ..translate(p.nabe.dx, p.nabe.dy + math.sin(spiel.lauf) * 0.12 * p.m)
      ..rotate(spiel.lauf)
      ..drawImageRect(rad, Rect.fromLTWH(0, 0, rad.width.toDouble(), rad.height.toDouble()), Rect.fromCircle(center: Offset.zero, radius: p.radius), glatt)
      ..restore();
    // Nass glänzt er oben links.
    c.drawArc(Rect.fromCircle(center: p.nabe, radius: p.radius * 0.93), -2.6, 0.9, false, Paint()..style = PaintingStyle.stroke..strokeWidth = p.radius * 0.07..strokeCap = StrokeCap.round..color = const Color(0x2EFFFFFF));
    Schleifbank.gestell(c, p, spiel.lauf, Curves.easeOut.transform(spiel.pedal));
    if (!spiel.geschafft && (z.zeigerSichtbar || !z._getreten)) {
      c.drawRRect(RRect.fromRectAndRadius(p.pedal.inflate(1.6 * p.m), Radius.circular(1.5 * p.m)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35 * p.m..color = Color.fromRGBO(255, 226, 170, 0.35 + 0.3 * math.sin(t * 4)));
    }
    Schleifbank.schere(c, p, spiel, t);
    if (spiel.funkt) Schleifbank.funken(c, p.scheitel, p.m, t, spiel.tempo);
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
