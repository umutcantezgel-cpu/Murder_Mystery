import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'fingerbild.dart';
import 'geraet.dart' show maleBlech, maleHolz, maleSchraube;
import 'stift.dart';

/// Fünfmal derselbe Daumen, und jedes Mal ist weniger Öl daran.
abstract final class Reihendaumen {
  static const _oel = {'tank': 1.0, 'mast': 0.62, 'tonne': 0.42, 'wecker': 0.24, 'teeglas': 0.13};
  static Iterable<String> get motive => _oel.keys;

  /// Eine Karte um ihre Mitte, 31.6 mal 33.6: dunkle Pappe, darauf das Ding aus der Nähe.
  static void male(Canvas c, String motiv, int i) {
    final s = Stift(c, 340 + i);
    s.papier(s.blatt(31, 33, wellig: 0.08), const Color(0xFFD8C39A), h: 0.8, fasern: 50);
    const feld = Rect.fromLTRB(-14, -14, 14, 15);
    final f = Path()..addRRect(RRect.fromRectAndRadius(feld, const Radius.circular(0.6)));
    c
      ..save()
      ..clipPath(f);
    switch (motiv) {
      case 'tank':
        _tank(c, s);
      case 'mast':
        _mast(c, s);
      case 'tonne':
        _tonne(c, s);
      case 'wecker':
        _wecker(c, s);
      default:
        _teeglas(c, s);
    }
    c.restore();
    s
      ..linie(f, const Color(0x66402810), 0.25)
      // Aufgehängt an einem Nagel.
      ..kreis(const Offset(0, -15.4), 0.7, const Color(0x88201008))
      ..metall(kreisPfad(const Offset(0, -15.6), 0.62), const Color(0xFFB9BEC4), h: 0.5);
  }

  /// Der Daumen. Je mehr Öl, desto weniger sieht man die Rillen.
  static void _daumen(Canvas c, Stift s, String motiv, Offset o, double gross, double w, {Color farbe = const Color(0xFF0B0A0A)}) {
    final d = _oel[motiv]!;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(gross);
    final kuppe = ovalPfad(Offset.zero, 1.86, 2.5);
    c.drawPath(kuppe, Paint()
      ..color = farbe.withValues(alpha: d * d * 0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.05));
    Fingerbild.male(c, _rillen, farbe.withValues(alpha: math.min(1, d + 0.04)), zeilen: 220);
    if (d == 1) {
      // Noch nass.
      c.drawPath(
        Path()..moveTo(-0.52, -0.5)..quadraticBezierTo(-0.5, -0.98, 0, -1.08),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.11
          ..color = const Color(0xCCFFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.03),
      );
      c.drawPath(Path()..moveTo(0.06, 1.1)..quadraticBezierTo(0.2, 1.4, 0.18, 1.62)..cubicTo(0.06, 1.8, 0.14, 1.96, 0.25, 1.96)..cubicTo(0.36, 1.96, 0.42, 1.8, 0.31, 1.62)..quadraticBezierTo(0.3, 1.4, 0.44, 1.02), Paint()..color = farbe);
    }
    c.restore();
  }

  static final _rillen = Fingerbild(7719, muster: Fingermuster.values.first).linien(zeilen: 220);

