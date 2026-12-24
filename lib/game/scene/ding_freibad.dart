part of 'ding_painter.dart';

/// Was im Freibad steht: Sprungturm mit drei Plattformen, Sprungbretter,
/// Startblöcke, Sonnenschirme, Rutsche, Wasserpilz, Hochstuhl und Badekabinen.
///
/// Turm und Bretter ragen über das Wasser hinaus; wie weit, sagt [ueberstand].
extension Freibad on DingPainter {
  static const _beton = Color(0xFFE6E4DA), _tuerkis = Color(0xFF2FA7B4), _rot = Color(0xFFD2452F), _gelb = Color(0xFFF0BE3C), _rohr = Color(0xFFD5DCE0);

  /// So viel ragt die Zeichnung über die eigene Kachel hinaus: seitlich
  /// (Bildpunkte) und nach oben (Kachelhöhen).
  static (double, double) ueberstand(String gestalt) => switch (gestalt) {
        'bad_turm' => (76, 0.6),
        'bad_dreimeter' || 'bad_einmeter' => (70, 0.4),
        'bad_rutsche' => (52, 0.3),
        'bad_schirm' || 'bad_schirm_gelb' => (34, 0.4),
        'bad_wasserpilz' => (52, 0.6),
        _ => (14, 0.3),
      };

