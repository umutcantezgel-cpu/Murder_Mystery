part of 'portrait.dart';

/// Hals, Schultern und Kleidung der Büste, im Schnitt aus [Gewand].
extension _PortraetKleidung on PortraitPainter {
  /// Stoff: sehr dunkle Farben anheben, grelle leicht dämpfen (Atelierlicht).
  Color _stoff(Color f) {
    final l = luminance(f);
    if (l < 0.2) return mix(f, const Color(0xFF6C6C84), (0.2 - l) * 0.95);
    return mix(f, const Color(0xFF8A7A66), 0.08);
  }

  Paint _tuch(Color f, Rect r) => Paint()
    ..shader = ui.Gradient.linear(Offset(r.left, r.top + 2), Offset(r.right, r.bottom - 12), [
      shade(f, 0.17),
      shade(f, 0.04),
      shade(f, -0.2),
      shade(f, -0.46),
    ], const [0, 0.34, 0.68, 1]);

  void _stueck(Canvas c, Path p, Color f, {double kante = 0.8}) {
    c.drawPath(p, _stift(shade(f, -0.66).withValues(alpha: _fein ? 0.6 : 0.75), _fein ? kante * 0.5 : kante));
    c.drawPath(p, _tuch(f, p.getBounds()));
    if (_fein) _gewebe(c, p);
  }

  void _kleidung(Canvas c, FigurAussehen a, _Masse m) {
    final g = a.gewand;
    final f = _stoff(g.farbe), u = _stoff(g.unter);
    final y = m.schulterY;
    // Kapuze und Kopfhörer liegen hinter dem Hals.
    if (g.schnitt == Schnitt.kapuzenpulli || g.unterteil == Unterteil.kapuze) {
      final kf = g.schnitt == Schnitt.kapuzenpulli ? f : u;
      final kapuze = Path()
        ..moveTo(50 - m.hals - 12, y + 3)
        ..cubicTo(50 - m.hals - 13, y - 12, 50 - m.hals - 4, y - 17, 50, y - 16.5)
        ..cubicTo(50 + m.hals + 4, y - 17, 50 + m.hals + 13, y - 12, 50 + m.hals + 12, y + 3)
        ..close();
      _stueck(c, kapuze, shade(kf, -0.2));
      _fleck(c, Offset(50, y - 6), m.hals + 8, 9, PortraitPainter._schwarz, 0.5);
    }
    final bauschig = g.gesteppt ? 3.0 : g.schnitt == Schnitt.kapuzenpulli || g.strick ? 1.4 : g.schnitt == Schnitt.mantel ? 1.6 : 0.0;
    final rumpf = m.rumpf(weit: bauschig, hoch: bauschig * 0.5);
    switch (g.schnitt) {
      case Schnitt.kleid:
        _kleid(c, a, m, f, rumpf);
      case Schnitt.pulli:
        _hals(c, a, m);
        _pulli(c, a, m, f, u, rumpf);
      case Schnitt.kapuzenpulli:
        _hals(c, a, m);
        _kapuzenpulli(c, a, m, f, u, rumpf);
      case Schnitt.hemd:
        _hals(c, a, m);
        _rundhals(c, m, u, m.rumpf(), 5.0);
        _hemd(c, a, m, f, rumpf);
      case Schnitt.weste:
        _hals(c, a, m);
        _darunter(c, a, m, u, m.rumpf());
        _weste(c, a, m, f);
      case Schnitt.schuerze || Schnitt.latzhose:
        _hals(c, a, m);
        _darunter(c, a, m, u, m.rumpf());
        _latz(c, a, m, f);
      case Schnitt.uniform:
        _hals(c, a, m);
        _uniform(c, a, m, f, rumpf);
      case Schnitt.anzug || Schnitt.gehrock || Schnitt.mantel || Schnitt.jacke || Schnitt.strickjacke:
        _hals(c, a, m);
        _darunter(c, a, m, u, m.rumpf());
        _offen(c, a, m, f, rumpf);
    }
    if (a.schal || g.schal != null) _schal(c, a, m, _stoff(g.schal ?? a.akzent));
    if (g.kopfhoerer) _kopfhoerer(c, m);
    // Kantenlicht auf der rechten Schulter, genau am Umriss.
    final umriss = g.aermelUnten ? m.rumpf() : rumpf;
    c.save();
    c.clipPath(umriss);
    c.clipRect(Rect.fromLTRB(50 + m.schulter * 0.45, y - 8, 104, y + 16));
    final rand = Color.lerp(accent, PortraitPainter._weiss, 0.45)!;
    c.drawPath(
      umriss,
      _stift(rand, 1.8)
        ..shader = ui.Gradient.linear(Offset(50 + m.schulter * 0.45, y), Offset(50 + m.schulter, y + 16), [
          rand.withValues(alpha: 0),
          rand.withValues(alpha: 0.36),
          rand.withValues(alpha: 0),
        ], const [0, 0.5, 1]),
    );
    c.restore();
  }

