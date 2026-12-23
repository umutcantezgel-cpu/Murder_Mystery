part of 'ding_painter.dart';

/// Schränke, denen man ansieht, was sie hüten: Schlüssel, Werkzeug, Noten und
/// das, was Fremde in Schließfächer legen.
extension _Schraenke on DingPainter {
  bool schrank(IsoPen pen, PropDef p, Color? farbe, Rng rng) {
    switch (p.gestalt) {
      case 'schluesselbrett':
        _schluesselbrett(pen, rng);
      case 'werkzeugschrank':
        _werkzeugschrank(pen, farbe ?? const Color(0xFF5E7A6E));
      case 'notenschrank':
        _notenschrank(pen, rng);
      case 'schliessfaecher':
        _schliessfaecher(pen, farbe ?? const Color(0xFF6E8794), rng);
      default:
        return false;
    }
    return true;
  }

  /// Kommode, darüber ein offener Kasten mit Haken und Schlüsseln. An manchen
  /// hängt ein farbiges Schild, und ein Haken ist immer leer.
  void _schluesselbrett(IsoPen pen, Rng rng) {
    final holz = mix(pal.darkWood, const Color(0xFF6B4226), 0.45);
    pen.box(0.12, 0.08, 0.88, 0.42, 0, 0.44, shade(holz, 0.06));
    pen.onFront(0.42, () {
      final c = pen.c;
      for (final (u0, u1) in const [(0.16, 0.49), (0.51, 0.84)]) {
        c.drawRect(Rect.fromLTRB(u0, 0.08, u1, 0.39), Paint()..color = shade(holz, 0.14));
        c.drawRect(Rect.fromLTRB(u0, 0.08, u1, 0.39), _strich(shade(holz, -0.45), 0.012));
      }
      for (final u in const [0.46, 0.54]) {
        c.drawCircle(Offset(u, 0.24), 0.016, Paint()..color = DingPainter._brass);
      }
    });
    pen.box(0.09, 0.06, 0.91, 0.45, 0.44, 0.48, shade(holz, 0.2), edge: withAlpha(shade(holz, 0.5), 0.5));
    // Kasten
    pen.box(0.08, 0.05, 0.92, 0.16, 0.6, 1.4, holz);
    pen.onFront(0.16, () {
      final c = pen.c;
      const feld = Rect.fromLTRB(0.13, 0.65, 0.87, 1.35);
      c.drawRect(feld, Paint()..shader = Gradient.linear(const Offset(0, 1.35), const Offset(0, 0.65), const [Color(0xFF23402F), Color(0xFF356048)]));
      c.drawRect(const Rect.fromLTRB(0.13, 1.28, 0.87, 1.35), Paint()..color = const Color(0x55000000));
      const schilder = [Color(0xFFD9534A), Color(0xFFE4B23C), Color(0xFF4F86B8), Color(0xFFEFE6D2)];
      final leer = 5 + rng.nextInt(6);
      for (var i = 0; i < 15; i++) {
        final u = 0.2 + (i % 5) * 0.15, z = 1.29 - (i ~/ 5) * 0.225;
        c.drawCircle(Offset(u, z), 0.014, Paint()..color = DingPainter._brass);
        if (i == leer) continue;
        final m = rng.chance(0.6) ? DingPainter._brass : DingPainter._chrom, neig = (rng.nextDouble() - 0.5) * 0.24, g = 0.85 + rng.nextDouble() * 0.3;
        c.save();
        c.translate(u, z);
        c.rotate(neig);
        final schatten = _strich(const Color(0x55000000), 0.02), stift = _strich(m, 0.018);
        for (final (dx, st) in [(0.012, schatten), (0.0, stift)]) {
          c.drawCircle(Offset(dx, -0.035 * g), 0.026 * g, st);
          c.drawLine(Offset(dx, -0.06 * g), Offset(dx, -0.155 * g), st);
          c.drawLine(Offset(dx, -0.15 * g), Offset(dx + 0.03, -0.15 * g), st);
          c.drawLine(Offset(dx, -0.12 * g), Offset(dx + 0.022, -0.12 * g), st);
        }
        if (i % 3 == 1) {
          final f = schilder[rng.nextInt(schilder.length)];
          c.drawRRect(_rund(-0.066, -0.13, -0.022, -0.05, 0.012), Paint()..color = f);
          c.drawCircle(const Offset(-0.044, -0.063), 0.006, Paint()..color = shade(f, -0.6));
        }
        c.restore();
      }
      c.drawRect(feld, _strich(shade(holz, 0.25), 0.02));
    });
    pen.box(0.05, 0.04, 0.95, 0.19, 1.4, 1.45, shade(holz, 0.16), edge: withAlpha(shade(holz, 0.5), 0.5));
  }

