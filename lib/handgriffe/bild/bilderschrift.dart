import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Ein Zeichen: eine vertiefte Fläche und feine Ritzen darin, beides in einem Feld von minus fünf bis fünf.
class Glyphe {
  const Glyphe(this.form, this.ritzen, this.farbe);

  final Path form, ritzen;

  /// Was an Farbe noch in der Vertiefung klebt.
  final Color farbe;
}

/// Eine Grabwand mit Bilderschrift. Das Licht streift darüber, darum hat jede Kante eine helle und eine dunkle Seite.
abstract final class Bilderschrift {
  static const stein = Color(0xFFC69A66);
  static const _rot = Color(0xFFA4583A), _blau = Color(0xFF4B7C8E), _gruen = Color(0xFF6C8A58), _gelb = Color(0xFFC08A35);

  static Path _p(void Function(Path p) f) {
    final p = Path();
    f(p);
    return p;
  }

  static Path _kreis(double x, double y, double r) => Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

  static Path _zacken(double y) {
    final o = <Offset>[for (var i = 0; i <= 12; i++) Offset(-4.8 + i * 0.8, y + (i.isEven ? 0.7 : -0.7)), for (var i = 12; i >= 0; i--) Offset(-4.8 + i * 0.8, y + (i.isEven ? 0.7 : -0.7) + 1.1)];
    return Path()..addPolygon(o, true);
  }

