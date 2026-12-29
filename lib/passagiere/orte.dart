import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'reise.dart';

const _koralle = Color(0xFFD9533C), _weiss = Color(0xFFFFF7E6), _messing = Color(0xFFE2B95F), _tinte = Color(0xFF14323A), _holz = Color(0xFF9A5E33), _petrol = Color(0xFF1B6A74);

/// Was es am Tag an Bord zu sehen gibt, je Art der Stelle ein Bild. Gemalt zweihundert hoch, die Mitte bleibt die Mitte.
class Ortsbild extends CustomPainter {
  const Ortsbild(this.art);
  final Stationsart art;

  @override
  void paint(Canvas c, Size s) {
    final e = s.height / 200, b = s.width / e;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..scale(e);
    switch (art) {
      case Stationsart.begegnung:
        _himmel(c, b, 118);
        _planken(c, b, 142);
        _reling(c, b, 92, 148);
        _begegnung(c, b);
      case Stationsart.kiosk:
        _himmel(c, b, 118);
        _planken(c, b, 150);
        _reling(c, b, 100, 154);
        _kiosk(c, b);
      case Stationsart.kombuese:
        _kombuese(c, b);
      case Stationsart.insel:
        _himmel(c, b, 126);
        _insel(c, b);
      case Stationsart.kaffee:
        _kaffee(c, b);
      case Stationsart.post:
        _himmel(c, b, 150);
        _post(c, b);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Ortsbild alt) => alt.art != art;
}

Paint _f(Color x) => Paint()..color = x;
Paint _l(Color x, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = w
  ..color = x;
Path _eck(List<Offset> p) => Path()..addPolygon(p, true);
RRect _rund(double l, double o, double b, double h, double r) => RRect.fromRectAndRadius(Rect.fromLTWH(l, o, b, h), Radius.circular(r));
Paint _schatten([double w = 4]) => Paint()
  ..color = const Color(0x55071A20)
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, w);

/// Heller Tag über dem Meer, der Horizont liegt bei [unten].
void _himmel(Canvas c, double b, double unten) {
  c.drawRect(Rect.fromLTWH(0, 0, b, unten), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, unten), const [Color(0xFF63B5BE), Color(0xFFBFE0D3), Color(0xFFFFEBC2)], const [0, 0.65, 1]));
  final sonne = Offset(b * 0.8, 40);
  c
    ..drawCircle(sonne, 34, _f(const Color(0x33FFF6D0)))
    ..drawCircle(sonne, 18, _f(const Color(0xFFFFF4CC)));
  for (final (x, y, g) in [(0.13, 34.0, 1.0), (0.46, 22.0, 0.7), (0.93, 72.0, 0.8)]) {
    for (final (dx, dy, r) in const [(-22.0, 3.0, 10.0), (-8.0, -4.0, 14.0), (9.0, -1.0, 12.0), (23.0, 4.0, 8.0)]) {
      c.drawOval(Rect.fromCenter(center: Offset(b * x + dx * g, y + dy * g), width: r * 2.5 * g, height: r * 1.5 * g), _f(const Color(0xB3FFFDF2)));
    }
  }
  c.drawRect(Rect.fromLTWH(0, unten, b, 200 - unten), Paint()..shader = ui.Gradient.linear(Offset(0, unten), const Offset(0, 200), const [Color(0xFF3B98A0), Color(0xFF15606C)]));
  final z = math.Random(5);
  for (var i = 0; i < b / 9; i++) {
    final y = unten + 3 + z.nextDouble() * (194 - unten), x = z.nextDouble() * b, w = 5 + (y - unten) * 0.2;
    c.drawLine(Offset(x, y), Offset(x + w, y), _l(const Color(0x55E9FBF2), 1.1));
  }
}

void _moewe(Canvas c, Offset o, double g, [Color farbe = _weiss]) => c.drawPath(
  Path()
    ..moveTo(o.dx - g, o.dy - g * 0.25)
    ..quadraticBezierTo(o.dx - g * 0.45, o.dy - g * 0.62, o.dx, o.dy)
    ..quadraticBezierTo(o.dx + g * 0.45, o.dy - g * 0.62, o.dx + g, o.dy - g * 0.25),
  _l(farbe, g * 0.17),
);

void _planken(Canvas c, double b, double oben) {
  c.drawRect(Rect.fromLTWH(0, oben, b, 200 - oben), Paint()..shader = ui.Gradient.linear(Offset(0, oben), const Offset(0, 200), const [Color(0xFFC98F55), Color(0xFF8C5530)]));
  for (var i = -14; i <= 14; i++) {
    c.drawLine(Offset(b / 2 + i * 26.0, oben), Offset(b / 2 + i * 46.0, 200), _l(const Color(0x664A2A16), 1.3));
  }
  c.drawRect(Rect.fromLTWH(0, oben, b, 4), _f(const Color(0x44321A0C)));
}

