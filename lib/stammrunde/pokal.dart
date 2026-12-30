import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/pfade.dart';

/// Der Wanderpokal: eine Kaffeekanne auf einem Holzsockel. Mit jeder Übergabe kommt etwas dazu.
class Pokalbild extends StatelessWidget {
  const Pokalbild({super.key, required this.dinge, this.name = '', required this.breite});

  /// So viele Dinge hängen schon daran (`tool/stammrunde/dinge.txt`, in dieser Reihenfolge).
  final int dinge;

  /// Steht auf dem Messingschild.
  final String name;
  final double breite;

  /// Höhe je Breite.
  static const form = 1.3;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AlsBild(child: CustomPaint(size: Size(breite, breite * form), painter: Pokalmaler(dinge, name))),
  );
}

class Pokalmaler extends CustomPainter {
  const Pokalmaler(this.dinge, this.name);
  final int dinge;
  final String name;

  static const _email = Color(0xFFF4E8CB), _blau = Color(0xFF2C5F86), _tinte = Color(0xFF3A2416), _messing = Color(0xFFE0B252);

  @override
  bool shouldRepaint(Pokalmaler alt) => alt.dinge != dinge || alt.name != name;

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..scale(s.width / 200, s.height / 260);
    _sockel(c);
    _kanne(c);
    // Die Reihenfolge der Dinge steht in dinge.txt. Was hinten hängt, wird zuerst gemalt.
    if (dinge >= 4) _feder(c);
    if (dinge >= 11) _fahrschein(c);
    if (dinge >= 2) _schleife(c);
    if (dinge >= 3) _knopf(c, const Offset(79, 121));
    if (dinge >= 9) _muschel(c, const Offset(121, 180));
    if (dinge >= 13) _zahnrad(c, const Offset(76, 182));
    if (dinge >= 18) _kompass(c, const Offset(80, 151));
    if (dinge >= 17) _marke(c);
    if (dinge >= 12) _brille(c);
    if (dinge >= 5) _schluessel(c);
    if (dinge >= 6) _gloeckchen(c);
    if (dinge >= 7) _wuerfel(c);
    if (dinge >= 19) _handschuh(c);
    if (dinge >= 8) _klammer(c);
    if (dinge >= 10) _kastanie(c);
    if (dinge >= 15) _garn(c);
    if (dinge >= 14) _schiff(c);
    if (dinge >= 16) _ente(c);
    if (dinge >= 20) _stern(c, const Offset(100, 12), 13);
    c.restore();
  }

  static Paint _voll(Color f) => Paint()..color = f;
  static Paint _strich(Color f, double b) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _sockel(Canvas c) {
    c.drawOval(const Rect.fromLTRB(12, 246, 188, 260), Paint()..shader = ui.Gradient.radial(const Offset(100, 253), 88, const [Color(0x66000000), Color(0x00000000)], null, TileMode.clamp, Matrix4.diagonal3Values(1, 0.09, 1).storage));
    final oben = Path()..addRRect(RRect.fromLTRBR(32, 202, 168, 213, const Radius.circular(3)));
    final unten = Path()
      ..moveTo(38, 213)
      ..lineTo(162, 213)
      ..lineTo(172, 255)
      ..lineTo(28, 255)
      ..close();
    c
      ..drawPath(unten, Paint()..shader = ui.Gradient.linear(const Offset(28, 0), const Offset(172, 0), const [Color(0xFF6B3B1E), Color(0xFF8E5528), Color(0xFF4A2712)], const [0, 0.35, 1]))
      ..drawPath(oben, Paint()..shader = ui.Gradient.linear(const Offset(32, 0), const Offset(168, 0), const [Color(0xFF8A5229), Color(0xFFB4743C), Color(0xFF643617)], const [0, 0.35, 1]))
      ..drawLine(const Offset(40, 220), const Offset(160, 220), _strich(const Color(0x33000000), 1.2));
    final schild = RRect.fromLTRBR(58, 224, 142, 247, const Radius.circular(3));
    c
      ..drawRRect(schild, Paint()..shader = ui.Gradient.linear(const Offset(58, 224), const Offset(142, 247), const [Color(0xFFF3D489), _messing, Color(0xFFA87A2B)], const [0, 0.5, 1]))
      ..drawRRect(schild, _strich(const Color(0x88512F0C), 1));
    for (final x in [62.5, 137.5]) {
      c.drawCircle(Offset(x, 235.5), 1.4, _voll(const Color(0xFF6E4A14)));
    }
    if (name.isEmpty) return;
    final t = TextPainter(
      text: TextSpan(text: name, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 15, height: 1, color: _tinte)),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    final m = math.min(1.0, 68 / t.width);
    c
      ..save()
      ..translate(100, 235.5)
      ..scale(m)
      ..translate(-t.width / 2, -t.height / 2);
    t.paint(c, Offset.zero);
    c.restore();
    t.dispose();
  }

  static Path get _bauch => Path()
    ..moveTo(73, 72)
    ..cubicTo(66, 110, 52, 150, 55, 188)
    ..quadraticBezierTo(56, 203, 72, 204)
    ..lineTo(128, 204)
    ..quadraticBezierTo(144, 203, 145, 188)
    ..cubicTo(148, 150, 134, 110, 127, 72)
    ..close();

  void _kanne(Canvas c) {
    // Tülle links, rechts die beiden Stümpfe vom Henkel.
    final tuelle = Path()
      ..moveTo(62, 158)
      ..cubicTo(36, 150, 42, 112, 17, 92)
      ..lineTo(27, 82)
      ..cubicTo(52, 96, 52, 116, 68, 122)
      ..close();
    c
      ..drawPath(tuelle, Paint()..shader = ui.Gradient.linear(const Offset(24, 84), const Offset(62, 160), const [Color(0xFFFFF7E2), Color(0xFFCDB98F)]))
      ..drawPath(tuelle, _strich(const Color(0x66573B1E), 1.4))
      ..drawLine(const Offset(16.5, 92.5), const Offset(27.5, 81.5), _strich(_blau, 4));
    for (final p in const [Offset(131, 96), Offset(144, 172)]) {
      c
        ..drawLine(p, p.translate(9, p.dy < 120 ? -3 : 2), _strich(const Color(0xFFD9C59B), 9))
        ..drawCircle(p.translate(11, p.dy < 120 ? -3.5 : 2.5), 3.4, _voll(const Color(0xFF7A5A3A)));
    }
    if (dinge >= 1) _loeffel(c);
    final b = _bauch;
    c
      ..drawPath(b, Paint()..shader = ui.Gradient.linear(const Offset(52, 0), const Offset(148, 0), const [Color(0xFFD8C598), Color(0xFFFFFAEA), _email, Color(0xFFBBA578)], const [0, 0.27, 0.62, 1]))
      ..save()
      ..clipPath(b)
      // Zwei blaue Ringe und ein Fleck, wo das Email abgeplatzt ist.
      ..drawRect(const Rect.fromLTRB(40, 70, 160, 79), _voll(_blau))
      ..drawRect(const Rect.fromLTRB(40, 192, 160, 206), _voll(_blau))
      ..drawPath(
        Path()
          ..moveTo(132, 194)
          ..lineTo(141, 188)
          ..lineTo(147, 196)
          ..lineTo(138, 203)
          ..close(),
        _voll(const Color(0xFF3B2A22)),
      )
      ..drawPath(
        Path()
          ..moveTo(80, 84)
          ..cubicTo(74, 112, 64, 146, 66, 184),
        _strich(const Color(0x99FFFFFF), 5),
      )
      ..restore()
      ..drawPath(b, _strich(const Color(0x88573B1E), 1.6));
    // Deckel mit Knauf.
    final deckel = Path()
      ..moveTo(70, 72)
      ..cubicTo(74, 50, 126, 50, 130, 72)
      ..close();
    c
      ..drawPath(deckel, Paint()..shader = ui.Gradient.linear(const Offset(70, 0), const Offset(130, 0), const [Color(0xFFE2D0A4), Color(0xFFFFFAEA), Color(0xFFC4AF82)], const [0, 0.3, 1]))
      ..drawPath(deckel, _strich(const Color(0x88573B1E), 1.4))
      ..drawLine(const Offset(69, 71.5), const Offset(131, 71.5), _strich(_blau, 4))
      ..drawCircle(const Offset(100, 50), 7.5, Paint()..shader = ui.Gradient.radial(const Offset(97.5, 47), 10, const [Color(0xFF6FA3C8), _blau]));
  }

  void _loeffel(Canvas c) {
    final stiel = Path()
      ..moveTo(143, 92)
      ..cubicTo(184, 82, 186, 150, 158, 173);
    c
      ..drawPath(stiel, _strich(const Color(0xFF6E6F72), 8))
      ..drawPath(stiel, _strich(const Color(0xFFD9DBDE), 5.4))
      ..drawPath(stiel, _strich(const Color(0xAAFFFFFF), 1.4))
      ..save()
      ..translate(150, 177)
      ..rotate(0.7)
      ..drawOval(const Rect.fromLTRB(-11, -8, 11, 8), Paint()..shader = ui.Gradient.radial(const Offset(-3, -3), 14, const [Color(0xFFF7F8FA), Color(0xFF94979C)]))
      ..drawOval(const Rect.fromLTRB(-11, -8, 11, 8), _strich(const Color(0xFF6E6F72), 1.2))
      ..restore();
  }

  void _schleife(Canvas c) {
    const m = Offset(100, 86), rot = Color(0xFFC9302C), dunkel = Color(0xFF8E1B1B);
    c.drawPath(
      Path()
        ..moveTo(70, 80)
        ..quadraticBezierTo(100, 92, 130, 80),
      _strich(rot, 7),
    );
    for (final v in [-1.0, 1.0]) {
      final band = Path()
        ..moveTo(m.dx, m.dy)
        ..quadraticBezierTo(m.dx + v * 4, m.dy + 14, m.dx + v * 14, m.dy + 30)
        ..lineTo(m.dx + v * 18, m.dy + 23)
        ..lineTo(m.dx + v * 22, m.dy + 26)
        ..quadraticBezierTo(m.dx + v * 10, m.dy + 10, m.dx + v * 3, m.dy)
        ..close();
      final fluegel = Path()
        ..moveTo(m.dx, m.dy)
        ..cubicTo(m.dx + v * 10, m.dy - 16, m.dx + v * 26, m.dy - 13, m.dx + v * 24, m.dy)
        ..cubicTo(m.dx + v * 26, m.dy + 11, m.dx + v * 10, m.dy + 10, m.dx, m.dy)
        ..close();
      c
        ..drawPath(band, _voll(dunkel))
        ..drawPath(fluegel, _voll(rot))
        ..drawPath(fluegel, _strich(dunkel, 1.2))
        ..drawLine(m, m.translate(v * 15, -4), _strich(const Color(0x55FFFFFF), 1.6));
    }
    c.drawOval(Rect.fromCenter(center: m, width: 11, height: 12), _voll(const Color(0xFFDB4A3F)));
  }

  void _knopf(Canvas c, Offset m) {
    c
      ..drawCircle(m, 8.5, _voll(const Color(0xFF4A3527)))
      ..drawCircle(m, 5.8, _strich(const Color(0xFF6B4F3B), 1.4));
    for (final p in const [Offset(-2, -2), Offset(2, -2), Offset(-2, 2), Offset(2, 2)]) {
      c.drawCircle(m + p, 1.1, _voll(const Color(0xFFE8D9B8)));
    }
  }

  void _feder(Canvas c) {
    c
      ..save()
      ..translate(90, 58)
      ..rotate(-0.5);
    final fahne = Path()
      ..moveTo(0, -4)
      ..cubicTo(-13, -24, -9, -48, 0, -60)
      ..cubicTo(9, -46, 11, -22, 0, -4);
    c
      ..drawPath(fahne, Paint()..shader = ui.Gradient.linear(const Offset(0, -60), Offset.zero, const [Color(0xFF6F7C8E), Color(0xFFC9D2DC)]))
      ..drawLine(const Offset(0, 6), const Offset(0, -56), _strich(const Color(0xFFF3F1EA), 1.6));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(0, -14.0 - i * 8), Offset(i.isEven ? 7 : -7, -20.0 - i * 8), _strich(const Color(0x55303A47), 1));
    }
    c.restore();
  }

  void _schluessel(Canvas c) {
    const f = Color(0xFFB98A33);
    c
      ..drawPath(
        Path()
          ..moveTo(33, 97)
          ..quadraticBezierTo(29, 108, 31, 119),
        _strich(const Color(0xFFE9DCC0), 1.4),
      )
      ..drawCircle(const Offset(31, 125), 6, _strich(f, 3))
      ..drawLine(const Offset(31, 131), const Offset(31, 152), _strich(f, 3.2))
      ..drawLine(const Offset(31, 151), const Offset(38, 151), _strich(f, 3))
      ..drawLine(const Offset(31, 145), const Offset(36, 145), _strich(f, 3));
  }

  void _gloeckchen(Canvas c) {
    c.drawLine(const Offset(175, 128), const Offset(178, 144), _strich(const Color(0xFFC9302C), 1.6));
    final g = Path()
      ..moveTo(170, 160)
      ..cubicTo(172, 146, 184, 146, 186, 160)
      ..close();
    c
      ..drawCircle(const Offset(178, 162), 2.6, _voll(const Color(0xFF7A5516)))
      ..drawPath(g, Paint()..shader = ui.Gradient.linear(const Offset(170, 0), const Offset(186, 0), const [Color(0xFFB07B22), Color(0xFFFFE39A), Color(0xFFB07B22)], const [0, 0.4, 1]))
      ..drawLine(const Offset(168.5, 160), const Offset(187.5, 160), _strich(const Color(0xFFD9A63C), 2.4));
  }

  void _wuerfel(Canvas c) {
    c
      ..save()
      ..translate(45, 192)
      ..rotate(-0.14);
    final w = RRect.fromLTRBR(-9, -9, 9, 9, const Radius.circular(3));
    c
      ..drawRRect(w, _voll(const Color(0xFFFFFBF0)))
      ..drawRRect(w, _strich(const Color(0xFF8D7A5E), 1.2));
    for (final p in const [Offset(-4.5, -4.5), Offset.zero, Offset(4.5, 4.5)]) {
      c.drawCircle(p, 1.9, _voll(const Color(0xFF26201A)));
    }
    c.restore();
  }

  void _klammer(Canvas c) {
    c
      ..save()
      ..translate(20, 84)
      ..rotate(-0.75);
    for (final x in [-5.5, 0.8]) {
      c.drawRRect(RRect.fromLTRBR(x, -22, x + 4.7, 8, const Radius.circular(1.6)), _voll(x < 0 ? const Color(0xFFD9A55F) : const Color(0xFFC08B47)));
    }
    c
      ..drawLine(const Offset(-6, -8), const Offset(6, -8), _strich(const Color(0xFF7C8086), 2.6))
      ..restore();
  }

  void _muschel(Canvas c, Offset m) {
    final p = Path()
      ..moveTo(m.dx, m.dy + 10)
      ..cubicTo(m.dx - 17, m.dy + 1, m.dx - 13, m.dy - 13, m.dx, m.dy - 13)
      ..cubicTo(m.dx + 13, m.dy - 13, m.dx + 17, m.dy + 1, m.dx, m.dy + 10);
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.radial(m.translate(0, 8), 24, const [Color(0xFFF29A7E), Color(0xFFFFE3D2)]))
      ..drawPath(p, _strich(const Color(0xFFB0604A), 1.2));
    for (final x in [-8.0, -4.0, 0.0, 4.0, 8.0]) {
      c.drawLine(m.translate(0, 8), m.translate(x, -10 + x.abs() * 0.4), _strich(const Color(0x88B0604A), 1));
    }
  }

  void _kastanie(Canvas c) {
    const m = Offset(141, 194);
    c
      ..drawOval(Rect.fromCenter(center: m, width: 21, height: 18), Paint()..shader = ui.Gradient.radial(m.translate(-4, -4), 15, const [Color(0xFFB4612B), Color(0xFF5B2811)]))
      ..drawOval(Rect.fromCenter(center: m.translate(3, 4), width: 11, height: 6), _voll(const Color(0xFFE4CFA2)))
      ..drawOval(Rect.fromCenter(center: m.translate(-4, -4.5), width: 5, height: 3), _voll(const Color(0x99FFFFFF)));
  }

  void _fahrschein(Canvas c) {
    c
      ..save()
      ..translate(129, 74)
      ..rotate(0.42);
    const r = Rect.fromLTRB(-9, -30, 9, 6);
    c
      ..drawRect(r, _voll(const Color(0xFFF2D7B5)))
      ..drawRect(r, _strich(const Color(0xFFA07A50), 1))
      ..drawRect(const Rect.fromLTRB(-9, -30, 9, -23), _voll(const Color(0xFFD26A3B)))
      ..drawCircle(const Offset(3, -9), 2.6, _voll(const Color(0xFF6B4A30)));
    for (final y in [-19.0, -15.0]) {
      c.drawLine(Offset(-6, y), Offset(5, y), _strich(const Color(0x997A5838), 1.3));
    }
    c.restore();
  }

  void _brille(Canvas c) {
    const f = Color(0xFF2A211C);
    c
      ..drawCircle(const Offset(86, 107), 11.5, _voll(const Color(0x55CFE6F2)))
      ..drawCircle(const Offset(86, 107), 11.5, _strich(f, 2.6))
      ..drawCircle(const Offset(115, 107), 11.5, _strich(f, 2.6))
      ..drawPath(
        Path()
          ..moveTo(97, 105)
          ..quadraticBezierTo(100.5, 100, 104, 105),
        _strich(f, 2.6),
      )
      ..drawLine(const Offset(74.5, 105), const Offset(67, 101), _strich(f, 2.4))
      ..drawLine(const Offset(126.5, 105), const Offset(133, 101), _strich(f, 2.4))
      ..drawLine(const Offset(80, 103), const Offset(85, 98.5), _strich(const Color(0xCCFFFFFF), 2));
  }

  void _zahnrad(Canvas c, Offset m) {
    final zacken = Path();
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4;
      zacken.addPath((Path()..addRect(const Rect.fromLTRB(-2.6, -13.5, 2.6, -8))).transform((Matrix4.translationValues(m.dx, m.dy, 0)..rotateZ(w)).storage), Offset.zero);
    }
    final rad = verschneide(PathOperation.difference, verschneide(PathOperation.union, zacken, Path()..addOval(Rect.fromCircle(center: m, radius: 10))), Path()..addOval(Rect.fromCircle(center: m, radius: 4)));
    c
      ..drawPath(rad, Paint()..shader = ui.Gradient.linear(m.translate(-12, -12), m.translate(12, 12), const [Color(0xFFE6BE6B), Color(0xFF8D6120)]))
      ..drawPath(rad, _strich(const Color(0xFF5E3F12), 1));
  }

  void _schiff(Canvas c) {
    final rumpf = Path()
      ..moveTo(79, 30)
      ..lineTo(121, 30)
      ..lineTo(113, 44)
      ..lineTo(87, 44)
      ..close();
    final segel = Path()
      ..moveTo(100, 14)
      ..lineTo(113, 30)
      ..lineTo(87, 30)
      ..close();
    c
      ..drawPath(segel, _voll(const Color(0xFFE9E3D2)))
      ..drawPath(
        Path()
          ..moveTo(100, 14)
          ..lineTo(113, 30)
          ..lineTo(100, 30)
          ..close(),
        _voll(const Color(0xFFC9C0A8)),
      )
      ..drawPath(rumpf, _voll(const Color(0xFFFAF6EA)))
      ..drawPath(rumpf, _strich(const Color(0xFF9C9078), 1.2))
      ..drawPath(segel, _strich(const Color(0xFF9C9078), 1.2));
    for (final y in [35.0, 39.0]) {
      c.drawLine(Offset(90, y), Offset(110, y), _strich(const Color(0x779C9078), 1));
    }
  }

  void _garn(Canvas c) {
    c
      ..drawRRect(RRect.fromLTRBR(88, 184, 112, 203, const Radius.circular(2)), _voll(const Color(0xFF2F6FB0)))
      ..drawRRect(RRect.fromLTRBR(85, 181, 115, 186, const Radius.circular(2)), _voll(const Color(0xFFD9A55F)))
      ..drawRRect(RRect.fromLTRBR(85, 199, 115, 204, const Radius.circular(2)), _voll(const Color(0xFFC08B47)));
    for (final y in [188.5, 192.0, 195.5]) {
      c.drawLine(Offset(89, y), Offset(111, y + 1.4), _strich(const Color(0x88BFDCF5), 1));
    }
    c.drawPath(
      Path()
        ..moveTo(111, 196)
        ..cubicTo(128, 206, 122, 214, 134, 222),
      _strich(const Color(0xFF2F6FB0), 1.4),
    );
  }

  void _ente(Canvas c) {
    const gelb = Color(0xFFFFCB3A);
    c
      ..drawOval(const Rect.fromLTRB(149, 186, 175, 203), _voll(gelb))
      ..drawCircle(const Offset(168, 183), 8, _voll(gelb))
      ..drawPath(
        Path()
          ..moveTo(174, 181)
          ..lineTo(183, 184)
          ..lineTo(174, 187)
          ..close(),
        _voll(const Color(0xFFE8742A)),
      )
      ..drawCircle(const Offset(170, 181), 1.5, _voll(const Color(0xFF241A10)))
      ..drawArc(const Rect.fromLTRB(152, 188, 166, 199), 0.2, 2.4, false, _strich(const Color(0xFFD9982A), 1.8));
  }

  void _marke(Canvas c) {
    c
      ..save()
      ..translate(121, 146)
      ..rotate(0.16);
    const r = Rect.fromLTRB(-10, -12, 10, 12);
    c
      ..drawRect(r, _voll(const Color(0xFFFFFDF4)))
      ..drawRect(r.deflate(2.2), _voll(const Color(0xFF3E7F6A)))
      ..drawCircle(const Offset(0, -2), 4.2, _voll(const Color(0xFFF1E2BE)))
      ..drawArc(const Rect.fromLTRB(-6, 2, 6, 14), math.pi, math.pi, true, _voll(const Color(0xFFF1E2BE)))
      ..drawArc(const Rect.fromLTRB(-17, -4, 6, 20), -1.2, 1.4, false, _strich(const Color(0x99221A14), 1.4))
      ..restore();
  }

  void _kompass(Canvas c, Offset m) {
    c
      ..drawCircle(m, 11, _voll(const Color(0xFFB98A33)))
      ..drawCircle(m, 8.4, _voll(const Color(0xFFFFF9E8)))
      ..drawPath(
        Path()
          ..moveTo(m.dx + 5.2, m.dy - 5)
          ..lineTo(m.dx + 1.7, m.dy + 1.9)
          ..lineTo(m.dx - 1.7, m.dy - 1.9)
          ..close(),
        _voll(const Color(0xFFC9302C)),
      )
      ..drawPath(
        Path()
          ..moveTo(m.dx - 5.2, m.dy + 5)
          ..lineTo(m.dx + 1.7, m.dy + 1.9)
          ..lineTo(m.dx - 1.7, m.dy - 1.9)
          ..close(),
        _voll(const Color(0xFF2A3947)),
      );
  }

  /// Er steckt auf der Tülle und winkt.
  void _handschuh(Canvas c) {
    c
      ..save()
      ..translate(22, 88)
      ..rotate(-0.62);
    const f = Color(0xFF3F8F6B), dunkel = Color(0xFF235A42);
    for (final (x, h) in [(-9.5, 26.0), (-3.6, 31.0), (2.4, 29.0), (8.2, 23.0)]) {
      c.drawLine(Offset(x, -14), Offset(x * 1.18, -14 - h * 0.62), _strich(f, 6));
    }
    c
      ..drawLine(const Offset(10, -8), const Offset(19, -18), _strich(f, 6.4))
      ..drawRRect(RRect.fromLTRBR(-13, -20, 12, 4, const Radius.circular(6)), _voll(f))
      ..drawRRect(RRect.fromLTRBR(-12, 1, 11, 10, const Radius.circular(3)), _voll(dunkel));
    for (var x = -8.0; x < 10; x += 4) {
      c.drawLine(Offset(x, 2.5), Offset(x, 8.5), _strich(const Color(0x66FFFFFF), 1));
    }
    c.restore();
  }

  static void _stern(Canvas c, Offset m, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final w = -math.pi / 2 + i * math.pi / 5, l = i.isEven ? r : r * 0.45, q = m + Offset(math.cos(w), math.sin(w)) * l;
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(m.translate(-r, -r), m.translate(r, r), const [Color(0xFFFFFFFF), Color(0xFFAEBAC6), Color(0xFFF2F6FA)], const [0, 0.5, 1]))
      ..drawPath(p, _strich(const Color(0xFF7D8894), 1));
  }
}

