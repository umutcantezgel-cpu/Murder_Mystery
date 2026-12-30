part of 'portrait.dart';

/// Kopf der Büste: Ohren, Gesicht, Bart und Brille.
extension _PortraetKopf on PortraitPainter {
  void _kopf(Canvas c, FigurAussehen a, _Masse m) {
    if (a.hut != 'kopftuch' && !(a.frisur == Frisur.lang && !a.hochgesteckt) && !_langesHaar(a) && a.frisur != Frisur.peruecke) _ohren(c, a, m);
    final form = m.gesicht;
    final haut = a.haut;
    final warm = mix(shade(haut, -0.42), const Color(0xFF7A2E22), 0.28);
    // Dunkle Eigenkante, dann die Haut im Licht von links oben.
    c.drawPath(form, _stift(shade(warm, -0.35), _fein ? 0.5 : 1.0));
    c.drawPath(
      form,
      Paint()
        ..shader = ui.Gradient.linear(Offset(50 - m.b, m.oben + 6), Offset(50 + m.b * 1.05, m.kinn - 4), [
          shade(haut, 0.17),
          shade(haut, 0.04),
          shade(haut, -0.16),
          mix(shade(haut, -0.4), warm, 0.4),
        ], const [0, 0.42, 0.72, 1]),
    );
    c.save();
    c.clipPath(form);
    // Schatten der Haare (oder der Krempe) auf der Stirn.
    final krempe = a.hut == 'fedora' || a.hut == 'cap' || a.hut == 'bowler' || a.hut == 'top' || a.hut == 'cloche' || a.hut == 'strohhut' || a.hut == 'tropenhut';
    if (a.frisur != Frisur.glatze || a.hut != 'none') {
      _fleck(c, Offset(50 + 2, m.oben + (krempe ? 11 : 6.5)), m.b * 1.35, krempe ? 9.5 : 7.5, warm, krempe ? 0.75 : 0.5);
    }
    // Schläfe und Wange auf der Schattenseite, Höhle unter dem Jochbein.
    _fleck(c, Offset(50 + m.b * 1.02, m.augenY + 1), 6.0, 13, warm, 0.5);
    _fleck(c, Offset(50 + m.b * 0.72, m.nasenY + 2.5), 5.0, 7.0, warm, a.weiblich ? 0.26 : 0.4);
    _fleck(c, Offset(50 - m.b * 0.86, m.nasenY + 3.5), 4.0, 6.0, warm, a.weiblich ? 0.14 : 0.24);
    // Kinn rundet nach unten weg.
    _fleck(c, Offset(m.mitte + 1, m.kiefernrand + 1.4), 9.5, 3.6, warm, 0.5);
    // Licht auf Stirn, Wange und Kinn.
    _fleck(c, Offset(50 - m.b * 0.36, m.oben + 12.5), 7.5, 5.5, PortraitPainter._weiss, 0.17);
    _fleck(c, Offset(50 - m.b * 0.5, m.augenY + 6.2), 4.8, 3.2, PortraitPainter._weiss, 0.17);
    _fleck(c, Offset(m.mitte - 1, m.kiefernrand - 3.4), 3.0, 1.9, PortraitPainter._weiss, 0.13);
    // Durchblutung: Wangen und Nase.
    final rot = const Color(0xFFD0543F);
    _fleck(c, Offset(m.mitte - m.abstand * 1.25, m.nasenY - 1.2), 5.2, 3.6, rot, a.weiblich ? 0.24 : 0.15);
    _fleck(c, Offset(m.mitte + m.abstand * 1.2, m.nasenY - 1.2), 4.8, 3.6, rot, a.weiblich ? 0.2 : 0.12);
    if (_m.roete > 0) {
      for (final s in const [-1.0, 1.0]) {
        _fleck(c, Offset(m.mitte + s * m.abstand * 1.2, m.nasenY - 0.8), 6.2, 4.2, rot, 0.16 * _m.roete);
      }
    }
    _mienenfalten(c, a, m, warm);
    // Kantenlicht am rechten Rand.
    c.drawPath(form.shift(const Offset(-0.5, -0.2)), _stift(Color.lerp(accent, PortraitPainter._weiss, 0.5)!.withValues(alpha: 0.26), 1.0));
    if (m.falten) _falten(c, a, m, warm);
    if (_fein) _hautstruktur(c, form);
    c.restore();
    _nase(c, a, m, warm);
    _augen(c, a, m, warm);
    if (a.bart == 2) _vollbart(c, a, m, form);
    _mund(c, a, m, warm);
    if (a.bart > 0) _schnurrbart(c, a, m);
  }

