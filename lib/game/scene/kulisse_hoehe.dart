import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt, Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Blick von oben (Kulisse `hoehe`): Unter dem Turm fällt die Mauer ab und
/// verliert sich im Dunst, tief unten liegen Baumwipfel, eine Straße und ein
/// kleines Dorf.
class Hoehenblick {
  Hoehenblick(this.breite, this.hoehe, this.karte, this.pal);

  /// Größe der Karte in Kacheln.
  final int breite, hoehe;

  /// Gehört die Kachel zur Karte?
  final bool Function(int x, int y) karte;
  final ScenePalette pal;

  static const _dunst = Color(0xFF8EA3C8);
  static const _tiefblau = Color(0xFF223049);
  static const _warm = Color(0xFFFFC777);

  /// So weit reicht die Mauer sichtbar hinab.
  static const tiefe = 4.4;

  /// Mitte der Straße unten im Tal, quer vor dem Turm.
  double strasseY(double x) => hoehe + 5.4 + 1.1 * math.sin(x * 0.42 + 0.6);

  bool aufStrasse(int x, int y) => (y + 0.5 - strasseY(x + 0.5)).abs() < 0.75;

  /// Kacheln der Häuser, links und rechts der Straße.
  late final List<Pt> haeuser = [
    for (final (x, seite) in const [(-3, 1.7), (0, -1.6), (3, 1.7), (5, -1.6), (8, 1.8), (10, -1.6), (13, 1.7), (17, -1.6), (19, 1.7)])
      Pt(x, (strasseY(x + 0.5) + seite - 0.5).round()),
  ];

  /// Straße im Tal, in Bodenkoordinaten.
  void strasse(Canvas c, double x0, double x1) {
    final weg = Path()..moveTo(x0, strasseY(x0));
    for (var x = x0 + 0.5; x <= x1; x += 0.5) {
      weg.lineTo(x, strasseY(x));
    }
    Paint strich(Color f, double b) => Paint()
      ..color = f
      ..style = PaintingStyle.stroke
      ..strokeWidth = b
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(weg, strich(const Color(0x66000000), 0.78));
    c.drawPath(weg, strich(mix(const Color(0xFF7C7466), _tiefblau, 0.35), 0.5));
    c.drawPath(weg, strich(mix(const Color(0xFFA39A88), _tiefblau, 0.35), 0.24));
  }

