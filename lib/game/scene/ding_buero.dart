part of 'ding_painter.dart';

/// Was man sich in das eigene Büro stellt: Puppenhaus, Aquarium, Modellbahn,
/// Hundekorb, Schneekugel, Teewagen, Vogelkäfig, Kakteen und ein Schneemann aus Gips.
extension Bueromoebel on DingPainter {
  static const _wasser = Color(0xFF3E93B0), _gruen = Color(0xFF5F9A54), _rosa = Color(0xFFE8A0A8), _creme = Color(0xFFF3E6CC);

  bool bueromoebel(IsoPen pen, PropDef p, Color? farbe) {
    switch (p.gestalt) {
      case 'buero_puppenhaus':
        _puppenhaus(pen, farbe ?? const Color(0xFFB3404A));
      case 'buero_aquarium':
        _aquarium(pen);
      case 'buero_eisenbahn':
        _modellbahn(pen);
      case 'buero_hundekorb':
        _hundekorb(pen, farbe ?? const Color(0xFFB3404A));
      case 'buero_schneekugel':
        _schneekugel(pen);
      case 'buero_teewagen':
        _teewagen(pen);
      case 'buero_vogel':
        _vogelkaefig(pen);
      case 'buero_kabinett':
        _raetselschrank(pen, farbe ?? pal.darkWood);
      case 'buero_kakteen':
        _kakteen(pen);
      case 'buero_schneemann':
        _schneemann(pen);
      default:
        return false;
    }
    return true;
  }

  /// Hoher Schrank mit zwanzig kleinen Schubladen; eine steht offen, oben liegt ein Tablett.
  void _raetselschrank(IsoPen pen, Color holz) {
    const u0 = 0.08, u1 = 0.92, v0 = 0.26, v1 = 0.78, oben = 1.5;
    pen
      ..box(u0 - 0.02, v0 - 0.02, u1 + 0.02, v1 + 0.02, 0, 0.09, shade(holz, -0.2))
      ..box(u0, v0, u1, v1, 0.09, oben, holz, edge: withAlpha(shade(holz, 0.35), 0.5))
      ..box(u0 - 0.04, v0 - 0.03, u1 + 0.04, v1 + 0.04, oben, oben + 0.06, shade(holz, 0.1), edge: withAlpha(shade(holz, 0.45), 0.7));
    const messing = Color(0xFFD9AE4E), papier = Color(0xFFF3E9D2);
    const spalten = 4, reihen = 5, b = (u1 - u0 - 0.06) / spalten, h = (oben - 0.09 - 0.06) / reihen;
    for (var r = 0; r < reihen; r++) {
      for (var s = 0; s < spalten; s++) {
        final l = u0 + 0.03 + s * b + 0.012, z = 0.12 + r * h + 0.012, breit = b - 0.024, hoch = h - 0.024, m = l + breit / 2;
        pen
          ..frontRect(l, l + breit, z, z + hoch, v1, pen.fill(shade(holz, 0.14)))
          ..frontRect(l, l + breit, z, z + 0.014, v1, pen.fill(shade(holz, -0.4)))
          ..frontRect(l + 0.022, l + breit - 0.022, z + hoch * 0.46, z + hoch * 0.84, v1, pen.fill(messing))
          ..frontRect(l + 0.032, l + breit - 0.032, z + hoch * 0.52, z + hoch * 0.78, v1, pen.fill(papier))
          ..onFront(v1, () => pen.c.drawCircle(Offset(m, z + hoch * 0.24), 0.018, pen.fill((r + s) % 3 == 0 ? const Color(0xFFCBD0D6) : messing)));
      }
    }
    // Die offene Schublade mit einem Brief darin.
    final ol = u0 + 0.03 + b + 0.012, oz = 0.12 + 3 * h + 0.012, ob = b - 0.024, oh = h - 0.024;
    pen
      ..box(ol, v1, ol + ob, v1 + 0.17, oz, oz + oh, shade(holz, 0.2), edge: withAlpha(shade(holz, 0.5), 0.6))
      ..topRect(ol + 0.02, v1 + 0.01, ol + ob - 0.02, v1 + 0.15, oz + oh, pen.fill(const Color(0xFF2F5A49)))
      ..topRect(ol + 0.045, v1 + 0.03, ol + ob - 0.045, v1 + 0.12, oz + oh, pen.fill(papier))
      ..frontRect(ol + 0.022, ol + ob - 0.022, oz + oh * 0.46, oz + oh * 0.84, v1 + 0.17, pen.fill(messing))
      ..frontRect(ol + 0.032, ol + ob - 0.032, oz + oh * 0.52, oz + oh * 0.78, v1 + 0.17, pen.fill(papier))
      // Das Tablett der Tagesrunde.
      ..box(0.26, 0.38, 0.74, 0.66, oben + 0.06, oben + 0.085, messing, edge: withAlpha(const Color(0xFFFFE9B0), 0.8))
      ..box(0.33, 0.46, 0.43, 0.56, oben + 0.085, oben + 0.17, const Color(0xFFB3404A))
      ..box(0.52, 0.47, 0.64, 0.57, oben + 0.085, oben + 0.13, const Color(0xFF2E5C8A));
  }

