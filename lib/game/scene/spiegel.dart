import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show PropDef;

import 'iso_pen.dart';

/// Möbel mit Spiegel: Wer davorsteht, sieht sich darin.
abstract final class Spiegelglas {
  /// Ebene des Glases (Tiefe auf der Kachel), Rand des Glases (u, z), rund oder eckig, und wie tief die
  /// Füße unter dem Boden stehen, damit das Gesicht ins Bild kommt.
  static const _glas = <String, ({double v, Rect feld, bool rund, double fuss})>{
    'standspiegel': (v: 0.5, feld: Rect.fromLTRB(0.275, 0.315, 0.725, 1.305), rund: true, fuss: 0.03),
    'schminktisch': (v: 0.2, feld: Rect.fromLTRB(0.21, 0.58, 0.79, 1.12), rund: false, fuss: -0.12),
  };

  static bool hat(PropDef p) => _glas.containsKey(p.gestalt);

  /// Weiter weg ist im Glas nichts mehr zu erkennen.
  static const weite = 2.6;

  /// Wo jemand, der bei ([x], [y]) steht und nach [blick] schaut, im Spiegel [p] erscheint: Füße, Blick und
  /// Maßstab. `null`, wenn er nicht davorsteht.
  static ({Offset fuss, double blick, double mass, Path glas})? bild(PropDef p, {required bool east, required double x, required double y, required double blick}) {
    final g = _glas[p.gestalt];
    if (g == null) return null;
    final (u, v) = east ? (1 - (y - p.y), x - p.x) : (x - p.x, y - p.y);
    final weg = v - g.v, seite = u - 0.5;
    if (weg < 0.3 || weg > weite || seite.abs() > 0.45 + weg * 0.35) return null;
    final pen = IsoPen(_leer, p.x.toDouble(), p.y.toDouble(), east: east);
    // Je weiter weg, desto kleiner, und desto weniger wandert das Bild.
    final mass = 0.84 - 0.09 * weg;
    final f = g.feld, glas = Path();
    if (g.rund) {
      for (var i = 0; i < 28; i++) {
        final a = i * math.pi / 14;
        final o = pen.p(f.center.dx + math.cos(a) * f.width / 2, g.v, f.center.dy + math.sin(a) * f.height / 2);
        i == 0 ? glas.moveTo(o.dx, o.dy) : glas.lineTo(o.dx, o.dy);
      }
      glas.close();
    } else {
      glas.addPolygon([pen.p(f.left, g.v, f.top), pen.p(f.right, g.v, f.top), pen.p(f.right, g.v, f.bottom), pen.p(f.left, g.v, f.bottom)], true);
    }
    return (fuss: pen.p(0.5 + seite * 0.5, g.v, g.fuss), blick: east ? math.pi - blick : -blick, mass: mass, glas: glas);
  }

  static final Canvas _leer = Canvas(PictureRecorder());

  /// Malt [figur] (Füße im Ursprung) in das Glas, darüber einen kühlen Schimmer.
  static void male(Canvas c, ({Offset fuss, double blick, double mass, Path glas}) b, void Function(Canvas c) figur) {
    final r = b.glas.getBounds();
    c
      ..save()
      ..clipPath(b.glas)
      ..drawRect(r, Paint()..color = const Color(0x553A4A54))
      ..save()
      ..translate(b.fuss.dx, b.fuss.dy)
      ..scale(b.mass);
    figur(c);
    c
      ..restore()
      ..drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, const [Color(0x4DD5E8F0), Color(0x1A8FB4C8), Color(0x334A6472)], const [0, 0.5, 1]))
      ..drawPath(
          Path()..addPolygon([Offset(r.left + r.width * 0.12, r.top), Offset(r.left + r.width * 0.34, r.top), Offset(r.left + r.width * 0.2, r.bottom), Offset(r.left - r.width * 0.02, r.bottom)], true),
          Paint()..color = const Color(0x2EFFFFFF))
      ..restore();
  }
}