void _reling(Canvas c, double b, double oben, double unten) {
  for (var x = (b / 2) % 44 - 22; x < b + 30; x += 44) {
    c
      ..drawLine(Offset(x, oben), Offset(x, unten), _l(_weiss, 4.6))
      ..drawCircle(Offset(x, oben - 3), 4, _f(_messing));
  }
  for (final (i, y) in [oben + 4, oben + 20, oben + 36].indexed) {
    if (y < unten - 6) c.drawLine(Offset(-4, y), Offset(b + 4, y), _l(i == 0 ? const Color(0xFFB87642) : _weiss, i == 0 ? 6 : 2.4));
  }
}

void _ring(Canvas c, Offset o, double r) {
  c
    ..drawCircle(o + const Offset(1.5, 3), r, _l(const Color(0x44071A20), r * 0.46))
    ..drawCircle(o, r, _l(_weiss, r * 0.46));
  for (var i = 0; i < 4; i++) {
    c.drawArc(Rect.fromCircle(center: o, radius: r), math.pi / 4 - 0.36 + i * math.pi / 2, 0.72, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.46..color = _koralle);
  }
}

void _begegnung(Canvas c, double b) {
  final m = b / 2;
  _ring(c, Offset(m, 120), 17);
  void liege(double x, double r, Color stoff) {
    Offset p(double dx, double y) => Offset(x + dx * r, y);
    c
      ..drawOval(Rect.fromCenter(center: Offset(x + 4 * r, 184), width: 92, height: 12), _schatten())
      ..drawLine(p(-34, 104), p(30, 182), _l(_holz, 5))
      ..drawLine(p(34, 148), p(-22, 182), _l(const Color(0xFF7C4724), 5));
    final tuch = Path()
      ..moveTo(p(-31, 105).dx, 105)
      ..quadraticBezierTo(p(-6, 158).dx, 164, p(34, 146).dx, 146)
      ..lineTo(p(40, 154).dx, 154)
      ..quadraticBezierTo(p(-2, 176).dx, 178, p(-40, 112).dx, 112)
      ..close();
    c
      ..drawPath(tuch, _f(stoff))
      ..save()
      ..clipPath(tuch);
    for (var i = 0; i < 5; i++) {
      c.drawLine(p(-46 + i * 22, 100 + i * 14), p(-26 + i * 22, 126 + i * 14 - i * i * 2), _l(const Color(0xAAFFF7E6), 5));
    }
    c.restore();
  }

  liege(m - 88, 1, _koralle);
  liege(m + 88, -1, _petrol);
  // Ein Tischchen mit zwei Gläsern Limonade
  c
    ..drawOval(Rect.fromCenter(center: Offset(m, 188), width: 62, height: 10), _schatten(3))
    ..drawLine(Offset(m - 14, 160), Offset(m - 20, 186), _l(_holz, 4))
    ..drawLine(Offset(m + 14, 160), Offset(m + 20, 186), _l(_holz, 4))
    ..drawOval(Rect.fromCenter(center: Offset(m, 160), width: 54, height: 13), _f(const Color(0xFFD9A066)));
  for (final (x, farbe) in [(m - 10, const Color(0xFFF4C24E)), (m + 9, const Color(0xFFE77E5E))]) {
    c
      ..drawPath(_eck([Offset(x - 5.5, 142), Offset(x + 5.5, 142), Offset(x + 4, 159), Offset(x - 4, 159)]), _f(farbe))
      ..drawPath(_eck([Offset(x - 5.5, 142), Offset(x + 5.5, 142), Offset(x + 5, 146), Offset(x - 5, 146)]), _f(const Color(0x88FFFFFF)))
      ..drawLine(Offset(x + 1, 156), Offset(x + 6, 132), _l(_weiss, 1.8));
  }
  _moewe(c, Offset(m - 60, 52), 13);
  _moewe(c, Offset(m - 26, 38), 8);
  _moewe(c, Offset(m + 52, 62), 9);
}

