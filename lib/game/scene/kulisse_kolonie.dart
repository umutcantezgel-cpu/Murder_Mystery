import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Ein Nachbargarten der Kolonie: Kacheln [x0] bis [x1] und [y0] bis [y1],
/// umzäunt oder mit Hecke, das Tor zeigt zum Weg ([tor]: n, s, w oder o).
class Parzelle {
  const Parzelle(this.x0, this.y0, this.x1, this.y1, this.tor);

  final int x0, y0, x1, y1;
  final String tor;
}

/// Kleingartenanlage (Kulisse `kleingarten`): ringsum liegen die Gärten der
/// Nachbarn mit Lauben und Beeten, dahinter der Bahndamm mit der gefluteten
/// Unterführung, dem einzigen Weg hinaus. Mit [schnee] liegt sie im Winter:
/// weiße Dächer, Hecken und Beete, auf dem Wasser Eis. Nur Darstellung.
class Kolonie {
  Kolonie(this.w, this.h, this.pal, {this.schnee = false});

  final int w, h;
  final ScenePalette pal;
  final bool schnee;

  static const _schnee = Color(0xFFEAF0F7), _schneeschatten = Color(0xFFB4C4DA);
  static const _schwarz = Color(0xFF000000), _weiss = Color(0xFFFFFFFF);
  static const _warm = Color(0xFFFFC777);

  /// Fuß des Bahndamms und die linke Kachel des Wegs zur Unterführung.
  static const dammY = -10, tunnelX = 12;

  late final List<Parzelle> parzellen = [
    for (final x in const [-1, 6]) Parzelle(x, -8, x + 5, -3, 's'),
    for (var x = tunnelX + 3; x + 5 < w + 14; x += 7) Parzelle(x, -8, x + 5, -3, 's'),
    for (var y = -8; y + 5 < h + 14; y += 7) Parzelle(-11, y, -6, y + 5, 'o'),
    for (var y = 0; y + 5 < h + 2; y += 7) Parzelle(w + 4, y, w + 9, y + 5, 'w'),
    for (var x = -1; x + 5 < w + 14; x += 7) Parzelle(x, h + 4, x + 5, h + 9, 'n'),
  ];

  // --- Boden -------------------------------------------------------------------

