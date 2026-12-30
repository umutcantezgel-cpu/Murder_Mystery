part of 'portrait.dart';

/// Erkennungszeichen der Büste ([Zier]), dieselben wie an der Figur auf der
/// Karte. Was unterhalb des Ausschnitts hängt, fehlt hier.
extension _PortraetZier on PortraitPainter {
  static const _gold = Color(0xFFD9AE52), _silber = Color(0xFFC6CAD2), _leder = Color(0xFF7A4B2A);

  Paint _metall(Color f, Rect r) => Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [shade(f, 0.45), f, shade(f, -0.45)], const [0, 0.5, 1]);

  void _scheibe(Canvas c, Offset o, double r, Color f) {
    c.drawCircle(o.translate(0.4, 0.8), r + 0.2, Paint()..color = const Color(0x44000000));
    c.drawCircle(o, r, _stift(shade(f, -0.65), 0.7));
    c.drawCircle(o, r, _metall(f, Rect.fromCircle(center: o, radius: r)));
  }

  void _riemen(Canvas c, Path p, Color f, double breite) {
    c.drawPath(p.shift(const Offset(0.6, 1.1)), _stift(const Color(0x44000000), breite + 0.6));
    c.drawPath(p, _stift(shade(f, -0.6), breite + 1.0));
    c.drawPath(p, _stift(f, breite));
    c.drawPath(p.shift(Offset(-breite * 0.2, -breite * 0.18)), _stift(shade(f, 0.35).withValues(alpha: 0.4), breite * 0.3));
  }

  Path _kettenbogen(_Masse m, double tief) {
    final h = m.hals + 3.2, y = m.schulterY;
    return Path()
      ..moveTo(50 - h, y - 7)
      ..quadraticBezierTo(50 - h * 0.6, y + tief * 0.72, 50, y + tief)
      ..quadraticBezierTo(50 + h * 0.6, y + tief * 0.72, 50 + h, y - 7);
  }

  void _kette(Canvas c, _Masse m, double tief, Color f, double breite) {
    final p = _kettenbogen(m, tief);
    c.drawPath(p.shift(const Offset(0.3, 0.7)), _stift(const Color(0x44000000), breite));
    c.drawPath(p, _stift(shade(f, -0.5), breite + 0.5));
    c.drawPath(p, _stift(f, breite));
  }

  /// Hinter Hals und Schultern: der Imkerhut auf dem Rücken.
  void _zierHinten(Canvas c, FigurAussehen a, _Masse m) {
    if (!a.gewand.zier.contains(Zier.imkernetz)) return;
    final y = m.schulterY;
    final krempe = Path()..addOval(Rect.fromCenter(center: Offset(50, y - 5), width: m.schulter * 1.9, height: 30));
    _stueck(c, krempe, const Color(0xFFD9BE84));
    for (var i = 1; i < 5; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(50, y - 5), width: m.schulter * 1.9 - i * 5, height: 30 - i * 2.6), _stift(const Color(0x558A6428), 0.5));
    }
  }

  /// Auf der Kleidung.
  void _zierBrust(Canvas c, FigurAussehen a, _Masse m) {
    final g = a.gewand, z = g.zier;
    if (z.isEmpty) return;
    final y = m.schulterY, h = m.hals, w = m.schulter;
    _rokokoBrust(c, a, m);

    if (z.contains(Zier.hosentraeger)) {
      for (final s in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(50 + s * w * 0.56, y - 0.6)
          ..quadraticBezierTo(50 + s * w * 0.5, y + 12, 50 + s * w * 0.42, 118);
        _riemen(c, p, const Color(0xFF8A2F2A), 3.4);
      }
    }
    if (z.contains(Zier.weisserKragen)) {
      for (final s in const [1.0, -1.0]) {
        double x(double d) => 50 + s * d;
        final kragen = Path()
          ..moveTo(x(h + 1.4), y - 10)
          ..cubicTo(x(h + 8), y - 7, x(h + 9), y + 1, x(h + 2.4), y + 6.4)
          ..quadraticBezierTo(x(h * 0.7), y + 5.6, x(1.0), y + 10.4)
          ..quadraticBezierTo(x(h * 0.5), y + 1, x(h + 1.4), y - 10)
          ..close();
        c.drawPath(kragen.shift(const Offset(0.4, 1.2)), Paint()..color = const Color(0x40000000));
        _stueck(c, kragen, const Color(0xFFF2ECE0), kante: 0.6);
      }
      if (a.weiblich && !a.kind) _halskette(c, a, m, y + 1.6);
    }
    for (final (zier, farbe, breite) in const [(Zier.umhaengetasche, _leder, 3.4), (Zier.posttasche, Color(0xFFB08A3E), 4.2), (Zier.kameragurt, Color(0xFFC92F2C), 5.6)]) {
      if (!z.contains(zier)) continue;
      final p = Path()
        ..moveTo(50 - w * 0.74, y - 8)
        ..quadraticBezierTo(50 - w * 0.1, y + 12, 50 + w * 0.5, 118);
      c.save();
      c.clipPath(m.rumpf(weit: 1, hoch: 0.6));
      _riemen(c, p, farbe, breite);
      c.restore();
    }
    if (z.contains(Zier.einstecktuch)) {
      final o = Offset(50 + w * 0.5, y + 16);
      final tuch = Path()..addPolygon([o.translate(-4, 0), o.translate(-2.6, -4.6), o.translate(-0.6, -1.8), o.translate(1.2, -5.4), o.translate(4, 0)], true);
      _stueck(c, tuch, const Color(0xFFF0EADF), kante: 0.6);
      c.drawLine(o.translate(-5, 0.4), o.translate(5, 0.4), _stift(shade(g.farbe, -0.5), 1.0));
    }
    // Die Seifenblasenpfeife steckt mit dem Kopf nach oben in der Brusttasche.
    if (z.contains(Zier.pfeife)) {
      final o = Offset(50 + w * 0.5, y + 16);
      final stiel = Path()
        ..moveTo(o.dx + 1.6, o.dy)
        ..quadraticBezierTo(o.dx + 1.4, o.dy - 3.6, o.dx - 1.6, o.dy - 5.2);
      c.drawPath(stiel, _stift(const Color(0xFF20140E), 2.6));
      c.drawPath(stiel, _stift(const Color(0xFF4A2E1E), 1.4));
      final holz = Path()
        ..moveTo(o.dx - 5.6, o.dy - 10.4)
        ..lineTo(o.dx - 0.4, o.dy - 10.4)
        ..quadraticBezierTo(o.dx - 0.2, o.dy - 4.0, o.dx - 3.0, o.dy - 3.8)
        ..quadraticBezierTo(o.dx - 5.8, o.dy - 4.0, o.dx - 5.6, o.dy - 10.4)
        ..close();
      _stueck(c, holz, const Color(0xFF8A4E2A), kante: 0.6);
      c.drawOval(Rect.fromCenter(center: o.translate(-3.0, -10.4), width: 5.2, height: 1.8), Paint()..color = const Color(0xFFCDEBF7));
      c.drawLine(o.translate(-5, 0.4), o.translate(5, 0.4), _stift(shade(g.farbe, -0.5), 1.0));
    }
    if (z.contains(Zier.stiftRevers)) {
      final o = Offset(50 - w * 0.36, y + 12);
      _stab(c, o.translate(-0.8, 5), o.translate(1.0, -4.4), g.stiftFarbe, 1.5);
      c.drawLine(o.translate(1.2, -3.8), o.translate(1.0, 0.4), _stift(_silber, 0.6));
    }
    if (z.contains(Zier.brosche)) {
      final o = Offset(50 - w * 0.4, y + 9.5);
      _scheibe(c, o, 3.4, _gold);
      c.drawCircle(o, 2.3, Paint()..shader = ui.Gradient.radial(o.translate(-0.7, -0.8), 3, const [Color(0xFFFF8A80), Color(0xFFC2202C), Color(0xFF5E0C14)], const [0, 0.5, 1]));
    }
    if (z.contains(Zier.anstecker)) {
      const farben = [Color(0xFFE2B33A), Color(0xFFD6453C), Color(0xFF4E8FC0), Color(0xFFF0ECE2), Color(0xFF5FA05A)];
      if (g.leder) {
        for (final (i, (dx, dy)) in const [(-0.5, 9.0), (0.52, 10.5), (-0.6, 16.5), (0.44, 18.0), (0.66, 14.6)].indexed) {
          _scheibe(c, Offset(50 + dx * w, y + dy), 2.0, farben[i]);
        }
      } else {
        _scheibe(c, Offset(50 - w * 0.36, y + 6.6), 2.9, farben[0]);
      }
    }
    if (z.contains(Zier.handtuch)) {
      final tuch = Path()
        ..moveTo(50 - w * 0.86, y + 2.4)
        ..quadraticBezierTo(50 - w * 0.66, y - 4.2, 50 - w * 0.42, y - 3.4)
        ..quadraticBezierTo(50 - w * 0.4, y + 10, 50 - w * 0.44, y + 24)
        ..lineTo(50 - w * 0.84, y + 25.5)
        ..close();
      _stueck(c, tuch, const Color(0xFFEFE9DB));
      c.save();
      c.clipPath(tuch);
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset(50 - w, y + 3.6 + i * 4.4), Offset(50 - w * 0.36, y + 1.0 + i * 4.4), _stift(const Color(0xAA3E6EA6), 1.1));
      }
      c.restore();
    }
    if (z.contains(Zier.klebeband)) {
      for (var i = 0; i < 2; i++) {
        c.drawLine(Offset(50 + w * 0.8, y + 14.5 + i * 5), Offset(50 + w * 1.02, y + 13.0 + i * 5), _stift(const Color(0xFFEFEADD), 2.6));
      }
    }
    if (z.contains(Zier.kamera)) {
      _riemen(c, _kettenbogen(m, 34), const Color(0xFF4A3020), 2.4);
      // Das Gehäuse liegt am unteren Bildrand.
      final o = Offset(50, y + 21);
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 23, height: 14), const Radius.circular(1.8));
      c.drawRRect(r, _stift(const Color(0xFF0C0C10), 1.2));
      c.drawRRect(r, _metall(const Color(0xFF35353D), r.outerRect));
      c.drawRect(Rect.fromLTWH(o.dx - 11.5, o.dy - 7, 23, 3.0), _metall(_silber, Rect.fromLTWH(o.dx - 11.5, o.dy - 7, 23, 3)));
      c.drawRect(Rect.fromCenter(center: o.translate(0, -8.2), width: 7, height: 2.6), Paint()..color = const Color(0xFF26262C));
      _scheibe(c, o.translate(0, 0.8), 5.4, _silber);
      c.drawCircle(o.translate(0, 0.8), 4.0, Paint()..color = const Color(0xFF14161E));
      c.drawCircle(o.translate(-1.2, -0.4), 1.2, Paint()..color = const Color(0xAA9AD0E8));
    }
    if (z.contains(Zier.stoppuhr)) {
      _kette(c, m, 13.5, const Color(0xFF26242A), 1.0);
      final o = Offset(50, y + 18);
      c.drawRect(Rect.fromCenter(center: o.translate(0, -5.8), width: 2.2, height: 2.6), Paint()..color = _silber);
      _scheibe(c, o, 5.0, _silber);
      c.drawCircle(o, 3.7, Paint()..color = const Color(0xFFF7F3EA));
      for (var i = 0; i < 12; i++) {
        final t = i * math.pi / 6;
        c.drawLine(o + Offset(math.cos(t), math.sin(t)) * 2.9, o + Offset(math.cos(t), math.sin(t)) * 3.4, _stift(const Color(0xFF3A3630), 0.3));
      }
      c.drawLine(o, o.translate(1.6, -2.0), _stift(const Color(0xFFB03028), 0.7));
    }
    if (z.contains(Zier.anhaenger)) {
      _kette(c, m, 10, _silber, 0.7);
      final o = Offset(50, y + 13.4);
      _scheibe(c, o, 3.4, _silber);
      c.drawCircle(o, 2.4, Paint()..shader = ui.Gradient.radial(o.translate(-0.8, -0.9), 3.2, const [Color(0xFFE6F4FA), Color(0xFF8FB6C8), Color(0xFF45606E)], const [0, 0.5, 1]));
    }
    if (z.contains(Zier.stempelkette)) {
      _kette(c, m, 11, _gold, 0.8);
      final o = Offset(50, y + 15);
      c.drawLine(o.translate(0, -3.4), o.translate(0, 1.6), _stift(const Color(0xFF4A2A18), 3.4));
      c.drawLine(o.translate(-0.5, -3.2), o.translate(-0.5, 1.2), _stift(const Color(0xFF9A5E34), 1.4));
      final fuss = Rect.fromCenter(center: o.translate(0, 3.6), width: 8.6, height: 3.6);
      c.drawRRect(RRect.fromRectAndRadius(fuss, const Radius.circular(0.8)), _stift(const Color(0xFF2A160C), 0.8));
      c.drawRRect(RRect.fromRectAndRadius(fuss, const Radius.circular(0.8)), _metall(const Color(0xFF7A4426), fuss));
    }
    if (z.contains(Zier.brilleAnKette)) {
      _kette(c, m, 11.5, _gold, 0.6);
      for (final s in const [-1.0, 1.0]) {
        final o = Offset(50 + s * 4.0, y + 14);
        c.drawCircle(o, 3.2, Paint()..color = const Color(0x5590C4D8));
        c.drawCircle(o, 3.2, _stift(const Color(0xFF3A2A20), 1.0));
        c.drawArc(Rect.fromCircle(center: o, radius: 2.2), 3.6, 1.1, false, _stift(const Color(0xAAFFFFFF), 0.6));
      }
      c.drawLine(Offset(49.2, y + 13.4), Offset(50.8, y + 13.4), _stift(const Color(0xFF3A2A20), 1.0));
    }
    if (z.contains(Zier.stirnlampe)) {
      _riemen(c, _kettenbogen(m, 5.6), const Color(0xFFD8682E), 2.6);
      final r = Rect.fromCenter(center: Offset(50, y + 5.4), width: 10.4, height: 7.0);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.8)), _stift(const Color(0xFF0C0C10), 0.9));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.8)), _metall(const Color(0xFF3A3C44), r));
      _scheibe(c, r.center, 2.5, _silber);
      c.drawCircle(r.center, 1.8, Paint()..color = const Color(0xFFFFF0BE));
    }
    if (z.contains(Zier.stola)) {
      final tuch = Path()
        ..moveTo(50 - h - 5, y - 6.4)
        ..cubicTo(50 - w * 0.7, y - 5, 50 - w - 4, y + 0.6, 50 - w - 4.4, y + 12)
        ..lineTo(50 - w - 3, y + 24)
        ..cubicTo(50 - w * 0.6, y + 25, 50 - w * 0.2, y + 21, 50 - 2, y + 15)
        ..lineTo(50 + 2, y + 15)
        ..cubicTo(50 + w * 0.2, y + 21, 50 + w * 0.6, y + 25, 50 + w + 3, y + 24)
        ..lineTo(50 + w + 4.4, y + 12)
        ..cubicTo(50 + w + 4, y + 0.6, 50 + w * 0.7, y - 5, 50 + h + 5, y - 6.4)
        ..quadraticBezierTo(50 + h * 0.6, y + 7, 50, y + 12)
        ..quadraticBezierTo(50 - h * 0.6, y + 7, 50 - h - 5, y - 6.4)
        ..close();
      for (var i = -14; i <= 14; i++) {
        final t = i / 14;
        final fy = y + 14.6 + 9.6 * math.sin(t.abs() * math.pi / 2);
        c.drawLine(Offset(50 + t * (w + 2), fy), Offset(50 + t * (w + 2) + (i.isEven ? 0.5 : -0.5), fy + 6.4), _stift(const Color(0xFFD9D1C0), 0.9));
      }
      c.drawPath(tuch.shift(const Offset(0.5, 1.4)), Paint()..color = const Color(0x40000000));
      _stueck(c, tuch, const Color(0xFFF0EBE1));
      c.save();
      c.clipPath(tuch);
      for (final s in const [-1.0, 1.0]) {
        for (var i = 0; i < 4; i++) {
          c.drawPath(
            Path()
              ..moveTo(50 + s * (h + 3 - i), y - 5 + i * 3.4)
              ..quadraticBezierTo(50 + s * w * 0.66, y + 1 + i * 5, 50 + s * (w + 4), y + 5 + i * 6.4),
            _stift(const Color(0xFF8E8478).withValues(alpha: 0.42), 0.9),
          );
        }
      }
      c.restore();
    }
    if (z.contains(Zier.wolldecken)) _wolldecken(c, m);
  }

  /// Ein Stift von [von] nach [zu], vorn die helle Spitze.
  void _stab(Canvas c, Offset von, Offset zu, Color f, double breite) {
    c.drawLine(von.translate(0.3, 0.7), zu.translate(0.3, 0.7), _stift(const Color(0x44000000), breite + 0.6));
    c.drawLine(von, zu, _stift(shade(f, -0.6), breite + 0.9));
    c.drawLine(von, zu, _stift(f, breite));
    final licht = Offset(-breite * 0.15, -breite * 0.25);
    c.drawLine(von + licht, Offset.lerp(von, zu, 0.8)! + licht, _stift(shade(f, 0.5).withValues(alpha: 0.6), breite * 0.3));
  }

  /// Am Kopf, nach Haar, Hut und Brille.
  /// Bis über die Schultern in karierte Wolldecken gewickelt, eine über der anderen.
  void _wolldecken(Canvas c, _Masse m) {
    final y = m.schulterY, h = m.hals, w = m.schulter;
    const wolle = [Color(0xFF6E86A4), Color(0xFFC9A24A), Color(0xFF5B7D52), Color(0xFFA8453E)];
    for (var i = 0; i < wolle.length; i++) {
      final f = wolle[i], tief = 60.0 - i * 13, breit = w + 11 - i * 1.6, s = i.isEven ? 1.0 : -1.0;
      double x(double d) => 50 + s * d;
      final form = Path()
        ..moveTo(x(-h - 5), y - 9 + i)
        ..cubicTo(x(-w * 0.72), y - 7 + i, x(-breit + 2), y - 1, x(-breit), y + 14)
        ..lineTo(x(-breit - 1), y + tief)
        ..cubicTo(x(-w * 0.5), y + tief + 5, x(w * 0.4), y + tief - 6, x(breit + 1), y + tief + 2)
        ..lineTo(x(breit), y + 14)
        ..cubicTo(x(breit - 2), y - 1, x(w * 0.72), y - 7 + i, x(h + 5), y - 9 + i)
        ..quadraticBezierTo(x(h * 0.7), y + 5 + i * 0.6, x(-2), y + 7.6 + i)
        ..quadraticBezierTo(x(-h * 0.8), y + 3, x(-h - 5), y - 9 + i)
        ..close();
      c.drawPath(form.shift(const Offset(0.6, 2)), Paint()..color = const Color(0x55000000));
      _stueck(c, form, f);
      c.save();
      c.clipPath(form);
      final dunkel = _stift(shade(f, -0.55).withValues(alpha: 0.42), 3), hell = _stift(shade(f, 0.7).withValues(alpha: 0.45), 0.8);
      for (var k = -7; k <= 7; k++) {
        final o = Offset(50 + k * 9.0 + i * 2, y - 12), u = Offset(50 + k * 12.0 + i * 3, y + tief + 8);
        c.drawLine(o, u, dunkel);
        c.drawLine(o.translate(3.6, 0), u.translate(5, 0), hell);
      }
      for (var k = 0; k < 8; k++) {
        final z = y + tief - 4 - k * 10.0;
        c.drawPath(Path()..moveTo(50 - breit - 4, z - 4)..quadraticBezierTo(50, z + 7, 50 + breit + 4, z - 4), dunkel);
        c.drawPath(Path()..moveTo(50 - breit - 4, z - 9)..quadraticBezierTo(50, z + 2, 50 + breit + 4, z - 9), hell);
      }
      // Der umgeschlagene Rand am Hals und die Kante, die obenauf liegt.
      c.drawPath(Path()..moveTo(x(h + 5), y - 9 + i)..quadraticBezierTo(x(h * 0.4), y + 12, x(-w * 0.34), y + tief + 4), _stift(shade(f, -0.7).withValues(alpha: 0.5), 1.6));
      c.restore();
    }
  }

  void _zierKopf(Canvas c, FigurAussehen a, _Masse m) {
    final g = a.gewand, z = g.zier;
    if (z.isEmpty) return;
    final b = m.b, o = m.oben;
    _rokokoKopf(c, a, m);
    if (z.contains(Zier.haarnetz)) {
      final haube = Path()
        ..moveTo(50 - b * 1.06, m.augenY - 6)
        ..cubicTo(50 - b * 1.2, o - 1, 50 - b * 0.7, o - 5, 50, o - 5)
        ..cubicTo(50 + b * 0.7, o - 5, 50 + b * 1.2, o - 1, 50 + b * 1.06, m.augenY - 6)
        ..quadraticBezierTo(50, o + 4, 50 - b * 1.06, m.augenY - 6)
        ..close();
      c.save();
      c.clipPath(haube);
      for (var i = -12; i <= 12; i++) {
        c.drawLine(Offset(50 + i * 3.0 - 10, o - 6), Offset(50 + i * 3.0 + 10, o + 18), _stift(const Color(0x66FFFFFF), 0.4));
        c.drawLine(Offset(50 + i * 3.0 + 10, o - 6), Offset(50 + i * 3.0 - 10, o + 18), _stift(const Color(0x66FFFFFF), 0.4));
      }
      c.restore();
      c.drawPath(
        Path()
          ..moveTo(50 - b * 1.06, m.augenY - 6)
          ..quadraticBezierTo(50, o + 4, 50 + b * 1.06, m.augenY - 6),
        _stift(const Color(0x88F4EEE4), 0.8),
      );
    }
    if (z.contains(Zier.stiftOhr)) {
      // Am zugewandten Ohr.
      final s = -m.dreh;
      final q = Offset(50 + s * (b + 1.0), m.augenY - 1.6);
      final hinten = q.translate(s * 5.4, 3.6), vorn = q.translate(-s * 4.0, -4.6);
      _stab(c, hinten, vorn, g.stiftFarbe, 2.2);
      c.drawLine(Offset.lerp(hinten, vorn, 0.86)!, vorn, _stift(const Color(0xFFF0DCB4), 1.8));
      c.drawCircle(vorn.translate(-s * 0.5, -0.4), 0.6, Paint()..color = shade(g.stiftFarbe, -0.6));
    }
    if (z.contains(Zier.stiftHaar)) {
      for (final (i, f) in const [Color(0xFF2E5FA8), Color(0xFFC23A32), Color(0xFF2F7A4E)].indexed) {
        final t = i - 1.0;
        final q = Offset(50 - m.dreh * 3 + t * 7, o - 2);
        _stab(c, q.translate(t * 1.0, 5.5), q.translate(t * 5 + 1, -10.5), f, 2.0);
        c.drawLine(q.translate(t * 5 + 1.9, -9.6), q.translate(t * 3.6 + 1.6, -5), _stift(_silber, 0.7));
      }
    }
    if (z.contains(Zier.schutzbrille) || z.contains(Zier.sonnenbrille)) {
      final schutz = z.contains(Zier.schutzbrille);
      final y = o + (schutz ? 7.0 : 1.6);
      if (schutz) {
        c.drawPath(
          Path()
            ..moveTo(50 - b * 1.12, y + 3.4)
            ..quadraticBezierTo(50, y - 3.0, 50 + b * 1.12, y + 3.4),
          _stift(const Color(0xFF33231A), 3.6),
        );
      }
      for (final s in const [-1.0, 1.0]) {
        final q = Offset(m.mitte + s * b * 0.44, y + (schutz ? 0.0 : 0.4));
        final glas = Rect.fromCenter(center: q, width: schutz ? 13.0 : 12.6, height: schutz ? 10.0 : 7.6);
        c.drawOval(glas.shift(const Offset(0.4, 1.2)), Paint()..color = const Color(0x44000000));
        c.drawOval(
          glas,
          Paint()
            ..shader = ui.Gradient.linear(glas.topLeft, glas.bottomRight, schutz ? const [Color(0xFFD4EAE4), Color(0xFF86AEA6), Color(0xFF466660)] : const [Color(0xFF6A6474), Color(0xFF2A2630), Color(0xFF14101A)], const [0, 0.5, 1]),
        );
        c.drawOval(glas, _stift(schutz ? const Color(0xFF6A4A2A) : const Color(0xFF7A3A2A), schutz ? 2.0 : 1.3));
        c.drawArc(glas.deflate(2.2), 3.5, 1.2, false, _stift(const Color(0xAAFFFFFF), 0.9));
      }
      c.drawLine(Offset(m.mitte - 2, y), Offset(m.mitte + 2, y), _stift(const Color(0xFF3A2A20), 1.5));
    }
    if (z.contains(Zier.pflasterNase)) {
      c.save();
      c.translate(m.mitte, m.nasenY - 4.6);
      c.rotate(0.12);
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 12.4, height: 4.2), const Radius.circular(2.1));
      c.drawRRect(r.shift(const Offset(0.2, 0.7)), Paint()..color = const Color(0x40000000));
      c.drawRRect(r, _stift(const Color(0xFFA0714C), 0.4));
      c.drawRRect(r, Paint()..color = const Color(0xFFF0D4B2));
      c.drawRect(Rect.fromCenter(center: Offset.zero, width: 4.0, height: 3.4), Paint()..color = const Color(0xFFFAEFDE));
      for (final x in const [-4.6, -3.4, 3.4, 4.6]) {
        c.drawCircle(Offset(x, 0.7), 0.28, Paint()..color = const Color(0xFFB98A62));
        c.drawCircle(Offset(x, -0.7), 0.28, Paint()..color = const Color(0xFFB98A62));
      }
      c.restore();
    }
    // Am Hut.
    if (z.contains(Zier.hutFliegen)) {
      const farben = [Color(0xFFE2503C), Color(0xFFF0C23A), Color(0xFF3FA0C8), Color(0xFFEDEDED), Color(0xFF7CB24A)];
      for (var i = 0; i < 5; i++) {
        final q = Offset(50 + (i - 2) * b * 0.36, o + 5.6 - (i - 2) * (i - 2) * 0.4);
        for (final d in const [-0.5, 0.2, 0.9]) {
          c.drawLine(q, q.translate(-2.6, -2.4 + d * 2.6), _stift(farben[(i + 2) % 5], 0.7));
        }
        c.drawOval(Rect.fromCenter(center: q, width: 4.2, height: 2.2), Paint()..color = shade(farben[i], -0.5));
        c.drawOval(Rect.fromCenter(center: q.translate(-0.1, -0.2), width: 3.6, height: 1.6), Paint()..color = farben[i]);
        c.drawArc(Rect.fromCenter(center: q.translate(2.4, 0.9), width: 2.4, height: 2.6), -1.2, 3.4, false, _stift(_silber, 0.45));
      }
    }
    final v = -m.dreh;
    if (z.contains(Zier.hutFeder)) {
      final fuss = Offset(50 + v * b * 0.86, o + 5), spitze = Offset(50 + v * b * 1.62, o - 19);
      final feder = Path()
        ..moveTo(fuss.dx, fuss.dy)
        ..cubicTo(fuss.dx - v * 1, o - 6, spitze.dx - v * 7, o - 15, spitze.dx, spitze.dy)
        ..cubicTo(spitze.dx + v * 2.4, o - 10, spitze.dx - v * 1, o - 1, fuss.dx, fuss.dy)
        ..close();
      _stueck(c, feder, const Color(0xFF4E8CC8));
      c.save();
      c.clipPath(feder);
      for (var i = 0; i < 9; i++) {
        final q = Offset.lerp(fuss, spitze, 0.16 + i * 0.09)!;
        c.drawLine(q.translate(-5, -2), q.translate(5, -0.4), _stift(Color(i.isEven ? 0xFF1C2E4A : 0xFFDCEBF6).withValues(alpha: 0.75), 0.9));
      }
      c.restore();
      c.drawLine(fuss, Offset.lerp(fuss, spitze, 0.92)!, _stift(const Color(0xFFE9E2D2), 0.6));
    }
    if (z.contains(Zier.hutStift)) {
      final q = Offset(50 + v * b * 0.74, o + 4);
      final spitze = q.translate(v * 5.4, -14);
      _stab(c, q, spitze, const Color(0xFFE0B23C), 2.2);
      c.drawLine(Offset.lerp(q, spitze, 0.86)!, spitze, _stift(const Color(0xFFF0DCB4), 1.8));
    }
    if (z.contains(Zier.schleier)) {
      final schleier = Path()
        ..moveTo(50 - b * 1.34, o + 6)
        ..quadraticBezierTo(50, o - 1, 50 + b * 1.34, o + 6)
        ..cubicTo(50 + b * 1.6, m.augenY + 8, 50 + b * 1.9, m.kinn, 50 + b * 1.8, m.schulterY + 6)
        ..quadraticBezierTo(50, m.kinn + 4, 50 - b * 1.8, m.schulterY + 6)
        ..cubicTo(50 - b * 1.9, m.kinn, 50 - b * 1.6, m.augenY + 8, 50 - b * 1.34, o + 6)
        ..close();
      c.drawPath(schleier, Paint()..shader = ui.Gradient.linear(Offset(50 - b * 1.5, 40), Offset(50 + b * 1.5, 60), const [Color(0x4AF6EEE6), Color(0x22F6EEE6), Color(0x36F6EEE6)], const [0, 0.5, 1]));
      c.save();
      c.clipPath(schleier);
      for (var i = -5; i <= 5; i++) {
        c.drawPath(
          Path()
            ..moveTo(50 + i * b * 0.24, o)
            ..quadraticBezierTo(50 + i * b * 0.3, m.augenY, 50 + i * b * 0.38, m.schulterY + 8),
          _stift(PortraitPainter._weiss.withValues(alpha: i.abs() > 2 ? 0.26 : 0.1), 0.8),
        );
      }
      c.restore();
      c.drawPath(schleier, _stift(const Color(0x88F6EEE6), 0.9));
    }
  }
}