  /// Blechschrank mit offenen Türen: Jedes Werkzeug hängt vor seinem Umriss.
  void _werkzeugschrank(IsoPen pen, Color f) {
    const h = 1.5, eisen = Color(0xFFB4BCC2), griff = Color(0xFFB9552F), holz = Color(0xFFB98A52);
    pen.box(0.1, 0.06, 0.9, 0.5, 0, h, f, edge: withAlpha(DingPainter._white, 0.3));
    pen.onFront(0.5, () {
      final c = pen.c;
      // Lochwand
      const wand = Rect.fromLTRB(0.15, 0.56, 0.85, 1.44);
      c.drawRect(wand, Paint()..color = const Color(0xFFD9CDB2));
      for (var z = 0.62; z < 1.42; z += 0.07) {
        for (var u = 0.2; u < 0.84; u += 0.07) {
          c.drawCircle(Offset(u, z), 0.006, Paint()..color = const Color(0x55483A22));
        }
      }
      c.drawRect(const Rect.fromLTRB(0.15, 1.36, 0.85, 1.44), Paint()..color = const Color(0x44000000));
      void haenge(void Function(Paint a, Paint b) teil) {
        c.save();
        c.translate(0.012, -0.014);
        final s = Paint()..color = const Color(0x44000000);
        teil(s, s);
        c.restore();
        teil(Paint()..color = eisen, Paint()..color = griff);
      }

      // Säge
      haenge((a, b) {
        c.drawPath(Path()..addPolygon(const [Offset(0.2, 1.3), Offset(0.5, 1.34), Offset(0.5, 1.2), Offset(0.2, 1.26)], true), a);
        c.drawRRect(_rund(0.49, 1.17, 0.6, 1.37, 0.04), b);
      });
      c.drawRRect(_rund(0.525, 1.22, 0.567, 1.32, 0.02), Paint()..color = const Color(0xFFD9CDB2));
      // Hammer
      haenge((a, b) {
        c.drawRect(const Rect.fromLTRB(0.695, 0.86, 0.73, 1.3), b);
        c.drawRRect(_rund(0.635, 1.25, 0.8, 1.33, 0.02), a);
      });
      // Zange
      haenge((a, b) {
        for (final s in const [-1.0, 1.0]) {
          c.drawPath(Path()..moveTo(0.27, 1.02)..quadraticBezierTo(0.27 + s * 0.07, 0.9, 0.27 + s * 0.035, 0.74), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.03..strokeCap = StrokeCap.round..color = b.color);
          c.drawPath(Path()..addPolygon([const Offset(0.27, 1.0), Offset(0.27 + s * 0.035, 1.05), Offset(0.27 + s * 0.008, 1.13)], true), a);
        }
      });
      // Schraubenschlüssel in drei Größen
      for (final (i, l) in const [0.3, 0.25, 0.2].indexed) {
        final u = 0.41 + i * 0.085;
        haenge((a, _) {
          c.drawRect(Rect.fromLTRB(u - 0.013, 1.1 - l, u + 0.013, 1.08), a);
          c.drawCircle(Offset(u, 1.09), 0.03, a);
          c.drawCircle(Offset(u, 1.1 - l), 0.026, a);
        });
        c.drawRect(Rect.fromLTRB(u - 0.012, 1.095, u + 0.012, 1.125), Paint()..color = const Color(0xFFD9CDB2));
      }
      // Kästchen mit Schrauben auf dem Brett
      c.drawRect(const Rect.fromLTRB(0.13, 0.54, 0.87, 0.58), Paint()..color = shade(f, 0.2));
      for (final (i, g) in const [Color(0xFFC94F3D), Color(0xFF4F86B8), Color(0xFFE0B13C)].indexed) {
        final u = 0.18 + i * 0.13;
        c.drawRRect(_rund(u, 0.58, u + 0.115, 0.67, 0.01), Paint()..color = g);
        c.drawRect(Rect.fromLTRB(u + 0.01, 0.65, u + 0.105, 0.675), Paint()..color = eisen);
      }
      // Rolle Draht
      c.drawCircle(const Offset(0.72, 0.665), 0.075, _strich(const Color(0xFFB87840), 0.045));
      // Zwei Schubladen
      for (final z in const [0.06, 0.29]) {
        c.drawRect(Rect.fromLTRB(0.15, z, 0.85, z + 0.21), Paint()..shader = Gradient.linear(Offset(0, z + 0.21), Offset(0, z), [shade(f, 0.2), shade(f, -0.1)]));
        c.drawRect(Rect.fromLTRB(0.15, z, 0.85, z + 0.21), _strich(shade(f, -0.5), 0.012));
        c.drawRRect(_rund(0.4, z + 0.12, 0.6, z + 0.15, 0.012), Paint()..color = DingPainter._chrom);
      }
    });
    // Offene Flügel, einer mit einem Zollstock
    for (final links in const [true, false]) {
      final u = links ? 0.1 : 0.9, aus = links ? -0.04 : 1.04;
      final tuer = [pen.p(u, 0.5, 0.52), pen.p(aus, 0.8, 0.52), pen.p(aus, 0.8, h - 0.02), pen.p(u, 0.5, h - 0.02)];
      pen.poly(tuer, pen.fill(shade(f, links ? 0.12 : -0.18)));
      pen.poly(tuer, pen.stroke(shade(f, -0.5), 0.7));
      final m = links ? 0.45 : 0.5;
      Offset auf(double t, double z) => pen.p(u + (aus - u) * t, 0.5 + 0.3 * t, z);
      pen.c.drawLine(auf(m, 0.8), auf(m, 1.25), pen.stroke(links ? holz : eisen, 2));
    }
    // Lackdosen obenauf
    pen.cylinder(0.3, 0.28, 0.09, h, h + 0.14, const Color(0xFFCFD5D8), top: const Color(0xFF9FB46A));
    pen.cylinder(0.52, 0.24, 0.08, h, h + 0.12, const Color(0xFFCFD5D8), top: const Color(0xFFC9653F));
  }

