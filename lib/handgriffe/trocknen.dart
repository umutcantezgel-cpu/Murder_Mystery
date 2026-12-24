import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/ofen.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'rahmen.dart';
import 'trocknen_spiel.dart';
import 'zustand.dart';

/// Einen nassen Hut vor dem Ofen drehen, bis er überall trocken ist ([TrocknenSpiel]).
class HutTrocknen extends StatefulWidget {
  const HutTrocknen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<HutTrocknen> createState() => _HutTrocknenState();
}

/// Ein Tropfen Tee oder ein Wölkchen.
class _Tropfen {
  _Tropfen(this.ort, this.tempo);

  Offset ort;
  double tempo;
}

class _HutTrocknenState extends HandgriffZustand<HutTrocknen> {
  late final _spiel = TrocknenSpiel(widget.szene);

  /// Für Tests.
  TrocknenSpiel get spiel => _spiel;
  late final _brenzlig = [for (final f in widget.szene['brenzlig'] as List? ?? const []) '$f'];
  late final _kleiner = [for (final f in widget.szene['kleiner'] as List? ?? const []) '$f'];
  late Ofenplan _plan;
  ui.Image? _wagen;
  Size? _groesse;
  bool _begonnen = false, _ende = false;
  double _letztes = 0, _gezogenUm = 0, _naechster = 0.4, _laut = -1;
  final _tropfen = <_Tropfen>[];

  @override
  void dispose() {
    Klang.instanz.dauertoene();
    _wagen?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  /// Die Tasten drehen am Hut, sie führen keinen Zeiger.
  @override
  Offset get zeiger => flaeche.center(Offset.zero);

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _plan = Ofenplan(frei, flaeche);
    final d = math.min(dichte, 2.0);
    _wagen?.dispose();
    _wagen = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Ofenbild.wagen(c, flaeche, _plan);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _letztes = p.dx;
    _gezogenUm = zeit.value;
    lebe();
  }

