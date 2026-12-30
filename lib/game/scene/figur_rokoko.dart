part of 'figur_rig.dart';

/// Dieselben Perücken, Hüte und Masken wie im Porträt, klein für die Karte.
extension _Rokoko on FigurRig {
  static const _tresse = Color(0xFFE0B65A), _schwarz = Color(0xFF1D1A24), _puder = Color(0xFFE6DED6);

  void _rolle(Canvas c, Offset o, double breite, double dicke, double winkel, Color f) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(winkel);
    final p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: breite, height: dicke), Radius.circular(dicke / 2)));
    _umriss(c, p, f, 1.0);
    c.drawPath(p, Paint()..shader = Gradient.linear(Offset(0, -dicke / 2), Offset(0, dicke / 2), [shade(f, 0.34), f, shade(f, -0.26)], const [0, 0.5, 1]));
    c.restore();
  }

  /// Hinter dem Kopf: Beutel mit Schleife oder zwei Locken.
  void _perueckeHinten(Canvas c, Offset k, double r, _Pose p) {
    if (p.front <= -0.15) return;
    final a = p.a, f = _puder, s = p.seite;
    if (a.weiblich) {
      for (final d in const [-1.0, 1.0]) {
        for (var i = 3; i >= 0; i--) {
          _rolle(c, k.translate(d * r * 0.96 - s * r * 0.3, r * 0.5 + i * 2.7), 4.2, 3.2, 0, f);
        }
      }
      return;
    }
    if (p.seiteAbs <= 0.3) return;
    _beutel(c, Offset(k.dx - s.sign * r * 1.02, k.dy + r * 0.7), 0.8);
  }

  /// Der schwarze Haarbeutel mit Schleife.
  void _beutel(Canvas c, Offset o, double g) {
    final beutel = Path()
      ..moveTo(o.dx - 1.6 * g, o.dy)
      ..cubicTo(o.dx - 3.6 * g, o.dy + 4, o.dx - 2.6 * g, o.dy + 7 * g, o.dx, o.dy + 7 * g)
      ..cubicTo(o.dx + 2.6 * g, o.dy + 7 * g, o.dx + 3.6 * g, o.dy + 4, o.dx + 1.6 * g, o.dy)
      ..close();
    c.drawPath(beutel, Paint()..color = _schwarz);
    for (final d in const [-1.0, 1.0]) {
      c.drawOval(Rect.fromCenter(center: o.translate(d * 2.6 * g, 0.2), width: 4.4 * g, height: 2.8 * g), Paint()..color = shade(_schwarz, 0.16));
    }
    c.drawCircle(o, 0.9 * g, Paint()..color = shade(_schwarz, 0.3));
  }

  void _peruecke(Canvas c, Offset k, double r, _Pose p) {
    final a = p.a, f = _puder, s = p.seite, vorn = p.front > -0.15, dame = a.weiblich;
    double hx(double x) => k.dx + (x * (1 - 0.18 * p.seiteAbs) + s * 0.3) * r;
    final hut = a.hut != 'none', hoch = r * (dame ? 2.5 : hut ? 1.2 : 1.62);
    final form = Path()
      ..moveTo(k.dx - r * 1.0, k.dy + r * 0.1)
      ..cubicTo(k.dx - r * (dame ? 1.44 : 1.2), k.dy - r * 0.9, k.dx - r * (dame ? 1.2 : 0.8), k.dy - hoch, k.dx - s * r * 0.1, k.dy - hoch)
      ..cubicTo(k.dx + r * (dame ? 1.2 : 0.8), k.dy - hoch, k.dx + r * (dame ? 1.44 : 1.2), k.dy - r * 0.9, k.dx + r * 1.0, k.dy + r * 0.1);
    if (vorn) {
      form
        ..lineTo(hx(0.82), k.dy - r * 0.26)
        ..quadraticBezierTo(hx(0.6), k.dy - r * 0.84, hx(0.0), k.dy - r * 0.76)
        ..quadraticBezierTo(hx(-0.6), k.dy - r * 0.84, hx(-0.82), k.dy - r * 0.26);
    } else {
      form.quadraticBezierTo(k.dx, k.dy + r * 1.24, k.dx - r * 1.0, k.dy + r * 0.1);
    }
    form.close();
    _umriss(c, form, f, 1.4);
    c.drawPath(form, _haarfarbe(k, r, f));
    c.save();
    c.clipPath(form);
    for (final x in const [-0.8, -0.45, -0.1, 0.3, 0.7]) {
      c.drawPath(
        Path()
          ..moveTo(hx(x), k.dy - (vorn ? r * 0.5 : -r * 0.8))
          ..quadraticBezierTo(hx(x * 1.2), k.dy - hoch * 0.6, hx(x * 0.6), k.dy - hoch),
        _linie(withAlpha(shade(f, -0.4), 0.45), 0.5),
      );
    }
    c.drawOval(Rect.fromCenter(center: Offset(k.dx - r * 0.4, k.dy - hoch * 0.72), width: r * 0.8, height: r * 0.5), Paint()..color = const Color(0x44FFFFFF));
    c.restore();
    for (final d in const [-1.0, 1.0]) {
      if (p.seiteAbs > 0.45 && d != -s.sign && !dame) continue;
      final x = p.seiteAbs > 0.45 && !dame ? k.dx - s.sign * r * 0.34 : k.dx + d * r * 1.02 - s * r * (p.seiteAbs > 0.45 ? 0.4 : 0.1);
      if (dame) {
        for (var i = 0; i < 3; i++) {
          _rolle(c, Offset(x, k.dy - r * 1.3 + i * 4.0), 5.8, 3.5, d * (0.4 - i * 0.16), f);
        }
      } else {
        for (var i = 0; i < 2; i++) {
          _rolle(c, Offset(x, k.dy + r * 0.02 + i * 3.1), 5.4, 2.9, d * 0.1, f);
        }
      }
    }
    if (dame) {
      for (var i = 0; i <= 6; i++) {
        final t = i / 6;
        c.drawCircle(Offset(k.dx - r * 0.7 + t * r * 1.4, k.dy - r * 1.5 + math.sin(t * math.pi) * 2.6), 0.62, Paint()..color = const Color(0xFFFBF5EA));
      }
    } else if (!vorn) {
      _beutel(c, Offset(k.dx, k.dy + r * 0.74), 1);
    }
  }

  /// Dreispitz, Ursprung in der Kopfmitte.
  void _dreispitz(Canvas c, _Pose p, Color f) {
    final s = p.seite;
    final kuppe = Path()
      ..moveTo(-6.4, -3.4)
      ..cubicTo(-6.4, -11, 6.4, -11, 6.4, -3.4)
      ..close();
    _umriss(c, kuppe, f, 1.3);
    c.drawPath(kuppe, Paint()..color = shade(f, -0.2));
    final x = s * 4.4;
    final krempe = Path()
      ..moveTo(-12.4 + s * 1.6, -5.8)
      ..quadraticBezierTo(-5 + x * 0.5, -8.0, x, -10.4)
      ..quadraticBezierTo(5 + x * 0.5, -8.0, 12.4 + s * 1.6, -5.8)
      ..quadraticBezierTo(6.4 + x * 0.6, -1.4, x, -0.8)
      ..quadraticBezierTo(-6.4 + x * 0.6, -1.4, -12.4 + s * 1.6, -5.8)
      ..close();
    _umriss(c, krempe, f, 1.4);
    c.drawPath(krempe, Paint()..shader = Gradient.linear(const Offset(-10, -9), const Offset(10, 0), [shade(f, 0.24), f, shade(f, -0.28)], const [0, 0.5, 1]));
    c.drawPath(
      Path()
        ..moveTo(-11.8 + s * 1.6, -5.9)
        ..quadraticBezierTo(-5 + x * 0.5, -7.6, x, -9.8)
        ..quadraticBezierTo(5 + x * 0.5, -7.6, 11.8 + s * 1.6, -5.9),
      _linie(_tresse, 0.9),
    );
    if (p.front > -0.15) c.drawCircle(Offset(-5.4 + x * 0.6, -5.0), 1.5, Paint()..color = const Color(0xFF8C2440));
    if (p.front > -0.15) c.drawCircle(Offset(-5.4 + x * 0.6, -5.0), 0.7, Paint()..color = _tresse);
  }

  void _rokokoRumpf(Canvas c, _Pose p, double m, double saum) {
    final z = p.a.gewand.zier, sY = p.schulterY, k = 0.5 + 0.5 * p.frontAbs, vorn = p.front > -0.15;
    if (z.contains(Zier.tressen)) {
      if (vorn) {
        for (final s in const [-1.0, 1.0]) {
          c.drawPath(
            Path()
              ..moveTo(m + s * 3.4 * k, sY - 1)
              ..quadraticBezierTo(m + s * 2.2 * k, p.tailleY, m + s * 3.4 * k, saum + 2),
            _linie(_tresse, 0.9),
          );
          for (var i = 0; i < 4; i++) {
            c.drawLine(Offset(m + s * 3.4 * k, sY + 3 + i * 3.4), Offset(m + s * 5.8 * k, sY + 2.8 + i * 3.4), _linie(_tresse, 0.6));
          }
        }
      }
      c.drawLine(Offset(-14, saum - 0.6), Offset(14, saum - 0.6), _linie(_tresse, 0.9));
    }
  }

  /// Spitze und umgehängte Masken, über Kragen und Revers.
  void _rokokoHals(Canvas c, _Pose p, double m) {
    final z = p.a.gewand.zier, sY = p.schulterY, k = 0.5 + 0.5 * p.frontAbs;
    if (z.contains(Zier.jabot)) {
      for (var i = 2; i >= 0; i--) {
        final o = Path()..addOval(Rect.fromCenter(center: Offset(m, sY + 0.6 + i * 2.3), width: (4.4 + i * 1.3) * k, height: 3.3));
        c.drawPath(o, _linie(const Color(0x667A6F80), 0.7));
        c.drawPath(o, Paint()..color = const Color(0xFFF7F2E8));
      }
    }
    if (z.contains(Zier.halsmaske)) {
      final o = Offset(m, sY + 6.6);
      c.drawLine(Offset(m - 3 * k, sY - 2), o.translate(-2 * k, -2), _linie(const Color(0xFFA82B45), 0.7));
      c.drawLine(Offset(m + 3 * k, sY - 2), o.translate(2 * k, -2), _linie(const Color(0xFFA82B45), 0.7));
      final maske = Path()..addOval(Rect.fromCenter(center: o, width: 5.6 * k, height: 7));
      _umriss(c, maske, const Color(0xFFF7F3EC), 0.9);
      c.drawPath(maske, Paint()..color = const Color(0xFFFAF6EF));
      for (final s in const [-1.0, 1.0]) {
        c.drawOval(Rect.fromCenter(center: o.translate(s * 1.3 * k, -0.7), width: 1.5 * k, height: 0.9), Paint()..color = const Color(0xFF201820));
      }
      c.drawCircle(o.translate(0, 1.9), 0.5, Paint()..color = const Color(0xFFB02A38));
    }
    if (z.contains(Zier.schnabelmaske)) {
      final v = p.seite < -0.2 ? -1.0 : 1.0, o = Offset(m, sY + 3.4);
      final form = Path()
        ..moveTo(o.dx - v * 3.4, o.dy - 2)
        ..quadraticBezierTo(o.dx, o.dy - 4, o.dx + v * 3, o.dy - 1.4)
        ..quadraticBezierTo(o.dx + v * 7, o.dy + 1.2, o.dx + v * 8.6, o.dy + 5.6)
        ..quadraticBezierTo(o.dx + v * 4, o.dy + 3.4, o.dx, o.dy + 3.2)
        ..quadraticBezierTo(o.dx - v * 3.6, o.dy + 2, o.dx - v * 3.4, o.dy - 2)
        ..close();
      _umriss(c, form, const Color(0xFFE8DDC6), 0.9);
      c.drawPath(form, Paint()..color = const Color(0xFFE8DDC6));
      for (final x in const [-1.4, 1.4]) {
        c.drawCircle(o.translate(v * x, -0.8), 1.1, Paint()..color = const Color(0xFF8A6424));
        c.drawCircle(o.translate(v * x, -0.8), 0.7, Paint()..color = const Color(0xFF35464A));
      }
    }
  }

  void _rokokoKopf(Canvas c, _Pose p, Offset k, double r) {
    final z = p.a.gewand.zier, v = p.seite > 0.3 ? -1.0 : 1.0;
    void feder(Offset fuss, Offset d, Color f) {
      final spitze = fuss + d, q = Offset(-d.dy, d.dx) / d.distance * 1.7;
      final form = Path()
        ..moveTo(fuss.dx, fuss.dy)
        ..quadraticBezierTo(fuss.dx + d.dx * 0.5 + q.dx * 1.4, fuss.dy + d.dy * 0.5 + q.dy * 1.4, spitze.dx + q.dx * 0.6, spitze.dy + q.dy * 0.6)
        ..quadraticBezierTo(spitze.dx - q.dx * 1.4, spitze.dy - q.dy, fuss.dx + d.dx * 0.5 - q.dx, fuss.dy + d.dy * 0.5 - q.dy)
        ..close();
      _umriss(c, form, f, 0.9);
      c.drawPath(form, Paint()..color = f);
      c.drawLine(fuss, Offset.lerp(fuss, spitze, 0.85)!, _linie(withAlpha(shade(f, -0.45), 0.7), 0.4));
    }

    if (z.contains(Zier.gesichtsmaske)) {
      // Schwarze Kapuze, weißes Gesicht. Von hinten sieht man nur die Kapuze.
      const stoff = Color(0xFF1D1A22);
      final haube = Path()
        ..moveTo(k.dx - r * 1.28, k.dy + r * 1.25)
        ..cubicTo(k.dx - r * 1.95, k.dy - r * 0.4, k.dx - r * 1.2, k.dy - r * 1.72, k.dx, k.dy - r * 1.75)
        ..cubicTo(k.dx + r * 1.2, k.dy - r * 1.72, k.dx + r * 1.95, k.dy - r * 0.4, k.dx + r * 1.28, k.dy + r * 1.25)
        ..quadraticBezierTo(k.dx, k.dy + r * 2.15, k.dx - r * 1.28, k.dy + r * 1.25)
        ..close();
      _umriss(c, haube, stoff, 0.9);
      c.drawPath(haube, Paint()..color = stoff);
      c.drawArc(Rect.fromCenter(center: k.translate(-r * 0.1, -r * 0.2), width: r * 2.1, height: r * 2.3), 3.5, 1.3, false, _linie(const Color(0x55A79CB8), 0.7));
      if (p.front > -0.15) {
        final x = p.seite * r * 0.62, b = r * (0.62 + 0.28 * p.frontAbs), o = k.translate(x, r * 0.1);
        final gesicht = Path()
          ..moveTo(o.dx, o.dy - r * 1.12)
          ..cubicTo(o.dx + b, o.dy - r * 1.1, o.dx + b * 1.15, o.dy - r * 0.1, o.dx + b * 0.86, o.dy + r * 0.5)
          ..quadraticBezierTo(o.dx + b * 0.4, o.dy + r * 1.1, o.dx, o.dy + r * 1.12)
          ..quadraticBezierTo(o.dx - b * 0.4, o.dy + r * 1.1, o.dx - b * 0.86, o.dy + r * 0.5)
          ..cubicTo(o.dx - b * 1.15, o.dy - r * 0.1, o.dx - b, o.dy - r * 1.1, o.dx, o.dy - r * 1.12)
          ..close();
        c.drawPath(gesicht, Paint()..color = const Color(0xFFF8F4EC));
        c.drawPath(gesicht, _linie(const Color(0xFFB9AE9E), 0.4));
        for (final s in const [-1.0, 1.0]) {
          c.drawOval(Rect.fromCenter(center: o.translate(s * b * 0.44, -r * 0.14), width: b * 0.52, height: r * 0.26), Paint()..color = const Color(0xFF17121A));
        }
        c
          ..drawLine(o.translate(p.seite * 0.8, -r * 0.1), o.translate(p.seite * 1.4, r * 0.34), _linie(const Color(0xFFC9BFB0), 0.6))
          ..drawLine(o.translate(-b * 0.24, r * 0.68), o.translate(b * 0.24, r * 0.68), _linie(const Color(0xFFA79A8A), 0.6));
      }
    }
    if (z.contains(Zier.federputz)) {
      final o = k.translate(v * r * 0.4 - p.seite * r * 0.3, -r * 2.2);
      feder(o, Offset(v * 5, -6.4), const Color(0xFFF3C9A8));
      feder(o, Offset(v * -3.4, -6.2), const Color(0xFFE88F6A));
      feder(o, Offset(v * 0.8, -8), const Color(0xFFFBF3E8));
      c.drawCircle(o, 1.1, Paint()..color = _tresse);
    }
    if (z.contains(Zier.schreibfeder)) {
      final o = k.translate(-p.seite * 2.4, -r * 1.15);
      feder(o, Offset(v * 6.4, -6), const Color(0xFFF4EDDF));
      feder(o, Offset(v * -5, -6.2), const Color(0xFF8A5FC0));
    }
  }
}
