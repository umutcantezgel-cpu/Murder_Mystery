import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Ein Ballsaal von oben: Parkett, Kerzenlicht, Kreidestriche und die Schuhe, um die es geht.
abstract final class Tanzboden {
  static const kreide = Color(0xFFF4EBD8), gold = Color(0xFFFFD27A);
  static const _holz = Color(0xFF9A683A);

  /// Tafelparkett: große Quadrate, darin schräg verflochtene Stäbe.
  static void boden(Canvas c, Size g, double m) {
    final z = MaterialZufall(1764), s = Stift(c, 1764), alles = Offset.zero & g, q = 25.0 * m;
    c.drawRect(alles, Paint()..color = _holz);
    final x0 = (g.width / 2) % q - q * 1.5, y0 = (g.height / 2) % q - q * 1.5;
    for (var x = x0; x < g.width + q; x += q) {
      for (var y = y0; y < g.height + q; y += q) {
        final r = Rect.fromLTWH(x, y, q, q);
        if (!r.overlaps(alles)) continue;
        c
          ..save()
          ..clipRect(r);
        // Unten liegen die Stäbe in die eine Richtung, darüber einzelne in die andere.
        for (final (lage, breite, abstand) in const [(1, 4.42, 4.42), (-1, 4.42, 8.84)]) {
          for (var k = -5; k <= 5; k++) {
            if (lage < 0 && k * abstand.abs() > 24) continue;
            final f = ton(misch(_holz, k.isEven ? const Color(0xFFB27C46) : const Color(0xFF80522B), z.zwischen(0.2, 0.7)), z.zwischen(-0.06, 0.06));
            c
              ..save()
              ..translate(r.center.dx, r.center.dy)
              ..rotate(lage * math.pi / 4)
              ..translate(0, k * abstand * m);
            final stab = Rect.fromCenter(center: Offset.zero, width: q * 1.5, height: breite * m);
            c.drawRect(stab, Paint()..color = f);
            for (var n = 0; n < 5; n++) {
              final h = z.zwischen(-breite / 2, breite / 2) * m, von = z.zwischen(-q * 0.75, q * 0.3);
              c.drawLine(Offset(von, h), Offset(von + z.zwischen(4, 16) * m, h + z.zwischen(-0.2, 0.2) * m), Paint()..strokeWidth = z.zwischen(0.05, 0.16) * m..color = n.isEven ? const Color(0x2A1E0E04) : const Color(0x22FFE0B4));
            }
            c
              ..drawLine(stab.topLeft, stab.topRight, Paint()..strokeWidth = 0.16 * m..color = const Color(0x40FFE2B8))
              ..drawLine(stab.bottomLeft, stab.bottomRight, Paint()..strokeWidth = 0.24 * m..color = const Color(0x70200E03))
              ..restore();
          }
        }
        c.restore();
        // Der Rahmen um jede Tafel.
        final rahmen = Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(r)
          ..addRect(r.deflate(1.9 * m));
        c.drawPath(rahmen, Paint()..shader = LinearGradient(colors: [ton(_holz, -0.2), ton(_holz, -0.34)]).createShader(r));
        s
          ..linie(Path()..addRect(r), const Color(0x99180A02), 0.22 * m)
          ..linie(Path()..addRect(r.deflate(1.9 * m)), const Color(0x77180A02), 0.18 * m)
          ..linie(Path()..addRect(r.deflate(0.3 * m)), const Color(0x22FFE2B8), 0.14 * m);
      }
    }
    // Hundert Kerzen spiegeln sich im Wachs.
    for (var i = 0; i < 16; i++) {
      final o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height)), r = z.zwischen(5, 13) * m;
      c.drawCircle(o, r, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 206, 128, z.zwischen(0.05, 0.13)), const Color(0x00FFCE80)]).createShader(Rect.fromCircle(center: o, radius: r)));
      c.drawOval(Rect.fromCenter(center: o, width: 0.9 * m, height: 1.7 * m), Paint()..blendMode = BlendMode.plus..color = const Color(0x2EFFE6B4)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 * m));
    }
    c.drawRect(alles, Paint()..shader = const RadialGradient(radius: 0.95, colors: [Color(0x14FFD9A0), Color(0x14000000), Color(0xC8100602)], stops: [0, 0.5, 1]).createShader(alles));
  }

  /// Die Sohle eines rechten Schuhs, Spitze nach oben, zehn Einheiten lang.
  static final Path _sohle = Path()
    ..moveTo(0, 5)
    ..cubicTo(-1.7, 5, -1.9, 3.3, -1.55, 1.5)
    ..cubicTo(-1.35, 0.1, -2.0, -1.2, -1.95, -2.8)
    ..cubicTo(-1.9, -4.5, -0.7, -5.4, 0.3, -5.2)
    ..cubicTo(1.8, -4.9, 2.5, -3.0, 2.2, -1.2)
    ..cubicTo(1.95, 0.2, 1.55, 1.0, 1.7, 2.5)
    ..cubicTo(1.85, 4.1, 1.5, 5, 0, 5)
    ..close();

  static void _stelle(Canvas c, Offset o, double dreht, double m, bool links) => c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(dreht)
    ..scale(links ? -m : m, m);

  /// Ein Schuh aus Kreide: dort geht es lang.
  static void umriss(Canvas c, Offset o, double dreht, double m, {required bool links, Color farbe = kreide, double staerke = 0.4, double voll = 0}) {
    _stelle(c, o, dreht, m, links);
    if (voll > 0) c.drawPath(_sohle, Paint()..color = farbe.withValues(alpha: voll));
    c
      ..drawPath(_sohle, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.34..color = farbe.withValues(alpha: staerke))
      ..drawLine(const Offset(-1.45, 1.7), const Offset(1.6, 1.7), Paint()..strokeWidth = 0.22..color = farbe.withValues(alpha: staerke * 0.7))
      ..restore();
  }

  /// Wo ein nasser Stiefel war.
  static void nass(Canvas c, Offset o, double dreht, double m, double a, {required bool links}) {
    _stelle(c, o, dreht, m, links);
    c
      ..drawPath(_sohle, Paint()..color = Color.fromRGBO(28, 16, 8, 0.34 * a)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3))
      ..drawPath(_sohle.shift(const Offset(-0.2, -0.3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = Color.fromRGBO(214, 232, 240, 0.4 * a));
    for (final (x, y, r) in const [(-2.9, -3.6, 0.32), (2.9, 1.2, 0.26), (-2.4, 4.4, 0.2)]) {
      c.drawCircle(Offset(x, y), r, Paint()..color = Color.fromRGBO(200, 222, 232, 0.34 * a));
    }
    c.restore();
  }

  /// Ein Schuh mit einem Bein darin, von oben. [hoch] ist null am Boden und eins mitten im Schritt.
  static void schuh(Canvas c, String art, Offset o, double dreht, double m, {required bool links, double hoch = 0, double wackelt = 0}) {
    final s = Stift(c, 3), g = 1 + hoch * 0.13;
    // Der Schatten bleibt unten.
    _stelle(c, o + Offset(0.6, 0.8) * m * (0.5 + hoch * 2.4), dreht, m, links);
    c
      ..drawPath(_sohle, Paint()..color = Color.fromRGBO(10, 4, 0, 0.5 - hoch * 0.2)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 + hoch))
      ..restore();
    _stelle(c, o, dreht + wackelt * 0.35, m * g, links);
    void leib(Color f, {double glanz = 0.24}) => s.koerper(_sohle, f, h: 0, glanz: glanz, tief: 0.36, kante: 0.22);
    void bein(Color strumpf, {double y = 2.1, double r = 1.25}) {
      c
        ..drawOval(Rect.fromCenter(center: Offset(0.05, y), width: r * 2.3, height: r * 2.8), Paint()..color = const Color(0x88140803))
        ..drawOval(Rect.fromCenter(center: Offset(0.05, y + 0.1), width: r * 1.8, height: r * 2.2), Paint()..shader = RadialGradient(center: const Alignment(-0.4, -0.4), colors: [ton(strumpf, 0.2), strumpf, ton(strumpf, -0.45)]).createShader(Rect.fromCircle(center: Offset(0, y), radius: r * 1.4)));
    }

    switch (art) {
      case 'seide':
        // Hellblaue Seide, ein roter Absatz und eine Rosette aus Silber.
        c.drawPath(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.5, 3.1, 1.6, 5.35), const Radius.circular(1.1))), Paint()..color = const Color(0xFFB03A34));
        leib(const Color(0xFF8DB9DE), glanz: 0.45);
        s
          ..linie(Path()..moveTo(-1.6, 0.4)..quadraticBezierTo(0.1, -0.9, 1.8, 0.2), const Color(0x885A86AE), 0.2)
          ..linie(Path()..moveTo(0.1, -4.8)..lineTo(0.15, -1.6), const Color(0x44FFFFFF), 0.3);
        for (var i = 0; i < 8; i++) {
          s.koerper(ovalPfad(const Offset(0.1, -0.7) + Offset.fromDirection(i * math.pi / 4, 0.72), 0.9, 0.62), const Color(0xFFDDE4EA), h: 0, glanz: 0.5, tief: 0.3, kante: 0.08);
        }
        s.kreis(const Offset(0.1, -0.7), 0.36, const Color(0xFFF7F1DC));
        bein(const Color(0xFFF3EEE4));
      case 'gold':
        leib(const Color(0xFFD9A63C), glanz: 0.6);
        s.linie(Path()..moveTo(-1.5, 0.3)..quadraticBezierTo(0.1, -1.1, 1.8, 0.1), const Color(0xAAFFF2C4), 0.24);
        for (var i = 0; i < 9; i++) {
          s.strich(const Offset(0.1, -2.7) + Offset.fromDirection(i * math.pi / 4.5, 0.55), const Offset(0.1, -2.7) + Offset.fromDirection(i * math.pi / 4.5, 1.25), const Color(0xCCFFF2C4), 0.18);
        }
        s.kreis(const Offset(0.1, -2.7), 0.45, const Color(0xFFFFF0BE));
        bein(const Color(0xFFF6EFD9));
      case 'hausschuh':
        leib(const Color(0xFF7C3B45));
        s
          ..koerper(ovalPfad(const Offset(0.1, 2.1), 3.0, 4.4), const Color(0xFFE6D8BE), h: 0, glanz: 0.2, tief: 0.2, kante: 0.1)
          ..kreis(const Offset(0.2, -3.0), 0.75, const Color(0xFFE6D8BE));
        bein(const Color(0xFFF1E8D8), y: 2.2, r: 1.0);
      default:
        // Reisestiefel. Der linke war heute schon im Wasser.
        final f = links ? const Color(0xFF3B2516) : const Color(0xFF6E4527);
        leib(f, glanz: links ? 0.12 : 0.24);
        s
          ..linie(Path()..moveTo(-1.75, -2.4)..quadraticBezierTo(0.1, -3.4, 2.1, -2.2), ton(f, -0.4), 0.24)
          ..koerper(ovalPfad(const Offset(0.05, 1.9), 3.7, 4.6), ton(f, 0.08), h: 0, glanz: 0.3, tief: 0.4, kante: 0.24);
        for (var i = 0; i < 3; i++) {
          s.strich(Offset(-0.75, -1.7 + i * 0.62), Offset(0.9, -1.55 + i * 0.62), const Color(0xCCD8BE92), 0.2);
        }
        bein(const Color(0xFF5B5F55), y: 1.9, r: 1.35);
        if (links) {
          for (final (x, y, r) in const [(-0.7, -4.0, 0.24), (1.1, -3.7, 0.18), (-1.3, 3.9, 0.2)]) {
            s.kreis(Offset(x, y), r, const Color(0xCCDCEBF2));
          }
        }
    }
    c.restore();
  }

  /// Drei kleine Tänzer aus Messing. Wer dran ist, springt.
  static void taenzer(Canvas c, Offset o, double m, int schlag, double puls) {
    final s = Stift(c, 5), teller = Rect.fromCenter(center: o + Offset(0, 1.6 * m), width: 17 * m, height: 5.4 * m);
    s
      ..metall(Path()..addOval(teller.shift(Offset(0, 1.1 * m))), const Color(0xFF8C6424), h: 0.8 * m, kante: 0.14 * m)
      ..metall(Path()..addOval(teller), const Color(0xFFC9973F), h: 0, kante: 0.14 * m);
    for (var i = 0; i < 3; i++) {
      final an = schlag % 3 == i ? puls : 0.0, p = o + Offset((i - 1) * 5 * m, (i == 1 ? 0.5 : 0) * m), r = 1.15 * m;
      if (an > 0.05) c.drawCircle(p + Offset(0, -2 * m), 4 * m, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 214, 130, 0.55 * an), const Color(0x00FFD682)]).createShader(Rect.fromCircle(center: p + Offset(0, -2 * m), radius: 4 * m)));
      c.drawOval(Rect.fromCenter(center: p + Offset(0, 1.5 * m), width: 3.2 * m, height: 1 * m), Paint()..color = const Color(0x66200E02));
      final q = p + Offset(0, -an * 1.9 * m), f = i == 0 ? const Color(0xFFF1CB72) : const Color(0xFFD9A94C);
      s
        ..metall(
          Path()
            ..moveTo(q.dx - 0.55 * m, q.dy - 2.4 * m)
            ..quadraticBezierTo(q.dx - 0.8 * m, q.dy - 0.8 * m, q.dx - 1.75 * m, q.dy + 1.5 * m)
            ..quadraticBezierTo(q.dx, q.dy + 2.1 * m, q.dx + 1.75 * m, q.dy + 1.5 * m)
            ..quadraticBezierTo(q.dx + 0.8 * m, q.dy - 0.8 * m, q.dx + 0.55 * m, q.dy - 2.4 * m)
            ..close(),
          f,
          h: 0,
          kante: 0.12 * m,
        )
        ..linie(Path()..moveTo(q.dx - 0.5 * m, q.dy - 2.0 * m)..quadraticBezierTo(q.dx - 2.1 * m, q.dy - (2.6 + an) * m, q.dx - 1.5 * m, q.dy - (3.9 + an) * m), f, 0.5 * m)
        ..linie(Path()..moveTo(q.dx + 0.5 * m, q.dy - 2.0 * m)..quadraticBezierTo(q.dx + 2.0 * m, q.dy - 1.4 * m, q.dx + 2.2 * m, q.dy - 0.4 * m), f, 0.5 * m)
        ..metall(kreisPfad(q + Offset(0, -3.5 * m), r), ton(f, 0.12), h: 0, kante: 0.12 * m);
    }
  }
}
