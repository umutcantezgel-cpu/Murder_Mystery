part of 'ding_painter.dart';

/// Dinge aus Kleingarten, Vereinsheim und Gewächshaus.
extension _Garten on DingPainter {
  static const _gruen = Color(0xFF4C7A3A);
  static const _terrakotta = Color(0xFFB9643E);
  static const _blech = Color(0xFF9BA3A4);

  bool garten(IsoPen pen, PropDef p, Color? farbe, Rng rng, {required bool rueck}) {
    switch (p.gestalt) {
      case 'bienenkasten':
        _bienenkasten(pen, farbe ?? const [Color(0xFFD9B34A), Color(0xFF6F9AB5), Color(0xFFD8D3C2)][(p.x + p.y) % 3]);
      case 'zwergenregal':
        _zwergenregal(pen, rng);
      case 'zwergensockel':
        _zwergensockel(pen);
      case 'zwergensockel_schal':
        _zwergensockel(pen, winter: true);
      case 'strauch_mantel':
        _strauchImMantel(pen, rng);
      case 'harmonium':
        _harmonium(pen);
      case 'harmonium_decke':
        _harmonium(pen, decke: true);
      case 'drahtbaum':
        _drahtbaum(pen);
      case 'deckensessel':
        _deckensessel(pen, rueck: rueck);
      case 'topfregal':
        _topfregal(pen, rng);
      case 'rasenmaeher':
        _rasenmaeher(pen);
      case 'stuhlstapel':
        _stuhlstapel(pen);
      case 'plane':
        _plane(pen, farbe ?? const Color(0xFF2F6FB0));
      case 'haengematte':
        _haengematte(pen);
      case 'lehmofen':
        _lehmofen(pen, rng);
      case 'briefkaesten':
        _briefkaesten(pen);
      case 'briefkasten_gelb':
        _briefkasten(pen, farbe ?? const Color(0xFFD9A92C));
      case 'schaukasten':
        _schaukasten(pen);
      case 'pokalschrank':
        _pokalschrank(pen, rng);
      case 'messgeraet':
        _tischchen(pen);
        _messgeraet(pen);
      case 'tomaten':
        _tomaten(pen, rng);
      case 'gurken':
        _gurken(pen, rng);
      case 'paprika':
        _paprika(pen, rng);
      case 'klappstuhl':
        _klappstuhl(pen, rueck: rueck);
      case 'korbsessel':
        _korbsessel(pen, rueck: rueck);
      case 'leerplatz':
        _leerplatz(pen);
      case 'pflanztisch':
        _pflanztisch(pen, rng);
      case 'geraetestaender':
        _geraetestaender(pen);
      case 'lampionmast':
        _lampionmast(pen, p.x + p.y);
      case 'kuchentisch':
        _kuchentisch(pen, salat: p.x.isOdd);
      case 'regentonne':
        _regentonne(pen);
      case 'dusche':
        _dusche(pen);
      case 'nesseln':
        _nesseln(pen, rng);
      case 'flieder':
        _flieder(pen, rng);
      case 'bluetenbaum':
        _bluetenbaum(pen, rng, weiss: p.x.isEven);
      case 'gartenpumpe':
        _gartenpumpe(pen);
      case 'gartenteich':
        _gartenteich(pen, rng);
      case 'schildchen':
        _schildchen(pen);
      default:
        return false;
    }
    return true;
  }

  void _bienenkasten(IsoPen pen, Color f) {
    _beine(pen, 0.2, 0.22, 0.74, 0.7, 0.16, pal.darkWood, 0.06);
    pen.box(0.14, 0.16, 0.86, 0.94, 0.16, 0.2, shade(pal.wood, 0.1));
    pen.box(0.18, 0.18, 0.82, 0.78, 0.2, 0.5, f);
    pen.onFront(0.78, () {
      final c = pen.c;
      c.drawRRect(_rund(0.3, 0.205, 0.7, 0.245, 0.015), Paint()..color = DingPainter._dunkel);
      c.drawRRect(_rund(0.42, 0.35, 0.58, 0.4, 0.02), Paint()..color = shade(f, -0.45));
    });
    pen.box(0.18, 0.18, 0.82, 0.78, 0.5, 0.78, shade(f, 0.06), edge: withAlpha(shade(f, -0.5), 0.6));
    pen.onFront(0.78, () => pen.c.drawRRect(_rund(0.42, 0.62, 0.58, 0.67, 0.02), Paint()..color = shade(f, -0.45)));
    pen.box(0.13, 0.13, 0.87, 0.83, 0.78, 0.84, _blech, edge: withAlpha(DingPainter._white, 0.4));
    // Stein auf dem Dach, damit der Wind es nicht hebt.
    pen.sphere(0.48, 0.46, 0.88, 0.1, const Color(0xFF8B8880), squash: 0.6);
    // Ein paar Bienen am Flugbrett
    for (final (u, v, z) in const [(0.36, 0.88, 0.22), (0.6, 0.9, 0.22), (0.72, 0.9, 0.36), (0.26, 0.96, 0.46)]) {
      final o = pen.p(u, v, z);
      pen.c.drawOval(Rect.fromCenter(center: o, width: 2.6, height: 1.7), pen.fill(const Color(0xFFE2A92E)));
      pen.c.drawCircle(o.translate(0.9, 0), 0.8, pen.fill(DingPainter._dunkel));
    }
  }

  void _zwergenregal(IsoPen pen, Rng rng) {
    const muetzen = [Color(0xFFC23A32), Color(0xFFC23A32), Color(0xFF3F7F52), Color(0xFFD08A2E), Color(0xFFB53A5A)];
    const kittel = [Color(0xFF3B5F8F), Color(0xFF4C7A3A), Color(0xFF7A4A6A), Color(0xFF2F7A80)];
    _regal(pen, 1.5, 3, pal.wood, (c, z, h, i) {
      final n = i == 1 ? 4 : 3;
      for (var k = 0; k < n; k++) {
        final u = 0.08 + 0.84 * (k + 0.5) / n + (rng.nextDouble() - 0.5) * 0.03;
        final s = (i == 1 ? 0.8 : 1.0) * (0.9 + rng.nextDouble() * 0.15);
        final km = muetzen[rng.nextInt(muetzen.length)], kk = kittel[rng.nextInt(kittel.length)];
        c.drawRRect(_rund(u - 0.075 * s, z, u + 0.075 * s, z + 0.16 * s, 0.03), Paint()..color = kk);
        c.drawRect(Rect.fromLTRB(u - 0.075 * s, z + 0.045 * s, u + 0.075 * s, z + 0.065 * s), Paint()..color = DingPainter._dunkel);
        c.drawCircle(Offset(u, z + 0.185 * s), 0.05 * s, Paint()..color = const Color(0xFFE6B594));
        c.drawPath(Path()..addPolygon([Offset(u - 0.055 * s, z + 0.18 * s), Offset(u + 0.055 * s, z + 0.18 * s), Offset(u, z + 0.06 * s)], true), Paint()..color = const Color(0xFFF1EEE6));
        c.drawPath(Path()..addPolygon([Offset(u - 0.06 * s, z + 0.205 * s), Offset(u + 0.06 * s, z + 0.205 * s), Offset(u + 0.012, z + 0.37 * s)], true), Paint()..color = km);
      }
    });
  }

