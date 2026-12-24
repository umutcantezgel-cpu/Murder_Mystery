import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart';
import '../../stil/stil.dart' show MSchriftFamilie;
import 'stift.dart';

/// Laternen aus Pappe und Transparentpapier, jedes Jahr von jemand anderem gebastelt. Gemalt wird um die Mitte, neunundzwanzig
/// breit und neununddreißig hoch, oben der Draht.
abstract final class Reihenlaternen {
  static final _figuren = FigurePainter();
  static const _pappe = Color(0xFF2A211C), _mitte = Offset(0, 3.5);

  static void male(Canvas c, String motiv, int i) {
    final s = Stift(c, 20 + i);
    const o = -11.5, u = 18.5;
    // Haken, Draht und die beiden Ösen.
    s
      ..linie(Path()..moveTo(0, -19.6)..quadraticBezierTo(1.4, -18.8, 0.4, -17.8)..quadraticBezierTo(-0.6, -17.2, 0, -16.4), const Color(0xFFC8CCD0), 0.34)
      ..linie(Path()..moveTo(-9.4, o)..quadraticBezierTo(-5, -16.2, 0, -16.4)..quadraticBezierTo(5, -16.2, 9.4, o), const Color(0xFFB8BCC0), 0.3);
    // Leicht bauchig, wie Papier zwischen zwei Ringen eben steht.
    final leib = Path()
      ..moveTo(-11, o)
      ..quadraticBezierTo(-13, 3.5, -11, u)
      ..lineTo(11, u)
      ..quadraticBezierTo(13, 3.5, 11, o)
      ..close();
    s.schatten(leib, h: 0.8);
    final grund = const [Color(0xFF3E86B8), Color(0xFFE59A3C), Color(0xFF6FA858), Color(0xFFD8604A), Color(0xFF4A5AA8), Color(0xFF8A5AA0), Color(0xFFE8B848), Color(0xFF2F8F8A)][i % 8];
    c
      ..drawPath(leib, Paint()..shader = ui.Gradient.radial(_mitte + const Offset(0, 4), 19, [misch(grund, const Color(0xFFFFF2C0), 0.62), grund, ton(grund, -0.3)], const [0, 0.62, 1]))
      ..save()
      ..clipPath(leib);
    // Gerissenes Papier, übereinandergeklebt: Wo es doppelt liegt, ist es dunkler.
    for (var k = 0; k < 9; k++) {
      final p = s.klecks(Offset(s.z.zwischen(-12, 12), s.z.zwischen(-10, 18)), s.z.zwischen(3, 7), s.z.zwischen(3, 6), eckig: true);
      c.drawPath(p, Paint()..color = (k.isEven ? ton(grund, 0.3) : ton(grund, -0.2)).withValues(alpha: 0.28));
    }
    switch (motiv) {
      case 'zahn':
        _zahn(s);
      case 'schuhe':
        _schuhe(s);
      case 'dreirad':
        _dreirad(c, s);
      case 'luecke':
        _luecke(s);
      case 'buch':
        _buch(c, s);
      case 'radio':
        _radio(s);
      case 'mathe':
        _mathe(c, s);
      case 'muetze':
        _muetze(s);
    }
    // Das Licht dahinter.
    c
      ..drawCircle(_mitte + const Offset(0, 5), 14, Paint()
        ..blendMode = BlendMode.softLight
        ..shader = ui.Gradient.radial(_mitte + const Offset(0, 5), 14, const [Color(0xCCFFE9A8), Color(0x00FFE9A8)]))
      ..restore();
    // Die Stege und die Ringe aus schwarzer Pappe.
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(11 * x, o)..quadraticBezierTo(13 * x, 3.5, 11 * x, u), _pappe, 1.1);
    }
    for (final y in const [o, u]) {
      s.koerper(eckPfad(Offset(0, y), 23.6, 2.3, 0.7), _pappe, h: 0.4);
      for (var x = -10.0; x <= 10; x += 2.5) {
        s.kreis(Offset(x, y), 0.36, Color.lerp(grund, const Color(0xFFFFF0B8), 0.6)!);
      }
    }
    // Kleine Fransen unten.
    for (var x = -10.4; x <= 10.4; x += 1.3) {
      s.strich(Offset(x, u + 1.1), Offset(x + s.z.zwischen(-0.3, 0.3), u + s.z.zwischen(1.8, 2.3)), ton(grund, 0.1), 0.5);
    }
  }

  /// Ein Stück Transparentpapier mit einer Kante aus schwarzer Pappe.
  static void _scheibe(Stift s, Path p, Color f, {double kante = 0.5}) {
    final b = p.getBounds();
    s.c.drawPath(p, Paint()..shader = ui.Gradient.radial(b.center, math.max(0.1, b.longestSide * 0.6), [misch(f, const Color(0xFFFFFBE8), 0.45), f]));
    if (kante > 0) s.linie(p, _pappe, kante);
  }

  static void _strahlen(Stift s, Offset m, double a, double b, int n, Color f) {
    for (var k = 0; k < n; k++) {
      final w = k / n * 2 * math.pi + 0.2, d = Offset(math.cos(w), math.sin(w));
      s.strich(m + d * a, m + d * b, f, 0.7);
    }
  }

  static void _zahn(Stift s) {
    _strahlen(s, const Offset(0, 2.6), 9, 11.4, 14, const Color(0xFFFFE08A));
    _scheibe(
      s,
      Path()
        ..moveTo(-6.4, -1)
        ..cubicTo(-7.4, -6.6, -2.4, -7, 0, -4.8)
        ..cubicTo(2.4, -7, 7.4, -6.6, 6.4, -1)
        ..cubicTo(6, 2, 5.4, 5, 4.4, 9.4)
        ..cubicTo(3.8, 11.6, 2.2, 11, 1.9, 9)
        ..cubicTo(1.5, 5.6, -1.5, 5.6, -1.9, 9)
        ..cubicTo(-2.2, 11, -3.8, 11.6, -4.4, 9.4)
        ..cubicTo(-5.4, 5, -6, 2, -6.4, -1)
        ..close(),
      const Color(0xFFFDF6E4),
      kante: 0.6,
    );
    // Er lächelt, und eine Krone hat er auch.
    s
      ..kreis(const Offset(-2.2, -0.6), 0.6, _pappe)
      ..kreis(const Offset(2.2, -0.6), 0.6, _pappe)
      ..linie(Path()..moveTo(-2.2, 1.6)..quadraticBezierTo(0, 3.6, 2.2, 1.6), _pappe, 0.5)
      ..kreis(const Offset(-3.6, 1), 0.8, const Color(0x88F08A7A))
      ..kreis(const Offset(3.6, 1), 0.8, const Color(0x88F08A7A));
    _scheibe(s, vieleck(const [Offset(-3.4, -6), Offset(-3.8, -9.6), Offset(-1.8, -7.9), Offset(0, -10), Offset(1.8, -7.9), Offset(3.8, -9.6), Offset(3.4, -6)]), const Color(0xFFF6C23A), kante: 0.45);
  }

  static void _schuhe(Stift s) {
    void schuh(Offset o, double x, Color f) {
      Offset q(double a, double b) => o + Offset(a * x, b);
      final p = Path()
        ..moveTo(q(-4, -4).dx, q(-4, -4).dy)
        ..lineTo(q(-0.6, -4).dx, q(-0.6, -4).dy)
        ..quadraticBezierTo(q(-0.2, -1.4).dx, q(-0.2, -1.4).dy, q(2.4, -1.4).dx, q(2.4, -1.4).dy)
        ..quadraticBezierTo(q(5.4, -1).dx, q(5.4, -1).dy, q(5, 2).dx, q(5, 2).dy)
        ..lineTo(q(-4.4, 2).dx, q(-4.4, 2).dy)
        ..close();
      _scheibe(s, p, f);
      _scheibe(s, eckPfad(q(0.3, 2.4), 9.8, 1.2, 0.5), const Color(0xFFFDF0D0), kante: 0.36);
      s
        ..linie(Path()..moveTo(q(-0.6, -3).dx, q(-0.6, -3).dy)..lineTo(q(1.6, -2).dx, q(1.6, -2).dy), const Color(0xFFFFFFFF), 0.44)
        ..linie(ovalPfad(q(0.6, -3.7), 1.8, 1.1), const Color(0xFFFFFFFF), 0.36)
        ..linie(ovalPfad(q(2.4, -3.3), 1.6, 1), const Color(0xFFFFFFFF), 0.36)
        ..kreis(q(3.4, 0.3), 0.6, const Color(0xFFFFFFFF));
    }

    // Winzig, darum viel Platz ringsum. Der zweite zeigt in die falsche Richtung.
    schuh(const Offset(-4.6, 5.4), 0.86, const Color(0xFF4F8FD0));
    schuh(const Offset(5, 5.4), -0.86, const Color(0xFF4F8FD0));
    s.linie(Path()..moveTo(-10, 8.4)..lineTo(10, 8.4), _pappe, 0.4);
    for (final (o, r) in const [(Offset(-6, -4.4), 0.9), (Offset(0, -6.4), 1.2), (Offset(6.4, -4), 0.9), (Offset(-3, 13), 0.8), (Offset(5, 13.4), 1.0)]) {
      final p = Path();
      for (var k = 0; k < 10; k++) {
        final w = k * math.pi / 5 - math.pi / 2, q = o + Offset(math.cos(w), math.sin(w)) * (k.isEven ? r * 1.4 : r * 0.6);
        k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      _scheibe(s, p..close(), const Color(0xFFFFE27A), kante: 0.2);
    }
  }

  static void _dreirad(Canvas c, Stift s) {
    _scheibe(s, vieleck(const [Offset(-13, 11.4), Offset(13, 10.4), Offset(13, 19), Offset(-13, 19)]), const Color(0xFF9A7A4A), kante: 0.4);
    // Die Mutter, mit beiden Armen voraus.
    c
      ..save()
      ..translate(-6.4, 12.2)
      ..rotate(0.16)
      ..scale(0.27);
    _figuren.standing(c, Offset.zero, FigureLook.fromLook(const LookDef(coat: '#c8503e', hair: '#8a4a22', hat: 'bun', gender: 'w')), facing: 0.1, walk: 1.57, moveAmt: 1, ruhe: 0, shadow: false);
    c.restore();
    for (final y in const [1.4, 4.4, 7.4]) {
      s.strich(Offset(-12, y), Offset(-9.6 - y * 0.1, y), const Color(0xCCFFFFFF), 0.4);
    }
    // Das Dreirad fährt fast schon aus dem Bild.
    void rad(Offset o, double r) {
      _scheibe(s, kreisPfad(o, r), const Color(0xFFFFE9B8), kante: 0.7);
      for (var k = 0; k < 4; k++) {
        final d = Offset(math.cos(k * math.pi / 4), math.sin(k * math.pi / 4)) * r;
        s.strich(o - d, o + d, _pappe, 0.2);
      }
      s.kreis(o, 0.5, const Color(0xFFE05A34));
    }

    s
      ..linie(Path()..moveTo(2.4, 9.4)..lineTo(7, 5.4)..lineTo(8.6, 8.6), const Color(0xFFE05A34), 1)
      ..linie(Path()..moveTo(8.6, 8.6)..lineTo(6.6, 2.4), const Color(0xFFE05A34), 0.8)
      ..linie(Path()..moveTo(5, 2.8)..lineTo(8, 1.8), _pappe, 0.8);
    _scheibe(s, ovalPfad(const Offset(3, 5.2), 3.4, 1.4), const Color(0xFF3A6AB0), kante: 0.36);
    s.linie(Path()..moveTo(3, 5.8)..lineTo(3.4, 8.6), _pappe, 0.6);
    rad(const Offset(9, 9), 2.5);
    rad(const Offset(2.4, 10.2), 1.6);
    _scheibe(s, kreisPfad(const Offset(7.4, -6), 2.2), const Color(0xFFFFD84A), kante: 0.3);
  }

  static void _luecke(Stift s) {
    // Ein Mund, größer als das Kind darum herum.
    final mund = Path()
      ..moveTo(-10, -4)
      ..quadraticBezierTo(-4, -6.4, 2.6, -4.6)
      ..quadraticBezierTo(1.6, 5.4, -4.6, 5.4)
      ..quadraticBezierTo(-9.8, 4.6, -10, -4)
      ..close();
    _scheibe(s, mund, const Color(0xFF7A2A3A), kante: 0);
    s.c
      ..save()
      ..clipPath(mund);
    _scheibe(s, ovalPfad(const Offset(-3.6, 5), 7.4, 4.6), const Color(0xFFF08A8A), kante: 0);
    // Oben fünf Zähne, einer fehlt.
    for (final (x, b) in const [(-9.4, 2.2), (-7.0, 2.4), (-0.9, 2.4), (1.6, 2.2)]) {
      _scheibe(s, eckPfad(Offset(x + 0.3, -3.6), b, 4.2, 0.7), const Color(0xFFFFFBEE), kante: 0.26);
    }
    s.c.restore();
    s
      ..linie(mund, const Color(0xFFE8685A), 1.5)
      ..linie(mund, _pappe, 0.3)
      ..linie(Path()..moveTo(-4.7, -8.4)..quadraticBezierTo(-3.7, -7.4, -2.7, -8.4), _pappe, 0.5);
    // Die Schultüte, fast so groß wie das ganze Kind.
    _scheibe(s, vieleck(const [Offset(3.2, -4), Offset(11.4, -2.4), Offset(5, 16.6)]), const Color(0xFF3F7AC0));
    for (final (a, b) in const [(Offset(3.7, 1.4), Offset(9.9, 2.4)), (Offset(4.1, 6.4), Offset(8.3, 7)), (Offset(4.5, 11), Offset(6.9, 11.4))]) {
      s.strich(a, b, const Color(0xFFFFE27A), 0.9);
    }
    _scheibe(s, vieleck(const [Offset(3.2, -4), Offset(3.4, -8.6), Offset(5.4, -6.4), Offset(7.6, -9.4), Offset(9.2, -6), Offset(11.8, -7), Offset(11.4, -2.4)]), const Color(0xFFF6A0B8), kante: 0.4);
    s.linie(Path()..moveTo(3.2, -4)..lineTo(11.4, -2.4), const Color(0xFFE05A34), 0.9);
  }

  static void _buch(Canvas c, Stift s) {
    // Nacht im Zimmer, ein Zelt aus Bettdecke, und darin ist es hell.
    c.drawRect(const Rect.fromLTRB(-14, -12, 14, 20), Paint()..color = const Color(0x881A2050));
    for (final o in const [Offset(-8, -8), Offset(6.6, -8.6), Offset(9, -4), Offset(-10, -2.6)]) {
      s.kreis(o, 0.4, const Color(0xFFFFF0B0));
    }
    final decke = Path()
      ..moveTo(-12, 16)
      ..cubicTo(-10.4, 4, -6, -4.6, 0, -5)
      ..cubicTo(6, -4.6, 10.4, 4, 12, 16)
      ..close();
    _scheibe(s, decke, const Color(0xFFC85A4A), kante: 0.5);
    c
      ..save()
      ..clipPath(decke);
    for (var x = -14.0; x < 14; x += 4) {
      for (var y = -6.0; y < 18; y += 4) {
        if (((x + y) / 4).round().isEven) c.drawRect(Rect.fromLTWH(x, y, 4, 4), Paint()..color = const Color(0x44FFE0A0));
      }
    }
    c.restore();
    final innen = Path()
      ..moveTo(-7.6, 16)
      ..cubicTo(-6.8, 7, -3.6, 0.6, 0, 0.4)
      ..cubicTo(3.6, 0.6, 6.8, 7, 7.6, 16)
      ..close();
    _scheibe(s, innen, const Color(0xFFFFDE84), kante: 0.4);
    // Der Kegel der Lampe trifft genau die Seite.
    c.drawPath(vieleck(const [Offset(4.6, 4.8), Offset(-4.8, 9), Offset(3.6, 13)]), Paint()..color = const Color(0x99FFFFF0));
    _scheibe(s, vieleck(const [Offset(-0.4, 10.4), Offset(-5.4, 9), Offset(-5.4, 13.4), Offset(-0.4, 14.8)]), const Color(0xFFFFFBEE), kante: 0.34);
    _scheibe(s, vieleck(const [Offset(-0.4, 10.4), Offset(4.4, 9), Offset(4.4, 13.4), Offset(-0.4, 14.8)]), const Color(0xFFFFFBEE), kante: 0.34);
    for (var k = 0; k < 4; k++) {
      s
        ..strich(Offset(-4.7, 10 + k * 0.9), Offset(-1.2, 11 + k * 0.9), const Color(0x99402A1A), 0.2)
        ..strich(Offset(0.5, 11 + k * 0.9), Offset(3.8, 10 + k * 0.9), const Color(0x99402A1A), 0.2);
    }
    final lampe = gedreht(eckPfad(Offset.zero, 4.4, 1.5, 0.4), -0.62, const Offset(5.4, 4.2));
    _scheibe(s, lampe, const Color(0xFF4A8AC8), kante: 0.3);
    _scheibe(s, gedreht(eckPfad(Offset.zero, 1.2, 2.3, 0.3), -0.62, const Offset(3.6, 5.5)), const Color(0xFFD8DCE0), kante: 0.3);
  }

  static void _radio(Stift s) {
    _scheibe(s, vieleck(const [Offset(-13, 13), Offset(13, 13), Offset(13, 19), Offset(-13, 19)]), const Color(0xFFA8743E), kante: 0.4);
    _scheibe(s, eckPfad(const Offset(0, 8.4), 17, 9.6, 2), const Color(0xFFC8703A), kante: 0.6);
    _scheibe(s, eckPfad(const Offset(-3.4, 8.4), 7.6, 6.8, 1), const Color(0xFFF2D6A0), kante: 0.34);
    for (var y = 5.8; y < 11.6; y += 1.1) {
      s.strich(Offset(-6.6, y), Offset(-0.2, y), const Color(0xAA6A3A1A), 0.32);
    }
    _scheibe(s, eckPfad(const Offset(4.6, 6.4), 6, 2.6, 0.5), const Color(0xFFFFF0B0), kante: 0.3);
    s.strich(const Offset(5.4, 5.3), const Offset(5.4, 7.5), const Color(0xFFE04A2A), 0.36);
    for (final x in const [2.9, 6.3]) {
      _scheibe(s, kreisPfad(Offset(x, 10.6), 1.25), const Color(0xFFFFE27A), kante: 0.34);
    }
    // Die Eule sitzt darauf, als hätte sie es bezahlt.
    const g = Color(0xFF9A6A3E);
    final leib = Path()
      ..moveTo(-4.4, 3.4)
      ..cubicTo(-6, -2, -5.2, -7.6, -4.4, -9.6)
      ..lineTo(-2, -8)
      ..quadraticBezierTo(0, -8.7, 2, -8)
      ..lineTo(4.4, -9.6)
      ..cubicTo(5.2, -7.6, 6, -2, 4.4, 3.4)
      ..close();
    _scheibe(s, leib, g, kante: 0.5);
    _scheibe(s, ovalPfad(const Offset(0, 0.4), 5.4, 5.6), const Color(0xFFF2D6A0), kante: 0);
    for (final (x, y) in const [(-1.4, -0.8), (0.0, -0.8), (1.4, -0.8), (-0.7, 0.4), (0.7, 0.4), (0.0, 1.6)]) {
      s.linie(Path()..moveTo(x - 0.45, y)..quadraticBezierTo(x, y + 0.7, x + 0.45, y), const Color(0xFF7A4A22), 0.24);
    }
    for (final x in const [-1.9, 1.9]) {
      _scheibe(s, kreisPfad(Offset(x, -4.9), 1.75), const Color(0xFFFFF6D8), kante: 0.4);
      s
        ..kreis(Offset(x, -4.9), 0.86, _pappe)
        ..kreis(Offset(x - 0.25, -5.2), 0.26, const Color(0xFFFFFFFF))
        ..strich(Offset(x * 0.7 - 0.4, 3.5), Offset(x * 0.7 - 0.4, 4.4), const Color(0xFFF0A030), 0.5)
        ..strich(Offset(x * 0.7 + 0.4, 3.5), Offset(x * 0.7 + 0.4, 4.4), const Color(0xFFF0A030), 0.5);
    }
    _scheibe(s, vieleck(const [Offset(-0.7, -3.9), Offset(0.7, -3.9), Offset(0, -2.5)]), const Color(0xFFF0A030), kante: 0.24);
    // Und Musik kommt auch heraus.
    for (final o in const [Offset(8.6, -1), Offset(-9, 0.6)]) {
      s
        ..kreis(o, 0.8, _pappe)
        ..strich(o + const Offset(0.7, 0), o + const Offset(0.7, -3.4), _pappe, 0.34)
        ..linie(Path()..moveTo(o.dx + 0.7, o.dy - 3.4)..quadraticBezierTo(o.dx + 2.2, o.dy - 3, o.dx + 1.9, o.dy - 1.6), _pappe, 0.34);
    }
  }

  static void _mathe(Canvas c, Stift s) {
    c
      ..save()
      ..translate(0, 3.4)
      ..rotate(-0.05);
    const r = Rect.fromLTRB(-8.6, -11, 8.6, 11.4);
    _scheibe(s, Path()..addRect(r), const Color(0xFFFFFBEE), kante: 0.4);
    for (var x = r.left + 1.2; x < r.right; x += 1.2) {
      s.strich(Offset(x, r.top), Offset(x, r.bottom), const Color(0x553F7AC0), 0.1);
    }
    for (var y = r.top + 1.2; y < r.bottom; y += 1.2) {
      s.strich(Offset(r.left, y), Offset(r.right, y), const Color(0x553F7AC0), 0.1);
    }
    void wort(String t, Offset o, double h, Color f) {
      final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: h, height: 1, color: f)), textDirection: TextDirection.ltr)..layout();
      p
        ..paint(c, o)
        ..dispose();
    }

    for (final (k, t) in const ['7 · 8 = 56', '12 · 5 = 60', '96 : 4 = 24', '9 · 9 = 81'].indexed) {
      wort(t, Offset(-7.4, -9.4 + k * 3), 2.7, const Color(0xFF2A4A8A));
      s.linie(Path()..moveTo(4.8, -7.6 + k * 3)..lineTo(5.4, -6.8 + k * 3)..lineTo(6.8, -8.8 + k * 3), const Color(0xFF3A8A4A), 0.3);
    }
    // Die Eins ist so groß, wie sie sich angefühlt hat.
    wort('1', const Offset(-5.8, 2.4), 8, const Color(0xFFE05A34));
    s
      ..linie(ovalPfad(const Offset(-3.9, 6.4), 6.6, 7.4), const Color(0xFFE05A34), 0.36)
      ..linie(ovalPfad(const Offset(4, 6.4), 6.6, 6.2), const Color(0xCC9A5A22), 0.7)
      ..linie(ovalPfad(const Offset(4.1, 6.5), 5.8, 5.5), const Color(0x669A5A22), 0.4);
    c.drawPath(ovalPfad(const Offset(4, 6.4), 6.4, 6), Paint()..color = const Color(0x33B06A2A));
    s
      ..kreis(const Offset(0.6, 9.8), 0.5, const Color(0x999A5A22))
      ..kreis(const Offset(7.4, 2.4), 0.34, const Color(0x999A5A22));
    c.restore();
  }

  static void _muetze(Stift s) {
    // Eine Dienstmütze, zu groß für jeden, der sie noch erben könnte.
    const blau = Color(0xFF2F5590);
    _scheibe(
      s,
      Path()
        ..moveTo(-7.6, -1.6)
        ..cubicTo(-10.4, -4.4, -8, -8.6, 0, -8.6)
        ..cubicTo(8, -8.6, 10.4, -4.4, 7.6, -1.6)
        ..close(),
      blau,
    );
    _scheibe(s, Path()..addRect(const Rect.fromLTRB(-7, -2, 7, 0.8)), const Color(0xFFE0A62E), kante: 0.4);
    _scheibe(s, Path()..moveTo(-7.2, 0.8)..lineTo(7.2, 0.8)..quadraticBezierTo(5.4, 4, 0, 4)..quadraticBezierTo(-5.4, 4, -7.2, 0.8)..close(), const Color(0xFF3A3A44), kante: 0.4);
    _scheibe(s, kreisPfad(const Offset(0, -4.6), 1.5), const Color(0xFFFFE27A), kante: 0.3);
    // Zwei Enden, eins grob und hell, eins glatt und blau, und dazwischen der Knoten, der hält.
    void seil(Path p, Color f, Color ader) {
      s
        ..linie(p, _pappe, 2.3)
        ..linie(p, f, 1.7);
      for (final m in p.computeMetrics()) {
        for (var d = 0.4; d < m.length; d += 0.9) {
          final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx) * 0.7;
          s.strich(t.position - n, t.position + n + t.vector * 0.5, ader, 0.24);
        }
      }
    }

    const hell = Color(0xFFE8C27A), glatt = Color(0xFF6AB0D0);
    seil(Path()..moveTo(-12.6, 9)..cubicTo(-8, 7.6, -5, 12.6, -1, 11.6)..cubicTo(2.6, 10.6, 2.2, 7.8, -0.4, 8.2), hell, const Color(0xAA8A5A22));
    seil(Path()..moveTo(12.6, 12.4)..cubicTo(8, 14.4, 4.4, 8.6, 0.6, 9.4)..cubicTo(-2.8, 10.4, -2.4, 13.6, 0.4, 13.2), glatt, const Color(0xAA2A5A7A));
    seil(Path()..moveTo(-3.6, 11.6)..cubicTo(-2.2, 12.4, -1.4, 11.9, -0.4, 11.4), hell, const Color(0xAA8A5A22));
    for (final (o, w, f) in const [(Offset(-0.4, 8.2), 2.8, hell), (Offset(0.4, 13.2), 0.0, glatt)]) {
      for (final d in const [-0.5, 0.0, 0.5]) {
        s.strich(o, o + Offset(math.cos(w + d), math.sin(w + d)) * 1.5, f, 0.4);
      }
    }
  }
}
