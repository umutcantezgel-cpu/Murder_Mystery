import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import 'iso_pen.dart';
import 'palette.dart';

/// Kokospalme mit leicht geneigtem Stamm; [hoehe] ist der Ansatz der Wedel.
void malePalme(IsoPen pen, ScenePalette pal, Rng rng, {double hoehe = 2.7}) {
  final c = pen.c;
  final neig = (rng.nextDouble() - 0.5) * 0.9;
  final basis = pen.p(0.5, 0.5, 0);
  final kopf = pen.p(0.5, 0.5, hoehe) + Offset(neig * 11 * hoehe, 0);
  final mitte = pen.p(0.5, 0.5, hoehe / 2) + Offset(neig * 6, 0);
  Offset bez(double t) {
    final u = 1 - t;
    return basis * (u * u) + mitte * (2 * u * t) + kopf * (t * t);
  }

  // Stamm mit Ringen, links im Licht.
  final stamm = mix(const Color(0xFF7A6040), pal.fog, 0.15);
  const ringe = 18;
  for (var i = 0; i < ringe; i++) {
    final a = bez(i / ringe), b = bez((i + 1) / ringe);
    final br = 6.4 - 3.0 * i / ringe + (i == 0 ? 1.6 : 0);
    c.drawLine(a, b, pen.stroke(shade(stamm, -0.42), br));
    c.drawLine(a.translate(-0.7, 0), b.translate(-0.7, 0), pen.stroke(shade(stamm, i.isEven ? 0.12 : -0.04), br - 1.8));
    c.drawLine(b.translate(-br * 0.4, 0.4), b.translate(br * 0.4, 0.4), pen.stroke(withAlpha(shade(stamm, -0.55), 0.7), 0.6));
  }
  final blatt = mix(const Color(0xFF2F6A3A), pal.fog, 0.18);
  final wedel = <(double, void Function())>[];
  final n = 10 + rng.nextInt(3);
  for (var i = 0; i < n; i++) {
    final a = i / n * 2 * math.pi + rng.nextDouble() * 0.5;
    final len = 30 + rng.nextDouble() * 11;
    final haengt = 12 + rng.nextDouble() * 9;
    wedel.add((
      math.sin(a),
      () {
        final dir = Offset(math.cos(a), math.sin(a) * 0.5);
        final spitze = kopf + dir * len + Offset(0, haengt);
        final m = kopf + dir * (len * 0.52) + const Offset(0, -10);
        Offset rippe(double t) => kopf * ((1 - t) * (1 - t)) + m * (2 * t * (1 - t)) + spitze * (t * t);
        final f = shade(blatt, math.sin(a) * 0.14 - math.cos(a) * 0.1);
        // Fiedern hängen beidseits der Rippe, zur Spitze hin kürzer.
        for (var k = 2; k <= 15; k++) {
          final t = k / 15;
          final o = rippe(t), v = rippe(math.max(0, t - 0.08));
          final r = o - v;
          final l = r.distance;
          if (l < 0.01) continue;
          final laenge = 10.5 * math.sin(math.pi * (0.16 + t * 0.74));
          final vor = r / l;
          final quer = Offset(-vor.dy, vor.dx);
          for (final s in const [-1.0, 1.0]) {
            final e = o + quer * (s * laenge * 0.62) + vor * (laenge * 0.62) + Offset(0, laenge * 0.34);
            c.drawLine(o, e, pen.stroke(shade(f, s * quer.dy < 0 ? 0.16 : -0.24), 1.25));
          }
        }
        c.drawPath(
          Path()
            ..moveTo(kopf.dx, kopf.dy)
            ..quadraticBezierTo(m.dx, m.dy, spitze.dx, spitze.dy),
          pen.stroke(shade(f, 0.3), 0.9),
        );
      },
    ));
  }
  wedel.sort((x, y) => x.$1.compareTo(y.$1));
  for (final (tiefe, malen) in wedel) {
    if (tiefe < 0) malen();
  }
  for (var k = 0; k < 4; k++) {
    final o = kopf + Offset(-3.6 + k * 2.4, 2.6 + (k.isEven ? 0.8 : 0));
    c.drawCircle(o, 2.3, Paint()..shader = Gradient.radial(o.translate(-0.8, -0.8), 3, const [Color(0xFF8A6A40), Color(0xFF3A2C1A)]));
  }
  for (final (tiefe, malen) in wedel) {
    if (tiefe >= 0) malen();
  }
}
