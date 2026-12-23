part of 'ding_painter.dart';

/// Einrichtung des Theaters: Samtsitze (von hinten, sie schauen zur Bühne),
/// Vorhang, gemalter Himmel, Souffleurkasten, Schneemaschine, Pausengong,
/// Kassenhäuschen und das Bett der Frau Holle.
extension _Theater on DingPainter {
  bool theater(IsoPen pen, PropDef p) {
    switch (p.gestalt) {
      case 'theatersitze':
        _theatersitze(pen);
      case 'theatervorhang':
        _theatervorhang(pen);
      case 'himmelwand':
        _himmelwand(pen, p.x.toDouble());
      case 'souffleurkasten':
        _souffleurkasten(pen);
      case 'schneemaschine':
        _schneemaschine(pen);
      case 'pausengong':
        _pausengong(pen);
      case 'kassenhaus':
        _kassenhaus(pen);
      case 'hollebett':
        _hollebett(pen);
      case 'lesepult':
        _lesepult(pen);
      default:
        return false;
    }
    return true;
  }

  static const _samt = Color(0xFF9E2436), _goldborte = Color(0xFFD9B14A);

  /// Zwei schmale Sitze je Kachel, von hinten gesehen, mit Nummernschild.
  void _theatersitze(IsoPen pen) {
    final c = pen.c;
    pen.box(0, 0.24, 1, 0.8, 0, 0.05, const Color(0xFF3A231C), drawTop: true);
    for (final u in const [0.03, 0.52]) {
      const b = 0.45;
      // Sitzfläche, dahinter die Lehne.
      pen.box(u + 0.03, 0.22, u + b - 0.03, 0.66, 0.2, 0.32, shade(_samt, -0.12), top: shade(_samt, 0.16));
      for (final v in const [0.62, 0.66, 0.7, 0.74]) {
        pen.onFront(v, () => c.drawRRect(_sitzlehne(u, b), Paint()..color = shade(_samt, v < 0.7 ? 0.05 : -0.35)));
      }
      pen.onFront(0.78, () {
        final r = _sitzlehne(u, b);
        c
          ..drawRRect(r, Paint()..shader = Gradient.linear(Offset(u, 0.8), Offset(u, 0.12), [shade(_samt, 0.12), shade(_samt, -0.12), shade(_samt, -0.4)], const [0, 0.5, 1]))
          ..drawRRect(r.deflate(0.035), _strich(withAlpha(shade(_samt, 0.5), 0.35), 0.01))
          ..drawRRect(r, _strich(shade(_samt, -0.55), 0.012))
          ..drawCircle(Offset(u + b / 2, 0.68), 0.03, Paint()..color = _goldborte);
      });
      // Armlehnen aus dunklem Holz
      pen.box(u - 0.02, 0.26, u + 0.03, 0.78, 0.42, 0.47, const Color(0xFF4A2C20));
    }
    pen.box(0.95, 0.26, 1, 0.78, 0.42, 0.47, const Color(0xFF4A2C20));
  }

  RRect _sitzlehne(double u, double b) => RRect.fromRectAndCorners(
        Rect.fromLTRB(u + 0.03, 0.1, u + b - 0.03, 0.8),
        bottomLeft: const Radius.circular(0.14),
        bottomRight: const Radius.circular(0.14),
        topLeft: const Radius.circular(0.02),
        topRight: const Radius.circular(0.02),
      );

