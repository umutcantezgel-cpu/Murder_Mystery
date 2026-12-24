import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ein Ding vom Tisch des Geräuschemachers, gezeichnet auf 100 mal 100; der Tisch liegt bei 90.
class DingBild extends StatelessWidget {
  const DingBild(this.id, {super.key, this.groesse = 96});
  final String id;
  final double groesse;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: RepaintBoundary(child: SizedBox.square(dimension: groesse, child: CustomPaint(painter: _DingMaler(id)))));
}

Paint _f(Color c) => Paint()..color = c;

Paint _s(Color c, double w, {bool rund = true}) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = rund ? StrokeCap.round : StrokeCap.butt
  ..strokeJoin = StrokeJoin.round;

Paint _v(Rect r, List<Color> c, {Alignment von = Alignment.topLeft, Alignment bis = Alignment.bottomRight}) => Paint()..shader = LinearGradient(begin: von, end: bis, colors: c).createShader(r);

Path _p(String d) {
  // Ein kleiner Leser für `M x y L x y Q a b x y C … Z`.
  final w = d.split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).toList(), p = Path();
  var i = 0;
  double n() => double.parse(w[i++]);
  while (i < w.length) {
    switch (w[i++]) {
      case 'M':
        p.moveTo(n(), n());
      case 'L':
        p.lineTo(n(), n());
      case 'Q':
        p.quadraticBezierTo(n(), n(), n(), n());
      case 'C':
        p.cubicTo(n(), n(), n(), n(), n(), n());
      case 'Z':
        p.close();
      case final x:
        throw FormatException('Unbekannter Zug', x);
    }
  }
  return p;
}

class _DingMaler extends CustomPainter {
  const _DingMaler(this.id);
  final String id;

