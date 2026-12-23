import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'iso_pen.dart';
import 'kulisse_fels.dart';
import 'palette.dart';

/// Wüstental (Kulisse `wueste`): Hinter dem Lager steigen Felswände aus
/// Sandstein auf, in die ein altes Grab gehauen ist. Davor liegen ein
/// Suchschnitt, umgestürzte Säulen und ein eingewehter Lastwagen. Nur
/// Darstellung, nichts davon ist ein Fundort.
class Wuestental {
  Wuestental(this.w, this.h, this.pal);

  final int w, h;
  final ScenePalette pal;

  static const _schwarz = Color(0xFF000000);
  late final Color fels = mix(const Color(0xFFC49058), pal.fog, 0.12);
  late final Color stein = mix(const Color(0xFFD7B17A), pal.fog, 0.1);

  /// Breite der Grabfassade in Kacheln und ihr rechtes Ende.
  static const breit = 6;
  late final int grabX = (w * 0.62).round() + breit ~/ 2, grabY = -6;

  /// Freier Platz vor dem Grab.
  late final Rect vorplatz = Rect.fromLTRB(grabX - breit - 1.0, grabY - 1.0, grabX + 2.0, grabY + 5.0);

  /// Suchschnitt vor dem Lager.
  late final Rect schnitt = Rect.fromLTWH(w * 0.24, h + 3.4, 5.2, 3.0);

  /// Höhe der Felswand bei ([x], [y]); 0, wo nur Sand liegt.
  double hoehe(int x, int y, int abstand) {
    // Vor dem Grab bleibt der Platz frei, dahinter steht die Wand höher.
    if (x > grabX - breit && x <= grabX && y >= grabY - 1) return 0;
    if (x > grabX - breit - 1 && x <= grabX + 1 && y >= grabY) return 0;
    final n = 0.6 * felsStreu(x ~/ 3 + 7, y ~/ 3 + 3) + 0.4 * felsStreu(x, y + 60);
    if (x > grabX - breit - 2 && x <= grabX + 1 && y >= grabY - 4) return 4.1 + 0.5 * n;
    if (abstand < 4 || (x >= 0 && y >= 0)) return 0;
    // Nach vorn laufen die Wände aus: Das Tal öffnet sich zum Betrachter.
    final vorn = math.max(x < 0 ? y - h + 7.0 : 0.0, y < 0 ? x - w + 7.0 : 0.0);
    final k = (1 - vorn / 8).clamp(0.0, 1.0);
    final z = abstand < 6 ? (n > 0.62 ? 0.5 + n * 0.9 : 0.0) : (abstand < 8 ? 1.7 + 1.5 * n : 3.2 + 0.16 * (abstand - 8) + 1.7 * n);
    return z * k < 0.35 ? 0 : z * k;
  }

  void block(Canvas c, int x, int y, int abstand) => maleFelsblock(c, x, y, hoehe(x, y, abstand), fels, schichten: true);

  // --- Boden -------------------------------------------------------------------

