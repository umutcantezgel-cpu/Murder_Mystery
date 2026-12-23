part of 'ding_painter.dart';

/// Einrichtung der alten Detektei: der versiegelte Schrank, die Büste mit dem
/// Hut, Tonbandgerät, Radio, Seekiste, Kachelofen und was sonst dazugehört.
extension _Detektei on DingPainter {
  bool detektei(IsoPen pen, PropDef p, Color? farbe, Rng rng, {bool offen = false}) {
    switch (p.gestalt) {
      case 'siegelschrank':
        _siegelschrank(pen, offen: offen);
      case 'valeschrank':
        _valeschrank(pen, offen: offen);
      case 'bueste':
        _bueste(pen);
      case 'bueste_schal':
        _bueste(pen, schal: true);
      case 'bueste_nasenlos':
        _bueste(pen, schal: true, nase: false);
      case 'tonbandtisch':
        _schreibtisch(pen);
        _spulengeraet(pen);
      case 'radiokommode':
        _radiokommode(pen);
      case 'seekiste':
        _seekiste(pen, offen: offen);
      case 'kachelofen':
        _kachelofen(pen, farbe ?? const Color(0xFF2F6A58), rng);
      case 'heizkessel':
        _heizkessel(pen);
      case 'fahrstuhl':
        _fahrstuhl(pen);
      case 'telefontisch':
        _schreibtisch(pen);
        _telefonUndGlocke(pen);
      case 'umzugskisten':
        _umzugskisten(pen, rng);
      case 'tassenbord':
        _tassenbord(pen);
      case 'zettelkuehlschrank':
        _zettelkuehlschrank(pen, rng);
      default:
        return false;
    }
    return true;
  }

  /// Schwarzbrauner Schrank mit Eisenbändern. Geschlossen hängen Kette und
  /// Schloss davor, ein Papierstreifen mit Siegel klebt über dem Spalt.
  void _siegelschrank(IsoPen pen, {required bool offen}) {
    const holz = Color(0xFF3E2A20), eisen = Color(0xFF3C3E43);
    pen.box(0.02, 0.1, 0.98, 0.7, 0, 0.12, shade(holz, -0.25));
    pen.box(0.05, 0.13, 0.95, 0.66, 0.12, 1.6, holz, edge: withAlpha(shade(holz, 0.5), 0.4));
    pen.onFront(0.66, () {
      final c = pen.c;
      for (final (l, r) in const [(0.09, 0.495), (0.505, 0.91)]) {
        c.drawRect(Rect.fromLTRB(l, 0.17, r, 1.55), Paint()..shader = Gradient.linear(Offset(l, 1.55), Offset(r, 0.17), [shade(holz, 0.2), shade(holz, -0.1)]));
        for (final (z0, z1) in const [(0.24, 0.78), (0.9, 1.47)]) {
          final feld = Rect.fromLTRB(l + 0.06, z0, r - 0.06, z1);
          c
            ..drawRect(feld, Paint()..color = shade(holz, -0.28))
            ..drawRect(feld.deflate(0.035), Paint()..color = shade(holz, 0.08))
            ..drawRect(feld, _strich(shade(holz, 0.42), 0.01));
        }
      }
      c.drawLine(const Offset(0.5, 0.17), const Offset(0.5, 1.55), _strich(DingPainter._dunkel, 0.018));
      // Bänder mit Nieten.
      for (final z in const [0.32, 1.38]) {
        for (final (l, r) in const [(0.06, 0.42), (0.58, 0.94)]) {
          c.drawRect(Rect.fromLTRB(l, z - 0.035, r, z + 0.035), Paint()..color = eisen);
          c.drawLine(Offset(l, z + 0.03), Offset(r, z + 0.03), _strich(withAlpha(DingPainter._white, 0.28), 0.01));
          for (var i = 0; i < 4; i++) {
            c.drawCircle(Offset(l + (r - l) * (i + 0.5) / 4, z), 0.014, Paint()..color = DingPainter._stahl);
          }
        }
      }
      for (final u in const [0.45, 0.55]) {
        c.drawCircle(Offset(u, 0.86), 0.034, _strich(DingPainter._brass, 0.016));
      }
      if (offen) return;
      // Kette und Vorhängeschloss.
      for (var i = 0; i < 9; i++) {
        final t = i / 8, o = Offset(0.28 + 0.44 * t, 0.86 - math.sin(t * math.pi) * 0.09);
        c.drawOval(Rect.fromCenter(center: o, width: i.isEven ? 0.062 : 0.032, height: 0.036), _strich(DingPainter._chrom, 0.012));
      }
      c
        ..drawArc(Rect.fromCenter(center: const Offset(0.5, 0.735), width: 0.085, height: 0.11), 0, math.pi, false, _strich(DingPainter._chrom, 0.018))
        ..drawRRect(_rund(0.435, 0.6, 0.565, 0.73, 0.02), Paint()..color = DingPainter._brass)
        ..drawRRect(_rund(0.435, 0.6, 0.565, 0.73, 0.02), _strich(shade(DingPainter._brass, -0.45), 0.01))
        ..drawCircle(const Offset(0.5, 0.675), 0.017, Paint()..color = DingPainter._dunkel)
        ..drawRect(const Rect.fromLTRB(0.492, 0.63, 0.508, 0.675), Paint()..color = DingPainter._dunkel);
      // Papiersiegel über dem Spalt.
      c.save();
      c.translate(0.5, 1.14);
      c.rotate(-0.06);
      c
        ..drawRect(const Rect.fromLTRB(-0.21, -0.045, 0.21, 0.045), Paint()..color = DingPainter._papier)
        ..drawLine(const Offset(-0.17, 0.018), const Offset(-0.07, 0.018), _strich(const Color(0xFF8A7F6A), 0.007))
        ..drawLine(const Offset(-0.17, -0.012), const Offset(-0.09, -0.012), _strich(const Color(0xFF8A7F6A), 0.007))
        ..drawLine(const Offset(0.08, 0.018), const Offset(0.17, 0.018), _strich(const Color(0xFF8A7F6A), 0.007))
        ..drawCircle(Offset.zero, 0.048, Paint()..color = const Color(0xFF2F5D7E))
        ..drawCircle(Offset.zero, 0.03, _strich(const Color(0xFF8FB9D2), 0.008))
        ..restore();
    });
    // Kranzgesims, obenauf ein alter Koffer.
    pen.box(0.01, 0.09, 0.99, 0.72, 1.6, 1.7, shade(holz, 0.1), edge: withAlpha(shade(holz, 0.6), 0.5));
    pen.box(0.2, 0.2, 0.7, 0.56, 1.7, 1.86, const Color(0xFF7D5A38), edge: withAlpha(DingPainter._white, 0.2));
    for (final u in const [0.3, 0.58]) {
      pen.frontRect(u, u + 0.04, 1.7, 1.86, 0.56, pen.fill(const Color(0xFF4E3522)));
      pen.topRect(u, 0.2, u + 0.04, 0.56, 1.861, pen.fill(const Color(0xFF5E422C)));
    }
  }