void _kiosk(Canvas c, double b) {
  final m = b / 2;
  c
    ..drawOval(Rect.fromCenter(center: Offset(m, 190), width: 250, height: 16), _schatten(5))
    ..drawRect(Rect.fromLTWH(m - 104, 48, 208, 100), _f(const Color(0xFF123F48)))
    ..drawRect(Rect.fromLTWH(m - 104, 48, 208, 100), Paint()..shader = ui.Gradient.radial(Offset(m, 78), 120, const [Color(0x99FFCF7A), Color(0x00FFCF7A)]));
  // Zwei Bretter voller Kleinigkeiten
  for (final y in const [92.0, 124.0]) {
    c.drawRect(Rect.fromLTWH(m - 98, y, 196, 4), _f(const Color(0xFFB87642)));
  }
  const farben = [_koralle, _messing, Color(0xFF6FC2B4), Color(0xFFEFE3C6), Color(0xFF8D6BA8), Color(0xFFE99A6B)];
  for (var i = 0; i < 11; i++) {
    final x = m - 88 + i * 17.6, farbe = farben[(i * 5) % 6];
    switch (i % 4) {
      case 0:
        c
          ..drawRRect(_rund(x - 6, 72, 12, 20, 3), _f(farbe))
          ..drawRRect(_rund(x - 5, 68, 10, 5, 1.5), _f(_weiss));
      case 1:
        c
          ..drawCircle(Offset(x, 85), 7, _f(farbe))
          ..drawCircle(Offset(x - 2, 83), 2, _f(const Color(0x99FFFFFF)));
      case 2:
        c
          ..drawRect(Rect.fromLTWH(x - 7, 78, 14, 14), _f(farbe))
          ..drawLine(Offset(x, 78), Offset(x, 92), _l(_weiss, 2));
      default:
        c
          ..drawPath(_eck([Offset(x, 68), Offset(x + 7, 92), Offset(x - 7, 92)]), _f(farbe))
          ..drawCircle(Offset(x, 68), 2.4, _f(_messing));
    }
    final g = farben[(i * 5 + 3) % 6];
    i.isEven ? c.drawRRect(_rund(x - 7, 106, 14, 18, 5), _f(g)) : c.drawOval(Rect.fromCenter(center: Offset(x, 116), width: 15, height: 16), _f(g));
  }
  // Pfosten, Theke, Markise
  for (final x in [m - 106, m + 106]) {
    c.drawRect(Rect.fromLTWH(x - 4, 40, 8, 148), _f(_weiss));
  }
  c
    ..drawRect(Rect.fromLTWH(m - 118, 142, 236, 46), Paint()..shader = ui.Gradient.linear(const Offset(0, 142), const Offset(0, 188), const [Color(0xFFB87642), Color(0xFF7A4522)]))
    ..drawRRect(_rund(m - 124, 137, 248, 9, 3), _f(const Color(0xFFE0A768)));
  for (var i = 0; i < 6; i++) {
    c.drawRRect(_rund(m - 112 + i * 38, 152, 32, 29, 3), _l(const Color(0x66F4C98F), 1.6));
  }
  const teile = 9, breit = 256 / teile;
  for (var i = 0; i < teile; i++) {
    final l = m - 128 + i * breit, farbe = i.isEven ? _koralle : _weiss, ol = m - 104 + i * 208 / teile, or = m - 104 + (i + 1) * 208 / teile;
    c
      ..drawPath(_eck([Offset(ol, 20), Offset(or, 20), Offset(l + breit, 50), Offset(l, 50)]), _f(farbe))
      ..drawArc(Rect.fromLTWH(l, 40, breit, 22), 0, math.pi, true, _f(Color.lerp(farbe, _tinte, 0.12)!));
  }
  // Glocke und Blumen auf der Theke
  c
    ..drawArc(Rect.fromCenter(center: Offset(m + 74, 137), width: 24, height: 22), math.pi, math.pi, true, _f(_messing))
    ..drawCircle(Offset(m + 74, 124), 2.6, _f(_messing))
    ..drawPath(_eck([Offset(m - 84, 120), Offset(m - 64, 120), Offset(m - 68, 138), Offset(m - 80, 138)]), _f(_weiss));
  for (final (dx, dy, farbe) in const [(-9.0, 0.0, _koralle), (0.0, -7.0, _messing), (9.0, -1.0, Color(0xFFE99A6B)), (-3.0, 5.0, Color(0xFFFFE9AE)), (5.0, 5.0, _koralle)]) {
    c.drawCircle(Offset(m - 74 + dx, 113 + dy), 6, _f(farbe));
  }
}

void _dampf(Canvas c, Offset o, [double g = 1]) {
  for (final (dx, los) in const [(-10.0, 0.0), (2.0, 8.0), (13.0, 2.0)]) {
    c.drawPath(
      Path()
        ..moveTo(o.dx + dx * g, o.dy - los * g)
        ..cubicTo(o.dx + (dx - 9) * g, o.dy - (los + 12) * g, o.dx + (dx + 9) * g, o.dy - (los + 20) * g, o.dx + dx * g, o.dy - (los + 34) * g),
      _l(const Color(0x77FFFFFF), 4 * g),
    );
  }
}