  /// Wasser in der Unterführung und auf dem Weg davor.
  void male(Canvas c) {
    final see = Path()..moveTo(tunnelX - 0.4, dammY + 1.0);
    const rand = [(2.6, 1.0), (2.75, 2.2), (2.35, 3.4), (2.5, 4.4), (1.7, 5.5), (0.7, 5.8), (-0.2, 5.0), (-0.5, 3.8), (-0.3, 2.4)];
    for (var i = 0; i < rand.length; i++) {
      final (x, y) = rand[i];
      final (nx, ny) = rand[(i + 1) % rand.length];
      see.quadraticBezierTo(tunnelX + x, dammY + y, tunnelX + (x + nx) / 2, dammY + (y + ny) / 2);
    }
    see.close();
    c.drawPath(see.shift(const Offset(-0.06, -0.06)), Paint()
      ..color = const Color(0xAA2A221A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.34);
    c.drawPath(see, Paint()..shader = Gradient.linear(const Offset(0, dammY + 1.0), const Offset(0, dammY + 6.0), schnee ? const [Color(0xFF5C7688), Color(0xFFA9C0CE)] : const [Color(0xFF16262E), Color(0xFF355661)]));
    c.save();
    c.clipPath(see);
    final rng = Rng(0x776173);
    for (var i = 0; i < 26; i++) {
      final o = Offset(tunnelX - 0.4 + rng.nextDouble() * 3, dammY + 1 + rng.nextDouble() * 5);
      c.drawLine(o, o + const Offset(0.4, -0.4) * (0.4 + rng.nextDouble()), Paint()
        ..color = withAlpha(const Color(0xFFBCD8E0), 0.12 + rng.nextDouble() * 0.2)
        ..strokeWidth = 0.03);
    }
    c.restore();
  }

  // --- Dinge -------------------------------------------------------------------

  /// Einfassung an den Kanten der Kachel ([seiten] aus n, s, w, o).
  void einfassung(IsoPen pen, String seiten, Rng rng, {required bool hecke}) {
    void stueck(double u0, double v0, double u1, double v1) {
      if (hecke) {
        final f = mix(schnee ? const Color(0xFF35523A) : const Color(0xFF3E6B32), pal.fog, 0.1);
        pen.box(u0, v0, u1, v1, 0, 0.5, f, top: schnee ? _schnee : shade(f, 0.22));
        if (schnee) {
          // Die Haube hängt über, mal mehr und mal weniger.
          pen.box(u0, v0, u1, v1, 0.5, 0.6, _schneeschatten, top: _schnee);
          for (var i = 0; i < 4; i++) {
            final t = (i + rng.nextDouble()) / 4;
            pen.c.drawOval(Rect.fromCenter(center: pen.p(u0 + (u1 - u0) * t, v1, 0.5), width: 7, height: 3 + rng.nextDouble() * 2), pen.fill(_schneeschatten));
          }
          return;
        }
        for (var i = 0; i < 16; i++) {
          final t = rng.nextDouble(), s = rng.nextDouble();
          final o = i.isEven ? pen.p(u0 + (u1 - u0) * t, v0 + (v1 - v0) * s, 0.5) : pen.p(u0 + (u1 - u0) * t, v1, 0.5 * s);
          pen.c.drawOval(Rect.fromCenter(center: o, width: 3.4, height: 2), pen.fill(withAlpha(shade(f, rng.chance(0.5) ? 0.4 : -0.4), 0.6)));
        }
        return;
      }
      final f = mix(const Color(0xFFCFC4AC), pal.fog, 0.14);
      final laengs = u1 - u0 > v1 - v0;
      final mu = (u0 + u1) / 2, mv = (v0 + v1) / 2;
      for (final z in const [0.14, 0.34]) {
        pen.c.drawLine(laengs ? pen.p(u0, mv, z) : pen.p(mu, v0, z), laengs ? pen.p(u1, mv, z) : pen.p(mu, v1, z), pen.stroke(shade(f, -0.35), 1.5));
      }
      for (var i = 0; i < 5; i++) {
        final t = (i + 0.5) / 5;
        final a = laengs ? pen.p(u0 + (u1 - u0) * t, mv, 0) : pen.p(mu, v0 + (v1 - v0) * t, 0);
        final o = a.translate(0, -0.46 * Iso.unitZ);
        pen.c.drawPath(
          Path()..addPolygon([a.translate(-1.7, 0), o.translate(-1.7, 1.6), o.translate(0, -1), o.translate(1.7, 1.6), a.translate(1.7, 0)], true),
          pen.fill(shade(f, laengs ? 0.05 : -0.22)),
        );
        if (schnee) pen.c.drawOval(Rect.fromCenter(center: o, width: 4.6, height: 2.6), pen.fill(_schnee));
      }
    }

    const d = 0.26;
    if (seiten.contains('n')) stueck(0, 0, 1, d);
    if (seiten.contains('w')) stueck(0, 0, d, 1);
    if (seiten.contains('o')) stueck(1 - d, 0, 1, 1);
    if (seiten.contains('s')) stueck(0, 1 - d, 1, 1);
  }

  static const _anstriche = [Color(0xFF9A4636), Color(0xFF4E7A66), Color(0xFF5B7FA0), Color(0xFFC19A4A), Color(0xFF7A6A8E), Color(0xFFB9AE96)];

  /// Gartenlaube, gut zwei Kacheln breit: Bretterwände, Satteldach, Vordach.
  void laube(IsoPen pen, Rng rng, {required bool licht}) {
    final c = pen.c;
    final wand = mix(_anstriche[rng.nextInt(_anstriche.length)], pal.fog, 0.12), ziegel = mix(rng.chance(0.5) ? const Color(0xFF6A3A30) : const Color(0xFF4C4E55), pal.fog, 0.08);
    final dach = schnee ? const Color(0xFFD3DEEA) : ziegel;
    const u0 = -1.05, u1 = 0.85, v0 = -0.85, v1 = 0.6, z = 0.98, first = 1.62;
    weicherFleck(c, pen.p(0.1, 0.2, 0), 86, 38, 0, _schwarz, 0.5);
    pen.box(u0, v0, u1, v1, 0, z, wand);
    pen.poly([pen.p(u1, v0, z), pen.p(u1, v1, z), pen.p(u1, (v0 + v1) / 2, first)], pen.fill(shade(wand, -0.34)));
    // Bretterfugen.
    for (var i = 1; i < 12; i++) {
      final u = u0 + (u1 - u0) * i / 12;
      c.drawLine(pen.p(u, v1, 0), pen.p(u, v1, z), pen.stroke(withAlpha(shade(wand, -0.6), 0.45), 0.8));
    }
    for (var i = 1; i < 9; i++) {
      final v = v0 + (v1 - v0) * i / 9;
      c.drawLine(pen.p(u1, v, 0), pen.p(u1, v, z + (first - z) * (1 - (2 * i / 9 - 1).abs())), pen.stroke(withAlpha(shade(wand, -0.7), 0.45), 0.8));
    }
    // Tür und Fenster mit weißem Rahmen, davor ein Blumenkasten.
    const rahmen = Color(0xFFE8E0CC);
    final scheibe = licht ? _warm : const Color(0xFF26323C);
    pen.frontRect(-0.82, -0.38, 0, 0.8, v1, pen.fill(rahmen));
    pen.frontRect(-0.77, -0.43, 0.02, 0.76, v1, pen.fill(shade(wand, -0.3)));
    pen.frontRect(-0.7, -0.5, 0.46, 0.68, v1, pen.fill(scheibe));
    pen.frontRect(-0.1, 0.56, 0.36, 0.8, v1, pen.fill(rahmen));
    pen.frontRect(-0.05, 0.51, 0.4, 0.76, v1, pen.fill(scheibe));
    c.drawLine(pen.p(0.23, v1, 0.4), pen.p(0.23, v1, 0.76), pen.stroke(rahmen, 1.6));
    pen.box(-0.08, v1, 0.54, v1 + 0.1, 0.26, 0.35, const Color(0xFF6B4A30));
    if (schnee) pen.box(-0.08, v1, 0.54, v1 + 0.1, 0.35, 0.4, _schneeschatten, top: _schnee);
    for (var i = 0; i < 9 && !schnee; i++) {
      c.drawCircle(pen.p(-0.05 + i * 0.07, v1 + 0.06, 0.4 + 0.05 * rng.nextDouble()), 1.9, pen.fill(const [Color(0xFFD8564E), Color(0xFFEBC05A), Color(0xFFE59AB4)][i % 3]));
    }
    pen.onSide(u1, () {
      c.drawRect(const Rect.fromLTRB(-0.36, 0.38, 0.1, 0.78), Paint()..color = shade(rahmen, -0.3));
      c.drawRect(const Rect.fromLTRB(-0.31, 0.42, 0.05, 0.74), Paint()..color = licht ? shade(_warm, -0.12) : const Color(0xFF1E2830));
    });
    // Dach: Fläche zum Betrachter, Ortgang, Schindelreihen.
    const m = (v0 + v1) / 2, ue = 0.16;
    final fall = (first - z) / (v1 - m);
    pen.poly([pen.p(u0 - ue, m, first + 0.05), pen.p(u1 + ue, m, first + 0.05), pen.p(u1 + ue, v1 + ue, z - fall * ue + 0.05), pen.p(u0 - ue, v1 + ue, z - fall * ue + 0.05)], pen.fill(shade(dach, 0.12)));
    pen.poly([pen.p(u1 + ue, m, first + 0.05), pen.p(u1 + ue, v1 + ue, z - fall * ue + 0.05), pen.p(u1 + ue, v1 + ue, z - fall * ue - 0.02), pen.p(u1 + ue, m, first - 0.03)], pen.fill(shade(dach, -0.4)));
    pen.poly([pen.p(u1 + ue, m, first + 0.05), pen.p(u1 + ue, v0 - ue, z - fall * ue + 0.05), pen.p(u1 + ue, v0 - ue, z - fall * ue - 0.02), pen.p(u1 + ue, m, first - 0.03)], pen.fill(shade(dach, -0.5)));
    for (var i = 1; i < 6 && !schnee; i++) {
      final t = i / 6, v = m + (v1 + ue - m) * t, zz = first + 0.05 - fall * (v - m);
      c.drawLine(pen.p(u0 - ue, v, zz), pen.p(u1 + ue, v, zz), pen.stroke(withAlpha(shade(dach, -0.6), 0.5), 0.9));
    }
    c.drawLine(pen.p(u0 - ue, m, first + 0.05), pen.p(u1 + ue, m, first + 0.05), pen.stroke(shade(dach, 0.4), 1.5));
    if (schnee) {
      // Eiszapfen an der Traufe.
      for (var i = 0; i < 9; i++) {
        final o = pen.p(u0 + (u1 - u0) * (i + rng.nextDouble()) / 9, v1 + ue, z - fall * ue);
        c.drawLine(o, o.translate(0, 2 + rng.nextDouble() * 5), pen.stroke(const Color(0xD0DDEBF5), 1.1));
      }
    }
    if (licht) weicherFleck(c, pen.p(0.1, 1.1, 0), 46, 20, 0.2, _warm, 0.3);
  }

  /// Hochbeet mit Gemüse: Kohl, Salat, Tomaten an Stäben oder Blumen.
  void beet(IsoPen pen, Rng rng) {
    final c = pen.c;
    const holz = Color(0xFF7A5636), erde = Color(0xFF3B2A1E);
    pen.oval(0.55, 0.58, 0, 0.5, pen.fill(withAlpha(_schwarz, 0.3)));
    pen.box(0.06, 0.14, 0.94, 0.86, 0, 0.16, holz);
    pen.topRect(0.11, 0.19, 0.89, 0.81, 0.165, pen.fill(schnee ? _schnee : erde));
    if (schnee) {
      // Nur die Stäbe und ein paar Strünke schauen heraus.
      for (var i = 0; i < 5; i++) {
        final o = pen.p(0.2 + rng.nextDouble() * 0.6, 0.28 + rng.nextDouble() * 0.44, 0.17);
        final hoch = i < 2 ? 15.0 : 3 + rng.nextDouble() * 3;
        c.drawLine(o, o.translate(0, -hoch), pen.stroke(i < 2 ? const Color(0xFFB79A66) : const Color(0xFF6B6A4A), 1.3));
        c.drawCircle(o.translate(0, -hoch), 1.5, pen.fill(_schnee));
      }
      return;
    }
    final sorte = rng.nextInt(4);
    for (var j = 0; j < 2; j++) {
      for (var i = 0; i < 4; i++) {
        final o = pen.p(0.2 + i * 0.2, 0.34 + j * 0.32, 0.18);
        switch (sorte) {
          case 0:
            c.drawOval(Rect.fromCenter(center: o, width: 11, height: 8), pen.fill(const Color(0xFF4E7F58)));
            c.drawOval(Rect.fromCenter(center: o.translate(-1, -1.6), width: 7, height: 5), pen.fill(const Color(0xFF86AE7C)));
          case 1:
            for (var k = 0; k < 5; k++) {
              c.drawOval(Rect.fromCenter(center: o.translate(math.cos(k * 1.26) * 3, math.sin(k * 1.26) * 1.6 - 1), width: 6, height: 4), pen.fill(shade(const Color(0xFF6DA046), k.isEven ? 0.14 : -0.12)));
            }
          case 2:
            c.drawLine(o, o.translate(0, -19), pen.stroke(const Color(0xFFB79A66), 1.2));
            for (var k = 0; k < 6; k++) {
              c.drawCircle(o.translate((k.isEven ? -2.4 : 2.4) + rng.nextDouble(), -4.0 - k * 2.4), 2.7, pen.fill(shade(const Color(0xFF477A3A), k.isEven ? 0.1 : -0.15)));
            }
            for (var k = 0; k < 3; k++) {
              c.drawCircle(o.translate(rng.nextDouble() * 5 - 2.5, -5 - k * 4.4), 1.6, pen.fill(const Color(0xFFD9472F)));
            }
          default:
            for (var k = 0; k < 3; k++) {
              final q = o.translate(k * 3.4 - 3.4, -4 - rng.nextDouble() * 5);
              c.drawLine(o.translate(k * 2.0 - 2, 0), q, pen.stroke(const Color(0xFF4E7F3C), 1));
              c.drawCircle(q, 2.3, pen.fill(const [Color(0xFFE07A9C), Color(0xFFF0C24E), Color(0xFFB98AD6)][(i + j) % 3]));
              c.drawCircle(q, 0.8, pen.fill(const Color(0xFFFFF2C8)));
            }
        }
      }
    }
  }

  /// Drei Sonnenblumen, die über den Zaun schauen.
  void sonnenblumen(IsoPen pen, Rng rng) {
    final c = pen.c;
    for (final (u, v) in const [(0.3, 0.35), (0.68, 0.3), (0.52, 0.7)]) {
      final fuss = pen.p(u, v, 0), hoch = 30 + rng.nextDouble() * 9;
      final kopf = fuss.translate(rng.nextDouble() * 4 - 1, -hoch);
      c.drawLine(fuss, kopf, pen.stroke(const Color(0xFF55803C), 1.7));
      for (final (t, s) in const [(0.35, -1.0), (0.5, 1.0), (0.68, -1.0)]) {
        final o = Offset.lerp(fuss, kopf, t)!;
        c.drawPath(
          Path()
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(o.dx + s * 5, o.dy - 5, o.dx + s * 9, o.dy + 1)
            ..quadraticBezierTo(o.dx + s * 4, o.dy + 2, o.dx, o.dy),
          pen.fill(const Color(0xFF5C8C42)),
        );
      }
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        c.drawOval(Rect.fromCenter(center: kopf.translate(math.cos(a) * 4.2, math.sin(a) * 4), width: 3.6, height: 3.4), pen.fill(i.isEven ? const Color(0xFFF2C233) : const Color(0xFFDDA224)));
      }
      c.drawCircle(kopf, 3.1, pen.fill(const Color(0xFF5A3A20)));
      c.drawCircle(kopf.translate(-0.8, -0.8), 1.2, pen.fill(const Color(0xFF7E5630)));
    }
  }

