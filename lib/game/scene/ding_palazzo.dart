part of 'ding_painter.dart';

/// Dinge aus dem venezianischen Palazzo: Spieluhr mit Tanzpaar, Kandelaber,
/// Spiegel, Cembalo, Harfe, Masken, Gipsköpfe, Pfau und Gondel.
extension _Palazzo on DingPainter {
  static const _gold = Color(0xFFDDAE48);
  static const _altgold = Color(0xFFA87A2C);
  static const _elfenbein = Color(0xFFF1E9DA);
  static const _wein = Color(0xFF8C2440);
  static const _petrol = Color(0xFF2F7C80);
  static const _gips = Color(0xFFEDEAE3);
  static const _nachtblau = Color(0xFF252B58);
  static const _wachs = Color(0xFFF3E6C4);
  static const _silber = Color(0xFFC9D2DA);
  static const _haut = Color(0xFFE2B08C);
  static const _krapfen = Color(0xFFC98A45);
  static const _lack = Color(0xFF17161F);

  bool palazzo(IsoPen pen, PropDef p, Rng rng) {
    switch (p.gestalt) {
      case 'pal_spieluhr':
        _spieluhr(pen);
      case 'pal_kandelaber':
        _kandelaber(pen, gross: true);
      case 'pal_leuchter':
        _kandelaber(pen, gross: false);
      case 'pal_spiegel':
        _wandspiegel(pen);
      case 'pal_thron':
        _thron(pen);
      case 'pal_cembalo':
        _cembalo(pen);
      case 'pal_harfe':
        _harfe(pen);
      case 'pal_notenstaender':
        _notenstaender(pen);
      case 'pal_masken':
        _maskenwand(pen, schnabel: false);
      case 'pal_schnabel':
        _maskenwand(pen, schnabel: true);
      case 'pal_gipskoepfe':
        _gipskoepfe(pen);
      case 'pal_gipsbueste':
        _bueste(pen, marmor: false);
      case 'pal_karneval':
        _bueste(pen, marmor: true);
      case 'pal_puppen':
        _puppentheater(pen);
      case 'pal_pfau':
        _pfau(pen);
      case 'pal_gondel_heck':
        _gondelstueck(pen, 1);
      case 'pal_gondel_mitte':
        _gondelstueck(pen, 0);
      case 'pal_gondel_bug':
        _gondelstueck(pen, -1);
      case 'pal_pfahl':
        _pfahl(pen, blau: p.x.isOdd);
      case 'pal_wassertor':
        _wassertor(pen);
      case 'pal_orangen':
        _orangenbaum(pen, rng);
      case 'pal_stundenkerze':
        _stundenkerze(pen);
      case 'pal_tafel':
        _krapfentafel(pen, p.x % 3);
      case 'pal_schuhe':
        _schuhkiste(pen);
      case 'pal_loewen':
        _loewenregal(pen);
      case 'pal_ruder':
        _ruderstaender(pen);
      case 'pal_besen':
        _besenecke(pen, besen: true);
      case 'pal_besendame':
        _besenecke(pen, besen: true, dame: true);
      case 'pal_vorhang':
        _besenecke(pen);
      case 'pal_staender':
        _mantelstaender(pen);
      case 'pal_umhaenge':
        _umhaenge(pen);
      case 'pal_schminke':
        _putztisch(pen);
      case 'pal_herd':
        _krapfenherd(pen);
      case 'pal_becken':
        _spuelstein(pen);
      case 'pal_dosen':
        _dosenregal(pen);
      case 'pal_zuckertisch':
        _zuckertisch(pen);
      case 'pal_werktisch':
        _goldtisch(pen);
      case 'pal_loewe':
        _steinloewe(pen);
      case 'pal_livreen':
        _livreen(pen);
      case 'pal_orangenkiste':
        _orangenkiste(pen);
      default:
        return false;
    }
    return true;
  }

  // --- Bausteine -------------------------------------------------------------

