import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../ui/pfade.dart';
import '../werk.dart';
import '../werke/rohrpost.dart';
import 'geheimzeichen.dart' show sternform;
import 'holz.dart';

/// Rot, blau, gelb, grün, weiß. Jede Schnur ist auch anders geflochten, damit man sie ohne Farben auseinanderhält.
const schnurfarben = [Color(0xFFC8382E), Color(0xFF2F74BF), Color(0xFFE9B93B), Color(0xFF3F9158), Color(0xFFF1EBDD)];

/// Rot, blau, gelb, weiß.
const knopffarben = [Color(0xFFC8382E), Color(0xFF2F74BF), Color(0xFFE9B93B), Color(0xFFF1EBDD)];

/// Ein Stück Schnur entlang [weg].
void maleSchnur(Canvas c, Path weg, int farbe, double dicke) {
  final f = schnurfarben[farbe], dunkel = Color.lerp(f, Colors.black, 0.42)!, hell = Color.lerp(f, Colors.white, 0.45)!;
  Paint strich(Color x, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.butt
    ..color = x;
  c
    ..drawPath(weg.shift(Offset(dicke * 0.35, dicke * 0.3)), strich(const Color(0x66000000), dicke))
    ..drawPath(weg, strich(dunkel, dicke))
    ..drawPath(weg, strich(f, dicke * 0.72));
  for (final m in weg.computeMetrics()) {
    final schritt = dicke * (farbe == 3 ? 2.6 : 0.95);
    for (var l = schritt / 2; l < m.length; l += schritt) {
      final t = m.getTangentForOffset(l)!, laengs = t.vector, quer = Offset(-laengs.dy, laengs.dx), o = t.position;
      switch (farbe) {
        case 0 || 1:
          // Rot ist fein gedreht, blau trägt breite helle Streifen.
          c.drawLine(o + quer * dicke * 0.34 - laengs * dicke * 0.3, o - quer * dicke * 0.34 + laengs * dicke * 0.3, strich(farbe == 0 ? dunkel.withValues(alpha: 0.55) : hell, dicke * (farbe == 0 ? 0.12 : 0.3)));
        case 2:
          c.drawCircle(o, dicke * 0.17, Paint()..color = const Color(0xFF7A4B12));
        case 3:
          // Grün hat dicke Knoten.
          c
            ..drawCircle(o, dicke * 0.72, Paint()..color = dunkel)
            ..drawCircle(o - quer * dicke * 0.14, dicke * 0.5, Paint()..color = f)
            ..drawCircle(o - quer * dicke * 0.26, dicke * 0.16, Paint()..color = hell);
        default:
      }
    }
  }
  if (farbe == 4) c.drawPath(weg, strich(const Color(0xFF8A7A62), dicke * 0.1));
}

/// Eine Quaste am Ende der Schnur.
void maleQuaste(Canvas c, Offset o, double g, int farbe) {
  final f = schnurfarben[farbe], dunkel = Color.lerp(f, Colors.black, 0.45)!;
  final rock = Path()
    ..moveTo(o.dx - g * 0.3, o.dy + g * 0.4)
    ..quadraticBezierTo(o.dx - g * 0.62, o.dy + g * 1.1, o.dx - g * 0.52, o.dy + g * 1.75)
    ..lineTo(o.dx + g * 0.52, o.dy + g * 1.75)
    ..quadraticBezierTo(o.dx + g * 0.62, o.dy + g * 1.1, o.dx + g * 0.3, o.dy + g * 0.4)
    ..close();
  c
    ..drawPath(rock.shift(Offset(g * 0.12, g * 0.1)), Paint()..color = const Color(0x66000000))
    ..drawPath(rock, Paint()..shader = ui.Gradient.linear(o - Offset(g * 0.5, 0), o + Offset(g * 0.5, 0), [f, Color.lerp(f, Colors.white, 0.25)!, dunkel], const [0, 0.35, 1]));
  for (var i = -3; i <= 3; i++) {
    c.drawLine(Offset(o.dx + i * g * 0.08, o.dy + g * 0.5), Offset(o.dx + i * g * 0.15, o.dy + g * 1.72), Paint()..color = dunkel.withValues(alpha: 0.7)..strokeWidth = g * 0.05);
  }
  c
    ..drawCircle(o + Offset(0, g * 0.18), g * 0.36, Paint()..shader = ui.Gradient.radial(o + Offset(-g * 0.1, g * 0.05), g * 0.5, [Color.lerp(f, Colors.white, 0.4)!, f, dunkel], const [0, 0.5, 1]))
    ..drawRect(Rect.fromCenter(center: o + Offset(0, g * 0.5), width: g * 0.62, height: g * 0.13), messing(Rect.fromCenter(center: o + Offset(0, g * 0.5), width: g * 0.62, height: g * 0.13)));
}

/// Sonne, Mond, Stern, Wolke.
void maleFensterbild(Canvas c, Rect r, int nr, Color farbe) {
  final o = r.center, g = r.shortestSide / 2, p = Paint()..color = farbe;
  switch (nr) {
    case 0:
      c.drawCircle(o, g * 0.5, p);
      for (var i = 0; i < 8; i++) {
        final w = Offset.fromDirection(i * math.pi / 4);
        c.drawLine(o + w * g * 0.65, o + w * g * 0.95, Paint()..color = farbe..strokeWidth = g * 0.16..strokeCap = StrokeCap.round);
      }
    case 1:
      maleMond(c, Rect.fromCircle(center: o, radius: g * 0.85), 2, farbe);
    case 2:
      c.drawPath(sternform(o + Offset(0, g * 0.06), g * 0.98), p);
    default:
      c
        ..drawCircle(o + Offset(-g * 0.42, g * 0.14), g * 0.36, p)
        ..drawCircle(o + Offset(-g * 0.02, -g * 0.16), g * 0.46, p)
        ..drawCircle(o + Offset(g * 0.46, g * 0.12), g * 0.38, p)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - g * 0.76, o.dy + g * 0.08, o.dx + g * 0.82, o.dy + g * 0.5), Radius.circular(g * 0.2)), p);
  }
}