/// Der Pokal von unten: der Satz, den nur sieht, wer ihn umdrehen darf.
class Pokalboden extends StatelessWidget {
  const Pokalboden({super.key, required this.satz, required this.breite});
  final String satz;
  final double breite;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: breite,
    child: CustomPaint(
      painter: const _Bodenmaler(),
      child: Padding(
        padding: EdgeInsets.all(breite * 0.2),
        child: Center(
          child: FittedBox(
            child: SizedBox(
              width: 190,
              child: Text(satz, textAlign: TextAlign.center, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 25, height: 1.12, color: const Color(0xFF3A2A18))),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Bodenmaler extends CustomPainter {
  const _Bodenmaler();

  @override
  bool shouldRepaint(_Bodenmaler alt) => false;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.width / 2;
    c
      ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m.translate(-r * 0.3, -r * 0.3), r * 1.6, const [Color(0xFF3E78A4), Color(0xFF1E4766)]))
      ..drawCircle(m, r * 0.88, Paint()..shader = ui.Gradient.radial(m.translate(-r * 0.3, -r * 0.4), r * 1.7, const [Color(0xFFFFFAEA), Color(0xFFCDB98F)]))
      ..drawCircle(
        m,
        r * 0.76,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.014
          ..color = const Color(0x55705434),
      );
    final w = math.Random(4), kratzer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.008
      ..color = const Color(0x44705434);
    for (var i = 0; i < 16; i++) {
      c.drawArc(Rect.fromCircle(center: m, radius: r * (0.3 + w.nextDouble() * 0.54)), w.nextDouble() * 6.3, 0.1 + w.nextDouble() * 0.3, false, kratzer);
    }
  }
}
