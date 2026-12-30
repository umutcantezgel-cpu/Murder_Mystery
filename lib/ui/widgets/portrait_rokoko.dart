part of 'portrait.dart';

/// Köpfe und Kragen vom Maskenball: gepuderte Perücken, Dreispitz, Masken, Spitze.
extension _PortraetRokoko on PortraitPainter {
  static const _gold = Color(0xFFD9AE52), _spitze = Color(0xFFF5F0E6), _band = Color(0xFF1D1A24);

  /// Eine gelegte Rolle: liegendes Röhrchen aus Haar, am vorderen Ende die Schnecke.
  void _rolle(Canvas c, FigurAussehen a, Offset o, double breite, double dicke, double winkel, {bool vornLinks = true}) {
    final f = _haarTon(a), r = dicke / 2, v = vornLinks ? -1.0 : 1.0;
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(winkel);
    final form = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: breite, height: dicke), Radius.circular(r)));
    c.drawPath(form.shift(const Offset(0.4, 1.1)), Paint()..color = const Color(0x3A20141C));
    c.drawPath(form, _stift(shade(f, -0.5).withValues(alpha: 0.8), 0.7));
    c.drawPath(form, Paint()..shader = ui.Gradient.linear(Offset(0, -r), Offset(0, r), [shade(f, 0.12), shade(f, 0.4), f, shade(f, -0.36)], const [0, 0.24, 0.58, 1]));
    c.save();
    c.clipPath(form);
    for (var i = 0; i < 16; i++) {
      final x = -breite / 2 + breite * (i + 0.5) / 16;
      c.drawPath(
        Path()
          ..moveTo(x, -r)
          ..quadraticBezierTo(x + v * 1.1, 0, x, r),
        _stift((i.isEven ? shade(f, -0.4) : shade(f, 0.5)).withValues(alpha: i.isEven ? 0.26 : 0.4), 0.28),
      );
    }
    c.restore();
    final ende = Offset(v * (breite / 2 - r * 0.72), 0);
    c.drawOval(Rect.fromCenter(center: ende, width: r * 1.36, height: dicke * 0.94), Paint()..color = shade(f, -0.1));
    for (var i = 0; i < 3; i++) {
      final q = 0.92 - i * 0.28;
      c.drawArc(Rect.fromCenter(center: ende, width: r * 1.3 * q, height: dicke * 0.92 * q), i * 1.7, 4.6, false, _stift(shade(f, i.isEven ? -0.46 : 0.5).withValues(alpha: 0.6), 0.42));
    }
    c.restore();
  }

  /// Hinten: der Beutel mit der schwarzen Schleife, bei Damen fallen zwei Locken.
  void _peruckeHinten(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, f = _haarTon(a);
    if (!a.weiblich) {
      final y = m.kinn - 1.0;
      final beutel = Path()
        ..moveTo(50 - b * 0.7, y - 6)
        ..lineTo(50 + b * 0.7, y - 6)
        ..cubicTo(50 + b * 1.1, y + 6, 50 + b * 0.9, y + 14, 50, y + 14)
        ..cubicTo(50 - b * 0.9, y + 14, 50 - b * 1.1, y + 6, 50 - b * 0.7, y - 6)
        ..close();
      _stueck(c, beutel, _band);
      for (final s in const [-1.0, 1.0]) {
        final schleife = Path()
          ..moveTo(50, y - 1)
          ..cubicTo(50 + s * b * 0.8, y - 9, 50 + s * b * 1.7, y - 7, 50 + s * b * 1.62, y - 0.5)
          ..cubicTo(50 + s * b * 1.7, y + 5, 50 + s * b * 0.8, y + 5, 50, y - 1)
          ..close();
        _stueck(c, schleife, shade(_band, 0.12));
        c.drawPath(
          Path()
            ..moveTo(50 + s * b * 0.9, y - 1)
            ..quadraticBezierTo(50 + s * b * 1.3, y - 3.4, 50 + s * b * 1.52, y - 1.2),
          _stift(const Color(0x66FFFFFF), 0.7),
        );
      }
      return;
    }
    for (final s in const [-1.0, 1.0]) {
      for (var i = 6; i >= 0; i--) {
        final q = Offset(50 + s * (b * 1.02 + math.sin(i * 0.9) * 0.9), m.kinn - 12 + i * 4.4);
        final r = Rect.fromCenter(center: q, width: 6.4 - i * 0.24, height: 5.8);
        c.drawOval(r, _stift(shade(f, -0.55).withValues(alpha: 0.7), 0.7));
        c.drawOval(r, _haarFarbe(a, r));
        c.drawArc(r.deflate(1.1), 2.6, 2.4, false, _stift(shade(f, 0.5).withValues(alpha: 0.6), 0.5));
        c.drawArc(r.deflate(0.5), -0.4, 2.2, false, _stift(shade(f, -0.45).withValues(alpha: 0.5), 0.5));
      }
    }
  }

  /// Vorn: hoch toupiert, gepudert, an den Seiten gelegte Rollen.
  void _perucke(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben, dame = a.weiblich;
    final hut = a.hut != 'none', hoch = dame ? 27.0 : (hut ? 5.0 : 10.0);
    final form = Path()
      ..moveTo(50 - b - 1.0, m.augenY + 1)
      ..cubicTo(50 - b * (dame ? 1.36 : 1.24), o + 5, 50 - b * (dame ? 1.5 : 0.98), o - hoch, 50 - b * 0.1, o - hoch)
      ..cubicTo(50 + b * (dame ? 1.44 : 0.98), o - hoch, 50 + b * (dame ? 1.36 : 1.24), o + 5, 50 + b + 1.0, m.augenY + 1)
      ..lineTo(50 + b - 1.2, m.augenY - 1)
      ..cubicTo(50 + b * 0.94, o + 10, 50 + b * 0.6, o + 4.8, m.mitte + 2.4, o + 5.4)
      ..quadraticBezierTo(m.mitte, o + 7.0, m.mitte - 2.4, o + 5.4)
      ..cubicTo(50 - b * 0.6, o + 4.8, 50 - b * 0.94, o + 10, 50 - b + 1.2, m.augenY - 1)
      ..close();
    // Im Puder steht kein Haar ab.
    c.drawPath(form, _stift(shade(_haarTon(a), -0.55).withValues(alpha: 0.7), 0.8));
    c.save();
    c.clipPath(form);
    _kamm(c, a, m, form, (Offset(50 - b, m.augenY - 5), Offset(50, o - 2.5), Offset(50 + b, m.augenY - 5)), (Offset(50 - b * 1.1, o + 2 - hoch * 0.5), Offset(50, o - hoch * 1.36 - 1.6), Offset(50 + b * 1.1, o + 2 - hoch * 0.5)), bauch: Offset(0.3, dame ? -2 : -0.6), zahl: 40, glanz: 0.7);
    c.restore();
    // Puder liegt matt über allem.
    c.save();
    c.clipPath(form);
    _fleck(c, Offset(50 - b * 0.4, o - hoch * 0.5), b * 0.9, hoch * 0.7 + 4, PortraitPainter._weiss, 0.24);
    c.restore();
    if (dame) {
      for (final s in const [-1.0, 1.0]) {
        for (var i = 0; i < 4; i++) {
          _rolle(c, a, Offset(50 + s * b * (1.02 + (i == 1 || i == 2 ? 0.12 : 0)), o - 14 + i * 7.6), b * 0.86, 7.2, s * (0.42 - i * 0.1), vornLinks: s < 0);
        }
      }
      // Eine Perlenschnur läuft quer durch die Frisur.
      for (var i = 0; i <= 14; i++) {
        final t = i / 14, x = 50 - b * 0.86 + t * b * 1.72, y = o - 8 + math.sin(t * math.pi) * 7.4 - t * 2.4;
        c.drawCircle(Offset(x + 0.3, y + 0.6), 1.15, Paint()..color = const Color(0x40000000));
        c.drawCircle(Offset(x, y), 1.1, Paint()..color = const Color(0xFFE9DFD2));
        c.drawCircle(Offset(x - 0.35, y - 0.4), 0.42, Paint()..color = const Color(0xFFFFFFFF));
      }
      return;
    }
    for (final s in const [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        _rolle(c, a, Offset(50 + s * (b * 1.08 + 0.6), m.augenY - 0.6 + i * 6.6), b * 0.74, 6.4, s * 0.1, vornLinks: s > 0);
      }
    }
  }

  /// Dreispitz: drei hochgeschlagene Krempen mit Goldborte.
  void _dreispitz(Canvas c, FigurAussehen a, _Masse m, Color f) {
    final b = m.b, o = m.oben;
    final kuppe = Path()
      ..moveTo(50 - b * 0.98, o + 2)
      ..cubicTo(50 - b, o - 11, 50 + b, o - 11, 50 + b * 0.98, o + 2)
      ..close();
    _stueck(c, kuppe, shade(f, -0.25));
    final vorn = Path()
      ..moveTo(50 - b * 1.86, o - 4.6)
      ..cubicTo(50 - b * 1.2, o - 7.6, 50 - b * 0.5, o - 9.6, m.mitte, o - 11.4)
      ..cubicTo(50 + b * 0.5, o - 9.6, 50 + b * 1.2, o - 7.6, 50 + b * 1.86, o - 4.6)
      ..cubicTo(50 + b * 1.3, o + 4, 50 + b * 0.6, o + 7.4, m.mitte, o + 8.6)
      ..cubicTo(50 - b * 0.6, o + 7.4, 50 - b * 1.3, o + 4, 50 - b * 1.86, o - 4.6)
      ..close();
    c.drawPath(vorn.shift(const Offset(0, 1.8)), Paint()..color = const Color(0x44000000));
    _stueck(c, vorn, f);
    final oben = Path()
      ..moveTo(50 - b * 1.8, o - 4.4)
      ..cubicTo(50 - b * 1.2, o - 6.6, 50 - b * 0.5, o - 8.6, m.mitte, o - 10.2)
      ..cubicTo(50 + b * 0.5, o - 8.6, 50 + b * 1.2, o - 6.6, 50 + b * 1.8, o - 4.4);
    c.drawPath(oben, _stift(shade(_gold, -0.4), 1.9));
    c.drawPath(oben, _stift(_gold, 1.2));
    // Kokarde.
    final k = Offset(50 - m.dreh * b * 0.86, o - 2.2);
    for (final (r, g) in const [(3.2, Color(0xFF8C2440)), (2.2, _spitze), (1.1, _gold)]) {
      c.drawCircle(k, r, Paint()..color = g);
    }
  }

  /// Der breite Hut zur Schnabelmaske: flache Krempe, runder Kopf.
  void _pesthut(Canvas c, FigurAussehen a, _Masse m, Color f) {
    final b = m.b, o = m.oben;
    final krempe = Path()
      ..moveTo(50 - b * 2.1, o + 3.6)
      ..cubicTo(50 - b * 1.3, o - 2.6, 50 + b * 1.3, o - 2.6, 50 + b * 2.1, o + 3.6)
      ..cubicTo(50 + b * 1.4, o + 9.4, 50 + b * 0.6, o + 11, 50, o + 11)
      ..cubicTo(50 - b * 0.6, o + 11, 50 - b * 1.4, o + 9.4, 50 - b * 2.1, o + 3.6)
      ..close();
    final kopf = Path()
      ..moveTo(50 - b * 1.02, o + 5)
      ..cubicTo(50 - b * 1.06, o - 11, 50 - b * 0.7, o - 14, 50, o - 14)
      ..cubicTo(50 + b * 0.7, o - 14, 50 + b * 1.06, o - 11, 50 + b * 1.02, o + 5)
      ..quadraticBezierTo(50, o + 8.4, 50 - b * 1.02, o + 5)
      ..close();
    _stueck(c, krempe, shade(f, -0.06));
    _stueck(c, kopf, f);
    _fleck(c, Offset(50 - b * 0.5, o - 7), 4.4, 4.6, PortraitPainter._weiss, 0.2);
    c.drawPath(
      Path()
        ..moveTo(50 - b * 1.03, o + 1.6)
        ..quadraticBezierTo(50, o + 5.2, 50 + b * 1.03, o + 1.6),
      _stift(shade(f, 0.34), 2.6),
    );
  }

  /// Spitze, Borten, umgehängte Masken, Fächer.
  void _rokokoBrust(Canvas c, FigurAussehen a, _Masse m) {
    final g = a.gewand, z = g.zier, y = m.schulterY, h = m.hals, w = m.schulter;
    if (z.contains(Zier.tressen)) {
      c.save();
      c.clipPath(m.rumpf(weit: 1));
      for (final s in const [-1.0, 1.0]) {
        final kante = Path()
          ..moveTo(50 + s * (h + 3.4), y - 6)
          ..cubicTo(50 + s * (h + 5), y + 4, 50 + s * 9.5, y + 16, 50 + s * 10.5, 118);
        c.drawPath(kante, _stift(shade(_gold, -0.45), 3.6));
        c.drawPath(kante, _stift(_gold, 2.6));
        c.drawPath(kante, _stift(shade(_gold, 0.5).withValues(alpha: 0.7), 0.7));
        for (var i = 0; i < 4; i++) {
          final o = Offset(50 + s * (13.4 + i * 0.3), y + 7 + i * 8.6);
          _stab(c, o.translate(-s * 2.2, 0), o.translate(s * 6.2, -0.6), _gold, 1.2);
          _scheibe(c, o.translate(s * 7.6, -0.7), 1.5, _gold);
        }
        // Schulterstück mit Fransen.
        final e = Offset(50 + s * w * 0.8, y + 2.4);
        for (var i = -4; i <= 4; i++) {
          c.drawLine(e.translate(i * 1.5, 0.4), e.translate(i * 1.8, 6.0 - i.abs() * 0.4), _stift(shade(_gold, i.isEven ? 0.1 : -0.3), 0.9));
        }
        final platte = Path()..addOval(Rect.fromCenter(center: e, width: 14, height: 4.6));
        _stueck(c, platte, _gold, kante: 0.6);
      }
      c.restore();
    }
    if (z.contains(Zier.jabot)) {
      // Drei Lagen Spitze unter dem Kinn.
      final binde = Path()
        ..moveTo(50 - h - 1.4, y - 9)
        ..quadraticBezierTo(50, y - 4.6, 50 + h + 1.4, y - 9)
        ..lineTo(50 + h + 1.8, y - 3)
        ..quadraticBezierTo(50, y + 2.4, 50 - h - 1.8, y - 3)
        ..close();
      for (var i = 2; i >= 0; i--) {
        final o = y - 1.4 + i * 6.6, br = 5.4 + i * 2.3, lang = 8.4;
        final lage = Path()..moveTo(50 - 2.2, o);
        lage.cubicTo(50 - br * 0.8, o + 1, 50 - br * 1.05, o + lang * 0.6, 50 - br, o + lang);
        const bogen = 6;
        for (var k = 0; k < bogen; k++) {
          final x0 = 50 - br + br * 2 * k / bogen, x1 = 50 - br + br * 2 * (k + 1) / bogen;
          lage.quadraticBezierTo((x0 + x1) / 2, o + lang + 2.6, x1, o + lang);
        }
        lage
          ..cubicTo(50 + br * 1.05, o + lang * 0.6, 50 + br * 0.8, o + 1, 50 + 2.2, o)
          ..close();
        c.drawPath(lage.shift(const Offset(0.3, 1.2)), Paint()..color = const Color(0x38000000));
        _stueck(c, lage, _spitze, kante: 0.5);
        c.save();
        c.clipPath(lage);
        for (var k = 0; k <= bogen; k++) {
          final x = 50 - br + br * 2 * k / bogen;
          c.drawPath(
            Path()
              ..moveTo(50 + (x - 50) * 0.24, o)
              ..quadraticBezierTo(50 + (x - 50) * 0.7, o + lang * 0.5, x, o + lang + 1),
            _stift(const Color(0x4A6A5F70), 0.6),
          );
          if (k < bogen) c.drawCircle(Offset(x + br / bogen, o + lang - 0.6), 0.55, _stift(const Color(0x667A6F80), 0.34));
        }
        c.restore();
      }
      _stueck(c, binde, _spitze, kante: 0.5);
    }
    if (z.contains(Zier.halsmaske)) {
      // Die weiße Maske hängt am Band vor der Brust.
      final o = Offset(50 + m.dreh * 3, y + 10.5);
      final band = Path()
        ..moveTo(50 - h - 2.6, y - 6)
        ..quadraticBezierTo(50 - h, y + 6, o.dx - 8.6, o.dy - 3)
        ..moveTo(50 + h + 2.6, y - 6)
        ..quadraticBezierTo(50 + h + 2, y + 6, o.dx + 8.6, o.dy - 3);
      c.drawPath(band, _stift(const Color(0xFF5A1526), 1.5));
      c.drawPath(band, _stift(const Color(0xFFA82B45), 0.9));
      final maske = Path()
        ..moveTo(o.dx, o.dy - 9.6)
        ..cubicTo(o.dx + 7, o.dy - 9.8, o.dx + 9.6, o.dy - 5, o.dx + 8.8, o.dy + 1)
        ..cubicTo(o.dx + 8, o.dy + 7, o.dx + 5, o.dy + 11.4, o.dx, o.dy + 11.8)
        ..cubicTo(o.dx - 5, o.dy + 11.4, o.dx - 8, o.dy + 7, o.dx - 8.8, o.dy + 1)
        ..cubicTo(o.dx - 9.6, o.dy - 5, o.dx - 7, o.dy - 9.8, o.dx, o.dy - 9.6)
        ..close();
      c.drawPath(maske.shift(const Offset(0.8, 1.8)), Paint()..color = const Color(0x55000000));
      _stueck(c, maske, const Color(0xFFFAF6EF), kante: 0.6);
      for (final s in const [-1.0, 1.0]) {
        final auge = Path()
          ..moveTo(o.dx + s * 1.6, o.dy - 1.6)
          ..quadraticBezierTo(o.dx + s * 3.6, o.dy - 4, o.dx + s * 6, o.dy - 2.2)
          ..quadraticBezierTo(o.dx + s * 4, o.dy - 0.4, o.dx + s * 1.6, o.dy - 1.6)
          ..close();
        c.drawPath(auge, Paint()..color = const Color(0xFF201820));
        c.drawPath(auge, _stift(_gold, 0.5));
        _fleck(c, Offset(o.dx + s * 4.8, o.dy + 3), 2.4, 1.8, const Color(0xFFD9584C), 0.3);
      }
      c.drawPath(
        Path()
          ..moveTo(o.dx + 0.3, o.dy - 1.6)
          ..quadraticBezierTo(o.dx - 1.2, o.dy + 3, o.dx + 0.5, o.dy + 3.4),
        _stift(const Color(0xFFB9AE9E), 0.5),
      );
      c.drawOval(Rect.fromCenter(center: o.translate(0, 6.8), width: 4, height: 1.8), Paint()..color = const Color(0xFFB02A38));
    }
    if (z.contains(Zier.schnabelmaske)) {
      // Heruntergezogen: Der Schnabel zeigt zur Seite, die Gläser schauen ins Leere.
      final v = m.dreh, o = Offset(50 - v * 2, y + 7);
      final riemen = Path()
        ..moveTo(50 - h - 2, y - 7)
        ..quadraticBezierTo(50 - h, y + 2, o.dx - 8, o.dy)
        ..moveTo(50 + h + 2, y - 7)
        ..quadraticBezierTo(50 + h, y + 2, o.dx + 8, o.dy);
      c.drawPath(riemen, _stift(const Color(0xFF2A1C14), 1.8));
      final form = Path()
        ..moveTo(o.dx - v * 9, o.dy - 5)
        ..cubicTo(o.dx - v * 4, o.dy - 10, o.dx + v * 5, o.dy - 9, o.dx + v * 9, o.dy - 3)
        ..cubicTo(o.dx + v * 17, o.dy + 1, o.dx + v * 23, o.dy + 8, o.dx + v * 25, o.dy + 15)
        ..cubicTo(o.dx + v * 18, o.dy + 11, o.dx + v * 10, o.dy + 10, o.dx + v * 3, o.dy + 9)
        ..cubicTo(o.dx - v * 5, o.dy + 9, o.dx - v * 10, o.dy + 3, o.dx - v * 9, o.dy - 5)
        ..close();
      c.drawPath(form.shift(const Offset(0.8, 2)), Paint()..color = const Color(0x55000000));
      _stueck(c, form, const Color(0xFFE8DDC6), kante: 0.7);
      c.drawPath(
        Path()
          ..moveTo(o.dx + v * 5, o.dy + 3.6)
          ..cubicTo(o.dx + v * 12, o.dy + 4.4, o.dx + v * 18, o.dy + 8, o.dx + v * 24, o.dy + 14.4),
        _stift(const Color(0xAA7A6A52), 0.7),
      );
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(o.dx + v * (8 + i * 2.5), o.dy + 1.2 + i * i * 0.3 + i * 0.7), 0.4, Paint()..color = const Color(0xFF7A6A52));
      }
      for (final x in const [-4.4, 3.4]) {
        final q = o.translate(v * x, -2.4);
        c.drawCircle(q, 3.4, Paint()..shader = ui.Gradient.radial(q.translate(-1, -1), 4.4, const [Color(0xFFBFD6D2), Color(0xFF4E6A6C), Color(0xFF1F2C30)], const [0, 0.5, 1]));
        c.drawCircle(q, 3.4, _stift(const Color(0xFF8A6424), 1.3));
        c.drawArc(Rect.fromCircle(center: q, radius: 2.2), 3.5, 1.3, false, _stift(const Color(0xBBFFFFFF), 0.7));
      }
    }
    if (z.contains(Zier.faecher)) {
      // Fächer aus Straußenfedern, von der Seite ins Bild gehalten.
      final v = -m.dreh, o = Offset(50 + v * w * 0.72, 114);
      for (var i = 0; i < 7; i++) {
        final t = -1.05 + i * 0.35, spitze = o + Offset(math.sin(t) * 26, -math.cos(t) * 36);
        final quer = Offset(math.cos(t), math.sin(t)) * 5.2;
        final feder = Path()
          ..moveTo(o.dx, o.dy)
          ..cubicTo(o.dx + (spitze.dx - o.dx) * 0.4 - quer.dx, o.dy + (spitze.dy - o.dy) * 0.4 - quer.dy, spitze.dx - quer.dx * 1.4, spitze.dy - quer.dy * 1.4, spitze.dx, spitze.dy)
          ..cubicTo(spitze.dx + quer.dx * 1.4, spitze.dy + quer.dy * 1.4, o.dx + (spitze.dx - o.dx) * 0.4 + quer.dx, o.dy + (spitze.dy - o.dy) * 0.4 + quer.dy, o.dx, o.dy)
          ..close();
        final f = i.isEven ? const Color(0xFFF7E7DA) : const Color(0xFFF0B9A2);
        _stueck(c, feder, f, kante: 0.5);
        c.save();
        c.clipPath(feder);
        for (var k = 0; k < 14; k++) {
          final p = Offset.lerp(o, spitze, 0.3 + k * 0.05)!;
          for (final s in const [-1.0, 1.0]) {
            c.drawLine(p, p + quer * s * 1.2 + (spitze - o) * 0.1, _stift(shade(f, k.isEven ? -0.22 : 0.4).withValues(alpha: 0.6), 0.4));
          }
        }
        c.restore();
        c.drawLine(o, Offset.lerp(o, spitze, 0.9)!, _stift(shade(f, -0.4), 0.6));
      }
    }
  }

  /// Federn, Schreibfedern im Haar, ein Schönheitsfleck.
  void _rokokoKopf(Canvas c, FigurAussehen a, _Masse m) {
    final z = a.gewand.zier, b = m.b, o = m.oben, v = -m.dreh;
    void feder(Offset fuss, Offset spitze, double breit, Color f) {
      final d = spitze - fuss, q = Offset(-d.dy, d.dx) / d.distance * breit;
      final kipp = spitze + q * (v > 0 ? -0.9 : 0.9) + d * -0.02;
      final p = Path()
        ..moveTo(fuss.dx, fuss.dy)
        ..cubicTo(fuss.dx + d.dx * 0.3 + q.dx, fuss.dy + d.dy * 0.3 + q.dy, spitze.dx + q.dx * 1.2, spitze.dy + q.dy, kipp.dx, kipp.dy)
        ..cubicTo(spitze.dx - q.dx * 1.6, spitze.dy - q.dy * 1.2, fuss.dx + d.dx * 0.4 - q.dx * 1.2, fuss.dy + d.dy * 0.4 - q.dy * 1.2, fuss.dx, fuss.dy)
        ..close();
      _stueck(c, p, f, kante: 0.5);
      c.save();
      c.clipPath(p);
      for (var k = 0; k < 18; k++) {
        final t = Offset.lerp(fuss, spitze, 0.12 + k * 0.05)!;
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(t, t + q * s * 1.3 + d * 0.12, _stift(shade(f, k.isEven ? -0.26 : 0.4).withValues(alpha: 0.6), 0.4));
        }
      }
      c.restore();
      c.drawLine(fuss, Offset.lerp(fuss, spitze, 0.9)!, _stift(shade(f, -0.45), 0.6));
    }

    if (z.contains(Zier.gesichtsmaske)) {
      // Eine schwarze Kapuze und ein weißes Gesicht. Dahinter bewegt sich nichts, nur die Augen glänzen.
      const stoff = Color(0xFF211D28);
      final haube = Path()
        ..moveTo(50 - b * 1.5, 84)
        ..cubicTo(50 - b * 1.95, 58, 50 - b * 2.1, o - 9, 50, o - 13)
        ..cubicTo(50 + b * 2.1, o - 9, 50 + b * 1.95, 58, 50 + b * 1.5, 84)
        ..quadraticBezierTo(50, 94, 50 - b * 1.5, 84)
        ..close();
      _stueck(c, haube, stoff, kante: 0.8);
      final innen = Path()..addOval(Rect.fromLTRB(50 - b * 1.18, o - 4, 50 + b * 1.18, 72));
      c.drawPath(innen, Paint()..color = const Color(0xFF0E0B12));
      for (final (x, y) in const [(-1.42, 0.0), (1.36, 3.0), (-1.3, 14.0)]) {
        c.drawPath(
          Path()
            ..moveTo(50 + b * x, 44 + y)
            ..quadraticBezierTo(50 + b * x * 1.06, 60 + y, 50 + b * x * 0.9, 74 + y * 0.5),
          _stift(const Color(0x40B8ACC8), 0.9),
        );
      }
      final d = -v, w = b * 1.04, mitte = 50 + d * 1.2;
      final maske = Path()
        ..moveTo(mitte, o - 1)
        ..cubicTo(mitte + w * 0.8, o - 1.4, mitte + w * 1.06, o + 10, mitte + w, o + 22)
        ..cubicTo(mitte + w * 0.94, o + 34, mitte + w * 0.6, 64.5, mitte + d * 0.6, 66)
        ..cubicTo(mitte - w * 0.6, 64.5, mitte - w * 0.94, o + 34, mitte - w, o + 22)
        ..cubicTo(mitte - w * 1.06, o + 10, mitte - w * 0.8, o - 1.4, mitte, o - 1)
        ..close();
      c.drawPath(maske.shift(const Offset(0.8, 1.8)), Paint()..color = const Color(0x66000000));
      _stueck(c, maske, const Color(0xFFF6F1E8), kante: 0.6);
      c
        ..save()
        ..clipPath(maske)
        ..drawPath(maske, Paint()..shader = ui.Gradient.radial(Offset(mitte - 5, o + 12), 40, const [Color(0x99FFFFFF), Color(0x00FFFFFF), Color(0x66705F78)], const [0, 0.45, 1]))
        ..restore();
      for (final s in const [-1.0, 1.0]) {
        final q = Offset(mitte + s * m.abstand + d * 0.6, m.augenY);
        final auge = Path()
          ..moveTo(q.dx - s * 4.6, q.dy + 0.4)
          ..quadraticBezierTo(q.dx - s * 0.4, q.dy - 4.2, q.dx + s * 5, q.dy - 0.8)
          ..quadraticBezierTo(q.dx + s * 0.6, q.dy + 2.8, q.dx - s * 4.6, q.dy + 0.4)
          ..close();
        _fleck(c, q.translate(0, -0.6), 6.4, 4.4, const Color(0xFF8A7C90), 0.24);
        c
          ..drawPath(auge, Paint()..color = const Color(0xFF15101A))
          ..drawPath(auge, _stift(const Color(0xFFA99E92), 0.5))
          ..drawCircle(q.translate(d * 0.8, -0.5), 1.7, Paint()..color = const Color(0xFF3A3038))
          ..drawCircle(q.translate(d * 0.8 - 0.6, -1.1), 0.55, Paint()..color = const Color(0xDDFFFFFF));
      }
      c
        ..drawPath(
          Path()
            ..moveTo(mitte + d * 0.4, m.augenY - 1)
            ..quadraticBezierTo(mitte + d * 3.4, m.nasenY - 1, mitte + d * 2.2, m.nasenY + 1.2)
            ..quadraticBezierTo(mitte + d * 0.6, m.nasenY + 2.2, mitte - d * 1.2, m.nasenY + 0.8),
          _stift(const Color(0xFFB4A99B), 0.8),
        )
        ..drawPath(
          Path()
            ..moveTo(mitte - 4.6 + d * 0.8, m.mundY + 1.4)
            ..quadraticBezierTo(mitte + d * 0.8, m.mundY + 0.4, mitte + 4.6 + d * 0.8, m.mundY + 1.4)
            ..quadraticBezierTo(mitte + d * 0.8, m.mundY + 3.2, mitte - 4.6 + d * 0.8, m.mundY + 1.4),
          Paint()..color = const Color(0xFFCFC4B6),
        );
    }
    if (z.contains(Zier.federputz)) {
      final fuss = Offset(50 + v * b * 0.5, o - 20);
      feder(fuss, fuss.translate(v * 10, -15), 4.2, const Color(0xFFF3C9A8));
      feder(fuss, fuss.translate(v * 1, -19), 4.4, const Color(0xFFFBF3E8));
      feder(fuss, fuss.translate(v * -7, -14), 3.8, const Color(0xFFE88F6A));
      _scheibe(c, fuss, 3.0, _gold);
      c.drawCircle(fuss, 1.6, Paint()..color = const Color(0xFF9A2A48));
      c.drawCircle(fuss.translate(-0.5, -0.5), 0.5, Paint()..color = const Color(0xCCFFFFFF));
    }
    if (z.contains(Zier.schreibfeder)) {
      for (final (i, f) in const [Color(0xFFF4EDDF), Color(0xFF7A4FB0)].indexed) {
        final fuss = Offset(50 + v * (3 - i * 6), o - 1.6);
        feder(fuss, fuss.translate(v * (15 - i * 29), -11.5), 2.6, f);
        c.drawLine(fuss, fuss.translate(-v * (3.4 - i * 6.4), 4), _stift(const Color(0xFFE9DCC0), 0.9));
      }
    }
    if (z.contains(Zier.schoenheitsfleck)) {
      final q = Offset(m.mitte + v * m.b * 0.42, m.mundY - 2.2);
      c.drawCircle(q, 0.72, Paint()..color = const Color(0xFF1B1016));
    }
  }
}
