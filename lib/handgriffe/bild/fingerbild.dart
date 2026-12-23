import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../stil/mappe/material.dart' show MaterialZufall;

/// Grundmuster eines Fingerabdrucks.
enum Fingermuster {
  schleifeLinks,
  schleifeRechts,
  wirbel,
  bogen;

  static Fingermuster? von(String wort) => switch (wort) {
    'schleife' || 'schleife_links' => schleifeLinks,
    'schleife_rechts' => schleifeRechts,
    'wirbel' => wirbel,
    'bogen' => bogen,
    _ => null,
  };
}

/// Der Abdruck einer Fingerkuppe, für jede Person ein eigener. Die Rillen sind
/// die Höhenlinien eines Abstandsfelds; an den Merkpunkten endet oder gabelt
/// sich eine Rille, wie bei echten Abdrücken. Breite 2, Höhe 2,7 um den Nullpunkt.
class Fingerbild {
  Fingerbild(int samen, {Fingermuster? muster}) {
    final z = MaterialZufall(samen);
    for (var i = 0; i < 5; i++) {
      z.naechste();
    }
    this.muster = muster ?? Fingermuster.values[(z.naechste() * 4).floor()];
    _kern = Offset(z.zwischen(-0.16, 0.16), z.zwischen(-0.32, -0.04));
    _dichte = z.zwischen(8.2, 10.4);
    _neigung = z.zwischen(0.32, 0.62);
    _streckung = z.zwischen(1.05, 1.45);
    _windung = z.naechste() < 0.55 ? (z.naechste() < 0.5 ? 1.0 : -1.0) : 0;
    _basis = z.zwischen(1.12, 1.42);
    _buckel = z.zwischen(0.45, 0.85);
    final n = 9 + (z.naechste() * 6).floor();
    for (var i = 0; i < n; i++) {
      punkte.add(Offset(z.zwischen(-0.72, 0.72), z.zwischen(-1.05, 1.05)));
      _drall.add(i.isEven ? 1 : -1);
    }
    if (z.naechste() < 0.4) {
      final m = Offset(z.zwischen(-0.4, 0.4), z.zwischen(-0.5, 0.7)), w = z.zwischen(-0.9, 0.9), l = z.zwischen(0.25, 0.5);
      narbe = (m - Offset(math.cos(w), math.sin(w)) * l, m + Offset(math.cos(w), math.sin(w)) * l);
    }
    _wx = z.zwischen(0, 9);
    _wy = z.zwischen(0, 9);
  }

  static const breite = 2.0, hoehe = 2.7;

  late final Fingermuster muster;
  late final Offset _kern;
  late final double _dichte, _neigung, _streckung, _windung, _basis, _buckel, _wx, _wy;

  /// Wo Rillen enden oder sich gabeln.
  final List<Offset> punkte = [];
  final List<int> _drall = [];
  (Offset, Offset)? narbe;

  /// Weiches Minimum: So laufen zwei Felder in einem Dreieck (Delta) zusammen.
  static double _min(double a, double b) {
    const k = 0.09;
    final h = ((b - a) / k * 0.5 + 0.5).clamp(0.0, 1.0);
    return b + (a - b) * h - k * h * (1 - h);
  }

  double _feld(double x, double y) {
    // Fußlinien: fast waagerecht, nach unten gewölbt.
    final fuss = _basis - y + 0.16 * x * x;
    switch (muster) {
      case Fingermuster.bogen:
        final h = _buckel * math.exp(-x * x * 5) * math.exp(-(y - 0.1) * (y - 0.1) * 0.9);
        return y + h * 0.75 + 0.24 * x * x * (0.45 - 0.9 * (y * 3).clamp(-1.0, 1.0));
      case Fingermuster.wirbel:
        final dx = x - _kern.dx, dy = (y - _kern.dy) / _streckung, r = math.sqrt(dx * dx + dy * dy);
        return _min(r, fuss * 0.92);
      case Fingermuster.schleifeLinks || Fingermuster.schleifeRechts:
        final s = muster == Fingermuster.schleifeLinks ? -1.0 : 1.0;
        final l = math.sqrt(_neigung * _neigung + 1), ux = s * _neigung / l, uy = 1 / l;
        final dx = x - _kern.dx, dy = y - _kern.dy, t = dx * ux + dy * uy, q = (dx * uy - dy * ux).abs();
        final r = t > 0 ? q : math.sqrt(q * q + t * t * 0.8);
        // Die Fußlinien gehen nur auf der anderen Seite der Schleife durch.
        return _min(r, fuss + (s * x > 0 ? s * x * 1.5 : 0));
    }
  }

  double _rille(double x, double y) {
    var p = _feld(x, y) * _dichte * math.pi * 2;
    for (var i = 0; i < punkte.length; i++) {
      p += _drall[i] * math.atan2(y - punkte[i].dy, x - punkte[i].dx);
    }
    if (muster == Fingermuster.wirbel && _windung != 0) p += _windung * math.atan2(y - _kern.dy, x - _kern.dx);
    return math.cos(p);
  }

  double _welle(double x, double y, double f) => math.sin(x * f + _wx + 1.7 * math.sin(y * f * 0.7 + _wy)) * math.cos(y * f * 0.9 + _wy * 2 + 1.3 * math.sin(x * f * 0.6));

  /// Die Rillen als waagerechte Linienstücke, bereit für `drawRawPoints`.
  /// [luecke] hebt an einer Stelle die Schwelle: über 0 wird der Druck
  /// schwächer, ab 2 ist dort nichts mehr zu sehen.
  Float32List linien({int zeilen = 260, double Function(double x, double y)? luecke}) {
    final aus = <double>[], dy = hoehe / zeilen, dx = 0.012;
    double wert(double x, double y) {
      // Oval der Kuppe mit ausgefranstem Rand.
      final e = math.sqrt(x * x / 0.92 + y * y / 1.72);
      final rand = e > 0.86 ? (e - 0.86) * 9 : 0.0;
      if (rand > 1.6) return -1;
      var s = 0.05 + rand + 0.22 * _welle(x, y, 3.1) + 0.12 * _welle(x, y, 11);
      final n = narbe;
      if (n != null) {
        final a = n.$1, d = n.$2 - n.$1, t = (((x - a.dx) * d.dx + (y - a.dy) * d.dy) / d.distanceSquared).clamp(0.0, 1.0);
        final q = Offset(x - a.dx - d.dx * t, y - a.dy - d.dy * t).distance;
        if (q < 0.05) s += (0.05 - q) * 60;
      }
      if (luecke != null) s += luecke(x, y);
      return _rille(x, y) - s;
    }

    for (var j = 0; j < zeilen; j++) {
      final y = -hoehe / 2 + (j + 0.5) * dy;
      var vor = -1.0;
      double? von;
      for (var x = -breite / 2; x <= breite / 2; x += dx) {
        final w = wert(x, y);
        if (w > 0 && von == null) von = x - dx * (w / (w - vor));
        if (w <= 0 && von != null) {
          aus.addAll([von, y, x - dx * (w / (w - vor)), y]);
          von = null;
        }
        vor = w;
      }
    }
    return Float32List.fromList(aus);
  }

  /// Malt fertige [linien] mit [farbe]; der Zeichenbereich ist 2 breit.
  static void male(Canvas c, Float32List linien, Color farbe, {int zeilen = 260}) => c.drawRawPoints(
    PointMode.lines,
    linien,
    Paint()
      ..color = farbe
      ..strokeWidth = hoehe / zeilen * 1.25,
  );
}