  /// Dichte Wipfel auf einer Kachel, von schräg oben gesehen.
  void wipfel(IsoPen pen, Rng rng) {
    final n = 3 + rng.nextInt(2);
    final orte = [for (var i = 0; i < n; i++) (0.1 + 0.8 * ((i + rng.nextDouble()) / n), rng.nextDouble())]
      ..sort((a, b) => (a.$1 + a.$2).compareTo(b.$1 + b.$2));
    for (final (u, v) in orte) {
      final m = pen.p(u, v, 0.1);
      final ton = mix(rng.chance(0.3) ? const Color(0xFF2C5043) : const Color(0xFF3C5A38), _tiefblau, 0.2 + rng.nextDouble() * 0.14);
      final f = shade(ton, (rng.nextDouble() - 0.5) * 0.24);
      if (rng.chance(0.34)) {
        // Tanne: schlanke Spitze mit zwei Lagen.
        final h = 14.0 + rng.nextDouble() * 6, b = 4.6 + rng.nextDouble() * 1.6;
        pen.c.drawOval(Rect.fromCenter(center: m.translate(2, 2), width: b * 2.6, height: b * 1.2), pen.fill(const Color(0x55000000)));
        for (final (o, k) in const [(0.0, 1.0), (0.36, 0.7)]) {
          final fuss = m.dy - h * o;
          pen.poly([Offset(m.dx - b * k, fuss), Offset(m.dx, m.dy - h * (o + 0.64)), Offset(m.dx, fuss + b * 0.34 * k)], pen.fill(shade(f, 0.14)));
          pen.poly([Offset(m.dx + b * k, fuss), Offset(m.dx, m.dy - h * (o + 0.64)), Offset(m.dx, fuss + b * 0.34 * k)], pen.fill(shade(f, -0.36)));
        }
        continue;
      }
      // Laubkrone aus mehreren Büscheln, das Licht kommt von links oben.
      final r = 7.0 + rng.nextDouble() * 4.2;
      pen.c.drawOval(Rect.fromCenter(center: m.translate(2.4, r * 0.62), width: r * 2.2, height: r * 1.2), pen.fill(const Color(0x66000000)));
      final krone = Path()..fillType = PathFillType.nonZero;
      final dreh = rng.nextDouble() * math.pi;
      for (var i = 0; i < 6; i++) {
        final a = dreh + i * math.pi / 3, k = r * (0.42 + rng.nextDouble() * 0.16);
        krone.addOval(Rect.fromCenter(center: m.translate(math.cos(a) * k, math.sin(a) * k * 0.72), width: r * (0.95 + rng.nextDouble() * 0.35), height: r * (0.8 + rng.nextDouble() * 0.25)));
      }
      pen.c.drawPath(
        krone,
        Paint()..shader = Gradient.radial(m.translate(-r * 0.5, -r * 0.5), r * 1.8, [shade(f, 0.2), f, shade(f, -0.48)], const [0, 0.4, 1]),
      );
      for (var i = 0; i < 7; i++) {
        final a = rng.nextDouble() * 2 * math.pi, k = math.sqrt(rng.nextDouble()) * 0.9;
        final o = m.translate(math.cos(a) * r * k, math.sin(a) * r * k * 0.74);
        final hell = (o.dx - m.dx) + (o.dy - m.dy) * 1.3 < 0;
        pen.c.drawOval(Rect.fromCenter(center: o, width: r * 0.42, height: r * 0.26), pen.fill(withAlpha(shade(f, hell ? 0.34 : -0.45), 0.42)));
      }
    }
  }

  /// Kleines Haus mit Satteldach; die meisten Fenster leuchten noch.
  void haus(IsoPen pen, Rng rng) {
    final putz = mix(const Color(0xFFD8CBB2), _tiefblau, 0.24);
    final dach = mix(rng.chance(0.5) ? const Color(0xFF7A4436) : const Color(0xFF55525A), _tiefblau, 0.16);
    pen.c.drawOval(pen.groundOval(0.56, 0.6, 0, 0.6), pen.fill(const Color(0x59000000)));
    pen.box(0.1, 0.2, 0.9, 0.8, 0, 0.36, putz);
    pen.poly([pen.p(0.9, 0.2, 0.36), pen.p(0.9, 0.8, 0.36), pen.p(0.9, 0.5, 0.68)], pen.fill(shade(putz, -0.34)));
    pen.box(0.26, 0.3, 0.36, 0.4, 0.5, 0.86, shade(dach, -0.2));
    pen.poly([pen.p(0.02, 0.5, 0.72), pen.p(0.98, 0.5, 0.72), pen.p(0.98, 0.9, 0.3), pen.p(0.02, 0.9, 0.3)], pen.fill(shade(dach, 0.1)));
    for (var i = 1; i < 5; i++) {
      final t = i / 5;
      pen.c.drawLine(pen.p(0.02, 0.5 + 0.4 * t, 0.72 - 0.42 * t), pen.p(0.98, 0.5 + 0.4 * t, 0.72 - 0.42 * t), pen.stroke(withAlpha(shade(dach, -0.5), 0.5), 0.7));
    }
    pen.c.drawLine(pen.p(0.02, 0.5, 0.72), pen.p(0.98, 0.5, 0.72), pen.stroke(shade(dach, 0.35), 1.1));
    for (final u in const [0.22, 0.46, 0.7]) {
      final an = rng.chance(0.75);
      pen.frontRect(u, u + 0.14, 0.07, 0.25, 0.8, pen.fill(an ? _warm : const Color(0xFF141B2A)));
    }
    final an = rng.chance(0.6);
    pen.onSide(0.9, () => pen.c.drawRect(const Rect.fromLTRB(0.42, 0.12, 0.58, 0.28), Paint()..color = an ? _warm : const Color(0xFF141B2A)));
    weicherFleck(pen.c, pen.p(0.5, 1.0, 0.1), 26, 13, 0.3, _warm, 0.36);
  }