  @override
  void bewege(Offset p) {
    if (zeigerSichtbar && !gedrueckt) {
      if (!_begonnen) setState(() => _begonnen = true);
      _spiel.drehe((p.dx - zeiger.dx) / _plan.r, 0);
      return;
    }
    if (!gedrueckt) return;
    final dt = zeit.value - _gezogenUm;
    _spiel.drehe((p.dx - _letztes) / (_plan.r * 0.92), dt);
    _letztes = p.dx;
    _gezogenUm = zeit.value;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {}

  @override
  bool schritt(double dt) {
    final fertig = _spiel.fertig;
    // Solange niemand zugegriffen hat, wartet das Feuer.
    if (!_begonnen) {
      _spiel.zeit += dt * 0.3;
    } else {
      // Wer den Hut festhält, hält ihn fest.
      if (gedrueckt && zeit.value - _gezogenUm > 0.08) _spiel.schwung = 0;
      switch (_spiel.schritt(dt)) {
        case Trockenereignis.brenzlig:
          Haptics.medium();
          Klang.instanz.spiele('streichholz', laut: 0.5);
          melde(_brenzlig.isEmpty ? L.of(context).handgriff_trocknen_brenzlig : _brenzlig[(_spiel.angebrannt - 1) % _brenzlig.length]);
        case Trockenereignis.kleiner:
          Haptics.light();
          final i = _spiel.passt - 1;
          if (i >= 0 && i < _kleiner.length) melde(_kleiner[i]);
        case Trockenereignis.kurve:
          Klang.instanz.spiele('ruettel', laut: 0.35);
        case Trockenereignis.geschafft:
          ruheTasten();
          Haptics.medium();
          Klang.instanz.spiele('regung_stoff', laut: 0.7);
          zeigeEffekt(_plan.hut, funkeln: true);
        case Trockenereignis.nichts:
      }
    }
    _tropfe(dt);
    final laut = (0.28 * _spiel.glut).clamp(0.0, 0.6);
    if ((laut - _laut).abs() > 0.05) {
      _laut = laut;
      Klang.instanz.dauertoene({'quelle_kamin': (laut: laut, tonhoehe: 1)});
    }
    if (_spiel.fertig && !fertig) setState(() {});
    return true;
  }

  void _tropfe(double dt) {
    for (final t in _tropfen) {
      t
        ..tempo += 90 * dt * _plan.m / 0.6
        ..ort += Offset(0, t.tempo * dt);
    }
    _tropfen.removeWhere((t) => t.ort.dy > _plan.bord.top + 8 * _plan.m);
    _naechster -= dt;
    if (_naechster > 0 || _spiel.rest < 0.03) return;
    _naechster = 0.22 + 0.9 * (1 - _spiel.rest) + 0.3 * math.sin(zeit.value * 7).abs();
    final i = (zeit.value * 137).floor() % TrocknenSpiel.seiten, a = _spiel.richtung(i), r = _plan.r * _spiel.groesse;
    if (_spiel.nass[i] < 0.15 || math.cos(a) < 0) return;
    _tropfen.add(_Tropfen(_plan.hut + Offset(math.sin(a) * 1.2, 0.66 + 0.14 * math.cos(a)) * r, 0));
    if (i % 4 == 0) Klang.instanz.einmal('szene_tropfen', laut: 0.25);
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    _spiel.tipp();
    melde(L.of(context).handgriff_trocknen_tipp);
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), trocken = ((1 - _spiel.rest) * 100).round();
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : l.handgriff_trocknen_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('trocknen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: Semantics(
        value: '$trocken %',
        child: spielflaeche(flaechenKey: const Key('trocknen-flaeche'), cursor: SystemMouseCursors.grab, maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _HutTrocknenState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan, w = z._wagen!, t = z.zeit.value, m = p.m, g = z.flaeche, glut = spiel.glut;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    // In der Kurve legt sich alles ein wenig auf die Seite.
    if (!ruhig && spiel.neigung != 0) {
      c
        ..translate(g.width / 2, g.height / 2)
        ..rotate(spiel.neigung * 0.012)
        ..scale(1 + spiel.neigung.abs() * 0.03)
        ..translate(-g.width / 2, -g.height / 2);
    }
    Ofenbild.draussen(c, p, ruhig ? 0 : t);
    c.drawImageRect(w, Rect.fromLTWH(0, 0, w.width.toDouble(), w.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);
    Ofenbild.feuer(c, p, ruhig ? 0 : t, glut);
    _wolken(c, spiel, p, t);
    // Der Hut hängt nur an einem Haken und schwingt mit.
    c
      ..save()
      ..translate(p.hut.dx, p.hut.dy)
      ..rotate(ruhig ? 0 : spiel.neigung * 0.09 + math.sin(t * 1.7) * 0.008);
    Ofenbild.hut(c, Offset.zero, p.r * spiel.groesse, spiel.winkel, nass: spiel.nass, braun: spiel.braun, glut: glut);
    c.restore();
    for (final o in z._tropfen) {
      c.drawOval(Rect.fromCenter(center: o.ort, width: 0.7 * m, height: (0.9 + math.min(1.2, o.tempo * 0.02)) * m), Paint()..color = const Color(0xCCB98A4E));
    }
    // Wem er jetzt noch passt.
    final i = spiel.passt, kopf = p.kopf(i);
    final (y, r) = Ofenbild.sitz[i];
    c.drawCircle(kopf + Offset(0, y * 0.7 * m), 6.4 * m, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0x2EFFD890), Color(0x00FFD890)]).createShader(Rect.fromCircle(center: kopf + Offset(0, y * 0.7 * m), radius: 6.4 * m)));
    Ofenbild.hut(c, kopf + Offset(0, y * m), r * m, spiel.winkel, nass: spiel.nass, braun: spiel.braun, glut: 0.2);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Dampf, wo es trocknet, und dunklerer Rauch, wo es brenzlig wird.
  void _wolken(Canvas c, TrocknenSpiel spiel, Ofenplan p, double t) {
    if (ruhig) return;
    var nass = 0.0, heiss = 0.0;
    for (var i = 0; i < TrocknenSpiel.seiten; i++) {
      if (math.sin(spiel.richtung(i)) > -0.6) continue;
      nass = math.max(nass, spiel.nass[i]);
      heiss = math.max(heiss, spiel.heiss[i]);
    }
    final r = p.r * spiel.groesse;
    for (var i = 0; i < 7; i++) {
      final k = (t * 0.42 + i / 7) % 1, o = p.hut + Offset(-r * (0.9 - 0.25 * k) + math.sin(t * 1.3 + i * 2) * 1.6 * p.m * k, r * (0.1 - 0.2 * (i % 3)) - 19 * p.m * k);
      final a = math.sin(k * math.pi) * (heiss > 0.35 ? heiss * 0.5 : math.min(0.3, nass * 0.34)), f = heiss > 0.35 ? const Color(0xFF8D7F74) : const Color(0xFFF2EEE6);
      if (a < 0.02) continue;
      c.drawCircle(o, (2 + 4.4 * k) * p.m, Paint()..shader = RadialGradient(colors: [f.withValues(alpha: a), f.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: (2 + 4.4 * k) * p.m)));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
