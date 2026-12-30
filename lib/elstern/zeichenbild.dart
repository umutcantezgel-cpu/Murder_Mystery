import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'bande.dart';

/// Eines der Zeichen als kleines Bild: auf dem Steckbrief, im Notizbuch und im Gepäcknetz hinter dem Zugfenster.
class Zeichenbild extends StatelessWidget {
  const Zeichenbild(this.zeichen, this.wert, {super.key, this.groesse = 44});
  final Zeichen zeichen;
  final int wert;
  final double groesse;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(groesse), painter: _Bild(zeichen, wert));
}

/// Malt das Zeichen in ein Feld von hundert mal hundert.
void maleZeichen(Canvas c, Zeichen z, int wert) => _Bild(z, wert).male(c);

class _Bild extends CustomPainter {
  const _Bild(this.z, this.wert);
  final Zeichen z;
  final int wert;

  static const _haut = Color(0xFFE6BE9E), _tinte = Color(0xFF1C2748), _messing = Color(0xFFD9A441), _leder = Color(0xFF7A4528);
  static const haare = [Color(0xFF221C22), Color(0xFFB04A20), Color(0xFFDDB65C), Color(0xFFA5A6AC)];

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..scale(s.width / 100, s.height / 100);
    male(c);
    c.restore();
  }

  static Paint _f(Color f) => Paint()..color = f;
  static Paint _s(Color f, double b) => Paint()..style = PaintingStyle.stroke..strokeWidth = b..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = f;

  void _kopf(Canvas c, {Color? haar, double tiefer = 0}) {
    c
      ..drawPath(Path()..moveTo(22, 100)..quadraticBezierTo(24, 80, 50, 79)..quadraticBezierTo(76, 80, 78, 100)..close(), _f(const Color(0xFF3B5A8C)))
      ..drawRect(Rect.fromLTWH(43, 66 + tiefer, 14, 18), _f(const Color(0xFFD2A684)))
      ..drawOval(Rect.fromLTWH(30, 28 + tiefer, 40, 48), _f(_haut));
    if (haar != null) {
      c.drawPath(Path()..moveTo(26, 54 + tiefer)..cubicTo(20, 14 + tiefer, 80, 14 + tiefer, 74, 54 + tiefer)..quadraticBezierTo(68, 40 + tiefer, 58, 38 + tiefer)..quadraticBezierTo(42, 44 + tiefer, 33, 41 + tiefer)..quadraticBezierTo(30, 46 + tiefer, 26, 54 + tiefer)..close(), _f(haar));
    }
  }

  void male(Canvas c) {
    switch (z) {
      case Zeichen.haar:
        final f = haare[wert];
        _kopf(c);
        // Viel Haar, damit man die Farbe auch klein erkennt.
        c
          ..drawPath(Path()..moveTo(22, 70)..cubicTo(8, 8, 92, 8, 78, 70)..quadraticBezierTo(72, 62, 71, 50)..quadraticBezierTo(62, 46, 56, 37)..quadraticBezierTo(44, 48, 30, 50)..quadraticBezierTo(29, 62, 22, 70)..close(), _f(f))
          ..drawPath(Path()..moveTo(34, 28)..quadraticBezierTo(46, 18, 62, 24), _s(Color.lerp(f, const Color(0xFFFFFFFF), 0.4)!, 3));
      case Zeichen.kopf:
        _kopf(c, haar: const Color(0xFF6B4A32), tiefer: 8);
        switch (wert) {
          case 0:
            // Barhäuptig: nur der Wind.
            c
              ..drawPath(Path()..moveTo(12, 20)..quadraticBezierTo(30, 10, 46, 18)..quadraticBezierTo(54, 22, 50, 12), _s(_tinte, 3))
              ..drawPath(Path()..moveTo(60, 10)..quadraticBezierTo(76, 4, 88, 14), _s(_tinte, 3));
          case 1:
            c
              ..drawPath(Path()..moveTo(29, 38)..cubicTo(26, 0, 74, 0, 71, 38)..close(), _f(const Color(0xFF26242E)))
              ..drawRect(const Rect.fromLTWH(29, 30, 42, 7), _f(const Color(0xFF8C2F2A)))
              ..drawPath(Path()..moveTo(14, 36)..quadraticBezierTo(50, 48, 86, 36)..quadraticBezierTo(84, 45, 50, 46)..quadraticBezierTo(16, 45, 14, 36)..close(), _f(const Color(0xFF26242E)));
          case 2:
            c
              ..drawPath(Path()..moveTo(24, 40)..cubicTo(4, 16, 48, 4, 74, 18)..cubicTo(92, 28, 78, 40, 72, 41)..quadraticBezierTo(48, 34, 24, 40)..close(), _f(const Color(0xFF2F6B63)))
              ..drawLine(const Offset(50, 14), const Offset(54, 5), _s(const Color(0xFF2F6B63), 4));
          case _:
            c
              ..drawPath(Path()..moveTo(22, 40)..cubicTo(14, 10, 70, 4, 80, 34)..lineTo(78, 40)..close(), _f(const Color(0xFF8A6B45)))
              ..drawPath(Path()..moveTo(56, 37)..quadraticBezierTo(84, 32, 96, 44)..quadraticBezierTo(78, 42, 58, 44)..close(), _f(const Color(0xFF6A4F31)))
              ..drawPath(Path()..moveTo(36, 16)..lineTo(34, 38)..moveTo(56, 12)..lineTo(58, 38), _s(const Color(0x556A4F31), 2));
        }
      case Zeichen.merkmal:
        switch (wert) {
          case 0:
            _kopf(c, haar: const Color(0xFF6B4A32));
            for (final x in const [40.0, 60.0]) {
              c
                ..drawCircle(Offset(x, 53), 9.5, _f(const Color(0xAAFFFFFF)))
                ..drawCircle(Offset(x, 53), 9.5, _s(_tinte, 3.4));
            }
            c
              ..drawLine(const Offset(49, 52), const Offset(51, 52), _s(_tinte, 3))
              ..drawLine(const Offset(30, 51), const Offset(25, 49), _s(_tinte, 3))
              ..drawLine(const Offset(70, 51), const Offset(75, 49), _s(_tinte, 3));
          case 1 || 2:
            final f = wert == 1 ? const Color(0xFFC4372B) : const Color(0xFFE9B52F), dunkel = Color.lerp(f, const Color(0xFF000000), 0.22)!;
            _kopf(c, haar: const Color(0xFF6B4A32), tiefer: -8);
            c
              ..drawPath(Path()..moveTo(56, 72)..lineTo(74, 70)..lineTo(80, 98)..lineTo(60, 99)..close(), _f(dunkel))
              ..drawPath(Path()..moveTo(26, 64)..quadraticBezierTo(50, 78, 74, 63)..quadraticBezierTo(82, 78, 74, 82)..quadraticBezierTo(50, 94, 26, 82)..quadraticBezierTo(18, 76, 26, 64)..close(), _f(f))
              ..drawPath(Path()..moveTo(32, 76)..quadraticBezierTo(50, 84, 68, 75), _s(dunkel, 2.6));
          case _:
            _kopf(c, haar: const Color(0xFF6B4A32));
            c
              ..save()
              ..translate(50, 57)
              ..rotate(-0.35)
              ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-15, -6, 30, 12), const Radius.circular(6)), _f(const Color(0xFFF5E7C8)))
              ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-15, -6, 30, 12), const Radius.circular(6)), _s(const Color(0xFFB08A58), 1.8))
              ..drawRect(const Rect.fromLTWH(-5, -6, 10, 12), _f(const Color(0xFFDDBE8E)))
              ..restore()
              ..drawCircle(const Offset(41, 47), 2.4, _f(_tinte))
              ..drawCircle(const Offset(60, 47), 2.4, _f(_tinte));
        }
      case Zeichen.gepaeck:
        switch (wert) {
          case 0:
            final stab = _s(const Color(0xFFB98A2E), 3), gitter = Path()..moveTo(22, 82)..lineTo(22, 46)..cubicTo(22, 10, 78, 10, 78, 46)..lineTo(78, 82)..close();
            c
              ..drawPath(gitter, _f(const Color(0x33FFFFFF)))
              ..drawPath(gitter, stab);
            for (final x in const [36.0, 50.0, 64.0]) {
              c.drawPath(Path()..moveTo(x, 82)..lineTo(x, 44)..quadraticBezierTo(x + (50 - x) * 0.3, 26, 50, 19), stab..strokeWidth = 2.2);
            }
            c
              ..drawLine(const Offset(22, 54), const Offset(78, 54), stab)
              ..drawCircle(const Offset(50, 11), 6, _s(const Color(0xFFB98A2E), 3))
              ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 81, 68, 9), const Radius.circular(4)), _f(_leder));
          case 1:
            c
              ..save()
              ..translate(50, 52)
              ..rotate(-0.5)
              ..drawPath(
                Path()..moveTo(-44, 0)..cubicTo(-46, -26, -14, -22, -8, -12)..cubicTo(4, -10, 20, -10, 40, -8)..quadraticBezierTo(47, 0, 40, 8)..cubicTo(20, 10, 4, 10, -8, 12)..cubicTo(-14, 22, -46, 26, -44, 0)..close(),
                _f(const Color(0xFF3A2A24)),
              )
              ..drawPath(Path()..moveTo(-38, 0)..lineTo(40, 0), _s(const Color(0xFF6B5043), 2))
              ..drawPath(Path()..moveTo(-8, -12)..quadraticBezierTo(2, -24, 12, -11), _s(_leder, 4))
              ..drawCircle(const Offset(-22, 0), 3.4, _f(_messing))
              ..drawCircle(const Offset(20, 0), 3, _f(_messing))
              ..restore();
          case 2:
            c
              ..drawPath(Path()..moveTo(20, 44)..lineTo(80, 44)..lineTo(77, 86)..quadraticBezierTo(50, 94, 23, 86)..close(), _f(const Color(0xFFC4576A)))
              ..drawOval(const Rect.fromLTWH(15, 28, 70, 24), _f(const Color(0xFFDE8A97)))
              ..drawOval(const Rect.fromLTWH(15, 33, 70, 20), _s(const Color(0xFFA23E50), 2))
              ..drawPath(Path()..moveTo(30, 38)..quadraticBezierTo(50, -6, 70, 38), _s(const Color(0xFFF5E7C8), 3.6));
            for (final x in const [34.0, 50.0, 66.0]) {
              c.drawLine(Offset(x, 56), Offset(x * 0.94 + 3, 86), _s(const Color(0x66F5E7C8), 5));
            }
            c.drawPath(Path()..moveTo(50, 38)..cubicTo(34, 22, 30, 40, 50, 38)..cubicTo(70, 40, 66, 22, 50, 38)..close(), _f(const Color(0xFFF5E7C8)));
          case _:
            final stoff = const Color(0xFF2F5F8A);
            c
              ..drawPath(Path()..moveTo(50, 16)..lineTo(50, 82)..quadraticBezierTo(50, 94, 39, 94)..quadraticBezierTo(30, 93, 31, 84), _s(_leder, 5))
              ..drawPath(Path()..moveTo(8, 54)..cubicTo(10, 6, 90, 6, 92, 54)..quadraticBezierTo(84, 46, 78, 54)..quadraticBezierTo(64, 45, 50, 54)..quadraticBezierTo(36, 45, 22, 54)..quadraticBezierTo(16, 46, 8, 54)..close(), _f(stoff))
              ..drawPath(Path()..moveTo(50, 18)..quadraticBezierTo(26, 28, 22, 53)..moveTo(50, 18)..quadraticBezierTo(74, 28, 78, 53)..moveTo(50, 18)..lineTo(50, 52), _s(const Color(0x66FFFFFF), 2))
              ..drawCircle(const Offset(50, 15), 3.6, _f(_messing));
        }
      case Zeichen.marotte:
        switch (wert) {
          case 0:
            void note(double x, double y, double g) {
              c
                ..save()
                ..translate(x, y)
                ..scale(g)
                ..drawOval(const Rect.fromLTWH(-9, -6, 17, 12), _f(_tinte))
                ..drawLine(const Offset(7, -1), const Offset(7, -34), _s(_tinte, 3.4))
                ..drawPath(Path()..moveTo(7, -35)..quadraticBezierTo(10, -24, 20, -20)..quadraticBezierTo(16, -12, 15, -10)..quadraticBezierTo(18, -20, 7, -25)..close(), _f(_tinte))
                ..restore();
            }
            note(30, 80, 1.15);
            note(60, 56, 0.95);
            note(26, 36, 0.62);
            c.drawPath(Path()..moveTo(78, 90)..quadraticBezierTo(92, 74, 82, 60), _s(const Color(0xFFC4372B), 3.6));
          case 1:
            final p = Path()..moveTo(8, 90);
            for (var i = 0; i < 5; i++) {
              p
                ..lineTo(8.0 + i * 17, 76.0 - i * 14)
                ..lineTo(25.0 + i * 17, 76.0 - i * 14);
            }
            c
              ..drawPath(p..lineTo(93, 90)..close(), _f(const Color(0xFFB9AE9C)))
              ..drawPath(Path()..moveTo(12, 58)..lineTo(88, -4), _s(_leder, 4));
            for (var i = 0; i < 5; i++) {
              final x = 16.0 + i * 17;
              c.drawLine(Offset(x, 76.0 - i * 14), Offset(x, 55.0 - i * 13.9), _s(_leder, 2.6));
            }
          case 2:
            c
              ..drawLine(const Offset(22, 14), const Offset(66, 66), _s(const Color(0xFFC79A6A), 4.6))
              ..drawLine(const Offset(80, 12), const Offset(36, 66), _s(const Color(0xFFC79A6A), 4.6))
              ..drawCircle(const Offset(22, 14), 4.6, _f(_leder))
              ..drawCircle(const Offset(80, 12), 4.6, _f(_leder))
              ..drawCircle(const Offset(50, 62), 28, _f(const Color(0xFF9C4B78)));
            for (final (a, b) in const [(0.2, 24.0), (0.9, 18.0), (1.6, 25.0), (2.4, 17.0)]) {
              c
                ..save()
                ..translate(50, 62)
                ..rotate(a)
                ..drawArc(Rect.fromCenter(center: Offset.zero, width: 52, height: b), 0, math.pi, false, _s(const Color(0xFFD08BB2), 2.4))
                ..restore();
            }
            c.drawPath(Path()..moveTo(70, 82)..quadraticBezierTo(84, 96, 96, 86), _s(const Color(0xFF9C4B78), 3));
          case _:
            c
              ..drawPath(Path()..moveTo(22, 60)..cubicTo(26, 30, 58, 34, 68, 24)..cubicTo(76, 14, 90, 22, 86, 34)..cubicTo(88, 62, 66, 80, 46, 78)..lineTo(8, 82)..close(), _f(const Color(0xFF8D97A8)))
              ..drawPath(Path()..moveTo(26, 62)..cubicTo(36, 44, 56, 48, 62, 52)..cubicTo(54, 70, 38, 72, 16, 78)..close(), _f(const Color(0xFF6B7587)))
              ..drawPath(Path()..moveTo(66, 32)..quadraticBezierTo(78, 42, 86, 34)..quadraticBezierTo(87, 46, 80, 52)..quadraticBezierTo(70, 46, 66, 32)..close(), _f(const Color(0xFF5E9C86)))
              ..drawPath(Path()..moveTo(86, 26)..lineTo(98, 31)..lineTo(86, 33)..close(), _f(_messing))
              ..drawCircle(const Offset(79, 26), 2.8, _f(const Color(0xFFC4372B)))
              ..drawPath(Path()..moveTo(46, 78)..lineTo(44, 92)..moveTo(56, 76)..lineTo(56, 92)..moveTo(38, 93)..lineTo(50, 93)..moveTo(51, 93)..lineTo(63, 93), _s(const Color(0xFFC4576A), 3));
        }
      case Zeichen.proviant:
        switch (wert) {
          case 0:
            // Eine Lakritzschnecke.
            final p = Path()..moveTo(50, 52);
            for (var i = 0; i <= 80; i++) {
              final a = i / 80 * math.pi * 7, r = 3 + i / 80 * 32;
              p.lineTo(50 + math.cos(a) * r, 52 + math.sin(a) * r);
            }
            c
              ..drawCircle(const Offset(50, 52), 39, _f(const Color(0xFF4A3A44)))
              ..drawPath(p, _s(const Color(0xFF17121A), 7))
              ..drawPath(p, _s(const Color(0x55FFFFFF), 1.4));
          case 1:
            c
              ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(22, 24, 56, 68), const Radius.circular(10)), _f(const Color(0x99CFE3C4)))
              ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 10, 52, 15), const Radius.circular(4)), _f(const Color(0xFFC4372B)));
            for (final (x, y, a) in const [(37.0, 62.0, 0.1), (52.0, 58.0, -0.12), (65.0, 64.0, 0.15)]) {
              c
                ..save()
                ..translate(x, y)
                ..rotate(a)
                ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-6.5, -26, 13, 52), const Radius.circular(7)), _f(const Color(0xFF4F7D35)))
                ..drawCircle(const Offset(-1, -12), 1.6, _f(const Color(0xFF9CBF6A)))
                ..drawCircle(const Offset(2, 2), 1.6, _f(const Color(0xFF9CBF6A)))
                ..drawCircle(const Offset(-2, 14), 1.6, _f(const Color(0xFF9CBF6A)))
                ..restore();
            }
            c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(22, 24, 56, 68), const Radius.circular(10)), _s(const Color(0xFF7FA08A), 3));
          case 2:
            c
              ..drawPath(Path()..moveTo(30, 50)..lineTo(6, 32)..quadraticBezierTo(14, 50, 6, 68)..close(), _f(const Color(0xFF8FD0B4)))
              ..drawPath(Path()..moveTo(70, 50)..lineTo(94, 32)..quadraticBezierTo(86, 50, 94, 68)..close(), _f(const Color(0xFF8FD0B4)))
              ..drawCircle(const Offset(50, 50), 25, _f(const Color(0xFFF7FBF6)))
              ..save()
              ..clipPath(Path()..addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 25)));
            for (var i = 0; i < 4; i++) {
              c
                ..save()
                ..translate(50, 50)
                ..rotate(i * math.pi / 2)
                ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(22, -4, 26, -26)..lineTo(8, -28)..quadraticBezierTo(14, -10, 0, 0)..close(), _f(const Color(0xFF3E9C78)))
                ..restore();
            }
            c
              ..restore()
              ..drawCircle(const Offset(50, 50), 25, _s(const Color(0xFF3E9C78), 3));
          case _:
            c
              ..drawPath(Path()..moveTo(8, 56)..lineTo(78, 20)..quadraticBezierTo(94, 34, 92, 52)..lineTo(8, 58)..close(), _f(const Color(0xFFF6D777)))
              ..drawPath(Path()..moveTo(8, 58)..lineTo(92, 52)..lineTo(92, 80)..lineTo(8, 86)..close(), _f(const Color(0xFFEBB93C)));
            for (final (x, y, r) in const [(30.0, 70.0, 6.5), (56.0, 74.0, 5.0), (74.0, 63.0, 7.0), (44.0, 63.0, 3.2)]) {
              c.drawCircle(Offset(x, y), r, _f(const Color(0xFFC98F24)));
            }
        }
    }
  }

  @override
  bool shouldRepaint(_Bild alt) => alt.z != z || alt.wert != wert;
}

