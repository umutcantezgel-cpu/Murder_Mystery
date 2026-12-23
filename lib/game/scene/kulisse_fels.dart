import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'kulisse_burg.dart' show burgstein;
import 'palette.dart';

/// Fels und Grundmauern rund um einen Burgkeller (Kulisse `keller`): Hinter den
/// Räumen steht der Burgberg an, davor liegen die Fundamente der Außenmauer mit
/// ihren runden Ecktürmen und eine alte Zisterne. Nur Darstellung.
class Burgfels {
  Burgfels(this.w, this.h, this.pal);

  final int w, h;
  final ScenePalette pal;

  static const _schwarz = Color(0xFF000000);

  late final Color fels = mix(const Color(0xFF7E6A56), pal.fog, 0.1);
  late final Color stein = mix(burgstein(pal), const Color(0xFFA08C70), 0.35);

  /// Ecktürme der Außenmauer (Mitte und Halbmesser in Kacheln).
  late final List<(Offset, double)> tuerme = [
    (Offset(-3.6, h + 3.2), 2.5),
    (Offset(w + 3.2, h + 3.2), 2.9),
    (Offset(w + 3.2, -3.6), 2.5),
  ];

  /// Alte Zisterne vor der Südmauer.
  late final (Offset, double) zisterne = (Offset(w * 0.42, h + 6.6), 1.25);

  bool belegt(double x, double y) =>
      (x > -3 && x < w + 5 && y > h + 1.9 && y < h + 4.5) ||
      (y > -3 && y < h + 5 && x > w + 1.9 && x < w + 4.5) ||
      [...tuerme, zisterne].any((t) => (Offset(x, y) - t.$1).distance < t.$2 + 0.7);

  /// Grundmauern und Zisterne auf dem Felsboden (Bodenebene).
  void male(Canvas c) {
    final rng = Rng(0x66756e);
    _mauer(c, Offset(-3.6, h + 3.2), Offset(w + 3.2, h + 3.2), rng);
    _mauer(c, Offset(w + 3.2, -3.6), Offset(w + 3.2, h + 3.2), rng);
    for (final (m, r) in tuerme) {
      _turm(c, m, r, rng);
    }
    _zisterne(c, zisterne.$1, zisterne.$2, rng);
  }