/// Ein Bullauge mit Meer dahinter.
void _bullauge(Canvas c, Offset o, double r) {
  c
    ..drawCircle(o + const Offset(0, 2), r + 5, _f(const Color(0x55000000)))
    ..drawCircle(o, r + 5, _f(_messing))
    ..save()
    ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)))
    ..drawRect(Rect.fromCircle(center: o, radius: r), Paint()..shader = ui.Gradient.linear(o - Offset(0, r), o + Offset(0, r * 0.2), const [Color(0xFF7CC3C8), Color(0xFFFFEBC2)]))
    ..drawRect(Rect.fromLTWH(o.dx - r, o.dy + r * 0.2, r * 2, r), _f(const Color(0xFF2A7F89)));
  for (var i = 0; i < 4; i++) {
    c.drawLine(Offset(o.dx - r * 0.7 + i * r * 0.36, o.dy + r * (0.34 + i % 2 * 0.24)), Offset(o.dx - r * 0.4 + i * r * 0.36, o.dy + r * (0.34 + i % 2 * 0.24)), _l(const Color(0x99E9FBF2), 1.3));
  }
  c.restore();
  for (var i = 0; i < 8; i++) {
    c.drawCircle(o + Offset(math.cos(i * math.pi / 4), math.sin(i * math.pi / 4)) * (r + 2.6), 1.3, _f(const Color(0xFF8A6526)));
  }
}

void _kombuese(Canvas c, double b) {
  final m = b / 2;
  c.drawRect(Rect.fromLTWH(0, 0, b, 200), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 160), const [Color(0xFF1E5F68), Color(0xFF2C7F88)]));
  for (var y = 0; y < 8; y++) {
    for (var x = 0; x < b / 20 + 1; x++) {
      if ((x + y).isEven) c.drawRect(Rect.fromLTWH(x * 20.0 + (m % 20), y * 18.0, 19, 17), _f(const Color(0x18FFFFFF)));
    }
  }
  c.drawCircle(Offset(m + 10, 90), 130, Paint()..shader = ui.Gradient.radial(Offset(m + 10, 90), 130, const [Color(0x66FFD48A), Color(0x00FFD48A)]));
  _bullauge(c, Offset(m - 148, 62), 22);
  _bullauge(c, Offset(m + 158, 62), 22);
  // Stange mit Pfannen und Kellen
  c.drawLine(Offset(m - 104, 22), Offset(m + 112, 22), _l(_messing, 4));
  for (final (i, x) in [m - 88, m - 44, m + 58, m + 94].indexed) {
    c.drawLine(Offset(x, 22), Offset(x, 40), _l(const Color(0xFF59331A), 4));
    if (i.isEven) {
      c
        ..drawCircle(Offset(x, 57), 17, _f(const Color(0xFFC46A3C)))
        ..drawCircle(Offset(x, 57), 13, _f(const Color(0xFFE08C55)))
        ..drawArc(Rect.fromCircle(center: Offset(x, 57), radius: 9), 3.4, 1.2, false, _l(const Color(0xAAFFE3C0), 2.4));
    } else {
      c
        ..drawLine(Offset(x, 40), Offset(x, 58), _l(const Color(0xFFB9C3C6), 3))
        ..drawOval(Rect.fromCenter(center: Offset(x, 65), width: 17, height: 14), _f(const Color(0xFFD5DDDF)));
    }
  }
  // Herd
  c
    ..drawRect(Rect.fromLTWH(0, 172, b, 28), _f(const Color(0xFF6B3E20)))
    ..drawRect(Rect.fromLTWH(0, 172, b, 4), _f(const Color(0xFF9A5E33)))
    ..drawRRect(_rund(m - 92, 118, 184, 66, 5), _f(const Color(0xFF22292D)))
    ..drawRRect(_rund(m - 98, 112, 196, 11, 4), _f(const Color(0xFF3A4449)));
  for (final x in [m - 80, m + 10]) {
    c
      ..drawRRect(_rund(x, 134, 70, 36, 4), _f(const Color(0xFF30393E)))
      ..drawRRect(_rund(x + 12, 142, 46, 17, 3), Paint()..shader = ui.Gradient.linear(Offset(0, 142), const Offset(0, 159), const [Color(0xFFFFB84D), Color(0xFFE2542C)]))
      ..drawLine(Offset(x + 14, 164), Offset(x + 56, 164), _l(_messing, 3));
  }
  // Der große Suppentopf, daneben ein kleiner
  _dampf(c, Offset(m - 28, 62), 1.1);
  c
    ..drawRRect(_rund(m - 74, 68, 92, 46, 8), Paint()..shader = ui.Gradient.linear(Offset(m - 74, 0), Offset(m + 18, 0), const [Color(0xFF8D9CA1), Color(0xFFE9EFF0), Color(0xFF93A1A6)], const [0, 0.4, 1]))
    ..drawRRect(_rund(m - 78, 63, 100, 9, 4), _f(const Color(0xFFC6D0D3)))
    ..drawLine(Offset(m - 4, 66), Offset(m + 14, 34), _l(const Color(0xFFB87642), 5))
    ..drawRRect(_rund(m + 38, 88, 44, 25, 6), _f(_koralle))
    ..drawRRect(_rund(m + 35, 84, 50, 7, 3), _f(const Color(0xFFF08A66)))
    ..drawLine(Offset(m + 84, 92), Offset(m + 104, 86), _l(const Color(0xFF59331A), 5));
  // Kartoffeln im Eimer
  final e = Offset(m + 134, 160);
  for (final (dx, dy) in const [(-13.0, -14.0), (0.0, -19.0), (13.0, -14.0), (-5.0, -11.0), (7.0, -11.0)]) {
    c.drawOval(Rect.fromCenter(center: e + Offset(dx, dy), width: 17, height: 14), _f(Color.lerp(const Color(0xFFD9AE6A), const Color(0xFFB98644), (dx + 13) / 26)!));
  }
  c
    ..drawPath(_eck([e + const Offset(-24, -12), e + const Offset(24, -12), e + const Offset(18, 24), e + const Offset(-18, 24)]), Paint()..shader = ui.Gradient.linear(e - const Offset(24, 0), e + const Offset(24, 0), const [Color(0xFF6E8288), Color(0xFFDCE4E6), Color(0xFF7B8E94)], const [0, 0.4, 1]))
    ..drawOval(Rect.fromCenter(center: e + const Offset(-52, 20), width: 18, height: 13), _f(const Color(0xFFD9AE6A)))
    ..drawPath(Path()..moveTo(e.dx - 74, e.dy + 24)..quadraticBezierTo(e.dx - 82, e.dy + 10, e.dx - 70, e.dy + 14)..quadraticBezierTo(e.dx - 58, e.dy + 18, e.dx - 66, e.dy + 26), _l(const Color(0xFFE8C68A), 3.4));
}

