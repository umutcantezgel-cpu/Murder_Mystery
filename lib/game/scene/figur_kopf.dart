part of 'figur_rig.dart';

/// Kopf der Figur: Schädel, Gesicht, Haare und Kopfbedeckung.
extension _Kopf on FigurRig {
  static const _r = 7.5;

  /// Offener Mund beim Reden (rund) und Lachen (breit, mit Zähnen).
  void _offenerMund(Canvas c, _Pose p, double mx, double my, double mb) {
    final a = p.a;
    final auf = p.mundAuf, breit = mb * (0.72 + 0.4 * p.lachen);
    final form = Path()
      ..moveTo(mx - breit, my - 0.25 * p.lachen)
      ..quadraticBezierTo(mx, my - 0.9 * (1 - p.lachen) * auf, mx + breit, my - 0.25 * p.lachen)
      ..quadraticBezierTo(mx + breit * 0.75, my + 2.9 * auf, mx, my + 2.9 * auf)
      ..quadraticBezierTo(mx - breit * 0.75, my + 2.9 * auf, mx - breit, my - 0.25 * p.lachen)
      ..close();
    c.drawPath(form, Paint()..color = const Color(0xFF4A1A1E));
    if (p.lachen > 0.3) {
      c.save();
      c.clipPath(form);
      c.drawRect(Rect.fromLTRB(mx - breit, my - 0.6, mx + breit, my + 0.55), Paint()..color = const Color(0xFFF6F0E6));
      c.restore();
    }
    final lippe = a.weiblich ? mix(a.haut, const Color(0xFFB23A48), 0.62) : mix(shade(a.haut, -0.5), const Color(0xFF6A2A2A), 0.3);
    c.drawPath(form, _linie(lippe, a.weiblich ? 0.8 : 0.6));
  }

  Offset _kopfMitte(_Pose p) => Offset(p.seite * 1.2 + p.kopfDrehung * 1.2, p.kopfY + p.nicken + p.blickRunter * 0.7);

  void _kopf(Canvas c, _Pose p) {
    final a = p.a;
    const r = _r;
    final k = _kopfMitte(p);
    final form = _kopfForm(p, k, r);
    final vorn = p.front > -0.15;
    // Ohren: vorn beide knapp, seitlich das nahe.
    if (a.hut != 'kopftuch' && a.frisur != Frisur.peruecke && vorn) _ohren(c, k, r, p);
    _umriss(c, form, a.haut, 1.6);
    c.drawPath(
      form,
      Paint()..shader = Gradient.radial(k.translate(-2.2 + p.seite * 1.2, -2.0), r * 1.7, [shade(a.haut, 0.2), a.haut, shade(a.haut, -0.3)], const [0, 0.5, 1]),
    );
    if (vorn) {
      c.save();
      c.clipPath(form);
      // Schatten der Haare auf der Stirn und des Gesichts zur Seite.
      if (a.frisur != Frisur.glatze || a.hut != 'none') {
        c.drawOval(Rect.fromCenter(center: k.translate(p.seite * 1.6, -r * 0.62), width: r * 1.9, height: r * 0.72), Paint()..color = withAlpha(shade(a.haut, -0.6), 0.22));
      }
      c.drawPath(form.shift(const Offset(-1.5, -0.7)), _linie(withAlpha(shade(a.haut, -0.55), 0.22), 2.2));
      c.restore();
      if (p.front > -0.1) _gesicht(c, k, r, p, form);
    }
    if (a.hut != 'kopftuch') {
      if (vorn) {
        _haarVorn(c, k, r, p);
        _ohrSeitlich(c, k, r, p);
      } else {
        _hinterkopf(c, k, r, p);
      }
    }
    c.save();
    c.translate(k.dx, k.dy);
    c.scale(r / 6.8);
    if (a.hut != 'kopftuch' && !a.hochgesteckt) c.translate(0, a.hut == 'cloche' ? -0.9 : -1.7);
    _hut(c, p, k);
    _zierHut(c, p);
    c.restore();
    _zierKopf(c, p, k, r);
  }

  /// Schädel mit Wangen und Kinn; zur Seite gedreht rückt das Kinn nach vorn.
  Path _kopfForm(_Pose p, Offset k, double r) {
    final a = p.a;
    final s = p.seite;
    if (p.front <= -0.15) return Path()..addOval(Rect.fromCenter(center: k, width: r * 1.84, height: r * 2.06));
    final h = r * 0.91;
    final backe = r * (a.weiblich ? 0.68 : 0.76), kinn = r * (a.weiblich ? 0.26 : 0.37);
    final v = s * r * 0.13;
    final f = Path()
      ..moveTo(k.dx - h, k.dy - r * 0.15)
      ..cubicTo(k.dx - h, k.dy - r * 0.85, k.dx - r * 0.55, k.dy - r * 1.06, k.dx, k.dy - r * 1.06)
      ..cubicTo(k.dx + r * 0.55, k.dy - r * 1.06, k.dx + h, k.dy - r * 0.85, k.dx + h, k.dy - r * 0.15)
      ..cubicTo(k.dx + h, k.dy + r * 0.36, k.dx + backe + v, k.dy + r * 0.74, k.dx + kinn + v * 1.7, k.dy + r * 0.98)
      ..quadraticBezierTo(k.dx + v * 1.9, k.dy + r * 1.1, k.dx - kinn + v * 1.7, k.dy + r * 0.98)
      ..cubicTo(k.dx - backe + v, k.dy + r * 0.74, k.dx - h, k.dy + r * 0.36, k.dx - h, k.dy - r * 0.15)
      ..close();
    if (p.seiteAbs < 0.93) return f;
    // Profil: Die Nase bricht den Umriss.
    final d = s.sign;
    final nase = Path()
      ..moveTo(k.dx + d * h * 0.9, k.dy + r * 0.0)
      ..quadraticBezierTo(k.dx + d * r * 1.02, k.dy + r * 0.2, k.dx + d * r * 1.12, k.dy + r * 0.42)
      ..quadraticBezierTo(k.dx + d * r * 1.02, k.dy + r * 0.54, k.dx + d * h * 0.82, k.dy + r * 0.5)
      ..close();
    return f..addPath(nase, Offset.zero);
  }

  void _ohren(Canvas c, Offset k, double r, _Pose p) {
    // Zur Seite gedreht liegt das nahe Ohr auf dem Haar (siehe [_ohrSeitlich]).
    if (p.seiteAbs > 0.3 || p.a.frisur == Frisur.lang && !p.a.hochgesteckt) return;
    for (final v in const [-1.0, 1.0]) {
      _ohr(c, Offset(k.dx + v * r * 0.93 - p.seite * r * 0.4, k.dy + r * 0.14), v, p);
    }
  }

  /// Das zum Betrachter gewandte Ohr im Halbprofil und Profil.
  void _ohrSeitlich(Canvas c, Offset k, double r, _Pose p) {
    if (p.a.frisur == Frisur.peruecke || p.seiteAbs <= 0.3 || p.a.frisur == Frisur.lang && !p.a.hochgesteckt || p.a.frisur == Frisur.locken) return;
    if (p.a.frisur == Frisur.seitenscheitel && p.a.weiblich) return;
    _ohr(c, Offset(k.dx - p.seite.sign * r * (1.02 - 0.48 * p.seiteAbs), k.dy + r * 0.16), -p.seite.sign, p);
  }