  /// Laternen entlang der Straße, als Lichtpunkte von oben.
  void lichter(Canvas c, bool Function(int x, int y) da) {
    for (var x = -9.0; x < breite + 9; x += 3.4) {
      final y = strasseY(x) - 0.4;
      if (!da(x.floor(), y.floor())) continue;
      final o = Iso.toScreen(x, y, 0.3);
      weicherFleck(c, o.translate(0, 9), 20, 9, 0, _warm, 0.34);
      weicherFleck(c, o, 6, 6, 0, const Color(0xFFFFE0A8), 0.6);
      c.drawCircle(o, 1.5, Paint()..color = const Color(0xFFFFF3D6));
    }
  }

  /// Außenmauer unter der Karte: Süd- und Ostseite, nach unten im Dunst.
  void mauer(Canvas c) {
    final stein = mix(mix(pal.wall, const Color(0xFF8A7F74), 0.55), _tiefblau, 0.16);
    for (var y = 0; y < hoehe; y++) {
      for (var x = 0; x < breite; x++) {
        if (!karte(x, y) || karte(x, y + 1)) continue;
        final a = x;
        while (x < breite && karte(x, y) && !karte(x, y + 1)) {
          x++;
        }
        IsoPen(c, a.toDouble(), y.toDouble()).onFront(1, () => _mauerfeld(c, (x - a).toDouble(), shade(stein, -0.06), y, frei: x >= breite || !karte(x, y + 1)));
      }
    }
    for (var x = 0; x < breite; x++) {
      for (var y = 0; y < hoehe; y++) {
        if (!karte(x, y) || karte(x + 1, y)) continue;
        final a = y;
        while (y < hoehe && karte(x, y) && !karte(x + 1, y)) {
          y++;
        }
        IsoPen(c, x.toDouble(), a.toDouble()).onSide(1, () => _mauerfeld(c, (y - a).toDouble(), shade(stein, -0.36), x + 50, frei: y >= hoehe || !karte(x + 1, y)));
      }
    }
  }