  /// Tisch mit aufgeschnittenem Haus: vier Zimmer, in jedem brennt ein anderes Licht.
  void _puppenhaus(IsoPen pen, Color dach) {
    _beine(pen, 0.12, 0.2, 0.83, 0.76, 0.36, pal.darkWood);
    pen.box(0.06, 0.14, 0.94, 0.88, 0.36, 0.41, pal.wood, edge: withAlpha(shade(pal.wood, 0.35), 0.6));
    const u0 = 0.16, u1 = 0.84, v0 = 0.3, v1 = 0.72, unten = 0.41, mitte = 0.72, oben = 1.03;
    pen.box(u0, v0, u1, v1, unten, oben, _creme);
    const zimmer = [Color(0xFFF2B65A), Color(0xFF7FA9C9), Color(0xFFD98A94), Color(0xFF8FB987)];
    for (var i = 0; i < 4; i++) {
      final l = i.isEven ? u0 + 0.025 : 0.51, r = i.isEven ? 0.49 : u1 - 0.025, z = i < 2 ? unten + 0.025 : mitte + 0.012, h = i < 2 ? mitte - 0.012 : oben - 0.02;
      pen.frontRect(l, r, z, h, v1, pen.fill(shade(zimmer[i], -0.12)));
      pen.frontRect(l, r, z, z + 0.05, v1, pen.fill(shade(zimmer[i], -0.45)));
      pen.onFront(v1, () => pen.c.drawCircle(Offset((l + r) / 2, h - 0.05), 0.09, pen.fill(const Color(0x66FFF1C2))));
    }
    // Bett, Tisch, Sessel und eine Puppe, die gerade überlegt.
    pen.frontRect(0.21, 0.36, 0.765, 0.82, v1, pen.fill(const Color(0xFFB3404A)));
    pen.frontRect(0.6, 0.74, 0.765, 0.79, v1, pen.fill(pal.darkWood));
    pen.frontRect(0.22, 0.34, 0.47, 0.54, v1, pen.fill(const Color(0xFF6B4A2E)));
    pen.onFront(v1, () {
      pen.c.drawOval(const Rect.fromLTRB(0.62, 0.48, 0.7, 0.6), pen.fill(const Color(0xFF2E4A6B)));
      pen.c.drawCircle(const Offset(0.66, 0.625), 0.032, pen.fill(const Color(0xFFF0C8A0)));
    });
    // Satteldach, der First läuft quer.
    const first = 1.38, um = 0.05;
    final a = pen.p(u0 - um, v1 + 0.04, oben), b = pen.p(u1 + um, v1 + 0.04, oben), fl = pen.p(u0 - um, 0.51, first), fr = pen.p(u1 + um, 0.51, first);
    final s = pen.sideU(u0 - um, u1 + um);
    pen.poly([pen.p(s, v0 - 0.04, oben), pen.p(s, v1 + 0.04, oben), pen.p(s, 0.51, first)], pen.fill(shade(_creme, -0.22)));
    pen.poly([a, b, fr, fl], Paint()..shader = Gradient.linear(fl, a, [shade(dach, 0.16), shade(dach, -0.1)]));
    for (var i = 1; i < 4; i++) {
      pen.c.drawLine(Offset.lerp(a, fl, i / 4)!, Offset.lerp(b, fr, i / 4)!, pen.stroke(withAlpha(shade(dach, -0.45), 0.5), 0.8));
    }
    pen.box(0.62, 0.42, 0.72, 0.52, 1.2, 1.46, const Color(0xFF9A6A55));
  }