  /// Suchschnitt: eine flache Grube mit Schnüren und alten Mauerzügen.
  void male(Canvas c) {
    final rng = Rng(0x74616c);
    final r = schnitt;
    // Aushub rundherum.
    for (var i = 0; i < 26; i++) {
      final a = i / 26 * 2 * math.pi;
      weicherFleck(c, r.center + Offset(math.cos(a) * r.width * 0.62, math.sin(a) * r.height * 0.72), 0.7 + rng.nextDouble() * 0.4, 0.45, a, shade(stein, 0.1), 0.5);
    }
    final erde = shade(fels, -0.2);
    c.save();
    c.clipRect(r);
    c.drawRect(r, Paint()..color = erde);
    const t = 0.55;
    final boden = r.shift(const Offset(t, t));
    // Hintere Wände der Grube mit Erdschichten.
    c.drawPath(Path()..addPolygon([r.topLeft, r.topRight, boden.topRight, boden.topLeft], true), Paint()..color = shade(erde, -0.28));
    c.drawPath(Path()..addPolygon([r.topLeft, r.bottomLeft, boden.bottomLeft, boden.topLeft], true), Paint()..color = shade(erde, -0.5));
    for (final k in const [0.3, 0.62]) {
      final l = Paint()
        ..color = withAlpha(shade(stein, 0.1), 0.4)
        ..strokeWidth = 0.05;
      c.drawLine(r.topLeft + Offset(t * k, t * k), r.topRight + Offset(t * k, t * k), l);
      c.drawLine(r.topLeft + Offset(t * k, t * k), r.bottomLeft + Offset(t * k, t * k), l);
    }
    c.drawRect(boden, Paint()..color = shade(erde, 0.02));
    for (var i = 0; i < 70; i++) {
      c.drawCircle(Offset(boden.left + rng.nextDouble() * boden.width, boden.top + rng.nextDouble() * boden.height), 0.02 + rng.nextDouble() * 0.03, Paint()..color = withAlpha(shade(erde, rng.chance(0.5) ? 0.35 : -0.4), 0.6));
    }
    // Reste von Ziegelmauern: ein kleiner Grundriss.
    void mauer(Offset a, Offset b) {
      final lang = (b - a).distance, u = (b - a) / lang, q = Offset(-u.dy, u.dx) * 0.16;
      c.drawPath(Path()..addPolygon([a - q + const Offset(0.1, 0.1), b - q + const Offset(0.1, 0.1), b + q + const Offset(0.1, 0.1), a + q + const Offset(0.1, 0.1)], true), Paint()..color = withAlpha(_schwarz, 0.4));
      for (var s = 0.0; s < lang - 0.05; s += 0.36) {
        final e = math.min(lang, s + 0.33);
        c.drawPath(Path()..addPolygon([a + u * s - q, a + u * e - q, a + u * e + q, a + u * s + q], true), Paint()..color = shade(stein, -0.12 + rng.nextDouble() * 0.2));
      }
    }

    mauer(boden.topLeft + const Offset(0.5, 0.6), boden.topLeft + const Offset(4.0, 0.6));
    mauer(boden.topLeft + const Offset(1.7, 0.7), boden.topLeft + const Offset(1.7, 2.6));
    mauer(boden.topLeft + const Offset(3.4, 0.7), boden.topLeft + const Offset(3.4, 1.7));
    c.restore();
    // Schnüre an Pflöcken.
    final schnur = Paint()
      ..color = const Color(0xCCEFE6CF)
      ..strokeWidth = 0.022;
    for (var i = 0; i <= 3; i++) {
      final x = r.left + r.width * i / 3;
      c.drawLine(Offset(x, r.top - 0.15), Offset(x, r.bottom + 0.15), schnur);
    }
    for (final y in [r.top - 0.05, r.center.dy, r.bottom + 0.05]) {
      c.drawLine(Offset(r.left - 0.15, y), Offset(r.right + 0.15, y), schnur);
    }
  }

  // --- Dinge -------------------------------------------------------------------

  void _zylinder(IsoPen pen, double u, double v, double r, double z0, double z1, Color f) {
    final o = pen.groundOval(u, v, z1, r), n = pen.groundOval(u, v, z0, r);
    pen.c.drawPath(
      Path()
        ..moveTo(o.left, o.center.dy)
        ..lineTo(n.left, n.center.dy)
        ..arcTo(n, math.pi, -math.pi, false)
        ..lineTo(o.right, o.center.dy)
        ..close(),
      Paint()..shader = Gradient.linear(o.centerLeft, o.centerRight, [shade(f, 0.12), shade(f, 0.02), shade(f, -0.5)], const [0, 0.4, 1]),
    );
    pen.c.drawOval(o, pen.fill(shade(f, 0.2)));
  }