  /// Vales Schrank: weder Schlüsselloch noch Kette, dafür fünf Wachssiegel über
  /// der Türkante. Die drei Schlösser stecken im breiten Rahmen, als Gesicht ohne
  /// Nase, als Postkarte vom Meer und als kleines Messingsieb.
  void _valeschrank(IsoPen pen, {required bool offen}) {
    const holz = Color(0xFF4A2F22), wachs = Color(0xFFB3322C);
    pen.box(0.02, 0.1, 0.98, 0.7, 0, 0.12, shade(holz, -0.25));
    pen.box(0.05, 0.13, 0.95, 0.66, 0.12, 1.6, shade(holz, 0.06), edge: withAlpha(shade(holz, 0.6), 0.45));
    pen.onFront(0.66, () {
      final c = pen.c;
      // Der Rahmen steht vor, die Türen liegen dahinter.
      c.drawRect(const Rect.fromLTRB(0.185, 0.165, 0.815, 1.555), Paint()..color = shade(holz, -0.5));
      for (final (l, r) in const [(0.2, 0.496), (0.504, 0.8)]) {
        c.drawRect(Rect.fromLTRB(l, 0.18, r, 1.54), Paint()..shader = Gradient.linear(Offset(l, 1.54), Offset(r, 0.18), [shade(holz, 0.2), shade(holz, -0.12)]));
        for (final (z0, z1) in const [(0.25, 0.62), (0.7, 1.47)]) {
          final feld = Rect.fromLTRB(l + 0.05, z0, r - 0.05, z1);
          c
            ..drawRect(feld, Paint()..color = shade(holz, -0.3))
            ..drawRect(feld.deflate(0.028), Paint()..color = shade(holz, 0.08))
            ..drawRect(feld, _strich(shade(holz, 0.45), 0.01));
        }
      }
      c.drawLine(const Offset(0.5, 0.18), const Offset(0.5, 1.54), _strich(DingPainter._dunkel, 0.014));
      // Geschnitztes Gesicht: Augen, Mund und wo die Nase war, helles Holz.
      const g = Offset(0.122, 1.36);
      final kopf = Rect.fromCenter(center: g, width: 0.094, height: 0.128);
      c
        ..drawOval(kopf.shift(const Offset(0.006, -0.01)), Paint()..color = withAlpha(DingPainter._dunkel, 0.6))
        ..drawOval(kopf, Paint()..shader = Gradient.linear(kopf.bottomLeft, kopf.topRight, [shade(holz, 0.62), shade(holz, 0.22)]))
        ..drawOval(kopf, _strich(shade(holz, -0.45), 0.008));
      for (final s in const [-1.0, 1.0]) {
        c
          ..drawCircle(g.translate(0.02 * s, 0.02), 0.0085, Paint()..color = DingPainter._dunkel)
          ..drawLine(g.translate(0.01 * s, 0.038), g.translate(0.032 * s, 0.036), _strich(shade(holz, -0.4), 0.006));
      }
      c
        ..drawOval(Rect.fromCenter(center: g.translate(0, -0.006), width: 0.018, height: 0.026), Paint()..color = const Color(0xFFD8B184))
        ..drawArc(Rect.fromCenter(center: g.translate(0, -0.028), width: 0.044, height: 0.024), math.pi, math.pi, false, _strich(DingPainter._dunkel, 0.008));
      // Postkarte vom Meer, mit Reißzwecke.
      c.save();
      c.translate(0.882, 0.98);
      c.rotate(0.07);
      c
        ..drawRect(const Rect.fromLTRB(-0.062, -0.052, 0.062, 0.05), Paint()..color = withAlpha(DingPainter._dunkel, 0.5))
        ..drawRect(const Rect.fromLTRB(-0.062, -0.045, 0.06, 0.055), Paint()..color = DingPainter._papier)
        ..drawRect(const Rect.fromLTRB(-0.052, 0.008, 0.05, 0.046), Paint()..color = const Color(0xFFA9CFDC))
        ..drawRect(const Rect.fromLTRB(-0.052, -0.02, 0.05, 0.01), Paint()..color = const Color(0xFF2F7E99))
        ..drawRect(const Rect.fromLTRB(-0.052, -0.036, 0.05, -0.018), Paint()..color = const Color(0xFFE2C78C))
        ..drawLine(const Offset(-0.04, -0.006), const Offset(0.0, -0.004), _strich(const Color(0xCCFFFFFF), 0.005))
        ..drawPath(Path()..addPolygon(const [Offset(0.012, 0.008), Offset(0.012, 0.034), Offset(0.034, 0.008)], true), Paint()..color = DingPainter._white)
        ..drawCircle(const Offset(0, 0.05), 0.012, Paint()..color = const Color(0xFFC24A3A))
        ..restore();
      // Messingsieb wie ein kleiner Lautsprecher.
      const sieb = Offset(0.122, 0.4);
      c
        ..drawCircle(sieb.translate(0.004, -0.008), 0.05, Paint()..color = withAlpha(DingPainter._dunkel, 0.6))
        ..drawCircle(sieb, 0.048, Paint()..color = DingPainter._brass)
        ..drawCircle(sieb, 0.036, Paint()..color = shade(DingPainter._brass, -0.3));
      for (var i = 0; i < 7; i++) {
        final a = i * math.pi / 3, o = i == 6 ? sieb : sieb.translate(math.cos(a) * 0.022, math.sin(a) * 0.022);
        c.drawCircle(o, 0.0065, Paint()..color = DingPainter._dunkel);
      }
      if (offen) return;
      // Fünf Siegel, halb auf der einen, halb auf der anderen Tür.
      for (var i = 0; i < 5; i++) {
        final o = Offset(0.5 + (i.isEven ? 0.004 : -0.005), 1.38 - i * 0.235);
        final klecks = Path();
        for (var k = 0; k < 18; k++) {
          final a = k / 18 * math.pi * 2, r = 0.058 + 0.007 * math.sin(k * 2.4 + i * 1.9);
          final q = o.translate(math.cos(a) * r, math.sin(a) * r);
          k == 0 ? klecks.moveTo(q.dx, q.dy) : klecks.lineTo(q.dx, q.dy);
        }
        klecks.close();
        c
          ..drawPath(klecks.shift(const Offset(0.006, -0.012)), Paint()..color = withAlpha(DingPainter._dunkel, 0.65))
          ..drawPath(klecks, Paint()..shader = Gradient.linear(o.translate(-0.05, 0.05), o.translate(0.05, -0.05), [shade(wachs, 0.32), shade(wachs, -0.12)]))
          ..drawCircle(o, 0.036, Paint()..color = shade(wachs, -0.22))
          ..drawArc(Rect.fromCircle(center: o, radius: 0.036), 3.4, 2.6, false, _strich(shade(wachs, 0.45), 0.007))
          ..drawPath(Path()..moveTo(o.dx - 0.017, o.dy + 0.016)..lineTo(o.dx, o.dy - 0.018)..lineTo(o.dx + 0.017, o.dy + 0.016), _strich(shade(wachs, 0.4), 0.01));
      }
    });
    pen.box(0.01, 0.09, 0.99, 0.72, 1.6, 1.68, shade(holz, 0.14), edge: withAlpha(shade(holz, 0.65), 0.5));
    pen.box(0.06, 0.14, 0.94, 0.67, 1.68, 1.75, shade(holz, 0.02), edge: withAlpha(shade(holz, 0.55), 0.4));
  }