  static const _stahl = [Color(0xFFE9EEF2), Color(0xFF8E9AA6), Color(0xFFC9D2DA), Color(0xFF66717D)];
  static const _messing = [Color(0xFFFFE9A8), Color(0xFFD79E3C), Color(0xFF8A5A17)];
  static const _holz = [Color(0xFFB9824D), Color(0xFF7A4B26)];
  static const _dunkel = Color(0xFF24140C), _glanz = Color(0x88FFFFFF);

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    c.drawOval(const Rect.fromLTRB(10, 83, 92, 96), _f(const Color(0x55000000)));
    switch (id) {
      case 'kokos':
        _nuss(c, const Offset(35, 62), 24, -0.25);
        _nuss(c, const Offset(67, 69), 22, 0.3);
      case 'blech':
        final p = _p('M 18 12 L 82 10 Q 76 30 84 48 Q 90 66 80 84 L 20 88 Q 12 68 19 50 Q 25 30 18 12 Z');
        c
          ..drawLine(const Offset(32, 2), const Offset(32, 14), _s(const Color(0xFF6A5A4A), 2))
          ..drawLine(const Offset(68, 1), const Offset(68, 13), _s(const Color(0xFF6A5A4A), 2))
          ..drawPath(p, _v(const Rect.fromLTRB(10, 10, 92, 90), _stahl))
          ..drawPath(_p('M 24 36 Q 50 24 82 34 M 18 60 Q 46 74 84 58 M 26 80 Q 52 70 78 78'), _s(const Color(0x66FFFFFF), 3))
          ..drawPath(_p('M 26 40 Q 52 30 80 39 M 20 65 Q 48 79 83 63'), _s(const Color(0x55303A44), 3))
          ..drawPath(p, _s(const Color(0xFF4A545E), 1.6));
      case 'erbsen':
        c
          ..drawOval(const Rect.fromLTRB(8, 48, 92, 86), _v(const Rect.fromLTRB(8, 48, 92, 86), _holz))
          ..drawOval(const Rect.fromLTRB(8, 42, 92, 78), _v(const Rect.fromLTRB(8, 42, 92, 78), const [Color(0xFFD9A66B), Color(0xFF8A5730)]))
          ..drawOval(const Rect.fromLTRB(14, 46, 86, 74), _f(const Color(0xFF3A2A1C)));
        for (var x = 20.0; x < 84; x += 6) {
          c.drawLine(Offset(x, 48), Offset(x, 72), _s(const Color(0x44D8C8A0), 0.8));
        }
        final z = math.Random(4);
        for (var i = 0; i < 46; i++) {
          final a = z.nextDouble() * 6.283, r = math.sqrt(z.nextDouble()), o = Offset(50 + 31 * r * math.cos(a), 61 + 11 * r * math.sin(a));
          c
            ..drawCircle(o, 3.1, _f(Color.lerp(const Color(0xFF6E8F3A), const Color(0xFFB9CC62), z.nextDouble())!))
            ..drawCircle(o - const Offset(0.9, 1), 0.9, _f(const Color(0xAAFFFFFF)));
        }
      case 'kurbel':
        c
          ..drawPath(_p('M 14 90 L 24 40 L 30 40 L 26 90 Z M 86 90 L 76 40 L 70 40 L 74 90 Z'), _v(const Rect.fromLTRB(14, 40, 86, 90), _holz))
          ..drawCircle(const Offset(50, 46), 30, _v(const Rect.fromLTRB(20, 16, 80, 76), const [Color(0xFFF2E6C8), Color(0xFFA89468)]))
          ..drawCircle(const Offset(50, 46), 30, _s(const Color(0xFF6B4A28), 3));
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          c.drawLine(Offset(50 + 9 * math.cos(a), 46 + 9 * math.sin(a)), Offset(50 + 28 * math.cos(a), 46 + 28 * math.sin(a)), _s(const Color(0x887A5530), 1.6));
        }
        c
          ..drawPath(_p('M 50 46 L 76 30 L 88 30'), _s(const Color(0xFF3C444C), 4.5))
          ..drawLine(const Offset(86, 30), const Offset(97, 30), _s(const Color(0xFF8A3F22), 7))
          ..drawCircle(const Offset(50, 46), 6, _v(const Rect.fromLTRB(44, 40, 56, 52), _messing));
      case 'zello':
        final p = _p('M 16 74 L 22 48 L 14 34 L 34 30 L 42 14 L 58 26 L 78 18 L 78 38 L 92 52 L 80 66 L 84 86 L 60 82 L 44 90 L 34 80 Z');
        c
          ..drawPath(p, _v(const Rect.fromLTRB(14, 14, 92, 90), const [Color(0xCCFFE2A0), Color(0xCCE98A3C), Color(0xCCB8431E)]))
          ..drawPath(_p('M 22 48 L 48 50 L 34 30 M 48 50 L 58 26 M 48 50 L 78 38 M 48 50 L 80 66 L 60 82 M 48 50 L 34 80 L 16 74 M 48 50 L 60 82'), _s(const Color(0xAAFFF3D6), 1.4))
          ..drawPath(_p('M 34 30 L 48 50 L 42 14 Z M 48 50 L 80 66 L 92 52 L 78 38 Z'), _f(const Color(0x55FFFFFF)))
          ..drawPath(p, _s(const Color(0x88FFFFFF), 1));
      case 'sellerie':
        c
          ..save()
          ..translate(50, 56)
          ..rotate(-0.5);
        for (final (y, f) in const [(9.0, Color(0xFF7FA653)), (0.0, Color(0xFFA8C878)), (-8.0, Color(0xFFC9DDA0))]) {
          c
            ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-38, y - 5, 20, y + 5), const Radius.circular(5)), _f(f))
            ..drawLine(Offset(-34, y - 1), Offset(16, y - 1), _s(const Color(0x66FFFFFF), 1.2));
        }
        for (final (x, y, r) in const [(28.0, -12.0, 9.0), (36.0, -2.0, 10.0), (28.0, 8.0, 9.0), (42.0, -14.0, 7.0), (44.0, 9.0, 7.0)]) {
          c.drawCircle(Offset(x, y), r, _f(const Color(0xFF3F7A34)));
          c.drawCircle(Offset(x - 2, y - 2), r * 0.6, _f(const Color(0xFF66A64E)));
        }
        c.restore();
      case 'handschuh':
        _handschuh(c, const Offset(8, 6), -0.14, const Color(0xFF6B3A22));
        _handschuh(c, const Offset(30, 14), 0.2, const Color(0xFF8A4E2C));
      case 'staerke':
        final p = _p('M 26 40 Q 8 62 18 84 Q 48 94 82 84 Q 92 60 74 40 Q 50 48 26 40 Z');
        c
          ..drawPath(p, _v(const Rect.fromLTRB(10, 36, 90, 92), const [Color(0xFFF6ECD4), Color(0xFFB7A37C)]))
          ..drawPath(_p('M 26 40 Q 22 26 30 18 Q 50 26 70 18 Q 78 26 74 40 Q 50 48 26 40 Z'), _v(const Rect.fromLTRB(22, 16, 78, 46), const [Color(0xFFEADBB8), Color(0xFFA48F66)]))
          ..drawPath(_p('M 25 40 Q 50 49 75 40'), _s(const Color(0xFF7A5A34), 3.4))
          ..drawOval(const Rect.fromLTRB(60, 78, 96, 92), _f(const Color(0xFFFDFBF4)))
          ..drawPath(_p('M 30 56 Q 36 72 32 84 M 66 54 Q 64 70 70 84'), _s(const Color(0x55806A44), 2));
        _wort(c, 'STÄRKE', const Offset(50, 64), 10.5, const Color(0xFF8A3F22));
      case 'herr':
        final p = _p('M 14 38 L 46 36 Q 48 50 62 54 Q 88 60 92 74 L 92 80 L 12 80 Q 16 58 14 38 Z');
        c
          ..drawPath(p, _v(const Rect.fromLTRB(12, 36, 92, 80), const [Color(0xFF6A4630), Color(0xFF24140C)]))
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(10, 79, 94, 86), const Radius.circular(3)), _f(const Color(0xFF120A06)))
          ..drawRect(const Rect.fromLTRB(11, 84, 36, 91), _f(const Color(0xFF120A06)))
          ..drawPath(_p('M 15 40 Q 30 46 46 38'), _s(const Color(0xFF120A06), 4));
        for (var i = 0; i < 4; i++) {
          c.drawLine(Offset(46 + 5.0 * i, 45 + 3.2 * i), Offset(56 + 5.0 * i, 42 + 3.4 * i), _s(const Color(0xFFD8C6A8), 1.6));
        }
        c.drawPath(_p('M 66 60 Q 80 63 87 72'), _s(_glanz, 3));
      case 'dame':
        c
          ..drawPath(_p('M 14 42 L 24 52 L 20 90 L 15 90 Z'), _f(const Color(0xFF6E1420)))
          ..drawPath(_p('M 10 28 Q 8 44 20 50 Q 42 50 60 70 Q 76 86 95 84 Q 98 76 84 68 Q 66 60 54 42 Q 40 50 24 36 Q 18 26 10 28 Z'), _v(const Rect.fromLTRB(8, 26, 98, 86), const [Color(0xFFE2465A), Color(0xFF7E1624)]))
          ..drawPath(_p('M 22 52 Q 42 53 60 73 Q 76 88 95 86'), _s(const Color(0xFF2A0A10), 2.4))
          ..drawPath(_p('M 62 60 Q 72 68 86 72'), _s(_glanz, 2.6));
      case 'stock':
        c
          ..drawPath(_p('M 24 92 L 58 26 Q 66 10 78 16 Q 88 22 82 34'), _s(const Color(0xFF3A2214), 9))
          ..drawPath(_p('M 24 92 L 58 26 Q 66 10 78 16 Q 88 22 82 34'), _s(const Color(0xFF8A5630), 6))
          ..drawLine(const Offset(33, 72), const Offset(56, 27), _s(const Color(0x77FFFFFF), 1.4))
          ..drawLine(const Offset(24, 92), const Offset(28, 84), _s(const Color(0xFFD9DEE4), 7))
          ..drawLine(const Offset(52, 38), const Offset(56, 30), _s(const Color(0xFFDFAE4C), 7.5, rund: false));
      case 'knoechel':
        c
          ..drawRect(const Rect.fromLTRB(22, 10, 78, 90), _v(const Rect.fromLTRB(22, 10, 78, 90), const [Color(0xFF8C5A34), Color(0xFF4E2E18)]))
          ..drawRect(const Rect.fromLTRB(29, 18, 71, 44), _s(const Color(0xFF3A2010), 2.4))
          ..drawRect(const Rect.fromLTRB(29, 52, 71, 82), _s(const Color(0xFF3A2010), 2.4))
          ..drawRect(const Rect.fromLTRB(31, 20, 73, 46), _s(const Color(0x33FFFFFF), 1))
          ..drawPath(_p('M 14 90 L 22 72 L 26 90 Z M 86 90 L 78 72 L 74 90 Z'), _f(const Color(0xFF3A2010)));
        // Die Hand davor.
        c
          ..drawPath(_p('M 98 62 Q 80 54 66 50 Q 56 48 56 54 Q 54 60 58 64 Q 57 70 63 72 Q 66 78 76 78 Q 88 80 98 82 Z'), _f(const Color(0xFFE3B796)))
          ..drawPath(_p('M 57 55 Q 62 54 68 57 M 58 64 Q 64 62 70 65 M 63 72 Q 68 70 73 72'), _s(const Color(0xFFB07F5F), 1.6))
          ..drawPath(_p('M 90 58 L 100 61 L 100 84 L 90 81 Z'), _f(const Color(0xFF2F5A41)));
      case 'tuer':
        c
          ..drawRect(const Rect.fromLTRB(14, 6, 74, 90), _f(const Color(0xFF3A2010)))
          ..drawRect(const Rect.fromLTRB(20, 12, 68, 90), _f(const Color(0xFF120A06)))
          ..drawPath(_p('M 20 12 L 56 20 L 56 96 L 20 90 Z'), _v(const Rect.fromLTRB(20, 12, 56, 96), const [Color(0xFFB9824D), Color(0xFF6E4322)]))
          ..drawPath(_p('M 26 22 L 50 27 L 50 52 L 26 50 Z M 26 58 L 50 60 L 50 86 L 26 82 Z'), _s(const Color(0xFF4E2E18), 2))
          ..drawCircle(const Offset(51, 57), 3.4, _v(const Rect.fromLTRB(47, 53, 55, 61), _messing));
        for (final y in const [24.0, 76.0]) {
          c.drawRect(Rect.fromLTRB(16, y, 26, y + 7), _v(Rect.fromLTRB(16, y, 26, y + 7), _messing));
        }
        c.drawPath(_p('M 74 90 L 90 90 L 90 82 L 74 82 Z'), _f(const Color(0xFF5A3820)));
      case 'telefon':
        c
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(12, 58, 88, 90), const Radius.circular(5)), _v(const Rect.fromLTRB(12, 58, 88, 90), _holz))
          ..drawArc(const Rect.fromLTRB(12, 22, 50, 62), math.pi, math.pi, true, _v(const Rect.fromLTRB(12, 22, 50, 62), _messing))
          ..drawArc(const Rect.fromLTRB(50, 22, 88, 62), math.pi, math.pi, true, _v(const Rect.fromLTRB(50, 22, 88, 62), _messing))
          ..drawRect(const Rect.fromLTRB(48.5, 26, 51.5, 58), _f(const Color(0xFF3C444C)))
          ..drawCircle(const Offset(50, 24), 5, _f(const Color(0xFF66717D)))
          ..drawPath(_p('M 20 36 Q 24 28 32 27 M 58 36 Q 62 28 70 27'), _s(const Color(0xAAFFFFFF), 2.6))
          ..drawCircle(const Offset(50, 76), 11, _f(const Color(0xFF3A2010)))
          ..drawCircle(const Offset(50, 74), 9, _f(const Color(0xFFC23A2A)))
          ..drawCircle(const Offset(47, 71), 3, _f(_glanz));
      case 'kuebel':
        final z = math.Random(9);
        for (var i = 0; i < 15; i++) {
          final x = 24 + 52 * z.nextDouble(), y = 20 + 22 * z.nextDouble(), r = 7 + 8 * z.nextDouble(), a = 6.28 * z.nextDouble();
          final p = Path()
            ..moveTo(x + r * math.cos(a), y + r * math.sin(a))
            ..lineTo(x + r * math.cos(a + 2.1), y + r * math.sin(a + 2.1))
            ..lineTo(x + 0.7 * r * math.cos(a + 3.9), y + 0.7 * r * math.sin(a + 3.9))
            ..close();
          c
            ..drawPath(p, _f(i % 4 == 0 ? const Color(0xCC6E9BD0) : const Color(0xCCDDEFF2)))
            ..drawPath(p, _s(const Color(0x99FFFFFF), 0.9));
        }
        final p = _p('M 16 40 L 84 40 L 76 90 L 24 90 Z');
        c
          ..drawPath(p, _v(const Rect.fromLTRB(16, 40, 84, 90), _stahl, von: Alignment.centerLeft, bis: Alignment.centerRight))
          ..drawLine(const Offset(15, 41), const Offset(85, 41), _s(const Color(0xFFDDE4EA), 4))
          ..drawPath(_p('M 19 58 L 81 58 M 22 78 L 78 78'), _s(const Color(0x66303A44), 1.6))
          ..drawPath(_p('M 14 42 Q 4 62 18 70 M 86 42 Q 96 62 82 70'), _s(const Color(0xFF55606A), 2.6));
      case 'lineal':
        c
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(12, 60, 90, 90), const Radius.circular(9)), _v(const Rect.fromLTRB(12, 60, 90, 90), const [Color(0xFF9A3A28), Color(0xFF4A150E)]))
          ..drawPath(_p('M 20 66 Q 50 60 82 66'), _s(const Color(0x66FFFFFF), 2));
        for (final x in const [30.0, 51.0, 72.0]) {
          c.drawCircle(Offset(x, 76), 2.6, _f(const Color(0xFF2E0B06)));
        }
        c
          ..save()
          ..translate(50, 40)
          ..rotate(-0.42);
        const r = Rect.fromLTRB(-44, -7, 44, 7);
        c
          ..drawRect(r, _v(r, const [Color(0xFFF3D79A), Color(0xFFC9964A)]))
          ..drawRect(r, _s(const Color(0xFF7A5414), 1.2));
        for (var i = 0; i < 21; i++) {
          c.drawLine(Offset(-40 + 4.0 * i, -7), Offset(-40 + 4.0 * i, i % 5 == 0 ? 0.5 : -3), _s(const Color(0xFF4A3210), 0.9));
        }
        c
          ..restore()
          ..drawPath(_p('M 14 34 L 6 28 M 18 26 L 13 17 M 27 21 L 26 11'), _s(const Color(0xFFFFE0A0), 2.4));
      case 'kette':
        c
          ..drawPath(_p('M 10 62 L 90 62 L 84 90 L 16 90 Z'), _v(const Rect.fromLTRB(10, 62, 90, 90), _holz))
          ..drawPath(_p('M 10 62 L 22 40 L 78 40 L 90 62 Z'), _v(const Rect.fromLTRB(10, 40, 90, 62), const [Color(0xFFEAD3A0), Color(0xFFB98A48)]));
        _wort(c, 'HAVANNA', const Offset(50, 77), 10, const Color(0xFFFFE3A6));
        for (var i = 0; i < 9; i++) {
          final t = i / 8, o = Offset(18 + 64 * t, 54 - 26 * math.sin(math.pi * t) + 6 * math.sin(6.3 * t));
          c
            ..save()
            ..translate(o.dx, o.dy)
            ..rotate(i.isEven ? 0.5 : -0.7);
          final r = RRect.fromRectAndRadius(const Rect.fromLTRB(-7.5, -4.4, 7.5, 4.4), const Radius.circular(4.4));
          c
            ..drawRRect(r, _s(const Color(0xFF39424B), 4))
            ..drawRRect(r, _s(const Color(0xFFB6C0CA), 2))
            ..restore();
        }
      case 'saege':
        final blatt = _p('M 20 66 Q 50 16 94 22 L 96 32 Q 58 34 34 78 Z');
        c
          ..drawPath(blatt, _v(const Rect.fromLTRB(20, 16, 96, 78), _stahl))
          ..drawPath(_p('M 34 78 L 36 70 L 41 70 L 42 62 L 48 62 L 49 55 L 55 55 L 57 48 L 63 49 L 66 42 L 72 43 L 76 37 L 82 38 L 87 33 L 96 32'), _s(const Color(0xFF55606A), 1.6))
          ..drawPath(_p('M 26 62 Q 54 24 92 25'), _s(const Color(0x99FFFFFF), 1.8))
          ..drawPath(_p('M 8 74 Q 6 60 18 58 L 34 74 Q 32 90 18 90 Q 8 88 8 74 Z M 16 76 Q 16 82 22 82 Q 27 80 24 74 Q 18 70 16 76 Z'), Paint()
            ..shader = const LinearGradient(colors: _holz).createShader(const Rect.fromLTRB(6, 58, 34, 90)))
          ..drawLine(const Offset(14, 16), const Offset(88, 72), _s(const Color(0xFF5A2E18), 3.4))
          ..drawLine(const Offset(17, 23), const Offset(83, 73), _s(const Color(0xFFF5EBD2), 1.8));
      case 'ballon':
        c
          ..drawPath(_p('M 50 74 Q 14 58 18 32 Q 24 6 50 6 Q 76 6 82 32 Q 86 58 50 74 Z'), Paint()..shader = const RadialGradient(center: Alignment(-0.35, -0.45), radius: 0.9, colors: [Color(0xFFFFA4A8), Color(0xFFE2465A), Color(0xFF8E1B30)]).createShader(const Rect.fromLTRB(16, 6, 84, 74)))
          ..drawOval(const Rect.fromLTRB(29, 17, 43, 33), _f(const Color(0x88FFFFFF)))
          ..drawPath(_p('M 50 73 L 43 83 L 57 83 Z'), _f(const Color(0xFF8E1B30)))
          ..drawPath(_p('M 50 83 Q 42 88 52 92 Q 62 95 56 99'), _s(const Color(0xFFEADFC8), 1.6));
      case 'besteck':
        c
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(10, 58, 90, 90), const Radius.circular(4)), _v(const Rect.fromLTRB(10, 58, 90, 90), _holz))
          ..drawCircle(const Offset(50, 75), 5, _v(const Rect.fromLTRB(45, 70, 55, 80), _messing));
        for (final (x, w, art) in const [(24.0, -0.18, 'g'), (38.0, -0.05, 'l'), (52.0, 0.06, 'm'), (66.0, 0.14, 'g'), (78.0, 0.24, 'l')]) {
          c
            ..save()
            ..translate(x, 60)
            ..rotate(w)
            ..drawLine(Offset.zero, const Offset(0, -26), _s(const Color(0xFFB6C0CA), 4));
          switch (art) {
            case 'l':
              c.drawOval(const Rect.fromLTRB(-6.5, -50, 6.5, -28), _v(const Rect.fromLTRB(-6.5, -50, 6.5, -28), _stahl));
            case 'g':
              for (final z in const [-4.5, 0.0, 4.5]) {
                c.drawLine(Offset(z, -33), Offset(z, -50), _s(const Color(0xFFD3DBE2), 2));
              }
              c.drawPath(_p('M -4.5 -34 Q 0 -24 4.5 -34'), _s(const Color(0xFFD3DBE2), 3));
            case _:
              c.drawPath(_p('M -3 -24 L -3 -52 Q 6 -46 4 -24 Z'), _v(const Rect.fromLTRB(-4, -52, 6, -24), _stahl));
          }
          c.restore();
        }
        c.drawLine(const Offset(10, 59), const Offset(90, 59), _s(const Color(0xFFD9A66B), 3));
      case 'wanne':
        c
          ..drawPath(_p('M 8 44 L 92 44 Q 90 80 78 90 L 22 90 Q 10 80 8 44 Z'), _v(const Rect.fromLTRB(8, 44, 92, 90), _stahl, von: Alignment.centerLeft, bis: Alignment.centerRight))
          ..drawOval(const Rect.fromLTRB(8, 34, 92, 56), _f(const Color(0xFF6B7681)))
          ..drawOval(const Rect.fromLTRB(12, 37, 88, 54), _v(const Rect.fromLTRB(12, 37, 88, 54), const [Color(0xFF9AD6E2), Color(0xFF2F7F98)]))
          ..drawPath(_p('M 26 45 Q 34 42 42 45 M 54 48 Q 64 45 74 48'), _s(const Color(0xAAFFFFFF), 1.8))
          ..drawPath(_p('M 14 62 Q 50 72 87 62'), _s(const Color(0x55303A44), 2));
        for (final (x, y, r) in const [(40.0, 20.0, 4.0), (52.0, 10.0, 3.0), (62.0, 22.0, 4.6), (48.0, 28.0, 2.6)]) {
          c
            ..drawCircle(Offset(x, y), r, _f(const Color(0xFF8FD0E0)))
            ..drawCircle(Offset(x - 1, y - 1), r * 0.35, _f(const Color(0xCCFFFFFF)));
        }
      case 'bretter':
        for (final (y, x) in const [(40.0, 8.0), (62.0, 18.0)]) {
          final r = Rect.fromLTRB(x, y, x + 74, y + 13);
          c
            ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(2)), _v(r, _holz))
            ..drawLine(Offset(x + 5, y + 4), Offset(x + 66, y + 4), _s(const Color(0x44FFFFFF), 1.2));
          for (final k in const [16.0, 24.0, 48.0, 56.0]) {
            c.drawRect(Rect.fromLTRB(x + k, y, x + k + 2.6, y + 4), _f(_dunkel));
          }
        }
        for (final x in const [30.0, 52.0, 76.0]) {
          c
            ..drawCircle(Offset(x, 83), 7.5, _f(const Color(0xFF2A3138)))
            ..drawCircle(Offset(x, 83), 3, _v(Rect.fromCircle(center: Offset(x, 83), radius: 3), _messing));
        }
        c.drawPath(_p('M 14 38 Q 18 24 12 18 M 26 38 Q 32 22 26 12 M 40 38 Q 44 28 40 20'), _s(const Color(0x55FFFFFF), 3));
      case 'hupe':
        c
          ..drawPath(_p('M 34 58 L 66 40 Q 82 28 94 12 Q 100 40 88 66 Q 78 54 66 54 L 38 66 Z'), _v(const Rect.fromLTRB(34, 12, 98, 66), _messing))
          ..drawPath(_p('M 94 12 Q 84 40 88 66'), _s(const Color(0xFF7A5414), 2.4))
          ..drawPath(_p('M 46 54 L 78 38'), _s(const Color(0xAAFFFFFF), 2.4))
          ..drawCircle(const Offset(24, 68), 18, Paint()..shader = const RadialGradient(center: Alignment(-0.4, -0.5), colors: [Color(0xFF6A6470), Color(0xFF1A161C)]).createShader(const Rect.fromLTRB(6, 50, 42, 86)))
          ..drawLine(const Offset(36, 61), const Offset(42, 58), _s(const Color(0xFFDFAE4C), 9));
      case 'korken':
        c
          ..drawPath(_p('M 40 30 L 40 44 Q 26 50 26 64 L 26 90 L 74 90 L 74 64 Q 74 50 60 44 L 60 30 Z'), _v(const Rect.fromLTRB(26, 30, 74, 90), const [Color(0xFF6FA66A), Color(0xFF1F4A2C)]))
          ..drawRect(const Rect.fromLTRB(26, 64, 74, 82), _f(const Color(0xFFF2EBDD)))
          ..drawRect(const Rect.fromLTRB(26, 66, 74, 68), _f(const Color(0xFFA3242F)))
          ..drawPath(_p('M 33 58 Q 31 62 31 88'), _s(const Color(0x77FFFFFF), 3))
          ..save()
          ..translate(62, 14)
          ..rotate(0.5)
          ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-9, -9, 9, 9), const Radius.circular(3)), _v(const Rect.fromLTRB(-9, -9, 9, 9), const [Color(0xFFE6BE86), Color(0xFFA9763C)]))
          ..restore()
          ..drawPath(_p('M 44 22 L 40 14 M 50 20 L 50 10 M 36 26 L 29 21'), _s(const Color(0xFFFFE0A0), 2.2));
        _wort(c, '1951', const Offset(50, 75), 9.5, const Color(0xFF2A211B));
      case 'muehle':
        c
          ..drawRect(const Rect.fromLTRB(22, 52, 78, 86), _v(const Rect.fromLTRB(22, 52, 78, 86), _holz))
          ..drawRect(const Rect.fromLTRB(16, 84, 84, 91), _f(const Color(0xFF4E2E18)))
          ..drawRect(const Rect.fromLTRB(34, 64, 66, 80), _s(const Color(0xFF3A2010), 2))
          ..drawCircle(const Offset(50, 72), 3.4, _v(const Rect.fromLTRB(46, 68, 54, 76), _messing))
          ..drawPath(_p('M 26 52 Q 28 30 50 30 Q 72 30 74 52 Z'), _v(const Rect.fromLTRB(26, 30, 74, 52), _messing))
          ..drawPath(_p('M 50 30 L 50 20 L 80 14'), _s(const Color(0xFF3C444C), 4))
          ..drawLine(const Offset(80, 14), const Offset(80, 4), _s(const Color(0xFF8A3F22), 8))
          ..drawPath(_p('M 34 46 Q 36 37 46 35'), _s(const Color(0xAAFFFFFF), 2.4));
      case 'wecker':
        c
          ..drawArc(const Rect.fromLTRB(18, 8, 46, 34), math.pi * 0.86, math.pi, true, _v(const Rect.fromLTRB(18, 8, 46, 34), _messing))
          ..drawArc(const Rect.fromLTRB(54, 8, 82, 34), math.pi * 1.14, math.pi, true, _v(const Rect.fromLTRB(54, 8, 82, 34), _messing))
          ..drawPath(_p('M 26 82 L 18 92 M 74 82 L 82 92'), _s(const Color(0xFF55606A), 5))
          ..drawCircle(const Offset(50, 56), 33, _v(const Rect.fromLTRB(17, 23, 83, 89), const [Color(0xFF4E9C8E), Color(0xFF1D4A44)]))
          ..drawCircle(const Offset(50, 56), 26, _f(const Color(0xFFF7F1E0)));
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          c.drawLine(Offset(50 + 20 * math.cos(a), 56 + 20 * math.sin(a)), Offset(50 + 23 * math.cos(a), 56 + 23 * math.sin(a)), _s(const Color(0xFF2A211B), i % 3 == 0 ? 2.4 : 1.2));
        }
        c
          ..drawPath(_p('M 50 56 L 38 47 M 50 56 L 58 38'), _s(const Color(0xFF2A211B), 3))
          ..drawLine(const Offset(50, 56), const Offset(52, 74), _s(const Color(0xFFC23A2A), 1.4))
          ..drawCircle(const Offset(50, 56), 2.6, _f(const Color(0xFF2A211B)));
      case 'schluessel':
        c.drawCircle(const Offset(50, 24), 16, _s(const Color(0xFFB6C0CA), 3.4));
        for (final (w, f, l) in const [(0.62, _messing, 46.0), (0.12, _stahl, 52.0), (-0.36, _messing, 44.0), (-0.85, _stahl, 40.0)]) {
          c
            ..save()
            ..translate(50 - 15 * math.sin(w), 24 + 15 * math.cos(w))
            ..rotate(w);
          final p = Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(const Rect.fromLTRB(-7.5, -5, 7.5, 11))
            ..addOval(const Rect.fromLTRB(-3.4, -1, 3.4, 6))
            ..addRect(Rect.fromLTRB(-2, 10, 2, l))
            ..addRect(Rect.fromLTRB(2, l - 12, 8, l - 8))
            ..addRect(Rect.fromLTRB(2, l - 5, 7, l));
          c
            ..drawPath(p, _v(Rect.fromLTRB(-8, -5, 8, l), f))
            ..restore();
        }
      case 'glocke':
        c
          ..drawPath(_p('M 36 20 Q 36 8 50 8 Q 64 8 64 20'), _s(const Color(0xFF8A4E2C), 7))
          ..drawCircle(const Offset(50, 82), 7, _f(const Color(0xFF55606A)))
          ..drawPath(_p('M 32 22 L 68 22 Q 74 50 86 78 Q 50 88 14 78 Q 26 50 32 22 Z'), _v(const Rect.fromLTRB(14, 22, 86, 86), _messing))
          ..drawPath(_p('M 14 78 Q 50 88 86 78'), _s(const Color(0xFF7A5414), 4))
          ..drawPath(_p('M 38 30 Q 34 52 28 70'), _s(const Color(0xAAFFFFFF), 3.4))
          ..drawPath(_p('M 46 48 L 50 42 L 54 48 L 60 49 L 56 54 L 57 60 L 50 57 L 43 60 L 44 54 L 40 49 Z'), _f(const Color(0x887A5414)));
    }
  }

  static void _nuss(Canvas c, Offset o, double r, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawArc(Rect.fromCircle(center: Offset.zero, radius: r), 0, math.pi, true, _v(Rect.fromCircle(center: Offset.zero, radius: r), const [Color(0xFF8A5A34), Color(0xFF3A2010)]));
    for (var i = 0; i < 9; i++) {
      final a = 0.3 + i * 0.3;
      c.drawLine(Offset(r * 0.8 * math.cos(a), r * 0.8 * math.sin(a)), Offset(r * 0.96 * math.cos(a + 0.06), r * 0.96 * math.sin(a + 0.06)), _s(const Color(0x66E0B888), 1));
    }
    final rand = Rect.fromLTRB(-r, -r * 0.34, r, r * 0.34);
    c
      ..drawOval(rand, _f(const Color(0xFF5A3820)))
      ..drawOval(rand.deflate(1.8), _f(const Color(0xFFFDF8EC)))
      ..drawOval(Rect.fromLTRB(-r * 0.7, -r * 0.2, r * 0.7, r * 0.24), _v(rand, const [Color(0xFFBFB39A), Color(0xFFEDE4D0)], von: Alignment.topCenter, bis: Alignment.bottomCenter))
      ..restore();
  }

  static void _handschuh(Canvas c, Offset o, double w, Color farbe) {
    final p = _p('M 14 78 L 12 52 Q 4 44 6 36 Q 11 34 16 42 L 15 16 Q 18 9 22 16 L 24 34 L 25 8 Q 29 2 32 9 L 32 34 L 35 11 Q 39 6 42 13 L 40 36 L 44 20 Q 48 16 50 22 Q 50 42 44 54 L 44 78 Z');
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawPath(p, _v(const Rect.fromLTRB(4, 4, 52, 80), [Color.lerp(farbe, Colors.white, 0.18)!, Color.lerp(farbe, Colors.black, 0.45)!]))
      ..drawPath(p, _s(const Color(0xFF24140C), 1.4))
      ..drawPath(_p('M 22 40 L 22 50 M 29 39 L 29 50 M 36 41 L 35 51'), _s(const Color(0x77FFE3C0), 1.2))
      ..drawPath(_p('M 14 70 L 44 70'), _s(const Color(0xAAFFE3C0), 1.6))
      ..restore();
  }

  static void _wort(Canvas c, String s, Offset mitte, double groesse, Color farbe) {
    final t = TextPainter(text: TextSpan(text: s, style: TextStyle(fontFamily: 'Plakat', fontSize: groesse, color: farbe, fontWeight: FontWeight.w600, letterSpacing: 0.8)), textDirection: TextDirection.ltr)..layout();
    t.paint(c, mitte - Offset(t.width / 2, t.height / 2));
    t.dispose();
  }

  @override
  bool shouldRepaint(_DingMaler alt) => alt.id != id;
}
