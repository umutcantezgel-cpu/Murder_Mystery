import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const _d = Color(0xFF4F2F20), _h = Color(0xFF85573A), _glut = Color(0xFFFFE7B0);

Paint _f(Color f) => Paint()..color = f;
Paint _z(Color f, double b) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = b
  ..color = f;

/// Was es hinter einem Vorhang alles zu sehen gibt.
const fensterbilder = {'backt', 'misst', 'schraubt', 'blaettert', 'schlaeft', 'schach', 'strickt', 'giesst', 'telefoniert', 'tanzt', 'geigt', 'isst'};

/// Der Schatten von jemandem, der hinter dem Vorhang beschäftigt ist. Zwanzig breit und hoch, die Mitte ist null, unten ist die Fensterbank. [kopf] schüttelt den Kopf (minus eins bis eins).
void maleFensterbild(Canvas c, String tut, double t, {double kopf = 0}) {
  final k = kopf * 0.9;
  switch (tut) {
    case 'backt':
      final x = 2.2 * math.sin(t * 3.2);
      _mensch(c, Offset(0.3 * x + k, 0), haar: 'dutt', neigt: 0.06 * x);
      _arm(c, Offset(-3.6 + 0.3 * x, 3), Offset(-6.2, 5.4), Offset(-4.8 + x, 7.6));
      _arm(c, Offset(3.6 + 0.3 * x, 3), Offset(6.2, 5.4), Offset(4.8 + x, 7.6));
      c
        ..drawLine(Offset(-7 + x, 7.8), Offset(7 + x, 7.8), _z(_d, 0.9))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, 7.8), width: 9, height: 2.8), const Radius.circular(1.2)), _f(_h))
        ..drawOval(const Rect.fromLTRB(-9, 8.8, 9, 11), _f(_d));
      for (var i = 0; i < 4; i++) {
        final a = (t * 0.7 + i / 4) % 1;
        c.drawCircle(Offset(-6 + 4 * i + x, 7 - 4 * a), 0.5 + a, _f(_glut.withValues(alpha: 0.5 * (1 - a))));
      }
    case 'misst':
      final n = 2 + ((t * 1.2) % 5).floor().clamp(0, 3);
      _mensch(c, Offset(-3.4 + k, 0), haar: 'muetze', neigt: 0.1);
      final zoll = [for (var i = 0; i <= n + 1; i++) Offset(3.4 + (i.isEven ? 0 : 2.6), 7.6 - 3.3 * i)];
      _arm(c, const Offset(0, 3), const Offset(2.2, 6.6), zoll[1]);
      c.drawPath(Path()..addPolygon(zoll, false), _z(_h, 1.1));
      for (final z in zoll) {
        c.drawCircle(z, 0.5, _f(_d));
      }
      _arm(c, const Offset(-6.8, 3.2), const Offset(-7.6, 7), Offset(-4.4 + 0.5 * math.sin(t * 9), 7.4));
      c.drawRect(const Rect.fromLTRB(-6.4, 7.8, -1.6, 8.6), _f(_h));
    case 'schraubt':
      _mensch(c, Offset(-2 + k, 0), haar: 'kurz', neigt: 0.12);
      final r = math.sin(t * 2.6), o = const Offset(4, 3.6);
      c
        ..drawCircle(o, 5.4, _z(_d, 1))
        ..drawCircle(o, 1, _f(_d));
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi / 5 + (r > 0 ? r * 0.3 : 0);
        c.drawLine(o - Offset(math.cos(a), math.sin(a)) * 5.2, o + Offset(math.cos(a), math.sin(a)) * 5.2, _z(_h, 0.35));
      }
      final a = -2.2 + 0.7 * r, ende = o + Offset(math.cos(a), math.sin(a)) * 4.6;
      _arm(c, const Offset(1.4, 3), const Offset(-0.6, 1), ende);
      c.drawLine(o, ende, _z(_d, 1.1));
      _arm(c, const Offset(-5.4, 3.2), const Offset(-6, 7.4), const Offset(-1.2, 7.2));
    case 'blaettert':
      _mensch(c, Offset(k, 0), haar: 'glatze', neigt: 0.05 * math.sin(t * 0.8));
      c
        ..drawCircle(Offset(-1.2 + k, -3.2), 1.1, _z(_glut, 0.35))
        ..drawCircle(Offset(1.4 + k, -3.2), 1.1, _z(_glut, 0.35));
      _arm(c, const Offset(-3.8, 3), const Offset(-7, 6), const Offset(-5, 8));
      _arm(c, const Offset(3.8, 3), const Offset(7, 6), const Offset(5, 8));
      final a = (t * 0.45) % 1, blatt = a < 0.35 ? a / 0.35 : 1.0, w = math.cos(blatt * math.pi);
      c
        ..drawPath(Path()..addPolygon(const [Offset(-7.4, 5), Offset(0, 6.4), Offset(7.4, 5), Offset(7.4, 9.6), Offset(0, 10.6), Offset(-7.4, 9.6)], true), _f(_h))
        ..drawPath(Path()..addPolygon([const Offset(0, 6.4), Offset(7 * w, 5 - 3.4 * (1 - w.abs())), Offset(7 * w, 9.4 - 3.4 * (1 - w.abs())), const Offset(0, 10.4)], true), _f(_d));
    case 'schlaeft':
      final a = math.sin(t * 1.3);
      // Ein Ohrensessel, darin sehr viel Müdigkeit.
      c.drawPath(Path()..moveTo(-8, 11)..lineTo(-8, -2)..quadraticBezierTo(-8, -8, 0, -8)..quadraticBezierTo(8, -8, 8, -2)..lineTo(8, 11)..close(), _f(_h));
      _mensch(c, Offset(0.6 + k, 1.4 - 0.3 * a), haar: 'haube', neigt: 0.42 + 0.04 * a);
      for (var i = 0; i < 3; i++) {
        final q = (t * 0.33 + i / 3) % 1, g = 0.8 + 1.2 * q, o = Offset(4.6 + 3.6 * q + math.sin(q * 7) * 0.6, -3 - 6.4 * q);
        c.drawPath(Path()..addPolygon([o, o + Offset(g, 0), o + Offset(0, g * 1.2), o + Offset(g, g * 1.2)], false), _z(_d.withValues(alpha: math.sin(q * math.pi)), 0.42));
      }
    case 'schach':
      final w = (t * 0.35) % 1, zieht = w < 0.5 ? math.sin(w * 2 * math.pi) : 0.0;
      _mensch(c, Offset(-6 + k, 0.6), haar: 'kurz', neigt: 0.16, g: 0.86);
      _mensch(c, Offset(6 - k, 0.6), haar: 'dutt', neigt: -0.16, g: 0.86);
      c.drawRect(const Rect.fromLTRB(-5, 7.8, 5, 8.8), _f(_d));
      for (final (i, x) in const [-3.6, -1.4, 1.2, 3.4].indexed) {
        final hoch = i == 1 ? 2.6 * zieht.clamp(0.0, 1.0) : 0.0;
        c
          ..drawRect(Rect.fromLTRB(x - 0.6, 5.8 - hoch, x + 0.6, 7.8 - hoch), _f(_d))
          ..drawCircle(Offset(x, 5.4 - hoch), 0.75, _f(_d));
      }
      _arm(c, const Offset(-3.6, 4), const Offset(-4.4, 6.8), Offset(-1.6, 5.4 - 2.6 * zieht.clamp(0.0, 1.0)), b: 1.3);
      // Die andere Seite stützt den Kopf auf und denkt.
      _arm(c, const Offset(8.4, 4.6), const Offset(5.6, 7.4), const Offset(4.6, -0.4), b: 1.3);
    case 'strickt':
      final a = math.sin(t * 5);
      _mensch(c, Offset(k, 0), haar: 'dutt', neigt: -0.06);
      _arm(c, const Offset(-3.8, 3), const Offset(-6.6, 6.4), Offset(-2.4, 6 + 0.5 * a));
      _arm(c, const Offset(3.8, 3), const Offset(6.6, 6.4), Offset(2.4, 6 - 0.5 * a));
      c
        ..drawPath(Path()..addPolygon(const [Offset(-2.6, 6.4), Offset(2.6, 6.4), Offset(3.4, 11), Offset(-3.4, 11)], true), _f(_h))
        ..drawLine(Offset(-4.4, 3.4 + 0.6 * a), const Offset(1.6, 6.8), _z(_d, 0.5))
        ..drawLine(Offset(4.4, 3.4 - 0.6 * a), const Offset(-1.6, 6.8), _z(_d, 0.5))
        ..drawCircle(Offset(7.6, 9 - 0.3 * a.abs()), 1.9, _f(_d))
        ..drawPath(Path()..moveTo(2, 6.6)..quadraticBezierTo(5, 10, 7.6, 9), _z(_d, 0.3));
    case 'giesst':
      final a = 0.5 + 0.5 * math.sin(t * 1.2);
      _mensch(c, Offset(-4 + k, 0), haar: 'lang', neigt: 0.08);
      c
        ..save()
        ..translate(1.6, 3)
        ..rotate(0.5 * a)
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2, -1.6, 2, 2), const Radius.circular(0.4)), _f(_h))
        ..drawLine(const Offset(1.8, 1.2), const Offset(5, -1.6), _z(_h, 0.8))
        ..drawArc(const Rect.fromLTRB(-3, -3.6, 1.6, 0.6), math.pi, math.pi, false, _z(_h, 0.6))
        ..restore();
      _arm(c, const Offset(-0.6, 3), const Offset(-1.6, 6), const Offset(1, 1.4));
      for (var i = 0; i < 5 && a > 0.35; i++) {
        final q = (t * 1.8 + i / 5) % 1;
        c.drawLine(Offset(7 + 0.5 * i % 1, 3.6 + 3 * q), Offset(7 + 0.5 * i % 1, 4.4 + 3 * q), _z(_d.withValues(alpha: 0.7), 0.3));
      }
      c
        ..drawPath(Path()..addPolygon(const [Offset(5, 8), Offset(9.4, 8), Offset(8.8, 11), Offset(5.6, 11)], true), _f(_h))
        ..drawLine(const Offset(7.2, 8), const Offset(7.2, 5.4), _z(_d, 0.5))
        ..drawPath(Path()..moveTo(5.8, 3.4)..lineTo(6.5, 4.4)..lineTo(7.2, 3.2)..lineTo(7.9, 4.4)..lineTo(8.6, 3.4)..quadraticBezierTo(8.8, 6, 7.2, 6)..quadraticBezierTo(5.6, 6, 5.8, 3.4)..close(), _f(_d));
    case 'telefoniert':
      final redet = math.sin(t * 7) * math.sin(t * 1.1);
      _mensch(c, Offset(k, 0), haar: 'lang', neigt: 0.14 + 0.05 * redet);
      _arm(c, const Offset(3.8, 3), const Offset(7, 5), const Offset(3.6, -1.6));
      c
        ..drawPath(Path()..moveTo(3.6, -6.4)..quadraticBezierTo(5.8, -3.4, 3.4, 0), _z(_h, 1.5))
        ..drawCircle(const Offset(3.4, -6), 1, _f(_h))
        ..drawCircle(const Offset(3.2, -0.4), 1, _f(_h));
      final schnur = Path()..moveTo(3.6, 0.6);
      for (var i = 0; i < 9; i++) {
        schnur.relativeQuadraticBezierTo(i.isEven ? 1.4 : -1.4, 0.4, 0, 1.1);
      }
      c.drawPath(schnur, _z(_d, 0.35));
      _arm(c, const Offset(-3.8, 3), const Offset(-7, 5 ), Offset(-6 + 1.2 * redet, 0.6 - 1.6 * redet));
    case 'tanzt':
      final a = math.sin(t * 2.6), x = 3.2 * a;
      c
        ..save()
        ..translate(x, -0.8 * math.cos(t * 5.2).abs())
        ..rotate(0.12 * a);
      _mensch(c, Offset(-1.6 + k, 0.6), haar: 'dutt', neigt: -0.1 * a);
      // Getanzt wird mit dem Besen.
      c
        ..drawLine(const Offset(3.4, 11), const Offset(4.4, -4.4), _z(_h, 0.7))
        ..drawPath(Path()..addPolygon(const [Offset(3.6, -4), Offset(5.4, -4), Offset(6.4, -8.4), Offset(3, -8.6)], true), _f(_h));
      _arm(c, const Offset(1.8, 3.4), const Offset(3.4, 5.4), const Offset(3.9, 2.4));
      _arm(c, const Offset(-5, 3.6), const Offset(-7.6, 4.4), const Offset(-7.4, -0.4));
      c.restore();
    case 'geigt':
      final a = math.sin(t * 3.6);
      _mensch(c, Offset(-1.4 + k * 0.5, 0), haar: 'kurz', neigt: 0.3);
      c
        ..save()
        ..translate(3.6, 0.6)
        ..rotate(-0.34)
        ..drawOval(const Rect.fromLTRB(-2.6, -1.5, 0.6, 1.5), _f(_h))
        ..drawOval(const Rect.fromLTRB(-0.4, -1.2, 2.2, 1.2), _f(_h))
        ..drawLine(const Offset(1.6, 0), const Offset(6, 0), _z(_d, 0.7))
        ..restore();
      _arm(c, const Offset(2.4, 3.4), const Offset(6.4, 4.4), const Offset(8, -0.8), b: 1.4);
      final hand = Offset(-2.4 + 2.4 * a, 3.4 + 1.8 * a);
      c.drawLine(hand, hand + const Offset(8.4, -6.4), _z(_d, 0.5));
      _arm(c, const Offset(-5, 3.2), const Offset(-6.4, 7), hand, b: 1.5);
    default:
      // `isst`: ein Löffel, der einfach nicht süß genug zurückkommt.
      final a = 0.5 - 0.5 * math.cos(t * 1.9), hand = Offset.lerp(const Offset(3, 7), const Offset(2.2, -0.6), a)!;
      _mensch(c, Offset(k, 0), haar: 'kurz', neigt: 0.04 - 0.1 * a);
      c
        ..drawPath(Path()..moveTo(-3.6, 6.6)..lineTo(3.6, 6.6)..quadraticBezierTo(3.2, 10, 0, 10)..quadraticBezierTo(-3.2, 10, -3.6, 6.6)..close(), _f(_h))
        ..drawArc(const Rect.fromLTRB(-5.4, 6.8, -2.4, 9.4), math.pi / 2, math.pi, false, _z(_h, 0.6))
        ..drawLine(hand, hand + const Offset(-2, 0.3), _z(_d, 0.5))
        ..drawOval(Rect.fromCenter(center: hand + const Offset(-2.3, 0.3), width: 1.6, height: 0.9), _f(_d));
      _arm(c, const Offset(3.8, 3), const Offset(6.8, 5.4), hand);
      _arm(c, const Offset(-3.8, 3), const Offset(-7, 6), const Offset(-5, 8));
  }
}