void _insel(Canvas c, double b) {
  final m = b / 2;
  // Hügel, Häuschen, Leuchtturm
  c
    ..drawPath(Path()..moveTo(m - 190, 132)..quadraticBezierTo(m - 120, 74, m - 34, 104)..quadraticBezierTo(m + 40, 62, m + 128, 108)..quadraticBezierTo(m + 170, 118, m + 200, 132)..close(), _f(const Color(0xFF5E9C78)))
    ..drawPath(Path()..moveTo(m - 170, 132)..quadraticBezierTo(m - 90, 100, m + 4, 118)..quadraticBezierTo(m + 90, 98, m + 180, 132)..close(), _f(const Color(0xFF3F7C62)))
    ..drawPath(Path()..moveTo(m - 206, 138)..quadraticBezierTo(m - 90, 120, m + 10, 126)..quadraticBezierTo(m + 120, 120, m + 214, 138)..quadraticBezierTo(m, 152, m - 206, 138)..close(), _f(const Color(0xFFEFD49A)));
  final t = m + 92;
  c.drawPath(_eck([Offset(t - 14, 112), Offset(t - 9, 40), Offset(t + 9, 40), Offset(t + 14, 112)]), _f(_weiss));
  for (final (o, u) in const [(52.0, 66.0), (82.0, 97.0)]) {
    double halb(double y) => 9 + 5 * (y - 40) / 72;
    c.drawPath(_eck([Offset(t - halb(o), o), Offset(t + halb(o), o), Offset(t + halb(u), u), Offset(t - halb(u), u)]), _f(_koralle));
  }
  c
    ..drawPath(_eck([Offset(t + 2, 40), Offset(t + 9, 40), Offset(t + 14, 112), Offset(t + 5, 112)]), _f(const Color(0x22071A20)))
    ..drawRect(Rect.fromLTWH(t - 12, 36, 24, 5), _f(_tinte))
    ..drawRect(Rect.fromLTWH(t - 7, 24, 14, 12), _f(const Color(0xFFFFE08A)))
    ..drawPath(_eck([Offset(t - 11, 25), Offset(t, 13), Offset(t + 11, 25)]), _f(_koralle));
  for (final (x, farbe, g) in [(m - 96, const Color(0xFFF1C27A), 1.0), (m - 64, _weiss, 0.86), (m - 34, const Color(0xFFE59A73), 0.94)]) {
    final w = 24 * g, h = 20 * g, u = 121.0;
    c
      ..drawRect(Rect.fromLTWH(x - w / 2, u - h, w, h), _f(farbe))
      ..drawPath(_eck([Offset(x - w / 2 - 3, u - h), Offset(x, u - h - 14 * g), Offset(x + w / 2 + 3, u - h)]), _f(const Color(0xFFB4492F)))
      ..drawRect(Rect.fromLTWH(x - 3, u - 10 * g, 6, 10 * g), _f(_petrol))
      ..drawRect(Rect.fromLTWH(x + 5 * g, u - 16 * g, 5, 5), _f(const Color(0xFF3C7D86)));
  }
  for (final (x, g) in [(m + 26, 1.0), (m + 44, 0.76), (m - 134, 0.9), (m + 140, 0.7)]) {
    c
      ..drawRect(Rect.fromLTWH(x - 1.5, 112, 3, 12), _f(const Color(0xFF59331A)))
      ..drawPath(_eck([Offset(x - 10 * g, 116), Offset(x, 116 - 36 * g), Offset(x + 10 * g, 116)]), _f(const Color(0xFF24604B)));
  }
  // Steg und Ruderboot
  for (var i = 0; i < 6; i++) {
    c.drawLine(Offset(m - 26 + i * 4.0, 138.0 + i * 10), Offset(m - 26 + i * 4.0, 154.0 + i * 10), _l(const Color(0xFF59331A), 3.4));
    c.drawLine(Offset(m + 6 + i * 9.0, 138.0 + i * 10), Offset(m + 6 + i * 9.0, 154.0 + i * 10), _l(const Color(0xFF59331A), 3.4));
  }
  c.drawPath(_eck([Offset(m - 22, 130), Offset(m + 4, 130), Offset(m + 64, 200), Offset(m - 2, 200)]), _f(const Color(0xFFC08850)));
  for (var i = 0; i < 8; i++) {
    final k = i / 8, y = 130 + 70 * k * (0.5 + 0.5 * k);
    c.drawLine(Offset(m - 22 + 20 * (y - 130) / 70, y), Offset(m + 4 + 60 * (y - 130) / 70, y), _l(const Color(0x885A351B), 1.4));
  }
  final r = Offset(m - 84, 172);
  c
    ..drawOval(Rect.fromCenter(center: r + const Offset(0, 12), width: 96, height: 12), _f(const Color(0x44071A20)))
    ..drawPath(Path()..moveTo(r.dx - 46, r.dy - 8)..quadraticBezierTo(r.dx, r.dy + 4, r.dx + 46, r.dy - 8)..quadraticBezierTo(r.dx + 34, r.dy + 16, r.dx, r.dy + 16)..quadraticBezierTo(r.dx - 34, r.dy + 16, r.dx - 46, r.dy - 8)..close(), _f(_koralle))
    ..drawPath(Path()..moveTo(r.dx - 46, r.dy - 8)..quadraticBezierTo(r.dx, r.dy + 4, r.dx + 46, r.dy - 8), _l(_weiss, 3.4))
    ..drawLine(r + const Offset(-14, -2), r + const Offset(-52, 18), _l(const Color(0xFFE0A768), 3));
  _moewe(c, Offset(m - 8, 48), 11);
  _moewe(c, Offset(m - 40, 62), 7);
}

