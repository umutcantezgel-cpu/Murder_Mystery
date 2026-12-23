import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'kulisse_hoehe.dart';
import 'palette.dart';

/// Vereister Hügel mit Fernsehsender (Kulisse `tannenhoehe`): hinten Tannen
/// und der Sendemast, vorn fällt der Hang ab, unten im Tal liegt die Stadt.
class Sendehoehe {
  Sendehoehe(this.w, this.h, this.pal, this.deckkraft);

  final int w, h;
  final ScenePalette pal;
  final double Function(num abstand) deckkraft;

  static const _weiss = Color(0xFFFFFFFF);

  /// Malt die Wipfel am Hang.
  late final Hoehenblick tal = Hoehenblick(w, h, (_, _) => false, pal);

  static const _warm = Color(0xFFFFC777), _rot = Color(0xFFFF3B2E);

  /// Fahrbahn: am Westrand den Hügel herauf, dann vorn am Haus vorbei.
  static const strasseX = -5;
  int get strasseY => h + 2;

  /// Kachel des Sendemasts, seine Höhe in Einheiten.
  late final int mastX = (w * 0.6).round();
  static const mastY = -5, masthoehe = 9.6;

  /// Wie weit der Punkt hinter der Hangkante liegt (negativ: oben).
  double hang(double x, double y) =>
      math.max(y - (h + 5.6 + 0.7 * math.sin(x * 0.55)), x - (w + 4.4 + 0.7 * math.sin(y * 0.6 + 1)));

  // --- Boden -------------------------------------------------------------------

