part of 'ding_painter.dart';

/// Was im Museum und bei einer Versteigerung steht: das große Hochzeitsbild,
/// Absperrkordeln, gerahmte Äpfel, ein Regal voller Bilder und eine Stehleiter.
extension Museum on DingPainter {
  static const _gold = Color(0xFFC79A3E), _samt = Color(0xFF8E2C3A), _leiter = Color(0xFFB98B55);

  /// So viel ragt die Zeichnung über die eigene Kachel hinaus: seitlich
  /// (Bildpunkte) und nach oben (Kachelhöhen).
  static (double, double) ueberstand(String gestalt) => switch (gestalt) {
        'mus_hochzeitsbild' => (72, 0.9),
        'mus_kordel' => (34, 0.2),
        _ => (12, 0.3),
      };

  /// Das Hochzeitsbild reicht nach rechts über die nächste Kachel. Ohne diesen
  /// Zuschlag malte sich deren Wand über den Rahmen.
  static double tiefe(String? gestalt) => gestalt == 'mus_hochzeitsbild' ? 0.75 : 0;

  bool museum(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'mus_hochzeitsbild':
        _hochzeitsbild(pen);
      case 'mus_kordel':
        _kordel(pen);
      case 'mus_apfelbild':
        _apfelbild(pen, rng);
      case 'mus_bilderregal':
        _bilderregal(pen, rng);
      case 'mus_stehleiter':
        _stehleiter(pen);
      case 'mus_regeneimer':
        _regeneimer(pen);
      case 'mus_laubhaufen':
        _laubhaufen(pen, rng);
      default:
        return false;
    }
    return true;
  }

  /// Rahmen in der Ebene der Vorderseite, mit Licht oben links.
  void _goldrahmen(Canvas c, Rect aussen, double b, {Color gold = _gold}) {
    final innen = aussen.deflate(b);
    void leiste(List<Offset> ecken, double hell) => c.drawPath(Path()..addPolygon(ecken, true), Paint()..color = shade(gold, hell));
    // z zeigt nach oben: [Rect.bottom] ist die obere Leiste.
    leiste([aussen.bottomLeft, aussen.bottomRight, innen.bottomRight, innen.bottomLeft], 0.24);
    leiste([aussen.topLeft, aussen.bottomLeft, innen.bottomLeft, innen.topLeft], 0.1);
    leiste([aussen.topRight, aussen.bottomRight, innen.bottomRight, innen.topRight], -0.16);
    leiste([aussen.topLeft, aussen.topRight, innen.topRight, innen.topLeft], -0.26);
    c.drawRect(innen, _strich(shade(gold, -0.55), b * 0.14));
    c.drawRect(aussen, _strich(shade(gold, 0.45), b * 0.1));
  }

  void _hochzeitsbild(IsoPen pen) {
    const l = -0.72, r = 1.72, u = 0.46, o = 1.86, v = 0.16;
    // Zwei Staffeleien tragen es, dahinter lehnt es an der Wand.
    for (final x in const [-0.34, 1.34]) {
      pen.box(x - 0.035, 0.3, x + 0.035, 0.36, 0, 0.5, pal.darkWood);
      pen.box(x - 0.16, 0.28, x + 0.16, 0.38, 0.38, 0.43, pal.wood);
    }
    pen.box(l, v - 0.06, r, v, u, o, shade(_gold, -0.2));
    pen.onFront(v, () {
      final c = pen.c;
      const bild = Rect.fromLTRB(l, u, r, o);
      _goldrahmen(c, bild, 0.1);
      final i = bild.deflate(0.1);
      c.save();
      c.clipRect(i);
      // Garten im Mai: Himmel, blühende Bäume, Rasen.
      c.drawRect(i, Paint()..shader = Gradient.linear(Offset(0, i.bottom), Offset(0, i.top), const [Color(0xFF9CC3CE), Color(0xFFDCE6C4), Color(0xFF7FA152), Color(0xFF5C8340)], const [0, 0.34, 0.42, 1]));
      for (final (x, z, g) in const [(-0.45, 1.52, 0.24), (0.1, 1.6, 0.2), (0.72, 1.55, 0.25), (1.3, 1.6, 0.22)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x, z), width: g * 2.4, height: g * 1.6), Paint()..color = const Color(0xFF6D9450));
        for (var k = 0; k < 14; k++) {
          c.drawCircle(Offset(x + math.cos(k * 2.4) * g * (0.3 + 0.06 * k), z + math.sin(k * 2.4) * g * (0.2 + 0.04 * k)), 0.026, Paint()..color = k.isEven ? const Color(0xFFF6DCE2) : const Color(0xFFFFFFFF));
        }
      }
      // Neun Leute, die lachen.
      const leute = [
        (-0.5, 1.22, 0xFF6F4A2E, 0xFF3F6B8C), (-0.27, 1.34, 0xFFD9D4CA, 0xFF7B3B4E), (-0.02, 1.23, 0xFF2F241E, 0xFF55604A), (0.2, 1.36, 0xFF8C5A30, 0xFFC08A3A), (0.44, 1.24, 0xFFB9773C, 0xFFF5F2EA), //
        (0.7, 1.25, 0xFF2B2320, 0xFF2B2B33), (0.95, 1.36, 0xFF8E8A84, 0xFF6A5A7D), (1.18, 1.23, 0xFF5B3522, 0xFFB5523C), (1.42, 1.33, 0xFFE3DED2, 0xFF4F7A6C), //
      ];
      for (final (x, z, haar, stoff) in leute) {
        c.drawOval(Rect.fromCenter(center: Offset(x, z - 0.22), width: 0.27, height: 0.3), Paint()..color = Color(stoff));
        c.drawCircle(Offset(x, z + 0.012), 0.09, Paint()..color = Color(haar));
        c.drawOval(Rect.fromCenter(center: Offset(x + 0.012, z - 0.012), width: 0.135, height: 0.15), Paint()..color = const Color(0xFFEDC3A0));
        c.drawArc(Rect.fromCenter(center: Offset(x + 0.02, z - 0.03), width: 0.075, height: 0.07), math.pi, math.pi, true, Paint()..color = const Color(0xFF7A2A26));
      }
      // Der Schleier der Braut
      c.drawPath(
        Path()
          ..moveTo(0.36, 1.33)
          ..quadraticBezierTo(0.24, 1.2, 0.3, 1.0)
          ..lineTo(0.4, 1.0)
          ..quadraticBezierTo(0.36, 1.2, 0.44, 1.34)
          ..close(),
        Paint()..color = const Color(0xD9FFFFFF),
      );
      // Die Tafel mit Torte, Gläsern und Blumen
      c.drawRect(Rect.fromLTRB(i.left + 0.06, 0.66, i.right, 1.02), Paint()..shader = Gradient.linear(const Offset(0, 1.02), const Offset(0, 0.66), const [Color(0xFFFBF8EF), Color(0xFFC9CDBE)]));
      for (var k = 0; k < 9; k++) {
        final x = i.left + 0.18 + k * 0.25;
        c.drawPath(Path()..moveTo(x, 0.97)..quadraticBezierTo(x + 0.03, 0.8, x - 0.02, 0.67), _strich(const Color(0x3D5C6652), 0.016));
        c.drawRect(Rect.fromLTWH(x + 0.06, 1.0, 0.03, 0.07), Paint()..color = const Color(0xCCF1D98C));
      }
      for (final (b, z) in const [(0.3, 1.0), (0.22, 1.07), (0.14, 1.14)]) {
        c.drawRect(Rect.fromCenter(center: Offset(0.57, z + 0.03), width: b, height: 0.07), Paint()..color = const Color(0xFFFFF6EC));
        c.drawRect(Rect.fromLTWH(0.57 - b / 2, z - 0.005, b, 0.014), Paint()..color = const Color(0xFFE3A3AE));
      }
      c.restore();
      // Das kleine Messingschild, das zu früh aufhört.
      c.drawRect(const Rect.fromLTRB(0.86, 0.475, 1.56, 0.545), Paint()..color = const Color(0xFFE9CF84));
      c.drawLine(const Offset(0.92, 0.51), const Offset(1.52, 0.51), _strich(const Color(0xFF5A4420), 0.018));
    });
  }

  /// Zwei Messingpfosten mit einer Kordel dazwischen.
  void _kordel(IsoPen pen) {
    for (final u in const [0.12, 0.88]) {
      pen.oval(u, 0.8, 0.01, 0.1, pen.fill(shade(_gold, -0.3)));
      pen.cylinder(u, 0.8, 0.026, 0.02, 0.5, _gold);
      pen.c.drawCircle(pen.p(u, 0.8, 0.52), 2.6, pen.fill(shade(_gold, 0.2)));
    }
    final a = pen.p(0.12, 0.8, 0.46), b = pen.p(0.88, 0.8, 0.46), m = pen.p(0.5, 0.8, 0.28);
    final weg = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy);
    pen.c.drawPath(weg, pen.stroke(shade(_samt, -0.4), 3.6));
    pen.c.drawPath(weg.shift(const Offset(0, -0.5)), pen.stroke(shade(_samt, 0.12), 2.4));
  }

  void _apfel(Canvas c, Offset m, double r, Color farbe) {
    c.drawOval(Rect.fromCenter(center: m.translate(r * 0.2, -r * 0.92), width: r * 2.1, height: r * 0.5), Paint()..color = const Color(0x553A2A18));
    c.drawCircle(m, r, Paint()..shader = Gradient.radial(m.translate(-r * 0.35, r * 0.4), r * 1.7, [shade(farbe, 0.35), farbe, shade(farbe, -0.4)], const [0, 0.45, 1]));
    c.drawLine(m.translate(0, r * 0.8), m.translate(r * 0.16, r * 1.35), _strich(const Color(0xFF5B3A1E), r * 0.16));
    c.drawOval(Rect.fromCenter(center: m.translate(r * 0.46, r * 1.2), width: r * 0.6, height: r * 0.3), Paint()..color = const Color(0xFF7E9A45));
  }

  static const _aepfel = [Color(0xFFC23B2E), Color(0xFF8FAE3C), Color(0xFFD9A233), Color(0xFFB5522F)];

  /// Drei gerahmte Äpfel, die aneinanderlehnen.
  void _apfelbild(IsoPen pen, Rng rng) {
    for (final (v, u0, u1, z) in const [(0.24, 0.16, 0.9, 0.92), (0.44, 0.06, 0.66, 0.7), (0.66, 0.4, 0.94, 0.56)]) {
      pen.box(u0, v - 0.05, u1, v, 0, z, shade(pal.wood, -0.1));
      pen.onFront(v, () {
        final aussen = Rect.fromLTRB(u0, 0, u1, z);
        _goldrahmen(pen.c, aussen, 0.055, gold: rng.chance(0.5) ? _gold : const Color(0xFF6B4A2C));
        final i = aussen.deflate(0.055);
        pen.c.drawRect(i, Paint()..color = [const Color(0xFFD8D2BE), const Color(0xFF9FB1AE), const Color(0xFFC9B48C)][rng.nextInt(3)]);
        pen.c.drawRect(Rect.fromLTRB(i.left, i.top, i.right, i.top + i.height * 0.3), Paint()..color = const Color(0x55553C22));
        _apfel(pen.c, Offset(i.center.dx, i.top + i.height * 0.44), i.shortestSide * 0.27, _aepfel[rng.nextInt(4)]);
      });
    }
  }

  /// Ein Gestell mit Fächern, in denen die Bilder hochkant stehen.
  void _bilderregal(IsoPen pen, Rng rng) {
    final holz = pal.wood;
    pen.box(0.05, 0.12, 0.95, 0.72, 0, 1.44, shade(holz, -0.5));
    pen.onFront(0.721, () {
      final c = pen.c;
      for (final (z0, z1) in const [(0.08, 0.7), (0.78, 1.36)]) {
        c.drawRect(Rect.fromLTRB(0.1, z0, 0.9, z1), Paint()..color = const Color(0xFF1C1510));
        var u = 0.12;
        while (u < 0.84) {
          final b = 0.03 + rng.nextDouble() * 0.035, h = (z1 - z0) * (0.6 + rng.nextDouble() * 0.36);
          final farbe = [_gold, const Color(0xFF7A5330), const Color(0xFF3D3A3E), const Color(0xFFD9D2C2), const Color(0xFF7E3434)][rng.nextInt(5)];
          c.drawRect(Rect.fromLTRB(u, z0, u + b, z0 + h), Paint()..shader = Gradient.linear(Offset(u, 0), Offset(u + b, 0), [shade(farbe, 0.2), shade(farbe, -0.35)]));
          u += b + 0.012 + rng.nextDouble() * 0.03;
        }
      }
    });
    for (final z in const [0.0, 0.7, 1.38]) {
      pen.box(0.03, 0.1, 0.97, 0.76, z, z + 0.07, holz);
    }
    for (final u in const [0.03, 0.91]) {
      pen.box(u, 0.7, u + 0.06, 0.76, 0, 1.45, shade(holz, 0.08));
    }
  }

  /// Ein Zinkeimer unter einem Loch im Dach, eben ist ein Tropfen gefallen.
  void _regeneimer(IsoPen pen) {
    const zink = Color(0xFF9AA6AC);
    pen.oval(0.5, 0.52, 0.004, 0.3, pen.fill(const Color(0x5589A9BC)));
    pen.cylinder(0.5, 0.5, 0.17, 0, 0.36, zink, top: shade(zink, -0.35), rTop: 0.23);
    pen.oval(0.5, 0.5, 0.33, 0.2, pen.fill(const Color(0xFF6E93A8)));
    for (final (r, a) in const [(0.05, 0.9), (0.1, 0.6), (0.155, 0.35)]) {
      pen.oval(0.5, 0.5, 0.331, r, pen.stroke(withAlpha(const Color(0xFFE4F2F8), a), 0.8));
    }
    for (final z in const [0.42, 0.54, 0.7]) {
      final o = pen.p(0.5, 0.5, z);
      pen.c.drawOval(Rect.fromCenter(center: o, width: 1.8, height: 3.4), pen.fill(const Color(0xCCBFDDEA)));
    }
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.5, 0.5, 0.36), width: 30, height: 34), 0.5, 2.1, false, pen.stroke(shade(zink, -0.45), 1.2));
  }

  /// Zusammengerechtes Laub. Vorn schaut ein Igel heraus.
  void _laubhaufen(IsoPen pen, Rng rng) {
    pen.oval(0.5, 0.55, 0.005, 0.44, pen.fill(const Color(0x66301C0C)));
    final m = pen.p(0.5, 0.52, 0);
    for (var i = 0; i < 170; i++) {
      final h = rng.nextDouble(), r = (1 - h) * 0.42, a = rng.nextDouble() * math.pi * 2;
      final o = Offset(m.dx + math.cos(a) * r * IsoPen.rx, m.dy + math.sin(a) * r * IsoPen.ry - h * 17);
      Laub.blatt(pen.c, o, 5.4 + rng.nextDouble() * 3, rng.nextDouble() * math.pi * 2, shade(Laub.blaetter[rng.nextInt(Laub.blaetter.length)], (rng.nextDouble() - 0.5) * 0.24 - (1 - h) * 0.06));
    }
    final i = pen.p(0.74, 0.82, 0.05);
    pen.c.drawOval(Rect.fromCenter(center: i.translate(-1, -2.4), width: 11, height: 8), pen.fill(const Color(0xFF5B4431)));
    for (var k = 0; k < 12; k++) {
      final a = math.pi * (1.02 + k * 0.075), s = i.translate(-1.4 + math.cos(a) * 4.4, -2.4 + math.sin(a) * 3.2);
      pen.c.drawLine(s, s + Offset(math.cos(a) * 2.6, math.sin(a) * 2.6), pen.stroke(const Color(0xFF9A8264), 0.8));
    }
    pen.c.drawOval(Rect.fromCenter(center: i.translate(4, -1.2), width: 6.4, height: 4.2), pen.fill(const Color(0xFFC9A67E)));
    pen.c.drawCircle(i.translate(7, -1.1), 0.9, pen.fill(const Color(0xFF1D1613)));
    pen.c.drawCircle(i.translate(4.4, -2.2), 0.6, pen.fill(const Color(0xFF1D1613)));
  }

  /// Eine Stehleiter aus Holz, oben liegt ein nasser Lappen.
  void _stehleiter(IsoPen pen) {
    void holm(double u, double v0, double v1, double z, Color f) {
      pen.c.drawLine(pen.p(u, v0, 0).translate(0.8, 0.8), pen.p(u, v1, z).translate(0.8, 0.8), pen.stroke(shade(f, -0.5), 3.4));
      pen.c.drawLine(pen.p(u, v0, 0), pen.p(u, v1, z), pen.stroke(f, 2.8));
    }

    for (final u in const [0.24, 0.76]) {
      holm(u, 0.1, 0.46, 1.42, shade(_leiter, -0.3));
    }
    for (final u in const [0.18, 0.82]) {
      holm(u, 0.86, 0.5, 1.42, _leiter);
    }
    for (var i = 1; i < 6; i++) {
      final t = i / 6, v = 0.86 - 0.36 * t, z = 1.42 * t;
      pen.box(0.18, v - 0.07, 0.82, v + 0.03, z - 0.02, z + 0.02, shade(_leiter, 0.08));
    }
    pen.box(0.14, 0.38, 0.86, 0.58, 1.42, 1.47, shade(_leiter, 0.14));
    pen.poly([pen.p(0.5, 0.58, 1.475), pen.p(0.78, 0.58, 1.475), pen.p(0.76, 0.58, 1.22), pen.p(0.62, 0.58, 1.3), pen.p(0.52, 0.58, 1.2)], pen.fill(const Color(0xFF9DB6BE)));
  }
}
