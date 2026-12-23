part of 'ding_painter.dart';

/// Was auf Straße und Terrasse steht: tauende Schneehaufen, Fahrräder und
/// Fernrohre.
extension _Strasse on DingPainter {
  bool strasse(IsoPen pen, PropDef p, Color? farbe, Rng rng) {
    switch (p.gestalt) {
      case 'schneehaufen':
        _schneehaufen(pen, rng);
      case 'fahrrad':
        _fahrrad(pen, farbe, rng);
      case 'fahrrad_montage':
        _fahrrad(pen, farbe, rng, montage: true);
      case 'fahrrad_schnee':
        _fahrrad(pen, farbe, rng, korb: true, schnee: true);
      case 'fahrrad_korb':
        _fahrrad(pen, farbe, rng, korb: true);
      case 'fahrrad_sattellos':
        _fahrrad(pen, farbe, rng, sattel: false);
      case 'fernrohr':
        _fernrohr(pen);
      case 'muenzfernrohr':
        _muenzfernrohr(pen);
      default:
        return false;
    }
    return true;
  }

  static const _schnee = Color(0xFFE4EBF3), _schneeSchatten = Color(0xFF8FA3BF);

  /// Zusammengeschobener Schnee vom Räumen: oben noch hell, unten grau vom
  /// Splitt, ringsum steht schon das Schmelzwasser.
  void _schneehaufen(IsoPen pen, Rng rng) {
    final c = pen.c;
    // Nasser Boden, darauf die Pfütze mit einem Streifen Himmel.
    pen.oval(0.54, 0.56, 0, 0.54, pen.fill(const Color(0x552A3440)));
    final pfuetze = pen.groundOval(0.62, 0.7, 0, 0.36);
    c.drawOval(pfuetze, pen.fill(const Color(0xCC55697C)));
    c.drawArc(pfuetze.deflate(2.2), 0.35, 1.9, false, pen.stroke(const Color(0x99C9DCEA), 1.3));
    // Ein Rinnsal läuft nach vorn davon.
    final a = pen.p(0.72, 0.9, 0), b = pen.p(0.86, 1.02, 0);
    c.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(a.dx + 7, a.dy + 1, b.dx, b.dy), pen.stroke(const Color(0xBB7F97AB), 2.4));

    // Ein einziger Berg aus mehreren Schaufeln: erst der Umriss, dann das Licht je Kuppe.
    final berg = Path();
    final kuppen = <Rect>[];
    void buckel(double u, double v, double r, double h) {
      final m = pen.p(u, v, 0), w = r * IsoPen.rx, t = r * IsoPen.ry, o = pen.p(u, v, h).dy;
      final s = [for (var i = 0; i < 4; i++) (rng.nextDouble() - 0.5) * w * 0.2];
      berg.addPath(
        Path()
          ..moveTo(m.dx - w, m.dy)
          ..cubicTo(m.dx - w * 0.94, m.dy - (m.dy - o) * 0.4 + s[0], m.dx - w * 0.6 + s[1], o + s[2] * 0.4, m.dx + s[1], o)
          ..cubicTo(m.dx + w * 0.5, o + s[3] * 0.4, m.dx + w * 0.84 + s[2], m.dy - (m.dy - o) * 0.34, m.dx + w, m.dy)
          ..cubicTo(m.dx + w * 0.8, m.dy + t * 0.9, m.dx + w * 0.3, m.dy + t * 1.05, m.dx, m.dy + t)
          ..cubicTo(m.dx - w * 0.4, m.dy + t * 1.02, m.dx - w * 0.86, m.dy + t * 0.7, m.dx - w, m.dy)
          ..close(),
        Offset.zero,
      );
      kuppen.add(Rect.fromLTRB(m.dx - w, o, m.dx + w, m.dy + t));
    }