  /// Eis auf der Fahrbahn, Schneekante am Hang.
  void male(Canvas c) {
    final rng = Rng(0x656973);
    void eis(double x, double y, bool laengs) {
      final l = 0.8 + rng.nextDouble() * 1.4, b = 0.18 + rng.nextDouble() * 0.3;
      weicherFleck(c, Offset(x, y), laengs ? l : b, laengs ? b : l, 0, const Color(0xFFA9C6DC), 0.5);
      weicherFleck(c, Offset(x + 0.1, y - 0.1), (laengs ? l : b) * 0.6, (laengs ? b : l) * 0.4, 0, _weiss, 0.42);
    }

    for (var x = -14.0; x < w + 5; x += 1.1) {
      eis(x, strasseY + 0.2 + rng.nextDouble() * 1.6, true);
    }
    for (var y = -14.0; y < h + 2; y += 1.1) {
      eis(strasseX + 0.2 + rng.nextDouble() * 1.6, y, false);
    }
    // Fahrspuren.
    final spur = Paint()
      ..color = const Color(0x66222A34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.13;
    for (final o in const [0.45, 0.85, 1.25, 1.65]) {
      c.drawPath(
        Path()
          ..moveTo(strasseX + o, -15)
          ..lineTo(strasseX + o, strasseY - 1.2)
          ..quadraticBezierTo(strasseX + o, strasseY + 2 - o, strasseX + 3.4, strasseY + 2 - o)
          ..lineTo(w + 4.0, strasseY + 2 - o),
        spur,
      );
    }
  }

  /// Mitten der beiden Stadtviertel, links und rechts unter dem Hügel.
  late final List<(double, double)> viertel = [(w * 0.35, h + 11.0), (w + 9.5, h * 0.42)];

  /// Lichtschein über der Stadt.
  void schein(Canvas c) {
    for (final (x, y) in viertel) {
      weicherFleck(c, Offset(x, y), 9, 6, 0, const Color(0xFF8A5A2C), 0.42);
      weicherFleck(c, Offset(x, y), 4, 3, 0, const Color(0xFFC98B45), 0.36);
    }
  }

  // --- Dinge -------------------------------------------------------------------

  /// Schneestange am Fahrbahnrand, rot und weiß.
  void stange(IsoPen pen) {
    final a = pen.p(0.5, 0.5, 0), b = pen.p(0.5, 0.5, 0.95);
    weicherFleck(pen.c, a, 9, 4.5, 0, _weiss, 0.8);
    for (var i = 0; i < 5; i++) {
      pen.c.drawLine(Offset.lerp(a, b, i / 5)!, Offset.lerp(a, b, (i + 1) / 5)!, pen.stroke(i.isEven ? const Color(0xFFE9ECEE) : const Color(0xFFC8372C), 2.4));
    }
    pen.c.drawCircle(b, 1.7, pen.fill(_weiss));
  }

  /// Technikhaus am Mast: Betonwürfel mit Flachdach, Schnee und Eiszapfen.
  void technikhaus(IsoPen pen, Rng rng) {
    final c = pen.c;
    final putz = mix(const Color(0xFFB9B6AC), pal.fog, 0.14);
    weicherFleck(c, pen.p(0.4, 0.4, 0), 78, 36, 0, const Color(0xFF16233C), 0.5);
    pen.box(-0.7, -0.6, 0.8, 0.6, 0, 1.1, putz);
    pen.box(-0.78, -0.68, 0.88, 0.68, 1.1, 1.2, shade(putz, -0.2), top: const Color(0xFFE6EDF5));
    pen.frontRect(-0.5, -0.1, 0, 0.82, 0.6, pen.fill(const Color(0xFF3F5A63)));
    pen.frontRect(-0.46, -0.14, 0.03, 0.78, 0.6, pen.fill(const Color(0xFF54747E)));
    pen.frontRect(0.12, 0.62, 0.42, 0.8, 0.6, pen.fill(const Color(0xFFE8E4D8)));
    pen.frontRect(0.16, 0.58, 0.45, 0.77, 0.6, pen.fill(_warm));
    for (final u in const [0.3, 0.44]) {
      c.drawLine(pen.p(u, 0.6, 0.45), pen.p(u, 0.6, 0.77), pen.stroke(const Color(0xFFE8E4D8), 1.2));
    }
    pen.onSide(0.8, () {
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTRB(-0.3, 0.5 + i * 0.06, 0.2, 0.53 + i * 0.06), Paint()..color = shade(putz, -0.55));
      }
    });
    for (var i = 0; i < 13; i++) {
      final o = i < 8 ? pen.p(-0.72 + i * 0.2, 0.68, 1.1) : pen.p(0.88, 0.6 - (i - 8) * 0.24, 1.1);
      c.drawPath(Path()..addPolygon([o.translate(-1.1, 0), o.translate(1.1, 0), o.translate(0, 4 + rng.nextDouble() * 7)], true), pen.fill(const Color(0xCCD6E8F4)));
    }
    weicherFleck(c, pen.p(0.2, 1.0, 0), 40, 17, 0.2, _warm, 0.32);
  }

  /// Breite des Mastes in der Höhe [z] (halbe Kantenlänge in Kacheln).
  static double _halb(double z) => z > 7 ? 0.07 : 0.62 - 0.55 * (z / 7);

  /// Sendemast aus Stahlfachwerk mit Dipolfeldern, Seilen und Warnlichtern.
  void mast(IsoPen pen) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.6, 0.6, 0), 60, 28, 0, const Color(0xFF16233C), 0.5);
    // Abspannung, hinten zuerst.
    final seil = pen.stroke(const Color(0x99AFC0D0), 0.7);
    for (final (u, v) in const [(-3.2, 0.5), (0.5, -3.2), (3.8, 0.5)]) {
      c.drawLine(pen.p(0.5, 0.5, 6.9), pen.p(u, v, 0), seil);
      c.drawLine(pen.p(0.5, 0.5, 4.2), pen.p(u, v, 0), seil);
    }
    for (final (u, v) in const [(-0.12, -0.12), (1.12, -0.12), (-0.12, 1.12), (1.12, 1.12)]) {
      pen.box(u - 0.16, v - 0.16, u + 0.16, v + 0.16, 0, 0.2, const Color(0xFF8D9299), top: const Color(0xFFE3EAF2));
    }
    const rot = Color(0xFFB8463C), hell = Color(0xFFD7DBDD);
    Offset ecke(int k, double z) {
      final b = _halb(z);
      return pen.p(0.5 + (k == 0 || k == 3 ? -b : b), 0.5 + (k < 2 ? -b : b), z);
    }

    // Vier Stiele, dazwischen gekreuzte Streben; Rot und Weiß im Wechsel.
    for (final flaeche in const [(0, 1), (3, 0), (1, 2), (2, 3)]) {
      final (a, b) = flaeche;
      final vorn = a == 1 || a == 2;
      for (var i = 0; i < 12; i++) {
        final z0 = 0.15 + i * 0.62, z1 = z0 + 0.62;
        final f = shade((i ~/ 2).isEven ? rot : hell, vorn ? (a == 1 ? -0.28 : 0) : -0.5);
        final dick = pen.stroke(f, vorn ? 2.1 : 1.3), duenn = pen.stroke(f, vorn ? 1.1 : 0.7);
        c
          ..drawLine(ecke(a, z0), ecke(b, z1), duenn)
          ..drawLine(ecke(b, z0), ecke(a, z1), duenn)
          ..drawLine(ecke(a, z1), ecke(b, z1), duenn)
          ..drawLine(ecke(a, z0), ecke(a, z1), dick)
          ..drawLine(ecke(b, z0), ecke(b, z1), dick);
        // Raureif auf den Knoten.
        if (vorn) c.drawCircle(ecke(b, z1).translate(-0.4, -1), 1.2, pen.fill(const Color(0xCCF2F7FB)));
      }
    }
    // Plattform mit Richtfunkschüsseln.
    pen.box(0.02, 0.02, 0.98, 0.98, 4.5, 4.58, const Color(0xFF6F7780), top: const Color(0xFFDCE6EF));
    for (final (u, v, r) in const [(0.3, 1.02, 9.0), (1.02, 0.4, 7.5)]) {
      final m = pen.p(u, v, 4.95);
      c.drawOval(Rect.fromCenter(center: m.translate(1.4, 1), width: r * 1.5, height: r * 2), pen.fill(const Color(0xFF59616A)));
      c.drawOval(Rect.fromCenter(center: m, width: r * 1.5, height: r * 2), pen.fill(const Color(0xFFD3DAE0)));
      c.drawOval(Rect.fromCenter(center: m.translate(0.8, 0.6), width: r, height: r * 1.4), pen.fill(const Color(0xFFB2BCC6)));
      c.drawCircle(m, 1.2, pen.fill(const Color(0xFF3B424A)));
    }
    // Spitze mit Dipolfeldern.
    c.drawLine(pen.p(0.5, 0.5, 7.4), pen.p(0.5, 0.5, masthoehe), pen.stroke(const Color(0xFFC9CED2), 2.6));
    c.drawLine(pen.p(0.5, 0.5, 7.4).translate(-0.8, 0), pen.p(0.5, 0.5, masthoehe).translate(-0.8, 0), pen.stroke(_weiss, 0.8));
    for (var i = 0; i < 6; i++) {
      final z = 7.6 + i * 0.32;
      for (final (du, dv) in const [(0.34, 0.0), (0.0, 0.34)]) {
        c.drawLine(pen.p(0.5 - du, 0.5 - dv, z), pen.p(0.5 + du, 0.5 + dv, z), pen.stroke(const Color(0xFFB4BCC4), 1.3));
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(pen.p(0.5 + du * s, 0.5 + dv * s, z - 0.1), pen.p(0.5 + du * s, 0.5 + dv * s, z + 0.1), pen.stroke(const Color(0xFFDDE4EA), 1.5));
        }
      }
    }
    for (final z in warnlichter) {
      c.drawCircle(pen.p(0.5, 0.5, z), 3, pen.fill(shade(_rot, -0.3)));
      c.drawCircle(pen.p(0.5, 0.5, z).translate(-0.7, -0.7), 1.3, pen.fill(const Color(0xFFFFB0A0)));
    }
  }

  static const warnlichter = [masthoehe + 0.06, 6.95, 4.35];

  // --- Stadt -------------------------------------------------------------------

  /// Lichter der Stadt im Tal in Welt-Bildkoordinaten, nach Farbe getrennt:
  /// Straßenzüge laufen auf den Marktplatz zu, dazwischen Fenster.
  late final List<List<Offset>> stadt = () {
    final rng = Rng(0x737464);
    final farben = [<Offset>[], <Offset>[], <Offset>[]];
    void punkt(double x, double y, int farbe) {
      final d = hang(x, y);
      if (d < 1.4 || rng.nextDouble() > 0.55 + d * 0.1) return;
      if (deckkraft(math.max(math.max(y - h, x - w), math.max(-x, -y)) + 1.0) < 0.3) return;
      farben[farbe].add(Iso.toScreen(x, y));
    }

    // Zwei Viertel: links unten und rechts unten, je mit eigener Mitte.
    for (final (mx, my) in viertel) {
      for (var s = 0; s < 13; s++) {
        final a = s * math.pi * 2 / 13 + 0.3, knick = (rng.nextDouble() - 0.5) * 0.06;
        for (var t = 0.6; t < 15; t += 0.46) {
          final w2 = a + knick * t;
          punkt(mx + math.cos(w2) * t, my + math.sin(w2) * t, 0);
        }
      }
      // Zwei Ringstraßen.
      for (final r in const [3.2, 6.4]) {
        for (var k = 0; k < r * 13; k++) {
          final a = k / (r * 13) * math.pi * 2;
          punkt(mx + math.cos(a) * r * 1.15, my + math.sin(a) * r * 0.9, 0);
        }
      }
      for (var i = 0; i < 900; i++) {
        final r = math.sqrt(rng.nextDouble()) * 13, a = rng.nextDouble() * math.pi * 2;
        punkt(mx + math.cos(a) * r, my + math.sin(a) * r, rng.chance(0.75) ? 1 : 2);
      }
    }
    return farben;
  }();

  /// Funkeln der Stadt und Blinken der Warnlichter, über dem Nachtlicht.
  void leben(Canvas c, Rect cull, double t) {
    const farben = [Color(0xFFFFB45E), Color(0xFFFFE0A6), Color(0xFFBFD9FF)];
    const breit = [2.8, 2.2, 1.9];
    for (var i = 0; i < 3; i++) {
      final punkte = stadt[i];
      if (punkte.isEmpty) continue;
      if (i == 0) {
        c.drawPoints(PointMode.points, punkte, Paint()
          ..color = withAlpha(farben[0], 0.14)
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 8);
      }
      c.drawPoints(PointMode.points, punkte, Paint()
        ..color = withAlpha(farben[i], 0.78 + 0.1 * math.sin(t * (1.3 + i * 0.7) + i))
        ..strokeCap = StrokeCap.round
        ..strokeWidth = breit[i]);
    }
    // Alle zwei Sekunden leuchten die Warnlichter auf und klingen ab.
    final phase = (t % 2.0) / 2.0;
    final hell = 0.25 + 0.75 * (phase < 0.12 ? phase / 0.12 : math.max(0.0, 1 - (phase - 0.12) / 0.5));
    for (final z in warnlichter) {
      final o = Iso.toScreen(mastX + 0.5, mastY + 0.5, z);
      if (!cull.inflate(40).contains(o)) continue;
      weicherFleck(c, o, 34, 34, 0, _rot, 0.5 * hell);
      weicherFleck(c, o, 9, 9, 0, const Color(0xFFFF8A70), 0.9 * hell);
      c.drawCircle(o, 1.6, Paint()..color = withAlpha(const Color(0xFFFFE2D8), hell));
    }
  }
}