  /// Ein einzelner Gartenzwerg mit Laterne auf einem Baumstumpf.
  void _zwergensockel(IsoPen pen, {bool winter = false}) {
    if (winter) {
      // Die Laterne brennt Tag und Nacht, der Schnee davor ist gelb davon.
      weicherFleck(pen.c, pen.p(0.66, 0.8, 0), 34, 17, 0, const Color(0xFFFFC868), 0.55);
    }
    pen.cylinder(0.5, 0.5, 0.33, 0, 0.3, shade(pal.wood, -0.1));
    pen.onFront(0.62, () {
      final c = pen.c;
      void farbe(Path q, Color f) => c.drawPath(q, Paint()..color = f);
      const z = 0.3, u = 0.5;
      // Stiefel, Kittel, Gürtel.
      c.drawRRect(_rund(u - 0.13, z, u - 0.01, z + 0.08, 0.03), Paint()..color = DingPainter._dunkel);
      c.drawRRect(_rund(u + 0.01, z, u + 0.13, z + 0.08, 0.03), Paint()..color = DingPainter._dunkel);
      c.drawRRect(_rund(u - 0.15, z + 0.06, u + 0.15, z + 0.36, 0.07),
          Paint()..shader = Gradient.linear(const Offset(u - 0.15, 0), const Offset(u + 0.15, 0), [shade(const Color(0xFF3B5F8F), 0.15), shade(const Color(0xFF3B5F8F), -0.25)]));
      c.drawRect(const Rect.fromLTRB(u - 0.15, z + 0.13, u + 0.15, z + 0.17), Paint()..color = DingPainter._dunkel);
      // Gesicht, Bart, Mütze.
      c.drawCircle(const Offset(u, z + 0.41), 0.1, Paint()..color = const Color(0xFFE6B594));
      farbe(Path()..addPolygon(const [Offset(u - 0.11, z + 0.4), Offset(u + 0.11, z + 0.4), Offset(u + 0.05, z + 0.22), Offset(u, z + 0.15), Offset(u - 0.05, z + 0.22)], true), const Color(0xFFF4F1EA));
      c.drawCircle(const Offset(u, z + 0.415), 0.028, Paint()..color = const Color(0xFFD98E72));
      farbe(Path()..addPolygon(const [Offset(u - 0.125, z + 0.45), Offset(u + 0.125, z + 0.45), Offset(u + 0.03, z + 0.8)], true), const Color(0xFFC23A32));
      c.drawLine(const Offset(u - 0.12, z + 0.46), const Offset(u + 0.12, z + 0.46), _strich(shade(const Color(0xFFC23A32), -0.3), 0.03));
      // Arm mit Laterne.
      c.drawLine(const Offset(u + 0.12, z + 0.3), const Offset(u + 0.25, z + 0.33), _strich(shade(const Color(0xFF3B5F8F), -0.1), 0.06));
      c.drawCircle(const Offset(u + 0.26, z + 0.21), 0.17, Paint()..color = const Color(0x40FFD98A));
      c.drawRRect(_rund(u + 0.21, z + 0.13, u + 0.31, z + 0.28, 0.02), Paint()..color = const Color(0xFFFFE3A0));
      c.drawRect(const Rect.fromLTRB(u + 0.2, z + 0.27, u + 0.32, z + 0.3), Paint()..color = DingPainter._dunkel);
      c.drawRect(const Rect.fromLTRB(u + 0.2, z + 0.11, u + 0.32, z + 0.135), Paint()..color = DingPainter._dunkel);
      if (!winter) return;
      const l = Offset(u + 0.26, z + 0.205);
      c.drawCircle(l, 0.34, Paint()..blendMode = BlendMode.plus..shader = Gradient.radial(l, 0.34, const [Color(0x99FFCF78), Color(0x00FFC060)]));
      // Giselas Schal, rosa, achtunddreißig Zentimeter lang.
      const wolle = Color(0xFFD9799A);
      final streif = _strich(shade(wolle, 0.35), 0.018);
      c.drawRRect(_rund(u - 0.02, z + 0.1, u + 0.085, z + 0.34, 0.02), Paint()..color = shade(wolle, -0.14));
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(u - 0.02, z + 0.14 + i * 0.05), Offset(u + 0.085, z + 0.14 + i * 0.05), streif);
      }
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(u - 0.012 + i * 0.022, z + 0.1), Offset(u - 0.014 + i * 0.023, z + 0.065), _strich(wolle, 0.012));
      }
      c.drawRRect(_rund(u - 0.145, z + 0.295, u + 0.145, z + 0.385, 0.045), Paint()..color = wolle);
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset(u - 0.11 + i * 0.045, z + 0.3), Offset(u - 0.095 + i * 0.045, z + 0.38), streif);
      }
    });
  }

  /// Ein Rosenstrauch im rosa Strickmantel von Gisela, zugeknöpft bis oben, mit Schnee auf den Zweigen.
  void _strauchImMantel(IsoPen pen, Rng rng) {
    const wolle = Color(0xFFDB7F9E), schnee = Color(0xFFF1F3F8);
    final c = pen.c, m = pen.p(0.5, 0.5, 0);
    weicherFleck(c, m.translate(1, 2), 25, 12, 0, DingPainter._black, 0.4);
    // Zweige und Blätter, die oben aus dem Kragen schauen.
    pen.laub(0.5, 0.5, 0.86, 0.3, _gruen, rng);
    for (final (dx, dy, r) in const [(-7.0, -47.0, 5.5), (5.0, -50.0, 6.0), (11.0, -44.0, 4.0), (-1.0, -44.0, 5.0)]) {
      c.drawOval(Rect.fromCenter(center: m.translate(dx, dy), width: r * 2, height: r * 1.15), pen.fill(schnee));
    }
    c.drawCircle(m.translate(-12, -38), 2.5, pen.fill(const Color(0xFFC83A4E)));
    // Der Mantel: unten weit, oben ein umgeschlagener Kragen.
    final rumpf = Path()
      ..moveTo(m.dx - 11, m.dy - 37)
      ..cubicTo(m.dx - 16, m.dy - 24, m.dx - 20, m.dy - 10, m.dx - 20, m.dy - 1)
      ..quadraticBezierTo(m.dx, m.dy + 11, m.dx + 20, m.dy - 1)
      ..cubicTo(m.dx + 20, m.dy - 10, m.dx + 16, m.dy - 24, m.dx + 11, m.dy - 37)
      ..quadraticBezierTo(m.dx, m.dy - 32, m.dx - 11, m.dy - 37)
      ..close();
    c
      ..drawPath(rumpf, Paint()..shader = Gradient.linear(m.translate(-20, -20), m.translate(20, -10), [shade(wolle, 0.2), wolle, shade(wolle, -0.3)], const [0, 0.45, 1]))
      ..save()
      ..clipPath(rumpf);
    // Maschen in Reihen, dazwischen ein helles Zackenband.
    final masche = pen.stroke(withAlpha(shade(wolle, -0.35), 0.5), 0.8);
    for (var y = -34.0; y < 8; y += 3.4) {
      final p = Path()..moveTo(m.dx - 22, m.dy + y);
      for (var x = -22.0; x < 22; x += 3) {
        p
          ..lineTo(m.dx + x + 1.5, m.dy + y + 1.5 + 5 * (1 - x * x / 484) * (y + 40) / 45)
          ..lineTo(m.dx + x + 3, m.dy + y + 5 * (1 - x * x / 484) * (y + 40) / 45);
      }
      c.drawPath(p, masche);
    }
    final band = Path()..moveTo(m.dx - 22, m.dy - 7);
    for (var i = 0; i <= 12; i++) {
      final x = -22.0 + i * 44 / 12;
      band.lineTo(m.dx + x, m.dy - 8 + (i.isEven ? 0 : 3.4) + 5 * (1 - x * x / 484));
    }
    c
      ..drawPath(band, pen.stroke(const Color(0xFFF6E3E8), 1.8))
      ..drawLine(m.translate(0.6, -34), m.translate(1.4, 6), pen.stroke(withAlpha(shade(wolle, -0.5), 0.7), 1))
      ..restore();
    for (var i = 0; i < 4; i++) {
      final o = m.translate(4.4, -28 + i * 8.6);
      c
        ..drawCircle(o.translate(0.4, 0.5), 2, pen.fill(shade(wolle, -0.5)))
        ..drawCircle(o, 1.9, pen.fill(const Color(0xFFF3E9D2)));
    }
    // Zwei aufgesetzte Taschen, denn „er hat Taschen“.
    for (final x in const [-11.5, 11.5]) {
      final t = RRect.fromRectAndRadius(Rect.fromCenter(center: m.translate(x, -13), width: 8, height: 7), const Radius.circular(1.6));
      c
        ..drawRRect(t, pen.fill(shade(wolle, x < 0 ? 0.06 : -0.2)))
        ..drawRRect(t, pen.stroke(withAlpha(shade(wolle, -0.5), 0.6), 0.8));
    }
    c.drawPath(
        Path()
          ..moveTo(m.dx - 13, m.dy - 40)
          ..quadraticBezierTo(m.dx, m.dy - 34, m.dx + 13, m.dy - 40)
          ..lineTo(m.dx + 12, m.dy - 33.5)
          ..quadraticBezierTo(m.dx, m.dy - 27, m.dx - 12, m.dy - 33.5)
          ..close(),
        pen.fill(shade(wolle, 0.28)));
  }

  /// Ein altes Harmonium; mit [decke] liegt eine Wolldecke darüber, halb zurückgeschlagen.
  void _harmonium(IsoPen pen, {bool decke = false}) {
    const holz = Color(0xFF6B4226);
    pen.box(0.06, 0.1, 0.94, 0.52, 0, 0.84, holz, edge: withAlpha(shade(holz, 0.6), 0.5));
    pen.onFront(0.52, () {
      final c = pen.c;
      // Zwei Tretschemel, darüber Stoff mit Schnitzrahmen.
      c.drawRect(const Rect.fromLTRB(0.1, 0.1, 0.9, 0.4), Paint()..color = shade(holz, -0.4));
      for (final u in const [0.3, 0.54]) {
        c.drawRRect(_rund(u, 0.03, u + 0.18, 0.13, 0.01), Paint()..color = const Color(0xFF8A7350));
        c.drawRRect(_rund(u, 0.11, u + 0.18, 0.13, 0.01), Paint()..color = _blech);
      }
      // Registerzüge mit weißen Köpfen.
      for (var i = 0; i < 7; i++) {
        c.drawCircle(Offset(0.2 + i * 0.1, 0.6), 0.026, Paint()..color = const Color(0xFFF0E8D4));
      }
      c.drawRect(const Rect.fromLTRB(0.32, 0.66, 0.68, 0.79), Paint()..color = const Color(0xFFE8DFC8));
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(0.35, 0.69 + i * 0.035), Offset(0.65, 0.69 + i * 0.035), _strich(const Color(0x66302010), 0.008));
      }
    });
    pen.box(0.06, 0.52, 0.94, 0.76, 0.42, 0.51, holz);
    pen.topRect(0.1, 0.55, 0.9, 0.74, 0.511, pen.fill(const Color(0xFFEDE6D4)));
    final k = pen.fill(const Color(0xFF1A1512));
    for (var i = 0; i < 15; i++) {
      if (i % 7 == 2 || i % 7 == 6) continue;
      pen.topRect(0.12 + i * 0.051, 0.55, 0.146 + i * 0.051, 0.65, 0.512, k);
    }
    if (!decke) return;
    // Die Decke: oben ganz darüber, vorn hängt sie links bis über die Tasten.
    const tuch = Color(0xFF9A3B34);
    final faden = pen.stroke(withAlpha(const Color(0xFFF0DFC0), 0.6), 1);
    pen.poly([pen.p(0.02, 0.06, 0.87), pen.p(0.98, 0.06, 0.87), pen.p(0.98, 0.56, 0.87), pen.p(0.02, 0.56, 0.87)], pen.fill(shade(tuch, 0.14)));
    for (final t in const [0.2, 0.4, 0.6, 0.8]) {
      pen.c
        ..drawLine(pen.p(t, 0.06, 0.875), pen.p(t, 0.56, 0.875), faden)
        ..drawLine(pen.p(0.02, 0.06 + t * 0.5, 0.875), pen.p(0.98, 0.06 + t * 0.5, 0.875), faden);
    }
    List<Offset> saum(double v) => [for (var i = 0; i <= 8; i++) pen.p(0.02 + 0.96 * i / 8, v, (i < 3 ? 0.44 : (i == 3 ? 0.62 : 0.76)) + (i.isEven ? 0.025 : 0))];
    final unten = saum(0.57);
    pen.poly([pen.p(0.98, 0.57, 0.87), pen.p(0.02, 0.57, 0.87), ...unten], pen.fill(shade(tuch, pen.east ? -0.2 : 0.0)));
    for (var i = 1; i < 8; i++) {
      pen.c.drawLine(pen.p(0.02 + 0.96 * i / 8, 0.57, 0.87), unten[i], faden);
    }
    pen.c.drawLine(pen.p(0.02, 0.57, 0.66), pen.p(0.37, 0.57, 0.66), faden);
  }

  /// Rüdigers Weihnachtsbaum: gebogener Draht, daran zwölf Angelfliegen.
  void _drahtbaum(IsoPen pen) {
    const draht = Color(0xFF9FB0A8);
    final c = pen.c;
    weicherFleck(c, pen.p(0.5, 0.55, 0), 20, 10, 0, DingPainter._black, 0.35);
    pen.cylinder(0.5, 0.5, 0.2, 0, 0.1, shade(pal.wood, -0.1));
    final fuss = pen.p(0.5, 0.5, 0.1), spitze = pen.p(0.5, 0.5, 1.46);
    c
      ..drawLine(fuss.translate(0.8, 0), spitze.translate(0.8, 0), pen.stroke(shade(draht, -0.45), 2.4))
      ..drawLine(fuss, spitze, pen.stroke(draht, 1.8));
    final haken = <Offset>[];
    for (var i = 0; i < 6; i++) {
      final t = i / 5, y = lerpDouble(fuss.dy - 9, spitze.dy + 8, t)!, b = lerpDouble(20, 5, t)!;
      final bogen = Path()
        ..moveTo(fuss.dx - b, y + 3)
        ..quadraticBezierTo(fuss.dx - b * 0.3, y + 1, fuss.dx, y - 3)
        ..quadraticBezierTo(fuss.dx + b * 0.3, y + 1, fuss.dx + b, y + 3);
      c
        ..drawPath(bogen.shift(const Offset(0, 1)), pen.stroke(shade(draht, -0.5), 1.5))
        ..drawPath(bogen, pen.stroke(shade(draht, 0.1), 1.2));
      haken.addAll([Offset(fuss.dx - b, y + 3), Offset(fuss.dx + b, y + 3)]);
    }
    const federn = [Color(0xFFD2452F), Color(0xFFE7B23C), Color(0xFF3F86B5), Color(0xFF5E9C4A), Color(0xFFF0E6D2), Color(0xFFB7568A)];
    for (final (i, o) in haken.indexed) {
      final f = federn[(i * 5 + i ~/ 2) % 6], m = o.translate(0, 4.4);
      c
        ..drawLine(o, m, pen.stroke(const Color(0xAAE8EEF0), 0.6))
        ..drawPath(Path()..moveTo(m.dx, m.dy - 1.4)..lineTo(m.dx - 2.6, m.dy + 2.8)..lineTo(m.dx + 2.6, m.dy + 2.8)..close(), pen.fill(f))
        ..drawPath(Path()..moveTo(m.dx, m.dy - 1.4)..lineTo(m.dx - 0.9, m.dy + 2.8)..lineTo(m.dx + 0.9, m.dy + 2.8)..close(), pen.fill(shade(f, 0.4)))
        ..drawArc(Rect.fromCircle(center: m.translate(0, 3.6), radius: 1.5), 0, 2.6, false, pen.stroke(const Color(0xFFDDE3E6), 0.8));
    }
    // Obenauf ein Blinker statt eines Sterns.
    c
      ..drawOval(Rect.fromCenter(center: spitze.translate(0, -3), width: 5, height: 8.5), pen.fill(const Color(0xFFDDB54A)))
      ..drawOval(Rect.fromCenter(center: spitze.translate(-0.9, -4.2), width: 1.6, height: 3.6), pen.fill(const Color(0xCCFFFFFF)));
  }

  /// Der Korbsessel, in dem Hilde den Winter verbringt: vier Decken über Lehne und Armstützen.
  void _deckensessel(IsoPen pen, {required bool rueck}) {
    _korbsessel(pen, rueck: rueck);
    const wollen = [Color(0xFFD9799A), Color(0xFF6E86B0), Color(0xFFE0C06A), Color(0xFF7FA070)];
    for (final (i, f) in wollen.indexed) {
      final links = i.isEven, u0 = links ? 0.06 : 0.76, z = 0.5 + (i ~/ 2) * 0.05;
      pen.box(u0, 0.34, u0 + 0.18, 0.8, z, z + 0.05, f, edge: withAlpha(shade(f, 0.5), 0.6));
    }
  }

  void _topfregal(IsoPen pen, Rng rng) {
    _regal(pen, 1.5, 3, pal.wood, (c, z, h, i) {
      for (var k = 0; k < 4; k++) {
        final u = 0.18 + k * 0.21;
        final f = shade(_terrakotta, (rng.nextDouble() - 0.5) * 0.3);
        final stapel = 1 + rng.nextInt(3);
        for (var s = 0; s < stapel; s++) {
          final z0 = z + s * 0.055;
          c.drawPath(Path()..addPolygon([Offset(u - 0.055, z0), Offset(u + 0.055, z0), Offset(u + 0.08, z0 + 0.13), Offset(u - 0.08, z0 + 0.13)], true),
              Paint()..shader = Gradient.linear(Offset(u - 0.08, 0), Offset(u + 0.08, 0), [shade(f, 0.18), shade(f, -0.25)]));
          c.drawRect(Rect.fromLTRB(u - 0.09, z0 + 0.12, u + 0.09, z0 + 0.155), Paint()..color = shade(f, 0.1));
        }
        if (stapel == 1 && i > 0) {
          for (final s in const [-1.0, 0.0, 1.0]) {
            c.drawLine(Offset(u, z + 0.15), Offset(u + s * 0.05, z + 0.29), _strich(_gruen, 0.026));
          }
        }
      }
    });
  }

  /// Mäher unter einer karierten Decke: Nur Räder und Griff schauen heraus.
  void _rasenmaeher(IsoPen pen) {
    for (final (u, v) in const [(0.2, 0.3), (0.2, 0.82), (0.78, 0.82)]) {
      pen.onFront(v, () {
        pen.c.drawCircle(Offset(u, 0.09), 0.095, Paint()..color = DingPainter._dunkel);
        pen.c.drawCircle(Offset(u, 0.09), 0.04, Paint()..color = _blech);
      });
    }
    final griff = pen.stroke(_blech, 2.2);
    pen.c.drawPath(Path()..addPolygon([pen.p(0.28, 0.2, 0.3), pen.p(0.28, 0.04, 0.86), pen.p(0.72, 0.04, 0.86), pen.p(0.72, 0.2, 0.3)], false), griff);
    pen.c.drawLine(pen.p(0.3, 0.04, 0.86), pen.p(0.7, 0.04, 0.86), pen.stroke(const Color(0xFFB33A2E), 3));
    const tuch = Color(0xFF8E5A4A);
    // Decke: drei Flächen, unten gewellt.
    List<Offset> saum(double u0, double v0, double u1, double v1) => [
          for (var i = 0; i <= 6; i++) pen.p(u0 + (u1 - u0) * i / 6, v0 + (v1 - v0) * i / 6, i.isEven ? 0.1 : 0.05),
        ];
    final a = pen.p(0.24, 0.26, 0.44), b = pen.p(0.76, 0.26, 0.4), d = pen.p(0.72, 0.7, 0.46), e = pen.p(0.28, 0.7, 0.48);
    final seite = pen.east ? (saum(0.08, 0.14, 0.08, 0.88), [e, a]) : (saum(0.92, 0.14, 0.92, 0.88), [d, b]);
    pen.poly([...seite.$1, ...seite.$2], pen.fill(shade(tuch, pen.east ? 0.02 : -0.26)));
    pen.poly([...saum(0.08, 0.88, 0.92, 0.88), d, e], pen.fill(shade(tuch, pen.east ? -0.26 : 0.0)));
    pen.poly([a, b, d, e], pen.fill(shade(tuch, 0.16)));
    final karo = pen.stroke(withAlpha(const Color(0xFFE8D8B8), 0.55), 1);
    for (final t in const [0.25, 0.5, 0.75]) {
      pen.c.drawLine(Offset.lerp(a, b, t)!, Offset.lerp(e, d, t)!, karo);
      pen.c.drawLine(Offset.lerp(e, d, t)!, pen.p(0.08 + 0.84 * t, 0.88, 0.08), karo);
      pen.c.drawLine(Offset.lerp(a, e, t)!, Offset.lerp(b, d, t)!, karo);
    }
  }

  void _stuhlstapel(IsoPen pen) {
    const f = Color(0xFF4E8A66);
    for (final (u, v) in const [(0.22, 0.26), (0.76, 0.26), (0.22, 0.78), (0.76, 0.78)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(0.5 + (u - 0.5) * 0.86, 0.5 + (v - 0.5) * 0.86, 0.4), pen.stroke(shade(f, -0.35), 2.4));
    }
    for (var i = 0; i < 5; i++) {
      final z = 0.38 + i * 0.075, v = i * 0.018;
      final g = shade(f, i.isEven ? 0.04 : -0.08);
      // Rückenlehne
      pen.box(0.2, 0.18 + v, 0.8, 0.24 + v, z + 0.04, z + 0.44, g, edge: withAlpha(shade(g, 0.6), 0.5));
      if (i == 4) {
        pen.onFront(0.24 + v, () {
          for (var k = 0; k < 4; k++) {
            pen.c.drawRRect(_rund(0.27 + k * 0.125, z + 0.12, 0.33 + k * 0.125, z + 0.38, 0.02), Paint()..color = shade(g, -0.5));
          }
        });
      }
      pen.box(0.2, 0.2 + v, 0.8, 0.8 + v * 0.6, z, z + 0.05, g, edge: withAlpha(shade(g, 0.6), 0.6));
    }
  }

  /// Blaue Plane über etwas Großem, mit Steinen beschwert.
  void _plane(IsoPen pen, Color f) {
    pen.oval(0.5, 0.52, 0, 0.52, pen.fill(const Color(0x44000000)));
    final a = pen.p(0.22, 0.24, 0.4), b = pen.p(0.74, 0.22, 0.46), d = pen.p(0.78, 0.7, 0.36), e = pen.p(0.26, 0.74, 0.44);
    List<Offset> rand(double u0, double v0, double u1, double v1) => [
          for (var i = 0; i <= 5; i++) pen.p(u0 + (u1 - u0) * i / 5 + (i.isOdd ? 0.025 : 0), v0 + (v1 - v0) * i / 5 + (i.isOdd ? 0.02 : 0), 0.0),
        ];
    final sU = pen.east ? 0.02 : 0.98;
    final seite = rand(sU, 0.04, sU, 0.98);
    pen.poly([...seite, pen.east ? e : d, pen.east ? a : b], Paint()..shader = Gradient.linear(b, seite.last, [shade(f, pen.east ? 0.05 : -0.18), shade(f, -0.45)]));
    pen.poly([...rand(0.02, 0.98, 0.98, 0.98), d, e], Paint()..shader = Gradient.linear(e, pen.p(0.5, 1, 0), [shade(f, pen.east ? -0.18 : 0.08), shade(f, -0.35)]));
    pen.poly([a, b, d, e], Paint()..shader = Gradient.linear(a, d, [shade(f, 0.42), shade(f, 0.08)]));
    final falte = pen.stroke(withAlpha(DingPainter._white, 0.28), 1.1), tief = pen.stroke(withAlpha(DingPainter._black, 0.28), 1.1);
    for (final (t, s) in const [(0.12, 0.05), (0.42, 0.5), (0.7, 0.62), (0.92, 0.95)]) {
      final o = Offset.lerp(e, d, t)!, u = pen.p(0.02 + 0.96 * s, 0.98, 0.0);
      pen.c.drawLine(o, Offset.lerp(o, u, 0.86)!, falte);
      pen.c.drawLine(o.translate(1.4, 0), Offset.lerp(o, u, 0.8)!.translate(1.4, 0), tief);
    }
    pen.c.drawLine(a, d, pen.stroke(withAlpha(DingPainter._white, 0.18), 1));
    for (final (u, v) in const [(0.1, 0.96), (0.52, 1.0), (0.93, 0.93)]) {
      pen.sphere(u, v, 0.05, 0.075, const Color(0xFF8F8B82), squash: 0.65);
    }
  }

  void _haengematte(IsoPen pen) {
    const tuch = [Color(0xFFD9694A), Color(0xFFEBD9A8), Color(0xFF3F8A8C), Color(0xFFEBD9A8), Color(0xFFD9A23C)];
    pen.oval(0.5, 0.55, 0, 0.36, pen.fill(const Color(0x33000000)));
    void pfosten(double u) {
      pen.cylinder(u, 0.5, 0.045, 0, 0.98, const Color(0xFF7A5534));
      pen.c.drawCircle(pen.p(u, 0.5, 0.86), 1.8, pen.fill(DingPainter._stahl));
    }

    pfosten(pen.east ? 0.94 : 0.06);
    // Tuch: fünf Bahnen nebeneinander, jede hängt durch.
    Offset q(double t, double v) {
      final u = 0.16 + 0.68 * t;
      final breit = 0.12 + 0.88 * math.sin(math.pi * (0.12 + 0.76 * t));
      final sack = 0.5 * math.sin(math.pi * t);
      return pen.p(u, 0.5 + (v - 0.5) * 0.66 * breit, 0.76 - sack + (v - 0.5).abs() * 0.28 * breit);
    }

    for (var s = 0; s < 5; s++) {
      final bahn = <Offset>[for (var i = 0; i <= 14; i++) q(i / 14, s / 5), for (var i = 14; i >= 0; i--) q(i / 14, (s + 1) / 5)];
      pen.poly(bahn, pen.fill(shade(tuch[s], s < 2 ? -0.22 : (s == 2 ? -0.05 : 0.1))));
    }
    final seil = pen.stroke(const Color(0xFFE2D6B8), 1.0);
    for (final (t, u) in const [(0.0, 0.06), (1.0, 0.94)]) {
      for (final v in const [0.0, 0.33, 0.66, 1.0]) {
        pen.c.drawLine(q(t, v), pen.p(u, 0.5, 0.86), seil);
      }
    }
    // Kissen am Kopfende
    final k = q(0.2, 0.5);
    pen.c.drawOval(Rect.fromCenter(center: k.translate(0, -2), width: 12, height: 6.4), pen.fill(const Color(0xFFF1E9D6)));
    pfosten(pen.east ? 0.06 : 0.94);
  }

  void _lehmofen(IsoPen pen, Rng rng) {
    const lehm = Color(0xFFB98A5E), stein = Color(0xFF8D8679);
    pen.box(0.08, 0.1, 0.92, 0.9, 0, 0.34, stein);
    pen.quader(0.08, 0.1, 0.92, 0.9, 0, 0.34, stein, rng, lage: 0.115, stein: 0.22);
    pen.box(0.05, 0.07, 0.95, 0.93, 0.34, 0.39, shade(stein, 0.15));
    pen.cylinder(0.5, 0.36, 0.075, 0.7, 0.98, lehm, top: DingPainter._dunkel);
    pen.cylinder(0.5, 0.48, 0.36, 0.39, 0.5, lehm, rTop: 0.355);
    final m = pen.p(0.5, 0.48, 0.5);
    final r = 0.36 * IsoPen.rx;
    final kuppel = Path()
      ..moveTo(m.dx - r, m.dy)
      ..cubicTo(m.dx - r, m.dy - 21, m.dx - 8, m.dy - 25, m.dx, m.dy - 25)
      ..cubicTo(m.dx + 8, m.dy - 25, m.dx + r, m.dy - 21, m.dx + r, m.dy)
      ..arcToPoint(Offset(m.dx - r, m.dy), radius: Radius.elliptical(r, r / 2))
      ..close();
    pen.c.drawPath(kuppel, Paint()..shader = Gradient.radial(m + const Offset(-6, -16), r * 1.7, [shade(lehm, 0.26), lehm, shade(lehm, -0.45)], const [0, 0.5, 1]));
    pen.c.drawPath(Path()..addPolygon([m + const Offset(4, -22), m + const Offset(7, -15), m + const Offset(5, -10)], false), pen.stroke(withAlpha(shade(lehm, -0.5), 0.5), 0.8));
    // Ofenmaul mit Ruß, davor zwei Fladen auf dem Sims
    pen.onFront(0.8, () {
      final c = pen.c;
      final maul = Path()
        ..moveTo(0.33, 0.39)
        ..lineTo(0.33, 0.52)
        ..quadraticBezierTo(0.5, 0.78, 0.67, 0.52)
        ..lineTo(0.67, 0.39)
        ..close();
      c.drawPath(maul, _strich(shade(lehm, 0.18), 0.06));
      c.drawPath(maul, Paint()..color = const Color(0xFF17100C));
      weicherFleck(c, const Offset(0.5, 0.72), 0.16, 0.08, 0, DingPainter._black, 0.4);
    });
    for (final u in const [0.24, 0.74]) {
      pen.cylinder(u, 0.84, 0.085, 0.39, 0.415, const Color(0xFFD9A860), top: const Color(0xFFE3BC78));
    }
  }

  void _briefkaesten(IsoPen pen) {
    const f = Color(0xFF7F8C8A);
    for (final u in const [0.12, 0.82]) {
      pen.box(u, 0.3, u + 0.06, 0.38, 0, 1.12, shade(f, -0.4));
    }
    pen.box(0.06, 0.2, 0.94, 0.52, 0.44, 1.1, f);
    pen.onFront(0.52, () {
      final c = pen.c;
      for (var r = 0; r < 3; r++) {
        for (var s = 0; s < 3; s++) {
          final u = 0.08 + s * 0.285, z = 0.46 + r * 0.212;
          final g = const [Color(0xFF9CA8A5), Color(0xFFB7A98A), Color(0xFF8FA0AC)][(r * 2 + s) % 3];
          c.drawRect(Rect.fromLTRB(u, z, u + 0.27, z + 0.195), Paint()..shader = Gradient.linear(Offset(0, z + 0.195), Offset(0, z), [shade(g, 0.12), shade(g, -0.18)]));
          c.drawRRect(_rund(u + 0.05, z + 0.125, u + 0.22, z + 0.155, 0.012), Paint()..color = DingPainter._dunkel);
          c.drawCircle(Offset(u + 0.135, z + 0.05), 0.016, Paint()..color = DingPainter._chrom);
        }
      }
      // Aus einem Fach schaut die Zeitung.
      c.drawRect(const Rect.fromLTRB(0.42, 0.79, 0.56, 0.87), Paint()..color = DingPainter._papier);
    });
    pen.box(0.03, 0.16, 0.97, 0.58, 1.1, 1.15, shade(f, -0.2), edge: withAlpha(DingPainter._white, 0.4));
  }

  void _briefkasten(IsoPen pen, Color f) {
    pen.oval(0.5, 0.5, 0, 0.16, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.46, 0.04, 0, 0.6, DingPainter._stahl);
    pen.box(0.2, 0.3, 0.8, 0.66, 0.58, 1.08, f);
    // Gewölbter Deckel
    for (var i = 0; i <= 8; i++) {
      pen.onFront(0.3 + 0.36 * i / 8, () {
        final bogen = Path()
          ..moveTo(0.2, 1.07)
          ..quadraticBezierTo(0.22, 1.2, 0.5, 1.2)
          ..quadraticBezierTo(0.78, 1.2, 0.8, 1.07)
          ..close();
        pen.c.drawPath(bogen, Paint()..color = shade(f, i == 8 ? -0.06 : 0.16));
      });
    }
    pen.onFront(0.66, () {
      final c = pen.c;
      c.drawRRect(_rund(0.28, 0.94, 0.72, 1.0, 0.02), Paint()..color = DingPainter._dunkel);
      c.drawRect(const Rect.fromLTRB(0.26, 1.0, 0.74, 1.03), Paint()..color = shade(f, 0.3));
      c.drawRect(const Rect.fromLTRB(0.3, 0.64, 0.7, 0.88), Paint()..color = shade(f, -0.16));
      // Posthorn als Relief, ohne Schrift
      c.drawCircle(const Offset(0.48, 0.755), 0.055, _strich(shade(f, -0.5), 0.02));
      c.drawLine(const Offset(0.52, 0.79), const Offset(0.62, 0.82), _strich(shade(f, -0.5), 0.024));
      // Roststellen
      for (final (u, z) in const [(0.24, 0.62), (0.75, 0.68), (0.72, 0.6)]) {
        c.drawCircle(Offset(u, z), 0.022, Paint()..color = withAlpha(const Color(0xFF7A3E1E), 0.7));
      }
    });
  }

  /// Schaukasten des Vereins: Aushänge hinter Glas, nur Farbflächen.
  void _schaukasten(IsoPen pen) {
    final holz = shade(pal.wood, 0.08);
    for (final u in const [0.1, 0.83]) {
      pen.box(u, 0.34, u + 0.07, 0.42, 0, 1.3, shade(holz, -0.25));
    }
    pen.box(0.03, 0.28, 0.97, 0.5, 0.5, 1.26, holz);
    pen.onFront(0.5, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.08, 0.55, 0.92, 1.21), Paint()..color = const Color(0xFF3E5A46));
      for (final (l, t, r, b, f) in const [
        (0.13, 0.86, 0.36, 1.16, Color(0xFFF0EAD8)),
        (0.42, 0.92, 0.62, 1.14, Color(0xFFE9C65A)),
        (0.68, 0.8, 0.88, 1.15, Color(0xFFE9E2CF)),
        (0.15, 0.6, 0.38, 0.8, Color(0xFFB9D3C2)),
        (0.44, 0.6, 0.63, 0.86, Color(0xFFF0EAD8)),
        (0.69, 0.6, 0.87, 0.74, Color(0xFFD98A6A)),
      ]) {
        c.drawRect(Rect.fromLTRB(l + 0.012, t - 0.012, r + 0.012, b - 0.012), Paint()..color = withAlpha(DingPainter._black, 0.35));
        c.drawRect(Rect.fromLTRB(l, t, r, b), Paint()..color = f);
        c.drawCircle(Offset((l + r) / 2, b - 0.025), 0.013, Paint()..color = const Color(0xFFB33A2E));
      }
      // Auf zwei Blättern eine Blume und ein Baum als Bild
      c.drawCircle(const Offset(0.245, 1.03), 0.045, Paint()..color = const Color(0xFFD0607A));
      c.drawLine(const Offset(0.245, 0.98), const Offset(0.245, 0.9), _strich(_gruen, 0.014));
      c.drawCircle(const Offset(0.78, 0.99), 0.055, Paint()..color = _gruen);
      c.drawLine(const Offset(0.78, 0.93), const Offset(0.78, 0.85), _strich(const Color(0xFF7A5534), 0.02));
      c.drawPath(Path()..addPolygon(const [Offset(0.1, 1.2), Offset(0.4, 1.2), Offset(0.22, 0.56), Offset(0.1, 0.56)], true), Paint()..color = withAlpha(DingPainter._white, 0.14));
      c.drawLine(const Offset(0.5, 0.55), const Offset(0.5, 1.21), _strich(holz, 0.025));
    });
    pen.box(-0.01, 0.2, 1.01, 0.6, 1.26, 1.32, shade(const Color(0xFF7A3E2A), 0), edge: withAlpha(DingPainter._white, 0.25));
  }

  void _pokalschrank(IsoPen pen, Rng rng) {
    const gold = Color(0xFFD9AE45), silber = Color(0xFFC3CBD0), bronze = Color(0xFFB9784A);
    _regal(pen, 1.5, 3, pal.wood, (c, z, h, i) {
      final n = i == 0 ? 2 : 3;
      for (var k = 0; k < n; k++) {
        final u = 0.08 + 0.84 * (k + 0.5) / n;
        final f = const [gold, silber, gold, bronze, gold][(i * 2 + k) % 5];
        final s = (i == 0 ? 1.25 : 0.9) * (0.92 + rng.nextDouble() * 0.16);
        final g = Paint()..shader = Gradient.linear(Offset(u - 0.08 * s, 0), Offset(u + 0.08 * s, 0), [shade(f, 0.4), f, shade(f, -0.4)], const [0, 0.5, 1]);
        c.drawRect(Rect.fromLTRB(u - 0.055 * s, z, u + 0.055 * s, z + 0.05 * s), Paint()..color = const Color(0xFF2A1C16));
        c.drawRect(Rect.fromLTRB(u - 0.016 * s, z + 0.05 * s, u + 0.016 * s, z + 0.13 * s), g);
        c.drawPath(
          Path()
            ..moveTo(u - 0.07 * s, z + 0.27 * s)
            ..lineTo(u + 0.07 * s, z + 0.27 * s)
            ..quadraticBezierTo(u + 0.06 * s, z + 0.13 * s, u, z + 0.12 * s)
            ..quadraticBezierTo(u - 0.06 * s, z + 0.13 * s, u - 0.07 * s, z + 0.27 * s)
            ..close(),
          g,
        );
        for (final v in const [-1.0, 1.0]) {
          c.drawArc(Rect.fromCenter(center: Offset(u + v * 0.075 * s, z + 0.215 * s), width: 0.05 * s, height: 0.07 * s), 0, math.pi * 2, false, _strich(f, 0.012));
        }
      }
    });
    // Glastüren
    pen.onFront(0.505, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.08, 0.06, 0.92, 1.42), Paint()..color = withAlpha(const Color(0xFFBFD9E0), 0.1));
      c.drawPath(Path()..addPolygon(const [Offset(0.14, 1.38), Offset(0.34, 1.38), Offset(0.2, 0.3), Offset(0.14, 0.3)], true), Paint()..color = withAlpha(DingPainter._white, 0.14));
      c.drawLine(const Offset(0.5, 0.06), const Offset(0.5, 1.42), _strich(shade(pal.wood, 0.1), 0.03));
      for (final u in const [0.46, 0.54]) {
        c.drawCircle(Offset(u, 0.72), 0.018, Paint()..color = DingPainter._brass);
      }
    });
  }

  /// Schreiber mit Trommel: Der Papierstreifen läuft vorn über die Tischkante.
  void _messgeraet(IsoPen pen) {
    const z = 0.45;
    pen.box(0.22, 0.24, 0.78, 0.62, z, z + 0.2, const Color(0xFF5F6F62), edge: withAlpha(DingPainter._white, 0.3));
    pen.onFront(0.62, () {
      final c = pen.c;
      c.drawRRect(_rund(0.28, z + 0.03, 0.56, z + 0.17, 0.02), Paint()..color = DingPainter._papier);
      c.drawCircle(const Offset(0.67, z + 0.12), 0.045, Paint()..color = DingPainter._dunkel);
      c.drawLine(const Offset(0.67, z + 0.12), const Offset(0.695, z + 0.15), _strich(const Color(0xFFE5E0D0), 0.012));
      c.drawCircle(const Offset(0.63, z + 0.045), 0.016, Paint()..color = const Color(0xFFC0392B));
      c.drawCircle(const Offset(0.71, z + 0.045), 0.016, Paint()..color = const Color(0xFF5AA26A));
    });
    pen.cylinder(0.36, 0.42, 0.07, z + 0.2, z + 0.27, DingPainter._stahl);
    // Streifen über die Kante mit Zackenlinie
    final p1 = [pen.p(0.32, 0.64, z + 0.01), pen.p(0.52, 0.64, z + 0.01), pen.p(0.52, 0.89, z + 0.01), pen.p(0.32, 0.89, z + 0.01)];
    pen.poly(p1, pen.fill(DingPainter._papier));
    pen.onFront(0.89, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.32, 0.1, 0.52, z + 0.01), Paint()..color = shade(DingPainter._papier, -0.1));
      final zack = Path()..moveTo(0.42, z);
      for (var i = 1; i <= 14; i++) {
        zack.lineTo(0.42 + (i.isEven ? 1 : -1) * (i > 5 && i < 10 ? 0.075 : 0.02), z - i * 0.025);
      }
      c.drawPath(zack, _strich(const Color(0xFF2F4A8A), 0.012));
    });
  }

  void _pflanzkasten(IsoPen pen) {
    const holz = Color(0xFF8A6238);
    pen.box(0.06, 0.16, 0.94, 0.84, 0, 0.24, holz);
    pen.onFront(0.84, () {
      for (final z in const [0.08, 0.16]) {
        pen.c.drawLine(Offset(0.06, z), Offset(0.94, z), _strich(shade(holz, -0.5), 0.012));
      }
    });
    pen.topRect(0.11, 0.21, 0.89, 0.79, 0.241, pen.fill(const Color(0xFF2E2017)));
  }

  void _staude(IsoPen pen, double u, double v, double z0, double hoch, Color gruen, Rng rng, void Function(Offset o, int i)? frucht) {
    final c = pen.c;
    c.drawLine(pen.p(u, v, z0), pen.p(u, v, z0 + hoch), pen.stroke(const Color(0xFFC2A46A), 1.5));
    for (var i = 0; i < 16; i++) {
      final t = 0.12 + 0.88 * i / 16;
      final o = pen.p(u, v, z0 + hoch * t) + Offset((i.isEven ? 1 : -1) * (2.5 + rng.nextDouble() * 4.2) * (1.15 - t * 0.5), rng.nextDouble() * 2.5);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate((i.isEven ? 0.5 : -0.5) + (rng.nextDouble() - 0.5) * 0.5);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 7.4, height: 3.8), pen.fill(shade(gruen, (rng.nextDouble() - 0.5) * 0.45)));
      c.restore();
    }
    if (frucht != null) {
      for (var i = 0; i < 6; i++) {
        final t = 0.18 + 0.62 * i / 6;
        frucht(pen.p(u, v, z0 + hoch * t) + Offset((i.isEven ? 1 : -1) * (1.5 + rng.nextDouble() * 4), 2 + rng.nextDouble() * 2), i);
      }
    }
  }

  void _tomaten(IsoPen pen, Rng rng) {
    _pflanzkasten(pen);
    for (final (u, v) in const [(0.24, 0.4), (0.52, 0.5), (0.78, 0.44)]) {
      _staude(pen, u, v, 0.24, 0.92 + rng.nextDouble() * 0.12, _gruen, rng, (o, i) {
        final f = i == 5 ? const Color(0xFF9DB04A) : (i == 4 ? const Color(0xFFE08A34) : const Color(0xFFD23B2C));
        pen.c.drawCircle(o, 2.3, pen.fill(shade(f, -0.2)));
        pen.c.drawCircle(o.translate(-0.3, -0.3), 1.9, pen.fill(f));
        pen.c.drawCircle(o.translate(-0.8, -0.9), 0.6, pen.fill(withAlpha(DingPainter._white, 0.7)));
      });
    }
  }

  void _gurken(IsoPen pen, Rng rng) {
    _pflanzkasten(pen);
    // Rankgitter
    final latte = pen.stroke(const Color(0xFFB08A54), 1.3);
    for (var i = 0; i <= 4; i++) {
      pen.c.drawLine(pen.p(0.12 + i * 0.19, 0.4, 0.24), pen.p(0.12 + i * 0.19, 0.4, 1.24), latte);
    }
    for (var i = 1; i <= 4; i++) {
      pen.c.drawLine(pen.p(0.1, 0.4, 0.24 + i * 0.24), pen.p(0.9, 0.4, 0.24 + i * 0.24), latte);
    }
    for (var i = 0; i < 46; i++) {
      final o = pen.p(0.1 + rng.nextDouble() * 0.8, 0.42, 0.26 + math.pow(rng.nextDouble(), 1.3) * 0.98);
      pen.c.drawCircle(o, 2.4 + rng.nextDouble() * 1.4, pen.fill(shade(const Color(0xFF47803C), (rng.nextDouble() - 0.5) * 0.5)));
    }
    for (final (u, z) in const [(0.2, 0.62), (0.38, 0.94), (0.55, 0.58), (0.7, 0.86), (0.84, 0.52)]) {
      final o = pen.p(u, 0.46, z);
      pen.c.drawLine(o, o.translate(0.8, 7), pen.stroke(const Color(0xFF2C5A2A), 4));
      pen.c.drawLine(o.translate(-0.6, 0.5), o.translate(0.2, 6), pen.stroke(const Color(0xFF7DAA55), 1.2));
    }
    for (final (u, z) in const [(0.3, 0.74), (0.62, 1.1), (0.8, 1.0)]) {
      pen.c.drawCircle(pen.p(u, 0.46, z), 1.7, pen.fill(const Color(0xFFF2CF4A)));
    }
  }

  /// Brennnesseln, mannshoch: gerade Stängel, gegenständige gezackte Blätter, oben helle Kätzchen.
  void _nesseln(IsoPen pen, Rng rng) {
    final stauden = [for (var i = 0; i < 9; i++) (0.12 + (i % 3) * 0.34 + rng.nextDouble() * 0.12, 0.14 + (i ~/ 3) * 0.32 + rng.nextDouble() * 0.12)]
      ..sort((a, b) => (a.$1 + a.$2).compareTo(b.$1 + b.$2));
    for (final (u, v) in stauden) {
      final hoch = 0.72 + rng.nextDouble() * 0.33, f = shade(const Color(0xFF3F6B34), (rng.nextDouble() - 0.5) * 0.22);
      final fuss = pen.p(u, v, 0), kopf = pen.p(u, v, hoch).translate((rng.nextDouble() - 0.5) * 4, 0);
      pen.c.drawLine(fuss, kopf, pen.stroke(shade(f, -0.35), 1.4));
      const paare = 5;
      for (var i = 0; i < paare; i++) {
        final t = 0.24 + i / paare * 0.74, o = Offset.lerp(fuss, kopf, t)!, l = 7.6 * (1.12 - t * 0.62), s = i.isEven ? 1.0 : 0.72;
        for (final r in const [-1.0, 1.0]) {
          final spitze = o + Offset(r * l * s, l * 0.36 - (i.isOdd ? 1.6 : 0)), m = Offset.lerp(o, spitze, 0.4)!;
          final blatt = Path()
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(m.dx, m.dy - l * 0.36, spitze.dx, spitze.dy)
            ..quadraticBezierTo(m.dx, m.dy + l * 0.32, o.dx, o.dy)
            ..close();
          pen.c.drawPath(blatt, pen.fill(shade(f, (r < 0 ? 0.16 : -0.08) + t * 0.12)));
          pen.c.drawLine(o, spitze, pen.stroke(withAlpha(shade(f, 0.4), 0.6), 0.5));
        }
      }
      for (var i = 0; i < 4; i++) {
        pen.c.drawCircle(kopf + Offset((i - 1.5) * 1.5, (i % 2) * 1.6 - 0.6), 1.2, pen.fill(const Color(0xFFA9B873)));
      }
    }
  }

  /// Ein Flieder mit schweren Dolden, die ein wenig nach außen hängen.
  void _flieder(IsoPen pen, Rng rng) {
    for (final (u, v) in const [(0.44, 0.5), (0.54, 0.56), (0.5, 0.44)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(0.5 + (u - 0.5) * 3.4, v, 0.8), pen.stroke(const Color(0xFF5A4634), 2));
    }
    const laub = Color(0xFF47743C);
    final ballen = [(0.5, 0.5, 0.86, 0.38), (0.24, 0.46, 1.04, 0.29), (0.76, 0.5, 1.08, 0.3), (0.46, 0.66, 1.02, 0.29), (0.56, 0.44, 1.36, 0.29)];
    for (final (u, v, z, r) in ballen) {
      pen.laub(u, v, z, r, shade(laub, (rng.nextDouble() - 0.5) * 0.14), rng);
    }
    for (var i = 0; i < 15; i++) {
      final a = i * 2.4, r = 0.4 * math.sqrt((i + 1) / 15), o = pen.p(0.5 + math.cos(a) * r, 0.56 + math.sin(a) * r * 0.5, 1.14 - math.sin(a) * 0.32 + rng.nextDouble() * 0.12);
      final f = Color.lerp(const Color(0xFF8E6BB8), const Color(0xFFC9A6DE), rng.nextDouble())!, neig = math.cos(a) * 1.8;
      for (var k = 0; k < 13; k++) {
        final t = k / 12, b = (1 - t) * 2.7;
        pen.c.drawCircle(o + Offset(neig * t + (rng.nextDouble() - 0.5) * 2 * b, 3.4 - t * 8.2), 1.25, pen.fill(shade(f, (rng.nextDouble() - 0.4) * 0.4)));
      }
    }
  }

  /// Ein Obstbaum in voller Blüte.
  void _bluetenbaum(IsoPen pen, Rng rng, {required bool weiss}) {
    const rinde = Color(0xFF54402F);
    final fuss = pen.p(0.5, 0.5, 0), kopf = pen.p(0.5, 0.5, 1.15), c = pen.c;
    c.drawPath(
      Path()..addPolygon([fuss.translate(-4.6, 1.4), fuss.translate(4.6, 1.2), kopf.translate(2, 0), kopf.translate(-2, 0)], true),
      Paint()..shader = Gradient.linear(fuss.translate(-4, 0), fuss.translate(4, 0), [shade(rinde, 0.24), rinde, shade(rinde, -0.45)], const [0, 0.42, 1]),
    );
    for (final s in const [-1.0, 1.0]) {
      c.drawLine(kopf.translate(0, 8), kopf.translate(s * 10, -8), pen.stroke(shade(rinde, s < 0 ? 0.05 : -0.3), 2));
    }
    final bluete = weiss ? const Color(0xFFF3EDE4) : const Color(0xFFEFC4D0);
    for (final (u, v, z, r) in const [(0.5, 0.5, 1.14, 0.4), (0.26, 0.46, 1.32, 0.32), (0.74, 0.44, 1.36, 0.32), (0.46, 0.68, 1.28, 0.33), (0.6, 0.56, 1.6, 0.31), (0.42, 0.42, 1.72, 0.27), (0.52, 0.5, 1.9, 0.21)]) {
      pen.laub(u, v, z, r, mix(shade(bluete, -0.12), const Color(0xFF7FA05A), 0.1 + rng.nextDouble() * 0.12), rng);
      final m = pen.p(u, v, z);
      for (var i = 0; i < 26; i++) {
        final a = rng.nextDouble() * 2 * math.pi, k = math.sqrt(rng.nextDouble());
        final o = m + Offset(math.cos(a) * k * r * 27, math.sin(a) * k * r * 24);
        c.drawCircle(o, 1.5, pen.fill(shade(bluete, (rng.nextDouble() - 0.35) * 0.18)));
        if (i.isEven) c.drawCircle(o, 0.5, pen.fill(weiss ? const Color(0xFFD9B34A) : const Color(0xFFB8516E)));
      }
    }
    // Was schon heruntergeweht ist.
    for (var i = 0; i < 14; i++) {
      c.drawCircle(pen.p(rng.nextDouble() * 1.4 - 0.2, rng.nextDouble() * 1.4 - 0.2, 0), 1, pen.fill(withAlpha(bluete, 0.8)));
    }
  }

  /// Eine Handpumpe mit Schwengel und einem Zinkeimer darunter.
  void _gartenpumpe(IsoPen pen) {
    const eisen = Color(0xFF2F5747);
    pen.box(0.2, 0.2, 0.8, 0.8, 0, 0.07, const Color(0xFF8E8A80));
    pen.cylinder(0.5, 0.42, 0.1, 0.07, 0.8, eisen, rTop: 0.085);
    pen.cylinder(0.5, 0.42, 0.13, 0.8, 0.9, shade(eisen, 0.12), rTop: 0.1);
    pen.cylinder(0.5, 0.42, 0.04, 0.9, 1.04, shade(eisen, -0.15));
    final gelenk = pen.p(0.5, 0.42, 1.0);
    pen.c.drawLine(gelenk.translate(-3, -2), pen.p(1.02, 0.3, 0.5), pen.stroke(shade(eisen, -0.3), 3.2));
    pen.c.drawLine(gelenk.translate(-3, -2.6), pen.p(1.02, 0.3, 0.52), pen.stroke(shade(eisen, 0.35), 1));
    final aus = pen.p(0.5, 0.52, 0.66);
    pen.c.drawPath(Path()..moveTo(aus.dx, aus.dy)..quadraticBezierTo(aus.dx - 9, aus.dy + 1, aus.dx - 9, aus.dy + 8), pen.stroke(shade(eisen, 0.08), 4.4));
    pen.cylinder(0.24, 0.74, 0.13, 0.07, 0.32, _blech, rTop: 0.17, top: const Color(0xFF3D5C68));
  }

  /// Ein kleiner Gartenteich mit Steinrand und Seerosen, etwas größer als seine Kachel.
  void _gartenteich(IsoPen pen, Rng rng) {
    final m = pen.p(0.5, 0.5, 0), c = pen.c;
    Rect oval(double r) => Rect.fromCenter(center: m, width: r * 74, height: r * 37);
    c.drawOval(oval(1.36), pen.fill(const Color(0xFF4A5A34)));
    c.drawOval(oval(1.2), Paint()..shader = Gradient.radial(m.translate(-10, -6), 48, const [Color(0xFF6FA3A8), Color(0xFF3B6C74), Color(0xFF234650)], const [0, 0.5, 1]));
    for (var i = 0; i < 3; i++) {
      c.drawArc(oval(0.5 + i * 0.22).translate(-3, 1), 3.5, 1.5, false, pen.stroke(const Color(0x55FFFFFF), 0.9));
    }
    for (var i = 0; i < 20; i++) {
      final a = i / 20 * 2 * math.pi, o = m + Offset(math.cos(a) * 47, math.sin(a) * 23.5), b = 7.5 + rng.nextDouble() * 3;
      final f = shade(const Color(0xFF9A968B), (rng.nextDouble() - 0.5) * 0.3);
      c.drawOval(Rect.fromCenter(center: o.translate(0.6, 1.4), width: b, height: b * 0.62), pen.fill(shade(f, -0.45)));
      c.drawOval(Rect.fromCenter(center: o, width: b, height: b * 0.62), pen.fill(f));
      c.drawOval(Rect.fromCenter(center: o.translate(-1, -0.8), width: b * 0.5, height: b * 0.26), pen.fill(shade(f, 0.22)));
    }
    for (final (dx, dy, g) in const [(16.0, 5.0, 1.0), (22.0, -3.0, 0.8), (-20.0, 6.0, 0.9)]) {
      c.drawOval(Rect.fromCenter(center: m.translate(dx, dy), width: 11 * g, height: 5.6 * g), pen.fill(const Color(0xFF5E8E48)));
      c.drawLine(m.translate(dx, dy), m.translate(dx + 5 * g, dy + 1), pen.stroke(const Color(0xFF2F5C5F), 1));
    }
    final b = m.translate(17, 2.5);
    for (var i = 0; i < 6; i++) {
      c.drawOval(Rect.fromCenter(center: b + Offset(math.cos(i * 1.05) * 2.2, math.sin(i * 1.05) * 1.2), width: 3, height: 2), pen.fill(const Color(0xFFF2D6DF)));
    }
    c.drawCircle(b, 1, pen.fill(const Color(0xFFE9B52F)));
  }

  /// Ein Holzschild an einem Pfahl.
  void _schildchen(IsoPen pen) {
    pen.box(0.47, 0.5, 0.53, 0.56, 0, 0.62, pal.darkWood);
    pen.box(0.2, 0.52, 0.8, 0.57, 0.34, 0.68, const Color(0xFFD9C79A), edge: const Color(0x88604020));
    pen.onFront(0.571, () {
      for (final (u, z) in const [(0.68, 0.58), (0.6, 0.5), (0.64, 0.42)]) {
        pen.c.drawLine(Offset(0.28, z), Offset(u, z), _strich(const Color(0xFF4A3424), 0.022));
      }
    });
  }

  void _paprika(IsoPen pen, Rng rng) {
    for (final (u, v, f) in const [(0.3, 0.3, Color(0xFFD23B2C)), (0.72, 0.36, Color(0xFFE9B52F)), (0.48, 0.74, Color(0xFFD9702A))]) {
      pen.part(u, v, () {
        pen.cylinder(u, v, 0.11, 0, 0.2, _terrakotta, rTop: 0.15, top: const Color(0xFF2E2017));
        pen.oval(u, v, 0.2, 0.155, pen.stroke(shade(_terrakotta, 0.2), 1.4));
        pen.laub(u, v, 0.42, 0.19, _gruen, rng);
        for (var i = 0; i < 4; i++) {
          final o = pen.p(u, v, 0.4) + Offset(-6.0 + i * 3.8, (i.isEven ? -3 : 2) + rng.nextDouble() * 2);
          pen.c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 3.4, height: 5), const Radius.circular(1.6)), pen.fill(f));
          pen.c.drawCircle(o.translate(-0.7, -1), 0.6, pen.fill(withAlpha(DingPainter._white, 0.6)));
        }
      });
    }
    pen.flush();
  }

  /// Klappstuhl: gekreuzte Beine, Sitz und Lehne aus Latten.
  void _klappstuhl(IsoPen pen, {required bool rueck}) {
    double w(double v) => rueck ? 1 - v : v;
    const holz = Color(0xFFB98A52);
    final rohr = pen.stroke(const Color(0xFF5A6066), 2);
    void seitenteil(double u) {
      pen.c.drawLine(pen.p(u, w(0.74), 0), pen.p(u, w(0.24), 0.84), rohr);
      pen.c.drawLine(pen.p(u, w(0.22), 0), pen.p(u, w(0.72), 0.36), rohr);
    }

    void lehne() {
      for (var i = 0; i < 3; i++) {
        final z = 0.52 + i * 0.11, v = 0.24 + (0.84 - z) * 0.6;
        pen.box(0.2, w(v) - 0.015, 0.8, w(v) + 0.015, z, z + 0.08, holz, edge: withAlpha(shade(holz, 0.5), 0.6));
      }
    }

    void sitz() {
      for (var i = 0; i < 4; i++) {
        final v = w(0.3 + i * 0.125);
        pen.box(0.2, v - 0.05, 0.8, v + 0.05, 0.36, 0.4, holz, edge: withAlpha(shade(holz, 0.5), 0.5));
      }
    }

    final fern = pen.east ? 0.8 : 0.2, nah = pen.east ? 0.2 : 0.8;
    seitenteil(fern);
    if (rueck) {
      sitz();
      seitenteil(nah);
      lehne();
    } else {
      lehne();
      sitz();
      seitenteil(nah);
    }
  }

  void _korbsessel(IsoPen pen, {required bool rueck}) {
    const korb = Color(0xFFC49A5E);
    final m = pen.p(0.5, 0.5, 0);
    pen.oval(0.5, 0.5, 0, 0.38, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.28, 0, 0.3, korb, rTop: 0.33);
    _flechtwerk(pen, 0.5, 0.5, 0.3, 0.02, 0.28, korb);
    void kissen() {
      pen.oval(0.5, 0.52, 0.32, 0.29, pen.fill(const Color(0xFF8C3F3A)));
      pen.oval(0.5, 0.51, 0.36, 0.27, pen.fill(const Color(0xFFB2554A)));
    }

    // Die Lehne läuft als Halbrund um den Sitz; offen ist sie nach vorn.
    void lehne() {
      // Winkel der Lehnenmitte im Bild (0 = rechts, 0.5 = unten), in Pi.
      final mitte = pen.east ? (rueck ? 0.25 : -0.75) : (rueck ? 0.75 : -0.25);
      final innen = <Offset>[], oben = <Offset>[];
      for (var i = 0; i <= 18; i++) {
        final a = (mitte + (i / 18 - 0.5) * 1.05) * math.pi;
        final r = 0.34 * IsoPen.rx;
        final o = m + Offset(math.cos(a) * r, math.sin(a) * r / 2);
        final hoch = 0.5 + 0.3 * math.sin(math.pi * i / 18);
        innen.add(o.translate(0, -0.3 * Iso.unitZ));
        oben.add(o.translate(0, -hoch * Iso.unitZ - 2));
      }
      final flaeche = Path()..addPolygon([...innen, ...oben.reversed], true);
      pen.c.drawPath(flaeche, Paint()..shader = Gradient.linear(m.translate(-15, 0), m.translate(15, 0), [shade(korb, 0.14), shade(korb, -0.3)]));
      final faden = pen.stroke(withAlpha(shade(korb, -0.5), 0.55), 0.8);
      for (var i = 1; i < 18; i++) {
        pen.c.drawLine(innen[i], oben[i], faden);
      }
      for (final t in const [0.3, 0.6]) {
        pen.c.drawPath(Path()..addPolygon([for (var i = 0; i <= 18; i++) Offset.lerp(innen[i], oben[i], t)!], false), faden);
      }
      pen.c.drawPath(Path()..addPolygon(oben, false), pen.stroke(shade(korb, 0.22), 3));
    }

    if (rueck) {
      kissen();
      lehne();
    } else {
      lehne();
      kissen();
    }
  }

  void _flechtwerk(IsoPen pen, double u, double v, double r, double z0, double z1, Color f) {
    final p = pen.stroke(withAlpha(shade(f, -0.55), 0.5), 0.8);
    for (var i = 1; i < 5; i++) {
      final m = pen.p(u, v, z0 + (z1 - z0) * i / 5);
      pen.c.drawArc(Rect.fromCenter(center: m, width: r * 2 * IsoPen.rx, height: r * 2 * IsoPen.ry), 0.05, math.pi - 0.1, false, p);
    }
    for (var i = 1; i < 10; i++) {
      final a = math.pi * i / 10;
      final d = Offset(math.cos(a) * r * IsoPen.rx, math.sin(a) * r * IsoPen.ry);
      pen.c.drawLine(pen.p(u, v, z0) + d, pen.p(u, v, z1) + d, p);
    }
  }

  /// Leerer Ehrenplatz im Gewächshaus: runder Sockel mit Untersetzer.
  void _leerplatz(IsoPen pen) {
    final holz = shade(pal.wood, 0.12);
    pen.oval(0.5, 0.5, 0, 0.42, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.38, 0, 0.12, holz);
    pen.cylinder(0.5, 0.5, 0.3, 0.12, 0.22, shade(holz, 0.08));
    pen.oval(0.5, 0.5, 0.222, 0.22, pen.fill(shade(_terrakotta, -0.1)));
    pen.oval(0.5, 0.5, 0.226, 0.18, pen.fill(shade(_terrakotta, -0.42)));
    pen.oval(0.5, 0.5, 0.226, 0.22, pen.stroke(shade(_terrakotta, 0.25), 1.3));
    for (final (u, v) in const [(0.42, 0.46), (0.56, 0.54), (0.5, 0.42), (0.6, 0.45)]) {
      pen.oval(u, v, 0.23, 0.02, pen.fill(const Color(0xFF3A281A)));
    }
  }

  void _pflanztisch(IsoPen pen, Rng rng) {
    const holz = Color(0xFF9C7446);
    _beine(pen, 0.08, 0.14, 0.86, 0.8, 0.46, shade(holz, -0.3), 0.06);
    pen.box(0.1, 0.18, 0.9, 0.82, 0.14, 0.18, shade(holz, -0.12));
    for (final (u, v) in const [(0.26, 0.4), (0.44, 0.6), (0.7, 0.44)]) {
      pen.cylinder(u, v, 0.075, 0.18, 0.3, _terrakotta, rTop: 0.1, top: shade(_terrakotta, -0.55));
    }
    pen.box(0.04, 0.1, 0.96, 0.9, 0.46, 0.51, holz, edge: withAlpha(shade(holz, 0.5), 0.6));
    pen.box(0.04, 0.1, 0.96, 0.14, 0.51, 0.7, shade(holz, 0.05));
    // Anzuchtschale mit Keimlingen
    pen.box(0.1, 0.3, 0.52, 0.72, 0.51, 0.57, DingPainter._dunkel, top: const Color(0xFF38281B));
    for (var i = 0; i < 12; i++) {
      final o = pen.p(0.16 + (i % 4) * 0.1, 0.38 + (i ~/ 4) * 0.13, 0.57);
      pen.c.drawLine(o, o.translate(0, -3), pen.stroke(const Color(0xFF6FA04E), 1));
      pen.c.drawOval(Rect.fromCenter(center: o.translate(-1.2, -3.4), width: 2.6, height: 1.5), pen.fill(const Color(0xFF86B85E)));
      pen.c.drawOval(Rect.fromCenter(center: o.translate(1.2, -3.6), width: 2.6, height: 1.5), pen.fill(const Color(0xFF6FA04E)));
    }
    pen.cylinder(0.7, 0.34, 0.07, 0.51, 0.64, _terrakotta, rTop: 0.095, top: const Color(0xFF2E2017));
    pen.laub(0.7, 0.34, 0.76, 0.12, _gruen, rng);
    // Gießkanne
    const kanne = Color(0xFF6E9AA0);
    pen.cylinder(0.76, 0.68, 0.09, 0.51, 0.67, kanne, rTop: 0.08, top: shade(kanne, -0.5));
    final o = pen.p(0.76, 0.68, 0.56);
    pen.c.drawLine(o.translate(-3, 0), o.translate(-11, -7), pen.stroke(kanne, 1.8));
    pen.c.drawArc(Rect.fromCenter(center: pen.p(0.76, 0.68, 0.68), width: 9, height: 9), math.pi, math.pi, false, pen.stroke(shade(kanne, 0.2), 1.4));
  }

  void _geraetestaender(IsoPen pen) {
    final holz = shade(pal.wood, 0.04);
    pen.box(0.06, 0.2, 0.94, 0.56, 0, 0.1, holz);
    final stiel = pen.stroke(const Color(0xFFC29A5E), 2.2);
    for (final (u, art) in const [(0.2, 0), (0.4, 1), (0.6, 2), (0.8, 0)]) {
      pen.c.drawLine(pen.p(u, 0.38, 0.1), pen.p(u, 0.3, 1.2), stiel);
      final k = pen.p(u, 0.3, 1.22);
      switch (art) {
        case 0:
          // Rechen
          final e = pen.stroke(const Color(0xFF6E767C), 1.6);
          pen.c.drawLine(pen.p(u - 0.12, 0.3, 1.22), pen.p(u + 0.12, 0.3, 1.22), e);
          for (var i = 0; i < 6; i++) {
            pen.c.drawLine(pen.p(u - 0.12 + i * 0.048, 0.3, 1.22), pen.p(u - 0.12 + i * 0.048, 0.3, 1.31), pen.stroke(const Color(0xFF6E767C), 1));
          }
        case 1:
          // Besen
          pen.poly([k.translate(-2, 0), k.translate(2.4, 0), k.translate(5, -9), k.translate(-5, -8)], pen.fill(const Color(0xFFC9A24E)));
          pen.c.drawLine(k.translate(-2.6, -2), k.translate(3, -2), pen.stroke(const Color(0xFFA53A2E), 1.2));
        default:
          // Laubfächer
          for (var i = -3; i <= 3; i++) {
            pen.c.drawLine(k, k.translate(i * 2.0, -9), pen.stroke(const Color(0xFF7FA26A), 1));
          }
      }
    }
    pen.box(0.04, 0.26, 0.96, 0.34, 0.7, 0.78, shade(holz, 0.12));
    pen.box(0.04, 0.28, 0.1, 0.36, 0, 0.8, holz);
    pen.box(0.9, 0.28, 0.96, 0.36, 0, 0.8, holz);
  }

  /// Mast mit drei bunten Lampions am Querholz.
  void _lampionmast(IsoPen pen, int nr) {
    const holz = Color(0xFF7A5534);
    const bunt = [Color(0xFFF0704A), Color(0xFFF5C04A), Color(0xFF6FC0A0), Color(0xFFE37AA0), Color(0xFF6FA8E0)];
    pen.oval(0.5, 0.5, 0, 0.16, pen.fill(const Color(0x55000000)));
    pen.cylinder(0.5, 0.5, 0.045, 0, 2.02, holz);
    pen.c.drawLine(pen.p(0.12, 0.5, 1.94), pen.p(0.88, 0.5, 1.94), pen.stroke(shade(holz, 0.12), 2.4));
    pen.c.drawLine(pen.p(0.3, 0.5, 1.94), pen.p(0.5, 0.5, 1.72), pen.stroke(holz, 1.4));
    pen.c.drawLine(pen.p(0.7, 0.5, 1.94), pen.p(0.5, 0.5, 1.72), pen.stroke(holz, 1.4));
    for (final (i, u, tief) in const [(0, 0.14, 0.2), (1, 0.86, 0.2), (2, 0.5, 0.3)]) {
      final f = bunt[(nr + i * 2) % bunt.length];
      final h = pen.p(u, 0.5, 1.94), o = pen.p(u, 0.5, 1.94 - tief);
      pen.c.drawLine(h, o, pen.stroke(DingPainter._dunkel, 0.7));
      final kugel = Rect.fromCenter(center: o.translate(0, 2), width: 11, height: 12.4);
      weicherFleck(pen.c, o.translate(0, 2), 13, 13, 0, f, 0.35);
      pen.c.drawOval(kugel, Paint()..shader = Gradient.radial(o.translate(0, 2), 7, [mix(f, DingPainter._white, 0.72), f, shade(f, -0.22)], const [0, 0.6, 1]));
      final rippe = pen.stroke(withAlpha(shade(f, -0.4), 0.45), 0.6);
      for (final d in const [-3.2, 0.0, 3.2]) {
        pen.c.drawLine(o.translate(-5 + d.abs() * 0.3, 2 + d), o.translate(5 - d.abs() * 0.3, 2 + d), rippe);
      }
      pen.c.drawRect(Rect.fromCenter(center: o.translate(0, -3.8), width: 5, height: 1.5), pen.fill(DingPainter._dunkel));
      pen.c.drawRect(Rect.fromCenter(center: o.translate(0, 7.9), width: 5, height: 1.5), pen.fill(DingPainter._dunkel));
    }
  }

  /// Tisch mit karierter Decke; darauf Kuchen oder Salatschüsseln.
  void _kuchentisch(IsoPen pen, {required bool salat}) {
    final tuch = salat ? const Color(0xFF5E8F6A) : const Color(0xFFB8453C);
    const hell = Color(0xFFF1EADA);
    const z = 0.56;
    pen.box(0.03, 0.12, 0.97, 0.88, 0.16, z, hell, edge: withAlpha(DingPainter._white, 0.5));
    _beine(pen, 0.08, 0.18, 0.88, 0.78, 0.16, pal.darkWood);
    for (var i = 0; i < 5; i++) {
      final u = 0.03 + 0.94 * (i + 0.25) / 5;
      pen.topRect(u, 0.12, u + 0.094, 0.88, z + 0.001, pen.fill(withAlpha(tuch, 0.7)));
      pen.frontRect(u, u + 0.094, 0.16, z, 0.881, pen.fill(withAlpha(shade(tuch, -0.1), 0.7)));
    }
    for (var i = 0; i < 4; i++) {
      final v = 0.12 + 0.76 * (i + 0.25) / 4;
      pen.topRect(0.03, v, 0.97, v + 0.095, z + 0.002, pen.fill(withAlpha(tuch, 0.55)));
    }
    pen.onFront(0.882, () {
      for (final zz in const [0.24, 0.42]) {
        pen.c.drawRect(Rect.fromLTRB(0.03, zz, 0.97, zz + 0.07), Paint()..color = withAlpha(shade(tuch, -0.1), 0.55));
      }
    });
    void schuessel(double u, double v, double r, Color inhalt, List<Color> tupfen) {
      pen.cylinder(u, v, r * 0.55, z, z + 0.1, const Color(0xFFE6E2D6), rTop: r, top: inhalt);
      for (var i = 0; i < 9; i++) {
        final a = i * 2.4, d = r * 0.72 * math.sqrt((i + 0.5) / 9);
        pen.oval(u + math.cos(a) * d, v + math.sin(a) * d, z + 0.115, r * 0.2, pen.fill(tupfen[i % tupfen.length]));
      }
    }

    if (salat) {
      schuessel(0.28, 0.4, 0.17, const Color(0xFF5E8F3E), const [Color(0xFF8CBF58), Color(0xFFD23B2C), Color(0xFF6FA04E), Color(0xFFEDE6C8)]);
      schuessel(0.7, 0.42, 0.15, const Color(0xFFE2C468), const [Color(0xFFF0DA8E), Color(0xFFD9B04A), Color(0xFF7DAA55)]);
      schuessel(0.5, 0.7, 0.12, const Color(0xFFC05A3E), const [Color(0xFFE08A5A), Color(0xFFF1EADA)]);
    } else {
      // Ganzer Kastenkuchen, angeschnitten, und ein Stapel Teller
      pen.oval(0.38, 0.46, z + 0.003, 0.26, pen.fill(const Color(0xFFE6E2D6)));
      pen.box(0.2, 0.34, 0.56, 0.56, z + 0.01, z + 0.14, const Color(0xFFA8743A), top: const Color(0xFFC79048));
      for (final u in const [0.27, 0.36, 0.45, 0.53]) {
        pen.oval(u, 0.45, z + 0.142, 0.02, pen.fill(const Color(0xFF6FA04E)));
      }
      for (var i = 0; i < 4; i++) {
        pen.cylinder(0.76, 0.4, 0.1, z + i * 0.018, z + 0.014 + i * 0.018, const Color(0xFFF1EEE6));
      }
      pen.cylinder(0.72, 0.7, 0.06, z, z + 0.12, const Color(0xFF6E9AA0), rTop: 0.055, top: const Color(0xFFC79048));
    }
  }

  void _regentonne(IsoPen pen) {
    const f = Color(0xFF3F6B4A);
    pen.oval(0.5, 0.5, 0, 0.36, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.28, 0, 0.36, f, rTop: 0.34);
    pen.cylinder(0.5, 0.5, 0.34, 0.36, 0.72, f, rTop: 0.31, top: shade(f, -0.3));
    for (final (z, r) in const [(0.2, 0.315), (0.52, 0.33)]) {
      final m = pen.p(0.5, 0.5, z);
      pen.c.drawArc(Rect.fromCenter(center: m, width: r * 2 * IsoPen.rx, height: r * 2 * IsoPen.ry), 0, math.pi, false, pen.stroke(shade(f, -0.35), 1.6));
    }
    pen.oval(0.5, 0.5, 0.7, 0.27, pen.fill(const Color(0xFF2E4C5E)));
    pen.oval(0.46, 0.46, 0.7, 0.12, pen.stroke(withAlpha(const Color(0xFFBFE0EC), 0.6), 0.9));
    pen.oval(0.5, 0.5, 0.72, 0.31, pen.stroke(shade(f, 0.3), 2));
    pen.oval(0.58, 0.58, 0.705, 0.05, pen.fill(const Color(0xFF8FA64A)));
    final o = pen.p(0.5, 0.82, 0.18);
    pen.c.drawRect(Rect.fromCenter(center: o, width: 3.4, height: 2.4), pen.fill(DingPainter._brass));
  }

  /// Duschkabine: gekachelte Rückwand, Brause und halb offener Vorhang.
  void _dusche(IsoPen pen) {
    const h = 1.62;
    pen.box(0.04, 0.04, 0.96, 0.96, 0, 0.1, const Color(0xFFDDE0DC), top: const Color(0xFFEFF1EE));
    pen.oval(0.5, 0.56, 0.101, 0.05, pen.fill(DingPainter._stahl));
    pen.box(0.04, 0.04, 0.96, 0.1, 0.1, h, const Color(0xFFBFD6D8));
    pen.onFront(0.1, () {
      final c = pen.c;
      final fuge = _strich(withAlpha(DingPainter._white, 0.7), 0.012);
      for (var i = 0; i < 9; i++) {
        c.drawLine(Offset(0.04, 0.2 + i * 0.16), Offset(0.96, 0.2 + i * 0.16), fuge);
      }
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset(0.12 + i * 0.16, 0.1), Offset(0.12 + i * 0.16, h), fuge);
      }
      c.drawLine(const Offset(0.5, 0.62), const Offset(0.5, 1.42), _strich(DingPainter._chrom, 0.028));
      c.drawCircle(const Offset(0.5, 0.66), 0.045, Paint()..color = DingPainter._chrom);
    });
    pen.c.drawLine(pen.p(0.5, 0.1, 1.42), pen.p(0.5, 0.34, 1.4), pen.stroke(DingPainter._chrom, 1.8));
    pen.cylinder(0.5, 0.36, 0.05, 1.33, 1.39, DingPainter._chrom, rTop: 0.02);
    // Vorhangstange und Vorhang links
    pen.c.drawLine(pen.p(0.04, 0.94, h - 0.04), pen.p(0.96, 0.94, h - 0.04), pen.stroke(DingPainter._chrom, 1.6));
    pen.c.drawLine(pen.p(pen.sideU(0.04, 0.96), 0.08, h - 0.04), pen.p(pen.sideU(0.04, 0.96), 0.94, h - 0.04), pen.stroke(DingPainter._chrom, 1.6));
    pen.onFront(0.94, () {
      const stoff = Color(0xFFE8B8A8);
      for (var i = 0; i < 5; i++) {
        pen.c.drawRect(Rect.fromLTRB(0.05 + i * 0.075, 0.14, 0.13 + i * 0.075, h - 0.05), Paint()..color = withAlpha(shade(stoff, i.isEven ? 0.08 : -0.16), 0.94));
      }
      for (var i = 0; i < 12; i++) {
        pen.c.drawCircle(Offset(0.09 + (i % 3) * 0.13 + ((i ~/ 3).isOdd ? 0.05 : 0), 0.3 + (i ~/ 3) * 0.32), 0.026, Paint()..color = const Color(0xFFB8566A));
      }
    });
  }
}