  void _aquarium(IsoPen pen) {
    pen.box(0.08, 0.22, 0.92, 0.8, 0, 0.44, pal.wood);
    pen.frontRect(0.12, 0.49, 0.05, 0.38, 0.8, pen.fill(shade(pal.wood, -0.14)));
    pen.frontRect(0.51, 0.88, 0.05, 0.38, 0.8, pen.fill(shade(pal.wood, -0.14)));
    // Rückwand, Kies, Pflanzen und Fische hinter Glas.
    pen.box(0.1, 0.24, 0.9, 0.78, 0.44, 0.52, const Color(0xFFD9BE8A));
    pen.box(0.1, 0.24, 0.9, 0.78, 0.52, 0.98, withAlpha(_wasser, 0.9), top: withAlpha(shade(_wasser, 0.35), 0.95));
    void fisch(double u, double z, double g, Color f, {bool links = false}) => pen.onFront(0.78, () {
      final r = links ? -1.0 : 1.0;
      pen.c.drawOval(Rect.fromCenter(center: Offset(u, z), width: g, height: g * 0.55), pen.fill(f));
      pen.c.drawPath(
        Path()
          ..moveTo(u - r * g * 0.4, z)
          ..lineTo(u - r * g * 0.78, z + g * 0.28)
          ..lineTo(u - r * g * 0.78, z - g * 0.28)
          ..close(),
        pen.fill(shade(f, -0.15)),
      );
      pen.c.drawCircle(Offset(u + r * g * 0.28, z + g * 0.06), g * 0.07, pen.fill(DingPainter._dunkel));
    });
    pen.onFront(0.78, () {
      for (final (u, h, f) in const [(0.18, 0.3, Color(0xFF3F7F4A)), (0.24, 0.22, Color(0xFF5FA35A)), (0.8, 0.34, Color(0xFF3F7F4A)), (0.74, 0.2, Color(0xFF6DB36A))]) {
        pen.c.drawPath(
          Path()
            ..moveTo(u, 0.52)
            ..quadraticBezierTo(u + 0.05, 0.52 + h * 0.5, u - 0.01, 0.52 + h),
          pen.stroke(f, 0.035),
        );
      }
      pen.c.drawArc(const Rect.fromLTRB(0.42, 0.42, 0.6, 0.64), 0, math.pi, true, pen.fill(const Color(0xFF8C7A6A)));
      for (final (u, z, r) in const [(0.5, 0.7, 0.012), (0.52, 0.78, 0.016), (0.49, 0.87, 0.02)]) {
        pen.c.drawCircle(Offset(u, z), r, pen.fill(const Color(0x99FFFFFF)));
      }
    });
    fisch(0.36, 0.8, 0.13, const Color(0xFFF08A3C));
    fisch(0.64, 0.68, 0.1, const Color(0xFFF2D04A), links: true);
    fisch(0.62, 0.88, 0.08, const Color(0xFFE8606A), links: true);
    pen.onSide(pen.sideU(0.1, 0.9), () => pen.c.drawRect(const Rect.fromLTRB(0.3, 0.56, 0.36, 0.94), pen.fill(const Color(0x55FFFFFF))));
    pen.frontRect(0.13, 0.17, 0.56, 0.94, 0.78, pen.fill(const Color(0x55FFFFFF)));
    pen.box(0.08, 0.22, 0.92, 0.8, 0.98, 1.06, const Color(0xFF33404A));
  }

