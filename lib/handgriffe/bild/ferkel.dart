import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'stift.dart';

const _rosa = Color(0xFFE9A79A);

/// Ein kleines Schwein von oben, die Nase nach rechts. Etwa so groß wie die Schildkröte. [phase] sind Schritte, [kopf] ist die
/// Neugier: bei eins streckt es die Nase vor.
void maleFerkel(Stift s, {double phase = 0, double kopf = 1}) {
  final a = math.sin(phase * math.pi * 2), wackelt = 0.07 * a, nah = 2.3 + 0.75 * kopf;
  // Vier kleine Hufe, immer zwei über Kreuz.
  for (final (x, y, v) in [(1.7, -1.35, a), (-2.0, -1.4, -a), (1.7, 1.35, -a), (-2.0, 1.4, a)]) {
    final m = Offset(x + v * 0.75, y);
    s
      ..koerper(ovalPfad(m, 1.5, 0.95), ton(_rosa, -0.1), h: 0.3, kante: 0.06)
      ..koerper(ovalPfad(m + const Offset(0.62, 0), 0.62, 0.8), const Color(0xFF6E4A40), h: 0.1, kante: 0.04)
      ..strich(m + const Offset(0.5, 0), m + const Offset(0.95, 0), const Color(0xFF3A2420), 0.1);
  }
  // Das Schwänzchen, geringelt, und beim Laufen zittert es.
  final sw = Path()..moveTo(-3.3, 0);
  for (var i = 1; i <= 14; i++) {
    final u = i / 14;
    sw.lineTo(-3.3 - u * 1.25 + 0.34 * math.sin(u * 11), 0.44 * math.cos(u * 11 + 0.2) * u + wackelt * 3 * u);
  }
  s.linie(sw, ton(_rosa, -0.18), 0.42);
  s.linie(sw, ton(_rosa, 0.12), 0.22);
  // Der Rumpf ist rund, weil Kaspar gut für ihn sorgt.
  final rumpf = Path()
    ..moveTo(3, 0)
    ..cubicTo(3, -1.7, 1.4, -2.15, -0.3, -2.2)
    ..cubicTo(-2.4, -2.2, -3.5, -1.3, -3.5, 0)
    ..cubicTo(-3.5, 1.3, -2.4, 2.2, -0.3, 2.2)
    ..cubicTo(1.4, 2.15, 3, 1.7, 3, 0)
    ..close();
  s.koerper(rumpf, _rosa, h: 1.1, glanz: 0.24, tief: 0.3, kante: 0.1);
  s.c
    ..save()
    ..clipPath(rumpf);
  // Ein Fleck in Form einer Kohle, und lauter feine Borsten.
  s
    ..koerper(s.klecks(const Offset(-1.7, -0.9), 1.25, 0.95, unruhe: 0.2), const Color(0xFF6B5048), h: 0, kante: 0, glanz: 0.1, tief: 0.1)
    ..koerper(s.klecks(const Offset(0.9, 1.5), 0.7, 0.6, unruhe: 0.24), const Color(0xFF6B5048), h: 0, kante: 0, glanz: 0.1, tief: 0.1);
  for (var i = 0; i < 46; i++) {
    final x = s.z.zwischen(-3.2, 2.6), y = s.z.zwischen(-1.9, 1.9);
    s.strich(Offset(x, y), Offset(x - 0.42, y + 0.05 * y), const Color(0x55FFF0E6), 0.07);
  }
  s.linie(Path()..moveTo(-3.2, 0)..quadraticBezierTo(0, 0.2, 2.6, 0), const Color(0x33FFFFFF), 0.5);
  s.c.restore();
  // Der Kopf geht beim Laufen ein bisschen hin und her.
  s.c
    ..save()
    ..translate(nah, 0)
    ..rotate(-wackelt * 1.4);
  s.koerper(Path()..moveTo(-1.5, -1.15)..cubicTo(-0.2, -1.6, 1, -1.05, 1.7, -0.62)..lineTo(1.7, 0.62)..cubicTo(1, 1.05, -0.2, 1.6, -1.5, 1.15)..quadraticBezierTo(-2, 0, -1.5, -1.15)..close(), ton(_rosa, 0.05), h: 0.5, glanz: 0.22, kante: 0.08);
  s
    ..koerper(eckPfad(const Offset(1.75, 0), 0.62, 1.42, 0.3), const Color(0xFFD98A80), h: 0.35, kante: 0.08)
    ..kreis(const Offset(1.86, -0.3), 0.15, const Color(0xFF6E3A34))
    ..kreis(const Offset(1.86, 0.3), 0.15, const Color(0xFF6E3A34));
  for (final y in const [-1.0, 1.0]) {
    final klapp = 0.12 * a * y;
    s
      ..kreis(Offset(0.55, y * 0.72), 0.2, const Color(0xFF1A1210))
      ..kreis(Offset(0.62, y * 0.72 - 0.07), 0.07, const Color(0xDDFFFFFF))
      ..koerper(Path()..moveTo(-1.1, y * 0.5)..quadraticBezierTo(-0.6, y * (1.75 + klapp), 0.35, y * (1.72 + klapp))..quadraticBezierTo(0.2, y * 0.9, -0.3, y * 0.42)..close(), ton(_rosa, -0.12), h: 0.4, kante: 0.08);
  }
  s.c.restore();
}