  /// Ein Stück geraffter Vorhang; nebeneinander laufen die Falten durch.
  void _theatervorhang(IsoPen pen) {
    final c = pen.c;
    weicherFleck(c, pen.p(0.5, 0.75, 0), 30, 12, 0, DingPainter._black, 0.35);
    const oben = 2.14;
    for (var i = 0; i < 6; i++) {
      final u0 = i / 6, u1 = (i + 1) / 6, tief = i.isEven ? 0.66 : 0.54;
      final a = pen.p(u0, i.isEven ? 0.54 : 0.66, oben), m = pen.p((u0 + u1) / 2, tief, oben), b = pen.p(u1, i.isEven ? 0.54 : 0.66, oben);
      final au = pen.p(u0, i.isEven ? 0.54 : 0.66, 0.04), mu = pen.p((u0 + u1) / 2, tief, 0.04), bu = pen.p(u1, i.isEven ? 0.54 : 0.66, 0.04);
      pen
        ..poly([a, m, mu, au], Paint()..shader = Gradient.linear(a, au, [shade(_samt, -0.1), shade(_samt, 0.02), shade(_samt, -0.4)], const [0, 0.4, 1]))
        ..poly([m, b, bu, mu], Paint()..shader = Gradient.linear(b, bu, [shade(_samt, 0.2), shade(_samt, 0.12), shade(_samt, -0.3)], const [0, 0.4, 1]));
      // Goldborte und Fransen
      for (final (o1, o2) in [(au, mu), (mu, bu)]) {
        c.drawLine(o1.translate(0, -5), o2.translate(0, -5), pen.stroke(_goldborte, 2.4));
        for (var k = 0; k < 4; k++) {
          final f = Offset.lerp(o1, o2, (k + 0.5) / 4)!;
          c.drawLine(f.translate(0, -4), f.translate(0, 0.6), pen.stroke(shade(_goldborte, -0.18), 1));
        }
      }
    }
    // Schabracke oben
    pen.box(0, 0.5, 1, 0.72, oben - 0.16, oben + 0.02, shade(_samt, -0.22), edge: withAlpha(_goldborte, 0.8));
    for (var i = 0; i < 4; i++) {
      final l = pen.p(i / 4, 0.725, oben - 0.16), r = pen.p((i + 1) / 4, 0.725, oben - 0.16), t = pen.p((i + 0.5) / 4, 0.725, oben - 0.4);
      final bogen = Path()
        ..moveTo(l.dx, l.dy)
        ..quadraticBezierTo(t.dx, t.dy, r.dx, r.dy)
        ..close();
      c
        ..drawPath(bogen, pen.fill(shade(_samt, -0.12)))
        ..drawPath(bogen, pen.stroke(_goldborte, 1.3));
    }
  }