  bool _langesHaar(FigurAussehen a) => a.weiblich && !a.hochgesteckt && (a.frisur == Frisur.seitenscheitel || a.frisur == Frisur.locken);

  void _ohren(Canvas c, FigurAussehen a, _Masse m) {
    for (final s in const [-1.0, 1.0]) {
      // Das abgewandte Ohr verschwindet fast hinter der Wange.
      final fern = s == m.dreh;
      final o = Offset(50 + s * (m.b + (fern ? -0.2 : 0.9)), m.augenY + 3.2);
      final r = Rect.fromCenter(center: o, width: fern ? 3.0 : 4.8, height: 9.6);
      final f = shade(a.haut, s > 0 ? -0.3 : -0.04);
      c.drawOval(r, _stift(shade(a.haut, -0.6), _fein ? 0.45 : 0.8));
      c.drawOval(r, Paint()..color = f);
      if (fern) continue;
      final innen = shade(mix(a.haut, const Color(0xFFB04A38), 0.35), s > 0 ? -0.45 : -0.25);
      c.drawArc(r.deflate(1.0), s > 0 ? -1.9 : 1.4, 3.4, false, _stift(innen, 0.7));
      c.drawArc(Rect.fromCenter(center: o.translate(s * -0.2, 0.6), width: 1.8, height: 4.0), s > 0 ? -1.4 : 1.8, 2.7, false, _stift(innen, 0.6));
    }
  }

  void _falten(Canvas c, FigurAussehen a, _Masse m, Color warm) {
    final p = _stift(warm.withValues(alpha: 0.34), 0.5);
    for (var i = 0; i < 2; i++) {
      final y = m.oben + 12.0 + i * 2.6;
      c.drawPath(
        Path()
          ..moveTo(m.mitte - 6.5 + i, y + 0.5)
          ..quadraticBezierTo(m.mitte, y - 0.9, m.mitte + 6.8 - i, y + 0.4),
        p,
      );
    }
    for (final s in const [-1.0, 1.0]) {
      final x = m.mitte + s * (m.abstand + 4.6);
      c.drawLine(Offset(x, m.augenY), Offset(x + s * 1.9, m.augenY - 1.0), p);
      c.drawLine(Offset(x, m.augenY + 0.9), Offset(x + s * 1.9, m.augenY + 1.3), p);
      // Nasenfalte zum Mundwinkel.
      c.drawPath(
        Path()
          ..moveTo(m.mitte + s * 3.6, m.nasenY - 0.6)
          ..quadraticBezierTo(m.mitte + s * 5.8, m.nasenY + 1.6, m.mitte + s * 6.0, m.mundY + 0.8),
        _stift(warm.withValues(alpha: 0.42), 0.6),
      );
    }
  }

  /// Falten, die nur die Miene macht: Zornesfalten, Lachfalten, Stirn.
  void _mienenfalten(Canvas c, FigurAussehen a, _Masse m, Color warm) {
    final zorn = math.max(0.0, _m.innen) / 1.7, lachen = math.max(0.0, _m.winkel), stirn = (math.max(0.0, _m.hoch) / 1.9).clamp(0.0, 1.0), kummer = math.max(0.0, -_m.innen) / 1.7;
    if (zorn > 0.1) {
      for (final s in const [-1.0, 1.0]) {
        _falte(c, Offset(m.mitte + s * 1.5, m.augenY - 6.6), Offset(m.mitte + s * 0.8, m.augenY - 4.6), Offset(m.mitte + s * 1.3, m.augenY - 2.4), 0.45, shade(warm, -0.2).withValues(alpha: 0.6 * zorn));
      }
      _fleck(c, Offset(m.mitte, m.augenY - 4), 3.4, 2.4, warm, 0.3 * zorn);
    }
    if (!a.kind && (stirn > 0.3 || kummer > 0.3)) {
      final p = _stift(warm.withValues(alpha: 0.4 * math.max(stirn, kummer * 0.8)), 0.45);
      for (var i = 0; i < 3; i++) {
        final y = m.oben + 11.4 + i * 2.1, b = (kummer > stirn ? 3.4 : 6.4) - i * 0.5;
        c.drawPath(
          Path()
            ..moveTo(m.mitte - b, y + 0.6)
            ..quadraticBezierTo(m.mitte, y - 1.0, m.mitte + b, y + 0.5),
          p,
        );
      }
    }
    if (lachen > 0.1) {
      for (final s in const [-1.0, 1.0]) {
        // Wangen schieben sich hoch, vom Nasenflügel läuft die Lachfalte.
        _fleck(c, Offset(m.mitte + s * m.abstand * 1.15, m.nasenY - 2.4), 4.4, 2.6, PortraitPainter._weiss, 0.15 * lachen * (s < 0 ? 1.2 : 0.5));
        _falte(c, Offset(m.mitte + s * 3.7, m.nasenY - 0.6), Offset(m.mitte + s * 6.6, m.nasenY + 0.8), Offset(m.mitte + s * 7.0, m.mundY + 0.6), 0.34, warm.withValues(alpha: (a.kind ? 0.2 : 0.6) * lachen));
        // Kinder haben keine Krähenfüße.
        if (a.kind) continue;
        final x = m.mitte + s * (m.abstand + 4.2);
        for (final d in const [-0.7, 0.5]) {
          c.drawLine(Offset(x, m.augenY + d), Offset(x + s * 1.5, m.augenY + d * 2.0), _stift(warm.withValues(alpha: 0.32 * lachen), 0.35));
        }
      }
    }
  }