  /// Alle Zeichen, die es gibt, jedes nur einmal gebaut.
  static final arten = <String, Glyphe>{
    'zwiebel': Glyphe(
      _p((p) => p
        ..moveTo(0, 4.7)
        ..cubicTo(-5.2, 4.7, -5.4, 0.4, -0.8, -1.3)
        ..cubicTo(-1, -3, -2.2, -4.4, -4, -4.5)
        ..cubicTo(-2.4, -5.4, -0.8, -4.2, -0.3, -2.4)
        ..cubicTo(-0.4, -3.6, -0.2, -4.6, 0.3, -5.5)
        ..cubicTo(0.7, -4.6, 0.6, -3.4, 0.4, -2.4)
        ..cubicTo(1, -4.2, 2.6, -5, 4.1, -4.1)
        ..cubicTo(2.4, -4.1, 1.1, -3, 0.8, -1.3)
        ..cubicTo(5.4, 0.4, 5.2, 4.7, 0, 4.7)
        ..close()),
      _p((p) => p
        ..moveTo(-0.3, -0.9)
        ..cubicTo(-3.6, 0.8, -3.4, 3.2, -1.2, 4.3)
        ..moveTo(0, -0.9)
        ..lineTo(0, 4.3)
        ..moveTo(0.3, -0.9)
        ..cubicTo(3.6, 0.8, 3.4, 3.2, 1.2, 4.3)),
      _rot,
    ),
    'topf': Glyphe(
      _p((p) => p
        ..moveTo(-2.3, -4.5)
        ..lineTo(2.3, -4.5)
        ..lineTo(1.7, -3)
        ..cubicTo(4.7, -1.8, 4.5, 3.4, 1.7, 4.6)
        ..lineTo(-1.7, 4.6)
        ..cubicTo(-4.5, 3.4, -4.7, -1.8, -1.7, -3)
        ..close()),
      _p((p) => p
        ..moveTo(-3.2, -0.6)
        ..lineTo(3.2, -0.6)
        ..moveTo(-3.5, 0.8)
        ..lineTo(3.5, 0.8)),
      _gelb,
    ),
    'knospe': Glyphe(
      _p((p) => p
        ..moveTo(0, -4.9)
        ..cubicTo(3.6, -2.4, 3.2, 0.9, 0.6, 1.5)
        ..lineTo(0.6, 4.9)
        ..lineTo(-0.6, 4.9)
        ..lineTo(-0.6, 1.5)
        ..cubicTo(-3.2, 0.9, -3.6, -2.4, 0, -4.9)
        ..close()),
      _p((p) => p
        ..moveTo(0, -4.2)
        ..lineTo(0, 1.2)
        ..moveTo(-1.6, -1.8)
        ..quadraticBezierTo(-1.5, 0.4, -0.3, 1.2)
        ..moveTo(1.6, -1.8)
        ..quadraticBezierTo(1.5, 0.4, 0.3, 1.2)),
      _blau,
    ),
    'sonne': Glyphe(_kreis(0, 0, 3.9), _kreis(0, 0, 1.2), _rot),
    'auge': Glyphe(
      _p((p) => p
        ..moveTo(-4.8, -0.4)
        ..quadraticBezierTo(-0.4, -4, 4.8, -0.6)
        ..quadraticBezierTo(0, 2.6, -4.8, -0.4)
        ..close()),
      _p((p) => p
        ..addPath(_kreis(0, -0.7, 1.15), Offset.zero)
        ..moveTo(-4.6, -2.9)
        ..quadraticBezierTo(0, -5.8, 4.8, -2.8)
        ..moveTo(-1, 1.4)
        ..lineTo(-1.6, 4.6)
        ..moveTo(0.4, 1.4)
        ..cubicTo(1.2, 4, 4.6, 4.6, 4.4, 2.9)
        ..cubicTo(4.2, 2, 3, 2.2, 3.2, 3)),
      _blau,
    ),
    'schilf': Glyphe(
      _p((p) => p
        ..moveTo(0.7, 4.9)
        ..lineTo(-0.3, 4.9)
        ..lineTo(-0.3, 1.2)
        ..cubicTo(-3, -0.2, -2.4, -4, 0.6, -4.9)
        ..cubicTo(2.6, -3, 2.2, 0.2, 0.7, 1.2)
        ..close()),
      _p((p) => p
        ..moveTo(0.4, -4)
        ..lineTo(0.2, 1)
        ..moveTo(-1.6, -2.4)
        ..lineTo(0.2, -0.8)
        ..moveTo(1.8, -2.2)
        ..lineTo(0.3, -0.8)),
      _gruen,
    ),
    'welle': Glyphe(Path()..addPath(_zacken(-2.9), Offset.zero)..addPath(_zacken(-0.4), Offset.zero)..addPath(_zacken(2.1), Offset.zero), Path(), _blau),
    'mund': Glyphe(
      _p((p) => p
        ..moveTo(-4.8, 0)
        ..quadraticBezierTo(0, -3.8, 4.8, 0)
        ..quadraticBezierTo(0, 3.8, -4.8, 0)
        ..close()),
      _p((p) => p
        ..moveTo(-3.8, 0)
        ..quadraticBezierTo(0, 0.7, 3.8, 0)),
      _rot,
    ),
    'bein': Glyphe(
      _p((p) => p
        ..moveTo(-1.6, -4.8)
        ..lineTo(0.9, -4.8)
        ..lineTo(0.8, 2.7)
        ..lineTo(3.6, 3.3)
        ..quadraticBezierTo(4.6, 4.7, 3.2, 4.7)
        ..lineTo(-1.8, 4.7)
        ..close()),
      _p((p) => p
        ..moveTo(3, 3.4)
        ..lineTo(3, 4.4)
        ..moveTo(2.2, 3.2)
        ..lineTo(2.2, 4.4)),
      _rot,
    ),
    'arm': Glyphe(
      _p((p) => p
        ..moveTo(-4.8, 1)
        ..lineTo(-4.8, -0.8)
        ..lineTo(1.6, -0.8)
        ..quadraticBezierTo(2.4, -2.8, 3.4, -2.4)
        ..lineTo(3, -0.9)
        ..lineTo(4.8, -0.7)
        ..lineTo(4.8, 1)
        ..close()),
      _p((p) => p
        ..moveTo(3.2, -0.3)
        ..lineTo(4.7, -0.2)
        ..moveTo(3.2, 0.3)
        ..lineTo(4.7, 0.35)
        ..moveTo(-3.4, -0.7)
        ..lineTo(-3.4, 0.9)),
      _rot,
    ),
    'schlange': Glyphe(
      _p((p) => p
        ..moveTo(-4.9, 2)
        ..cubicTo(-3.2, 0.6, -1.9, 3.4, -0.2, 2)
        ..cubicTo(1.2, 0.8, 1.7, -1.4, 1.9, -3)
        ..lineTo(1.6, -4.8)
        ..lineTo(2.6, -3.7)
        ..lineTo(3.5, -4.7)
        ..lineTo(3.5, -3.3)
        ..lineTo(4.9, -2.5)
        ..lineTo(3.5, -1.8)
        ..cubicTo(3.3, 1, 2.3, 3.9, 0.2, 4.3)
        ..cubicTo(-1.8, 4.7, -3, 2.8, -4.9, 3.4)
        ..close()),
      _kreis(3, -2.7, 0.3),
      _gruen,
    ),
    'brot': Glyphe(
      _p((p) => p
        ..moveTo(-4.3, 2.8)
        ..cubicTo(-4.4, -4, 4.4, -4, 4.3, 2.8)
        ..close()),
      _p((p) => p
        ..moveTo(-2, 0.6)
        ..lineTo(-1.2, -1)
        ..moveTo(-0.4, 0.6)
        ..lineTo(0.4, -1)
        ..moveTo(1.2, 0.6)
        ..lineTo(2, -1)),
      _gelb,
    ),
    'korb': Glyphe(
      _p((p) => p
        ..moveTo(-4.8, -1.8)
        ..lineTo(4.8, -1.8)
        ..cubicTo(4.2, 3.8, -4.2, 3.8, -4.8, -1.8)
        ..close()),
      _p((p) => p
        ..moveTo(-3.8, -0.4)
        ..lineTo(3.8, -0.4)
        ..moveTo(-2.4, -1.6)
        ..lineTo(-1.4, 2)
        ..moveTo(0, -1.6)
        ..lineTo(0, 2.3)
        ..moveTo(2.4, -1.6)
        ..lineTo(1.4, 2)),
      _gruen,
    ),
    'tuer': Glyphe(
      _p((p) => p
        ..moveTo(-4.3, 3.9)
        ..lineTo(-4.3, -3.7)
        ..lineTo(4.3, -3.7)
        ..lineTo(4.3, 3.9)
        ..lineTo(1.2, 3.9)
        ..lineTo(1.2, 2.5)
        ..lineTo(2.9, 2.5)
        ..lineTo(2.9, -2.3)
        ..lineTo(-2.9, -2.3)
        ..lineTo(-2.9, 3.9)
        ..close()),
      Path(),
      _blau,
    ),
    'schleife': Glyphe(
      _p((p) => p
        ..moveTo(0, -4.9)
        ..cubicTo(3.8, -4.9, 2.6, -1.2, 0.8, -0.4)
        ..lineTo(4.2, -0.8)
        ..lineTo(4.2, 0.9)
        ..lineTo(0.7, 0.6)
        ..lineTo(1.2, 4.9)
        ..lineTo(-1.2, 4.9)
        ..lineTo(-0.7, 0.6)
        ..lineTo(-4.2, 0.9)
        ..lineTo(-4.2, -0.8)
        ..lineTo(-0.8, -0.4)
        ..cubicTo(-2.6, -1.2, -3.8, -4.9, 0, -4.9)
        ..close()),
      Path()..addOval(Rect.fromCenter(center: const Offset(0, -2.9), width: 1.7, height: 2.2)),
      _gelb,
    ),
    'feder': Glyphe(
      _p((p) => p
        ..moveTo(-0.9, 4.9)
        ..lineTo(-1.8, -2)
        ..cubicTo(-1.8, -5.2, 2.2, -5.6, 2.9, -3.1)
        ..cubicTo(3.1, -1.7, 1.7, -1.4, 1.3, -2.2)
        ..cubicTo(1.3, 1, 0.8, 3, 0.3, 4.9)
        ..close()),
      _p((p) => p
        ..moveTo(-0.3, 4)
        ..lineTo(-0.3, -3)
        ..moveTo(-1.4, -1)
        ..lineTo(-0.4, -0.2)
        ..moveTo(-1.2, 0.8)
        ..lineTo(-0.4, 1.5)
        ..moveTo(1, -0.8)
        ..lineTo(-0.2, 0.2)),
      _gruen,
    ),
    'kaefer': Glyphe(
      _p((p) => p
        ..addOval(Rect.fromCenter(center: const Offset(0, 1), width: 5.4, height: 7))
        ..addOval(Rect.fromCenter(center: const Offset(0, -3.4), width: 3, height: 2.4))),
      _p((p) => p
        ..moveTo(0, -1.2)
        ..lineTo(0, 4.2)
        ..moveTo(-2.4, -0.6)
        ..quadraticBezierTo(0, 0.4, 2.4, -0.6)
        ..moveTo(-2.7, 0)
        ..lineTo(-4.6, -2)
        ..moveTo(2.7, 0)
        ..lineTo(4.6, -2)
        ..moveTo(-2.7, 1.6)
        ..lineTo(-4.8, 1.6)
        ..moveTo(2.7, 1.6)
        ..lineTo(4.8, 1.6)
        ..moveTo(-2.4, 3)
        ..lineTo(-4.4, 4.6)
        ..moveTo(2.4, 3)
        ..lineTo(4.4, 4.6)),
      _blau,
    ),
    'vogel': Glyphe(
      _p((p) => p
        ..moveTo(-4.8, -2.6)
        ..lineTo(-3.2, -3.4)
        ..cubicTo(-2.6, -5.2, 0.2, -5, 0.1, -2.8)
        ..cubicTo(0.6, -1.8, 2.8, -0.8, 4.9, 2.6)
        ..lineTo(3, 2.2)
        ..cubicTo(1.8, 2.9, 0.8, 2.9, 0.2, 2.7)
        ..lineTo(0.2, 4.1)
        ..lineTo(1.2, 4.8)
        ..lineTo(-2, 4.8)
        ..lineTo(-0.7, 4.1)
        ..lineTo(-0.7, 2.6)
        ..cubicTo(-3, 1.8, -3.2, -0.8, -2.4, -2.2)
        ..close()),
      _p((p) => p
        ..addPath(_kreis(-1.4, -3.3, 0.4), Offset.zero)
        ..moveTo(-1.2, -0.9)
        ..quadraticBezierTo(0.6, 0.2, 3.4, 2)
        ..moveTo(-1.4, 0.4)
        ..quadraticBezierTo(0, 1.4, 1.8, 1.9)),
      _gelb,
    ),
    'eule': Glyphe(
      _p((p) => p
        ..moveTo(-2.7, -4.9)
        ..quadraticBezierTo(0, -4, 2.7, -4.9)
        ..cubicTo(3.3, -3.4, 3, -2.2, 2.3, -1.5)
        ..cubicTo(3.8, 0.4, 3.6, 3, 4.4, 4.6)
        ..lineTo(1.4, 3.6)
        ..lineTo(1.4, 4.8)
        ..lineTo(-1.6, 4.8)
        ..cubicTo(-3, 3, -3.2, 0.4, -2.3, -1.5)
        ..cubicTo(-3, -2.2, -3.3, -3.4, -2.7, -4.9)
        ..close()),
      _p((p) => p
        ..addPath(_kreis(-1.1, -3, 0.75), Offset.zero)
        ..addPath(_kreis(1.1, -3, 0.75), Offset.zero)
        ..moveTo(-0.3, -2.4)
        ..lineTo(0, -1.7)
        ..lineTo(0.3, -2.4)
        ..moveTo(-1.2, 0)
        ..quadraticBezierTo(0.6, 1, 2.4, 3)
        ..moveTo(-1.4, 1.4)
        ..quadraticBezierTo(0, 2.2, 1.2, 3.4)),
      _rot,
    ),
  };

