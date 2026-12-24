part of 'ding_painter.dart';

/// Was am Hafen und an Bord steht: Rettungsring, Steuerrad, Poller, Fischkisten,
/// Schiffsglocke und ein Stapel Teppiche aus dem Speicher.
extension _Hafen on DingPainter {
  bool hafen(IsoPen pen, PropDef p, Color? farbe, Rng rng) {
    switch (p.gestalt) {
      case 'rettungsring':
        _rettungsring(pen);
      case 'steuerrad':
        _steuerrad(pen);
      case 'hafenpoller':
        _hafenpoller(pen);
      case 'fischkiste':
        _fischkiste(pen, rng);
      case 'schiffsglocke':
        _schiffsglocke(pen);
      case 'teppichstapel':
        _teppichstapel(pen, rng);
      case 'schiffsdiesel':
        _schiffsdiesel(pen);
      case 'maschinenpult':
        _maschinenpult(pen);
      case 'schwanenhals':
        _schwanenhals(pen);
      case 'sackkarre':
        _sackkarre(pen);
      case 'ladeluke':
        _ladeluke(pen);
      case 'maschinenklappe':
        _ladeluke(pen, schnee: false);
      case 'pegeluhr':
        _pegeluhr(pen);
      case 'postkartenstaender':
        _postkartenstaender(pen, rng);
      case 'schiffsbank':
        _schiffsbank(pen);
      case 'schiffsschraube':
        _schiffsschraube(pen);
      case 'positionslampe_gruen':
        _positionslampe(pen, const Color(0xFF37B878));
      case 'positionslampe_rot':
        _positionslampe(pen, const Color(0xFFD8483C));
      default:
        return false;
    }
    return true;
  }

