part of 'ding_painter.dart';

/// Was von der Grube unter der Burg übrig ist: Fels, Holz und Lampen.
extension _Grube on DingPainter {
  static const _fels = Color(0xFF6E6A66);
  static const _holz = Color(0xFF7A5A3A);
  static const _flamme = Color(0xFFFFD98A);

  bool grube(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'felsspalt':
        _felsspalt(pen, rng);
      case 'felsbrocken':
        _felsbrocken(pen, rng);
      case 'grubenholz':
        _grubenholz(pen, rng);
      case 'lampenbrett':
        _lampenbrett(pen);
      case 'geleucht':
        _geleucht(pen);
      case 'kleiner_ritter':
        _kleinerRitter(pen);
      case 'tuba':
        _tubaStuhl(pen);
      default:
        return false;
    }
    return true;
  }

  /// Eine Felswand mit einem Riss, durch den ein Kind passt. Dahinter ist Licht.
  void _felsspalt(IsoPen pen, Rng rng) {
    pen.box(0, 0.06, 1, 0.96, 0, 1.5, shade(_fels, -0.12));
    pen.quader(0, 0.06, 1, 0.96, 0, 1.5, _fels, rng, lage: 0.34, stein: 0.5);
    for (final (u, z, r) in const [(0.18, 1.5, 0.22), (0.5, 1.56, 0.26), (0.82, 1.48, 0.22)]) {
      pen.sphere(u, 0.5, z, r, shade(_fels, rng.nextDouble() * 0.12), squash: 0.6);
    }
    void riss() {
      Path form(double k) => Path()
        ..moveTo(0.44 - 0.05 * k, 0)
        ..lineTo(0.38 - 0.05 * k, 0.24)
        ..lineTo(0.46 - 0.05 * k, 0.5)
        ..lineTo(0.42 - 0.04 * k, 0.78)
        ..lineTo(0.5, 1.02 + 0.05 * k)
        ..lineTo(0.55 + 0.04 * k, 0.76)
        ..lineTo(0.6 + 0.05 * k, 0.44)
        ..lineTo(0.55 + 0.05 * k, 0.2)
        ..lineTo(0.6 + 0.05 * k, 0)
        ..close();
      final c = pen.c;
      c.drawPath(form(1), Paint()..color = shade(_fels, -0.5));
      c.drawPath(form(0), Paint()..color = const Color(0xFF141210));
      c.drawPath(form(-0.7), Paint()..shader = Gradient.linear(const Offset(0.5, 0), const Offset(0.5, 1), const [Color(0x99FFC46B), Color(0x00FFC46B)]));
    }

    pen.onFront(0.96, riss);
    pen.onSide(1, riss);
  }

  void _felsbrocken(IsoPen pen, Rng rng) {
    for (final (u, v, z, r) in const [(0.36, 0.4, 0.22, 0.3), (0.68, 0.44, 0.16, 0.24), (0.46, 0.7, 0.13, 0.22), (0.42, 0.42, 0.46, 0.2), (0.78, 0.76, 0.07, 0.12)]) {
      pen.sphere(u, v, z, r, shade(_fels, (rng.nextDouble() - 0.4) * 0.22), squash: 0.74);
    }
  }

  /// Ein Stempel aus Fichtenholz unter einem Stück Kappe.
  void _grubenholz(IsoPen pen, Rng rng) {
    for (var i = 0; i < 5; i++) {
      pen.sphere(0.2 + rng.nextDouble() * 0.6, 0.3 + rng.nextDouble() * 0.5, 0.04, 0.07, shade(_fels, (rng.nextDouble() - 0.5) * 0.3), squash: 0.6);
    }
    pen.cylinder(0.5, 0.5, 0.15, 0, 1.36, _holz, top: shade(_holz, 0.35));
    final c = pen.c;
    for (final (z, l) in const [(0.3, 5.0), (0.74, 7.0), (1.1, 4.0)]) {
      final o = pen.p(0.5, 0.65, z);
      c.drawLine(o.translate(-l / 2, 0), o.translate(l / 2, 1), pen.stroke(withAlpha(shade(_holz, -0.55), 0.7), 0.8));
    }
    pen.box(0.08, 0.36, 0.92, 0.64, 1.36, 1.56, shade(_holz, 0.06), edge: withAlpha(shade(_holz, -0.5), 0.6));
  }

  /// Ein Brett an der Wand, acht Haken, sieben Lampen aus. Eine ist geputzt.
  void _lampenbrett(IsoPen pen) {
    pen.box(0.02, 0.1, 0.98, 0.3, 0, 1.42, shade(_holz, -0.1), edge: withAlpha(shade(_holz, -0.5), 0.6));
    pen.onFront(0.3, () {
      final c = pen.c;
      for (final z in const [0.46, 0.94]) {
        c.drawLine(Offset(0.04, z), Offset(0.96, z), Paint()..color = shade(_holz, -0.42)..strokeWidth = 0.02);
      }
      for (var i = 0; i < 8; i++) {
        final u = 0.15 + (i % 4) * 0.235, z = i < 4 ? 1.24 : 0.76, blank = i == 7;
        final f = blank ? DingPainter._brass : const Color(0xFF5E5C58);
        c.drawCircle(Offset(u, z + 0.05), 0.018, Paint()..color = DingPainter._chrom);
        if (blank) c.drawCircle(Offset(u, z - 0.12), 0.13, Paint()..color = const Color(0x44FFD98A));
        c.drawArc(Rect.fromCenter(center: Offset(u, z), width: 0.1, height: 0.12), 0, math.pi, false, _strich(f, 0.014));
        c.drawRRect(_rund(u - 0.05, z - 0.25, u + 0.05, z - 0.19, 0.012), Paint()..color = f);
        c.drawRRect(_rund(u - 0.038, z - 0.19, u + 0.038, z - 0.06, 0.012), Paint()..color = blank ? _flamme : const Color(0xFF8D948F));
        c.drawRRect(_rund(u - 0.05, z - 0.07, u + 0.05, z - 0.02, 0.012), Paint()..color = f);
      }
    });
  }

  /// Eine Grubenlampe auf einem flachen Stein, sie brennt.
  void _geleucht(IsoPen pen) {
    pen.sphere(0.5, 0.52, 0.1, 0.34, shade(_fels, 0.05), squash: 0.5);
    final m = pen.p(0.5, 0.52, 0.52);
    pen.c.drawCircle(m, 24, Paint()..shader = Gradient.radial(m, 24, [withAlpha(_flamme, 0.6), withAlpha(_flamme, 0)]));
    pen.cylinder(0.5, 0.52, 0.13, 0.24, 0.36, DingPainter._brass);
    pen.cylinder(0.5, 0.52, 0.1, 0.36, 0.58, _flamme);
    pen.cylinder(0.5, 0.52, 0.13, 0.58, 0.66, shade(DingPainter._brass, -0.05), rTop: 0.06);
    final o = pen.p(0.5, 0.52, 0.66);
    pen.c.drawArc(Rect.fromCenter(center: o.translate(0, -3), width: 7, height: 9), math.pi, math.pi, false, pen.stroke(DingPainter._stahl, 1.1));
  }

  /// Eine Kinderrüstung. Auf den Schultern sitzt kein Ritterhelm, sondern ein kleiner Grubenhelm mit Lampe.
  void _kleinerRitter(IsoPen pen) {
    const metall = Color(0xFFA9AFB7), helm = Color(0xFFD9C49A);
    pen.box(0.22, 0.22, 0.78, 0.78, 0, 0.09, pal.darkWood);
    pen.box(0.26, 0.26, 0.74, 0.74, 0.09, 0.13, shade(pal.wood, -0.1));
    final c = pen.c, f = pen.p(0.5, 0.52, 0.13);
    final rand = pen.stroke(withAlpha(DingPainter._dunkel, 0.75), 0.9);
    void teil(Path q, double l, double r, [Color farbe = metall]) {
      c.drawPath(q, rand);
      c.drawPath(q, Paint()..shader = Gradient.linear(f.translate(l, 0), f.translate(r, 0), [shade(farbe, -0.1), shade(farbe, 0.38), farbe, shade(farbe, -0.45)], const [0, 0.3, 0.55, 1]));
    }

    Path rund(double l, double t, double r, double b, [double k = 1.6]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(f.dx + l, f.dy + t, f.dx + r, f.dy + b), Radius.circular(k)));
    for (final s in const [-1.0, 1.0]) {
      teil(rund(s * 3 - 2.1, -14, s * 3 + 2.1, 1), s * 3 - 2.4, s * 3 + 2.4);
      teil(rund(s * 3 - 2.6, -9, s * 3 + 2.6, -5.6, 2), s * 3 - 2.6, s * 3 + 2.6);
      teil(rund(s * 7.4 - 1.8, -26, s * 7.4 + 1.8, -13, 1.8), s * 7.4 - 2, s * 7.4 + 2);
      teil(Path()..addOval(Rect.fromCenter(center: f.translate(s * 7, -27), width: 6.4, height: 5.6)), s * 7 - 3.2, s * 7 + 3.2);
    }
    teil(rund(-6, -18, 6, -13, 1.2), -6, 6);
    teil(
      Path()
        ..moveTo(f.dx - 5, f.dy - 17)
        ..quadraticBezierTo(f.dx - 7.4, f.dy - 25, f.dx - 5.4, f.dy - 30)
        ..quadraticBezierTo(f.dx, f.dy - 32, f.dx + 5.4, f.dy - 30)
        ..quadraticBezierTo(f.dx + 7.4, f.dy - 25, f.dx + 5, f.dy - 17)
        ..close(),
      -7,
      7,
    );
    c.drawLine(f.translate(0, -30), f.translate(0, -18), pen.stroke(withAlpha(DingPainter._white, 0.45), 0.8));
    // Der Grubenhelm: Schale, Krempe, vorn die Lampe.
    teil(rund(-3.4, -36, 3.4, -30.5, 2.4), -4, 4, const Color(0xFF3A3B40));
    teil(Path()..addArc(Rect.fromCenter(center: f.translate(0, -36), width: 14.4, height: 15), math.pi, math.pi), -7, 7, helm);
    teil(Path()..addOval(Rect.fromCenter(center: f.translate(0, -36), width: 17, height: 4.6)), -8.5, 8.5, shade(helm, -0.06));
    final lampe = f.translate(0.6, -39.4);
    c.drawCircle(lampe, 9, Paint()..shader = Gradient.radial(lampe, 9, [withAlpha(_flamme, 0.5), withAlpha(_flamme, 0)]));
    c.drawCircle(lampe, 2.5, pen.fill(DingPainter._stahl));
    c.drawCircle(lampe, 1.6, pen.fill(_flamme));
  }

  /// Ein Klappstuhl, auf dem eine Tuba sitzt wie ein Gast.
  void _tubaStuhl(IsoPen pen) {
    _klappstuhl(pen, rueck: false);
    final c = pen.c, m = pen.p(0.5, 0.5, 0.78);
    const g = DingPainter._brass;
    final rand = pen.stroke(withAlpha(shade(g, -0.65), 0.9), 1);
    void rohr(Path q, double b) {
      c.drawPath(q, pen.stroke(shade(g, -0.5), b + 1.4));
      c.drawPath(q, pen.stroke(g, b));
      c.drawPath(q.shift(const Offset(-0.7, -0.5)), pen.stroke(withAlpha(shade(g, 0.6), 0.8), b * 0.3));
    }

    rohr(Path()..addOval(Rect.fromCenter(center: m.translate(-1, 3), width: 17, height: 24)), 3.2);
    rohr(Path()..addOval(Rect.fromCenter(center: m.translate(-1, 4), width: 8, height: 13)), 2);
    for (var i = 0; i < 3; i++) {
      c.drawLine(m.translate(-4 + i * 3, -3), m.translate(-4 + i * 3, 6), pen.stroke(DingPainter._chrom, 1.6));
    }
    final trichter = Path()
      ..moveTo(m.dx + 5, m.dy + 2)
      ..quadraticBezierTo(m.dx + 6, m.dy - 12, m.dx - 1, m.dy - 22)
      ..lineTo(m.dx + 17, m.dy - 22)
      ..quadraticBezierTo(m.dx + 10, m.dy - 12, m.dx + 10, m.dy + 2)
      ..close();
    c.drawPath(trichter, Paint()..shader = Gradient.linear(m.translate(-1, 0), m.translate(17, 0), [shade(g, -0.15), shade(g, 0.45), g, shade(g, -0.4)], const [0, 0.35, 0.6, 1]));
    c.drawPath(trichter, rand);
    final oben = Rect.fromCenter(center: m.translate(8, -22), width: 19, height: 7);
    c.drawOval(oben, pen.fill(shade(g, 0.25)));
    c.drawOval(oben.deflate(1.6), pen.fill(shade(g, -0.5)));
    c.drawOval(oben, rand);
  }
}
