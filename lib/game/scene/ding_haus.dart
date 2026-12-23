part of 'ding_painter.dart';

/// Was nur im Haus am Heiligabend steht: der Christbaum mit Päckchen und das
/// Skelett von Frau Doktor Yilmaz, das einen Schal bekommen hat.
extension _Haus on DingPainter {
  bool haus(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'christbaum':
        _christbaum(pen, rng);
      case 'skelett':
        _skelett(pen);
      default:
        return false;
    }
    return true;
  }

  void _christbaum(IsoPen pen, Rng rng) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.5, 0.6, 0), 34, 17, 0, DingPainter._black, 0.45);
    // Ständer und Stamm.
    pen.box(0.34, 0.34, 0.66, 0.66, 0, 0.12, const Color(0xFF7A2B26), drawTop: true);
    pen.box(0.46, 0.46, 0.54, 0.54, 0.1, 0.4, const Color(0xFF5A3A22));
    const lagen = 7, unten = 0.28, spitze = 1.98;
    final kugeln = <(Offset, double, Color)>[], lichter = <Offset>[];
    for (var l = 0; l < lagen; l++) {
      final t = l / (lagen - 1), z = unten + (spitze - 0.36 - unten) * t, r = 27.0 * (1 - t) + 6.5 * t, h = 25.0 - 7 * t;
      final m = pen.p(0.5, 0.5, z), n = 13 - l;
      final kranz = Path()..moveTo(m.dx, m.dy - h);
      for (var i = 0; i <= n; i++) {
        final u = i / n, x = m.dx + r * (u * 2 - 1), bauch = math.sin(u * math.pi) * r * 0.36;
        kranz.lineTo(x, m.dy + bauch - (i.isEven ? 0 : 4.2));
      }
      kranz.close();
      final gruen = Color.lerp(const Color(0xFF1F4A32), const Color(0xFF356B44), t)!;
      c
        ..drawPath(kranz.shift(const Offset(0, 2.4)), Paint()..color = const Color(0x55081408))
        ..drawPath(kranz, Paint()..shader = Gradient.linear(Offset(m.dx - r, m.dy - h), Offset(m.dx + r, m.dy + r * 0.3), [shade(gruen, 0.22), gruen, shade(gruen, -0.42)], const [0, 0.45, 1]));
      // Nadeln: kurze Striche nach unten außen.
      for (var i = 0; i < 26 - l * 2; i++) {
        final u = rng.nextDouble() * 2 - 1, v = 0.35 + rng.nextDouble() * 0.6, x = m.dx + u * r * v, y = m.dy - h * (1 - v) + math.cos(u * 1.5) * r * 0.3 * v;
        c.drawLine(Offset(x, y), Offset(x + u * 3.2, y + 3.4), pen.stroke(shade(gruen, rng.nextDouble() * 0.5 - 0.15), 0.9));
      }
      for (var i = 0; i < 3 - l ~/ 4; i++) {
        final u = ((i + 0.5 + (l.isEven ? 0.18 : -0.12)) / (3 - l ~/ 4)) * 2 - 1, x = m.dx + u * r * 0.8, y = m.dy + math.cos(u * 1.4) * r * 0.27 - 1;
        i.isEven == l.isEven ? kugeln.add((Offset(x, y), 3.1 - t, const [Color(0xFFC8372D), Color(0xFFD9B14A), Color(0xFF6C93B8)][(l + i) % 3])) : lichter.add(Offset(x, y - 2));
      }
    }
    for (final (o, r, f) in kugeln) {
      c
        ..drawCircle(o, r, Paint()..shader = Gradient.radial(o.translate(-r * 0.35, -r * 0.4), r * 1.7, [shade(f, 0.6), f, shade(f, -0.5)], const [0, 0.4, 1]))
        ..drawCircle(o.translate(-r * 0.35, -r * 0.4), r * 0.22, Paint()..color = const Color(0xCCFFFFFF));
    }
    for (final o in lichter) {
      c
        ..drawRect(Rect.fromCenter(center: o, width: 1.7, height: 5), Paint()..color = const Color(0xFFF6EFDD))
        ..drawCircle(o.translate(0, -4.4), 6.5, Paint()..blendMode = BlendMode.plus..shader = Gradient.radial(o.translate(0, -4.4), 6.5, const [Color(0x99FFC060), Color(0x00FFB050)]))
        ..drawOval(Rect.fromCenter(center: o.translate(0, -4.4), width: 1.9, height: 4), Paint()..color = const Color(0xFFFFE9A8));
    }
    // Ein Stern aus Stroh.
    final s = pen.p(0.5, 0.5, spitze);
    c.drawCircle(s, 15, Paint()..blendMode = BlendMode.plus..shader = Gradient.radial(s, 15, const [Color(0x88FFD98A), Color(0x00FFD98A)]));
    for (var i = 0; i < 8; i++) {
      c.drawLine(s, s + Offset.fromDirection(i * math.pi / 4, i.isEven ? 7 : 4.6), pen.stroke(const Color(0xFFF0CE74), 1.5));
    }
    // Drei Päckchen davor.
    for (final (u, v, b, h, f, band) in const [(0.02, 0.62, 0.3, 0.22, Color(0xFF8FBBD6), Color(0xFFC8372D)), (0.62, 0.7, 0.26, 0.16, Color(0xFFC79A3F), Color(0xFF2F5D3C)), (0.36, 0.76, 0.2, 0.13, Color(0xFFB04A3C), Color(0xFFF3EAD6))]) {
      pen
        ..box(u, v, u + b, v + 0.22, 0, h, f, drawTop: true)
        ..box(u + b * 0.42, v - 0.002, u + b * 0.58, v + 0.224, 0, h + 0.006, band, drawTop: true);
    }
  }

  void _skelett(IsoPen pen) {
    final c = pen.c;
    const bein = Color(0xFFE9E1CC);
    weicherFleck(c, pen.p(0.5, 0.55, 0), 18, 8, 0, DingPainter._black, 0.4);
    pen
      ..box(0.3, 0.36, 0.7, 0.64, 0, 0.06, const Color(0xFF3B3D42), drawTop: true)
      ..box(0.485, 0.42, 0.515, 0.45, 0.05, 1.62, const Color(0xFF6B6E75));
    void knochen(double u0, double z0, double u1, double z1, double w) {
      final a = pen.p(u0, 0.52, z0), b = pen.p(u1, 0.52, z1);
      c
        ..drawLine(a.translate(0.7, 0.8), b.translate(0.7, 0.8), pen.stroke(const Color(0x66000000), w + 0.6))
        ..drawLine(a, b, pen.stroke(bein, w));
      for (final o in [a, b]) {
        c.drawCircle(o, w * 0.75, Paint()..color = shade(bein, -0.06));
      }
    }

    for (final d in const [-1.0, 1.0]) {
      knochen(0.5 + d * 0.09, 0.78, 0.5 + d * 0.11, 0.44, 2.1);
      knochen(0.5 + d * 0.11, 0.44, 0.5 + d * 0.11, 0.1, 1.9);
      knochen(0.5 + d * 0.19, 1.28, 0.5 + d * 0.25, 0.98, 1.8);
      knochen(0.5 + d * 0.25, 0.98, 0.5 + d * 0.23, 0.7, 1.6);
    }
    knochen(0.36, 0.82, 0.64, 0.82, 3.2);
    knochen(0.5, 0.82, 0.5, 1.34, 2);
    for (var i = 0; i < 5; i++) {
      final o = pen.p(0.5, 0.52, 0.98 + i * 0.075), b = 12.5 - (4 - i) * 1.1;
      c.drawArc(Rect.fromCenter(center: o, width: b, height: 5.4), 0.1, math.pi - 0.2, false, pen.stroke(bein, 1.4));
    }
    knochen(0.3, 1.3, 0.7, 1.3, 1.8);
    final k = pen.p(0.5, 0.52, 1.52);
    c
      ..drawOval(Rect.fromCenter(center: k, width: 13, height: 14.5), Paint()..shader = Gradient.radial(k.translate(-3, -4), 13, [shade(bein, 0.25), bein, shade(bein, -0.35)], const [0, 0.5, 1]))
      ..drawCircle(k.translate(-2.7, 0.4), 1.9, Paint()..color = const Color(0xFF2A2320))
      ..drawCircle(k.translate(2.7, 0.4), 1.9, Paint()..color = const Color(0xFF2A2320))
      ..drawLine(k.translate(-2.6, 5), k.translate(2.6, 5), pen.stroke(const Color(0xFF2A2320), 1));
    // Der Schal: Es soll nicht frieren.
    final h = pen.p(0.5, 0.54, 1.36);
    c
      ..drawOval(Rect.fromCenter(center: h, width: 16, height: 6.4), Paint()..color = const Color(0xFFA9302C))
      ..drawPath(Path()..addPolygon([h.translate(2, 1), h.translate(6.6, 1.5), h.translate(7.4, 19), h.translate(3, 19)], true), Paint()..color = const Color(0xFFC6443C));
    for (var i = 0; i < 3; i++) {
      c.drawLine(h.translate(3, 7.0 + i * 4), h.translate(7, 7.2 + i * 4), pen.stroke(const Color(0xFFF3EAD6), 1.1));
    }
  }
}