  void _ohr(Canvas c, Offset o, double v, _Pose p) {
    final haut = p.a.haut;
    final form = Path()..addOval(Rect.fromCenter(center: o, width: 2.6, height: 3.9));
    _umriss(c, form, haut, 1.1);
    c.drawPath(form, Paint()..color = shade(haut, v < 0 ? -0.04 : -0.16));
    c.drawArc(Rect.fromCenter(center: o, width: 1.2, height: 2.2), v < 0 ? 1.8 : -1.3, 2.6, false, _linie(shade(haut, -0.36), 0.45));
  }

  void _gesicht(Canvas c, Offset k, double r, _Pose p, Path form) {
    final a = p.a;
    final f = p.front.clamp(0.0, 1.0);
    final s = p.seite;
    final mitte = k.dx + s * r * 0.43;
    // Ganz von der Seite bleibt nur das nahe Auge.
    final beide = p.seiteAbs < 0.93;
    final abstand = r * 0.43 * (0.4 + 0.6 * f);
    final augenY = k.dy + r * 0.13;
    final haarig = shade(a.haar, a.grau ? -0.18 : -0.22);
    final ernst = (a.variante >> 19) % 3;

    // Wangen.
    for (final v in const [-1.0, 1.0]) {
      if (f < 0.35 && v != s.sign) continue;
      c.drawOval(Rect.fromCenter(center: Offset(mitte + v * abstand * 1.25, augenY + 2.9), width: 3.4, height: 2.2), Paint()..color = withAlpha(const Color(0xFFD8604E), a.weiblich ? 0.2 : 0.13));
    }

    // Vollbart: folgt dem Kiefer, lässt den Mund frei.
    final my = augenY + r * 0.6;
    final mx = mitte + s * 0.7;
    if (a.bart == 2) {
      c.save();
      c.clipPath(form);
      final bart = Path()
        ..moveTo(k.dx - r * 1.2, k.dy + r * 0.02)
        ..lineTo(k.dx - r * 0.86 + s * r * 0.2, k.dy + r * 0.1)
        ..quadraticBezierTo(k.dx - r * 0.66 + s * r * 0.3, k.dy + r * 0.5, mx - 2.6, my - 1.5)
        ..quadraticBezierTo(mx, my - 2.4, mx + 2.6, my - 1.5)
        ..quadraticBezierTo(k.dx + r * 0.66 + s * r * 0.3, k.dy + r * 0.5, k.dx + r * 0.86 + s * r * 0.2, k.dy + r * 0.1)
        ..lineTo(k.dx + r * 1.2, k.dy + r * 0.02)
        ..lineTo(k.dx + r * 1.4, k.dy + r * 1.4)
        ..lineTo(k.dx - r * 1.4, k.dy + r * 1.4)
        ..close();
      c.drawPath(bart, Paint()..shader = Gradient.linear(k.translate(-r, 0), k.translate(r, r), [shade(a.haar, 0.16), a.haar, shade(a.haar, -0.3)], const [0, 0.5, 1]));
      for (var i = -3; i <= 3; i++) {
        c.drawLine(Offset(mx + i * 1.4, my + 1.9), Offset(mx + i * 1.3, my + 3.6), _linie(withAlpha(shade(a.haar, 0.35), 0.35), 0.4));
      }
      c.restore();
    }

    // Augen.
    final weiten = <(double, double)>[
      if (beide || s > 0) (mitte + abstand, s < -0.2 ? 0.8 : 1.0),
      if (beide || s < 0) (mitte - abstand, s > 0.2 ? 0.8 : 1.0),
    ];
    final runter = p.blickRunter * 0.5;
    final blick = s * 0.55 + p.kopfDrehung * 0.45;
    for (final (ex, q) in weiten) {
      final b = 1.55 * q * (0.75 + 0.25 * f), h = a.weiblich ? 1.45 : 1.25 - ernst * 0.08;
      final wimper = a.weiblich ? const Color(0xFF1C1216) : shade(a.haut, -0.68);
      if (p.blinzeln) {
        c.drawPath(
          Path()
            ..moveTo(ex - b, augenY)
            ..quadraticBezierTo(ex, augenY + 0.9, ex + b, augenY),
          _linie(wimper, 0.85),
        );
      } else if (p.lachen > 0.5) {
        // Lachend werden die Augen zu kleinen Bögen.
        c.drawPath(
          Path()
            ..moveTo(ex - b, augenY + 0.6)
            ..quadraticBezierTo(ex, augenY - 1.5, ex + b, augenY + 0.6),
          _linie(wimper, 0.95),
        );
      } else {
        // Außen etwas höher als innen: offener, wacher Blick.
        final aussen = ex >= mitte ? 1.0 : -1.0;
        final auge = Path()
          ..moveTo(ex - aussen * b, augenY + 0.35)
          ..quadraticBezierTo(ex - aussen * b * 0.6, augenY - h * 1.1, ex + aussen * b * 0.15, augenY - h * 1.02)
          ..quadraticBezierTo(ex + aussen * b * 0.9, augenY - h * 0.85, ex + aussen * b, augenY - 0.05)
          ..quadraticBezierTo(ex, augenY + h * 1.25, ex - aussen * b, augenY + 0.35)
          ..close();
        c.drawPath(auge, Paint()..color = const Color(0xFFF8F3EC));
        c.save();
        c.clipPath(auge);
        final iris = Offset(ex + blick, augenY + 0.05 + runter);
        c.drawCircle(iris, 1.12, Paint()..color = shade(a.augen, 0.12));
        c.drawCircle(iris, 0.62, Paint()..color = const Color(0xFF0C0A0E));
        c.drawLine(Offset(ex - b, augenY - h * 0.72), Offset(ex + b, augenY - h * 0.72), _linie(const Color(0x33000000), 0.8));
        c.restore();
        c.drawCircle(iris.translate(-0.4, -0.45), 0.36, Paint()..color = const Color(0xF2FFFFFF));
        // Oberes Lid, bei Frauen mit Wimpern nach außen.
        final lid = Path()
          ..moveTo(ex - aussen * b, augenY + 0.3 + runter)
          ..quadraticBezierTo(ex - aussen * b * 0.45, augenY - h * 1.25 + runter * 1.4, ex + aussen * b * 0.2, augenY - h * 1.0 + runter * 1.2)
          ..quadraticBezierTo(ex + aussen * b * 0.9, augenY - h * 0.85 + runter, ex + aussen * b, augenY - 0.1 + runter);
        c.drawPath(lid, _linie(wimper, a.weiblich ? 0.8 : 0.7));
        if (a.weiblich) {
          c.drawLine(Offset(ex + aussen * b, augenY - 0.1 + runter), Offset(ex + aussen * (b + 0.75), augenY - 0.8 + runter), _linie(wimper, 0.6));
        }
        if (runter > 0.05) {
          c.drawPath(lid.shift(const Offset(0, -0.5)), _linie(shade(a.haut, -0.12), 0.8));
        }
      }
      // Brauen: kräftig, außen schmaler; beim Befragen gehoben.
      final hoch = p.befragen ? 0.7 : p.redet * (0.35 + 0.35 * math.sin(p.tz * 2.1)) + p.lachen * 0.6;
      final innen = ex >= mitte ? -1.0 : 1.0;
      final by = augenY - (a.weiblich ? 2.95 : 2.6) - hoch;
      c.drawPath(
        Path()
          ..moveTo(ex + innen * 1.5 * q, by + (a.weiblich ? -0.1 : 0.3 * ernst - 0.1))
          ..quadraticBezierTo(ex - innen * 0.3, by - 0.7, ex - innen * 1.9 * q, by + 0.45),
        _linie(haarig, a.weiblich ? 0.75 : 1.15),
      );
    }

    // Nase: Rücken im Licht, Schatten an der abgewandten Seite.
    final nx = mitte + s * 1.7, ny = augenY + 1.0;
    if (beide) {
      final d = s.abs() < 0.12 ? 1.0 : s.sign;
      c.drawPath(
        Path()
          ..moveTo(nx + d * 0.15, ny)
          ..quadraticBezierTo(nx + d * 0.9, ny + 1.5, nx + d * 1.0, ny + 1.9)
          ..quadraticBezierTo(nx + d * 0.6, ny + 2.6, nx - d * 0.6, ny + 2.3),
        _linie(withAlpha(shade(a.haut, -0.5), 0.85), 0.7),
      );
      c.drawLine(Offset(nx - d * 0.3, ny - 0.2), Offset(nx - d * 0.05, ny + 1.4), _linie(withAlpha(shade(a.haut, 0.6), 0.5), 0.65));
    }

    // Mund.
    final mb = (a.weiblich ? 1.75 : 2.0) * (0.5 + 0.5 * f);
    final ruhig = p.befragen ? 0.9 : const [0.55, 0.3, 0.1][ernst];
    final laecheln = switch (p.taetigkeit) {
      Taetigkeit.zuhoeren => ruhig + (0.9 - ruhig) * p.grad,
      Taetigkeit.jubel => ruhig + (1.3 - ruhig) * p.grad,
      _ => ruhig,
    };
    if (p.mundAuf > 0.12) {
      _offenerMund(c, p, mx, my, mb);
    } else if (a.weiblich) {
      final lippe = mix(a.haut, const Color(0xFFB23A48), 0.62);
      c.drawPath(
        Path()
          ..moveTo(mx - mb, my)
          ..quadraticBezierTo(mx - mb * 0.4, my - 0.95, mx, my - 0.5)
          ..quadraticBezierTo(mx + mb * 0.4, my - 0.95, mx + mb, my)
          ..quadraticBezierTo(mx, my + 1.5 + laecheln * 0.4, mx - mb, my)
          ..close(),
        Paint()..color = lippe,
      );
      c.drawPath(
        Path()
          ..moveTo(mx - mb, my)
          ..quadraticBezierTo(mx, my + laecheln, mx + mb, my),
        _linie(shade(lippe, -0.5), 0.5),
      );
    } else {
      c.drawPath(
        Path()
          ..moveTo(mx - mb, my)
          ..quadraticBezierTo(mx, my + laecheln, mx + mb, my),
        _linie(mix(shade(a.haut, -0.6), const Color(0xFF6A2A2A), 0.3), 0.85),
      );
      c.drawLine(Offset(mx - mb * 0.45, my + 1.5), Offset(mx + mb * 0.45, my + 1.5), _linie(withAlpha(shade(a.haut, -0.4), 0.45), 0.6));
    }
    if (a.bart == 1) {
      final bart = Path()
        ..moveTo(mx - 2.9, my - 0.2)
        ..quadraticBezierTo(mx - 1.6, my - 2.3, mx, my - 1.4)
        ..quadraticBezierTo(mx + 1.6, my - 2.3, mx + 2.9, my - 0.2)
        ..quadraticBezierTo(mx + 1.2, my - 0.7, mx, my - 0.4)
        ..quadraticBezierTo(mx - 1.2, my - 0.7, mx - 2.9, my - 0.2)
        ..close();
      c.drawPath(bart, Paint()..color = shade(a.haar, a.grau ? 0.05 : -0.08));
    }

    if (a.brille) {
      final rahmen = _linie(const Color(0xFF231A16), 0.85);
      for (final (ex, q) in weiten) {
        final glas = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(ex, augenY + 0.1), width: 4.6 * q, height: 4.0), const Radius.circular(1.7));
        c.drawRRect(glas, Paint()..color = const Color(0x1FCFE6F2));
        c.drawLine(Offset(ex - 1.3 * q, augenY + 0.6), Offset(ex + 0.1, augenY - 1.2), _linie(const Color(0x66FFFFFF), 0.5));
        c.drawRRect(glas, rahmen);
      }
      if (weiten.length == 2) c.drawLine(Offset(weiten[1].$1 + 2.2 * weiten[1].$2, augenY - 0.3), Offset(weiten[0].$1 - 2.2 * weiten[0].$2, augenY - 0.3), rahmen);
      // Bügel zum nahen Ohr.
      if (p.seiteAbs > 0.3) {
        final nah = weiten.last.$1, d = -s.sign;
        final start = s > 0 ? nah - 2.3 : weiten.first.$1 + 2.3;
        c.drawLine(Offset(start, augenY - 0.4), Offset(k.dx + d * r * 0.62, augenY - 0.6), rahmen);
      }
    }
  }

  Paint _haarfarbe(Offset k, double r, Color f) =>
      Paint()..shader = Gradient.linear(k.translate(-r, -r * 1.1), k.translate(r, r * 0.6), [shade(f, 0.3), f, shade(f, -0.32)], const [0, 0.45, 1]);

  void _haarHinten(Canvas c, Offset k, double r, _Pose p) {
    final a = p.a;
    if (a.hut == 'kopftuch' || a.frisur == Frisur.glatze) return;
    if (a.frisur == Frisur.peruecke) return _perueckeHinten(c, k, r, p);
    final f = _stoff(a.haar);
    final vorn = p.front > -0.15;
    if (!vorn) return;
    final s = p.seite;
    final nach = -math.sin(p.walk * 2 + 1.1) * 1.2 * p.move;
    if (a.frisur == Frisur.lang) {
      // Fällt in Wellen auf die Schultern.
      final u = k.dy + r * 1.62;
      final m = k.dx - s * r * 0.3;
      final form = Path()
        ..moveTo(m - r * 1.02, k.dy - r * 0.4)
        ..cubicTo(m - r * 1.35, k.dy + r * 0.5, m - r * 1.0 + nach, u - r * 0.5, m - r * 1.16 + nach, u)
        ..quadraticBezierTo(m - r * 0.7 + nach, u + 1.8, m + nach, u - 0.6)
        ..quadraticBezierTo(m + r * 0.7 + nach, u + 1.8, m + r * 1.16 + nach, u)
        ..cubicTo(m + r * 1.0 + nach, u - r * 0.5, m + r * 1.35, k.dy + r * 0.5, m + r * 1.02, k.dy - r * 0.4)
        ..close();
      _umriss(c, form, f, 1.5);
      c.drawPath(form, Paint()..color = shade(f, -0.24));
    } else if (p.seiteAbs > 0.3 && !a.hochgesteckt) {
      // Hinterkopf zur abgewandten Seite.
      final d = -s.sign;
      final form = Path()
        ..moveTo(k.dx, k.dy - r * 1.1)
        ..cubicTo(k.dx + d * r * 0.9, k.dy - r * 1.16, k.dx + d * r * 1.2, k.dy - r * 0.3, k.dx + d * r * 1.0, k.dy + r * 0.3)
        ..quadraticBezierTo(k.dx + d * r * 0.9, k.dy + r * 0.66, k.dx + d * r * 0.5, k.dy + r * 0.74)
        ..lineTo(k.dx, k.dy)
        ..close();
      _umriss(c, form, f, 1.5);
      c.drawPath(form, Paint()..color = shade(f, -0.14));
    }
    if (a.frisur == Frisur.zopf && !a.hochgesteckt) {
      // Zopf: seitlich nach hinten, von vorn über eine Schulter.
      final d = p.seiteAbs > 0.3 ? -s.sign : 1.0;
      final start = Offset(k.dx + d * r * (p.seiteAbs > 0.3 ? 1.02 : 0.74), k.dy + r * 0.5);
      for (var i = 0; i < 5; i++) {
        final o = start.translate(d * (p.seiteAbs > 0.3 ? 0.5 : 0.25) * i + nach * (i / 3), i * 2.6);
        final g = Path()..addOval(Rect.fromCenter(center: o, width: 4.0 - i * 0.35, height: 3.4));
        _umriss(c, g, f, 1.1);
        c.drawPath(g, Paint()..color = shade(f, i.isEven ? 0.06 : -0.1));
      }
    }
  }

  void _haarVorn(Canvas c, Offset k, double r, _Pose p) {
    final a = p.a;
    if (a.frisur == Frisur.peruecke) return _peruecke(c, k, r, p);
    final f = _stoff(a.haar);
    final paint = _haarfarbe(k, r, f);
    final s = p.seite;
    // Haaransatz wandert mit dem Gesicht.
    double hx(double x) => k.dx + (x * (1 - 0.18 * p.seiteAbs) + s * 0.3) * r;
    double hy(double y) => k.dy + y * r;
    final straehne = _linie(withAlpha(shade(f, -0.5), 0.5), 0.5);
    final glanz = _linie(withAlpha(shade(f, 0.6), 0.42), 1.1);

    void schopf(Path form, {bool straehnen = true}) {
      _umriss(c, form, f, 1.4);
      c.drawPath(form, paint);
      c.save();
      c.clipPath(form);
      c.drawArc(Rect.fromCircle(center: k.translate(-0.6, 0.4), radius: r * 0.98), math.pi * 1.12, math.pi * 0.42, false, glanz);
      if (straehnen) {
        final ansatz = Offset(hx(a.frisur == Frisur.seitenscheitel ? 0.36 : 0.1), hy(-1.18));
        for (final x in const [-0.86, -0.56, -0.26, 0.5, 0.82]) {
          c.drawPath(
            Path()
              ..moveTo(ansatz.dx, ansatz.dy)
              ..quadraticBezierTo(hx(x * 0.75), hy(-1.0), hx(x), hy(-0.3)),
            straehne,
          );
        }
      }
      c.restore();
    }

    Path aussen(double hoehe, {double seiten = 0.12}) => Path()
      ..moveTo(k.dx - r * 0.96, hy(seiten))
      ..cubicTo(k.dx - r * 1.16, hy(-0.6), k.dx - r * 0.86, hy(-hoehe), k.dx - s * r * 0.08, hy(-hoehe))
      ..cubicTo(k.dx + r * 0.86, hy(-hoehe), k.dx + r * 1.16, hy(-0.6), k.dx + r * 0.96, hy(seiten));

    final hutAuf = a.hut != 'none' && !a.hochgesteckt;
    switch (a.frisur) {
      case Frisur.peruecke:
        break;
      case Frisur.glatze:
        for (final v in const [-1.0, 1.0]) {
          if (p.seiteAbs > 0.3 && v == p.nahSeite) continue;
          final kranz = Path()
            ..moveTo(k.dx + v * r * 0.98, hy(0.3))
            ..quadraticBezierTo(k.dx + v * r * 1.14, hy(-0.3), k.dx + v * r * 0.82, hy(-0.56))
            ..quadraticBezierTo(k.dx + v * r * 0.76, hy(-0.2), k.dx + v * r * 0.78, hy(0.12))
            ..close();
          _umriss(c, kranz, f, 1.1);
          c.drawPath(kranz, paint);
        }
        c.drawOval(Rect.fromCenter(center: k.translate(-2.0 - s, -r * 0.7), width: 4.4, height: 2.0), Paint()..color = const Color(0x55FFFFFF));
      case Frisur.locken:
        final wolke = Path();
        for (var i = 0; i < 9; i++) {
          final w = math.pi * (0.98 + i * 0.13);
          // Zur Seite gedreht bleibt die Stirn vorn frei, die Locken sitzen hinten.
          if (p.seiteAbs > 0.5 && math.cos(w) * s.sign > 0.86) continue;
          wolke.addOval(Rect.fromCircle(center: k + Offset(math.cos(w) * r * 0.98 - s * 0.6, math.sin(w) * r * 0.95 - 0.8), radius: 2.7 + (i % 3) * 0.35));
        }
        for (var i = 0; i < 5; i++) {
          wolke.addOval(Rect.fromCircle(center: Offset(hx(-0.62 + i * 0.31), hy(-0.7 + (i.isEven ? 0.06 : -0.06))), radius: 2.3));
        }
        wolke.addOval(Rect.fromCenter(center: k.translate(-s, -r * 0.9), width: r * 1.6, height: r * 0.8));
        _umriss(c, wolke, f, 1.5);
        c.drawPath(wolke, paint);
        for (var i = 0; i < 11; i++) {
          final w = math.pi * (1.02 + (i * 0.39) % 0.98), rr = r * (0.72 + (i % 3) * 0.17);
          c.drawArc(Rect.fromCircle(center: k + Offset(math.cos(w) * rr, math.sin(w) * rr - 1.4), radius: 1.5), 3.4 + i, 2.4, false, i.isEven ? straehne : _linie(withAlpha(shade(f, 0.5), 0.35), 0.6));
        }
      case Frisur.lang:
        // Mittelscheitel, zwei Vorhänge bis auf die Schultern.
        final nach = -math.sin(p.walk * 2 + 1.1) * 0.8 * p.move;
        for (final v in const [-1.0, 1.0]) {
          final fern = p.seiteAbs > 0.3 && v == p.nahSeite;
          if (fern && p.seiteAbs > 0.75) {
            // Im Profil bleibt vorn nur der Ansatz über der Stirn.
            final ansatz = Path()
              ..moveTo(hx(0.02), hy(-1.24))
              ..cubicTo(k.dx + v * r * 0.8, hy(-1.26), k.dx + v * r * 1.06, hy(-0.9), k.dx + v * r * 0.98, hy(-0.36))
              ..quadraticBezierTo(k.dx + v * r * 0.78, hy(-0.76), hx(0.02), hy(-0.84))
              ..close();
            _umriss(c, ansatz, f, 1.4);
            c.drawPath(ansatz, paint);
            continue;
          }
          final unten = fern ? 0.75 : 1.5;
          final vorhang = Path()
            ..moveTo(hx(0.08), hy(-1.24))
            ..cubicTo(k.dx + v * r * 0.9, hy(-1.32), k.dx + v * r * 1.24, hy(-0.4), k.dx + v * r * 1.08, hy(0.3))
            ..quadraticBezierTo(k.dx + v * r * 1.0, hy(0.9), k.dx + v * r * 1.14 + nach, hy(unten))
            ..quadraticBezierTo(k.dx + v * r * 0.84 + nach, hy(unten + 0.1), k.dx + v * r * 0.7 + nach, hy(unten - 0.16))
            ..quadraticBezierTo(k.dx + v * r * 0.86, hy(0.7), k.dx + v * r * 0.76 + s * r * 0.1, hy(0.1))
            ..quadraticBezierTo(k.dx + v * r * 0.7 + s * r * 0.2, hy(-0.56), hx(0.08), hy(-0.94))
            ..close();
          _umriss(c, vorhang, f, 1.4);
          c.drawPath(vorhang, paint);
          c.drawPath(
            Path()
              ..moveTo(hx(0.1 + v * 0.1), hy(-1.08))
              ..quadraticBezierTo(k.dx + v * r * 0.96, hy(-0.8), k.dx + v * r * 0.94, hy(0.4)),
            v < 0 ? glanz : straehne,
          );
          c.drawPath(
            Path()
              ..moveTo(k.dx + v * r * 0.98, hy(0.1))
              ..quadraticBezierTo(k.dx + v * r * 0.88, hy(0.8), k.dx + v * r * 0.94 + nach, hy(unten - 0.1)),
            straehne,
          );
        }
      case Frisur.zopf:
        schopf(aussen(1.2, seiten: 0.0)
          ..lineTo(hx(0.8), hy(-0.28))
          ..quadraticBezierTo(hx(0.62), hy(-0.74), hx(0.34), hy(-0.86))
          ..quadraticBezierTo(hx(-0.4), hy(-0.74), hx(-0.8), hy(-0.2))
          ..close());
      case Frisur.zurueck:
        schopf(aussen(1.26)
          ..lineTo(hx(0.8), hy(-0.3))
          ..quadraticBezierTo(hx(0.66), hy(-0.72), hx(0.2), hy(-0.78))
          ..quadraticBezierTo(hx(-0.5), hy(-0.82), hx(-0.8), hy(-0.3))
          ..close());
      case Frisur.seitenscheitel:
        schopf(aussen(hutAuf ? 1.12 : 1.32, seiten: a.weiblich ? 0.2 : 0.12)
          ..lineTo(hx(0.8), hy(-0.24))
          ..quadraticBezierTo(hx(0.66), hy(-0.6), hx(0.42), hy(-0.84))
          ..quadraticBezierTo(hx(0.0), hy(-0.3), hx(-0.7), hy(-0.28))
          ..lineTo(hx(-0.84), hy(-0.06))
          ..close());
        if (a.weiblich) _bob(c, k, r, p, f, paint);
      case Frisur.kurz:
        if (a.hochgesteckt) {
          // Zum Dutt nach oben genommen.
          schopf(aussen(1.2, seiten: 0.0)
            ..lineTo(hx(0.82), hy(-0.26))
            ..quadraticBezierTo(hx(0.5), hy(-0.86), hx(0.0), hy(-0.8))
            ..quadraticBezierTo(hx(-0.5), hy(-0.86), hx(-0.82), hy(-0.26))
            ..close());
        } else {
          // Kurz mit gezackter Stirn.
          schopf(aussen(hutAuf ? 1.12 : 1.26)
            ..lineTo(hx(0.8), hy(-0.26))
            ..lineTo(hx(0.6), hy(-0.56))
            ..lineTo(hx(0.42), hy(-0.44))
            ..lineTo(hx(0.2), hy(-0.62))
            ..lineTo(hx(-0.02), hy(-0.44))
            ..lineTo(hx(-0.26), hy(-0.6))
            ..lineTo(hx(-0.5), hy(-0.4))
            ..lineTo(hx(-0.66), hy(-0.52))
            ..lineTo(hx(-0.82), hy(-0.18))
            ..close());
        }
    }
  }

  /// Kinnlanger Bob zu beiden Seiten des Gesichts.
  void _bob(Canvas c, Offset k, double r, _Pose p, Color f, Paint paint) {
    for (final v in const [-1.0, 1.0]) {
      final fern = p.seiteAbs > 0.3 && v == p.nahSeite;
      if (fern && p.seiteAbs > 0.75) continue;
      final b = Path()
        ..moveTo(k.dx + v * r * 0.8, k.dy - r * 0.5)
        ..quadraticBezierTo(k.dx + v * r * 1.24, k.dy - r * 0.2, k.dx + v * r * 1.12, k.dy + r * (fern ? 0.5 : 0.84))
        ..quadraticBezierTo(k.dx + v * r * 0.84, k.dy + r * (fern ? 0.6 : 0.98), k.dx + v * r * 0.7, k.dy + r * (fern ? 0.4 : 0.66))
        ..quadraticBezierTo(k.dx + v * r * 0.84, k.dy + r * 0.1, k.dx + v * r * 0.72 + p.seite * r * 0.12, k.dy - r * 0.5)
        ..close();
      _umriss(c, b, f, 1.3);
      c.drawPath(b, paint);
    }
  }

  /// Hinterkopf: Ohren, Haar mit Nackenlinie, Wirbel und Strähnen; langes Haar
  /// fällt über den Rücken, der Zopf hängt hinunter.
  void _hinterkopf(Canvas c, Offset k, double r, _Pose p) {
    final a = p.a;
    if (a.frisur == Frisur.peruecke) return _peruecke(c, k, r, p);
    final s = p.seite;
    final f = _stoff(a.haar);
    final haar = _haarfarbe(k, r, f);
    for (final v in const [-1.0, 1.0]) {
      if (p.seiteAbs > 0.45 && v != p.nahSeite) continue;
      final o = Path()..addOval(Rect.fromCenter(center: Offset(k.dx + v * r * 0.94 - s * 0.8, k.dy + r * 0.14), width: 2.4, height: 3.6));
      _umriss(c, o, a.haut, 1.1);
      c.drawPath(o, Paint()..color = shade(a.haut, -0.16));
    }
    final dunkel = _linie(withAlpha(shade(f, -0.5), 0.45), 0.55);
    if (a.frisur == Frisur.glatze) {
      final kranz = Path()
        ..moveTo(k.dx - r * 0.96, k.dy - r * 0.3)
        ..quadraticBezierTo(k.dx, k.dy + r * 0.16, k.dx + r * 0.96, k.dy - r * 0.3)
        ..quadraticBezierTo(k.dx + r * 0.98, k.dy + r * 0.5, k.dx + r * 0.6, k.dy + r * 0.76)
        ..quadraticBezierTo(k.dx, k.dy + r * 0.94, k.dx - r * 0.6, k.dy + r * 0.76)
        ..quadraticBezierTo(k.dx - r * 0.98, k.dy + r * 0.5, k.dx - r * 0.96, k.dy - r * 0.3)
        ..close();
      c.drawPath(kranz, haar);
      c.drawOval(Rect.fromCenter(center: k.translate(-1.8, -r * 0.6), width: 4.8, height: 2.2), Paint()..color = const Color(0x44FFFFFF));
      return;
    }
    final lang = a.frisur == Frisur.lang;
    final bob = a.frisur == Frisur.seitenscheitel && a.weiblich;
    final nacken = k.dy + r * (lang ? 1.95 : bob ? 1.0 : a.frisur == Frisur.locken ? 0.92 : 0.8);
    final nach = lang ? -math.sin(p.walk * 2 + 1.1) * 1.2 * p.move : 0.0;
    final breit = r * (lang ? 1.16 : bob ? 1.12 : 0.86);
    final form = Path()
      ..moveTo(k.dx - r * 1.02, k.dy + r * 0.05)
      ..cubicTo(k.dx - r * 1.16, k.dy - r * 0.8, k.dx - r * 0.7, k.dy - r * 1.24, k.dx, k.dy - r * 1.24)
      ..cubicTo(k.dx + r * 0.7, k.dy - r * 1.24, k.dx + r * 1.16, k.dy - r * 0.8, k.dx + r * 1.02, k.dy + r * 0.05)
      ..quadraticBezierTo(k.dx + r * 1.1, nacken - r * 0.4, k.dx + breit + nach, nacken - 1.4)
      ..quadraticBezierTo(k.dx + nach, nacken + 1.8, k.dx - breit + nach, nacken - 1.4)
      ..quadraticBezierTo(k.dx - r * 1.1, nacken - r * 0.4, k.dx - r * 1.02, k.dy + r * 0.05)
      ..close();
    if (a.frisur == Frisur.locken) {
      for (var i = 0; i < 12; i++) {
        final w = math.pi * (0.9 + i * 0.11);
        form.addOval(Rect.fromCircle(center: k + Offset(math.cos(w) * r * 0.98, math.sin(w) * r * 0.96 - 0.2), radius: 2.7 + (i % 3) * 0.3));
      }
      for (var i = 0; i < 6; i++) {
        form.addOval(Rect.fromCircle(center: Offset(k.dx - r * 0.8 + i * r * 0.32, nacken - 1.6), radius: 2.4));
      }
    }
    _umriss(c, form, f, 1.5);
    c.drawPath(form, haar);
    c.save();
    c.clipPath(form);
    // Wirbel am Scheitel, Strähnen zum Nacken.
    final wirbel = k.translate(s * r * 0.15 + r * 0.1, -r * 0.62);
    for (var i = 0; i < 7; i++) {
      final w = -0.95 + i * 0.32;
      c.drawPath(
        Path()
          ..moveTo(wirbel.dx, wirbel.dy)
          ..quadraticBezierTo(wirbel.dx + math.sin(w) * r * 0.9, wirbel.dy + r * 0.3, k.dx + math.sin(w) * r * 0.95 + nach, nacken - 0.4),
        dunkel,
      );
    }
    c.drawArc(Rect.fromCircle(center: k.translate(-0.8, 0.2), radius: r * 0.95), math.pi * 1.12, math.pi * 0.4, false, _linie(withAlpha(shade(f, 0.6), 0.4), 1.2));
    c.restore();
    if (a.frisur == Frisur.zopf && !a.hochgesteckt) {
      // Geflochtener Zopf den Rücken hinunter.
      final schwung = -math.sin(p.walk * 2 + 1.1) * 1.6 * p.move;
      for (var i = 0; i < 6; i++) {
        final o = Offset(k.dx + s * 0.6 + schwung * (i / 5), nacken + 0.4 + i * 2.7);
        final g = Path()..addOval(Rect.fromCenter(center: o, width: 4.2 - i * 0.3, height: 3.5));
        _umriss(c, g, f, 1.1);
        c.drawPath(g, Paint()..color = shade(f, i.isEven ? 0.08 : -0.08));
      }
    }
  }

  /// Kopfbedeckung; Ursprung ist die Kopfmitte, Maß wie bei Kopfradius 6,8.
  void _hut(Canvas c, _Pose p, Offset k) {
    final a = p.a;
    final col = _stoff(a.hutFarbe);
    final s = p.seite;
    final vorn = p.front > -0.15;

    void krempe(Rect r, Color f) {
      final o = Path()..addOval(r);
      // Schatten der Krempe auf Gesicht und Haar.
      if (vorn) c.drawOval(r.shift(const Offset(0, 1.7)).deflate(1.4), Paint()..color = const Color(0x3C000000));
      _umriss(c, o, f, 1.4);
      c.drawPath(o, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, [shade(f, 0.18), shade(f, -0.22)]));
    }

    void krone(Path form, Color f) {
      final r = form.getBounds();
      _umriss(c, form, f, 1.4);
      c.drawPath(form, Paint()..shader = Gradient.linear(r.centerLeft, r.centerRight, [shade(f, 0.28), f, shade(f, -0.34)], const [0, 0.4, 1]));
    }

    void band(Path form, double y0, double y1, Color f) {
      c.save();
      c.clipPath(form);
      c.drawPath(
        Path()
          ..moveTo(-12, y0)
          ..quadraticBezierTo(0, y0 + 1.6, 12, y0)
          ..lineTo(12, y1)
          ..quadraticBezierTo(0, y1 + 1.6, -12, y1)
          ..close(),
        Paint()..color = f,
      );
      c.restore();
    }

    switch (a.hut) {
      case 'dreispitz':
        _dreispitz(c, p, col);
      case 'pesthut':
        krempe(Rect.fromCenter(center: const Offset(0, -3.2), width: 29, height: 9.4), col);
        final form = Path()
          ..moveTo(-6.6, -3.6)
          ..cubicTo(-6.8, -12.4, 6.8, -12.4, 6.6, -3.6)
          ..quadraticBezierTo(0, -1.6, -6.6, -3.6)
          ..close();
        krone(form, col);
        band(form, -5.6, -3.2, shade(col, 0.3));
      case 'bowler':
        krempe(Rect.fromCenter(center: const Offset(0, -3.6), width: 19, height: 5.2), col);
        final form = Path()
          ..moveTo(-6.6, -3.6)
          ..cubicTo(-7.2, -13.6, 7.2, -13.6, 6.6, -3.6)
          ..quadraticBezierTo(0, -1.6, -6.6, -3.6)
          ..close();
        krone(form, col);
        band(form, -5.6, -3.4, shade(col, -0.5));
        c.drawOval(Rect.fromCenter(center: const Offset(-2.8, -9.0), width: 3.4, height: 2.0), Paint()..color = const Color(0x40FFFFFF));
      case 'fedora':
        c.save();
        c.rotate(s * 0.1);
        final f = a.gewand.guertel && a.gewand.schnitt == Schnitt.mantel ? mix(col, const Color(0xFF5A4632), 0.35) : col;
        krempe(Rect.fromCenter(center: const Offset(0, -3.0), width: 24.5, height: 7.2), f);
        final form = Path()
          ..moveTo(-6.7, -3.4)
          ..cubicTo(-7.0, -8.0, -6.0, -11.6, -3.9, -11.8)
          ..quadraticBezierTo(-1.2, -11.0, 0.2, -9.9)
          ..quadraticBezierTo(1.8, -11.2, 4.1, -11.7)
          ..cubicTo(6.2, -11.4, 7.0, -8.0, 6.7, -3.4)
          ..quadraticBezierTo(0, -1.4, -6.7, -3.4)
          ..close();
        krone(form, f);
        band(form, -5.8, -3.6, shade(f, -0.52));
        c.drawPath(
          Path()
            ..moveTo(-2.6, -11.0)
            ..quadraticBezierTo(0.2, -8.6, 2.8, -10.9),
          _linie(withAlpha(shade(f, -0.6), 0.6), 0.8),
        );
        c.restore();
      case 'strohhut':
        c.save();
        c.rotate(s * 0.08);
        const stroh = Color(0xFFE2C27C);
        krempe(Rect.fromCenter(center: const Offset(0, -2.6), width: 27, height: 8.4), stroh);
        for (final d in const [1.6, 3.2]) {
          c.drawOval(Rect.fromCenter(center: const Offset(0, -2.6), width: 27 - d * 2, height: 8.4 - d * 0.9), _linie(const Color(0x558A6428), 0.45));
        }
        final form = Path()
          ..moveTo(-6.8, -3.0)
          ..cubicTo(-7.0, -11.8, 7.0, -11.8, 6.8, -3.0)
          ..quadraticBezierTo(0, -1.0, -6.8, -3.0)
          ..close();
        krone(form, stroh);
        band(form, -5.6, -3.0, _stoff(a.weiblich ? a.mantel : const Color(0xFF6A3A2A)));
        c.restore();
      case 'tropenhut':
        c.save();
        c.rotate(s * 0.08);
        const leinen = Color(0xFFE4D6B4);
        krempe(Rect.fromCenter(center: const Offset(0, -2.8), width: 23.5, height: 7.6), leinen);
        final form = Path()
          ..moveTo(-7.2, -3.2)
          ..cubicTo(-7.6, -14.0, 7.6, -14.0, 7.2, -3.2)
          ..quadraticBezierTo(0, -1.0, -7.2, -3.2)
          ..close();
        krone(form, leinen);
        band(form, -5.4, -3.2, const Color(0xFFB89A62));
        c.drawPath(
          Path()
            ..moveTo(0, -11.2)
            ..quadraticBezierTo(-0.6, -7.0, 0, -4.2),
          _linie(const Color(0x66705A34), 0.6),
        );
        c.drawCircle(const Offset(0, -11.4), 1.0, Paint()..color = const Color(0xFFB89A62));
        c.restore();
      case 'haube':
        const weiss = Color(0xFFF3EFE7);
        final form = Path()
          ..moveTo(-6.9, -3.6)
          ..cubicTo(-8.6, -12.4, 8.6, -12.4, 6.9, -3.6)
          ..quadraticBezierTo(0, vorn ? -6.4 : 0.4, -6.9, -3.6)
          ..close();
        krone(form, weiss);
        // Rüschen am Rand.
        for (var i = -5; i <= 5; i++) {
          final t = i / 5;
          c.drawCircle(Offset(t * 7.0, (vorn ? -5.2 : -1.6) + (vorn ? 1.6 : -2.0) * t * t), 1.25, Paint()..color = i.isEven ? weiss : const Color(0xFFD9D2C6));
        }
      case 'haartuch':
        final f = _stoff(mix(const Color(0xFFE2D3B2), a.mantel, 0.12));
        final form = Path()
          ..moveTo(-7.7, -1.6)
          ..cubicTo(-9.0, -11.0, 9.0, -11.0, 7.7, -1.6)
          ..quadraticBezierTo(0, vorn ? -5.6 : 3.0, -7.7, -1.6)
          ..close();
        krone(form, f);
        c.drawPath(
          Path()
            ..moveTo(-7.0, -3.4)
            ..quadraticBezierTo(0, -7.4, 7.0, -3.4),
          _linie(withAlpha(shade(f, -0.5), 0.5), 0.6),
        );
        // Knoten: oben auf der Stirn, von hinten im Nacken.
        final o = vorn ? Offset(s * 3.4, -7.6) : const Offset(0, 0.6);
        for (final v in const [-1.0, 1.0]) {
          final zipfel = Path()..addPolygon([o, o.translate(v * 4.2, -2.6), o.translate(v * 3.6, 0.8)], true);
          _umriss(c, zipfel, f, 0.9);
          c.drawPath(zipfel, Paint()..color = shade(f, v < 0 ? 0.12 : -0.1));
        }
        c.drawCircle(o, 1.3, Paint()..color = shade(f, -0.12));
      case 'cap' when a.gewand.robe:
        final f = const Color(0xFFEFE6D2);
        final form = Path()
          ..moveTo(-6.7, -3.4)
          ..quadraticBezierTo(-6.6, -7.4, -5.2, -7.9)
          ..quadraticBezierTo(0, -9.2, 5.2, -7.9)
          ..quadraticBezierTo(6.6, -7.4, 6.7, -3.4)
          ..quadraticBezierTo(0, -1.6, -6.7, -3.4)
          ..close();
        krone(form, f);
        band(form, -4.6, -3.0, _stoff(a.mantel));
      case 'cap':
        final f = mix(col, const Color(0xFF6B5A44), 0.3);
        final verkehrt = a.gewand.kappeVerkehrt;
        if (a.gewand.strickmuetze) {
          final m = Path()
            ..moveTo(-7.4, -2.2)
            ..cubicTo(-8.4, -13.0, 8.4, -13.0, 7.4, -2.2)
            ..quadraticBezierTo(0, 0.0, -7.4, -2.2)
            ..close();
          krone(m, f);
          band(m, -5.0, -1.6, shade(f, -0.18));
          for (var x = -6.0; x <= 6.0; x += 1.5) {
            c.drawLine(Offset(x, -4.4), Offset(x * 1.02, -1.6), _linie(withAlpha(shade(f, -0.5), 0.5), 0.45));
          }
          return;
        }
        final schirmVorn = vorn != verkehrt;
        final dom = Path()
          ..moveTo(-7.3, -2.4)
          ..cubicTo(-8.0, -11.4, 8.0, -11.4, 7.3, -2.4)
          ..quadraticBezierTo(0, -0.6, -7.3, -2.4)
          ..close();
        krone(dom, f);
        c.drawLine(const Offset(0, -9.0), const Offset(0, -1.8), _linie(withAlpha(shade(f, -0.5), 0.5), 0.5));
        c.drawCircle(const Offset(0, -9.1), 1.0, Paint()..color = shade(f, -0.3));
        if (schirmVorn) {
          final d = verkehrt ? -s : s;
          final seitlich = p.seiteAbs > 0.5;
          final schirm = Rect.fromCenter(center: Offset(d * 6.0, -1.9 + (seitlich ? 0 : 0.4)), width: seitlich ? 10 : 13.4, height: 3.8);
          if (vorn) c.drawOval(schirm.shift(const Offset(0, 1.3)).deflate(0.8), Paint()..color = const Color(0x38000000));
          final o = Path()..addOval(schirm);
          _umriss(c, o, f, 1.2);
          c.drawPath(o, Paint()..shader = Gradient.linear(schirm.topLeft, schirm.bottomRight, [shade(f, -0.1), shade(f, -0.4)]));
        }
      case 'bun':
        final f = _stoff(a.haar);
        final o = Offset(-s * 3.0, -9.4);
        final knoten = Path()..addOval(Rect.fromCenter(center: o, width: 8.4, height: 7.2));
        _umriss(c, knoten, f, 1.4);
        c.drawPath(knoten, Paint()..shader = Gradient.linear(o.translate(-4, -3), o.translate(4, 3), [shade(f, 0.3), f, shade(f, -0.3)], const [0, 0.45, 1]));
        c.drawArc(Rect.fromCenter(center: o, width: 5.0, height: 4.0), 2.6, 3.6, false, _linie(withAlpha(shade(f, -0.5), 0.55), 0.6));
        c.drawArc(Rect.fromCenter(center: o.translate(0.6, 0.6), width: 2.4, height: 1.8), 0.2, 3.8, false, _linie(withAlpha(shade(f, 0.5), 0.45), 0.6));
      case 'top':
        krempe(Rect.fromCenter(center: const Offset(0, -4.2), width: 18.5, height: 5.0), col);
        final form = Path()
          ..moveTo(-5.8, -4.4)
          ..quadraticBezierTo(-5.4, -11, -6.2, -18.2)
          ..quadraticBezierTo(0, -20.4, 6.2, -18.2)
          ..quadraticBezierTo(5.4, -11, 5.8, -4.4)
          ..quadraticBezierTo(0, -2.6, -5.8, -4.4)
          ..close();
        krone(form, col);
        band(form, -8.0, -5.6, mix(shade(col, -0.45), const Color(0xFF7A1E28), 0.5));
        final deckel = Path()..addOval(Rect.fromCenter(center: const Offset(0, -18.2), width: 12.4, height: 3.2));
        c.drawPath(deckel, Paint()..color = shade(col, 0.2));
        c.drawLine(const Offset(-3.8, -16), const Offset(-3.4, -9.4), _linie(const Color(0x3CFFFFFF), 1.0));
      case 'beret':
        c.save();
        c.translate(-s * 1.2 + 1.2, -5.4);
        c.rotate(-s * 0.22 + 0.2);
        final f = mix(col, const Color(0xFF7A2030), 0.3);
        final form = Path()
          ..moveTo(-6.6, 2.0)
          ..cubicTo(-11.0, -3.4, -3.0, -6.0, 2.0, -5.0)
          ..cubicTo(9.6, -4.2, 11.0, 1.0, 6.8, 2.4)
          ..quadraticBezierTo(0, 4.0, -6.6, 2.0)
          ..close();
        krone(form, f);
        c.drawLine(const Offset(0.6, -5.0), const Offset(1.2, -6.8), _linie(_rand(f), 1.1));
        c.drawPath(
          Path()
            ..moveTo(-6.4, 1.8)
            ..quadraticBezierTo(0, 3.8, 6.6, 2.2),
          _linie(shade(f, -0.4), 1.3),
        );
        c.restore();
      case 'cloche':
        final f = mix(col, const Color(0xFF5A3A4A), 0.3);
        final form = Path()
          ..moveTo(-8.4, 0.4)
          ..cubicTo(-8.6, -6.0, -7.4, -11.6, 0, -11.4)
          ..cubicTo(7.4, -11.6, 8.6, -6.0, 8.4, 0.4)
          ..quadraticBezierTo(0, vorn ? -2.6 : 2.2, -8.4, 0.4)
          ..close();
        krone(form, f);
        band(form, -4.6, -2.8, const Color(0xFFC49C5C));
        final bluete = Offset(s > 0.3 ? -5.4 : 5.4, -3.6);
        for (var i = 0; i < 5; i++) {
          final w = i * math.pi * 2 / 5;
          c.drawCircle(bluete + Offset(math.cos(w) * 1.4, math.sin(w) * 1.4), 1.1, Paint()..color = const Color(0xFFD9B374));
        }
        c.drawCircle(bluete, 0.8, Paint()..color = const Color(0xFF7A5228));
      case 'kopftuch':
        _kopftuch(c, _stoff(a.hutFarbe), p);
      default:
        break;
    }
  }

  /// Kopftuch: umschließt Kopf und Hals, das Gesicht bleibt frei, fällt bis auf die Schultern.
  void _kopftuch(Canvas c, Color col, _Pose p) {
    const r = 6.8;
    final s = p.seite;
    final tuch = Paint()..shader = Gradient.linear(const Offset(-r, -r), const Offset(r, r * 1.6), [shade(col, 0.24), col, shade(col, -0.3)], const [0, 0.45, 1]);
    final aussen = Path()
      ..moveTo(-r - 0.5, r + 3.2)
      ..cubicTo(-r - 0.9, r * 0.9, -r - 2.6, -r - 2.0, -s * 0.8, -r - 1.7)
      ..cubicTo(r + 2.6, -r - 2.0, r + 0.9, r * 0.9, r + 0.5, r + 3.2)
      ..quadraticBezierTo(s * 2, r + 6.6, -r - 0.5, r + 3.2)
      ..close();
    final falte = _linie(withAlpha(shade(col, -0.5), 0.55), 0.65), licht = _linie(withAlpha(shade(col, 0.6), 0.4), 0.7);
    _umriss(c, aussen, col, 1.4);
    if (p.front < -0.1) {
      c.drawPath(aussen, tuch);
      c.save();
      c.clipPath(aussen);
      // Von hinten: Falten zum Knoten im Nacken, das Ende fällt auf den Rücken.
      for (final x in const [-0.9, -0.45, 0.0, 0.45, 0.9]) {
        c.drawPath(
          Path()
            ..moveTo(x * r * 0.7, -r * 1.0)
            ..quadraticBezierTo(x * r * 1.2, r * 0.2, x * 1.6, r * 0.78),
          x == 0.0 ? licht : falte,
        );
      }
      c.drawPath(
        Path()
          ..moveTo(-2.0, r * 0.8)
          ..quadraticBezierTo(-4.6, r * 1.3, -5.0, r + 6)
          ..moveTo(2.0, r * 0.8)
          ..quadraticBezierTo(4.6, r * 1.3, 5.0, r + 6),
        falte,
      );
      c.restore();
      final knoten = Path()..addOval(Rect.fromCenter(center: const Offset(0, r * 0.78), width: 4.8, height: 3.4));
      _umriss(c, knoten, col, 0.9);
      c.drawPath(knoten, Paint()..color = shade(col, 0.02));
      return;
    }
    final gx = s * 2.6;
    final gesicht = Path()..addOval(Rect.fromCenter(center: Offset(gx, 0.5), width: r * (1.2 + 0.36 * p.front.clamp(0.0, 1.0)), height: r * 1.74));
    // Gerade-Ungerade statt Pfaddifferenz: im Web zuverlässig.
    final flaeche = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(aussen, Offset.zero)
      ..addPath(gesicht, Offset.zero);
    c.drawPath(flaeche, tuch);
    c.drawPath(gesicht, _linie(shade(col, -0.38), 0.9));
    // Untertuch als schmaler Rand und Falten unter dem Kinn.
    c.drawArc(gesicht.getBounds().inflate(0.9), math.pi * 1.1, math.pi * 0.8, false, licht);
    for (final (x0, x1, y) in const [(-6.4, 4.6, 0.0), (-5.6, 6.2, 2.2), (6.6, -3.6, 1.2)]) {
      c.drawPath(
        Path()
          ..moveTo(x0, r * 0.7 + y)
          ..quadraticBezierTo(gx * 0.6, r * 1.42 + y, x1, r * 1.12 + y),
        falte,
      );
    }
    c.drawPath(
      Path()
        ..moveTo(-r - 0.4, -1.0)
        ..quadraticBezierTo(-r * 0.7, -r * 1.1, 0.4, -r - 0.2),
      licht,
    );
  }
}
