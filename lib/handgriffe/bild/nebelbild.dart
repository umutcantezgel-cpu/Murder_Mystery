import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const _d = Color(0xFF22335C), _h = Color(0xFF4D6596), _warm = Color(0xFFFFD98A), _hell = Color(0xFFF4F8FF);

Paint _f(Color f) => Paint()..color = f;
Paint _z(Color f, double b) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = b
  ..color = f;

/// Ein Schattenbild im Nebel über dem See, das zu einem Lied gehört. Vierzig breit, vierundzwanzig hoch, die Mitte ist null.
void maleNebelbild(Canvas c, String lied, double t) {
  switch (lied) {
    case 'koenigskinder':
      _wasser(c, 6.6, t);
      for (final s in const [-1.0, 1.0]) {
        c
          ..save()
          ..translate(12.6 * s, 5.4)
          ..scale(s, 1);
        _huegel(c, const Rect.fromLTRB(-3.6, -0.6, 9, 8));
        _kind(c, const Offset(0, -0.4), 8.4, rock: s > 0);
        // Eine Krone, und jedes winkt dem anderen.
        c
          ..drawPath(Path()..addPolygon(const [Offset(-1.5, -8), Offset(-1.8, -10.4), Offset(-0.8, -9.2), Offset(0, -10.8), Offset(0.8, -9.2), Offset(1.8, -10.4), Offset(1.5, -8)], true), _f(const Color(0xFFD9A63E)))
          ..drawLine(const Offset(-0.8, -4.6), Offset(-4, -6.6 + 0.8 * math.sin(t * 4 + s)), _z(_d, 0.9))
          ..restore();
      }
    case 'uebernsee':
      final o = Offset(0, 0.5 * math.sin(t * 2));
      _wasser(c, 5.6, t);
      c
        ..save()
        ..translate(o.dx + 1.2 * math.sin(t * 1.1), o.dy + 4)
        ..rotate(0.03 * math.sin(t * 2 + 1));
      for (final (x, h) in const [(-6.0, 7.6), (-0.4, 8.4), (5.6, 7.0)]) {
        _kind(c, Offset(x, 1.6), h);
      }
      final r = math.sin(t * 2.4);
      for (final x in const [-3.0, 3.0]) {
        c.drawLine(Offset(x, -2), Offset(x - 3.4 + 3 * r, 6.4), _z(_d, 0.7));
      }
      c
        ..drawPath(Path()..moveTo(-12, -1.6)..quadraticBezierTo(-10, 4.6, -5, 4.6)..lineTo(6, 4.6)..quadraticBezierTo(11, 4.4, 13.4, -2.6)..quadraticBezierTo(0, 1.4, -12, -1.6)..close(), _f(_d))
        ..drawPath(Path()..moveTo(-10.6, 0.6)..quadraticBezierTo(0, 3, 12, 0), _z(_h, 0.5))
        ..restore();
    case 'sternlein':
      for (var i = 0; i < 26; i++) {
        final x = -18 + (i * 7.3) % 36, y = -10.5 + (i * 4.7) % 13, an = ((t * 5 - i) / 2).clamp(0.0, 1.0);
        if (an > 0) _stern(c, Offset(x, y), (0.7 + 0.5 * ((i * 5) % 3)) * an * (1 + 0.12 * math.sin(t * 3 + i)), i % 4 == 0 ? const Color(0xFFD9A63E) : _d);
      }
      _huegel(c, const Rect.fromLTRB(-20, 7, 20, 14));
      _kind(c, const Offset(-3.4, 8), 6.4);
      _kind(c, const Offset(2.4, 8), 5.2, rock: true);
      c
        ..drawLine(const Offset(-2.6, 4.4), const Offset(-0.6, 1.4), _z(_d, 0.8))
        ..drawLine(const Offset(3, 4.8), const Offset(4.6, 2.2), _z(_d, 0.7));
    case 'laterne':
      _huegel(c, const Rect.fromLTRB(-20, 7.6, 20, 14));
      for (final (i, x) in const [-10.0, -1.6, 7.0].indexed) {
        final s = 0.18 * math.sin(t * 2.6 + i), spitze = Offset(x + 5.4, -3.4 + 0.3 * math.sin(t * 5 + i));
        _kind(c, Offset(x, 8.6 - 0.4 * math.sin(t * 5 + i).abs()), 8 - 1.0 * i, rock: i == 1);
        c
          ..drawLine(Offset(x + 0.6, 4.6), spitze, _z(_d, 0.5))
          ..save()
          ..translate(spitze.dx, spitze.dy)
          ..rotate(s)
          ..drawCircle(const Offset(0, 3.4), 4.6, _f(_warm.withValues(alpha: 0.4)))
          ..drawLine(Offset.zero, const Offset(0, 1.4), _z(_d, 0.3))
          ..drawOval(Rect.fromCenter(center: const Offset(0, 3.4), width: 3.8, height: 4.2), _f(const [Color(0xFFF2A93C), Color(0xFFE88B4A), Color(0xFFF5C95A)][i]));
        for (final q in const [2.2, 3.4, 4.6]) {
          c.drawLine(Offset(-1.6, q), Offset(1.6, q), _z(const Color(0x66803A10), 0.25));
        }
        c.restore();
      }
    case 'gedanken':
      // Der Käfig steht offen, und alles fliegt davon.
      const k = Rect.fromLTRB(-15, -3.4, -5, 8);
      c.drawPath(Path()..moveTo(k.left, k.bottom)..lineTo(k.left, k.top)..quadraticBezierTo(k.center.dx, k.top - 7.4, k.right, k.top)..lineTo(k.right, k.bottom)..close(), _z(_d, 0.8));
      for (var i = 1; i < 5; i++) {
        c.drawLine(Offset(k.left + i * 2, k.bottom), Offset(k.left + i * 2, k.top - 2.6 + (i - 2.5).abs() * 0.5), _z(_d, 0.45));
      }
      c
        ..drawRect(Rect.fromLTRB(k.left - 0.6, k.bottom, k.right + 0.6, k.bottom + 1.4), _f(_d))
        ..drawRect(const Rect.fromLTRB(-7.2, 0, -4.4, 6), _f(const Color(0xFFC9D8F2)))
        ..drawPath(Path()..moveTo(-5, 0)..lineTo(-1.6, -1.4)..lineTo(-1.6, 5.6)..lineTo(-5, 6), _z(_d, 0.6));
      for (var i = 0; i < 5; i++) {
        final q = (t * 0.16 + i / 5) % 1;
        _vogel(c, Offset(-5 + 24 * q, 3 - 14 * q + 2.4 * math.sin(q * 9 + i)), 0.7 + 1.1 * q, t * 9 + i);
      }
    case 'haenschen':
      _huegel(c, const Rect.fromLTRB(-20, 4, 20, 15));
      c
        ..drawPath(Path()..moveTo(-12, 12)..cubicTo(-2, 8, 6, 9, 5, 5.6)..cubicTo(4, 3.4, 13, 3.6, 14, 1), _z(_hell, 1.5))
        ..drawPath(Path()..moveTo(8, 4)..lineTo(13, -3)..lineTo(16, 0.6)..lineTo(18, -1.4)..lineTo(20, 3), _f(_h));
      final x = -8 + 2.0 * ((t * 0.35) % 3);
      _kind(c, Offset(x, 9 - 0.4 * math.sin(t * 6).abs()), 8.4, schritt: math.sin(t * 6));
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, 1.6), width: 5, height: 1.1), _f(_d))
        ..drawRect(Rect.fromLTRB(x - 1.2, -0.4, x + 1.2, 1.6), _f(_d))
        ..drawLine(Offset(x + 1, 5), Offset(x + 3, 9.4), _z(_d, 0.5));
    case 'jakob':
      // Einer schläft, und die Glocke schwingt ganz umsonst.
      c
        ..drawRect(const Rect.fromLTRB(-15, 3, 7, 7.4), _f(_d))
        ..drawRect(const Rect.fromLTRB(-16.4, -2.4, -14.8, 9.6), _f(_d))
        ..drawRect(const Rect.fromLTRB(6.6, 1, 8, 9.6), _f(_d))
        ..drawOval(const Rect.fromLTRB(-14.4, -0.4, -7.6, 3.8), _f(_hell))
        ..drawCircle(const Offset(-9.8, 0.4), 2.1, _f(_h))
        ..drawPath(Path()..moveTo(-11.4, -0.8)..lineTo(-13.6, -4.4)..lineTo(-8.6, -1.4)..close(), _f(_d))
        ..drawPath(Path()..moveTo(-7.4, 3.6)..cubicTo(-6, -2.6 - 0.6 * math.sin(t * 1.6), 2, -2.6, 6.6, 3.6)..close(), _f(_h));
      for (var i = 0; i < 3; i++) {
        final q = (t * 0.3 + i / 3) % 1, o = Offset(-8 + 5 * q, -3 - 6 * q), g = 0.7 + 0.8 * q;
        c.drawPath(Path()..moveTo(o.dx - g, o.dy - g)..lineTo(o.dx + g, o.dy - g)..lineTo(o.dx - g, o.dy + g)..lineTo(o.dx + g, o.dy + g), _z(_d.withValues(alpha: 1 - q), 0.5));
      }
      c
        ..save()
        ..translate(13, -10.6)
        ..rotate(0.5 * math.sin(t * 3));
      _glocke(c);
      c.restore();
    case 'fuchs':
      _huegel(c, const Rect.fromLTRB(-20, 7, 20, 14));
      final lauf = math.sin(t * 9), y = -0.7 * lauf.abs();
      c
        ..save()
        ..translate(1.6 * math.sin(t * 1.4), 4.4 + y)
        ..drawPath(Path()..moveTo(-6, -0.4)..cubicTo(-11, -4.6, -16, -3, -17, 0.8)..cubicTo(-13, 2.4, -9, 1.6, -6, 1.4)..close(), _f(const Color(0xFFB8622E)))
        ..drawPath(Path()..moveTo(-15.2, -2)..quadraticBezierTo(-17.6, -0.6, -17, 0.8)..quadraticBezierTo(-15.6, 1.4, -14.4, 1.4)..quadraticBezierTo(-13.8, -0.4, -15.2, -2)..close(), _f(_hell))
        ..drawOval(const Rect.fromLTRB(-7.6, -2.6, 4.4, 2.6), _f(const Color(0xFFB8622E)))
        ..drawPath(Path()..moveTo(2, -1.4)..lineTo(4, -6.6)..lineTo(5.4, -4.2)..lineTo(7.4, -6)..lineTo(7.6, -2.6)..lineTo(11.4, -0.8)..lineTo(6, 1.4)..close(), _f(const Color(0xFFB8622E)))
        ..drawCircle(const Offset(6.6, -2.2), 0.35, _f(_d));
      for (final (i, x) in const [-6.0, -4.2, 1.6, 3.2].indexed) {
        c.drawLine(Offset(x, 1.6), Offset(x + 2.4 * lauf * (i.isEven ? 1 : -1), 5 - y), _z(const Color(0xFF7A3F20), 0.8));
      }
      // Die Gans hat es noch nicht gemerkt.
      c
        ..drawOval(const Rect.fromLTRB(8, -5.6, 15.4, -0.6), _f(_hell))
        ..drawPath(Path()..moveTo(13.4, -3.8)..quadraticBezierTo(17.4, -5, 15.8, -8.8), _z(_hell, 1.5))
        ..drawCircle(const Offset(15.8, -9), 1.2, _f(_hell))
        ..drawPath(Path()..moveTo(16.8, -9.4)..lineTo(19, -8.7)..lineTo(16.8, -8.2)..close(), _f(const Color(0xFFE8963A)))
        ..drawCircle(const Offset(16, -9.2), 0.25, _f(_d))
        ..restore();
    case 'kuckuck':
      for (final (x, h, b) in const [(-14.0, 17.0, 5.0), (-8.0, 13.0, 4.4), (14.0, 16.0, 5.0)]) {
        _tanne(c, Offset(x, 10), h, b, _h);
      }
      final nick = math.max(0, math.sin(t * 3.4)).toDouble();
      c
        ..drawLine(const Offset(-6, 4.6), const Offset(12, 3.2), _z(_d, 1.4))
        ..drawPath(Path()..moveTo(12, 3.2)..lineTo(20, 5)..lineTo(20, 12)..lineTo(15, 12)..close(), _f(_d))
        ..save()
        ..translate(2, 3)
        ..rotate(0.34 * nick)
        ..drawPath(Path()..moveTo(-2.4, -3)..quadraticBezierTo(-6, -1, -11, 3)..quadraticBezierTo(-5, 2.4, -1, 0)..close(), _f(_d))
        ..drawOval(const Rect.fromLTRB(-4, -6, 4.4, 0), _f(_d))
        ..drawCircle(const Offset(4, -6.4), 2.5, _f(_d))
        ..drawPath(Path()..moveTo(6, -7.4)..lineTo(9.6, -6.6 - 0.8 * nick)..lineTo(6.2, -6.4)..close(), _f(const Color(0xFFD9A63E)))
        ..drawPath(Path()..moveTo(6, -6.2)..lineTo(9, -5.2 + 1.2 * nick)..lineTo(5.8, -5.2)..close(), _f(const Color(0xFFD9A63E)))
        ..drawCircle(const Offset(4.8, -7), 0.4, _f(_hell))
        ..restore();
    case 'mond':
      final h = 7 - 9 * (1 - math.exp(-t * 0.5));
      c
        ..drawCircle(Offset(2, h), 8, _f(const Color(0x66FFE9B0)))
        ..drawCircle(Offset(2, h), 6.2, _f(const Color(0xFFFFE9B0)));
      for (final (x, y, r) in const [(0.0, -1.0, 1.1), (4.0, 1.4, 0.8), (1.6, 3.0, 0.6)]) {
        c.drawCircle(Offset(x, h + y), r, _f(const Color(0x33B08A40)));
      }
      for (var i = 0; i < 9; i++) {
        _tanne(c, Offset(-18 + i * 4.6, 12), 7 + (i * 3) % 5, 4.2, i.isEven ? _d : _h);
      }
      for (final (x, y) in const [(-10.0, 8.0), (6.0, 9.6)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x + 1.6 * math.sin(t * 0.7), y), width: 20, height: 1.8), _f(const Color(0x88F4F8FF)));
      }
    case 'tannenbaum':
      _huegel(c, const Rect.fromLTRB(-20, 8, 20, 14));
      _tanne(c, const Offset(0, 10), 20, 13, const Color(0xFF2E5C4A));
      for (final (x, y, b) in const [(-3.0, -4.0, 3.4), (3.6, -0.4, 3.6), (-4.6, 3.4, 4.0), (4.6, 6.6, 4.0)]) {
        c.drawPath(Path()..moveTo(x - b / 2, y)..quadraticBezierTo(x, y - 1.6, x + b / 2, y)..quadraticBezierTo(x, y + 0.6, x - b / 2, y)..close(), _f(_hell));
      }
      for (var i = 0; i < 18; i++) {
        final q = (t * 0.12 + i * 0.137) % 1;
        c.drawCircle(Offset(-18 + (i * 6.7) % 36 + math.sin(t + i), -12 + 22 * q), 0.4, _f(_hell));
      }
    case 'summ':
      for (final (x, h) in const [(-13.0, 8.0), (-7.0, 6.0), (11.0, 7.4)]) {
        c
          ..drawPath(Path()..moveTo(x, 11)..quadraticBezierTo(x + 1, 11 - h / 2, x, 11 - h), _z(_d, 0.6))
          ..drawCircle(Offset(x, 11 - h), 1.1, _f(const Color(0xFFD9A63E)));
        for (var i = 0; i < 6; i++) {
          c.drawCircle(Offset(x, 11 - h) + Offset.fromDirection(i * math.pi / 3, 1.9), 1, _f(_h));
        }
      }
      final w = t * 1.5, o = Offset(9 * math.sin(w), -3 + 4 * math.sin(2 * w));
      for (var i = 1; i < 16; i++) {
        final v = w - i * 0.12;
        c.drawCircle(Offset(9 * math.sin(v), -3 + 4 * math.sin(2 * v)), 0.24, _f(_d.withValues(alpha: 1 - i / 16)));
      }
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(math.cos(w) < 0 ? -1.3 : 1.3, 1.3);
      for (final s in const [-0.5, 0.4]) {
        c
          ..save()
          ..rotate(s + 0.3 * math.sin(t * 40))
          ..drawOval(const Rect.fromLTRB(-1.3, -5, 1.3, -0.6), _f(const Color(0xCCF4F8FF)))
          ..restore();
      }
      c
        ..drawOval(const Rect.fromLTRB(-3.2, -1.7, 3, 1.7), _f(const Color(0xFFEDB93C)))
        ..drawRect(const Rect.fromLTRB(-1.7, -1.6, -0.7, 1.6), _f(_d))
        ..drawRect(const Rect.fromLTRB(0.4, -1.6, 1.3, 1.6), _f(_d))
        ..drawCircle(const Offset(3.2, -0.2), 1.2, _f(_d))
        ..restore();
    case 'abend':
      // Eine Wiege, ein Mond, und darüber Rosen.
      c
        ..save()
        ..translate(0, 6)
        ..rotate(0.09 * math.sin(t * 1.5))
        ..drawPath(Path()..addArc(const Rect.fromLTRB(-10, -4, 10, 5), 0.3, math.pi - 0.6), _z(_d, 1))
        ..drawPath(Path()..moveTo(-9, -6)..lineTo(8, -5)..lineTo(6.6, 2.6)..lineTo(-7, 2.6)..close(), _f(_d))
        ..drawPath(Path()..moveTo(-9.6, -6)..quadraticBezierTo(-9, -13, -2, -11.6)..lineTo(-2.4, -5.4)..close(), _f(_h))
        ..drawCircle(const Offset(-3.6, -6.4), 1.8, _f(_hell))
        ..drawPath(Path()..moveTo(-2, -5.6)..quadraticBezierTo(3, -8, 8, -5)..lineTo(-2, -5)..close(), _f(_hell))
        ..restore()
        ..drawPath(Path()..addArc(const Rect.fromLTRB(9, -11.4, 17, -3.4), -1.2, 4.4)..quadraticBezierTo(9.8, -5, 14.4, -11.2)..close(), _f(const Color(0xFFFFE9B0)));
      for (var i = 0; i < 7; i++) {
        final o = Offset(-17 + i * 3.6, -9.4 + 1.6 * math.sin(i * 1.3 + t * 0.6));
        c
          ..drawCircle(o, 1.4, _f(const Color(0xFFC9788C)))
          ..drawArc(Rect.fromCircle(center: o, radius: 0.8), t * 0.2 + i, 4, false, _z(const Color(0xFF8E4A5E), 0.35));
      }
  }
}