/// Die Feder, an der man die Bande erkennt: schwarz mit weißem Bart und blauem Schimmer. Hundert hoch, unten steckt der Kiel.
void maleFeder(Canvas c) {
  final fahne = Path()..moveTo(18, 88)..cubicTo(2, 52, 14, 14, 40, 0)..cubicTo(46, 26, 42, 62, 22, 88)..close();
  c
    ..drawPath(fahne, Paint()..color = const Color(0xFF171A2A))
    ..save()
    ..clipPath(fahne)
    ..drawPath(Path()..moveTo(18, 92)..cubicTo(14, 62, 20, 34, 30, 16)..cubicTo(34, 40, 30, 70, 22, 92)..close(), Paint()..color = const Color(0xFFF6F2E8))
    ..drawPath(Path()..moveTo(44, 0)..cubicTo(48, 24, 44, 54, 28, 82)..lineTo(34, 84)..lineTo(52, 40)..close(), Paint()..color = const Color(0xFF3C6FB4))
    ..restore()
    ..drawPath(Path()..moveTo(18, 100)..quadraticBezierTo(20, 50, 38, 6), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFB9A888));
}

class Federbild extends StatelessWidget {
  const Federbild({super.key, this.hoehe = 60, this.drehung = 0});
  final double hoehe, drehung;
  @override
  Widget build(BuildContext context) => Transform.rotate(angle: drehung, child: CustomPaint(size: Size(hoehe * 0.52, hoehe), painter: const _Feder()));
}

class _Feder extends CustomPainter {
  const _Feder();
  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..scale(s.height / 100);
    maleFeder(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_Feder alt) => false;
}