  /// Ein Berg, ein See, ein Haus und ein Zug, der im Kreis fährt.
  void _modellbahn(IsoPen pen) {
    _beine(pen, 0.05, 0.06, 0.9, 0.89, 0.42, pal.darkWood);
    pen.box(0.02, 0.02, 0.98, 0.98, 0.42, 0.5, pal.wood, top: _gruen);
    pen.oval(0.7, 0.32, 0.505, 0.11, pen.fill(const Color(0xFF6FB4CE)));
    final bett = pen.groundOval(0.5, 0.5, 0.505, 0.4);
    pen.c.drawOval(bett, pen.stroke(const Color(0xFF8A7A62), 5));
    pen.c.drawOval(bett.inflate(1.1), pen.stroke(const Color(0xFFCDD3D6), 0.8));
    pen.c.drawOval(bett.deflate(1.1), pen.stroke(const Color(0xFFCDD3D6), 0.8));
    // Berg mit Schnee.
    final fuss = pen.p(0.3, 0.32, 0.5), gipfel = pen.p(0.3, 0.32, 0.86);
    pen.poly([fuss.translate(-12, 3), gipfel, fuss.translate(3, 8)], pen.fill(const Color(0xFF9A8F80)));
    pen.poly([gipfel, fuss.translate(13, 2), fuss.translate(3, 8)], pen.fill(const Color(0xFF6E6558)));
    pen.poly([gipfel, Offset.lerp(gipfel, fuss.translate(-12, 3), 0.32)!, Offset.lerp(gipfel, fuss.translate(3, 8), 0.42)!, Offset.lerp(gipfel, fuss.translate(13, 2), 0.3)!], pen.fill(const Color(0xFFF2F5F7)));
    pen.box(0.5, 0.48, 0.64, 0.6, 0.5, 0.6, _creme);
    pen.poly([pen.p(0.48, 0.62, 0.6), pen.p(0.66, 0.62, 0.6), pen.p(0.66, 0.54, 0.7), pen.p(0.48, 0.54, 0.7)], pen.fill(const Color(0xFFB3404A)));
    for (final (u, v) in const [(0.42, 0.62), (0.36, 0.56), (0.62, 0.72)]) {
      pen.cylinder(u, v, 0.045, 0.52, 0.66, const Color(0xFF3F7F4A), rTop: 0.004);
    }
    // Lok und zwei Wagen auf der vorderen Kurve.
    for (final (u, v, f) in const [(0.26, 0.83, Color(0xFF2E5C8A)), (0.44, 0.9, Color(0xFFD9A92C)), (0.62, 0.88, Color(0xFFB3263A))]) {
      pen.box(u, v - 0.06, u + 0.15, v + 0.04, 0.52, 0.62, f);
    }
    pen.cylinder(0.73, 0.83, 0.025, 0.62, 0.71, DingPainter._dunkel, rTop: 0.035);
  }

  void _hundekorb(IsoPen pen, Color decke) {
    pen.oval(0.5, 0.54, 0, 0.45, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.4, 0.02, 0.22, const Color(0xFFB98A52), top: const Color(0xFF6E4C2A), rTop: 0.43);
    final o = pen.p(0.5, 0.5, 0.12), r = 0.42 * IsoPen.rx;
    for (var i = 0; i < 9; i++) {
      final w = 0.25 + i * 0.33;
      final x = math.cos(w) * r, y = math.sin(w) * r / 2;
      pen.c.drawLine(o.translate(x * 0.97, y + 3), o.translate(x, y - 4), pen.stroke(const Color(0x66543818), 1));
    }
    pen.oval(0.5, 0.5, 0.2, 0.34, pen.fill(decke));
    pen.oval(0.47, 0.47, 0.215, 0.26, pen.fill(shade(decke, 0.14)));
    pen.sphere(0.66, 0.62, 0.27, 0.075, const Color(0xFFE2C54A));
    // Ein Knochen aus Keks.
    final k = pen.p(0.38, 0.52, 0.24);
    pen.c.drawLine(k.translate(-5, -1), k.translate(5, 2), pen.stroke(_creme, 3));
    for (final (dx, dy) in const [(-6.0, -3.0), (-7.0, 0.5), (6.0, 0.5), (5.0, 4.0)]) {
      pen.c.drawCircle(k.translate(dx, dy), 2, pen.fill(_creme));
    }
  }