  /// Grüner Diesel auf einem Rahmen: drei Zylinderköpfe, Messingleitungen und
  /// ein Schwungrad an der Seite.
  void _schiffsdiesel(IsoPen pen) {
    const gruen = Color(0xFF3E6B52), eisen = Color(0xFF353B40);
    pen.box(0.02, 0.16, 0.98, 0.86, 0, 0.1, eisen);
    pen.box(0.04, 0.22, 0.96, 0.8, 0.1, 0.6, gruen, top: shade(gruen, 0.18));
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final u in const [0.12, 0.4, 0.68]) {
        c.drawRRect(_rund(u, 0.17, u + 0.2, 0.4, 0.03), Paint()..color = shade(gruen, -0.32));
        c.drawRRect(_rund(u + 0.015, 0.185, u + 0.185, 0.385, 0.025), Paint()..color = shade(gruen, 0.08));
        c.drawCircle(Offset(u + 0.1, 0.285), 0.03, Paint()..color = DingPainter._brass);
      }
      c.drawLine(const Offset(0.06, 0.5), const Offset(0.94, 0.5), _strich(shade(DingPainter._brass, -0.35), 0.045));
      c.drawLine(const Offset(0.06, 0.508), const Offset(0.94, 0.508), _strich(DingPainter._brass, 0.026));
    });
    for (final u in const [0.2, 0.5, 0.8]) {
      pen.box(u - 0.11, 0.34, u + 0.11, 0.68, 0.6, 0.78, shade(gruen, -0.12), top: shade(gruen, 0.28));
      pen.cylinder(u, 0.5, 0.05, 0.78, 0.9, DingPainter._brass);
      pen.c.drawLine(pen.p(u, 0.68, 0.72), pen.p(u, 0.8, 0.52), pen.stroke(shade(DingPainter._brass, 0.1), 2.2));
    }
    // Schwungrad.
    pen.onSide(0.98, () {
      final c = pen.c;
      const m = Offset(0.5, 0.36);
      c
        ..drawCircle(m, 0.29, Paint()..color = shade(eisen, -0.3))
        ..drawCircle(m, 0.25, _strich(shade(eisen, 0.35), 0.05))
        ..drawCircle(m, 0.07, Paint()..color = DingPainter._brass);
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 0.4;
        c.drawLine(m, m + Offset(math.cos(a), math.sin(a)) * 0.23, _strich(shade(eisen, 0.25), 0.045));
      }
    });
  }

  /// Schräges Pult mit zwei Messinguhren, einem Fahrhebel und dem Zündschloss,
  /// in dem ein Schlüssel mit rotem Band steckt.
  void _maschinenpult(IsoPen pen) {
    final holz = mix(pal.wood, const Color(0xFF7C3A22), 0.6);
    pen.box(0.08, 0.16, 0.92, 0.7, 0, 0.72, holz, top: shade(holz, 0.16));
    pen.onFront(0.7, () => pen.c.drawRect(const Rect.fromLTRB(0.16, 0.12, 0.84, 0.56), _strich(shade(holz, -0.4), 0.016)));
    pen.box(0.1, 0.18, 0.9, 0.42, 0.72, 0.96, shade(holz, 0.06), top: shade(holz, 0.26));
    pen.onFront(0.42, () {
      final c = pen.c;
      for (final (u, a) in const [(0.28, 2.2), (0.56, 0.9)]) {
        final m = Offset(u, 0.845);
        c
          ..drawCircle(m, 0.1, Paint()..color = shade(DingPainter._brass, -0.2))
          ..drawCircle(m, 0.082, Paint()..color = const Color(0xFFF4EFE0))
          ..drawLine(m, m + Offset(math.cos(a), math.sin(a)) * 0.065, _strich(const Color(0xFFC0392B), 0.014))
          ..drawCircle(m, 0.014, Paint()..color = DingPainter._dunkel);
      }
    });
    // Fahrhebel in seinem Schlitz.
    pen.topRect(0.3, 0.5, 0.36, 0.66, 0.725, pen.fill(DingPainter._dunkel));
    pen.c.drawLine(pen.p(0.33, 0.58, 0.72), pen.p(0.33, 0.5, 0.95), pen.stroke(const Color(0xFFB9C1C6), 2.6));
    pen.sphere(0.33, 0.5, 0.97, 0.05, const Color(0xFFC0392B));
    // Zündschloss.
    pen.cylinder(0.7, 0.56, 0.06, 0.72, 0.76, DingPainter._brass);
    final k = pen.p(0.7, 0.56, 0.78);
    pen.c
      ..drawLine(k, k.translate(0, -8), pen.stroke(const Color(0xFFD9DEE2), 2.2))
      ..drawCircle(k.translate(0, -10.5), 3.2, pen.stroke(const Color(0xFFD9DEE2), 1.8))
      ..drawLine(k.translate(2, -9), k.translate(7, 1), pen.stroke(const Color(0xFFC0392B), 2.4));
  }

  /// Angelehnte Sackkarre: zwei Räder, eine Schaufel, zwei Holme mit roten
  /// Griffen. Auf der Schaufel liegt noch Schnee.
  void _sackkarre(IsoPen pen) {
    const blau = Color(0xFF3F6E8C), eisen = Color(0xFF3A4046);
    void rad(double u) {
      final m = pen.p(u, 0.42, 0.15), q = pen.p(u, 0.62, 0.15) - m;
      final h = (pen.p(u, 0.42, 0.3) - m).dy.abs();
      final rund = Path()
        ..addPolygon([
          for (var i = 0; i < 20; i++) m + q * (0.78 * math.cos(i * math.pi / 10)) + Offset(0, h * math.sin(i * math.pi / 10)),
        ], true);
      pen.c
        ..drawPath(rund, pen.fill(DingPainter._dunkel))
        ..drawPath(rund, pen.stroke(shade(eisen, 0.3), 1))
        ..drawCircle(m, 2.6, pen.fill(const Color(0xFFB9C1C6)));
    }

    rad(pen.east ? 0.88 : 0.12);
    // Schaufel am Boden, mit einem Rest Schnee.
    pen.box(0.22, 0.52, 0.78, 0.94, 0.02, 0.05, eisen, top: shade(eisen, 0.3));
    pen.topRect(0.3, 0.66, 0.68, 0.86, 0.052, pen.fill(const Color(0xCCF2F6FA)));
    // Holme, nach hinten geneigt.
    for (final u in const [0.28, 0.72]) {
      final unten = pen.p(u, 0.52, 0.04), oben = pen.p(u, 0.2, 1.06), griff = pen.p(u, 0.06, 1.14);
      pen.c
        ..drawPath(Path()..addPolygon([unten, oben, griff], false), pen.stroke(shade(blau, -0.4), 5)..strokeJoin = StrokeJoin.round)
        ..drawPath(Path()..addPolygon([unten, oben, griff], false), pen.stroke(blau, 3.4)..strokeJoin = StrokeJoin.round)
        ..drawLine(oben, griff, pen.stroke(const Color(0xFFC0392B), 4.6)..strokeCap = StrokeCap.round);
    }
    for (final t in const [0.3, 0.55, 0.8]) {
      final v = 0.52 - 0.32 * t, z = 0.04 + 1.02 * t;
      pen.c
        ..drawLine(pen.p(0.28, v, z), pen.p(0.72, v, z), pen.stroke(shade(blau, -0.4), 4))
        ..drawLine(pen.p(0.28, v, z), pen.p(0.72, v, z), pen.stroke(shade(blau, 0.12), 2.6));
    }
    rad(pen.east ? 0.12 : 0.88);
  }

  /// Deckel über dem Laderaum. Er füllt seine Kachel, damit zwei nebeneinander
  /// eine lange Luke geben.
  void _ladeluke(IsoPen pen, {bool schnee = true}) {
    const rost = Color(0xFF8A4632), deckel = Color(0xFF4E6A63);
    pen.box(0, 0.08, 1, 0.92, 0, 0.24, rost, top: shade(rost, 0.1));
    pen.box(0, 0.03, 1, 0.97, 0.24, 0.31, deckel, top: shade(deckel, 0.16));
    for (final u in const [0.25, 0.5, 0.75]) {
      pen.c.drawLine(pen.p(u, 0.05, 0.312), pen.p(u, 0.95, 0.312), pen.stroke(shade(deckel, -0.25), 1.4));
    }
    // Schnee liegt in den Ecken und am Rand.
    if (schnee) {
      pen.topRect(0.02, 0.05, 0.98, 0.2, 0.314, pen.fill(const Color(0xD9F2F6FA)));
      pen.topRect(0.06, 0.2, 0.44, 0.32, 0.314, pen.fill(const Color(0xA6F2F6FA)));
    }
    // Knebel, die den Deckel halten.
    for (final u in const [0.2, 0.7]) {
      pen.frontRect(u, u + 0.08, 0.14, 0.27, 0.975, pen.fill(const Color(0xFFD9A24A)));
    }
  }

  /// Ein Pfahl mit Messlatte, darauf eine große Uhr mit nur einem Zeiger: Sie zeigt, wie hoch das Wasser steht.
  void _pegeluhr(IsoPen pen) {
    const blau = Color(0xFF2F6FA3), weiss = Color(0xFFF4F1E6);
    pen.box(0.24, 0.24, 0.76, 0.68, 0, 0.07, const Color(0xFF6E767C));
    pen.box(0.4, 0.36, 0.6, 0.54, 0.07, 1.0, weiss);
    pen.onFront(0.54, () {
      final c = pen.c;
      for (var i = 0; i < 9; i++) {
        final z = 0.12 + i * 0.095;
        c.drawRect(Rect.fromLTRB(0.41, z, i.isEven ? 0.55 : 0.49, z + 0.045), Paint()..color = i < 3 ? _signal : const Color(0xFF2B3238));
      }
    });
    pen.box(0.14, 0.32, 0.86, 0.58, 0.98, 1.66, blau, top: shade(blau, 0.3));
    pen.onFront(0.585, () {
      final c = pen.c;
      const m = Offset(0.5, 1.32);
      c.drawCircle(m, 0.29, Paint()..color = shade(DingPainter._brass, -0.3));
      c.drawCircle(m, 0.27, Paint()..color = DingPainter._brass);
      c.drawCircle(m, 0.235, Paint()..color = weiss);
      // Blau, wo Hochwasser ist; darüber die Striche und der eine Zeiger.
      c.drawArc(Rect.fromCircle(center: m, radius: 0.17), 0.5, 2.1, false, _strich(const Color(0x885FA8D3), 0.1));
      for (var i = 0; i < 12; i++) {
        final r = Offset(math.cos(i * math.pi / 6), math.sin(i * math.pi / 6));
        c.drawLine(m + r * (i % 3 == 0 ? 0.165 : 0.19), m + r * 0.22, _strich(const Color(0xFF2B3238), i % 3 == 0 ? 0.024 : 0.014));
      }
      final z = Offset(math.cos(0.9), math.sin(0.9));
      c.drawLine(m - z * 0.05, m + z * 0.19, _strich(_signal, 0.032));
      c.drawCircle(m, 0.03, Paint()..color = const Color(0xFF2B3238));
    });
    pen.box(0.1, 0.28, 0.9, 0.62, 1.66, 1.71, shade(blau, -0.25), top: shade(blau, 0.12));
  }

  /// Drehständer aus Draht mit vier Reihen Postkarten.
  void _postkartenstaender(IsoPen pen, Rng rng) {
    const farben = [Color(0xFF4F93C0), Color(0xFFE8B04C), Color(0xFFC9584A), Color(0xFF6FA58A), Color(0xFFE7E0CC), Color(0xFF8D7BB0)];
    pen.cylinder(0.5, 0.5, 0.28, 0, 0.05, const Color(0xFF3A4046));
    pen.cylinder(0.5, 0.5, 0.035, 0.05, 1.42, const Color(0xFF8C959B));
    void karten(void Function(void Function()) flaeche) => flaeche(() {
          final c = pen.c;
          for (var reihe = 0; reihe < 4; reihe++) {
            final z = 0.3 + reihe * 0.27;
            for (final u in const [0.2, 0.52]) {
              final f = farben[rng.nextInt(farben.length)], r = Rect.fromLTRB(u, z, u + 0.28, z + 0.21);
              c.drawRect(r.inflate(0.012), Paint()..color = const Color(0xFFF7F3E8));
              c.drawRect(r, Paint()..color = f);
              // Unten Wasser oder Wiese, oben eine Sonne.
              c.drawRect(Rect.fromLTRB(u, z, u + 0.28, z + 0.075), Paint()..color = shade(f, -0.28));
              c.drawCircle(Offset(u + 0.21, z + 0.155), 0.026, Paint()..color = const Color(0xFFFFF0B8));
            }
            c.drawLine(Offset(0.16, z - 0.02), Offset(0.84, z - 0.02), _strich(const Color(0xFFB9C1C6), 0.022));
          }
        });
    pen.box(0.2, 0.2, 0.8, 0.8, 0.24, 1.36, const Color(0xFF39424A), top: const Color(0xFF56616A));
    karten((d) => pen.onFront(0.805, d));
    karten((d) => pen.onSide(0.805, d));
    pen.sphere(0.5, 0.5, 1.45, 0.06, _signal);
  }

  /// Bank aus hellen Latten auf zwei Eisenfüßen, von Bord zu Bord. Sie hat keine Lehne, man sitzt mit dem Gesicht zum Wasser.
  void _schiffsbank(IsoPen pen) {
    const holz = Color(0xFFB98A55), eisen = Color(0xFF3A4046);
    for (final u in const [0.12, 0.8]) {
      pen.box(u, 0.26, u + 0.08, 0.74, 0, 0.36, eisen);
    }
    for (var i = 0; i < 4; i++) {
      final v = 0.18 + i * 0.165;
      pen.box(0, v, 1, v + 0.14, 0.36, 0.42, i.isEven ? holz : shade(holz, 0.08), top: shade(holz, i.isEven ? 0.2 : 0.28));
    }
  }

  /// Schiffsschraube aus Bronze, auf einen Holzbock gelegt.
  void _schiffsschraube(IsoPen pen) {
    const bronze = Color(0xFFC08A3E);
    final holz = shade(pal.wood, -0.1);
    pen.box(0.08, 0.3, 0.92, 0.44, 0, 0.12, holz);
    pen.box(0.08, 0.6, 0.92, 0.74, 0, 0.12, holz);
    pen.box(0.38, 0.26, 0.62, 0.78, 0.12, 0.24, shade(holz, -0.2));
    pen.onFront(0.52, () {
      final c = pen.c;
      const m = Offset(0.5, 0.74);
      for (var i = 0; i < 4; i++) {
        c
          ..save()
          ..translate(m.dx, m.dy)
          ..rotate(i * math.pi / 2 + 0.5);
        final blatt = Path()
          ..moveTo(0.06, -0.05)
          ..cubicTo(0.16, -0.26, 0.42, -0.24, 0.46, -0.04)
          ..cubicTo(0.47, 0.08, 0.26, 0.12, 0.06, 0.06)
          ..close();
        c
          ..drawPath(blatt, Paint()..color = shade(bronze, i.isEven ? 0.02 : -0.14))
          ..drawPath(blatt, _strich(shade(bronze, -0.45), 0.02))
          ..drawLine(const Offset(0.12, -0.08), const Offset(0.38, -0.13), _strich(shade(bronze, 0.42), 0.022))
          ..restore();
      }
      c
        ..drawCircle(m, 0.12, Paint()..color = shade(bronze, -0.35))
        ..drawCircle(m, 0.1, Paint()..color = shade(bronze, 0.12))
        ..drawCircle(m.translate(-0.02, 0.025), 0.045, Paint()..color = shade(bronze, 0.5));
    });
  }

  /// Positionslampe: kurzer Pfosten, schwarzer Schirm, farbiges Glas.
  void _positionslampe(IsoPen pen, Color glas) {
    pen.box(0.42, 0.42, 0.58, 0.58, 0, 0.72, const Color(0xFFE9E4D6));
    pen.box(0.34, 0.34, 0.66, 0.66, 0.72, 0.77, const Color(0xFF2B3238));
    pen.cylinder(0.5, 0.5, 0.13, 0.77, 1.02, glas, top: shade(glas, 0.4));
    final m = pen.p(0.5, 0.5, 0.9);
    pen.c
      ..drawCircle(m, 13, Paint()..color = withAlpha(glas, 0.28)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawOval(Rect.fromCenter(center: m.translate(-2.5, -1), width: 3.4, height: 9), pen.fill(const Color(0xB3FFFFFF)));
    pen.cylinder(0.5, 0.5, 0.17, 1.02, 1.09, const Color(0xFF2B3238));
  }

  /// Kopf und Hals eines Tretschwans aus Kunststoff, mit einer Krone.
  void _schwanenhals(IsoPen pen) {
    const weiss = Color(0xFFF6F5F0), schatten = Color(0xFFBFC8CE);
    final c = pen.c, u = pen.p(0.5, 0.55, 0.05);
    pen.cylinder(0.5, 0.55, 0.26, 0, 0.14, shade(weiss, -0.12), rTop: 0.18, top: weiss);
    Path hals(double d) => Path()
      ..moveTo(u.dx - 2 + d, u.dy)
      ..cubicTo(u.dx - 22 + d, u.dy - 22, u.dx - 6 + d, u.dy - 34, u.dx - 10 + d, u.dy - 50)
      ..cubicTo(u.dx - 12 + d, u.dy - 64, u.dx + 6 + d, u.dy - 68, u.dx + 11 + d, u.dy - 56);
    c
      ..drawPath(hals(1.6), pen.stroke(schatten, 13)..strokeCap = StrokeCap.round)
      ..drawPath(hals(0), pen.stroke(weiss, 10.5)..strokeCap = StrokeCap.round)
      ..drawPath(hals(-2.6), pen.stroke(const Color(0xAAFFFFFF), 3)..strokeCap = StrokeCap.round);
    final kopf = u.translate(9, -57);
    c
      ..drawOval(Rect.fromCenter(center: kopf.translate(1.4, 1), width: 19, height: 14), pen.fill(schatten))
      ..drawOval(Rect.fromCenter(center: kopf, width: 18, height: 13), pen.fill(weiss))
      ..drawPath(Path()..addPolygon([kopf.translate(7, -3.5), kopf.translate(20, 4), kopf.translate(7, 4.5)], true), pen.fill(const Color(0xFFE58A34)))
      ..drawPath(Path()..addPolygon([kopf.translate(5.5, -5), kopf.translate(9.6, -3), kopf.translate(8, 1)], true), pen.fill(DingPainter._dunkel))
      ..drawCircle(kopf.translate(2.6, -1.6), 1.6, pen.fill(DingPainter._dunkel))
      ..drawCircle(kopf.translate(3.1, -2.2), 0.5, pen.fill(weiss));
    // Die Krone hat jemand aus einem Trichter geschnitten.
    c.drawPath(
        Path()
          ..addPolygon([kopf.translate(-7, -5), kopf.translate(-8, -13), kopf.translate(-4, -9), kopf.translate(-1, -15), kopf.translate(2, -9.5), kopf.translate(6, -13), kopf.translate(4.6, -5.6)], true),
        pen.fill(const Color(0xFFE2B33C)));
  }

  static const _tau = Color(0xFFC4A871), _signal = Color(0xFFD2452F), _lack = Color(0xFFF1EDE2);

  /// Tau in Windungen um einen Punkt in Höhe [z].
  void _windungen(IsoPen pen, double u, double v, double z, List<double> radien) {
    for (final (i, r) in radien.indexed) {
      final o = pen.groundOval(u, v, z + i * 0.012, r);
      pen.c.drawOval(o.translate(0, 1.1), pen.stroke(shade(_tau, -0.55), 3.4));
      pen.c.drawOval(o, pen.stroke(shade(_tau, i.isEven ? 0 : -0.12), 2.7));
      pen.c.drawOval(o.translate(-0.3, -0.5), pen.stroke(withAlpha(shade(_tau, 0.45), 0.6), 0.7));
    }
  }

  /// Weißer Ständer mit kleinem Dach; der Ring hängt an einem Brett, darunter
  /// die Wurfleine.
  void _rettungsring(IsoPen pen) {
    pen.box(0.26, 0.22, 0.74, 0.58, 0, 0.05, const Color(0xFF7D848A));
    pen.box(0.44, 0.3, 0.56, 0.42, 0.05, 1.3, _lack);
    pen.box(0.2, 0.4, 0.8, 0.46, 0.62, 1.26, const Color(0xFF2F6FA3), top: const Color(0xFF5B94BF));
    pen.onFront(0.47, () {
      final c = pen.c;
      const m = Offset(0.5, 0.94);
      const r = 0.2, dick = 0.105;
      c.drawCircle(m.translate(0.02, -0.025), r, _strich(const Color(0x66000000), dick));
      c.drawCircle(m, r, _strich(shade(_signal, -0.35), dick + 0.012));
      c.drawCircle(m, r, _strich(_signal, dick));
      final feld = Rect.fromCircle(center: m, radius: r);
      for (var i = 0; i < 4; i++) {
        c.drawArc(feld, i * math.pi / 2 + 0.52, 0.52, false, _strich(_lack, dick)..strokeCap = StrokeCap.butt);
      }
      // Licht von oben auf dem Wulst, außen eine Leine in vier Bögen.
      c.drawArc(Rect.fromCircle(center: m, radius: r + 0.012), 0.5, 1.9, false, _strich(const Color(0x66FFFFFF), 0.028));
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2 + 0.78, b = a + math.pi / 2;
        final p0 = m + Offset(math.cos(a), math.sin(a)) * (r + 0.05), p1 = m + Offset(math.cos(b), math.sin(b)) * (r + 0.05);
        final k = m + Offset(math.cos((a + b) / 2), math.sin((a + b) / 2)) * (r + 0.13);
        c.drawPath(Path()..moveTo(p0.dx, p0.dy)..quadraticBezierTo(k.dx, k.dy, p1.dx, p1.dy), _strich(const Color(0xFFE6DCC2), 0.018));
      }
    });
    pen.box(0.14, 0.26, 0.86, 0.6, 1.3, 1.35, const Color(0xFF2F6FA3), top: const Color(0xFF6FA3CB));
    // Aufgeschossene Leine am Haken.
    final o = pen.p(0.5, 0.44, 0.38);
    pen.c.drawLine(pen.p(0.5, 0.44, 0.56), o.translate(0, -8), pen.stroke(DingPainter._stahl, 1.6));
    for (var i = 0; i < 3; i++) {
      pen.c.drawOval(Rect.fromCenter(center: o.translate(i * 1.1 - 1, i * 0.5), width: 13 - i * 1.6, height: 18 - i * 1.4), pen.stroke(shade(const Color(0xFFE08A3C), i * -0.12), 1.7));
    }
  }

  /// Steuerstand aus Mahagoni: Rad mit acht Griffen, obenauf der Kompass.
  void _steuerrad(IsoPen pen) {
    final holz = mix(pal.wood, const Color(0xFF7C3A22), 0.6);
    pen.box(0.2, 0.12, 0.8, 0.5, 0, 0.06, shade(holz, -0.45));
    pen.box(0.26, 0.14, 0.74, 0.44, 0.06, 0.92, holz);
    pen.box(0.22, 0.1, 0.78, 0.48, 0.92, 0.97, shade(holz, 0.2));
    pen.onFront(0.44, () {
      pen.c.drawRect(const Rect.fromLTRB(0.31, 0.12, 0.69, 0.4), _strich(shade(holz, -0.4), 0.015));
    });
    // Kompass unter seiner Haube.
    pen.cylinder(0.5, 0.28, 0.15, 0.97, 1.05, DingPainter._brass, top: const Color(0xFFF1EDE2));
    final k = pen.p(0.5, 0.28, 1.05);
    pen.c.drawLine(k.translate(-4, 0.8), k.translate(4, -0.8), pen.stroke(const Color(0xFFC0392B), 1.2));
    pen.c.drawOval(Rect.fromCenter(center: k, width: 13.6, height: 6.8), pen.stroke(shade(DingPainter._brass, -0.3), 1));
    pen.c.drawArc(Rect.fromCenter(center: k.translate(0, 1), width: 14, height: 19), math.pi, math.pi, false, pen.stroke(const Color(0x99DDEAF0), 1.4));
    // Welle und Rad.
    pen.c.drawLine(pen.p(0.5, 0.44, 0.66), pen.p(0.5, 0.64, 0.66), pen.stroke(shade(DingPainter._brass, -0.35), 5));
    pen.onFront(0.64, () {
      final c = pen.c;
      const m = Offset(0.5, 0.66);
      void rad(Offset d, Color dunkel, Color hell, bool glanz) {
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4 + 0.2, r = Offset(math.cos(a), math.sin(a));
          c.drawLine(m + d + r * 0.05, m + d + r * 0.3, _strich(hell, 0.034));
          c.drawLine(m + d + r * 0.31, m + d + r * 0.44, _strich(dunkel, 0.05));
          c.drawLine(m + d + r * 0.33, m + d + r * 0.43, _strich(hell, 0.034));
        }
        c.drawCircle(m + d, 0.27, _strich(dunkel, 0.095));
        c.drawCircle(m + d, 0.27, _strich(hell, 0.072));
        if (glanz) {
          c.drawCircle(m + d, 0.27, _strich(withAlpha(DingPainter._brass, 0.9), 0.016));
          c.drawArc(Rect.fromCircle(center: m + d, radius: 0.295), 0.5, 1.7, false, _strich(const Color(0x55FFFFFF), 0.014));
        }
        c.drawCircle(m + d, 0.075, Paint()..color = glanz ? DingPainter._brass : hell);
        if (glanz) c.drawCircle(m + d, 0.035, Paint()..color = shade(DingPainter._brass, -0.35));
      }

      const s = Color(0x55000000);
      rad(const Offset(0.03, -0.035), const Color(0x00000000), s, false);
      rad(Offset.zero, shade(holz, -0.45), shade(holz, 0.16), true);
    });
  }

  /// Gusseiserner Poller, das Tau liegt in Buchten herum.
  void _hafenpoller(IsoPen pen) {
    const eisen = Color(0xFF343C42);
    _windungen(pen, 0.52, 0.54, 0.02, const [0.42, 0.35, 0.28]);
    pen.oval(0.5, 0.5, 0.01, 0.24, pen.fill(const Color(0x66000000)));
    pen.cylinder(0.5, 0.5, 0.22, 0, 0.06, shade(eisen, -0.1));
    pen.cylinder(0.5, 0.5, 0.15, 0.06, 0.4, eisen);
    for (var i = 0; i < 4; i++) {
      final o = pen.groundOval(0.5, 0.5, 0.12 + i * 0.062, 0.18);
      pen.c.drawArc(o.translate(0, 1), -0.25, math.pi + 0.5, false, pen.stroke(shade(_tau, -0.55), 3.4));
      pen.c.drawArc(o, -0.25, math.pi + 0.5, false, pen.stroke(shade(_tau, i.isEven ? 0.04 : -0.1), 2.6));
    }
    pen.cylinder(0.5, 0.5, 0.15, 0.38, 0.46, eisen, rTop: 0.23);
    pen.cylinder(0.5, 0.5, 0.23, 0.46, 0.5, shade(eisen, 0.1), top: const Color(0xFFD6A93A));
    pen.oval(0.46, 0.46, 0.505, 0.1, pen.fill(const Color(0x44FFFFFF)));
  }

  /// Zwei flache Kisten übereinander, in der oberen liegen Fische auf Eis.
  void _fischkiste(IsoPen pen, Rng rng) {
    void kiste(double z, Color f) {
      pen.box(0.08, 0.14, 0.92, 0.84, z, z + 0.24, f, top: shade(f, -0.5));
      pen.onFront(0.84, () {
        final c = pen.c;
        for (var u = 0.18; u < 0.86; u += 0.17) {
          c.drawRRect(_rund(u, z + 0.05, u + 0.1, z + 0.15, 0.02), Paint()..color = shade(f, -0.42));
        }
        c.drawRect(Rect.fromLTRB(0.08, z + 0.2, 0.92, z + 0.24), Paint()..color = shade(f, 0.22));
      });
      pen.onSide(0.92, () => pen.c.drawRRect(_rund(0.38, z + 0.1, 0.6, z + 0.17, 0.03), Paint()..color = shade(f, -0.6)));
    }

    kiste(0, const Color(0xFF3B78A0));
    kiste(0.25, const Color(0xFFD98A3A));
    final c = pen.c;
    c.save();
    c.clipPath(Path()..addPolygon(pen.topQuad(0.13, 0.19, 0.87, 0.79, 0.485), true));
    pen.topRect(0.1, 0.15, 0.9, 0.83, 0.47, pen.fill(const Color(0xFFCFE3EA)));
    for (var i = 0; i < 46; i++) {
      final o = pen.p(0.14 + rng.nextDouble() * 0.72, 0.2 + rng.nextDouble() * 0.6, 0.475);
      c.drawRect(Rect.fromCenter(center: o, width: 2.6, height: 1.9), pen.fill(rng.chance(0.5) ? const Color(0xFFF7FCFD) : const Color(0xFFA9C8D4)));
    }
    for (final (v, s) in const [(0.3, 1.0), (0.45, -1.0), (0.6, 1.0), (0.73, -1.0)]) {
      _fisch(pen, 0.5 + (rng.nextDouble() - 0.5) * 0.08, v, 0.49, s);
    }
    c.restore();
    pen.c.drawPath(Path()..addPolygon(pen.topQuad(0.1, 0.16, 0.9, 0.82, 0.49), true), pen.stroke(shade(const Color(0xFFD98A3A), 0.2), 2));
  }

  void _fisch(IsoPen pen, double u, double v, double z, double s) {
    final c = pen.c;
    final o = pen.p(u, v, z), r = (pen.p(u + 1, v, z) - o) * s;
    Offset p(double l, double h) => o + r * l + Offset(0, -h * 42);
    final leib = Path()
      ..moveTo(p(0.3, 0).dx, p(0.3, 0).dy)
      ..quadraticBezierTo(p(0.1, 0.13).dx, p(0.1, 0.13).dy, p(-0.2, 0.012).dx, p(-0.2, 0.012).dy)
      ..lineTo(p(-0.31, 0.075).dx, p(-0.31, 0.075).dy)
      ..lineTo(p(-0.29, -0.06).dx, p(-0.29, -0.06).dy)
      ..lineTo(p(-0.2, -0.012).dx, p(-0.2, -0.012).dy)
      ..quadraticBezierTo(p(0.1, -0.12).dx, p(0.1, -0.12).dy, p(0.3, 0).dx, p(0.3, 0).dy)
      ..close();
    c.drawPath(leib.shift(const Offset(0.8, 1.4)), pen.fill(const Color(0x55304A55)));
    c.drawPath(leib, Paint()..shader = Gradient.linear(p(0, 0.08), p(0, -0.08), const [Color(0xFF4F6E80), Color(0xFFB9CBD3), Color(0xFFEFF5F6)], const [0, 0.5, 1]));
    c.drawCircle(p(0.22, 0.012), 1.3, pen.fill(const Color(0xFFF6F2DE)));
    c.drawCircle(p(0.22, 0.012), 0.7, pen.fill(DingPainter._dunkel));
    c.drawLine(p(0.14, 0.05), p(0.13, -0.045), pen.stroke(const Color(0x77425A66), 0.8));
  }

  /// Messingglocke an einem gebogenen Arm, am Klöppel ein Tau mit Quaste.
  void _schiffsglocke(IsoPen pen) {
    final holz = mix(pal.wood, const Color(0xFF7C3A22), 0.6), c = pen.c;
    pen.box(0.2, 0.2, 0.8, 0.6, 0, 0.08, shade(holz, -0.3));
    pen.box(0.26, 0.32, 0.4, 0.46, 0.08, 1.34, holz);
    pen.sphere(0.33, 0.39, 1.4, 0.075, DingPainter._brass);
    final a = pen.p(0.4, 0.39, 0.92), k = pen.p(0.66, 0.39, 0.98), b = pen.p(0.66, 0.39, 1.22), d = pen.p(0.4, 0.39, 1.24);
    c
      ..drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(k.dx, k.dy, b.dx, b.dy), pen.stroke(const Color(0xFF2B3237), 3))
      ..drawLine(d, pen.p(0.74, 0.39, 1.22), pen.stroke(const Color(0xFF2B3237), 4))
      ..drawLine(d.translate(0, -1), pen.p(0.74, 0.39, 1.22).translate(0, -1), pen.stroke(const Color(0xFF69757C), 1.2));
    // Glocke
    final o = pen.p(0.66, 0.42, 1.16);
    const w = 11.5, h = 23.0;
    final form = Path()
      ..moveTo(o.dx - w * 0.36, o.dy + 3)
      ..quadraticBezierTo(o.dx - w * 0.62, o.dy + h * 0.55, o.dx - w, o.dy + h)
      ..quadraticBezierTo(o.dx, o.dy + h + 6.5, o.dx + w, o.dy + h)
      ..quadraticBezierTo(o.dx + w * 0.62, o.dy + h * 0.55, o.dx + w * 0.36, o.dy + 3)
      ..quadraticBezierTo(o.dx, o.dy - 2.4, o.dx - w * 0.36, o.dy + 3)
      ..close();
    const messing = Color(0xFFD9AE4A);
    c
      ..drawPath(form.shift(const Offset(2, 1.6)), pen.fill(const Color(0x44000000)))
      ..drawPath(form, Paint()..shader = Gradient.linear(Offset(o.dx - w, 0), Offset(o.dx + w, 0), [shade(messing, -0.3), shade(messing, 0.5), messing, shade(messing, -0.5)], const [0, 0.3, 0.55, 1]))
      ..drawPath(Path()..moveTo(o.dx - w * 0.86, o.dy + h - 3.4)..quadraticBezierTo(o.dx, o.dy + h + 2.6, o.dx + w * 0.86, o.dy + h - 3.4), pen.stroke(shade(messing, -0.45), 1))
      ..drawPath(Path()..moveTo(o.dx - w * 0.5, o.dy + 7)..quadraticBezierTo(o.dx, o.dy + 10, o.dx + w * 0.5, o.dy + 7), pen.stroke(shade(messing, -0.4), 0.9))
      ..drawCircle(o, 2.6, pen.fill(const Color(0xFF2B3237)));
    // Tau mit Knoten
    final t = Offset(o.dx, o.dy + h + 3);
    c
      ..drawCircle(t, 2.2, pen.fill(const Color(0xFF3B3228)))
      ..drawLine(t, t.translate(0.6, 15), pen.stroke(shade(_tau, -0.5), 3.2))
      ..drawLine(t, t.translate(0.6, 15), pen.stroke(_tau, 2.2))
      ..drawCircle(t.translate(0.6, 9), 2.4, pen.fill(shade(_tau, 0.1)))
      ..drawPath(Path()..addPolygon([t.translate(-0.8, 15), t.translate(2, 15), t.translate(3.4, 21.5), t.translate(-2.2, 21.5)], true), pen.fill(shade(_tau, -0.08)));
  }

  /// Gefaltete Teppiche mit Fransen, jeder anders gemustert, obenauf eine Rolle.
  void _teppichstapel(IsoPen pen, Rng rng) {
    const farben = [(Color(0xFF7E2B32), Color(0xFFE2B65A)), (Color(0xFF27496B), Color(0xFFE6DCC4)), (Color(0xFF3F6B4C), Color(0xFFD98F4A)), (Color(0xFFB8803A), Color(0xFF5A2430)), (Color(0xFF5B3D62), Color(0xFFE2C7A0))];
    final start = rng.nextInt(farben.length), c = pen.c;
    var z = 0.0;
    for (var i = 0; i < 4; i++) {
      final (f, m) = farben[(start + i) % farben.length];
      final ein = i * 0.018 + rng.nextDouble() * 0.03, z1 = z + 0.105;
      final u0 = 0.06 + ein, u1 = 0.94 - ein, v0 = 0.12 + ein, v1 = 0.88 - ein * 0.6;
      // Fransen vorn, dann der gefaltete Teppich.
      for (var u = u0 + 0.02; u < u1; u += 0.034) {
        c.drawLine(pen.p(u, v1, z + 0.05), pen.p(u + 0.006, v1 + 0.045, z + 0.005), pen.stroke(const Color(0xFFE9DFC8), 0.9));
      }
      pen.box(u0, v0, u1, v1, z, z1, f);
      pen.onFront(v1, () {
        c.drawLine(Offset(u0, z + 0.052), Offset(u1, z + 0.052), _strich(shade(f, -0.55), 0.012));
        for (var u = u0 + 0.05; u < u1 - 0.03; u += 0.1) {
          for (final y in [z + 0.026, z + 0.079]) {
            c.drawPath(Path()..addPolygon([Offset(u, y), Offset(u + 0.03, y + 0.018), Offset(u + 0.06, y), Offset(u + 0.03, y - 0.018)], true), Paint()..color = m);
          }
        }
      });
      pen.onSide(u1, () {
        for (final y in [z + 0.026, z + 0.079]) {
          c.drawLine(Offset(v0 + 0.03, y), Offset(v1 - 0.03, y), _strich(shade(m, -0.25), 0.014));
        }
      });
      if (i == 3) {
        pen.topRect(u0 + 0.06, v0 + 0.06, u1 - 0.06, v1 - 0.06, z1, pen.fill(m));
        pen.topRect(u0 + 0.085, v0 + 0.085, u1 - 0.085, v1 - 0.085, z1, pen.fill(shade(f, 0.08)));
      }
      z = z1 + 0.004;
    }
    // Die Rolle: links sieht man den hellen Rücken, rechts die Spirale.
    final (f, m) = farben[(start + 4) % farben.length];
    const r = 0.13;
    final a = pen.p(0.14, 0.42, z + r * 0.95), b = pen.p(0.88, 0.42, z + r * 0.95);
    c
      ..drawLine(a.translate(1, 3), b.translate(1, 3), pen.stroke(const Color(0x55000000), r * 88)..strokeCap = StrokeCap.butt)
      ..drawLine(a, b, pen.stroke(shade(f, -0.3), r * 84)..strokeCap = StrokeCap.butt)
      ..drawLine(a.translate(-1, -2.4), b.translate(-1, -2.4), pen.stroke(shade(f, 0.12), r * 44)..strokeCap = StrokeCap.butt);
    for (var t = 0.12; t < 0.95; t += 0.16) {
      final o = Offset.lerp(a, b, t)!;
      c.drawLine(o.translate(-2.4, -5), o.translate(2.4, 4.6), pen.stroke(m, 2.2));
    }
    pen.onSide(0.88, () {
      final o = Offset(0.42, z + r);
      c.drawCircle(o, r, Paint()..color = const Color(0xFFCDBF9F));
      for (var i = 1; i <= 4; i++) {
        c.drawCircle(o, r * i / 4.4, _strich(i.isEven ? f : shade(f, -0.35), 0.014));
      }
    });
  }
}
