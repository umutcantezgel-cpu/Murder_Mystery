part of 'ding_painter.dart';

/// Die alte Rohrpost im Haus am Hang und was dort am Martinstag herumsteht:
/// Stationen an der Wand, die Weichentafel, ein Bündel Rohre, der Tisch mit den
/// Laternen und der halbe rote Mantel.
extension Rohrpostmoebel on DingPainter {
  static const _messing = Color(0xFFC79A44), _gruenspan = Color(0xFF6FA08E), _emaille = Color(0xFFF4EFDF), _martinsrot = Color(0xFFB4342F);

  bool rohrpost(IsoPen pen, PropDef p) {
    switch (p.gestalt) {
      case 'rohr_station':
        _rohrstation(pen);
      case 'rohr_tafel':
        _weichentafel(pen);
      case 'rohr_buendel':
        _rohrbuendel(pen);
      case 'laternentisch':
        _laternentisch(pen, p.x + p.y);
      case 'mantelhaken':
        _mantelhaken(pen);
      case 'regal_zwei_buecher':
        _fastLeeresRegal(pen);
      default:
        return false;
    }
    return true;
  }

  void _schelle(IsoPen pen, double u, double v, double z, double r) => pen.cylinder(u, v, r + 0.022, z, z + 0.07, shade(_messing, 0.12));