  void _quader(Canvas c, Path p, Color f, Rng rng) {
    final ton = shade(f, (rng.nextDouble() - 0.5) * 0.34);
    c.drawPath(p, Paint()..color = ton);
    final b = p.getBounds();
    c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.03
        ..shader = Gradient.linear(b.topLeft, b.bottomRight, [withAlpha(shade(ton, 0.6), 0.6), withAlpha(_schwarz, 0.4)]),
    );
  }

  /// Zweischalige Mauer: außen zwei Reihen Quader, dazwischen Bruchstein.
  void _mauer(Canvas c, Offset a, Offset b, Rng rng) {
    final lang = (b - a).distance, u = (b - a) / lang, q = Offset(-u.dy, u.dx);
    const halb = 0.95;
    Path feld(double s0, double s1, double t0, double t1) => Path()..addPolygon([a + u * s0 + q * t0, a + u * s1 + q * t0, a + u * s1 + q * t1, a + u * s0 + q * t1], true);
    c.drawPath(feld(0, lang, -halb, halb).shift(const Offset(0.28, 0.28)), Paint()..color = withAlpha(_schwarz, 0.5));
    c.drawPath(feld(0, lang, -halb, halb), Paint()..color = shade(stein, -0.55));
    for (final (t0, t1) in const [(-halb, -0.42), (0.42, halb)]) {
      for (var s = -rng.nextDouble() * 0.5; s < lang;) {
        final n = s + 0.62 + rng.nextDouble() * 0.55;
        _quader(c, feld(math.max(0, s) + 0.025, math.min(lang, n) - 0.025, t0 + 0.02, t1 - 0.02), stein, rng);
        s = n;
      }
    }
    final p = Paint();
    for (var i = 0; i < lang * 7; i++) {
      final m = a + u * (rng.nextDouble() * lang) + q * ((rng.nextDouble() - 0.5) * 0.68);
      c.drawOval(Rect.fromCenter(center: m, width: 0.14 + rng.nextDouble() * 0.16, height: 0.1 + rng.nextDouble() * 0.12), p..color = shade(stein, -0.35 + rng.nextDouble() * 0.35));
    }
  }

  void _ring(Canvas c, Offset m, double r0, double r1, double laenge, Color f, Rng rng) {
    final n = math.max(5, (2 * math.pi * r1 / laenge).round()), v = rng.nextDouble();
    for (var i = 0; i < n; i++) {
      final w0 = (i + v) / n * 2 * math.pi, w1 = w0 + 2 * math.pi / n;
      final spalt = 0.03 / r1;
      _quader(
        c,
        Path()
          ..arcTo(Rect.fromCircle(center: m, radius: r1), w0 + spalt, w1 - w0 - 2 * spalt, true)
          ..arcTo(Rect.fromCircle(center: m, radius: r0), w1 - spalt, w0 - w1 + 2 * spalt, false)
          ..close(),
        f,
        rng,
      );
    }
  }

  void _turm(Canvas c, Offset m, double r, Rng rng) {
    c.drawCircle(m + const Offset(0.35, 0.35), r, Paint()..color = withAlpha(_schwarz, 0.5));
    c.drawCircle(m, r, Paint()..color = shade(stein, -0.55));
    _ring(c, m, r - 0.5, r - 0.02, 0.85, stein, rng);
    _ring(c, m, r - 0.98, r - 0.54, 0.7, shade(stein, -0.12), rng);
    // Innen gestampfte Erde mit Schutt.
    c.drawCircle(m, r - 1.02, Paint()..shader = Gradient.radial(m, r - 1.02, [shade(fels, -0.25), shade(fels, -0.55)]));
    for (var i = 0; i < 26; i++) {
      final a = rng.nextDouble() * 2 * math.pi, k = math.sqrt(rng.nextDouble()) * (r - 1.2);
      c.drawCircle(m + Offset(math.cos(a), math.sin(a)) * k, 0.04 + rng.nextDouble() * 0.09, Paint()..color = shade(stein, -0.4 + rng.nextDouble() * 0.4));
    }
  }

  void _zisterne(Canvas c, Offset m, double r, Rng rng) {
    c.drawCircle(m + const Offset(0.2, 0.2), r, Paint()..color = withAlpha(_schwarz, 0.45));
    c.drawCircle(m, r, Paint()..color = shade(stein, -0.6));
    _ring(c, m, r - 0.36, r - 0.02, 0.5, stein, rng);
    final w = r - 0.4;
    c.drawCircle(m, w, Paint()..shader = Gradient.radial(m + Offset(-w * 0.3, -w * 0.3), w * 1.3, const [Color(0xFF4F8896), Color(0xFF23495A), Color(0xFF0E2330)], const [0, 0.5, 1]));
    final welle = Paint()
      ..color = const Color(0x88C9ECF0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025;
    for (final (k, s) in const [(0.3, 0.4), (0.55, 2.1), (0.78, 3.6)]) {
      c.drawArc(Rect.fromCircle(center: m, radius: w * k), s, 1.5, false, welle);
    }
  }

  /// Ein Block des Burgbergs auf der Kachel ([x], [y]), nach hinten höher.
  void block(Canvas c, int x, int y, int abstand) =>
      maleFelsblock(c, x, y, 1.1 + 0.26 * (abstand - 1) + 0.5 * felsStreu(x ~/ 2 * 3 + 1, y ~/ 2 * 5 + 2) + 0.35 * felsStreu(x * 3 + 1, y * 5 + 2), fels, moos: true);
}

/// Fester Zufall je Stelle (0 bis 1).
double felsStreu(int a, int b) {
  var n = (a * 374761393 + b * 668265263) & 0x7fffffff;
  n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff;
  return ((n ^ (n >> 16)) & 0xffff) / 0xffff;
}

