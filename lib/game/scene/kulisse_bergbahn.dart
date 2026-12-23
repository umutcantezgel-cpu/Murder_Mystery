import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Verschneiter Bergbahnhof (Kulisse `bergbahnhof`): Vorn liegen zwei Gleise,
/// hinten steigt der Wald an. Durch eine Schneise führen zwei Stützen mit
/// Rollen den Hang hinauf, und ganz oben brennt ein Licht.
class Bergbahn {
  Bergbahn(this.w, this.h, this.pal);

  final int w, h;
  final ScenePalette pal;

  static const _weiss = Color(0xFFFFFFFF), _schwarz = Color(0xFF000000);
  static const _warm = Color(0xFFFFC777), _rot = Color(0xFFFF3B2E);

  /// Mitte der Schneise und die Stützen darin: Kachel und Höhe des Balkens.
  late final int trasse = w - 8;
  static const stuetzen = [(-5, 3.3), (-11, 5.0)];

  /// Halber Abstand der beiden Seile, Höhe an der Hauswand.
  static const spur = 0.62, wandhoehe = 1.72;

  /// Mitten der beiden Gleise vor dem Bahnsteig.
  late final List<double> gleise = [h + 1.6, h + 5.2];

  bool inSchneise(int x, int y) => y < 0 && (x - trasse).abs() <= 2;

  // --- Boden -------------------------------------------------------------------

  /// Schneewehen an den Gleisen, die Spur der Waldarbeiter in der Schneise.
  void male(Canvas c) {
    final rng = Rng(0x7363686e);
    for (final yc in gleise) {
      for (var x = -14.0; x < w + 15; x += 1.6) {
        for (final s in const [-1.0, 1.0]) {
          weicherFleck(c, Offset(x + rng.nextDouble(), yc + s * (1.55 + rng.nextDouble() * 0.2)), 1.3, 0.34, 0, _weiss, 0.85);
        }
        if (rng.chance(0.5)) weicherFleck(c, Offset(x, yc + (rng.nextDouble() - 0.5) * 1.2), 0.9, 0.3, 0, const Color(0xFFE6EDF6), 0.7);
      }
    }
    for (var y = -15.0; y < -1; y += 1.3) {
      weicherFleck(c, Offset(trasse + 0.5 + (rng.nextDouble() - 0.5), y), 1.9, 0.9, 0.2, _weiss, 0.6);
    }
  }

  // --- Dinge -------------------------------------------------------------------