  /// Regentonne mit Gießkanne.
  void tonne(IsoPen pen) {
    final o = pen.groundOval(0.5, 0.5, 0.62, 0.27), n = pen.groundOval(0.5, 0.5, 0, 0.27);
    const f = Color(0xFF3F6B78);
    pen.oval(0.58, 0.6, 0, 0.36, pen.fill(withAlpha(_schwarz, 0.35)));
    pen.c.drawPath(
      Path()
        ..moveTo(o.left, o.center.dy)
        ..lineTo(n.left, n.center.dy)
        ..arcTo(n, math.pi, -math.pi, false)
        ..lineTo(o.right, o.center.dy)
        ..close(),
      Paint()..shader = Gradient.linear(o.centerLeft, o.centerRight, [shade(f, 0.2), f, shade(f, -0.45)], const [0, 0.4, 1]),
    );
    pen.c.drawOval(o, pen.fill(shade(f, 0.25)));
    pen.c.drawOval(o.deflate(1.6), pen.fill(schnee ? _schnee : const Color(0xFF1C343E)));
    pen.c.drawOval(Rect.fromCenter(center: o.center.translate(-2, -0.6), width: 7, height: 2), pen.fill(withAlpha(_weiss, 0.3)));
  }

  /// Ein Stück Bahndamm, eine Kachel lang: Böschung, Schotter, zwei Schienen.
  /// Alle acht Kacheln steht ein Mast der Oberleitung.
  void damm(IsoPen pen, int x, Rng rng) {
    final c = pen.c;
    const kante = -0.7, hinten = -3.1, z = 1.5;
    final gras = mix(schnee ? const Color(0xFFB9C7D8) : const Color(0xFF3B5A2C), pal.fog, 0.12), schotter = mix(const Color(0xFF6A645C), pal.fog, 0.1);
    pen.poly([pen.p(-0.02, kante, z), pen.p(1.02, kante, z), pen.p(1.02, 1.05, 0), pen.p(-0.02, 1.05, 0)],
        Paint()..shader = Gradient.linear(pen.p(0, kante, z), pen.p(0.6, 1.05, 0), [shade(gras, 0.1), shade(gras, -0.35)]));
    for (var i = 0; i < 16; i++) {
      final t = rng.nextDouble(), o = pen.p(rng.nextDouble(), kante + (1.05 - kante) * t, z * (1 - t));
      c.drawLine(o, o.translate(rng.nextDouble() * 3 - 1.5, -3.5 - rng.nextDouble() * 3), pen.stroke(withAlpha(shade(gras, rng.chance(0.5) ? 0.35 : -0.3), 0.7), 1.1));
    }
    pen.poly([pen.p(-0.02, hinten, z), pen.p(1.02, hinten, z), pen.p(1.02, kante, z), pen.p(-0.02, kante, z)], pen.fill(shade(gras, -0.12)));
    pen.poly([pen.p(-0.02, hinten + 0.5, z + 0.05), pen.p(1.02, hinten + 0.5, z + 0.05), pen.p(1.02, kante - 0.4, z + 0.05), pen.p(-0.02, kante - 0.4, z + 0.05)], pen.fill(schotter));
    for (var i = 0; i < 18; i++) {
      c.drawCircle(pen.p(rng.nextDouble(), hinten + 0.55 + rng.nextDouble() * 1.4, z + 0.05), 0.9, pen.fill(shade(schotter, rng.chance(0.5) ? 0.3 : -0.35)));
    }
    for (final u in const [0.05, 0.38, 0.72]) {
      pen.poly(pen.topQuad(u, hinten + 0.68, u + 0.16, kante - 0.56, z + 0.07), pen.fill(const Color(0xFF4A3A2C)));
    }
    for (final v in const [hinten + 0.86, kante - 0.76]) {
      c.drawLine(pen.p(-0.02, v, z + 0.1), pen.p(1.02, v, z + 0.1), pen.stroke(const Color(0xFF5C5450), 2.4));
      c.drawLine(pen.p(-0.02, v, z + 0.13), pen.p(1.02, v, z + 0.13), pen.stroke(const Color(0xFFB9BEC4), 1));
    }
    // Fahrdraht, dazu alle acht Kacheln ein Mast.
    if (x % 8 == 0) {
      final fuss = pen.p(0.5, kante - 0.15, z), kopf = pen.p(0.5, kante - 0.15, z + 2.5), arm = pen.p(0.5, -1.9, z + 2.3);
      c.drawLine(fuss, kopf, pen.stroke(const Color(0xFF4B5458), 2.6));
      c.drawLine(fuss.translate(-0.8, 0), kopf.translate(-0.8, 0), pen.stroke(const Color(0xFF7C878C), 0.8));
      c.drawLine(pen.p(0.5, kante - 0.15, z + 2.45), arm, pen.stroke(const Color(0xFF4B5458), 1.6));
      c.drawLine(pen.p(0.5, kante - 0.15, z + 2.1), arm, pen.stroke(const Color(0xFF4B5458), 1));
    }
    double hang(double u) {
      final t = ((x + u - 0.5) % 8) / 8;
      return z + 2.25 - 0.32 * 4 * t * (1 - t);
    }

    final draht = Path()..moveTo(pen.p(-0.02, -1.9, hang(-0.02)).dx, pen.p(-0.02, -1.9, hang(-0.02)).dy);
    for (var i = 1; i <= 4; i++) {
      final o = pen.p(i / 4 + 0.01, -1.9, hang(i / 4 - 0.001));
      draht.lineTo(o.dx, o.dy);
    }
    c.drawPath(draht, pen.stroke(const Color(0xCC20262A), 0.9));
  }