  /// Zwölf flache Laden für Notenblätter; obenauf Metronom und ein offenes Heft.
  void _notenschrank(IsoPen pen, Rng rng) {
    final holz = mix(pal.wood, const Color(0xFF7A3E22), 0.45);
    const h = 1.12;
    pen.box(0.1, 0.08, 0.9, 0.52, 0, 0.06, shade(holz, -0.5));
    pen.box(0.08, 0.06, 0.92, 0.56, 0.06, h, holz);
    pen.onFront(0.56, () {
      final c = pen.c;
      final weit = rng.nextInt(12);
      for (var i = 0; i < 12; i++) {
        final u = i.isEven ? 0.13 : 0.515, z = 0.12 + (i ~/ 2) * 0.158;
        final lade = Rect.fromLTRB(u, z, u + 0.355, z + 0.135);
        if (i == weit) {
          // Aus einer Lade schauen Blätter heraus.
          c.drawRect(lade, Paint()..color = shade(holz, -0.6));
          for (var k = 0; k < 3; k++) {
            c.drawRect(Rect.fromLTRB(u + 0.03 + k * 0.012, z + 0.06, u + 0.31 - k * 0.02, z + 0.105 + k * 0.012), Paint()..color = shade(DingPainter._papier, -0.12 + k * 0.06));
          }
          c.drawRect(Rect.fromLTRB(u - 0.012, z - 0.02, u + 0.367, z + 0.075), Paint()..color = shade(holz, 0.24));
          c.drawCircle(Offset(u + 0.178, z + 0.03), 0.014, Paint()..color = DingPainter._brass);
          continue;
        }
        c.drawRect(lade, Paint()..shader = Gradient.linear(lade.bottomLeft, lade.topLeft, [shade(holz, 0.2), shade(holz, 0.02)]));
        c.drawRect(lade, _strich(shade(holz, -0.5), 0.01));
        // Messingrahmen mit leerem Schildchen
        c.drawRect(Rect.fromLTRB(u + 0.12, z + 0.055, u + 0.235, z + 0.1), Paint()..color = DingPainter._papier);
        c.drawRect(Rect.fromLTRB(u + 0.12, z + 0.055, u + 0.235, z + 0.1), _strich(DingPainter._brass, 0.01));
        c.drawCircle(Offset(u + 0.178, z + 0.03), 0.013, Paint()..color = DingPainter._brass);
      }
    });
    pen.box(0.05, 0.04, 0.95, 0.6, h, h + 0.05, shade(holz, 0.16), edge: withAlpha(shade(holz, 0.5), 0.5));
    const o = h + 0.051;
    // Aufgeschlagenes Heft mit Notenlinien
    for (final s in const [0.0, 0.17]) {
      pen.topRect(0.5 + s, 0.16, 0.665 + s, 0.46, o, pen.fill(s == 0 ? DingPainter._papier : shade(DingPainter._papier, 0.25)));
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 4; k++) {
          final v = 0.2 + r * 0.09 + k * 0.012;
          pen.c.drawLine(pen.p(0.515 + s, v, o), pen.p(0.65 + s, v, o), pen.stroke(const Color(0x774A4038), 0.35));
        }
        for (var k = 0; k < 4; k++) {
          pen.c.drawCircle(pen.p(0.53 + s + k * 0.034, 0.2 + r * 0.09 + rng.nextInt(4) * 0.011, o), 0.5, pen.fill(const Color(0xFF2A2420)));
        }
      }
    }
    // Metronom
    final fuss = pen.p(0.27, 0.3, o), spitze = pen.p(0.27, 0.3, o + 0.34);
    final koerper = Path()
      ..moveTo(fuss.dx - 6.2, fuss.dy + 1.4)
      ..lineTo(fuss.dx + 6.2, fuss.dy + 1.4)
      ..lineTo(spitze.dx + 2.2, spitze.dy)
      ..lineTo(spitze.dx - 2.2, spitze.dy)
      ..close();
    const mahagoni = Color(0xFF7A3524);
    pen.c.drawPath(koerper, Paint()..shader = Gradient.linear(fuss.translate(-6, 0), fuss.translate(6, 0), [shade(mahagoni, 0.3), shade(mahagoni, -0.35)]));
    pen.c.drawPath(koerper, pen.stroke(shade(mahagoni, -0.6), 0.5));
    pen.c.drawLine(fuss.translate(0, -2.5), spitze.translate(3.4, 2.4), pen.stroke(DingPainter._chrom, 0.9));
    final gewicht = Offset.lerp(fuss, spitze.translate(3.4, 2.4), 0.62)!;
    pen.c.drawRect(Rect.fromCenter(center: gewicht, width: 3, height: 2.4), pen.fill(DingPainter._brass));
  }

  /// Zwölf Fächer aus Blech, eines steht offen.
  void _schliessfaecher(IsoPen pen, Color f, Rng rng) {
    const h = 1.56;
    pen.box(0.04, 0.06, 0.96, 0.6, 0, 0.07, shade(f, -0.55));
    pen.box(0.05, 0.06, 0.95, 0.58, 0.07, h, f, edge: withAlpha(DingPainter._white, 0.35));
    final offen = 3 + rng.nextInt(6);
    pen.onFront(0.58, () {
      final c = pen.c;
      for (var i = 0; i < 12; i++) {
        final u = 0.08 + (i % 3) * 0.283, z = 0.11 + (i ~/ 3) * 0.36;
        final tuer = Rect.fromLTRB(u, z, u + 0.27, z + 0.34);
        if (i == offen) {
          c.drawRect(tuer, Paint()..color = shade(f, -0.7));
          // Ein gefalteter Schal und ein Paar Handschuhe warten auf jemanden.
          c.drawRRect(_rund(u + 0.03, z + 0.015, u + 0.2, z + 0.07, 0.02), Paint()..color = const Color(0xFFB5503F));
          c.drawRRect(_rund(u + 0.05, z + 0.07, u + 0.18, z + 0.11, 0.02), Paint()..color = const Color(0xFFD9B36A));
          c.drawRect(Rect.fromLTRB(u, z + 0.27, u + 0.27, z + 0.34), Paint()..color = const Color(0x66000000));
          continue;
        }
        c.drawRect(tuer, Paint()..shader = Gradient.linear(tuer.bottomLeft, tuer.topRight, [shade(f, 0.22), shade(f, -0.1)]));
        c.drawRect(tuer, _strich(shade(f, -0.5), 0.012));
        for (var k = 0; k < 3; k++) {
          c.drawLine(Offset(u + 0.06, z + 0.235 + k * 0.028), Offset(u + 0.21, z + 0.235 + k * 0.028), _strich(shade(f, -0.45), 0.01));
        }
        // Schildchen in wechselnden Farben statt Nummern
        c.drawCircle(Offset(u + 0.05, z + 0.16), 0.018, Paint()..color = const [Color(0xFFE4B23C), Color(0xFFD9534A), Color(0xFFEFE6D2), Color(0xFF5FA37A)][i % 4]);
        c.drawCircle(Offset(u + 0.225, z + 0.14), 0.024, Paint()..color = DingPainter._chrom);
        c.drawLine(Offset(u + 0.225, z + 0.128), Offset(u + 0.225, z + 0.152), _strich(DingPainter._dunkel, 0.008));
      }
    });
    // Die offene Tür steht in den Raum.
    final u = 0.08 + (offen % 3) * 0.283, z = 0.11 + (offen ~/ 3) * 0.36;
    final blatt = [pen.p(u, 0.58, z), pen.p(u - 0.05, 0.8, z), pen.p(u - 0.05, 0.8, z + 0.34), pen.p(u, 0.58, z + 0.34)];
    pen.poly(blatt, pen.fill(shade(f, 0.1)));
    pen.poly(blatt, pen.stroke(shade(f, -0.5), 0.6));
  }
}