void _wasser(Canvas c, double y, double t) {
  for (var i = 0; i < 3; i++) {
    final p = Path()..moveTo(-19, y + i * 2.2);
    for (var x = -19.0; x < 19; x += 3.8) {
      p.quadraticBezierTo(x + 1.9, y + i * 2.2 - 1.1 * math.sin(t * 2 + i + x), x + 3.8, y + i * 2.2);
    }
    c.drawPath(p, _z(i == 0 ? _d : _h, 0.7));
  }
}

void _huegel(Canvas c, Rect r) => c.drawPath(Path()..moveTo(r.left, r.bottom)..lineTo(r.left, r.top + 1)..quadraticBezierTo(r.center.dx, r.top - 1.6, r.right, r.top + 1)..lineTo(r.right, r.bottom)..close(), _f(_h));

/// Eine kleine Gestalt. [o] ist der Boden zwischen den Füßen.
void _kind(Canvas c, Offset o, double h, {bool rock = false, double schritt = 0}) {
  final r = h * 0.15, leib = Path()..moveTo(o.dx - h * 0.1, o.dy - h * 0.7)..lineTo(o.dx + h * 0.1, o.dy - h * 0.7);
  rock ? (leib..lineTo(o.dx + h * 0.24, o.dy - h * 0.16)..lineTo(o.dx - h * 0.24, o.dy - h * 0.16)) : (leib..lineTo(o.dx + h * 0.15, o.dy - h * 0.3)..lineTo(o.dx - h * 0.15, o.dy - h * 0.3));
  for (final s in const [-1.0, 1.0]) {
    c.drawLine(Offset(o.dx + s * h * 0.07, o.dy - h * 0.32), Offset(o.dx + s * h * (0.08 + 0.12 * schritt), o.dy), _z(_d, h * 0.1));
  }
  c
    ..drawPath(leib..close(), _f(_d))
    ..drawCircle(Offset(o.dx, o.dy - h * 0.84), r, _f(_d));
}

