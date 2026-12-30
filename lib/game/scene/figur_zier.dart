part of 'figur_rig.dart';

/// Erkennungszeichen der Figur ([Zier]): was der Kanon ihr umhängt, ansteckt
/// oder in die Hand gibt. Lage und Verkürzung folgen der Pose.
extension _ZierMaler on FigurRig {
  static const _leder = Color(0xFF7A4B2A), _gold = Color(0xFFD9AE52), _silber = Color(0xFFC9CDD4);

  void _kasten(Canvas c, Rect r, Color f, {double rund = 0.8, double rand = 1.1}) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(rund));
    c.drawRRect(rr, _linie(_rand(f), rand * 1.4));
    c.drawRRect(rr, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, [shade(f, 0.18), f, shade(f, -0.28)], const [0, 0.5, 1]));
  }

  /// Auf dem Rumpf, unter den Armen.
  void _zierRumpf(Canvas c, _Pose p, Path form, double m, double saum, double nach) {
    final g = p.a.gewand, z = g.zier;
    if (z.isEmpty) return;
    final sY = p.schulterY, tY = p.tailleY, sB = p.schulterBreite;
    final k = 0.5 + 0.5 * p.frontAbs;
    final vorn = p.front > -0.15;
    // Seite, an der Taschen hängen: vom Betrachter aus rechts, von hinten links.
    final hs = vorn ? 1.0 : -1.0;

    c.save();
    c.clipPath(form);
    _rokokoRumpf(c, p, m, saum);
    if (z.contains(Zier.hosentraeger)) {
      for (final s in const [-1.0, 1.0]) {
        final oben = Offset(m * 0.6 + s * sB * 0.5, sY - 2), unten = Offset(vorn ? m + s * 3.8 * k : m + s * 1.0, tY + 3);
        c.drawLine(oben, unten, _linie(const Color(0xFF2A1D16), 2.0));
        c.drawLine(oben, unten, _linie(const Color(0xFF8A2F2A), 1.3));
        if (vorn) c.drawCircle(unten.translate(0, -1.4), 0.7, Paint()..color = _gold);
      }
    }
    if (z.contains(Zier.weisserKragen) && vorn) {
      for (final s in const [-1.0, 1.0]) {
        final w = Path()..addPolygon([Offset(m + s * 4.2 * k, sY - 3), Offset(m + s * 5.0 * k, sY + 1.8), Offset(m + s * 2.0 * k, sY + 5.0), Offset(m, sY + 4.2), Offset(m + s * 2.6 * k, sY)], true);
        c.drawPath(w, Paint()..color = const Color(0xFFF6F2EA));
        c.drawPath(w, _linie(const Color(0x88403A44), 0.5));
      }
    }
    if (vorn) {
      final revers = Offset(m - 4.0 * k, sY + 6.4), brust = Offset(m + 4.6 * k, sY + 6.6);
      if (z.contains(Zier.einstecktuch)) {
        c.drawPath(Path()..addPolygon([brust.translate(-1.5, 0.6), brust.translate(-0.8, -1.7), brust.translate(0.1, -0.5), brust.translate(0.9, -1.9), brust.translate(1.5, 0.6)], true), Paint()..color = const Color(0xFFF4EFE6));
        c.drawLine(brust.translate(-1.7, 0.7), brust.translate(1.7, 0.7), _linie(_rand(g.farbe), 0.6));
      }
      if (z.contains(Zier.stiftRevers)) {
        c.drawLine(revers.translate(-0.4, 1.4), revers.translate(0.5, -1.6), _linie(FigurRig._tinte, 1.5));
        c.drawLine(revers.translate(-0.4, 1.4), revers.translate(0.5, -1.6), _linie(g.stiftFarbe, 0.9));
      }
      if (z.contains(Zier.brosche)) {
        final o = Offset(m - 3.4 * k, sY + 5.2);
        c.drawCircle(o, 1.7, Paint()..color = _gold);
        c.drawCircle(o, 1.1, Paint()..color = const Color(0xFFC2202C));
        c.drawCircle(o.translate(-0.35, -0.4), 0.4, Paint()..color = const Color(0xCCFFFFFF));
      }
      if (z.contains(Zier.anstecker)) {
        const farben = [Color(0xFFE2B33A), Color(0xFFD6453C), Color(0xFF4E8FC0), Color(0xFFF0ECE2), Color(0xFF5FA05A)];
        final viele = g.leder;
        for (var i = 0; i < (viele ? 5 : 1); i++) {
          final o = viele ? Offset(m + (i.isEven ? -1 : 1) * (3.6 + (i % 3) * 0.7) * k, sY + 5.0 + i * 1.9) : Offset(m - 3.6 * k, sY + 4.4);
          c.drawCircle(o, viele ? 1.0 : 1.5, Paint()..color = FigurRig._tinte);
          c.drawCircle(o, viele ? 0.8 : 1.2, Paint()..color = farben[i % farben.length]);
        }
      }
      if (z.contains(Zier.uhrkette)) {
        c.drawArc(Rect.fromCenter(center: Offset(m + 1.2 * k, tY - 5.0), width: 5.6 * k, height: 4.0), 0.1, math.pi - 0.2, false, _linie(_gold, 0.7));
      }
    }
    if (z.contains(Zier.werkzeugguertel) || z.contains(Zier.geraetAmGuertel) || z.contains(Zier.schluesselbund)) {
      final y = math.min(tY + 2.4, saum - 1.8);
      if (z.contains(Zier.werkzeugguertel)) {
        c.drawLine(Offset(-20, y), Offset(20, y), _linie(const Color(0xFF3A2416), 2.6));
        c.drawLine(Offset(-20, y - 0.5), Offset(20, y - 0.5), _linie(_leder, 1.2));
        if (vorn) c.drawRect(Rect.fromCenter(center: Offset(m, y), width: 2.4 * k, height: 2.6), _linie(_gold, 0.8));
      }
    }
    c.restore();
    if (z.contains(Zier.werkzeugguertel)) {
      // Taschen mit Hammerstiel und Zange, sie hängen über den Saum.
      final y = math.min(tY + 2.6, saum - 1.6);
      for (final (s, x) in [(1.0, p.taillenBreite * 0.72), (-1.0, p.taillenBreite * 0.66)]) {
        final o = Offset(m * 0.5 + s * x, y);
        if (s > 0) c.drawLine(o.translate(0.6, 0), o.translate(1.0, 7.4), _linie(const Color(0xFFC79A5A), 1.1));
        _kasten(c, Rect.fromLTWH(o.dx - 1.9, o.dy, 3.8, 4.6), _leder);
        if (s < 0) {
          c.drawLine(o.translate(-0.7, 0.4), o.translate(-1.1, -2.2), _linie(const Color(0xFFC83C34), 0.9));
          c.drawLine(o.translate(0.7, 0.4), o.translate(1.0, -2.2), _linie(const Color(0xFFC83C34), 0.9));
        }
      }
    }
    if (z.contains(Zier.geraetAmGuertel)) {
      final o = Offset(m * 0.5 - p.taillenBreite * 0.7, tY + 2.0);
      _kasten(c, Rect.fromLTWH(o.dx - 1.7, o.dy, 3.4, 4.6), const Color(0xFF3B4450));
      c.drawCircle(o.translate(0, 1.6), 0.7, Paint()..color = _silber);
      c.drawLine(o.translate(-0.9, 3.4), o.translate(0.9, 3.4), _linie(const Color(0xFFE2B33A), 0.6));
    }
    if (z.contains(Zier.schluesselbund)) {
      final o = Offset(m * 0.5 + p.taillenBreite * 0.6, tY + 1.6);
      c.drawCircle(o.translate(0, 1.4), 1.5, _linie(_silber, 0.7));
      for (final (dx, dy) in const [(-1.0, 4.6), (0.1, 5.4), (1.2, 4.4)]) {
        c.drawLine(o.translate(dx * 0.5, 2.6), o.translate(dx, dy), _linie(FigurRig._tinte, 1.5));
        c.drawLine(o.translate(dx * 0.5, 2.6), o.translate(dx, dy), _linie(dx > 1 ? _gold : _silber, 0.9));
      }
    }
    if (z.contains(Zier.mappe) || z.contains(Zier.klemmbrett)) {
      // Unter den Arm geklemmt.
      final brett = z.contains(Zier.klemmbrett);
      final o = Offset(m * 0.4 + hs * sB * 0.78, sY + 10.0);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(hs * 0.16);
      final r = Rect.fromCenter(center: Offset.zero, width: 7.4 * (0.5 + 0.5 * p.frontAbs), height: 10.4);
      _kasten(c, r, brett ? const Color(0xFF8A6238) : const Color(0xFF4A2C1C));
      if (brett) {
        c.drawRect(r.deflate(0.9), Paint()..color = const Color(0xFFF2EDE2));
        c.drawRect(Rect.fromCenter(center: r.topCenter.translate(0, 0.6), width: 2.6, height: 1.2), Paint()..color = _silber);
        for (var i = 0; i < 4; i++) {
          c.drawLine(r.topLeft.translate(1.4, 2.8 + i * 1.6), r.topRight.translate(-1.4, 2.8 + i * 1.6), _linie(const Color(0x88566078), 0.4));
        }
      } else {
        c.drawCircle(Offset(-r.width * 0.2, 1.0), 0.8, Paint()..color = const Color(0xFFB02A2A));
      }
      c.restore();
    }
    for (final (zier, farbe) in const [(Zier.umhaengetasche, _leder), (Zier.posttasche, Color(0xFFB08A3E))]) {
      if (!z.contains(zier)) continue;
      final oben = Offset(m * 0.5 - hs * sB * 0.62, sY - 0.6), o = Offset(m * 0.4 + hs * p.taillenBreite * 0.92, tY + 3.0);
      final gurt = Path()
        ..moveTo(oben.dx, oben.dy)
        ..quadraticBezierTo(m + hs * 1.2, sY + 7.0, o.dx - hs * 1.0, o.dy);
      c.drawPath(gurt, _linie(_rand(farbe), 2.2));
      c.drawPath(gurt, _linie(shade(farbe, -0.08), 1.4));
      final tasche = Rect.fromCenter(center: o.translate(hs * 0.6 + nach * 0.3, 3.4), width: 8.4 * k, height: 7.2);
      if (zier == Zier.posttasche) {
        final zeitung = Rect.fromLTWH(tasche.left + 1.4, tasche.top - 2.6, tasche.width * 0.6, 4);
        c.drawRect(zeitung, Paint()..color = const Color(0xFFEDE8DA));
        c.drawRect(zeitung, _linie(const Color(0xAA3A3630), 0.5));
        c.drawLine(zeitung.topLeft.translate(0.7, 1.0), zeitung.topRight.translate(-0.7, 1.0), _linie(const Color(0xAA3A3630), 0.5));
      }
      _kasten(c, tasche, farbe, rund: 1.4);
      final klappe = Path()
        ..moveTo(tasche.left, tasche.top + 0.4)
        ..lineTo(tasche.right, tasche.top + 0.4)
        ..lineTo(tasche.right - 0.3, tasche.top + 3.0)
        ..quadraticBezierTo(tasche.center.dx, tasche.top + 5.4, tasche.left + 0.3, tasche.top + 3.0)
        ..close();
      c.drawPath(klappe, Paint()..color = shade(farbe, 0.12));
      c.drawPath(klappe, _linie(withAlpha(_rand(farbe), 0.8), 0.6));
      c.drawCircle(Offset(tasche.center.dx, tasche.top + 3.9), 0.65, Paint()..color = _gold);
    }
    if (z.contains(Zier.kameragurt)) {
      final a = Offset(m * 0.5 - hs * sB * 0.66, sY - 0.4), b = Offset(m * 0.4 + hs * p.taillenBreite * 0.86, tY + 2.0);
      final gurt = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(m + hs * 1.0, sY + 6.6, b.dx, b.dy);
      c.drawPath(gurt, _linie(FigurRig._tinte, 3.2));
      c.drawPath(gurt, _linie(const Color(0xFFC92F2C), 2.3));
      c.drawPath(gurt.shift(const Offset(-0.4, -0.4)), _linie(const Color(0x55FFFFFF), 0.5));
      _kameraGehaeuse(c, b.translate(hs * 0.4, 2.2), k);
    }
    if (z.contains(Zier.handtuch)) {
      final o = Offset(m * 0.5 - sB * 0.62, sY - 0.8);
      final tuch = Path()..addPolygon([o.translate(-2.2, 0), o.translate(1.8, -0.8), o.translate(2.4, vorn ? 9.4 : 7.4), o.translate(-1.8, vorn ? 10.2 : 8.2)], true);
      _umriss(c, tuch, const Color(0xFFE6E0D2), 1.0);
      c.drawPath(tuch, Paint()..color = const Color(0xFFF1ECDF));
      c.save();
      c.clipPath(tuch);
      for (final y in const [2.4, 4.8, 7.2, 9.6]) {
        c.drawLine(o.translate(-4, y + 0.6), o.translate(4, y), _linie(const Color(0xAA3E6EA6), 0.7));
      }
      c.restore();
    }
  }

  void _kameraGehaeuse(Canvas c, Offset o, double k) {
    final r = Rect.fromCenter(center: o, width: 7.2 * k, height: 4.8);
    c.drawRect(Rect.fromCenter(center: r.topCenter, width: 2.8 * k, height: 1.6), Paint()..color = const Color(0xFF26262C));
    _kasten(c, r, const Color(0xFF2E2E36));
    c.drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 1.1), Paint()..color = _silber);
    c.drawCircle(o.translate(0, 0.5), 1.9, Paint()..color = _silber);
    c.drawCircle(o.translate(0, 0.5), 1.4, Paint()..color = const Color(0xFF14161E));
    c.drawCircle(o.translate(-0.4, 0.1), 0.45, Paint()..color = const Color(0xAA9AD0E8));
  }

  /// Am Hals und über den Schultern, nach Kragen und Schal.
  void _zierHals(Canvas c, _Pose p, double m, double nach) {
    final g = p.a.gewand, z = g.zier;
    if (g.fliege && p.front > -0.15) _fliege(c, p, m);
    if (z.isEmpty) return;
    final sY = p.schulterY, tY = p.tailleY;
    final k = 0.5 + 0.5 * p.frontAbs;
    final vorn = p.front > -0.15;
    if (vorn) _rokokoHals(c, p, m);

    void kette(Color f, double tief, {double dick = 0.7}) => c.drawPath(
          Path()
            ..moveTo(m - 3.6 * k, sY - 1.6)
            ..quadraticBezierTo(m - 2.4 * k, sY + tief * 0.7, m + nach * 0.2, sY + tief)
            ..quadraticBezierTo(m + 2.4 * k, sY + tief * 0.7, m + 3.6 * k, sY - 1.6),
          _linie(f, dick),
        );

    if (vorn) {
      final u = m + nach * 0.2;
      if (z.contains(Zier.stoppuhr)) {
        kette(const Color(0xFF1B1A1E), 11, dick: 0.9);
        final o = Offset(u, sY + 12.6);
        c.drawRect(Rect.fromCenter(center: o.translate(0, -2.3), width: 1.2, height: 1.2), Paint()..color = _silber);
        c.drawCircle(o, 2.3, Paint()..color = FigurRig._tinte);
        c.drawCircle(o, 1.9, Paint()..color = _silber);
        c.drawCircle(o, 1.35, Paint()..color = const Color(0xFFF7F3EA));
        c.drawLine(o, o.translate(0.7, -0.7), _linie(const Color(0xFFB03028), 0.5));
      }
      if (z.contains(Zier.anhaenger)) {
        kette(_silber, 8.4);
        final o = Offset(u, sY + 9.6);
        c.drawCircle(o, 1.4, Paint()..color = const Color(0x8890C4D8));
        c.drawCircle(o, 1.4, _linie(_silber, 0.7));
      }
      if (z.contains(Zier.stempelkette)) {
        kette(_gold, 9.6);
        final o = Offset(u, sY + 11.0);
        c.drawLine(o.translate(0, -1.6), o.translate(0, 0.6), _linie(const Color(0xFF5A3420), 1.6));
        _kasten(c, Rect.fromCenter(center: o.translate(0, 1.6), width: 3.6, height: 1.8), const Color(0xFF7A4426), rund: 0.4, rand: 0.7);
      }
      if (z.contains(Zier.brilleAnKette)) {
        kette(_gold, 7.6, dick: 0.5);
        for (final s in const [-1.0, 1.0]) {
          c.drawCircle(Offset(u + s * 1.5 * k, sY + 8.4), 1.2, Paint()..color = const Color(0x6690C4D8));
          c.drawCircle(Offset(u + s * 1.5 * k, sY + 8.4), 1.2, _linie(const Color(0xFF3A2A20), 0.6));
        }
      }
      if (z.contains(Zier.kamera)) {
        kette(const Color(0xFF2A1D16), 12.4, dick: 1.2);
        _kameraGehaeuse(c, Offset(u, tY - 0.6), k);
      }
      if (z.contains(Zier.stirnlampe)) {
        final band = Path()
          ..moveTo(m - 4.2 * k, sY - 2.2)
          ..quadraticBezierTo(m, sY + 4.4, m + 4.2 * k, sY - 2.2);
        c.drawPath(band, _linie(FigurRig._tinte, 2.0));
        c.drawPath(band, _linie(const Color(0xFFD8682E), 1.3));
        final o = Offset(m, sY + 1.8);
        _kasten(c, Rect.fromCenter(center: o, width: 3.6 * k, height: 2.6), const Color(0xFF2E3036), rand: 0.8);
        c.drawCircle(o, 0.95, Paint()..color = const Color(0xFFFFF0BE));
      }
    }
    if (z.contains(Zier.imkernetz) && !vorn || z.contains(Zier.imkernetz) && p.seiteAbs > 0.5) _imkerhut(c, p, sY);
  }

  void _fliege(Canvas c, _Pose p, double m) {
    final k = 0.5 + 0.5 * p.frontAbs;
    final farbe = p.a.gewand.fliegenFarbe;
    final o = Offset(m, p.schulterY + 0.9);
    final form = Path()
      ..addPolygon([o, o.translate(-3.6 * k, -2.0), o.translate(-3.6 * k, 2.0)], true)
      ..addPolygon([o, o.translate(3.6 * k, -2.0), o.translate(3.6 * k, 2.0)], true);
    c.drawPath(form, _linie(_rand(farbe), 1.2));
    c.drawPath(form, Paint()..color = farbe);
    c.drawCircle(o, 1.1, Paint()..color = shade(farbe, luminance(farbe) > 0.5 ? -0.15 : 0.25));
  }

  /// Stola: liegt über Schultern und Oberarmen, darum nach den Armen.
  void _stola(Canvas c, _Pose p) {
    final sY = p.schulterY, sB = p.schulterBreite, m = p.seite * sB * 0.44;
    final nach = -math.sin(p.walk * 2 + 0.6) * 1.4 * p.move;
    final k = 0.5 + 0.5 * p.frontAbs;
    final vorn = p.front > -0.15;
    const f = Color(0xFFF2EEE6);
    final sB2 = sB + 3.2 - 1.6 * p.seiteAbs;
    final tuch = Path()
      ..moveTo(-3.6 + m * 0.4, sY - 2.4)
      ..quadraticBezierTo(-sB2 * 0.8, sY - 1.4, -sB2, sY + 3.4)
      ..quadraticBezierTo(-sB2 - 0.4, sY + 8.0, -sB2 + 0.6, sY + 10.4);
    if (vorn) {
      tuch
        ..quadraticBezierTo(m - sB * 0.5, sY + 9.6, m - 1.8 * k, sY + 6.2)
        ..lineTo(m + 1.8 * k, sY + 6.2)
        ..quadraticBezierTo(m + sB * 0.5, sY + 9.6, sB2 - 0.6, sY + 10.4);
    } else {
      tuch.quadraticBezierTo(m, sY + 14.6, sB2 - 0.6, sY + 10.4);
    }
    tuch
      ..quadraticBezierTo(sB2 + 0.4, sY + 8.0, sB2, sY + 3.4)
      ..quadraticBezierTo(sB2 * 0.8, sY - 1.4, 3.6 + m * 0.4, sY - 2.4)
      ..quadraticBezierTo(m * (vorn ? 1.0 : 0.4), sY + (vorn ? 5.6 : -0.8), -3.6 + m * 0.4, sY - 2.4)
      ..close();
    // Fransen unter dem Saum.
    final fr = _linie(const Color(0xFFE3DCCE), 0.6);
    for (var i = 0; i <= 14; i++) {
      final t = i / 14 * 2 - 1;
      final y = vorn ? sY + 6.4 + 4.2 * t.abs() : sY + 14.0 - 3.8 * t * t - 1.2;
      c.drawLine(Offset(t * (sB2 - 0.4), y), Offset(t * (sB2 - 0.2) + nach * 0.3, y + 2.8), fr);
    }
    _umriss(c, tuch, f, 1.2);
    _koerperflaeche(c, tuch, f, Rect.fromLTRB(-sB2, sY - 2, sB2, sY + 12));
    final falte = _linie(const Color(0x66786E7C), 0.6);
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(m * 0.4 + s * 3.4, sY - 0.6)
          ..quadraticBezierTo(s * sB2 * 0.7, sY + 2.0, s * (sB2 - 1.4), sY + 8.4),
        falte,
      );
    }
  }

  static const _wolle = [Color(0xFF6E86A4), Color(0xFFC9A24A), Color(0xFF5B7D52), Color(0xFFA8453E)];

  /// In viele karierte Wolldecken gewickelt: eine über der anderen, die oberste nur um die Schultern.
  /// Im Sitzen ([huefte], um [tiefer] gesunken) liegen sie auch über den Knien, nur die Füße sehen heraus.
  void _wolldecken(Canvas c, _Pose p, {double? huefte, double tiefer = 0}) {
    final oben = p.schulterY + tiefer, sB = p.schulterBreite + 2.6, vor = huefte == null ? 0.0 : p.vorX * 10.4 * p.hm;
    for (var i = 0; i < _wolle.length; i++) {
      final f = _stoff(_wolle[i]), k = 1 - i / (_wolle.length - 1);
      final unten = huefte == null ? oben + 13 + 22 * k : oben + 11 + (-4.4 - oben - 11) * k;
      final b = sB + 1.4 + 2.8 * k, dx = vor * k, wo = math.sin(i * 2.4) * 1.2;
      final form = Path()
        ..moveTo(-4.6, oben - 3.4 + i * 0.3)
        ..cubicTo(-sB * 0.7, oben - 2.6, -b * 0.94, oben + 0.6, -b, oben + 6)
        ..quadraticBezierTo(-b - 1.2 + math.min(0, dx), (oben + unten) / 2 + 2, -b + math.min(0, dx) + 0.6, unten + wo)
        ..quadraticBezierTo(dx - b * 0.5, unten + 3.2 - wo, dx, unten + 1.2)
        ..quadraticBezierTo(dx + b * 0.5, unten + 3.0 + wo, b + math.max(0, dx) - 0.6, unten - wo)
        ..quadraticBezierTo(b + 1.2 + math.max(0, dx), (oben + unten) / 2 + 2, b, oben + 6)
        ..cubicTo(b * 0.94, oben + 0.6, sB * 0.7, oben - 2.6, 4.6, oben - 3.4 + i * 0.3)
        ..quadraticBezierTo(0, oben + (p.front > -0.15 ? 3.4 : -2.6), -4.6, oben - 3.4 + i * 0.3)
        ..close();
      final feld = form.getBounds();
      _umriss(c, form, f, 1.2);
      c.drawPath(form, Paint()..shader = Gradient.linear(feld.centerLeft, feld.centerRight, [shade(f, 0.2), f, shade(f, -0.32)], const [0, 0.5, 1]));
      c.save();
      c.clipPath(form);
      final dunkel = _linie(withAlpha(shade(f, -0.55), 0.5), 1.3), hell = _linie(withAlpha(shade(f, 0.7), 0.5), 0.5);
      for (var x = feld.left - 6 + i; x < feld.right + 6; x += 5.4) {
        c.drawLine(Offset(x * 0.7 + dx * 0.1, oben - 3), Offset(x + 0.6, unten + 5), dunkel);
        c.drawLine(Offset(x * 0.7 + 1.9 + dx * 0.1, oben - 3), Offset(x + 3.2, unten + 5), hell);
      }
      for (var y = unten - 1.6; y > oben + 1; y -= 5.2) {
        c.drawPath(Path()..moveTo(feld.left - 1, y)..quadraticBezierTo(dx, y + 2.6, feld.right + 1, y), dunkel);
        c.drawPath(Path()..moveTo(feld.left - 1, y - 2.2)..quadraticBezierTo(dx, y + 0.4, feld.right + 1, y - 2.2), hell);
      }
      // Wo die Decke übereinanderschlägt.
      if (p.front > -0.15) c.drawPath(Path()..moveTo(2.4, oben)..quadraticBezierTo(dx * 0.4 - 1.6, (oben + unten) / 2, dx * 0.7 - 3.2, unten + 4), _linie(withAlpha(shade(f, -0.7), 0.55), 0.9));
      c.restore();
    }
  }

  /// Imkerhut, der an seiner Schnur auf dem Rücken hängt.
  void _imkerhut(Canvas c, _Pose p, double sY) {
    final hinten = p.front <= -0.15;
    final o = Offset(hinten ? p.seite * -2.0 : -p.seite.sign * p.schulterBreite * 1.15, sY + 5.6);
    final b = hinten ? 15.0 : 5.6;
    final krempe = Path()..addOval(Rect.fromCenter(center: o, width: b, height: 12.4));
    _umriss(c, krempe, const Color(0xFFD9BE84), 1.3);
    c.drawPath(krempe, Paint()..shader = Gradient.radial(o.translate(-2, -2), 9, const [Color(0xFFEBD6A2), Color(0xFFC09C5C)]));
    c.drawOval(Rect.fromCenter(center: o, width: b * 0.55, height: 6.8), Paint()..color = const Color(0xFFB08E52));
    c.drawOval(Rect.fromCenter(center: o, width: b * 0.55, height: 6.8), _linie(const Color(0xFF4A3420), 0.8));
    final netz = Path()..addPolygon([o.translate(-b * 0.46, 3), o.translate(b * 0.46, 3), o.translate(b * 0.36, 13), o.translate(-b * 0.36, 13)], true);
    c.drawPath(netz, Paint()..color = const Color(0x4AF4F4F4));
    c.save();
    c.clipPath(netz);
    for (var i = -6; i < 14; i++) {
      c.drawLine(o.translate(i * 1.5 - 6, 0), o.translate(i * 1.5 + 6, 14), _linie(const Color(0x55FFFFFF), 0.35));
      c.drawLine(o.translate(i * 1.5 + 6, 0), o.translate(i * 1.5 - 6, 14), _linie(const Color(0x55FFFFFF), 0.35));
    }
    c.restore();
  }

  /// Auf Arm und Handgelenk: Klebeband, Nadelkissen, Armbanduhr.
  void _zierArm(Canvas c, _Pose p, double seite, Offset ell, Offset hand, double dick) {
    final z = p.a.gewand.zier;
    if (z.isEmpty || seite < 0) return;
    final d = hand - ell;
    if (d.distance < 1e-6) return;
    final r = d / d.distance, q = Offset(-r.dy, r.dx);
    if (z.contains(Zier.klebeband)) {
      for (final t in const [0.18, 0.42, 0.66]) {
        final o = Offset.lerp(ell, hand, t)!;
        c.drawLine(o - q * dick * 0.42, o + q * dick * 0.42, _linie(const Color(0xFFF1EDE2), 1.3));
      }
    }
    final gelenk = hand - r * 0.6;
    if (z.contains(Zier.nadelkissen)) {
      c.drawCircle(gelenk, 2.1, Paint()..color = FigurRig._tinte);
      c.drawCircle(gelenk, 1.7, Paint()..color = const Color(0xFFC23A46));
      for (final (x, y) in const [(-0.7, -0.6), (0.4, -0.9), (0.7, 0.3), (-0.3, 0.5)]) {
        c.drawLine(gelenk.translate(x, y), gelenk.translate(x * 2.4, y * 2.4 - 0.6), _linie(const Color(0xFFE8ECF0), 0.35));
      }
    }
    if (z.contains(Zier.armbanduhr)) {
      c.drawLine(gelenk - q * dick * 0.38, gelenk + q * dick * 0.38, _linie(const Color(0xFF1E1A1C), 1.5));
      c.drawCircle(gelenk, 1.5, Paint()..color = _silber);
      c.drawCircle(gelenk, 1.05, Paint()..color = const Color(0xFFF6F2E8));
    }
  }

  /// Was in der herabhängenden Hand liegt.
  void _last(Canvas c, _Pose p, Last last, Offset hand) {
    final k = 0.55 + 0.45 * p.seiteAbs;
    final pendel = math.sin(p.walk) * p.move * 0.12;
    c.save();
    c.translate(hand.dx, hand.dy + 0.6);
    c.rotate(pendel);
    switch (last) {
      case Last.koffer:
        _kasten(c, Rect.fromLTWH(-6.2 * k, 2.0, 12.4 * k, 8.6), const Color(0xFF6A4228));
        c.drawArc(Rect.fromCenter(center: const Offset(0, 1.8), width: 4.4 * k, height: 3.4), math.pi, math.pi, false, _linie(const Color(0xFF2A1810), 1.2));
        for (final x in const [-3.2, 3.2]) {
          c.drawRect(Rect.fromCenter(center: Offset(x * k, 3.6), width: 1.3, height: 1.4), Paint()..color = _gold);
        }
        c.drawLine(Offset(-6.0 * k, 5.4), Offset(6.0 * k, 5.4), _linie(const Color(0x88201008), 0.6));
      case Last.arzttasche:
        final form = Path()
          ..moveTo(-5.4 * k, 10.2)
          ..lineTo(-5.0 * k, 4.8)
          ..quadraticBezierTo(-3.0 * k, 2.0, 0, 2.0)
          ..quadraticBezierTo(3.0 * k, 2.0, 5.0 * k, 4.8)
          ..lineTo(5.4 * k, 10.2)
          ..close();
        _umriss(c, form, const Color(0xFF2A2428), 1.4);
        c.drawPath(form, Paint()..shader = Gradient.linear(const Offset(-5, 2), const Offset(5, 10), const [Color(0xFF55494E), Color(0xFF2E272B), Color(0xFF17131A)], const [0, 0.5, 1]));
        c.drawArc(Rect.fromCenter(center: const Offset(0, 2.2), width: 4.6 * k, height: 3.8), math.pi, math.pi, false, _linie(const Color(0xFF17131A), 1.2));
        c.drawLine(Offset(-4.0 * k, 4.2), Offset(4.0 * k, 4.2), _linie(_gold, 0.8));
        c.drawCircle(const Offset(0, 4.4), 0.8, Paint()..color = _gold);
      case Last.laterne:
        c.drawArc(Rect.fromCenter(center: const Offset(0, 2.6), width: 4.4, height: 5.2), math.pi, math.pi, false, _linie(const Color(0xFF3A3A40), 0.8));
        c.drawCircle(const Offset(0, 6.4), 12.0, Paint()..shader = Gradient.radial(const Offset(0, 6.4), 12.0, const [Color(0xAAFFCF7A), Color(0x44FFB850), Color(0x00FFAE45)], const [0, 0.45, 1]));
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-3.0, 2.8, 6.0, 7.2), const Radius.circular(1.2)), Paint()..color = const Color(0xFF3E3A36));
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-2.3, 3.8, 4.6, 5.2), const Radius.circular(1.0)), Paint()..shader = Gradient.linear(const Offset(0, 3.8), const Offset(0, 9.0), const [Color(0xFFFFEDB8), Color(0xFFF8BC58)]));
        c.drawOval(Rect.fromCenter(center: const Offset(0, 6.8), width: 1.5, height: 2.8), Paint()..color = const Color(0xFFFFFFF2));
        c.drawRect(const Rect.fromLTWH(-2.6, 2.2, 5.2, 1.2), Paint()..color = const Color(0xFF55504A));
        c.drawRect(const Rect.fromLTWH(-3.0, 9.2, 6.0, 1.0), Paint()..color = const Color(0xFF55504A));
      case Last.taschenlampe:
        _kasten(c, const Rect.fromLTWH(-1.2, -1.6, 2.4, 6.8), const Color(0xFF34363E));
        c.drawPath(Path()..addPolygon(const [Offset(-1.3, 5.0), Offset(1.3, 5.0), Offset(2.2, 7.4), Offset(-2.2, 7.4)], true), Paint()..color = const Color(0xFF55585F));
        c.drawLine(const Offset(-2.0, 7.5), const Offset(2.0, 7.5), _linie(const Color(0xFFE6E2CE), 0.9));
      case Last.aktentasche:
        _kasten(c, Rect.fromLTWH(-5.6 * k, 2.2, 11.2 * k, 7.6), const Color(0xFF7A4B2A));
        c.drawArc(Rect.fromCenter(center: const Offset(0, 2.2), width: 3.8 * k, height: 3.2), math.pi, math.pi, false, _linie(const Color(0xFF2A1810), 1.1));
        c.drawPath(
          Path()
            ..moveTo(-5.6 * k, 2.4)
            ..lineTo(-4.6 * k, 6.4)
            ..lineTo(4.6 * k, 6.4)
            ..lineTo(5.6 * k, 2.4),
          _linie(const Color(0xAA2A1810), 0.7),
        );
        c.drawRect(Rect.fromCenter(center: const Offset(0, 6.4), width: 1.6, height: 1.6), Paint()..color = _gold);
      case Last.paket:
        c.rotate(-pendel);
        final r = Rect.fromLTWH(-5.6 * k, -2.6, 11.2 * k, 7.4);
        _kasten(c, r, const Color(0xFFB98B54));
        final schnur = _linie(const Color(0xFFE9DDBE), 0.8);
        c.drawLine(r.topCenter, r.bottomCenter, schnur);
        c.drawLine(r.centerLeft, r.centerRight, schnur);
        c.drawCircle(r.center, 1.0, Paint()..color = const Color(0xFFE9DDBE));
      case Last.umschlag:
        final r = Rect.fromLTWH(-4.2 * k, -1.0, 8.4 * k, 5.4);
        c.drawRect(r.inflate(0.6), Paint()..color = FigurRig._tinte);
        c.drawRect(r, Paint()..color = const Color(0xFFF3ECDC));
        c.drawPath(
          Path()
            ..moveTo(r.left, r.top)
            ..lineTo(0, r.top + 3.0)
            ..lineTo(r.right, r.top),
          _linie(const Color(0xFFB5A98E), 0.6),
        );
      case Last.blumen:
        c.drawPath(Path()..addPolygon(const [Offset(-0.8, 4.4), Offset(0.8, 4.4), Offset(4.2, -4.6), Offset(-4.2, -4.6)], true), Paint()..color = const Color(0xFFEDE4D2));
        c.drawPath(Path()..addPolygon(const [Offset(-0.8, 4.4), Offset(0.8, 4.4), Offset(4.2, -4.6), Offset(-4.2, -4.6)], true), _linie(FigurRig._tinte, 0.7));
        for (final (i, f) in const [Color(0xFFE7C04A), Color(0xFFD88FA8), Color(0xFFF1EBDD), Color(0xFFD88FA8), Color(0xFFE7C04A)].indexed) {
          final o = Offset(-4.0 + i * 2.0, -5.6 - (i.isEven ? 0 : 1.8));
          c.drawCircle(o.translate(0, 1.2), 1.5, Paint()..color = const Color(0xFF4F7A48));
          c.drawCircle(o, 1.9, Paint()..color = FigurRig._tinte);
          c.drawCircle(o, 1.5, Paint()..color = f);
          c.drawCircle(o, 0.5, Paint()..color = shade(f, -0.35));
        }
      case Last.korb:
        c.drawArc(Rect.fromCenter(center: const Offset(0, 3.6), width: 8.4 * k, height: 8.0), math.pi, math.pi, false, _linie(const Color(0xFF6B4A26), 1.2));
        final form = Path()..addPolygon([Offset(-5.4 * k, 3.4), Offset(5.4 * k, 3.4), Offset(4.2 * k, 9.4), Offset(-4.2 * k, 9.4)], true);
        _umriss(c, form, const Color(0xFF9A6E3A), 1.3);
        c.drawPath(form, Paint()..color = const Color(0xFFB4854A));
        for (final y in const [5.2, 7.2]) {
          c.drawLine(Offset(-4.8 * k, y), Offset(4.8 * k, y), _linie(const Color(0xAA6B4A26), 0.7));
        }
        c.drawOval(Rect.fromCenter(center: const Offset(0, 3.2), width: 9.6 * k, height: 2.6), Paint()..color = const Color(0xFFE9E1CF));
      case Last.buecher:
        c.rotate(-pendel);
        for (final (i, f) in const [Color(0xFF3E5A78), Color(0xFF8C3B34), Color(0xFF4F6B45)].indexed) {
          _kasten(c, Rect.fromLTWH(-4.8 * k + (i == 1 ? 0.6 : 0), 2.6 - i * 2.5, 9.6 * k, 2.4), f);
        }
      case Last.geigenkasten:
        c.rotate(-0.5 * (p.vorX >= 0 ? 1 : -1));
        final form = Path()
          ..addOval(Rect.fromCenter(center: const Offset(0, 9.2), width: 7.4, height: 7.0))
          ..addOval(Rect.fromCenter(center: const Offset(0, 4.4), width: 5.8, height: 5.6))
          ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.7, -4.4, 1.7, 5), const Radius.circular(1.2)));
        _umriss(c, form, const Color(0xFF241B22), 1.4);
        c.drawPath(form, Paint()..color = const Color(0xFF4A3640));
        c.drawLine(const Offset(-1.6, 11.4), const Offset(-1.6, 6.8), _linie(const Color(0x44FFFFFF), 0.8));
        c.drawCircle(const Offset(1.8, 6.8), 0.7, Paint()..color = _gold);
      case Last.tuete:
        final form = Path()..addPolygon([Offset(-3.8 * k, 1.4), Offset(3.8 * k, 1.4), Offset(4.2 * k, 9.4), Offset(-4.2 * k, 9.4)], true);
        _umriss(c, form, const Color(0xFFC9B48C), 1.2);
        c.drawPath(form, Paint()..color = const Color(0xFFD8C6A0));
        c.drawLine(Offset(-3.6 * k, 2.6), Offset(3.6 * k, 2.6), _linie(const Color(0x88705A36), 0.6));
      case Last.schirm:
        break;
      case Last.schirmzu:
        c.rotate(0.12);
        c.drawLine(const Offset(0, -1.5), const Offset(0, 13), _linie(FigurRig._tinte, 3.4));
        c.drawLine(const Offset(0, 0.5), const Offset(0, 11.5), _linie(const [Color(0xFF7C2F3A), Color(0xFF2F4B66), Color(0xFF3C5A46), Color(0xFF6A5638), Color(0xFF4C3F66)][p.a.variante % 5], 2.4));
        c.drawArc(Rect.fromCenter(center: const Offset(1.4, -1.6), width: 2.8, height: 3.2), math.pi, math.pi, false, _linie(const Color(0xFF6B4326), 1.1));
    }
    c.restore();
  }

  /// Am Kopf, nach Haar und Hut: Stifte, Brillen, Schleier, Pflaster.
  void _zierKopf(Canvas c, _Pose p, Offset k, double r) {
    final g = p.a.gewand, z = g.zier;
    if (z.isEmpty) return;
    final s = p.seite, vorn = p.front > -0.15;
    _rokokoKopf(c, p, k, r);
    if (z.contains(Zier.haarnetz)) {
      final kappe = Path()..addArc(Rect.fromCenter(center: k.translate(0, -r * 0.2), width: r * 2.1, height: r * 1.9), math.pi, math.pi);
      c.save();
      c.clipPath(kappe);
      for (var i = -6; i <= 6; i++) {
        c.drawLine(k.translate(i * 1.7 - 5, -r * 1.3), k.translate(i * 1.7 + 5, 0), _linie(const Color(0x66FFFFFF), 0.4));
        c.drawLine(k.translate(i * 1.7 + 5, -r * 1.3), k.translate(i * 1.7 - 5, 0), _linie(const Color(0x66FFFFFF), 0.4));
      }
      c.restore();
    }
    if (z.contains(Zier.stiftOhr)) {
      // Am Ohr, das man sieht: von vorn rechts im Bild, seitlich das nahe.
      final v = vorn ? (p.seiteAbs > 0.3 ? -s.sign : 1.0) : 1.0;
      final o = k.translate(v * r * (p.seiteAbs > 0.3 ? 1.02 - 0.5 * p.seiteAbs : 0.95), -r * 0.12);
      final vor = p.seiteAbs > 0.3 ? s.sign : -v * 0.2;
      final a = o.translate(-vor * 2.2, 0.9), b = o.translate(vor * 3.0, -1.5);
      c.drawLine(a, b, _linie(FigurRig._tinte, 2.0));
      c.drawLine(a, b, _linie(g.stiftFarbe, 1.25));
      c.drawLine(Offset.lerp(a, b, 0.86)!, b, _linie(const Color(0xFFF0DCB4), 1.0));
    }
    if (z.contains(Zier.stiftHaar)) {
      for (final (i, f) in const [Color(0xFF2E5FA8), Color(0xFFC23A32), Color(0xFF2F7A4E)].indexed) {
        final o = k.translate(-s * 2.4 + (i - 1) * 2.6, -r * 1.02);
        final a = o.translate((i - 1) * 1.0, 2.0), b = o.translate((i - 1) * 2.8 + 0.6, -4.4);
        c.drawLine(a, b, _linie(FigurRig._tinte, 1.8));
        c.drawLine(a, b, _linie(f, 1.1));
      }
    }
    if (vorn && (z.contains(Zier.schutzbrille) || z.contains(Zier.sonnenbrille))) {
      final schutz = z.contains(Zier.schutzbrille);
      final y = k.dy - r * (schutz ? 0.62 : 0.86), x = k.dx + s * r * 0.36;
      if (schutz) {
        c.drawPath(
          Path()
            ..moveTo(k.dx - r * 0.98, y + 1.0)
            ..quadraticBezierTo(x, y - 0.8, k.dx + r * 0.98, y + 1.0),
          _linie(const Color(0xFF2A1D16), 1.7),
        );
      }
      final abstand = r * 0.42 * (0.5 + 0.5 * p.frontAbs);
      for (final v in const [-1.0, 1.0]) {
        final o = Offset(x + v * abstand, y);
        final glas = Rect.fromCenter(center: o, width: (schutz ? 5.0 : 4.8) * (0.55 + 0.45 * p.frontAbs), height: schutz ? 4.2 : 3.4);
        c.drawOval(glas, Paint()..color = schutz ? const Color(0xFF8FB8B0) : const Color(0xFF23202A));
        c.drawOval(glas, _linie(schutz ? const Color(0xFF6A4A2A) : const Color(0xFF7A3A2A), schutz ? 1.1 : 0.7));
        c.drawArc(glas.deflate(1.0), 3.6, 1.2, false, _linie(const Color(0xAAFFFFFF), 0.5));
      }
      c.drawLine(Offset(x - 0.6, y), Offset(x + 0.6, y), _linie(const Color(0xFF3A2A20), 0.8));
    }
    if (vorn && z.contains(Zier.pflasterNase)) {
      final o = k.translate(s * r * 0.55, r * 0.34);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(0.12);
      final rr = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 4.6, height: 1.7), const Radius.circular(0.8));
      c.drawRRect(rr, Paint()..color = const Color(0xFFF1D8B8));
      c.drawRRect(rr, _linie(const Color(0xAA8A5A3A), 0.4));
      c.drawRect(Rect.fromCenter(center: Offset.zero, width: 1.4, height: 1.3), Paint()..color = const Color(0xFFFBF0E0));
      c.restore();
    }
    // Die Seifenblasenpfeife im Mundwinkel. Wer redet oder lacht, hat sie eingesteckt.
    if (vorn && z.contains(Zier.pfeife) && p.redet < 0.1 && p.lachen < 0.1) {
      final v = s < -0.2 ? -1.0 : 1.0;
      final mund = Offset(k.dx + s * r * 0.43 + s * 0.7 + v * 0.9, k.dy + r * 0.76), kopf = mund.translate(v * (3.6 + 1.6 * p.seiteAbs), 1.9);
      final stiel = Path()
        ..moveTo(mund.dx, mund.dy)
        ..quadraticBezierTo(mund.dx + v * 2.2, mund.dy + 0.3, kopf.dx, kopf.dy + 0.7);
      c.drawPath(stiel, _linie(FigurRig._tinte, 2.0));
      c.drawPath(stiel, _linie(const Color(0xFF3A2418), 1.1));
      final holz = Path()
        ..moveTo(kopf.dx - 1.8, kopf.dy - 2.7)
        ..lineTo(kopf.dx + 1.8, kopf.dy - 2.7)
        ..quadraticBezierTo(kopf.dx + 2.0, kopf.dy + 1.7, kopf.dx, kopf.dy + 1.8)
        ..quadraticBezierTo(kopf.dx - 2.0, kopf.dy + 1.7, kopf.dx - 1.8, kopf.dy - 2.7)
        ..close();
      _umriss(c, holz, const Color(0xFF8A4E2A), 0.8);
      c.drawPath(holz, Paint()..color = const Color(0xFF8A4E2A));
      c.drawLine(kopf.translate(-0.8, -1.8), kopf.translate(-0.7, 0.4), _linie(const Color(0xAAE0A878), 0.6));
      c.drawOval(Rect.fromCenter(center: kopf.translate(0, -2.7), width: 3.6, height: 1.3), Paint()..color = const Color(0xFFCDEBF7));
    }
    if (z.contains(Zier.schleier)) {
      final schleier = Path()
        ..moveTo(k.dx - r * 1.16, k.dy - r * 0.5)
        ..quadraticBezierTo(k.dx, k.dy - r * (vorn ? 0.9 : 1.3), k.dx + r * 1.16, k.dy - r * 0.5)
        ..quadraticBezierTo(k.dx + r * 1.5, k.dy + r * 1.0, k.dx + r * 1.5, k.dy + r * 2.5)
        ..quadraticBezierTo(k.dx, k.dy + r * (vorn ? 1.0 : 3.2), k.dx - r * 1.5, k.dy + r * 2.5)
        ..quadraticBezierTo(k.dx - r * 1.5, k.dy + r * 1.0, k.dx - r * 1.16, k.dy - r * 0.5)
        ..close();
      c.drawPath(schleier, Paint()..color = Color(vorn ? 0x2EF6EEE6 : 0x88EFE4DC));
      c.drawPath(schleier, _linie(const Color(0x77F6EEE6), 0.7));
      for (final x in const [-0.8, -0.35, 0.35, 0.8]) {
        c.drawPath(
          Path()
            ..moveTo(k.dx + x * r * 0.9, k.dy - r * 0.6)
            ..quadraticBezierTo(k.dx + x * r * 1.4, k.dy + r * 0.8, k.dx + x * r * 1.6, k.dy + r * 1.7),
          _linie(const Color(0x3CFFFFFF), 0.6),
        );
      }
    }
  }

  /// Am Hut, in dessen Koordinaten: Angelfliegen, Feder, Bleistift.
  void _zierHut(Canvas c, _Pose p) {
    final z = p.a.gewand.zier;
    if (z.contains(Zier.hutFliegen)) {
      const farben = [Color(0xFFE2503C), Color(0xFFF0C23A), Color(0xFF3FA0C8), Color(0xFFEDEDED), Color(0xFF7CB24A)];
      for (var i = 0; i < 5; i++) {
        final o = Offset(-5.2 + i * 2.6, -4.6 + (i.isEven ? 0.5 : -0.4));
        c.drawLine(o.translate(-1.0, 0.9), o.translate(1.1, -1.0), _linie(farben[i], 1.1));
        c.drawLine(o.translate(-0.9, -0.7), o.translate(0.7, 0.9), _linie(farben[(i + 2) % 5], 0.6));
      }
    }
    if (z.contains(Zier.hutFeder)) {
      final v = p.seite > 0.3 ? -1.0 : 1.0;
      final feder = Path()
        ..moveTo(v * 5.4, -4.2)
        ..quadraticBezierTo(v * 5.6, -11.0, v * 9.6, -14.6)
        ..quadraticBezierTo(v * 10.0, -8.4, v * 6.4, -4.0)
        ..close();
      _umriss(c, feder, const Color(0xFF3A6EA8), 0.9);
      c.drawPath(feder, Paint()..color = const Color(0xFF4E8CC8));
      for (var i = 0; i < 4; i++) {
        final t = 0.2 + i * 0.2;
        c.drawLine(Offset(v * (5.5 + t * 1.2), -4.6 - t * 8), Offset(v * (6.6 + t * 2.4), -5.2 - t * 8), _linie(const Color(0xFF1C2E4A), 0.7));
      }
    }
    if (z.contains(Zier.hutStift)) {
      final v = p.seite > 0.3 ? -1.0 : 1.0;
      c.drawLine(Offset(v * 3.6, -3.4), Offset(v * 6.2, -9.0), _linie(FigurRig._tinte, 1.8));
      c.drawLine(Offset(v * 3.6, -3.4), Offset(v * 6.2, -9.0), _linie(const Color(0xFFE0B23C), 1.1));
    }
  }
}