  void _schneekugel(IsoPen pen) {
    pen.box(0.2, 0.2, 0.8, 0.8, 0, 0.42, pal.darkWood);
    pen.cylinder(0.5, 0.5, 0.3, 0.42, 0.52, DingPainter._brass);
    final o = pen.p(0.5, 0.5, 0.86), r = 0.34 * IsoPen.rx;
    final kugel = Rect.fromCircle(center: o, radius: r);
    pen.c.drawOval(kugel, Paint()..shader = Gradient.linear(kugel.topCenter, kugel.bottomCenter, const [Color(0xFF274468), Color(0xFF6F9CC0)]));
    pen.c.save();
    pen.c.clipPath(Path()..addOval(kugel));
    pen.c.drawOval(Rect.fromCenter(center: o.translate(0, r * 0.95), width: r * 2.4, height: r * 1.1), pen.fill(const Color(0xFFF1F5F8)));
    // Vier Giebel, wie draußen vor der Tür.
    for (final (x, h, f) in const [(-0.55, 0.62, Color(0xFFC9803C)), (-0.18, 0.86, Color(0xFFD8C7A2)), (0.2, 0.7, Color(0xFFA8483C)), (0.55, 0.54, Color(0xFF7F9A86))]) {
      final l = o.dx + (x - 0.17) * r, b = o.dy + r * 0.56, w = r * 0.34, oben = b - h * r;
      pen.c.drawRect(Rect.fromLTRB(l, oben, l + w, b), pen.fill(f));
      pen.poly([Offset(l - 1, oben), Offset(l + w / 2, oben - r * 0.26), Offset(l + w + 1, oben)], pen.fill(const Color(0xFFF4F7F9)));
      pen.c.drawRect(Rect.fromLTWH(l + w * 0.32, oben + r * 0.14, w * 0.36, r * 0.13), pen.fill(const Color(0xFFFFE08A)));
    }
    for (var i = 0; i < 22; i++) {
      final w = i * 2.4, d = r * math.sqrt((i + 0.5) / 22) * 0.94;
      pen.c.drawCircle(o.translate(math.cos(w) * d, math.sin(w) * d - r * 0.12), i % 3 == 0 ? 1.1 : 0.7, pen.fill(const Color(0xE6FFFFFF)));
    }
    pen.c.restore();
    pen.c.drawOval(kugel, pen.stroke(const Color(0x99E8F4FF), 1.2));
    pen.c.drawArc(kugel.deflate(r * 0.18), 3.5, 0.9, false, pen.stroke(const Color(0xB3FFFFFF), 2));
  }