void _stern(Canvas c, Offset m, double r, Color f) => c.drawPath(Path()..addPolygon([for (var i = 0; i < 10; i++) m + Offset.fromDirection(i * math.pi / 5 - math.pi / 2, i.isEven ? r : r * 0.42)], true), _f(f));

void _vogel(Canvas c, Offset o, double g, double t) {
  final s = math.sin(t);
  c.drawPath(Path()..moveTo(o.dx - 2.4 * g, o.dy - 1.4 * g * s)..quadraticBezierTo(o.dx - 1 * g, o.dy - 0.8 * g, o.dx, o.dy)..quadraticBezierTo(o.dx + 1 * g, o.dy - 0.8 * g, o.dx + 2.4 * g, o.dy - 1.4 * g * s), _z(_d, 0.55 * g));
}

void _tanne(Canvas c, Offset fuss, double h, double b, Color f) {
  c.drawRect(Rect.fromCenter(center: fuss - const Offset(0, 0.6), width: b * 0.14, height: 2), _f(_d));
  for (var i = 0; i < 3; i++) {
    final y = fuss.dy - 1 - h * 0.24 * i, w = b * (0.5 - 0.12 * i);
    c.drawPath(Path()..moveTo(fuss.dx - w, y)..lineTo(fuss.dx, y - h * 0.44)..lineTo(fuss.dx + w, y)..quadraticBezierTo(fuss.dx, y - 1.2, fuss.dx - w, y)..close(), _f(f));
  }
}

void _glocke(Canvas c) => c
  ..drawLine(Offset.zero, const Offset(0, 2), _z(_d, 0.6))
  ..drawCircle(const Offset(0, 9.6), 1, _f(_d))
  ..drawPath(Path()..moveTo(-1.6, 2)..quadraticBezierTo(0, 1, 1.6, 2)..cubicTo(2.6, 5, 2.8, 7, 4.4, 9)..lineTo(-4.4, 9)..cubicTo(-2.8, 7, -2.6, 5, -1.6, 2)..close(), _f(const Color(0xFFD9A63E)));