  /// Messingkasten an einem Brett, von oben kommt das Rohr, unten fällt die Büchse in ein Fach.
  void _rohrstation(IsoPen pen) {
    pen.oval(0.5, 0.3, 0, 0.3, pen.fill(const Color(0x44000000)));
    pen.box(0.1, 0.02, 0.9, 0.08, 0.36, 1.46, pal.darkWood);
    pen.cylinder(0.5, 0.2, 0.085, 1.02, 1.94, _messing);
    _schelle(pen, 0.5, 0.2, 1.06, 0.085);
    _schelle(pen, 0.5, 0.2, 1.56, 0.085);
    pen.box(0.2, 0.08, 0.8, 0.4, 0.5, 1.04, _messing, top: shade(_messing, 0.25));
    pen.onFront(0.4, () {
      final c = pen.c;
      c
        ..drawCircle(const Offset(0.5, 0.79), 0.19, Paint()..color = shade(_messing, -0.4))
        ..drawCircle(const Offset(0.5, 0.79), 0.155, Paint()..color = const Color(0xFF1C2A2C))
        ..drawOval(const Rect.fromLTRB(0.4, 0.82, 0.52, 0.9), Paint()..color = const Color(0x55DDF2F0))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.27, 0.53, 0.73, 0.6), const Radius.circular(0.02)), Paint()..color = _emaille)
        ..drawLine(const Offset(0.33, 0.565), const Offset(0.6, 0.565), _strich(const Color(0xFF3A3326), 0.018));
      for (final o in const [Offset(0.25, 0.98), Offset(0.75, 0.98), Offset(0.25, 0.66), Offset(0.75, 0.66)]) {
        c.drawCircle(o, 0.02, Paint()..color = shade(_messing, -0.35));
      }
    });
    pen.box(0.24, 0.12, 0.76, 0.56, 0.32, 0.36, pal.darkWood);
    pen.box(0.24, 0.52, 0.76, 0.56, 0.36, 0.48, shade(pal.wood, 0.05));
  }

  /// Der Kasten im Keller, an dem alle Rohre zusammenlaufen: Weichen hinter Glas, ein Zeiger, vier Hebel.
  void _weichentafel(IsoPen pen) {
    pen.box(0.0, 0.04, 1.0, 0.34, 0, 1.66, pal.darkWood, edge: withAlpha(DingPainter._white, 0.14));
    for (final u in const [0.18, 0.4, 0.62, 0.84]) {
      pen.cylinder(u, 0.19, 0.06, 1.66, 1.95, u == 0.62 ? mix(_messing, _gruenspan, 0.55) : _messing);
    }
    pen.onFront(0.34, () {
      final c = pen.c, rohr = _strich(_messing, 0.055), glanz = _strich(shade(_messing, 0.4), 0.014);
      c.drawRect(const Rect.fromLTRB(0.06, 0.5, 0.94, 1.58), Paint()..color = const Color(0xFF2B211C));
      for (final (a, b) in const [
        (Offset(0.5, 0.52), Offset(0.5, 0.74)), (Offset(0.5, 0.74), Offset(0.28, 0.98)), (Offset(0.5, 0.74), Offset(0.73, 0.98)),
        (Offset(0.28, 0.98), Offset(0.18, 1.56)), (Offset(0.28, 0.98), Offset(0.4, 1.56)), (Offset(0.73, 0.98), Offset(0.62, 1.56)), (Offset(0.73, 0.98), Offset(0.84, 1.56)),
      ]) {
        c
          ..drawLine(a, b, rohr)
          ..drawLine(a.translate(-0.012, 0), b.translate(-0.012, 0), glanz);
      }
      for (final o in const [Offset(0.5, 0.74), Offset(0.28, 0.98), Offset(0.73, 0.98)]) {
        c
          ..drawCircle(o, 0.085, Paint()..color = shade(_messing, 0.15))
          ..drawCircle(o, 0.056, Paint()..color = const Color(0xFFFFD98C));
      }
      c
        ..drawCircle(const Offset(0.5, 1.3), 0.085, Paint()..color = _emaille)
        ..drawLine(const Offset(0.5, 1.3), const Offset(0.55, 1.35), _strich(_martinsrot, 0.02));
      c.drawRect(const Rect.fromLTRB(0.06, 0.32, 0.94, 0.42), Paint()..color = shade(_messing, -0.25));
    });
    for (final (u, z) in const [(0.17, 0.5), (0.39, 0.46), (0.61, 0.5), (0.83, 0.46)]) {
      pen.c.drawLine(pen.p(u, 0.36, 0.37), pen.p(u, 0.56, z), pen.stroke(const Color(0xFFD9DEE0), 2.2));
      pen.c.drawCircle(pen.p(u, 0.56, z), 2.8, pen.fill(_martinsrot));
    }
  }

  /// Vier Rohre vom Boden bis zur Decke, eines davon mit Grünspan.
  void _rohrbuendel(IsoPen pen) {
    pen.oval(0.5, 0.3, 0, 0.42, pen.fill(const Color(0x44000000)));
    for (final (i, u) in const [0.16, 0.39, 0.62, 0.85].indexed) {
      pen.cylinder(u, 0.22, 0.075, 0, 1.95, i == 3 ? mix(_messing, _gruenspan, 0.6) : shade(_messing, i.isEven ? 0 : -0.08));
      _schelle(pen, u, 0.22, 0.3, 0.075);
      _schelle(pen, u, 0.22, 1.46, 0.075);
    }
    pen.box(0.04, 0.3, 0.97, 0.34, 0.92, 1.04, const Color(0xFF55483C));
    pen.onFront(0.34, () {
      for (final (i, u) in const [0.16, 0.39, 0.62, 0.85].indexed) {
        pen.c.drawRect(Rect.fromCenter(center: Offset(u, 0.98), width: 0.12, height: 0.08), Paint()..color = i == 3 ? const Color(0xFFE2BE55) : _emaille);
      }
    });
  }

  /// Papierlaternen, die noch trocknen: Mond, Stern und Igel, daneben Schere und Kleister.
  void _laternentisch(IsoPen pen, int nr) {
    const z = 0.52;
    pen.oval(0.5, 0.5, 0, 0.5, pen.fill(const Color(0x33000000)));
    _beine(pen, 0.06, 0.16, 0.94, 0.84, z - 0.05, pal.darkWood);
    pen.box(0.02, 0.12, 0.98, 0.88, z - 0.05, z, shade(pal.wood, 0.12));
    pen.poly([pen.p(0.1, 0.62, z), pen.p(0.4, 0.66, z), pen.p(0.36, 0.84, z), pen.p(0.08, 0.8, z)], pen.fill(const Color(0xFF6FA8E0)));
    pen.cylinder(0.86, 0.72, 0.06, z, z + 0.12, _emaille);
    const farben = [Color(0xFFF5C04A), Color(0xFFF0704A), Color(0xFF7FC8A0)];
    for (final (i, u, v) in const [(0, 0.22, 0.34), (1, 0.54, 0.44), (2, 0.82, 0.32)]) {
      final f = farben[(i + nr) % 3], o = pen.p(u, v, z + 0.22);
      weicherFleck(pen.c, o, 15, 14, 0, f, 0.42);
      final r = Paint()..shader = Gradient.radial(o, 9, [mix(f, DingPainter._white, 0.75), f, shade(f, -0.2)], const [0, 0.6, 1]);
      switch ((i + nr) % 3) {
        case 1:
          final stern = <Offset>[
            for (var k = 0; k < 10; k++) o + Offset(math.sin(k * math.pi / 5), -math.cos(k * math.pi / 5)) * (k.isEven ? 9 : 4.6),
          ];
          pen.poly(stern, r);
        case 2:
          pen.c
            ..drawOval(Rect.fromCenter(center: o, width: 17, height: 12), r)
            ..drawOval(Rect.fromCenter(center: o.translate(8, 2), width: 7, height: 5.4), pen.fill(const Color(0xFFF1D9B0)))
            ..drawCircle(o.translate(10.8, 1.6), 0.9, pen.fill(DingPainter._dunkel));
          for (var k = -3; k < 3; k++) {
            pen.c.drawLine(o.translate(k * 2.4, -2.4), o.translate(k * 2.4 - 1.8, -5), pen.stroke(shade(f, -0.45), 0.9));
          }
        default:
          pen.c
            ..drawCircle(o, 8, r)
            ..drawCircle(o.translate(-2.4, -1.4), 0.8, pen.fill(DingPainter._dunkel))
            ..drawCircle(o.translate(2.4, -1.4), 0.8, pen.fill(DingPainter._dunkel))
            ..drawArc(Rect.fromCenter(center: o.translate(0, 1), width: 6, height: 5), 0.4, 2.3, false, pen.stroke(DingPainter._dunkel, 0.8));
      }
      pen.c.drawLine(o.translate(0, -8), pen.p(u + 0.02, v, z + 0.62), pen.stroke(DingPainter._dunkel, 0.7));
    }
  }

  /// Ein Garderobenständer, daran ein roter Mantel, der in der Mitte aufhört.
  void _mantelhaken(IsoPen pen) {
    final holz = shade(pal.wood, -0.1);
    pen.oval(0.5, 0.5, 0, 0.3, pen.fill(const Color(0x55000000)));
    pen.cylinder(0.5, 0.5, 0.24, 0, 0.06, holz, rTop: 0.2);
    pen.cylinder(0.5, 0.5, 0.035, 0.06, 1.72, holz);
    pen.c.drawLine(pen.p(0.2, 0.5, 1.6), pen.p(0.8, 0.5, 1.6), pen.stroke(shade(holz, 0.14), 2.4));
    pen.onFront(0.54, () {
      final c = pen.c, stoff = Path()
        ..moveTo(0.4, 1.58)
        ..quadraticBezierTo(0.5, 1.52, 0.6, 1.58)
        ..quadraticBezierTo(0.86, 1.5, 0.88, 1.3)
        ..lineTo(0.84, 0.74)
        ..lineTo(0.16, 0.74)
        ..lineTo(0.12, 1.3)
        ..quadraticBezierTo(0.14, 1.5, 0.4, 1.58)
        ..close();
      c
        ..drawPath(stoff, Paint()..color = _martinsrot)
        ..drawPath(stoff, _strich(shade(_martinsrot, -0.4), 0.02))
        ..drawLine(const Offset(0.17, 0.77), const Offset(0.83, 0.77), _strich(const Color(0xFFE9C46A), 0.035));
      for (final u in const [0.3, 0.44, 0.62, 0.74]) {
        c.drawLine(Offset(u, 1.42), Offset(u + (u - 0.5) * 0.1, 0.82), _strich(shade(_martinsrot, -0.24), 0.02));
      }
      for (final u in const [0.26, 0.5, 0.74]) {
        c.drawCircle(Offset(u, 0.77), 0.036, Paint()..color = const Color(0xFFF7E7A8));
      }
    });
  }

  /// Hier standen einmal hundert Bücher. Zwei sind noch da, und man sieht am
  /// Staub, wo die anderen waren.
  void _fastLeeresRegal(IsoPen pen) => _regal(pen, 1.7, 4, pal.darkWood, (c, z, h, i) {
    for (var u = 0.12; u < 0.86; u += 0.085) {
      c.drawRect(Rect.fromLTWH(u, z, 0.055, 0.012), Paint()..color = const Color(0x55E8DCC0));
    }
    if (i != 2) return;
    for (final (u, f) in const [(0.52, Color(0xFF6A4B74)), (0.62, Color(0xFF594063))]) {
      c
        ..drawRect(Rect.fromLTWH(u, z, 0.085, h - 0.1), Paint()..color = f)
        ..drawRect(Rect.fromLTWH(u + 0.018, z + h - 0.2, 0.05, 0.05), Paint()..color = const Color(0xFFEFE6D2));
    }
  });
}
