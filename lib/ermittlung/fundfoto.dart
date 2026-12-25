/// Das Foto auf der Karte eines Funds: ein Gegenstand, ein kleines Stillleben aus mehreren oder ein Möbel aus der
/// Spielwelt. Was zu sehen ist, steht in `fundbilder.dart`.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show PropDef;

import '../game/iso_math.dart';
import '../game/scene/palette.dart';
import '../game/scene/prop_painter.dart';
import '../handgriffe/bild/fundstuecke.dart';
import '../handgriffe/bild/stift.dart' show farbeAus;
import '../handgriffe/rahmen.dart' show FundBild, maleSpurfoto;

class Fundfoto extends StatelessWidget {
  const Fundfoto(this.bild, this.samen, {super.key});

  /// Ein Eintrag aus `fundbilder.dart`: `zettel schere`, `decke#F3EFE6`, `moebel:desk/sekretaer`.
  final String bild;
  final int samen;

  @override
  Widget build(BuildContext context) {
    if (bild.startsWith('moebel:')) return CustomPaint(painter: _MoebelMaler(bild.substring(7)));
    return switch (_dinge(bild)) {
      [(final was, final farbe)] => FundBild(was, samen, farbe: farbe),
      final dinge => CustomPaint(painter: _Stillleben(dinge, bild, samen)),
    };
  }

  /// Dasselbe Foto, klein in der Spielwelt.
  static void male(Canvas c, Rect feld, String bild, int samen) {
    c
      ..save()
      ..clipRect(feld)
      ..translate(feld.left, feld.top);
    (bild.startsWith('moebel:') ? _MoebelMaler(bild.substring(7)) : _Stillleben(_dinge(bild), bild, samen)).paint(c, feld.size);
    c.restore();
  }

  static List<(String, Color?)> _dinge(String bild) => [
        for (final w in bild.split(' '))
          switch (w.split('#')) {
            [final was, final farbe] => (was, farbeAus(farbe)),
            _ => (w, null),
          },
      ];
}

/// Das Licht der Tischlampe, in dem alles liegt.
void _tisch(Canvas c, Size g) {
  final m = g.center(Offset.zero), r = g.height * 0.78;
  c.drawCircle(m, r, Paint()..shader = const RadialGradient(colors: [Color(0xFF8A7355), Color(0xFF4A3B2C), Color(0x00201812)], stops: [0, 0.55, 1]).createShader(Rect.fromCircle(center: m, radius: r)));
}

class _Stillleben extends CustomPainter {
  _Stillleben(this.dinge, this.bild, this.samen);
  final List<(String, Color?)> dinge;
  final String bild;
  final int samen;

  /// Wo die Dinge liegen und wie schief, als Anteil von Breite und Höhe.
  static const _lagen = {
    1: [(0.0, 0.0, -0.06)],
    2: [(-0.19, -0.06, -0.16), (0.2, 0.09, 0.14)],
    3: [(-0.27, -0.07, -0.18), (0.27, -0.03, 0.16), (0.0, 0.13, -0.04)],
    4: [(-0.3, -0.1, -0.2), (-0.1, 0.13, 0.12), (0.1, -0.11, -0.08), (0.3, 0.1, 0.22)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    _tisch(canvas, size);
    final lagen = _lagen[dinge.length]!;
    final (breit, hoch) = const {1: (0.84, 0.84), 2: (0.5, 0.7)}[dinge.length] ?? (0.4, 0.58);
    final feld = Size(size.width * breit, size.height * hoch);
    for (final (i, (was, farbe)) in dinge.indexed) {
      final (x, y, w) = lagen[i];
      final s = fundstuecke[was]!;
      // Eine Spur lässt sich nicht hinlegen, nur ein Foto von ihr.
      if (s.spur) {
        maleSpurfoto(canvas, Offset(size.width * (0.5 + x), size.height * (0.5 + y * 0.6)), math.min(feld.width * 1.25, size.height * 0.8), was, samen + i, farbe: farbe);
        continue;
      }
      canvas
        ..save()
        ..translate(size.width * (0.5 + x), size.height * (0.5 + y))
        ..rotate(w)
        ..scale(math.min(math.min(feld.width / s.breite, feld.height / s.hoehe), 40));
      maleFundstueck(canvas, was, samen + i, farbe: farbe);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Stillleben alt) => alt.bild != bild || alt.samen != samen;
}

class _MoebelMaler extends CustomPainter {
  _MoebelMaler(this.art);
  final String art;

  static final _maler = PropPainter(ScenePalette.fallback);

  @override
  void paint(Canvas canvas, Size size) {
    _tisch(canvas, size);
    final teile = art.split('/'), p = PropDef(type: teile.first, x: 0, y: 0, gestalt: teile.elementAtOrNull(1));
    final feld = Iso.tileBounds(0, 0, math.max(0.4, PropPainter.topZ(p) + 0.12), 2), k = math.min(size.width * 0.86 / feld.width, size.height * 0.9 / feld.height);
    canvas
      ..save()
      ..translate(size.width / 2, size.height * 0.95)
      ..scale(k)
      ..translate(-feld.center.dx, -feld.bottom);
    _maler.paint(canvas, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoebelMaler alt) => alt.art != art;
}