/// Voll, halb, Sichel, keiner. Wo nichts leuchtet, bleibt ein feiner Kreis.
void maleMond(Canvas c, Rect r, int phase, Color farbe) {
  final o = r.center, g = r.shortestSide / 2;
  c.drawCircle(o, g, Paint()..style = PaintingStyle.stroke..strokeWidth = g * 0.09..color = farbe.withValues(alpha: 0.4));
  final p = Paint()..color = farbe, alles = Rect.fromCircle(center: o, radius: g);
  switch (phase) {
    case 0:
      c.drawCircle(o, g, p);
    case 1:
      c.drawArc(alles, -math.pi / 2, math.pi, true, p);
    case 2:
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - g)
          ..arcToPoint(o + Offset(0, g), radius: Radius.circular(g))
          ..arcToPoint(o - Offset(0, g), radius: Radius.circular(g * 1.18), clockwise: false)
          ..close(),
        p,
      );
    default:
  }
}

/// Das geschnitzte Tier auf dem Schrank.
void maleWappentier(Canvas c, Rect r, Wappentier tier, {Color? tinte}) {
  final s = r.shortestSide;
  Offset p(double x, double y) => Offset(r.center.dx + (x - 0.5) * s, r.bottom + (y - 1) * s);
  final holz = tinte == null ? (Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFD29A5E), Holz.hell, Color(0xFF5B371D)], const [0, 0.45, 1])) : (Paint()..color = tinte);
  final dunkel = Paint()..color = tinte == null ? const Color(0xFF2A170B) : const Color(0xFFF2EBDD);
  final linie = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = s * 0.028
    ..strokeCap = StrokeCap.round
    ..color = dunkel.color;
  Path form(List<(double, double)> punkte) => Path()..addPolygon([for (final (x, y) in punkte) p(x, y)], true);
  void oval(double x, double y, double b, double h, Paint f) => c.drawOval(Rect.fromCenter(center: p(x, y), width: b * s, height: h * s), f);
  switch (tier) {
    case Wappentier.eule:
      c.drawPath(form(const [(0.27, 0.3), (0.24, 0.06), (0.42, 0.18), (0.58, 0.18), (0.76, 0.06), (0.73, 0.3)]), holz);
      oval(0.5, 0.62, 0.58, 0.78, holz);
      oval(0.5, 0.32, 0.54, 0.4, holz);
      for (final x in const [0.38, 0.62]) {
        oval(x, 0.33, 0.21, 0.21, dunkel);
        oval(x, 0.33, 0.09, 0.09, Paint()..color = const Color(0xFFFFCF5C));
      }
      c.drawPath(form(const [(0.46, 0.4), (0.54, 0.4), (0.5, 0.5)]), Paint()..color = const Color(0xFFE2A53C));
      for (final (x, y) in const [(0.4, 0.62), (0.52, 0.62), (0.46, 0.72), (0.58, 0.72), (0.4, 0.82), (0.52, 0.82)]) {
        c.drawArc(Rect.fromCenter(center: p(x, y), width: s * 0.1, height: s * 0.08), 0, math.pi, false, linie);
      }
    case Wappentier.fuchs:
      c.drawPath(
        Path()
          ..moveTo(p(0.62, 0.98).dx, p(0.62, 0.98).dy)
          ..cubicTo(p(1.12, 1.0).dx, p(1.12, 1.0).dy, p(1.02, 0.42).dx, p(1.02, 0.42).dy, p(0.8, 0.48).dx, p(0.8, 0.48).dy)
          ..cubicTo(p(0.92, 0.62).dx, p(0.92, 0.62).dy, p(0.74, 0.76).dx, p(0.74, 0.76).dy, p(0.6, 0.76).dx, p(0.6, 0.76).dy)
          ..close(),
        holz,
      );
      oval(0.46, 0.76, 0.44, 0.52, holz);
      c.drawPath(form(const [(0.14, 0.1), (0.3, 0.2), (0.54, 0.2), (0.7, 0.1), (0.68, 0.38), (0.42, 0.66), (0.16, 0.38)]), holz);
      c.drawPath(form(const [(0.42, 0.66), (0.24, 0.45), (0.42, 0.5), (0.6, 0.45)]), Paint()..color = tinte == null ? const Color(0xFFEBD2AE) : const Color(0xFFF2EBDD));
      for (final x in const [0.32, 0.52]) {
        oval(x, 0.36, 0.055, 0.07, dunkel);
      }
      oval(0.42, 0.64, 0.08, 0.06, Paint()..color = tinte ?? const Color(0xFF2A170B));
    case Wappentier.hase:
      c.drawPath(
        Path()
          ..addOval(Rect.fromCenter(center: p(0.36, 0.2), width: s * 0.14, height: s * 0.42))
          ..addOval(Rect.fromCenter(center: p(0.56, 0.2), width: s * 0.14, height: s * 0.42)),
        holz,
      );
      oval(0.5, 0.78, 0.56, 0.48, holz);
      oval(0.46, 0.46, 0.42, 0.34, holz);
      oval(0.8, 0.88, 0.16, 0.16, Paint()..color = tinte ?? const Color(0xFFEBD2AE));
      for (final x in const [0.37, 0.55]) {
        oval(x, 0.43, 0.055, 0.075, dunkel);
      }
      oval(0.46, 0.51, 0.06, 0.045, dunkel);
      for (final d in const [-1, 1]) {
        c.drawLine(p(0.46 + d * 0.06, 0.53), p(0.46 + d * 0.26, 0.5), linie..strokeWidth = s * 0.014);
      }
    case Wappentier.fisch:
      final leib = Path()
        ..moveTo(p(0.04, 0.6).dx, p(0.04, 0.6).dy)
        ..quadraticBezierTo(p(0.36, 0.2).dx, p(0.36, 0.2).dy, p(0.72, 0.58).dx, p(0.72, 0.58).dy)
        ..lineTo(p(0.98, 0.34).dx, p(0.98, 0.34).dy)
        ..lineTo(p(0.92, 0.6).dx, p(0.92, 0.6).dy)
        ..lineTo(p(0.98, 0.88).dx, p(0.98, 0.88).dy)
        ..lineTo(p(0.72, 0.64).dx, p(0.72, 0.64).dy)
        ..quadraticBezierTo(p(0.36, 1.0).dx, p(0.36, 1.0).dy, p(0.04, 0.6).dx, p(0.04, 0.6).dy);
      c
        ..drawPath(form(const [(0.26, 0.42), (0.42, 0.18), (0.56, 0.44)]), holz)
        ..drawPath(leib, holz);
      oval(0.2, 0.55, 0.07, 0.07, dunkel);
      for (final x in const [0.32, 0.43, 0.54]) {
        c.drawArc(Rect.fromCenter(center: p(x, 0.6), width: s * 0.13, height: s * 0.24), -1.2, 2.4, false, linie..strokeWidth = s * 0.024);
      }
  }
}

