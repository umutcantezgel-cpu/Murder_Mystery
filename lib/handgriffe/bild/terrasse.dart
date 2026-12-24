import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Eine verschneite Terrasse in der Nacht über den Lichtern der Stadt, dazu Streichholz und Wunderkerzen.
abstract final class Terrasse {
  static const glut = Color(0xFFFFC46B);

  /// Der Hintergrund. [kante] ist die Höhe, in der hinten das Geländer steht.
  static void nacht(Canvas c, Size g, double kante) {
    final z = MaterialZufall(29), s = Stift(c, 31), himmel = Rect.fromLTWH(0, 0, g.width, kante + 2);
    c.drawRect(himmel, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF070B1C), Color(0xFF131C3C), Color(0xFF3A3A58)], stops: [0, 0.62, 1]).createShader(himmel));
    for (var i = 0; i < (g.width * kante / 14).round(); i++) {
      final hell = z.zwischen(0.15, 1);
      c.drawCircle(Offset(z.zwischen(0, g.width), kante * math.pow(z.zwischen(0, 1), 0.8) - 3), 0.07 + 0.11 * hell * hell, Paint()..color = Color.fromRGBO(226, 234, 255, 0.25 + 0.65 * hell));
    }
    // Die Stadt im Tal: Dächer als dunkle Zacken, darin kleine warme Fenster.
    final stadt = Path()..moveTo(0, kante + 3);
    for (var x = 0.0; x < g.width + 3; x += z.zwischen(1.6, 3.4)) {
      final h = kante - z.zwischen(0.2, 2.6);
      stadt
        ..lineTo(x, h)
        ..lineTo(x + 0.8, h - z.zwischen(0, 1.1))
        ..lineTo(x + 1.6, h);
    }
    c.drawPath(
      stadt
        ..lineTo(g.width, kante + 3)
        ..close(),
      Paint()..color = const Color(0xFF0D1226),
    );
    for (var i = 0; i < g.width * 1.7; i++) {
      final o = Offset(z.zwischen(0, g.width), kante + z.zwischen(-1.2, 1.2));
      c.drawCircle(o, 0.12, Paint()..color = misch(const Color(0xFFFFB45A), const Color(0xFFFFF0CE), z.zwischen(0, 1)).withValues(alpha: z.zwischen(0.35, 0.95)));
    }
    final schein = Rect.fromLTRB(0, kante - 7, g.width, kante + 2);
    c.drawRect(schein, Paint()..blendMode = BlendMode.plus..shader = const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0x30FFAA55), Color(0x00FFAA55)]).createShader(schein));

    // Der Schnee auf der Terrasse, vorn dunkler.
    final boden = Rect.fromLTRB(0, kante + 1.4, g.width, g.height);
    c.drawRect(boden, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5A6890), Color(0xFF3C486E), Color(0xFF222A47)], stops: [0, 0.35, 1]).createShader(boden));
    for (var i = 0; i < g.height * 0.7; i++) {
      final t = math.sqrt(z.zwischen(0.02, 1)), o = Offset(z.zwischen(-4, g.width + 4), ui.lerpDouble(boden.top + 2, g.height, t)!), w = z.zwischen(3, 9) * (0.5 + t);
      final r = Rect.fromCenter(center: o, width: w, height: w * 0.22);
      c
        ..drawOval(r.translate(0, w * 0.05), Paint()..color = const Color(0x22101530)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
        ..drawOval(r, Paint()..color = const Color(0x147F92C6)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    }
    // Spuren im Schnee, kreuz und quer.
    for (var spur = 0; spur < 5; spur++) {
      var o = Offset(z.zwischen(0, g.width), boden.top + 5), w = z.zwischen(1.1, 2.0);
      for (var k = 0; k < 26 && o.dy < g.height; k++) {
        final t = (o.dy - boden.top) / boden.height, r = 0.5 + 0.9 * t;
        w += z.zwischen(-0.16, 0.16);
        o += Offset.fromDirection(w, 2.4 + 2.2 * t);
        final fuss = o + Offset.fromDirection(w + math.pi / 2, (k.isEven ? 0.8 : -0.8) * r);
        c
          ..save()
          ..translate(fuss.dx, fuss.dy)
          ..rotate(w)
          ..drawOval(Rect.fromCenter(center: Offset.zero, width: 2.1 * r, height: 0.8 * r), Paint()..color = const Color(0x5A171D38))
          ..drawOval(Rect.fromCenter(center: Offset(0, 0.24 * r), width: 2.1 * r, height: 0.7 * r), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.12..color = const Color(0x30B9C8F0))
          ..restore();
      }
    }
    // Das Geländer, auf jedem Pfosten eine Mütze aus Schnee.
    final holm = Rect.fromLTRB(-1, kante - 0.2, g.width + 1, kante + 0.7);
    for (var x = 1.6; x < g.width + 2; x += 3.1) {
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 0.5, kante, x + 0.5, kante + 3.4), const Radius.circular(0.3))), const Color(0xFF2A3150), h: 0, kante: 0.06);
    }
    s
      ..koerper(Path()..addRect(holm), const Color(0xFF343C5E), h: 0.5, kante: 0.08)
      ..koerper(Path()..addRect(Rect.fromLTRB(-1, kante + 3, g.width + 1, kante + 3.8)), const Color(0xFF2B3352), h: 0.4, kante: 0.06);
    final schnee = Path()..moveTo(-1, kante + 0.1);
    for (var x = -1.0; x < g.width + 3; x += 2.2) {
      schnee.quadraticBezierTo(x + 1.1, kante - 0.9 - z.zwischen(0, 0.7), x + 2.2, kante - 0.25);
    }
    c.drawPath(
      schnee
        ..lineTo(g.width + 3, kante + 0.4)
        ..lineTo(-1, kante + 0.4)
        ..close(),
      Paint()..color = const Color(0xFFA9B8DE),
    );
    // An den Rändern wird es dunkel.
    final alles = Offset.zero & g;
    c.drawRect(alles, Paint()..shader = RadialGradient(radius: 0.95, colors: const [Color(0x00000000), Color(0x8C04060F)], stops: const [0.55, 1]).createShader(alles));
  }

  /// Warmes Licht um [o], das alles heller macht, was dort steht.
  static void schein(Canvas c, Offset o, double r, double kraft) {
    if (kraft <= 0) return;
    c.drawCircle(
      o,
      r,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [Color.fromRGBO(255, 188, 96, 0.5 * kraft), Color.fromRGBO(255, 150, 60, 0.17 * kraft), const Color(0x00FF9640)], stops: const [0, 0.42, 1]).createShader(Rect.fromCircle(center: o, radius: r)),
    );
  }

  static double _wuerfel(int a, int b) {
    final h = math.sin(a * 127.1 + b * 311.7) * 43758.5453;
    return h - h.floorToDouble();
  }

  /// Der Draht von der Hand [unten] zur Spitze [oben]. Oben sitzt die graue Masse, die abbrennt.
  static void draht(Canvas c, Offset unten, Offset oben, double m, {double glut = 0}) {
    final knick = Offset.lerp(unten, oben, 0.3)!;
    c
      ..drawLine(unten, oben, Paint()..strokeWidth = 0.22 * m..strokeCap = StrokeCap.round..color = const Color(0xFF8C93A8))
      ..drawLine(knick, oben, Paint()..strokeWidth = 0.62 * m..strokeCap = StrokeCap.round..color = const Color(0xFF6D7183))
      ..drawLine(knick + Offset(-0.12, 0) * m, oben + Offset(-0.12, 0) * m, Paint()..strokeWidth = 0.18 * m..strokeCap = StrokeCap.round..color = const Color(0x88C5CBDD));
    if (glut > 0) {
      c
        ..drawCircle(oben, (0.4 + 0.5 * glut) * m, Paint()..color = misch(const Color(0xFF8A3A1A), const Color(0xFFFFB24A), glut))
        ..drawCircle(oben, (1.4 + 2 * glut) * m, Paint()..blendMode = BlendMode.plus..color = Color.fromRGBO(255, 130, 40, 0.22 * glut));
    }
  }

  /// Sprühende Funken um [o]. Sie hängen nur an der Uhr [t], darum merkt sich niemand etwas.
  static void funken(Canvas c, Offset o, double m, double t, {double kraft = 1, double wind = 0, int saat = 0}) {
    if (kraft <= 0) return;
    final n = (34 * kraft).round();
    final hell = <Offset>[], warm = <Offset>[], matt = <Offset>[], sterne = <Offset>[];
    for (var i = 0; i < n; i++) {
      final leben = 0.24 + 0.3 * _wuerfel(i, saat + 1), takt = t / leben + _wuerfel(i, saat), nr = takt.floor(), p = takt - nr;
      final w = _wuerfel(i * 7 + nr, saat + 3) * math.pi * 2, weit = (3.2 + 5.6 * _wuerfel(i + nr * 3, saat + 5)) * m * (0.75 + 0.25 * kraft);
      final r1 = weit * Curves.easeOutCubic.transform(p), r0 = weit * Curves.easeOutCubic.transform(math.max(0, p - 0.26));
      final d = Offset.fromDirection(w), fall = Offset(wind * 5 * p * m, 2.2 * p * p * m);
      final a = o + d * r0 + fall * 0.7, b = o + d * r1 + fall;
      (p < 0.35 ? hell : (p < 0.7 ? warm : matt))
        ..add(a)
        ..add(b);
      // Einige platzen am Ende zu einem kleinen Stern.
      if (p > 0.62 && i % 3 == 0) {
        for (var k = 0; k < 4; k++) {
          sterne
            ..add(b)
            ..add(b + Offset.fromDirection(w + k * math.pi / 2 + 0.6, (p - 0.55) * 2.6 * m));
        }
      }
    }
    void striche(List<Offset> l, Color f, double breite) => c.drawPoints(ui.PointMode.lines, l, Paint()..blendMode = BlendMode.plus..strokeCap = StrokeCap.round..strokeWidth = breite * m..color = f);
    striche(matt, const Color(0x99FF8A33), 0.14);
    striche(sterne, const Color(0xCCFFC873), 0.12);
    striche(warm, const Color(0xDDFFBF5E), 0.17);
    striche(hell, const Color(0xFFFFF3D0), 0.2);
    final flackern = 0.85 + 0.15 * math.sin(t * 31 + saat);
    c.drawCircle(o, 2.1 * m * flackern * kraft, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0xFFFFFFFF), Color(0xCCFFE2A0), Color(0x00FFB040)], stops: [0.12, 0.35, 1]).createShader(Rect.fromCircle(center: o, radius: 2.1 * m * flackern * math.max(0.01, kraft))));
  }

  /// Die Streichholzschachtel von vorn, mit rauer Reibfläche.
  static void schachtel(Canvas c, Rect r) {
    final s = Stift(c, 7), h = r.height;
    final deckel = RRect.fromRectAndRadius(r, Radius.circular(h * 0.08));
    s
      ..koerper(Path()..addRRect(deckel), const Color(0xFF3F5B78), h: 0.5)
      ..koerper(Path()..addRect(Rect.fromLTRB(r.left + h * 0.18, r.top + h * 0.14, r.right - h * 0.18, r.top + h * 0.5)), const Color(0xFFE9DCBC), h: 0, kante: 0.06);
    // Auf dem Schild ein kleiner Kranich aus drei Strichen und zwei Sterne.
    final o = Offset(r.center.dx, r.top + h * 0.33);
    final p = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = h * 0.035..color = const Color(0xFF3F5B78);
    c
      ..drawPath(Path()..moveTo(o.dx - h * 0.34, o.dy - h * 0.1)..quadraticBezierTo(o.dx - h * 0.1, o.dy - h * 0.16, o.dx, o.dy)..quadraticBezierTo(o.dx + h * 0.1, o.dy - h * 0.16, o.dx + h * 0.34, o.dy - h * 0.1), p)
      ..drawLine(o, o + Offset(h * 0.02, h * 0.12), p);
    for (final x in const [-0.8, 0.8]) {
      c.drawCircle(o + Offset(x * h, 0), h * 0.045, Paint()..color = const Color(0xFFB98A2E));
    }
    final reibe = Rect.fromLTRB(r.left, r.top + h * 0.6, r.right, r.bottom - h * 0.08);
    c.drawRect(reibe, Paint()..color = const Color(0xFF4A3328));
    final z = MaterialZufall(5);
    for (var i = 0; i < 150; i++) {
      c.drawCircle(Offset(z.zwischen(reibe.left, reibe.right), z.zwischen(reibe.top, reibe.bottom)), 0.09, Paint()..color = i.isEven ? const Color(0x66A98468) : const Color(0x88201410));
    }
    // Alte Striche darauf, viele.
    for (var i = 0; i < 9; i++) {
      final x = z.zwischen(reibe.left + 1, reibe.right - 4), y = z.zwischen(reibe.top + 0.3, reibe.bottom - 0.3);
      s.strich(Offset(x, y), Offset(x + z.zwischen(1.5, 3.4), y - z.zwischen(-0.2, 0.3)), const Color(0x55C9A283), 0.12);
    }
  }

  /// Ein Streichholz, der Kopf liegt in [o]. [brand] 0: neu, sonst wie lange es schon brennt.
  static void streichholz(Canvas c, Offset o, double m, double t, {bool brennt = false, double brand = 0, double wind = 0}) {
    const richtung = Offset(0.62, 0.78);
    final ende = o + richtung * 10 * m, s = Stift(c, 9);
    s
      ..strang(Path()..moveTo(o.dx, o.dy)..lineTo(ende.dx, ende.dy), const Color(0xFFD9BE8C), 0.85 * m)
      ..koerper(Path()..addOval(Rect.fromCenter(center: o, width: 1.5 * m, height: 1.8 * m)), brennt ? const Color(0xFF2A1D18) : const Color(0xFF9A4A2E), h: 0.2, kante: 0.06);
    if (!brennt) return;
    final kohle = Offset.lerp(o, ende, math.min(0.42, 0.06 + brand * 0.03))!;
    s.strich(o, kohle, const Color(0xEE2A1D18), 0.8 * m);
    final auf = Curves.easeOutBack.transform(math.min(1, brand * 3)), f = 1 + 0.08 * math.sin(t * 23) + 0.06 * math.sin(t * 37);
    final h = 7.4 * m * auf * f, b = 1.7 * m * auf, schraeg = wind * 3 * m + 0.4 * m * math.sin(t * 9);
    Path flamme(double k) => Path()
      ..moveTo(o.dx, o.dy + 0.9 * m)
      ..cubicTo(o.dx - b * 1.6 * k, o.dy - h * 0.12 * k, o.dx - b * 0.7 * k + schraeg * 0.4, o.dy - h * 0.55 * k, o.dx + schraeg, o.dy - h * k)
      ..cubicTo(o.dx + b * 0.8 * k + schraeg * 0.4, o.dy - h * 0.5 * k, o.dx + b * 1.6 * k, o.dy - h * 0.1 * k, o.dx, o.dy + 0.9 * m)
      ..close();
    schein(c, o + Offset(0, -h * 0.4), 15 * m * f, 0.8 * auf);
    c
      ..drawPath(flamme(1), Paint()..color = const Color(0xE6FF9A3C)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.35 * m))
      ..drawPath(flamme(0.74), Paint()..color = const Color(0xFFFFD27A))
      ..drawPath(flamme(0.42), Paint()..color = const Color(0xFFFFF6DC));
  }
}