  /// Warmes Licht um eine Kerze, dazu die Flamme.
  void _kerzenflamme(Canvas c, Offset o, [double g = 1]) {
    c.drawCircle(o.translate(0, -4 * g), 9 * g, Paint()..shader = Gradient.radial(o.translate(0, -4 * g), 9 * g, const [Color(0x66FFD07A), Color(0x00FFD07A)]));
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy - 8.4 * g)
        ..quadraticBezierTo(o.dx + 2.9 * g, o.dy - 3 * g, o.dx, o.dy)
        ..quadraticBezierTo(o.dx - 2.9 * g, o.dy - 3 * g, o.dx, o.dy - 8.4 * g),
      Paint()..color = const Color(0xFFFFB648),
    );
    c.drawOval(Rect.fromCenter(center: o.translate(0, -2.6 * g), width: 2 * g, height: 4 * g), Paint()..color = const Color(0xFFFFF3C4));
  }

  /// Schlanke Wachskerze, Fuß bei [o], [h] Bildpunkte hoch.
  Offset _wachskerze(Canvas c, Offset o, double h, [double w = 2.8]) {
    c
      ..drawLine(o, o.translate(0, -h), _strich(shade(_wachs, -0.16), w)..strokeCap = StrokeCap.butt)
      ..drawLine(o.translate(-w * 0.2, 0), o.translate(-w * 0.2, -h), _strich(_wachs, w * 0.5)..strokeCap = StrokeCap.butt);
    return o.translate(0, -h);
  }

  /// Halbmaske, Mitte bei [m] in den Maßen der Fläche; [w] halbe Breite.
  void _halbmaske(Canvas c, Offset m, double w, Color col, {Color? rand, bool feder = false}) {
    final h = w * 0.52;
    if (feder) {
      for (final (i, f) in const [(0, Color(0xFFC23B5E)), (1, Color(0xFFF1E9DA)), (2, Color(0xFF2F7C80))]) {
        c.drawPath(
          Path()
            ..moveTo(m.dx, m.dy + h * 0.5)
            ..quadraticBezierTo(m.dx + (i - 1) * w * 0.8 - w * 0.2, m.dy + h * 2.2, m.dx + (i - 1) * w * 0.95, m.dy + h * 2.9)
            ..quadraticBezierTo(m.dx + (i - 1) * w * 0.5 + w * 0.3, m.dy + h * 1.6, m.dx, m.dy + h * 0.5),
          Paint()..color = f,
        );
      }
    }
    final umriss = Path()
      ..moveTo(m.dx, m.dy + h * 0.55)
      ..quadraticBezierTo(m.dx + w * 0.55, m.dy + h * 1.15, m.dx + w, m.dy + h * 0.7)
      ..quadraticBezierTo(m.dx + w * 0.96, m.dy - h * 0.7, m.dx + w * 0.38, m.dy - h * 0.72)
      ..quadraticBezierTo(m.dx + w * 0.12, m.dy - h * 0.6, m.dx, m.dy - h * 0.12)
      ..quadraticBezierTo(m.dx - w * 0.12, m.dy - h * 0.6, m.dx - w * 0.38, m.dy - h * 0.72)
      ..quadraticBezierTo(m.dx - w * 0.96, m.dy - h * 0.7, m.dx - w, m.dy + h * 0.7)
      ..quadraticBezierTo(m.dx - w * 0.55, m.dy + h * 1.15, m.dx, m.dy + h * 0.55)
      ..close();
    c.drawPath(umriss, Paint()..color = col);
    c.drawPath(umriss, _strich(rand ?? shade(col, 0.4), w * 0.1));
    for (final s in const [-1, 1]) {
      c.drawOval(Rect.fromCenter(center: m + Offset(s * w * 0.46, h * 0.12), width: w * 0.44, height: h * 0.5), Paint()..color = const Color(0xFF14121A));
    }
  }

  /// Ganzes Gesicht mit Farbe [col], Mitte bei [m], halbe Breite [w].
  void _gesichtsmaske(Canvas c, Offset m, double w, Color col, {Color wange = const Color(0xFFE79A8E), bool sonne = false}) {
    if (sonne) {
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6, b = a + 0.22, d = a - 0.22;
        c.drawPath(
          Path()
            ..moveTo(m.dx + math.cos(b) * w * 1.0, m.dy + math.sin(b) * w * 1.15)
            ..lineTo(m.dx + math.cos(a) * w * (i.isEven ? 1.75 : 1.5), m.dy + math.sin(a) * w * (i.isEven ? 1.85 : 1.6))
            ..lineTo(m.dx + math.cos(d) * w * 1.0, m.dy + math.sin(d) * w * 1.15)
            ..close(),
          Paint()..color = i.isEven ? _gold : _altgold,
        );
      }
    }
    final r = Rect.fromCenter(center: m, width: w * 2, height: w * 2.5);
    c.drawOval(r, Paint()..color = shade(col, -0.18));
    c.drawOval(r.translate(-w * 0.07, w * 0.04).deflate(w * 0.08), Paint()..color = col);
    for (final s in const [-1, 1]) {
      c.drawOval(Rect.fromCenter(center: m + Offset(s * w * 0.42, w * 0.3), width: w * 0.46, height: w * 0.24), Paint()..color = const Color(0xFF14121A));
      c.drawCircle(m + Offset(s * w * 0.52, -w * 0.25), w * 0.17, Paint()..color = withAlpha(wange, 0.7));
      c.drawLine(m + Offset(s * w * 0.2, w * 0.58), m + Offset(s * w * 0.66, w * 0.64), _strich(shade(col, -0.5), w * 0.08));
    }
    c.drawLine(m + Offset(0, w * 0.3), m + Offset(0, -w * 0.22), _strich(shade(col, -0.28), w * 0.1));
    c.drawOval(Rect.fromCenter(center: m + Offset(0, -w * 0.62), width: w * 0.5, height: w * 0.2), Paint()..color = _wein);
  }

  // --- Ballsaal --------------------------------------------------------------

  /// Schrankhoher Musikautomat: oben die kleine Bühne mit dem Tanzpaar
  /// (bewegt, siehe [spieluhrPaar]), unten die Messingwalze hinter Glas.
  void _spieluhr(IsoPen pen) {
    const holz = Color(0xFF5A2B22);
    pen.box(0.02, 0.08, 0.98, 0.72, 0, 0.16, shade(holz, -0.2));
    pen.box(0.07, 0.12, 0.93, 0.66, 0.16, 1.62, holz);
    pen.box(0.02, 0.08, 0.98, 0.72, 1.62, 1.7, shade(_gold, -0.06));
    pen.onSide(pen.sideU(0.07, 0.93), () {
      final c = pen.c;
      c.drawRRect(_rund(0.2, 0.26, 0.58, 0.74, 0.03), _strich(_altgold, 0.018));
      c.drawRRect(_rund(0.2, 0.86, 0.58, 1.52, 0.03), _strich(_altgold, 0.018));
    });
    pen.onFront(0.66, () {
      final c = pen.c;
      // Bühne im Bogen
      final bogen = Path()
        ..moveTo(0.18, 0.84)
        ..lineTo(0.18, 1.2)
        ..arcToPoint(const Offset(0.82, 1.2), radius: const Radius.circular(0.33), clockwise: false)
        ..lineTo(0.82, 0.84)
        ..close();
      c.drawPath(bogen, Paint()..shader = Gradient.linear(const Offset(0, 1.52), const Offset(0, 0.84), const [_nachtblau, Color(0xFF6E5A9C)]));
      for (final (u, z) in const [(0.3, 1.26), (0.4, 1.4), (0.52, 1.32), (0.64, 1.42), (0.72, 1.24), (0.27, 1.1), (0.75, 1.08)]) {
        c.drawCircle(Offset(u, z), 0.011, Paint()..color = const Color(0xFFFFF3C4));
      }
      // Mond und gemalte Häuser
      c.drawCircle(const Offset(0.64, 1.2), 0.06, Paint()..color = const Color(0xFFFBE9B4));
      c.drawPath(
        Path()..addPolygon(const [Offset(0.18, 0.88), Offset(0.18, 1.02), Offset(0.27, 1.06), Offset(0.27, 0.98), Offset(0.36, 0.98), Offset(0.36, 1.1), Offset(0.4, 1.16), Offset(0.44, 1.1), Offset(0.44, 0.96), Offset(0.6, 0.96), Offset(0.6, 1.03), Offset(0.7, 1.03), Offset(0.7, 0.99), Offset(0.82, 1.05), Offset(0.82, 0.88)], true),
        Paint()..color = const Color(0xFF34306A),
      );
      c.drawRect(const Rect.fromLTRB(0.18, 0.84, 0.82, 0.9), Paint()..color = shade(_gold, -0.2));
      c.drawPath(bogen, _strich(_gold, 0.04));
      c.drawPath(bogen, _strich(shade(_gold, 0.4), 0.012));
      // Samtvorhang
      for (final s in const [-1, 1]) {
        c.drawPath(
          Path()
            ..moveTo(0.5 + s * 0.31, 1.24)
            ..quadraticBezierTo(0.5 + s * 0.3, 1.46, 0.5 + s * 0.06, 1.5)
            ..quadraticBezierTo(0.5 + s * 0.2, 1.3, 0.5 + s * 0.24, 1.14)
            ..lineTo(0.5 + s * 0.27, 0.92)
            ..lineTo(0.5 + s * 0.31, 0.92)
            ..close(),
          Paint()..color = _wein,
        );
        c.drawLine(Offset(0.5 + s * 0.235, 1.14), Offset(0.5 + s * 0.31, 1.12), _strich(_gold, 0.022));
      }
      // Walze mit Stiften
      c.drawRRect(_rund(0.16, 0.26, 0.84, 0.72, 0.03), Paint()..color = const Color(0xFF1B1114));
      c.drawRRect(_rund(0.16, 0.26, 0.84, 0.72, 0.03), _strich(_gold, 0.028));
      c.drawRect(const Rect.fromLTRB(0.22, 0.38, 0.78, 0.6), Paint()..shader = Gradient.linear(const Offset(0, 0.6), const Offset(0, 0.38), const [Color(0xFFF5DC92), Color(0xFFC08E35), Color(0xFF6D4A17)], const [0, 0.5, 1]));
      for (var i = 0; i < 26; i++) {
        c.drawCircle(Offset(0.24 + (i * 37 % 53) / 100, 0.4 + (i * 29 % 19) / 100), 0.009, Paint()..color = const Color(0xFF4B3110));
      }
      for (var i = 0; i < 14; i++) {
        c.drawLine(Offset(0.235 + i * 0.041, 0.3), Offset(0.235 + i * 0.041, 0.37), _strich(_silber, 0.013));
      }
      c.drawPath(Path()..addPolygon(const [Offset(0.2, 0.7), Offset(0.36, 0.7), Offset(0.26, 0.28), Offset(0.18, 0.28)], true), Paint()..color = withAlpha(DingPainter._white, 0.1));
    });
    // Giebel mit goldener Sonne
    pen.onFront(0.715, () {
      final c = pen.c;
      c.drawPath(
        Path()
          ..moveTo(0.08, 1.7)
          ..quadraticBezierTo(0.22, 1.72, 0.26, 1.82)
          ..quadraticBezierTo(0.5, 2.06, 0.74, 1.82)
          ..quadraticBezierTo(0.78, 1.72, 0.92, 1.7)
          ..close(),
        Paint()..color = shade(holz, 0.1),
      );
      _gesichtsmaske(c, const Offset(0.5, 1.82), 0.08, _gold, sonne: true);
    });
    // Kurbel
    pen.box(0.93, 0.36, 1.02, 0.42, 0.52, 0.57, DingPainter._brass);
    pen.c.drawLine(pen.p(1.02, 0.39, 0.55), pen.p(1.02, 0.39, 0.74), pen.stroke(DingPainter._brass, 2.4));
    pen.c.drawCircle(pen.p(1.05, 0.39, 0.76), 3, pen.fill(_elfenbein));
  }

  /// Das Paar auf der Bühne der Spieluhr dreht sich und wandert dabei hin und her.
  void spieluhrPaar(IsoPen pen, double t) {
    pen.onFront(0.661, () {
      final c = pen.c;
      final x = 0.5 + math.sin(t * 0.45) * 0.07, dreh = math.cos(t * 1.3);
      final hub = 0.005 * math.sin(t * 5.2).abs();
      c.drawOval(Rect.fromCenter(center: Offset(x, 0.905), width: 0.24, height: 0.025), Paint()..color = const Color(0x55000000));
      final d = Offset(x + dreh * 0.05, 0.905 + hub), h = Offset(x - dreh * 0.05, 0.905 + hub);
      void dame() {
        c.drawPath(
          Path()
            ..moveTo(d.dx - 0.075, d.dy)
            ..quadraticBezierTo(d.dx - 0.05, d.dy + 0.11, d.dx, d.dy + 0.13)
            ..quadraticBezierTo(d.dx + 0.05, d.dy + 0.11, d.dx + 0.075, d.dy)
            ..close(),
          Paint()..color = const Color(0xFFE6738C),
        );
        c.drawLine(d.translate(0, 0.12), d.translate(0, 0.18), _strich(const Color(0xFFC64C6C), 0.035));
        c.drawCircle(d.translate(0, 0.222), 0.024, Paint()..color = _haut);
        c.drawCircle(d.translate(-dreh * 0.006, 0.243), 0.026, Paint()..color = _elfenbein);
      }

      void herr() {
        c.drawLine(h.translate(-0.012, 0), h.translate(-0.01, 0.08), _strich(_elfenbein, 0.018));
        c.drawLine(h.translate(0.014, 0), h.translate(0.01, 0.08), _strich(_elfenbein, 0.018));
        c.drawLine(h.translate(0, 0.09), h.translate(0, 0.18), _strich(_petrol, 0.046));
        c.drawCircle(h.translate(0, 0.226), 0.024, Paint()..color = _haut);
        c.drawLine(h.translate(-0.034, 0.247), h.translate(0.034, 0.247), _strich(_lack, 0.018));
      }

      final arm = _strich(_haut, 0.013);
      if (math.sin(t * 1.3) > 0) {
        dame();
        c.drawLine(d.translate(0, 0.165), h.translate(0, 0.165), arm);
        herr();
      } else {
        herr();
        c.drawLine(d.translate(0, 0.165), h.translate(0, 0.165), arm);
        dame();
      }
    });
  }

  static const _armeGross = [(-0.34, 1.22), (-0.2, 1.36), (0.0, 1.5), (0.2, 1.36), (0.34, 1.22)];
  static const _armeKlein = [(-0.2, 0.98), (0.0, 1.1), (0.2, 0.98)];

  void _kandelaber(IsoPen pen, {required bool gross}) {
    pen.oval(0.5, 0.5, 0, 0.26, pen.fill(const Color(0x40000000)));
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.06, _altgold, top: _gold);
    pen.cylinder(0.5, 0.5, 0.12, 0.06, 0.16, _gold, rTop: 0.05);
    final oben = gross ? 1.44 : 1.04;
    pen.cylinder(0.5, 0.5, 0.035, 0.16, oben, _gold);
    for (final z in gross ? const [0.42, 0.78, 1.08] : const [0.4, 0.74]) {
      pen.sphere(0.5, 0.5, z, 0.07, _gold, squash: 0.7);
    }
    final c = pen.c;
    // Arme in der Bildebene, damit sie aus jeder Richtung gleich aussehen.
    for (final (du, z) in gross ? _armeGross : _armeKlein) {
      final fuss = pen.p(0.5, 0.5, gross ? 1.02 : 0.78), kopf = pen.p(0.5, 0.5, z).translate(du * 58, 0);
      if (du != 0) {
        final weg = Path()
          ..moveTo(fuss.dx, fuss.dy)
          ..cubicTo(fuss.dx + du * 30, fuss.dy + 6, kopf.dx, fuss.dy + 4, kopf.dx, kopf.dy + 2);
        c
          ..drawPath(weg, pen.stroke(_altgold, 3))
          ..drawPath(weg, pen.stroke(shade(_gold, 0.2), 1.3));
      }
      c.drawOval(Rect.fromCenter(center: kopf, width: 9, height: 4), pen.fill(_gold));
      _kerzenflamme(c, _wachskerze(c, kopf.translate(0, -1), gross ? 9 : 10));
    }
    if (gross) {
      // Kristalltropfen
      for (final (du, z) in const [(-0.27, 1.1), (-0.12, 1.02), (0.12, 1.02), (0.27, 1.1)]) {
        final o = pen.p(0.5, 0.5, z).translate(du * 58, 5);
        c.drawPath(Path()..addPolygon([o.translate(0, -3.4), o.translate(1.7, 0), o.translate(0, 3.4), o.translate(-1.7, 0)], true), pen.fill(const Color(0xCCDDF1FA)));
      }
    }
  }

  /// Hoher Spiegel in goldenem Rahmen, unten eine schmale Konsole.
  void _wandspiegel(IsoPen pen) {
    pen.box(0.08, 0.06, 0.92, 0.16, 0.08, 1.74, _altgold);
    pen.onFront(0.16, () {
      final c = pen.c;
      final rahmen = Path()
        ..moveTo(0.08, 0.1)
        ..lineTo(0.92, 0.1)
        ..lineTo(0.92, 1.5)
        ..quadraticBezierTo(0.92, 1.72, 0.66, 1.74)
        ..quadraticBezierTo(0.58, 1.9, 0.5, 1.92)
        ..quadraticBezierTo(0.42, 1.9, 0.34, 1.74)
        ..quadraticBezierTo(0.08, 1.72, 0.08, 1.5)
        ..close();
      c.drawPath(rahmen, Paint()..color = _gold);
      c.drawPath(rahmen, _strich(shade(_gold, 0.35), 0.014));
      final glas = Path()
        ..moveTo(0.18, 0.2)
        ..lineTo(0.82, 0.2)
        ..lineTo(0.82, 1.46)
        ..quadraticBezierTo(0.8, 1.64, 0.5, 1.66)
        ..quadraticBezierTo(0.2, 1.64, 0.18, 1.46)
        ..close();
      c.drawPath(glas, Paint()..shader = Gradient.linear(const Offset(0.2, 1.6), const Offset(0.8, 0.2), const [Color(0xFFBFD6E4), Color(0xFF6E8CA8), Color(0xFF34466A)], const [0, 0.45, 1]));
      c.save();
      c.clipPath(glas);
      // Kerzen, die sich darin spiegeln
      for (final (u, z, r) in const [(0.34, 1.28, 0.05), (0.52, 1.38, 0.06), (0.68, 1.26, 0.05), (0.42, 1.12, 0.035), (0.62, 1.1, 0.035)]) {
        c.drawCircle(Offset(u, z), r * 1.8, Paint()..shader = Gradient.radial(Offset(u, z), r * 1.8, const [Color(0xCCFFE3A0), Color(0x00FFE3A0)]));
      }
      final glanz = Paint()..color = withAlpha(DingPainter._white, 0.22);
      c.drawPath(Path()..addPolygon(const [Offset(0.18, 1.2), Offset(0.5, 1.7), Offset(0.64, 1.7), Offset(0.18, 0.98)], true), glanz);
      c.drawPath(Path()..addPolygon(const [Offset(0.18, 0.88), Offset(0.7, 1.7), Offset(0.74, 1.7), Offset(0.18, 0.82)], true), glanz);
      c.restore();
      c.drawPath(glas, _strich(_altgold, 0.02));
      // Muschel oben, Rosetten an den Ecken
      for (var i = -2; i <= 2; i++) {
        c.drawLine(const Offset(0.5, 1.72), Offset(0.5 + i * 0.035, 1.86 - i.abs() * 0.018), _strich(shade(_gold, 0.45), 0.02));
      }
      for (final (u, z) in const [(0.13, 0.15), (0.87, 0.15), (0.13, 1.48), (0.87, 1.48), (0.13, 0.82), (0.87, 0.82)]) {
        c.drawCircle(Offset(u, z), 0.034, Paint()..color = _altgold);
        c.drawCircle(Offset(u, z), 0.018, Paint()..color = shade(_gold, 0.5));
      }
    });
  }

  /// Goldener Armsessel mit einer Sonne auf der Lehne.
  void _thron(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.42, pen.fill(const Color(0x33000000)));
    pen.part(0.5, 0.18, () {
      pen.box(0.14, 0.12, 0.86, 0.24, 0.1, 1.08, _altgold);
      pen.onFront(0.24, () {
        final c = pen.c;
        final lehne = Path()
          ..moveTo(0.12, 0.3)
          ..lineTo(0.12, 1.06)
          ..quadraticBezierTo(0.3, 1.1, 0.36, 1.2)
          ..quadraticBezierTo(0.5, 1.34, 0.64, 1.2)
          ..quadraticBezierTo(0.7, 1.1, 0.88, 1.06)
          ..lineTo(0.88, 0.3)
          ..close();
        c.drawPath(lehne, Paint()..color = _gold);
        c.drawPath(lehne, _strich(shade(_gold, 0.35), 0.016));
        c.drawRRect(_rund(0.21, 0.4, 0.79, 1.0, 0.08), Paint()..color = _wein);
        c.drawRRect(_rund(0.21, 0.4, 0.79, 1.0, 0.08), _strich(_altgold, 0.02));
        for (final (u, z) in const [(0.32, 0.86), (0.5, 0.92), (0.68, 0.86), (0.32, 0.62), (0.5, 0.68), (0.68, 0.62)]) {
          c.drawCircle(Offset(u, z), 0.014, Paint()..color = _gold);
        }
        _gesichtsmaske(c, const Offset(0.5, 1.16), 0.06, shade(_gold, 0.2), sonne: true);
      });
    });
    for (final (u, v) in const [(0.14, 0.2), (0.8, 0.2), (0.14, 0.74), (0.8, 0.74)]) {
      pen.part(u, v, () => pen.box(u, v, u + 0.07, v + 0.07, 0, 0.3, _gold));
    }
    pen.flush();
    pen.box(0.12, 0.2, 0.88, 0.82, 0.26, 0.32, _gold);
    pen.box(0.17, 0.24, 0.83, 0.8, 0.32, 0.4, _wein, edge: withAlpha(const Color(0xFFE58CA0), 0.5));
    for (final u in const [0.12, 0.8]) {
      pen.box(u, 0.68, u + 0.07, 0.75, 0.32, 0.6, _gold);
      pen.box(u - 0.01, 0.22, u + 0.08, 0.82, 0.6, 0.66, shade(_gold, 0.1));
      pen.sphere(u + 0.035, 0.81, 0.63, 0.06, _gold);
    }
  }

  // --- Musikzimmer -------------------------------------------------------------

  void _cembalo(IsoPen pen) {
    const korpus = Color(0xFF3E7F78);
    for (final (u, v) in const [(0.12, 0.72), (0.84, 0.72), (0.24, 0.12)]) {
      pen.part(u, v, () {
        pen.cylinder(u, v, 0.05, 0, 0.12, _altgold, rTop: 0.03);
        pen.cylinder(u, v, 0.035, 0.12, 0.44, _gold, rTop: 0.06);
      });
    }
    pen.flush();
    // Geschweifter Kasten: gerade Seite links, Bogen rechts
    const rand = [(0.06, 0.02), (0.36, 0.02), (0.44, 0.2), (0.58, 0.38), (0.82, 0.5), (0.94, 0.6), (0.94, 0.84), (0.06, 0.84)];
    final sicht = pen.east ? const [(1, 0), (0, 7), (7, 6)] : const [(1, 2), (2, 3), (5, 6), (6, 7)];
    for (final (a, b) in sicht) {
      final (u0, v0) = rand[a];
      final (u1, v1) = rand[b];
      final hell = pen.east ? (a == 0 ? 0.05 : -0.08) : (a == 6 ? 0.05 : -0.16);
      pen.poly([pen.p(u0, v0, 0.44), pen.p(u1, v1, 0.44), pen.p(u1, v1, 0.66), pen.p(u0, v0, 0.66)], pen.fill(shade(korpus, hell)));
      pen.c.drawLine(pen.p(u0, v0, 0.5), pen.p(u1, v1, 0.5), pen.stroke(_gold, 1.2));
    }
    // Resonanzboden mit gemalter Blume und Saiten
    pen.poly([for (final (u, v) in rand) pen.p(u, v, 0.66)], pen.fill(const Color(0xFFE2C48E)));
    final saite = pen.stroke(withAlpha(const Color(0xFF7A5A2A), 0.8), 0.7);
    for (var i = 0; i < 10; i++) {
      final u = 0.12 + i * 0.078;
      pen.c.drawLine(pen.p(u, 0.62, 0.662), pen.p(u, 0.04 + math.max(0, u - 0.3) * 0.85, 0.662), saite);
    }
    pen.oval(0.26, 0.4, 0.663, 0.07, pen.fill(const Color(0xFF6B4A22)));
    pen.oval(0.26, 0.4, 0.663, 0.07, pen.stroke(_gold, 1.2));
    // Tasten: beim Cembalo sind die großen schwarz und die kleinen weiß
    pen.poly([pen.p(0.1, 0.66, 0.664), pen.p(0.9, 0.66, 0.664), pen.p(0.9, 0.84, 0.664), pen.p(0.1, 0.84, 0.664)], pen.fill(_lack));
    for (var i = 1; i < 18; i++) {
      final u = 0.1 + i * 0.8 / 18;
      pen.c.drawLine(pen.p(u, 0.66, 0.666), pen.p(u, 0.84, 0.666), pen.stroke(const Color(0xFF55535E), 0.6));
      if (i % 7 != 3 && i % 7 != 0) pen.c.drawLine(pen.p(u, 0.67, 0.672), pen.p(u, 0.76, 0.672), pen.stroke(_elfenbein, 1.5));
    }
    // Der Deckel steht offen, innen eine gemalte Lagune.
    final deckel = [pen.p(0.06, 0.02, 0.66), pen.p(0.06, 0.62, 0.66), pen.p(-0.06, 0.62, 1.36), pen.p(-0.06, 0.02, 1.36)];
    if (pen.east) {
      final d = [pen.p(0.06, 0.02, 0.66), pen.p(0.36, 0.02, 0.66), pen.p(0.4, -0.04, 1.3), pen.p(0.02, -0.04, 1.3)];
      pen.poly(d, pen.fill(const Color(0xFF8FC0CE)));
      pen.poly(d, pen.stroke(_gold, 2));
      return;
    }
    pen.poly(deckel, Paint()..shader = Gradient.linear(deckel[2], deckel[0], const [Color(0xFFF6D6A8), Color(0xFF9CC9D2), Color(0xFF3E7F8E)], const [0, 0.5, 1]));
    Offset q(double s, double h) => Offset.lerp(Offset.lerp(deckel[0], deckel[1], s), Offset.lerp(deckel[3], deckel[2], s), h)!;
    pen.poly([q(0.08, 0.42), q(0.08, 0.6), q(0.2, 0.62), q(0.26, 0.86), q(0.32, 0.62), q(0.5, 0.6), q(0.56, 0.72), q(0.64, 0.58), q(0.92, 0.56), q(0.92, 0.42)], pen.fill(const Color(0xFFC77A5C)));
    pen.poly([q(0.4, 0.22), q(0.5, 0.3), q(0.7, 0.3), q(0.82, 0.2), q(0.7, 0.16), q(0.5, 0.16)], pen.fill(_lack));
    pen.poly(deckel, pen.stroke(_gold, 2.2));
    pen.c.drawLine(pen.p(0.5, 0.36, 0.66), q(0.7, 0.9), pen.stroke(_altgold, 1.6));
  }

  /// Goldene Harfe; steht schräg im Raum, darum in der Bildebene gezeichnet.
  void _harfe(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.36, pen.fill(const Color(0x40000000)));
    pen.box(0.26, 0.36, 0.78, 0.64, 0, 0.12, _altgold);
    const f = Offset.zero;
    final c = pen.c, stand = pen.p(0.5, 0.5, 0.1);
    c.save();
    c.translate(stand.dx, stand.dy);
    c.scale(0.8);
    // Säule links, Hals als Schwung, Klangkörper rechts
    final kopf = f.translate(-15, -96), schulter = f.translate(17, -72), fuss = f.translate(8, 0);
    final saite = pen.stroke(const Color(0xFFFBEFD0), 0.8);
    for (var i = 1; i < 12; i++) {
      final t = i / 12;
      final oben = Offset(kopf.dx + (schulter.dx - kopf.dx) * t, kopf.dy + 10 + math.sin(t * math.pi) * 16 + (schulter.dy - kopf.dy - 6) * t * t);
      final unten = Offset.lerp(fuss.translate(-2, -8), schulter.translate(-2, 4), t)!;
      c.drawLine(oben, unten, i % 4 == 0 ? pen.stroke(const Color(0xFFC23B5E), 0.9) : saite);
    }
    final koerper = Path()
      ..moveTo(fuss.dx - 7, fuss.dy)
      ..lineTo(fuss.dx + 9, fuss.dy - 1)
      ..quadraticBezierTo(schulter.dx + 11, schulter.dy + 26, schulter.dx + 4, schulter.dy - 3)
      ..lineTo(schulter.dx - 3, schulter.dy)
      ..close();
    c
      ..drawPath(koerper, pen.fill(_altgold))
      ..drawPath(koerper, pen.stroke(_gold, 1.6));
    c
      ..drawLine(f.translate(-13, 0), kopf.translate(0, 6), pen.stroke(_altgold, 6.4))
      ..drawLine(f.translate(-14, 0), kopf.translate(-1, 6), pen.stroke(shade(_gold, 0.2), 3));
    for (final y in const [0.18, 0.5, 0.82]) {
      final o = Offset.lerp(f.translate(-13, 0), kopf.translate(0, 6), y)!;
      c.drawOval(Rect.fromCenter(center: o, width: 10, height: 5), pen.fill(_gold));
    }
    final hals = Path()
      ..moveTo(kopf.dx - 4, kopf.dy + 8)
      ..cubicTo(kopf.dx + 6, kopf.dy - 8, kopf.dx + 14, kopf.dy + 26, schulter.dx + 4, schulter.dy + 1);
    c
      ..drawPath(hals, pen.stroke(_altgold, 7))
      ..drawPath(hals, pen.stroke(_gold, 3.6));
    // Schnecke und kleiner Engelskopf
    c
      ..drawCircle(kopf.translate(-3, 2), 6.4, pen.fill(_gold))
      ..drawCircle(kopf.translate(-3, 2), 3.2, pen.stroke(_altgold, 1.6))
      ..drawCircle(kopf.translate(-4.6, 0), 1.6, pen.fill(shade(_gold, 0.6)));
    c.restore();
  }

  void _notenstaender(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.26, pen.fill(const Color(0x33000000)));
    for (final (u, v) in const [(0.28, 0.4), (0.72, 0.42), (0.5, 0.78)]) {
      pen.c.drawLine(pen.p(0.5, 0.5, 0.22), pen.p(u, v, 0.01), pen.stroke(_altgold, 2.8));
    }
    pen.cylinder(0.5, 0.5, 0.026, 0.2, 0.86, _gold);
    pen.sphere(0.5, 0.5, 0.52, 0.05, _gold);
    final o = [pen.p(0.2, 0.52, 0.78), pen.p(0.8, 0.52, 0.78), pen.p(0.8, 0.34, 1.16), pen.p(0.2, 0.34, 1.16)];
    pen.poly(o, pen.fill(_altgold));
    pen.poly(o, pen.stroke(_gold, 2));
    Offset q(double s, double h) => Offset.lerp(Offset.lerp(o[0], o[1], s), Offset.lerp(o[3], o[2], s), h)!;
    for (final (a, b) in const [(0.06, 0.49), (0.51, 0.94)]) {
      pen.poly([q(a, 0.06), q(b, 0.06), q(b, 0.96), q(a, 0.96)], pen.fill(DingPainter._papier));
      for (var i = 0; i < 4; i++) {
        final h = 0.18 + i * 0.2;
        for (final d in const [0.0, 0.035, 0.07]) {
          pen.c.drawLine(q(a + 0.04, h + d), q(b - 0.04, h + d), pen.stroke(const Color(0xFF8A8172), 0.5));
        }
        for (var k = 0; k < 4; k++) {
          pen.c.drawCircle(q(a + 0.08 + k * 0.09, h + (k * 5 + i * 3) % 4 * 0.03), 0.7, pen.fill(DingPainter._dunkel));
        }
      }
    }
    pen.c.drawLine(q(0, 0.02), q(1, 0.02), pen.stroke(shade(_gold, 0.3), 2.6));
  }

  // --- Maskenwerkstatt -----------------------------------------------------------

  void _maskenwand(IsoPen pen, {required bool schnabel}) {
    final holz = shade(pal.wood, -0.24);
    pen.box(0.03, 0.06, 0.97, 0.18, 0.06, 1.72, holz);
    pen.onFront(0.18, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.06, 0.1, 0.94, 1.68), Paint()..color = shade(holz, -0.3));
      for (final z in const [0.56, 1.1]) {
        c.drawLine(Offset(0.06, z), Offset(0.94, z), _strich(shade(holz, 0.2), 0.02));
      }
      if (!schnabel) {
        _gesichtsmaske(c, const Offset(0.28, 1.39), 0.15, _elfenbein);
        _gesichtsmaske(c, const Offset(0.7, 1.39), 0.125, _gold, sonne: true);
        _halbmaske(c, const Offset(0.28, 0.78), 0.2, _wein, rand: _gold, feder: true);
        _halbmaske(c, const Offset(0.72, 0.82), 0.2, _petrol, rand: _gold);
        _gesichtsmaske(c, const Offset(0.28, 0.33), 0.145, const Color(0xFF9A88C8), wange: _gold);
        _halbmaske(c, const Offset(0.7, 0.33), 0.2, const Color(0xFFEFE6D6), rand: _wein);
      } else {
        // Lange Vogelnasen, ganz ohne Brillengläser
        for (final (u, z, f, s) in const [(0.26, 1.42, _elfenbein, 1.4), (0.74, 1.42, Color(0xFFD8A24A), 1.4), (0.3, 0.88, Color(0xFFC23B5E), 1.4), (0.76, 0.86, _elfenbein, 1.4), (0.28, 0.36, Color(0xFF3C9296), 1.4), (0.74, 0.34, Color(0xFF8E7BC0), 1.4)]) {
          final m = Offset(u, z);
          c.drawOval(Rect.fromCenter(center: m, width: 0.2 * s, height: 0.24 * s), Paint()..color = shade(f, -0.12));
          c.drawOval(Rect.fromCenter(center: m.translate(-0.008, 0.008), width: 0.17 * s, height: 0.21 * s), Paint()..color = f);
          for (final d in const [-0.045, 0.045]) {
            c.drawCircle(m.translate(d * s, 0.03 * s), 0.026 * s, Paint()..color = const Color(0xFF14121A));
          }
          Offset q(double x, double y) => m + Offset(x * s, y * s);
          final spitze = q(-0.13, -0.24), l = q(-0.034, 0.01), r = q(0.036, 0.01), b1 = q(-0.05, -0.16), b2 = q(0.02, -0.18);
          c.drawPath(
            Path()
              ..moveTo(l.dx, l.dy)
              ..quadraticBezierTo(b1.dx, b1.dy, spitze.dx, spitze.dy)
              ..quadraticBezierTo(b2.dx, b2.dy, r.dx, r.dy)
              ..close(),
            Paint()..color = shade(f, 0.14),
          );
          c.drawPath(Path()..moveTo(spitze.dx, spitze.dy)..quadraticBezierTo(b2.dx, b2.dy, r.dx, r.dy), _strich(shade(f, -0.35), 0.014));
        }
      }
    });
  }

  /// Kopf auf Hals und Schultern aus Gips, Fuß der Schultern bei [o], Maßstab [g].
  void _kopf(Canvas c, Offset o, double g, {Color col = _gips, bool blick = true}) {
    final dunkel = Paint()..color = shade(col, -0.24), hell = Paint()..color = col;
    // y zeigt nach oben (Flächenmaß)
    c.drawPath(
      Path()
        ..moveTo(o.dx - 0.16 * g, o.dy)
        ..quadraticBezierTo(o.dx - 0.15 * g, o.dy + 0.1 * g, o.dx - 0.05 * g, o.dy + 0.13 * g)
        ..lineTo(o.dx - 0.045 * g, o.dy + 0.2 * g)
        ..lineTo(o.dx + 0.045 * g, o.dy + 0.2 * g)
        ..lineTo(o.dx + 0.05 * g, o.dy + 0.13 * g)
        ..quadraticBezierTo(o.dx + 0.15 * g, o.dy + 0.1 * g, o.dx + 0.16 * g, o.dy)
        ..close(),
      dunkel,
    );
    final kopf = Rect.fromCenter(center: o.translate(0, 0.3 * g), width: 0.19 * g, height: 0.25 * g);
    c.drawOval(kopf, dunkel);
    c.drawOval(kopf.translate(-0.008 * g, 0.006 * g).deflate(0.008 * g), hell);
    if (!blick) return;
    final linie = _strich(shade(col, -0.42), 0.012 * g);
    for (final s in const [-1, 1]) {
      c.drawLine(o.translate(s * 0.02 * g, 0.31 * g), o.translate(s * 0.058 * g, 0.312 * g), linie);
    }
    c.drawLine(o.translate(0, 0.31 * g), o.translate(-0.004 * g, 0.262 * g), linie);
    c.drawLine(o.translate(-0.024 * g, 0.232 * g), o.translate(0.024 * g, 0.232 * g), linie);
  }

  void _gipskoepfe(IsoPen pen) {
    _regal(pen, 1.62, 3, shade(pal.wood, -0.1), (c, z, h, i) {
      for (var k = 0; k < 3; k++) {
        final u = 0.22 + k * 0.28;
        if (i == 1 && k == 1) {
          // Ein Platz ist leer, nur ein heller Fleck im Staub.
          c.drawOval(Rect.fromLTRB(u - 0.09, z - 0.012, u + 0.09, z + 0.02), Paint()..color = withAlpha(DingPainter._white, 0.35));
          continue;
        }
        _kopf(c, Offset(u, z), 0.98, col: shade(_gips, (k * 3 + i) % 3 * -0.05));
        if (i == 2 && k == 0) _halbmaske(c, Offset(u - 0.004, z + 0.31), 0.09, _wein, rand: _gold);
        if (i == 0 && k == 2) _halbmaske(c, Offset(u - 0.004, z + 0.31), 0.09, _petrol, rand: _gold);
      }
    });
  }

  void _bueste(IsoPen pen, {required bool marmor}) {
    pen.oval(0.5, 0.52, 0, 0.36, pen.fill(const Color(0x33000000)));
    final sockel = marmor ? const Color(0xFFB9AFA6) : shade(pal.wood, -0.05);
    pen.box(0.2, 0.22, 0.8, 0.82, 0, 0.08, shade(sockel, -0.1));
    pen.box(0.27, 0.29, 0.73, 0.75, 0.08, 0.74, sockel);
    pen.box(0.22, 0.24, 0.78, 0.8, 0.74, 0.81, shade(sockel, 0.12));
    if (marmor) {
      pen.onFront(0.75, () => pen.c.drawRRect(_rund(0.34, 0.16, 0.66, 0.6, 0.02), _strich(shade(sockel, -0.25), 0.014)));
    } else {
      // Gipsspuren
      for (final (u, z) in const [(0.36, 0.6), (0.52, 0.52), (0.62, 0.64)]) {
        pen.c.drawLine(pen.p(u, 0.75, z), pen.p(u, 0.75, z - 0.16), pen.stroke(_gips, 2));
      }
    }
    final o = pen.p(0.5, 0.52, 0.81), c = pen.c;
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(1, -1);
    c.scale(marmor ? 66 : 68);
    _kopf(c, Offset.zero, 1.5, col: marmor ? const Color(0xFFE2DFE4) : _gips);
    if (marmor) {
      // Lorbeer und die Karnevalsmaske
      _halbmaske(c, const Offset(-0.006, 0.465), 0.15, _gold, rand: _wein, feder: true);
      for (final s in const [-1, 1]) {
        c.drawPath(Path()..moveTo(s * 0.13, 0.47)..quadraticBezierTo(s * 0.2, 0.36, s * 0.16, 0.2), _strich(_wein, 0.02));
      }
    } else {
      // Glatte Haare aus Gips
      c.drawPath(
        Path()
          ..moveTo(-0.14, 0.46)
          ..quadraticBezierTo(-0.15, 0.65, 0, 0.655)
          ..quadraticBezierTo(0.15, 0.65, 0.14, 0.46)
          ..quadraticBezierTo(0.08, 0.57, -0.02, 0.57)
          ..quadraticBezierTo(-0.1, 0.56, -0.14, 0.46),
        Paint()..color = shade(_gips, -0.12),
      );
    }
    c.restore();
  }

  void _goldtisch(IsoPen pen) {
    _schreibtisch(pen);
    const z = 0.5;
    pen.poly([pen.p(0.1, 0.24, z + 0.004), pen.p(0.92, 0.24, z + 0.004), pen.p(0.92, 0.8, z + 0.004), pen.p(0.1, 0.8, z + 0.004)], pen.fill(const Color(0xFF6E5A48)));
    // Heftchen mit Blattgold, ein Blatt hebt sich
    for (final (u, v) in const [(0.18, 0.34), (0.2, 0.52)]) {
      pen.box(u, v, u + 0.16, v + 0.13, z, z + 0.025, DingPainter._papier);
      pen.topRect(u + 0.02, v + 0.02, u + 0.14, v + 0.11, z + 0.027, pen.fill(const Color(0xFFF4CE6A)));
    }
    final g = pen.p(0.36, 0.7, z + 0.03);
    pen.poly([g, g.translate(10, -2), g.translate(13, -9), g.translate(3, -6)], pen.fill(const Color(0xFFFCE08A)));
    // Halb vergoldete Maske auf einem Holzkopf
    pen.cylinder(0.6, 0.44, 0.05, z, z + 0.08, shade(pal.wood, 0.1));
    final o = pen.p(0.6, 0.46, z + 0.24), c = pen.c;
    final r = Rect.fromCenter(center: o, width: 17, height: 22);
    c.drawOval(r, pen.fill(_elfenbein));
    c.save();
    c.clipPath(Path()..addOval(r));
    c.drawRect(Rect.fromLTRB(r.left, r.top, r.center.dx + 1, r.bottom), pen.fill(_gold));
    c.drawRect(Rect.fromLTRB(r.left, r.top, r.left + 4, r.bottom), pen.fill(shade(_gold, 0.35)));
    c.restore();
    for (final s in const [-1, 1]) {
      c.drawOval(Rect.fromCenter(center: o.translate(s * 3.8, -2), width: 4.4, height: 2.6), pen.fill(const Color(0xFF14121A)));
    }
    c.drawLine(o.translate(-2, 6), o.translate(2.4, 6), pen.stroke(_wein, 1.4));
    // Pinsel im Glas, Leimtopf
    pen.cylinder(0.84, 0.4, 0.045, z, z + 0.1, _petrol);
    for (final (d, f) in const [(-3.0, Color(0xFF6B3A22)), (0.6, Color(0xFFD8B27A)), (3.6, Color(0xFF2B2B33))]) {
      c.drawLine(pen.p(0.84, 0.4, z + 0.1), pen.p(0.84, 0.4, z + 0.27).translate(d, 0), pen.stroke(f, 1.4));
    }
    pen.cylinder(0.8, 0.66, 0.06, z, z + 0.07, const Color(0xFFB4654A), top: const Color(0xFFE9D9A8));
  }

  // --- Schreibzimmer, Bibliothek, Dienergang --------------------------------------

  void _puppentheater(IsoPen pen) {
    const holz = Color(0xFF7B2F3E);
    pen.box(0.06, 0.12, 0.94, 0.6, 0, 0.56, shade(pal.wood, -0.1));
    pen.box(0.08, 0.14, 0.92, 0.58, 0.56, 1.34, holz);
    pen.onFront(0.6, () {
      final c = pen.c;
      c.drawRRect(_rund(0.14, 0.1, 0.48, 0.46, 0.02), _strich(shade(pal.wood, -0.4), 0.014));
      c.drawRRect(_rund(0.52, 0.1, 0.86, 0.46, 0.02), _strich(shade(pal.wood, -0.4), 0.014));
      c.drawCircle(const Offset(0.45, 0.28), 0.018, Paint()..color = _gold);
      c.drawCircle(const Offset(0.55, 0.28), 0.018, Paint()..color = _gold);
    });
    pen.onFront(0.58, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.17, 0.64, 0.83, 1.2), Paint()..shader = Gradient.linear(const Offset(0, 1.2), const Offset(0, 0.64), const [Color(0xFF2E3A78), Color(0xFFB88BC0), Color(0xFFF2C79A)], const [0, 0.55, 1]));
      c.drawCircle(const Offset(0.66, 1.06), 0.05, Paint()..color = const Color(0xFFFFF0C0));
      c.drawPath(Path()..addPolygon(const [Offset(0.17, 0.7), Offset(0.17, 0.92), Offset(0.26, 0.98), Offset(0.35, 0.92), Offset(0.35, 0.7)], true), Paint()..color = const Color(0xFF9C5B56));
      c.drawRect(const Rect.fromLTRB(0.17, 0.64, 0.83, 0.71), Paint()..color = const Color(0xFF6A4A32));
      // Harlekin und Colombina an Fäden
      final faden = _strich(withAlpha(DingPainter._white, 0.6), 0.006);
      for (final (u, a, b) in const [(0.42, Color(0xFFD9A52E), Color(0xFFC23B5E)), (0.6, Color(0xFFE6738C), Color(0xFFF1E9DA))]) {
        c.drawLine(Offset(u - 0.05, 1.2), Offset(u - 0.06, 0.9), faden);
        c.drawLine(Offset(u + 0.05, 1.2), Offset(u + 0.06, 0.92), faden);
        c.drawLine(Offset(u - 0.06, 0.9), Offset(u + 0.06, 0.92), _strich(a, 0.028));
        c.drawPath(Path()..addPolygon([Offset(u - 0.045, 0.75), Offset(u, 0.95), Offset(u + 0.045, 0.75)], true), Paint()..color = a);
        c.drawPath(Path()..addPolygon([Offset(u - 0.02, 0.77), Offset(u, 0.86), Offset(u + 0.02, 0.77)], true), Paint()..color = b);
        c.drawLine(Offset(u - 0.02, 0.75), Offset(u - 0.025, 0.7), _strich(b, 0.016));
        c.drawLine(Offset(u + 0.02, 0.75), Offset(u + 0.03, 0.7), _strich(b, 0.016));
        c.drawCircle(Offset(u, 0.975), 0.032, Paint()..color = _haut);
        c.drawPath(Path()..addPolygon([Offset(u - 0.045, 0.99), Offset(u, 1.05), Offset(u + 0.045, 0.99)], true), Paint()..color = b);
      }
      // Vorhang und Rahmen
      for (final s in const [-1, 1]) {
        c.drawPath(
          Path()
            ..moveTo(0.5 + s * 0.33, 1.2)
            ..lineTo(0.5 + s * 0.08, 1.2)
            ..quadraticBezierTo(0.5 + s * 0.24, 1.08, 0.5 + s * 0.25, 0.92)
            ..lineTo(0.5 + s * 0.28, 0.71)
            ..lineTo(0.5 + s * 0.33, 0.71)
            ..close(),
          Paint()..color = const Color(0xFFB92F4A),
        );
        c.drawLine(Offset(0.5 + s * 0.24, 0.93), Offset(0.5 + s * 0.33, 0.91), _strich(_gold, 0.022));
      }
      c.drawRect(const Rect.fromLTRB(0.17, 0.64, 0.83, 1.2), _strich(_gold, 0.03));
      c.drawPath(Path()..moveTo(0.08, 1.34)..quadraticBezierTo(0.3, 1.36, 0.5, 1.56)..quadraticBezierTo(0.7, 1.36, 0.92, 1.34)..close(), Paint()..color = holz);
      c.drawPath(Path()..moveTo(0.08, 1.34)..quadraticBezierTo(0.3, 1.36, 0.5, 1.56)..quadraticBezierTo(0.7, 1.36, 0.92, 1.34), _strich(_gold, 0.028));
      _gesichtsmaske(c, const Offset(0.5, 1.4), 0.045, _elfenbein);
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(0.2 + i * 0.12, 0.6), 0.02, Paint()..color = const Color(0xFFFFE08A));
      }
    });
  }

  /// Löwe von der Seite, Fuß bei [o]; [g] ist die Breite im Flächenmaß.
  void _loewe(Canvas c, Offset o, double g, Color col, {bool fluegel = true}) {
    final f = Paint()..color = col, d = Paint()..color = shade(col, -0.3);
    Offset q(double x, double y) => o + Offset(x * g, y * g);
    for (final x in const [-0.3, -0.18, 0.16, 0.26]) {
      c.drawLine(q(x, 0.3), q(x + 0.02, 0.02), _strich(x == -0.18 || x == 0.16 ? shade(col, -0.3) : col, 0.12 * g));
    }
    c.drawOval(Rect.fromPoints(q(-0.4, 0.2), q(0.36, 0.52)), f);
    c.drawPath(Path()..moveTo(q(0.32, 0.4).dx, q(0.32, 0.4).dy)..quadraticBezierTo(q(0.56, 0.44).dx, q(0.56, 0.44).dy, q(0.46, 0.7).dx, q(0.46, 0.7).dy), _strich(col, 0.05 * g));
    c.drawCircle(q(0.46, 0.72), 0.055 * g, d);
    if (fluegel) {
      for (var i = 3; i >= 0; i--) {
        final spitze = q(0.24 + i * 0.09, 0.98 - i * 0.16), wurzel = q(-0.14 + i * 0.05, 0.4);
        final oben = q(-0.1 + i * 0.1, 0.86 - i * 0.1), unten = q(0.14 + i * 0.07, 0.62 - i * 0.06);
        final feder = Path()
          ..moveTo(wurzel.dx, wurzel.dy)
          ..quadraticBezierTo(oben.dx, oben.dy, spitze.dx, spitze.dy)
          ..quadraticBezierTo(unten.dx, unten.dy, wurzel.dx + 0.16 * g, wurzel.dy)
          ..close();
        c.drawPath(feder, Paint()..color = shade(col, i.isEven ? 0.12 : -0.08));
        c.drawPath(feder, _strich(shade(col, -0.32), 0.012 * g));
      }
    }
    // Mähne aus Locken
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5;
      c.drawCircle(q(-0.32 + math.cos(a) * 0.17, 0.56 + math.sin(a) * 0.17), 0.07 * g, i.isEven ? d : (Paint()..color = shade(col, -0.2)));
    }
    c.drawCircle(q(-0.32, 0.56), 0.2 * g, d);
    c.drawCircle(q(-0.35, 0.56), 0.125 * g, f);
    c.drawOval(Rect.fromCenter(center: q(-0.44, 0.5), width: 0.13 * g, height: 0.1 * g), Paint()..color = shade(col, 0.2));
    c.drawCircle(q(-0.38, 0.6), 0.018 * g, Paint()..color = const Color(0xFF14121A));
    c.drawCircle(q(-0.24, 0.74), 0.045 * g, d);
  }

  void _loewenregal(IsoPen pen) {
    _regal(pen, 1.7, 4, const Color(0xFF4C2A20), (c, z, h, i) {
      if (i.isEven) {
        _loewe(c, Offset(0.3, z), 0.3, _silber);
        _loewe(c, Offset(0.68, z), 0.3, shade(_silber, -0.1), fluegel: i == 0);
      } else {
        // Silberne Gondel, Kelch und Kugel
        c.drawPath(Path()..moveTo(0.16, z + 0.18)..quadraticBezierTo(0.18, z + 0.03, 0.34, z + 0.03)..quadraticBezierTo(0.5, z + 0.03, 0.52, z + 0.2)..quadraticBezierTo(0.46, z + 0.09, 0.34, z + 0.09)..quadraticBezierTo(0.2, z + 0.09, 0.16, z + 0.18), Paint()..color = _silber);
        c.drawCircle(Offset(i == 1 ? 0.7 : 0.66, z + 0.1), 0.085, Paint()..shader = Gradient.radial(Offset(0.67, z + 0.13), 0.1, const [Color(0xFFFFFFFF), Color(0xFF8D98A4)]));
        c.drawRect(Rect.fromLTRB(0.61, z, 0.79, z + 0.025), Paint()..color = shade(_silber, -0.3));
      }
    });
  }

  void _stundenkerze(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.3, pen.fill(const Color(0x33000000)));
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.05, pal.darkWood);
    pen.cylinder(0.5, 0.5, 0.05, 0.05, 0.42, pal.wood);
    pen.cylinder(0.5, 0.5, 0.36, 0.42, 0.47, pal.wood, top: shade(pal.wood, 0.14));
    pen.oval(0.5, 0.5, 0.472, 0.3, pen.stroke(withAlpha(_gold, 0.8), 1.4));
    pen.cylinder(0.5, 0.5, 0.17, 0.47, 0.5, DingPainter._brass, top: shade(DingPainter._brass, 0.2));
    // Dicke Kerze mit Ringen: Jeder Ring ist eine Stunde.
    pen.cylinder(0.5, 0.5, 0.085, 0.5, 0.86, _wachs, top: shade(_wachs, 0.1));
    for (var i = 0; i < 4; i++) {
      final o = pen.p(0.5, 0.5, 0.57 + i * 0.075);
      pen.c.drawArc(Rect.fromCenter(center: o, width: 0.17 * IsoPen.rx, height: 0.17 * IsoPen.ry), 0, math.pi, false, pen.stroke(_wein, 1.4));
    }
    // Wachs läuft
    pen.c.drawLine(pen.p(0.46, 0.57, 0.85), pen.p(0.46, 0.57, 0.72), pen.stroke(shade(_wachs, 0.14), 2.2));
    pen.c.drawLine(pen.p(0.5, 0.5, 0.86), pen.p(0.5, 0.5, 0.89), pen.stroke(DingPainter._dunkel, 1));
    _kerzenflamme(pen.c, pen.p(0.5, 0.5, 0.88), 1.25);
  }

  void _livreen(IsoPen pen) {
    final holz = shade(pal.wood, -0.15);
    pen.box(0.04, 0.06, 0.96, 0.14, 1.24, 1.44, holz);
    pen.box(0.04, 0.06, 0.96, 0.34, 1.44, 1.48, shade(holz, 0.1));
    pen.onFront(0.2, () {
      final c = pen.c;
      for (final (u, f) in const [(0.2, Color(0xFF8C2440)), (0.5, Color(0xFF8C2440)), (0.8, Color(0xFF2C3E70))]) {
        c.drawCircle(Offset(u, 1.34), 0.026, Paint()..color = _gold);
        final rock = Path()
          ..moveTo(u - 0.05, 1.32)
          ..quadraticBezierTo(u - 0.14, 1.28, u - 0.14, 1.12)
          ..lineTo(u - 0.12, 0.44)
          ..lineTo(u + 0.12, 0.44)
          ..lineTo(u + 0.14, 1.12)
          ..quadraticBezierTo(u + 0.14, 1.28, u + 0.05, 1.32)
          ..close();
        c.drawPath(rock, Paint()..color = f);
        c.drawPath(Path()..addPolygon([Offset(u + 0.02, 1.3), Offset(u + 0.14, 1.1), Offset(u + 0.12, 0.44), Offset(u + 0.03, 0.44)], true), Paint()..color = shade(f, -0.2));
        c.drawLine(Offset(u, 1.28), Offset(u, 0.46), _strich(_gold, 0.016));
        for (var i = 0; i < 6; i++) {
          c.drawCircle(Offset(u - 0.022, 1.2 - i * 0.11), 0.011, Paint()..color = shade(_gold, 0.4));
        }
        c.drawPath(Path()..addPolygon([Offset(u - 0.045, 1.32), Offset(u + 0.045, 1.32), Offset(u, 1.16)], true), Paint()..color = _elfenbein);
        c.drawLine(Offset(u - 0.13, 0.98), Offset(u - 0.125, 0.8), _strich(_gold, 0.02));
      }
    });
    // Drei weiße Perücken auf dem Bord
    for (final u in const [0.24, 0.52, 0.78]) {
      pen.sphere(u, 0.2, 1.55, 0.1, _elfenbein, squash: 0.8);
    }
  }

  // --- Speisesaal und Zuckerküche ---------------------------------------------------

  /// Krapfen: rund, mit hellem Rand und Zucker.
  void _krapf(Canvas c, Offset o, [double g = 1]) {
    c.drawOval(Rect.fromCenter(center: o, width: 9 * g, height: 6.6 * g), Paint()..color = shade(_krapfen, -0.24));
    c.drawOval(Rect.fromCenter(center: o.translate(0, -0.9 * g), width: 8.6 * g, height: 5.4 * g), Paint()..color = _krapfen);
    c.drawOval(Rect.fromCenter(center: o.translate(-0.4 * g, -1.9 * g), width: 6 * g, height: 2.8 * g), Paint()..color = const Color(0xFFF7EFE2));
  }

  void _pyramide(Canvas c, Offset o, int reihen, [double g = 1]) {
    for (var r = 0; r < reihen; r++) {
      final n = reihen - r;
      for (var i = 0; i < n; i++) {
        _krapf(c, o.translate((i - (n - 1) / 2) * 8.2 * g, -r * 5.2 * g), g);
      }
    }
  }

  /// Ein Meter der langen Tafel; die Stücke stoßen ohne Fuge aneinander.
  void _krapfentafel(IsoPen pen, int stueck) {
    const tuch = Color(0xFFF4EEE4);
    pen.box(0, 0.1, 1, 0.9, 0.02, 0.5, shade(tuch, -0.06));
    pen.poly([pen.p(0, 0.1, 0.5), pen.p(1, 0.1, 0.5), pen.p(1, 0.9, 0.5), pen.p(0, 0.9, 0.5)], pen.fill(tuch));
    pen.onFront(0.9, () {
      final c = pen.c;
      for (var i = 0; i < 6; i++) {
        final u = 0.08 + i * 0.168;
        c.drawLine(Offset(u, 0.48), Offset(u + (i.isEven ? 0.012 : -0.012), 0.04), _strich(withAlpha(const Color(0xFF9C8F86), 0.35), 0.022));
      }
      // Girlande aus Goldband
      for (final u in const [0.0, 0.5]) {
        c.drawPath(Path()..moveTo(u, 0.44)..quadraticBezierTo(u + 0.25, 0.22, u + 0.5, 0.44), _strich(_gold, 0.024));
        c.drawCircle(Offset(u + 0.5 - (u == 0.5 ? 0.02 : 0), 0.44), 0.034, Paint()..color = _wein);
      }
    });
    final c = pen.c;
    switch (stueck) {
      case 0:
        pen.oval(0.42, 0.5, 0.5, 0.36, pen.fill(_silber));
        pen.oval(0.42, 0.5, 0.505, 0.31, pen.fill(shade(_silber, 0.3)));
        _pyramide(c, pen.p(0.42, 0.5, 0.53), 5);
        pen.cylinder(0.86, 0.3, 0.05, 0.5, 0.54, _gold);
        _kerzenflamme(c, _wachskerze(c, pen.p(0.86, 0.3, 0.54), 15));
      case 1:
        // Etagere mit Krapfen auf drei Tellern
        for (final (z, r, n) in const [(0.5, 0.32, 7), (0.72, 0.23, 5), (0.92, 0.14, 3)]) {
          pen.cylinder(0.5, 0.5, 0.03, z, z + 0.2, _gold);
          pen.oval(0.5, 0.5, z + 0.02, r, pen.fill(shade(_elfenbein, -0.1)));
          pen.oval(0.5, 0.5, z + 0.03, r, pen.fill(_elfenbein));
          pen.oval(0.5, 0.5, z + 0.03, r, pen.stroke(_gold, 1));
          for (var i = 0; i < n; i++) {
            final a = math.pi * (0.04 + 0.92 * i / (n - 1));
            _krapf(c, pen.p(0.5, 0.5, z + 0.05).translate(math.cos(a) * r * IsoPen.rx * 0.8, math.sin(a) * r * IsoPen.ry * 0.7), 0.86);
          }
        }
        _krapf(c, pen.p(0.5, 0.5, 1.14), 0.9);
      default:
        pen.cylinder(0.18, 0.34, 0.05, 0.5, 0.54, _gold);
        _kerzenflamme(c, _wachskerze(c, pen.p(0.18, 0.34, 0.54), 15));
        pen.oval(0.58, 0.44, 0.5, 0.3, pen.fill(_silber));
        pen.oval(0.58, 0.44, 0.505, 0.25, pen.fill(shade(_silber, 0.3)));
        _pyramide(c, pen.p(0.58, 0.44, 0.53), 4);
        for (final (u, v) in const [(0.24, 0.74), (0.42, 0.78)]) {
          pen.oval(u, v, 0.505, 0.11, pen.fill(_elfenbein));
          pen.oval(u, v, 0.507, 0.11, pen.stroke(_petrol, 1));
          _krapf(c, pen.p(u, v, 0.52), 0.8);
        }
    }
  }

  void _krapfenherd(IsoPen pen) {
    const ziegel = Color(0xFFA5624C);
    pen.box(0.04, 0.06, 0.96, 0.9, 0, 0.5, ziegel);
    pen.box(0.01, 0.03, 0.99, 0.93, 0.5, 0.56, const Color(0xFFCFC4B4));
    pen.onFront(0.9, () {
      final c = pen.c;
      final fuge = _strich(withAlpha(const Color(0xFFE2D3C2), 0.4), 0.01);
      for (var i = 1; i < 6; i++) {
        c.drawLine(Offset(0.05, i * 0.083), Offset(0.95, i * 0.083), fuge);
      }
      for (var i = 0; i < 24; i++) {
        final z = 0.083 * (i % 6), u = 0.12 + (i ~/ 6) * 0.24 + (i.isOdd ? 0.12 : 0);
        c.drawLine(Offset(u, z), Offset(u, z + 0.083), fuge);
      }
      for (final u in const [0.29, 0.71]) {
        final loch = Path()
          ..moveTo(u - 0.13, 0.05)
          ..lineTo(u - 0.13, 0.24)
          ..arcToPoint(Offset(u + 0.13, 0.24), radius: const Radius.circular(0.13), clockwise: false)
          ..lineTo(u + 0.13, 0.05)
          ..close();
        c.drawPath(loch, Paint()..shader = Gradient.linear(const Offset(0, 0.36), const Offset(0, 0.05), const [Color(0xFF2A1410), Color(0xFFD8622A), Color(0xFFFFC05A)], const [0, 0.6, 1]));
        c.drawPath(loch, _strich(shade(ziegel, 0.3), 0.018));
        for (final d in const [-0.05, 0.03]) {
          c.drawLine(Offset(u + d - 0.05, 0.08), Offset(u + d + 0.06, 0.11), _strich(const Color(0xFF3A2016), 0.034));
        }
      }
    });
    // Kupferpfanne voller Krapfen, daneben ein Sieb
    const kupfer = Color(0xFFB9693B);
    pen.cylinder(0.36, 0.5, 0.27, 0.56, 0.68, kupfer, rTop: 0.3, top: shade(kupfer, 0.3));
    pen.oval(0.36, 0.5, 0.675, 0.27, pen.fill(const Color(0xFFE5B85A)));
    for (final (u, v) in const [(0.28, 0.36), (0.46, 0.38), (0.22, 0.52), (0.38, 0.54), (0.54, 0.52), (0.34, 0.68)]) {
      _krapf(pen.c, pen.p(u, v, 0.69), 0.86);
    }
    pen.c.drawLine(pen.p(0.6, 0.62, 0.66), pen.p(0.86, 0.86, 0.76), pen.stroke(_altgold, 3));
    pen.cylinder(0.8, 0.3, 0.13, 0.56, 0.8, shade(kupfer, -0.1), top: shade(kupfer, 0.2));
    pen.cylinder(0.8, 0.3, 0.14, 0.8, 0.83, kupfer);
    pen.sphere(0.8, 0.3, 0.87, 0.035, DingPainter._brass);
    // Kellen an der Wand
    pen.onFront(0.05, () {
      final c = pen.c;
      c.drawLine(const Offset(0.1, 1.24), const Offset(0.9, 1.24), _strich(DingPainter._stahl, 0.024));
      for (final (u, r) in const [(0.2, 0.06), (0.4, 0.08), (0.6, 0.055), (0.8, 0.085)]) {
        c.drawLine(Offset(u, 1.24), Offset(u, 1.0), _strich(_altgold, 0.02));
        c.drawCircle(Offset(u, 0.97), r, Paint()..color = kupfer);
        c.drawCircle(Offset(u - 0.012, 0.98), r * 0.6, Paint()..color = shade(kupfer, 0.24));
      }
    });
  }

  void _spuelstein(IsoPen pen) {
    const stein = Color(0xFFB4ACA0);
    pen.box(0.14, 0.2, 0.32, 0.8, 0, 0.4, shade(stein, -0.16));
    pen.box(0.68, 0.2, 0.86, 0.8, 0, 0.4, shade(stein, -0.16));
    pen.box(0.04, 0.1, 0.96, 0.9, 0.4, 0.62, stein);
    pen.topRect(0.12, 0.2, 0.88, 0.8, 0.622, pen.fill(shade(stein, -0.36)));
    pen.topRect(0.14, 0.28, 0.88, 0.8, 0.624, pen.fill(const Color(0xFF6E9CA8)));
    pen.c.drawLine(pen.p(0.2, 0.5, 0.626), pen.p(0.5, 0.5, 0.626), pen.stroke(withAlpha(DingPainter._white, 0.5), 1.2));
    // Löwenkopf als Wasserspeier
    pen.box(0.3, 0.04, 0.7, 0.1, 0.62, 1.16, shade(stein, 0.05));
    pen.onFront(0.1, () {
      final c = pen.c;
      for (var i = 0; i < 9; i++) {
        final a = i * math.pi * 2 / 9;
        c.drawCircle(Offset(0.5 + math.cos(a) * 0.1, 0.94 + math.sin(a) * 0.1), 0.05, Paint()..color = _altgold);
      }
      c.drawCircle(const Offset(0.5, 0.94), 0.1, Paint()..color = _gold);
      for (final s in const [-1, 1]) {
        c.drawCircle(Offset(0.5 + s * 0.036, 0.965), 0.014, Paint()..color = DingPainter._dunkel);
      }
      c.drawOval(Rect.fromCenter(center: const Offset(0.5, 0.905), width: 0.06, height: 0.04), Paint()..color = DingPainter._dunkel);
    });
    pen.c.drawLine(pen.p(0.5, 0.14, 0.9), pen.p(0.5, 0.36, 0.63), pen.stroke(const Color(0xCCBFE3EE), 2));
    pen.cylinder(0.8, 0.7, 0.07, 0.62, 0.72, _elfenbein, top: _petrol);
  }

  /// Zwei Dosen, die man leicht verwechselt: Zucker und Gips.
  void _dosenregal(IsoPen pen) {
    _regal(pen, 1.56, 3, shade(pal.wood, 0.06), (c, z, h, i) {
      if (i == 1) {
        for (final u in const [0.31, 0.69]) {
          c.drawRRect(_rund(u - 0.13, z, u + 0.13, z + 0.28, 0.03), Paint()..shader = Gradient.linear(Offset(u - 0.13, 0), Offset(u + 0.13, 0), [shade(_petrol, 0.12), shade(_petrol, 0.3), shade(_petrol, -0.3)], const [0, 0.3, 1]));
          c.drawRRect(_rund(u - 0.14, z + 0.27, u + 0.14, z + 0.33, 0.02), Paint()..color = _gold);
          c.drawCircle(Offset(u, z + 0.35), 0.026, Paint()..color = _gold);
          c.drawOval(Rect.fromCenter(center: Offset(u, z + 0.14), width: 0.15, height: 0.17), Paint()..color = _elfenbein);
          _halbmaske(c, Offset(u, z + 0.14), 0.05, _wein);
        }
        // Weißer Staub vor beiden
        c.drawOval(Rect.fromLTRB(0.12, z - 0.012, 0.5, z + 0.016), Paint()..color = withAlpha(DingPainter._white, 0.7));
        c.drawOval(Rect.fromLTRB(0.52, z - 0.012, 0.88, z + 0.014), Paint()..color = withAlpha(DingPainter._white, 0.7));
      } else if (i == 0) {
        for (final (u, f) in const [(0.22, Color(0xFFB4654A)), (0.5, Color(0xFFB4654A)), (0.77, Color(0xFFC98A45))]) {
          c.drawPath(Path()..moveTo(u - 0.06, z)..quadraticBezierTo(u - 0.13, z + 0.14, u - 0.05, z + 0.26)..lineTo(u + 0.05, z + 0.26)..quadraticBezierTo(u + 0.13, z + 0.14, u + 0.06, z)..close(), Paint()..color = f);
          c.drawOval(Rect.fromCenter(center: Offset(u, z + 0.27), width: 0.13, height: 0.05), Paint()..color = _elfenbein);
        }
      } else {
        for (final (u, f) in const [(0.2, _elfenbein), (0.38, Color(0xFFE6738C)), (0.56, _elfenbein), (0.76, _petrol)]) {
          c.drawPath(Path()..moveTo(u - 0.07, z)..lineTo(u, z + 0.3)..lineTo(u + 0.07, z)..close(), Paint()..color = f);
          c.drawPath(Path()..moveTo(u, z)..lineTo(u, z + 0.3)..lineTo(u + 0.07, z)..close(), Paint()..color = shade(f, -0.16));
        }
      }
    });
  }

  void _zuckertisch(IsoPen pen) {
    _tischchen(pen);
    pen.topRect(0.12, 0.16, 0.88, 0.84, 0.453, pen.fill(const Color(0xFFE9E4DC)));
    final c = pen.c;
    for (final (u, v, f, r) in const [(0.3, 0.32, Color(0xFFFFFFFF), Color(0xFFE6738C)), (0.7, 0.3, Color(0xFFFFF3F5), _gold), (0.28, 0.66, Color(0xFFFFFFFF), _petrol), (0.68, 0.66, Color(0xFFFFFFFF), _wein)]) {
      final o = pen.p(u, v, 0.47);
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(1, -0.72);
      c.scale(62);
      _halbmaske(c, const Offset(0.02, -0.03), 0.17, const Color(0x33000000), rand: const Color(0x00000000));
      _halbmaske(c, Offset.zero, 0.17, f, rand: r);
      c.restore();
    }
    // Spritztüte und Zuckerstreuer
    final s = pen.p(0.5, 0.82, 0.47);
    c.drawPath(Path()..addPolygon([s.translate(-8, -1), s.translate(4, -6), s.translate(6, 0)], true), pen.fill(_elfenbein));
    c.drawPath(Path()..addPolygon([s.translate(-8, -1), s.translate(-4, -2.6), s.translate(-3.4, -0.6)], true), pen.fill(_silber));
  }

  void _orangenkiste(IsoPen pen) {
    pen.box(0.1, 0.18, 0.9, 0.84, 0, 0.36, shade(pal.wood, 0.1));
    pen.onFront(0.84, () {
      for (final z in const [0.12, 0.24]) {
        pen.c.drawLine(Offset(0.1, z), Offset(0.9, z), _strich(shade(pal.wood, -0.45), 0.02));
      }
    });
    pen.topRect(0.14, 0.22, 0.86, 0.8, 0.362, pen.fill(shade(pal.wood, -0.5)));
    const farben = [Color(0xFFF08C2A), Color(0xFFF7A23C), Color(0xFFE67A1E)];
    var i = 0;
    for (final (v, z) in const [(0.32, 0.38), (0.5, 0.39), (0.68, 0.38)]) {
      for (final u in const [0.24, 0.42, 0.6, 0.77]) {
        pen.sphere(u, v, z + (i % 3) * 0.012, 0.085, farben[i++ % 3]);
      }
    }
    pen.sphere(0.5, 0.48, 0.5, 0.085, farben[1]);
    pen.c.drawOval(Rect.fromCenter(center: pen.p(0.5, 0.48, 0.58).translate(4, 0), width: 8, height: 3.4), pen.fill(const Color(0xFF4F8A3E)));
  }

  // --- Ankleidezimmer ----------------------------------------------------------------

  void _dreispitz(Canvas c, Offset o, double g, Color col, {Color? borte}) {
    c.drawPath(
      Path()
        ..moveTo(o.dx - 0.13 * g, o.dy + 0.05 * g)
        ..quadraticBezierTo(o.dx - 0.03 * g, o.dy - 0.02 * g, o.dx, o.dy)
        ..quadraticBezierTo(o.dx + 0.03 * g, o.dy - 0.02 * g, o.dx + 0.13 * g, o.dy + 0.05 * g)
        ..quadraticBezierTo(o.dx + 0.06 * g, o.dy + 0.07 * g, o.dx + 0.05 * g, o.dy + 0.12 * g)
        ..quadraticBezierTo(o.dx, o.dy + 0.15 * g, o.dx - 0.05 * g, o.dy + 0.12 * g)
        ..quadraticBezierTo(o.dx - 0.06 * g, o.dy + 0.07 * g, o.dx - 0.13 * g, o.dy + 0.05 * g),
      Paint()..color = col,
    );
    c.drawPath(
      Path()
        ..moveTo(o.dx - 0.13 * g, o.dy + 0.05 * g)
        ..quadraticBezierTo(o.dx - 0.03 * g, o.dy - 0.02 * g, o.dx, o.dy)
        ..quadraticBezierTo(o.dx + 0.03 * g, o.dy - 0.02 * g, o.dx + 0.13 * g, o.dy + 0.05 * g),
      _strich(borte ?? _gold, 0.016 * g),
    );
  }

  /// Gedrechselter Kleiderständer mit Umhang und Dreispitz.
  void _mantelstaender(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.32, pen.fill(const Color(0x33000000)));
    for (final (u, v) in const [(0.24, 0.5), (0.76, 0.5), (0.5, 0.24), (0.5, 0.78)]) {
      pen.c.drawLine(pen.p(0.5, 0.5, 0.16), pen.p(u, v, 0.02), pen.stroke(pal.darkWood, 4));
    }
    pen.cylinder(0.5, 0.5, 0.045, 0.08, 1.52, pal.wood);
    pen.sphere(0.5, 0.5, 1.56, 0.07, pal.wood);
    final c = pen.c, o = pen.p(0.5, 0.5, 1.36);
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(Path()..moveTo(o.dx, o.dy + 6)..quadraticBezierTo(o.dx + s * 13, o.dy + 7, o.dx + s * 15, o.dy - 4), pen.stroke(pal.wood, 3));
      c.drawCircle(Offset(o.dx + s * 15, o.dy - 5), 2.6, pen.fill(_gold));
    }
    // Umhang auf der einen Seite, Hut auf der anderen
    final m = o.translate(-12, 0);
    final tuch = Path()
      ..moveTo(m.dx - 1, m.dy - 2)
      ..quadraticBezierTo(m.dx - 13, m.dy + 12, m.dx - 11, m.dy + 58)
      ..quadraticBezierTo(m.dx - 3, m.dy + 62, m.dx + 3, m.dy + 57)
      ..quadraticBezierTo(m.dx + 9, m.dy + 60, m.dx + 13, m.dy + 54)
      ..quadraticBezierTo(m.dx + 12, m.dy + 14, m.dx + 3, m.dy - 1)
      ..close();
    c.drawPath(tuch, pen.fill(const Color(0xFF6E1D38)));
    c.drawPath(Path()..moveTo(m.dx + 1, m.dy)..quadraticBezierTo(m.dx + 5, m.dy + 24, m.dx + 3, m.dy + 57)..quadraticBezierTo(m.dx + 9, m.dy + 60, m.dx + 13, m.dy + 54)..quadraticBezierTo(m.dx + 12, m.dy + 14, m.dx + 3, m.dy - 1)..close(), pen.fill(const Color(0xFF4C1226)));
    c.drawLine(m.translate(-4, 6), m.translate(-6, 54), pen.stroke(withAlpha(const Color(0xFFD9798F), 0.45), 1.6));
    c.save();
    c.translate(o.dx + 14, o.dy - 4);
    c.scale(1, -1);
    c.scale(86);
    _dreispitz(c, Offset.zero, 1.15, _lack);
    c.restore();
  }

  void _umhaenge(IsoPen pen) {
    for (final u in const [0.06, 0.88]) {
      pen.box(u, 0.26, u + 0.06, 0.74, 0, 0.06, pal.darkWood);
      pen.box(u, 0.47, u + 0.06, 0.53, 0.06, 1.42, pal.wood);
      pen.sphere(u + 0.03, 0.5, 1.46, 0.05, _gold);
    }
    pen.box(0.06, 0.48, 0.94, 0.52, 1.32, 1.38, shade(pal.wood, 0.1));
    pen.onFront(0.52, () {
      final c = pen.c;
      for (var i = 0; i < 5; i++) {
        final u = 0.2 + i * 0.15, f = i == 3 ? const Color(0xFF3A1626) : shade(_lack, i.isEven ? 0.06 : 0.12);
        c.drawPath(
          Path()
            ..moveTo(u - 0.03, 1.32)
            ..quadraticBezierTo(u - 0.1, 1.2, u - 0.09, 0.2)
            ..quadraticBezierTo(u - 0.03, 0.16, u, 0.2)
            ..quadraticBezierTo(u + 0.05, 0.16, u + 0.09, 0.2)
            ..quadraticBezierTo(u + 0.1, 1.2, u + 0.03, 1.32)
            ..close(),
          Paint()..color = f,
        );
        c.drawLine(Offset(u - 0.02, 1.2), Offset(u - 0.035, 0.24), _strich(shade(f, 0.25), 0.014));
        c.drawLine(Offset(u + 0.04, 1.14), Offset(u + 0.045, 0.24), _strich(shade(f, -0.4), 0.014));
        c.drawCircle(Offset(u, 1.27), 0.018, Paint()..color = _silber);
      }
    });
    // Dreispitze oben auf der Stange
    pen.onFront(0.5, () {
      for (final u in const [0.3, 0.66]) {
        _dreispitz(pen.c, Offset(u, 1.38), 1.05, _lack, borte: _elfenbein);
      }
    });
  }

  /// Putztisch mit ovalem Goldspiegel, zwei Kerzen und Puderdosen.
  void _putztisch(IsoPen pen) {
    const lack = Color(0xFFE9DCC8);
    for (final (u, v) in const [(0.1, 0.2), (0.86, 0.2), (0.1, 0.78), (0.86, 0.78)]) {
      pen.part(u, v, () => pen.cylinder(u + 0.02, v, 0.025, 0, 0.36, _gold, rTop: 0.05));
    }
    pen.flush();
    pen.box(0.05, 0.14, 0.95, 0.84, 0.36, 0.5, lack, edge: withAlpha(_gold, 0.9));
    pen.onFront(0.84, () {
      final c = pen.c;
      c.drawRRect(_rund(0.12, 0.39, 0.46, 0.47, 0.02), _strich(_gold, 0.012));
      c.drawRRect(_rund(0.54, 0.39, 0.88, 0.47, 0.02), _strich(_gold, 0.012));
      for (final u in const [0.29, 0.71]) {
        c.drawCircle(Offset(u, 0.43), 0.018, Paint()..color = _gold);
      }
    });
    pen.box(0.44, 0.22, 0.56, 0.3, 0.5, 0.6, _gold);
    pen.onFront(0.26, () {
      final c = pen.c;
      const m = Offset(0.5, 0.94);
      c.drawOval(Rect.fromCenter(center: m, width: 0.56, height: 0.74), Paint()..color = _gold);
      c.drawOval(Rect.fromCenter(center: m, width: 0.56, height: 0.74), _strich(shade(_gold, 0.4), 0.014));
      final g = Rect.fromCenter(center: m, width: 0.44, height: 0.62);
      c.drawOval(g, Paint()..shader = Gradient.linear(g.bottomLeft, g.topRight, const [Color(0xFFDCEBEE), Color(0xFF7F9FB2), Color(0xFF45607C)], const [0, 0.5, 1]));
      c.save();
      c.clipPath(Path()..addOval(g));
      c.drawPath(Path()..addPolygon(const [Offset(0.28, 1.0), Offset(0.46, 1.3), Offset(0.56, 1.3), Offset(0.28, 0.84)], true), Paint()..color = withAlpha(DingPainter._white, 0.3));
      c.restore();
      for (final (u, z, f) in const [(0.5, 1.33, _wein), (0.44, 1.31, _petrol), (0.56, 1.31, _petrol)]) {
        c.drawCircle(Offset(u, z), 0.036, Paint()..color = f);
        c.drawCircle(Offset(u, z), 0.014, Paint()..color = _gold);
      }
    });
    final c = pen.c;
    for (final u in const [0.13, 0.87]) {
      pen.cylinder(u, 0.34, 0.05, 0.5, 0.54, _gold);
      _kerzenflamme(c, _wachskerze(c, pen.p(u, 0.34, 0.54), 12));
    }
    pen.cylinder(0.3, 0.58, 0.075, 0.5, 0.57, const Color(0xFFE6B8BE), top: const Color(0xFFFFFFFF));
    pen.sphere(0.32, 0.56, 0.6, 0.05, const Color(0xFFFBE7EA));
    pen.cylinder(0.52, 0.64, 0.055, 0.5, 0.56, _petrol, top: _gold);
    pen.cylinder(0.72, 0.58, 0.065, 0.5, 0.55, _gold, top: const Color(0xFFC23B5E));
    c.drawLine(pen.p(0.6, 0.76, 0.51), pen.p(0.78, 0.76, 0.51), pen.stroke(pal.darkWood, 2));
  }

  // --- Hof, Wasserhalle, Bootshaus, Steg ------------------------------------------------

  void _orangenbaum(IsoPen pen, Rng rng) {
    const ton = Color(0xFFB9664A);
    pen.oval(0.5, 0.5, 0, 0.34, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.22, 0, 0.3, ton, rTop: 0.29, top: const Color(0xFF4A3424));
    pen.cylinder(0.5, 0.5, 0.31, 0.3, 0.37, shade(ton, 0.08), top: shade(ton, 0.2));
    pen.oval(0.5, 0.5, 0.372, 0.26, pen.fill(const Color(0xFF463122)));
    pen.cylinder(0.5, 0.5, 0.045, 0.37, 0.92, const Color(0xFF7A5A3E));
    pen.laub(0.5, 0.5, 1.2, 0.46, const Color(0xFF3F7A48), rng);
    // Orangen und weiße Blüten
    for (final (dx, dy) in const [(-15.0, -4.0), (-6.0, 8.0), (4.0, -9.0), (13.0, 3.0), (8.0, 13.0), (-13.0, 11.0), (-3.0, -18.0), (17.0, -9.0)]) {
      final o = pen.p(0.5, 0.5, 1.2).translate(dx, dy);
      pen.c.drawCircle(o, 3.5, pen.fill(const Color(0xFFD96E17)));
      pen.c.drawCircle(o.translate(-0.6, -0.6), 2.7, pen.fill(const Color(0xFFF79A35)));
      pen.c.drawCircle(o.translate(-1.2, -1.3), 0.9, pen.fill(const Color(0xFFFFD79A)));
    }
    for (final (dx, dy) in const [(-10.0, -13.0), (1.0, 1.0), (10.0, -4.0), (-18.0, 4.0), (3.0, 16.0)]) {
      pen.c.drawCircle(pen.p(0.5, 0.5, 1.2).translate(dx, dy), 1.4, pen.fill(const Color(0xFFFFF7EA)));
    }
  }

  /// Der Pfau schlägt sein Rad; in der Bildebene, damit man alle Augen sieht.
  void _pfau(IsoPen pen) {
    pen.oval(0.5, 0.55, 0, 0.42, pen.fill(const Color(0x40000000)));
    final o = pen.p(0.5, 0.5, 0.24), c = pen.c;
    for (final (n, r, w) in const [(15, 46.0, 4.2), (13, 36.0, 3.8), (10, 26.0, 3.2)]) {
      for (var i = 0; i < n; i++) {
        final a = math.pi * (1.06 + 0.88 * i / (n - 1));
        final s = o + Offset(math.cos(a) * r, math.sin(a) * r * 0.98);
        c.drawLine(o, s, pen.stroke(i.isEven ? const Color(0xFF1F6B58) : const Color(0xFF2A8268), 3.4));
        c.drawLine(o, s, pen.stroke(const Color(0xFF8CC06A), 0.7));
        c.drawCircle(s, w + 1.6, pen.fill(const Color(0xFF3A9A6C)));
        c.drawCircle(s, w * 0.92, pen.fill(const Color(0xFFD9A93C)));
        c.drawCircle(s, w * 0.62, pen.fill(const Color(0xFF2FA7B8)));
        c.drawCircle(s.translate(0, 0.6), w * 0.34, pen.fill(const Color(0xFF1C2168)));
      }
    }
    // Beine, Körper, Hals
    for (final x in const [-3.4, 3.4]) {
      final f = pen.p(0.5, 0.56, 0).translate(x, 2);
      c
        ..drawLine(o.translate(x * 0.7, 10), f, pen.stroke(const Color(0xFF8A7A66), 1.6))
        ..drawLine(f, f.translate(-3.4, 1.8), pen.stroke(const Color(0xFF8A7A66), 1.3))
        ..drawLine(f, f.translate(3, 2), pen.stroke(const Color(0xFF8A7A66), 1.3));
    }
    const blau = Color(0xFF1F4FB0);
    c.drawOval(Rect.fromCenter(center: o.translate(0, 4), width: 19, height: 23), pen.fill(shade(blau, -0.2)));
    c.drawOval(Rect.fromCenter(center: o.translate(-1.4, 3), width: 14, height: 19), pen.fill(blau));
    final hals = Path()
      ..moveTo(o.dx - 5.6, o.dy + 2)
      ..quadraticBezierTo(o.dx - 5, o.dy - 12, o.dx - 3.4, o.dy - 23)
      ..lineTo(o.dx + 3, o.dy - 23)
      ..quadraticBezierTo(o.dx + 4, o.dy - 12, o.dx + 6, o.dy + 2)
      ..close();
    c.drawPath(hals, pen.fill(blau));
    c.drawPath(Path()..moveTo(o.dx - 2.4, o.dy)..quadraticBezierTo(o.dx - 2.6, o.dy - 12, o.dx - 1.6, o.dy - 22), pen.stroke(const Color(0xFF4F8CE0), 1.8));
    final k = o.translate(-0.4, -26);
    c.drawCircle(k, 5.2, pen.fill(blau));
    c.drawOval(Rect.fromCenter(center: k.translate(-2, 0.4), width: 4.8, height: 3.6), pen.fill(const Color(0xFFF4F0E8)));
    c.drawCircle(k.translate(-1.9, 0.2), 1.2, pen.fill(DingPainter._dunkel));
    c.drawPath(Path()..addPolygon([k.translate(-4.4, -0.6), k.translate(-9.4, 2.2), k.translate(-4, 2.8)], true), pen.fill(const Color(0xFFD9C28A)));
    for (var i = -2; i <= 2; i++) {
      final e = k.translate(i * 2.6, -11 + i.abs() * 0.9);
      c.drawLine(k.translate(0, -4), e, pen.stroke(const Color(0xFF2A8268), 0.9));
      c.drawCircle(e, 1.5, pen.fill(const Color(0xFF2FA7B8)));
    }
  }

  void _steinloewe(IsoPen pen) {
    const stein = Color(0xFFC9BFB0);
    pen.oval(0.5, 0.5, 0, 0.44, pen.fill(const Color(0x33000000)));
    pen.box(0.12, 0.24, 0.88, 0.76, 0, 0.1, shade(stein, -0.18));
    pen.box(0.18, 0.3, 0.82, 0.7, 0.1, 0.54, shade(stein, -0.08));
    pen.box(0.12, 0.24, 0.88, 0.76, 0.54, 0.62, stein);
    final o = pen.p(0.5, 0.5, 0.62), c = pen.c;
    c.save();
    c.translate(o.dx + 2, o.dy);
    c.scale(1, -1);
    c.scale(60);
    _loewe(c, Offset.zero, 1, stein);
    c.restore();
    // Laterne an der Tatze
    final l = o.translate(-24, -6);
    c
      ..drawCircle(l.translate(0, 9), 13, Paint()..shader = Gradient.radial(l.translate(0, 9), 13, const [Color(0x77FFD07A), Color(0x00FFD07A)]))
      ..drawLine(o.translate(-20, -16), l, pen.stroke(DingPainter._dunkel, 1.4))
      ..drawRect(Rect.fromCenter(center: l.translate(0, 8), width: 9, height: 12), pen.fill(const Color(0xFFFFE3A0)))
      ..drawRect(Rect.fromCenter(center: l.translate(0, 8), width: 9, height: 12), pen.stroke(DingPainter._dunkel, 1.4))
      ..drawPath(Path()..addPolygon([l.translate(-6, 2), l.translate(0, -4), l.translate(6, 2)], true), pen.fill(DingPainter._dunkel));
  }

  /// Zweiflügeliges Gitter zum Kanal zwischen zwei steinernen Pfosten.
  void _wassertor(IsoPen pen) {
    const stein = Color(0xFFD6CBBC);
    for (final u in const [0.0, 0.84]) {
      pen.box(u, 0.4, u + 0.16, 0.6, 0, 1.4, stein);
      pen.box(u - 0.02, 0.37, u + 0.18, 0.63, 1.4, 1.48, shade(stein, 0.1));
      pen.sphere(u + 0.08, 0.5, 1.56, 0.08, shade(stein, 0.05));
    }
    pen.onFront(0.52, () {
      final c = pen.c;
      final eisen = _strich(const Color(0xFF20262E), 0.022);
      Path halb(double s) => Path()
        ..moveTo(0.5 - s * 0.33, 0.06)
        ..lineTo(0.5 - s * 0.33, 1.2)
        ..quadraticBezierTo(0.5 - s * 0.14, 1.24, 0.5 - s * 0.01, 1.42)
        ..lineTo(0.5 - s * 0.01, 0.06)
        ..close();
      c.drawRect(const Rect.fromLTRB(0.17, 0.06, 0.83, 1.18), Paint()..color = const Color(0x553C6C94));
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(halb(s), eisen);
        for (var i = 1; i < 4; i++) {
          final u = 0.5 - s * (0.01 + i * 0.08);
          final z = 1.42 - i * 0.06;
          c.drawLine(Offset(u, 0.06), Offset(u, z), eisen);
          c.drawPath(Path()..addPolygon([Offset(u - 0.018, z), Offset(u, z + 0.07), Offset(u + 0.018, z)], true), Paint()..color = _gold);
        }
        // Wellenband
        for (final z in const [0.36, 0.84]) {
          final w = Path()..moveTo(0.5 - s * 0.33, z);
          for (var i = 0; i < 4; i++) {
            final a = 0.5 - s * (0.33 - i * 0.08);
            w.quadraticBezierTo(a + s * 0.02, z + 0.09, a + s * 0.04, z);
            w.quadraticBezierTo(a + s * 0.06, z - 0.06, a + s * 0.08, z);
          }
          c.drawPath(w, _strich(_gold, 0.02));
        }
      }
      c.drawCircle(const Offset(0.5, 0.62), 0.045, Paint()..color = _gold);
    });
  }

  void _pfahl(IsoPen pen, {required bool blau}) {
    final farbe = blau ? const Color(0xFF2C5BA2) : const Color(0xFFB4374A);
    pen.oval(0.5, 0.5, 0, 0.2, pen.fill(const Color(0x55000000)));
    final a = pen.p(0.5, 0.5, 0), b = pen.p(0.5, 0.5, 1.66), c = pen.c;
    c.drawLine(a, b, pen.stroke(const Color(0xFFF0EADD), 10)..strokeCap = StrokeCap.butt);
    for (var y = a.dy - 1; y > b.dy + 9; y -= 13) {
      c.drawPath(Path()..addPolygon([Offset(a.dx - 5, y), Offset(a.dx + 5, y - 6), Offset(a.dx + 5, y - 12.4), Offset(a.dx - 5, y - 6.4)], true), pen.fill(farbe));
    }
    c
      ..drawRect(Rect.fromLTRB(a.dx + 1.6, b.dy, a.dx + 5, a.dy), pen.fill(const Color(0x33000000)))
      ..drawRect(Rect.fromLTRB(a.dx - 3.4, b.dy, a.dx - 2, a.dy), pen.fill(const Color(0x44FFFFFF)))
      ..drawOval(Rect.fromCenter(center: b, width: 14, height: 6), pen.fill(_altgold))
      ..drawCircle(b.translate(0, -6), 6, pen.fill(_gold))
      ..drawCircle(b.translate(-1.8, -8), 2, pen.fill(const Color(0xFFFFF0C0)));
    // Tau um den Pfahl
    for (final y in const [22.0, 25.4, 28.8]) {
      c.drawLine(a.translate(-6, -y), a.translate(6, -y + 1.4), pen.stroke(const Color(0xFFC8AE82), 2.6));
    }
  }

  /// Ein Drittel der Gondel auf dem Bock. [stueck] 1 ist das Heck links,
  /// 0 die Mitte mit dem Sitz, -1 der Bug rechts.
  void _gondelstueck(IsoPen pen, int stueck) {
    final mitte = 0.5 + stueck, c = pen.c;
    const lang = 1.46, halb = 0.36;
    Offset p(double l, double b, double z) => pen.w(mitte + l, 0.5 + b, z);
    double weit(double t) => halb * math.pow(math.max(0.0, 1 - t * t), 0.6);
    double hub(double t) => 0.44 + (t > 0 ? 0.62 : 0.5) * math.pow(t.abs(), 3.2);
    double kiel(double t) => 0.2 + 0.34 * math.pow(t.abs(), 2.6);
    final (von, bis) = switch (stueck) { 1 => (-1.0, -0.5 / lang), 0 => (-0.5 / lang, 0.5 / lang), _ => (0.5 / lang, 1.0) };
    final a = math.max(-1.0, von - 0.004), b = math.min(1.0, bis + 0.004);
    final ts = [for (var i = 0; i <= 12; i++) a + (b - a) * i / 12];
    // Schatten und Holzbock
    c.drawPath(Path()..addPolygon([for (final t in ts) p(t * lang, -weit(t) * 0.9, 0), for (final t in ts.reversed) p(t * lang, weit(t) * 0.9 + 0.06, 0)], true), pen.fill(const Color(0x55000000)));
    if (stueck != 0) {
      final x = stueck == 1 ? -0.74 : 0.74, holz = pen.stroke(pal.wood, 4);
      c
        ..drawLine(p(x - 0.14, 0.26, 0), p(x + 0.02, 0.2, 0.3), holz)
        ..drawLine(p(x + 0.16, 0.26, 0), p(x + 0.02, 0.2, 0.3), holz);
    }
    // Außenwand, Boden, Bordkante
    final wand = Path()..addPolygon([for (final t in ts) p(t * lang, weit(t), hub(t)), for (final t in ts.reversed) p(t * lang * 0.95, weit(t) * 0.5, kiel(t))], true);
    c.drawPath(wand, pen.fill(_lack));
    c.drawPath(Path()..addPolygon([for (final t in ts) p(t * lang, -weit(t), hub(t)), for (final t in ts.reversed) p(t * lang, weit(t), hub(t))], true), pen.fill(const Color(0xFF2A2833)));
    if (stueck == 0) {
      c.drawPath(Path()..addPolygon([p(-0.46, -0.27, 0.42), p(0.48, -0.27, 0.42), p(0.48, 0.27, 0.42), p(-0.46, 0.27, 0.42)], true), pen.fill(const Color(0xFF6B1A30)));
      // Sitzbank mit Lehne
      pen.poly([p(-0.3, -0.26, 0.56), p(-0.02, -0.26, 0.56), p(-0.02, 0.26, 0.56), p(-0.3, 0.26, 0.56)], pen.fill(const Color(0xFFB53A50)));
      pen.poly([p(-0.02, -0.26, 0.56), p(-0.02, 0.26, 0.56), p(-0.02, 0.26, 0.44), p(-0.02, -0.26, 0.44)], pen.fill(const Color(0xFF7E2238)));
      pen.poly([p(-0.34, -0.26, 0.56), p(-0.34, 0.26, 0.56), p(-0.4, 0.26, 0.88), p(-0.4, 0, 0.98), p(-0.4, -0.26, 0.88)], pen.fill(const Color(0xFF9C2F46)));
      pen.poly([p(-0.34, -0.26, 0.56), p(-0.34, 0.26, 0.56), p(-0.4, 0.26, 0.88), p(-0.4, 0, 0.98), p(-0.4, -0.26, 0.88)], pen.stroke(_gold, 1.8));
      final s = p(0.3, 0, 0.44);
      c.drawOval(Rect.fromCenter(center: s, width: 13, height: 6), pen.fill(_gold));
    }
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(Path()..addPolygon([for (final t in ts) p(t * lang, s * weit(t), hub(t))], false), pen.stroke(s > 0 ? const Color(0xFF55536A) : const Color(0xFF3A3848), 2));
    }
    c.drawPath(Path()..addPolygon([for (final t in ts) p(t * lang, weit(t) * 0.97, hub(t) - 0.09)], false), pen.stroke(_gold, 1.2));
    if (stueck == -1) {
      // Bugeisen mit sechs Zinken
      final e = p(lang, 0, hub(1)), eisen = pen.stroke(const Color(0xFFD6DEE6), 3.4);
      c.drawPath(Path()..moveTo(e.dx - 3, e.dy + 20)..quadraticBezierTo(e.dx + 3, e.dy + 8, e.dx + 1, e.dy - 8)..quadraticBezierTo(e.dx + 1, e.dy - 17, e.dx + 9, e.dy - 14), eisen);
      for (var i = 0; i < 6; i++) {
        c.drawLine(e.translate(1.4, -6.0 + i * 3.6), e.translate(8.4, -4.4 + i * 3.6), pen.stroke(const Color(0xFFD6DEE6), 1.7));
      }
    }
    if (stueck == 1) {
      // Ruder liegt über dem Heck, Rudergabel
      c.drawLine(p(-0.62, 0.12, 0.6), p(-0.62, 0.12, 0.82), pen.stroke(const Color(0xFF8A5B36), 4));
      c.drawLine(p(-1.36, 0.02, 0.98), p(-0.52, 0.14, 0.72), pen.stroke(const Color(0xFFC79A62), 2.6));
    }
  }

  void _ruderstaender(IsoPen pen) {
    pen.box(0.08, 0.3, 0.92, 0.7, 0, 0.12, pal.darkWood);
    pen.box(0.08, 0.3, 0.16, 0.38, 0.12, 1.1, pal.wood);
    pen.box(0.84, 0.3, 0.92, 0.38, 0.12, 1.1, pal.wood);
    pen.box(0.04, 0.28, 0.96, 0.4, 1.06, 1.16, pal.wood);
    final c = pen.c;
    for (final (u, h, f, nass) in const [(0.24, 1.86, Color(0xFFC79A62), false), (0.42, 1.94, Color(0xFFB98A54), false), (0.6, 1.88, Color(0xFFA97A48), true), (0.78, 1.8, Color(0xFFC79A62), false)]) {
      final a = pen.p(u, 0.52, 0.12), b = pen.p(u, 0.36, h);
      c.drawLine(a, b, pen.stroke(shade(f, -0.25), 4));
      c.drawLine(a.translate(-0.7, 0), b.translate(-0.7, 0), pen.stroke(f, 2));
      final d = Offset.lerp(b, a, 0.3)!;
      final blatt = Path()
        ..moveTo(b.dx, b.dy - 2)
        ..quadraticBezierTo(b.dx + 5.4, b.dy + 2, d.dx + 4, d.dy - 4)
        ..lineTo(d.dx, d.dy)
        ..lineTo(d.dx - 4, d.dy - 4)
        ..quadraticBezierTo(b.dx - 5.4, b.dy + 2, b.dx, b.dy - 2);
      c.drawPath(blatt, pen.fill(f));
      c.drawPath(Path()..moveTo(b.dx, b.dy)..lineTo(d.dx, d.dy), pen.stroke(shade(f, -0.3), 0.9));
      c.drawLine(Offset.lerp(b, d, 0.86)!.translate(-3.6, 0), Offset.lerp(b, d, 0.86)!.translate(3.6, 0), pen.stroke(const Color(0xFFC23B5E), 2));
      if (nass) {
        for (final (dx, dy) in const [(-3.0, 3.0), (2.0, 8.0), (-1.0, 14.0)]) {
          c.drawCircle(d.translate(dx, dy), 1.1, pen.fill(const Color(0xFFA9D8EA)));
        }
      }
    }
  }

  /// Ein bodenlanger violetter Vorhang an einer Messingstange, daneben ein Besen. Als [dame] trägt er Umhang,
  /// weiße Maske und eine Feder und steht für jemanden, der nicht da ist.
  void _besenecke(IsoPen pen, {bool besen = false, bool dame = false}) {
    const stoff = Color(0xFF6B3A86);
    final c = pen.c;
    pen.poly([pen.p(0, 0.08, 0), pen.p(1, 0.08, 0), pen.p(1, 0.36, 0), pen.p(0, 0.36, 0)], pen.fill(const Color(0x33000000)));
    const falten = 9;
    for (var i = 0; i < falten; i++) {
      final a = i / falten, b = (i + 1) / falten, vor = i.isEven ? 0.2 : 0.1, nach = i.isEven ? 0.1 : 0.2;
      pen.poly([pen.p(a, 0.12, 1.94), pen.p(b, 0.12, 1.94), pen.p(b, nach, 0.02), pen.p(a, vor, 0.02)], pen.fill(shade(stoff, i.isEven ? 0.06 : -0.2)));
      c.drawLine(pen.p(a, 0.12, 1.9), pen.p(a, vor, 0.06), pen.stroke(withAlpha(i.isEven ? const Color(0xFF24102F) : const Color(0xFFD9B4EA), i.isEven ? 0.4 : 0.3), 1));
    }
    // Goldene Borte unten, Stange und Ringe oben
    for (var i = 0; i < falten; i++) {
      c.drawLine(pen.p(i / falten, i.isEven ? 0.2 : 0.1, 0.09), pen.p((i + 1) / falten, i.isEven ? 0.1 : 0.2, 0.09), pen.stroke(_gold, 1.8));
      c.drawCircle(pen.p((i + 0.5) / falten, 0.12, 1.96), 1.9, pen.stroke(_altgold, 1.1));
    }
    c.drawLine(pen.p(-0.03, 0.12, 2), pen.p(1.03, 0.12, 2), pen.stroke(_altgold, 3.4));
    c.drawLine(pen.p(-0.03, 0.12, 2.01), pen.p(1.03, 0.12, 2.01), pen.stroke(_gold, 1.6));
    for (final u in const [-0.03, 1.03]) {
      pen.sphere(u, 0.12, 2, 0.045, _gold);
    }
    if (!besen) return;
    pen.oval(0.62, 0.62, 0, 0.2, pen.fill(const Color(0x44000000)));
    if (!dame) {
      // Ganz gewöhnlich: Er lehnt mit dem Stiel am Vorhang.
      final u = pen.p(0.62, 0.62, 0.02), o = pen.p(0.5, 0.2, 1.3), k = Offset.lerp(u, o, 0.24)!;
      c.drawLine(k, o, pen.stroke(shade(const Color(0xFFB08A56), -0.3), 3.6));
      c.drawLine(k.translate(-0.6, 0), o.translate(-0.6, 0), pen.stroke(const Color(0xFFC49E68), 1.8));
      _borsten(pen, k, u);
      return;
    }
    final u = pen.p(0.62, 0.62, 0.02), k = pen.p(0.62, 0.62, 0.34), h = pen.p(0.62, 0.62, 1.08);
    _borsten(pen, k, u);
    c.drawPath(
      Path()
        ..moveTo(h.dx - 4, h.dy)
        ..cubicTo(h.dx - 13, h.dy + 5, h.dx - 13, h.dy + 24, k.dx - 12, k.dy + 6)
        ..quadraticBezierTo(k.dx - 5, k.dy + 10, k.dx, k.dy + 7)
        ..quadraticBezierTo(k.dx + 6, k.dy + 11, k.dx + 12, k.dy + 5)
        ..cubicTo(h.dx + 13, h.dy + 24, h.dx + 13, h.dy + 5, h.dx + 4, h.dy)
        ..close(),
      pen.fill(const Color(0xFF3C2A55)),
    );
    for (final (dx, f) in const [(-7.0, Color(0x66FFFFFF)), (-1.5, Color(0x55000000)), (5.0, Color(0x55000000)), (8.5, Color(0x44FFFFFF))]) {
      c.drawPath(Path()..moveTo(h.dx + dx * 0.5, h.dy + 5)..quadraticBezierTo(h.dx + dx * 1.2, h.dy + 22, k.dx + dx, k.dy + 5), pen.stroke(f, 0.9));
    }
    final m = h.translate(0, -8);
    c.drawPath(Path()..moveTo(m.dx + 2, m.dy - 8)..cubicTo(m.dx + 5, m.dy - 20, m.dx + 14, m.dy - 22, m.dx + 18, m.dy - 16)..cubicTo(m.dx + 13, m.dy - 15, m.dx + 7, m.dy - 12, m.dx + 2, m.dy - 8)..close(), pen.fill(const Color(0xFFF4F0E6)));
    c.drawPath(Path()..moveTo(m.dx + 2, m.dy - 8)..quadraticBezierTo(m.dx + 8, m.dy - 17, m.dx + 17, m.dy - 16), pen.stroke(const Color(0xFFB9A98A), 0.8));
    c.drawOval(Rect.fromCenter(center: m, width: 14, height: 19), pen.fill(shade(const Color(0xFFF3EEE4), -0.22)));
    c.drawOval(Rect.fromCenter(center: m.translate(-0.5, -0.4), width: 12.6, height: 17.8), pen.fill(const Color(0xFFF3EEE4)));
    for (final d in const [-1.0, 1.0]) {
      c.drawOval(Rect.fromCenter(center: m.translate(d * 3, -1.4), width: 3.6, height: 2.4), pen.fill(const Color(0xFF1B1A22)));
    }
    c.drawPath(Path()..moveTo(m.dx - 2.4, m.dy + 5)..quadraticBezierTo(m.dx, m.dy + 6.6, m.dx + 2.4, m.dy + 5), pen.stroke(const Color(0xFFB2403A), 1.1));
    c.drawCircle(h.translate(0, 2.5), 2, pen.fill(_gold));
  }

  /// Der Besenkopf, vom Stielende [k] bis zum Boden [u].
  void _borsten(IsoPen pen, Offset k, Offset u) {
    final c = pen.c;
    c.drawPath(
      Path()
        ..moveTo(k.dx - 3, k.dy)
        ..quadraticBezierTo(k.dx - 7, (k.dy + u.dy) / 2, u.dx - 10, u.dy)
        ..quadraticBezierTo(u.dx, u.dy + 4, u.dx + 10, u.dy)
        ..quadraticBezierTo(k.dx + 7, (k.dy + u.dy) / 2, k.dx + 3, k.dy)
        ..close(),
      pen.fill(const Color(0xFFC99B4E)),
    );
    for (var i = -4; i <= 4; i++) {
      c.drawLine(Offset(k.dx + i * 0.6, k.dy + 2), Offset(u.dx + i * 2.2, u.dy + 1.4), pen.stroke(const Color(0x99704A1E), 0.8));
    }
    c.drawLine(Offset(k.dx - 4, k.dy + 4), Offset(k.dx + 4, k.dy + 4), pen.stroke(const Color(0xFF8C2440), 1.8));
  }

  void _schuhkiste(IsoPen pen) {
    pen.box(0.08, 0.18, 0.92, 0.84, 0, 0.34, shade(pal.wood, -0.05));
    pen.onFront(0.84, () {
      pen.c.drawLine(const Offset(0.08, 0.17), const Offset(0.92, 0.17), _strich(shade(pal.wood, -0.45), 0.02));
      for (final u in const [0.14, 0.86]) {
        pen.c.drawLine(Offset(u, 0.01), Offset(u, 0.33), _strich(DingPainter._brass, 0.03));
      }
    });
    pen.topRect(0.12, 0.22, 0.88, 0.8, 0.342, pen.fill(shade(pal.wood, -0.6)));
    final c = pen.c;
    for (final (u, v, f, links) in const [(0.3, 0.36, Color(0xFFE6738C), true), (0.6, 0.34, _petrol, false), (0.78, 0.5, _elfenbein, true), (0.28, 0.6, _gold, false), (0.54, 0.62, Color(0xFFC23B5E), true), (0.76, 0.72, Color(0xFF7F6BB0), false)]) {
      final o = pen.p(u, v, 0.4), s = links ? -1.0 : 1.0;
      c.drawPath(
        Path()
          ..moveTo(o.dx - s * 8, o.dy - 5)
          ..quadraticBezierTo(o.dx - s * 2, o.dy - 1, o.dx + s * 3, o.dy - 3)
          ..quadraticBezierTo(o.dx + s * 11, o.dy, o.dx + s * 10, o.dy + 2.4)
          ..lineTo(o.dx - s * 4, o.dy + 2)
          ..lineTo(o.dx - s * 5.6, o.dy + 5)
          ..lineTo(o.dx - s * 8, o.dy + 5)
          ..close(),
        pen.fill(f),
      );
      c.drawOval(Rect.fromCenter(center: o.translate(-s * 3.4, -3), width: 7, height: 2.8), pen.fill(shade(f, -0.5)));
      c.drawCircle(o.translate(s * 4.4, -1.6), 1.6, pen.fill(shade(_gold, 0.3)));
    }
  }
}