  static void _tank(Canvas c, Stift s) {
    maleBlech(s, Path()..addRect(const Rect.fromLTRB(-15, -15, 15, 16)), const Color(0xFF55613F), h: 0);
    for (final o in const [Offset(-11.6, -11.6), Offset(11.6, -11.6), Offset(-11.6, 12.6), Offset(11.6, 12.6)]) {
      maleSchraube(s, o, 0.9);
    }
    // Der Deckel mit seinen Griffmulden und der Kette, die ihn nicht weglässt.
    final p = Path();
    for (var i = 0; i < 48; i++) {
      final w = i / 48 * math.pi * 2, r = i % 8 < 5 ? 11.2 : 10.2, o = Offset(math.cos(w), math.sin(w)) * r + const Offset(0, 0.6);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    s
      ..metall(p..close(), const Color(0xFFA9ADB0), h: 1.2)
      ..metall(kreisPfad(const Offset(0, 0.6), 8.6), const Color(0xFFC3C6C6), h: 0.2)
      ..linie(kreisPfad(const Offset(0, 0.6), 7.9), const Color(0x44000000), 0.2);
    for (var i = 0; i < 6; i++) {
      s.linie(ovalPfad(Offset(10.4 + i * 0.7, 9.4 + i * 1.1), 1.5, 0.9), const Color(0xFFD6D8D8), 0.32);
    }
    // Es ist nicht der erste Tropfen auf diesem Deckel.
    for (final (x, y, r) in const [(-5.6, 5.4, 0.7), (5.8, -4.6, 0.5), (-9.4, 9.6, 1.1), (7.6, 12.0, 0.8)]) {
      c.drawPath(s.klecks(Offset(x, y), r, r * 0.8), Paint()..color = const Color(0xDD14110E));
    }
    _daumen(c, s, 'tank', const Offset(0.4, 0), 4.6, -0.35);
  }

  static void _mast(Canvas c, Stift s) {
    c.drawRect(const Rect.fromLTRB(-15, -15, 15, 16), Paint()..shader = ui.Gradient.linear(const Offset(0, -15), const Offset(0, 16), const [Color(0xFF6E86A0), Color(0xFFD9B98C)]));
    s.hauch(const Offset(-15, 14), 16, const Color(0x66F0D0A0));
    final mast = Path()..addRect(const Rect.fromLTRB(-8.6, -16, 8.6, 17));
    s.metall(mast, const Color(0xFFB9B28E), h: 1.6);
    s.linie(Path()..addRect(const Rect.fromLTRB(-8.6, -16, 8.6, 17)), const Color(0xFF6A6448), 0.3);
    // Schelle mit der Schraube, die schon fest war.
    s
      ..metall(eckPfad(const Offset(0, 10.6), 19.4, 4, 0.5), const Color(0xFF8D9295), h: 0.8)
      ..strich(const Offset(-9, 9.2), const Offset(9, 9.2), const Color(0x55FFFFFF), 0.2);
    maleSchraube(s, const Offset(0, 10.6), 1.5);
    // Lack, an drei Stellen abgeplatzt.
    for (final (x, y) in const [(-6.4, -11.0), (6.0, -4.6), (-5.8, 4.0)]) {
      c.drawPath(s.klecks(Offset(x, y), 0.9, 0.6), Paint()..color = const Color(0xAA7A4A2A));
    }
    _daumen(c, s, 'mast', const Offset(0.6, -3.4), 4.5, 0.28);
  }

  static void _tonne(Canvas c, Stift s) {
    c.drawRect(const Rect.fromLTRB(-15, -15, 15, 16), Paint()..color = const Color(0xFFC9A36C));
    s.koernung(Path()..addRect(const Rect.fromLTRB(-15, -15, 15, 16)), 260, const Color(0x55FFF0C8), const Color(0x44704018), r: 0.2);
    final deckel = kreisPfad(const Offset(0, 2), 15.4);
    maleHolz(s, deckel, const Color(0xFF9A7046), h: 1.4);
    for (final x in const [-9.2, -3.0, 3.2, 9.4]) {
      final h = math.sqrt(15.4 * 15.4 - x * x);
      s
        ..strich(Offset(x, 2 - h), Offset(x, 2 + h), const Color(0xAA3A2410), 0.36)
        ..strich(Offset(x + 0.3, 2 - h), Offset(x + 0.3, 2 + h), const Color(0x44FFE0B0), 0.16);
    }
    s.linie(deckel, const Color(0xFF4A3018), 0.4);
    // Der nasse Ring vom Teeglas, an einer Stelle offen.
    c.drawArc(Rect.fromCircle(center: const Offset(6.2, 7), radius: 5.2), 0.5, 5.5, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x77402008)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.16));
    c.drawArc(Rect.fromCircle(center: const Offset(6, 6.8), radius: 5.3), 3.4, 1.3, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.24
      ..color = const Color(0x99FFFFFF));
    _daumen(c, s, 'tonne', const Offset(-4.6, -3.2), 4.4, -0.15);
  }

  static void _wecker(Canvas c, Stift s) {
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-15, -15, 15, 16)), const Color(0xFF6E5236), h: 0);
    s
      ..hauch(const Offset(-10, -12), 18, const Color(0x33FFE0B0))
      // Hammer und Bügel zwischen den Glocken.
      ..metall(eckPfad(const Offset(0, -7), 1, 8, 0.3), const Color(0xFFB9BEC4), h: 0.5)
      ..metall(eckPfad(const Offset(0, -10.6), 3.4, 2, 0.8), const Color(0xFFB9BEC4), h: 0.5)
      ..koerper(kreisPfad(const Offset(0, 13), 13.6), const Color(0xFF3F7A7C), h: 1.4)
      ..koerper(kreisPfad(const Offset(0, 13), 11), const Color(0xFFF6EFDC), h: 0, glanz: 0.02, tief: 0.06);
    for (var i = -4; i <= 4; i++) {
      final w = i * math.pi / 6 - math.pi / 2, d = Offset(math.cos(w), math.sin(w));
      s.strich(const Offset(0, 13) + d * 9.4, const Offset(0, 13) + d * (i % 3 == 0 ? 7.4 : 8.4), const Color(0xFF2A2420), i % 3 == 0 ? 0.6 : 0.36);
    }
    s
      ..strich(const Offset(0, 13), const Offset(-4.6, 8), const Color(0xFF1C1814), 0.8)
      ..strich(const Offset(0, 13), const Offset(3, 4.6), const Color(0xFF1C1814), 0.5);
    // Er geht rückwärts.
    s
      ..linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, 13), radius: 5.4), -1.15, -0.9), const Color(0xFFC8483A), 0.4)
      ..linie(Path()..moveTo(-1.6, 6.6)..lineTo(-2.6, 8.3)..lineTo(-0.7, 8.6), const Color(0xFFC8483A), 0.4);
    for (final x in const [-1.0, 1.0]) {
      final o = Offset(x * 7.4, -5.6);
      s
        ..metall(eckPfad(o + Offset(-x * 2, 6.4), 1.2, 3, 0.3), const Color(0xFF9A8038), h: 0.3)
        ..metall(kreisPfad(o, 6.6), const Color(0xFFE2BC5C), h: 1)
        ..linie(kreisPfad(o, 5.8), const Color(0x55704A08), 0.2)
        ..metall(kreisPfad(o + Offset(x * 3.6, -3.6), 0.8), const Color(0xFFB9BEC4), h: 0.2);
    }
    _daumen(c, s, 'wecker', const Offset(-7.2, -5.2), 3.4, 0.4);
  }

  static void _teeglas(Canvas c, Stift s) {
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-15, -15, 15, 16)), const Color(0xFF8A5F38), h: 0);
    s.hauch(const Offset(6, 8), 16, const Color(0x55FFB84A));
    // Untertasse mit einem Stück Zucker.
    s
      ..koerper(ovalPfad(const Offset(0, 12.6), 24, 6), const Color(0xFFE9E4D8), h: 1)
      ..linie(ovalPfad(const Offset(0, 12.3), 19, 4.2), const Color(0x55B0302A), 0.35)
      ..koerper(gedreht(eckPfad(Offset.zero, 2.4, 1.8, 0.2), 0.3, const Offset(-9, 11.6)), const Color(0xFFFFFFFF), h: 0.3);
    // Der Löffel. Er ist dreißig Zentimeter lang und aus Stahl, und oben hat er ein Maul.
    c
      ..save()
      ..translate(3.6, -2)
      ..rotate(0.32);
    s.metall(eckPfad(const Offset(0, 2), 2, 22, 0.8), const Color(0xFFB4BAC0), h: 0.7);
    final maul = Path()
      ..moveTo(-1, -8.4)
      ..cubicTo(-4, -9.4, -4.2, -13, -2.2, -14.6)
      ..lineTo(-1.4, -11.6)
      ..lineTo(1.4, -11.6)
      ..lineTo(2.2, -14.6)
      ..cubicTo(4.2, -13, 4, -9.4, 1, -8.4)
      ..close();
    s
      ..metall(maul, const Color(0xFFB4BAC0), h: 0.7)
      ..strich(const Offset(-0.3, -7), const Offset(-0.3, 4), const Color(0x99FFFFFF), 0.2);
    c.restore();
    // Das Glas mit seiner Taille, zwei Drittel voll.
    Path glas(double ein) => Path()
      ..moveTo(-6.6 + ein, -6)
      ..cubicTo(-7 + ein, -1, -3.8 + ein, 1, -4.4 + ein, 4)
      ..cubicTo(-5 + ein, 7, -7 + ein, 8.4, -5 + ein, 11.6 - ein)
      ..lineTo(5 - ein, 11.6 - ein)
      ..cubicTo(7 - ein, 8.4, 5 - ein, 7, 4.4 - ein, 4)
      ..cubicTo(3.8 - ein, 1, 7 - ein, -1, 6.6 - ein, -6)
      ..close();
    c
      ..save()
      ..clipPath(glas(0.5));
    c.drawRect(const Rect.fromLTRB(-8, -2.6, 8, 12), Paint()..shader = ui.Gradient.linear(const Offset(-6, 0), const Offset(6, 8), const [Color(0xE8D9742A), Color(0xE8A03A14)]));
    s
      ..linie(ovalPfad(const Offset(0, -2.6), 13, 1.6), const Color(0xAAFFC27A), 0.3)
      ..strich(const Offset(1.6, -1), const Offset(-1.4, 8), const Color(0x55E6EAEE), 1.4);
    c.restore();
    s
      ..glas(glas(0), const Color(0xFFDDEFF5), h: 0, dichte: 0.16)
      ..linie(ovalPfad(const Offset(0, -6), 13.2, 1.9), const Color(0xCCFFFFFF), 0.3)
      ..linie(Path()..moveTo(-5.4, -4)..cubicTo(-5.4, 0, -3, 1.4, -3.3, 4), const Color(0xBBFFFFFF), 0.45);
    _daumen(c, s, 'teeglas', const Offset(0.4, 3.6), 3.2, -0.3, farbe: const Color(0xFF1A0E08));
  }

  // ------------------------------------------------------------------ Wo sie hängen

  /// Konrads Wand über der Werkbank: Alles hat seinen Platz, mit Bleistift umrandet.
  static void raum(Canvas c, Stift s, Rect r) {
    maleHolz(s, Path()..addRect(r), const Color(0xFFB08656), h: 0.1);
    for (var y = 0.0; y < r.height; y += 13) {
      s
        ..strich(Offset(0, y), Offset(r.width, y), const Color(0x77402810), 0.4)
        ..strich(Offset(0, y + 0.35), Offset(r.width, y + 0.35), const Color(0x44FFE6B8), 0.2);
    }
    s
      ..hauch(Offset(r.width * 0.5, r.height * 0.2), r.longestSide * 0.55, const Color(0x44FFE2A8))
      ..hauch(Offset(r.width, r.height), r.longestSide * 0.4, const Color(0x55180C04));
    const blei = Color(0x88443830);
    final hoch = r.height > r.width, y = r.height * (hoch ? 0.86 : 0.9);
    // Hammer, Zange, Feile hängen da. Vom Schraubenschlüssel gibt es nur den Umriss.
    void umriss(Path p) => s.linie(p, blei, 0.3);
    final hammer = [eckPfad(const Offset(0, 1.6), 1.5, 11, 0.4), eckPfad(const Offset(0, -4.6), 7, 2.6, 0.5)];
    c
      ..save()
      ..translate(r.width * 0.1, y)
      ..rotate(-0.1);
    for (final p in hammer) {
      umriss(p.shift(const Offset(0.4, 0.3)));
    }
    s
      ..koerper(hammer[0], const Color(0xFFC4884A), h: 0.6)
      ..metall(hammer[1], const Color(0xFF8D9295), h: 0.7);
    c
      ..restore()
      ..save()
      ..translate(r.width * 0.3, y)
      ..rotate(0.06);
    final feile = eckPfad(const Offset(0, -2.4), 1.8, 9, 0.3), heft = eckPfad(const Offset(0, 4), 2.2, 5, 1);
    umriss(feile.shift(const Offset(0.4, 0.3)));
    s
      ..metall(feile, const Color(0xFF9CA1A5), h: 0.5)
      ..koerper(heft, const Color(0xFFA8483A), h: 0.6);
    c
      ..restore()
      ..save()
      ..translate(r.width * (hoch ? 0.52 : 0.7), y)
      ..rotate(0.5);
    umriss(Path()
      ..moveTo(-1, 6)
      ..lineTo(-1, -3.4)
      ..cubicTo(-3.6, -4.2, -3.8, -7.4, -2, -8.8)
      ..lineTo(-1.3, -6.2)
      ..lineTo(1.3, -6.2)
      ..lineTo(2, -8.8)
      ..cubicTo(3.8, -7.4, 3.6, -4.2, 1, -3.4)
      ..lineTo(1, 6)
      ..close());
    c.restore();
  }
}