  /// Marmorkopf auf hohem Sockel, mit echtem Hut und später mit Schal. Ohne
  /// [nase] bleibt eine helle Bruchstelle.
  void _bueste(IsoPen pen, {bool schal = false, bool nase = true}) {
    const marmor = Color(0xFFD3CEC4), filz = Color(0xFF4A3B31);
    pen.box(0.2, 0.2, 0.8, 0.8, 0, 0.09, shade(marmor, -0.25));
    pen.box(0.27, 0.27, 0.73, 0.73, 0.09, 0.78, shade(marmor, -0.12));
    pen.onFront(0.73, () {
      final c = pen.c;
      c
        ..drawRect(const Rect.fromLTRB(0.33, 0.17, 0.67, 0.7), _strich(withAlpha(shade(marmor, -0.55), 0.6), 0.014))
        ..drawRect(const Rect.fromLTRB(0.41, 0.42, 0.59, 0.54), Paint()..color = DingPainter._brass)
        ..drawRect(const Rect.fromLTRB(0.41, 0.42, 0.59, 0.54), _strich(shade(DingPainter._brass, -0.4), 0.01));
    });
    pen.box(0.22, 0.22, 0.78, 0.78, 0.78, 0.86, shade(marmor, -0.04));
    final c = pen.c, f = pen.p(0.5, 0.5, 0.87);
    Paint stein(double l, double r) => Paint()..shader = Gradient.linear(f.translate(l, 0), f.translate(r, 0), [shade(marmor, 0.12), shade(marmor, 0.2), shade(marmor, -0.1), shade(marmor, -0.4)], const [0, 0.3, 0.6, 1]);
    final rand = pen.stroke(withAlpha(shade(marmor, -0.6), 0.5), 0.8);
    void form(Path w, Paint p) => c
      ..drawPath(w, rand)
      ..drawPath(w, p);
    // Schultern und Hals.
    form(
      Path()
        ..moveTo(f.dx - 4, f.dy + 1.5)
        ..cubicTo(f.dx - 6, f.dy - 4, f.dx - 12.5, f.dy - 5, f.dx - 12, f.dy - 9)
        ..cubicTo(f.dx - 9, f.dy - 13, f.dx - 4, f.dy - 13, f.dx - 3.4, f.dy - 17)
        ..lineTo(f.dx + 3.4, f.dy - 17)
        ..cubicTo(f.dx + 4, f.dy - 13, f.dx + 9, f.dy - 13, f.dx + 12, f.dy - 9)
        ..cubicTo(f.dx + 12.5, f.dy - 5, f.dx + 6, f.dy - 4, f.dx + 4, f.dy + 1.5)
        ..close(),
      stein(-12, 12),
    );
    // Kopf mit Nase und Bart, leicht nach links gewandt.
    form(Path()..addOval(Rect.fromCenter(center: f.translate(0, -23), width: 13.4, height: 16)), stein(-7, 7));
    final zug = pen.stroke(withAlpha(shade(marmor, -0.55), 0.75), 0.9);
    c
      ..drawLine(f.translate(-5.4, -25), f.translate(-3.6, -25.2), zug)
      ..drawLine(f.translate(0, -25.2), f.translate(2.2, -25), zug)
      ..drawPath(Path()..moveTo(f.dx - 5, f.dy - 18.6)..quadraticBezierTo(f.dx - 1.6, f.dy - 20.2, f.dx + 1.8, f.dy - 18.4), pen.stroke(shade(marmor, -0.2), 2))
      ..drawLine(f.translate(-3, -17), f.translate(0, -17), zug);
    if (nase) {
      c.drawPath(Path()..moveTo(f.dx - 2.4, f.dy - 25.5)..lineTo(f.dx - 4, f.dy - 20.8)..lineTo(f.dx - 1.8, f.dy - 20.4), zug);
    } else {
      final bruch = Path()..addPolygon([f.translate(-3.1, -24.6), f.translate(-1.5, -24), f.translate(-1.1, -21.4), f.translate(-2.6, -20.5), f.translate(-4, -21.6)], true);
      c
        ..drawPath(bruch, pen.fill(const Color(0xFFF3F0EA)))
        ..drawPath(bruch, pen.stroke(withAlpha(shade(marmor, -0.55), 0.8), 0.6));
    }
    if (schal) {
      // Beerenrot, einmal herumgelegt.
      const wolle = Color(0xFF9B2748);
      c
        ..drawPath(Path()..moveTo(f.dx - 6, f.dy - 13)..quadraticBezierTo(f.dx, f.dy - 9.4, f.dx + 6, f.dy - 13), pen.stroke(wolle, 4.6))
        ..drawLine(f.translate(3.4, -11), f.translate(5.2, -1), pen.stroke(shade(wolle, -0.12), 4))
        ..drawLine(f.translate(2.2, -10.6), f.translate(3.4, -3), pen.stroke(const Color(0x66FFC9D8), 0.8));
      for (var i = 0; i < 4; i++) {
        c.drawLine(f.translate(3.7 + i, -0.6), f.translate(3.9 + i, 1.4), pen.stroke(shade(wolle, i.isEven ? 0.15 : -0.1), 0.7));
      }
    }
    // Hut.
    final krempe = Rect.fromCenter(center: f.translate(-0.4, -29), width: 21, height: 6.4);
    c
      ..drawOval(krempe.translate(0, 1.2), pen.fill(shade(filz, -0.45)))
      ..drawOval(krempe, pen.fill(filz))
      ..drawPath(
        Path()
          ..moveTo(f.dx - 6.6, f.dy - 29)
          ..cubicTo(f.dx - 6.4, f.dy - 37, f.dx - 4, f.dy - 38.6, f.dx - 1, f.dy - 36.8)
          ..cubicTo(f.dx + 2.4, f.dy - 39, f.dx + 6, f.dy - 37, f.dx + 6.2, f.dy - 29)
          ..quadraticBezierTo(f.dx, f.dy - 26.6, f.dx - 6.6, f.dy - 29),
        Paint()..shader = Gradient.linear(f.translate(-7, 0), f.translate(7, 0), [shade(filz, 0.25), filz, shade(filz, -0.35)], const [0, 0.5, 1]),
      )
      ..drawPath(Path()..moveTo(f.dx - 6.5, f.dy - 30)..quadraticBezierTo(f.dx, f.dy - 27.6, f.dx + 6.2, f.dy - 30), pen.stroke(const Color(0xFF1F1A18), 2));
  }

