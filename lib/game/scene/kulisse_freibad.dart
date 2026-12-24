import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'iso_pen.dart';
import 'palette.dart';

/// Freibad im Hochsommer (Kulisse `freibad`): Hinter der Kasse läuft eine
/// Straße, auf der die Luft flimmert, davor stehen die Räder der Badegäste und
/// ein Eiswagen. Links führt eine Kastanienallee herunter, vorn und rechts
/// geht die Liegewiese weiter bis zur Hecke. Nur Darstellung.
class Freibad {
  const Freibad(this.w, this.h, this.pal);

  final int w, h;
  final ScenePalette pal;

  /// Radweg und Gehweg am Bad bis −2, Fahrbahn −6 bis −3, drüben −7, Häuser ab −8.
  static const gehweg = -2, bahnVon = -6, bahnBis = -3, drueben = -7, front = -8;

  /// Weg unter den Kastanien.
  static const alleeVon = -5, alleeBis = -4;

  /// So weit reicht die Liegewiese über das Bad hinaus.
  static const wiese = 7;

  static const _schwarz = Color(0xFF000000), _weiss = Color(0xFFFFFFFF);

  // --- Boden -------------------------------------------------------------------

  /// Fahrbahnränder, Zebrastreifen vor dem Vorplatz, Bordsteine und Hitzeflimmern.
  void male(Canvas c, double weit) {
    final x0 = -weit, x1 = w + weit;
    const y0 = bahnVon + 0.0, y1 = bahnBis + 1.0, mitte = (y0 + y1) / 2;
    final weiss = Paint()..color = const Color(0xB8E8E4D6);
    for (var x = x0; x < x1; x += 1.8) {
      c.drawRect(Rect.fromLTWH(x, mitte - 0.04, 0.9, 0.08), weiss);
    }
    for (var i = 0; i < 7; i++) {
      c.drawRect(Rect.fromLTWH(5.0, y0 + 0.22 + i * 0.54, 2.2, 0.32), weiss);
    }
    final stein = Paint()..color = mix(const Color(0xFFA5A098), pal.fog, 0.1), rinne = Paint()..color = withAlpha(_schwarz, 0.35);
    for (final (y, zu) in const [(y0, 0.1), (y1, -0.1)]) {
      c
        ..drawRect(Rect.fromLTRB(x0, math.min(y, y + zu), x1, math.max(y, y + zu) + 0.02), rinne)
        ..drawRect(Rect.fromLTRB(x0, y - 0.07, x1, y + 0.07), stein);
    }
    // Die Luft flimmert: Weit hinten spiegelt der Asphalt wie Wasser.
    final rng = Rng(0x68697a);
    for (var i = 0; i < 34; i++) {
      final o = Offset(x0 + rng.nextDouble() * (x1 - x0), y0 + 0.5 + rng.nextDouble() * 2.6);
      weicherFleck(c, o, 1.3 + rng.nextDouble() * 1.6, 0.16 + rng.nextDouble() * 0.2, (rng.nextDouble() - 0.5) * 0.12, rng.chance(0.7) ? const Color(0xFFBFD8E2) : const Color(0xFFFFE6B8), 0.16 + rng.nextDouble() * 0.14);
    }
  }

  // --- Dinge -------------------------------------------------------------------