  /// Rot-weiße Absperrung quer über den Weg, mit Warnleuchte.
  void absperrung(IsoPen pen) {
    final c = pen.c;
    for (final u in const [0.1, 0.9]) {
      c.drawLine(pen.p(u, 0.35, 0), pen.p(u, 0.5, 0.58), pen.stroke(const Color(0xFF55585F), 1.8));
      c.drawLine(pen.p(u, 0.68, 0), pen.p(u, 0.5, 0.58), pen.stroke(const Color(0xFF74777F), 1.8));
    }
    pen.box(0, 0.47, 1, 0.53, 0.36, 0.56, const Color(0xFFE8E4DC));
    pen.onFront(0.53, () {
      for (var i = 0; i < 5; i++) {
        final a = i * 0.2 + 0.02;
        c.drawPath(Path()..addPolygon([Offset(a, 0.36), Offset(a + 0.09, 0.36), Offset(a + 0.14, 0.56), Offset(a + 0.05, 0.56)], true), Paint()..color = const Color(0xFFD23A3A));
      }
    });
    final l = pen.p(0.5, 0.5, 0.66);
    c.drawCircle(l, 2.6, pen.fill(const Color(0xFFFFB347)));
    c.drawCircle(l - const Offset(0.7, 0.8), 1, pen.fill(const Color(0xFFFFF0CF)));
  }