/// Eine Praline, die ein bisschen umgekippt ist, auf ihrem Papierchen.
void maleSchiefePraline(Stift s) {
  final z = s.z, w = z.zwischen(-0.5, 0.5);
  s.c
    ..save()
    ..rotate(w);
  final p = Path();
  for (var i = 0; i <= 28; i++) {
    final d = Offset.fromDirection(i * math.pi / 14, i.isEven ? 2.5 : 2.05);
    i == 0 ? p.moveTo(d.dx, d.dy) : p.lineTo(d.dx, d.dy);
  }
  s
    ..koerper(p, const Color(0xFFEBD9B4), h: 0.25, kante: 0.08)
    ..koerper(Path()..moveTo(-1.7, 0.5)..cubicTo(-1.9, -1.2, -0.6, -1.9, 0.6, -1.7)..cubicTo(2, -1.4, 1.9, 0.2, 1.5, 1.1)..cubicTo(0.8, 1.9, -1.4, 1.7, -1.7, 0.5)..close(), const Color(0xFF55301C), h: 0.7, glanz: 0.4)
    ..linie(Path()..moveTo(-1, 0.5)..quadraticBezierTo(-0.7, -0.9, -0.1, -0.2)..quadraticBezierTo(0.4, 0.5, 0.7, -0.5)..quadraticBezierTo(0.9, -1, 1.2, -0.5), const Color(0xFFF1DFC0), 0.3);
  s.c.restore();
}

/// Das Kissen am Ziel: rot, mit Quasten, und in der Mitte eine Kuhle.
void maleKissen(Stift s) {
  const rot = Color(0xFF9E3A38);
  final p = Path()
    ..moveTo(-4, -3.7)
    ..quadraticBezierTo(0, -3.1, 4, -3.7)
    ..quadraticBezierTo(3.3, 0, 4, 3.7)
    ..quadraticBezierTo(0, 3.1, -4, 3.7)
    ..quadraticBezierTo(-3.3, 0, -4, -3.7)
    ..close();
  for (final o in const [Offset(-4.1, -3.8), Offset(4.1, -3.8), Offset(4.1, 3.8), Offset(-4.1, 3.8)]) {
    for (var i = -1; i < 2; i++) {
      s.strich(o, o + Offset.fromDirection(o.direction + i * 0.32, 1.1), const Color(0xFFD9B45C), 0.28);
    }
    s.metall(kreisPfad(o, 0.42), const Color(0xFFD9B45C), h: 0.2);
  }
  s
    ..koerper(p, rot, h: 1, glanz: 0.26, tief: 0.3)
    ..linie(p, const Color(0x99E8C27A), 0.22);
  s.hauch(const Offset(0, 0.2), 2.6, const Color(0x55200808));
  for (final (x, y) in const [(-2.2, -2.0), (2.2, -2.0), (2.2, 2.0), (-2.2, 2.0)]) {
    s.linie(Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: 0.55)), const Color(0x66E8C27A), 0.14);
  }
}