  void _augen(Canvas c, FigurAussehen a, _Masse m, Color warm) {
    final w = a.weiblich && !a.kind;
    final ay = m.augenY;
    for (final s in const [-1.0, 1.0]) {
      final fern = s == m.dreh;
      final q = (fern ? 0.92 : 1.0) * m.auge;
      final x = m.mitte + s * m.abstand - m.dreh * 0.2;
      final b = 3.35 * q, h = (a.kind ? 2.15 : w ? 1.9 : 1.6) * q;
      // Augenhöhle: weich dunkler, innen am tiefsten.
      _fleck(c, Offset(x - s * 1.2, ay - 1.7), 5.0, 3.5, warm, (s > 0 ? 0.46 : 0.36) * (a.kind ? 0.55 : 1));
      _fleck(c, Offset(x, ay + 2.6), 4.2, 1.9, warm, a.kind ? 0.08 : 0.2);
      Offset p(double dx, double dy) => Offset(x + s * dx, ay + dy);
      // Das Oberlid senkt sich bis auf das Unterlid.
      final u = 1 - _m.unterlid * 0.75, schmaler = _m.schief > 0 && !fern ? _m.weite + 0.3 * _m.schief : _m.weite;
      double oben(double ruhe, double unten) => ay + ruhe * schmaler + (unten - ruhe * schmaler) * _zu;
      final o1 = oben(-h * 0.95, h * 0.8 * u), o2 = oben(-h * 1.25, h * 0.7 * u);
      final auge = Path()
        ..moveTo(p(-b, 0.55).dx, p(-b, 0.55).dy)
        ..cubicTo(p(-b * 0.5, 0).dx, o1, p(b * 0.45, 0).dx, o2, p(b, 0).dx, ay - 0.35)
        ..cubicTo(p(b * 0.5, 0).dx, ay + h * 0.72 * u, p(-b * 0.4, 0).dx, ay + h * 0.85 * u, p(-b, 0.55).dx, ay + 0.55)
        ..close();
      c.drawPath(auge, Paint()..color = shade(const Color(0xFFEFE8E0), s > 0 ? -0.1 : 0));
      c.save();
      c.clipPath(auge);
      final iris = Offset(x + m.dreh * (0.45 + _m.blick.dx), ay - 0.15 + _m.blick.dy);
      final r = (a.kind ? 1.95 : 1.72) * q;
      final f = shade(a.augen, 0.12);
      c.drawCircle(iris, r, Paint()..shader = ui.Gradient.radial(iris.translate(0.4, 0.7), r * 1.25, [shade(f, 0.38), f, shade(f, -0.5)], const [0, 0.5, 1]));
      c.drawCircle(iris, r, _stift(shade(a.augen, -0.65), 0.32));
      if (_fein) {
        // Fasern der Iris.
        for (var n = 0; n < 26; n++) {
          final w = n / 26 * 2 * math.pi, d = Offset(math.cos(w), math.sin(w));
          c.drawLine(iris + d * r * 0.5, iris + d * r * (0.8 + (n * 7 % 5) * 0.03), _stift(shade(f, n.isEven ? 0.5 : -0.45).withValues(alpha: 0.4), 0.09));
        }
      }
      c.drawCircle(iris, r * 0.44 * _m.pupille, Paint()..color = const Color(0xFF0A080B));
      // Das Oberlid wirft Schatten auf den Augapfel.
      c.drawRect(
        Rect.fromLTRB(x - 5, ay - 3, x + 5, ay + 0.4),
        Paint()..shader = ui.Gradient.linear(Offset(x, o2 + h * 0.25), Offset(x, o2 + h * 0.25 + h + 0.3), [PortraitPainter._tinte.withValues(alpha: 0.5), PortraitPainter._tinte.withValues(alpha: 0)]),
      );
      if (_fein) c.drawCircle(iris.translate(0.7, 0.75), 0.3 * q, Paint()..color = const Color(0x55FFFFFF));
      if (_zu > 0.05) c.drawCircle(iris.translate(-0.62, -0.62), 0.46 * q, Paint()..color = const Color(0xF2FFFFFF));
      c.restore();
      if (_zu <= 0.05) c.drawCircle(iris.translate(-0.62, -0.62), 0.46 * q, Paint()..color = const Color(0xF2FFFFFF));
      // Tränenkarunkel innen.
      c.drawCircle(p(-b + 0.35, 0.45), 0.34, Paint()..color = mix(a.haut, const Color(0xFFC04A40), 0.5));
      // Lidkante: außen kräftiger, bei Frauen mit Wimpern.
      final lid = Path()
        ..moveTo(p(-b, 0.5).dx, ay + 0.5)
        ..cubicTo(p(-b * 0.5, 0).dx, o1 - h * 0.05, p(b * 0.45, 0).dx, o2 - h * 0.05, p(b, 0).dx, ay - 0.35);
      final wimper = mix(PortraitPainter._tinte, shade(a.haar, -0.6), 0.35);
      c.drawPath(lid, _stift(wimper.withValues(alpha: 0.92), w ? 0.95 : 0.72));
      if (w) {
        for (final (t, l) in const [(0.0, 1.5), (0.16, 1.15), (0.34, 0.8)]) {
          final o = p(b - t * b, -0.35 + t * (o2 - ay) * 1.2);
          c.drawLine(o, o.translate(s * l * 0.85, l * (-0.62 + 1.0 * _zu)), _stift(wimper, _fein ? 0.36 : 0.5));
        }
      }
      // Lidfalte und Unterlid.
      c.drawPath(
        Path()
          ..moveTo(p(-b * 0.82, 0).dx, ay - h * 0.62)
          ..cubicTo(p(-b * 0.4, 0).dx, ay - h * (0.67 + 0.95 * schmaler), p(b * 0.5, 0).dx, ay - h * (0.6 + 1.25 * schmaler), p(b * 1.06, 0).dx, ay - h * 0.72),
        _stift(warm.withValues(alpha: 0.7 - 0.35 * _zu), 0.5),
      );
      c.drawPath(
        Path()
          ..moveTo(p(-b * 0.6, 0).dx, ay + h * 0.75 * u)
          ..quadraticBezierTo(x, ay + h * 1.0 * u, p(b * 0.95, 0).dx, ay + 0.1),
        _stift(warm.withValues(alpha: 0.55), 0.42),
      );
      _braue(c, a, m, s, x, fern ? 0.93 : 1.0);
    }
  }