/// Eine Kerze auf ihrem Halter, brennend oder aus.
void maleKerze(Canvas c, Offset fuss, double h, {required bool an}) {
  final b = h * 0.26, oben = fuss.dy - h * 0.78;
  if (an) c.drawCircle(Offset(fuss.dx, oben - h * 0.2), h * 0.75, Paint()..shader = ui.Gradient.radial(Offset(fuss.dx, oben - h * 0.2), h * 0.75, const [Color(0x88FFC65C), Color(0x00FFC65C)]));
  c
    ..drawRect(Rect.fromLTRB(fuss.dx - b / 2, oben, fuss.dx + b / 2, fuss.dy - h * 0.1), Paint()..shader = ui.Gradient.linear(Offset(fuss.dx - b / 2, 0), Offset(fuss.dx + b / 2, 0), const [Color(0xFFFFF4DA), Color(0xFFD9C598)]))
    ..drawLine(Offset(fuss.dx, oben), Offset(fuss.dx, oben - h * 0.09), Paint()..color = const Color(0xFF2A1A0E)..strokeWidth = math.max(1, h * 0.05));
  final teller = Rect.fromCenter(center: fuss - Offset(0, h * 0.06), width: h * 0.62, height: h * 0.14);
  c.drawOval(teller, messing(teller));
  if (!an) return;
  final f = Offset(fuss.dx, oben - h * 0.05);
  Path flamme(double g) => Path()
    ..moveTo(f.dx, f.dy)
    ..quadraticBezierTo(f.dx + g * 0.55, f.dy - g * 0.5, f.dx, f.dy - g * 1.5)
    ..quadraticBezierTo(f.dx - g * 0.55, f.dy - g * 0.5, f.dx, f.dy);
  c
    ..drawPath(flamme(h * 0.26), Paint()..color = const Color(0xFFFFA63A))
    ..drawPath(flamme(h * 0.15), Paint()..color = const Color(0xFFFFF1B8));
}