  void _hals(Canvas c, FigurAussehen a, _Masse m, {double tief = 0}) {
    final h = m.hals, y = m.schulterY;
    final hals = Path()
      ..moveTo(50 - h, 52)
      ..cubicTo(50 - h * 0.98, 62, 50 - h * 0.96, 67, 50 - h - 3.4, y - 3)
      ..lineTo(50 - h - 6, y + 12 + tief)
      ..lineTo(50 + h + 6, y + 12 + tief)
      ..lineTo(50 + h + 3.4, y - 3)
      ..cubicTo(50 + h * 0.96, 67, 50 + h * 0.98, 62, 50 + h, 52)
      ..close();
    final warm = mix(shade(a.haut, -0.46), const Color(0xFF7A2E22), 0.25);
    c.drawPath(hals, _stift(shade(warm, -0.4), 0.9));
    c.drawPath(hals, Paint()..shader = ui.Gradient.linear(Offset(50 - h, 64), Offset(50 + h, 70), [shade(a.haut, 0.02), shade(a.haut, -0.16), warm], const [0, 0.45, 1]));
    c.save();
    c.clipPath(hals);
    // Schlagschatten des Kinns, Halsmuskeln und Grube.
    _fleck(c, Offset(51.5 + m.dreh * 0.6, m.kinn + 0.5), h * 1.6, 8.6, shade(warm, -0.4), 0.78);
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(50 + s * h * 0.86, 63)
          ..quadraticBezierTo(50 + s * h * 0.62, 70, 50 + s * 1.7, y - 1.4),
        _stift(warm.withValues(alpha: 0.34), 0.9),
      );
      c.drawPath(
        Path()
          ..moveTo(50 + s * 2.0, y + 0.2)
          ..quadraticBezierTo(50 + s * h * 0.8, y - 1.6, 50 + s * (h + 5), y + 0.4),
        _stift(warm.withValues(alpha: 0.32), 0.8),
      );
    }
    _fleck(c, Offset(50, y - 0.4), 2.2, 1.8, warm, 0.5);
    if (!a.weiblich && !a.kind) _fleck(c, Offset(m.mitte - 0.6, 69), 1.8, 2.2, PortraitPainter._weiss, 0.12);
    c.restore();
  }

  /// Oberfläche mit rundem Ausschnitt der Tiefe [tief] füllen.
  Path _rundhals(Canvas c, _Masse m, Color f, Path rumpf, double tief, {double weit = 2.2}) {
    final h = m.hals + weit, y = m.schulterY;
    final ausschnitt = Path()
      ..moveTo(50 - h, y - 14)
      ..lineTo(50 - h, y - 4.4)
      ..cubicTo(50 - h * 0.86, y - 4 + tief, 50 - h * 0.4, y - 2 + tief, 50, y - 2 + tief)
      ..cubicTo(50 + h * 0.4, y - 2 + tief, 50 + h * 0.86, y - 4 + tief, 50 + h, y - 4.4)
      ..lineTo(50 + h, y - 14)
      ..close();
    final p = Path.combine(PathOperation.difference, rumpf, ausschnitt);
    _stueck(c, p, f);
    return p;
  }

  Path _halsbogen(_Masse m, double tief, {double weit = 2.2}) {
    final h = m.hals + weit, y = m.schulterY;
    return Path()
      ..moveTo(50 - h - 0.4, y - 5.0)
      ..cubicTo(50 - h * 0.86, y - 4 + tief, 50 - h * 0.4, y - 2 + tief, 50, y - 2 + tief)
      ..cubicTo(50 + h * 0.4, y - 2 + tief, 50 + h * 0.86, y - 4 + tief, 50 + h + 0.4, y - 5.0);
  }

  /// Unterteil: Hemd mit Kragen, Rollkragen, Shirt oder Kapuzenpulli.
  void _darunter(Canvas c, FigurAussehen a, _Masse m, Color u, Path rumpf) {
    final g = a.gewand;
    switch (g.unterteil) {
      case Unterteil.rollkragen:
        _rundhals(c, m, u, rumpf, -2);
        _rollkragen(c, m, u);
      case Unterteil.shirt:
        _rundhals(c, m, u, rumpf, 3.6);
        if (g.strick || luminance(u) > 0.35) c.drawPath(_halsbogen(m, 3.6), _stift(shade(u, -0.22), 1.6));
      case Unterteil.kapuze:
        _kapuzenpulli(c, a, m, u, const Color(0xFFE4DED2), rumpf);
      case Unterteil.hemd:
        final offen = !traegtKrawatte(a) && !g.fliege;
        final brust = _rundhals(c, m, u, rumpf, offen ? 4.5 : -3.0, weit: 1.0);
        if (g.gestreift) _streifen(c, brust);
        if (offen) {
          // Offener Kragen: ein Keil Haut.
          final keil = Path()..addPolygon([Offset(50 - m.hals * 0.7, m.schulterY - 5), Offset(50 + m.hals * 0.7, m.schulterY - 5), Offset(50, m.schulterY + 7)], true);
          c.drawPath(keil, Paint()..shader = ui.Gradient.linear(Offset(50, m.schulterY - 5), Offset(50, m.schulterY + 7), [shade(a.haut, -0.24), shade(a.haut, -0.08)]));
          c.drawLine(Offset(50, m.schulterY + 7), const Offset(50, 112), _stift(shade(u, -0.3).withValues(alpha: 0.7), 0.5));
        } else {
          c.drawLine(Offset(50, m.schulterY - 2), const Offset(50, 112), _stift(shade(u, -0.3).withValues(alpha: 0.6), 0.5));
        }
        for (var i = offen ? 1 : 0; i < 3; i++) {
          c.drawCircle(Offset(50.1, m.schulterY + 4 + i * 7.5), 0.62, Paint()..color = shade(u, -0.28));
        }
        if (traegtKrawatte(a)) _krawatte(c, a, m);
        _hemdkragen(c, m, u, offen: offen);
        if (g.fliege) _fliege(c, m, g.fliegenFarbe);
    }
  }

  /// Längsstreifen, sie folgen der Wölbung des Rumpfs.
  void _streifen(Canvas c, Path form) {
    c.save();
    c.clipPath(form);
    for (var i = -12; i <= 12; i++) {
      final x = 50 + i * 3.7;
      c.drawPath(
        Path()
          ..moveTo(x - i * 0.5, 66)
          ..quadraticBezierTo(x, 88, x + i * 0.3, 118),
        _stift(const Color(0xFF3E5E8E).withValues(alpha: 0.6), 1.1),
      );
    }
    c.restore();
  }

  /// Kleines Muschelmuster in versetzten Reihen.
  void _muster(Canvas c, Path form, Color f) {
    c.save();
    c.clipPath(form);
    final p = Paint()..color = shade(f, 0.62).withValues(alpha: 0.8);
    final rippe = _stift(shade(f, -0.2).withValues(alpha: 0.7), 0.4);
    for (var r = 0; r < 6; r++) {
      for (var i = -5; i <= 5; i++) {
        final q = Offset(50 + i * 8.4 + (r.isEven ? 0 : 4.2), 75 + r * 6.4 + i * i * 0.16);
        c.drawArc(Rect.fromCenter(center: q, width: 4.6, height: 4.8), math.pi * 1.08, math.pi * 0.84, true, p);
        for (final d in const [-1.1, 0.0, 1.1]) {
          c.drawLine(q, q.translate(d, -2.0), rippe);
        }
      }
    }
    c.restore();
  }

  void _hemdkragen(Canvas c, _Masse m, Color u, {bool offen = false}) {
    final h = m.hals, y = m.schulterY;
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final p = Path()
        ..moveTo(x(h + 0.6), y - 13.5)
        ..quadraticBezierTo(x(h * 0.7), y - 8, x(offen ? h * 0.44 : 0.7), y - (offen ? 3.4 : 5.2))
        ..lineTo(x(offen ? h * 0.62 : h * 0.62), y + (offen ? 4.4 : 2.6))
        ..quadraticBezierTo(x(h + 1.6), y - 0.4, x(h + 3.2), y - 6.4)
        ..close();
      c.drawPath(p.shift(const Offset(0.4, 1.1)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.24));
      c.drawPath(p, _stift(shade(u, -0.5).withValues(alpha: 0.7), 0.6));
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(x(h + 3), y - 12), Offset(x(1), y + 3), s < 0 ? [shade(u, 0.16), shade(u, -0.02)] : [shade(u, -0.3), shade(u, -0.12)]));
    }
  }

  void _krawatte(Canvas c, FigurAussehen a, _Masse m) {
    final f = a.krawatte, y = m.schulterY;
    final knoten = Path()..addPolygon([Offset(47.0, y - 5.6), Offset(53.0, y - 5.6), Offset(51.7, y - 0.4), Offset(48.3, y - 0.4)], true);
    final blatt = Path()..addPolygon([Offset(48.4, y - 0.6), Offset(51.6, y - 0.6), const Offset(55.2, 118), const Offset(44.8, 118)], true);
    _stueck(c, blatt, f, kante: 0.6);
    c.save();
    c.clipPath(blatt);
    for (var i = 0; i < 9; i++) {
      c.drawLine(Offset(43, y + 3 + i * 4.6), Offset(57, y - 3.4 + i * 4.6), _stift(shade(f, 0.38).withValues(alpha: 0.5), 0.8));
    }
    c.restore();
    _stueck(c, knoten, shade(f, 0.06), kante: 0.6);
  }

  void _fliege(Canvas c, _Masse m, Color f) {
    final q = Offset(50, m.schulterY - 3.2);
    for (final s in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(q.dx, q.dy - 1)
        ..cubicTo(q.dx + s * 3, q.dy - 4.0, q.dx + s * 6.4, q.dy - 4.2, q.dx + s * 7.6, q.dy - 3.2)
        ..quadraticBezierTo(q.dx + s * 6.6, q.dy, q.dx + s * 7.6, q.dy + 3.2)
        ..cubicTo(q.dx + s * 6.4, q.dy + 4.2, q.dx + s * 3, q.dy + 3.4, q.dx, q.dy + 1)
        ..close();
      _stueck(c, p, f, kante: 0.7);
      c.drawLine(q.translate(s * 1.6, 0), q.translate(s * 5, -1.2), _stift(shade(f, luminance(f) > 0.4 ? -0.3 : 0.35).withValues(alpha: 0.5), 0.5));
    }
    final k = RRect.fromRectAndRadius(Rect.fromCenter(center: q, width: 3.4, height: 4.2), const Radius.circular(1.2));
    c.drawRRect(k, _stift(shade(f, -0.6), 0.6));
    c.drawRRect(k, Paint()..color = shade(f, luminance(f) > 0.4 ? -0.08 : 0.14));
  }

  void _rollkragen(Canvas c, _Masse m, Color f) {
    final h = m.hals + 1.3, y = m.schulterY;
    final p = Path()
      ..moveTo(50 - h, y - 13.5)
      ..quadraticBezierTo(50, y - 9.2, 50 + h, y - 13.5)
      ..cubicTo(50 + h + 0.8, y - 8, 50 + h + 1.4, y - 5, 50 + h + 3.6, y - 2.4)
      ..quadraticBezierTo(50, y + 3.6, 50 - h - 3.6, y - 2.4)
      ..cubicTo(50 - h - 1.4, y - 5, 50 - h - 0.8, y - 8, 50 - h, y - 13.5)
      ..close();
    _stueck(c, p, f);
    c.save();
    c.clipPath(p);
    for (var i = -8; i <= 8; i++) {
      final x = 50 + i * h * 0.125;
      c.drawLine(Offset(x, y - 14), Offset(x + i * 0.28, y + 3), _stift(shade(f, -0.4).withValues(alpha: 0.4), 0.45));
    }
    c.restore();
    // Umschlag.
    c.drawPath(
      Path()
        ..moveTo(50 - h - 0.9, y - 7.6)
        ..quadraticBezierTo(50, y - 3.0, 50 + h + 0.9, y - 7.6),
      _stift(shade(f, -0.45).withValues(alpha: 0.6), 0.9),
    );
  }

  /// Grobe Maschen in waagerechten Reihen.
  void _maschen(Canvas c, Path form, Color f) {
    c.save();
    c.clipPath(form);
    final p = _stift(shade(f, -0.42).withValues(alpha: 0.34), 0.5), q = _stift(shade(f, 0.4).withValues(alpha: 0.2), 0.45);
    for (var y = 72.0; y < 108; y += 2.5) {
      final reihe = Path(), licht = Path();
      for (var x = 6.0; x < 96; x += 2.7) {
        final d = (x - 50) * (x - 50) * 0.0035;
        reihe
          ..moveTo(x, y + d)
          ..lineTo(x + 1.15, y + 1.5 + d)
          ..lineTo(x + 2.3, y + d);
        licht
          ..moveTo(x + 0.2, y - 0.5 + d)
          ..lineTo(x + 1.15, y + 0.8 + d);
      }
      c.drawPath(reihe, p);
      c.drawPath(licht, q);
    }
    c.restore();
  }

  /// Falten von der Schulter und unter der Achsel.
  void _falten2(Canvas c, _Masse m, Path form, Color f, {double staerke = 0.34}) {
    c.save();
    c.clipPath(form);
    final y = m.schulterY, s = m.schulter;
    for (final v in const [-1.0, 1.0]) {
      // Zug von der Achsel zur Brust, eine kürzere Falte am Ärmel.
      for (final (x1, y1, bx, by, x2, y2, b) in const [
        (0.84, 9.0, 0.76, 20.0, 0.56, 32.0, 1.5),
        (0.7, 7.0, 0.66, 14.0, 0.5, 21.0, 1.1),
        (0.96, 14.0, 0.93, 22.0, 0.97, 32.0, 1.1),
      ]) {
        final p = Offset(50 + v * s * x1, y + y1), q = Offset(50 + v * s * bx, y + by), r = Offset(50 + v * s * x2, y + y2);
        const licht = Offset(-1.3, -0.4);
        _falte(c, p + licht, q + licht, r + licht, b * 0.8, shade(f, 0.45).withValues(alpha: staerke * (v < 0 ? 0.55 : 0.22)));
        _falte(c, p, q, r, b, shade(f, -0.55).withValues(alpha: staerke));
      }
    }
    _fleck(c, Offset(50 - s * 0.6, y + 4.5), 10, 4.5, PortraitPainter._weiss, 0.1);
    c.restore();
  }

  void _pulli(Canvas c, FigurAussehen a, _Masse m, Color f, Color u, Path rumpf) {
    final g = a.gewand;
    if (g.unterteil == Unterteil.rollkragen) {
      _rundhals(c, m, f, rumpf, -1);
      _rollkragen(c, m, f);
    }
    final roll = g.unterteil == Unterteil.rollkragen;
    if (!roll) {
      if (g.unterteil == Unterteil.shirt) c.drawPath(_halsbogen(m, 1.6, weit: 1.4), _stift(u, 2.4));
      final p = _rundhals(c, m, f, rumpf, 3.4);
      if (g.strick) _maschen(c, p, f);
      _falten2(c, m, p, f);
      if (g.unterteil == Unterteil.hemd && luminance(u) > 0.4) _hemdkragen(c, m, u);
      // Bündchen.
      final bogen = _halsbogen(m, 4.4, weit: 2.8);
      c.drawPath(bogen, _stift(shade(f, -0.5).withValues(alpha: 0.6), 3.2));
      c.drawPath(bogen, _stift(shade(f, -0.06), 2.5));
      c.drawPath(bogen.shift(const Offset(-0.2, -0.6)), _stift(shade(f, 0.3).withValues(alpha: 0.35), 0.5));
    } else {
      _falten2(c, m, rumpf, f);
    }
  }

  void _kapuzenpulli(Canvas c, FigurAussehen a, _Masse m, Color f, Color u, Path rumpf) {
    final h = m.hals, y = m.schulterY;
    if (a.gewand.schnitt == Schnitt.kapuzenpulli) c.drawPath(_halsbogen(m, 2.4, weit: 1.0), _stift(_stoff(u), 3.0));
    final p = _rundhals(c, m, f, rumpf, 5.6, weit: 1.6);
    _falten2(c, m, p, f);
    // Kapuzenrand: zwei Wülste, die sich vorn kreuzen.
    for (final s in const [1.0, -1.0]) {
      double x(double d) => 50 + s * d;
      final wulst = Path()
        ..moveTo(x(h + 0.6), y - 15)
        ..cubicTo(x(h + 7.5), y - 13, x(h + 9.4), y - 5, x(h + 5.4), y + 0.6)
        ..cubicTo(x(h * 0.7), y + 6.4, x(1.4), y + 8.4, x(-2.6), y + 8.8)
        ..quadraticBezierTo(x(-1.2), y + 4.4, x(h * 0.5), y - 0.4)
        ..cubicTo(x(h * 0.9), y - 4.4, x(h + 0.8), y - 9, x(h + 0.6), y - 15)
        ..close();
      c.drawPath(wulst.shift(const Offset(0.3, 1.4)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.2));
      _stueck(c, wulst, shade(f, 0.05));
      c.drawPath(
        Path()
          ..moveTo(x(h + 3.6), y - 11)
          ..cubicTo(x(h + 5.4), y - 5, x(h * 0.9), y + 1.6, x(1.4), y + 6.4),
        _stift(shade(f, -0.42).withValues(alpha: 0.45), 0.7),
      );
    }
    final kordel = a.gewand.kordel ?? mix(f, PortraitPainter._weiss, 0.62);
    for (final s in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(50 + s * 3.8, y + 6.4)
        ..quadraticBezierTo(50 + s * 5.4, y + 12, 50 + s * (4.4 + (s > 0 ? 0.9 : 0)), y + 19);
      c.drawPath(p.shift(const Offset(0.5, 0.5)), _stift(PortraitPainter._schwarz.withValues(alpha: 0.25), 1.2));
      c.drawPath(p, _stift(kordel, 1.1));
      c.drawCircle(Offset(50 + s * 3.8, y + 6.4), 0.9, Paint()..color = shade(f, -0.5));
    }
  }

  void _hemd(Canvas c, FigurAussehen a, _Masse m, Color f, Path rumpf) {
    final y = m.schulterY, h = m.hals;
    final spalt = Path()
      ..moveTo(50 - h - 1.6, y - 14)
      ..lineTo(50 - h - 1.6, y - 5)
      ..lineTo(49.4, y + 11)
      ..lineTo(50.6, y + 11)
      ..lineTo(50 + h + 1.6, y - 5)
      ..lineTo(50 + h + 1.6, y - 14)
      ..close();
    final p = Path.combine(PathOperation.difference, rumpf, spalt);
    _stueck(c, p, f);
    if (a.gewand.kariert) {
      c.save();
      c.clipPath(p);
      final dunkel = _stift(const Color(0xFF16121A).withValues(alpha: 0.42), 2.8), hell = _stift(shade(f, 0.5).withValues(alpha: 0.4), 0.5);
      for (var i = -6; i <= 6; i++) {
        final x = 50 + i * 7.4;
        final s = Path()
          ..moveTo(x - i * 0.9, 68)
          ..quadraticBezierTo(x, 88, x + i * 0.4, 118);
        c.drawPath(s, dunkel);
        c.drawPath(s.shift(const Offset(3.4, 0)), hell);
      }
      for (var i = 0; i < 7; i++) {
        final yy = 72 + i * 7.0;
        final s = Path()
          ..moveTo(4, yy + 7)
          ..quadraticBezierTo(50, yy - 3, 96, yy + 7);
        c.drawPath(s, dunkel);
        c.drawPath(s.shift(const Offset(0, 3.4)), hell);
      }
      c.restore();
    }
    if (a.gewand.gestreift) _streifen(c, p);
    if (a.gewand.gemustert) _muster(c, p, f);
    _falten2(c, m, p, f);
    // Knopfleiste.
    c.drawLine(Offset(52.4, y + 9), const Offset(52.4, 112), _stift(shade(f, -0.45).withValues(alpha: 0.6), 0.5));
    c.drawLine(Offset(47.8, y + 9), const Offset(47.8, 112), _stift(shade(f, -0.45).withValues(alpha: 0.4), 0.4));
    for (var i = 0; i < 2; i++) {
      final q = Offset(50.1, y + 14 + i * 8);
      c.drawCircle(q, 0.85, Paint()..color = shade(f, -0.5));
      c.drawCircle(q.translate(-0.15, -0.2), 0.7, Paint()..color = const Color(0xFFD8D0C2));
    }
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final kragen = Path()
        ..moveTo(x(h + 0.4), y - 13)
        ..quadraticBezierTo(x(h + 1.2), y - 6, x(h * 0.56), y + 1)
        ..lineTo(x(h * 0.92), y + 8.6)
        ..quadraticBezierTo(x(h + 3.4), y + 3, x(h + 5.0), y - 4.4)
        ..quadraticBezierTo(x(h + 2.6), y - 9, x(h + 0.4), y - 13)
        ..close();
      c.drawPath(kragen.shift(const Offset(0.4, 1.2)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.26));
      _stueck(c, kragen, shade(f, s < 0 ? 0.1 : -0.12), kante: 0.7);
    }
  }

  void _weste(Canvas c, FigurAussehen a, _Masse m, Color f) {
    final g = a.gewand;
    final y = m.schulterY, h = m.hals;
    final auf = g.gesteppt ? 2.4 : 0.0;
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final seite = Path()
        ..moveTo(x(h + 2.6), y - 6.5 - auf)
        ..cubicTo(x(h + 8), y - 3.6 - auf, x(m.schulter * 0.6), y - 1.4 - auf, x(m.schulter * 0.72 + auf), y + 1.4)
        ..cubicTo(x(m.schulter * 0.62 + auf), y + 14, x(m.schulter * 0.74 + auf), y + 26, x(m.schulter * 0.84 + auf), 118)
        ..lineTo(x(0.4), 118)
        ..lineTo(x(0.4), y + 15)
        ..quadraticBezierTo(x(h * 0.7), y + 4, x(h + 2.6), y - 6.5 - auf)
        ..close();
      c.drawPath(seite.shift(const Offset(0.6, 1.0)), _stift(PortraitPainter._schwarz.withValues(alpha: 0.24), 1.6));
      _stueck(c, seite, s < 0 ? f : shade(f, -0.08));
      if (g.gesteppt) _steppung(c, seite, f, s);
    }
    if (g.gesteppt) {
      _stehkragen(c, m, f, offen: true);
      c.drawLine(Offset(50, y + 15), const Offset(50, 112), _stift(const Color(0xFFB9BCC4), 0.8));
    } else {
      for (var i = 0; i < 2; i++) {
        c.drawCircle(Offset(51.6, y + 18 + i * 7), 0.9, Paint()..color = shade(f, 0.4));
      }
    }
  }

  void _steppung(Canvas c, Path form, Color f, double s) {
    c.save();
    c.clipPath(form);
    for (var i = 0; i < 6; i++) {
      final yy = 80.0 + i * 6.2;
      final p = Path()
        ..moveTo(50, yy + 1.4)
        ..quadraticBezierTo(50 + s * 20, yy + 2.6, 50 + s * 46, yy - 2.6 + i * 0.4);
      c.drawPath(p.shift(const Offset(0, -2.0)), _stift(shade(f, 0.42).withValues(alpha: s < 0 ? 0.24 : 0.1), 2.2));
      c.drawPath(p.shift(const Offset(0, 0.9)), _stift(shade(f, -0.5).withValues(alpha: 0.24), 1.8));
      c.drawPath(p, _stift(shade(f, -0.6).withValues(alpha: 0.62), 0.6));
    }
    c.restore();
  }

  void _stehkragen(Canvas c, _Masse m, Color f, {bool offen = false}) {
    final h = m.hals, y = m.schulterY;
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final p = Path()
        ..moveTo(x(h + 1.2), y - 15)
        ..cubicTo(x(h + 5.4), y - 14.4, x(h + 6.2), y - 8, x(h + 6.4), y - 2.6)
        ..quadraticBezierTo(x(h * 0.9), y + 2, x(offen ? h * 0.5 : 0.4), y + (offen ? 9 : 4.4))
        ..quadraticBezierTo(x(offen ? h * 0.72 : 0.6), y - 2, x(offen ? h * 0.96 : 0.6), y - 7)
        ..quadraticBezierTo(x(h + 0.6), y - 10, x(h + 1.2), y - 15)
        ..close();
      _stueck(c, p, s < 0 ? shade(f, 0.08) : shade(f, -0.12));
    }
  }

  void _latz(Canvas c, FigurAussehen a, _Masse m, Color f) {
    final latzhose = a.gewand.schnitt == Schnitt.latzhose;
    final y = m.schulterY, h = m.hals;
    final oben = y + (latzhose ? 11.0 : 9.0), b = latzhose ? 14.0 : 13.0;
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final traeger = latzhose
          ? (Path()
            ..moveTo(x(h + 6.4), y - 4.4)
            ..lineTo(x(h + 11.0), y - 3.0)
            ..quadraticBezierTo(x(b + 2.4), y + 5, x(b - 0.4), oben + 4)
            ..lineTo(x(b - 5.0), oben + 4)
            ..quadraticBezierTo(x(b - 3.4), y + 4, x(h + 6.4), y - 4.4)
            ..close())
          : (Path()
            ..moveTo(x(h + 0.6), y - 10)
            ..lineTo(x(h + 3.8), y - 6.6)
            ..quadraticBezierTo(x(b + 0.4), y + 2, x(b - 0.6), oben + 1)
            ..lineTo(x(b - 3.4), oben + 1)
            ..quadraticBezierTo(x(h + 1.4), y - 1, x(h + 0.6), y - 10)
            ..close());
      c.drawPath(traeger.shift(const Offset(0.5, 0.9)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.22));
      _stueck(c, traeger, s < 0 ? f : shade(f, -0.12), kante: 0.7);
    }
    final latz = Path()
      ..moveTo(50 - b, oben)
      ..quadraticBezierTo(50, oben + 2.0, 50 + b, oben)
      ..cubicTo(50 + b + 0.6, oben + 8, 50 + b + 5, 100, 50 + b + 10, 118)
      ..lineTo(50 - b - 10, 118)
      ..cubicTo(50 - b - 5, 100, 50 - b - 0.6, oben + 8, 50 - b, oben)
      ..close();
    c.drawPath(latz.shift(const Offset(0.8, 1.0)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.22));
    _stueck(c, latz, f);
    final naht = _stift(shade(f, latzhose ? 0.5 : -0.4).withValues(alpha: 0.5), 0.45);
    c.drawPath(
      Path()
        ..moveTo(50 - b + 1.2, oben + 1.6)
        ..quadraticBezierTo(50, oben + 3.6, 50 + b - 1.2, oben + 1.6),
      naht,
    );
    if (latzhose) {
      for (final s in const [-1.0, 1.0]) {
        final q = Offset(50 + s * (b - 2.8), oben + 3.2);
        c.drawCircle(q, 1.9, Paint()..color = const Color(0xFF8A6A34));
        c.drawCircle(q.translate(-0.25, -0.3), 1.4, Paint()..color = const Color(0xFFD9B668));
      }
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(42.5, oben + 8, 15, 14), const Radius.circular(1.4)), naht);
    }
  }

  void _uniform(Canvas c, FigurAussehen a, _Masse m, Color f, Path rumpf) {
    final y = m.schulterY;
    const messing = Color(0xFFD6AE52);
    _stueck(c, rumpf, f);
    _falten2(c, m, rumpf, f);
    _stehkragen(c, m, f);
    // Vorderkante, Knöpfe, Schulterklappen.
    c.drawPath(
      Path()
        ..moveTo(50.6, y + 4)
        ..quadraticBezierTo(54, y + 14, 54, 118),
      _stift(shade(f, -0.55).withValues(alpha: 0.7), 0.8),
    );
    for (var i = 0; i < 3; i++) {
      final q = Offset(50.4, y + 8 + i * 7.4);
      c.drawCircle(q, 1.5, Paint()..color = shade(messing, -0.5));
      c.drawCircle(q.translate(-0.2, -0.25), 1.25, Paint()..color = messing);
      c.drawCircle(q.translate(-0.55, -0.6), 0.4, Paint()..color = const Color(0xFFFFF2CC));
    }
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final w = m.schulter;
      final klappe = Path()
        ..moveTo(x(w * 0.5), y - 1.8)
        ..lineTo(x(w * 0.94), y + 3.4)
        ..lineTo(x(w * 0.9), y + 7.4)
        ..lineTo(x(w * 0.46), y + 1.6)
        ..close();
      _stueck(c, klappe, shade(f, 0.06), kante: 0.7);
      c.drawPath(klappe, _stift(messing.withValues(alpha: 0.8), 0.5));
      c.drawLine(Offset(x(m.hals * 0.7), y - 2.4), Offset(x(m.hals + 3), y - 6.4), _stift(messing.withValues(alpha: 0.85), 1.0));
    }
  }

  /// Offene Vorderseite: Anzug, Gehrock, Mantel, Jacke, Strickjacke.
  void _offen(Canvas c, FigurAussehen a, _Masse m, Color f, Path rumpf) {
    final g = a.gewand;
    final y = m.schulterY, h = m.hals;
    final strick = g.schnitt == Schnitt.strickjacke;
    final jacke = g.schnitt == Schnitt.jacke;
    final mantel = g.schnitt == Schnitt.mantel;
    // Tiefe des Ausschnitts.
    final tief = switch (g.schnitt) { Schnitt.mantel => 19.0, Schnitt.jacke => 30.0, Schnitt.strickjacke => 24.0, Schnitt.gehrock => 24.0, _ => 22.0 };
    final auf = jacke ? 4.4 : 0.6;
    if (g.weste != null) {
      final wf = _stoff(g.weste!);
      final weste = Path()
        ..moveTo(50 - h - 6, y - 2)
        ..lineTo(50, y + 13)
        ..lineTo(50 + h + 6, y - 2)
        ..lineTo(50 + h + 10, 118)
        ..lineTo(50 - h - 10, 118)
        ..close();
      _stueck(c, weste, wf);
      for (var i = 0; i < 2; i++) {
        c.drawCircle(Offset(50, y + 16.5 + i * 5.5), 0.85, Paint()..color = shade(wf, luminance(wf) > 0.4 ? -0.4 : 0.5));
      }
    }
    final spalt = Path()
      ..moveTo(50 - h - 1.8, y - 16)
      ..lineTo(50 - h - 1.8, y - 6)
      ..quadraticBezierTo(50 - h * 0.6 - auf, y + tief * 0.5, 50 - auf, y + tief)
      ..lineTo(50 - auf, 120)
      ..lineTo(50 + auf, 120)
      ..lineTo(50 + auf, y + tief)
      ..quadraticBezierTo(50 + h * 0.6 + auf, y + tief * 0.5, 50 + h + 1.8, y - 6)
      ..lineTo(50 + h + 1.8, y - 16)
      ..close();
    final p = Path.combine(PathOperation.difference, rumpf, spalt);
    // Schatten der Jacke auf dem, was darunter liegt.
    c.save();
    c.clipPath(rumpf);
    c.drawPath(p.shift(const Offset(0.9, 0.6)), _stift(PortraitPainter._schwarz.withValues(alpha: 0.24), 2.0));
    c.restore();
    _stueck(c, p, f);
    if (strick || g.strick) _maschen(c, p, f);
    if (g.gesteppt) {
      _steppung(c, p, f, -1);
      _steppung(c, p, f, 1);
    } else {
      _falten2(c, m, p, f, staerke: g.leder ? 0.5 : 0.34);
    }
    if (g.leder) {
      c.save();
      c.clipPath(p);
      _fleck(c, Offset(50 - m.schulter * 0.72, y + 4), 9, 3.2, PortraitPainter._weiss, 0.36);
      _fleck(c, Offset(50 - m.schulter * 0.6, y + 15), 4, 7, PortraitPainter._weiss, 0.16);
      _fleck(c, Offset(50 + m.schulter * 0.74, y + 5), 6, 2.4, PortraitPainter._weiss, 0.18);
      c.restore();
    }
    if (strick) {
      // Knopfleiste läuft um den Ausschnitt.
      for (final s in const [1.0, -1.0]) {
        final band = Path()
          ..moveTo(50 + s * (h + 0.6), y - 15)
          ..quadraticBezierTo(50 + s * (h + 2.6), y - 9, 50 + s * (h + 2.2), y - 5)
          ..quadraticBezierTo(50 + s * (h * 0.66 + 2.6), y + tief * 0.5, 50 + s * 1.9, y + tief)
          ..lineTo(50 + s * 1.9, 120);
        c.drawPath(band, _stift(shade(f, -0.6).withValues(alpha: 0.7), 4.2));
        c.drawPath(band, _stift(s < 0 ? shade(f, 0.08) : shade(f, -0.14), 3.4));
      }
      return;
    }
    if (jacke && !g.leder) {
      _stehkragen(c, m, f, offen: true);
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(50 + s * h * 0.9, y + 6)
            ..quadraticBezierTo(50 + s * (h * 0.4 + auf), y + tief * 0.62, 50 + s * auf, y + tief)
            ..lineTo(50 + s * auf, 118),
          _stift(const Color(0xFFA9ADB8).withValues(alpha: 0.85), 0.9),
        );
      }
      if (g.taschen) {
        for (final s in const [-1.0, 1.0]) {
          final t = Rect.fromCenter(center: Offset(50 + s * m.schulter * 0.52, y + 16), width: 12, height: 9);
          c.drawRRect(RRect.fromRectAndRadius(t, const Radius.circular(1)), _stift(shade(f, -0.55).withValues(alpha: 0.6), 0.6));
          c.drawLine(t.topLeft.translate(0, 3), t.topRight.translate(0, 3), _stift(shade(f, -0.55).withValues(alpha: 0.6), 0.6));
        }
      }
      return;
    }
    // Revers mit Kragen.
    final samt = mantel || g.schnitt == Schnitt.gehrock;
    for (final s in const [1.0, -1.0]) {
      double x(double d) => 50 + s * d;
      final breit = mantel ? 6.0 : g.leder ? 4.6 : 2.6;
      final revers = Path()
        ..moveTo(x(h + 1.6), y - 7.4)
        ..quadraticBezierTo(x(h * 0.62 + 0.4), y + tief * 0.5, x(0.6), y + tief)
        ..cubicTo(x(h * 0.8 + breit), y + tief * 0.76, x(h + 4.0 + breit), y + 9.5, x(h + 5.2 + breit), y + 5.4)
        ..lineTo(x(h + 2.6 + breit * 0.4), y + 4.0)
        ..lineTo(x(h + 5.0 + breit * 0.7), y - 0.6)
        ..close();
      final kragen = Path()
        ..moveTo(x(h + 0.6), y - 14)
        ..cubicTo(x(h + 5.0), y - 12, x(h + 7.4 + breit * 0.4), y - 5, x(h + 5.6 + breit * 0.7), y + 1.0)
        ..lineTo(x(h + 2.0 + breit * 0.4), y + 4.2)
        ..quadraticBezierTo(x(h + 2.6), y - 5, x(h + 0.6), y - 14)
        ..close();
      c.drawPath(revers.shift(const Offset(0.5, 1.2)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.24));
      _stueck(c, revers, s < 0 ? shade(f, 0.1) : shade(f, -0.14), kante: 0.7);
      _stueck(c, kragen, samt ? shade(f, s < 0 ? -0.2 : -0.36) : shade(f, s < 0 ? 0.04 : -0.2), kante: 0.7);
      c.drawPath(
        Path()
          ..moveTo(x(h * 0.9 + 0.6), y - 1)
          ..quadraticBezierTo(x(h * 0.62 + 0.8), y + tief * 0.5, x(1.0), y + tief - 0.6),
        _stift(shade(f, 0.45).withValues(alpha: s < 0 ? 0.42 : 0.16), 0.5),
      );
    }
    if (mantel) {
      for (final s in const [-1.0, 1.0]) {
        final q = Offset(50 + s * 7.4, y + tief + 1);
        c.drawCircle(q, 1.7, Paint()..color = shade(f, -0.6));
        c.drawCircle(q.translate(-0.2, -0.3), 1.35, Paint()..color = shade(f, -0.3));
      }
    } else if (!g.leder) {
      // Ein Knopf am Schluss des Revers.
      c.drawCircle(Offset(51.4, y + tief + 2.0), 1.0, Paint()..color = shade(f, -0.55));
    }
  }

  void _kleid(Canvas c, FigurAussehen a, _Masse m, Color f, Path rumpf) {
    final g = a.gewand;
    final y = m.schulterY, h = m.hals;
    final abend = g.glitzer || (!g.guertel && g.schuerze == null);
    if (g.glitzer) {
      // Schulterfrei mit Trägern: Haut bis unter das Schlüsselbein.
      final haut = m.rumpf();
      final warm = mix(shade(a.haut, -0.46), const Color(0xFF7A2E22), 0.25);
      c.drawPath(haut, _stift(shade(warm, -0.4), 0.8));
      c.drawPath(haut, _tuch(shade(a.haut, -0.03), haut.getBounds()));
      _hals(c, a, m);
      c.save();
      c.clipPath(haut);
      for (final s in const [-1.0, 1.0]) {
        final bein = Path()
          ..moveTo(50 + s * 2.6, y + 1.0)
          ..quadraticBezierTo(50 + s * m.schulter * 0.45, y - 1.0, 50 + s * m.schulter * 0.8, y + 1.6);
        c.drawPath(bein, _stift(warm.withValues(alpha: 0.4), 1.1));
        c.drawPath(bein.shift(const Offset(0, -1.1)), _stift(PortraitPainter._weiss.withValues(alpha: 0.14), 0.9));
      }
      c.restore();
      final mieder = Path()
        ..moveTo(50 - m.schulter * 0.78, y + 14)
        ..cubicTo(50 - m.schulter * 0.5, y + 7.4, 50 - 7, y + 8.4, 50, y + 12.4)
        ..cubicTo(50 + 7, y + 8.4, 50 + m.schulter * 0.5, y + 7.4, 50 + m.schulter * 0.78, y + 14)
        ..lineTo(50 + m.schulter * 0.86, 118)
        ..lineTo(50 - m.schulter * 0.86, 118)
        ..close();
      for (final s in const [-1.0, 1.0]) {
        c.drawLine(Offset(50 + s * m.schulter * 0.5, y + 10), Offset(50 + s * (h + 9.5), y - 2.6), _stift(shade(f, s < 0 ? 0.05 : -0.2), 2.0));
      }
      _stueck(c, mieder, f);
      c.save();
      c.clipPath(mieder);
      final z = math.Random(a.variante);
      for (var i = 0; i < 130; i++) {
        final q = Offset(18 + z.nextDouble() * 64, y + 7 + z.nextDouble() * 26);
        final hell = z.nextDouble();
        c.drawCircle(q, 0.4 + hell * 0.5, Paint()..color = (hell > 0.8 ? PortraitPainter._weiss : shade(f, hell > 0.45 ? 0.55 : -0.35)).withValues(alpha: 0.35 + hell * 0.5));
      }
      c.restore();
      _halskette(c, a, m, y + 2.5);
      return;
    }
    // Mit Ausschnitt (Abendkleid, Kittel) oder hochgeschlossen (Reisekleid).
    _hals(c, a, m, tief: 4);
    if (abend) {
      final spalt = Path()
        ..moveTo(50 - h - 3.4, y - 14)
        ..lineTo(50 - h - 3.4, y - 5)
        ..quadraticBezierTo(50 - h * 0.7, y + 3, 50, y + 10.5)
        ..quadraticBezierTo(50 + h * 0.7, y + 3, 50 + h + 3.4, y - 5)
        ..lineTo(50 + h + 3.4, y - 14)
        ..close();
      final p = Path.combine(PathOperation.difference, rumpf, spalt);
      _stueck(c, p, f);
      _falten2(c, m, p, f);
      // Schmaler Besatz am Ausschnitt.
      final besatz = Path()
        ..moveTo(50 - h - 3.8, y - 5.6)
        ..quadraticBezierTo(50 - h * 0.7, y + 3.4, 50, y + 11)
        ..quadraticBezierTo(50 + h * 0.7, y + 3.4, 50 + h + 3.8, y - 5.6);
      c.drawPath(besatz, _stift(shade(f, -0.5).withValues(alpha: 0.7), 2.2));
      c.drawPath(besatz, _stift(shade(f, 0.22), 1.3));
      if (a.weiblich && !a.kind && !g.zier.contains(Zier.weisserKragen)) _halskette(c, a, m, y + 0.6);
    } else {
      final p = _rundhals(c, m, f, rumpf, -2.0, weit: 1.4);
      _falten2(c, m, p, f);
      _knopfleiste(c, m, f);
      if (g.robe) {
        // Langes Gewand: schmaler Kragen, keine Brosche.
        c.drawPath(_halsbogen(m, -1.6, weit: 1.8), _stift(shade(f, -0.35), 1.6));
        c.drawPath(_halsbogen(m, -2.0, weit: 1.8), _stift(shade(f, 0.18), 0.9));
      } else if (g.schuerze == null) {
        _stehkragen(c, m, shade(f, 0.04));
        // Brosche am Kragen, wenn der Text keinen anderen Schmuck nennt.
        if (g.zier.any(const {Zier.brosche, Zier.anstecker, Zier.anhaenger, Zier.stempelkette, Zier.weisserKragen}.contains)) return _ueberwurf(c, a, m);
        final q = Offset(50, y + 1.4);
        c.drawOval(Rect.fromCenter(center: q, width: 5.0, height: 5.8), Paint()..color = const Color(0xFFB08A3C));
        c.drawOval(Rect.fromCenter(center: q, width: 3.6, height: 4.4), Paint()..shader = ui.Gradient.radial(q.translate(-0.6, -0.9), 3, [shade(a.akzent, 0.5), a.akzent, shade(a.akzent, -0.4)], const [0, 0.5, 1]));
      } else {
        // Weißer Kragen des Dienstkleids, Latz mit Trägern.
        for (final s in const [-1.0, 1.0]) {
          double x(double d) => 50 + s * d;
          final kragen = Path()
            ..moveTo(x(h + 0.8), y - 9.4)
            ..cubicTo(x(h + 6.4), y - 6.8, x(h + 6.0), y + 1.2, x(h * 0.7), y + 2.6)
            ..quadraticBezierTo(x(1.4), y + 2.4, x(0.4), y - 3.6)
            ..quadraticBezierTo(x(h * 0.8), y - 4.4, x(h + 0.8), y - 9.4)
            ..close();
          c.drawPath(kragen.shift(const Offset(0.4, 1)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.24));
          _stueck(c, kragen, const Color(0xFFEDE7DA), kante: 0.6);
        }
        _schuerzenlatz(c, m, _stoff(g.schuerze!));
      }
    }
    _ueberwurf(c, a, m);
  }

  /// Offene Strickjacke, Kittel oder Weste über dem Kleid.
  void _ueberwurf(Canvas c, FigurAussehen a, _Masse m) {
    final g = a.gewand;
    final y = m.schulterY, h = m.hals;
    if (g.offeneJacke != null) {
      final jf = _stoff(g.offeneJacke!);
      // Eine Weste lässt die Ärmel frei, nur eine Strickjacke zeigt Maschen.
      final aussen = m.schulter * (g.offeneWeste ? 0.76 : 1.0);
      for (final s in const [1.0, -1.0]) {
        double x(double d) => 50 + s * d;
        final seite = Path()
          ..moveTo(x(h + 4.4), y - 6.2)
          ..cubicTo(x(m.schulter * 0.62), y - 2.4, x(aussen - 4.5), y + (g.offeneWeste ? 0.2 : 1.4), x(aussen + 0.6), y + (g.offeneWeste ? 3 : 9))
          ..cubicTo(x(aussen + (g.offeneWeste ? -3 : 3)), y + 20, x(aussen + 4), 110, x(aussen + 4), 118)
          ..lineTo(x(m.schulter * 0.36), 118)
          ..cubicTo(x(m.schulter * 0.42), y + 18, x(h + 8), y + 6, x(h + 4.4), y - 6.2)
          ..close();
        _stueck(c, seite, s < 0 ? jf : shade(jf, -0.14));
        if (!g.offeneWeste && g.strick) _maschen(c, seite, jf);
      }
    }
  }

  void _knopfleiste(Canvas c, _Masse m, Color f) {
    c.drawLine(Offset(50, m.schulterY), const Offset(50, 116), _stift(shade(f, -0.5).withValues(alpha: 0.5), 0.5));
    for (var i = 0; i < 4; i++) {
      final q = Offset(50, m.schulterY + 6 + i * 5.4);
      c.drawCircle(q, 0.95, Paint()..color = shade(f, -0.55));
      c.drawCircle(q.translate(-0.2, -0.25), 0.7, Paint()..color = shade(f, 0.35));
    }
  }

  void _schuerzenlatz(Canvas c, _Masse m, Color f) {
    final y = m.schulterY, h = m.hals;
    for (final s in const [-1.0, 1.0]) {
      double x(double d) => 50 + s * d;
      final traeger = Path()
        ..moveTo(x(h + 7), y - 3.8)
        ..cubicTo(x(h + 10), y - 6.0, x(m.schulter * 0.74), y - 2.4, x(m.schulter * 0.7), y + 1.4)
        ..cubicTo(x(h + 11), y + 8, x(h + 8), y + 14, x(h + 5.4), 118)
        ..lineTo(x(h + 1.0), 118)
        ..cubicTo(x(h + 3.4), y + 14, x(h + 5.4), y + 6, x(h + 7), y - 3.8)
        ..close();
      _stueck(c, traeger, s < 0 ? f : shade(f, -0.1), kante: 0.7);
      // Rüschen am Träger.
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(x(h + 8.6 - i * 0.4), y + 1 + i * 5), Offset(x(h + 12.4 - i * 1.3), y - 0.5 + i * 5), _stift(shade(f, -0.35).withValues(alpha: 0.5), 0.5));
      }
    }
    final latz = Path()
      ..moveTo(50 - h - 4, y + 11)
      ..quadraticBezierTo(50, y + 13.4, 50 + h + 4, y + 11)
      ..lineTo(50 + h + 6, 118)
      ..lineTo(50 - h - 6, 118)
      ..close();
    _stueck(c, latz, f, kante: 0.7);
    c.drawPath(
      Path()
        ..moveTo(50 - h - 3, y + 13)
        ..quadraticBezierTo(50, y + 15.4, 50 + h + 3, y + 13),
      _stift(shade(f, -0.3).withValues(alpha: 0.6), 0.5),
    );
  }

  void _halskette(Canvas c, FigurAussehen a, _Masse m, double y) {
    final h = m.hals + 2.4;
    if (a.variante % 3 == 0) {
      // Feine Kette mit Anhänger.
      c.drawPath(
        Path()
          ..moveTo(50 - h, y - 6)
          ..quadraticBezierTo(50, y + 7, 50 + h, y - 6),
        _stift(const Color(0xFFE0BC66), 0.55),
      );
      final q = Offset(50, y + 1.6);
      c.drawCircle(q, 1.7, Paint()..color = const Color(0xFFB08A3C));
      c.drawCircle(q, 1.15, Paint()..color = shade(a.akzent, 0.18));
      c.drawCircle(q.translate(-0.4, -0.4), 0.35, Paint()..color = const Color(0xCCFFFFFF));
      return;
    }
    for (var i = 0; i <= 12; i++) {
      final q = _aufKurve(Offset(50 - h, y - 5), Offset(50, y + 6.5), Offset(50 + h, y - 5), i / 12);
      c.drawCircle(q.translate(0.2, 0.4), 1.25, Paint()..color = const Color(0x55000000));
      c.drawCircle(q, 1.15, Paint()..shader = ui.Gradient.radial(q.translate(-0.4, -0.4), 1.6, const [Color(0xFFFFFFFF), Color(0xFFE9E1D4), Color(0xFFA99F94)], const [0, 0.5, 1]));
    }
  }

  void _schal(Canvas c, FigurAussehen a, _Masse m, Color f) {
    final h = m.hals, y = m.schulterY, d = m.dreh;
    if (a.gewand.halstuch) {
      // Halstuch: vorn ein Dreieck, der Knoten sitzt im Nacken.
      final dreieck = Path()
        ..moveTo(50 - h - 6, y - 1)
        ..quadraticBezierTo(50 - h * 0.4, y + 10, 50 + d, y + 16)
        ..quadraticBezierTo(50 + h * 0.4, y + 10, 50 + h + 6, y - 1)
        ..close();
      c.drawPath(dreieck.shift(const Offset(0.6, 1.2)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.24));
      _stueck(c, dreieck, shade(f, -0.06));
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(50 + s * h * 0.8, y + 2)
            ..quadraticBezierTo(50 + s * h * 0.3, y + 8, 50 + d, y + 13),
          _stift(shade(f, -0.5).withValues(alpha: 0.4), 0.8),
        );
      }
    }
    if (!a.gewand.halstuch) {
      // Loses Ende vorn, darüber die Schlinge um den Hals.
      final ende = Path()
        ..moveTo(50 - d * 1.0, y - 2)
        ..cubicTo(50 - d * 3.0, y + 8, 50 - d * 1.8, y + 16, 50 - d * 3.4, 118)
        ..lineTo(50 - d * 12.6, 118)
        ..cubicTo(50 - d * 11.6, y + 16, 50 - d * 11, y + 8, 50 - d * 8.6, y - 2)
        ..close();
      c.drawPath(ende.shift(const Offset(0.9, 0.9)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.24));
      _stueck(c, ende, shade(f, -0.08));
      for (var i = 1; i < 4; i++) {
        c.drawPath(
          Path()
            ..moveTo(50 - d * (1.6 + i * 1.7), y + 3)
            ..quadraticBezierTo(50 - d * (3.0 + i * 1.9), y + 14, 50 - d * (3.0 + i * 2.2), 116),
          _stift(shade(f, -0.5).withValues(alpha: 0.35), 0.7),
        );
      }
    }
    final schlinge = Path()
      ..moveTo(50 - h - 1.6, y - 13.4)
      ..cubicTo(50 - h - 8, y - 10, 50 - h - 8.4, y - 1, 50 - h - 2, y + 2.4)
      ..cubicTo(50 - h * 0.4, y + 5.6, 50 + h * 0.4, y + 5.6, 50 + h + 2, y + 2.4)
      ..cubicTo(50 + h + 8.4, y - 1, 50 + h + 8, y - 10, 50 + h + 1.6, y - 13.4)
      ..cubicTo(50 + h * 0.8, y - 5.6, 50 - h * 0.8, y - 5.6, 50 - h - 1.6, y - 13.4)
      ..close();
    c.drawPath(schlinge.shift(const Offset(0.6, 1.3)), Paint()..color = PortraitPainter._schwarz.withValues(alpha: 0.26));
    _stueck(c, schlinge, f);
    c.save();
    c.clipPath(schlinge);
    for (var i = 0; i < 4; i++) {
      final p = Path()
        ..moveTo(50 - h - 6 + i * 0.6, y - 9 + i * 3.4)
        ..cubicTo(50 - h * 0.5, y - 3 + i * 2.9, 50 + h * 0.5, y - 3.4 + i * 2.8, 50 + h + 6 - i * 0.6, y - 10 + i * 3.4);
      c.drawPath(p, _stift(shade(f, -0.5).withValues(alpha: 0.42), 0.9));
      c.drawPath(p.shift(const Offset(-0.3, -0.9)), _stift(shade(f, 0.42).withValues(alpha: 0.3), 0.6));
    }
    c.restore();
  }

  void _kopfhoerer(Canvas c, _Masse m) {
    final h = m.hals, y = m.schulterY;
    const f = Color(0xFF2B2B33);
    final buegel = Path()
      ..moveTo(50 - h - 5.4, y - 1)
      ..cubicTo(50 - h - 7, y - 14, 50 - h - 1, y - 16, 50 - h + 0.6, y - 14.6)
      ..moveTo(50 + h + 5.4, y - 1)
      ..cubicTo(50 + h + 7, y - 14, 50 + h + 1, y - 16, 50 + h - 0.6, y - 14.6);
    c.drawPath(buegel, _stift(const Color(0xFF0E0E12), 3.4));
    c.drawPath(buegel, _stift(f, 2.5));
    c.drawPath(buegel.shift(const Offset(-0.4, -0.5)), _stift(const Color(0x66FFFFFF), 0.5));
    for (final s in const [-1.0, 1.0]) {
      c.save();
      c.translate(50 + s * (h + 4.2), y + 3);
      c.rotate(s * 0.34);
      final muschel = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 8.4, height: 12), const Radius.circular(4));
      c.drawRRect(muschel, _stift(const Color(0xFF0A0A0E), 1.0));
      c.drawRRect(muschel, Paint()..shader = ui.Gradient.linear(const Offset(-4, -6), const Offset(4, 6), const [Color(0xFF50505C), f, Color(0xFF16161B)], const [0, 0.5, 1]));
      c.drawRRect(muschel.deflate(2.0), _stift(Color.lerp(accent, PortraitPainter._weiss, 0.25)!.withValues(alpha: 0.75), 0.7));
      c.restore();
    }
  }
}