  void _braue(Canvas c, FigurAussehen a, _Masse m, double s, double x, double q) {
    final w = a.weiblich && !a.kind;
    final farbe = a.grau ? shade(a.haar, -0.35) : mix(shade(a.haar, -0.3), PortraitPainter._tinte, 0.22);
    final y = m.augenY - (a.kind ? 6.0 : w ? 4.9 : 4.5);
    final neig = m.braue * 0.35;
    // Bei Zweifel geht nur eine Braue hoch, die andere drückt aufs Auge.
    final hoch = _m.hoch + _m.schief * (s == m.dreh ? -0.7 : 1.5);
    final innen = _m.innen * (_m.schief > 0 && s != m.dreh ? 1 - _m.schief : 1.0);
    final i = Offset(x - s * (3.4 + math.max(0, innen) * 0.45) * q, y + 0.65 + neig + innen - hoch),
        h = Offset(x + s * 1.4 * q, y - (w ? 1.35 : 1.0) + (innen + _m.aussen) * 0.25 - hoch),
        e = Offset(x + s * 4.6 * q, y + 0.85 - neig + _m.aussen - hoch * 0.8);
    final d = a.kind ? 0.7 : w ? 0.75 : 1.2;
    final form = Path()
      ..moveTo(i.dx, i.dy - d * 0.6)
      ..quadraticBezierTo(h.dx, h.dy - d * 0.9, e.dx, e.dy)
      ..quadraticBezierTo(h.dx, h.dy + d * 0.75, i.dx + s * 0.2, i.dy + d * 0.65)
      ..close();
    c.drawPath(form, Paint()..color = farbe.withValues(alpha: _fein ? 0.62 : 0.86));
    // Härchen in Wuchsrichtung, nur knapp über die Kante.
    final haar = _stift(farbe.withValues(alpha: 0.75), _fein ? 0.17 : 0.3);
    final zahl = _fein ? 26 : 8;
    for (var n = 0; n < zahl; n++) {
      final t = n / zahl;
      final o = _aufKurve(i, h, e, t), z = _aufKurve(i, h, e, math.min(1, t + 0.16));
      c.drawLine(o.translate(0, d * 0.3 * (1 - t)), z.translate(0, -d * 0.62 * (1 - t)), haar);
    }
  }