void _kaffee(Canvas c, double b) {
  final m = b / 2;
  c
    ..drawRect(Rect.fromLTWH(0, 0, b, 200), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 130), const [Color(0xFF8C5530), Color(0xFFB97848)]))
    ..drawRect(Rect.fromLTWH(0, 100, b, 5), _f(const Color(0xFF6B3E20)));
  for (var x = m % 58 - 58; x < b; x += 58) {
    c.drawRRect(_rund(x + 6, 10, 46, 82, 4), _l(const Color(0x55512B12), 2.2));
  }
  for (final dx in const [-174.0, -58.0, 58.0, 174.0]) {
    _bullauge(c, Offset(m + dx, 48), 24);
  }
  // Der Tisch mit weißem Tuch
  c
    ..drawOval(Rect.fromCenter(center: Offset(m, 162), width: 400, height: 88), _schatten(8))
    ..drawOval(Rect.fromCenter(center: Offset(m, 158), width: 390, height: 84), _f(const Color(0xFFE3D6B8)))
    ..drawOval(Rect.fromCenter(center: Offset(m, 153), width: 390, height: 82), Paint()..shader = ui.Gradient.radial(Offset(m, 140), 200, const [Color(0xFFFFFCF3), Color(0xFFF3E9D2)]))
    ..drawOval(Rect.fromCenter(center: Offset(m, 153), width: 362, height: 70), _l(const Color(0x66E2B95F), 2));
  // Torte auf dem Ständer, ein Stück fehlt schon
  c
    ..drawOval(Rect.fromCenter(center: Offset(m, 158), width: 60, height: 13), _f(const Color(0xFFCBD5D8)))
    ..drawRect(Rect.fromLTWH(m - 5, 134, 10, 23), _f(const Color(0xFFDDE5E7)))
    ..drawOval(Rect.fromCenter(center: Offset(m, 134), width: 116, height: 20), _f(const Color(0xFFEFF4F5)))
    ..drawRRect(_rund(m - 44, 90, 88, 42, 7), _f(const Color(0xFF7A4522)))
    ..drawRect(Rect.fromLTWH(m - 44, 106, 88, 5), _f(const Color(0xFFFFE9C9)))
    ..drawRect(Rect.fromLTWH(m - 44, 119, 88, 4), _f(_koralle))
    ..drawRRect(_rund(m - 47, 84, 94, 14, 7), _f(const Color(0xFFFFF1DC)));
  for (var i = 0; i < 6; i++) {
    c
      ..drawCircle(Offset(m - 39 + i * 15.6, 98), 5, _f(const Color(0xFFFFF1DC)))
      ..drawCircle(Offset(m - 36 + i * 14.4, 81), 5, _f(_koralle))
      ..drawCircle(Offset(m - 38 + i * 14.4, 79.4), 1.5, _f(const Color(0xAAFFFFFF)));
  }
  c.drawPath(_eck([Offset(m + 12, 92), Offset(m + 45, 88), Offset(m + 45, 133), Offset(m + 24, 133)]), _f(const Color(0xFFF4E1C1)));
  // Kaffeekanne
  final k = Offset(m - 112, 120);
  _dampf(c, k + const Offset(-40, -18), 0.6);
  c
    ..drawPath(Path()..moveTo(k.dx - 22, k.dy + 30)..quadraticBezierTo(k.dx - 30, k.dy - 2, k.dx - 13, k.dy - 24)..lineTo(k.dx + 13, k.dy - 24)..quadraticBezierTo(k.dx + 30, k.dy - 2, k.dx + 22, k.dy + 30)..close(), Paint()..shader = ui.Gradient.linear(k - const Offset(28, 0), k + const Offset(28, 0), const [Color(0xFF14525B), Color(0xFF3A98A2), Color(0xFF14525B)], const [0, 0.4, 1]))
    ..drawPath(Path()..moveTo(k.dx - 24, k.dy + 8)..quadraticBezierTo(k.dx - 38, k.dy + 2, k.dx - 40, k.dy - 14), _l(const Color(0xFF237580), 6))
    ..drawArc(Rect.fromCenter(center: k + const Offset(27, 0), width: 26, height: 30), -1.5, 3, false, _l(const Color(0xFF237580), 5))
    ..drawOval(Rect.fromCenter(center: k + const Offset(0, -24), width: 28, height: 8), _f(_messing))
    ..drawCircle(k + const Offset(0, -30), 3.6, _f(_messing));
  // Tassen
  for (final (dx, dy) in const [(-58.0, 166.0), (72.0, 172.0), (126.0, 150.0), (-160.0, 158.0)]) {
    final o = Offset(m + dx, dy);
    c
      ..drawOval(Rect.fromCenter(center: o + const Offset(0, 7), width: 40, height: 11), _f(const Color(0xFFD9E3E4)))
      ..drawArc(Rect.fromCenter(center: o + const Offset(13, -1), width: 13, height: 12), -1.5, 3, false, _l(_weiss, 3))
      ..drawPath(Path()..moveTo(o.dx - 13, o.dy - 8)..quadraticBezierTo(o.dx - 11, o.dy + 8, o.dx, o.dy + 8)..quadraticBezierTo(o.dx + 11, o.dy + 8, o.dx + 13, o.dy - 8)..close(), _f(const Color(0xFFF7FBFB)))
      ..drawOval(Rect.fromCenter(center: o + const Offset(0, -8), width: 26, height: 7), _f(const Color(0xFF6B3A1B)))
      ..drawOval(Rect.fromCenter(center: o + const Offset(0, -8), width: 26, height: 7), _l(_koralle, 1.8));
  }
}