  /// Stütze Nummer [i]: zwei Beine, ein Querbalken, Rollen an beiden Enden.
  /// Von Weitem sieht sie aus wie ein Strommast.
  void stuetze(IsoPen pen, int i) {
    final c = pen.c, z = stuetzen[i].$2;
    final stahl = mix(const Color(0xFF6B7682), pal.fog, i * 0.18), hell = shade(stahl, 0.35);
    weicherFleck(c, pen.p(0.5, 0.6, 0), 46, 21, 0, const Color(0xFF16233C), 0.45);
    for (final u in const [-0.1, 1.1]) {
      pen.box(u - 0.16, 0.34, u + 0.16, 0.66, 0, 0.2, const Color(0xFF8D9299), top: const Color(0xFFEAF0F6));
    }
    Offset bein(double s, double t) => pen.p(0.5 + s * (0.6 - 0.36 * t), 0.5, z * t);
    for (var k = 0; k < 6; k++) {
      final a = k / 6, b = (k + 1) / 6;
      c
        ..drawLine(bein(-1, a), bein(1, b), pen.stroke(shade(stahl, -0.25), 1))
        ..drawLine(bein(1, a), bein(-1, b), pen.stroke(shade(stahl, -0.25), 1))
        ..drawLine(bein(-1, b), bein(1, b), pen.stroke(stahl, 1));
    }
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawLine(bein(s, 0), bein(s, 1), pen.stroke(stahl, 2.6))
        ..drawLine(bein(s, 0).translate(-0.8, 0), bein(s, 1).translate(-0.8, 0), pen.stroke(hell, 0.8));
    }
    // Querbalken mit Schnee und je drei Rollen.
    c
      ..drawLine(pen.p(0.5 - spur - 0.2, 0.5, z), pen.p(0.5 + spur + 0.2, 0.5, z), pen.stroke(stahl, 4))
      ..drawLine(pen.p(0.5 - spur - 0.2, 0.5, z + 0.05), pen.p(0.5 + spur + 0.2, 0.5, z + 0.05), pen.stroke(_weiss, 2));
    for (final s in const [-1.0, 1.0]) {
      for (final v in const [0.14, 0.5, 0.86]) {
        final m = pen.p(0.5 + s * spur, v, z - 0.1);
        c
          ..drawCircle(m, 3.6, pen.fill(const Color(0xFF23282E)))
          ..drawCircle(m, 2.4, pen.fill(hell))
          ..drawCircle(m, 0.9, pen.fill(const Color(0xFF23282E)));
      }
    }
  }

  /// Beide Seile von der Hauswand über die Stützen bis in die Nacht. [pen] steht
  /// auf der Kachel der Trasse gleich hinter dem Haus.
  void seile(IsoPen pen, int y) {
    final c = pen.c;
    double v(num kachel) => kachel - y + 0.5;
    final halt = [(v(0) + 0.5, wandhoehe), for (final (sy, z) in stuetzen) (v(sy), z - 0.02), (v(-16), 6.6)];
    for (final s in const [-1.0, 1.0]) {
      for (var i = 0; i + 1 < halt.length; i++) {
        final (v0, z0) = halt[i];
        final (v1, z1) = halt[i + 1];
        final weg = Path();
        for (var k = 0; k <= 14; k++) {
          final t = k / 14, durchhang = 0.34 * 4 * t * (1 - t);
          final o = pen.p(0.5 + s * spur, v0 + (v1 - v0) * t, z0 + (z1 - z0) * t - durchhang);
          k == 0 ? weg.moveTo(o.dx, o.dy) : weg.lineTo(o.dx, o.dy);
        }
        final blass = i == halt.length - 2 ? 0.45 : 1.0;
        c
          ..drawPath(weg, pen.stroke(withAlpha(const Color(0xFF141A22), 0.75 * blass), 1.6))
          ..drawPath(weg.shift(const Offset(0, -0.9)), pen.stroke(withAlpha(const Color(0xFFDCE7F1), 0.6 * blass), 0.7));
      }
    }
  }

  /// Vergessener Güterwagen auf dem Abstellgleis, mit einem Meter Schnee drauf.
  void gueterwagen(IsoPen pen, Rng rng) {
    final c = pen.c;
    const l = 5.2;
    weicherFleck(c, pen.p(l / 2, 0.6, 0), 150, 40, 0.46, const Color(0xFF16233C), 0.45);
    for (final u in const [0.7, 1.5, 3.7, 4.5]) {
      final m = pen.p(u, 1.42, 0.16);
      c
        ..drawCircle(m, 5.6, pen.fill(const Color(0xFF1C1F23)))
        ..drawCircle(m, 3.6, pen.fill(const Color(0xFF4A5058)))
        ..drawCircle(m, 1.2, pen.fill(const Color(0xFF1C1F23)));
    }
    final holz = mix(const Color(0xFF6E3B2C), pal.fog, 0.14);
    pen.box(0, -0.4, l, 1.4, 0.24, 0.34, const Color(0xFF2B2E33));
    pen.box(0.04, -0.36, l - 0.04, 1.36, 0.34, 1.34, holz);
    for (var i = 1; i < 21; i++) {
      final u = l * i / 21;
      c.drawLine(pen.p(u, 1.36, 0.36), pen.p(u, 1.36, 1.32), pen.stroke(withAlpha(_schwarz, 0.3), 0.8));
    }
    pen.frontRect(2.0, 3.2, 0.38, 1.26, 1.36, pen.fill(shade(holz, -0.18)));
    c
      ..drawLine(pen.p(2.0, 1.37, 0.4), pen.p(3.2, 1.37, 1.24), pen.stroke(shade(holz, -0.45), 2))
      ..drawLine(pen.p(1.9, 1.37, 1.28), pen.p(4.3, 1.37, 1.28), pen.stroke(const Color(0xFF2B2E33), 1.6));
    pen.frontRect(0.4, 1.2, 0.86, 1.1, 1.36, pen.fill(withAlpha(const Color(0xFFE9E2D0), 0.55)));
    // Schneehaube mit weicher Kante.
    pen.box(-0.08, -0.46, l + 0.08, 1.46, 1.34, 1.56, const Color(0xFFC9D6E4), top: const Color(0xFFF1F6FB));
    for (var i = 0; i < 15; i++) {
      final u = l * i / 14;
      c.drawCircle(pen.p(u, 1.46, 1.34 + rng.nextDouble() * 0.05), 3 + rng.nextDouble() * 2, pen.fill(const Color(0xFFDDE6F0)));
    }
    for (var i = 0; i < 9; i++) {
      final o = pen.p(0.3 + i * 0.58, 1.46, 1.3);
      c.drawPath(Path()..addPolygon([o.translate(-1.1, 0), o.translate(1.1, 0), o.translate(0, 5 + rng.nextDouble() * 8)], true), pen.fill(const Color(0xBFD6E8F4)));
    }
  }

  /// Lichtsignal am Gleis: zwei Augen, das rote leuchtet.
  void signal(IsoPen pen) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.5, 0.5, 0), 12, 6, 0, _weiss, 0.9);
    c.drawLine(pen.p(0.5, 0.5, 0), pen.p(0.5, 0.5, 1.5), pen.stroke(const Color(0xFF59616A), 2.6));
    pen.box(0.3, 0.38, 0.7, 0.62, 0.95, 1.6, const Color(0xFF20242A), top: _weiss);
    c
      ..drawCircle(pen.p(0.5, 0.63, 1.44), 3.2, pen.fill(_rot))
      ..drawCircle(pen.p(0.5, 0.63, 1.44).translate(-0.7, -0.7), 1.2, pen.fill(const Color(0xFFFFC2B4)))
      ..drawCircle(pen.p(0.5, 0.63, 1.14), 3, pen.fill(const Color(0xFF17301F)));
  }

  // --- Leben -------------------------------------------------------------------

  /// Oben auf der Tannenhöhe: das Warnlicht am Mast und drei Fenster, in denen
  /// niemand Licht haben dürfte. Der Schneefall lässt sie kommen und gehen.
  void leben(Canvas c, Rect cull, double t) {
    final o = Iso.toScreen(trasse - 1.0, -17.0, 8.2);
    if (!cull.inflate(120).contains(o)) return;
    final sicht = 0.55 + 0.3 * math.sin(t * 0.23) + 0.15 * math.sin(t * 0.61 + 1);
    final phase = (t % 2.4) / 2.4;
    final puls = phase < 0.12 ? phase / 0.12 : math.max(0.0, 1 - (phase - 0.12) / 0.5);
    final mast = o.translate(-9, -30);
    weicherFleck(c, mast, 26, 26, 0, _rot, 0.4 * puls * sicht);
    c.drawCircle(mast, 1.5, Paint()..color = withAlpha(const Color(0xFFFFB0A0), (0.2 + 0.8 * puls) * sicht));
    weicherFleck(c, o, 42, 20, 0, _warm, 0.26 * sicht);
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromCenter(center: o.translate(i * 7.0 - 7, i * 1.6), width: 3.4, height: 3), Paint()..color = withAlpha(const Color(0xFFFFE2A8), (i == 1 ? 0.95 : 0.6) * sicht));
    }
  }
}