  void _nase(Canvas c, FigurAussehen a, _Masse m, Color warm) {
    // Die Nase eines Kindes ist eine Stupsnase, fast ohne Rücken.
    final n = m.nase, x = m.mitte + m.dreh * 0.5, y = m.nasenY, ay = m.augenY, tief = a.kind ? 0.4 : 1.0;
    // Rücken: Schatten rechts neben dem Licht.
    c.drawPath(
      Path()
        ..moveTo(x + 1.5, ay - 1.5)
        ..quadraticBezierTo(x + 1.5 * n, ay + 4, x + 3.1 * n, y - 0.6)
        ..quadraticBezierTo(x + 2.0 * n, y + 0.4, x + 0.9, y - 0.8)
        ..quadraticBezierTo(x + 0.6, ay + 3, x + 1.5, ay - 1.5)
        ..close(),
      Paint()..shader = ui.Gradient.linear(Offset(x, ay - 2), Offset(x, y), [warm.withValues(alpha: 0.08 * tief), warm.withValues(alpha: 0.42 * tief)]),
    );
    _fleck(c, Offset(x + 0.2, y + 2.3), 4.4 * n, 1.9, warm, 0.36 * tief);
    _fleck(c, Offset(x + 2.6 * n, y - 0.7), 2.0, 1.9, warm, 0.3 * tief);
    // Licht auf Rücken und Spitze.
    c.drawLine(Offset(x - 0.1, ay + 0.5), Offset(x - 0.1, y - 3.4), _stift(PortraitPainter._weiss.withValues(alpha: 0.13), 1.4));
    _fleck(c, Offset(x - 0.5, y - 1.5), 1.9 * n, 1.5, PortraitPainter._weiss, 0.34);
    // Flügel und Nasenlöcher.
    final kante = _stift(shade(warm, -0.25).withValues(alpha: _fein ? 0.5 : 0.72), _fein ? 0.38 : 0.55);
    for (final s in const [-1.0, 1.0]) {
      final bx = x + s * 3.0 * n * (s == m.dreh ? 0.88 : 1.0);
      c.drawPath(
        Path()
          ..moveTo(bx - s * 0.15, y - 1.8)
          ..quadraticBezierTo(bx + s * 0.85, y - 0.5, bx - s * 0.35, y + 0.55),
        kante,
      );
      c.drawPath(
        Path()
          ..moveTo(x + s * 0.7, y + 0.95)
          ..quadraticBezierTo(x + s * 1.5 * n, y + 0.05, x + s * 2.3 * n, y + 0.6)
          ..quadraticBezierTo(x + s * 1.5 * n, y + 0.95, x + s * 0.7, y + 0.95)
          ..close(),
        Paint()..color = shade(warm, -0.45).withValues(alpha: _fein ? 0.7 : 0.85),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(x - 1.0, y + 0.95)
        ..quadraticBezierTo(x, y + 1.5, x + 1.0, y + 0.95),
      kante,
    );
  }

  void _mund(Canvas c, FigurAussehen a, _Masse m, Color warm) {
    final w = a.weiblich && !a.kind;
    final x = m.mitte + m.dreh * 0.2, y = m.mundY;
    final auf = _m.offen, tief = auf * 2.7;
    final b = 5.0 * m.mund * _m.breite * (1 - 0.1 * auf);
    final rosig = mix(a.haut, const Color(0xFFA83A3E), w ? 0.55 : 0.3);
    final zug = 0.35 + ((a.variante >> 14) % 3) * 0.25;
    // Lächeln hebt die Winkel, Ärger und Trauer senken sie.
    final ecke = y - zug * 0.5 - _m.winkel * (_m.winkel > 0 ? 1.35 : 1.0) + auf * 0.5;
    final bogen = 0.55 + _m.winkel * 0.55;
    // Rinne unter der Nase, Schatten unter der Unterlippe.
    _fleck(c, Offset(x + 0.5, y - 2.3), 1.2, 1.5, warm, 0.26);
    _fleck(c, Offset(x + 0.4, y + 3.3 + tief), 4.6, 1.5, warm, 0.5);
    final presse = 1 - 0.42 * _m.schmal;
    final o = (w ? 1.75 : 1.25) * presse, u = (w ? 2.35 : 1.95) * presse * (1 - 0.12 * auf);
    final hebt = y - auf * 0.55, senkt = y + tief;
    if (auf > 0.02) {
      // Mundhöhle mit oberer Zahnreihe und Zunge.
      final hoehle = Path()
        ..moveTo(x - b, ecke)
        ..quadraticBezierTo(x - b * 0.4, hebt + bogen, x, hebt + 0.2)
        ..quadraticBezierTo(x + b * 0.4, hebt + bogen, x + b, ecke)
        ..cubicTo(x + b * 0.7, senkt + 0.5, x + b * 0.4, senkt + 0.7, x, senkt + 0.7)
        ..cubicTo(x - b * 0.4, senkt + 0.7, x - b * 0.7, senkt + 0.5, x - b, ecke)
        ..close();
      c.drawPath(hoehle, Paint()..color = const Color(0xFF2A0D10));
      c.save();
      c.clipPath(hoehle);
      c.drawPath(
        Path()
          ..moveTo(x - b, hebt - 1)
          ..lineTo(x + b, hebt - 1)
          ..lineTo(x + b * 0.86, hebt + 0.6)
          ..quadraticBezierTo(x, hebt + 1.9, x - b * 0.86, hebt + 0.6)
          ..close(),
        Paint()..shader = ui.Gradient.linear(Offset(x - b, y), Offset(x + b, y), const [Color(0xFFE9E0D2), Color(0xFFD8CCBC), Color(0xFF9C8C80)], const [0, 0.5, 1]),
      );
      if (_fein) {
        for (var n = -3; n <= 3; n++) {
          c.drawLine(Offset(x + n * 1.05, hebt), Offset(x + n * 1.0, hebt + 1.7), _stift(const Color(0xFF6A4A44).withValues(alpha: 0.35), 0.1));
        }
      }
      _fleck(c, Offset(x, senkt + 0.9), b * 0.7, 1.4, const Color(0xFFB4545A), 0.75);
      c.restore();
    }
    final oben = Path()
      ..moveTo(x - b, ecke)
      ..cubicTo(x - b * 0.55, hebt - o * 0.8, x - b * 0.3, hebt - o * 1.15, x - 0.9, hebt - o)
      ..quadraticBezierTo(x, hebt - o * 0.62, x + 0.9, hebt - o)
      ..cubicTo(x + b * 0.3, hebt - o * 1.15, x + b * 0.55, hebt - o * 0.8, x + b, ecke)
      ..quadraticBezierTo(x + b * 0.4, hebt + bogen, x, hebt + 0.2)
      ..quadraticBezierTo(x - b * 0.4, hebt + bogen, x - b, ecke)
      ..close();
    final unten = Path()
      ..moveTo(x - b * 0.92, ecke + 0.15)
      ..quadraticBezierTo(x - b * 0.4, senkt + bogen + 0.05, x, senkt + 0.2)
      ..quadraticBezierTo(x + b * 0.4, senkt + bogen + 0.05, x + b * 0.92, ecke + 0.15)
      ..cubicTo(x + b * 0.55, senkt + u * 1.05, x + b * 0.25, senkt + u * 1.15, x, senkt + u * 1.12)
      ..cubicTo(x - b * 0.25, senkt + u * 1.15, x - b * 0.55, senkt + u * 1.05, x - b * 0.92, ecke + 0.15)
      ..close();
    c.drawPath(oben, Paint()..color = shade(rosig, -0.24).withValues(alpha: w ? 1 : 0.8));
    c.drawPath(
      unten,
      Paint()
        ..shader = ui.Gradient.linear(Offset(x - b, senkt), Offset(x + b, senkt + u), [
          shade(rosig, 0.12).withValues(alpha: w ? 1 : 0.7),
          shade(rosig, -0.16).withValues(alpha: w ? 1 : 0.7),
        ]),
    );
    _fleck(c, Offset(x - 0.9, senkt + u * 0.6), 1.9, 0.6 * presse, PortraitPainter._weiss, (w ? 0.42 : 0.22) * presse);
    // Lippenspalt mit dunkleren Winkeln.
    c.drawPath(
      Path()
        ..moveTo(x - b - 0.3, ecke - 0.1 - math.max(0, _m.winkel) * 0.25)
        ..quadraticBezierTo(x - b * 0.4, hebt + bogen + 0.05, x, hebt + 0.2)
        ..quadraticBezierTo(x + b * 0.4, hebt + bogen + 0.05, x + b + 0.3, ecke - 0.1 - math.max(0, _m.winkel) * 0.25),
      _stift(shade(mix(a.haut, const Color(0xFF6A1E1E), 0.55), -0.5), _fein ? 0.42 : 0.6),
    );
    for (final s in const [-1.0, 1.0]) {
      _fleck(c, Offset(x + s * (b + 0.5), ecke + 0.1), 1.2, 1.0, warm, 0.5);
    }
  }

  Paint _bartFarbe(FigurAussehen a, _Masse m) => Paint()
    ..shader = ui.Gradient.linear(Offset(50 - m.b, m.nasenY), Offset(50 + m.b, m.kinn), [
      shade(a.haar, 0.16),
      shade(a.haar, -0.06),
      shade(a.haar, -0.4),
    ], const [0, 0.5, 1]);

  void _vollbart(Canvas c, FigurAussehen a, _Masse m, Path form) {
    final x = m.mitte, my = m.mundY, k = m.kiefernrand, v = m.dreh * 0.9, tief = _m.offen * 2.7;
    final b = m.b;
    // Außenkante etwas unter dem Kiefer, innen vom Ohr über die Wange zum Mund.
    final bart = Path()
      ..moveTo(50 - b - 0.2, m.augenY + 3)
      ..cubicTo(50 - b - 0.1, k - 13, 50 - m.kiefer - 0.7 + v, k - 8, 50 - m.kiefer * 0.86 - 0.5 + v, k - 3.6)
      ..cubicTo(50 - m.kinnBreite * 1.6 + v, k + 0.6, 50 - m.kinnBreite * 0.6 + v, k + 2.2, 50 + v, k + 2.3)
      ..cubicTo(50 + m.kinnBreite * 0.6 + v, k + 2.2, 50 + m.kinnBreite * 1.6 + v, k + 0.6, 50 + m.kiefer * 0.86 + 0.5 + v, k - 3.6)
      ..cubicTo(50 + m.kiefer + 0.7 + v, k - 8, 50 + b + 0.1, k - 13, 50 + b + 0.2, m.augenY + 3)
      ..lineTo(50 + b - 1.6, m.augenY + 3.4)
      ..cubicTo(50 + b - 1.8, my - 4, x + 8.6, my - 3.4, x + 6.2, my - 2.4)
      ..cubicTo(x + 5.8, my + 1.6 + tief, x + 3.6, my + 3.0 + tief, x, my + 2.9 + tief)
      ..cubicTo(x - 3.6, my + 3.0 + tief, x - 5.8, my + 1.6 + tief, x - 6.2, my - 2.4)
      ..cubicTo(x - 8.6, my - 3.4, 50 - b + 1.8, my - 4, 50 - b + 1.6, m.augenY + 3.4)
      ..close();
    c.drawPath(bart, _stift(shade(a.haar, -0.2).withValues(alpha: 0.35), 1.1));
    c.drawPath(bart, _bartFarbe(a, m)..color = PortraitPainter._schwarz.withValues(alpha: 0.95));
    c.save();
    c.clipPath(bart);
    final hell = _stift(shade(a.haar, a.grau ? 0.3 : 0.24).withValues(alpha: 0.42), 0.36);
    final dunkel = _stift(shade(a.haar, -0.5).withValues(alpha: 0.42), 0.36);
    final zahl = _fein ? 220 : 46;
    if (_fein) {
      hell.strokeWidth = 0.2;
      dunkel.strokeWidth = 0.2;
    }
    for (var i = 0; i < zahl; i++) {
      final t = i / (zahl - 1);
      final w = math.pi * (0.02 + 0.96 * t);
      final r = (_fein ? 0.72 + ((i * 37) % 23) / 80 : 0.86 + ((i * 37) % 11) / 60);
      final o = Offset(50 + v - math.cos(w) * (b - 0.6) * r, m.nasenY - 1 + math.sin(w) * (k - m.nasenY + 1.2) * r);
      final aus = Offset(50 + v - math.cos(w) * (b + 0.6), m.nasenY + 1 + math.sin(w) * (k - m.nasenY + 2.6));
      final ri = (aus - o);
      c.drawLine(o, o + ri * (0.7 + (i % 3) * 0.2) + const Offset(0.2, 0.9), i.isEven ? hell : dunkel);
    }
    c.restore();
  }

  void _schnurrbart(Canvas c, FigurAussehen a, _Masse m) {
    final x = m.mitte + m.dreh * 0.3, y = m.mundY;
    // Die Spitzen gehen mit den Mundwinkeln.
    final spitz = (a.bart == 1 ? 1.2 : 0.4) + _m.winkel * 0.9;
    final form = Path()
      ..moveTo(x, y - 3.1)
      ..cubicTo(x + 2.0, y - 3.9, x + 5.0, y - 2.7, x + 6.6 + spitz, y - 0.2 - spitz * 0.5)
      ..cubicTo(x + 5.0, y + 0.3, x + 2.4, y - 0.7, x, y - 0.95)
      ..cubicTo(x - 2.4, y - 0.7, x - 5.0, y + 0.3, x - 6.6 - spitz, y - 0.2 - spitz * 0.5)
      ..cubicTo(x - 5.0, y - 2.7, x - 2.0, y - 3.9, x, y - 3.1)
      ..close();
    c.drawPath(form, Paint()..shader = ui.Gradient.linear(Offset(x - 7, y - 3), Offset(x + 7, y), [shade(a.haar, 0.14), shade(a.haar, -0.08), shade(a.haar, -0.36)], const [0, 0.5, 1]));
    c.save();
    c.clipPath(form);
    for (var i = 0; i < 9; i++) {
      for (final s in const [-1.0, 1.0]) {
        final o = Offset(x + s * (0.4 + i * 0.7), y - 3.3 + i * 0.12);
        c.drawLine(o, o.translate(s * 1.5, 2.4), _stift(shade(a.haar, i.isEven ? 0.3 : -0.45).withValues(alpha: 0.4), 0.32));
      }
    }
    c.restore();
  }

  void _brille(Canvas c, FigurAussehen a, _Masse m) {
    final fassung = const [Color(0xFF1E1614), Color(0xFF4A2A18), Color(0xFF23262E)][(a.variante >> 4) % 3];
    final rund = (a.variante >> 6).isEven;
    final y = m.augenY + 0.5;
    final rahmen = _stift(fassung, 1.05);
    Offset? links, rechts;
    for (final s in const [-1.0, 1.0]) {
      final fern = s == m.dreh;
      final q = fern ? 0.93 : 1.0;
      final o = Offset(m.mitte + s * m.abstand - m.dreh * 0.2, y);
      final glas = rund
          ? RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 10.2 * q, height: 9.4), const Radius.circular(4.7))
          : RRect.fromRectAndCorners(Rect.fromCenter(center: o, width: 10.8 * q, height: 7.8),
              topLeft: const Radius.circular(2.2), topRight: const Radius.circular(2.2), bottomLeft: const Radius.circular(3.6), bottomRight: const Radius.circular(3.6));
      c.drawRRect(glas, Paint()..color = const Color(0xFFCFE4F0).withValues(alpha: 0.1));
      // Spiegelung schräg im Glas.
      c.save();
      c.clipRRect(glas);
      c.drawPath(
        Path()..addPolygon([o.translate(-4.6, 2.2), o.translate(-0.8, -5), o.translate(1.0, -5), o.translate(-3.6, 4.0)], true),
        Paint()..color = PortraitPainter._weiss.withValues(alpha: 0.17),
      );
      c.restore();
      c.drawRRect(glas.shift(const Offset(0.25, 0.55)), _stift(PortraitPainter._schwarz.withValues(alpha: 0.2), 0.9));
      c.drawRRect(glas, rahmen);
      c.drawLine(Offset(glas.left + 1.6, glas.top - 0.1), Offset(glas.right - 1.6, glas.top - 0.1), _stift(shade(fassung, 0.4).withValues(alpha: 0.55), 0.3));
      if (s < 0) {
        links = Offset(glas.right, y - 1.2);
      } else {
        rechts = Offset(glas.left, y - 1.2);
      }
      // Bügel zum Ohr.
      c.drawLine(Offset(s < 0 ? glas.left : glas.right, y - 1.6), Offset(50 + s * (m.b + 0.4), y - 0.6), rahmen);
    }
    c.drawPath(
      Path()
        ..moveTo(links!.dx, links.dy)
        ..quadraticBezierTo((links.dx + rechts!.dx) / 2, links.dy - 1.5, rechts.dx, rechts.dy),
      rahmen,
    );
  }
}