/// Der Boden vom Kesselhaus: große Steinplatten, warm vom Feuer an einer Seite.
void maleKesselboden(Canvas c, Rect r, double k, int samen) {
  final s = Stift(c, samen), z = s.z;
  c.drawRect(r, Paint()..color = const Color(0xFF1E1916));
  final u = k * 0.92;
  var y = r.top - u * 0.3;
  var i = 0;
  while (y < r.bottom) {
    var x = r.left - (i.isEven ? 0 : u * 0.7);
    while (x < r.right) {
      final b = u * z.zwischen(1.25, 1.6);
      final p = eckPfad(Offset(x + b / 2, y + u / 2), b - 2, u - 2, u * 0.05), f = misch(const Color(0xFF5A5048), const Color(0xFF6E6257), z.naechste());
      c.drawPath(p, Paint()..color = f);
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(x, y), Offset(x + b, y + u), const [Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x33000000)], const [0, 0.4, 1]));
      for (var n = 0; n < 7; n++) {
        c.drawCircle(Offset(x + z.zwischen(0.1, 0.9) * b, y + z.zwischen(0.1, 0.9) * u), u * z.zwischen(0.008, 0.02), Paint()..color = const Color(0x44201812));
      }
      x += b;
    }
    y += u;
    i++;
  }
}

/// Ein Haufen Kohlen, durch den man nicht hindurchsieht.
void maleKohlen(Stift s) {
  final z = s.z;
  s.hauch(Offset.zero, 5, const Color(0x88000000));
  for (var i = 0; i < 17; i++) {
    final d = Offset.fromDirection(i * 2.4, 3.7 * math.sqrt(1 - i / 17)), g = 1.15 + z.zwischen(0, 0.55);
    s.koerper(s.klecks(d, g, g * 0.86, ecken: 7, unruhe: 0.22, eckig: true), ton(const Color(0xFF2B2828), z.zwischen(-0.1, 0.14)), h: 0.45, glanz: 0.42, tief: 0.4);
  }
}

/// Heiße Asche: Hier tritt niemand hinein, der barfuß ist.
void maleGlut(Stift s) {
  final z = s.z;
  s
    ..koerper(s.klecks(Offset.zero, 4.3, 3.8, unruhe: 0.12), const Color(0xFF4A423C), h: 0.2, glanz: 0.08)
    ..hauch(Offset.zero, 4.4, const Color(0x99FF7A2A));
  for (var i = 0; i < 26; i++) {
    final o = Offset.fromDirection(z.zwischen(0, 6.3), 3.5 * math.sqrt(z.naechste()));
    s.koerper(s.klecks(o, z.zwischen(0.3, 0.7), z.zwischen(0.25, 0.55), ecken: 6, eckig: true), i % 3 == 0 ? const Color(0xFFFFB04A) : (i.isEven ? const Color(0xFFD9551E) : const Color(0xFF5E544C)), h: 0.1, kante: 0.04);
  }
}

/// Ein Stapel Bretter von oben.
void maleBretterstapel(Stift s) {
  for (var i = 0; i < 4; i++) {
    final y = -3.4 + i * 2.25;
    s.koerper(gedreht(eckPfad(Offset.zero, 9.4, 2.05, 0.15), s.z.zwischen(-0.05, 0.05), Offset(s.z.zwischen(-0.25, 0.25), y)), misch(const Color(0xFF8A6844), const Color(0xFFA6825A), s.z.naechste()), h: 0.7);
    for (final x in const [-4.0, 4.0]) {
      s.kreis(Offset(x, y), 0.2, const Color(0xAA2A1C10));
    }
  }
}

/// Eine Schüssel Kartoffeln. Gegen Kartoffeln kommt keine Praline an.
void maleKartoffelschuessel(Stift s) {
  s
    ..koerper(kreisPfad(Offset.zero, 4.1), const Color(0xFFDAD3C2), h: 0.8, glanz: 0.3)
    ..linie(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 3.8)), const Color(0xFF3F6E9A), 0.3)
    ..koerper(kreisPfad(Offset.zero, 3.4), const Color(0xFFB9B09C), h: 0, tief: 0.3);
  for (final (x, y, w) in const [(-1.5, -1.1, 0.3), (1.2, -1.5, -0.4), (0.1, 0.4, 0.9), (-1.6, 1.3, -0.7), (1.8, 1.0, 0.5)]) {
    s.koerper(gedreht(ovalPfad(Offset.zero, 2.5, 1.9), w, Offset(x, y)), const Color(0xFFD9B26A), h: 0.5, glanz: 0.24);
    s
      ..kreis(Offset(x + 0.4, y - 0.2), 0.12, const Color(0x99785020))
      ..kreis(Offset(x - 0.5, y + 0.3), 0.1, const Color(0x99785020));
  }
}
