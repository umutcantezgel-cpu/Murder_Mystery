import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../unruh/bild/holz.dart';
import 'reise.dart';

/// Die Kormoran auf See, bei jedem Wetter. Gemalt in 400 mal 200, breiter wird es an den Seiten mehr Meer.
class Schiffbild extends CustomPainter {
  const Schiffbild({this.wetter = Wetter.klar, this.hafen = false});
  final Wetter wetter;

  /// Am Kai, mit Lichtern der Stadt dahinter.
  final bool hafen;

  @override
  void paint(Canvas c, Size s) {
    final e = math.max(s.height / 200, s.width / 640), b = s.width / e, h = s.height / e, unten = h * 0.74, z = math.Random(11), sturm = wetter == Wetter.sturm;
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..scale(e);
    final himmel = switch (wetter) {
      Wetter.sturm => const [Color(0xFF1A242E), Color(0xFF3B4B57), Color(0xFF6C7C80)],
      Wetter.nebel => const [Color(0xFF506870), Color(0xFF8FA5A8), Color(0xFFC5D2CF)],
      Wetter.dunkel => const [Color(0xFF05080F), Color(0xFF0D1A2A), Color(0xFF1C3444)],
      Wetter.masken => const [Color(0xFF1C1238), Color(0xFF53306B), Color(0xFFC06A78)],
      Wetter.klar => const [Color(0xFF0C2B45), Color(0xFF2F6A78), Color(0xFFF0A868)],
    };
    c.drawRect(Rect.fromLTWH(0, 0, b, h), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, unten), himmel, const [0, 0.55, 1]));
    if (wetter != Wetter.nebel && !sturm) {
      final stern = Paint()..color = const Color(0xCCFFF6DC);
      for (var i = 0; i < 46; i++) {
        c.drawCircle(Offset(z.nextDouble() * b, z.nextDouble() * unten * 0.62), 0.4 + z.nextDouble() * 0.8, stern);
      }
      final mond = Offset(b * 0.84, h * 0.2);
      c
        ..drawCircle(mond, 26, Paint()..color = const Color(0x22FFF0C8))
        ..drawCircle(mond, 13, Paint()..color = const Color(0xFFFFF0C8))
        ..drawCircle(mond + const Offset(5, -3), 11.5, Paint()..color = Color.lerp(himmel[0], himmel[1], 0.35)!);
    }
    if (sturm) {
      final wolke = Paint()..color = const Color(0x66202B34);
      for (var i = 0; i < 16; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(z.nextDouble() * b, z.nextDouble() * h * 0.3), width: 90 + z.nextDouble() * 90, height: 26 + z.nextDouble() * 20), wolke);
      }
      c.drawPath(Path()..addPolygon([Offset(b * 0.16, h * 0.14), Offset(b * 0.13, h * 0.36), Offset(b * 0.15, h * 0.36), Offset(b * 0.12, h * 0.6), Offset(b * 0.185, h * 0.31), Offset(b * 0.16, h * 0.31), Offset(b * 0.19, h * 0.14)], true), Paint()..color = const Color(0xFFFFF3B8));
    }
    if (hafen) _stadt(c, b, unten, z);
    // Der Lichtstreif am Horizont.
    c.drawRect(Rect.fromLTWH(0, unten - 1.5, b, 3), Paint()..color = const Color(0x44FFE7B0));
    c.drawRect(Rect.fromLTWH(0, unten, b, h - unten), Paint()..shader = ui.Gradient.linear(Offset(0, unten), Offset(0, h), sturm ? const [Color(0xFF35505A), Color(0xFF0D1E26)] : const [Color(0xFF1F6470), Color(0xFF062029)]));

    c
      ..save()
      ..translate(b * 0.47, unten + 6);
    if (sturm) c.rotate(-0.075);
    _rumpf(c);
    c.restore();

    for (var reihe = 0; reihe < 5; reihe++) {
      final y = unten + 5 + reihe * (h - unten) / 4.6, hoch = (sturm ? 7.0 : 2.2) * (0.7 + reihe * 0.28), lang = 26.0 + reihe * 9;
      final w = Path()..moveTo(-lang, h + 4);
      w.lineTo(-lang, y);
      for (var x = -lang + (reihe * 13 % lang); x < b + lang; x += lang) {
        w
          ..quadraticBezierTo(x + lang * 0.25, y - hoch, x + lang * 0.5, y)
          ..quadraticBezierTo(x + lang * 0.75, y + hoch, x + lang, y);
      }
      w
        ..lineTo(b + lang, h + 4)
        ..close();
      c
        ..drawPath(w, Paint()..color = Color.lerp(sturm ? const Color(0xFF29434D) : const Color(0xFF175560), const Color(0xFF041A22), reihe / 4.4)!.withValues(alpha: 0.86))
        ..drawPath(w, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..color = const Color(0x44DDF2EE));
    }
    if (!sturm && wetter != Wetter.nebel) {
      final licht = Paint()..color = const Color(0x55FFD98A)..strokeWidth = 1.5..strokeCap = StrokeCap.round;
      for (var i = 0; i < 40; i++) {
        final x = b * 0.47 - 130 + z.nextDouble() * 270, y = unten + 12 + z.nextDouble() * (h - unten - 14);
        c.drawLine(Offset(x, y), Offset(x + 5 + z.nextDouble() * 9, y), licht);
      }
    }
    if (wetter == Wetter.nebel) {
      for (var i = 0; i < 6; i++) {
        final y = h * (0.3 + i * 0.12);
        c.drawRect(Rect.fromLTWH(0, y, b, 26), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + 26), const [Color(0x00E6EEEC), Color(0x66E6EEEC), Color(0x00E6EEEC)], const [0, 0.5, 1]));
      }
    }
    c.restore();
  }

  void _stadt(Canvas c, double b, double unten, math.Random z) {
    for (var x = -10.0; x < b; x += 14 + z.nextDouble() * 16) {
      final br = 14 + z.nextDouble() * 18, ho = 16 + z.nextDouble() * 46, r = Rect.fromLTWH(x, unten - ho, br, ho + 2);
      c.drawRect(r, Paint()..color = Color.lerp(const Color(0xFF17303D), const Color(0xFF3A4F5A), z.nextDouble())!);
      c.drawPath(Path()..addPolygon([r.topLeft - const Offset(1, 0), r.topCenter - Offset(0, 5 + z.nextDouble() * 7), r.topRight + const Offset(1, 0)], true), Paint()..color = const Color(0xFF122530));
      for (var fy = r.top + 5; fy < unten - 5; fy += 8) {
        for (var fx = r.left + 3; fx < r.right - 4; fx += 6) {
          if (z.nextInt(3) > 0) c.drawRect(Rect.fromLTWH(fx, fy, 2.4, 3.6), Paint()..color = z.nextInt(2) == 0 ? const Color(0xFFFFD27A) : const Color(0x55FFD27A));
        }
      }
    }
  }

  /// Das Schiff, Kiel bei null, der Bug zeigt nach rechts.
  void _rumpf(Canvas c) {
    const weiss = Color(0xFFF7F0E0), schatten = Color(0xFFCFC3A8), blau = Color(0xFF14343E), koralle = Color(0xFFD9573C), licht = Color(0xFFFFD98A);
    Paint f(Color x) => Paint()..color = x;
    // Rauch aus den Schornsteinen
    for (final (i, x) in const [-52.0, -8.0, 36.0].indexed) {
      // Als eine Wolke gemalt, damit sich die Ballen nicht überlagern.
      final fahne = Path()..fillType = PathFillType.nonZero;
      for (var k = 0; k < 7; k++) {
        fahne.addOval(Rect.fromCenter(center: Offset(x - 5 - k * 11.5, -118 - k * 4.6 - i * 1.5 + (k.isOdd ? 2.5 : 0)), width: 9.0 + k * 5.4, height: 8.0 + k * 3.6));
      }
      c.drawPath(fahne, Paint()..shader = ui.Gradient.linear(Offset(x, -118), Offset(x - 92, -146), const [Color(0x66E6DCC8), Color(0x05E6DCC8)]));
    }
    // Masten und Lichterkette
    final leine = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0xFF3B2B20);
    c
      ..drawLine(const Offset(-104, -44), const Offset(-104, -128), leine..strokeWidth = 1.7)
      ..drawLine(const Offset(92, -44), const Offset(92, -132), leine);
    const kette = [Offset(-150, -38), Offset(-104, -126), Offset(92, -130), Offset(152, -46)];
    for (var i = 0; i < kette.length - 1; i++) {
      final a = kette[i], b = kette[i + 1], w = Path()..moveTo(a.dx, a.dy);
      final knick = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + (i == 1 ? 11 : 5));
      w.quadraticBezierTo(knick.dx, knick.dy, b.dx, b.dy);
      c.drawPath(w, leine..strokeWidth = 0.7);
      final zahl = i == 1 ? 17 : 8;
      for (var k = 1; k < zahl; k++) {
        final t = k / zahl, p = a * (1 - t) * (1 - t) + knick * 2 * t * (1 - t) + b * t * t;
        c
          ..drawCircle(p, 2.6, f(const Color(0x44FFD98A)))
          ..drawCircle(p, 1.1, f(licht));
      }
    }
    // Schornsteine, leicht nach hinten geneigt
    for (final x in const [-52.0, -8.0, 36.0]) {
      final kamin = Path()..addPolygon([Offset(x - 9, -70), Offset(x - 13, -112), Offset(x + 6, -112), Offset(x + 10, -70)], true);
      c
        ..drawPath(kamin, Paint()..shader = ui.Gradient.linear(Offset(x - 13, 0), Offset(x + 10, 0), const [Color(0xFFB8432B), koralle, Color(0xFFF08A66)], const [0, 0.5, 1]))
        ..drawPath(Path()..addPolygon([Offset(x - 13, -112), Offset(x - 12.2, -103), Offset(x + 6.9, -103), Offset(x + 6, -112)], true), f(blau))
        ..drawPath(Path()..addPolygon([Offset(x - 11.4, -96), Offset(x - 11, -92), Offset(x + 8, -92), Offset(x + 7.6, -96)], true), f(weiss));
    }
    // Aufbauten in drei Decks
    for (final (l, r, o, u) in const [(-96.0, 78.0, -58.0, -44.0), (-84.0, 66.0, -71.0, -58.0), (44.0, 78.0, -84.0, -71.0)]) {
      final deck = Rect.fromLTRB(l, o, r, u);
      c
        ..drawRect(deck, Paint()..shader = ui.Gradient.linear(deck.topLeft, deck.bottomLeft, const [weiss, schatten]))
        ..drawRect(Rect.fromLTWH(l - 3, o - 1.6, r - l + 6, 2), f(const Color(0xFFFFFFFF)));
      for (var x = l + 6; x < r - 5; x += 8.6) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, o + 4, 4.8, 5.4), const Radius.circular(1)), f((x * 7).floor() % 5 == 0 ? const Color(0xFF6A7E84) : licht));
      }
    }
    // Rettungsboote, in einem hängen Gardinen, und jemand schaut heraus.
    for (final (i, x) in const [-78.0, -30.0, 14.0].indexed) {
      c
        ..drawLine(Offset(x - 9, -72), Offset(x - 9, -82), leine..strokeWidth = 0.9)
        ..drawLine(Offset(x + 13, -72), Offset(x + 13, -82), leine);
      if (i == 0) {
        c
          ..drawRect(Rect.fromLTWH(x - 6, -88, 16, 8), f(const Color(0xFF2A1B12)))
          ..drawCircle(Offset(x + 2, -83.4), 3.1, f(const Color(0xFFE8C2A4)))
          ..drawArc(Rect.fromCircle(center: Offset(x + 2, -84), radius: 3.4), math.pi, math.pi, true, f(const Color(0xFF5A3B1E)))
          ..drawCircle(Offset(x + 0.9, -83), 0.45, f(const Color(0xFF17131A)))
          ..drawCircle(Offset(x + 3.1, -83), 0.45, f(const Color(0xFF17131A)))
          ..drawPath(Path()..addPolygon([Offset(x - 6, -89), Offset(x + 2, -89), Offset(x - 4, -80), Offset(x - 6, -80)], true), f(const Color(0xFFE88F7A)))
          ..drawPath(Path()..addPolygon([Offset(x + 10, -89), Offset(x + 2, -89), Offset(x + 8, -80), Offset(x + 10, -80)], true), f(const Color(0xFFE88F7A)));
      }
      c.drawPath(
        Path()
          ..moveTo(x - 12, -80)
          ..lineTo(x + 16, -80)
          ..quadraticBezierTo(x + 13, -72.6, x + 6, -72.6)
          ..lineTo(x - 2, -72.6)
          ..quadraticBezierTo(x - 9, -72.6, x - 12, -80)
          ..close(),
        f(i == 0 ? const Color(0xFFF3C25A) : weiss),
      );
    }
    // Rumpf
    final rumpf = Path()
      ..moveTo(-152, -42)
      ..lineTo(156, -46)
      ..quadraticBezierTo(142, -20, 132, 8)
      ..lineTo(-128, 8)
      ..quadraticBezierTo(-150, -10, -152, -42)
      ..close();
    c
      ..drawPath(rumpf, Paint()..shader = ui.Gradient.linear(const Offset(0, -46), const Offset(0, 8), const [Color(0xFF1F4C58), blau, Color(0xFF08181E)], const [0, 0.5, 1]))
      ..save()
      ..clipPath(rumpf)
      ..drawPath(Path()..addPolygon(const [Offset(-160, -42), Offset(160, -47), Offset(160, -41.5), Offset(-160, -37)], true), f(weiss))
      ..drawRect(const Rect.fromLTRB(-160, -2, 160, 9), f(const Color(0xFF8C3322)))
      ..restore();
    for (var x = -132.0; x < 128; x += 11) {
      final p = Offset(x, -24 - x * 0.012);
      c
        ..drawCircle(p, 2.7, f(Holz.messing))
        ..drawCircle(p, 1.9, f((x.round() * 3) % 7 == 0 ? const Color(0xFF223A42) : licht));
    }
    // Der Name am Bug und der Kormoran als Zeichen
    c.drawPath(
      Path()
        ..moveTo(112, -34)
        ..quadraticBezierTo(120, -38, 126, -31)
        ..lineTo(131, -32)
        ..lineTo(126.5, -29)
        ..quadraticBezierTo(122, -24, 114, -26)
        ..lineTo(107, -23)
        ..quadraticBezierTo(109, -31, 112, -34)
        ..close(),
      f(weiss),
    );
    // Die Bugwelle
    final gischt = Paint()..color = const Color(0xBBF2FBF8);
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(136 - i * 3.4, 5 + (i.isEven ? 0 : 2)), 3.4 - i * 0.25, gischt);
    }
  }

  @override
  bool shouldRepaint(Schiffbild alt) => alt.wetter != wetter || alt.hafen != hafen;
}
