import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Die 24 Zeichen auf den Tasten, je zwei zum Verwechseln. Reihenfolge wie `zeichen` in `tool/unruh/worte.txt`.
void maleZeichen(Canvas c, Rect r, int nr, Color farbe) {
  final s = r.shortestSide, o = r.center - Offset(s / 2, s / 2);
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..scale(s);
  final z = _Stift(c, farbe);
  switch (nr) {
    case 0 || 1:
      if (nr == 1) z.spiegle();
      // Schneckenhaus mit Fühlern.
      final p = Path();
      for (var i = 0; i <= 60; i++) {
        final w = i / 60 * math.pi * 4.4, d = 0.035 + 0.265 * i / 60, q = Offset(0.52 + math.cos(w) * d, 0.46 + math.sin(w) * d);
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      z
        ..weg(p)
        ..linie([0.12, 0.8, 0.88, 0.8])
        ..linie([0.12, 0.8, 0.12, 0.5, 0.04, 0.36])
        ..linie([0.12, 0.5, 0.2, 0.36]);
    case 2 || 3:
      z
        ..kreis(0.5, 0.24, 0.16)
        ..linie([0.5, 0.4, 0.5, 0.92])
        ..linie([0.5, 0.9, 0.74, 0.9])
        ..linie([0.5, 0.76, 0.68, 0.76]);
      if (nr == 3) z.linie([0.5, 0.62, 0.74, 0.62]);
    case 4:
      z
        ..weg(Path()..moveTo(0.16, 0.44)..lineTo(0.7, 0.44)..quadraticBezierTo(0.7, 0.84, 0.43, 0.84)..quadraticBezierTo(0.16, 0.84, 0.16, 0.44))
        ..bogen(0.72, 0.56, 0.13, -1.5, 3)
        ..linie([0.1, 0.92, 0.78, 0.92])
        ..welle(0.34, 0.34, 0.1)
        ..welle(0.54, 0.34, 0.1);
    case 5:
      z
        ..weg(Path()..moveTo(0.16, 0.74)..lineTo(0.7, 0.74)..quadraticBezierTo(0.7, 0.34, 0.43, 0.34)..quadraticBezierTo(0.16, 0.34, 0.16, 0.74))
        ..bogen(0.72, 0.62, 0.13, -1.5, 3)
        ..linie([0.1, 0.84, 0.78, 0.84])
        ..punkt(0.34, 0.92, 0.025)
        ..punkt(0.5, 0.94, 0.025);
    case 6:
      z
        ..weg(Path()..moveTo(0.06, 0.52)..quadraticBezierTo(0.5, 0.08, 0.94, 0.52)..quadraticBezierTo(0.5, 0.96, 0.06, 0.52))
        ..kreis(0.5, 0.52, 0.15)
        ..punkt(0.5, 0.52, 0.06);
    case 7:
      z.weg(Path()..moveTo(0.06, 0.4)..quadraticBezierTo(0.5, 0.86, 0.94, 0.4));
      for (final (a, b, d, e) in const [(0.18, 0.51, 0.09, 0.64), (0.35, 0.6, 0.29, 0.76), (0.5, 0.63, 0.5, 0.81), (0.65, 0.6, 0.71, 0.76), (0.82, 0.51, 0.91, 0.64)]) {
        z.linie([a, b, d, e]);
      }
    case 8 || 9:
      z.weg(Path()..moveTo(0.58, 0.08)..arcToPoint(const Offset(0.58, 0.92), radius: const Radius.circular(0.42), clockwise: false)..arcToPoint(const Offset(0.58, 0.08), radius: const Radius.circular(0.52))..close());
      nr == 8 ? z.stern(0.74, 0.5, 0.17) : z.punkt(0.72, 0.5, 0.075);
    case 10:
      z
        ..kreis(0.5, 0.15, 0.08)
        ..linie([0.5, 0.23, 0.5, 0.9])
        ..linie([0.3, 0.36, 0.7, 0.36])
        ..weg(Path()..moveTo(0.12, 0.6)..quadraticBezierTo(0.18, 0.9, 0.5, 0.9)..quadraticBezierTo(0.82, 0.9, 0.88, 0.6))
        ..linie([0.04, 0.68, 0.12, 0.58, 0.22, 0.67])
        ..linie([0.78, 0.67, 0.88, 0.58, 0.96, 0.68]);
    case 11:
      z
        ..linie([0.5, 0.08, 0.5, 0.94])
        ..weg(Path()..moveTo(0.18, 0.16)..lineTo(0.18, 0.36)..quadraticBezierTo(0.18, 0.56, 0.5, 0.56)..quadraticBezierTo(0.82, 0.56, 0.82, 0.36)..lineTo(0.82, 0.16))
        ..linie([0.1, 0.24, 0.18, 0.1, 0.26, 0.24])
        ..linie([0.42, 0.18, 0.5, 0.05, 0.58, 0.18])
        ..linie([0.74, 0.24, 0.82, 0.1, 0.9, 0.24])
        ..linie([0.38, 0.74, 0.62, 0.74]);
    case 12 || 13:
      z
        ..linie([0.18, 0.08, 0.82, 0.08])
        ..linie([0.18, 0.92, 0.82, 0.92])
        ..weg(Path()..moveTo(0.25, 0.08)..quadraticBezierTo(0.25, 0.38, 0.47, 0.5)..quadraticBezierTo(0.25, 0.62, 0.25, 0.92))
        ..weg(Path()..moveTo(0.75, 0.08)..quadraticBezierTo(0.75, 0.38, 0.53, 0.5)..quadraticBezierTo(0.75, 0.62, 0.75, 0.92))
        ..voll(nr == 12 ? (Path()..moveTo(0.31, 0.24)..lineTo(0.69, 0.24)..quadraticBezierTo(0.64, 0.4, 0.5, 0.47)..quadraticBezierTo(0.36, 0.4, 0.31, 0.24)) : (Path()..moveTo(0.3, 0.88)..quadraticBezierTo(0.34, 0.68, 0.5, 0.62)..quadraticBezierTo(0.66, 0.68, 0.7, 0.88)..close()));
    case 14 || 15:
      final y = nr == 14 ? 0.0 : 0.1;
      z
        ..weg(Path()..moveTo(0.08, 0.5 + y)..quadraticBezierTo(0.38, 0.16 + y, 0.7, 0.5 + y)..lineTo(0.93, 0.3 + y)..lineTo(0.93, 0.7 + y)..lineTo(0.7, 0.5 + y)..quadraticBezierTo(0.38, 0.84 + y, 0.08, 0.5 + y))
        ..punkt(0.26, 0.46 + y, 0.035)
        ..bogen(0.32, 0.5 + y, 0.14, -0.9, 1.8);
      if (nr == 15) {
        z
          ..linie([0.16, 0.36, 0.56, 0.36])
          ..voll(Path()..addRect(const Rect.fromLTRB(0.25, 0.08, 0.47, 0.36)));
      }
    case 16 || 17:
      final spitzen = nr == 16 ? const [0.1, 0.5, 0.9] : const [0.08, 0.36, 0.64, 0.92];
      final p = Path()..moveTo(0.16, 0.76)..lineTo(spitzen.first, 0.3);
      for (var i = 1; i < spitzen.length; i++) {
        p
          ..lineTo((spitzen[i - 1] + spitzen[i]) / 2, 0.54)
          ..lineTo(spitzen[i], 0.3);
      }
      p
        ..lineTo(0.84, 0.76)
        ..close();
      z
        ..weg(p)
        ..linie([0.16, 0.88, 0.84, 0.88]);
      for (final x in spitzen) {
        z.punkt(x, 0.22, 0.045);
      }
    case 18:
      z.weg(Path()..moveTo(0.5, 0.06)..quadraticBezierTo(0.96, 0.4, 0.5, 0.8)..quadraticBezierTo(0.04, 0.4, 0.5, 0.06));
      z.linie([0.5, 0.2, 0.5, 0.96]);
      for (final y in const [0.34, 0.48, 0.62]) {
        z
          ..linie([0.5, y + 0.06, 0.66, y - 0.04])
          ..linie([0.5, y + 0.06, 0.34, y - 0.04]);
      }
    case 19:
      z
        ..weg(Path()..moveTo(0.86, 0.06)..quadraticBezierTo(0.3, 0.1, 0.24, 0.7)..quadraticBezierTo(0.74, 0.7, 0.86, 0.06))
        ..weg(Path()..moveTo(0.8, 0.12)..quadraticBezierTo(0.4, 0.4, 0.1, 0.94));
      for (final (a, b, d, e) in const [(0.6, 0.28, 0.44, 0.22), (0.46, 0.42, 0.31, 0.38), (0.5, 0.38, 0.64, 0.46), (0.36, 0.54, 0.5, 0.63)]) {
        z.linie([a, b, d, e]);
      }
    case 20:
      z
        ..punkt(0.5, 0.56, 0.17)
        ..punkt(0.5, 0.34, 0.09);
      for (final seite in const [-1, 1]) {
        for (final (dx, hoch, tief) in const [(0.26, 0.3, 0.12), (0.36, 0.42, 0.4), (0.36, 0.62, 0.78), (0.26, 0.74, 0.94)]) {
          z.linie([0.5 + seite * 0.12, 0.52, 0.5 + seite * dx, hoch, 0.5 + seite * (dx + 0.1), tief]);
        }
      }
    case 21:
      z.kreis(0.5, 0.5, 0.18);
      for (var i = 0; i < 8; i++) {
        final w = i * math.pi / 4, a = Offset.fromDirection(w, 0.25), m = Offset.fromDirection(w + 0.38, 0.35), e = Offset.fromDirection(w + 0.1, 0.46);
        z.weg(Path()..moveTo(0.5 + a.dx, 0.5 + a.dy)..quadraticBezierTo(0.5 + m.dx, 0.5 + m.dy, 0.5 + e.dx, 0.5 + e.dy));
      }
    case 22:
      z
        ..weg(Path()..moveTo(0.06, 0.5)..arcToPoint(const Offset(0.94, 0.5), radius: const Radius.circular(0.44))..quadraticBezierTo(0.83, 0.4, 0.72, 0.5)..quadraticBezierTo(0.61, 0.4, 0.5, 0.5)..quadraticBezierTo(0.39, 0.4, 0.28, 0.5)..quadraticBezierTo(0.17, 0.4, 0.06, 0.5))
        ..linie([0.5, 0.5, 0.5, 0.86])
        ..bogen(0.42, 0.86, 0.08, 0, math.pi)
        ..linie([0.5, 0.06, 0.5, 0.0]);
    default:
      z
        ..weg(Path()..moveTo(0.06, 0.5)..arcToPoint(const Offset(0.94, 0.5), radius: const Radius.circular(0.44))..close())
        ..weg(Path()..moveTo(0.38, 0.5)..quadraticBezierTo(0.42, 0.74, 0.34, 0.92)..lineTo(0.66, 0.92)..quadraticBezierTo(0.58, 0.74, 0.62, 0.5))
        ..kreis(0.34, 0.3, 0.06)
        ..kreis(0.6, 0.22, 0.07)
        ..kreis(0.76, 0.38, 0.045);
  }
  c.restore();
}

class _Stift {
  _Stift(this.c, Color farbe)
    : _strich = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.062
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = farbe,
      _flaeche = Paint()..color = farbe;
  final Canvas c;
  final Paint _strich, _flaeche;

  void spiegle() => c
    ..translate(1, 0)
    ..scale(-1, 1);
  void weg(Path p) => c.drawPath(p, _strich);
  void voll(Path p) => c.drawPath(p, _flaeche);
  void kreis(double x, double y, double r) => c.drawCircle(Offset(x, y), r, _strich);
  void punkt(double x, double y, double r) => c.drawCircle(Offset(x, y), r, _flaeche);
  void bogen(double x, double y, double r, double von, double weit) => c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r), von, weit, false, _strich);
  void linie(List<double> p) {
    final w = Path()..moveTo(p[0], p[1]);
    for (var i = 2; i < p.length; i += 2) {
      w.lineTo(p[i], p[i + 1]);
    }
    weg(w);
  }

  void welle(double x, double y, double h) => weg(Path()..moveTo(x, y)..quadraticBezierTo(x + 0.07, y - h * 0.7, x, y - h * 1.3)..quadraticBezierTo(x - 0.07, y - h * 2, x, y - h * 2.7));
  void stern(double x, double y, double r) => voll(sternform(Offset(x, y), r));
}

Path sternform(Offset o, double r, {double innen = 0.42, int zacken = 5}) {
  final p = Path();
  for (var i = 0; i < zacken * 2; i++) {
    final q = o + Offset.fromDirection(-math.pi / 2 + i * math.pi / zacken, i.isEven ? r : r * innen);
    i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
  }
  return p..close();
}
