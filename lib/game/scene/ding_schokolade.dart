part of 'ding_painter.dart';

/// Dinge aus der Schokoladenfabrik: Kupferkessel, Laufband, Nikolausregal, Marzipanschloss.
extension _Schokolade on DingPainter {
  static const _dunkle = Color(0xFF4A2616);
  static const _milch = Color(0xFF7E4A2A);
  static const _kupfer = Color(0xFFB9693B);
  static const _marmor = Color(0xFFE6E1D8);
  static const _marzipan = Color(0xFFF0DCB0);
  static const _himbeer = Color(0xFFC2456B);
  static const _minze = Color(0xFF9FD8BC);
  static const _eisen = Color(0xFF4B5056);
  static const _leinen = Color(0xFFEFEAE0);
  static const _tannen = Color(0xFF2F6B4C);

  bool schokolade(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'schoko_kessel':
        _schokokessel(pen);
      case 'schoko_rad':
        _schokorad(pen);
      case 'schoko_kohlen':
        _kohlen(pen, rng);
      case 'schoko_bretter':
        _bretterwand(pen, rng);
      case 'schoko_hahn':
        _schokohahn(pen);
      case 'schoko_formen':
        _formenregal(pen, hase: false);
      case 'schoko_hasen':
        _formenregal(pen, hase: true);
      case 'schoko_loeffel':
        _loeffelbrett(pen);
      case 'schoko_giesstisch':
        _blechtisch(pen);
        _giessformen(pen);
      case 'schoko_kuehltisch':
        _blechtisch(pen);
        _pralinenbleche(pen, rng);
      case 'schoko_nikolaus':
        _nikolausregal(pen);
      case 'schoko_tuchregal':
        _tuchregal(pen);
      case 'schoko_eis':
        _eisblock(pen, rng);
      case 'schoko_schleifen':
        _tischchen(pen);
        _schleifen(pen);
      case 'schoko_packtisch':
        _tischchen(pen);
        _offeneSchachteln(pen);
      case 'schoko_stapel':
        _schachtelstapel(pen);
      case 'schoko_papier':
        _papierregal(pen);
      case 'schoko_waage':
        _tischchen(pen);
        _waage(pen);
      case 'schoko_karren':
        _handkarren(pen);
      case 'schoko_schlitten':
        _schlitten(pen);
      case 'schoko_pfeife':
        _dampfpfeife(pen);
      case 'schoko_laufband':
        _laufband(pen, p);
      case 'schoko_rohre':
        _rohrkiste(pen);
      case 'schoko_toepfe':
        _tischchen(pen);
        _toepfchen(pen);
      case 'schoko_marmor':
        _marmortisch(pen, p);
      case 'schoko_zucker':
        _zuckertopf(pen);
      case 'schoko_walzwerk':
        _walzwerk(pen);
      case 'schoko_tafel':
        _festtafel(pen, p);
      case 'schoko_haken':
        _samthaken(pen);
      case 'schoko_brunnen':
        _schokobrunnen(pen);
      case 'schoko_druck':
        _druckmesser(pen);
      case 'schoko_rechner':
        _schreibtisch(pen);
        _rechenmaschine(pen);
      case 'schoko_sprachrohr':
        _sprachrohr(pen);
      case 'schoko_maltisch':
        _schreibtisch(pen);
        _malsachen(pen);
      case 'schoko_schloss':
        _tischchen(pen);
        _marzipanschloss(pen);
      case 'schoko_blumen':
        _zuckerblumen(pen);
      case 'schoko_farben':
        _farbregal(pen);
      case 'schoko_herd':
        _herd(pen);
      case 'schoko_telefon':
        _schreibtisch(pen);
        _kerzentelefon(pen);
      default:
        return false;
    }
    return true;
  }

  /// Gusseiserner Kohleherd mit Messingstange, Ofenrohr und einem Topf.
  void _herd(IsoPen pen) {
    for (final (u, v) in const [(0.1, 0.16), (0.82, 0.16), (0.1, 0.78), (0.82, 0.78)]) {
      pen.part(u, v, () => pen.box(u, v, u + 0.08, v + 0.08, 0, 0.12, shade(_eisen, -0.1)));
    }
    pen.flush();
    pen.cylinder(0.7, 0.2, 0.075, 0.5, 1.5, shade(_eisen, -0.05), top: const Color(0xFF17171A));
    pen.box(0.06, 0.12, 0.94, 0.88, 0.1, 0.52, shade(_eisen, -0.12));
    pen.box(0.02, 0.08, 0.98, 0.92, 0.52, 0.58, shade(_eisen, 0.06), edge: withAlpha(DingPainter._white, 0.3));
    pen.onFront(0.88, () {
      final c = pen.c;
      c.drawRRect(_rund(0.12, 0.16, 0.56, 0.46, 0.03), Paint()..color = shade(_eisen, 0.12));
      c.drawRRect(_rund(0.16, 0.2, 0.52, 0.42, 0.02), Paint()..color = shade(_eisen, -0.2));
      c.drawLine(const Offset(0.24, 0.4), const Offset(0.44, 0.4), _strich(DingPainter._brass, 0.026));
      c.drawRRect(_rund(0.64, 0.28, 0.88, 0.46, 0.03), Paint()..color = shade(_eisen, 0.12));
      c.drawRRect(_rund(0.67, 0.31, 0.85, 0.43, 0.02), Paint()..shader = Gradient.linear(const Offset(0, 0.43), const Offset(0, 0.31), const [Color(0xFF7A2A12), Color(0xFFFFA24A)]));
      for (final u in const [0.715, 0.76, 0.805]) {
        c.drawLine(Offset(u, 0.31), Offset(u, 0.43), _strich(_eisen, 0.014));
      }
      c.drawLine(const Offset(0.06, 0.505), const Offset(0.94, 0.505), _strich(shade(DingPainter._brass, 0.1), 0.03));
    });
    for (final (u, v) in const [(0.3, 0.32), (0.3, 0.68), (0.7, 0.66)]) {
      pen.oval(u, v, 0.582, 0.13, pen.stroke(shade(_eisen, -0.35), 1.4));
      pen.oval(u, v, 0.582, 0.06, pen.stroke(shade(_eisen, -0.35), 1));
    }
    pen.cylinder(0.3, 0.66, 0.14, 0.58, 0.76, _kupfer, rTop: 0.15, top: shade(_kupfer, 0.35));
    pen.oval(0.3, 0.66, 0.762, 0.125, pen.fill(_milch));
    pen.oval(0.28, 0.65, 0.764, 0.06, pen.fill(shade(_milch, 0.22)));
    pen.c.drawLine(pen.p(0.32, 0.66, 0.77), pen.p(0.44, 0.58, 0.98), pen.stroke(const Color(0xFFD8B27A), 2.6));
  }

  /// Schlankes Tischtelefon mit Hörmuschel am Haken, daneben das Buch des Pförtners.
  void _kerzentelefon(IsoPen pen) {
    pen.cylinder(0.42, 0.42, 0.11, 0.5, 0.54, DingPainter._dunkel, top: shade(DingPainter._dunkel, 0.2));
    pen.cylinder(0.42, 0.42, 0.03, 0.54, 0.8, DingPainter._brass);
    final m = pen.p(0.42, 0.42, 0.84);
    pen.c.drawPath(
        Path()
          ..moveTo(m.dx - 1, m.dy - 3)
          ..lineTo(m.dx - 11, m.dy - 5)
          ..lineTo(m.dx - 9, m.dy + 7)
          ..lineTo(m.dx, m.dy + 3)
          ..close(),
        pen.fill(DingPainter._dunkel));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(-10, 1), width: 6, height: 12), pen.fill(shade(DingPainter._dunkel, 0.35)));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(-10, 1), width: 3, height: 7), pen.fill(const Color(0xFF0C0C0E)));
    final h = pen.p(0.52, 0.38, 0.74);
    pen.c.drawLine(pen.p(0.42, 0.42, 0.76), h, pen.stroke(DingPainter._brass, 2));
    pen.c.drawLine(h.translate(0, -5), h.translate(0, 8), pen.stroke(DingPainter._dunkel, 5));
    pen.c.drawOval(Rect.fromCenter(center: h.translate(0, 9), width: 8, height: 4), pen.fill(shade(DingPainter._dunkel, 0.3)));
    pen.box(0.62, 0.5, 0.88, 0.76, 0.5, 0.54, const Color(0xFF7A1F3A));
    pen.box(0.635, 0.52, 0.87, 0.75, 0.54, 0.55, DingPainter._papier);
  }

  /// Rohr an der Wand, von [z0] bis [z1], mit Schellen.
  void _wandrohr(Canvas c, double u, double z0, double z1, Color col, [double w = 0.075]) {
    c.drawLine(Offset(u, z0), Offset(u, z1), _strich(shade(col, -0.35), w)..strokeCap = StrokeCap.butt);
    c.drawLine(Offset(u - w * 0.12, z0), Offset(u - w * 0.12, z1), _strich(col, w * 0.62)..strokeCap = StrokeCap.butt);
    c.drawLine(Offset(u - w * 0.24, z0), Offset(u - w * 0.24, z1), _strich(shade(col, 0.4), w * 0.16)..strokeCap = StrokeCap.butt);
    for (var z = z0 + 0.16; z < z1 - 0.05; z += 0.5) {
      c.drawLine(Offset(u - w * 0.75, z), Offset(u + w * 0.75, z), _strich(shade(col, -0.5), 0.035));
    }
  }

  /// Rundes Zifferblatt ohne Zahlen; der Zeiger steht auf [w] (Bogenmaß).
  void _messuhr(Canvas c, Offset m, double r, double w) {
    c.drawCircle(m, r, Paint()..color = shade(DingPainter._brass, -0.3));
    c.drawCircle(m, r * 0.9, Paint()..color = DingPainter._brass);
    c.drawCircle(m, r * 0.76, Paint()..color = const Color(0xFFF7F1E1));
    for (var i = 0; i <= 8; i++) {
      final a = math.pi * (1.2 - i * 0.175);
      final e = Offset(math.cos(a), math.sin(a));
      c.drawLine(m + e * r * 0.56, m + e * r * 0.68, _strich(i > 6 ? const Color(0xFFB03A2E) : DingPainter._dunkel, r * 0.07));
    }
    c.drawLine(m, m + Offset(math.cos(w), math.sin(w)) * r * 0.58, _strich(const Color(0xFFB03A2E), r * 0.09));
    c.drawCircle(m, r * 0.1, Paint()..color = DingPainter._dunkel);
  }

  /// Gemauerter Sockel mit Glut, darauf ein kupferner Rührkessel voller Schokolade.
  void _schokokessel(IsoPen pen) {
    const stein = Color(0xFF8C5A48);
    pen.box(0.06, 0.08, 0.94, 0.94, 0, 0.32, stein);
    pen.onFront(0.94, () {
      final c = pen.c;
      final fuge = _strich(withAlpha(const Color(0xFFD8C4B0), 0.35), 0.012);
      for (final z in const [0.08, 0.16, 0.24]) {
        c.drawLine(Offset(0.07, z), Offset(0.93, z), fuge);
      }
      for (var i = 0; i < 12; i++) {
        final z = 0.08 * (i % 4), u = 0.16 + (i ~/ 4) * 0.3 + (i.isOdd ? 0.13 : 0);
        c.drawLine(Offset(u, z), Offset(u, z + 0.08), fuge);
      }
      c.drawRRect(_rund(0.32, 0.03, 0.68, 0.27, 0.04), Paint()..color = _eisen);
      c.drawRRect(_rund(0.36, 0.06, 0.64, 0.23, 0.03), Paint()..shader = Gradient.linear(const Offset(0, 0.23), const Offset(0, 0.06), const [Color(0xFF6A1E0E), Color(0xFFFFB04A)]));
      for (final u in const [0.43, 0.5, 0.57]) {
        c.drawLine(Offset(u, 0.06), Offset(u, 0.23), _strich(_eisen, 0.02));
      }
    });
    pen.cylinder(0.5, 0.5, 0.3, 0.3, 0.46, shade(_kupfer, -0.14), rTop: 0.41);
    pen.cylinder(0.5, 0.5, 0.41, 0.46, 0.8, _kupfer, rTop: 0.42);
    pen.cylinder(0.5, 0.5, 0.45, 0.79, 0.83, shade(_kupfer, 0.22), top: shade(_kupfer, 0.32));
    pen.oval(0.5, 0.5, 0.83, 0.39, pen.fill(shade(_dunkle, -0.35)));
    pen.oval(0.5, 0.51, 0.81, 0.36, pen.fill(_milch));
    // Strudel vom Rühren
    for (final (r, h) in const [(0.28, 0.14), (0.19, 0.24), (0.1, 0.34)]) {
      pen.oval(0.5, 0.51, 0.812, r, pen.stroke(shade(_milch, h), 1.1));
    }
    // Rührholz am Galgen
    final holz = pal.wood;
    pen.box(0.46, 0.04, 0.54, 0.1, 0.3, 1.3, _eisen);
    pen.box(0.46, 0.04, 0.54, 0.56, 1.24, 1.31, _eisen);
    pen.c.drawLine(pen.p(0.5, 0.52, 1.26), pen.p(0.46, 0.56, 0.82), pen.stroke(shade(holz, -0.3), 4.4));
    pen.c.drawLine(pen.p(0.49, 0.51, 1.26), pen.p(0.45, 0.55, 0.82), pen.stroke(shade(holz, 0.15), 2));
    // Glanz am Bauch
    pen.c.drawLine(pen.p(0.2, 0.68, 0.5), pen.p(0.19, 0.67, 0.72), pen.stroke(withAlpha(DingPainter._white, 0.4), 2.4));
    for (final u in const [0.12, 0.88]) {
      pen.c.drawOval(Rect.fromCenter(center: pen.p(u, 1 - u, 0.66), width: 7, height: 9), pen.stroke(DingPainter._brass, 2));
    }
  }

  /// Rohre an der Wand, davor das große rote Handrad.
  void _schokorad(IsoPen pen) {
    pen.box(0.08, 0.06, 0.92, 0.22, 0, 1.5, shade(_eisen, 0.08));
    pen.onFront(0.22, () {
      final c = pen.c;
      for (final n in const [0.13, 0.87]) {
        for (var z = 0.1; z < 1.5; z += 0.2) {
          c.drawCircle(Offset(n, z), 0.018, Paint()..color = shade(_eisen, 0.4));
        }
      }
      _wandrohr(c, 0.26, 0, 1.46, _kupfer);
      _wandrohr(c, 0.74, 0, 1.46, _kupfer);
      c.drawLine(const Offset(0.26, 1.28), const Offset(0.74, 1.28), _strich(shade(_kupfer, -0.2), 0.075));
      _messuhr(c, const Offset(0.5, 1.3), 0.13, math.pi * 0.62);
    });
    pen.box(0.45, 0.22, 0.55, 0.42, 0.62, 0.72, _eisen);
    pen.onFront(0.44, () {
      final c = pen.c;
      const m = Offset(0.5, 0.67), rot = Color(0xFFB8322C);
      c.drawCircle(m + const Offset(0.02, -0.025), 0.37, _strich(withAlpha(DingPainter._black, 0.35), 0.085));
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3 + 0.26;
        c.drawLine(m, m + Offset(math.cos(a), math.sin(a)) * 0.35, _strich(shade(rot, -0.2), 0.05));
      }
      c.drawCircle(m, 0.37, _strich(shade(rot, -0.25), 0.095));
      c.drawCircle(m, 0.375, _strich(rot, 0.06));
      c.drawArc(Rect.fromCircle(center: m, radius: 0.38), 1.7, 1.3, false, _strich(shade(rot, 0.45), 0.02));
      c.drawCircle(m, 0.085, Paint()..color = DingPainter._brass);
      c.drawCircle(m, 0.04, Paint()..color = shade(DingPainter._brass, -0.4));
    });
  }

  void _kohlen(IsoPen pen, Rng rng) {
    pen.oval(0.5, 0.52, 0, 0.5, pen.fill(const Color(0x66000000)));
    const kohle = Color(0xFF26272B);
    final stuecke = <(double, double, double, double)>[
      for (var i = 0; i < 15; i++) (0.5 + math.cos(i * 0.42) * 0.36, 0.52 + math.sin(i * 0.42) * 0.34, 0.05, 0.11 + rng.nextDouble() * 0.04),
      for (var i = 0; i < 10; i++) (0.5 + math.cos(i * 0.63) * 0.22, 0.52 + math.sin(i * 0.63) * 0.2, 0.2, 0.11 + rng.nextDouble() * 0.04),
      for (var i = 0; i < 4; i++) (0.5 + math.cos(i * 1.6) * 0.09, 0.52 + math.sin(i * 1.6) * 0.09, 0.36, 0.11 + rng.nextDouble() * 0.03),
      (0.5, 0.52, 0.48, 0.1),
    ]..sort((a, b) => (pen.depth(a.$1, a.$2) + a.$3).compareTo(pen.depth(b.$1, b.$2) + b.$3));
    for (final (u, v, z, r) in stuecke) {
      final o = pen.p(u, v, z), w = r * 62;
      final ecken = [for (var k = 0; k < 6; k++) o + Offset(math.cos(k * 1.047 + u * 9), math.sin(k * 1.047 + u * 9) * 0.78) * (w * (0.36 + 0.12 * ((k * 7 + (u * 50).round()) % 3)))];
      pen.poly(ecken, pen.fill(shade(kohle, (u - 0.5) * -0.2)));
      pen.poly([ecken[3], ecken[4], ecken[5], o], pen.fill(shade(kohle, 0.22)));
      pen.poly([ecken[5], ecken[0], o], pen.fill(shade(kohle, 0.1)));
    }
  }

  void _bretterwand(IsoPen pen, Rng rng) {
    final holz = shade(pal.wood, -0.12);
    pen.box(0.02, 0.36, 0.98, 0.5, 0, 1.24, shade(holz, -0.3));
    pen.onFront(0.5, () {
      final c = pen.c;
      for (var i = 0; i < 6; i++) {
        final l = 0.03 + i * 0.158, h = 1.2 + rng.nextDouble() * 0.1;
        final f = shade(holz, (rng.nextDouble() - 0.5) * 0.24);
        c.drawRect(Rect.fromLTRB(l, 0, l + 0.147, h), Paint()..color = f);
        c.drawLine(Offset(l + 0.05, 0.05), Offset(l + 0.06, h - 0.08), _strich(shade(f, -0.2), 0.01));
        c.drawLine(Offset(l + 0.004, 0), Offset(l + 0.004, h), _strich(shade(f, 0.25), 0.008));
        for (final z in const [0.28, 0.94]) {
          c.drawCircle(Offset(l + 0.074, z), 0.014, Paint()..color = shade(_eisen, -0.2));
        }
      }
      for (final z in const [0.28, 0.94]) {
        c.drawRect(Rect.fromLTRB(0.02, z - 0.055, 0.98, z + 0.055), Paint()..color = shade(holz, -0.16));
        c.drawLine(Offset(0.02, z + 0.05), Offset(0.98, z + 0.05), _strich(shade(holz, 0.2), 0.01));
        for (var i = 0; i < 6; i++) {
          c.drawCircle(Offset(0.104 + i * 0.158, z), 0.016, Paint()..color = shade(_eisen, 0.3));
        }
      }
    });
  }

  /// Dickes Kupferrohr mit Hahn, darunter ein Eimer für die Kostprobe.
  void _schokohahn(IsoPen pen) {
    pen.cylinder(0.5, 0.24, 0.13, 0, 1.12, _kupfer);
    pen.cylinder(0.5, 0.24, 0.17, 0.72, 0.8, DingPainter._brass);
    pen.cylinder(0.5, 0.24, 0.17, 1.08, 1.16, DingPainter._brass);
    // Eimer
    pen.cylinder(0.5, 0.68, 0.18, 0, 0.3, DingPainter._weissBlech, rTop: 0.23, top: shade(DingPainter._weissBlech, 0.2));
    pen.oval(0.5, 0.68, 0.295, 0.2, pen.fill(_dunkle));
    pen.oval(0.48, 0.68, 0.297, 0.1, pen.fill(shade(_dunkle, 0.22)));
    // Auslauf mit einem Tropfen
    pen.box(0.44, 0.34, 0.56, 0.7, 0.7, 0.8, DingPainter._brass);
    pen.box(0.455, 0.6, 0.545, 0.7, 0.58, 0.72, shade(DingPainter._brass, -0.1));
    final t = pen.p(0.5, 0.68, 0.56);
    pen.c.drawLine(t, t.translate(0, 5), pen.stroke(_dunkle, 2.6));
    pen.c.drawCircle(t.translate(0, 7), 2.2, pen.fill(_dunkle));
    // Kleines Handrad
    pen.box(0.48, 0.46, 0.52, 0.5, 0.8, 0.92, _eisen);
    final m = pen.p(0.5, 0.48, 0.94);
    pen.c.drawOval(Rect.fromCenter(center: m, width: 20, height: 10), pen.stroke(shade(const Color(0xFFB8322C), -0.2), 3.4));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(0, -0.6), width: 20, height: 10), pen.stroke(const Color(0xFFC94038), 1.8));
    pen.c.drawLine(m.translate(-9, 0), m.translate(9, 0), pen.stroke(const Color(0xFFB8322C), 1.6));
  }

  /// Umriss eines Nikolaus mit Bischofsmütze, Fuß bei (0,0), Höhe 1.
  Path _nikolausForm() => Path()
    ..moveTo(-0.26, 0)
    ..lineTo(0.26, 0)
    ..quadraticBezierTo(0.3, 0.34, 0.2, 0.58)
    ..quadraticBezierTo(0.17, 0.66, 0.13, 0.7)
    ..quadraticBezierTo(0.17, 0.84, 0, 1)
    ..quadraticBezierTo(-0.17, 0.84, -0.13, 0.7)
    ..quadraticBezierTo(-0.17, 0.66, -0.2, 0.58)
    ..quadraticBezierTo(-0.3, 0.34, -0.26, 0)
    ..close();

  Path _hasenForm() => Path()
    ..addOval(const Rect.fromLTRB(-0.24, 0, 0.24, 0.48))
    ..addOval(const Rect.fromLTRB(-0.15, 0.4, 0.15, 0.7))
    ..addOval(const Rect.fromLTRB(-0.13, 0.62, -0.01, 1))
    ..addOval(const Rect.fromLTRB(0.01, 0.62, 0.13, 1));

  void _stelle(Canvas c, double u, double z, double h, Path form, Paint farbe) {
    c.save();
    c.translate(u, z);
    c.scale(h);
    c.drawPath(form, farbe);
    c.restore();
  }

  void _formenregal(IsoPen pen, {required bool hase}) => _regal(pen, 1.5, 3, shade(pal.wood, -0.1), (c, z, h, i) {
        final form = hase ? _hasenForm() : _nikolausForm();
        for (var k = 0; k < 4; k++) {
          final u = 0.19 + k * 0.205;
          _stelle(c, u + 0.012, z, h * 0.76, form, Paint()..color = withAlpha(DingPainter._black, 0.4));
          _stelle(
            c,
            u,
            z,
            h * 0.76,
            form,
            Paint()..shader = Gradient.linear(const Offset(-0.25, 0), const Offset(0.25, 0), [shade(DingPainter._chrom, 0.3), DingPainter._chrom, shade(DingPainter._stahl, -0.2)], const [0, 0.45, 1]),
          );
          // Scharnier in der Mitte: eine Blechform, keine Figur
          c.drawLine(Offset(u, z + 0.02), Offset(u, z + h * 0.7), _strich(shade(DingPainter._stahl, -0.35), 0.01));
        }
      });

  void _nikolausregal(IsoPen pen) => _regal(pen, 1.5, 3, shade(pal.wood, 0.02), (c, z, h, i) {
        final form = _nikolausForm();
        for (var k = 0; k < 4; k++) {
          final u = 0.19 + k * 0.205, g = h * 0.8;
          final folie = const [Color(0xFFB92D35), Color(0xFFC2456B), Color(0xFF2F6B4C)][(k + i) % 3];
          _stelle(c, u + 0.014, z, g, form, Paint()..color = withAlpha(DingPainter._black, 0.4));
          _stelle(c, u, z, g, form, Paint()..shader = Gradient.linear(const Offset(-0.25, 0), const Offset(0.25, 0), [shade(folie, 0.32), folie, shade(folie, -0.35)], const [0, 0.4, 1]));
          final o = Offset(u, z);
          c.drawCircle(o + Offset(0, g * 0.62), g * 0.1, Paint()..color = _milch);
          c.drawPath(
            Path()
              ..moveTo(u - g * 0.12, z + g * 0.6)
              ..quadraticBezierTo(u, z + g * 0.24, u + g * 0.12, z + g * 0.6)
              ..close(),
            Paint()..color = const Color(0xFFF4EEE0),
          );
          c.drawLine(o + Offset(-g * 0.11, g * 0.72), o + Offset(g * 0.11, g * 0.72), _strich(const Color(0xFFE8C45A), 0.022));
          c.drawLine(o + Offset(0, g * 0.75), o + Offset(0, g * 0.92), _strich(const Color(0xFFE8C45A), 0.014));
        }
      });

  void _loeffelbrett(IsoPen pen) {
    final holz = pal.wood;
    pen.box(0.04, 0.06, 0.96, 0.52, 0, 0.5, holz);
    pen.box(0.02, 0.04, 0.98, 0.56, 0.5, 0.55, shade(holz, 0.12));
    pen.onFront(0.52, () {
      final c = pen.c;
      for (final l in const [0.08, 0.52]) {
        c.drawRect(Rect.fromLTRB(l, 0.05, l + 0.4, 0.46), Paint()..color = shade(holz, -0.2));
        c.drawRect(Rect.fromLTRB(l + 0.04, 0.09, l + 0.36, 0.42), Paint()..color = shade(holz, -0.06));
      }
      c.drawCircle(const Offset(0.45, 0.27), 0.022, Paint()..color = DingPainter._brass);
      c.drawCircle(const Offset(0.55, 0.27), 0.022, Paint()..color = DingPainter._brass);
    });
    pen.box(0.04, 0.06, 0.96, 0.14, 0.55, 1.45, shade(holz, -0.16));
    pen.onFront(0.14, () {
      final c = pen.c;
      c.drawLine(const Offset(0.1, 1.34), const Offset(0.9, 1.34), _strich(DingPainter._brass, 0.035));
      for (final (i, l) in const [0.56, 0.44, 0.62, 0.4, 0.5].indexed) {
        final u = 0.17 + i * 0.165;
        final f = const [Color(0xFFC79A62), Color(0xFFB9693B), Color(0xFFD8B27A), Color(0xFFB9C0C6), Color(0xFFC79A62)][i];
        c.drawLine(Offset(u + 0.012, 1.33), Offset(u + 0.012, 1.33 - l), _strich(withAlpha(DingPainter._black, 0.3), 0.035));
        c.drawLine(Offset(u, 1.33), Offset(u, 1.33 - l), _strich(f, 0.032));
        c.drawOval(Rect.fromCenter(center: Offset(u, 1.33 - l), width: 0.1, height: 0.15), Paint()..color = f);
        c.drawOval(Rect.fromCenter(center: Offset(u, 1.325 - l), width: 0.06, height: 0.095), Paint()..color = i == 1 ? _dunkle : shade(f, -0.25));
      }
    });
  }

  /// Tisch auf Eisenbeinen mit blanker Platte.
  void _blechtisch(IsoPen pen) {
    _beine(pen, 0.05, 0.12, 0.89, 0.8, 0.46, _eisen, 0.06);
    pen.box(0.08, 0.16, 0.92, 0.82, 0.14, 0.18, shade(_eisen, 0.16));
    pen.box(0.0, 0.08, 1.0, 0.9, 0.46, 0.52, shade(DingPainter._chrom, 0.12), edge: withAlpha(DingPainter._white, 0.5));
  }

  void _giessformen(IsoPen pen) {
    for (final (u, v) in const [(0.06, 0.16), (0.54, 0.16), (0.06, 0.54), (0.54, 0.54)]) {
      pen.box(u, v, u + 0.4, v + 0.3, 0.52, 0.56, shade(DingPainter._stahl, 0.14));
      for (var i = 0; i < 4; i++) {
        for (var k = 0; k < 3; k++) {
          final a = u + 0.035 + i * 0.089, b = v + 0.03 + k * 0.086;
          pen.topRect(a, b, a + 0.068, b + 0.066, 0.561, pen.fill((u + v) > 1 ? shade(DingPainter._stahl, -0.4) : (v > 0.4 ? _milch : _dunkle)));
        }
      }
    }
  }

  void _pralinenbleche(IsoPen pen, Rng rng) {
    for (final u in const [0.05, 0.53]) {
      pen.box(u, 0.14, u + 0.42, 0.84, 0.52, 0.55, shade(DingPainter._chrom, 0.2));
      for (var k = 0; k < 5; k++) {
        for (var i = 0; i < 3; i++) {
          if (u > 0.4 && k == 4 && i > 0) continue;
          final o = pen.p(u + 0.08 + i * 0.13, 0.2 + k * 0.135, 0.57);
          final f = [_dunkle, _milch, const Color(0xFFEFE0C4), _himbeer][(i + k + (u > 0.4 ? 1 : 0)) % 4];
          pen.c.drawOval(Rect.fromCenter(center: o.translate(0.8, 1.2), width: 7.4, height: 4.8), pen.fill(withAlpha(DingPainter._black, 0.3)));
          pen.c.drawOval(Rect.fromCenter(center: o.translate(0, -0.6), width: 7, height: 5.6), pen.fill(f));
          pen.c.drawOval(Rect.fromCenter(center: o.translate(-1.2, -1.9), width: 2.6, height: 1.4), pen.fill(shade(f, 0.45)));
        }
      }
    }
  }

  void _tuchregal(IsoPen pen) {
    pen.box(0.06, 0.08, 0.94, 0.48, 0, 0.2, pal.darkWood);
    pen.box(0.02, 0.05, 0.98, 0.53, 0.14, 1.42, _leinen, edge: withAlpha(DingPainter._white, 0.7));
    void falten(double breite, double start) {
      final c = pen.c;
      for (var i = 0; i < 6; i++) {
        final u = start + (i + 0.5) * breite / 6;
        final p = Path()
          ..moveTo(u, 1.36)
          ..quadraticBezierTo(u + (i.isEven ? 0.035 : -0.03), 0.8, u + (i.isEven ? -0.02 : 0.03), 0.16);
        c.drawPath(p, _strich(shade(_leinen, -0.2), 0.03));
        c.drawPath(p.shift(const Offset(0.025, 0)), _strich(shade(_leinen, 0.5), 0.014));
      }
      // Gewellter Saum
      final saum = Path()..moveTo(start, 0.14);
      for (var i = 0; i < 6; i++) {
        saum.quadraticBezierTo(start + (i + 0.5) * breite / 6, i.isEven ? 0.05 : 0.19, start + (i + 1) * breite / 6, 0.13);
      }
      saum
        ..lineTo(start + breite, 0.2)
        ..lineTo(start, 0.2)
        ..close();
      c.drawPath(saum, Paint()..color = _leinen);
    }

    pen.onFront(0.53, () => falten(0.96, 0.02));
    pen.onSide(pen.sideU(0.02, 0.98), () {
      final c = pen.c;
      for (final v in const [0.17, 0.33, 0.45]) {
        c.drawLine(Offset(v, 1.34), Offset(v + 0.02, 0.2), _strich(shade(_leinen, -0.42), 0.022));
      }
    });
  }

  void _eisblock(IsoPen pen, Rng rng) {
    const eis = Color(0xFFBFE4EE), stroh = Color(0xFFD9B766);
    pen.oval(0.5, 0.52, 0, 0.5, pen.fill(shade(stroh, -0.25)));
    for (var i = 0; i < 46; i++) {
      final a = rng.nextDouble() * math.pi * 2, r = 0.3 + rng.nextDouble() * 0.2;
      final o = pen.p(0.5 + math.cos(a) * r, 0.52 + math.sin(a) * r, 0.02 + rng.nextDouble() * 0.05);
      final w = Offset(math.cos(a * 3), math.sin(a * 3) * 0.5) * 6;
      pen.c.drawLine(o - w, o + w, pen.stroke(shade(stroh, (rng.nextDouble() - 0.4) * 0.5), 1.2));
    }
    pen.box(0.16, 0.2, 0.84, 0.82, 0.03, 0.48, withAlpha(eis, 0.96), edge: withAlpha(DingPainter._white, 0.9));
    pen.onFront(0.82, () {
      final c = pen.c;
      c.drawPath(Path()..addPolygon(const [Offset(0.22, 0.45), Offset(0.4, 0.45), Offset(0.28, 0.06), Offset(0.2, 0.06)], true), Paint()..color = withAlpha(DingPainter._white, 0.5));
      final riss = _strich(withAlpha(const Color(0xFF5E9DB2), 0.7), 0.01);
      c.drawPath(
          Path()
            ..moveTo(0.52, 0.47)
            ..lineTo(0.58, 0.33)
            ..lineTo(0.52, 0.22)
            ..lineTo(0.62, 0.1),
          riss);
      c.drawLine(const Offset(0.58, 0.33), const Offset(0.72, 0.27), riss);
      for (final (u, z) in const [(0.46, 0.3), (0.7, 0.4), (0.74, 0.14), (0.4, 0.13)]) {
        c.drawCircle(Offset(u, z), 0.013, Paint()..color = withAlpha(DingPainter._white, 0.8));
      }
    });
  }

  /// Eine Pralinenschachtel mit Band und Schleife, Unterkante [z].
  double _schachtel(IsoPen pen, double u0, double v0, double u1, double v1, double z, double h, Color f, Color band) {
    pen.box(u0, v0, u1, v1, z, z + h, f);
    final um = (u0 + u1) / 2, vm = (v0 + v1) / 2, w = 0.035;
    pen.topRect(um - w, v0, um + w, v1, z + h + 0.001, pen.fill(band));
    pen.topRect(u0, vm - w, u1, vm + w, z + h + 0.001, pen.fill(band));
    pen.frontRect(um - w, um + w, z, z + h, v1, pen.fill(shade(band, -0.08)));
    return z + h;
  }

  void _schleife(IsoPen pen, double u, double v, double z, Color f, [double g = 1]) {
    final o = pen.p(u, v, z);
    for (final s in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(o.dx, o.dy)
        ..cubicTo(o.dx + s * 3 * g, o.dy - 7 * g, o.dx + s * 10 * g, o.dy - 6 * g, o.dx + s * 8 * g, o.dy - 1 * g)
        ..close();
      pen.c.drawPath(p, pen.fill(s < 0 ? shade(f, 0.2) : f));
      pen.c.drawLine(o, o.translate(s * 5 * g, 4 * g), pen.stroke(shade(f, -0.1), 1.8 * g));
    }
    pen.c.drawCircle(o, 1.8 * g, pen.fill(shade(f, -0.25)));
  }

  void _schachtelstapel(IsoPen pen) {
    const farben = [(_himbeer, Color(0xFFF2D9A0)), (_minze, _himbeer), (Color(0xFFF1E3C6), _tannen), (_dunkle, Color(0xFFE8C45A)), (_himbeer, _minze)];
    pen.part(0.3, 0.4, () {
      var z = 0.0;
      for (final (i, (f, b)) in farben.indexed) {
        final d = i.isEven ? 0.0 : 0.03;
        z = _schachtel(pen, 0.05 + d, 0.12 + d, 0.6 + d, 0.72 + d, z, 0.17, f, b);
      }
      _schleife(pen, 0.33, 0.42, z + 0.02, farben.last.$2);
    });
    pen.part(0.8, 0.6, () {
      var z = 0.0;
      for (final (i, (f, b)) in farben.reversed.take(3).indexed) {
        final d = i * 0.012;
        z = _schachtel(pen, 0.66 + d, 0.38 + d, 0.96, 0.82, z, 0.15, f, b);
      }
      _schleife(pen, 0.82, 0.6, z + 0.02, farben[2].$2, 0.8);
    });
    pen.flush();
  }

  void _schleifen(IsoPen pen) {
    // Drei Rollen Band und ein fertiges Päckchen
    for (final (u, v, f) in const [(0.24, 0.34, _himbeer), (0.46, 0.26, _minze), (0.7, 0.3, Color(0xFFE8C45A))]) {
      pen.cylinder(u, v, 0.1, 0.45, 0.55, f, top: shade(f, 0.3));
      pen.oval(u, v, 0.552, 0.035, pen.fill(shade(f, -0.5)));
    }
    final band = Path()
      ..moveTo(pen.p(0.32, 0.4, 0.46).dx, pen.p(0.32, 0.4, 0.46).dy)
      ..quadraticBezierTo(pen.p(0.36, 0.78, 0.46).dx, pen.p(0.36, 0.78, 0.46).dy, pen.p(0.16, 0.76, 0.46).dx, pen.p(0.16, 0.76, 0.46).dy);
    pen.c.drawPath(band, pen.stroke(_himbeer, 2.4));
    final z = _schachtel(pen, 0.5, 0.5, 0.84, 0.8, 0.45, 0.12, const Color(0xFFF1E3C6), _himbeer);
    _schleife(pen, 0.67, 0.65, z + 0.02, _himbeer, 0.9);
  }

  void _offeneSchachteln(IsoPen pen) {
    for (final (u, v, f) in const [(0.14, 0.2, _minze), (0.52, 0.44, _himbeer)]) {
      pen.box(u, v, u + 0.36, v + 0.34, 0.45, 0.53, f, drawTop: false);
      pen.topRect(u, v, u + 0.36, v + 0.34, 0.53, pen.fill(shade(f, 0.25)));
      pen.topRect(u + 0.025, v + 0.025, u + 0.335, v + 0.315, 0.531, pen.fill(const Color(0xFFF6EEDC)));
      for (var i = 0; i < 3; i++) {
        for (var k = 0; k < 3; k++) {
          final o = pen.p(u + 0.08 + i * 0.1, v + 0.08 + k * 0.09, 0.545);
          pen.c.drawOval(Rect.fromCenter(center: o, width: 6, height: 4.4), pen.fill([_dunkle, _milch, _marzipan][(i + k) % 3]));
          pen.c.drawOval(Rect.fromCenter(center: o.translate(-1, -0.9), width: 2.2, height: 1.1), pen.fill(withAlpha(DingPainter._white, 0.45)));
        }
      }
    }
    // Deckel daneben
    pen.box(0.56, 0.14, 0.88, 0.38, 0.45, 0.48, _himbeer);
    _schleife(pen, 0.72, 0.26, 0.5, const Color(0xFFF2D9A0), 0.8);
  }

  void _papierregal(IsoPen pen) => _regal(pen, 1.5, 3, pal.wood, (c, z, h, i) {
        const farben = [_himbeer, _minze, Color(0xFFE8C45A), _tannen, Color(0xFFF1E3C6), Color(0xFF8A5FA0)];
        if (i == 2) {
          for (var k = 0; k < 6; k++) {
            c.drawRect(Rect.fromLTRB(0.12, z + k * 0.045, 0.5 - (k.isOdd ? 0.02 : 0), z + k * 0.045 + 0.036), Paint()..color = farben[k]);
          }
          c.drawCircle(Offset(0.7, z + 0.13), 0.13, Paint()..color = _himbeer);
          c.drawCircle(Offset(0.7, z + 0.13), 0.05, Paint()..color = shade(_himbeer, -0.5));
          return;
        }
        for (var k = 0; k < 9; k++) {
          final u = 0.17 + (k % 5) * 0.165 + (k >= 5 ? 0.08 : 0), y = z + (k >= 5 ? 0.225 : 0.085), f = farben[(k + i * 2) % 6];
          c.drawCircle(Offset(u, y), 0.078, Paint()..color = f);
          c.drawCircle(Offset(u, y), 0.05, Paint()..color = shade(f, 0.32));
          c.drawCircle(Offset(u, y), 0.028, Paint()..color = shade(f, -0.55));
        }
      });

  void _waage(IsoPen pen) {
    pen.box(0.28, 0.4, 0.72, 0.62, 0.45, 0.5, _eisen);
    pen.box(0.47, 0.48, 0.53, 0.54, 0.5, 0.78, DingPainter._brass);
    final l = pen.p(0.2, 0.51, 0.74), r = pen.p(0.8, 0.51, 0.8), m = pen.p(0.5, 0.51, 0.8);
    pen.c.drawLine(l, r, pen.stroke(shade(DingPainter._brass, -0.2), 3));
    pen.c.drawLine(l.translate(0, -0.8), r.translate(0, -0.8), pen.stroke(shade(DingPainter._brass, 0.3), 1.2));
    pen.c.drawCircle(m, 2.6, pen.fill(shade(DingPainter._brass, 0.2)));
    for (final (o, z, voll) in [(l, 0.58, true), (r, 0.64, false)]) {
      final u = o == l ? 0.2 : 0.8, s = pen.p(u, 0.51, z);
      for (final x in const [-8.0, 8.0]) {
        pen.c.drawLine(o, s.translate(x, 0), pen.stroke(shade(DingPainter._brass, -0.3), 0.8));
      }
      pen.c.drawOval(Rect.fromCenter(center: s.translate(0, 1.4), width: 19, height: 8), pen.fill(shade(DingPainter._brass, -0.35)));
      pen.c.drawOval(Rect.fromCenter(center: s, width: 19, height: 8), pen.fill(DingPainter._brass));
      if (voll) {
        for (final (dx, dy) in const [(-3.5, -1.0), (3.0, -1.4), (-0.2, -3.4)]) {
          pen.c.drawOval(Rect.fromCenter(center: s.translate(dx, dy), width: 6.4, height: 5), pen.fill(_milch));
        }
      } else {
        pen.c.drawRect(Rect.fromCenter(center: s.translate(0, -3.4), width: 6, height: 7), pen.fill(_eisen));
        pen.c.drawRect(Rect.fromCenter(center: s.translate(0, -7.6), width: 3, height: 2.4), pen.fill(shade(_eisen, 0.2)));
      }
    }
    // Gewichte auf dem Tisch
    for (final (u, h) in const [(0.3, 0.1), (0.44, 0.075), (0.55, 0.055)]) {
      pen.cylinder(u, 0.74, h * 0.48, 0.45, 0.45 + h, DingPainter._brass);
    }
  }

  void _pakete(IsoPen pen, double z) {
    pen.part(0.3, 0.35, () {
      final o = _schachtel(pen, 0.14, 0.24, 0.5, 0.56, z, 0.28, const Color(0xFFB98A58), _himbeer);
      _schleife(pen, 0.32, 0.4, o + 0.02, _himbeer, 0.9);
    });
    pen.part(0.7, 0.36, () => _schachtel(pen, 0.52, 0.24, 0.84, 0.5, z, 0.2, _minze, const Color(0xFFF2D9A0)));
    pen.part(0.34, 0.68, () => _schachtel(pen, 0.16, 0.58, 0.52, 0.8, z, 0.16, _himbeer, const Color(0xFFF2D9A0)));
    pen.part(0.7, 0.68, () {
      final o = _schachtel(pen, 0.55, 0.52, 0.86, 0.8, z, 0.24, const Color(0xFFF1E3C6), _tannen);
      _schleife(pen, 0.7, 0.66, o + 0.02, _tannen, 0.8);
    });
    pen.flush();
  }

  void _speichenrad(Canvas c, Offset m, double r) {
    c.drawCircle(m, r, _strich(shade(_eisen, -0.2), 0.05));
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4 + 0.2;
      final e = Offset(math.cos(a), math.sin(a)) * r;
      c.drawLine(m - e, m + e, _strich(pal.wood, 0.03));
    }
    c.drawCircle(m, 0.045, Paint()..color = DingPainter._brass);
  }

  void _handkarren(IsoPen pen) {
    final holz = pal.wood;
    pen.onFront(0.12, () => _speichenrad(pen.c, const Offset(0.5, 0.22), 0.2));
    pen.box(0.08, 0.16, 0.92, 0.84, 0.26, 0.33, holz);
    pen.box(0.86, 0.16, 0.92, 0.84, 0.33, 0.45, shade(holz, -0.1));
    _pakete(pen, 0.33);
    pen.onFront(0.88, () => _speichenrad(pen.c, const Offset(0.5, 0.22), 0.2));
    for (final v in const [0.2, 0.8]) {
      pen.c.drawLine(pen.p(0.1, v, 0.31), pen.p(-0.12, v, 0.44), pen.stroke(shade(holz, -0.2), 3));
    }
    pen.c.drawLine(pen.p(-0.12, 0.2, 0.44), pen.p(-0.12, 0.8, 0.44), pen.stroke(holz, 3));
  }

  void _schlitten(IsoPen pen) {
    final holz = shade(pal.wood, 0.05);
    for (final v in const [0.2, 0.84]) {
      final kufe = Path()
        ..moveTo(pen.p(0.96, v, 0.03).dx, pen.p(0.96, v, 0.03).dy)
        ..lineTo(pen.p(0.1, v, 0.03).dx, pen.p(0.1, v, 0.03).dy)
        ..quadraticBezierTo(pen.p(-0.08, v, 0.05).dx, pen.p(-0.08, v, 0.05).dy, pen.p(-0.04, v, 0.34).dx, pen.p(-0.04, v, 0.34).dy);
      pen.c.drawPath(kufe, pen.stroke(_eisen, 3));
      pen.c.drawPath(kufe.shift(const Offset(0, -1.4)), pen.stroke(shade(_eisen, 0.5), 1));
      for (final u in const [0.22, 0.78]) {
        pen.c.drawLine(pen.p(u, v, 0.04), pen.p(u, v, 0.22), pen.stroke(shade(holz, -0.25), 3));
      }
    }
    pen.box(0.06, 0.18, 0.94, 0.86, 0.2, 0.26, holz);
    _pakete(pen, 0.26);
  }

  void _dampfpfeife(IsoPen pen) {
    pen.box(0.3, 0.06, 0.7, 0.14, 0.3, 1.6, shade(pal.wood, -0.3));
    pen.cylinder(0.5, 0.22, 0.06, 0, 1.18, _kupfer);
    pen.cylinder(0.5, 0.22, 0.1, 0.5, 0.56, DingPainter._brass);
    pen.cylinder(0.5, 0.22, 0.1, 1.14, 1.2, DingPainter._brass);
    pen.cylinder(0.5, 0.22, 0.12, 1.2, 1.3, DingPainter._brass);
    pen.cylinder(0.5, 0.22, 0.12, 1.35, 1.62, shade(DingPainter._brass, 0.12));
    pen.sphere(0.5, 0.22, 1.63, 0.1, DingPainter._brass, squash: 0.8);
    // Zugkette mit Griff
    final a = pen.p(0.6, 0.3, 1.24);
    pen.c.drawLine(pen.p(0.5, 0.26, 1.26), a, pen.stroke(_eisen, 2.4));
    final e = pen.p(0.6, 0.3, 0.78);
    pen.c.drawLine(a, e, pen.stroke(shade(_eisen, 0.35), 1.2));
    pen.c.drawOval(Rect.fromCenter(center: e.translate(0, 4), width: 8, height: 8), pen.stroke(const Color(0xFFB8322C), 2.4));
  }

  /// Förderband; steht eins neben dem andern, läuft es durch.
  void _laufband(IsoPen pen, PropDef p) {
    _beine(pen, 0.1, 0.2, 0.82, 0.76, 0.4, _eisen, 0.07);
    pen.box(0, 0.16, 1, 0.86, 0.36, 0.48, shade(_tannen, -0.1));
    pen.onFront(0.86, () {
      final c = pen.c;
      for (var i = 0; i < 4; i++) {
        c.drawCircle(Offset(0.125 + i * 0.25, 0.42), 0.042, Paint()..color = DingPainter._chrom);
        c.drawCircle(Offset(0.125 + i * 0.25, 0.42), 0.016, Paint()..color = _eisen);
      }
    });
    pen.topRect(0, 0.22, 1, 0.8, 0.481, pen.fill(const Color(0xFF3A3230)));
    for (var i = 0; i < 8; i++) {
      pen.c.drawLine(pen.p(i / 8 + 0.06, 0.22, 0.482), pen.p(i / 8 + 0.06, 0.8, 0.482), pen.stroke(withAlpha(DingPainter._white, 0.09), 1));
    }
    for (var i = 0; i < 4; i++) {
      final u = 0.17 + i * 0.22, v = 0.46 + ((i + p.x) % 3) * 0.08;
      final o = pen.p(u, v, 0.5), f = [_dunkle, _milch, _marzipan, _himbeer][(i + p.x) % 4];
      pen.c.drawOval(Rect.fromCenter(center: o.translate(1, 1.6), width: 10, height: 6), pen.fill(withAlpha(DingPainter._black, 0.35)));
      pen.c.drawOval(Rect.fromCenter(center: o, width: 9.6, height: 7.4), pen.fill(shade(f, -0.2)));
      pen.c.drawOval(Rect.fromCenter(center: o.translate(0, -1.4), width: 8.6, height: 5.4), pen.fill(f));
      pen.c.drawOval(Rect.fromCenter(center: o.translate(-1.5, -2.6), width: 3, height: 1.5), pen.fill(withAlpha(DingPainter._white, 0.5)));
    }
  }

  /// Das Band läuft: Rillen und Pralinen wandern, über mehrere Bänder hinweg im selben Takt. An den Enden der Reihe ([anfang],
  /// [ende]) wachsen sie heran und verschwinden wieder.
  void laufbandLaeuft(IsoPen pen, PropDef p, double t, {required bool anfang, required bool ende}) {
    final weg = t * 0.11, hier = pen.east ? -p.y : p.x;
    pen.topRect(0, 0.22, 1, 0.8, 0.481, pen.fill(const Color(0xFF3A3230)));
    for (var i = 0; i < 8; i++) {
      final u = (i / 8 + 0.06 + weg) % 1;
      pen.c.drawLine(pen.p(u, 0.22, 0.482), pen.p(u, 0.8, 0.482), pen.stroke(withAlpha(DingPainter._white, 0.09), 1));
    }
    // Vier je Kachel. Was gerade über die Fuge fährt, zeichnen beide Bänder.
    final erste = ((hier - 0.08 - weg - 0.17) * 4).ceil(), letzte = ((hier + 1.08 - weg - 0.17) * 4).floor();
    for (var n = erste; n <= letzte; n++) {
      final u = n / 4 + 0.17 + weg - hier, v = 0.46 + (n % 3) * 0.08;
      var g = 1.0;
      if (anfang) g = math.min(g, (u - 0.04) / 0.1);
      if (ende) g = math.min(g, (0.96 - u) / 0.1);
      if (g <= 0) continue;
      g = math.min(1, g);
      final o = pen.p(u, v, 0.5), f = [_dunkle, _milch, _marzipan, _himbeer][n % 4];
      pen.c
        ..drawOval(Rect.fromCenter(center: o.translate(1, 1.6), width: 10 * g, height: 6 * g), pen.fill(withAlpha(DingPainter._black, 0.35)))
        ..drawOval(Rect.fromCenter(center: o, width: 9.6 * g, height: 7.4 * g), pen.fill(shade(f, -0.2)))
        ..drawOval(Rect.fromCenter(center: o.translate(0, -1.4 * g), width: 8.6 * g, height: 5.4 * g), pen.fill(f))
        ..drawOval(Rect.fromCenter(center: o.translate(-1.5 * g, -2.6 * g), width: 3 * g, height: 1.5 * g), pen.fill(withAlpha(DingPainter._white, 0.5)));
    }
  }

  void _rohrkiste(IsoPen pen) {
    final holz = shade(pal.wood, 0.04);
    pen.box(0.08, 0.16, 0.92, 0.86, 0, 0.4, holz, drawTop: false);
    pen.topRect(0.08, 0.16, 0.92, 0.86, 0.4, pen.fill(shade(holz, 0.15)));
    pen.topRect(0.13, 0.21, 0.87, 0.81, 0.401, pen.fill(shade(holz, -0.6)));
    for (final (u, v, h) in const [(0.3, 0.34, 0.74), (0.55, 0.3, 0.66), (0.74, 0.42, 0.72), (0.36, 0.6, 0.6), (0.62, 0.62, 0.56)]) {
      const r = 0.1;
      pen.cylinder(u, v, r, 0.38, h, shade(_eisen, 0.12), top: shade(_eisen, 0.3));
      pen.oval(u, v, h + 0.001, r * 0.72, pen.fill(const Color(0xFF17171A)));
    }
    pen.onFront(0.86, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.08, 0, 0.92, 0.4), Paint()..color = holz);
      for (final z in const [0.13, 0.27]) {
        c.drawLine(Offset(0.08, z), Offset(0.92, z), _strich(shade(holz, -0.4), 0.014));
      }
      for (final u in const [0.13, 0.87]) {
        c.drawLine(Offset(u, 0.02), Offset(u, 0.38), _strich(shade(holz, -0.18), 0.07));
      }
    });
  }

  void _toepfchen(IsoPen pen) {
    for (final (u, v, r, h, f) in const [(0.28, 0.32, 0.13, 0.17, _dunkle), (0.66, 0.3, 0.11, 0.13, _himbeer), (0.44, 0.62, 0.14, 0.15, _milch), (0.76, 0.62, 0.09, 0.11, _minze)]) {
      pen.cylinder(u, v, r, 0.45, 0.45 + h, _kupfer, rTop: r * 1.08, top: shade(_kupfer, 0.35));
      pen.oval(u, v, 0.45 + h, r * 0.86, pen.fill(f));
      pen.oval(u - 0.02, v - 0.01, 0.451 + h, r * 0.4, pen.fill(shade(f, 0.25)));
      final a = pen.p(u + r, v, 0.44 + h);
      pen.c.drawLine(a, a.translate(9, 1.5), pen.stroke(_eisen, 2.4));
    }
    pen.c.drawLine(pen.p(0.44, 0.62, 0.62), pen.p(0.32, 0.72, 0.86), pen.stroke(const Color(0xFFD8B27A), 2.6));
  }

  void _marmortisch(IsoPen pen, PropDef p) {
    pen.box(0.06, 0.18, 0.94, 0.82, 0, 0.44, shade(pal.darkWood, 0.1));
    pen.onFront(0.82, () {
      for (final l in const [0.1, 0.52]) {
        pen.c.drawRect(Rect.fromLTRB(l, 0.06, l + 0.38, 0.38), Paint()..color = shade(pal.darkWood, -0.18));
      }
    });
    pen.box(0, 0.1, 1, 0.92, 0.44, 0.53, _marmor, edge: withAlpha(DingPainter._white, 0.9));
    // Adern
    final ader = pen.stroke(withAlpha(const Color(0xFF8E97A0), 0.55), 1);
    final q = p.x.isOdd ? 0.0 : 0.1;
    pen.c.drawPath(Path()..addPolygon([pen.p(0, 0.3 + q, 0.531), pen.p(0.24, 0.24, 0.531), pen.p(0.52, 0.36 + q, 0.531), pen.p(0.78, 0.2, 0.531), pen.p(1, 0.26, 0.531)], false), ader);
    pen.c.drawPath(Path()..addPolygon([pen.p(0.52, 0.36 + q, 0.531), pen.p(0.6, 0.6, 0.531), pen.p(0.92, 0.78, 0.531)], false), ader);
    if (p.x.isOdd) {
      // Schokolade, zum Temperieren ausgestrichen
      final m = pen.p(0.52, 0.54, 0.532);
      final klecks = Path()
        ..moveTo(m.dx - 19, m.dy)
        ..cubicTo(m.dx - 17, m.dy - 10, m.dx - 4, m.dy - 8, m.dx + 4, m.dy - 10)
        ..cubicTo(m.dx + 14, m.dy - 12, m.dx + 24, m.dy - 4, m.dx + 18, m.dy + 3)
        ..cubicTo(m.dx + 12, m.dy + 10, m.dx - 18, m.dy + 11, m.dx - 19, m.dy)
        ..close();
      pen.c.drawPath(klecks, pen.fill(_dunkle));
      for (final d in const [-4.0, 0.0, 4.0]) {
        pen.c.drawPath(
            Path()
              ..moveTo(m.dx - 12, m.dy + d)
              ..quadraticBezierTo(m.dx, m.dy + d - 4, m.dx + 13, m.dy + d - 1),
            pen.stroke(shade(_dunkle, 0.28), 1));
      }
      // Spachtel
      pen.poly([pen.p(0.66, 0.3, 0.54), pen.p(0.8, 0.36, 0.54), pen.p(0.74, 0.5, 0.54), pen.p(0.6, 0.44, 0.54)], pen.fill(DingPainter._chrom));
      pen.c.drawLine(pen.p(0.73, 0.33, 0.55), pen.p(0.84, 0.14, 0.56), pen.stroke(pal.darkWood, 3));
    } else {
      for (var i = 0; i < 3; i++) {
        for (var k = 0; k < 2; k++) {
          final o = pen.p(0.24 + i * 0.2, 0.5 + k * 0.18, 0.55);
          pen.c.drawRect(Rect.fromCenter(center: o, width: 8, height: 5), pen.fill([_marzipan, _himbeer, _minze][(i + k) % 3]));
          pen.c.drawRect(Rect.fromCenter(center: o.translate(0, -1.2), width: 8, height: 2.4), pen.fill(withAlpha(DingPainter._white, 0.35)));
        }
      }
    }
  }

  void _zuckertopf(IsoPen pen) {
    const email = Color(0xFFE9EEF0), rand = Color(0xFF35598A);
    pen.cylinder(0.5, 0.52, 0.32, 0, 0.5, email, rTop: 0.34);
    pen.cylinder(0.5, 0.52, 0.36, 0.48, 0.52, rand);
    pen.oval(0.5, 0.52, 0.521, 0.32, pen.fill(shade(email, -0.1)));
    final m = pen.p(0.5, 0.52, 0.53);
    pen.c.drawPath(
        Path()
          ..moveTo(m.dx - 19, m.dy)
          ..quadraticBezierTo(m.dx - 6, m.dy - 17, m.dx + 1, m.dy - 15)
          ..quadraticBezierTo(m.dx + 9, m.dy - 15, m.dx + 19, m.dy)
          ..quadraticBezierTo(m.dx, m.dy + 11, m.dx - 19, m.dy)
          ..close(),
        Paint()..shader = Gradient.linear(m.translate(-14, -10), m.translate(16, 6), const [Color(0xFFFFFFFF), Color(0xFFD9DEE2)]));
    pen.c.drawLine(m.translate(5, -9), m.translate(18, -22), pen.stroke(pal.wood, 3));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(4, -8), width: 10, height: 6), pen.fill(shade(pal.wood, 0.1)));
    for (final u in const [0.17, 0.83]) {
      pen.c.drawOval(Rect.fromCenter(center: pen.p(u, 1.04 - u, 0.36), width: 7, height: 8), pen.stroke(rand, 2));
    }
  }

  /// Drei Granitwalzen im Eisengestell, dahinter das Schwungrad.
  void _walzwerk(IsoPen pen) {
    const granit = Color(0xFF9A9490);
    pen.box(0.04, 0.1, 0.96, 0.9, 0, 0.16, shade(_eisen, -0.15));
    pen.onFront(0.14, () {
      final c = pen.c;
      const m = Offset(0.5, 0.72);
      c.drawCircle(m, 0.34, _strich(shade(_eisen, 0.1), 0.07));
      for (var i = 0; i < 3; i++) {
        final e = Offset(math.cos(i * math.pi / 3), math.sin(i * math.pi / 3)) * 0.32;
        c.drawLine(m - e, m + e, _strich(_eisen, 0.045));
      }
    });
    pen.box(0.06, 0.18, 0.14, 0.88, 0.16, 0.72, _tannen);
    void walze(double v, double z, double r) {
      final a = pen.p(0.14, v, z), b = pen.p(0.86, v, z), h = r * 58;
      final quer = Offset(0, h);
      pen.c.drawPath(
          Path()..addPolygon([a - quer, b - quer, b + quer, a + quer], true),
          Paint()..shader = Gradient.linear(a - quer, a + quer, [shade(granit, 0.3), granit, shade(granit, -0.45)], const [0, 0.5, 1]));
      pen.c.drawOval(Rect.fromCenter(center: b, width: h * 1.1, height: h * 2), pen.fill(shade(granit, -0.3)));
      pen.c.drawOval(Rect.fromCenter(center: b, width: h * 0.4, height: h * 0.7), pen.fill(DingPainter._brass));
      pen.c.drawLine(Offset.lerp(a, b, 0.06)! + Offset(0, -h * 0.2), Offset.lerp(a, b, 0.9)! + Offset(0, -h * 0.2), pen.stroke(withAlpha(_milch, 0.75), h * 0.42));
    }

    walze(0.32, 0.6, 0.13);
    walze(0.54, 0.44, 0.13);
    walze(0.76, 0.28, 0.13);
    pen.box(0.86, 0.18, 0.94, 0.88, 0.16, 0.3, _tannen);
    // Trichter
    pen.poly([pen.p(0.24, 0.16, 0.98), pen.p(0.76, 0.16, 0.98), pen.p(0.64, 0.3, 0.74), pen.p(0.36, 0.3, 0.74)], pen.fill(shade(_kupfer, 0.05)));
    pen.poly([pen.p(0.24, 0.16, 0.98), pen.p(0.76, 0.16, 0.98), pen.p(0.74, 0.12, 1.02), pen.p(0.26, 0.12, 1.02)], pen.fill(shade(_kupfer, -0.4)));
  }

  void _festtafel(IsoPen pen, PropDef p) {
    const tuch = Color(0xFFF3EEE4);
    pen.box(0, 0.1, 1, 0.9, 0.12, 0.5, tuch, edge: withAlpha(DingPainter._white, 0.9));
    pen.onFront(0.9, () {
      final c = pen.c;
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(0.1 + i * 0.2, 0.48), Offset(0.12 + i * 0.2, 0.14), _strich(shade(tuch, -0.14), 0.022));
      }
      c.drawLine(const Offset(0, 0.18), const Offset(1, 0.18), _strich(_himbeer, 0.02));
    });
    pen.topRect(0, 0.4, 1, 0.6, 0.501, pen.fill(withAlpha(_himbeer, 0.85)));
    for (final v in const [0.22, 0.76]) {
      for (final u in const [0.26, 0.76]) {
        pen.oval(u, v, 0.505, 0.11, pen.fill(const Color(0xFFD5D0C6)));
        pen.oval(u, v, 0.51, 0.1, pen.fill(DingPainter._white));
        pen.oval(u, v, 0.512, 0.065, pen.fill(const Color(0xFFECE7DC)));
      }
    }
    if (p.x.isOdd) {
      // Etagere mit Pralinen
      for (final (z, r, n) in const [(0.52, 0.17, 7), (0.68, 0.12, 5), (0.82, 0.07, 3)]) {
        pen.cylinder(0.5, 0.5, 0.018, z, z + 0.15, DingPainter._brass);
        pen.oval(0.5, 0.5, z + 0.005, r, pen.fill(shade(DingPainter._brass, -0.2)));
        pen.oval(0.5, 0.5, z + 0.015, r, pen.fill(const Color(0xFFFBF6EA)));
        for (var i = 0; i < n; i++) {
          final a = i * math.pi * 2 / n + z;
          final o = pen.p(0.5 + math.cos(a) * r * 0.68, 0.5 + math.sin(a) * r * 0.68, z + 0.035);
          pen.c.drawOval(Rect.fromCenter(center: o, width: 5.4, height: 4.4), pen.fill([_dunkle, _himbeer, _milch, _minze][i % 4]));
        }
      }
    } else {
      // Leuchter mit drei Kerzen
      pen.cylinder(0.5, 0.5, 0.06, 0.5, 0.53, DingPainter._brass);
      pen.cylinder(0.5, 0.5, 0.02, 0.53, 0.7, DingPainter._brass);
      for (final d in const [-0.16, 0.0, 0.16]) {
        final o = pen.p(0.5 + d, 0.5, 0.72);
        pen.c.drawLine(pen.p(0.5, 0.5, 0.62), o, pen.stroke(DingPainter._brass, 2));
        pen.c.drawLine(o, o.translate(0, -10), pen.stroke(const Color(0xFFF7EFD8), 3.2));
        pen.c.drawOval(Rect.fromCenter(center: o.translate(0, -14), width: 4, height: 7), pen.fill(const Color(0xFFFFC65A)));
      }
    }
  }

  /// Ständer mit Samtband; der Haken daran ist leer.
  void _samthaken(IsoPen pen) {
    pen.cylinder(0.5, 0.5, 0.22, 0, 0.06, shade(pal.darkWood, 0.1));
    pen.cylinder(0.5, 0.5, 0.035, 0.06, 1.2, DingPainter._brass);
    pen.sphere(0.5, 0.5, 1.23, 0.06, DingPainter._brass);
    pen.box(0.34, 0.46, 0.66, 0.54, 0.76, 1.1, shade(pal.darkWood, 0.15));
    pen.onFront(0.54, () {
      final c = pen.c;
      c.drawRRect(_rund(0.37, 0.79, 0.63, 1.07, 0.02), Paint()..color = const Color(0xFF7A1F3A));
      c.drawPath(
          Path()
            ..moveTo(0.5, 1.02)
            ..lineTo(0.5, 0.93)
            ..arcToPoint(const Offset(0.56, 0.93), radius: const Radius.circular(0.03), clockwise: false),
          _strich(DingPainter._brass, 0.022));
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(
            Path()
              ..moveTo(0.5, 1.03)
              ..quadraticBezierTo(0.5 + s * 0.1, 1.1, 0.5 + s * 0.12, 1.0)
              ..close(),
            Paint()..color = _himbeer);
        c.drawLine(const Offset(0.5, 1.02), Offset(0.5 + s * 0.07, 0.86), _strich(_himbeer, 0.022));
      }
    });
  }

  void _schokobrunnen(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.5, pen.fill(const Color(0x55000000)));
    pen.cylinder(0.5, 0.5, 0.4, 0, 0.26, _marmor, rTop: 0.44);
    pen.oval(0.5, 0.5, 0.262, 0.4, pen.fill(shade(_dunkle, -0.2)));
    pen.oval(0.5, 0.5, 0.264, 0.37, pen.fill(_milch));
    pen.oval(0.5, 0.52, 0.266, 0.28, pen.stroke(shade(_milch, 0.25), 1.2));
    pen.cylinder(0.5, 0.5, 0.05, 0.26, 1.14, DingPainter._brass);
    void schale(double z, double r, double unten) {
      final o = pen.p(0.5, 0.5, z), u = pen.p(0.5, 0.5, unten);
      final w = r * 64, h = w * 0.5;
      // Vorhang aus Schokolade bis zur nächsten Schale
      pen.c.drawPath(
          Path()
            ..moveTo(o.dx - w, o.dy)
            ..quadraticBezierTo(o.dx - w * 1.05, u.dy, o.dx - w * 0.92, u.dy)
            ..quadraticBezierTo(o.dx, u.dy + h, o.dx + w * 0.92, u.dy)
            ..quadraticBezierTo(o.dx + w * 1.05, u.dy, o.dx + w, o.dy)
            ..close(),
          Paint()..shader = Gradient.linear(Offset(o.dx - w, 0), Offset(o.dx + w, 0), [shade(_milch, 0.12), shade(_milch, 0.3), _milch, shade(_dunkle, 0.02)], const [0, 0.3, 0.6, 1]));
      for (var i = -2; i <= 2; i++) {
        final x = o.dx + i * w * 0.36;
        pen.c.drawLine(Offset(x, o.dy + h * 0.7), Offset(x, u.dy + h * 0.3), pen.stroke(withAlpha(shade(_milch, 0.45), 0.55), 1.2));
      }
      pen.c.drawOval(Rect.fromCenter(center: o, width: w * 2, height: h * 2), pen.fill(shade(_milch, 0.14)));
      pen.c.drawOval(Rect.fromCenter(center: o.translate(0, -0.6), width: w * 1.3, height: h * 1.2), pen.fill(shade(_milch, 0.02)));
    }

    schale(0.58, 0.27, 0.3);
    schale(0.86, 0.18, 0.6);
    schale(1.08, 0.1, 0.88);
    pen.sphere(0.5, 0.5, 1.14, 0.07, _milch);
    // Erdbeere am Rand gibt es im Dezember nicht: kandierte Kirschen
    for (final (u, v) in const [(0.16, 0.62), (0.3, 0.84), (0.72, 0.84)]) {
      pen.sphere(u, v, 0.3, 0.045, const Color(0xFFC0283A));
    }
  }

  /// Die Schokolade fließt: Glanz läuft die Vorhänge hinab, unten ziehen Ringe durch das Becken, oben quillt sie nach.
  void brunnenFliesst(IsoPen pen, double t) {
    final c = pen.c;
    // Nur die vordere Hälfte: Hinten steht der Vorhang davor.
    void ring(Offset o, double r, double kraft) => c.drawArc(Rect.fromCenter(center: o, width: r * 128, height: r * 64), 0.12, math.pi - 0.24, false, pen.stroke(withAlpha(shade(_milch, 0.45), kraft), 1.1));
    for (var i = 0; i < 2; i++) {
      final k = (t * 0.35 + i / 2) % 1;
      ring(pen.p(0.5, 0.5, 0.266), 0.215 + k * 0.043, math.sin(k * math.pi) * 0.7);
    }
    for (final (j, (z, r, unten, innen)) in const [(0.58, 0.27, 0.3, 0.19), (0.86, 0.18, 0.6, 0.11), (1.08, 0.1, 0.88, 0.075)].indexed) {
      final o = pen.p(0.5, 0.5, z), u = pen.p(0.5, 0.5, unten), w = r * 64, h = w * 0.5;
      for (var i = -3; i <= 3; i++) {
        final q = i / 3.6, rand = math.sqrt(1 - q * q) * h;
        final von = Offset(o.dx + q * w, o.dy + rand), bis = Offset(o.dx + q * w * 0.94, u.dy + rand * 0.75);
        final k = (t * (0.62 + (i * i % 3) * 0.07) + i * 0.37 + j * 0.21) % 1.25;
        final a = (k - 0.25).clamp(0.0, 1.0), b = k.clamp(0.0, 1.0);
        if (b > a) c.drawLine(Offset.lerp(von, bis, a)!, Offset.lerp(von, bis, b)!, pen.stroke(withAlpha(shade(_milch, 0.6), 0.6 * (1 - q.abs() * 0.6)), 1.5));
      }
      final k = (t * 0.5 + j / 3) % 1;
      ring(o.translate(0, -0.6), innen + (r - innen) * k * 0.95, math.sin(k * math.pi) * 0.6);
    }
    final quillt = math.sin(t * 2.4) * 0.5 + 0.5;
    pen.sphere(0.5, 0.5, 1.14 + quillt * 0.012, 0.07 + quillt * 0.012, _milch);
  }

  void _druckmesser(IsoPen pen) {
    pen.box(0.26, 0.06, 0.74, 0.14, 0.4, 1.46, shade(pal.wood, -0.28));
    pen.cylinder(0.5, 0.2, 0.05, 0, 0.94, _kupfer);
    pen.cylinder(0.5, 0.2, 0.09, 0.3, 0.36, DingPainter._brass);
    pen.cylinder(0.5, 0.2, 0.09, 0.88, 0.94, DingPainter._brass);
    pen.onFront(0.24, () {
      pen.c.drawCircle(const Offset(0.52, 1.13), 0.235, Paint()..color = withAlpha(DingPainter._black, 0.35));
      _messuhr(pen.c, const Offset(0.5, 1.15), 0.235, math.pi * 0.75);
      pen.c.drawArc(Rect.fromCircle(center: const Offset(0.5, 1.15), radius: 0.15), 1.9, 0.9, false, _strich(withAlpha(DingPainter._white, 0.8), 0.022));
    });
  }

  void _rechenmaschine(IsoPen pen) {
    pen.box(0.2, 0.3, 0.72, 0.68, 0.5, 0.56, pal.darkWood);
    pen.box(0.23, 0.33, 0.69, 0.5, 0.56, 0.78, shade(_eisen, 0.04));
    pen.poly([pen.p(0.23, 0.5, 0.76), pen.p(0.69, 0.5, 0.76), pen.p(0.69, 0.66, 0.6), pen.p(0.23, 0.66, 0.6)], pen.fill(shade(_eisen, 0.18)));
    for (var i = 0; i < 6; i++) {
      for (var k = 0; k < 3; k++) {
        final v = 0.53 + k * 0.045, z = 0.745 - k * 0.046;
        pen.c.drawCircle(pen.p(0.275 + i * 0.074, v, z), 1.7, pen.fill(i.isEven ? const Color(0xFFF3EAD4) : DingPainter._brass));
      }
    }
    pen.onFront(0.5, () => pen.c.drawRRect(_rund(0.28, 0.77, 0.64, 0.79, 0.005), Paint()..color = DingPainter._papier));
    // Papierstreifen und Kurbel
    pen.poly([pen.p(0.36, 0.38, 0.78), pen.p(0.56, 0.38, 0.78), pen.p(0.56, 0.34, 0.92), pen.p(0.36, 0.34, 0.92)], pen.fill(DingPainter._papier));
    final a = pen.p(0.7, 0.44, 0.68), b = pen.p(0.82, 0.44, 0.8);
    pen.c.drawLine(a, b, pen.stroke(DingPainter._chrom, 2.4));
    pen.c.drawCircle(b, 3, pen.fill(const Color(0xFF8A2F2A)));
    // Kassenbuch daneben
    pen.box(0.76, 0.56, 0.94, 0.78, 0.5, 0.55, _tannen);
  }

  void _sprachrohr(IsoPen pen) {
    pen.box(0.28, 0.06, 0.72, 0.13, 0.56, 1.3, shade(pal.wood, -0.24));
    pen.cylinder(0.5, 0.2, 0.05, 0, 1.0, DingPainter._brass);
    pen.cylinder(0.5, 0.2, 0.085, 0.24, 0.3, shade(DingPainter._brass, -0.15));
    pen.cylinder(0.5, 0.2, 0.085, 0.9, 0.96, shade(DingPainter._brass, -0.15));
    // Knie und Trichter nach vorn
    final a = pen.p(0.5, 0.2, 1.02), b = pen.p(0.5, 0.44, 1.12);
    pen.c.drawLine(a, b, pen.stroke(shade(DingPainter._brass, -0.25), 8));
    pen.c.drawLine(a.translate(-1, -1), b.translate(-1, -1), pen.stroke(DingPainter._brass, 5));
    pen.onFront(0.48, () {
      final c = pen.c;
      const m = Offset(0.5, 1.13);
      c.drawCircle(m, 0.17, Paint()..color = shade(DingPainter._brass, -0.25));
      c.drawCircle(m, 0.155, Paint()..color = shade(DingPainter._brass, 0.18));
      c.drawCircle(m, 0.115, Paint()..shader = Gradient.radial(m + const Offset(0.03, -0.03), 0.13, [const Color(0xFF241A10), shade(DingPainter._brass, -0.45)]));
      c.drawArc(Rect.fromCircle(center: m, radius: 0.15), 1.8, 1.1, false, _strich(shade(DingPainter._brass, 0.65), 0.02));
    });
    // Stöpsel an der Kette
    final k = pen.p(0.62, 0.3, 0.84);
    pen.c.drawPath(
        Path()
          ..moveTo(b.dx + 5, b.dy + 5)
          ..quadraticBezierTo(k.dx + 4, k.dy - 4, k.dx, k.dy),
        pen.stroke(shade(DingPainter._brass, -0.1), 1.2));
    pen.c.drawCircle(k.translate(0, 2), 3, pen.fill(pal.darkWood));
  }

  void _malsachen(IsoPen pen) {
    for (final (i, f) in const [_himbeer, _minze, Color(0xFFE8C45A), Color(0xFF6A8FC4), _leinen].indexed) {
      final u = 0.14 + (i % 3) * 0.13, v = 0.26 + (i ~/ 3) * 0.15;
      pen.cylinder(u, v, 0.05, 0.5, 0.58, DingPainter._white, top: f);
      pen.oval(u, v, 0.581, 0.038, pen.fill(f));
    }
    // Glas mit Pinseln
    pen.cylinder(0.64, 0.28, 0.06, 0.5, 0.64, withAlpha(const Color(0xFFCFE6EA), 0.8), top: withAlpha(const Color(0xFFDDEFF2), 0.9));
    for (final (dx, l, f) in const [(-5.0, 20.0, _himbeer), (0.0, 23.0, _minze), (5.0, 18.0, Color(0xFFE8C45A))]) {
      final o = pen.p(0.64, 0.28, 0.62), e = o.translate(dx, -l);
      pen.c.drawLine(o, e, pen.stroke(pal.darkWood, 1.6));
      pen.c.drawLine(e, e.translate(dx * 0.16, -4), pen.stroke(f, 2.8));
    }
    // Teller mit halb bemalten Pralinen
    pen.oval(0.42, 0.66, 0.505, 0.19, pen.fill(const Color(0xFFCFC9BC)));
    pen.oval(0.42, 0.66, 0.512, 0.18, pen.fill(DingPainter._white));
    for (final (i, (dx, dy)) in const [(-9.0, -1.0), (0.0, -4.0), (9.0, -1.0), (-4.0, 4.0), (5.0, 4.0)].indexed) {
      final o = pen.p(0.42, 0.66, 0.53).translate(dx, dy);
      pen.c.drawOval(Rect.fromCenter(center: o, width: 8, height: 6), pen.fill(i.isEven ? _dunkle : _milch));
      if (i < 3) pen.c.drawCircle(o.translate(0, -1), 1.5, pen.fill([_himbeer, _minze, const Color(0xFFE8C45A)][i]));
    }
    pen.c.drawLine(pen.p(0.68, 0.74, 0.51), pen.p(0.86, 0.56, 0.52), pen.stroke(pal.darkWood, 1.8));
    pen.c.drawLine(pen.p(0.68, 0.74, 0.51), pen.p(0.65, 0.77, 0.51), pen.stroke(_himbeer, 2.8));
  }

  void _marzipanschloss(IsoPen pen) {
    const rosa = Color(0xFFE79BB0);
    pen.box(0.1, 0.14, 0.9, 0.86, 0.45, 0.49, _minze);
    void turm(double u, double v, double r, double z, double dach) {
      pen.cylinder(u, v, r, 0.49, z, _marzipan);
      pen.cylinder(u, v, r * 1.18, z - 0.02, z + 0.03, shade(_marzipan, 0.2));
      final b = pen.p(u, v, z + 0.03), s = pen.p(u, v, z + dach), w = r * 1.3 * 64;
      pen.c.drawPath(
          Path()
            ..moveTo(b.dx - w, b.dy)
            ..lineTo(s.dx, s.dy)
            ..lineTo(b.dx + w, b.dy)
            ..quadraticBezierTo(b.dx, b.dy + w * 0.7, b.dx - w, b.dy)
            ..close(),
          Paint()..shader = Gradient.linear(Offset(b.dx - w, 0), Offset(b.dx + w, 0), [shade(rosa, 0.3), rosa, shade(rosa, -0.35)], const [0, 0.45, 1]));
      pen.c.drawCircle(s, 1.8, pen.fill(const Color(0xFFE8C45A)));
      pen.c.drawLine(pen.p(u, v, 0.62).translate(0, r * 30), pen.p(u, v, 0.7).translate(0, r * 30), pen.stroke(_dunkle, 2.6));
    }

    pen.part(0.24, 0.26, () => turm(0.24, 0.26, 0.085, 0.86, 0.28));
    pen.part(0.76, 0.26, () => turm(0.76, 0.26, 0.085, 0.82, 0.28));
    pen.part(0.5, 0.46, () {
      pen.box(0.28, 0.32, 0.72, 0.64, 0.49, 0.76, _marzipan);
      pen.onFront(0.64, () {
        final c = pen.c;
        c.drawPath(
            Path()
              ..moveTo(0.42, 0.49)
              ..lineTo(0.42, 0.62)
              ..arcToPoint(const Offset(0.58, 0.62), radius: const Radius.circular(0.08), clockwise: false)
              ..lineTo(0.58, 0.49)
              ..close(),
            Paint()..color = _dunkle);
        for (final u in const [0.34, 0.66]) {
          c.drawRRect(_rund(u - 0.03, 0.6, u + 0.03, 0.68, 0.02), Paint()..color = rosa);
        }
        for (var i = 0; i < 6; i++) {
          c.drawRect(Rect.fromLTWH(0.285 + i * 0.075, 0.76, 0.045, 0.045), Paint()..color = shade(_marzipan, 0.12));
        }
      });
      turm(0.5, 0.42, 0.11, 0.98, 0.3);
    });
    pen.part(0.24, 0.74, () => turm(0.24, 0.74, 0.08, 0.72, 0.24));
    pen.part(0.76, 0.74, () => turm(0.76, 0.74, 0.08, 0.74, 0.24));
    pen.flush();
    // Zuckerperlen am Rand
    for (var i = 0; i < 7; i++) {
      pen.c.drawCircle(pen.p(0.14 + i * 0.12, 0.84, 0.5), 1.7, pen.fill([_himbeer, DingPainter._white, const Color(0xFFE8C45A)][i % 3]));
    }
  }

  void _zuckerblumen(IsoPen pen) => _regal(pen, 1.5, 3, shade(pal.wood, 0.08), (c, z, h, i) {
        c.drawRect(Rect.fromLTRB(0.1, z, 0.9, z + 0.06), Paint()..color = DingPainter._weissBlech);
        for (var k = 0; k < 5; k++) {
          final m = Offset(0.17 + k * 0.165, z + 0.15 + (k.isOdd ? 0.05 : 0));
          final f = [const Color(0xFFE79BB0), const Color(0xFFF3E08A), DingPainter._white, const Color(0xFFB69BD8)][(k + i) % 4];
          c.drawLine(Offset(m.dx, z + 0.06), m, _strich(_tannen, 0.014));
          for (var b = 0; b < 5; b++) {
            final a = b * math.pi * 0.4 + 0.3;
            c.drawCircle(m + Offset(math.cos(a), math.sin(a)) * 0.042, 0.034, Paint()..color = shade(f, b.isEven ? 0.08 : -0.06));
          }
          c.drawCircle(m, 0.024, Paint()..color = const Color(0xFFE0A030));
        }
      });

  void _farbregal(IsoPen pen) => _regal(pen, 1.5, 3, shade(pal.wood, 0.08), (c, z, h, i) {
        const farben = [_himbeer, Color(0xFFE8C45A), _minze, Color(0xFF6A8FC4), Color(0xFFD9793A), Color(0xFF8A5FA0)];
        for (var k = 0; k < 4; k++) {
          final u = 0.12 + k * 0.195, f = farben[(k + i * 2) % 6], g = 0.19 + ((k + i) % 2) * 0.05;
          c.drawRRect(_rund(u, z, u + 0.15, z + g, 0.02), Paint()..shader = Gradient.linear(Offset(u, 0), Offset(u + 0.15, 0), const [Color(0xFFFFFFFF), Color(0xFFE3DED4), Color(0xFFA9A294)], const [0, 0.5, 1]));
          c.drawRect(Rect.fromLTRB(u, z + g * 0.3, u + 0.15, z + g * 0.66), Paint()..color = f);
          c.drawRRect(_rund(u - 0.008, z + g - 0.02, u + 0.158, z + g + 0.03, 0.012), Paint()..color = shade(f, -0.2));
        }
      });
}