/// Schultern, Hals und Kopf als Schatten. [p] ist die Mitte zwischen den Schultern.
void _mensch(Canvas c, Offset p, {required String haar, double neigt = 0, double g = 1}) {
  c
    ..save()
    ..translate(p.dx, p.dy)
    ..scale(g)
    ..drawPath(Path()..moveTo(-5, 13)..lineTo(-5, 4.4)..quadraticBezierTo(-4.8, 1.6, -1.6, 1.2)..lineTo(1.6, 1.2)..quadraticBezierTo(4.8, 1.6, 5, 4.4)..lineTo(5, 13)..close(), _f(_d))
    ..translate(0, 1.6)
    ..rotate(neigt)
    ..drawRect(const Rect.fromLTRB(-1.1, -2.4, 1.1, 0.4), _f(_d))
    ..drawOval(const Rect.fromLTRB(-2.7, -8, 2.7, -1.2), _f(_d));
  switch (haar) {
    case 'dutt':
      c.drawCircle(const Offset(0, -8.6), 1.5, _f(_d));
    case 'muetze':
      c
        ..drawPath(Path()..moveTo(-2.9, -5.6)..quadraticBezierTo(-2.8, -9.2, 0, -9.2)..quadraticBezierTo(2.8, -9.2, 2.9, -5.6)..close(), _f(_d))
        ..drawLine(const Offset(1.6, -5.8), const Offset(4.4, -5.4), _z(_d, 0.8));
    case 'lang':
      c.drawPath(Path()..moveTo(-3.2, -0.4)..quadraticBezierTo(-4, -8.8, 0, -8.8)..quadraticBezierTo(4, -8.8, 3.2, -0.4)..close(), _f(_d));
    case 'haube':
      // Ein Häubchen, das schon rutscht.
      c.drawPath(Path()..moveTo(-3, -6.2)..quadraticBezierTo(-3.4, -9.6, 0.4, -9.4)..quadraticBezierTo(3.6, -9.2, 2.6, -5.8)..close(), _f(_h));
    case 'glatze':
      c
        ..drawOval(const Rect.fromLTRB(-3.5, -5.6, -2, -3), _f(_d))
        ..drawOval(const Rect.fromLTRB(2, -5.6, 3.5, -3), _f(_d));
    default:
      c.drawPath(Path()..moveTo(-3, -4.8)..quadraticBezierTo(-3.2, -9, 0, -8.9)..quadraticBezierTo(3.2, -9, 3, -4.8)..close(), _f(_d));
  }
  c.restore();
}

void _arm(Canvas c, Offset schulter, Offset ellbogen, Offset hand, {double b = 1.8}) => c
  ..drawPath(Path()..addPolygon([schulter, ellbogen, hand], false), _z(_d, b))
  ..drawCircle(hand, b * 0.62, _f(_d));