  /// Portal der Unterführung, drei Kacheln breit; drinnen steht das Wasser.
  void unterfuehrung(IsoPen pen) {
    final c = pen.c;
    final stein = mix(const Color(0xFF9A7F6C), pal.fog, 0.12);
    pen.onFront(0.62, () {
      const u0 = -2.0, u1 = 1.0, z = 1.72, m = (u0 + u1) / 2;
      c.drawRect(const Rect.fromLTRB(u0, 0, u1, z), Paint()..shader = Gradient.linear(const Offset(0, 0), const Offset(0, z), [shade(stein, -0.35), shade(stein, 0.06)]));
      final rng = Rng(77);
      for (var lage = 0; lage < 9; lage++) {
        for (var u = u0 - (lage.isEven ? 0.0 : 0.17); u < u1; u += 0.34) {
          c.drawRect(Rect.fromLTRB(math.max(u0, u) + 0.012, lage * 0.19 + 0.012, math.min(u1, u + 0.34) - 0.012, lage * 0.19 + 0.178), Paint()..color = withAlpha(shade(stein, (rng.nextDouble() - 0.5) * 0.45), 0.6));
        }
      }
      Path bogen(double r, double kaempfer) => Path()
        ..moveTo(m - r, 0)
        ..lineTo(m - r, kaempfer)
        ..arcToPoint(Offset(m + r, kaempfer), radius: Radius.circular(r), clockwise: false)
        ..lineTo(m + r, 0)
        ..close();
      c.drawPath(bogen(1.0, 0.42), Paint()..color = shade(stein, 0.24));
      c.drawPath(bogen(0.86, 0.42), Paint()..shader = Gradient.linear(const Offset(0, 0), const Offset(0, 1.3), const [Color(0xFF15222A), Color(0xFF06080B)]));
      // Wasserstand mit Spiegelung.
      c.save();
      c.clipPath(bogen(0.86, 0.42));
      c.drawRect(const Rect.fromLTRB(u0, 0, u1, 0.3), Paint()..color = const Color(0xFF2C4A56));
      c.drawRect(const Rect.fromLTRB(u0, 0.27, u1, 0.3), Paint()..color = const Color(0xFFA9C9D2));
      c.restore();
      c.drawRect(const Rect.fromLTRB(u0 - 0.06, z - 0.06, u1 + 0.06, z + 0.1), Paint()..color = shade(stein, 0.3));
    });
  }
}
