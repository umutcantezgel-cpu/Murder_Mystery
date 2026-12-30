part of 'untergrund.dart';

/// Große Dinge, die selbst der Ort sind: Sessel, Steintür, Tor, Kessel,
/// Hutschachtel, Nische, Liegestuhl und der Platz unter einem Regal.
extension _Buehne on Untergrund {
  Shader _senkrecht(Rect r, List<Color> farben, [List<double>? stufen]) =>
      LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: farben, stops: stufen).createShader(r);

  Shader _waagrecht(Rect r, List<Color> farben, [List<double>? stufen]) =>
      LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: farben, stops: stufen).createShader(r);

  /// Ohrensessel von vorn: Lehne mit Knöpfen, Sitz, zwei Armlehnen.
  void _sessel(Color f) {
    _dielen(const Color(0xFF3A2A20), breite: 11);
    c.drawRect(alles, Paint()..color = const Color(0x66060304));
    final l = b * 0.17, r = b * 0.83, naht = h * 0.52, vorn = h * 0.86;
    final flaum = (b * h * 1.4).round();
    void polster(Path p, Color farbe, {double hoehe = 1.4}) {
      s.koerper(p, farbe, h: hoehe, glanz: 0.16, tief: 0.3);
      s.koernung(p, flaum ~/ 3, const Color(0x1CFFFFFF), const Color(0x26000000), r: 0.1);
    }

    // Lehne, oben gewölbt.
    final lehne = Path()
      ..moveTo(l - b * 0.02, naht + 3)
      ..lineTo(l + b * 0.02, h * 0.04)
      ..quadraticBezierTo(b / 2, -h * 0.13, r - b * 0.02, h * 0.04)
      ..lineTo(r + b * 0.02, naht + 3)
      ..close();
    polster(lehne, f);
    c.save();
    c.clipPath(lehne);
    // Rauten mit Knöpfen.
    final weite = b * 0.11, tiefe = math.max(7.0, h * 0.17);
    Offset knopf(int i, int j) => Offset(b / 2 + (i + (j.isOdd ? 0.5 : 0)) * weite, h * 0.05 + j * tiefe * 0.8);
    for (var j = 0; j < 6; j++) {
      for (var i = -5; i <= 5; i++) {
        final k = knopf(i, j);
        if (k.dy > naht - 2) continue;
        for (final d in [Offset(-weite / 2, tiefe * 0.8), Offset(weite / 2, tiefe * 0.8)]) {
          final e = k + d, m = (k + e) / 2 + const Offset(0, 0.7);
          s.linie(Path()..moveTo(k.dx, k.dy)..quadraticBezierTo(m.dx, m.dy, e.dx, e.dy), ton(f, -0.45).withValues(alpha: 0.7), 0.5);
          s.linie(Path()..moveTo(k.dx + 0.4, k.dy + 0.5)..quadraticBezierTo(m.dx + 0.4, m.dy + 0.5, e.dx + 0.4, e.dy + 0.5), ton(f, 0.25).withValues(alpha: 0.4), 0.3);
        }
      }
    }
    for (var j = 0; j < 6; j++) {
      for (var i = -5; i <= 5; i++) {
        final k = knopf(i, j);
        if (k.dy < naht - 2) s.koerper(kreisPfad(k, 0.85), ton(f, -0.1), h: 0.3, glanz: 0.4);
      }
    }
    final unten = Rect.fromLTRB(0, naht - h * 0.12, b, naht + 3);
    c.drawRect(unten, Paint()..shader = _senkrecht(unten, const [Color(0x00080304), Color(0x99080304)]));
    c.restore();
    // Sitzkissen.
    final sitz = Path()
      ..moveTo(l, naht)
      ..quadraticBezierTo(b / 2, naht - 1.6, r, naht)
      ..lineTo(r + b * 0.02, vorn - 2)
      ..quadraticBezierTo(b / 2, vorn + 1.6, l - b * 0.02, vorn - 2)
      ..close();
    polster(sitz, ton(f, 0.1));
    s.linie(Path()..moveTo(l - b * 0.018, vorn - 3.4)..quadraticBezierTo(b / 2, vorn, r + b * 0.018, vorn - 3.4), ton(f, 0.45).withValues(alpha: 0.55), 0.4);
    // Die Ritze zwischen Lehne und Sitz.
    s.linie(Path()..moveTo(l, naht)..quadraticBezierTo(b / 2, naht - 1.6, r, naht), const Color(0xDD0A0304), 0.9);
    // Vorderseite mit Borte.
    final blende = Rect.fromLTRB(l - b * 0.02, vorn, r + b * 0.02, h + 2);
    c.drawRect(blende, Paint()..shader = _senkrecht(blende, [ton(f, -0.55), ton(f, -0.2), ton(f, -0.4)], const [0, 0.35, 1]));
    for (var x = blende.left; x < blende.right; x += 1.3) {
      s.strich(Offset(x, h - 3.4), Offset(x + z.zwischen(-0.2, 0.2), h + 1), const Color(0xB3C79A3F), 0.4);
    }
    s.strich(Offset(blende.left, h - 3.6), Offset(blende.right, h - 3.6), const Color(0xFFC79A3F), 0.7);
    // Armlehnen, davor gerundet, oben die Ohren.
    for (final links in const [true, false]) {
      double x(double v) => links ? v * b : b - v * b;
      final ohr = Path()
        ..moveTo(x(0.03), h * 0.44)
        ..cubicTo(x(-0.01), h * 0.2, x(0.04), -h * 0.06, x(0.17), -h * 0.02)
        ..cubicTo(x(0.21), h * 0.12, x(0.2), h * 0.3, x(0.165), h * 0.46)
        ..close();
      polster(ohr, ton(f, links ? 0.07 : -0.08), hoehe: 1.8);
      final arm = Path()
        ..moveTo(x(-0.02), h + 2)
        ..lineTo(x(-0.02), h * 0.46)
        ..cubicTo(x(0.03), h * 0.38, x(0.13), h * 0.38, x(0.165), h * 0.46)
        ..lineTo(x(0.155), h + 2)
        ..close();
      polster(arm, ton(f, links ? 0.1 : -0.06), hoehe: 2);
      final rolle = Offset(x(0.07), h * 0.62), rr = math.min(b * 0.055, h * 0.1);
      s.koerper(kreisPfad(rolle, rr), ton(f, links ? 0.05 : -0.1), h: 0.7);
      for (var i = 0; i < 14; i++) {
        final w = i / 14 * math.pi * 2;
        s.kreis(rolle + Offset(math.cos(w), math.sin(w)) * (rr - 0.6), 0.32, const Color(0xFFC79A3F));
      }
      // Die Ritze neben dem Sitz.
      s.linie(Path()..moveTo(x(0.17), naht)..lineTo(x(0.158), vorn), const Color(0xCC0A0304), 0.9);
    }
  }

  /// Versiegelte Steintür in einem Felsengrab: Rahmen aus Blöcken, darin eine
  /// Platte mit eingemeißelten Bildern.
  void _steintuer(Color f) {
    _platten(ton(f, -0.18), math.max(18, b * 0.22), math.max(12, h * 0.17));
    final t = Rect.fromLTRB(b * 0.2, h * 0.1, b * 0.8, h * 1.05);
    // Laibung.
    c.drawRect(t.inflate(1.8), Paint()..color = const Color(0xE61A110A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    final platte = _eck(t, 0.8);
    s.koerper(platte, ton(f, 0.04), h: 0, glanz: 0.16, tief: 0.2, kante: 0.4);
    s.koernung(platte, (t.width * t.height * 1.6).round(), const Color(0x2EFFFFFF), const Color(0x36000000), r: 0.1);
    c.save();
    c.clipPath(platte);
    for (var i = 0; i < 9; i++) {
      s.hauch(Offset(z.zwischen(t.left, t.right), z.zwischen(t.top, t.bottom)), z.zwischen(3, 9), i.isEven ? const Color(0x1F000000) : const Color(0x1EFFF2D8));
    }
    void meissel(Path p, [double w = 0.5]) {
      s.linie(p.shift(const Offset(0.28, 0.32)), const Color(0x70FFF0D0), w * 0.8);
      s.linie(p, ton(f, -0.55), w);
    }

    final m = Offset(b / 2, t.top + t.height * 0.27), r = math.min(t.width, t.height) * 0.13;
    meissel(_eck(t.deflate(2.6)), 0.4);
    // Sonne mit Flügeln.
    meissel(kreisPfad(m, r), 0.7);
    meissel(kreisPfad(m, r * 0.62), 0.4);
    for (final v in const [-1.0, 1.0]) {
      for (var i = 0; i < 4; i++) {
        final y = m.dy - r * 0.5 + i * r * 0.36, weit = t.width * (0.4 - i * 0.06);
        meissel(Path()..moveTo(m.dx + v * r * 1.1, y)..quadraticBezierTo(m.dx + v * weit * 0.6, y - r * 0.5, m.dx + v * weit, y + r * 0.1), 0.45);
      }
      // Je eine Lilie an der Seite.
      final fuss = Offset(m.dx + v * t.width * 0.34, t.top + t.height * 0.76), stiel = t.height * 0.2;
      meissel(Path()..moveTo(fuss.dx, fuss.dy)..quadraticBezierTo(fuss.dx - v * 1.4, fuss.dy - stiel * 0.5, fuss.dx, fuss.dy - stiel), 0.5);
      for (final d in const [-0.7, 0.0, 0.7]) {
        meissel(gedreht(Path()..moveTo(0, 0)..quadraticBezierTo(-1.2, -2, 0, -4.4)..quadraticBezierTo(1.2, -2, 0, 0), d, Offset(fuss.dx, fuss.dy - stiel)), 0.38);
      }
    }
    // Wellen unten.
    for (final y in [t.top + t.height * 0.8, t.top + t.height * 0.85]) {
      final p = Path()..moveTo(t.left + 4, y);
      for (var x = t.left + 4; x < t.right - 5; x += 3.2) {
        p
          ..relativeLineTo(1.6, -1.3)
          ..relativeLineTo(1.6, 1.3);
      }
      meissel(p, 0.4);
    }
    // Ein alter Riss.
    final q = Path()..moveTo(t.left + t.width * 0.66, t.top);
    for (var i = 0; i < 9; i++) {
      q.relativeLineTo(z.zwischen(-1.4, 1.8), t.height * 0.055);
    }
    meissel(q, 0.22);
    c.restore();
    // Sand auf der Schwelle.
    for (var i = 0; i < 26; i++) {
      s.hauch(Offset(z.zwischen(0, b), h - z.zwischen(-1, 3.5)), z.zwischen(2.5, 6), ton(f, 0.2).withValues(alpha: 0.4));
    }
  }

  /// Zwei Torflügel aus Latten, dazwischen ein Spalt mit Nacht dahinter.
  void _tor(Color f) {
    c.drawRect(alles, Paint()..shader = _senkrecht(alles, const [Color(0xFF0E1822), Color(0xFF1C2C30), Color(0xFF0C120E)], const [0, 0.55, 1]));
    for (var i = 0; i < 40; i++) {
      s.linie(Path()..moveTo(b / 2 + z.zwischen(-12, 12), h + 1)..relativeQuadraticBezierTo(z.zwischen(-1, 1), -h * 0.12, z.zwischen(-3, 3), -h * z.zwischen(0.15, 0.36)), const Color(0xAA0A140D), 0.6);
    }
    final spalt = b * 0.115;
    for (final links in const [true, false]) {
      final r = Rect.fromLTRB(links ? -1 : b / 2 + spalt / 2, h * 0.02, links ? b / 2 - spalt / 2 : b + 1, h * 0.97);
      c.save();
      c.clipRect(r);
      final n = math.max(3, (r.width / 8.5).round()), w = r.width / n;
      for (var i = 0; i < n; i++) {
        final l = Rect.fromLTWH(r.left + i * w, r.top, w, r.height);
        _brett(l.deflate(0.05), ton(f, z.zwischen(-0.12, 0.1)), quer: false, dichte: 0.8);
        c.drawRect(Rect.fromLTWH(l.right - 0.5, l.top, 0.5, l.height), Paint()..color = const Color(0xCC060804));
      }
      c.restore();
      // Querhölzer, Strebe und Bänder.
      final oben = r.top + r.height * 0.16, unten = r.top + r.height * 0.84, dick = math.min(b, h) * 0.085;
      final aussen = links ? r.left : r.right, innen = links ? r.right : r.left;
      final strebe = vieleck([Offset(aussen, unten - dick), Offset(aussen, unten), Offset(innen, oben + dick), Offset(innen, oben)]);
      s.koerper(strebe, ton(f, 0.02), h: 0.8);
      for (final y in [oben, unten]) {
        final q = Rect.fromLTRB(r.left, y - dick / 2, r.right, y + dick / 2);
        s.schatten(_eck(q), h: 1);
        _brett(q, ton(f, 0.12));
        final e = Rect.fromLTRB(links ? r.left : r.right - r.width * 0.42, y - dick * 0.16, links ? r.left + r.width * 0.42 : r.right, y + dick * 0.16);
        s.koerper(_eck(e, 0.6), const Color(0xFF26282C), h: 0.4, glanz: 0.3);
        for (var i = 0; i < 3; i++) {
          s.metall(kreisPfad(Offset(e.left + e.width * (0.18 + i * 0.32), y), 0.55), const Color(0xFF4A4E55), h: 0.2);
        }
      }
      s.linie(Path()..moveTo(innen, r.top)..lineTo(innen, r.bottom), links ? const Color(0xAA050805) : const Color(0x66FFFFFF), 0.5);
      if (links) {
        // Die Klinke.
        final k = Offset(innen - 4.4, h * 0.5);
        s.metall(eckPfad(k, 2.6, 7.5, 0.7), const Color(0xFF7A7E86), h: 0.5);
        s.metall(eckPfad(k + const Offset(-1.8, -1.2), 6, 1.3, 0.6), const Color(0xFF9AA0A8), h: 0.9);
      }
    }
  }

  /// Ein großer Kessel von oben auf einem Holztisch, voll mit duftendem Punsch.
  void _kessel(Color f) {
    _dielen(const Color(0xFF5A3A22), breite: 12);
    final m = Offset(b * 0.52, h * 0.5), r = math.min(b, h) * 0.47;
    for (final v in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(m.dx + v * r * 0.92, m.dy - r * 0.26)..quadraticBezierTo(m.dx + v * r * 1.3, m.dy, m.dx + v * r * 0.92, m.dy + r * 0.26), const Color(0xFF8A5A30), 2, h: 1.6);
    }
    s.metall(kreisPfad(m, r), f, h: 3);
    s.linie(kreisPfad(m, r * 0.97), ton(f, 0.5), 0.3);
    s.koerper(kreisPfad(m, r * 0.9), ton(f, -0.55), h: 0, glanz: 0.02, tief: 0.3);
    final punsch = kreisPfad(m, r * 0.85), rand = Rect.fromCircle(center: m, radius: r * 0.85);
    c.drawPath(punsch, Paint()..shader = const RadialGradient(colors: [Color(0xFFD08A34), Color(0xFFA85C1E), Color(0xFF5E2C10)], stops: [0, 0.7, 1]).createShader(rand));
    c.save();
    c.clipPath(punsch);
    // Orangenscheiben und Apfelstücke schwimmen am Rand.
    for (var i = 0; i < 7; i++) {
      final w = i / 7 * math.pi * 2 + 0.5, o = m + Offset(math.cos(w), math.sin(w)) * r * z.zwischen(0.52, 0.68);
      if (i.isEven) {
        final k = r * 0.15;
        s.koerper(kreisPfad(o, k), const Color(0xFFE8963A), h: 0.3);
        s.kreis(o, k * 0.82, const Color(0xFFF6D08A));
        for (var j = 0; j < 8; j++) {
          final v = j / 8 * math.pi * 2 + w;
          s.linie(gedreht(ovalPfad(Offset(k * 0.45, 0), k * 0.6, k * 0.34), v, o), const Color(0xCCE8963A), 0.2);
        }
      } else {
        s.koerper(gedreht(eckPfad(Offset.zero, r * 0.17, r * 0.12, 0.9), w, o), const Color(0xFFE9D9A2), h: 0.3);
      }
    }
    for (var i = 0; i < 12; i++) {
      s.linie(kreisPfad(m + Offset(z.zwischen(-0.7, 0.7) * r, z.zwischen(-0.7, 0.7) * r), z.zwischen(0.3, 0.8)), const Color(0x88FFE3B0), 0.14);
    }
    s.linie(punsch, const Color(0xCC2A1206), 1.6);
    c.restore();
    // Dampf.
    for (var i = 0; i < 9; i++) {
      s.hauch(m + Offset(z.zwischen(-0.6, 0.6) * r, z.zwischen(-0.9, 0.3) * r), z.zwischen(4, 9), const Color(0x16FFF6E8));
    }
  }

  /// Eine offene Hutschachtel von oben, mit Seidenpapier ausgeschlagen.
  void _hutschachtel(Color f) {
    _teppich(const Color(0xFF5A3A2C));
    c.drawRect(alles, Paint()..color = const Color(0x55100806));
    final r = alles.deflate(math.min(b, h) * 0.045), d = math.min(b, h) * 0.05;
    Path oval(double um) => Path()..addRRect(RRect.fromRectAndRadius(r.deflate(um), Radius.elliptical((r.width / 2 - um) * 0.72, (r.height / 2 - um) * 0.86)));
    s.koerper(oval(0), f, h: 2.6);
    c.save();
    c.clipPath(oval(0));
    for (var x = r.left; x < r.right; x += 5) {
      c.drawRect(Rect.fromLTWH(x, 0, 2.2, h), Paint()..color = const Color(0x3DFFFFFF));
    }
    c.restore();
    s.linie(oval(0.3), const Color(0xFFD9B25A), 0.5);
    final loch = oval(d);
    s.koerper(loch, ton(f, 0.62), h: 0, glanz: 0.12, tief: 0.24);
    c.save();
    c.clipPath(loch);
    // Knicke im Seidenpapier.
    for (var i = 0; i < 26; i++) {
      final a = Offset(z.zwischen(0, b), z.zwischen(0, h)), w = z.zwischen(0, math.pi), l = z.zwischen(4, 13);
      final e = a + Offset(math.cos(w), math.sin(w)) * l;
      s.strich(a, e, const Color(0x30503038), 0.4);
      s.strich(a + const Offset(0.4, 0.4), e + const Offset(0.4, 0.4), const Color(0x66FFFFFF), 0.3);
    }
    s.linie(loch, const Color(0x99200E12), d * 0.9);
    c.restore();
    s.linie(loch, const Color(0xFFD9B25A), 0.3);
  }

  /// Eine gemauerte Nische mit Bogen. Auf ihrem Boden steht, was man hineinstellt.
  void _nische(Color f) {
    _platten(f, math.max(18, b * 0.24), math.max(11, h * 0.16));
    final boden = h * Untergrund.nischenboden, l = b * 0.13, r = b * 0.87, hoch = h * 0.08, bogen = math.min((r - l) / 2, h * 0.3);
    Path form(double um) => Path()
      ..moveTo(l - um, boden + um * 0.2)
      ..lineTo(l - um, hoch + bogen)
      ..quadraticBezierTo(l - um, hoch - um, l + (r - l) * 0.28, hoch - um)
      ..lineTo(r - (r - l) * 0.28, hoch - um)
      ..quadraticBezierTo(r + um, hoch - um, r + um, hoch + bogen)
      ..lineTo(r + um, boden + um * 0.2)
      ..close();
    s.koerper(form(3.2), ton(f, 0.16), h: 0.8);
    c.save();
    c.clipPath(form(0));
    final feld = Rect.fromLTRB(l, hoch, r, boden);
    c.drawRect(feld, Paint()..shader = _senkrecht(feld, [ton(f, -0.82), ton(f, -0.66), ton(f, -0.5)]));
    // Ziegel der Rückwand.
    var reihe = 0;
    for (var y = hoch; y < boden; y += 5.6) {
      for (var x = l - (reihe.isEven ? 6 : 0); x < r; x += 12) {
        s.koerper(_eck(Rect.fromLTWH(x + 0.4, y + 0.4, 11.2, 4.8), 0.5), ton(f, z.zwischen(-0.66, -0.52)), h: 0, glanz: 0.05, kante: 0.12);
      }
      reihe++;
    }
    for (final links in const [true, false]) {
      final t = Rect.fromLTWH(links ? l : r - 9, hoch, 9, boden - hoch);
      c.drawRect(t, Paint()..shader = _waagrecht(t, links ? const [Color(0xCC040303), Color(0x00040303)] : const [Color(0x00040303), Color(0x99040303)]));
    }
    final schatten = Rect.fromLTRB(l, hoch, r, hoch + h * 0.24);
    c.drawRect(schatten, Paint()..shader = _senkrecht(schatten, const [Color(0xCC040303), Color(0x00040303)]));
    // Der Boden der Nische.
    final platte = Rect.fromLTRB(l, boden - h * 0.1, r, boden);
    c.drawRect(platte, Paint()..shader = _senkrecht(platte, [ton(f, -0.45), ton(f, -0.08)]));
    s.koernung(_eck(platte), (platte.width * platte.height * 2).round(), const Color(0x24FFFFFF), const Color(0x33000000), r: 0.1);
    c.restore();
    final sims = _eck(Rect.fromLTRB(l - 4.5, boden, r + 4.5, boden + math.min(b, h) * 0.055), 0.5);
    s.koerper(sims, ton(f, 0.24), h: 1.4);
    s.koernung(sims, (b * 14).round(), const Color(0x2AFFFFFF), const Color(0x38000000), r: 0.1);
  }

  /// Gestreifter Stoff eines Liegestuhls zwischen zwei Holmen, darunter Gras.
  void _liegestuhl(Color f) {
    _gras(const Color(0xFF3F5A2C));
    final l = b * 0.15, r = b * 0.85, holm = math.min(b, h) * 0.085;
    final tuch = Path()
      ..moveTo(l, -2)
      ..lineTo(r, -2)
      ..quadraticBezierTo(r - 1.4, h / 2, r, h + 2)
      ..lineTo(l, h + 2)
      ..quadraticBezierTo(l + 1.4, h / 2, l, -2)
      ..close();
    s.schatten(tuch, h: 5, staerke: 0.7);
    c.save();
    c.clipPath(tuch);
    final feld = Rect.fromLTRB(l, 0, r, h);
    c.drawRect(feld, Paint()..color = const Color(0xFFF0E8D6));
    const n = 9;
    for (var i = 0; i < n; i += 2) {
      c.drawRect(Rect.fromLTWH(l + (r - l) * i / n, -1, (r - l) / n, h + 2), Paint()..color = f);
    }
    for (var y = 0.0; y < h; y += 0.55) {
      s.strich(Offset(l, y), Offset(r, y), const Color(0x12000000), 0.16);
    }
    // Der Stoff hängt durch.
    c.drawRect(feld, Paint()..shader = _waagrecht(feld, const [Color(0x66140C06), Color(0x00140C06), Color(0x22FFFFFF), Color(0x00140C06), Color(0x7A140C06)], const [0, 0.2, 0.42, 0.72, 1]));
    c.drawRect(feld, Paint()..shader = _senkrecht(feld, const [Color(0x33FFFFFF), Color(0x00000000), Color(0x44140C06), Color(0x11FFFFFF)], const [0, 0.3, 0.66, 1]));
    c.restore();
    for (final x in [l, r]) {
      final p = Rect.fromLTRB(x - holm / 2, -2, x + holm / 2, h + 2);
      s.schatten(_eck(p), h: 1.6, staerke: 0.6);
      _brett(p, const Color(0xFFB07A44), quer: false);
      s.linie(_eck(p, 0.6), const Color(0x663A2010), 0.3);
      for (final y in [h * 0.12, h * 0.9]) {
        s.metall(kreisPfad(Offset(x, y), holm * 0.2), const Color(0xFFC9CED4), h: 0.4);
      }
    }
  }

  /// Flach am Boden, der Blick geht unter ein Regal.
  void _untermregal(Color f) {
    _platten(f, math.max(17, b * 0.2), math.max(9, h * 0.13));
    // Nach hinten wird es dunkel.
    final tief = Rect.fromLTRB(0, 0, b, h * 0.62);
    c.drawRect(tief, Paint()..shader = _senkrecht(tief, const [Color(0xF2060405), Color(0xB3060405), Color(0x00060405)], const [0, 0.55, 1]));
    const holz = Color(0xFF6B4023);
    final kante = h * 0.2;
    for (final x in [b * 0.06, b * 0.9]) {
      final p = Rect.fromLTRB(x, kante - 1, x + b * 0.05, h * 0.5);
      s.schatten(_eck(p), h: 2.4, staerke: 0.7);
      _brett(p, ton(holz, -0.1), quer: false);
    }
    final schatten = Rect.fromLTRB(0, kante, b, kante + h * 0.14);
    c.drawRect(schatten, Paint()..shader = _senkrecht(schatten, const [Color(0xE6040202), Color(0x00040202)]));
    _brett(Rect.fromLTRB(0, -1, b, kante), holz);
    c.drawRect(Rect.fromLTRB(0, kante - 0.5, b, kante), Paint()..color = const Color(0x77FFDDB0));
    s.strich(Offset(0, kante * 0.24), Offset(b, kante * 0.24), const Color(0x88140A05), 0.4);
  }

  /// Von oben in einen Kübel geschaut: ein Rand aus Blech, die Wand fällt nach innen ab.
  void _eimer({required bool henkel}) {
    final d = _wandstaerke, f = farbe ?? const Color(0xFF8C949B), mass = innen.shortestSide, loch = oeffnung('eimer');
    Path oval(double raus) => _eck(innen.inflate(raus), mass * 0.46 + raus);
    c
      ..save()
      ..clipPath(loch);
    for (final (breit, dunkel) in const [(0.42, 0x38000000), (0.24, 0x4A000000), (0.1, 0x66000000)]) {
      c.drawPath(
        loch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = mass * breit
          ..color = Color(dunkel)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, mass * 0.03),
      );
    }
    for (var i = 1; i <= 3; i++) {
      s.linie(oval(-d * 0.62 * i), Color.fromRGBO(255, 255, 255, 0.2 / i), 0.22);
      s.linie(oval(-d * 0.62 * i - 0.3), Color.fromRGBO(0, 0, 0, 0.34 / i), 0.22);
    }
    c.restore();

    // Ringsum der Tisch, auf dem er steht.
    final aussen = oval(d * 0.62);
    c
      ..save()
      ..clipPath(Path()..fillType = PathFillType.evenOdd..addRect(alles)..addPath(aussen, Offset.zero));
    _dielen(const Color(0xFF3E2718), breite: 15);
    c
      ..drawPath(
        aussen.shift(const Offset(0.8, 1.2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = d * 0.9
          ..color = const Color(0xA6040302)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, d * 0.3),
      )
      ..restore();

    if (henkel) {
      for (final m in [Offset(innen.left - d * 0.42, h / 2), Offset(innen.right + d * 0.42, h / 2)]) {
        s.metall(eckPfad(m, d * 0.9, mass * 0.3, d * 0.42), ton(f, -0.12), h: 0.5);
      }
    }
    c.drawPath(
      Path()..fillType = PathFillType.evenOdd..addPath(aussen, Offset.zero)..addPath(loch, Offset.zero),
      Paint()..shader = SweepGradient(colors: [for (final t in const [0.3, -0.25, 0.42, -0.3, 0.22, -0.2, 0.3]) ton(f, t)]).createShader(alles),
    );
    s.linie(loch, const Color(0xCC05060A), 0.5);
    s.linie(aussen, const Color(0x99000000), 0.25);
    s.linie(oval(d * 0.46), const Color(0x70FFFFFF), 0.2);
  }

  /// Ein Puppentheater von vorn: goldener Rahmen, gemalte Stadt am Wasser, Bretter. Am Handy
  /// ist es hoch, dann hängt oben mehr Stoff.
  void _puppenbuehne(Color f) {
    c.drawRect(alles, _verlauf(ton(f, -0.1)));
    final unten = h * Untergrund.buehnenboden + 3, l = math.max(b * 0.06, b / 2 - 42), r = b - l, oben = h * 0.13;
    final offen = Rect.fromLTRB(l, oben, r, unten), stoff = math.max(oben + 3, unten - 50);
    c.save();
    c.clipRect(offen);
    final himmel = Rect.fromLTRB(l, stoff - 4, r, unten);
    c.drawRect(offen, Paint()..shader = _senkrecht(himmel, const [Color(0xFF1C2C52), Color(0xFF4F6D94), Color(0xFFE0A878)]));
    final m = offen.center.dx, mitte = unten - 26, breit = (r - l) / 2;
    s.kreis(Offset(m - breit * 0.62, mitte - 9), 3.4, const Color(0xFFFBEFC8));
    for (final (x, y) in const <(double, double)>[(-0.28, -14), (0.12, -11), (0.46, -15), (0.74, -9), (-0.84, -3), (0.32, -5)]) {
      s.kreis(Offset(m + breit * x, mitte + y), 0.34, const Color(0xFFFBEFC8));
    }
    // Dahinter die Stadt, aus Pappe geschnitten und angeleimt.
    final fuss = unten - 6;
    Path haeuser(List<(double, double)> p) => Path()..addPolygon([for (final (x, y) in p) Offset(m + breit * x, fuss - y)], true);
    s.koerper(haeuser(const [(-1.02, 0), (-1.02, 15), (-0.82, 15), (-0.82, 20), (-0.7, 25), (-0.58, 20), (-0.58, 12), (-0.3, 12), (-0.3, 0)]), const Color(0xFF6A4A5C), h: 0.2, glanz: 0.1);
    s.koerper(haeuser(const [(1.02, 0), (1.02, 18), (0.76, 18), (0.76, 13), (0.54, 13), (0.54, 17), (0.44, 21), (0.34, 17), (0.34, 0)]), const Color(0xFF7A5464), h: 0.2, glanz: 0.1);
    for (final (x, y) in const <(double, double)>[(-0.92, 9), (-0.7, 15), (-0.45, 7), (0.9, 12), (0.65, 7), (0.44, 11)]) {
      c.drawRect(Rect.fromCenter(center: Offset(m + breit * x, fuss - y), width: 1.7, height: 2.5), Paint()..color = const Color(0xFFF3C766));
    }
    final bretter = Rect.fromLTRB(l, fuss, r, unten);
    c.drawRect(bretter, Paint()..shader = _senkrecht(bretter, const [Color(0xFF6A4226), Color(0xFFA87448)]));
    for (var i = -9; i <= 9; i++) {
      s.strich(Offset(m + i * breit / 9 * 0.94, fuss), Offset(m + i * breit / 9 * 1.06, unten), const Color(0x77402410), 0.2);
    }
    // Gerafft hängt der Stoff von oben, umso tiefer, je höher das Bild ist.
    final n = (breit / 9).ceil() * 2, w = (r - l) / n;
    for (var y = stoff; ; y -= 9) {
      for (var i = 0; i < n; i++) {
        final x = l + i * w;
        s.koerper(Path()..moveTo(x, y - 12)..lineTo(x + w, y - 12)..lineTo(x + w, y - 1)..quadraticBezierTo(x + w / 2, y + 6, x, y - 1)..close(), ton(f, 0.02), h: 0.6, glanz: 0.22, tief: 0.4);
        s.linie(Path()..moveTo(x, y - 1.6)..quadraticBezierTo(x + w / 2, y + 5.4, x + w, y - 1.6), const Color(0xFFD8AE4E), 0.6);
      }
      if (y - 12 < oben) break;
    }
    c.restore();
    s.linie(_eck(offen), const Color(0xFFD8AE4E), 1.2);
    s.linie(_eck(offen.inflate(1.6)), ton(f, -0.5), 0.5);
    // Muschel oben in der Mitte, Ranken links und rechts.
    for (var i = -3; i <= 3; i++) {
      final a = i * 0.42;
      Offset q(double w, double r) => Offset(m + math.sin(w) * r, oben + 0.6 - math.cos(w) * r);
      s.metall(Path()..moveTo(m, oben + 0.6)..quadraticBezierTo(q(a - 0.24, 5.6).dx, q(a - 0.24, 5.6).dy, q(a, 6.4).dx, q(a, 6.4).dy)..quadraticBezierTo(q(a + 0.24, 5.6).dx, q(a + 0.24, 5.6).dy, m, oben + 0.6)..close(), ton(const Color(0xFFD8AE4E), i.isEven ? 0.1 : -0.08), h: 0.2);
    }
    for (final x in const [-1.0, 1.0]) {
      final ende = math.min(breit, 38);
      s.linie(Path()..moveTo(m + x * 8, oben - 2.4)..cubicTo(m + x * ende * 0.5, oben - 5.4, m + x * ende * 0.66, oben - 0.4, m + x * ende * 0.92, oben - 3)..quadraticBezierTo(m + x * ende, oben - 3.4, m + x * ende * 0.98, oben - 1.6), const Color(0xFFD8AE4E), 0.7);
    }
    // Unten der Kasten mit einer Zierleiste.
    for (var x = m - breit + 4; x < r - 2; x += 8) {
      final o = Offset(x + 2, (unten + h) / 2);
      s.koerper(Path()..addPolygon([o + const Offset(-2.6, 0), o + const Offset(0, -1.7), o + const Offset(2.6, 0), o + const Offset(0, 1.7)], true), const Color(0xFFD8AE4E), h: 0.2, glanz: 0.3);
    }
  }
}