/// Ein Felsblock der Höhe [z] auf der Kachel ([x], [y]). Die Ecken sind
/// verrückt, aber mit den Nachbarn geteilt: So steht der Fels ohne Lücken.
/// Mit [schichten] laufen Gesteinsbänder waagerecht durch die ganze Wand.
void maleFelsblock(Canvas c, int x, int y, double z, Color fels, {bool moos = false, bool schichten = false}) {
  Offset fuss(int i, int j) => Offset(i + (felsStreu(i, j) - 0.5) * 0.62, j + (felsStreu(j + 71, i + 13) - 0.5) * 0.62);
  final a = fuss(x, y), b = fuss(x + 1, y), d = fuss(x + 1, y + 1), e = fuss(x, y + 1);
  double hz(int k) => z + (felsStreu(x * 7 + k, y * 11 + k) - 0.5) * 0.42;
  Offset oben(Offset o, double h) => Iso.toScreen(o.dx, o.dy, h);
  Offset unten(Offset o) => Iso.toScreen(o.dx, o.dy);
  final ao = oben(a, hz(0)), bo = oben(b, hz(1)), dO = oben(d, hz(2)), eo = oben(e, hz(3));
  final f = shade(fels, (felsStreu(x + 5, y + 9) - 0.5) * 0.16);
  final p = Paint();
  void flaeche(List<Offset> o, double ton) => c.drawPath(Path()..addPolygon(o, true), p..color = shade(f, ton));
  // Süd- und Ostseite, je in zwei Flächen gebrochen.
  final sm = Offset.lerp(eo, dO, 0.35 + 0.3 * felsStreu(x, y + 3))!.translate(0, 14 + 12 * felsStreu(x + 2, y));
  flaeche([eo, dO, unten(d), unten(e)], -0.3);
  flaeche([eo, dO, sm], -0.08);
  flaeche([eo, sm, unten(e)], -0.2);
  final om = Offset.lerp(dO, bo, 0.35 + 0.3 * felsStreu(x + 8, y))!.translate(0, 12 + 12 * felsStreu(x, y + 6));
  flaeche([dO, bo, unten(b), unten(d)], -0.52);
  flaeche([dO, bo, om], -0.34);
  flaeche([dO, om, unten(d)], -0.44);
  if (schichten) {
    c.save();
    c.clipPath(Path()..addPolygon([eo, dO, bo, unten(b), unten(d), unten(e)], true));
    for (var k = 0; k * 0.34 < z + 0.3; k++) {
      final z0 = k * 0.34 + 0.1 * felsStreu(k, 5), hoch = 0.05 + 0.13 * felsStreu(k, 9);
      c.drawPath(
        Path()..addPolygon([oben(e, z0), oben(d, z0), oben(b, z0), oben(b, z0 + hoch), oben(d, z0 + hoch), oben(e, z0 + hoch)], true),
        p..color = withAlpha(k.isEven ? shade(fels, 0.34) : shade(fels, -0.62), 0.3),
      );
    }
    c.restore();
  }
  // Oberseite in zwei Dreiecken, dem Licht verschieden zugewandt.
  final k = -0.02 + 0.13 * felsStreu(x + 31, y + 17);
  flaeche([ao, bo, dO], k + 0.06);
  flaeche([ao, dO, eo], k);
  c.drawPath(
    Path()..addPolygon([eo, dO, bo], false),
    Paint()
      ..color = withAlpha(shade(f, 0.6), 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9,
  );
  // Moos in den feuchten Fugen.
  if (moos && felsStreu(x + 3, y + 40) > 0.7) {
    final m = Offset.lerp(eo, dO, 0.5)!;
    c.drawOval(Rect.fromCenter(center: m.translate(-4, -2), width: 16, height: 5), Paint()..color = withAlpha(const Color(0xFF5C7048), 0.45));
  }
}