  /// Säulenstumpf, manchmal mit einer umgestürzten Trommel daneben.
  void saeule(IsoPen pen, Rng rng) {
    weicherFleck(pen.c, pen.p(0.6, 0.6, 0), 30, 14, 0.1, _schwarz, 0.45);
    final n = 1 + rng.nextInt(3);
    _zylinder(pen, 0.5, 0.5, 0.4, 0, 0.14, shade(stein, -0.08));
    for (var i = 0; i < n; i++) {
      _zylinder(pen, 0.5 + 0.02 * rng.nextDouble(), 0.5, 0.29, 0.14 + i * 0.36, 0.14 + (i + 1) * 0.36 - 0.02, shade(stein, -0.02 - 0.06 * rng.nextDouble()));
    }
    // Trommel im Sand.
    final m = pen.p(1.15, 0.9, 0.12);
    pen.c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 22, height: 13), const Radius.circular(5)), Paint()..shader = Gradient.linear(m.translate(0, -7), m.translate(0, 7), [shade(stein, 0.14), shade(stein, -0.45)]));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(9, 0), width: 7, height: 13), pen.fill(shade(stein, -0.18)));
    weicherFleck(pen.c, pen.p(0.3, 1.0, 0), 26, 8, -0.1, shade(stein, 0.05), 0.7);
  }

  /// Alter Lastwagen mit Plane, bis zu den Achsen eingeweht.
  void laster(IsoPen pen) {
    final c = pen.c;
    const lack = Color(0xFF5E6A4C), holz = Color(0xFF8A6238), eisen = Color(0xFF2A2623);
    final plane = mix(const Color(0xFFCDBB92), pal.fog, 0.1);
    weicherFleck(c, pen.p(1.0, 0.8, 0), 74, 30, 0.35, _schwarz, 0.5);
    void rad(double u) => pen.onFront(0.96, () {
          c.drawCircle(Offset(u, 0.24), 0.27, Paint()..color = eisen);
          c.drawCircle(Offset(u, 0.24), 0.2, Paint()..color = shade(lack, 0.12));
          for (var i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            c.drawLine(Offset(u, 0.24), Offset(u + math.cos(a) * 0.2, 0.24 + math.sin(a) * 0.2), Paint()
              ..color = eisen
              ..strokeWidth = 0.028);
          }
          c.drawCircle(Offset(u, 0.24), 0.055, Paint()..color = const Color(0xFFB59A5A));
        });
    pen.box(-0.75, 0.22, 2.1, 0.9, 0.24, 0.36, eisen);
    // Ladefläche mit gewölbter Plane.
    pen.box(-0.75, 0.1, 0.82, 0.96, 0.36, 0.62, holz);
    final giebel = <Offset>[for (var i = 0; i <= 10; i++) pen.p(0.82, 0.1 + 0.086 * i, 0.62 + 0.72 * math.sin(math.pi * (0.16 + 0.68 * i / 10)))];
    for (var i = 0; i < 10; i++) {
      final a = 0.62 + 0.72 * math.sin(math.pi * (0.16 + 0.68 * i / 10)), b = 0.62 + 0.72 * math.sin(math.pi * (0.16 + 0.68 * (i + 1) / 10));
      pen.poly([pen.p(-0.75, 0.1 + 0.086 * i, a), pen.p(0.82, 0.1 + 0.086 * i, a), pen.p(0.82, 0.186 + 0.086 * i, b), pen.p(-0.75, 0.186 + 0.086 * i, b)], pen.fill(shade(plane, 0.16 - 0.045 * i)));
    }
    pen.poly([pen.p(-0.75, 0.96, 0.62), pen.p(0.82, 0.96, 0.62), pen.p(0.82, 0.96, 0.97), pen.p(-0.75, 0.96, 0.97)], pen.fill(shade(plane, -0.22)));
    pen.poly([pen.p(0.82, 0.1, 0.62), ...giebel, pen.p(0.82, 0.96, 0.62)], pen.fill(shade(plane, -0.45)));
    for (final u in const [-0.36, 0.03, 0.42]) {
      final bogen = Path()..moveTo(pen.p(u, 0.1, 0.95).dx, pen.p(u, 0.1, 0.95).dy);
      for (var i = 1; i <= 10; i++) {
        final q = pen.p(u, 0.1 + 0.086 * i, 0.62 + 0.72 * math.sin(math.pi * (0.16 + 0.68 * i / 10)));
        bogen.lineTo(q.dx, q.dy);
      }
      final q = pen.p(u, 0.96, 0.62);
      c.drawPath(bogen..lineTo(q.dx, q.dy), pen.stroke(withAlpha(shade(plane, -0.5), 0.6), 1));
    }
    // Führerhaus und Motorhaube.
    pen.box(0.88, 0.14, 1.36, 0.92, 0.36, 1.16, lack, top: shade(lack, 0.22));
    pen.frontRect(0.96, 1.28, 0.76, 1.06, 0.92, pen.fill(const Color(0xFF27323A)));
    pen.onSide(1.36, () => c.drawRect(const Rect.fromLTRB(0.22, 0.78, 0.84, 1.08), Paint()..color = const Color(0xFF34444C)));
    pen.box(1.36, 0.24, 1.98, 0.82, 0.36, 0.74, lack, top: shade(lack, 0.18));
    for (var i = 0; i < 4; i++) {
      c.drawLine(pen.p(1.48 + i * 0.12, 0.82, 0.44), pen.p(1.48 + i * 0.12, 0.82, 0.66), pen.stroke(shade(lack, -0.5), 1.1));
    }
    pen.onSide(1.98, () {
      c.drawRect(const Rect.fromLTRB(0.3, 0.4, 0.76, 0.72), Paint()..color = const Color(0xFF8C8A80));
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(0.36 + i * 0.085, 0.42), Offset(0.36 + i * 0.085, 0.7), Paint()
          ..color = eisen
          ..strokeWidth = 0.022);
      }
    });
    for (final v in const [0.18, 0.88]) {
      final o = pen.p(2.02, v, 0.66);
      c.drawCircle(o, 4.4, pen.fill(const Color(0xFFB59A5A)));
      c.drawCircle(o.translate(0.8, 0.3), 3.2, pen.fill(const Color(0xFFE9E2C8)));
    }
    rad(-0.3);
    rad(1.62);
    // Angewehter Sand bis über die Naben, auch auf dem Dach.
    final sand = mix(const Color(0xFFC9A46A), pal.fog, 0.12);
    for (final (u, v, b, h) in const [(-0.5, 1.02, 34.0, 10.0), (0.35, 1.08, 36.0, 10.0), (1.2, 1.06, 34.0, 10.0), (2.0, 0.7, 26.0, 12.0)]) {
      weicherFleck(c, pen.p(u, v, 0.04), b, h, 0.42, shade(sand, 0.06), 0.95);
    }
    weicherFleck(c, pen.p(0.1, 0.3, 1.26), 34, 7, 0.46, shade(sand, 0.2), 0.55);
  }

  /// Fassade eines Felsengrabs, [breit] Kacheln nach links: Tür mit
  /// Hohlkehle, daneben zwei sitzende Kolosse.
  void felsgrab(IsoPen pen) {
    final c = pen.c;
    const b = breit + 0.0;
    pen.c.save();
    // Ganze Wand in ihrer Ebene, u von links nach rechts.
    const u0 = 1.0 - b, h = 3.9;
    pen.onFront(0, () {
      Rect r(double a, double e, double z0, double z1) => Rect.fromLTRB(u0 + a, z0, u0 + e, z1);
      Paint senkrecht(double z0, double z1, Color unten, Color oben) => Paint()..shader = Gradient.linear(Offset(0, z0), Offset(0, z1), [unten, oben]);
      c.drawRect(r(0, b, 0, h), senkrecht(0, h, shade(stein, -0.36), shade(stein, -0.02)));
      // Gesteinsschichten laufen auch durch die geglättete Wand.
      for (var k = 0; k < 11; k++) {
        final z = k * 0.34 + 0.1 * felsStreu(k, 5);
        c.drawRect(r(0, b, z, z + 0.05 + 0.1 * felsStreu(k, 9)), Paint()..color = withAlpha(k.isEven ? shade(stein, 0.3) : shade(stein, -0.6), 0.13));
      }
      // Rahmen und Hohlkehle oben.
      c.drawRect(r(0.12, b - 0.12, h - 0.62, h - 0.1), senkrecht(h - 0.62, h - 0.1, shade(stein, -0.3), shade(stein, 0.24)));
      for (var i = 0; i < 38; i++) {
        final u = 0.16 + i * (b - 0.32) / 38;
        c.drawRect(r(u, u + 0.075, h - 0.56, h - 0.16), Paint()..color = withAlpha(i % 3 == 0 ? const Color(0xFF9C4A34) : (i % 3 == 1 ? const Color(0xFF3F6E78) : shade(stein, 0.3)), 0.45));
      }
      c.drawRect(r(0.12, b - 0.12, h - 0.7, h - 0.62), Paint()..color = shade(stein, 0.3));
      // Tür: drei zurückspringende Rahmen, innen dunkel.
      for (final (e, t) in const [(0.0, 0.16), (0.14, -0.12), (0.28, 0.06)]) {
        c.drawRect(r(b / 2 - 0.92 + e, b / 2 + 0.92 - e, 0, 2.5 - e), Paint()..color = shade(stein, t));
      }
      c.drawRect(r(b / 2 - 0.5, b / 2 + 0.5, 0, 2.06), senkrecht(0, 2.06, const Color(0xFF3A2816), const Color(0xFF120C08)));
      c.drawRect(r(b / 2 - 1.05, b / 2 + 1.05, 2.5, 2.72), Paint()..color = shade(stein, 0.24));
      // Sonnenscheibe mit Flügeln über der Tür.
      final m = Offset(u0 + b / 2, 2.98);
      for (final s in const [-1.0, 1.0]) {
        for (var i = 0; i < 5; i++) {
          c.drawPath(Path()..addPolygon([m + Offset(s * 0.12, 0.09 - i * 0.045), m + Offset(s * (1.25 - i * 0.16), 0.13 - i * 0.075), m + Offset(s * (1.18 - i * 0.16), 0.05 - i * 0.075), m + Offset(s * 0.12, 0.03 - i * 0.045)], true),
              Paint()..color = i.isEven ? const Color(0xFFC39A52) : const Color(0xFF4F7F86));
        }
      }
      c.drawCircle(m, 0.17, Paint()..color = const Color(0xFFD0813E));
    });
    // Kolosse: sitzend, aus demselben Stein, vor der Wand.
    for (final u in [u0 + 0.62, u0 + b - 1.62]) {
      final f = shade(stein, 0.05);
      pen.box(u, 0.02, u + 1.0, 0.95, 0, 0.3, shade(f, -0.1));
      pen.box(u + 0.08, 0.04, u + 0.92, 0.42, 0.3, 1.2, shade(f, -0.16));
      pen.box(u + 0.16, 0.36, u + 0.44, 0.84, 0.3, 1.02, f);
      pen.box(u + 0.56, 0.36, u + 0.84, 0.84, 0.3, 1.02, f);
      pen.box(u + 0.2, 0.08, u + 0.8, 0.4, 1.02, 1.86, f);
      pen.box(u + 0.08, 0.12, u + 0.22, 0.56, 1.04, 1.74, shade(f, -0.04));
      pen.box(u + 0.78, 0.12, u + 0.92, 0.56, 1.04, 1.74, shade(f, -0.04));
      // Kopf mit Tuch und Bart.
      pen.box(u + 0.24, 0.08, u + 0.76, 0.42, 1.78, 2.4, shade(f, -0.12));
      pen.box(u + 0.34, 0.2, u + 0.66, 0.5, 1.9, 2.34, shade(f, 0.08));
      pen.onFront(0.5, () {
        final dunkel = Paint()..color = shade(f, -0.6);
        for (final a in const [0.42, 0.56]) {
          c.drawRect(Rect.fromLTRB(u + a - 0.035, 2.17, u + a + 0.055, 2.2), dunkel);
        }
        c.drawRect(Rect.fromLTRB(u + 0.44, 2.0, u + 0.56, 2.02), dunkel);
        c.drawRect(Rect.fromLTRB(u + 0.465, 1.74, u + 0.535, 1.92), Paint()..color = shade(f, -0.2));
        // Streifen des Kopftuchs.
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTRB(u + 0.25, 1.84 + i * 0.13, u + 0.33, 1.89 + i * 0.13), Paint()..color = withAlpha(const Color(0xFF3F6E78), 0.55));
          c.drawRect(Rect.fromLTRB(u + 0.67, 1.84 + i * 0.13, u + 0.75, 1.89 + i * 0.13), Paint()..color = withAlpha(const Color(0xFF3F6E78), 0.55));
        }
      });
    }
    // Stufen und angewehter Sand.
    for (var i = 2; i >= 0; i--) {
      pen.box(u0 + b / 2 - 0.9 - i * 0.12, 0.02, u0 + b / 2 + 0.9 + i * 0.12, 0.5 + i * 0.22, 0, 0.24 - i * 0.08, shade(stein, 0.02));
    }
    final sand = mix(const Color(0xFFC9A46A), pal.fog, 0.12);
    for (final (u, s) in [(u0 + 0.4, 46.0), (u0 + b - 0.4, 52.0)]) {
      weicherFleck(c, pen.p(u, 1.0, 0.05), s, 15, 0.4, sand, 0.9);
    }
    pen.c.restore();
  }
}