  void _teewagen(IsoPen pen) {
    for (final (u, v) in const [(0.14, 0.24), (0.86, 0.24), (0.14, 0.78), (0.86, 0.78)]) {
      pen.part(u, v, () {
        pen.c.drawLine(pen.p(u, v, 0.08), pen.p(u, v, 0.66), pen.stroke(DingPainter._brass, 1.8));
        pen.c.drawCircle(pen.p(u, v, 0.05), 2.6, pen.fill(DingPainter._dunkel));
      });
    }
    pen.part(0.45, 0.45, () => pen.box(0.12, 0.22, 0.88, 0.8, 0.2, 0.24, pal.wood));
    pen.part(0.5, 0.5, () {
      // Unten Teedosen, oben Kanne, Tassen und Kuchen.
      for (final (i, f) in const [Color(0xFF2F6B4F), Color(0xFFB3263A), Color(0xFFD9A92C)].indexed) {
        pen.box(0.24 + i * 0.2, 0.42, 0.38 + i * 0.2, 0.56, 0.24, 0.4, f);
      }
    });
    pen.flush();
    pen.box(0.1, 0.2, 0.9, 0.82, 0.62, 0.66, pal.wood, edge: DingPainter._brass);
    pen.cylinder(0.32, 0.4, 0.13, 0.67, 0.72, _rosa);
    pen.sphere(0.32, 0.4, 0.78, 0.13, _rosa, squash: 0.85);
    pen.cylinder(0.32, 0.4, 0.03, 0.88, 0.92, DingPainter._brass);
    final k = pen.p(0.32, 0.4, 0.79);
    pen.c.drawPath(
      Path()
        ..moveTo(k.dx + 6, k.dy + 2)
        ..quadraticBezierTo(k.dx + 11, k.dy, k.dx + 12, k.dy - 6),
      pen.stroke(_rosa, 2.6),
    );
    pen.cylinder(0.68, 0.42, 0.15, 0.66, 0.68, _creme);
    pen.cylinder(0.68, 0.42, 0.12, 0.68, 0.77, const Color(0xFF8A5A3A), top: const Color(0xFFF3D7DC));
    pen.sphere(0.68, 0.42, 0.8, 0.03, const Color(0xFFC4282F));
    for (final (u, v) in const [(0.34, 0.68), (0.54, 0.7), (0.74, 0.68)]) {
      pen.cylinder(u, v, 0.075, 0.66, 0.67, _creme);
      pen.cylinder(u, v, 0.04, 0.67, 0.73, _creme, top: const Color(0xFF8A4B22), rTop: 0.055);
    }
  }

  /// Der Vogel ist aus Blech und singt, wenn man ihn aufzieht.
  void _vogelkaefig(IsoPen pen) {
    pen.cylinder(0.5, 0.5, 0.24, 0, 0.05, DingPainter._brass);
    pen.cylinder(0.5, 0.5, 0.035, 0.05, 0.78, DingPainter._brass);
    pen.cylinder(0.5, 0.5, 0.3, 0.78, 0.84, DingPainter._brass, top: const Color(0xFFE8D9A8));
    final unten = pen.p(0.5, 0.5, 0.84), r = 0.29 * IsoPen.rx, oben = pen.p(0.5, 0.5, 1.5);
    final stab = pen.stroke(const Color(0xCCDDB95A), 1);
    void gitter(double x) => pen.c.drawPath(
      Path()
        ..moveTo(unten.dx + x * r, unten.dy)
        ..lineTo(unten.dx + x * r, unten.dy - 15)
        ..quadraticBezierTo(unten.dx + x * r, oben.dy + 2, oben.dx, oben.dy),
      stab,
    );
    for (final x in const [-1.0, -0.5, 0.0, 0.5, 1.0]) {
      gitter(x);
    }
    final v = unten.translate(1, -9);
    pen.c.drawLine(v.translate(-8, 5), v.translate(8, 5), pen.stroke(pal.darkWood, 1.6));
    pen.c.drawOval(Rect.fromCenter(center: v, width: 11, height: 8), pen.fill(const Color(0xFFF2C230)));
    pen.c.drawCircle(v.translate(4.5, -5), 3.4, pen.fill(const Color(0xFFF7D45A)));
    pen.poly([v.translate(7.4, -6), v.translate(11, -4.6), v.translate(7.4, -3.6)], pen.fill(const Color(0xFFE07A2C)));
    pen.poly([v.translate(-4, -1), v.translate(-10, 3), v.translate(-4, 3)], pen.fill(const Color(0xFFD9A52A)));
    pen.c.drawCircle(v.translate(5.6, -5.6), 0.7, pen.fill(DingPainter._dunkel));
    for (final x in const [-0.75, -0.25, 0.25, 0.75]) {
      gitter(x);
    }
    pen.c.drawArc(Rect.fromCenter(center: oben.translate(0, -3), width: 6, height: 7), 0, math.pi * 2, false, pen.stroke(DingPainter._brass, 1.4));
  }