  /// Gemalter Himmel auf Leinwand. [x] ist die Spalte: Das Bild läuft durch.
  void _himmelwand(IsoPen pen, double x) {
    final c = pen.c;
    const hoch = 2.02, blau = Color(0xFF7FB8DC);
    pen.box(0, 0.1, 1, 0.2, 0, hoch, shade(blau, -0.35), edge: withAlpha(const Color(0xFFC9A777), 0.9));
    pen.onFront(0.205, () {
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(0, 0, 1, hoch))
        ..drawRect(const Rect.fromLTRB(0, 0, 1, hoch), Paint()..shader = Gradient.linear(const Offset(0, hoch), const Offset(0, 0.4), [shade(blau, -0.12), blau, const Color(0xFFDCEBEA)], const [0, 0.5, 1]))
        ..translate(-x, 0);
      // Sonne mit Strahlen aus Goldpapier
      const s = Offset(13.6, 1.5);
      if ((x - s.dx).abs() < 2) {
        for (var i = 0; i < 12; i++) {
          final r = Offset.fromDirection(i * math.pi / 6), n = Offset(-r.dy, r.dx) * 0.06;
          c.drawPath(Path()..addPolygon([s + r * 0.28 + n, s + r * (i.isEven ? 0.5 : 0.42), s + r * 0.28 - n], true), Paint()..color = _goldborte);
        }
        c
          ..drawCircle(s, 0.29, Paint()..color = const Color(0xFFF1C95A))
          ..drawCircle(s, 0.29, _strich(shade(_goldborte, -0.25), 0.014));
      }
      // Wolken: an Fäden aufgehängt, jede ein wenig schief
      for (final (wx, wz, r) in const [(11.0, 1.42, 0.2), (12.3, 1.1, 0.15), (15.2, 1.2, 0.2), (16.7, 1.55, 0.24), (18.3, 1.2, 0.17), (19.7, 1.5, 0.22), (20.9, 1.1, 0.16)]) {
        if ((x + 0.5 - wx).abs() > 1.5) continue;
        c.drawLine(Offset(wx, wz), Offset(wx, hoch), _strich(withAlpha(DingPainter._white, 0.35), 0.008));
        for (final (dx, dz, k) in const [(-1.1, -0.1, 0.72), (1.15, -0.12, 0.7), (-0.35, 0.28, 0.9), (0.5, 0.22, 0.86), (0.0, -0.18, 0.92)]) {
          c.drawCircle(Offset(wx + dx * r + 0.02, wz + dz * r - 0.03), r * k, Paint()..color = withAlpha(shade(blau, -0.3), 0.35));
        }
        for (final (dx, dz, k) in const [(-1.1, -0.1, 0.72), (1.15, -0.12, 0.7), (-0.35, 0.28, 0.9), (0.5, 0.22, 0.86), (0.0, -0.18, 0.92)]) {
          c.drawCircle(Offset(wx + dx * r, wz + dz * r), r * k, Paint()..color = const Color(0xFFF7F6F0));
        }
      }
      // Hügel, hinten blaugrün, vorn grün
      for (final (f, h, w, ph) in const [(Color(0xFF6F9F92), 0.62, 0.8, 0.4), (Color(0xFF6C9A57), 0.42, 1.15, 2.1), (Color(0xFF4F7C43), 0.22, 0.9, 4.0)]) {
        final weg = Path()..moveTo(x, 0);
        for (var i = 0; i <= 10; i++) {
          final gx = x + i / 10;
          weg.lineTo(gx, h + 0.13 * math.sin(gx * w + ph) + 0.05 * math.sin(gx * w * 2.3 + ph));
        }
        weg
          ..lineTo(x + 1, 0)
          ..close();
        c.drawPath(weg, Paint()..color = f);
      }
      c.restore();
    });
  }

  /// Muschelförmige Haube im Bühnenboden, offen zur Bühne hin. Aus ihr leuchtet
  /// eine kleine Lampe auf ein Buch.
  void _souffleurkasten(IsoPen pen) {
    final c = pen.c;
    const holz = Color(0xFF5B2B26);
    final glut = pen.p(0.5, 0.2, 0.2);
    c.drawCircle(glut, 26, Paint()..shader = Gradient.radial(glut, 26, const [Color(0x99FFE2A8), Color(0x00FFE2A8)]));
    pen.box(0.08, 0.2, 0.92, 0.86, 0, 0.06, shade(holz, -0.3));
    Path bogen(double r) => Path()
      ..moveTo(0.5 - r, 0.05)
      ..cubicTo(0.5 - r, 0.05 + r * 1.35, 0.5 + r, 0.05 + r * 1.35, 0.5 + r, 0.05)
      ..close();
    for (var i = 0; i < 9; i++) {
      pen.onFront(0.32 + i * 0.055, () => c.drawPath(bogen(0.3 + 0.012 * i), Paint()..color = shade(holz, -0.42 + i * 0.03)));
    }
    pen.onFront(0.82, () {
      final b = bogen(0.4);
      c
        ..drawPath(b, Paint()..shader = Gradient.linear(const Offset(0.2, 0.5), const Offset(0.8, 0.05), [shade(holz, 0.3), holz, shade(holz, -0.35)], const [0, 0.5, 1]))
        ..drawPath(b, _strich(_goldborte, 0.022));
      for (final a in const [0.16, 0.33, 0.5, 0.67, 0.84]) {
        c.drawLine(const Offset(0.5, 0.06), Offset(0.5 + 0.36 * math.cos(math.pi * a), 0.06 + 0.36 * math.sin(math.pi * a)), _strich(withAlpha(_goldborte, 0.55), 0.012));
      }
      c.drawCircle(const Offset(0.5, 0.08), 0.045, Paint()..color = _goldborte);
    });
  }

  /// Holzgestell mit Lattentrommel und Kurbel; darunter liegt Papierschnee.
  void _schneemaschine(IsoPen pen) {
    final c = pen.c;
    const holz = Color(0xFF8A6440);
    weicherFleck(c, pen.p(0.5, 0.55, 0), 30, 14, 0, const Color(0xFFF4F6F8), 0.85);
    final rng = Rng(0x7363);
    for (var i = 0; i < 26; i++) {
      c.drawCircle(pen.p(0.05 + rng.nextDouble() * 0.9, 0.1 + rng.nextDouble() * 0.85, 0.01), 0.8 + rng.nextDouble(), pen.fill(const Color(0xFFFFFFFF)));
    }
    for (final (u, v) in const [(0.1, 0.24), (0.84, 0.24), (0.1, 0.7), (0.84, 0.7)]) {
      pen.box(u, v, u + 0.07, v + 0.07, 0, 0.96, shade(holz, v < 0.5 ? -0.2 : 0));
    }
    for (var i = 0; i < 7; i++) {
      pen.onFront(0.26 + i * 0.07, () => c.drawCircle(const Offset(0.5, 0.86), 0.33, _strich(shade(holz, -0.3 + i * 0.05), 0.05)));
    }
    for (var i = 0; i < 14; i++) {
      final a = i * math.pi / 7 + 0.1, u = 0.5 + 0.33 * math.cos(a), z = 0.86 + 0.33 * math.sin(a);
      if (math.sin(a) < -0.2) continue;
      c.drawLine(pen.p(u, 0.26, z), pen.p(u, 0.7, z), pen.stroke(shade(holz, 0.2), 2.2));
    }
    pen.onFront(0.72, () {
      const m = Offset(0.5, 0.86);
      c
        ..drawCircle(m, 0.3, Paint()..color = const Color(0xE6F2F4F6))
        ..drawCircle(m, 0.33, _strich(holz, 0.055))
        ..drawCircle(m, 0.355, _strich(shade(holz, -0.45), 0.012));
      for (var i = 0; i < 3; i++) {
        final r = Offset.fromDirection(i * math.pi / 3 + 0.3) * 0.31;
        c.drawLine(m - r, m + r, _strich(shade(holz, -0.12), 0.04));
      }
      c.drawCircle(m, 0.05, Paint()..color = DingPainter._stahl);
    });
    // Kurbel
    final m = pen.p(0.5, 0.74, 0.86), k = pen.p(0.72, 0.8, 0.66);
    c
      ..drawLine(m, k, pen.stroke(DingPainter._stahl, 3))
      ..drawLine(k, k.translate(5, 3), pen.stroke(const Color(0xFFB03A32), 4.4));
  }

  /// Bronzescheibe in einem schwarzen Rahmen, daneben hängt der Schlägel.
  void _pausengong(IsoPen pen) {
    final c = pen.c;
    const lack = Color(0xFF2A1E1C), bronze = Color(0xFFC58F3C);
    weicherFleck(c, pen.p(0.5, 0.55, 0), 24, 11, 0, DingPainter._black, 0.35);
    for (final u in const [0.08, 0.86]) {
      pen.box(u - 0.02, 0.34, u + 0.08, 0.72, 0, 0.06, lack);
      pen.box(u, 0.48, u + 0.06, 0.56, 0.06, 1.24, lack, edge: withAlpha(_goldborte, 0.5));
    }
    pen.box(0.02, 0.46, 0.98, 0.58, 1.2, 1.28, lack, edge: withAlpha(_goldborte, 0.8));
    for (final u in const [0.36, 0.64]) {
      c.drawLine(pen.p(u, 0.52, 1.2), pen.p(u, 0.52, 0.98), pen.stroke(const Color(0xFFD8C9A0), 1.2));
    }
    pen.onFront(0.51, () => c.drawCircle(const Offset(0.5, 0.72), 0.32, Paint()..color = shade(bronze, -0.5)));
    pen.onFront(0.54, () {
      const m = Offset(0.5, 0.72);
      c
        ..drawCircle(m, 0.32, Paint()..shader = Gradient.radial(const Offset(0.42, 0.84), 0.5, [shade(bronze, 0.5), bronze, shade(bronze, -0.35)], const [0, 0.5, 1]))
        ..drawCircle(m, 0.24, _strich(withAlpha(shade(bronze, -0.5), 0.6), 0.014))
        ..drawCircle(m, 0.1, Paint()..color = shade(bronze, 0.25))
        ..drawCircle(m, 0.32, _strich(shade(bronze, 0.4), 0.014));
    });
    c.drawLine(pen.p(0.92, 0.6, 1.1), pen.p(0.92, 0.6, 0.62), pen.stroke(const Color(0xFF8A6440), 2.4));
    pen.sphere(0.92, 0.6, 0.58, 0.06, const Color(0xFFE7DCC6));
  }

  /// Häuschen mit Fenster, Zahlbrett und rot-weißem Dach.
  void _kassenhaus(IsoPen pen) {
    final c = pen.c;
    const holz = Color(0xFF7A2C34), creme = Color(0xFFEFE4CC);
    pen.box(0.06, 0.12, 0.94, 0.84, 0, 0.62, holz, edge: withAlpha(_goldborte, 0.6));
    pen.onFront(0.845, () {
      for (final u in const [0.12, 0.53]) {
        c.drawRect(Rect.fromLTRB(u, 0.1, u + 0.35, 0.52), _strich(_goldborte, 0.016));
      }
    });
    // Innen Licht, davor die Pfosten
    pen.box(0.1, 0.16, 0.9, 0.4, 0.62, 1.34, const Color(0xFF4A2A22));
    final l = pen.p(0.5, 0.6, 1.02);
    c.drawCircle(l, 24, Paint()..shader = Gradient.radial(l, 24, const [Color(0xAAFFE2A8), Color(0x00FFE2A8)]));
    pen.onFront(0.62, () => c.drawRect(const Rect.fromLTRB(0.14, 0.66, 0.86, 1.3), Paint()..color = const Color(0x55FFE9BE)));
    pen.box(0.02, 0.74, 0.98, 0.98, 0.62, 0.67, shade(holz, 0.18), edge: withAlpha(_goldborte, 0.9));
    for (final u in const [0.06, 0.87]) {
      pen.box(u, 0.76, u + 0.07, 0.84, 0.67, 1.34, holz);
    }
    // Rolle mit Eintrittskarten und eine Klingel
    pen.cylinder(0.3, 0.86, 0.06, 0.67, 0.75, const Color(0xFFE8B84C), top: creme);
    pen.sphere(0.68, 0.86, 0.69, 0.045, _goldborte, squash: 0.8);
    // Dach mit Streifen und Zacken
    pen.box(0, 0.06, 1, 0.94, 1.34, 1.4, shade(holz, -0.2));
    for (var i = 0; i < 6; i++) {
      final u0 = i / 6, u1 = (i + 1) / 6, f = i.isEven ? const Color(0xFFB3303F) : creme;
      pen
        ..poly([pen.p(u0, 0.5, 1.68), pen.p(u1, 0.5, 1.68), pen.p(u1, 1, 1.4), pen.p(u0, 1, 1.4)], pen.fill(f))
        ..poly([pen.p(u0, 1, 1.4), pen.p(u1, 1, 1.4), pen.p((u0 + u1) / 2, 1, 1.29)], pen.fill(shade(f, -0.12)));
    }
    final s = pen.sideU(0, 1);
    pen.poly([pen.p(s, 0.5, 1.68), pen.p(s, 1, 1.4), pen.p(s, 0.06, 1.4)], pen.fill(shade(holz, -0.35)));
  }

  /// Schlankes Pult mit schräger Platte und Leselampe. Es steht zum Saal hin.
  void _lesepult(IsoPen pen) {
    const holz = Color(0xFF6B3E26);
    weicherFleck(pen.c, pen.p(0.5, 0.6, 0), 20, 9, 0, DingPainter._black, 0.4);
    pen.box(0.2, 0.32, 0.8, 0.84, 0, 0.07, shade(holz, -0.2), edge: withAlpha(_goldborte, 0.5));
    pen.box(0.28, 0.42, 0.72, 0.76, 0.07, 0.92, holz, edge: withAlpha(_goldborte, 0.5));
    pen.onFront(0.765, () {
      pen.c
        ..drawRect(const Rect.fromLTRB(0.34, 0.16, 0.66, 0.84), _strich(_goldborte, 0.016))
        ..drawCircle(const Offset(0.5, 0.52), 0.09, _strich(_goldborte, 0.02));
    });
    // Platte: vorn höher als hinten, die Rednerin steht hinter dem Pult.
    final platte = [pen.p(0.18, 0.28, 0.94), pen.p(0.82, 0.28, 0.94), pen.p(0.82, 0.86, 1.14), pen.p(0.18, 0.86, 1.14)];
    pen
      ..poly([pen.p(0.18, 0.86, 1.14), pen.p(0.82, 0.86, 1.14), pen.p(0.76, 0.8, 0.9), pen.p(0.24, 0.8, 0.9)], pen.fill(shade(holz, -0.12)))
      ..poly(platte, pen.fill(shade(holz, 0.18)))
      ..poly([pen.p(0.34, 0.36, 0.975), pen.p(0.66, 0.36, 0.975), pen.p(0.66, 0.74, 1.106), pen.p(0.34, 0.74, 1.106)], pen.fill(DingPainter._papier))
      ..poly(platte, pen.stroke(_goldborte, 1));
    final kopf = pen.p(0.3, 0.62, 1.4);
    pen.c
      ..drawLine(pen.p(0.24, 0.84, 1.13), kopf, pen.stroke(DingPainter._brass, 1.6))
      ..drawCircle(kopf, 9, Paint()..shader = Gradient.radial(kopf, 9, const [Color(0xAAFFE2A8), Color(0x00FFE2A8)]))
      ..drawCircle(kopf, 3.2, pen.fill(DingPainter._brass));
  }

  /// Bauernbett, aus dem die Federdecke quillt.
  void _hollebett(IsoPen pen) {
    const holz = Color(0xFF7A5230), blau = Color(0xFF3F6E93);
    weicherFleck(pen.c, pen.p(0.5, 0.55, 0), 30, 14, 0, DingPainter._black, 0.3);
    pen.box(0.02, 0.06, 0.98, 0.14, 0, 0.98, blau, edge: withAlpha(DingPainter._white, 0.4));
    pen.onFront(0.145, () {
      for (final (o, f) in const [(Offset(0.5, 0.78), Color(0xFFD6493F)), (Offset(0.3, 0.76), Color(0xFFE8B84C)), (Offset(0.7, 0.76), Color(0xFFE8B84C))]) {
        for (var i = 0; i < 6; i++) {
          pen.c.drawCircle(o + Offset.fromDirection(i * math.pi / 3) * 0.05, 0.034, Paint()..color = f);
        }
        pen.c.drawCircle(o, 0.028, Paint()..color = const Color(0xFFF7E7B0));
      }
    });
    pen.box(0.04, 0.14, 0.96, 0.92, 0.08, 0.34, holz);
    for (final (u, v, z, r) in const [
      (0.3, 0.26, 0.5, 0.17), (0.7, 0.26, 0.5, 0.17), //
      (0.24, 0.5, 0.46, 0.2), (0.52, 0.46, 0.52, 0.22), (0.8, 0.5, 0.46, 0.19), //
      (0.22, 0.76, 0.42, 0.19), (0.5, 0.76, 0.48, 0.22), (0.8, 0.76, 0.42, 0.18),
    ]) {
      pen.sphere(u, v, z, r, v < 0.3 ? const Color(0xFFE9EEF4) : const Color(0xFFF8F8F5), squash: 0.72);
    }
    pen.box(0.02, 0.92, 0.98, 0.98, 0, 0.44, blau, edge: withAlpha(DingPainter._white, 0.4));
    pen.onFront(0.985, () {
      for (final u in const [0.28, 0.5, 0.72]) {
        pen.c.drawPath(
          Path()
            ..moveTo(u, 0.12)
            ..cubicTo(u - 0.13, 0.24, u - 0.05, 0.36, u, 0.28)
            ..cubicTo(u + 0.05, 0.36, u + 0.13, 0.24, u, 0.12),
          Paint()..color = const Color(0xFFD6493F),
        );
      }
    });
  }
}