void _post(Canvas c, double b) {
  final m = b / 2;
  // Die Möwe bringt noch einen Brief
  final g = Offset(m + 118, 74);
  c
    ..drawPath(Path()..moveTo(g.dx - 8, g.dy)..quadraticBezierTo(g.dx - 34, g.dy - 52, g.dx - 74, g.dy - 38)..quadraticBezierTo(g.dx - 44, g.dy - 22, g.dx - 22, g.dy + 8)..close(), _f(const Color(0xFFDDE7E6)))
    ..drawPath(Path()..moveTo(g.dx - 34, g.dy + 10)..quadraticBezierTo(g.dx, g.dy - 14, g.dx + 44, g.dy + 14)..lineTo(g.dx + 62, g.dy + 20)..lineTo(g.dx + 40, g.dy + 24)..quadraticBezierTo(g.dx, g.dy + 34, g.dx - 34, g.dy + 10)..close(), _f(_weiss))
    ..drawPath(Path()..moveTo(g.dx, g.dy + 6)..quadraticBezierTo(g.dx + 8, g.dy - 58, g.dx + 62, g.dy - 60)..quadraticBezierTo(g.dx + 40, g.dy - 24, g.dx + 28, g.dy + 12)..close(), _f(const Color(0xFFF7FAF6)))
    ..drawPath(_eck([Offset(g.dx + 62, g.dy - 60), Offset(g.dx + 47, g.dy - 42), Offset(g.dx + 50, g.dy - 57)]), _f(_tinte))
    ..drawPath(_eck([Offset(g.dx - 74, g.dy - 38), Offset(g.dx - 56, g.dy - 28), Offset(g.dx - 60, g.dy - 40)]), _f(_tinte))
    ..drawCircle(g + const Offset(-32, 6), 11, _f(_weiss))
    ..drawCircle(g + const Offset(-36, 4), 1.9, _f(_tinte))
    ..drawPath(_eck([g + const Offset(-41, 4), g + const Offset(-56, 10), g + const Offset(-41, 11)]), _f(const Color(0xFFF0A63C)))
    ..save()
    ..translate(g.dx - 62, g.dy + 20)
    ..rotate(-0.2)
    ..drawRect(const Rect.fromLTWH(-17, -9, 34, 22), _f(const Color(0xFFFFF4D8)))
    ..drawPath(Path()..moveTo(-17, -9)..lineTo(0, 4)..lineTo(17, -9), _l(const Color(0xFFB98F56), 1.6))
    ..drawCircle(const Offset(0, 3), 3.2, _f(_koralle))
    ..restore();
  // Drei Karten auf dem Tisch
  c
    ..drawRect(Rect.fromLTWH(0, 164, b, 36), Paint()..shader = ui.Gradient.linear(const Offset(0, 164), const Offset(0, 200), const [Color(0xFFB87642), Color(0xFF7A4522)]))
    ..drawRect(Rect.fromLTWH(0, 164, b, 4), _f(const Color(0xFFE0A768)));
  void karte(Offset o, double w, void Function() bild) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..drawRect(const Rect.fromLTWH(-49, -31, 100, 68), _schatten())
      ..drawRect(const Rect.fromLTWH(-50, -34, 100, 68), _f(_weiss))
      ..clipRect(const Rect.fromLTWH(-45, -29, 90, 58));
    bild();
    c.restore();
  }

  karte(Offset(m - 128, 134), -0.12, () {
    c
      ..drawRect(const Rect.fromLTWH(-45, -29, 90, 58), Paint()..shader = ui.Gradient.linear(const Offset(0, -29), const Offset(0, 29), const [Color(0xFFF0A868), Color(0xFFFFE3A8)]))
      ..drawCircle(const Offset(12, 0), 13, _f(_koralle))
      ..drawPath(_eck(const [Offset(-45, 29), Offset(-14, -10), Offset(10, 29)]), _f(_petrol))
      ..drawPath(_eck(const [Offset(-8, 29), Offset(20, 4), Offset(50, 29)]), _f(const Color(0xFF2C8A8F)));
  });
  karte(Offset(m - 26, 128), 0.07, () {
    c
      ..drawRect(const Rect.fromLTWH(-45, -29, 90, 58), _f(const Color(0xFFFFF4D8)))
      ..drawLine(const Offset(4, -22), const Offset(4, 24), _l(const Color(0xFFCDB182), 1.4))
      ..drawRect(const Rect.fromLTWH(24, -24, 17, 20), _f(_koralle))
      ..drawPath(_eck(const [Offset(26, -9), Offset(39, -9), Offset(36, -6), Offset(29, -6)]), _f(_weiss))
      ..drawRect(const Rect.fromLTWH(30, -17, 5, 8), _f(_weiss))
      ..drawCircle(const Offset(20, -10), 9, _l(const Color(0x88324A66), 1.6));
    for (var i = 0; i < 6; i++) {
      c.drawPath(Path()..moveTo(-40, -20.0 + i * 8)..cubicTo(-30, -24.0 + i * 8, -20, -16.0 + i * 8, -4.0 - (i * 7) % 12, -20.0 + i * 8), _l(const Color(0xFF324A66), 1.5));
    }
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(10, 6.0 + i * 8), Offset(40, 6.0 + i * 8), _l(const Color(0xFF324A66), 1.3));
    }
  });
}