  bool freibad(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'bad_turm':
        _sprungturm(pen);
      case 'bad_turmleiter':
        _turmleiter(pen);
      case 'bad_kette':
        _absperrung(pen);
      case 'bad_dreimeter':
        _sprungbrett(pen, 1.12);
      case 'bad_einmeter':
        _sprungbrett(pen, 0.42);
      case 'bad_startblock':
        _startblock(pen);
      case 'bad_leinenrolle':
        _leinenrolle(pen);
      case 'bad_schirm':
        _sonnenschirm(pen, const [_rot, _tuerkis, Color(0xFF3F6FA8)][(p.x + p.y) % 3], const Color(0xFFF6EFDC));
      case 'bad_schirm_gelb':
        _sonnenschirm(pen, _gelb, const Color(0xFFF7D978));
      case 'bad_rutsche':
        _wasserrutsche(pen);
      case 'bad_wasserpilz':
        _wasserpilz(pen, rng);
      case 'bad_hochstuhl':
        _hochstuhl(pen);
      case 'bad_kabine':
        _badekabine(pen, p.x.isEven ? _tuerkis : _rot);
      case 'bad_drehkreuz':
        _drehkreuz(pen);
      case 'bad_preistafel':
        _preistafel(pen, rng);
      case 'bad_stoppuhr':
        _grosseUhr(pen);
      case 'bad_picknick':
        _picknickkorb(pen);
      default:
        return false;
    }
    return true;
  }

  /// Rohrgeländer entlang [weg] (Kachelmaße), Unterkante bei [z].
  void _rohrgelaender(IsoPen pen, List<Offset> weg, double z, {double h = 0.3, Color farbe = _rohr}) {
    void linie(Offset a, Offset b, double za, double zb, double w) {
      final p = pen.w(a.dx, a.dy, za), q = pen.w(b.dx, b.dy, zb);
      pen.c.drawLine(p.translate(0.5, 0.6), q.translate(0.5, 0.6), pen.stroke(shade(farbe, -0.55), w));
      pen.c.drawLine(p, q, pen.stroke(farbe, w));
    }

    for (var i = 0; i + 1 < weg.length; i++) {
      final a = weg[i], b = weg[i + 1];
      final n = ((b - a).distance / 0.42).ceil();
      for (var k = 0; k <= n; k++) {
        final o = Offset.lerp(a, b, k / n)!;
        linie(o, o, z, z + h, 1.3);
      }
      linie(a, b, z + h, z + h, 1.7);
      linie(a, b, z + h * 0.5, z + h * 0.5, 1);
    }
  }

  /// Weißer Betonturm. Die drei Plattformen ragen nach Westen über das Becken,
  /// die oberste am weitesten.
  void _sprungturm(IsoPen pen) {
    const boeden = [(1.02, 0.75), (1.78, 1.2), (2.66, 1.75)];
    pen.worldBox(0.16, 0.1, 1, 0.9, 0, 0.07, shade(_beton, -0.2));
    var unten = 0.07;
    for (final (i, (z, weit)) in boeden.indexed) {
      // Zwei Scheiben tragen die Plattform, dazwischen sieht man hindurch.
      pen.worldBox(0.24, 0.14, 0.42, 0.86, unten, z, shade(_beton, -0.08));
      pen.worldBox(0.74, 0.14, 0.92, 0.86, unten, z, _beton);
      const hinten = 0.05, vorn = 0.95;
      pen.worldBox(-weit, hinten, 1, vorn, z, z + 0.09, _beton, top: mix(_beton, _tuerkis, 0.16));
      // Rutschfester Belag und die rote Kante, an der man umkehrt oder springt.
      pen.poly([pen.w(-weit + 0.12, 0.2, z + 0.091), pen.w(0.2, 0.2, z + 0.091), pen.w(0.2, 0.8, z + 0.091), pen.w(-weit + 0.12, 0.8, z + 0.091)], pen.fill(shade(_tuerkis, -0.1)));
      pen.poly([pen.w(-weit, hinten, z + 0.092), pen.w(-weit + 0.09, hinten, z + 0.092), pen.w(-weit + 0.09, vorn, z + 0.092), pen.w(-weit, vorn, z + 0.092)], pen.fill(_rot));
      final auf = z + 0.09;
      _rohrgelaender(pen, [Offset(-weit + 0.3, hinten + 0.02), const Offset(0.97, hinten + 0.02)], auf);
      if (i == 2) {
        _rohrgelaender(pen, const [Offset(0.97, hinten + 0.02), Offset(0.97, vorn - 0.02), Offset(0.72, vorn - 0.02)], auf);
        _rohrgelaender(pen, [Offset(0.3, vorn - 0.02), Offset(-weit + 0.3, vorn - 0.02)], auf);
      }
      unten = auf;
    }
    // Die Geländer der unteren Stockwerke liegen vor den Scheiben darüber.
    for (final (z, weit) in boeden.take(2)) {
      _rohrgelaender(pen, const [Offset(0.97, 0.07), Offset(0.97, 0.93)], z + 0.09, h: 0.26);
      _rohrgelaender(pen, [const Offset(0.24, 0.93), Offset(-weit + 0.3, 0.93)], z + 0.09, h: 0.26);
    }
  }

  /// Steile Leiter an der Südseite des Turms, mit Rückenbügeln.
  void _turmleiter(IsoPen pen) {
    const oben = 2.98, u0 = 0.34, u1 = 0.7, y = 0.1;
    pen.worldBox(0.22, 0.02, 0.82, 0.4, 0, 0.05, shade(_beton, -0.2));
    for (var z = 0.16; z < 2.78; z += 0.13) {
      pen.c.drawLine(pen.w(u0, y, z), pen.w(u1, y, z), pen.stroke(shade(_rohr, -0.12), 1.3));
    }
    for (final u in const [u0, u1]) {
      pen.c.drawLine(pen.w(u, y, 0.04).translate(0.7, 0), pen.w(u, y, oben).translate(0.7, 0), pen.stroke(shade(_rohr, -0.55), 2.2));
      pen.c.drawLine(pen.w(u, y, 0.04), pen.w(u, y, oben), pen.stroke(_rohr, 2.2));
    }
    for (var z = 0.95; z < 2.8; z += 0.3) {
      final a = pen.w(u0, y, z), b = pen.w(u1, y, z), k = pen.w((u0 + u1) / 2, 0.86, z);
      pen.c.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(k.dx, k.dy, b.dx, b.dy), pen.stroke(withAlpha(_rohr, 0.85), 1.1));
    }
    for (final u in const [u0 + 0.06, 0.52, u1 - 0.06]) {
      pen.c.drawLine(pen.w(u, u == 0.52 ? 0.48 : 0.36, 0.95), pen.w(u, u == 0.52 ? 0.48 : 0.36, 2.75), pen.stroke(withAlpha(_rohr, 0.7), 0.9));
    }
  }

  /// Zwei Pfosten, eine rot-weiße Kette und ein rundes Verbotsschild.
  void _absperrung(IsoPen pen) {
    for (final u in const [0.06, 0.94]) {
      pen.cylinder(u, 0.5, 0.09, 0, 0.05, const Color(0xFF59616A));
      pen.cylinder(u, 0.5, 0.035, 0.05, 0.72, _beton);
      pen.cylinder(u, 0.5, 0.036, 0.42, 0.54, _rot);
    }
    pen.onFront(0.5, () {
      Offset punkt(double t) => Offset(0.06 + 0.88 * t, 0.66 - 0.72 * t * (1 - t));
      for (var i = 0; i < 16; i++) {
        pen.c.drawLine(punkt(i / 16), punkt((i + 1) / 16), _strich(i.isEven ? _rot : _beton, 0.04)..strokeCap = StrokeCap.butt);
      }
      const m = Offset(0.5, 0.36);
      pen.c.drawCircle(m.translate(0.015, -0.02), 0.19, Paint()..color = const Color(0x55000000));
      pen.c.drawCircle(m, 0.19, Paint()..color = _beton);
      pen.c.drawCircle(m, 0.165, Paint()..color = _rot);
      pen.c.drawRect(Rect.fromCenter(center: m, width: 0.22, height: 0.06), Paint()..color = _beton);
    });
  }

  /// Federndes Brett auf einem Gestell; es zeigt nach Süden übers Wasser.
  void _sprungbrett(IsoPen pen, double z) {
    const stahl = DingPainter._chrom;
    pen.worldBox(0.24, 0.12, 0.76, 0.96, 0, 0.08, shade(_beton, -0.12));
    void stab(double x, double y, double x2, double y2, double za, double zb) {
      pen.c.drawLine(pen.w(x, y, za).translate(0.8, 0), pen.w(x2, y2, zb).translate(0.8, 0), pen.stroke(shade(stahl, -0.5), 2.4));
      pen.c.drawLine(pen.w(x, y, za), pen.w(x2, y2, zb), pen.stroke(stahl, 2.2));
    }

    for (final x in const [0.32, 0.68]) {
      stab(x, 0.2, x, 0.2, 0.08, z);
      stab(x, 0.86, x, 0.86, 0.08, z);
      if (z > 0.8) stab(x, 0.2, x, 0.86, 0.2, z - 0.1);
    }
    // Aufstieg von hinten.
    final n = (z / 0.15).floor();
    for (var i = 1; i <= n; i++) {
      final t = i / (n + 1);
      pen.c.drawLine(pen.w(0.36, -0.12 + 0.3 * t, z * t), pen.w(0.64, -0.12 + 0.3 * t, z * t), pen.stroke(shade(stahl, -0.1), 1.3));
    }
    for (final x in const [0.36, 0.64]) {
      stab(x, -0.12, x, 0.18, 0, z);
    }
    // Rolle, auf der das Brett federt, dann das Brett selbst.
    pen.worldBox(0.3, 0.8, 0.7, 0.92, z - 0.07, z, const Color(0xFF454D55));
    final vorn = z > 0.8 ? 2.15 : 1.95;
    if (z > 0.8) _rohrgelaender(pen, const [Offset(0.31, 0.16), Offset(0.31, 1.0)], z + 0.05, h: 0.3);
    pen.worldBox(0.34, 0.12, 0.66, vorn, z, z + 0.05, _tuerkis, top: shade(_tuerkis, 0.24));
    pen.poly([pen.w(0.34, vorn - 0.14, z + 0.051), pen.w(0.66, vorn - 0.14, z + 0.051), pen.w(0.66, vorn, z + 0.051), pen.w(0.34, vorn, z + 0.051)], pen.fill(_beton));
    if (z > 0.8) _rohrgelaender(pen, const [Offset(0.69, 0.16), Offset(0.69, 1.0)], z + 0.05, h: 0.3);
  }

  /// Startblock: weißer Sockel, die Trittfläche fällt zum Wasser im Osten ab.
  void _startblock(IsoPen pen) {
    pen.worldBox(0.3, 0.24, 0.86, 0.76, 0, 0.3, _beton, drawTop: false);
    final a = pen.w(0.22, 0.2, 0.46), b = pen.w(0.94, 0.2, 0.34), c = pen.w(0.94, 0.8, 0.34), d = pen.w(0.22, 0.8, 0.46);
    pen.poly([d, c, c.translate(0, 3), d.translate(0, 3)], pen.fill(shade(_beton, -0.1)));
    pen.poly([c, b, b.translate(0, 3), c.translate(0, 3)], pen.fill(shade(_beton, -0.3)));
    pen.poly([pen.w(0.3, 0.76, 0.3), pen.w(0.86, 0.76, 0.3), pen.w(0.86, 0.76, 0.34), pen.w(0.3, 0.76, 0.44)], pen.fill(shade(_beton, -0.12)));
    pen.poly([a, b, c, d], Paint()..shader = Gradient.linear(a, c, [shade(_tuerkis, 0.3), _tuerkis]));
    for (final t in const [0.25, 0.5, 0.75]) {
      pen.c.drawLine(Offset.lerp(Offset.lerp(a, b, t)!, Offset.lerp(d, c, t)!, 0.12)!, Offset.lerp(Offset.lerp(a, b, t)!, Offset.lerp(d, c, t)!, 0.88)!, pen.stroke(withAlpha(DingPainter._white, 0.5), 1));
    }
    // Griff für den Rückenstart.
    final g = pen.stroke(DingPainter._chrom, 1.8);
    pen.c.drawPath(Path()..addPolygon([pen.w(0.87, 0.32, 0.2), pen.w(1.0, 0.32, 0.2), pen.w(1.0, 0.68, 0.2), pen.w(0.87, 0.68, 0.2)], false), g);
  }

  /// Trommel, auf der die Schwimmleinen mit ihren roten und weißen Kugeln liegen.
  void _leinenrolle(IsoPen pen) {
    void bock(double u) {
      final fuss = pen.stroke(const Color(0xFF59616A), 2.6);
      pen.c.drawLine(pen.p(u, 0.18, 0), pen.p(u, 0.5, 0.42), fuss);
      pen.c.drawLine(pen.p(u, 0.82, 0), pen.p(u, 0.5, 0.42), fuss);
    }

    bock(0.1);
    for (var i = 0; i < 9; i++) {
      final u = 0.16 + i * 0.085;
      pen.onSide(u, () {
        const m = Offset(0.5, 0.42);
        pen.c.drawCircle(m, 0.27, Paint()..color = shade(i % 3 == 1 ? _beton : _rot, -0.28));
      });
      for (var k = 0; k < 7; k++) {
        final a = 0.1 + k * 0.42;
        final o = pen.p(u + 0.04, 0.5 + math.cos(a) * 0.27, 0.42 + math.sin(a) * 0.27);
        final f = (i + k) % 3 == 0 ? _beton : _rot;
        pen.c.drawCircle(o, 2.5, pen.fill(shade(f, -0.18)));
        pen.c.drawCircle(o.translate(-0.5, -0.6), 1.6, pen.fill(shade(f, 0.2)));
      }
    }
    pen.onSide(0.92, () => pen.c.drawCircle(const Offset(0.5, 0.42), 0.29, Paint()..color = const Color(0xFF8A939A)));
    pen.onSide(0.925, () => pen.c.drawCircle(const Offset(0.5, 0.42), 0.06, Paint()..color = const Color(0xFF3B4249)));
    bock(0.94);
    pen.c.drawLine(pen.p(0.96, 0.5, 0.42), pen.p(0.96, 0.7, 0.56), pen.stroke(DingPainter._chrom, 1.8));
  }

  /// Achteckiger Schirm in zwei Farben mit gewelltem Saum.
  void _sonnenschirm(IsoPen pen, Color a, Color b) {
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.09, const Color(0xFF8D9296));
    pen.cylinder(0.5, 0.5, 0.028, 0.09, 1.72, const Color(0xFFE9DFC6));
    const n = 8, r = 0.92, saum = 1.36, spitze = 1.82;
    final oben = pen.w(0.5, 0.5, spitze);
    Offset rand(double i) {
      final w = i / n * 2 * math.pi + math.pi / 8;
      return pen.w(0.5 + math.cos(w) * r, 0.5 + math.sin(w) * r, saum);
    }

    // Unterseite, dann die Bahnen von hinten nach vorn.
    pen.poly([for (var i = 0; i < n; i++) rand(i.toDouble()).translate(0, 2)], pen.fill(shade(a, -0.55)));
    final folge = [for (var i = 0; i < n; i++) i]..sort((x, y) => rand(x + 0.5).dy.compareTo(rand(y + 0.5).dy));
    for (final i in folge) {
      final p = rand(i.toDouble()), q = rand(i + 1.0), mitte = Offset.lerp(p, q, 0.5)!;
      final hell = ((oben.dx - mitte.dx) / 40).clamp(-1.0, 1.0) * 0.16 + 0.04;
      final f = shade(i.isEven ? a : b, hell);
      final bahn = Path()
        ..moveTo(oben.dx, oben.dy)
        ..quadraticBezierTo((oben.dx + p.dx) / 2, (oben.dy + p.dy) / 2 - 3.5, p.dx, p.dy)
        ..quadraticBezierTo(p.dx * 0.75 + q.dx * 0.25, p.dy * 0.75 + q.dy * 0.25 + 6, mitte.dx, mitte.dy + 3)
        ..quadraticBezierTo(p.dx * 0.25 + q.dx * 0.75, p.dy * 0.25 + q.dy * 0.75 + 6, q.dx, q.dy)
        ..quadraticBezierTo((oben.dx + q.dx) / 2, (oben.dy + q.dy) / 2 - 3.5, oben.dx, oben.dy)
        ..close();
      pen.c.drawPath(bahn, Paint()..shader = Gradient.linear(oben, mitte, [shade(f, 0.14), shade(f, -0.1)]));
      pen.c.drawLine(oben, p, pen.stroke(withAlpha(shade(f, -0.5), 0.35), 0.7));
    }
    pen.c.drawCircle(oben.translate(0, -1.5), 2.4, pen.fill(shade(b, -0.1)));
  }

  /// Kleine blaue Rutsche; sie endet südlich im flachen Wasser.
  void _wasserrutsche(IsoPen pen) {
    const blau = Color(0xFF3F86C6);
    for (final x in const [0.22, 0.74]) {
      for (final y in const [0.06, 0.4]) {
        pen.c.drawLine(pen.w(x, y, 0), pen.w(x, y, 0.92), pen.stroke(shade(_gelb, y < 0.1 ? -0.3 : -0.08), 2.4));
      }
    }
    for (var z = 0.14; z < 0.9; z += 0.15) {
      pen.c.drawLine(pen.w(0.22, 0.06, z), pen.w(0.74, 0.06, z), pen.stroke(shade(_gelb, -0.2), 1.6));
    }
    pen.worldBox(0.18, 0.02, 0.78, 0.46, 0.88, 0.94, _gelb);
    // Rinne: erst steil, unten flach auslaufend.
    double hoehe(double t) => 0.06 + 0.86 * math.pow(1 - t, 1.7);
    List<Offset> kante(double x, double auf) => [for (var i = 0; i <= 12; i++) pen.w(x, 0.44 + 1.3 * i / 12, hoehe(i / 12) + auf)];
    final links = kante(0.26, 0), rechts = kante(0.7, 0), lo = kante(0.22, 0.13), ro = kante(0.74, 0.13);
    pen.poly([...lo, ...links.reversed], pen.fill(shade(blau, -0.12)));
    pen.poly([...links, ...rechts.reversed], Paint()..shader = Gradient.linear(links.first, rechts.last, [shade(blau, 0.3), shade(blau, 0.12)]));
    pen.c.drawPath(Path()..addPolygon(kante(0.44, 0.002), false), pen.stroke(withAlpha(DingPainter._white, 0.55), 2.2));
    pen.poly([...ro, ...rechts.reversed], pen.fill(shade(blau, -0.3)));
    for (final k in [lo, ro]) {
      pen.c.drawPath(Path()..addPolygon(k, false), pen.stroke(shade(blau, 0.35), 2));
    }
    _rohrgelaender(pen, const [Offset(0.18, 0.44), Offset(0.18, 0.04), Offset(0.78, 0.04), Offset(0.78, 0.44)], 0.94, h: 0.26, farbe: _gelb);
  }

  /// Pilz aus Beton, einen Schritt weit im Becken; vom Hut regnet es ringsum.
  void _wasserpilz(IsoPen pen, Rng rng) {
    const x = 0.5, y = 1.42, r = 0.86, z = 1.36;
    Rect hut(double r, double z) => Rect.fromCenter(center: pen.w(x, y, z), width: r * 2 * IsoPen.rx, height: r * 2 * IsoPen.ry);
    // Ringe, wo das Wasser aufkommt.
    pen.c.drawOval(hut(r * 1.02, 0), pen.stroke(withAlpha(DingPainter._white, 0.5), 2.2));
    pen.c.drawOval(hut(r * 1.16, 0), pen.stroke(withAlpha(DingPainter._white, 0.22), 1.2));
    void regen(bool vorn) {
      for (var i = 0; i < 26; i++) {
        final w = (vorn ? 0 : math.pi) + math.pi * (i + 0.5) / 26;
        final o = Offset(math.cos(w), math.sin(w)) * r * 0.985;
        // Im Kreis auf dem Boden gerechnet, damit der Vorhang am Hut hängt.
        final fuss = pen.w(x, y, 0) + Offset(o.dx * IsoPen.rx, o.dy * IsoPen.ry), kopf = fuss.translate(0, -z * Iso.unitZ);
        final von = rng.nextDouble() * 0.16, bis = 0.8 + rng.nextDouble() * 0.2;
        pen.c.drawLine(Offset.lerp(kopf, fuss, von)!, Offset.lerp(kopf, fuss, bis)!, pen.stroke(withAlpha(const Color(0xFFDDF4FA), vorn ? 0.5 : 0.26), vorn ? 1.5 : 1.1));
      }
    }

    regen(false);
    final fuss = pen.w(x, y, 0), hals = pen.w(x, y, z);
    pen.c.drawPath(
      Path()
        ..moveTo(fuss.dx - 11, fuss.dy)
        ..quadraticBezierTo(fuss.dx - 5, fuss.dy - 26, hals.dx - 9, hals.dy)
        ..lineTo(hals.dx + 9, hals.dy)
        ..quadraticBezierTo(fuss.dx + 5, fuss.dy - 26, fuss.dx + 11, fuss.dy)
        ..arcToPoint(Offset(fuss.dx - 11, fuss.dy), radius: const Radius.elliptical(11, 5.5))
        ..close(),
      Paint()..shader = Gradient.linear(fuss.translate(-11, 0), fuss.translate(11, 0), [shade(_beton, 0.05), shade(_beton, -0.34)]),
    );
    final unten = hut(r, z), kuppe = Path()
      ..moveTo(unten.left, unten.center.dy)
      ..cubicTo(unten.left + 2, unten.center.dy - 26, unten.right - 2, unten.center.dy - 26, unten.right, unten.center.dy)
      ..arcToPoint(Offset(unten.left, unten.center.dy), radius: Radius.elliptical(unten.width / 2, unten.height / 2))
      ..close();
    pen.c.drawPath(kuppe.shift(const Offset(0, 2.5)), pen.fill(shade(_beton, -0.42)));
    pen.c.drawPath(kuppe, Paint()..shader = Gradient.linear(unten.topLeft, unten.bottomRight, [shade(_rot, 0.24), _rot, shade(_rot, -0.3)], const [0, 0.5, 1]));
    for (final (dx, dy, g) in const [(-0.55, -0.1, 0.16), (-0.12, -0.62, 0.13), (0.1, 0.42, 0.2), (0.52, -0.24, 0.15), (-0.32, 0.5, 0.11), (0.7, 0.24, 0.09)]) {
      final o = hals + Offset(dx * unten.width / 2, dy * unten.height / 2 - 8);
      pen.c.drawOval(Rect.fromCenter(center: o, width: g * unten.width, height: g * unten.width * 0.56), pen.fill(_beton));
    }
    regen(true);
  }

  /// Hochstuhl der Aufsicht: vier schräge Beine, Leiter vorn, kleines Dach.
  void _hochstuhl(IsoPen pen) {
    const holz = Color(0xFFF2EEE2), sitz = 0.98;
    void bein(double u, double v, double u2, double v2) {
      pen.c.drawLine(pen.p(u, v, 0).translate(0.8, 0), pen.p(u2, v2, sitz).translate(0.8, 0), pen.stroke(shade(holz, -0.5), 3));
      pen.c.drawLine(pen.p(u, v, 0), pen.p(u2, v2, sitz), pen.stroke(holz, 2.8));
    }

    bein(0.1, 0.1, 0.24, 0.24);
    bein(0.9, 0.1, 0.76, 0.24);
    for (final z in const [0.3, 0.66]) {
      pen.c.drawLine(pen.p(0.1 + z * 0.14, 0.1 + z * 0.14, z), pen.p(0.9 - z * 0.14, 0.1 + z * 0.14, z), pen.stroke(shade(holz, -0.2), 1.8));
    }
    // Dachstangen hinten, Lehne, Sitz.
    for (final u in const [0.24, 0.76]) {
      pen.c.drawLine(pen.p(u, 0.24, sitz), pen.p(u, 0.24, 1.86), pen.stroke(holz, 2));
    }
    pen.box(0.2, 0.2, 0.8, 0.27, sitz, sitz + 0.44, _rot);
    pen.box(0.18, 0.2, 0.82, 0.8, sitz, sitz + 0.07, holz);
    bein(0.1, 0.9, 0.24, 0.76);
    bein(0.9, 0.9, 0.76, 0.76);
    for (var i = 1; i < 6; i++) {
      final t = i / 6, d = 0.14 * t;
      pen.c.drawLine(pen.p(0.1 + d, 0.9 - d, sitz * t), pen.p(0.9 - d, 0.9 - d, sitz * t), pen.stroke(shade(holz, -0.06), 2));
    }
    for (final u in const [0.18, 0.74]) {
      pen.box(u, 0.24, u + 0.08, 0.78, sitz + 0.22, sitz + 0.26, holz);
    }
    final a = pen.p(0.06, 0.08, 1.8), b = pen.p(0.94, 0.08, 1.8), c = pen.p(0.94, 0.94, 1.7), d = pen.p(0.06, 0.94, 1.7);
    for (var i = 0; i < 6; i++) {
      final f = i.isEven ? _tuerkis : _beton;
      final h0 = Offset.lerp(a, b, i / 6)!, h1 = Offset.lerp(a, b, (i + 1) / 6)!, v0 = Offset.lerp(d, c, i / 6)!, v1 = Offset.lerp(d, c, (i + 1) / 6)!;
      pen.poly([h0, h1, v1, v0], pen.fill(shade(f, 0.06)));
      pen.c.drawPath(Path()..moveTo(v0.dx, v0.dy)..lineTo(v1.dx, v1.dy)..quadraticBezierTo((v0.dx + v1.dx) / 2, (v0.dy + v1.dy) / 2 + 9, v0.dx, v0.dy)..close(), pen.fill(shade(f, -0.16)));
    }
  }

  /// Umkleidekabine mit gestreifter Tür, oben und unten offen.
  void _badekabine(IsoPen pen, Color farbe) {
    const wand = Color(0xFFF0EBDD);
    pen.box(0.0, 0.08, 1.0, 0.72, 0, 1.52, wand);
    pen.box(-0.02, 0.06, 1.02, 0.78, 1.52, 1.6, shade(farbe, -0.1), top: shade(farbe, 0.2));
    pen.onFront(0.72, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.12, 0.04, 0.88, 1.44), Paint()..color = const Color(0xFF2B2622));
      const tuer = Rect.fromLTRB(0.13, 0.22, 0.87, 1.34);
      c.drawRect(tuer, Paint()..color = shade(wand, 0.1));
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTRB(0.13 + i * 0.196, 0.22, 0.13 + i * 0.196 + 0.098, 1.34), Paint()..color = farbe);
      }
      c.drawRect(tuer, _strich(shade(farbe, -0.45), 0.02));
      // Drei Luftschlitze und ein Riegel aus Messing.
      for (final z in const [1.12, 1.19, 1.26]) {
        c.drawLine(Offset(0.34, z), Offset(0.66, z), _strich(const Color(0xAA2B2622), 0.022));
      }
      c.drawCircle(const Offset(0.77, 0.78), 0.035, Paint()..color = DingPainter._brass);
    });
  }

  /// Drehkreuz mit drei Armen, längst rostig.
  void _drehkreuz(IsoPen pen) {
    const rost = Color(0xFFA2542E), eisen = Color(0xFF5E6468);
    pen.box(0.08, 0.3, 0.3, 0.7, 0, 0.7, eisen);
    pen.box(0.05, 0.27, 0.33, 0.73, 0.7, 0.76, rost);
    pen.onSide(0.3, () {
      pen.c.drawCircle(const Offset(0.5, 0.5), 0.1, Paint()..color = shade(rost, -0.25));
    });
    final m = pen.p(0.32, 0.5, 0.5);
    for (final (u, v, z) in const [(0.94, 0.5, 0.56), (0.62, 0.18, 0.16), (0.62, 0.86, 0.16)]) {
      pen.c.drawLine(m.translate(0.8, 0.8), pen.p(u, v, z).translate(0.8, 0.8), pen.stroke(shade(rost, -0.5), 3.4));
      pen.c.drawLine(m, pen.p(u, v, z), pen.stroke(rost, 3.2));
      pen.c.drawLine(m.translate(-0.4, -0.8), pen.p(u, v, z).translate(-0.4, -0.8), pen.stroke(withAlpha(shade(rost, 0.45), 0.6), 0.9));
    }
    pen.c.drawCircle(m, 3.6, pen.fill(shade(rost, 0.1)));
  }

  /// Tafel mit einschiebbaren Leisten. Die Zeilen sind nur Striche.
  void _preistafel(IsoPen pen, Rng rng) {
    for (final u in const [0.12, 0.82]) {
      pen.box(u, 0.3, u + 0.07, 0.4, 0, 1.4, pal.darkWood);
    }
    pen.box(0.04, 0.32, 0.96, 0.42, 0.42, 1.36, const Color(0xFF3E5E52));
    pen.onFront(0.42, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.04, 0.42, 0.96, 1.36), _strich(pal.wood, 0.05));
      for (var i = 0; i < 5; i++) {
        final z = 1.2 - i * 0.16;
        c.drawRect(Rect.fromLTRB(0.12, z - 0.05, 0.88, z + 0.05), Paint()..color = shade(const Color(0xFFE8DFC6), i.isOdd ? -0.08 : 0));
        c.drawLine(Offset(0.17, z), Offset(0.42 + rng.nextDouble() * 0.14, z), _strich(const Color(0xFF4A4038), 0.026));
        c.drawLine(Offset(0.7, z), Offset(0.82, z), _strich(const Color(0xFF9A3B2E), 0.026));
      }
    });
  }

  /// Uhr am Beckenrand: rundes Blatt auf einem Mast, vier farbige Zeiger.
  void _grosseUhr(IsoPen pen) {
    pen.box(0.3, 0.3, 0.7, 0.7, 0, 0.1, shade(_beton, -0.18));
    pen.box(0.45, 0.4, 0.55, 0.5, 0.1, 1.0, const Color(0xFF6C767D));
    for (final (v, f) in const [(0.44, Color(0xFF3B4249)), (0.56, Color(0xFFDADFE2))]) {
      pen.onFront(v, () => pen.c.drawCircle(const Offset(0.5, 1.3), 0.45, Paint()..color = f));
    }
    pen.onFront(0.565, () {
      final c = pen.c;
      const m = Offset(0.5, 1.3);
      c.drawCircle(m, 0.4, Paint()..color = const Color(0xFFFBF8EE));
      for (var i = 0; i < 12; i++) {
        final r = Offset(math.sin(i * math.pi / 6), math.cos(i * math.pi / 6));
        c.drawLine(m + r * (i % 3 == 0 ? 0.29 : 0.33), m + r * 0.37, _strich(const Color(0xFF2B3036), i % 3 == 0 ? 0.035 : 0.02));
      }
      for (final (i, f) in const [_rot, Color(0xFF2B6FB0), _gelb, Color(0xFF3C9A5F)].indexed) {
        final a = 0.5 + i * math.pi / 2;
        c.drawLine(m, m + Offset(math.sin(a), math.cos(a)) * 0.3, _strich(f, 0.034));
      }
      c.drawCircle(m, 0.045, Paint()..color = const Color(0xFF2B3036));
    });
  }

  /// Henkelkorb auf einer karierten Decke, unter dem Tuch liegen die Brote.
  void _picknickkorb(IsoPen pen) {
    const weide = Color(0xFFB98544), tuch = Color(0xFFF4EFE2);
    pen.poly([pen.w(-0.12, 0.06, 0.012), pen.w(0.98, -0.08, 0.012), pen.w(1.12, 0.98, 0.012), pen.w(0.02, 1.1, 0.012)], pen.fill(tuch));
    for (var i = 0; i < 7; i++) {
      final t = (i + 0.5) / 7;
      final quer = [Offset.lerp(pen.w(-0.12, 0.06, 0.013), pen.w(0.02, 1.1, 0.013), t)!, Offset.lerp(pen.w(0.98, -0.08, 0.013), pen.w(1.12, 0.98, 0.013), t)!];
      final laengs = [Offset.lerp(pen.w(-0.12, 0.06, 0.013), pen.w(0.98, -0.08, 0.013), t)!, Offset.lerp(pen.w(0.02, 1.1, 0.013), pen.w(1.12, 0.98, 0.013), t)!];
      for (final l in [quer, laengs]) {
        pen.c.drawLine(l[0], l[1], pen.stroke(withAlpha(_rot, 0.42), 2.6)..strokeCap = StrokeCap.butt);
      }
    }
    pen.box(0.2, 0.28, 0.82, 0.74, 0.02, 0.34, weide, drawTop: false);
    pen.onFront(0.74, () {
      for (var i = 0; i < 4; i++) {
        pen.c.drawLine(Offset(0.2, 0.08 + i * 0.075), Offset(0.82, 0.08 + i * 0.075), _strich(withAlpha(shade(weide, -0.5), 0.6), 0.014));
      }
      for (var i = 1; i < 9; i++) {
        pen.c.drawLine(Offset(0.2 + i * 0.069, 0.03), Offset(0.2 + i * 0.069, 0.33), _strich(withAlpha(shade(weide, 0.4), 0.45), 0.012));
      }
    });
    pen.box(0.17, 0.25, 0.85, 0.77, 0.34, 0.38, shade(weide, -0.12), top: const Color(0xFF4A3420));
    for (final (u, v) in const [(0.34, 0.42), (0.52, 0.5), (0.68, 0.42)]) {
      pen.sphere(u, v, 0.4, 0.11, const Color(0xFFD49A55), squash: 0.6);
    }
    pen.poly([pen.p(0.42, 0.3, 0.44), pen.p(0.82, 0.3, 0.44), pen.p(0.86, 0.78, 0.38), pen.p(0.86, 0.8, 0.2), pen.p(0.62, 0.8, 0.26), pen.p(0.5, 0.78, 0.38)], pen.fill(shade(_tuerkis, 0.25)));
    final a = pen.p(0.18, 0.51, 0.36), b = pen.p(0.84, 0.51, 0.36), k = pen.p(0.51, 0.51, 1.0);
    for (final (w, f) in [(3.4, shade(weide, -0.45)), (2.2, shade(weide, 0.1))]) {
      pen.c.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(k.dx, k.dy, b.dx, b.dy), pen.stroke(f, w));
    }
  }
}
