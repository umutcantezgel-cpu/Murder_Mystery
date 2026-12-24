part of 'ding_painter.dart';

/// Was in der Schule steht: Schultische mit Stuhl, Tafel, Kopierer, Postfächer,
/// Sprungkasten, Sprossenwand, Matten, Landkarten und das Fernrohr der Sternwarte.
///
/// Auf Tafel, Karten und Zetteln stehen nur Striche, keine Schrift.
extension Schule on DingPainter {
  static const _ahorn = Color(0xFFD9B380), _tafelgruen = Color(0xFF2F5B49), _stufengelb = Color(0xFFF2C230), _blech = Color(0xFFCBD2D6), _matte = Color(0xFF2E68A8);

  /// So viel ragt die Zeichnung über die eigene Kachel hinaus: seitlich
  /// (Bildpunkte) und nach oben (Kachelhöhen).
  static (double, double) ueberstand(String gestalt) => switch (gestalt) {
        'schul_platte' => (40, 0.4),
        'schul_teleskop' => (52, 0.8),
        'schul_korb' => (26, 0.4),
        'schul_matten' => (18, 0.3),
        _ => (12, 0.3),
      };

  bool schule(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'schul_tisch':
        _schultisch(pen, p.x * 3 + p.y, rng);
      case 'schul_tafel':
        _schultafel(pen, rng);
      case 'schul_kopierer':
        _kopierer(pen);
      case 'schul_faecher':
        _postfaecher(pen, rng);
      case 'schul_kasten':
        _sprungkasten(pen, 0.78);
      case 'schul_kasten_klein':
        _sprungkasten(pen, 0.44);
      case 'schul_sprossen':
        _sprossenwand(pen);
      case 'schul_matten':
        _mattenwagen(pen);
      case 'schul_korb':
        _basketballkorb(pen);
      case 'schul_landkarte':
        _wandkarte(pen, p.x);
      case 'schul_platte':
        _tischtennis(pen);
      case 'schul_versuch':
        _versuchstisch(pen, p.x % 3);
      case 'schul_globus':
        _globus(pen);
      case 'schul_teleskop':
        _teleskop(pen);
      case 'schul_sternkarte':
        _sternkarte(pen, rng);
      case 'schul_kurbel':
        _kuppelkurbel(pen);
      case 'schul_stufen':
        _gelbeStufen(pen);
      case 'schul_papierkorb':
        _papierkorb(pen, rng);
      case 'schul_fotowand':
        _fotowand(pen, rng);
      case 'schul_uhr':
        _wanduhr(pen);
      case 'schul_mensatisch':
        _mensatisch(pen, p.x);
      default:
        return false;
    }
    return true;
  }

  /// Einzeltisch mit Stahlbeinen, dahinter der Stuhl; darauf Heft und Mäppchen.
  void _schultisch(IsoPen pen, int nr, Rng rng) {
    const farben = [Color(0xFFD2482F), Color(0xFF3D6FB4), Color(0xFF3C9A5F), Color(0xFFE08A3C), Color(0xFF6B5AA8), Color(0xFFD987A5), Color(0xFFB07A2E)];
    final bein = pen.stroke(const Color(0xFF6A747C), 1.7);
    for (final (u, v) in const [(0.12, 0.12), (0.88, 0.12), (0.12, 0.52), (0.88, 0.52)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(u, v, 0.42), bein);
    }
    pen.box(0.06, 0.06, 0.94, 0.58, 0.42, 0.47, _ahorn, top: shade(_ahorn, 0.16));
    // Heft, Stift, Mäppchen.
    final f = farben[nr % farben.length];
    final x = 0.16 + rng.nextDouble() * 0.12;
    pen.topRect(x, 0.2, x + 0.3, 0.46, 0.475, pen.fill(const Color(0xFFF6F2E6)));
    pen.topRect(x, 0.2, x + 0.02, 0.46, 0.476, pen.fill(const Color(0xFFB9C7D6)));
    for (var i = 0; i < 3; i++) {
      pen.c.drawLine(pen.p(x + 0.05, 0.26 + i * 0.06, 0.477), pen.p(x + 0.24, 0.26 + i * 0.06, 0.477), pen.stroke(const Color(0x884A5A78), 0.6));
    }
    pen.box(0.62, 0.18, 0.84, 0.28, 0.47, 0.53, f);
    pen.c.drawLine(pen.p(0.6, 0.38, 0.48), pen.p(0.76, 0.46, 0.48), pen.stroke(farben[(nr + 3) % farben.length], 1.4));
    // Stuhl, die Lehne zum Betrachter.
    for (final (u, v) in const [(0.3, 0.66), (0.7, 0.66), (0.3, 0.94), (0.7, 0.94)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(u, v, v > 0.9 ? 0.62 : 0.27), bein);
    }
    pen.box(0.27, 0.64, 0.73, 0.94, 0.26, 0.29, shade(_ahorn, -0.08));
    pen.box(0.27, 0.92, 0.73, 0.96, 0.44, 0.64, shade(_ahorn, -0.02));
  }

  /// Ein Flügel der Wandtafel, darunter die Ablage mit Kreide und Schwamm.
  void _schultafel(IsoPen pen, Rng rng) {
    pen.box(-0.01, 0.02, 1.01, 0.12, 0.5, 1.42, const Color(0xFFB9A277));
    pen.onFront(0.12, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.02, 0.55, 0.98, 1.38), Paint()..color = _tafelgruen);
      c.drawRect(const Rect.fromLTRB(0.02, 0.55, 0.98, 1.38), Paint()..shader = Gradient.linear(const Offset(0, 1.38), const Offset(1, 0.55), const [Color(0x22FFFFFF), Color(0x00FFFFFF), Color(0x22000000)], const [0, 0.45, 1]));
      // Wischspuren und ein paar Reste Kreide.
      for (var i = 0; i < 4; i++) {
        final z = 0.7 + i * 0.17;
        c.drawArc(Rect.fromLTRB(0.05, z - 0.14, 0.95, z + 0.12), 3.5, 2.2, false, _strich(const Color(0x16FFFFFF), 0.09));
      }
      for (var i = 0; i < 3; i++) {
        final z = 1.22 - i * 0.16, u = 0.14 + rng.nextDouble() * 0.1;
        c.drawLine(Offset(u, z), Offset(u + 0.2 + rng.nextDouble() * 0.35, z + 0.01), _strich(const Color(0x99F4F1E4), 0.018));
      }
    });
    pen.box(0.02, 0.1, 0.98, 0.24, 0.48, 0.52, const Color(0xFFB9A277));
    pen.box(0.62, 0.13, 0.8, 0.21, 0.52, 0.58, const Color(0xFFE7C24A));
    for (final u in const [0.2, 0.28]) {
      pen.c.drawLine(pen.p(u, 0.16, 0.535), pen.p(u + 0.06, 0.19, 0.535), pen.stroke(const Color(0xFFF7F4EA), 1.6));
    }
  }

  /// Großer Kopierer mit Klappe, Fächern und einem Blatt in der Ausgabe.
  void _kopierer(IsoPen pen) {
    const g = Color(0xFFDFE2E0);
    pen.box(0.06, 0.1, 0.94, 0.8, 0, 0.72, g);
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final z in const [0.06, 0.24, 0.42]) {
        c.drawRect(Rect.fromLTRB(0.11, z, 0.89, z + 0.15), Paint()..color = shade(g, -0.12));
        c.drawRect(Rect.fromLTRB(0.4, z + 0.09, 0.6, z + 0.12), Paint()..color = const Color(0xFF59626A));
      }
    });
    pen.box(0.06, 0.12, 0.7, 0.8, 0.72, 0.8, shade(g, -0.34));
    pen.box(0.04, 0.08, 0.72, 0.78, 0.8, 0.88, shade(g, 0.12));
    pen.box(0.74, 0.14, 0.94, 0.8, 0.72, 0.84, shade(g, -0.1));
    pen.topRect(0.77, 0.3, 0.91, 0.5, 0.841, pen.fill(const Color(0xFF7FD0C4)));
    pen.topRect(0.8, 0.6, 0.88, 0.68, 0.841, pen.fill(const Color(0xFF3C9A5F)));
    // Ausgabe an der Seite, darauf ein Bogen in Übergröße.
    pen.poly([pen.p(0.94, 0.2, 0.52), pen.p(1.16, 0.2, 0.58), pen.p(1.16, 0.7, 0.58), pen.p(0.94, 0.7, 0.52)], pen.fill(shade(g, -0.25)));
    pen.poly([pen.p(0.94, 0.24, 0.55), pen.p(1.13, 0.24, 0.6), pen.p(1.13, 0.66, 0.6), pen.p(0.94, 0.66, 0.55)], pen.fill(const Color(0xFFFBFAF4)));
  }

  /// Regal mit zwanzig offenen Fächern, in jedem ein wenig Papier.
  void _postfaecher(IsoPen pen, Rng rng) {
    final holz = mix(pal.wood, _ahorn, 0.7);
    pen.box(0.02, 0.06, 0.98, 0.5, 0, 1.5, holz);
    pen.onFront(0.5, () {
      final c = pen.c;
      for (var i = 0; i < 6; i++) {
        for (var k = 0; k < 3; k++) {
          final r = Rect.fromLTRB(0.07 + k * 0.295, 0.1 + i * 0.225, 0.07 + k * 0.295 + 0.265, 0.1 + i * 0.225 + 0.19);
          c.drawRect(r, Paint()..color = shade(holz, -0.62));
          final n = rng.nextInt(4);
          for (var b = 0; b < n; b++) {
            c.drawRect(Rect.fromLTRB(r.left + 0.02, r.top + 0.01 + b * 0.026, r.right - 0.02 - rng.nextDouble() * 0.05, r.top + 0.03 + b * 0.026), Paint()..color = shade(const Color(0xFFF1ECDD), -0.1 * rng.nextDouble()));
          }
          c.drawRect(Rect.fromLTRB(r.left + 0.05, r.bottom + 0.006, r.right - 0.05, r.bottom + 0.028), Paint()..color = const Color(0xFFF4F0E2));
        }
      }
    });
  }

  /// Sprungkasten aus Holz, oben gepolstert.
  void _sprungkasten(IsoPen pen, double hoch) {
    final holz = shade(_ahorn, -0.08);
    final n = (hoch / 0.16).round();
    for (var i = 0; i < n; i++) {
      final z = i * hoch / n, rein = i * 0.022;
      pen.box(0.02 + rein, 0.2 + rein, 0.98 - rein, 0.84 - rein, z + 0.008, z + hoch / n, i.isEven ? holz : shade(holz, 0.06));
      pen.onFront(0.84 - rein, () {
        final m = z + hoch / n * 0.55;
        pen.c.drawRRect(_rund(0.4, m - 0.025, 0.6, m + 0.025, 0.025), Paint()..color = shade(holz, -0.6));
      });
    }
    final rein = n * 0.022;
    pen.box(0.0 + rein, 0.18 + rein, 1.0 - rein, 0.86 - rein, hoch, hoch + 0.1, const Color(0xFF8A5230), top: const Color(0xFFB37245));
  }

  /// Sprossen an zwei Holmen vor der Wand.
  void _sprossenwand(IsoPen pen) {
    for (final u in const [0.02, 0.92]) {
      pen.box(u, 0.04, u + 0.06, 0.16, 0, 1.62, shade(_ahorn, -0.12));
    }
    for (var i = 0; i < 11; i++) {
      final z = 0.12 + i * 0.138;
      pen.c.drawLine(pen.p(0.06, 0.18, z).translate(0, 1.4), pen.p(0.96, 0.18, z).translate(0, 1.4), pen.stroke(const Color(0x55000000), 2));
      pen.c.drawLine(pen.p(0.06, 0.18, z), pen.p(0.96, 0.18, z), pen.stroke(shade(_ahorn, 0.05), 2.4));
      pen.c.drawLine(pen.p(0.06, 0.18, z).translate(0, -0.7), pen.p(0.96, 0.18, z).translate(0, -0.7), pen.stroke(shade(_ahorn, 0.4), 0.7));
    }
  }

  /// Rollwagen mit fünf blauen Matten.
  void _mattenwagen(IsoPen pen) {
    for (final (u, v) in const [(0.12, 0.84), (0.9, 0.84), (0.9, 0.2)]) {
      pen.c.drawCircle(pen.p(u, v, 0.05), 2.6, pen.fill(const Color(0xFF2B3036)));
    }
    pen.box(-0.04, 0.1, 1.04, 0.92, 0.08, 0.13, const Color(0xFF7D868D));
    for (var i = 0; i < 5; i++) {
      final d = i.isEven ? 0.0 : 0.025;
      pen.box(-0.08 + d, 0.08, 1.06 - d, 0.94, 0.13 + i * 0.1, 0.225 + i * 0.1, i.isEven ? _matte : shade(_matte, 0.1), top: shade(_matte, 0.18));
    }
    for (final u in const [0.2, 0.78]) {
      pen.onFront(0.94, () => pen.c.drawRect(Rect.fromLTRB(u - 0.05, 0.56, u + 0.05, 0.59), Paint()..color = const Color(0xFFE9E3D0)));
    }
    pen.c.drawPath(Path()..addPolygon([pen.p(-0.02, 0.14, 0.1), pen.p(-0.02, 0.14, 0.95), pen.p(-0.02, 0.88, 0.95), pen.p(-0.02, 0.88, 0.1)], false), pen.stroke(const Color(0xFF9AA3AA), 2.2));
  }

  /// Basketballkorb auf einem Mast.
  void _basketballkorb(IsoPen pen) {
    pen.box(0.3, 0.1, 0.7, 0.5, 0, 0.1, const Color(0xFF59616A));
    pen.box(0.45, 0.25, 0.55, 0.35, 0.1, 1.9, const Color(0xFF7D868D));
    pen.box(0.02, 0.46, 0.98, 0.5, 1.42, 2.02, const Color(0xFFF4F1E6));
    pen.onFront(0.5, () {
      pen.c.drawRect(const Rect.fromLTRB(0.03, 1.43, 0.97, 2.01), _strich(const Color(0xFFD2452F), 0.035));
      pen.c.drawRect(const Rect.fromLTRB(0.34, 1.52, 0.66, 1.76), _strich(const Color(0xFFD2452F), 0.028));
    });
    final ring = pen.groundOval(0.5, 0.74, 1.5, 0.2);
    final netz = pen.stroke(const Color(0xCCF7F4EA), 0.8);
    for (var i = 0; i <= 8; i++) {
      final a = math.pi * i / 8, o = ring.center + Offset(math.cos(a) * ring.width / 2, math.sin(a) * ring.height / 2);
      pen.c.drawLine(o, Offset(ring.center.dx + math.cos(a + 0.25) * ring.width * 0.3, ring.center.dy + 13 + math.sin(a) * 2), netz);
      pen.c.drawLine(o, Offset(ring.center.dx + math.cos(a - 0.25) * ring.width * 0.3, ring.center.dy + 13 + math.sin(a) * 2), netz);
    }
    pen.c.drawOval(ring, pen.stroke(const Color(0xFFE0632F), 2.2));
  }

  /// Hängende Wandkarte mit Leisten; Meer, Land und ein Fluss, keine Namen.
  void _wandkarte(IsoPen pen, int art) {
    for (final u in const [0.12, 0.84]) {
      pen.box(u, 0.12, u + 0.04, 0.16, 0, 1.6, const Color(0xFF6A5236));
    }
    pen.onFront(0.18, () {
      final c = pen.c;
      const r = Rect.fromLTRB(0.04, 0.42, 0.96, 1.52);
      c.drawRect(r, Paint()..color = const Color(0xFFBFD9DE));
      c.save();
      c.clipRect(r);
      final land = Path();
      for (final (i, (x, z)) in (art.isEven ? const [(0.0, 0.42), (0.2, 0.86), (0.3, 1.1), (0.52, 1.16), (0.62, 1.4), (1.0, 1.3), (1.0, 0.42)] : const [(0.18, 0.6), (0.14, 0.95), (0.34, 1.3), (0.6, 1.36), (0.84, 1.1), (0.78, 0.7), (0.5, 0.52)]).indexed) {
        i == 0 ? land.moveTo(x, z) : land.lineTo(x, z);
      }
      land.close();
      c.drawPath(land, Paint()..color = const Color(0xFFE2CF9A));
      c.drawPath(land, _strich(const Color(0xFF8C7A4E), 0.014)..strokeJoin = StrokeJoin.round);
      c.drawPath(Path()..moveTo(0.3, 1.1)..quadraticBezierTo(0.5, 0.9, 0.46, 0.75)..quadraticBezierTo(0.52, 0.62, 0.72, 0.6), _strich(const Color(0xFF5E9DB5), 0.022));
      for (final (x, z) in const [(0.46, 0.76), (0.66, 1.05), (0.56, 0.62)]) {
        c.drawCircle(Offset(x, z), 0.02, Paint()..color = const Color(0xFFC4462F));
      }
      c.restore();
      c.drawRect(r, _strich(const Color(0xFFF4EFDF), 0.03));
    });
    pen.box(0.0, 0.15, 1.0, 0.2, 1.5, 1.56, const Color(0xFF6A4326));
    pen.box(0.0, 0.15, 1.0, 0.2, 0.38, 0.43, const Color(0xFF6A4326));
  }

  /// Tischtennisplatte aus Beton mit einem Netz aus Blech.
  void _tischtennis(IsoPen pen) {
    const beton = Color(0xFFA9ADA9);
    pen.worldBox(-0.3, 0.24, 0.0, 0.76, 0, 0.44, shade(beton, -0.24));
    pen.worldBox(1.0, 0.24, 1.3, 0.76, 0, 0.44, shade(beton, -0.24));
    pen.worldBox(-0.6, 0.02, 1.6, 0.98, 0.44, 0.52, beton, top: const Color(0xFF4E7F6B));
    final l = pen.stroke(const Color(0xCCF4F1E6), 1.1);
    pen.c.drawPath(Path()..addPolygon([pen.w(-0.55, 0.07, 0.522), pen.w(1.55, 0.07, 0.522), pen.w(1.55, 0.93, 0.522), pen.w(-0.55, 0.93, 0.522)], true), l);
    pen.c.drawLine(pen.w(-0.55, 0.5, 0.522), pen.w(1.55, 0.5, 0.522), l);
    pen.poly([pen.w(0.5, 0.0, 0.52), pen.w(0.5, 1.0, 0.52), pen.w(0.5, 1.0, 0.7), pen.w(0.5, 0.0, 0.7)], pen.fill(const Color(0xDD8C969C)));
    pen.c.drawLine(pen.w(0.5, 0.0, 0.7), pen.w(0.5, 1.0, 0.7), pen.stroke(const Color(0xFFE6EAEC), 1.4));
  }

  /// Versuchstisch: Kugelpendel, Magnet oder Balkenwaage.
  void _versuchstisch(IsoPen pen, int art) {
    pen.box(0, 0.14, 1, 0.86, 0, 0.56, const Color(0xFF8FA0A5));
    pen.box(-0.01, 0.1, 1.01, 0.9, 0.56, 0.62, const Color(0xFF39424A), top: const Color(0xFF515C65));
    final stab = pen.stroke(DingPainter._chrom, 1.8);
    switch (art) {
      case 0:
        // Kugelstoßpendel, die erste Kugel schwingt.
        for (final v in const [0.36, 0.62]) {
          pen.c.drawPath(Path()..addPolygon([pen.p(0.18, v, 0.62), pen.p(0.18, v, 1.04), pen.p(0.82, v, 1.04), pen.p(0.82, v, 0.62)], false), stab);
        }
        for (var i = 0; i < 5; i++) {
          final schwung = i == 0;
          final o = pen.p(schwung ? 0.16 : 0.32 + i * 0.09, 0.49, schwung ? 0.82 : 0.74);
          for (final v in const [0.36, 0.62]) {
            pen.c.drawLine(pen.p(0.32 + i * 0.09, v, 1.04), o, pen.stroke(const Color(0x99E6EAEC), 0.6));
          }
          pen.c.drawCircle(o, 3.2, pen.fill(const Color(0xFF98A2A9)));
          pen.c.drawCircle(o.translate(-0.9, -1), 1.1, pen.fill(const Color(0xDDFFFFFF)));
        }
      case 1:
        final o = pen.p(0.5, 0.5, 0.7);
        final bogen = Rect.fromCenter(center: o.translate(0, -5), width: 20, height: 20);
        pen.c.drawArc(bogen, math.pi, math.pi, false, pen.stroke(const Color(0xFFC4342B), 6)..strokeCap = StrokeCap.butt);
        for (final s in const [-1.0, 1.0]) {
          pen.c.drawLine(o.translate(10 * s, -5), o.translate(10 * s, 1), pen.stroke(const Color(0xFFC4342B), 6)..strokeCap = StrokeCap.butt);
          pen.c.drawLine(o.translate(10 * s, 1), o.translate(10 * s, 5), pen.stroke(const Color(0xFFD9DEE1), 6)..strokeCap = StrokeCap.butt);
        }
      default:
        pen.box(0.38, 0.4, 0.62, 0.6, 0.62, 0.66, DingPainter._brass);
        pen.c.drawLine(pen.p(0.5, 0.5, 0.66), pen.p(0.5, 0.5, 1.06), pen.stroke(DingPainter._brass, 2.4));
        pen.c.drawLine(pen.p(0.16, 0.5, 1.0), pen.p(0.84, 0.5, 1.08), pen.stroke(DingPainter._brass, 1.8));
        for (final (u, z) in const [(0.16, 1.0), (0.84, 1.08)]) {
          final o = pen.p(u, 0.5, z), s = o.translate(0, 13);
          pen.c.drawLine(o, s.translate(-5, 0), pen.stroke(DingPainter._brass, 0.7));
          pen.c.drawLine(o, s.translate(5, 0), pen.stroke(DingPainter._brass, 0.7));
          pen.c.drawArc(Rect.fromCenter(center: s, width: 12, height: 8), 0, math.pi, true, pen.fill(shade(DingPainter._brass, -0.1)));
        }
    }
  }

  /// Globus auf einem Hocker.
  void _globus(IsoPen pen) {
    _beine(pen, 0.24, 0.24, 0.7, 0.7, 0.34, pal.darkWood);
    pen.box(0.2, 0.2, 0.8, 0.8, 0.34, 0.4, pal.wood);
    pen.cylinder(0.5, 0.5, 0.15, 0.4, 0.45, DingPainter._brass);
    pen.sphere(0.5, 0.5, 0.74, 0.27, const Color(0xFF4F93B8));
    final o = pen.p(0.5, 0.5, 0.74), r = 0.27 * IsoPen.rx;
    pen.c.save();
    pen.c.clipPath(Path()..addOval(Rect.fromCenter(center: o, width: r * 2, height: r * 1.8)));
    for (final (dx, dy, w, h) in const [(-0.4, -0.3, 0.7, 0.5), (0.35, 0.05, 0.5, 0.9), (-0.25, 0.55, 0.45, 0.4)]) {
      pen.c.drawOval(Rect.fromCenter(center: o + Offset(dx * r, dy * r), width: w * r, height: h * r), pen.fill(const Color(0xCC8FB36A)));
    }
    pen.c.restore();
    pen.c.drawArc(Rect.fromCenter(center: o, width: r * 2.36, height: r * 2.3), -1.9, math.pi * 1.05, false, pen.stroke(DingPainter._brass, 1.9));
  }

  /// Großes Fernrohr auf einem gemauerten Sockel, schräg in den Himmel.
  void _teleskop(IsoPen pen) {
    pen.box(0.14, 0.14, 0.86, 0.86, 0, 0.12, const Color(0xFF8C8172));
    pen.box(0.26, 0.26, 0.74, 0.74, 0.12, 0.8, const Color(0xFFA79A86));
    pen.cylinder(0.5, 0.5, 0.15, 0.8, 1.06, const Color(0xFF4E565E));
    // Gegengewicht, Achse, Tubus.
    final m = pen.p(0.5, 0.5, 1.2);
    pen.c.drawLine(m, m.translate(15, 15), pen.stroke(const Color(0xFF5E676F), 3.4));
    pen.c.drawCircle(m.translate(16, 16), 6, pen.fill(const Color(0xFF39424A)));
    final hinten = m.translate(27, 17), vorn = m.translate(-40, -34);
    final r = (vorn - hinten) / (vorn - hinten).distance, n = Offset(-r.dy, r.dx);
    void rohr(Offset a, Offset b, double breit, Color f) {
      final q = [a + n * breit, b + n * breit, b - n * breit, a - n * breit];
      pen.poly(q, Paint()..shader = Gradient.linear(a + n * breit, a - n * breit, [shade(f, -0.42), shade(f, 0.05), shade(f, 0.45), shade(f, 0.02)], const [0, 0.4, 0.75, 1]));
    }

    rohr(hinten, vorn, 8.5, const Color(0xFFD9D3C2));
    rohr(vorn - r * 9, vorn, 10, const Color(0xFF3E6E8E));
    rohr(hinten, hinten + r * 6, 9.2, const Color(0xFF3E6E8E));
    rohr(hinten - r * 9, hinten, 3.6, DingPainter._brass);
    rohr(m + n * -13 - r * 14, m + n * -13 + r * 16, 2.4, const Color(0xFF39424A));
    pen.c.drawCircle(m, 5.4, pen.fill(DingPainter._brass));
    pen.c.drawCircle(m, 2.6, pen.fill(shade(DingPainter._brass, -0.45)));
  }

  /// Auf die Wand gemalter Himmel: Sterne, dünne Linien, am Rand kleine Schilder.
  void _sternkarte(IsoPen pen, Rng rng) {
    pen.box(0, 0.04, 1, 0.1, 0.36, 1.62, const Color(0xFF6A5236));
    pen.onFront(0.1, () {
      final c = pen.c;
      const r = Rect.fromLTRB(0.03, 0.4, 0.97, 1.58);
      c.drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF14264A), Color(0xFF27406E)]));
      Offset? vor;
      for (var i = 0; i < 14; i++) {
        final o = Offset(0.1 + rng.nextDouble() * 0.8, 0.5 + rng.nextDouble() * 0.98);
        if (vor != null && i % 4 != 0) c.drawLine(vor, o, _strich(const Color(0x66C9D8F2), 0.008));
        c.drawCircle(o, 0.014 + rng.nextDouble() * 0.014, Paint()..color = const Color(0xFFFFF3C9));
        vor = o;
        if (i.isEven) c.drawRect(Rect.fromLTWH(o.dx + 0.03, o.dy - 0.012, 0.09, 0.024), Paint()..color = const Color(0x99F4EFDF));
      }
    });
  }

  /// Handrad mit Kette, das die Kuppel öffnet.
  void _kuppelkurbel(IsoPen pen) {
    pen.box(0.3, 0.2, 0.7, 0.5, 0, 0.9, const Color(0xFF5E6468));
    pen.box(0.26, 0.16, 0.74, 0.54, 0.9, 0.96, const Color(0xFF8A5230));
    pen.onFront(0.56, () {
      final c = pen.c;
      const m = Offset(0.5, 0.62);
      c.drawCircle(m.translate(0.03, -0.03), 0.3, _strich(const Color(0x55000000), 0.07));
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3 + 0.3;
        c.drawLine(m, m + Offset(math.cos(a), math.sin(a)) * 0.3, _strich(const Color(0xFFA2542E), 0.036));
      }
      c.drawCircle(m, 0.3, _strich(const Color(0xFFA2542E), 0.07));
      c.drawCircle(m, 0.07, Paint()..color = DingPainter._brass);
      c.drawCircle(m + const Offset(0.21, 0.21), 0.05, Paint()..color = const Color(0xFF2B2622));
    });
    for (var i = 0; i < 9; i++) {
      pen.c.drawOval(Rect.fromCenter(center: pen.p(0.5, 0.35, 1.0 + i * 0.09), width: i.isEven ? 3.4 : 1.8, height: 4.4), pen.stroke(const Color(0xFF9AA3AA), 1));
    }
  }

  /// Fünf Stufen; jede Kante ist frisch gelb gestrichen.
  void _gelbeStufen(IsoPen pen) {
    const stein = Color(0xFFB5AE9E);
    for (var i = 4; i >= 0; i--) {
      final v0 = 0.02, v1 = 0.2 + (4 - i) * 0.19, z = 0.12 * (i + 1);
      pen.box(0.02, v0, 0.98, v1, 0.12 * i, z, stein, top: shade(stein, 0.16));
      pen.topRect(0.02, v1 - 0.06, 0.98, v1, z + 0.002, pen.fill(_stufengelb));
      pen.onFront(v1, () => pen.c.drawRect(Rect.fromLTRB(0.02, z - 0.035, 0.98, z), Paint()..color = shade(_stufengelb, -0.12)));
    }
  }

  /// Drahtkorb voller zerknüllter Zettel.
  void _papierkorb(IsoPen pen, Rng rng) {
    pen.cylinder(0.5, 0.5, 0.24, 0, 0.42, const Color(0xFF59626A), top: const Color(0xFF2B3036), rTop: 0.3);
    for (var i = 0; i < 9; i++) {
      final o = pen.p(0.34 + rng.nextDouble() * 0.32, 0.34 + rng.nextDouble() * 0.32, 0.42 + rng.nextDouble() * 0.12);
      pen.c.drawCircle(o, 3.4 + rng.nextDouble() * 1.4, pen.fill(shade(const Color(0xFFF1ECDD), -0.16 * rng.nextDouble())));
      pen.c.drawLine(o.translate(-1.6, -0.6), o.translate(1.4, 1), pen.stroke(const Color(0x66808890), 0.7));
    }
    for (final (u, v) in const [(1.02, 0.8), (0.1, 1.0)]) {
      pen.c.drawCircle(pen.p(u, v, 0.05), 3, pen.fill(const Color(0xFFE9E3D0)));
    }
  }

  /// Zwölf gerahmte Klassenfotos: Reihen aus kleinen Köpfen.
  void _fotowand(IsoPen pen, Rng rng) {
    pen.onFront(0.04, () {
      final c = pen.c;
      for (var i = 0; i < 4; i++) {
        for (var k = 0; k < 3; k++) {
          final r = Rect.fromLTWH(0.03 + k * 0.325, 0.36 + i * 0.32, 0.29, 0.27);
          c.drawRect(r.translate(0.012, -0.015), Paint()..color = const Color(0x55000000));
          c.drawRect(r, Paint()..color = const [Color(0xFF6A4326), Color(0xFF2B2622), Color(0xFF9A7A3E)][(i + k) % 3]);
          final f = r.deflate(0.025);
          c.drawRect(f, Paint()..color = i < 2 ? const Color(0xFFD9C7A2) : const Color(0xFFB9C9CE));
          for (var z = 0; z < 2; z++) {
            for (var n = 0; n < 6; n++) {
              final o = Offset(f.left + 0.024 + n * 0.038, f.top + 0.06 + z * 0.075);
              c.drawRect(Rect.fromCenter(center: o.translate(0, -0.03), width: 0.032, height: 0.04), Paint()..color = [const Color(0xFF4A5F86), const Color(0xFFA8452F), const Color(0xFF3C7A5F), const Color(0xFF8A7A52)][rng.nextInt(4)]);
              c.drawCircle(o, 0.014, Paint()..color = const Color(0xFFE4B997));
            }
          }
        }
      }
    });
  }

  /// Runde Uhr an der Wand.
  void _wanduhr(IsoPen pen) {
    pen.onFront(0.05, () => pen.c.drawCircle(const Offset(0.53, 1.13), 0.37, Paint()..color = const Color(0x66000000)));
    pen.onFront(0.08, () => pen.c.drawCircle(const Offset(0.5, 1.16), 0.37, Paint()..color = const Color(0xFF2B3036)));
    pen.onFront(0.1, () {
      final c = pen.c;
      const m = Offset(0.5, 1.16);
      c.drawCircle(m, 0.32, Paint()..color = const Color(0xFFFBF8EE));
      for (var i = 0; i < 12; i++) {
        final r = Offset(math.sin(i * math.pi / 6), math.cos(i * math.pi / 6));
        c.drawLine(m + r * (i % 3 == 0 ? 0.22 : 0.26), m + r * 0.29, _strich(const Color(0xFF2B3036), i % 3 == 0 ? 0.034 : 0.018));
      }
      c.drawLine(m, m + const Offset(-0.13, 0.05), _strich(const Color(0xFF2B3036), 0.04));
      c.drawLine(m, m + const Offset(0.03, 0.23), _strich(const Color(0xFF2B3036), 0.026));
      c.drawCircle(m, 0.03, Paint()..color = const Color(0xFFC4462F));
    });
  }

  /// Langer Tisch mit heller Platte, darauf Tablett und Teller.
  void _mensatisch(IsoPen pen, int nr) {
    final bein = pen.stroke(const Color(0xFF6A747C), 2);
    for (final (u, v) in const [(0.1, 0.16), (0.9, 0.16), (0.1, 0.84), (0.9, 0.84)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(u, v, 0.42), bein);
    }
    pen.box(0, 0.08, 1, 0.92, 0.42, 0.47, const Color(0xFFE7E2D2), top: const Color(0xFFF3EFE2));
    pen.box(0.2, 0.28, 0.78, 0.7, 0.47, 0.49, nr.isEven ? const Color(0xFFD77B3A) : const Color(0xFF3C8A7A));
    pen.oval(0.46, 0.5, 0.5, 0.17, pen.fill(const Color(0xFFFBFAF4)));
    pen.oval(0.46, 0.5, 0.505, 0.11, pen.fill(nr.isEven ? const Color(0xFFE0A33C) : const Color(0xFF9DB35A)));
    pen.box(0.66, 0.36, 0.73, 0.43, 0.49, 0.58, _blech);
  }
}