  /// Ein Stück Mauer in seiner Ebene. [frei]: Am Ende verdeckt es kein Vorbau.
  void _mauerfeld(Canvas c, double laenge, Color stein, int samen, {required bool frei}) {
    final rng = Rng(samen * 7919 + laenge.toInt() * 31 + 3);
    const lage = 0.24;
    final n = (tiefe / lage).round();
    double kraft(double z) {
      final t = (1 + z / tiefe).clamp(0.0, 1.0);
      return t * t * (3 - 2 * t);
    }

    for (var i = 0; i < n; i++) {
      final oben = -i * lage, k = kraft(oben - lage / 2);
      final f = mix(stein, _dunst, (1 - k) * 0.3);
      c.drawRect(Rect.fromLTRB(0, oben - lage, laenge, oben + 0.004), Paint()..color = withAlpha(f, k));
      var u = i.isOdd ? -0.24 : 0.0;
      while (u < laenge) {
        final b = 0.4 + rng.nextDouble() * 0.26;
        final l = math.max(0.0, u), r = math.min(laenge, u + b);
        if (r > l) {
          final h = (rng.nextDouble() - 0.5) * 0.4;
          c.drawRect(Rect.fromLTRB(l, oben - lage, r, oben), Paint()..color = withAlpha(shade(f, h), k * 0.55));
          c.drawLine(Offset(l, oben - 0.02), Offset(r, oben - 0.02), Paint()
            ..color = withAlpha(shade(f, 0.5), k * 0.28)
            ..strokeWidth = 0.02);
          c.drawLine(Offset(r, oben - lage), Offset(r, oben), Paint()
            ..color = withAlpha(shade(f, -0.65), k * 0.6)
            ..strokeWidth = 0.022);
        }
        u += b;
      }
      c.drawLine(Offset(0, oben - lage), Offset(laenge, oben - lage), Paint()
        ..color = withAlpha(shade(f, -0.65), k * 0.6)
        ..strokeWidth = 0.022);
    }
    // Kranz unter der Brüstung: Kragsteine mit Bögen dazwischen.
    c.drawRect(Rect.fromLTRB(0, -0.62, laenge, -0.12), Paint()..color = withAlpha(shade(stein, 0.1), 0.9));
    for (var u = 0.1; u + 0.36 < laenge; u += 0.5) {
      final bogen = RRect.fromRectAndCorners(Rect.fromLTRB(u, -0.66, u + 0.34, -0.2), bottomLeft: const Radius.circular(0.17), bottomRight: const Radius.circular(0.17));
      c.drawRRect(bogen, Paint()..color = shade(stein, -0.62));
      c.drawRect(Rect.fromLTRB(u + 0.35, -0.66, u + 0.49, -0.54), Paint()..color = shade(stein, 0.24));
    }
    c.drawRect(Rect.fromLTRB(0, -0.12, laenge, 0), Paint()..color = shade(stein, 0.2));
    c.drawRect(Rect.fromLTRB(0, -0.15, laenge, -0.12), Paint()..color = shade(stein, -0.5));
    // Schmale Fenster in den Geschossen darunter.
    for (var u = 2.4; u < laenge - (frei ? 1 : 4); u += 4.6) {
      const z = -1.5;
      final warm = rng.chance(0.7);
      if (warm) weicherFleck(c, Offset(u, z), 0.9, 0.9, 0, _warm, 0.3);
      final nische = RRect.fromRectAndCorners(Rect.fromLTRB(u - 0.15, z - 0.42, u + 0.15, z + 0.42), bottomLeft: const Radius.circular(0.15), bottomRight: const Radius.circular(0.15));
      c.drawRRect(nische, Paint()..color = shade(stein, 0.28));
      final licht = RRect.fromRectAndCorners(Rect.fromLTRB(u - 0.08, z - 0.34, u + 0.08, z + 0.35), bottomLeft: const Radius.circular(0.08), bottomRight: const Radius.circular(0.08));
      c.drawRRect(licht, Paint()..color = warm ? _warm : const Color(0xFF10141F));
      c.drawLine(Offset(u, z - 0.34), Offset(u, z + 0.35), Paint()
        ..color = const Color(0xCC2A2018)
        ..strokeWidth = 0.025);
    }
  }

  /// Dunstbänke über dem Tal. [kraft] sagt je Kachel, wie deckend die Kulisse ist.
  void schleier(Canvas c, List<Pt> kacheln, double Function(Pt) kraft) {
    for (final t in kacheln) {
      final rng = Rng((t.x * 48271) ^ (t.y * 69621) ^ 0x5bd1);
      if (!rng.chance(0.13)) continue;
      final k = kraft(t);
      if (k < 0.12) continue;
      final o = Iso.toScreen(t.x + rng.nextDouble(), t.y + rng.nextDouble());
      weicherFleck(c, o, 70 + rng.nextDouble() * 80, 12 + rng.nextDouble() * 14, -0.06 + rng.nextDouble() * 0.12, _dunst, (0.1 + rng.nextDouble() * 0.12) * k);
    }
    // Am Fuß der Mauer steht der Dunst am dichtesten.
    for (var x = 0; x < breite; x++) {
      if (karte(x, hoehe - 1)) weicherFleck(c, Iso.toScreen(x + 0.5, hoehe.toDouble(), -tiefe * 0.82), 74, 26, 0.1, _dunst, 0.13);
    }
    for (var y = 0; y < hoehe; y++) {
      if (karte(breite - 1, y)) weicherFleck(c, Iso.toScreen(breite.toDouble(), y + 0.5, -tiefe * 0.82), 74, 26, -0.1, _dunst, 0.11);
    }
  }
}
