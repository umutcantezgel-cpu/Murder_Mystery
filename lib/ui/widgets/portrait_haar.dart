part of 'portrait.dart';

/// Haare und Kopfbedeckung der Büste.
extension _PortraetHaar on PortraitPainter {
  /// Sehr dunkles Haar leicht anheben, damit Strähnen sichtbar bleiben.
  Color _haarTon(FigurAussehen a) {
    // Unter dem Puder ist jedes Haar gleich hell, die Brauen behalten ihre Farbe.
    if (a.frisur == Frisur.peruecke) return const Color(0xFFE3DBD3);
    final l = luminance(a.haar);
    return l > 0.16 ? a.haar : mix(a.haar, const Color(0xFF6A5A66), (0.16 - l) * 0.9);
  }

  Paint _haarFarbe(FigurAussehen a, Rect r) {
    final f = _haarTon(a);
    return Paint()
      ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [shade(f, 0.22), f, shade(f, -0.38)], const [0, 0.42, 1]);
  }

  /// Füllt [form] mit Haar und kämmt Strähnen von der Kurve [von] zur Kurve
  /// [nach] (je drei Punkte); [bauch] wölbt sie.
  void _kamm(
    Canvas c,
    FigurAussehen a,
    _Masse m,
    Path form,
    (Offset, Offset, Offset) von,
    (Offset, Offset, Offset) nach, {
    Offset bauch = Offset.zero,
    int zahl = 30,
    double glanz = 0.45,
    bool kante = true,
  }) {
    final f = _haarTon(a);
    if (_fein) return _straehnen(c, a, m, form, von, nach, bauch: bauch, glanz: glanz);
    if (kante) c.drawPath(form, _stift(shade(f, -0.62).withValues(alpha: 0.8), 0.9));
    c.drawPath(form, _haarFarbe(a, form.getBounds()));
    c.save();
    c.clipPath(form);
    for (var i = 0; i <= zahl; i++) {
      final t = i / zahl;
      final z = ((a.variante >> (i % 13)) + i * 7) % 5;
      final p = _aufKurve(von.$1, von.$2, von.$3, t), q = _aufKurve(nach.$1, nach.$2, nach.$3, t);
      final k = Offset.lerp(p, q, 0.5)! + bauch * (0.7 + z * 0.12);
      final s = Path()
        ..moveTo(p.dx, p.dy)
        ..quadraticBezierTo(k.dx, k.dy, q.dx, q.dy);
      final hell = z == 1 || z == 3;
      c.drawPath(s, _stift((hell ? shade(f, 0.34) : shade(f, -0.5)).withValues(alpha: hell ? 0.32 * (1.35 - t) : 0.38), 0.3 + z * 0.11));
      // Glanzband quer über die Strähnen, links am hellsten.
      if (glanz > 0 && z != 2 && t < 0.72) {
        final g1 = _aufKurve(p, k, q, 0.34 + z * 0.02), g2 = _aufKurve(p, k, q, 0.56 - z * 0.02);
        c.drawLine(g1, g2, _stift(shade(f, 0.62).withValues(alpha: glanz * (0.85 - t) * 0.75), 0.75));
      }
    }
    c.restore();
  }

  bool _verdeckt(FigurAussehen a) => a.hut == 'kopftuch';

  /// Hinter Hals und Schultern.
  void _haarHinten(Canvas c, FigurAussehen a, _Masse m) {
    if (_verdeckt(a) || a.hochgesteckt) return;
    if (a.frisur == Frisur.peruecke) return _peruckeHinten(c, a, m);
    final b = m.b, o = m.oben;
    final f = _haarTon(a);
    final dunkel = Paint()..shader = ui.Gradient.linear(Offset(50 - b, 40), Offset(50 + b, 84), [shade(f, -0.22), shade(f, -0.52)]);
    switch (a.frisur) {
      case Frisur.lang:
        c.drawPath(
          Path()
            ..moveTo(50 - b * 1.12, o + 10)
            ..cubicTo(50 - b * 1.6, 52, 50 - b * 1.3, 66, 50 - b * 1.62, 84)
            ..lineTo(50 + b * 1.62, 84)
            ..cubicTo(50 + b * 1.3, 66, 50 + b * 1.6, 52, 50 + b * 1.12, o + 10)
            ..close(),
          dunkel,
        );
      case Frisur.seitenscheitel when a.weiblich:
        c.drawPath(
          Path()
            ..moveTo(50 - b * 1.1, o + 8)
            ..cubicTo(50 - b * 1.42, 46, 50 - b * 1.32, 60, 50 - b * 0.98, 67)
            ..lineTo(50 + b * 0.98, 67)
            ..cubicTo(50 + b * 1.32, 60, 50 + b * 1.42, 46, 50 + b * 1.1, o + 8)
            ..close(),
          dunkel,
        );
      case Frisur.locken when a.weiblich:
        if (_fein) return _lockenHinten(c, a, m);
        for (final p in _lockenPunkte(a, m, hinten: true)) {
          c.drawCircle(p, 5.4, dunkel);
        }
      default:
        break;
    }
  }

  void _haarVorn(Canvas c, FigurAussehen a, _Masse m) {
    if (_verdeckt(a)) return;
    final b = m.b, o = m.oben;
    if (a.hochgesteckt) {
      _hochgesteckt(c, a, m);
      return;
    }
    switch (a.frisur) {
      case Frisur.glatze:
        _kranz(c, a, m);
      case Frisur.peruecke:
        _perucke(c, a, m);
      case Frisur.locken:
        _locken(c, a, m);
      case Frisur.lang:
        _lang(c, a, m);
      case Frisur.zopf:
        _zopf(c, a, m);
      case Frisur.zurueck:
        // Nach hinten gelegt, hoher Ansatz mit Spitze in der Mitte.
        final form = Path()
          ..moveTo(50 - b - 0.7, m.augenY - 0.5)
          ..cubicTo(50 - b * 1.2, o + 6, 50 - b * 0.82, o - 5.4, 50 - 1, o - 5.6)
          ..cubicTo(50 + b * 0.86, o - 5.4, 50 + b * 1.2, o + 6, 50 + b + 0.7, m.augenY - 0.5)
          ..lineTo(50 + b - 1.4, m.augenY - 1.6)
          ..cubicTo(50 + b * 0.92, o + 11, 50 + b * 0.62, o + 5.4, m.mitte + 2.2, o + 6.6)
          ..quadraticBezierTo(m.mitte, o + 8.4, m.mitte - 2.2, o + 6.6)
          ..cubicTo(50 - b * 0.62, o + 5.4, 50 - b * 0.92, o + 11, 50 - b + 1.4, m.augenY - 1.6)
          ..close();
        _kamm(c, a, m, form, (Offset(50 - b, m.augenY - 5), Offset(50, o - 1.5), Offset(50 + b, m.augenY - 5)), (Offset(50 - b * 1.0, o + 6), Offset(50, o - 11), Offset(50 + b * 1.0, o + 6)), bauch: const Offset(0.4, -0.4), zahl: 34, glanz: 0.7);
      case Frisur.kurz:
        // Kurz und dicht, oben leicht aufgestellt.
        final form = Path()
          ..moveTo(50 - b - 0.7, m.augenY + 0.6)
          ..cubicTo(50 - b * 1.14, o + 9, 50 - b * 0.96, o - 1.5, 50 - b * 0.55, o - 4.0);
        for (var i = 0; i < 7; i++) {
          final x = 50 - b * 0.55 + (i + 1) * b * 1.18 / 7;
          final y = o - 4.4 - math.sin((i + 1) / 8 * math.pi) * 1.3 + (i > 4 ? (i - 4) * 0.9 : 0);
          form.quadraticBezierTo(x - b * 0.1, y - 1.5, x, y);
        }
        form
          ..cubicTo(50 + b * 1.0, o - 0.5, 50 + b * 1.14, o + 9, 50 + b + 0.7, m.augenY + 0.6)
          ..lineTo(50 + b - 1.7, m.augenY + 0.2)
          ..cubicTo(50 + b * 0.92, o + 13, 50 + b * 0.86, o + 9.6, 50 + b * 0.6, o + 8.0)
          ..quadraticBezierTo(m.mitte + 2, o + 6.2, m.mitte - 1, o + 7.2)
          ..quadraticBezierTo(50 - b * 0.62, o + 6.8, 50 - b * 0.78, o + 10.5)
          ..quadraticBezierTo(50 - b * 0.88, o + 14, 50 - b + 1.7, m.augenY + 0.2)
          ..close();
        _kamm(c, a, m, form, (Offset(50 - b * 1.05, m.augenY), Offset(50 - 2, o - 2.5), Offset(50 + b * 1.05, m.augenY)), (Offset(50 - b * 0.9, o + 4), Offset(50 + 4, o - 13), Offset(50 + b * 1.15, o + 4)), bauch: const Offset(-0.8, -0.2), zahl: 38, glanz: 0.4);
      case Frisur.seitenscheitel:
        a.weiblich ? _bob(c, a, m) : _scheitel(c, a, m);
    }
  }

  void _scheitel(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben;
    final sx = 50 - b * 0.42;
    // Kurze Seite links vom Scheitel, darüber die Tolle nach rechts. Die Seite reicht unter die Tolle,
    // sonst klafft oben am Scheitel eine Kerbe.
    final links = Path()
      ..moveTo(50 - b - 0.7, m.augenY + 0.4)
      ..cubicTo(50 - b * 1.18, o + 8, 50 - b * 1.02, o - 2.2, sx + 3.4, o - 4.4)
      ..lineTo(sx + 2, o + 6)
      ..quadraticBezierTo(50 - b * 0.8, o + 8.5, 50 - b * 0.86, o + 13)
      ..lineTo(50 - b + 1.7, m.augenY)
      ..close();
    _kamm(c, a, m, links, (Offset(sx, o - 2), Offset(50 - b * 0.7, o + 1), Offset(50 - b * 0.9, o + 9)), (Offset(50 - b * 0.55, o + 7), Offset(50 - b, o + 12), Offset(50 - b * 1.02, m.augenY)), zahl: 14, glanz: 0.3);
    final tolle = Path()
      ..moveTo(sx - 0.6, o + 5.8)
      ..cubicTo(sx - 1.6, o - 1, sx + 1.6, o - 6.6, 50 + b * 0.22, o - 6.4)
      ..cubicTo(50 + b * 0.9, o - 6.0, 50 + b * 1.24, o + 4, 50 + b + 0.7, m.augenY + 0.4)
      ..lineTo(50 + b - 1.7, m.augenY)
      ..quadraticBezierTo(50 + b * 0.92, o + 13.5, 50 + b * 0.76, o + 10.4)
      ..cubicTo(50 + b * 0.4, o + 9.4, 50 - b * 0.1, o + 8.8, sx - 0.6, o + 5.8)
      ..close();
    _kamm(c, a, m, tolle, (Offset(sx - 0.4, o + 5), Offset(sx - 0.4, o - 1), Offset(sx + 4, o - 6)), (Offset(50 + b * 0.62, o + 10), Offset(50 + b * 1.05, o + 9), Offset(50 + b * 1.08, m.augenY - 1)), bauch: const Offset(0.6, -3.4), zahl: 24, glanz: 0.55);
  }

  void _bob(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben;
    final sx = 50 - b * 0.36;
    final unten = m.kinn - 1.0;
    final links = Path()
      ..moveTo(sx, o + 1.5)
      ..cubicTo(50 - b * 1.06, o - 1.5, 50 - b * 1.42, o + 14, 50 - b * 1.3, unten - 8)
      ..quadraticBezierTo(50 - b * 1.24, unten + 2.2, 50 - b * 0.78, unten + 1.4)
      ..cubicTo(50 - b * 1.02, unten - 6, 50 - b * 0.98, m.augenY + 4, 50 - b * 0.86, m.augenY - 4)
      ..quadraticBezierTo(50 - b * 0.74, o + 8, sx, o + 4.6)
      ..close();
    _kamm(c, a, m, links, (Offset(sx, o + 3), Offset(50 - b * 0.9, o + 1), Offset(50 - b * 0.7, o - 0.5)), (Offset(50 - b * 0.8, unten + 1), Offset(50 - b, unten + 2), Offset(50 - b * 1.28, unten - 4)), bauch: Offset(-b * 0.36, -8), zahl: 20);
    final rechts = Path()
      ..moveTo(sx - 0.5, o + 4.8)
      ..cubicTo(sx - 0.6, o - 2.4, 50 + b * 0.2, o - 5.8, 50 + b * 0.5, o - 3.8)
      ..cubicTo(50 + b * 1.22, o - 1, 50 + b * 1.44, o + 14, 50 + b * 1.3, unten - 8)
      ..quadraticBezierTo(50 + b * 1.24, unten + 2.2, 50 + b * 0.78, unten + 1.4)
      ..cubicTo(50 + b * 1.04, unten - 7, 50 + b * 1.0, m.augenY + 3, 50 + b * 0.84, m.augenY - 5.5)
      ..cubicTo(50 + b * 0.5, o + 11.5, 50, o + 9.4, sx - 0.5, o + 4.8)
      ..close();
    _kamm(c, a, m, rechts, (Offset(sx, o + 4), Offset(sx + 1, o - 1), Offset(50 + b * 0.3, o - 5)), (Offset(50 + b * 0.8, unten + 1), Offset(50 + b, unten + 2), Offset(50 + b * 1.32, unten - 5)), bauch: Offset(b * 0.62, -12), zahl: 26);
  }

  void _lang(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben;
    for (final s in const [-1.0, 1.0]) {
      double x(double f) => 50 + s * b * f;
      // Mittelscheitel, fällt in einer Welle auf die Schulter.
      final form = Path()
        ..moveTo(50 + m.dreh * 0.6, o - 3.4)
        ..cubicTo(x(0.86), o - 4.6, x(1.3), o + 6, x(1.24), 46)
        ..cubicTo(x(1.2), 56, x(1.52), 62, x(1.46), 73)
        ..cubicTo(x(1.44), 80, x(1.62), 84, x(1.5), 91)
        ..quadraticBezierTo(x(1.12), 94.5, x(0.78), 90)
        ..cubicTo(x(0.86), 82, x(0.72), 77, x(0.8), 69)
        ..cubicTo(x(0.88), 62, x(1.0), 55, x(0.95), 46)
        ..cubicTo(x(0.94), 38, x(0.74), o + 9, 50 + m.dreh * 0.6, o + 4.2)
        ..close();
      _kamm(
        c,
        a,
        m,
        form,
        (Offset(50 + m.dreh * 0.6, o + 3), Offset(50 + s * 1.2, o), Offset(50 + s * 2, o - 3)),
        (Offset(x(0.8), 90), Offset(x(1.1), 93), Offset(x(1.5), 88)),
        bauch: Offset(s * b * 1.02, -28),
        zahl: 22,
        glanz: s < 0 ? 0.6 : 0.3,
      );
    }
  }

  void _zopf(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben;
    // Glatt nach hinten gebunden, der Zopf liegt vorn über einer Schulter.
    final s = -m.dreh;
    final f = _haarTon(a);
    if (a.hut != 'cloche') {
      for (var i = 6; i >= 0; i--) {
        final q = Offset(50 + s * (b * 0.98 + math.sin(i * 0.5) * 2.0), m.kinn - 1 + i * 4.3);
        final br = 7.4 - i * 0.42;
        final r = Rect.fromCenter(center: q, width: br, height: 6.2);
        c.drawOval(r, _stift(shade(f, -0.62).withValues(alpha: 0.75), 0.8));
        c.drawOval(r, _haarFarbe(a, r));
        for (final d in _fein ? const [-0.95, -0.8, -0.62, -0.5, -0.36, -0.2, -0.08, 0.06, 0.2, 0.32, 0.48, 0.6, 0.75, 0.9] : const [-0.7, 0.0, 0.7]) {
          c.drawPath(
            Path()
              ..moveTo(q.dx + d * br * 0.4 - (i.isEven ? 1.2 : -1.2), q.dy - 2.4)
              ..quadraticBezierTo(q.dx + d * br * 0.5, q.dy, q.dx + d * br * 0.3 + (i.isEven ? 1.2 : -1.2), q.dy + 2.4),
            _stift((d < 0 ? shade(f, 0.4) : shade(f, -0.5)).withValues(alpha: _fein ? 0.36 : 0.45), _fein ? 0.2 : 0.4),
          );
        }
      }
    }
    final form = Path()
      ..moveTo(50 - b - 0.8, m.augenY + 3)
      ..cubicTo(50 - b * 1.22, o + 7, 50 - b * 0.84, o - 4.6, 50, o - 4.6)
      ..cubicTo(50 + b * 0.84, o - 4.6, 50 + b * 1.22, o + 7, 50 + b + 0.8, m.augenY + 3)
      ..quadraticBezierTo(50 + b * 0.98, m.augenY - 3, 50 + b * 0.86, m.augenY - 6)
      ..cubicTo(50 + b * 0.7, o + 8.4, 50 + b * 0.3, o + 5.4, m.mitte, o + 4.4)
      ..cubicTo(50 - b * 0.3, o + 5.4, 50 - b * 0.7, o + 8.4, 50 - b * 0.86, m.augenY - 6)
      ..quadraticBezierTo(50 - b * 0.98, m.augenY - 3, 50 - b - 0.8, m.augenY + 3)
      ..close();
    _kamm(c, a, m, form, (Offset(50 - b * 0.95, m.augenY - 2), Offset(m.mitte, o - 2.5), Offset(50 + b * 0.95, m.augenY - 2)), (Offset(50 - b * 1.16, m.augenY + 1), Offset(50, o - 37), Offset(50 + b * 1.16, m.augenY + 1)), bauch: const Offset(0, -1.0), zahl: 34, glanz: 0.6);
    // Lose Strähne an der Schläfe.
    c.drawPath(
      Path()
        ..moveTo(50 - s * b * 0.8, o + 10)
        ..cubicTo(50 - s * b * 1.12, m.augenY, 50 - s * b * 0.98, m.nasenY, 50 - s * b * 1.1, m.mundY + 1),
      _stift(shade(f, 0.05), 0.9),
    );
  }

  void _hochgesteckt(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben;
    final f = _haarTon(a);
    // Dutt mit umlaufenden Strähnen; unter Haube und Haartuch fehlt er.
    final mi = Offset(50 - m.dreh * 1.6, o - 8.2);
    if (a.hut == 'bun') {
      final dutt = Path()..addOval(Rect.fromCenter(center: mi, width: 15.5, height: 12.5));
      c.drawPath(dutt, _stift(shade(f, -0.62).withValues(alpha: 0.8), 0.9));
      c.drawPath(dutt, _haarFarbe(a, dutt.getBounds()));
      c.save();
      c.clipPath(dutt);
      if (_fein) {
        final z = math.Random(a.variante);
        for (var i = 0; i < 110; i++) {
          final q = 0.12 + z.nextDouble() * 0.9, w = z.nextDouble();
          c.drawArc(Rect.fromCenter(center: mi.translate(math.sin(q * 9) * 0.7, (1 - q) * 2.6), width: 15.2 * q, height: 12.2 * q), q * 5 + z.nextDouble() * 2, 1.4 + z.nextDouble() * 2, false, _stift(shade(f, w > 0.5 ? 0.42 : -0.5).withValues(alpha: 0.34), 0.13 + z.nextDouble() * 0.16));
        }
      }
      for (var i = 0; i < 9; i++) {
        final r = Rect.fromCenter(center: mi.translate(math.sin(i * 1.3) * 0.9, i * 0.35), width: 14.6 - i * 1.5, height: 11.6 - i * 1.15);
        c.drawArc(r, 2.4 + i * 0.35, 3.4, false, _stift((i.isEven ? shade(f, 0.42) : shade(f, -0.5)).withValues(alpha: 0.42), 0.5));
      }
      c.restore();
    }
    final form = Path()
      ..moveTo(50 - b - 0.6, m.augenY + 2)
      ..cubicTo(50 - b * 1.18, o + 7, 50 - b * 0.82, o - 4.0, 50, o - 4.0)
      ..cubicTo(50 + b * 0.82, o - 4.0, 50 + b * 1.18, o + 7, 50 + b + 0.6, m.augenY + 2)
      ..quadraticBezierTo(50 + b * 0.96, m.augenY - 4, 50 + b * 0.84, o + 13)
      ..cubicTo(50 + b * 0.62, o + 7, 50 + b * 0.3, o + 5.0, m.mitte, o + 4.8)
      ..cubicTo(50 - b * 0.3, o + 5.0, 50 - b * 0.62, o + 7, 50 - b * 0.84, o + 13)
      ..quadraticBezierTo(50 - b * 0.96, m.augenY - 4, 50 - b - 0.6, m.augenY + 2)
      ..close();
    _kamm(c, a, m, form, (Offset(50 - b, m.augenY - 1), Offset(m.mitte, o + 1), Offset(50 + b, m.augenY - 1)), (Offset(mi.dx - 5, o - 4), Offset(mi.dx, o - 5), Offset(mi.dx + 5, o - 4)), bauch: const Offset(0, -2.6), zahl: 34, glanz: 0.6);
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(50 + s * b * 0.88, o + 14)
          ..cubicTo(50 + s * b * 1.14, m.augenY + 2, 50 + s * b * 0.96, m.nasenY, 50 + s * b * 1.08, m.mundY),
        _stift(shade(f, s < 0 ? 0.08 : -0.25), 0.7),
      );
    }
  }

  void _kranz(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b;
    for (final s in const [-1.0, 1.0]) {
      final form = Path()
        ..moveTo(50 + s * b * 0.95, m.oben + 11)
        ..cubicTo(50 + s * (b + 2.6), m.oben + 13, 50 + s * (b + 2.4), m.augenY + 1, 50 + s * (b + 0.5), m.augenY + 6)
        ..lineTo(50 + s * (b - 1.5), m.augenY + 3)
        ..quadraticBezierTo(50 + s * (b - 0.6), m.augenY - 4, 50 + s * b * 0.95, m.oben + 11)
        ..close();
      _kamm(c, a, m, form, (Offset(50 + s * b, m.oben + 11), Offset(50 + s * b, m.oben + 14), Offset(50 + s * b, m.oben + 20)), (Offset(50 + s * (b + 2), m.oben + 18), Offset(50 + s * (b + 2), m.augenY), Offset(50 + s * b, m.augenY + 5)), zahl: 9, glanz: 0.2);
    }
    // Glanz auf dem Schädel.
    _fleck(c, Offset(50 - b * 0.34, m.oben + 5.5), 6.0, 3.0, PortraitPainter._weiss, 0.36);
  }

  List<Offset> _lockenPunkte(FigurAussehen a, _Masse m, {bool hinten = false}) {
    final b = m.b, o = m.oben;
    final z = math.Random(a.variante);
    double w() => z.nextDouble();
    if (hinten) {
      return [
        for (var i = 0; i < 9; i++)
          for (final s in const [-1.0, 1.0]) Offset(50 + s * (b * 1.12 + w() * 3), o + 12 + i * 4.6),
      ];
    }
    return [
      // Kranz um den Kopf, dann die Lagen darüber bis an den Haaransatz.
      for (var i = 0; i <= 14; i++)
        () {
          final t = math.pi * (0.94 + 1.12 * i / 14);
          return Offset(50 + math.cos(t) * (b + 1.6 + w() * 1.4), o + 13 + math.sin(t) * (17 + w() * 1.6));
        }(),
      for (var i = 0; i <= 11; i++)
        () {
          final t = math.pi * (1.0 + i / 11);
          return Offset(50 + math.cos(t) * (b * 0.82), o + 11.5 + math.sin(t) * 12.5 + w());
        }(),
      for (var i = 0; i < 8; i++) Offset(50 - b * 0.66 + i * b * 0.19, o + 3.0 + (i.isEven ? 1.8 : 0) + w() * 1.4),
      if (a.weiblich)
        for (var i = 0; i < 6; i++)
          for (final s in const [-1.0, 1.0]) ...[
              Offset(50 + s * (b * 1.24 + w() * 3.2), o + 15 + i * 5.4 + w() * 2),
              Offset(50 + s * (b * 1.02 + (i > 3 ? 1.6 : 0) + w() * 1.6), o + 18 + i * 5.0 + w() * 1.6),
            ],
    ];
  }

  void _locken(Canvas c, FigurAussehen a, _Masse m) {
    if (_fein) return _lockenpracht(c, a, m);
    final f = _haarTon(a);
    // Unter einem Hut schauen nur die unteren Locken hervor.
    final ab = switch (a.hut) { 'cloche' => m.augenY - 5, 'none' => 0.0, 'beret' => m.oben + 3, _ => m.oben + 7 };
    final punkte = [
      for (final p in _lockenPunkte(a, m))
        if (p.dy > ab) p,
    ];
    double groesse(int i) => 3.7 + ((a.variante >> (i % 11)) + i * 5) % 7 * 0.22;
    for (var i = 0; i < punkte.length; i++) {
      c.drawCircle(punkte[i], groesse(i) + 0.4, Paint()..color = shade(f, -0.62));
    }
    final links = 50 - m.b * 1.2, breite = m.b * 2.4;
    for (var i = 0; i < punkte.length; i++) {
      final p = punkte[i], r = groesse(i);
      final t = ((p.dx - links) / breite).clamp(0.0, 1.0);
      final ton = shade(f, 0.12 - t * 0.38);
      c.drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p.translate(-1.2, -1.4), r * 1.5, [shade(ton, 0.16), ton, shade(ton, -0.34)], const [0, 0.5, 1]));
      // Jede Locke als kleine Spirale.
      final dreh = (i * 2.1 + a.variante % 7) % (2 * math.pi);
      c.drawArc(Rect.fromCircle(center: p, radius: r * 0.72), dreh, 3.6, false, _stift(shade(ton, -0.5).withValues(alpha: 0.5), 0.55));
      c.drawArc(Rect.fromCircle(center: p.translate(0.3, 0.2), radius: r * 0.42), dreh + 1.6, 3.4, false, _stift(shade(ton, 0.45).withValues(alpha: 0.5 * (1.1 - t)), 0.6));
      c.drawArc(Rect.fromCircle(center: p, radius: r * 0.86), 3.5, 1.3, false, _stift(shade(ton, 0.6).withValues(alpha: 0.42 * (1 - t)), 0.6));
    }
  }

  // --- Kopfbedeckung ----------------------------------------------------------

  void _kopfbedeckung(Canvas c, FigurAussehen a, _Masse m) {
    final f = luminance(a.hutFarbe) > 0.16 ? a.hutFarbe : mix(a.hutFarbe, const Color(0xFF6A6A7C), 0.16);
    final b = m.b, o = m.oben;
    final rand = _stift(shade(f, -0.68).withValues(alpha: 0.85), 0.8);
    Paint tuch(Rect r, [Color? g]) {
      final h = g ?? f;
      return Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [shade(h, 0.14), shade(h, 0.05), shade(h, -0.2), shade(h, -0.46)], const [0, 0.36, 0.7, 1]);
    }

    void fuelle(Path p, [Color? g]) {
      c.drawPath(p, rand);
      c.drawPath(p, tuch(p.getBounds(), g));
    }

    switch (a.hut) {
      case 'fedora':
        final krempe = Path()
          ..moveTo(50 - b * 1.78, o + 5.2)
          ..cubicTo(50 - b * 1.1, o + 0.6, 50 + b * 1.1, o + 0.6, 50 + b * 1.78, o + 5.2)
          ..cubicTo(50 + b * 1.3, o + 10.4, 50 + b * 0.5, o + 12.2, 50, o + 12.2)
          ..cubicTo(50 - b * 0.5, o + 12.2, 50 - b * 1.3, o + 10.4, 50 - b * 1.78, o + 5.2)
          ..close();
        final krone = Path()
          ..moveTo(50 - b * 1.05, o + 6.6)
          ..cubicTo(50 - b * 1.06, o - 3, 50 - b * 0.92, o - 11.4, 50 - b * 0.42, o - 12.6)
          ..quadraticBezierTo(50 - b * 0.1, o - 12.4, 50, o - 10.6)
          ..quadraticBezierTo(50 + b * 0.16, o - 12.6, 50 + b * 0.46, o - 12.2)
          ..cubicTo(50 + b * 0.94, o - 11, 50 + b * 1.06, o - 3, 50 + b * 1.05, o + 6.6)
          ..quadraticBezierTo(50, o + 9.8, 50 - b * 1.05, o + 6.6)
          ..close();
        fuelle(krempe, shade(f, -0.08));
        fuelle(krone);
        // Kniffe in der Krone.
        _fleck(c, Offset(50 - b * 0.46, o - 6), 2.6, 5.5, PortraitPainter._schwarz, 0.24);
        _fleck(c, Offset(50 + b * 0.5, o - 6), 2.6, 5.5, PortraitPainter._schwarz, 0.3);
        _fleck(c, Offset(50 - b * 0.74, o - 5), 2.0, 6, PortraitPainter._weiss, 0.16);
        final band = Path()
          ..moveTo(50 - b * 1.06, o + 1.8)
          ..quadraticBezierTo(50, o + 5.0, 50 + b * 1.06, o + 1.8)
          ..lineTo(50 + b * 1.05, o + 6.5)
          ..quadraticBezierTo(50, o + 9.7, 50 - b * 1.05, o + 6.5)
          ..close();
        c.drawPath(band, tuch(band.getBounds(), shade(f, -0.55)));
        c.drawPath(
          Path()
            ..moveTo(50 - b * 1.7, o + 5.6)
            ..cubicTo(50 - b * 1.2, o + 9.6, 50 - b * 0.5, o + 11.4, 50, o + 11.4),
          _stift(PortraitPainter._weiss.withValues(alpha: 0.2), 0.7),
        );
      case 'dreispitz':
        _dreispitz(c, a, m, f);
      case 'pesthut':
        _pesthut(c, a, m, f);
      case 'bowler':
        final krempe = Path()
          ..moveTo(50 - b * 1.42, o + 2.6)
          ..cubicTo(50 - b * 0.9, o + 9.6, 50 + b * 0.9, o + 9.6, 50 + b * 1.42, o + 2.6)
          ..cubicTo(50 + b * 1.1, o + 4.2, 50 - b * 1.1, o + 4.2, 50 - b * 1.42, o + 2.6)
          ..close();
        final kuppel = Path()
          ..moveTo(50 - b * 1.04, o + 5)
          ..cubicTo(50 - b * 1.1, o - 9, 50 - b * 0.7, o - 13.2, 50, o - 13.2)
          ..cubicTo(50 + b * 0.7, o - 13.2, 50 + b * 1.1, o - 9, 50 + b * 1.04, o + 5)
          ..quadraticBezierTo(50, o + 8, 50 - b * 1.04, o + 5)
          ..close();
        fuelle(kuppel);
        _fleck(c, Offset(50 - b * 0.5, o - 7), 4.6, 4.0, PortraitPainter._weiss, 0.26);
        final band = Path()
          ..moveTo(50 - b * 1.06, o + 0.8)
          ..quadraticBezierTo(50, o + 3.8, 50 + b * 1.06, o + 0.8)
          ..lineTo(50 + b * 1.04, o + 4.8)
          ..quadraticBezierTo(50, o + 7.8, 50 - b * 1.04, o + 4.8)
          ..close();
        c.drawPath(band, tuch(band.getBounds(), shade(f, -0.5)));
        fuelle(krempe, shade(f, -0.02));
      case 'top':
        final krempe = Path()
          ..moveTo(50 - b * 1.5, o + 2.4)
          ..cubicTo(50 - b * 0.9, o + 10, 50 + b * 0.9, o + 10, 50 + b * 1.5, o + 2.4)
          ..cubicTo(50 + b * 1.1, o + 4.4, 50 - b * 1.1, o + 4.4, 50 - b * 1.5, o + 2.4)
          ..close();
        final rohr = Path()
          ..moveTo(50 - b * 1.02, o + 5)
          ..cubicTo(50 - b * 0.9, o - 6, 50 - b * 0.94, o - 16, 50 - b * 1.04, o - 24)
          ..quadraticBezierTo(50, o - 27, 50 + b * 1.04, o - 24)
          ..cubicTo(50 + b * 0.94, o - 16, 50 + b * 0.9, o - 6, 50 + b * 1.02, o + 5)
          ..quadraticBezierTo(50, o + 8, 50 - b * 1.02, o + 5)
          ..close();
        fuelle(rohr);
        // Seidenglanz in zwei Bahnen.
        c.save();
        c.clipPath(rohr);
        _fleck(c, Offset(50 - b * 0.56, o - 10), 2.6, 17, PortraitPainter._weiss, 0.3);
        _fleck(c, Offset(50 + b * 0.62, o - 10), 1.6, 15, PortraitPainter._weiss, 0.12);
        c.restore();
        c.drawPath(
          Path()
            ..moveTo(50 - b * 0.96, o - 0.8)
            ..quadraticBezierTo(50, o + 2.4, 50 + b * 0.96, o - 0.8)
            ..lineTo(50 + b * 1.02, o + 4.8)
            ..quadraticBezierTo(50, o + 7.8, 50 - b * 1.02, o + 4.8)
            ..close(),
          tuch(Rect.fromLTRB(50 - b, o, 50 + b, o + 6), shade(a.akzent, -0.42)),
        );
        fuelle(krempe);
      case 'strohhut' || 'tropenhut':
        final stroh = a.hut == 'strohhut';
        final f = stroh ? const Color(0xFFDDBB74) : const Color(0xFFE0D0AA);
        final weit = stroh ? 1.92 : 1.6;
        final krempe = Path()
          ..moveTo(50 - b * weit, o + 6.4)
          ..cubicTo(50 - b * 1.1, o + 0.4, 50 + b * 1.1, o + 0.4, 50 + b * weit, o + 6.4)
          ..cubicTo(50 + b * 1.3, o + 11.6, 50 + b * 0.5, o + 13.0, 50, o + 13.0)
          ..cubicTo(50 - b * 0.5, o + 13.0, 50 - b * 1.3, o + 11.6, 50 - b * weit, o + 6.4)
          ..close();
        final hoch = stroh ? 10.5 : 14.5;
        final krone = Path()
          ..moveTo(50 - b * 1.05, o + 6.8)
          ..cubicTo(50 - b * 1.12, o - hoch * 0.7, 50 - b * 0.7, o - hoch, 50, o - hoch)
          ..cubicTo(50 + b * 0.7, o - hoch, 50 + b * 1.12, o - hoch * 0.7, 50 + b * 1.05, o + 6.8)
          ..quadraticBezierTo(50, o + 10, 50 - b * 1.05, o + 6.8)
          ..close();
        fuelle(krempe, shade(f, -0.06));
        c.save();
        c.clipPath(krempe);
        for (var i = 1; i < (stroh ? 6 : 3); i++) {
          final r = Rect.fromCenter(center: Offset(50, o + 6.6), width: b * weit * 2 - i * 5.2, height: 13 - i * 1.5);
          c.drawOval(r, _stift(const Color(0xFF8A6428).withValues(alpha: 0.42), 0.6));
        }
        c.restore();
        fuelle(krone, f);
        c.save();
        c.clipPath(krone);
        if (stroh) {
          for (var i = 0; i < 6; i++) {
            c.drawPath(
              Path()
                ..moveTo(50 - b * 1.2, o + 3.0 - i * 2.8)
                ..quadraticBezierTo(50, o + 6.2 - i * 2.8, 50 + b * 1.2, o + 3.0 - i * 2.8),
              _stift(const Color(0xFF8A6428).withValues(alpha: 0.4), 0.6),
            );
          }
        } else {
          for (final d in const [-0.6, 0.0, 0.6]) {
            c.drawPath(
              Path()
                ..moveTo(50, o - hoch)
                ..quadraticBezierTo(50 + d * b * 1.2, o - 8, 50 + d * b * 1.1, o + 9),
              _stift(const Color(0xFF7A6638).withValues(alpha: 0.45), 0.6),
            );
          }
        }
        _fleck(c, Offset(50 - b * 0.5, o - hoch * 0.5), 4.6, 4.6, PortraitPainter._weiss, 0.24);
        final band = Path()
          ..moveTo(50 - b * 1.1, o + 1.6)
          ..quadraticBezierTo(50, o + 4.8, 50 + b * 1.1, o + 1.6)
          ..lineTo(50 + b * 1.1, o + 6.8)
          ..quadraticBezierTo(50, o + 10, 50 - b * 1.1, o + 6.8)
          ..close();
        c.drawPath(band, tuch(band.getBounds(), stroh ? (a.weiblich ? a.mantel : const Color(0xFF6A3A2A)) : const Color(0xFFB08E54)));
        c.restore();
        if (!stroh) c.drawOval(Rect.fromCenter(center: Offset(50, o - hoch), width: 4, height: 2), tuch(Rect.fromCenter(center: Offset(50, o - hoch), width: 4, height: 2), const Color(0xFFB08E54)));
      case 'haube':
        const weiss = Color(0xFFF0EBE1);
        final haube = Path()
          ..moveTo(50 - b * 1.08, o + 10)
          ..cubicTo(50 - b * 1.36, o - 6, 50 - b * 0.8, o - 10.4, 50, o - 10.4)
          ..cubicTo(50 + b * 0.8, o - 10.4, 50 + b * 1.36, o - 6, 50 + b * 1.08, o + 10)
          ..quadraticBezierTo(50, o + 1.0, 50 - b * 1.08, o + 10)
          ..close();
        fuelle(haube, weiss);
        c.save();
        c.clipPath(haube);
        for (var i = -4; i <= 4; i++) {
          c.drawPath(
            Path()
              ..moveTo(50 + i * b * 0.25, o + 9)
              ..quadraticBezierTo(50 + i * b * 0.26, o, 50 + i * b * 0.14, o - 7),
            _stift(const Color(0xFF8E8478).withValues(alpha: 0.45), 0.7),
          );
        }
        c.restore();
        // Rüschen am Rand, von außen nach innen.
        for (final i in const [-6, 6, -5, 5, -4, 4, -3, 3, -2, 2, -1, 1, 0]) {
          final t = i / 6;
          final q = Offset(50 + t * b * 1.12, o + 4.4 + 6.4 * t * t);
          c.drawCircle(q, 3.0, _stift(const Color(0xFF6E665C).withValues(alpha: 0.6), 0.6));
          c.drawCircle(q, 3.0, tuch(Rect.fromCircle(center: q, radius: 3.4), shade(weiss, -0.05 - 0.12 * (t + 1) / 2)));
        }
      case 'haartuch':
        final f = mix(const Color(0xFFE2D3B2), a.mantel, 0.12);
        final tuchForm = Path()
          ..moveTo(50 - b * 1.14, m.augenY - 5)
          ..cubicTo(50 - b * 1.34, o - 3, 50 - b * 0.8, o - 8.6, 50, o - 8.6)
          ..cubicTo(50 + b * 0.8, o - 8.6, 50 + b * 1.34, o - 3, 50 + b * 1.14, m.augenY - 5)
          ..cubicTo(50 + b * 0.8, o + 7.4, 50 + b * 0.3, o + 4.8, m.mitte, o + 4.8)
          ..cubicTo(50 - b * 0.3, o + 4.8, 50 - b * 0.8, o + 7.4, 50 - b * 1.14, m.augenY - 5)
          ..close();
        fuelle(tuchForm, f);
        c.save();
        c.clipPath(tuchForm);
        for (var i = 0; i < 5; i++) {
          c.drawPath(
            Path()
              ..moveTo(50 - b * 1.3, o + 12 - i * 3.6)
              ..quadraticBezierTo(50, o + 0.6 - i * 3.0, 50 + b * 1.3, o + 13 - i * 3.6),
            _stift(shade(f, -0.5).withValues(alpha: 0.34), 0.9),
          );
        }
        c.restore();
        // Knoten über der Stirn mit zwei Zipfeln.
        final q = Offset(m.mitte + m.dreh * 4, o - 0.6);
        for (final s in const [-1.0, 1.0]) {
          final zipfel = Path()
            ..moveTo(q.dx, q.dy)
            ..quadraticBezierTo(q.dx + s * 5, q.dy - 8.6, q.dx + s * 11.4, q.dy - 7.4)
            ..quadraticBezierTo(q.dx + s * 10, q.dy - 1.4, q.dx + s * 1.4, q.dy + 2.4)
            ..close();
          fuelle(zipfel, shade(f, s < 0 ? 0.08 : -0.12));
        }
        final knoten = Path()..addOval(Rect.fromCenter(center: q, width: 6.4, height: 5.6));
        fuelle(knoten, shade(f, -0.06));
      case 'cap' when a.gewand.robe:
        const f = Color(0xFFEDE3CC);
        final kappe = Path()
          ..moveTo(50 - b * 1.04, o + 8.6)
          ..quadraticBezierTo(50 - b * 1.08, o - 6, 50 - b * 0.84, o - 7.6)
          ..quadraticBezierTo(50, o - 11, 50 + b * 0.84, o - 7.6)
          ..quadraticBezierTo(50 + b * 1.08, o - 6, 50 + b * 1.04, o + 8.6)
          ..quadraticBezierTo(50, o + 5, 50 - b * 1.04, o + 8.6)
          ..close();
        fuelle(kappe, f);
        c.save();
        c.clipPath(kappe);
        for (final (dy, breite) in const [(4.6, 2.6), (-0.4, 0.8)]) {
          c.drawPath(
            Path()
              ..moveTo(50 - b * 1.2, o + dy + 1.6)
              ..quadraticBezierTo(50, o + dy - 1.6, 50 + b * 1.2, o + dy + 1.6),
            _stift(a.mantel, breite),
          );
        }
        c.restore();
      case 'cap' when a.gewand.strickmuetze:
        final muetze = Path()
          ..moveTo(50 - b * 1.1, o + 9.5)
          ..cubicTo(50 - b * 1.2, o - 4, 50 - b * 0.7, o - 9, 50, o - 9.4)
          ..cubicTo(50 + b * 0.7, o - 9, 50 + b * 1.2, o - 4, 50 + b * 1.1, o + 9.5)
          ..close();
        fuelle(muetze);
        c.save();
        c.clipPath(muetze);
        for (var i = -6; i <= 6; i++) {
          c.drawPath(
            Path()
              ..moveTo(50 + i * 0.7, o - 10)
              ..quadraticBezierTo(50 + i * b * 0.17, o - 5, 50 + i * b * 0.19, o + 10),
            _stift((i.isEven ? shade(f, -0.5) : shade(f, 0.3)).withValues(alpha: 0.35), 0.7),
          );
        }
        c.restore();
        final bund = Path()
          ..moveTo(50 - b * 1.14, o + 3.4)
          ..quadraticBezierTo(50, o + 0.6, 50 + b * 1.14, o + 3.4)
          ..lineTo(50 + b * 1.12, o + 11)
          ..quadraticBezierTo(50, o + 7.8, 50 - b * 1.12, o + 11)
          ..close();
        fuelle(bund, shade(f, 0.05));
        for (var i = -9; i <= 9; i++) {
          final x = 50 + i * b * 0.12;
          c.drawLine(Offset(x, o + 2.4 + i * i * 0.016), Offset(x, o + 9.0 + i * i * 0.016), _stift(shade(f, -0.45).withValues(alpha: 0.4), 0.55));
        }
      case 'cap':
        final verkehrt = a.gewand.kappeVerkehrt;
        final krone = Path()
          ..moveTo(50 - b * 1.12, o + 8)
          ..cubicTo(50 - b * 1.26, o - 2, 50 - b * 0.8, o - 8.2, 50, o - 8.4)
          ..cubicTo(50 + b * 0.84, o - 8.2, 50 + b * 1.28, o - 2, 50 + b * 1.12, o + 8)
          ..quadraticBezierTo(50, o + (verkehrt ? 5 : 9), 50 - b * 1.12, o + 8)
          ..close();
        fuelle(krone);
        c.save();
        c.clipPath(krone);
        for (final d in const [-0.62, 0.0, 0.62]) {
          c.drawPath(
            Path()
              ..moveTo(50, o - 8.4)
              ..quadraticBezierTo(50 + d * b * 1.1, o - 4, 50 + d * b * 1.1, o + 9),
            _stift(shade(f, -0.45).withValues(alpha: 0.55), 0.5),
          );
        }
        _fleck(c, Offset(50 - b * 0.5, o - 2.5), 4.5, 4.0, PortraitPainter._weiss, 0.18);
        c.restore();
        c.drawOval(Rect.fromCenter(center: Offset(50, o - 8.2), width: 3, height: 1.4), Paint()..color = shade(f, -0.25));
        if (verkehrt) {
          // Verstellband mit Öffnung über der Stirn.
          final oeffnung = Path()
            ..moveTo(50 - 5.4, o + 6.0)
            ..cubicTo(50 - 4.8, o - 0.6, 50 + 4.8, o - 0.6, 50 + 5.4, o + 6.0)
            ..close();
          c.drawPath(oeffnung, Paint()..color = mix(a.haar, a.haut, 0.35));
          c.drawPath(oeffnung, _stift(shade(f, -0.4), 0.7));
          c.drawPath(
            Path()
              ..moveTo(50 - b * 1.1, o + 7.4)
              ..quadraticBezierTo(50, o + 4.4, 50 + b * 1.1, o + 7.4),
            _stift(shade(f, -0.18), 2.0),
          );
        } else {
          final schirm = Path()
            ..moveTo(50 - b * 1.06, o + 7.2)
            ..quadraticBezierTo(50, o + 5.0, 50 + b * 1.06, o + 7.2)
            ..cubicTo(50 + b * 1.0, o + 12.2, 50 + b * 0.5, o + 14.0, 50, o + 14.0)
            ..cubicTo(50 - b * 0.5, o + 14.0, 50 - b * 1.0, o + 12.2, 50 - b * 1.06, o + 7.2)
            ..close();
          fuelle(schirm, shade(f, a.gewand.schnitt == Schnitt.uniform ? -0.55 : -0.24));
          c.drawPath(
            Path()
              ..moveTo(50 - b * 0.9, o + 9.6)
              ..quadraticBezierTo(50 - b * 0.4, o + 12.8, 50, o + 12.9),
            _stift(PortraitPainter._weiss.withValues(alpha: 0.26), 0.7),
          );
          if (a.gewand.schnitt == Schnitt.uniform) {
            // Dienstmütze: Kordel und schlichte Kokarde.
            c.drawPath(
              Path()
                ..moveTo(50 - b * 1.02, o + 6.0)
                ..quadraticBezierTo(50, o + 4.2, 50 + b * 1.02, o + 6.0),
              _stift(const Color(0xFFD2A94A), 1.2),
            );
            c.drawCircle(Offset(m.mitte, o + 0.4), 2.0, Paint()..color = const Color(0xFFD2A94A));
            c.drawCircle(Offset(m.mitte, o + 0.4), 1.1, Paint()..color = shade(f, -0.3));
          }
        }
      case 'beret':
        c.save();
        c.translate(50 - m.dreh * 2.0, o + 0.5);
        c.rotate(-0.15 * m.dreh);
        final muetze = Path()
          ..moveTo(-b * 1.02, 4.6)
          ..cubicTo(-b * 1.75, 1.5, -b * 1.35, -8.6, 0, -8.8)
          ..cubicTo(b * 1.35, -8.6, b * 1.7, 0.5, b * 1.02, 4.6)
          ..quadraticBezierTo(0, 1.6, -b * 1.02, 4.6)
          ..close();
        fuelle(muetze);
        c.save();
        c.clipPath(muetze);
        _fleck(c, Offset(-b * 0.5, -4.5), 7, 3.2, PortraitPainter._weiss, 0.2);
        _fleck(c, Offset(b * 0.3, 4), 14, 3.4, PortraitPainter._schwarz, 0.36);
        c.restore();
        c.drawLine(const Offset(0, -8.6), const Offset(0.7, -11), _stift(shade(f, -0.2), 1.4));
        c.drawPath(
          Path()
            ..moveTo(-b * 1.0, 5.0)
            ..quadraticBezierTo(0, 2.0, b * 1.0, 5.0),
          _stift(shade(f, -0.42), 1.8),
        );
        c.restore();
      case 'cloche':
        final glocke = Path()
          ..moveTo(50 - b * 1.3, m.augenY - 1.5)
          ..cubicTo(50 - b * 1.12, o + 6, 50 - b * 1.2, o - 8.6, 50, o - 8.8)
          ..cubicTo(50 + b * 1.2, o - 8.6, 50 + b * 1.12, o + 6, 50 + b * 1.3, m.augenY - 1.5)
          ..cubicTo(50 + b * 0.9, m.augenY - 7.0, 50 + b * 0.4, m.augenY - 7.6, 50, m.augenY - 7.6)
          ..cubicTo(50 - b * 0.4, m.augenY - 7.6, 50 - b * 0.9, m.augenY - 7.0, 50 - b * 1.3, m.augenY - 1.5)
          ..close();
        fuelle(glocke);
        c.save();
        c.clipPath(glocke);
        _fleck(c, Offset(50 - b * 0.5, o - 2), 5.0, 5.0, PortraitPainter._weiss, 0.2);
        final band = Path()
          ..moveTo(50 - b * 1.3, o + 5.0)
          ..quadraticBezierTo(50, o + 0.4, 50 + b * 1.3, o + 5.0)
          ..lineTo(50 + b * 1.3, o + 9.6)
          ..quadraticBezierTo(50, o + 5.0, 50 - b * 1.3, o + 9.6)
          ..close();
        c.drawPath(band, tuch(band.getBounds(), mix(a.akzent, const Color(0xFFE8D9B8), 0.25)));
        c.restore();
        // Schleife an der Seite.
        final q = Offset(50 - m.dreh * b * 0.78, o + 5.4);
        for (final s in const [-1.0, 1.0]) {
          final blatt = Path()
            ..moveTo(q.dx, q.dy)
            ..cubicTo(q.dx + s * 2, q.dy - 4, q.dx + s * 5.4, q.dy - 3.6, q.dx + s * 5.0, q.dy)
            ..cubicTo(q.dx + s * 5.4, q.dy + 3.2, q.dx + s * 2, q.dy + 2.6, q.dx, q.dy)
            ..close();
          fuelle(blatt, mix(a.akzent, const Color(0xFFE8D9B8), 0.3));
        }
        c.drawCircle(q, 1.3, Paint()..color = const Color(0xFFD2A94A));
      case 'kopftuch':
        _kopftuch(c, a, m, f);
    }
  }

  void _kopftuch(Canvas c, FigurAussehen a, _Masse m, Color f) {
    final b = m.b, o = m.oben, d = m.dreh;
    // Tuch um Kopf und Hals, unten locker über die Schultern gelegt.
    final aussen = Path()
      ..moveTo(50, o - 5.6)
      ..cubicTo(50 - b * 0.9, o - 5.8, 50 - b * 1.36, o + 5, 50 - b * 1.27, 44)
      ..cubicTo(50 - b * 1.2, 56, 50 - b * 1.16, 64, 50 - b * 1.5, 72)
      ..cubicTo(50 - b * 1.75, 77, 50 - b * 1.7, 82, 50 - b * 1.36, 84.5)
      ..cubicTo(50 - b * 0.6, 90, 50 + b * 0.6, 90, 50 + b * 1.36, 84.5)
      ..cubicTo(50 + b * 1.7, 82, 50 + b * 1.75, 77, 50 + b * 1.5, 72)
      ..cubicTo(50 + b * 1.16, 64, 50 + b * 1.2, 56, 50 + b * 1.27, 44)
      ..cubicTo(50 + b * 1.36, o + 5, 50 + b * 0.9, o - 5.8, 50, o - 5.6)
      ..close();
    final v = d * 0.9;
    final innen = Path()
      ..moveTo(50 + v * 0.6, o + 5.4)
      ..cubicTo(50 - b * 0.66 + v, o + 5.2, 50 - b * 0.98 + v * 0.4, o + 13, 50 - b * 0.96 + v * 0.4, m.augenY + 3)
      ..cubicTo(50 - b * 0.94 + v * 0.4, m.kinn - 9, 50 - m.kiefer * 0.72 + v, m.kinn - 1.2, 50 + v, m.kinn + 0.2)
      ..cubicTo(50 + m.kiefer * 0.72 + v, m.kinn - 1.2, 50 + b * 0.94 + v * 0.4, m.kinn - 9, 50 + b * 0.96 + v * 0.4, m.augenY + 3)
      ..cubicTo(50 + b * 0.98 + v * 0.4, o + 13, 50 + b * 0.66 + v, o + 5.2, 50 + v * 0.6, o + 5.4)
      ..close();
    final tuch = verschneide(PathOperation.difference, aussen, innen);
    // Schatten des Tuchs auf dem Gesicht.
    c.save();
    c.clipPath(innen);
    c.drawPath(innen, _stift(shade(a.haut, -0.7).withValues(alpha: 0.26), 4.2));
    c.drawPath(innen, _stift(shade(a.haut, -0.7).withValues(alpha: 0.3), 2.0));
    c.restore();
    c.drawPath(tuch, _stift(shade(f, -0.66).withValues(alpha: 0.8), 0.8));
    c.drawPath(
      tuch,
      Paint()..shader = ui.Gradient.linear(Offset(50 - b * 1.4, o + 6), Offset(50 + b * 1.5, 80), [shade(f, 0.2), shade(f, 0.03), shade(f, -0.18), shade(f, -0.46)], const [0, 0.36, 0.64, 1]),
    );
    c.save();
    c.clipPath(tuch);
    // Falten: vom Scheitel um das Gesicht, dann quer unter dem Kinn.
    void falte(Offset p, Offset q, Offset r, double breite, double staerke, {double hell = 0.3}) {
      const licht = Offset(-0.8, -1.0);
      _falte(c, p + licht, q + licht, r + licht, breite * 0.8, shade(f, 0.5).withValues(alpha: hell));
      _falte(c, p, q, r, breite, shade(f, -0.55).withValues(alpha: staerke));
    }

    for (final s in const [-1.0, 1.0]) {
      final hell = s < 0 ? 0.34 : 0.12;
      falte(Offset(50 + s * 3, o - 4), Offset(50 + s * b * 1.24, o + 1), Offset(50 + s * b * 1.1, 47), 1.6, 0.32, hell: hell);
      falte(Offset(50 + s * b * 1.16, 40), Offset(50 + s * b * 1.12, 60), Offset(50 + s * b * 0.44, 68), 1.9, 0.36, hell: hell);
      falte(Offset(50 + s * b * 0.6, o - 3), Offset(50 + s * b * 1.38, o + 10), Offset(50 + s * b * 1.18, 54), 1.0, 0.22, hell: hell * 0.6);
    }
    for (var i = 0; i < 4; i++) {
      final y = 66.0 + i * 5.2;
      falte(
        Offset(50 - d * b * (1.04 + i * 0.13), y - 5 + i * 1.5),
        Offset(50 - d * b * 0.1, y + 7.5),
        Offset(50 + d * b * (0.98 + i * 0.15), y - 2.4 + i * 0.4),
        1.9 - i * 0.2,
        0.42 - i * 0.05,
      );
    }
    _fleck(c, Offset(50 + v, m.kinn + 3.4), 11, 4.2, PortraitPainter._schwarz, 0.34);
    c.restore();
    // Kante des Tuchs am Gesicht: heller Saum.
    c.drawPath(innen, _stift(shade(f, -0.4).withValues(alpha: 0.7), 0.8));
    c.drawPath(innen.shift(const Offset(-0.45, -0.45)), _stift(shade(f, 0.4).withValues(alpha: 0.4), 0.5));
  }
}