/// Kreis, Herz, Kleeblatt oder Krone in ein Feld von [g] Größe.
Path grifform(int griff, Offset o, double g) {
  final r = g / 2, p = Path();
  switch (griff) {
    case 0:
      p.addOval(Rect.fromCircle(center: o, radius: r * 0.92));
    case 1:
      p
        ..moveTo(o.dx, o.dy + r)
        ..cubicTo(o.dx - r * 1.7, o.dy - r * 0.1, o.dx - r * 0.8, o.dy - r * 1.25, o.dx, o.dy - r * 0.45)
        ..cubicTo(o.dx + r * 0.8, o.dy - r * 1.25, o.dx + r * 1.7, o.dy - r * 0.1, o.dx, o.dy + r);
    case 2:
      p
        ..addOval(Rect.fromCircle(center: o + Offset(0, -r * 0.45), radius: r * 0.52))
        ..addOval(Rect.fromCircle(center: o + Offset(-r * 0.5, r * 0.3), radius: r * 0.52))
        ..addOval(Rect.fromCircle(center: o + Offset(r * 0.5, r * 0.3), radius: r * 0.52))
        ..addRect(Rect.fromCenter(center: o + Offset(0, r * 0.55), width: r * 0.5, height: r * 0.9));
    default:
      p
        ..moveTo(o.dx - r * 0.8, o.dy + r * 0.8)
        ..lineTo(o.dx - r * 1.0, o.dy - r * 0.75)
        ..lineTo(o.dx - r * 0.42, o.dy - r * 0.05)
        ..lineTo(o.dx, o.dy - r * 1.0)
        ..lineTo(o.dx + r * 0.42, o.dy - r * 0.05)
        ..lineTo(o.dx + r * 1.0, o.dy - r * 0.75)
        ..lineTo(o.dx + r * 0.8, o.dy + r * 0.8)
        ..close();
  }
  return p;
}

