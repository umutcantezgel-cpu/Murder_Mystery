part of 'ding_painter.dart';

/// Dinge aus Ausgrabung, Zeltlager und Studio-Requisite.
extension _Grabung on DingPainter {
  static const _sandstein = Color(0xFFC4A676);
  static const _sand = Color(0xFFD8B87E);
  static const _kiste = Color(0xFFA87F4C);
  static const _siegelrot = Color(0xFFA8322B);
  static const _sack = Color(0xFFBFA273);

  bool grabung(IsoPen pen, PropDef p, Color? farbe, Rng rng) {
    switch (p.gestalt) {
      case 'steinkasten':
        _steinkasten(pen, rng);
      case 'steinwaechter':
        _steinwaechter(pen);
      case 'steintuer':
        _steintuer(pen, rng);
      case 'bildwand':
        _bildwand(pen, rng);
      case 'feldtelefon':
        _tischchen(pen);
        _feldtelefon(pen);
      case 'grammophon':
        _grammophon(pen);
      case 'sandsieb':
        _sandsieb(pen, rng);
      case 'schubkarre':
        _schubkarre(pen, rng);
      case 'schuttwagen':
        _schuttwagen(pen, rng);
      case 'zeichentisch':
        _zeichentisch(pen);
      case 'teppichrolle':
        _teppichrolle(pen);
      case 'packstroh':
        _packstroh(pen, rng);
      case 'schachtisch':
        _schachtisch(pen);
      case 'hutschachtel':
        _hutschachtel(pen);
      case 'standspiegel':
        _standspiegel(pen);
      case 'saecke':
        _saecke(pen);
      case 'futtertrog':
        _futtertrog(pen, rng);
      case 'kartenroehren':
        _kartenroehren(pen, rng);
      case 'korb':
        _korb(pen);
      case 'eimer':
        _eimer(pen);
      case 'wegweiser':
        _wegweiser(pen);
      case 'samtkissen':
        _samtkissen(pen);
      case 'sitzkissen':
        _sitzkissen(pen, farbe ?? const [Color(0xFF9A3B4A), Color(0xFF2F6F7A), Color(0xFFB5762E)][(p.x + p.y) % 3]);
      case 'teekiste':
        _teekiste(pen);
      case 'schlaflager':
        _schlaflager(pen);
      case 'zeitungen':
        _zeitungen(pen, rng);
      case 'tuchkasten':
        _tuchkasten(pen);
      case 'werkbank':
        _werkbank(pen);
      case 'waeschemast':
        _waeschemast(pen);
      case 'akazie':
        _akazie(pen, rng);
      case 'kieskiste':
        _kieskiste(pen, rng);
      case 'geraeuschtisch':
        _tischkasten(pen);
        _geraeusche(pen, p.x.isOdd);
      case 'frisierstuhl':
        _frisierstuhl(pen);
      default:
        return false;
    }
    return true;
  }

  /// Offener Steinkasten; der Deckel lehnt schräg an der Seite.
  void _steinkasten(IsoPen pen, Rng rng) {
    pen.box(0.02, 0.1, 0.98, 0.86, 0, 0.08, shade(_sandstein, -0.16));
    pen.box(0.06, 0.14, 0.94, 0.82, 0.08, 0.5, _sandstein, drawTop: false);
    // Rand und dunkler, leerer Innenraum
    pen.topRect(0.06, 0.14, 0.94, 0.82, 0.5, pen.fill(shade(_sandstein, 0.2)));
    pen.topRect(0.14, 0.22, 0.86, 0.74, 0.501, pen.fill(const Color(0xFF2A2018)));
    pen.poly([pen.p(0.14, 0.22, 0.5), pen.p(0.86, 0.22, 0.5), pen.p(0.86, 0.34, 0.36), pen.p(0.14, 0.34, 0.36)], pen.fill(shade(_sandstein, -0.45)));
    pen.onFront(0.82, () {
      final c = pen.c;
      final l = _strich(withAlpha(shade(_sandstein, -0.5), 0.8), 0.014);
      for (final z in const [0.13, 0.44]) {
        c.drawLine(Offset(0.08, z), Offset(0.92, z), l);
      }
      // Fries aus Lotosblüten
      for (var i = 0; i < 6; i++) {
        final u = 0.16 + i * 0.136;
        c.drawLine(Offset(u, 0.16), Offset(u, 0.28), l);
        for (final s in const [-1.0, 0.0, 1.0]) {
          c.drawLine(Offset(u, 0.28), Offset(u + s * 0.042, 0.38), _strich(s == 0 ? const Color(0xFFB4622F) : const Color(0xFF2F6F7A), 0.022));
        }
      }
    });
    // Deckelplatte schräg über der hinteren Ecke
    final d = [pen.p(0.0, 0.02, 0.58), pen.p(0.62, 0.0, 0.62), pen.p(0.74, 0.34, 0.56), pen.p(0.1, 0.38, 0.52)];
    pen.poly([for (final o in d) o.translate(1.5, 4)], pen.fill(withAlpha(DingPainter._black, 0.3)));
    pen.poly([d[3], d[2], d[2].translate(0, 3.4), d[3].translate(0, 3.4)], pen.fill(shade(_sandstein, -0.2)));
    pen.poly([d[2], d[1], d[1].translate(0, 3.4), d[2].translate(0, 3.4)], pen.fill(shade(_sandstein, -0.36)));
    pen.poly(d, Paint()..shader = Gradient.linear(d[0], d[2], [shade(_sandstein, 0.28), shade(_sandstein, 0.06)]));
    pen.c.drawPath(Path()..addPolygon([Offset.lerp(d[0], d[1], 0.6)!, Offset.lerp(d[1], d[3], 0.45)!, Offset.lerp(d[3], d[2], 0.7)!], false), pen.stroke(withAlpha(shade(_sandstein, -0.6), 0.6), 0.8));
  }

  /// Steinerner Wächter mit Kopftuch und gekreuzten Armen.
  void _steinwaechter(IsoPen pen) {
    const s = _sandstein;
    pen.box(0.14, 0.14, 0.86, 0.86, 0, 0.14, shade(s, -0.14));
    pen.box(0.2, 0.2, 0.8, 0.8, 0.14, 0.2, shade(s, 0.02));
    // Rückenpfeiler
    pen.box(0.27, 0.24, 0.73, 0.42, 0.2, 1.36, shade(s, -0.12));
    for (var i = 0; i <= 6; i++) {
      pen.onFront(0.42 + i * 0.03, () {
        // Breit und wuchtig: um die Mitte gestreckt.
        pen.c.translate(0.5, 0);
        pen.c.scale(1.3, 1);
        pen.c.translate(-0.5, 0);
        _waechterform(pen.c, i == 6, shade(s, i == 6 ? 0.04 : -0.22));
      });
    }
  }

  void _waechterform(Canvas c, bool vorn, Color s) {
    final f = Paint()..color = s;
    if (vorn) f.shader = Gradient.linear(const Offset(0.28, 0), const Offset(0.72, 0), [shade(s, 0.2), s, shade(s, -0.3)], const [0, 0.5, 1]);
    final form = Path()
      ..addRect(const Rect.fromLTRB(0.37, 0.2, 0.485, 0.58))
      ..addRect(const Rect.fromLTRB(0.515, 0.2, 0.63, 0.58))
      ..addPolygon(const [Offset(0.34, 0.5), Offset(0.66, 0.5), Offset(0.62, 0.78), Offset(0.38, 0.78)], true)
      ..addPolygon(const [Offset(0.38, 0.74), Offset(0.62, 0.74), Offset(0.71, 1.08), Offset(0.29, 1.08)], true);
    c.drawPath(form, f);
    // Kopf mit Kopftuch
    final tuch = Path()
      ..moveTo(0.4, 1.36)
      ..quadraticBezierTo(0.5, 1.46, 0.6, 1.36)
      ..lineTo(0.68, 1.02)
      ..lineTo(0.58, 1.02)
      ..lineTo(0.57, 1.12)
      ..lineTo(0.43, 1.12)
      ..lineTo(0.42, 1.02)
      ..lineTo(0.32, 1.02)
      ..close();
    c.drawPath(tuch, vorn ? (Paint()..color = shade(s, -0.08)) : f);
    if (!vorn) return;
    final l = _strich(withAlpha(shade(s, -0.55), 0.75), 0.014);
    for (final (a, b) in const [(0.37, 0.355), (0.4, 0.39), (0.63, 0.645), (0.6, 0.61)]) {
      c.drawLine(Offset(a, 1.3), Offset(b, 1.05), l);
    }
    c.drawOval(const Rect.fromLTRB(0.425, 1.12, 0.575, 1.35), Paint()..color = shade(s, 0.16));
    c.drawLine(const Offset(0.455, 1.255), const Offset(0.485, 1.255), l);
    c.drawLine(const Offset(0.515, 1.255), const Offset(0.545, 1.255), l);
    c.drawLine(const Offset(0.475, 1.17), const Offset(0.525, 1.17), l);
    c.drawRect(const Rect.fromLTRB(0.482, 1.05, 0.518, 1.13), Paint()..color = shade(s, -0.2));
    // Halskragen, gekreuzte Arme, Schurz
    c.drawArc(const Rect.fromLTRB(0.33, 0.94, 0.67, 1.14), math.pi, math.pi, false, _strich(const Color(0xFF2F6F7A), 0.03));
    c.drawArc(const Rect.fromLTRB(0.36, 0.98, 0.64, 1.12), math.pi, math.pi, false, _strich(const Color(0xFFB4622F), 0.022));
    for (final v in const [-1.0, 1.0]) {
      c.drawLine(Offset(0.5 + v * 0.19, 0.98), Offset(0.5 + v * 0.17, 0.82), _strich(shade(s, 0.02), 0.075));
      c.drawLine(Offset(0.5 + v * 0.17, 0.83), Offset(0.5 - v * 0.09, 0.93), _strich(shade(s, v > 0 ? 0.14 : 0.06), 0.07));
    }
    for (final u in const [0.42, 0.46, 0.5, 0.54, 0.58]) {
      c.drawLine(Offset(u, 0.52), Offset(0.5 + (u - 0.5) * 0.75, 0.75), l);
    }
    c.drawLine(const Offset(0.38, 0.755), const Offset(0.62, 0.755), _strich(const Color(0xFFB4622F), 0.03));
  }