  /// Alte Rosskastanie: kurzer Stamm, breite runde Krone, darin die stacheligen Früchte.
  void kastanie(IsoPen pen, Rng rng) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.75, 0.8, 0), 60, 30, 0, _schwarz, 0.45);
    final rinde = mix(const Color(0xFF5A4636), pal.fog, 0.1);
    pen.cylinder(0.5, 0.5, 0.15, 0, 1.0, rinde, rTop: 0.11);
    for (final (u, v) in const [(0.12, 0.42), (0.9, 0.5), (0.5, 0.15)]) {
      c.drawLine(pen.p(0.5, 0.5, 0.75), pen.p(u, v, 1.3), pen.stroke(shade(rinde, -0.1), 4));
    }
    final gruen = mix(const Color(0xFF3C6B2C), pal.fog, 0.08);
    // Hinten dunkel, vorn und oben hell.
    const ballen = [(0.05, 0.05, 1.5, 0.62, -0.28), (0.95, 0.1, 1.55, 0.6, -0.24), (0.0, 0.8, 1.35, 0.6, -0.12), (0.95, 0.9, 1.3, 0.62, -0.16), (0.5, 0.5, 1.75, 0.78, 0.0), (0.3, 0.35, 2.3, 0.6, 0.12), (0.7, 0.6, 2.2, 0.52, 0.06)];
    for (final (u, v, z, r, ton) in ballen) {
      pen.laub(u, v, z, r, shade(gruen, ton), rng);
    }
    for (var i = 0; i < 26; i++) {
      final (u, v, z, r, _) = ballen[2 + rng.nextInt(5)];
      final a = rng.nextDouble() * math.pi * 2, k = r * math.sqrt(rng.nextDouble()) * 0.8;
      final o = pen.p(u, v, z).translate(math.cos(a) * k * 26, math.sin(a) * k * 24);
      if (i.isEven) {
        _fingerblatt(c, o, 4.2 + rng.nextDouble() * 1.8, rng.nextDouble() * 0.8 - 0.4, shade(gruen, 0.2 + rng.nextDouble() * 0.25));
      } else {
        c
          ..drawCircle(o, 1.7, Paint()..color = const Color(0xFFA9B75A))
          ..drawCircle(o.translate(-0.5, -0.5), 0.7, Paint()..color = const Color(0xFFD3DC8E));
        for (var s = 0; s < 6; s++) {
          final w = s * math.pi / 3;
          c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * 2.5, pen.stroke(const Color(0xCC8B9A46), 0.5));
        }
      }
    }
  }

  /// Ein Kastanienblatt: fünf Finger an einem Stiel.
  static void _fingerblatt(Canvas c, Offset m, double l, double winkel, Color farbe) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(winkel);
    final p = Paint()..color = farbe;
    for (final (a, k) in const [(-1.25, 0.72), (-0.62, 0.92), (0.0, 1.0), (0.62, 0.92), (1.25, 0.72)]) {
      c
        ..save()
        ..rotate(a)
        ..drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(l * 0.24, -l * k * 0.6, 0, -l * k)
            ..quadraticBezierTo(-l * 0.24, -l * k * 0.6, 0, 0),
          p,
        )
        ..restore();
    }
    c.restore();
  }

  static const _stoffe = [(Color(0xFFD9543F), Color(0xFFF4EBD8)), (Color(0xFF2F8FA6), Color(0xFFF1EFE4)), (Color(0xFFE8B23C), Color(0xFFF7F0DC)), (Color(0xFF5B9A57), Color(0xFFEDEBD8)), (Color(0xFF8A5FA6), Color(0xFFF0E2EE))];

  /// Badetuch im Gras; dabei liegt eine Tasche, ein Ball oder ein Buch.
  void handtuch(IsoPen pen, Rng rng) {
    final c = pen.c;
    final (farbe, hell) = _stoffe[rng.nextInt(_stoffe.length)];
    final laengs = rng.chance(0.5), schraeg = (rng.nextDouble() - 0.5) * 0.22;
    Offset ecke(double a, double b) => laengs ? pen.p(0.02 + a * 0.96, 0.22 + b * 0.5 + schraeg * (a - 0.5), 0.02) : pen.p(0.22 + b * 0.5 + schraeg * (a - 0.5), 0.02 + a * 0.96, 0.02);
    Path streifen(double von, double bis) => Path()..addPolygon([ecke(von, 0), ecke(bis, 0), ecke(bis, 1), ecke(von, 1)], true);
    c.drawPath(streifen(0, 1).shift(const Offset(1, 1.4)), pen.fill(withAlpha(_schwarz, 0.3)));
    c.drawPath(streifen(0, 1), pen.fill(hell));
    for (var i = 0; i < 5; i++) {
      c.drawPath(streifen(i * 0.2 + 0.03, i * 0.2 + 0.13), pen.fill(farbe));
    }
    c.drawPath(streifen(0, 1), pen.stroke(withAlpha(_schwarz, 0.18), 0.6));
    switch (rng.nextInt(4)) {
      case 0:
        pen.sphere(0.95, 0.92, 0.13, 0.13, const Color(0xFFF2F0E8));
        final o = pen.p(0.95, 0.92, 0.13);
        c.drawArc(Rect.fromCenter(center: o, width: 7.6, height: 7.6), -1.2, 1.3, false, pen.stroke(const Color(0xFFD9543F), 2));
        c.drawArc(Rect.fromCenter(center: o, width: 7.6, height: 7.6), 1.9, 1.3, false, pen.stroke(const Color(0xFF2F8FA6), 2));
      case 1:
        pen.box(0.8, 0.8, 1.08, 1.0, 0, 0.2, const Color(0xFFC79A5B));
        c.drawArc(Rect.fromCenter(center: pen.p(0.94, 0.9, 0.24), width: 8, height: 9), math.pi, math.pi, false, pen.stroke(const Color(0xFF7A5630), 1.2));
      case 2:
        final o = ecke(0.75, 0.5);
        c
          ..drawPath(Path()..addPolygon([o + const Offset(-6, 0), o + const Offset(0, -3), o + const Offset(6, 0), o + const Offset(0, 3)], true), pen.fill(const Color(0xFFF7F2E4)))
          ..drawLine(o + const Offset(-3, -1.5), o + const Offset(3, 1.5), pen.stroke(const Color(0xFF9C8F78), 0.8));
      default:
    }
  }

  /// Sonnenschirm mit acht Bahnen, etwas geneigt.
  void schirm(IsoPen pen, Rng rng) {
    final c = pen.c;
    final (farbe, hell) = _stoffe[rng.nextInt(_stoffe.length)];
    pen.oval(0.8, 0.85, 0, 0.55, pen.fill(withAlpha(_schwarz, 0.25)));
    c.drawLine(pen.p(0.5, 0.5, 0), pen.p(0.46, 0.46, 1.18), pen.stroke(const Color(0xFFE2DBCB), 1.8));
    final spitze = pen.p(0.44, 0.44, 1.22);
    Offset rand(int i) {
      final a = i * math.pi / 4 + 0.2;
      return pen.p(0.5 + math.cos(a) * 0.62, 0.5 + math.sin(a) * 0.62, 0.88);
    }

    // Erst die hinteren Bahnen, dann die vorderen.
    final reihe = [for (var i = 0; i < 8; i++) i]..sort((a, b) => (rand(a).dy + rand(a + 1).dy).compareTo(rand(b).dy + rand(b + 1).dy));
    for (final i in reihe) {
      final a = rand(i), b = rand(i + 1), m = (a + b) / 2 + const Offset(0, 1.6);
      c.drawPath(
        Path()
          ..moveTo(spitze.dx, spitze.dy)
          ..lineTo(a.dx, a.dy)
          ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy)
          ..close(),
        pen.fill(shade(i.isEven ? farbe : hell, (spitze.dx - m.dx) * 0.012 - 0.04)),
      );
    }
    c.drawCircle(spitze, 1.3, pen.fill(hell));
  }

  /// Eiswagen am Straßenrand: Markise über dem Fenster, auf dem Dach eine Waffel mit drei Kugeln.
  void eiswagen(IsoPen pen) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.4, 0.7, 0), 74, 30, 0, _schwarz, 0.5);
    const rosa = Color(0xFFE58FA0), creme = Color(0xFFF5EAD2), dunkel = Color(0xFF2A2C31);
    for (final u in const [-0.72, 1.22]) {
      pen.box(u - 0.2, 0.7, u + 0.2, 0.86, 0, 0.1, dunkel);
    }
    pen.box(-1.05, 0.05, 1.2, 0.86, 0.12, 0.62, rosa);
    pen.box(-1.05, 0.05, 1.2, 0.86, 0.62, 1.32, creme);
    // Fahrerhaus mit schräger Scheibe.
    pen.box(1.2, 0.1, 1.72, 0.84, 0.12, 0.62, rosa);
    pen.poly([pen.p(1.2, 0.84, 0.62), pen.p(1.72, 0.84, 0.62), pen.p(1.42, 0.84, 1.18), pen.p(1.2, 0.84, 1.18)], pen.fill(shade(const Color(0xFF8FC3CF), -0.12)));
    pen.poly([pen.p(1.72, 0.1, 0.62), pen.p(1.72, 0.84, 0.62), pen.p(1.42, 0.84, 1.18), pen.p(1.42, 0.1, 1.18)], pen.fill(const Color(0xFFA9D6DE)));
    pen.poly([pen.p(1.2, 0.1, 1.18), pen.p(1.42, 0.1, 1.18), pen.p(1.42, 0.84, 1.18), pen.p(1.2, 0.84, 1.18)], pen.fill(shade(creme, 0.1)));
    pen.onFront(0.861, () {
      final glas = Paint()..color = const Color(0xFF3A4A52);
      c
        ..drawRect(const Rect.fromLTRB(-0.72, 0.68, 0.72, 1.12), glas)
        ..drawRect(const Rect.fromLTRB(-0.78, 0.62, 0.78, 0.68), Paint()..color = const Color(0xFFB98A56));
      // In der Theke die Eissorten.
      const sorten = [Color(0xFFF3E2B8), Color(0xFF8A5A3A), Color(0xFFE77F8E), Color(0xFFA8CE8B), Color(0xFFF2C95C)];
      for (final (i, f) in sorten.indexed) {
        c.drawOval(Rect.fromCenter(center: Offset(-0.56 + i * 0.28, 0.74), width: 0.24, height: 0.13), Paint()..color = f);
      }
      for (final u in const [-0.72, 1.36]) {
        c
          ..drawCircle(Offset(u, 0.14), 0.17, Paint()..color = dunkel)
          ..drawCircle(Offset(u, 0.14), 0.08, Paint()..color = const Color(0xFFD8D5CC));
      }
    });
    // Gestreifte Markise.
    const n = 8;
    for (var i = 0; i < n; i++) {
      final l = -0.82 + 1.64 * i / n, r = -0.82 + 1.64 * (i + 1) / n, f = i.isEven ? const Color(0xFFD9543F) : const Color(0xFFF8F1E0);
      pen.poly([pen.p(l, 0.86, 1.24), pen.p(r, 0.86, 1.24), pen.p(r, 1.26, 1.04), pen.p(l, 1.26, 1.04)], pen.fill(f));
      pen.poly([pen.p(l, 1.26, 1.04), pen.p(r, 1.26, 1.04), pen.p(r, 1.26, 0.97), pen.p((l + r) / 2, 1.26, 0.93), pen.p(l, 1.26, 0.97)], pen.fill(shade(f, -0.18)));
    }
    // Die Waffel.
    final fuss = pen.p(0.1, 0.45, 1.34);
    c.drawPath(Path()..addPolygon([fuss, fuss + const Offset(-7, -17), fuss + const Offset(7, -17)], true), pen.fill(const Color(0xFFD9A45C)));
    for (var i = 1; i < 4; i++) {
      c
        ..drawLine(fuss + Offset(-7.0 + i * 3.5, -17), fuss + Offset(-1.2 + i * 1.8, -4.0 * i / 2), pen.stroke(const Color(0x66895A24), 0.7))
        ..drawLine(fuss + Offset(7.0 - i * 3.5, -17), fuss + Offset(1.2 - i * 1.8, -4.0 * i / 2), pen.stroke(const Color(0x66895A24), 0.7));
    }
    for (final (dx, dy, f) in const [(-4.2, -20.0, Color(0xFFE77F8E)), (4.2, -20.0, Color(0xFFF3E2B8)), (0.0, -26.0, Color(0xFF8A5A3A))]) {
      final o = fuss + Offset(dx, dy);
      c
        ..drawCircle(o, 5.4, pen.fill(f))
        ..drawCircle(o.translate(-1.6, -1.8), 1.8, pen.fill(withAlpha(_weiss, 0.45)));
    }
  }
}