  /// Der Stein: Quader, Risse und zwischen den Reihen je eine geritzte Linie.
  static void wand(Canvas c, Size g, List<Rect> orte, double zelle) {
    final s = Stift(c, 41), z = MaterialZufall(41), alles = Offset.zero & g;
    c.drawRect(alles, Paint()..color = const Color(0xFF9F7748));
    final h = zelle * 2.35;
    for (var y = -h * 0.4, i = 0; y < g.height; y += h, i++) {
      for (var x = -zelle * z.zwischen(0.4, 2.4); x < g.width;) {
        final b = zelle * z.zwischen(2.8, 4.6);
        s.koerper(eckPfad(Offset(x + b / 2, y + h / 2), b - 0.24, h - 0.24, 0.5), misch(stein, const Color(0xFFB58856), z.naechste()), h: 0, glanz: 0.1, tief: 0.12, kante: 0.12);
        x += b;
      }
    }
    s.koernung(Path()..addRect(alles), 1500, const Color(0x40FFE9C4), const Color(0x4D6B4722), r: 0.12);
    for (var i = 0; i < 7; i++) {
      var o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height));
      final p = Path()..moveTo(o.dx, o.dy);
      for (var k = 0; k < 6; k++) {
        o += Offset(z.zwischen(-2, 2.6), z.zwischen(0.4, 3));
        p.lineTo(o.dx, o.dy);
      }
      s.linie(p, const Color(0x80553717), 0.16);
    }
    final linien = {for (final r in orte) r.top}.toList()..add(orte.last.bottom);
    for (final y in linien) {
      s
        ..strich(Offset(0, y), Offset(g.width, y), const Color(0x7A4D3113), 0.3)
        ..strich(Offset(0, y + 0.26), Offset(g.width, y + 0.26), const Color(0x59FFE6BC), 0.18);
    }
  }

  /// Ein Zeichen, wie es im Streiflicht aussieht. [zur] zeigt zur Lampe hin.
  static void zeichen(Canvas c, Glyphe g, Rect r, Offset zur) {
    final k = r.width / 13, d = zur / k;
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(k)
      ..save()
      ..clipPath(g.form)
      ..drawPath(g.form, Paint()..color = misch(const Color(0xFF9C7142), g.farbe, 0.42));
    // Drinnen: die Kante zur Lampe hin liegt im Schatten, die gegenüber fängt das Licht.
    final kante = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.3;
    c
      ..drawPath(g.form.shift(d * 0.5), kante..color = const Color(0xFFFFE3AE))
      ..drawPath(g.form.shift(d * -0.5), kante..color = const Color(0xFF3B220C))
      ..restore();
    final ritze = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c
      ..drawPath(g.ritzen.shift(d * -0.34), ritze..color = const Color(0xB3FFE3AE)..strokeWidth = 0.34)
      ..drawPath(g.ritzen, ritze..color = const Color(0xFF3B220C)..strokeWidth = 0.42)
      ..restore();
  }

  /// Staub auf einem Zeichen, [rest] eins bis null.
  static void staub(Canvas c, Rect r, double rest, int samen) {
    if (rest <= 0) return;
    final z = MaterialZufall(200 + samen);
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), b = r.width * z.zwischen(0.16, 0.3), weg = z.naechste(), hell = z.naechste();
      final a = ((rest - weg * 0.7) / 0.3).clamp(0.0, 1.0);
      if (a > 0) c.drawOval(Rect.fromCenter(center: o, width: b * 1.4, height: b), Paint()..color = misch(const Color(0xFFD9B27C), const Color(0xFFB88A55), hell).withValues(alpha: 0.95 * a));
    }
  }

  /// Ein Kringel aus Kreide, der gerade gezogen wird.
  static void kreide(Canvas c, Rect r, double t, int samen) {
    final z = MaterialZufall(300 + samen), n = (44 * t.clamp(0, 1)).round();
    final p = Path();
    for (var i = 0; i <= n; i++) {
      final w = -1.9 + i / 40 * math.pi * 2, q = r.center + Offset(math.cos(w), math.sin(w)) * (r.width * (0.49 + 0.02 * z.naechste() + i * 0.0006));
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    final f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c
      ..drawPath(p, f..color = const Color(0x66FFFFFF)..strokeWidth = r.width * 0.075)
      ..drawPath(p, f..color = const Color(0xE6FFFDF4)..strokeWidth = r.width * 0.036);
  }

  /// Dunkel, wo die Lampe nicht hinreicht.
  static void dunkel(Canvas c, Size g, Offset lampe, double zelle, double flackern, {double hell = 0}) {
    final weit = zelle * (1.75 + 9 * hell), r = weit * (1.55 + 0.03 * flackern), alles = Offset.zero & g;
    c
      ..drawRect(alles, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0x4DFFB658), Color(0x00FFB658)]).createShader(Rect.fromCircle(center: lampe, radius: zelle * 1.9)))
      ..drawRect(alles, Paint()..shader = const RadialGradient(colors: [Color(0x00100804), Color(0x1A100804), Color(0xA6100804), Color(0xF20C0603)], stops: [0, 0.42, 0.72, 1]).createShader(Rect.fromCircle(center: lampe, radius: r)));
  }

  /// Die Sturmlaterne, [o] ist ihre Flamme.
  static void laterne(Canvas c, Offset o, double m, double flackern) {
    final s = Stift(c, 42);
    s.hauch(o, 7 * m, const Color(0x80FFC46B));
    s
      ..linie(Path()..addArc(Rect.fromCenter(center: o + Offset(0, -3 * m), width: 6.4 * m, height: 8 * m), math.pi, math.pi), const Color(0xFF2E2A26), 0.4 * m)
      ..koerper(vieleck([o + Offset(-1.7, -3.4) * m, o + Offset(1.7, -3.4) * m, o + Offset(2.5, -2) * m, o + Offset(-2.5, -2) * m]), const Color(0xFF7E2F26), h: 0.4 * m, glanz: 0.35)
      ..glas(eckPfad(o + Offset(0, 0.4 * m), 4.4 * m, 5 * m, 1.6 * m), const Color(0xFFFFE9B8), h: 0.3 * m, dichte: 0.34);
    final f = 1 + 0.1 * flackern;
    c
      ..drawPath(
        Path()
          ..moveTo(o.dx, o.dy - 1.6 * m * f)
          ..quadraticBezierTo(o.dx + 1.3 * m, o.dy + 0.4 * m, o.dx, o.dy + 1.6 * m)
          ..quadraticBezierTo(o.dx - 1.3 * m, o.dy + 0.4 * m, o.dx, o.dy - 1.6 * m * f)
          ..close(),
        Paint()..color = const Color(0xFFFFC24F),
      )
      ..drawOval(Rect.fromCenter(center: o + Offset(0, 0.7 * m), width: 0.9 * m, height: 1.5 * m), Paint()..color = const Color(0xFFFFF6DC));
    s.koerper(eckPfad(o + Offset(0, 4 * m), 5.6 * m, 2.4 * m, 0.7 * m), const Color(0xFF7E2F26), h: 0.5 * m, glanz: 0.35);
  }
}