/// Der Bart: ein Schaft, an dem rechts drei Zacken von verschiedener Länge sitzen. [r] umfasst Schaft und längste Zacke.
Path bartform(List<int> bart, Rect r) {
  final schaft = r.width * 0.3, h = r.height / (bart.length * 2 - 1);
  final p = Path()..addRect(Rect.fromLTRB(r.left, r.top, r.left + schaft, r.bottom));
  for (final (i, hoehe) in bart.indexed) {
    if (hoehe > 0) p.addRect(Rect.fromLTWH(r.left + schaft - 0.5, r.top + i * 2 * h, (r.width - schaft) * hoehe / 2 + 0.5, h));
  }
  return p;
}

/// Ein Schlüssel, der am Haken hängt: oben der Griff, unten der Bart.
void maleSchluessel(Canvas c, Rect r, Schluessel s, {bool matt = false}) {
  final g = math.min(r.width * 0.72, r.height * 0.36), o = Offset(r.center.dx, r.top + g / 2 + 2), farbe = messing(r, matt: matt);
  final schaft = Rect.fromLTRB(o.dx - g * 0.1, o.dy + g * 0.38, o.dx + g * 0.1, r.bottom - 2);
  final bart = bartform(s.bart, Rect.fromLTRB(schaft.left, r.bottom - r.height * 0.36, r.center.dx + g * 0.62, r.bottom - 2));
  final griff = verschneide(PathOperation.difference, grifform(s.griff, o, g), Path()..addOval(Rect.fromCircle(center: o + Offset(0, s.griff == 1 ? -g * 0.02 : g * 0.04), radius: g * 0.15)));
  for (final (d, f) in [(const Offset(1.5, 2), Paint()..color = const Color(0x77000000)), (Offset.zero, farbe)]) {
    c
      ..drawPath(griff.shift(d), f)
      ..drawRect(schaft.shift(d), f)
      ..drawPath(bart.shift(d), f);
  }
}

/// Eine Kachel mit zwei Farben: Dreieck, Viertelkreis oder schmaler Bogen, um [drehung] Vierteldrehungen gedreht.
void maleKachel(Canvas c, Rect r, int art, double drehung, {Color grund = const Color(0xFFF0E4C8), Color farbe = const Color(0xFF1F5E73)}) {
  final s = r.width;
  c
    ..save()
    ..translate(r.center.dx, r.center.dy)
    ..rotate(drehung * math.pi / 2)
    ..translate(-s / 2, -s / 2)
    ..clipRect(Rect.fromLTWH(0, 0, s, s))
    ..drawRect(Rect.fromLTWH(0, 0, s, s), Paint()..color = grund);
  final p = Paint()..color = farbe;
  switch (art) {
    case 0:
      c.drawPath(Path()..lineTo(s, 0)..lineTo(0, s)..close(), p);
    case 1:
      c.drawCircle(Offset.zero, s * 0.78, p);
    default:
      c.drawCircle(Offset.zero, s * 0.62, Paint()..style = PaintingStyle.stroke..strokeWidth = s * 0.2..color = farbe);
  }
  c.restore();
}