  void _kakteen(IsoPen pen) {
    pen.box(0.08, 0.3, 0.92, 0.72, 0, 0.36, pal.wood);
    pen.box(0.05, 0.27, 0.95, 0.75, 0.36, 0.4, shade(pal.wood, 0.1));
    void topf(double u, double r, Color f) => pen.cylinder(u, 0.5, r * 0.75, 0.4, 0.52, f, top: const Color(0xFF5A4632), rTop: r);
    topf(0.24, 0.11, const Color(0xFFC46A42));
    pen.cylinder(0.24, 0.5, 0.055, 0.52, 0.92, const Color(0xFF4F8A55), top: const Color(0xFF6BA96A));
    final a = pen.p(0.24, 0.5, 0.7);
    pen.c.drawPath(
      Path()
        ..moveTo(a.dx + 2, a.dy + 2)
        ..lineTo(a.dx + 8, a.dy + 2)
        ..lineTo(a.dx + 8, a.dy - 6),
      pen.stroke(const Color(0xFF4F8A55), 4),
    );
    topf(0.52, 0.12, const Color(0xFF4A7FA5));
    pen.sphere(0.52, 0.5, 0.62, 0.12, const Color(0xFF6BA05A));
    final b = pen.p(0.52, 0.5, 0.62);
    for (final x in const [-3.4, 0.0, 3.4]) {
      pen.c.drawArc(Rect.fromCenter(center: b, width: x.abs() * 2 + 0.6, height: 12), x < 0 ? math.pi / 2 : -math.pi / 2, math.pi, false, pen.stroke(const Color(0x88385E30), 0.8));
    }
    pen.sphere(0.52, 0.5, 0.76, 0.035, const Color(0xFFE8607E));
    topf(0.79, 0.1, const Color(0xFFD9A92C));
    for (final (dx, dy, g) in const [(0.0, -6.0, 9.0), (-4.5, -12.0, 7.0), (4.0, -14.0, 6.5)]) {
      pen.c.drawOval(Rect.fromCenter(center: pen.p(0.79, 0.5, 0.52).translate(dx, dy), width: g * 0.8, height: g * 1.2), pen.fill(const Color(0xFF5E9A62)));
    }
  }

  void _schneemann(IsoPen pen) {
    const gips = Color(0xFFF2F4F6);
    pen.oval(0.5, 0.54, 0, 0.38, pen.fill(const Color(0x44000000)));
    pen.sphere(0.5, 0.5, 0.26, 0.33, gips, squash: 0.9);
    pen.sphere(0.5, 0.5, 0.7, 0.24, gips, squash: 0.95);
    pen.sphere(0.5, 0.5, 1.06, 0.18, gips);
    final k = pen.p(0.5, 0.5, 1.06), m = pen.p(0.5, 0.5, 0.7);
    pen.c.drawPath(
      Path()
        ..moveTo(k.dx - 7, k.dy + 6)
        ..quadraticBezierTo(k.dx, k.dy + 11, k.dx + 7, k.dy + 6),
      pen.stroke(const Color(0xFFB3263A), 3.4),
    );
    pen.c.drawLine(k.translate(5, 8), k.translate(7, 17), pen.stroke(const Color(0xFFB3263A), 3.2));
    for (final (x, y) in const [(-3.0, -2.0), (3.0, -2.0)]) {
      pen.c.drawCircle(k.translate(x, y), 1.1, pen.fill(DingPainter._dunkel));
    }
    pen.poly([k.translate(-0.8, 0), k.translate(0.8, 2.2), k.translate(-8, 3.4)], pen.fill(const Color(0xFFE8842C)));
    for (final y in const [-2.0, 4.0]) {
      pen.c.drawCircle(m.translate(0, y), 1.1, pen.fill(DingPainter._dunkel));
    }
    pen.c.drawLine(m.translate(-9, -1), m.translate(-20, -9), pen.stroke(pal.darkWood, 1.6));
    pen.c.drawLine(m.translate(9, -1), m.translate(20, -7), pen.stroke(pal.darkWood, 1.6));
    pen.cylinder(0.5, 0.5, 0.2, 1.17, 1.19, DingPainter._dunkel);
    pen.cylinder(0.5, 0.5, 0.13, 1.19, 1.36, DingPainter._dunkel);
  }
}