  /// Steintür im Rahmen, mit Schnur und rotem Siegel.
  void _steintuer(IsoPen pen, Rng rng) {
    const s = _sandstein;
    pen.box(0.0, 0.2, 1.0, 0.7, 0, 1.42, shade(s, -0.1));
    pen.quader(0.0, 0.2, 1.0, 0.7, 0, 1.4, shade(s, -0.1), rng, lage: 0.28, stein: 0.4);
    pen.box(-0.04, 0.16, 1.04, 0.76, 1.42, 1.54, shade(s, 0.08), edge: withAlpha(shade(s, 0.5), 0.6));
    pen.onFront(0.76, () {
      // Geflügelte Sonne im Sturz
      final c = pen.c;
      c.drawCircle(const Offset(0.5, 1.48), 0.036, Paint()..color = const Color(0xFFB4622F));
      for (final v in const [-1.0, 1.0]) {
        c.drawPath(Path()..addPolygon([Offset(0.5 + v * 0.05, 1.5), Offset(0.5 + v * 0.36, 1.505), Offset(0.5 + v * 0.26, 1.455), Offset(0.5 + v * 0.05, 1.465)], true), Paint()..color = const Color(0xFF2F6F7A));
      }
    });
    pen.onFront(0.7, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.12, 0, 0.88, 1.32), Paint()..color = shade(s, -0.5));
      c.drawRect(const Rect.fromLTRB(0.16, 0, 0.84, 1.28), Paint()..shader = Gradient.linear(const Offset(0.16, 1.28), const Offset(0.84, 0), [shade(s, 0.24), shade(s, -0.1)]));
      c.drawLine(const Offset(0.5, 0), const Offset(0.5, 1.28), _strich(shade(s, -0.55), 0.022));
      for (final u in const [0.41, 0.59]) {
        c.drawCircle(Offset(u, 0.68), 0.032, Paint()..color = DingPainter._brass);
      }
      // Schnur in Achterschlingen, darüber das Siegel
      final schnur = _strich(const Color(0xFFD9C49A), 0.02);
      c.drawLine(const Offset(0.41, 0.7), const Offset(0.59, 0.66), schnur);
      c.drawLine(const Offset(0.41, 0.66), const Offset(0.59, 0.7), schnur);
      c.drawLine(const Offset(0.52, 0.66), const Offset(0.54, 0.46), schnur);
      final siegel = Path();
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6, r = i.isEven ? 0.1 : 0.087;
        final o = Offset(0.5 + math.cos(a) * r, 0.68 + math.sin(a) * r);
        i == 0 ? siegel.moveTo(o.dx, o.dy) : siegel.lineTo(o.dx, o.dy);
      }
      c.drawPath((siegel..close()).shift(const Offset(0.012, -0.015)), Paint()..color = withAlpha(DingPainter._black, 0.4));
      c.drawPath(siegel, Paint()..shader = Gradient.radial(const Offset(0.47, 0.72), 0.14, [shade(_siegelrot, 0.4), _siegelrot, shade(_siegelrot, -0.3)], const [0, 0.5, 1]));
      c.drawCircle(const Offset(0.5, 0.68), 0.06, _strich(shade(_siegelrot, -0.45), 0.012));
      // Falke als Bild im Siegel
      c.drawPath(Path()..addPolygon(const [Offset(0.475, 0.72), Offset(0.52, 0.7), Offset(0.53, 0.64), Offset(0.49, 0.65)], true), Paint()..color = shade(_siegelrot, -0.45));
    });
  }

  /// Wandplatte mit gemalten Bildern: Auge, Vögel, Wellen.
  void _bildwand(IsoPen pen, Rng rng) {
    const s = _sandstein;
    pen.box(0.0, 0.2, 1.0, 0.6, 0, 0.12, shade(s, -0.2));
    pen.box(0.04, 0.24, 0.96, 0.54, 0.12, 1.42, s, edge: withAlpha(shade(s, 0.5), 0.5));
    pen.onFront(0.54, () {
      final c = pen.c;
      const ocker = Color(0xFFB4622F), blau = Color(0xFF2F6F7A), braun = Color(0xFF4A3524);
      c.drawRect(const Rect.fromLTRB(0.1, 0.2, 0.9, 1.34), Paint()..color = shade(s, 0.16));
      c.drawRect(const Rect.fromLTRB(0.1, 0.2, 0.9, 1.34), _strich(shade(s, -0.4), 0.02));
      // Großes Auge
      final auge = Path()
        ..moveTo(0.22, 1.1)
        ..quadraticBezierTo(0.5, 1.3, 0.78, 1.1)
        ..quadraticBezierTo(0.5, 0.96, 0.22, 1.1)
        ..close();
      c.drawPath(auge, Paint()..color = const Color(0xFFF1E6CC));
      c.drawPath(auge, _strich(braun, 0.026));
      c.drawCircle(const Offset(0.5, 1.115), 0.062, Paint()..color = blau);
      c.drawCircle(const Offset(0.5, 1.115), 0.03, Paint()..color = braun);
      c.drawPath(
          Path()
            ..moveTo(0.46, 1.0)
            ..quadraticBezierTo(0.46, 0.88, 0.62, 0.86),
          _strich(braun, 0.024));
      // Zwei Vögel, Schlange, Wellen
      for (final (u, v) in const [(0.27, 1.0), (0.7, -1.0)]) {
        c.drawPath(Path()..addPolygon([Offset(u - v * 0.1, 0.72), Offset(u + v * 0.05, 0.79), Offset(u + v * 0.1, 0.75), Offset(u + v * 0.02, 0.66)], true), Paint()..color = ocker);
        c.drawLine(Offset(u, 0.67), Offset(u, 0.59), _strich(braun, 0.016));
        c.drawCircle(Offset(u + v * 0.075, 0.79), 0.022, Paint()..color = braun);
      }
      final schlange = Path()..moveTo(0.18, 0.47);
      for (var i = 0; i < 4; i++) {
        schlange.quadraticBezierTo(0.18 + i * 0.16 + 0.08, i.isEven ? 0.58 : 0.38, 0.18 + (i + 1) * 0.16, 0.47);
      }
      c.drawPath(schlange, _strich(const Color(0xFF6F7F3A), 0.03));
      for (final z in const [0.27, 0.33]) {
        final w = Path()..moveTo(0.16, z);
        for (var i = 1; i <= 12; i++) {
          w.lineTo(0.16 + i * 0.057, z + (i.isOdd ? 0.026 : 0));
        }
        c.drawPath(w, _strich(blau, 0.014));
      }
      for (final (u, z) in const [(0.86, 1.28), (0.14, 0.26), (0.83, 0.5)]) {
        c.drawOval(Rect.fromCenter(center: Offset(u, z), width: 0.1, height: 0.07), Paint()..color = shade(s, -0.18));
      }
    });
  }

  void _feldtelefon(IsoPen pen) {
    const leder = Color(0xFF6B4A2C);
    const z = 0.45;
    pen.box(0.24, 0.28, 0.72, 0.66, z, z + 0.18, leder, edge: withAlpha(const Color(0xFFD9B98A), 0.6));
    pen.onFront(0.66, () {
      final c = pen.c;
      c.drawRect(const Rect.fromLTRB(0.28, z + 0.03, 0.68, z + 0.15), Paint()..color = DingPainter._dunkel);
      for (final u in const [0.36, 0.44]) {
        c.drawCircle(Offset(u, z + 0.09), 0.026, Paint()..color = DingPainter._brass);
      }
      c.drawCircle(const Offset(0.58, z + 0.09), 0.036, _strich(DingPainter._chrom, 0.014));
    });
    // Hörer oben, Kurbel an der Seite, Kabel bis zum Boden
    final a = pen.p(0.3, 0.44, z + 0.24), b = pen.p(0.66, 0.5, z + 0.24);
    pen.c.drawLine(a, b, pen.stroke(DingPainter._dunkel, 2.6));
    for (final o in [a, b]) {
      pen.c.drawOval(Rect.fromCenter(center: o.translate(0, 1.2), width: 6, height: 4.6), pen.fill(DingPainter._dunkel));
      pen.c.drawOval(Rect.fromCenter(center: o.translate(-0.8, 0.2), width: 2.6, height: 1.4), pen.fill(withAlpha(DingPainter._white, 0.35)));
    }
    final k = pen.p(pen.sideU(0.24, 0.72), 0.48, z + 0.1);
    final r = pen.east ? -1.0 : 1.0;
    pen.c.drawPath(Path()..addPolygon([k, k.translate(3.4 * r, -1.6), k.translate(3.4 * r, -6)], false), pen.stroke(DingPainter._chrom, 1.4));
    pen.c.drawPath(
        Path()
          ..moveTo(b.dx, b.dy + 2)
          ..quadraticBezierTo(b.dx + 7, b.dy + 12, pen.p(0.84, 0.89, 0.3).dx, pen.p(0.84, 0.89, 0.3).dy)
          ..lineTo(pen.p(0.84, 0.92, 0).dx, pen.p(0.84, 0.92, 0).dy),
        pen.stroke(const Color(0xFF2B2622), 1));
  }

  /// Trichtergrammophon auf einem Schränkchen.
  void _grammophon(IsoPen pen) {
    final holz = shade(pal.wood, 0.04);
    pen.box(0.16, 0.18, 0.84, 0.8, 0, 0.46, holz);
    pen.onFront(0.8, () {
      final c = pen.c;
      for (final (l, r) in const [(0.2, 0.49), (0.51, 0.8)]) {
        c.drawRect(Rect.fromLTRB(l, 0.06, r, 0.4), Paint()..color = shade(holz, 0.1));
        c.drawRect(Rect.fromLTRB(l + 0.05, 0.11, r - 0.05, 0.35), Paint()..color = shade(holz, -0.16));
      }
      c.drawCircle(const Offset(0.46, 0.24), 0.016, Paint()..color = DingPainter._brass);
      c.drawCircle(const Offset(0.54, 0.24), 0.016, Paint()..color = DingPainter._brass);
    });
    pen.box(0.13, 0.15, 0.87, 0.83, 0.46, 0.5, shade(holz, 0.14), edge: withAlpha(shade(holz, 0.5), 0.6));
    pen.box(0.24, 0.28, 0.76, 0.72, 0.5, 0.6, shade(holz, -0.08), edge: withAlpha(DingPainter._brass, 0.8));
    pen.oval(0.48, 0.52, 0.605, 0.2, pen.fill(DingPainter._dunkel));
    pen.oval(0.48, 0.52, 0.607, 0.13, pen.stroke(withAlpha(DingPainter._white, 0.2), 0.7));
    pen.oval(0.48, 0.52, 0.608, 0.06, pen.fill(_siegelrot));
    // Trichter: Hals vom Gehäuse hoch, Blüte nach vorn
    final hals = pen.p(0.72, 0.36, 0.62), knie = pen.p(0.72, 0.3, 0.92);
    pen.c.drawPath(
        Path()
          ..moveTo(hals.dx, hals.dy)
          ..quadraticBezierTo(knie.dx + (pen.east ? -4 : 4), knie.dy + 4, knie.dx, knie.dy - 4),
        pen.stroke(DingPainter._brass, 2.6));
    final s = pen.east ? 1.0 : -1.0;
    final m = knie.translate(s * 7, -5);
    const bl = Color(0xFFD9A93E);
    pen.c.drawPath(
        Path()
          ..moveTo(knie.dx - s * 1.5, knie.dy - 6)
          ..quadraticBezierTo(m.dx - s * 4, m.dy - 8, m.dx - s * 1, m.dy - 12)
          ..lineTo(m.dx + s * 3, m.dy + 11)
          ..quadraticBezierTo(m.dx - s * 4, m.dy + 5, knie.dx + s * 1, knie.dy - 1)
          ..close(),
        pen.fill(shade(bl, -0.3)));
    pen.c.save();
    pen.c.translate(m.dx + s * 1.5, m.dy);
    pen.c.rotate(s * -0.18);
    const oeff = Rect.fromLTRB(-7.4, -12, 7.4, 12);
    pen.c.drawOval(oeff, Paint()..shader = Gradient.radial(Offset(-s * 2, -1), 13, [shade(bl, -0.7), shade(bl, -0.25), shade(bl, 0.22)], const [0, 0.45, 1]));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + 0.2;
      pen.c.drawLine(Offset(-s * 2 + math.cos(a) * 1.6, -1 + math.sin(a) * 2.6), Offset(math.cos(a) * 7.2, math.sin(a) * 11.7), pen.stroke(withAlpha(shade(bl, -0.55), 0.6), 0.7));
    }
    pen.c.drawOval(oeff, pen.stroke(shade(bl, 0.45), 1.2));
    pen.c.restore();
  }

  void _sandhaufen(IsoPen pen, double u, double v, double r, double z0, double hoch, Color f, Rng rng) {
    final m = pen.p(u, v, z0);
    final w = r * IsoPen.rx, h = hoch * Iso.unitZ;
    final form = Path()
      ..moveTo(m.dx - w, m.dy)
      ..quadraticBezierTo(m.dx - w * 0.35, m.dy - h * 0.9, m.dx - w * 0.04, m.dy - h)
      ..quadraticBezierTo(m.dx + w * 0.4, m.dy - h * 0.8, m.dx + w, m.dy)
      ..arcToPoint(Offset(m.dx - w, m.dy), radius: Radius.elliptical(w, w / 2))
      ..close();
    pen.c.drawPath(form, Paint()..shader = Gradient.linear(m.translate(-w * 0.7, -h), m.translate(w * 0.8, 2), [shade(f, 0.24), f, shade(f, -0.36)], const [0, 0.45, 1]));
    pen.c.save();
    pen.c.clipPath(form);
    for (var i = 0; i < 26; i++) {
      final o = m.translate((rng.nextDouble() - 0.5) * 2 * w, w / 2 - rng.nextDouble() * (h + w / 2));
      pen.c.drawCircle(o, 0.5 + rng.nextDouble() * 0.5, pen.fill(withAlpha(shade(f, rng.chance(0.5) ? 0.35 : -0.4), 0.6)));
    }
    pen.c.restore();
  }

  /// Schräg gestelltes Sieb mit Sandhaufen darunter.
  void _sandsieb(IsoPen pen, Rng rng) {
    const holz = Color(0xFF9C7446);
    _sandhaufen(pen, 0.5, 0.46, 0.4, 0, 0.3, _sand, rng);
    for (final u in const [0.1, 0.9]) {
      pen.c.drawLine(pen.p(u, 0.08, 0), pen.p(u, 0.34, 0.94), pen.stroke(shade(holz, -0.25), 2.6));
    }
    final ol = pen.p(0.06, 0.22, 0.98), or = pen.p(0.94, 0.22, 0.98), ur = pen.p(0.94, 0.94, 0.14), ul = pen.p(0.06, 0.94, 0.14);
    pen.poly([ol, or, ur, ul], pen.fill(withAlpha(const Color(0xFF5A5348), 0.5)));
    final draht = pen.stroke(withAlpha(const Color(0xFFD5D2C6), 0.55), 0.6);
    for (var i = 1; i < 12; i++) {
      pen.c.drawLine(Offset.lerp(ol, or, i / 12)!, Offset.lerp(ul, ur, i / 12)!, draht);
      pen.c.drawLine(Offset.lerp(ol, ul, i / 12)!, Offset.lerp(or, ur, i / 12)!, draht);
    }
    // Rutschender Sand auf dem Sieb
    for (var i = 0; i < 40; i++) {
      final t = 0.35 + 0.6 * math.sqrt(rng.nextDouble()), q = 0.12 + rng.nextDouble() * 0.76;
      pen.c.drawCircle(Offset.lerp(Offset.lerp(ol, or, q)!, Offset.lerp(ul, ur, q)!, t)!, 0.8 + rng.nextDouble() * 0.7, pen.fill(shade(_sand, (rng.nextDouble() - 0.4) * 0.4)));
    }
    final rahmen = pen.stroke(holz, 3.2);
    final umriss = Path()..addPolygon([ol, or, ur, ul], true);
    pen.c.drawPath(umriss, rahmen);
    pen.c.drawPath(umriss.shift(const Offset(-0.5, -0.9)), pen.stroke(withAlpha(shade(holz, 0.5), 0.7), 0.8));
  }

  void _schubkarre(IsoPen pen, Rng rng) {
    const holz = Color(0xFF8E6B42), eisen = Color(0xFF5B6066);
    // Rad vorn links, zwei Stützen, Holme nach hinten rechts
    pen.onFront(0.5, () {
      pen.c.drawCircle(const Offset(0.13, 0.14), 0.13, _strich(DingPainter._dunkel, 0.045));
      pen.c.drawCircle(const Offset(0.13, 0.14), 0.03, Paint()..color = eisen);
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 4;
        pen.c.drawLine(Offset(0.13 - math.cos(a) * 0.12, 0.14 - math.sin(a) * 0.12), Offset(0.13 + math.cos(a) * 0.12, 0.14 + math.sin(a) * 0.12), _strich(eisen, 0.016));
      }
    });
    for (final v in const [0.28, 0.72]) {
      pen.c.drawLine(pen.p(0.13, 0.5, 0.14), pen.p(1.02, v, 0.34), pen.stroke(holz, 2.6));
      pen.c.drawLine(pen.p(0.7, v, 0.28), pen.p(0.74, v, 0), pen.stroke(eisen, 2));
    }
    // Wanne, oben weiter als unten
    List<Offset> ring(double d, double z) => [pen.p(0.26 - d, 0.26 - d, z), pen.p(0.76 + d, 0.26 - d, z), pen.p(0.76 + d, 0.74 + d, z), pen.p(0.26 - d, 0.74 + d, z)];
    final u = ring(-0.02, 0.24), o = ring(0.07, 0.46);
    pen.poly(o, pen.fill(shade(eisen, -0.4)));
    _sandhaufen(pen, 0.51, 0.48, 0.36, 0.44, 0.26, _sand, rng);
    final seite = pen.east ? (0, 3) : (1, 2);
    pen.poly([o[seite.$1], o[seite.$2], u[seite.$2], u[seite.$1]], pen.fill(shade(eisen, -0.18)));
    pen.poly([o[3], o[2], u[2], u[3]], pen.fill(shade(eisen, 0.12)));
    pen.c.drawPath(Path()..addPolygon([o[pen.east ? 0 : 1], o[pen.east ? 3 : 2], o[pen.east ? 2 : 3]], false), pen.stroke(shade(eisen, 0.45), 1.3));
  }

  void _schuttwagen(IsoPen pen, Rng rng) {
    const eisen = Color(0xFF6C5A4A);
    for (final v in const [0.3, 0.8]) {
      for (final u in const [0.26, 0.74]) {
        pen.onFront(v, () {
          pen.c.drawCircle(Offset(u, 0.1), 0.1, Paint()..color = DingPainter._dunkel);
          pen.c.drawCircle(Offset(u, 0.1), 0.06, Paint()..color = const Color(0xFF6B7075));
          pen.c.drawCircle(Offset(u, 0.1), 0.02, Paint()..color = DingPainter._dunkel);
        });
      }
    }
    pen.box(0.1, 0.26, 0.9, 0.78, 0.14, 0.22, const Color(0xFF3C3631));
    List<Offset> ring(double d, double z) => [pen.p(0.14 - d, 0.24 - d, z), pen.p(0.86 + d, 0.24 - d, z), pen.p(0.86 + d, 0.76 + d, z), pen.p(0.14 - d, 0.76 + d, z)];
    final u = ring(-0.03, 0.22), o = ring(0.08, 0.6);
    pen.poly(o, pen.fill(shade(eisen, -0.5)));
    for (var i = 0; i < 16; i++) {
      final a = 0.16 + (i % 4) * 0.22 + rng.nextDouble() * 0.06, b = 0.26 + (i ~/ 4) * 0.15 + rng.nextDouble() * 0.05;
      final f = mix(const Color(0xFFB79C70), const Color(0xFF8E7C62), rng.nextDouble());
      pen.sphere(a, b, 0.6 + 0.1 * math.sin(math.pi * (a - 0.1)) + rng.nextDouble() * 0.05, 0.085 + rng.nextDouble() * 0.04, f, squash: 0.72);
    }
    final s = pen.east ? (0, 3) : (1, 2);
    pen.poly([o[s.$1], o[s.$2], u[s.$2], u[s.$1]], pen.fill(shade(eisen, -0.2)));
    pen.poly([o[3], o[2], u[2], u[3]], Paint()..shader = Gradient.linear(o[3], u[2], [shade(eisen, 0.2), shade(eisen, -0.12)]));
    pen.c.drawPath(Path()..addPolygon([o[s.$1], o[s.$2], o[pen.east ? 2 : 3]], false), pen.stroke(shade(eisen, 0.45), 1.6));
    for (final t in const [0.12, 0.5, 0.88]) {
      pen.c.drawLine(Offset.lerp(o[3], o[2], t)!, Offset.lerp(u[3], u[2], t)!, pen.stroke(shade(eisen, -0.35), 1.4));
    }
  }

  void _zeichentisch(IsoPen pen) {
    final holz = shade(pal.wood, 0.16);
    for (final u in const [0.12, 0.84]) {
      pen.c.drawLine(pen.p(u, 0.2, 0), pen.p(u, 0.72, 0.52), pen.stroke(shade(holz, -0.3), 2.4));
      pen.c.drawLine(pen.p(u, 0.8, 0), pen.p(u, 0.3, 0.7), pen.stroke(shade(holz, -0.3), 2.4));
    }
    pen.c.drawLine(pen.p(0.12, 0.5, 0.26), pen.p(0.84, 0.5, 0.26), pen.stroke(shade(holz, -0.35), 1.8));
    // Schräges Brett
    Offset q(double u, double t) => pen.p(u, 0.12 + t * 0.78, 0.86 - t * 0.36);
    final brett = [q(0.03, 0), q(0.97, 0), q(0.97, 1), q(0.03, 1)];
    pen.poly([brett[3], brett[2], brett[2].translate(0, 2.4), brett[3].translate(0, 2.4)], pen.fill(shade(holz, -0.3)));
    pen.poly([brett[pen.east ? 0 : 1], brett[pen.east ? 3 : 2], brett[pen.east ? 3 : 2].translate(0, 2.4), brett[pen.east ? 0 : 1].translate(0, 2.4)], pen.fill(shade(holz, -0.42)));
    pen.poly(brett, Paint()..shader = Gradient.linear(brett[0], brett[2], [shade(holz, 0.2), shade(holz, -0.02)]));
    // Blatt mit gezeichnetem Krug
    pen.poly([q(0.16, 0.12), q(0.76, 0.12), q(0.76, 0.86), q(0.16, 0.86)], pen.fill(DingPainter._papier));
    final l = pen.stroke(const Color(0xFF6A4A32), 1);
    Offset z(double a, double b) => q(0.46 + a * 0.6, 0.5 + b * 0.74);
    final krug = Path()..moveTo(z(-0.1, -0.36).dx, z(-0.1, -0.36).dy);
    for (final (a, b) in const [(-0.07, -0.24), (-0.26, -0.06), (-0.2, 0.22), (-0.08, 0.36), (0.08, 0.36), (0.2, 0.22), (0.26, -0.06), (0.07, -0.24), (0.1, -0.36)]) {
      krug.lineTo(z(a, b).dx, z(a, b).dy);
    }
    pen.c.drawPath(krug..close(), pen.fill(withAlpha(const Color(0xFFD08A5A), 0.55)));
    pen.c.drawPath(krug, l);
    pen.c.drawLine(z(-0.24, 0.02), z(0.24, 0.02), pen.stroke(const Color(0xFFA5492E), 1.2));
    // Lineal und Stifte
    pen.poly([q(0.8, 0.14), q(0.86, 0.14), q(0.86, 0.84), q(0.8, 0.84)], pen.fill(const Color(0xFFE2B84E)));
    pen.box(0.03, 0.88, 0.97, 0.95, 0.48, 0.52, shade(holz, -0.1));
    for (final (u, f) in const [(0.2, Color(0xFFA5492E)), (0.34, Color(0xFF2F6F7A)), (0.5, Color(0xFFE2B84E))]) {
      pen.c.drawLine(pen.p(u, 0.91, 0.54), pen.p(u + 0.1, 0.92, 0.54), pen.stroke(f, 1.4));
    }
  }

  /// Liegende Rolle entlang v, vorn die Schnecke.
  void _rolle(IsoPen pen, double u, double z, double r, double v0, double v1, Color f, Color kern) {
    final a = pen.p(u, v0, z), b = pen.p(u, v1, z);
    // Mantel als dicke Linie, darüber das Licht
    final d = r * 2 * Iso.unitZ;
    final p = Paint()
      ..strokeWidth = d
      ..strokeCap = StrokeCap.butt
      ..style = PaintingStyle.stroke;
    pen.c.drawLine(a, b, p..color = shade(f, -0.12));
    pen.c.drawLine(a.translate(0, -d * 0.2), b.translate(0, -d * 0.2), p
      ..strokeWidth = d * 0.5
      ..color = shade(f, 0.14));
    pen.onFront(v1, () {
      final c = pen.c;
      c.drawCircle(Offset(u, z), r * 1.06, Paint()..color = shade(f, -0.05));
      final spirale = Path()..moveTo(u, z);
      for (var i = 1; i <= 40; i++) {
        final w = i * 0.42, q = r * i / 42;
        spirale.lineTo(u + math.cos(w) * q, z + math.sin(w) * q);
      }
      c.drawPath(spirale, _strich(kern, r * 0.16));
    });
  }

  void _teppichrolle(IsoPen pen) {
    pen.oval(0.5, 0.5, 0, 0.42, pen.fill(const Color(0x33000000)));
    _rolle(pen, 0.3, 0.15, 0.15, 0.04, 0.94, const Color(0xFF8E2F38), const Color(0xFFE0B662));
    _rolle(pen, 0.66, 0.15, 0.15, 0.08, 0.98, const Color(0xFF2F5F70), const Color(0xFFE3D2A4));
    _rolle(pen, 0.48, 0.4, 0.13, 0.06, 0.96, const Color(0xFFB0702E), const Color(0xFF6E2A2E));
    final band = pen.stroke(const Color(0xFFE8DCBC), 1.4);
    for (final v in const [0.28, 0.72]) {
      final o = pen.p(0.48, v, 0.4);
      pen.c.drawArc(Rect.fromCenter(center: o, width: 8, height: 0.27 * Iso.unitZ), -math.pi / 2, math.pi, false, band);
    }
  }

  void _packstroh(IsoPen pen, Rng rng) {
    pen.box(0.08, 0.12, 0.92, 0.88, 0, 0.4, _kiste, drawTop: false);
    pen.topRect(0.08, 0.12, 0.92, 0.88, 0.4, pen.fill(const Color(0xFF6E5226)));
    for (var i = 0; i < 90; i++) {
      final o = pen.p(0.12 + rng.nextDouble() * 0.76, 0.16 + rng.nextDouble() * 0.68, 0.4 + rng.nextDouble() * 0.1);
      final w = rng.nextDouble() * math.pi;
      final l = 2 + rng.nextDouble() * 3.4;
      pen.c.drawLine(o - Offset(math.cos(w), math.sin(w) * 0.6) * l, o + Offset(math.cos(w), math.sin(w) * 0.6) * l,
          pen.stroke(shade(const Color(0xFFDDB95C), (rng.nextDouble() - 0.5) * 0.5), 0.9));
    }
    // Ein Tonkrug steckt halb im Stroh
    pen.sphere(0.4, 0.44, 0.5, 0.14, const Color(0xFFB9704A), squash: 0.9);
    pen.cylinder(0.4, 0.44, 0.05, 0.6, 0.7, const Color(0xFFB9704A), rTop: 0.065, top: const Color(0xFF3A2015));
    _bretter(pen, 0.08, 0.92, 0.88, 0, 0.4, _kiste);
    for (var i = 0; i < 8; i++) {
      final o = pen.p(0.14 + i * 0.1, 0.9, 0.4);
      pen.c.drawLine(o, o.translate((rng.nextDouble() - 0.5) * 5, 3 + rng.nextDouble() * 3), pen.stroke(const Color(0xFFD3AC50), 0.9));
    }
  }

  /// Bretterfront einer Kiste mit Eckleisten.
  void _bretter(IsoPen pen, double u0, double u1, double v, double z0, double z1, Color f) {
    pen.onFront(v, () {
      final c = pen.c;
      final n = ((z1 - z0) / 0.13).round();
      for (var i = 1; i < n; i++) {
        final z = z0 + (z1 - z0) * i / n;
        c.drawLine(Offset(u0, z), Offset(u1, z), _strich(shade(f, -0.55), 0.013));
      }
      for (final u in [u0, u1 - 0.07]) {
        c.drawRect(Rect.fromLTRB(u, z0, u + 0.07, z1), Paint()..color = shade(f, 0.1));
        for (final z in [z0 + 0.05, z1 - 0.05]) {
          c.drawCircle(Offset(u + 0.035, z), 0.011, Paint()..color = DingPainter._dunkel);
        }
      }
    });
  }

  /// Niedriger Messingtisch mit Schachbrett.
  void _schachtisch(IsoPen pen) {
    const messing = Color(0xFFCB9B45);
    for (final (u, v) in const [(0.28, 0.3), (0.72, 0.3), (0.28, 0.72), (0.72, 0.72)]) {
      pen.c.drawLine(pen.p(u, v, 0), pen.p(0.5 + (u - 0.5) * 0.7, 0.5 + (v - 0.5) * 0.7, 0.34), pen.stroke(shade(pal.wood, -0.1), 2.6));
    }
    pen.cylinder(0.5, 0.5, 0.44, 0.34, 0.38, messing, top: shade(messing, 0.12));
    pen.oval(0.5, 0.5, 0.381, 0.41, pen.stroke(shade(messing, -0.35), 1));
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      pen.oval(0.5 + math.cos(a) * 0.375, 0.5 + math.sin(a) * 0.375, 0.382, 0.014, pen.fill(shade(messing, -0.3)));
    }
    pen.box(0.26, 0.26, 0.74, 0.74, 0.38, 0.41, const Color(0xFF5B3A24));
    for (var x = 0; x < 8; x++) {
      for (var y = 0; y < 8; y++) {
        final u = 0.28 + x * 0.055, v = 0.28 + y * 0.055;
        pen.topRect(u, v, u + 0.055, v + 0.055, 0.411, pen.fill((x + y).isEven ? const Color(0xFFEADBB8) : const Color(0xFF7A4A2A)));
      }
    }
    void figur(int x, int y, Color f, double h) {
      final u = 0.3075 + x * 0.055, v = 0.3075 + y * 0.055;
      pen.part(u, v, () {
        pen.cylinder(u, v, 0.02, 0.411, 0.411 + h, f, rTop: 0.011);
        pen.sphere(u, v, 0.42 + h, 0.017, f);
      });
    }

    const hell = Color(0xFFF3E9CF), dunkel = Color(0xFF3A2A22);
    for (final (x, y, h) in const [(0, 7, 0.07), (2, 6, 0.05), (3, 5, 0.05), (4, 7, 0.11), (5, 6, 0.05), (6, 5, 0.08), (7, 7, 0.07)]) {
      figur(x, y, hell, h);
    }
    for (final (x, y, h) in const [(0, 1, 0.05), (1, 0, 0.08), (3, 0, 0.11), (3, 2, 0.05), (5, 2, 0.08), (6, 1, 0.05), (7, 0, 0.07)]) {
      figur(x, y, dunkel, h);
    }
    pen.flush();
  }

  void _hutschachtel(IsoPen pen) {
    void dose(double u, double v, double r, double z0, double h, Color f, Color band) {
      pen.cylinder(u, v, r, z0, z0 + h, f);
      final m = pen.p(u, v, z0 + h * 0.5);
      pen.c.drawArc(Rect.fromCenter(center: m, width: r * 2 * IsoPen.rx, height: r * 2 * IsoPen.ry), 0, math.pi, false, pen.stroke(band, 1.8));
      pen.cylinder(u, v, r * 1.05, z0 + h, z0 + h + 0.05, shade(f, 0.12), top: shade(f, 0.22));
    }

    pen.oval(0.5, 0.5, 0, 0.42, pen.fill(const Color(0x44000000)));
    dose(0.5, 0.5, 0.37, 0, 0.24, const Color(0xFFD3A9A4), const Color(0xFF7E2F3E));
    dose(0.52, 0.48, 0.28, 0.29, 0.18, const Color(0xFFE6DCC4), const Color(0xFF2F6F7A));
    final o = pen.p(0.52, 0.48, 0.53);
    for (final s in const [-1.0, 1.0]) {
      pen.c.drawOval(Rect.fromCenter(center: o.translate(s * 3.6, -1.6), width: 6.6, height: 3.8), pen.fill(const Color(0xFF2F6F7A)));
      pen.c.drawLine(o, o.translate(s * 6, 3), pen.stroke(const Color(0xFF2F6F7A), 1.6));
    }
    pen.c.drawCircle(o.translate(0, -1), 1.5, pen.fill(const Color(0xFF3F8A96)));
  }

  /// Ovaler Ankleidespiegel im Schwenkgestell.
  void _standspiegel(IsoPen pen) {
    final holz = shade(pal.wood, -0.05);
    for (final u in const [0.16, 0.84]) {
      pen.c.drawLine(pen.p(u, 0.2, 0.02), pen.p(u, 0.76, 0.02), pen.stroke(holz, 3));
      pen.box(u - 0.03, 0.44, u + 0.03, 0.5, 0.03, 1.16, holz);
      pen.sphere(u, 0.47, 1.2, 0.045, DingPainter._brass);
    }
    pen.box(0.16, 0.45, 0.84, 0.49, 0.12, 0.17, holz);
    pen.onFront(0.5, () {
      final c = pen.c;
      const r = Rect.fromLTRB(0.22, 0.26, 0.78, 1.36);
      c.drawOval(r, Paint()..color = holz);
      c.drawOval(r.deflate(0.02), _strich(shade(holz, 0.35), 0.014));
      final glas = r.deflate(0.055);
      c.drawOval(glas, Paint()..shader = Gradient.linear(glas.bottomLeft, glas.topRight, const [Color(0xFFD5E2E6), Color(0xFF8FA6B0), Color(0xFF5F7682)], const [0, 0.5, 1]));
      c.save();
      c.clipPath(Path()..addOval(glas));
      c.drawPath(Path()..addPolygon(const [Offset(0.3, 1.4), Offset(0.46, 1.4), Offset(0.34, 0.2), Offset(0.18, 0.2)], true), Paint()..color = withAlpha(DingPainter._white, 0.3));
      c.drawPath(Path()..addPolygon(const [Offset(0.52, 1.4), Offset(0.57, 1.4), Offset(0.45, 0.2), Offset(0.4, 0.2)], true), Paint()..color = withAlpha(DingPainter._white, 0.2));
      c.restore();
    });
  }

  void _saecke(IsoPen pen) {
    void sack(double u, double v, double s, Color f) {
      final m = pen.p(u, v, 0);
      final w = 9.4 * s, h = 17.0 * s;
      final form = Path()
        ..moveTo(m.dx - w * 0.92, m.dy + 1)
        ..cubicTo(m.dx - w * 1.2, m.dy - h * 0.45, m.dx - w * 0.8, m.dy - h * 0.8, m.dx - w * 0.3, m.dy - h * 0.86)
        ..lineTo(m.dx - w * 0.42, m.dy - h * 1.08)
        ..quadraticBezierTo(m.dx, m.dy - h * 0.98, m.dx + w * 0.42, m.dy - h * 1.1)
        ..lineTo(m.dx + w * 0.3, m.dy - h * 0.86)
        ..cubicTo(m.dx + w * 0.8, m.dy - h * 0.8, m.dx + w * 1.2, m.dy - h * 0.45, m.dx + w * 0.92, m.dy + 1)
        ..quadraticBezierTo(m.dx, m.dy + 5 * s, m.dx - w * 0.92, m.dy + 1)
        ..close();
      pen.c.drawPath(form, Paint()..shader = Gradient.radial(m.translate(-w * 0.4, -h * 0.6), w * 2, [shade(f, 0.25), f, shade(f, -0.42)], const [0, 0.45, 1]));
      pen.c.drawLine(m.translate(-w * 0.34, -h * 0.86), m.translate(w * 0.34, -h * 0.86), pen.stroke(const Color(0xFF6E4A2A), 1.6));
      final falte = pen.stroke(withAlpha(shade(f, -0.5), 0.45), 0.8);
      pen.c.drawLine(m.translate(-w * 0.15, -h * 0.8), m.translate(-w * 0.4, -h * 0.4), falte);
      pen.c.drawLine(m.translate(w * 0.15, -h * 0.8), m.translate(w * 0.45, -h * 0.35), falte);
    }

    pen.oval(0.5, 0.5, 0, 0.44, pen.fill(const Color(0x44000000)));
    sack(0.36, 0.28, 1.05, _sack);
    sack(0.76, 0.4, 0.98, shade(_sack, -0.1));
    sack(0.42, 0.76, 0.9, shade(_sack, 0.1));
  }

  void _futtertrog(IsoPen pen, Rng rng) {
    const holz = Color(0xFF8E6B42);
    for (final u in const [0.1, 0.86]) {
      for (final v in const [0.24, 0.74]) {
        pen.box(u, v, u + 0.05, v + 0.05, 0, 0.2, shade(holz, -0.25));
      }
    }
    pen.box(0.04, 0.18, 0.96, 0.84, 0.16, 0.36, holz, drawTop: false);
    pen.topRect(0.04, 0.18, 0.96, 0.84, 0.36, pen.fill(shade(holz, 0.2)));
    pen.topRect(0.1, 0.25, 0.9, 0.77, 0.361, pen.fill(const Color(0xFF4A3A1C)));
    for (var i = 0; i < 80; i++) {
      final o = pen.p(0.13 + rng.nextDouble() * 0.74, 0.29 + rng.nextDouble() * 0.44, 0.37 + rng.nextDouble() * 0.08);
      final w = -0.5 + rng.nextDouble();
      pen.c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * (3 + rng.nextDouble() * 3), pen.stroke(shade(const Color(0xFFC6B055), (rng.nextDouble() - 0.5) * 0.5), 0.9));
    }
    pen.onFront(0.84, () {
      pen.c.drawLine(const Offset(0.04, 0.26), const Offset(0.96, 0.26), _strich(shade(holz, -0.5), 0.013));
      for (final u in const [0.14, 0.82]) {
        pen.c.drawRect(Rect.fromLTRB(u, 0.16, u + 0.05, 0.36), Paint()..color = shade(holz, -0.2));
      }
    });
  }

  void _kartenroehren(IsoPen pen, Rng rng) {
    const korb = Color(0xFFB08A54);
    pen.oval(0.5, 0.5, 0, 0.3, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.22, 0, 0.42, korb, rTop: 0.27, top: const Color(0xFF3A2A18));
    _flechtwerk(pen, 0.5, 0.5, 0.245, 0.03, 0.4, korb);
    for (final (u, v, du, h, f) in const [
      (0.4, 0.36, -0.06, 0.96, Color(0xFFE9DFC4)),
      (0.6, 0.38, 0.1, 0.88, Color(0xFFD8C396)),
      (0.5, 0.5, 0.0, 1.06, Color(0xFFF0E8D2)),
      (0.36, 0.56, -0.12, 0.82, Color(0xFFB5583E)),
      (0.62, 0.6, 0.06, 0.8, Color(0xFF3F6F7A)),
    ]) {
      final a = pen.p(u, v, 0.38), b = pen.p(u + du, v, h);
      pen.c.drawLine(a, b, pen.stroke(shade(f, -0.35), 5)..strokeCap = StrokeCap.butt);
      pen.c.drawLine(a.translate(-0.6, 0), b.translate(-0.6, 0), pen.stroke(f, 3.4)..strokeCap = StrokeCap.butt);
      pen.c.drawOval(Rect.fromCenter(center: b, width: 5, height: 2.8), pen.fill(shade(f, 0.2)));
      pen.c.drawOval(Rect.fromCenter(center: b, width: 2.4, height: 1.3), pen.fill(shade(f, -0.5)));
    }
    // Vorderer Korbrand über den Rollen
    final m = pen.p(0.5, 0.5, 0.42);
    pen.c.drawArc(Rect.fromCenter(center: m, width: 0.54 * IsoPen.rx, height: 0.54 * IsoPen.ry), 0, math.pi, false, pen.stroke(shade(korb, 0.25), 2.6));
  }

  void _korb(IsoPen pen) {
    const korb = Color(0xFFB88A4C);
    pen.oval(0.5, 0.5, 0, 0.36, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.28, 0, 0.28, korb, rTop: 0.35, top: const Color(0xFF3A2A18));
    _flechtwerk(pen, 0.5, 0.5, 0.31, 0.02, 0.27, korb);
    for (final (u, v, du, h, f) in const [
      (0.36, 0.42, -0.1, 0.52, Color(0xFFE0C48A)),
      (0.52, 0.36, 0.02, 0.6, Color(0xFF8E3F36)),
      (0.66, 0.46, 0.12, 0.5, Color(0xFFE0C48A)),
      (0.46, 0.56, -0.02, 0.48, Color(0xFF3F6F7A)),
    ]) {
      final a = pen.p(u, v, 0.24), b = pen.p(u + du, v, h);
      pen.c.drawLine(a, b, pen.stroke(f, 1.8));
      final d = (b - a) / (b - a).distance;
      pen.c.drawLine(b, b + d * 1.6, pen.stroke(DingPainter._chrom, 2.4)..strokeCap = StrokeCap.butt);
      pen.c.drawLine(b + d * 1.6, b + d * 5.4, pen.stroke(const Color(0xFFD9C08A), 3.2)..strokeCap = StrokeCap.butt);
    }
    final m = pen.p(0.5, 0.5, 0.28);
    pen.c.drawArc(Rect.fromCenter(center: m, width: 0.7 * IsoPen.rx, height: 0.7 * IsoPen.ry), 0, math.pi, false, pen.stroke(shade(korb, 0.3), 2.8));
  }

  void _eimer(IsoPen pen) {
    const blech = Color(0xFF8D9599);
    pen.oval(0.5, 0.5, 0, 0.3, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.19, 0, 0.36, blech, rTop: 0.26, top: shade(blech, -0.4));
    pen.oval(0.5, 0.5, 0.345, 0.23, pen.fill(_siegelrot));
    pen.oval(0.45, 0.46, 0.347, 0.09, pen.fill(shade(_siegelrot, 0.24)));
    pen.oval(0.5, 0.5, 0.36, 0.26, pen.stroke(shade(blech, 0.4), 1.6));
    final m = pen.p(0.5, 0.5, 0.2);
    pen.c.drawArc(Rect.fromCenter(center: m, width: 0.45 * IsoPen.rx, height: 0.45 * IsoPen.ry), 0, math.pi, false, pen.stroke(shade(blech, -0.3), 1));
    // Umgelegter Henkel und Rührholz
    final h = pen.p(0.5, 0.5, 0.36);
    pen.c.drawArc(Rect.fromCenter(center: h.translate(0, 3), width: 0.52 * IsoPen.rx, height: 15), 0.1, math.pi - 0.2, false, pen.stroke(DingPainter._stahl, 1.2));
    pen.c.drawLine(pen.p(0.54, 0.46, 0.34), pen.p(0.72, 0.3, 0.62), pen.stroke(const Color(0xFFC29A5E), 2.2));
  }

  /// Wegweiser mit zwei leeren Pfeilbrettern und einer Laterne.
  void _wegweiser(IsoPen pen) {
    const holz = Color(0xFF8E6B42);
    pen.oval(0.5, 0.5, 0, 0.18, pen.fill(const Color(0x55000000)));
    for (final (u, v) in const [(0.42, 0.44), (0.58, 0.46), (0.5, 0.6)]) {
      pen.sphere(u, v, 0.03, 0.08, const Color(0xFFA08A66), squash: 0.6);
    }
    pen.box(0.46, 0.46, 0.54, 0.54, 0, 1.7, holz);
    pen.onFront(0.55, () {
      final c = pen.c;
      for (final (z, r) in const [(1.2, 1.0), (0.92, -1.0)]) {
        final brett = Path()..addPolygon([Offset(0.5 - r * 0.3, z), Offset(0.5 + r * 0.34, z), Offset(0.5 + r * 0.48, z + 0.09), Offset(0.5 + r * 0.34, z + 0.18), Offset(0.5 - r * 0.3, z + 0.18)], true);
        c.drawPath(brett.shift(const Offset(0.015, -0.025)), Paint()..color = withAlpha(DingPainter._black, 0.35));
        c.drawPath(brett, Paint()..color = shade(holz, 0.2));
        c.drawPath(brett, _strich(shade(holz, -0.45), 0.014));
        c.drawLine(Offset(0.5 - r * 0.26, z + 0.09), Offset(0.5 + r * 0.36, z + 0.095), _strich(withAlpha(shade(holz, -0.4), 0.6), 0.01));
        c.drawCircle(Offset(0.5, z + 0.09), 0.016, Paint()..color = DingPainter._dunkel);
      }
    });
    // Laterne am Haken: hier sitzt das Licht der Karte.
    pen.box(0.42, 0.42, 0.58, 0.58, 1.72, 1.95, const Color(0xFFFFE2A8), edge: DingPainter._dunkel);
    pen.cylinder(0.5, 0.5, 0.13, 1.95, 2.03, DingPainter._dunkel, rTop: 0.02);
  }

  /// Leeres Samtkissen mit Goldquasten auf einem Ständer.
  void _samtkissen(IsoPen pen) {
    final holz = shade(pal.wood, -0.05);
    pen.cylinder(0.5, 0.5, 0.24, 0, 0.05, holz);
    pen.cylinder(0.5, 0.5, 0.06, 0.05, 0.42, holz, rTop: 0.075);
    pen.cylinder(0.5, 0.5, 0.3, 0.42, 0.47, holz);
    const samt = Color(0xFF96263A);
    final o = [pen.p(0.24, 0.24, 0.5), pen.p(0.76, 0.24, 0.5), pen.p(0.76, 0.76, 0.5), pen.p(0.24, 0.76, 0.5)];
    final m = pen.p(0.5, 0.5, 0.5);
    Path kissen(double k) {
      final p = Path()..moveTo(o[0].dx, o[0].dy);
      for (var i = 1; i <= 4; i++) {
        final a = o[(i - 1) % 4], b = o[i % 4];
        final q = Offset.lerp(Offset.lerp(a, b, 0.5)!, m, k)!;
        p.quadraticBezierTo(q.dx, q.dy, b.dx, b.dy);
      }
      return p..close();
    }

    void quaste(Offset e) {
      pen.c.drawCircle(e, 1.6, pen.fill(DingPainter._brass));
      pen.c.drawLine(e.translate(0, 1), e.translate(0, 5), pen.stroke(DingPainter._brass, 1.8));
    }

    quaste(o[0]);
    pen.c.drawPath(kissen(0.16).shift(const Offset(0, 2.6)), pen.fill(shade(samt, -0.4)));
    pen.c.drawPath(kissen(0.16).shift(const Offset(0, -2.2)), Paint()..shader = Gradient.radial(m.translate(-5, -5), 21, [shade(samt, 0.36), samt, shade(samt, -0.3)], const [0, 0.5, 1]));
    pen.c.drawOval(Rect.fromCenter(center: m.translate(0, -2), width: 14, height: 5.6), pen.fill(withAlpha(DingPainter._black, 0.22)));
    o.skip(1).forEach(quaste);
  }

  void _sitzkissen(IsoPen pen, Color f) {
    pen.oval(0.5, 0.5, 0, 0.42, pen.fill(const Color(0x44000000)));
    pen.cylinder(0.5, 0.5, 0.36, 0, 0.1, shade(f, -0.15), rTop: 0.38);
    pen.cylinder(0.5, 0.5, 0.38, 0.1, 0.2, f, rTop: 0.33, top: shade(f, 0.12));
    final gold = pen.stroke(withAlpha(const Color(0xFFE5C46A), 0.85), 1.1);
    pen.oval(0.5, 0.5, 0.2, 0.24, gold);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      pen.c.drawLine(pen.p(0.5 + math.cos(a) * 0.07, 0.5 + math.sin(a) * 0.07, 0.2), pen.p(0.5 + math.cos(a) * 0.23, 0.5 + math.sin(a) * 0.23, 0.2), gold);
    }
    pen.oval(0.5, 0.5, 0.205, 0.04, pen.fill(const Color(0xFFE5C46A)));
    final m = pen.p(0.5, 0.5, 0.1);
    pen.c.drawArc(Rect.fromCenter(center: m, width: 0.76 * IsoPen.rx, height: 0.76 * IsoPen.ry), 0, math.pi, false, gold);
  }

  void _teekiste(IsoPen pen) {
    const holz = Color(0xFFA9824E);
    pen.box(0.08, 0.14, 0.92, 0.86, 0, 0.5, holz, edge: withAlpha(DingPainter._chrom, 0.9));
    pen.onFront(0.86, () {
      final c = pen.c;
      const r = Rect.fromLTRB(0.08, 0.0, 0.92, 0.5);
      c.drawRect(r.deflate(0.025), _strich(const Color(0xFF9AA3A6), 0.05));
      // Eingebranntes Teeblatt
      final blatt = Path()
        ..moveTo(0.36, 0.17)
        ..quadraticBezierTo(0.4, 0.36, 0.64, 0.35)
        ..quadraticBezierTo(0.6, 0.15, 0.36, 0.17)
        ..close();
      c.drawPath(blatt, Paint()..color = shade(holz, -0.5));
      c.drawLine(const Offset(0.38, 0.185), const Offset(0.6, 0.33), _strich(holz, 0.012));
      for (final o in const [Offset(0.105, 0.025), Offset(0.895, 0.025), Offset(0.105, 0.475), Offset(0.895, 0.475)]) {
        c.drawCircle(o, 0.014, Paint()..color = DingPainter._dunkel);
      }
    });
    pen.onSide(pen.sideU(0.08, 0.92), () => pen.c.drawRect(const Rect.fromLTRB(0.165, 0.025, 0.835, 0.475), _strich(const Color(0xFF7D868A), 0.05)));
    pen.c.drawLine(pen.p(0.08, 0.5, 0.501), pen.p(0.92, 0.5, 0.501), pen.stroke(shade(holz, -0.4), 1));
  }

  void _schlaflager(IsoPen pen) {
    pen.box(0.1, 0.02, 0.9, 0.98, 0, 0.12, const Color(0xFF8E4A3A));
    for (var i = 0; i < 6; i++) {
      final v = 0.3 + i * 0.115;
      pen.topRect(0.1, v, 0.9, v + 0.05, 0.121, pen.fill(i.isEven ? const Color(0xFFD9A24A) : const Color(0xFF2F6F7A)));
      pen.frontRect(0.1, 0.9, 0.05, 0.075, 0.981, pen.fill(const Color(0xFFD9A24A)));
    }
    pen.box(0.12, 0.04, 0.88, 0.24, 0.12, 0.24, const Color(0xFF9A3B4A), edge: withAlpha(const Color(0xFFE5C46A), 0.8));
    pen.box(0.26, 0.2, 0.6, 0.36, 0.12, 0.2, const Color(0xFFE3C48A), edge: withAlpha(DingPainter._white, 0.4));
  }

  void _zeitungen(IsoPen pen, Rng rng) {
    void stapel(double u0, double v0, int n) {
      for (var i = 0; i < n; i++) {
        final d = (rng.nextDouble() - 0.5) * 0.03;
        final z = i * 0.036;
        pen.box(u0 + d, v0 - d, u0 + 0.44 + d, v0 + 0.36 - d, z, z + 0.034, shade(DingPainter._papier, i.isEven ? -0.04 : -0.16));
      }
      final z = n * 0.036;
      // Titelbild als graue Fläche, darunter Spalten als Linien
      pen.topRect(u0 + 0.06, v0 + 0.06, u0 + 0.22, v0 + 0.2, z, pen.fill(const Color(0xFF8E897C)));
      for (var i = 0; i < 4; i++) {
        pen.c.drawLine(pen.p(u0 + 0.25, v0 + 0.08 + i * 0.035, z), pen.p(u0 + 0.4, v0 + 0.08 + i * 0.035, z), pen.stroke(withAlpha(const Color(0xFF4A463C), 0.6), 0.7));
        pen.c.drawLine(pen.p(u0 + 0.05, v0 + 0.23 + i * 0.03, z), pen.p(u0 + 0.4, v0 + 0.23 + i * 0.03, z), pen.stroke(withAlpha(const Color(0xFF4A463C), 0.6), 0.7));
      }
      final schnur = pen.stroke(const Color(0xFF9A6A3A), 1.1);
      pen.c.drawLine(pen.p(u0 + 0.23, v0, z), pen.p(u0 + 0.23, v0 + 0.36, z), schnur);
      pen.c.drawLine(pen.p(u0 + 0.23, v0 + 0.365, z), pen.p(u0 + 0.23, v0 + 0.365, 0), schnur);
    }

    stapel(0.08, 0.1, 13);
    stapel(0.5, 0.2, 8);
    stapel(0.26, 0.56, 5);
  }

  /// Kasten unter einem grauen Tuch.
  void _tuchkasten(IsoPen pen) {
    const tuch = Color(0xFF9A958A);
    pen.box(0.16, 0.2, 0.84, 0.8, 0, 0.14, const Color(0xFF565B60));
    final a = pen.p(0.14, 0.18, 0.6), b = pen.p(0.86, 0.18, 0.6), d = pen.p(0.86, 0.82, 0.6), e = pen.p(0.14, 0.82, 0.6);
    List<Offset> saum(double u0, double v0, double u1, double v1) => [for (var i = 0; i <= 8; i++) pen.p(u0 + (u1 - u0) * i / 8, v0 + (v1 - v0) * i / 8, i.isEven ? 0.05 : 0.12)];
    final s = pen.east ? 0.1 : 0.9;
    pen.poly([...saum(s, 0.14, s, 0.86), pen.east ? e : d, pen.east ? a : b], pen.fill(shade(tuch, pen.east ? 0.02 : -0.28)));
    pen.poly([...saum(0.1, 0.86, 0.9, 0.86), d, e], pen.fill(shade(tuch, pen.east ? -0.28 : 0.02)));
    pen.poly([a, b, d, e], Paint()..shader = Gradient.linear(a, d, [shade(tuch, 0.3), shade(tuch, 0.1)]));
    final falte = pen.stroke(withAlpha(shade(tuch, -0.5), 0.5), 1);
    for (final t in const [0.2, 0.45, 0.8]) {
      pen.c.drawLine(Offset.lerp(e, d, t)!, pen.p(0.1 + 0.8 * t + 0.02, 0.86, 0.16), falte);
    }
    pen.c.drawLine(Offset.lerp(a, e, 0.3)!, Offset.lerp(b, d, 0.5)!, pen.stroke(withAlpha(DingPainter._white, 0.3), 1));
  }

  void _werkbank(IsoPen pen) {
    const holz = Color(0xFF9C7446), eisen = Color(0xFF4F5A62);
    _beine(pen, 0.06, 0.16, 0.86, 0.78, 0.5, shade(holz, -0.3), 0.08);
    pen.box(0.08, 0.2, 0.92, 0.82, 0.12, 0.17, shade(holz, -0.15));
    pen.box(0.16, 0.3, 0.46, 0.62, 0.17, 0.36, const Color(0xFF5E7A6A), edge: withAlpha(DingPainter._white, 0.3));
    pen.box(0.02, 0.1, 0.98, 0.9, 0.5, 0.58, holz, edge: withAlpha(shade(holz, 0.5), 0.6));
    // Schraubstock
    pen.box(0.62, 0.62, 0.86, 0.86, 0.58, 0.64, eisen);
    pen.box(0.64, 0.62, 0.84, 0.72, 0.64, 0.76, eisen, edge: withAlpha(DingPainter._white, 0.35));
    pen.box(0.64, 0.8, 0.84, 0.9, 0.64, 0.76, shade(eisen, 0.08), edge: withAlpha(DingPainter._white, 0.35));
    pen.c.drawLine(pen.p(0.74, 0.9, 0.69), pen.p(0.74, 1.02, 0.69), pen.stroke(DingPainter._chrom, 2));
    pen.c.drawLine(pen.p(0.66, 1.02, 0.65), pen.p(0.82, 1.02, 0.73), pen.stroke(DingPainter._chrom, 1.4));
    // Schraubendose und Lappen
    pen.cylinder(0.2, 0.32, 0.07, 0.58, 0.7, const Color(0xFFB5583E), top: const Color(0xFF6B7075));
    pen.poly([pen.p(0.3, 0.52, 0.585), pen.p(0.5, 0.46, 0.585), pen.p(0.54, 0.66, 0.585), pen.p(0.36, 0.74, 0.585)], pen.fill(const Color(0xFFC9B79A)));
  }

  /// Mast mit Wäscheleine: ein Hemd und zwei Tücher.
  void _waeschemast(IsoPen pen) {
    const holz = Color(0xFF8E6B42);
    pen.oval(0.5, 0.5, 0, 0.14, pen.fill(const Color(0x55000000)));
    for (final u in const [0.04, 0.96]) {
      pen.cylinder(u, 0.5, 0.03, 0, 1.3, holz);
    }
    Offset seil(double t) => pen.p(0.04 + 0.92 * t, 0.5, 1.26 - 0.1 * math.sin(math.pi * t));
    pen.c.drawPath(Path()..addPolygon([for (var i = 0; i <= 12; i++) seil(i / 12)], false), pen.stroke(const Color(0xFFE2D6B8), 1));
    void tuch(double a, double b, double l, Color f) {
      final o1 = seil(a), o2 = seil(b);
      final p = Path()
        ..moveTo(o1.dx, o1.dy)
        ..lineTo(o2.dx, o2.dy)
        ..lineTo(o2.dx + 1, o2.dy + l)
        ..quadraticBezierTo((o1.dx + o2.dx) / 2, (o1.dy + o2.dy) / 2 + l + 2.4, o1.dx + 0.6, o1.dy + l)
        ..close();
      pen.c.drawPath(p, Paint()..shader = Gradient.linear(o1, o2, [shade(f, 0.12), shade(f, -0.14), shade(f, 0.06)], const [0, 0.55, 1]));
      for (final o in [o1, o2]) {
        pen.c.drawRect(Rect.fromCenter(center: o, width: 1.3, height: 3.4), pen.fill(const Color(0xFFC29A5E)));
      }
    }

    tuch(0.08, 0.32, 17, const Color(0xFFEDE6D6));
    tuch(0.4, 0.62, 20, const Color(0xFF6E9AA8));
    tuch(0.7, 0.93, 15, const Color(0xFFC9705A));
    // Die Laterne der Karte hängt am vorderen Mast.
    pen.cylinder(0.5, 0.5, 0.03, 0, 1.72, _eisern);
    pen.box(0.43, 0.43, 0.57, 0.57, 1.72, 1.93, const Color(0xFFFFE2A8), edge: DingPainter._dunkel);
    pen.cylinder(0.5, 0.5, 0.12, 1.93, 2.0, DingPainter._dunkel, rTop: 0.02);
  }

  static const _eisern = Color(0xFF33363B);

  /// Schirmakazie: gegabelter Stamm, flache Krone in drei Lagen.
  void _akazie(IsoPen pen, Rng rng) {
    const rinde = Color(0xFF6A4C32);
    final gruen = mix(const Color(0xFF5E7236), pal.fog, 0.08);
    final f = pen.p(0.5, 0.5, 0);
    pen.oval(0.5, 0.5, 0, 0.26, pen.fill(const Color(0x44000000)));
    void ast(List<Offset> w, double d0) {
      for (var i = 1; i < w.length; i++) {
        pen.c.drawLine(f + w[i - 1], f + w[i], pen.stroke(shade(rinde, -0.3), d0 - i * 0.9 + 1));
        pen.c.drawLine(f + w[i - 1].translate(-0.6, 0), f + w[i].translate(-0.6, 0), pen.stroke(rinde, d0 - i * 0.9));
      }
    }

    ast(const [Offset(0, 1), Offset(-1, -14), Offset(-7, -32), Offset(-20, -50)], 6.6);
    ast(const [Offset(1, 0), Offset(1, -16), Offset(8, -34), Offset(20, -52)], 6.2);
    ast(const [Offset(0, -14), Offset(1, -34), Offset(0, -58)], 4.6);
    void lage(double dx, double dy, double w, double h, double ton) {
      final m = f.translate(dx, dy);
      pen.c.drawOval(Rect.fromCenter(center: m.translate(0, h * 0.18), width: w, height: h), pen.fill(shade(gruen, -0.42)));
      pen.c.drawOval(Rect.fromCenter(center: m, width: w, height: h * 0.86), Paint()..shader = Gradient.linear(m.translate(-w * 0.3, -h / 2), m.translate(w * 0.3, h / 2), [shade(gruen, 0.24 + ton), shade(gruen, -0.2 + ton)]));
      for (var i = 0; i < w * 1.5; i++) {
        final a = rng.nextDouble() * 2 * math.pi, k = math.sqrt(rng.nextDouble());
        final o = m + Offset(math.cos(a) * w * 0.52 * k, math.sin(a) * h * 0.48 * k);
        pen.c.drawOval(Rect.fromCenter(center: o, width: 3, height: 1.6), pen.fill(withAlpha(shade(gruen, (o.dy < m.dy ? 0.3 : -0.25) + (rng.nextDouble() - 0.5) * 0.4), 0.8)));
      }
    }

    lage(-19, -53, 34, 13, -0.06);
    lage(20, -55, 36, 13, -0.08);
    lage(0, -63, 48, 15, 0.04);
  }

  void _kieskiste(IsoPen pen, Rng rng) {
    pen.box(0.06, 0.12, 0.94, 0.88, 0, 0.2, _kiste, drawTop: false);
    pen.topRect(0.06, 0.12, 0.94, 0.88, 0.2, pen.fill(shade(_kiste, 0.2)));
    pen.topRect(0.11, 0.17, 0.89, 0.83, 0.201, pen.fill(const Color(0xFF6E6A62)));
    for (var i = 0; i < 90; i++) {
      final f = mix(const Color(0xFFB5B0A4), const Color(0xFF77726A), rng.nextDouble());
      pen.oval(0.14 + rng.nextDouble() * 0.72, 0.2 + rng.nextDouble() * 0.6, 0.21, 0.018 + rng.nextDouble() * 0.018, pen.fill(f));
    }
    _bretter(pen, 0.06, 0.94, 0.88, 0, 0.2, _kiste);
  }

  /// Requisiten für Geräusche: Schuhe, Glocke, Donnerblech, Türklinke.
  void _geraeusche(IsoPen pen, bool klinke) {
    const z = 0.5;
    if (klinke) {
      // Kleines Türblatt mit Klinke zum Klappern
      pen.box(0.2, 0.34, 0.62, 0.42, z, z + 0.42, const Color(0xFF7A5534));
      pen.onFront(0.42, () {
        final c = pen.c;
        c.drawRect(const Rect.fromLTRB(0.25, z + 0.05, 0.57, z + 0.37), _strich(shade(const Color(0xFF7A5534), -0.4), 0.014));
        c.drawRRect(_rund(0.48, z + 0.14, 0.54, z + 0.3, 0.02), Paint()..color = DingPainter._brass);
        c.drawLine(const Offset(0.51, z + 0.24), const Offset(0.38, z + 0.23), _strich(DingPainter._brass, 0.028));
      });
      pen.cylinder(0.76, 0.6, 0.08, z, z + 0.07, DingPainter._brass, rTop: 0.03, top: DingPainter._brass);
      pen.sphere(0.76, 0.6, z + 0.09, 0.022, shade(DingPainter._brass, 0.2));
    } else {
      // Donnerblech am Gestell, davor ein Paar Schuhe und zwei Kokosschalen
      for (final u in const [0.14, 0.62]) {
        pen.box(u, 0.28, u + 0.03, 0.31, z, z + 0.52, DingPainter._dunkel);
      }
      pen.onFront(0.3, () => pen.c.drawRect(const Rect.fromLTRB(0.17, z + 0.06, 0.62, z + 0.5), Paint()..shader = Gradient.linear(const Offset(0.17, z), const Offset(0.62, z + 0.5), const [Color(0xFF7D868D), Color(0xFFD0D6DA), Color(0xFF8C959B)], const [0, 0.5, 1])));
      for (final u in const [0.26, 0.4]) {
        pen.box(u, 0.52, u + 0.09, 0.78, z, z + 0.05, const Color(0xFF3A2418));
        pen.box(u, 0.52, u + 0.09, 0.64, z + 0.05, z + 0.11, const Color(0xFF5A3624));
      }
      for (final (u, v) in const [(0.68, 0.56), (0.84, 0.66)]) {
        pen.sphere(u, v, z + 0.05, 0.075, const Color(0xFF6A4A2E), squash: 0.8);
        pen.oval(u, v, z + 0.09, 0.055, pen.fill(const Color(0xFFEFE6D2)));
      }
    }
  }

  void _frisierstuhl(IsoPen pen) {
    const leder = Color(0xFF7E2F3E);
    pen.cylinder(0.5, 0.5, 0.26, 0, 0.05, DingPainter._chrom);
    pen.cylinder(0.5, 0.5, 0.07, 0.05, 0.3, DingPainter._chrom);
    pen.box(0.34, 0.8, 0.66, 0.96, 0.12, 0.16, DingPainter._chrom);
    pen.c.drawLine(pen.p(0.5, 0.7, 0.28), pen.p(0.5, 0.86, 0.15), pen.stroke(DingPainter._stahl, 2));
    pen.box(0.22, 0.16, 0.78, 0.28, 0.36, 0.96, leder, edge: withAlpha(shade(leder, 0.6), 0.5));
    pen.box(0.36, 0.17, 0.64, 0.26, 0.98, 1.1, shade(leder, 0.08), edge: withAlpha(shade(leder, 0.6), 0.5));
    pen.box(0.2, 0.22, 0.8, 0.8, 0.3, 0.42, leder, edge: withAlpha(shade(leder, 0.6), 0.5));
    for (final u in const [0.14, 0.78]) {
      pen.box(u, 0.26, u + 0.08, 0.72, 0.54, 0.6, shade(leder, -0.1), edge: withAlpha(DingPainter._chrom, 0.8));
      pen.box(u + 0.02, 0.62, u + 0.06, 0.68, 0.4, 0.54, DingPainter._chrom);
    }
    pen.onFront(0.28, () {
      for (final z in const [0.56, 0.7, 0.84]) {
        pen.c.drawLine(Offset(0.24, z), Offset(0.76, z), _strich(shade(leder, -0.4), 0.014));
      }
    });
  }
}