/// Fünf Töne als Stifte auf der Walze, oder als Punkte auf Linien im Handbuch.
void maleLied(Canvas c, Rect r, List<int> lied, {required Color linie, required Color punkt, int bis = 99, double dicke = 1}) {
  const hoehen = 4;
  double y(int h) => r.bottom - r.height * (h + 0.5) / hoehen;
  for (var h = 0; h < hoehen; h++) {
    c.drawLine(Offset(r.left, y(h)), Offset(r.right, y(h)), Paint()..color = linie..strokeWidth = dicke);
  }
  final g = math.min(r.height / hoehen * 0.42, r.width / lied.length * 0.36);
  for (final (i, h) in lied.indexed) {
    if (i < bis) c.drawCircle(Offset(r.left + r.width * (i + 0.5) / lied.length, y(h)), g, Paint()..color = punkt);
  }
}

/// Eine Frau mit Sonnenhut oder ein Mann mit Schirm, wie sie aus dem Wetterhäuschen fahren.
void maleWetterfigur(Canvas c, Rect r, int figur) {
  final s = r.height, o = Offset(r.center.dx, r.bottom);
  Offset p(double x, double y) => o + Offset(x * s, -y * s);
  final haut = Paint()..color = const Color(0xFFF0CDA6);
  if (figur == 2) {
    // Niemand draußen: beide Türen des Häuschens stehen leer.
    c
      ..drawRect(Rect.fromLTRB(p(-0.34, 0).dx, p(0, 0.5).dy, p(0.34, 0).dx, p(0, 0).dy), Paint()..color = const Color(0xFFB9854E))
      ..drawPath(Path()..moveTo(p(-0.44, 0.46).dx, p(-0.44, 0.46).dy)..lineTo(p(0, 0.86).dx, p(0, 0.86).dy)..lineTo(p(0.44, 0.46).dx, p(0.44, 0.46).dy)..close(), Paint()..color = const Color(0xFF8A3B2C));
    for (final x in const [-0.17, 0.17]) {
      final t = Rect.fromLTRB(p(x - 0.11, 0).dx, p(0, 0.38).dy, p(x + 0.11, 0).dx, p(0, 0).dy);
      c.drawRRect(RRect.fromRectAndCorners(t, topLeft: Radius.circular(t.width / 2), topRight: Radius.circular(t.width / 2)), Paint()..color = const Color(0xFF2A1A0E));
    }
  } else if (figur == 0) {
    c
      ..drawPath(Path()..moveTo(p(-0.2, 0).dx, p(-0.2, 0).dy)..lineTo(p(-0.06, 0.52).dx, p(-0.06, 0.52).dy)..lineTo(p(0.06, 0.52).dx, p(0.06, 0.52).dy)..lineTo(p(0.2, 0).dx, p(0.2, 0).dy)..close(), Paint()..color = const Color(0xFFD9584A))
      ..drawCircle(p(0, 0.63), s * 0.11, haut)
      ..drawOval(Rect.fromCenter(center: p(0, 0.72), width: s * 0.5, height: s * 0.09), Paint()..color = const Color(0xFFE9B93B))
      ..drawArc(Rect.fromCenter(center: p(0, 0.73), width: s * 0.25, height: s * 0.24), math.pi, math.pi, true, Paint()..color = const Color(0xFFE9B93B))
      ..drawLine(p(-0.11, 0.75), p(0.11, 0.75), Paint()..color = const Color(0xFFD9584A)..strokeWidth = s * 0.035);
  } else {
    c
      ..drawRect(Rect.fromLTRB(p(-0.11, 0).dx, p(0, 0.5).dy, p(0.11, 0).dx, p(0, 0).dy), Paint()..color = const Color(0xFF35506B))
      ..drawCircle(p(0, 0.6), s * 0.1, haut)
      ..drawLine(p(0.16, 0.2), p(0.16, 0.86), Paint()..color = const Color(0xFF2A1A0E)..strokeWidth = s * 0.03)
      ..drawArc(Rect.fromCenter(center: p(0.08, 0.72), width: s * 0.72, height: s * 0.5), math.pi, math.pi, true, Paint()..color = const Color(0xFF2B2F3A))
      ..drawLine(p(0.11, 0.38), p(0.17, 0.4), haut..strokeWidth = s * 0.06);
  }
}