    buckel(0.34, 0.36, 0.25, 0.3);
    buckel(0.58, 0.42, 0.31, 0.45);
    buckel(0.4, 0.62, 0.27, 0.25);
    buckel(0.7, 0.64, 0.2, 0.17);
    final feld = berg.getBounds();
    c.drawPath(berg, pen.stroke(const Color(0x66414F66), 1.6));
    c.drawPath(berg, pen.fill(_schnee));
    c.save();
    c.clipPath(berg);
    for (final k in kuppen) {
      // Rechts unter jeder Kuppe ein weicher Schatten, links oben das Licht.
      c.drawOval(
        k.shift(Offset(k.width * 0.2, k.height * 0.16)),
        Paint()..shader = Gradient.radial(k.center + Offset(k.width * 0.2, k.height * 0.16), k.width * 0.52, [_schneeSchatten, withAlpha(_schneeSchatten, 0.5), withAlpha(_schneeSchatten, 0)], const [0, 0.5, 1]),
      );
      c.drawOval(
        k,
        Paint()..shader = Gradient.radial(k.topLeft + Offset(k.width * 0.4, k.height * 0.26), k.width * 0.5, const [Color(0xFFFBFDFF), Color(0xEEF1F5FA), Color(0x00E4EBF3)], const [0, 0.35, 1]),
      );
    }
    // Unten hat er Splitt und Straße aufgesogen.
    c.drawRect(
      feld,
      Paint()..shader = Gradient.linear(Offset(0, feld.bottom), Offset(0, feld.top), const [Color(0xCC5B6068), Color(0x445B6068), Color(0x005B6068)], const [0, 0.26, 0.55]),
    );
    for (var i = 0; i < 70; i++) {
      final tief = rng.nextDouble();
      final o = Offset(feld.left + rng.nextDouble() * feld.width, feld.bottom - tief * tief * feld.height);
      c.drawCircle(o, 0.25 + rng.nextDouble() * 0.35, pen.fill(rng.chance(0.75) ? const Color(0x99484C52) : const Color(0xCCFFFFFF)));
    }
    c.restore();
  }

  /// Ein Fahrrad von der Seite. In der Werkstatt hängt es im Montageständer,
  /// draußen steht es auf dem Seitenständer.
  void _fahrrad(IsoPen pen, Color? farbe, Rng rng, {bool montage = false, bool korb = false, bool schnee = false, bool sattel = true}) {
    const lacke = [Color(0xFF2F7F86), Color(0xFFB5432F), Color(0xFF3E6B47), Color(0xFFD29A2E), Color(0xFF4A5F9A)];
    const gummi = Color(0xFF17191D), chrom = Color(0xFFC9D0D6), leder = Color(0xFF6A3F25);
    final lack = farbe ?? lacke[rng.nextInt(lacke.length)];
    final c = pen.c;
    final hub = montage ? 0.34 : 0.0;
    pen.oval(0.5, 0.56, 0, 0.42, pen.fill(Color(montage ? 0x33000000 : 0x55000000)));
    if (schnee) pen.oval(0.5, 0.55, 0.01, 0.42, pen.fill(const Color(0xCCDDE6F0))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5));
    if (montage) {
      // Drei Füße, ein Mast, oben die Klemme.
      final fuss = pen.p(0.46, 0.36, 0.03);
      for (final (u, v) in const [(0.18, 0.5), (0.74, 0.46), (0.46, 0.1)]) {
        c.drawLine(fuss, pen.p(u, v, 0), pen.stroke(const Color(0xFF2D3338), 3.4));
      }
      pen.cylinder(0.46, 0.36, 0.035, 0.02, 1.16, const Color(0xFFB2382C));
      pen.box(0.43, 0.34, 0.5, 0.5, 1.02, 1.1, const Color(0xFF3A4046));
    }
    pen.onFront(0.5, () {
      c.save();
      c.translate(0, hub);
      const hinten = Offset(0.19, 0.225), vorn = Offset(0.83, 0.225), tret = Offset(0.45, 0.2), sitz = Offset(0.36, 0.53), kopf = Offset(0.72, 0.56), lenker = Offset(0.7, 0.7);
      void rad(Offset m) {
        for (var k = 0; k < 9; k++) {
          final a = k * math.pi / 9, d = Offset(math.cos(a), math.sin(a)) * 0.185;
          c.drawLine(m - d, m + d, _strich(const Color(0xAAB8BEC6), 0.007));
        }
        c.drawCircle(m, 0.202, _strich(gummi, 0.036));
        c.drawCircle(m, 0.181, _strich(chrom, 0.012));
        c.drawArc(Rect.fromCircle(center: m, radius: 0.208), 1.7, 1.2, false, _strich(const Color(0x55FFFFFF), 0.01));
        c.drawCircle(m, 0.024, Paint()..color = chrom);
      }

      void schutzblech(Offset m) => c.drawArc(Rect.fromCircle(center: m, radius: 0.238), 0.35, 2.3, false, _strich(shade(lack, -0.15), 0.022));

      rad(hinten);
      rad(vorn);
      schutzblech(hinten);
      schutzblech(vorn);
      // Kette, Rahmen und Gabel.
      c.drawLine(hinten.translate(0, 0.022), tret.translate(0, 0.045), _strich(const Color(0xFF4A4F55), 0.01));
      c.drawLine(hinten.translate(0, -0.022), tret.translate(0, -0.045), _strich(const Color(0xFF4A4F55), 0.01));
      final rahmen = Path()
        ..moveTo(hinten.dx, hinten.dy)
        ..lineTo(tret.dx, tret.dy)
        ..lineTo(sitz.dx, sitz.dy)
        ..close()
        ..moveTo(tret.dx, tret.dy)
        ..lineTo(kopf.dx, kopf.dy - 0.05)
        ..moveTo(sitz.dx + 0.02, sitz.dy - 0.06)
        ..lineTo(kopf.dx, kopf.dy)
        ..moveTo(lenker.dx, lenker.dy)
        ..lineTo(kopf.dx + 0.02, kopf.dy - 0.08)
        ..quadraticBezierTo(0.77, 0.38, vorn.dx, vorn.dy);
      c.drawPath(rahmen, _strich(shade(lack, -0.45), 0.044));
      c.drawPath(rahmen, _strich(lack, 0.032));
      c.drawPath(rahmen.shift(const Offset(-0.004, 0.007)), _strich(withAlpha(shade(lack, 0.65), 0.75), 0.008));
      c.drawCircle(tret, 0.05, _strich(chrom, 0.016));
      c.drawLine(tret, tret + const Offset(0.055, -0.075), _strich(chrom, 0.018));
      c.drawLine(tret + const Offset(0.02, -0.08), tret + const Offset(0.095, -0.08), _strich(gummi, 0.026));
      // Sattelstütze mit oder ohne Sattel.
      c.drawLine(sitz, const Offset(0.33, 0.63), _strich(chrom, 0.022));
      if (sattel) {
        c.drawPath(
          Path()
            ..moveTo(0.22, 0.655)
            ..quadraticBezierTo(0.23, 0.7, 0.31, 0.685)
            ..quadraticBezierTo(0.38, 0.68, 0.44, 0.672)
            ..quadraticBezierTo(0.38, 0.645, 0.33, 0.63)
            ..quadraticBezierTo(0.27, 0.61, 0.22, 0.655)
            ..close(),
          Paint()..color = leder,
        );
        c.drawLine(const Offset(0.24, 0.677), const Offset(0.4, 0.672), _strich(shade(leder, 0.4), 0.01));
      }
      // Lenker mit Griff, Klingel und Lampe.
      c.drawPath(Path()..moveTo(0.7, 0.7)..quadraticBezierTo(0.7, 0.75, 0.63, 0.745)..lineTo(0.57, 0.725), _strich(chrom, 0.022));
      c.drawLine(const Offset(0.6, 0.735), const Offset(0.54, 0.716), _strich(leder, 0.036));
      c.drawCircle(const Offset(0.675, 0.77), 0.022, Paint()..color = DingPainter._brass);
      c.drawCircle(const Offset(0.79, 0.6), 0.034, Paint()..color = shade(chrom, -0.1));
      c.drawCircle(const Offset(0.803, 0.6), 0.022, Paint()..color = const Color(0xFFFFF3CF));
      if (!montage) c.drawLine(const Offset(0.4, 0.19), const Offset(0.31, 0.0), _strich(const Color(0xFF6B7278), 0.018));
      if (korb) {
        const k = Rect.fromLTRB(0.75, 0.62, 1.0, 0.79);
        final form = Path()..addPolygon([k.bottomLeft, k.bottomRight, k.topRight.translate(-0.03, 0), k.topLeft.translate(0.02, 0)], true);
        c.drawPath(form, Paint()..color = const Color(0xFFA67B4A));
        c.save();
        c.clipPath(form);
        for (var z = k.top; z < k.bottom; z += 0.034) {
          c.drawLine(Offset(k.left, z), Offset(k.right, z), _strich(const Color(0x77553A1E), 0.009));
        }
        for (var u = k.left; u < k.right; u += 0.036) {
          c.drawLine(Offset(u, k.top), Offset(u, k.bottom), _strich(const Color(0x66E0BD8A), 0.009));
        }
        c.restore();
        c.drawLine(k.bottomLeft, k.bottomRight, _strich(const Color(0xFF7C5731), 0.024));
      }
      if (schnee) {
        // Die Haube liegt überall, wo es flach ist.
        const w = Color(0xFFF1F5FA);
        void haube(double u0, double u1, double z, double h) {
          c.drawPath(Path()..moveTo(u0, z)..cubicTo(u0 - 0.01, z + h * 1.3, u1 + 0.01, z + h * 1.3, u1, z)..close(), Paint()..color = w);
          c.drawLine(Offset(u0 + 0.01, z), Offset(u1 - 0.01, z), _strich(const Color(0x889FB3CC), 0.01));
        }

        if (sattel) haube(0.21, 0.42, 0.68, 0.06);
        if (korb) haube(0.75, 1.0, 0.79, 0.085);
        haube(0.53, 0.66, 0.745, 0.035);
        c.drawArc(Rect.fromCircle(center: hinten, radius: 0.252), 0.75, 1.55, false, _strich(w, 0.024));
        c.drawArc(Rect.fromCircle(center: vorn, radius: 0.252), 0.75, 1.55, false, _strich(w, 0.024));
        c.drawLine(sitz.translate(0.05, -0.03), kopf.translate(-0.04, 0.02), _strich(w, 0.02));
      }
      c.restore();
    });
    if (schnee) {
      // Die Räder stecken in einer kleinen Wehe.
      for (final (u, r) in const [(0.2, 0.17), (0.5, 0.12), (0.82, 0.16)]) {
        pen.oval(u, 0.55, 0.01, r, pen.fill(const Color(0xDDC4D1E0))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
        pen.oval(u - 0.02, 0.53, 0.035, r * 0.72, pen.fill(const Color(0xFFF1F5FA))..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4));
      }
    }
  }

  /// Rohr zwischen zwei Bildpunkten, quer dazu gerundet; vorn eine Öffnung.
  void _rohr(IsoPen pen, Offset a, Offset b, double ra, double rb, Color col, {Color? linse}) {
    final d = b - a, q = Offset(-d.dy, d.dx) / d.distance;
    final weg = Path()..addPolygon([a + q * ra, b + q * rb, b - q * rb, a - q * ra], true);
    final r = math.max(ra, rb);
    final oben = q.dy > 0 ? -1.0 : 1.0;
    pen.c.drawPath(
      weg,
      Paint()..shader = Gradient.linear(a + q * r * oben, a - q * r * oben, [shade(col, 0.1), shade(col, 0.5), col, shade(col, -0.5)], const [0, 0.25, 0.55, 1]),
    );
    pen.c.drawPath(weg, pen.stroke(shade(col, -0.62), 0.6));
    if (linse == null) return;
    pen.c.save();
    pen.c.translate(b.dx, b.dy);
    pen.c.rotate(math.atan2(d.dy, d.dx));
    final o = Rect.fromCenter(center: Offset.zero, width: rb * 0.9, height: rb * 2);
    pen.c.drawOval(o, pen.fill(shade(col, -0.35)));
    pen.c.drawOval(o.deflate(rb * 0.18), pen.fill(linse));
    pen.c.drawOval(Rect.fromCenter(center: Offset(-rb * 0.08, -rb * 0.38), width: rb * 0.26, height: rb * 0.6), pen.fill(const Color(0xAAFFFFFF)));
    pen.c.restore();
  }

  /// Messingfernrohr auf einem Dreibein aus Holz.
  void _fernrohr(IsoPen pen) {
    const messing = DingPainter._brass;
    final holz = mix(pal.wood, const Color(0xFF7C4A26), 0.6);
    pen.oval(0.5, 0.52, 0, 0.36, pen.fill(const Color(0x44000000)));
    final kopf = pen.p(0.5, 0.48, 0.92);
    void bein(double u, double v) {
      final f = pen.p(u, v, 0);
      pen.c
        ..drawLine(kopf, f, pen.stroke(shade(holz, -0.5), 4.2))
        ..drawLine(kopf, f, pen.stroke(holz, 3))
        ..drawLine(kopf.translate(-0.7, 0), f.translate(-0.7, 0), pen.stroke(withAlpha(shade(holz, 0.5), 0.6), 0.8))
        ..drawCircle(f, 1.8, pen.fill(shade(messing, -0.2)));
    }

    bein(0.5, 0.12);
    // Kette, damit keiner über die Beine fällt.
    pen.c.drawLine(pen.p(0.28, 0.66, 0.36), pen.p(0.76, 0.66, 0.36), pen.stroke(withAlpha(messing, 0.8), 0.9));
    bein(0.16, 0.76);
    bein(0.86, 0.74);
    pen.cylinder(0.5, 0.48, 0.07, 0.88, 1.0, messing);
    _rohr(pen, pen.p(0.1, 0.5, 0.88), pen.p(0.24, 0.5, 0.95), 2.4, 2.4, const Color(0xFF2B2622));
    _rohr(pen, pen.p(0.2, 0.5, 0.93), pen.p(0.5, 0.5, 1.08), 3.6, 3.6, messing);
    _rohr(pen, pen.p(0.44, 0.5, 1.05), pen.p(0.96, 0.5, 1.31), 5, 5.4, mix(messing, const Color(0xFF7A3E22), 0.45));
    _rohr(pen, pen.p(0.88, 0.5, 1.27), pen.p(1.0, 0.5, 1.33), 6.2, 6.4, messing, linse: const Color(0xFF3D5E78));
  }

  /// Münzfernrohr auf der Aussichtsterrasse: Säule, Kasten mit Schlitz, oben
  /// das schwere Doppelglas in seiner Gabel.
  void _muenzfernrohr(IsoPen pen) {
    const lack = Color(0xFF5E7F86), stahl = Color(0xFFB9C1C6);
    pen.oval(0.54, 0.56, 0, 0.34, pen.fill(const Color(0x55000000)));
    pen.cylinder(0.5, 0.5, 0.28, 0, 0.06, const Color(0xFF6C7277));
    pen.cylinder(0.5, 0.5, 0.19, 0.06, 0.12, shade(lack, -0.2));
    pen.cylinder(0.5, 0.5, 0.1, 0.12, 0.74, lack);
    // Trittstufe für alle, die sonst nicht hinaufreichen.
    pen.box(0.3, 0.68, 0.7, 0.92, 0.06, 0.14, const Color(0xFF7C838A));
    pen.box(0.34, 0.34, 0.68, 0.62, 0.66, 0.96, lack, top: shade(lack, 0.25));
    pen.onFront(0.62, () {
      final c = pen.c;
      c.drawRRect(_rund(0.4, 0.74, 0.62, 0.92, 0.03), Paint()..color = stahl);
      c.drawRRect(_rund(0.485, 0.83, 0.535, 0.9, 0.01), Paint()..color = const Color(0xFF22282C));
      c.drawCircle(const Offset(0.51, 0.785), 0.026, Paint()..color = DingPainter._brass);
      c.drawRRect(_rund(0.4, 0.74, 0.62, 0.92, 0.03), _strich(shade(stahl, -0.45), 0.012));
    });
    // Gabel und Doppelglas, das auf die Stadt hinunterblickt.
    final achse = pen.p(0.5, 0.48, 1.18);
    pen.c.drawLine(pen.p(0.5, 0.48, 0.96), achse, pen.stroke(shade(lack, -0.45), 7));
    pen.c.drawLine(pen.p(0.5, 0.48, 0.96), achse, pen.stroke(shade(lack, 0.1), 5));
    void glas(double v) {
      _rohr(pen, pen.p(0.1, v, 1.24), pen.p(0.24, v, 1.235), 3, 3.4, const Color(0xFF23282C));
      _rohr(pen, pen.p(0.22, v, 1.235), pen.p(0.62, v, 1.215), 6.2, 6.6, stahl);
      _rohr(pen, pen.p(0.58, v, 1.215), pen.p(0.94, v, 1.195), 7, 8, lack, linse: const Color(0xFF35586E));
    }

    glas(0.36);
    pen.box(0.34, 0.38, 0.56, 0.56, 1.17, 1.3, shade(stahl, -0.12), top: shade(stahl, 0.2));
    glas(0.6);
    pen.c.drawCircle(pen.p(0.46, 0.68, 1.2), 3, pen.fill(shade(stahl, -0.4)));
    pen.c.drawCircle(pen.p(0.46, 0.68, 1.205), 2, pen.fill(shade(stahl, 0.3)));
  }
}