  /// Tonbandgerät mit zwei großen Spulen, Kopfhörer und Bandschachteln.
  void _spulengeraet(IsoPen pen) {
    const blech = Color(0xFF8C9490);
    pen.box(0.16, 0.22, 0.78, 0.4, 0.5, 0.94, blech, edge: withAlpha(DingPainter._white, 0.35));
    pen.onFront(0.4, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.18, 0.52, 0.76, 0.92), Paint()..color = const Color(0xFF3A3E40));
      for (final (u, voll) in const [(0.32, 0.085), (0.62, 0.055)]) {
        final m = Offset(u, 0.79);
        c
          ..drawCircle(m, 0.115, Paint()..color = DingPainter._chrom)
          ..drawCircle(m, voll + 0.02, Paint()..color = const Color(0xFF5A3A26));
        for (var i = 0; i < 3; i++) {
          final a = i * math.pi * 2 / 3 + u;
          c.drawCircle(m + Offset(math.cos(a), math.sin(a)) * 0.07, 0.024, Paint()..color = const Color(0xFF2A2D30));
        }
        c.drawCircle(m, 0.02, Paint()..color = DingPainter._dunkel);
      }
      // Bandlauf, Köpfe, Tasten, Zeiger.
      c
        ..drawPath(Path()..moveTo(0.22, 0.74)..lineTo(0.38, 0.62)..lineTo(0.56, 0.62)..lineTo(0.72, 0.74), _strich(const Color(0xFF6B4630), 0.012))
        ..drawRRect(_rund(0.42, 0.6, 0.52, 0.665, 0.01), Paint()..color = DingPainter._chrom)
        ..drawRRect(_rund(0.6, 0.545, 0.74, 0.605, 0.01), Paint()..color = const Color(0xFFF2D79A))
        ..drawLine(const Offset(0.67, 0.548), const Offset(0.69, 0.6), _strich(const Color(0xFFB03A2E), 0.008));
      for (var i = 0; i < 5; i++) {
        c.drawRRect(_rund(0.21 + i * 0.05, 0.54, 0.25 + i * 0.05, 0.58, 0.008), Paint()..color = i == 0 ? const Color(0xFFB8453A) : DingPainter._papier);
      }
    });
    // Kopfhörer auf der Platte, dahinter flache Schachteln.
    pen.box(0.8, 0.26, 0.94, 0.4, 0.5, 0.62, const Color(0xFF9A5B3E));
    pen.box(0.81, 0.27, 0.93, 0.39, 0.62, 0.68, const Color(0xFF3F6470));
    final m = pen.p(0.5, 0.66, 0.51);
    pen.c
      ..drawArc(Rect.fromCenter(center: m, width: 15, height: 9), math.pi, math.pi, false, pen.stroke(DingPainter._dunkel, 1.8))
      ..drawOval(Rect.fromCenter(center: m.translate(-7.4, 1), width: 5, height: 5.6), pen.fill(DingPainter._dunkel))
      ..drawOval(Rect.fromCenter(center: m.translate(7.4, 1), width: 5, height: 5.6), pen.fill(DingPainter._dunkel))
      ..drawPath(Path()..moveTo(m.dx + 7, m.dy + 3)..quadraticBezierTo(m.dx + 14, m.dy + 5, m.dx + 17, m.dy - 3), pen.stroke(DingPainter._dunkel, 0.9));
  }

  /// Kommode mit drei Laden, darauf ein Röhrenradio mit leuchtender Skala.
  void _radiokommode(IsoPen pen) {
    final holz = mix(pal.wood, const Color(0xFF7A3E22), 0.35);
    _beine(pen, 0.08, 0.16, 0.87, 0.6, 0.08, pal.darkWood);
    pen.box(0.05, 0.12, 0.95, 0.66, 0.08, 0.6, holz);
    pen.onFront(0.66, () {
      final c = pen.c;
      for (var i = 0; i < 3; i++) {
        final z = 0.11 + i * 0.163;
        c
          ..drawRect(Rect.fromLTRB(0.09, z, 0.91, z + 0.145), Paint()..shader = Gradient.linear(Offset(0, z + 0.145), Offset(0, z), [shade(holz, 0.18), shade(holz, -0.1)]))
          ..drawRect(Rect.fromLTRB(0.09, z, 0.91, z + 0.145), _strich(shade(holz, -0.5), 0.012));
        for (final u in const [0.28, 0.72]) {
          c.drawArc(Rect.fromCenter(center: Offset(u, z + 0.075), width: 0.1, height: 0.05), math.pi, math.pi, false, _strich(DingPainter._brass, 0.016));
        }
      }
    });
    pen.box(0.03, 0.1, 0.97, 0.69, 0.6, 0.64, shade(holz, 0.14), edge: withAlpha(shade(holz, 0.6), 0.6));
    // Radio
    const kasten = Color(0xFF6A3A1E);
    pen.box(0.2, 0.22, 0.8, 0.5, 0.64, 1.02, kasten, edge: withAlpha(shade(kasten, 0.6), 0.6));
    pen.onFront(0.5, () {
      final c = pen.c;
      c
        ..drawRRect(_rund(0.24, 0.8, 0.76, 0.99, 0.03), Paint()..color = const Color(0xFFB59A63))
        ..drawRRect(_rund(0.25, 0.685, 0.75, 0.77, 0.015), Paint()..shader = Gradient.linear(const Offset(0, 0.77), const Offset(0, 0.685), const [Color(0xFFFFEFB8), Color(0xFFFFC25A)]))
        ..drawLine(const Offset(0.58, 0.69), const Offset(0.58, 0.765), _strich(const Color(0xFFB03A2E), 0.01));
      for (var i = 1; i < 12; i++) {
        c.drawLine(Offset(0.24 + i * 0.0435, 0.81), Offset(0.24 + i * 0.0435, 0.98), _strich(const Color(0x66583C1E), 0.01));
        c.drawLine(Offset(0.27 + i * 0.038, 0.705), Offset(0.27 + i * 0.038, i.isEven ? 0.74 : 0.725), _strich(const Color(0xFF7A5A2A), 0.006));
      }
      for (final u in const [0.225, 0.775]) {
        c.drawCircle(Offset(u, 0.725), 0.026, Paint()..color = DingPainter._papier);
      }
    });
    weicherFleck(pen.c, pen.p(0.5, 0.62, 0.645), 17, 6, 0, const Color(0xFFFFC870), 0.45);
    // Deckchen obenauf und eine kleine Vase.
    pen.topRect(0.32, 0.27, 0.62, 0.45, 1.022, pen.fill(DingPainter._papier));
    pen.cylinder(0.47, 0.36, 0.035, 1.02, 1.11, const Color(0xFF4F7F8C), rTop: 0.022);
    final o = pen.p(0.47, 0.36, 1.12);
    for (var i = 0; i < 5; i++) {
      final q = o.translate(i * 2.2 - 4.4, -4.5 - (i % 2) * 2.4);
      pen.c
        ..drawLine(o, q, pen.stroke(const Color(0xFF52744A), 0.8))
        ..drawCircle(q, 1.7, pen.fill(const Color(0xFFE5C04E)));
    }
  }

  /// Seekiste mit gewölbtem Deckel, Tauschlaufen und einer Windrose.
  void _seekiste(IsoPen pen, {required bool offen}) {
    const holz = Color(0xFF4F6A6C), eisen = Color(0xFF34363A), tau = Color(0xFFC2A36C);
    pen.oval(0.52, 0.56, 0, 0.5, pen.fill(withAlpha(DingPainter._black, 0.24)));
    pen.box(0.06, 0.2, 0.94, 0.8, 0, 0.42, holz, edge: withAlpha(shade(holz, 0.4), 0.4));
    for (final u in const [0.12, 0.8]) {
      pen.frontRect(u, u + 0.08, 0, 0.42, 0.8, pen.fill(eisen));
    }
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final z in const [0.14, 0.28]) {
        c.drawLine(Offset(0.06, z), Offset(0.94, z), _strich(shade(holz, -0.45), 0.01));
      }
      // Windrose, abgewetzt.
      const m = Offset(0.5, 0.2);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4, l = i.isEven ? 0.14 : 0.08;
        final s = Offset(math.cos(a), math.sin(a)), q = Offset(-s.dy, s.dx) * 0.024;
        c.drawPath(Path()..addPolygon([m + q, m + s * l, m - q], true), Paint()..color = i.isEven ? const Color(0xFFE5DCC2) : const Color(0xFFC2694E));
      }
      c.drawCircle(m, 0.1, _strich(const Color(0x99E5DCC2), 0.01));
    });
    // Tauschlaufe an der Seite.
    final s = pen.sideU(0.06, 0.94);
    pen.onSide(s, () => pen.c.drawPath(Path()..moveTo(0.38, 0.3)..cubicTo(0.4, 0.08, 0.6, 0.08, 0.62, 0.3), _strich(tau, 0.035)));
    if (offen) return;
    // Deckel aus drei Schrägen.
    pen.box(0.05, 0.19, 0.95, 0.81, 0.42, 0.5, shade(holz, 0.05), drawTop: false);
    pen.poly([pen.p(0.05, 0.81, 0.5), pen.p(0.95, 0.81, 0.5), pen.p(0.95, 0.64, 0.62), pen.p(0.05, 0.64, 0.62)], pen.fill(shade(holz, 0.18)));
    pen.poly([pen.p(0.05, 0.64, 0.62), pen.p(0.95, 0.64, 0.62), pen.p(0.95, 0.36, 0.62), pen.p(0.05, 0.36, 0.62)], pen.fill(shade(holz, 0.34)));
    pen.poly([pen.p(s == 0.94 ? 0.95 : 0.05, 0.19, 0.5), pen.p(s == 0.94 ? 0.95 : 0.05, 0.36, 0.62), pen.p(s == 0.94 ? 0.95 : 0.05, 0.64, 0.62), pen.p(s == 0.94 ? 0.95 : 0.05, 0.81, 0.5)], pen.fill(shade(holz, -0.2)));
    for (final u in const [0.12, 0.8]) {
      pen.poly([pen.p(u, 0.81, 0.42), pen.p(u + 0.08, 0.81, 0.42), pen.p(u + 0.08, 0.81, 0.5), pen.p(u, 0.81, 0.5)], pen.fill(eisen));
      pen.poly([pen.p(u, 0.81, 0.5), pen.p(u + 0.08, 0.81, 0.5), pen.p(u + 0.08, 0.64, 0.625), pen.p(u, 0.64, 0.625)], pen.fill(shade(eisen, 0.14)));
      pen.poly([pen.p(u, 0.64, 0.625), pen.p(u + 0.08, 0.64, 0.625), pen.p(u + 0.08, 0.36, 0.625), pen.p(u, 0.36, 0.625)], pen.fill(shade(eisen, 0.28)));
    }
    pen.onFront(0.812, () {
      pen.c
        ..drawRRect(_rund(0.45, 0.36, 0.55, 0.5, 0.015), Paint()..color = DingPainter._brass)
        ..drawCircle(const Offset(0.5, 0.42), 0.014, Paint()..color = DingPainter._dunkel);
    });
  }

  /// Hoher Kachelofen mit Simsen und kleiner Ofentür.
  void _kachelofen(IsoPen pen, Color f, Rng rng) {
    final glanz = shade(f, 0.32);
    pen.box(0.02, 0.06, 0.98, 0.94, 0, 0.1, shade(f, -0.3));
    void stock(double u0, double v0, double u1, double v1, double z0, double z1) {
      pen.box(u0, v0, u1, v1, z0, z1, f);
      void kacheln(double a, double b, double dunkel) {
        final n = ((b - a) / 0.2).round(), m = ((z1 - z0) / 0.19).round();
        for (var j = 0; j < m; j++) {
          for (var i = 0; i < n; i++) {
            final r = Rect.fromLTWH(a + (b - a) * i / n, z0 + (z1 - z0) * j / m, (b - a) / n, (z1 - z0) / m).deflate(0.008);
            final t = shade(f, (rng.nextDouble() - 0.5) * 0.16 - dunkel);
            pen.c
              ..drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, [shade(t, 0.02), shade(t, 0.2)]))
              ..drawOval(Rect.fromCenter(center: r.center, width: r.width * 0.5, height: r.height * 0.5), _strich(withAlpha(shade(t, 0.4), 0.6), 0.008));
          }
        }
      }

      pen.onFront(v1, () => kacheln(u0, u1, 0));
      pen.onSide(pen.sideU(u0, u1), () => kacheln(v0, v1, 0.26));
    }

    stock(0.06, 0.1, 0.94, 0.88, 0.1, 0.72);
    pen.box(0.02, 0.06, 0.98, 0.93, 0.72, 0.79, glanz);
    stock(0.13, 0.12, 0.87, 0.74, 0.79, 1.5);
    pen.box(0.08, 0.08, 0.92, 0.8, 1.5, 1.58, glanz);
    pen.box(0.18, 0.16, 0.82, 0.7, 1.58, 1.68, shade(f, 0.12));
    pen.onFront(0.88, () {
      pen.c
        ..drawRRect(_rund(0.32, 0.18, 0.68, 0.5, 0.03), Paint()..color = const Color(0xFF2B2C30))
        ..drawRRect(_rund(0.32, 0.18, 0.68, 0.5, 0.03), _strich(DingPainter._brass, 0.018))
        ..drawRRect(_rund(0.38, 0.27, 0.62, 0.45, 0.02), Paint()..shader = Gradient.linear(const Offset(0, 0.45), const Offset(0, 0.27), const [Color(0xFF8A2F12), Color(0xFFFFB04A)]))
        ..drawCircle(const Offset(0.65, 0.34), 0.016, Paint()..color = DingPainter._brass);
      for (var i = 1; i < 5; i++) {
        pen.c.drawLine(Offset(0.38 + i * 0.048, 0.27), Offset(0.38 + i * 0.048, 0.45), _strich(const Color(0xFF2B2C30), 0.012));
      }
    });
    weicherFleck(pen.c, pen.p(0.5, 1.0, 0), 16, 6.5, 0, const Color(0xFFFF9A3C), 0.34);
    // Auf dem Sims trocknen Handschuhe, daneben steht ein Kessel.
    pen.cylinder(0.24, 0.84, 0.06, 0.79, 0.87, const Color(0xFFB06A3A), rTop: 0.045);
  }

  /// Heizkessel mit Rohren, Manometer und Schauloch.
  void _heizkessel(IsoPen pen) {
    const eisen = Color(0xFF6B4A3A), rohr = Color(0xFF8E7A66);
    final c = pen.c;
    pen.box(0.08, 0.1, 0.92, 0.9, 0, 0.08, const Color(0xFF55524D));
    pen.box(0.7, 0.12, 0.8, 0.22, 0.08, 1.66, rohr);
    pen.cylinder(0.46, 0.48, 0.36, 0.08, 1.12, eisen);
    pen.cylinder(0.46, 0.48, 0.36, 1.1, 1.3, shade(eisen, 0.08), rTop: 0.16);
    pen.cylinder(0.46, 0.48, 0.09, 1.28, 1.6, rohr);
    for (final z in const [0.24, 0.64, 1.02]) {
      final o = pen.groundOval(0.46, 0.48, z, 0.365);
      c.drawArc(o, 0, math.pi, false, pen.stroke(shade(eisen, -0.4), 2.6));
      for (var i = 0; i < 7; i++) {
        final a = math.pi * (i + 0.5) / 7;
        c.drawCircle(Offset(o.center.dx + math.cos(a) * o.width / 2, o.center.dy + math.sin(a) * o.height / 2), 1, pen.fill(shade(eisen, 0.4)));
      }
    }
    // Feuertür und Manometer auf der Rundung.
    final m = pen.p(0.46, 0.84, 0.42);
    c
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 15, height: 12), const Radius.circular(2)), pen.fill(DingPainter._dunkel))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 9, height: 6), const Radius.circular(1.4)), Paint()..shader = Gradient.linear(m.translate(0, -3), m.translate(0, 3), const [Color(0xFFFFB04A), Color(0xFFB0421A)]))
      ..drawLine(m.translate(-5, 0), m.translate(-7, 0), pen.stroke(DingPainter._chrom, 1.4));
    final g = pen.p(0.46, 0.84, 0.82);
    c
      ..drawCircle(g, 5.4, pen.fill(DingPainter._brass))
      ..drawCircle(g, 4.2, pen.fill(DingPainter._papier))
      ..drawLine(g, g.translate(2.4, -2), pen.stroke(const Color(0xFFB03A2E), 1));
    pen.part(0.9, 0.8, () => pen.cylinder(0.84, 0.76, 0.05, 0, 0.5, rohr));
    pen.flush();
    final v = pen.p(0.84, 0.76, 0.54);
    c
      ..drawOval(Rect.fromCenter(center: v, width: 9, height: 4.6), pen.stroke(const Color(0xFFB8453A), 1.8))
      ..drawLine(v.translate(-4, 0), v.translate(4, 0), pen.stroke(const Color(0xFFB8453A), 1.2));
    weicherFleck(c, pen.p(0.46, 1.0, 0), 15, 6, 0, const Color(0xFFFF9A3C), 0.3);
  }

  /// Alter Fahrstuhl: Messingrahmen, Scherengitter, Stockwerksbogen.
  void _fahrstuhl(IsoPen pen) {
    const rahmen = Color(0xFF6E5530);
    pen.box(0.02, 0.06, 0.98, 0.5, 0, 1.75, const Color(0xFF4C5650), edge: withAlpha(DingPainter._white, 0.16));
    pen.onFront(0.5, () {
      final c = pen.c;
      c
        ..drawRect(const Rect.fromLTRB(0.1, 0.02, 0.9, 1.36), Paint()..color = DingPainter._brass)
        ..drawRect(const Rect.fromLTRB(0.15, 0.02, 0.85, 1.31), Paint()..shader = Gradient.linear(const Offset(0, 1.31), const Offset(0, 0.02), const [Color(0xFF3B2A1C), Color(0xFF140F0D)]))
        ..drawRect(const Rect.fromLTRB(0.24, 0.62, 0.76, 1.2), Paint()..color = const Color(0xFF4F3A28))
        ..drawRect(const Rect.fromLTRB(0.33, 0.72, 0.67, 1.1), Paint()..color = const Color(0xFF8295A0));
      // Scherengitter.
      c.save();
      c.clipRect(const Rect.fromLTRB(0.15, 0.02, 0.85, 1.31));
      final p = _strich(shade(DingPainter._brass, -0.1), 0.014);
      for (var i = 0; i < 8; i++) {
        final u = 0.15 + i * 0.1;
        c.drawLine(Offset(u, 0.02), Offset(u, 1.31), _strich(shade(rahmen, 0.1), 0.012));
        for (var j = 0; j < 7; j++) {
          final z = 0.02 + j * 0.19;
          c
            ..drawLine(Offset(u, z), Offset(u + 0.1, z + 0.19), p)
            ..drawLine(Offset(u + 0.1, z), Offset(u, z + 0.19), p);
        }
      }
      c.restore();
      // Stockwerksbogen mit Zeiger; keine Zahlen.
      const m = Offset(0.5, 1.42);
      c.drawPath(Path()..addArc(Rect.fromCircle(center: m, radius: 0.2), 0, math.pi)..close(), Paint()..color = DingPainter._papier);
      c.drawArc(Rect.fromCircle(center: m, radius: 0.2), 0, math.pi, false, _strich(DingPainter._brass, 0.026));
      for (var i = 1; i < 5; i++) {
        final a = i * math.pi / 5;
        c.drawCircle(m + Offset(math.cos(a), math.sin(a)) * 0.15, 0.012, Paint()..color = DingPainter._dunkel);
      }
      c
        ..drawLine(m, m + const Offset(-0.1, 0.08), _strich(const Color(0xFFB03A2E), 0.016))
        ..drawCircle(m, 0.02, Paint()..color = DingPainter._dunkel);
      // Kette mit leerem Schild: außer Betrieb.
      c
        ..drawPath(Path()..moveTo(0.13, 0.64)..quadraticBezierTo(0.5, 0.42, 0.87, 0.64), _strich(const Color(0xFFB8453A), 0.026))
        ..drawRRect(_rund(0.36, 0.38, 0.64, 0.54, 0.015), Paint()..color = DingPainter._papier)
        ..drawRRect(_rund(0.36, 0.38, 0.64, 0.54, 0.015), _strich(const Color(0xFFB8453A), 0.014))
        ..drawLine(const Offset(0.42, 0.42), const Offset(0.58, 0.5), _strich(const Color(0xFFB8453A), 0.018))
        ..drawLine(const Offset(0.58, 0.42), const Offset(0.42, 0.5), _strich(const Color(0xFFB8453A), 0.018));
      // Rufknopf.
      c
        ..drawRRect(_rund(0.915, 0.66, 0.965, 0.82, 0.01), Paint()..color = DingPainter._brass)
        ..drawCircle(const Offset(0.94, 0.77), 0.014, Paint()..color = DingPainter._dunkel)
        ..drawCircle(const Offset(0.94, 0.71), 0.014, Paint()..color = DingPainter._dunkel);
    });
  }

  /// Empfang: Telefon mit Wählscheibe, Tischglocke, grüne Lampe, Blumen.
  void _telefonUndGlocke(IsoPen pen) {
    final c = pen.c;
    pen.topRect(0.3, 0.38, 0.7, 0.8, 0.502, pen.fill(const Color(0xFF3F5A4C)));
    pen.box(0.12, 0.24, 0.36, 0.44, 0.5, 0.58, DingPainter._dunkel, edge: withAlpha(DingPainter._white, 0.3));
    final o = pen.p(0.24, 0.35, 0.6);
    c
      ..drawOval(Rect.fromCenter(center: o, width: 9, height: 5), pen.fill(DingPainter._chrom))
      ..drawOval(Rect.fromCenter(center: o, width: 5, height: 2.8), pen.fill(DingPainter._papier))
      ..drawPath(Path()..moveTo(o.dx - 9, o.dy - 5)..quadraticBezierTo(o.dx, o.dy - 11, o.dx + 9, o.dy - 3), pen.stroke(DingPainter._dunkel, 3))
      ..drawCircle(o.translate(-9, -4), 3, pen.fill(DingPainter._dunkel))
      ..drawCircle(o.translate(9, -2), 3, pen.fill(DingPainter._dunkel));
    pen.box(0.72, 0.62, 0.84, 0.74, 0.5, 0.52, DingPainter._dunkel);
    pen.sphere(0.78, 0.68, 0.545, 0.05, DingPainter._brass, squash: 0.8);
    // Bankierslampe.
    pen.cylinder(0.74, 0.32, 0.055, 0.5, 0.52, DingPainter._brass);
    c.drawLine(pen.p(0.74, 0.32, 0.52), pen.p(0.74, 0.32, 0.76), pen.stroke(DingPainter._brass, 1.5));
    pen.box(0.6, 0.27, 0.88, 0.38, 0.74, 0.82, const Color(0xFF2F7A57), edge: withAlpha(DingPainter._white, 0.4));
    weicherFleck(c, pen.p(0.72, 0.42, 0.505), 13, 5.5, 0, const Color(0xFFFFDC98), 0.6);
  }

  /// Umzugskartons, einer halb offen.
  void _umzugskisten(IsoPen pen, Rng rng) {
    const pappe = Color(0xFFB58A58);
    final c = pen.c;
    void band(double u0, double u1, double v0, double v1, double z0, double z1) {
      pen.box(u0, v0, u1, v1, z0, z1, pappe, edge: withAlpha(DingPainter._white, 0.25));
      final m = (u0 + u1) / 2;
      pen.frontRect(m - 0.03, m + 0.03, z1 - 0.1, z1, v1, pen.fill(const Color(0xFFD9C49A)));
      pen.topRect(m - 0.03, v0, m + 0.03, v1, z1 + 0.001, pen.fill(const Color(0xFFD9C49A)));
      pen.frontRect(u0 + 0.05, u0 + 0.15, z0 + 0.1, z0 + 0.14, v1, pen.fill(const Color(0xFF5A3C22)));
    }

    band(0.08, 0.9, 0.1, 0.56, 0, 0.4);
    band(0.14, 0.7, 0.14, 0.52, 0.4, 0.76);
    // Vorn ein offener mit Rollen und Rahmen darin.
    pen.box(0.2, 0.6, 0.76, 0.94, 0, 0.3, shade(pappe, 0.05));
    pen.topRect(0.22, 0.62, 0.74, 0.92, 0.302, pen.fill(const Color(0xFF4E3620)));
    for (final (u, h, f) in const [(0.32, 0.2, Color(0xFFE6DCC4)), (0.42, 0.14, Color(0xFF7C93A0)), (0.54, 0.22, Color(0xFFD9C08A)), (0.64, 0.12, Color(0xFFA85C48))]) {
      pen.cylinder(u, 0.76, 0.035, 0.26, 0.3 + h, f);
    }
    for (final (a, b, d) in [(0.2, 0.76, 0.12), (0.2, 0.76, -0.1)]) {
      final v = d > 0 ? 0.94 : 0.6;
      pen.poly([pen.p(a, v, 0.3), pen.p(b, v, 0.3), pen.p(b, v + d, 0.36), pen.p(a, v + d, 0.36)], pen.fill(shade(pappe, d > 0 ? 0.16 : -0.1)));
    }
    c.drawLine(pen.p(0.2, 0.94, 0.3), pen.p(0.76, 0.94, 0.3), pen.stroke(shade(pappe, -0.3), 0.8));
  }

  /// Küchenschrank mit einem Bord, daran siebzehn verschiedene Tassen.
  void _tassenbord(IsoPen pen) {
    final holz = mix(pal.wood, const Color(0xFFD8C08A), 0.35);
    pen.box(0.03, 0.1, 0.97, 0.8, 0, 0.56, holz);
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final (l, r) in const [(0.06, 0.49), (0.51, 0.94)]) {
        c
          ..drawRect(Rect.fromLTRB(l, 0.06, r, 0.5), Paint()..color = shade(holz, 0.12))
          ..drawRect(Rect.fromLTRB(l + 0.05, 0.12, r - 0.05, 0.44), _strich(shade(holz, -0.35), 0.012));
      }
      for (final u in const [0.455, 0.545]) {
        c.drawCircle(Offset(u, 0.32), 0.018, Paint()..color = DingPainter._brass);
      }
    });
    pen.box(0.01, 0.08, 0.99, 0.83, 0.56, 0.6, const Color(0xFF8A9A92), edge: withAlpha(DingPainter._white, 0.3));
    // Rückwand mit zwei Borden.
    pen.box(0.05, 0.1, 0.95, 0.14, 0.6, 1.34, shade(holz, -0.12));
    const farben = [
      Color(0xFFD8564E), Color(0xFF4F7FA6), Color(0xFFE9E2CF), Color(0xFFE0B044), Color(0xFF5E9470), Color(0xFFB5739A), //
      Color(0xFF8C5A3A), Color(0xFF7FB4BE), Color(0xFFE79A5C), Color(0xFF3E4A68), Color(0xFFC9D27A), Color(0xFFF0C9B8), //
      Color(0xFF9A4038), Color(0xFF6E8FB8), Color(0xFFD9D0F0), Color(0xFF4E6B4A), Color(0xFFF4F0E4),
    ];
    void tasse(double u, double v, double z, Color f, int i) {
      final h = 0.075 + (i * 7 % 3) * 0.014, r = 0.036 + (i * 5 % 2) * 0.007;
      final o = pen.p(u, v, z + h * 0.55);
      pen.c.drawArc(Rect.fromCenter(center: o.translate(r * 48, 0), width: 4, height: 3.6), -math.pi / 2, math.pi, false, pen.stroke(shade(f, -0.15), 1));
      pen.cylinder(u, v, r, z, z + h, f, top: shade(f, -0.45));
    }

    var i = 0;
    for (final (z, n) in const [(0.86, 7), (1.12, 6)]) {
      pen.box(0.05, 0.14, 0.95, 0.27, z - 0.03, z, holz);
      for (var k = 0; k < n; k++, i++) {
        tasse(0.1 + 0.8 * (k + 0.5) / n, 0.215, z, farben[i], i);
      }
    }
    pen.box(0.03, 0.1, 0.97, 0.29, 1.32, 1.36, shade(holz, 0.1));
    for (final (u, v) in const [(0.2, 0.5), (0.36, 0.62), (0.62, 0.46), (0.8, 0.6)]) {
      tasse(u, v, 0.6, farben[i], i);
      i++;
    }
  }

  /// Runder alter Kühlschrank, die Tür voller Zettel und Magnete.
  void _zettelkuehlschrank(IsoPen pen, Rng rng) {
    const lack = Color(0xFFCFDCCB);
    _beine(pen, 0.14, 0.14, 0.8, 0.62, 0.05, DingPainter._dunkel);
    pen.box(0.1, 0.1, 0.9, 0.7, 0.05, 1.42, lack, edge: withAlpha(DingPainter._white, 0.45));
    pen.box(0.13, 0.13, 0.87, 0.67, 1.42, 1.5, shade(lack, 0.06));
    pen.onFront(0.7, () {
      final c = pen.c;
      c
        ..drawRect(const Rect.fromLTRB(0.1, 1.0, 0.9, 1.02), Paint()..color = shade(lack, -0.35))
        ..drawRRect(_rund(0.8, 1.06, 0.84, 1.3, 0.02), Paint()..color = DingPainter._chrom)
        ..drawRRect(_rund(0.8, 0.62, 0.84, 0.94, 0.02), Paint()..color = DingPainter._chrom)
        ..drawRect(const Rect.fromLTRB(0.1, 0.05, 0.9, 0.12), Paint()..color = shade(lack, -0.2));
      const papier = [Color(0xFFF6EFA8), Color(0xFFF4F1E6), Color(0xFFF3B9B0), Color(0xFFBFDDE8), Color(0xFFD6E8B4)];
      const plaetze = [(0.22, 1.24), (0.44, 1.2), (0.65, 1.27), (0.26, 0.82), (0.48, 0.86), (0.68, 0.76), (0.34, 0.56), (0.58, 0.5), (0.22, 0.34)];
      for (final (i, (u, z)) in plaetze.indexed) {
        c.save();
        c.translate(u, z);
        c.rotate((rng.nextDouble() - 0.5) * 0.4);
        final b = 0.06 + rng.nextDouble() * 0.025;
        c
          ..drawRect(Rect.fromLTRB(-b + 0.008, -b * 1.15 - 0.008, b + 0.008, b * 1.15 - 0.008), Paint()..color = withAlpha(DingPainter._black, 0.2))
          ..drawRect(Rect.fromLTRB(-b, -b * 1.15, b, b * 1.15), Paint()..color = papier[i % papier.length]);
        for (var k = 0; k < 3; k++) {
          c.drawLine(Offset(-b * 0.7, b * 0.5 - k * b * 0.5), Offset(b * (0.2 + rng.nextDouble() * 0.5), b * 0.5 - k * b * 0.5), _strich(const Color(0x99545A66), 0.007));
        }
        c
          ..drawCircle(Offset(0, b), 0.016, Paint()..color = const [Color(0xFFD23A3A), Color(0xFF2F6FA8), Color(0xFFE0A52E)][i % 3])
          ..restore();
      }
    });
  }
}
