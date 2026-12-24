part of 'fundstuecke.dart';

const _filz = Color(0xFFB8383A), _ton = Color(0xFFB4683C), _stroh = Color(0xFFD9B862), _haut = Color(0xFFE8B48E);

/// Dinge aus Fernsehstudio, Kleingarten und Ausgrabung.
final Map<String, Fundstueck> _schauplatz = {
  // Fensterriegel, dick vereist, mit Zapfen.
  'eisriegel': Fundstueck(9, 9, (s) {
    s.hauch(Offset.zero, 5.4, const Color(0xCCEAF5FF));
    s.metall(eckPfad(const Offset(-1.4, 0), 2, 7, 0.6), s.wahl(_messing), h: 0.3);
    s.metall(eckPfad(const Offset(0.8, -0.2), 6.4, 1.4, 0.6), ton(s.wahl(_messing), 0.1), h: 0.5);
    final eis = Path()..moveTo(-3.4, -1.6);
    for (final (x, y) in const [(-2.0, -2.6), (0.4, -1.9), (2.6, -2.2), (4.2, -1.0), (4.0, 0.7), (3.4, 3.4), (2.9, 0.9), (2.0, 2.2), (1.5, 0.9), (0.7, 4.3), (0.1, 1.0), (-0.9, 2.6), (-1.5, 1.1), (-2.5, 3.6), (-3.0, 1.0), (-3.9, 0.2)]) {
      eis.lineTo(x, y);
    }
    eis.close();
    s.glas(eis, const Color(0xFFCBE6F7), h: 0.4, dichte: 0.42);
    for (var i = 0; i < 16; i++) {
      final o = Offset(s.z.zwischen(-3.4, 3.8), s.z.zwischen(-2.2, 1.2)), r = s.z.zwischen(0.3, 0.8);
      for (final w in const [0.0, 1.05, 2.1]) {
        s.strich(o - Offset(math.cos(w), math.sin(w)) * r, o + Offset(math.cos(w), math.sin(w)) * r, const Color(0xAAFFFFFF), 0.1);
      }
    }
  }),
  // Sprung im Glas: ein paar lange, gezackte Risse, in der Mitte fehlt ein Splitter.
  'sprung': Fundstueck(17, 15, spur: true, (s) {
    void riss(Offset von, double w, double lang, double breite) {
      final p = Path()..moveTo(von.dx, von.dy);
      var o = von, winkel = w;
      for (var l = 0.0; l < lang;) {
        final d = s.z.zwischen(0.9, 2.2);
        winkel = w + s.z.zwischen(-0.34, 0.34);
        o += Offset(math.cos(winkel), math.sin(winkel)) * d;
        p.lineTo(o.dx, o.dy);
        l += d;
        if (breite > 0.12 && s.z.naechste() < 0.3) riss(o, winkel + (s.z.naechste() < 0.5 ? 0.7 : -0.7), lang * 0.35, 0.09);
      }
      s.linie(p.shift(const Offset(0.14, 0.16)), const Color(0xAA06101E), breite * 1.3);
      s.linie(p, const Color(0xE6F2FAFF), breite);
    }

    for (final (w, l) in const [(0.2, 8.0), (1.25, 5.2), (2.3, 6.4), (3.5, 7.6), (4.3, 4.6), (5.4, 6.6)]) {
      riss(Offset(math.cos(w), math.sin(w)) * 0.7, w, l, 0.2);
    }
    final loch = vieleck(const [Offset(-1, -0.5), Offset(0.1, -1.1), Offset(1.1, -0.1), Offset(0.5, 0.9), Offset(-0.6, 0.8)]);
    s.c.drawPath(loch, Paint()..color = const Color(0xE60A1424));
    s.linie(loch, const Color(0xF2FFFFFF), 0.18);
  }),
  // Staub auf einem Brett, von vorn gesehen, mit einer sauberen Stelle darin.
  'staubstreifen': Fundstueck(18, 2.4, spur: true, (s) {
    const staub = Color(0xFFCFC4B2);
    for (final (x, w) in const [(-6.8, 4.4), (6.8, 4.4)]) {
      final p = Path()..addOval(Rect.fromCenter(center: Offset(x, 0), width: w, height: 2));
      s.c.drawPath(p, Paint()..color = staub.withValues(alpha: 0.55)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.35));
      s.koernung(p, 130, const Color(0xCCFFF8EA), const Color(0x885A4C3A), r: 0.1);
    }
    s.linie(Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 9, height: 1.7)), staub.withValues(alpha: 0.8), 0.22);
  }),
  // Gefaltete Tücher im Stapel, von vorn.
  'waesche': Fundstueck(24, 14, (s) {
    final f = s.wahl(const Color(0xFFF2EDE2));
    for (var i = 0; i < 4; i++) {
      final y = 3.6 - i * 3.45, w = 11.2 + s.z.zwischen(-0.5, 0.5), x = s.z.zwischen(-0.4, 0.4), t = ton(f, s.z.zwischen(-0.1, 0.05));
      final p = Path()
        ..moveTo(x - w + 1.4, y)
        ..quadraticBezierTo(x, y - 0.5, x + w - 0.8, y + 0.1)
        ..quadraticBezierTo(x + w + 0.4, y + 1.7, x + w - 0.8, y + 3.4)
        ..quadraticBezierTo(x, y + 3.7, x - w + 1.4, y + 3.4)
        ..quadraticBezierTo(x - w - 0.7, y + 1.7, x - w + 1.4, y)
        ..close();
      s.koerper(p, t, h: 0.4, tief: 0.24);
      s.c.save();
      s.c.clipPath(p);
      s.koernung(p, 260, const Color(0x26FFFFFF), const Color(0x20000000), r: 0.09);
      for (final (k, breit) in const [(1.2, 0.2), (2.2, 0.2)]) {
        s.linie(Path()..moveTo(x - w + 1, y + k)..quadraticBezierTo(x, y + k - 0.35, x + w, y + k + 0.1), ton(t, -0.32).withValues(alpha: 0.6), breit);
      }
      s.strich(Offset(x + w * 0.55, y - 0.2), Offset(x + w * 0.55, y + 3.6), ton(t, -0.3).withValues(alpha: 0.35), 0.5);
      s.c.restore();
    }
  }, deckt: true),
  // Teetasse auf der Untertasse, von vorn.
  'teetasse': Fundstueck(9, 6.4, (s) {
    final f = s.wahl(_weiss);
    s.koerper(Path()..addOval(Rect.fromCenter(center: const Offset(0, 2.6), width: 9, height: 1.1)), ton(f, -0.06), h: 0.3);
    s.linie(Path()..moveTo(2.6, -1.8)..cubicTo(5.4, -2.2, 5, 1.2, 2.1, 1), ton(f, -0.2), 0.62);
    final p = Path()
      ..moveTo(-3, -2.6)
      ..cubicTo(-3, 0.4, -2, 2.2, -1.2, 2.5)
      ..lineTo(1.2, 2.5)
      ..cubicTo(2, 2.2, 3, 0.4, 3, -2.6)
      ..close();
    s.koerper(p, f, h: 0.4);
    s.koerper(Path()..addOval(Rect.fromCenter(center: const Offset(0, -2.6), width: 6, height: 0.9)), ton(f, -0.35), h: 0, kante: 0.2);
    s.linie(Path()..moveTo(-2.86, -1.5)..quadraticBezierTo(0, -0.9, 2.86, -1.5), _blau, 0.24);
  }),
  // Silberkasten von vorn: Deckel, Schloss, zwei Griffe.
  'silberkasten': Fundstueck(24, 13, (s) {
    final f = s.wahl(const Color(0xFF6B4023));
    s.koerper(eckPfad(const Offset(0, 1.6), 23, 9.4, 0.7), f, h: 0.8);
    s.koerper(eckPfad(const Offset(0, -4), 24, 4.2, 0.9), ton(f, 0.1), h: 0.5);
    for (final y in const [0.2, 2.2, 4.4]) {
      s.linie(Path()..moveTo(-11, y)..quadraticBezierTo(0, y + s.z.zwischen(-0.5, 0.5), 11, y), ton(f, -0.45).withValues(alpha: 0.4), 0.14);
    }
    s.linie(eckPfad(const Offset(0, 1.8), 20.6, 7, 0.5), const Color(0xAAC9A24C), 0.2);
    s.metall(eckPfad(const Offset(0, -1.6), 2.6, 3, 0.5), _messing, h: 0.3);
    s.kreis(const Offset(0, -1.7), 0.42, const Color(0xFF1C120A));
    s.strich(const Offset(0, -1.6), const Offset(0, -0.8), const Color(0xFF1C120A), 0.3);
    for (final x in const [-8.4, 8.4]) {
      s.strang(Path()..moveTo(x - 1.4, 1)..quadraticBezierTo(x, 3.6, x + 1.4, 1), _messing, 0.5);
    }
  }, deckt: true),
  'mantel': Fundstueck(24, 36, _mantel, deckt: true),
  'pelzmantel': Fundstueck(26, 36, _pelzmantel, deckt: true),
  // Fernsehstudio
  'filmdose': Fundstueck(14, 14, (s) {
    final f = s.wahl(const Color(0xFFA9AEB2));
    s.metall(kreisPfad(Offset.zero, 6.8), f, h: 0.9);
    s.linie(kreisPfad(Offset.zero, 6), ton(f, -0.35), 0.16);
    s.linie(kreisPfad(const Offset(-0.12, -0.12), 5.8), ton(f, 0.5), 0.12);
    s.linie(kreisPfad(Offset.zero, 2.2), ton(f, -0.25), 0.14);
    s.papier(gedreht(s.blatt(8.4, 3.2), -0.05, const Offset(0, 2.6)), _papierton, h: 0.1, fasern: 16);
    s.schrift(const Rect.fromLTRB(-3.4, 1.4, 3.4, 3.8), 2, _tinte);
  }, deckt: true),
  'filmkamera': Fundstueck(17, 12, (s) {
    final f = s.wahl(const Color(0xFF3B3F42));
    s.koerper(eckPfad(const Offset(1.4, 0.6), 11, 8.6, 1), f, h: 1.1, glanz: 0.28);
    s.koerper(eckPfad(const Offset(1.4, 0.6), 9.6, 7.2, 0.7), ton(f, 0.08), h: 0, kante: 0.1);
    s.metall(eckPfad(const Offset(-5.4, 0.4), 3.4, 4.6, 0.4), _stahl, h: 0.5);
    s.koerper(eckPfad(const Offset(-7.4, 0.4), 1.4, 5.6, 0.4), const Color(0xFF1B1C20), h: 0.4);
    s.strich(const Offset(-8, -1.2), const Offset(-8, 1.6), const Color(0x99A9D0E8), 0.3);
    s.koerper(eckPfad(const Offset(3.2, -4.7), 6, 1.7, 0.5), ton(f, -0.2), h: 0.4);
    s.metall(kreisPfad(const Offset(2.8, 0.8), 2), _messing, h: 0.3);
    s.strang(Path()..moveTo(2.8, 0.8)..lineTo(5.4, 2.6), _stahl, 0.5);
    s.kreis(const Offset(5.6, 2.8), 0.7, _rot);
    for (var i = 0; i < 4; i++) {
      s.kreis(Offset(-1.6, -1.6 + i * 1.2), 0.22, ton(f, 0.5));
    }
  }),
  'brautstrauss': Fundstueck(17, 11, (s) {
    for (var i = 0; i < 9; i++) {
      final y = (i - 4) * 0.62;
      s.strang(Path()..moveTo(7.4, y * 0.8)..quadraticBezierTo(2.6, y * 0.2, -2, y * 1.6), const Color(0xFF7F7A4C), 0.26, h: 0.2);
    }
    for (final (x, y) in const [(-3.2, -3.6), (-3.4, 3.7), (-6.4, -1.8), (-6.2, 2.3), (-1.2, -2.5), (-1.3, 2.4)]) {
      s.koerper(gedreht(Path()..moveTo(-1.5, 0)..quadraticBezierTo(0, -0.9, 1.7, 0)..quadraticBezierTo(0, 0.9, -1.5, 0), math.atan2(y, x), Offset(x, y) * 1.12), const Color(0xFF7C7A4A), h: 0.2, kante: 0.06);
    }
    // Getrocknete Rosen: außen lose Blätter, innen eingerollt.
    const koepfe = [(-5.9, -3.0), (-6.0, 3.1), (-7.0, 0.1), (-2.6, -3.7), (-2.5, 3.6), (-4.4, -1.5), (-4.3, 1.6), (-1.6, -0.9), (-1.5, 1.2)];
    for (final (i, (x, y)) in koepfe.indexed) {
      final o = Offset(x, y), f = [const Color(0xFFD8BC94), const Color(0xFFC48E80), const Color(0xFFB98A62)][i % 3];
      for (final (k, r) in const [1.85, 1.35, 0.9].indexed) {
        for (var b = 0; b < 5; b++) {
          final w = b * math.pi * 2 / 5 + k * 0.6 + i;
          s.koerper(s.klecks(o + Offset(math.cos(w), math.sin(w)) * r * 0.44, r * 0.62, r * 0.56, ecken: 9, unruhe: 0.12), ton(f, 0.14 - k * 0.1), h: k == 0 ? 0.25 : 0.1, kante: 0.07);
        }
      }
      s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: 0.42), i * 1.0, 4.6), ton(f, -0.55), 0.13);
      s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: 0.18), i * 1.0 + 2, 4), ton(f, -0.6), 0.11);
    }
    s.koerper(eckPfad(const Offset(3, 0), 1.8, 3, 0.4), s.wahl(const Color(0xFFE6DCE4)), h: 0.3);
    s.linie(Path()..moveTo(3, 1.2)..cubicTo(3.8, 3.4, 2.4, 3.8, 3.6, 5), s.wahl(const Color(0xFFE6DCE4)), 0.7);
    s.linie(Path()..moveTo(3.2, 1.2)..cubicTo(5, 2.4, 5, 3.6, 6.2, 4), s.wahl(const Color(0xFFD8CAD4)), 0.6);
  }),
  'stiftstummel': Fundstueck(9.6, 2.6, (s) {
    final f = s.wahl(const Color(0xFFB4292C));
    s.koerper(vieleck(const [Offset(-3, -0.75), Offset(4.4, -0.75), Offset(4.6, 0.75), Offset(-3, 0.75)]), f, h: 0.45, glanz: 0.35);
    s.strich(const Offset(-3, -0.2), const Offset(4.4, -0.2), ton(f, 0.4), 0.14);
    // Abgebrochen: helles, splittriges Holz und ein Rest Mine.
    s.koerper(vieleck(const [Offset(-3, -0.75), Offset(-3.9, -0.5), Offset(-3.5, -0.2), Offset(-4.6, 0), Offset(-3.6, 0.3), Offset(-3.9, 0.6), Offset(-3, 0.75)]), const Color(0xFFDDB98A), h: 0.2);
    s.strich(const Offset(-4.1, 0), const Offset(-3.2, 0.02), f, 0.34);
    // Angekaut.
    for (var i = 0; i < 9; i++) {
      s.kreis(Offset(s.z.zwischen(2, 4.4), s.z.zwischen(-0.55, 0.55)), s.z.zwischen(0.12, 0.24), i.isEven ? const Color(0xFFD9B383) : ton(f, -0.45));
    }
  }),
  'perueckennadel': Fundstueck(9, 3.4, (s) {
    final f = s.wahl(_stahl);
    s.strang(
      Path()
        ..moveTo(4.2, -1.1)
        ..cubicTo(1, -1.5, -1, -0.3, -3, -0.8)
        ..arcToPoint(const Offset(-3, 0.8), radius: const Radius.circular(0.8), clockwise: false)
        ..cubicTo(-1, 1.2, 0.6, 0, 2, 0.9)
        ..quadraticBezierTo(3, 1.5, 4, 0.7),
      f,
      0.34,
    );
    s.kreis(const Offset(4.2, -1.1), 0.3, ton(f, 0.3));
  }),
  'klebeband': Fundstueck(13, 4, (s) {
    final f = s.wahl(const Color(0xFFF1ECDD)), p = Path()..moveTo(-6, -1.5);
    for (var i = 0; i < 6; i++) {
      p.lineTo(-6 + (i.isEven ? 0.4 : 0), -1.5 + (i + 1) * 0.5);
    }
    p.lineTo(6, 1.5);
    for (var i = 0; i < 6; i++) {
      p.lineTo(6 + (i.isEven ? -0.4 : 0), 1.5 - (i + 1) * 0.5);
    }
    s.papier(p..close(), f, h: 0.18, fasern: 26);
    for (var i = 0; i < 9; i++) {
      s.strich(Offset(-4.8 + i * 1.2, 1.4), Offset(-4.8 + i * 1.2, i % 3 == 0 ? 0.3 : 0.8), _druck, 0.14);
    }
    s.schrift(const Rect.fromLTRB(-4.8, -1.2, 4.6, 0.1), 1, _tinte, breite: 0.2);
  }),
  'fliege': Fundstueck(4.4, 4.2, (s) {
    const f = Color(0xFF2A2A30);
    for (final x in const [-1.0, 1.0]) {
      for (final y in const [-0.7, 0.1, 0.9]) {
        s.linie(Path()..moveTo(x * 0.5, y)..lineTo(x * 1.5, y - 0.5)..lineTo(x * 1.9, y + 0.2), f, 0.13);
      }
      s.glas(gedreht(ovalPfad(Offset.zero, 1.1, 2.4), x * -0.5, Offset(x * 0.9, 0.7)), const Color(0xFFC9D2DC), h: 0.1, dichte: 0.35);
    }
    s.koerper(ovalPfad(const Offset(0, 0.5), 1.3, 2.3), f, h: 0.3, glanz: 0.35);
    s.koerper(kreisPfad(const Offset(0, -1), 0.62), f, h: 0.2);
    s.kreis(const Offset(-0.32, -1.2), 0.24, const Color(0xFF8A3A34));
    s.kreis(const Offset(0.32, -1.2), 0.24, const Color(0xFF8A3A34));
  }),
  'pailletten': Fundstueck(5, 4, (s) {
    final f = s.wahl(_silber);
    for (final (o, r) in const [(Offset(-1.2, -0.6), 1.05), (Offset(1.2, 0.8), 0.95)]) {
      s.metall(kreisPfad(o, r), f, h: 0.2);
      s.kreis(o, 0.16, const Color(0xFF2A2622));
      s.strich(o + const Offset(-0.6, -0.5), o + const Offset(-0.2, -0.75), const Color(0xFFFFFFFF), 0.18);
    }
  }),
  'theaterdolch': Fundstueck(20, 6, (s) {
    s.metall(vieleck(const [Offset(-2, -1.1), Offset(8.2, -0.7), Offset(9.6, 0), Offset(8.2, 0.7), Offset(-2, 1.1)]), _silber, h: 0.5);
    s.strich(const Offset(-1.6, 0), const Offset(8.4, 0), ton(_silber, -0.4), 0.16);
    s.metall(eckPfad(const Offset(-2.6, 0), 1.2, 5.4, 0.5), s.wahl(_gold), h: 0.5);
    s.koerper(eckPfad(const Offset(-5.7, 0), 5, 1.7, 0.7), const Color(0xFF5B1F2B), h: 0.4);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-7.7 + i, -0.75), Offset(-7.2 + i, 0.75), _gold, 0.16);
    }
    s.metall(kreisPfad(const Offset(-8.7, 0), 1.1), s.wahl(_gold));
    s.kreis(const Offset(-8.7, 0), 0.55, const Color(0xFF2F6D5A));
    s.kreis(const Offset(-8.9, -0.2), 0.16, const Color(0xCCFFFFFF));
  }),
  // Perücke von vorn: gescheiteltes Haar, an den Seiten Locken.
  'peruecke': Fundstueck(19, 18, (s) {
    final f = s.wahl(const Color(0xFFE2BE6A));
    void straehnen(Path p, Offset von, Offset bis, int n, double bauch) {
      s.c.save();
      s.c.clipPath(p);
      for (var i = 0; i < n; i++) {
        final t = i / (n - 1), u = Offset.lerp(von, bis, t)!;
        final o = Offset(s.z.zwischen(-0.6, 0.6) - 0.8, -8), m = Offset((o.dx + u.dx) / 2 + bauch * (1 - t), (o.dy + u.dy) / 2 - 2.4);
        s.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(m.dx, m.dy, u.dx, u.dy), ton(f, i % 3 == 0 ? 0.36 : (i.isEven ? -0.36 : -0.16)).withValues(alpha: 0.8), i % 3 == 0 ? 0.16 : 0.24);
      }
      s.c.restore();
    }

    // Das Haar am Hinterkopf, im Schatten.
    final hinten = Path()
      ..moveTo(-7.6, -3)
      ..cubicTo(-7.4, 3, -7, 6, -5.6, 8)
      ..quadraticBezierTo(0, 9.6, 5.6, 8)
      ..cubicTo(7, 6, 7.4, 3, 7.6, -3)
      ..quadraticBezierTo(0, -9, -7.6, -3)
      ..close();
    s.koerper(hinten, ton(f, -0.5), h: 0.9, tief: 0.4, kante: 0.1);
    s.c.save();
    s.c.clipPath(hinten);
    for (var i = 0; i < 19; i++) {
      final x = -7.0 + i * 14 / 18;
      s.linie(Path()..moveTo(x * 0.8, -6)..quadraticBezierTo(x * 1.06 + s.z.zwischen(-0.4, 0.4), 2, x * 0.9, 9.4), ton(f, i.isEven ? -0.66 : -0.34).withValues(alpha: 0.8), 0.26);
    }
    s.c.restore();
    // Locken an den Seiten, von hinten nach vorn.
    for (final r in const [-1.0, 1.0]) {
      for (final (x, y, q) in const [(6.9, 7.2, 1.7), (5.6, 5.2, 1.6), (7.9, 4.4, 1.9), (6.6, 1.6, 1.9), (7.9, -0.6, 1.7)]) {
        final o = Offset(x * r, y);
        s.koerper(ovalPfad(o, q * 2, q * 1.84), ton(f, s.z.zwischen(-0.12, 0.08)), h: 0.5, tief: 0.4, kante: 0);
        for (final k in const [0.78, 0.5, 0.24]) {
          s.linie(Path()..addArc(Rect.fromCenter(center: o, width: q * 2 * k, height: q * 1.8 * k), r > 0 ? 0.6 : 2.4, 4.4 * r), ton(f, k == 0.5 ? 0.3 : -0.4), 0.22);
        }
      }
    }
    // Haar vom Scheitel nach beiden Seiten.
    final links = Path()
      ..moveTo(-0.8, -8.4)
      ..cubicTo(-5.6, -8.8, -8.9, -5, -8.6, 0.6)
      ..cubicTo(-7.4, 1.6, -5.8, 1.2, -5, 0.2)
      ..cubicTo(-4.6, -2.6, -3, -4.6, -0.8, -5.4)
      ..close();
    final rechts = Path()
      ..moveTo(-1.2, -8.4)
      ..cubicTo(5, -9.4, 9, -5.4, 8.6, 0.6)
      ..cubicTo(7.4, 1.6, 5.8, 1.2, 5.2, 0.2)
      ..cubicTo(4.6, -2.2, 2.4, -4, -1.2, -4.8)
      ..close();
    s.koerper(rechts, ton(f, -0.04), h: 0.5, glanz: 0.24, tief: 0.36);
    straehnen(rechts, const Offset(8.8, 1.4), const Offset(-0.4, -4.4), 17, 5);
    s.koerper(links, ton(f, 0.04), h: 0.5, glanz: 0.28, tief: 0.3);
    straehnen(links, const Offset(-8.8, 1.4), const Offset(-1, -5), 14, -5);
    s.strich(const Offset(-1, -8.3), const Offset(-1, -5.4), ton(f, -0.55), 0.24);
  }, deckt: true),
  'holzkopf': Fundstueck(12, 15, (s) {
    final f = s.wahl(const Color(0xFFD8AE76));
    s.koerper(eckPfad(const Offset(0, 6), 5, 3.4, 0.8), ton(f, -0.15), h: 0.8);
    s.koerper(
      Path()..moveTo(0, -7)..cubicTo(5, -7, 5.8, -2.8, 5, 0.6)..cubicTo(4.4, 3.8, 2.6, 5.6, 0, 5.6)..cubicTo(-2.6, 5.6, -4.4, 3.8, -5, 0.6)..cubicTo(-5.8, -2.8, -5, -7, 0, -7),
      f,
      h: 1,
      glanz: 0.3,
      tief: 0.35,
    );
    for (var i = -2; i <= 2; i++) {
      s.linie(Path()..moveTo(i * 1.6, -6)..quadraticBezierTo(i * 2.4, -1, i * 1.2, 4.6), const Color(0x33502A10), 0.12);
    }
    // Beleidigter Blick.
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(x * 3.2, -1.9)..lineTo(x * 1.1, -1.2), ton(f, -0.6), 0.34);
      s.linie(Path()..moveTo(x * 2.9, -0.4)..lineTo(x * 1.3, -0.4), ton(f, -0.6), 0.26);
    }
    s.linie(Path()..moveTo(-0.3, -0.6)..lineTo(-0.7, 1.4)..lineTo(0.3, 1.5), ton(f, -0.4), 0.2);
    s.linie(Path()..moveTo(-1.5, 3.7)..quadraticBezierTo(0, 2.8, 1.5, 3.7), ton(f, -0.55), 0.3);
  }),
  'anhaenger': Fundstueck(11, 6, (s) {
    final f = s.wahl(const Color(0xFFE3CFA0));
    s.strang(Path()..moveTo(-3.6, 0)..cubicTo(-6, -1.6, -6.4, 1.8, -5, 2.6), const Color(0xFFCDBB94), 0.24);
    s.papier(vieleck(const [Offset(-3, -2.4), Offset(5, -2.4), Offset(5, 2.4), Offset(-3, 2.4), Offset(-4.4, 1.1), Offset(-4.4, -1.1)]), f, h: 0.25, fasern: 20);
    s.kreis(const Offset(-3.3, 0), 0.62, const Color(0xFF9A6A38));
    s.kreis(const Offset(-3.3, 0), 0.32, const Color(0xFF2A1D12));
    s.schrift(const Rect.fromLTRB(-2, -1.8, 4.2, 0.4), 2, _tinte);
    s.linie(kreisPfad(const Offset(3, 1), 1), const Color(0xAA7A3A55), 0.2);
  }),
  'kruemel': Fundstueck(7, 6, (s) {
    final f = s.wahl(const Color(0xFFC79A5C));
    for (var i = 0; i < 15; i++) {
      s.koerper(s.klecks(Offset(s.z.zwischen(-2.8, 2.8), s.z.zwischen(-2.2, 2.2)), s.z.zwischen(0.2, 0.62), s.z.zwischen(0.2, 0.55), ecken: 7, unruhe: 0.3), ton(f, s.z.zwischen(-0.2, 0.2)), h: 0.15, kante: 0.05);
    }
  }),
  // Wege als Pfeile um einen Grundriss, ohne lesbare Schrift.
  'plan': Fundstueck(15, 12, (s) {
    s.papier(s.blatt(14.4, 11.2), s.wahl(const Color(0xFFE6E2D0)), h: 0.25, fasern: 50);
    s.linie(eckPfad(const Offset(-0.2, -0.3), 11.4, 8, 0.1), _tinte, 0.2);
    s.linie(Path()..moveTo(-2, -4.3)..lineTo(-2, -1.4)..moveTo(-2, 0.6)..lineTo(-2, 3.7)..moveTo(2.4, -4.3)..lineTo(2.4, 0.4)..lineTo(5.4, 0.4), _tinte, 0.18);
    for (final (a, m, e) in const [(Offset(-5, 2.6), Offset(-4.6, -2.6), Offset(-0.6, -0.4)), (Offset(4.4, 2.8), Offset(1, 3.4), Offset(0.2, 1)), (Offset(4.4, -3), Offset(0.4, -4), Offset(0, -1.8))]) {
      s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, e.dx, e.dy), _rot, 0.26);
      final r = e - m, l = r / r.distance, q = Offset(-l.dy, l.dx);
      s.linie(Path()..moveTo((e - l * 0.9 + q * 0.6).dx, (e - l * 0.9 + q * 0.6).dy)..lineTo(e.dx, e.dy)..lineTo((e - l * 0.9 - q * 0.6).dx, (e - l * 0.9 - q * 0.6).dy), _rot, 0.26);
      s.koerper(eckPfad(a, 1.2, 0.9, 0.2), _druck, h: 0, kante: 0.05);
    }
    s.strich(const Offset(-3.6, -5.6), const Offset(-3.6, 5.6), const Color(0x22000000), 0.2);
    s.strich(const Offset(3.6, -5.6), const Offset(3.6, 5.6), const Color(0x22000000), 0.2);
  }),
  'eisflaeche': Fundstueck(17, 11, (s) {
    final p = s.klecks(Offset.zero, 8, 5, ecken: 13, unruhe: 0.16);
    s.c.drawPath(p, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xCCF2FBFF), Color(0x887FA9C4), Color(0xBBD6EEFA)], stops: [0, 0.5, 1]).createShader(p.getBounds()));
    s.c.save();
    s.c.clipPath(p);
    for (final (x, b) in const [(-4.0, 1.3), (-1.4, 0.5), (3.4, 1.8)]) {
      s.strich(Offset(x - 2.4, 5), Offset(x + 2.4, -5), const Color(0x77FFFFFF), b);
    }
    s.c.restore();
    s.linie(p, const Color(0x99FFFFFF), 0.18);
  }, spur: true, eben: true),
  // Kleingarten
  'socken': Fundstueck(14, 11, (s) {
    final f = s.wahl(const Color(0xFF55708A));
    s.koerper(eckPfad(const Offset(-0.6, 0), 10.5, 8, 3.6), f, h: 1.1, glanz: 0.2, tief: 0.3);
    s.koerper(eckPfad(const Offset(4.2, 0.2), 4.4, 6.6, 2), ton(f, -0.12), h: 0.4);
    s.linie(Path()..addArc(const Rect.fromLTRB(2.8, -2, 5.8, 2.4), 0.4, 5.2), ton(f, -0.45), 0.3);
    for (final x in const [-3.6, -2.2]) {
      s.linie(Path()..moveTo(x, -3.8)..quadraticBezierTo(x - 0.8, 0, x, 3.8), const Color(0xFFE9E0CC), 0.6);
    }
    for (var i = 0; i < 16; i++) {
      final x = -5 + i * 0.5;
      if ((x + 2.9).abs() > 1.4) s.linie(Path()..moveTo(x, -3.4)..quadraticBezierTo(x - 0.6, 0, x, 3.4), const Color(0x22000000), 0.12);
    }
  }, deckt: true),
  'drahtbaum': Fundstueck(12, 16, (s) {
    final f = s.wahl(const Color(0xFF7F8C84));
    s.strang(Path()..moveTo(0, -6.6)..lineTo(0, 7), f, 0.5);
    for (var i = 0; i < 6; i++) {
      final y = -4.6 + i * 1.9, b = 1.2 + i * 0.85;
      s.strang(Path()..moveTo(-b, y + 1.1)..quadraticBezierTo(0, y - 0.8, b, y + 1.1), f, 0.3, h: 0.25);
      for (final x in [-b, b]) {
        s.kreis(Offset(x, y + 1.1), 0.36, i.isEven ? _rot : _gold);
      }
    }
    s.metall(vieleck([for (var i = 0; i < 10; i++) const Offset(0, -7) + Offset(math.sin(i * math.pi / 5), -math.cos(i * math.pi / 5)) * (i.isEven ? 1.3 : 0.55)]), _gold, h: 0.2);
    s.linie(ovalPfad(const Offset(0, 7), 3.6, 1.2), f, 0.3);
  }),
  'preisschild': Fundstueck(9, 9, (s) {
    final f = s.wahl(const Color(0xFFF0B52E));
    s.papier(vieleck([for (var i = 0; i < 28; i++) Offset(math.cos(i * math.pi / 14), math.sin(i * math.pi / 14)) * (i.isEven ? 4.2 : 3.6)]), f, h: 0.2, fasern: 14);
    s.linie(kreisPfad(Offset.zero, 3), _rot, 0.2);
    s.strich(const Offset(-1.5, 1.5), const Offset(1.5, -1.5), _rot, 0.42);
    s.linie(kreisPfad(const Offset(-1.2, -0.9), 0.62), _rot, 0.36);
    s.linie(kreisPfad(const Offset(1.2, 0.9), 0.62), _rot, 0.36);
  }),
  'einmachglas': Fundstueck(9.6, 14, (s) {
    final f = s.wahl(const Color(0xFFC4632E));
    s.koerper(eckPfad(const Offset(0, 1), 8.2, 11, 1.6), ton(f, -0.05), h: 1.1, glanz: 0.1);
    for (var i = 0; i < 9; i++) {
      s.koerper(s.klecks(Offset(s.z.zwischen(-3, 3), s.z.zwischen(-2.6, 5.2)), 1.3, 1.1, ecken: 9), ton(f, s.z.zwischen(-0.2, 0.25)), h: 0.1, kante: 0.06);
    }
    s.glas(eckPfad(const Offset(0, 1), 8.8, 11.6, 1.8), const Color(0xFFDDE8E4), h: 0, dichte: 0.12);
    s.strich(const Offset(-3.4, -2.6), const Offset(-3.4, 4.6), const Color(0xAAFFFFFF), 0.4);
    s.metall(eckPfad(const Offset(0, -5.4), 7.6, 2.4, 0.6), const Color(0xFFC9A24A), h: 0.4);
    s.papier(gedreht(s.blatt(6, 3.6), 0.04, const Offset(0.2, 2)), const Color(0xFFF3EAD2), h: 0.08, fasern: 10);
    s.schrift(const Rect.fromLTRB(-2.4, 0.7, 2.7, 3.2), 2, _tinte);
  }, deckt: true),
  'gartenzwerg': Fundstueck(11, 19, (s) {
    final m = s.wahl(_filz);
    // Stiefel, Hose, Jacke.
    for (final x in const [-1.9, 1.9]) {
      s.koerper(eckPfad(Offset(x, 8), 3.2, 2.4, 0.9), const Color(0xFF3B2A20), h: 0.6);
      s.koerper(eckPfad(Offset(x * 0.9, 5.8), 2.8, 3.2, 0.7), const Color(0xFF4F6B8A), h: 0.4);
    }
    s.koerper(eckPfad(const Offset(0, 2), 8, 6.6, 2.4), const Color(0xFF4C7A46), h: 0.8);
    s.koerper(eckPfad(const Offset(0, 4), 8.1, 1.1, 0.3), const Color(0xFF33241A), h: 0);
    s.metall(eckPfad(const Offset(0, 4), 1.5, 1.4, 0.2), _gold, h: 0);
    for (final x in const [-1.0, 1.0]) {
      s.koerper(gedreht(eckPfad(Offset.zero, 2.4, 5.4, 1.1), x * -0.35, Offset(x * 4, 1.8)), const Color(0xFF568650), h: 0.4);
      s.koerper(kreisPfad(Offset(x * 3.4, 4.6), 1), _haut, h: 0.2);
    }
    // Gesicht, Bart, Mütze.
    s.koerper(kreisPfad(const Offset(0, -2.8), 3.2), _haut, h: 0.4);
    s.koerper(Path()..moveTo(-3.4, -2.8)..cubicTo(-3.6, 1.2, -1.6, 3.6, 0, 4)..cubicTo(1.6, 3.6, 3.6, 1.2, 3.4, -2.8)..quadraticBezierTo(0, -0.4, -3.4, -2.8), const Color(0xFFF1EEE6), h: 0.3);
    for (var i = -2; i <= 2; i++) {
      s.linie(Path()..moveTo(i * 1.1, -0.8)..quadraticBezierTo(i * 1.2, 1.4, i * 0.5, 2.9), const Color(0x44808080), 0.14);
    }
    for (final x in const [-1.2, 1.2]) {
      s.kreis(Offset(x, -3.2), 0.36, const Color(0xFF26201C));
    }
    s.koerper(kreisPfad(const Offset(0, -2.2), 0.86), const Color(0xFFE59A7C), h: 0.15);
    s.linie(Path()..moveTo(-1.1, -0.8)..quadraticBezierTo(0, 0, 1.1, -0.8), const Color(0xFF9A4A40), 0.26);
    s.koerper(Path()..moveTo(-3.7, -4)..quadraticBezierTo(-2.4, -8, 0.8, -9.4)..quadraticBezierTo(1.6, -7, 3.7, -4)..quadraticBezierTo(0, -5.2, -3.7, -4), m, h: 0.5, glanz: 0.3);
    s.linie(Path()..moveTo(-3.6, -4)..quadraticBezierTo(0, -5.2, 3.6, -4), ton(m, -0.35), 0.5);
  }),
  'wurzel': Fundstueck(18, 11, (s) {
    final f = s.wahl(const Color(0xFF8A6240));
    for (final (a, b, d) in const [(Offset(-8.4, -3.8), Offset(-4.6, -3.4), 0.7), (Offset(-8.8, 2.8), Offset(-5, 0.6), 1.0), (Offset(-4.4, 4.8), Offset(-2.6, 2.8), 0.6), (Offset(3.2, 4.6), Offset(2.4, 1.6), 0.6), (Offset(1.4, -4.8), Offset(1.6, -2), 0.5)]) {
      s.strang(Path()..moveTo(-0.6, 0)..quadraticBezierTo(b.dx, b.dy, a.dx, a.dy), f, d, glanz: false);
    }
    // Der Hauptstrang läuft nach rechts dünn aus.
    final p = Path()
      ..moveTo(-5.4, -1.6)
      ..cubicTo(-3, -3.4, -0.6, -2.2, 1.4, -2)
      ..cubicTo(3.8, -1.8, 5.4, -2.8, 8.8, -1.4)
      ..cubicTo(6.2, -1.4, 4.6, 0.6, 2.2, 0.9)
      ..cubicTo(0, 1.4, -2.2, 2.8, -4.6, 1.8)
      ..cubicTo(-6.2, 1.2, -6.2, -0.8, -5.4, -1.6);
    s.koerper(p, f, h: 0.8, tief: 0.4);
    for (final (x, l) in const [(-4.4, 1.6), (-2.8, 2.0), (-0.8, 1.6), (1.2, 1.3), (3.2, 0.9)]) {
      s.linie(Path()..moveTo(x, -l * 0.8 - 0.3)..quadraticBezierTo(x + 0.7, -0.3, x, l * 0.6 - 0.2), ton(f, -0.4), 0.16);
    }
    s.kreis(const Offset(-2, 0.4), 0.5, ton(f, -0.35));
  }),
  'spaten': Fundstueck(26, 9, (s) {
    final f = s.wahl(_stahl);
    s.koerper(eckPfad(const Offset(-3, 0), 14.6, 1.3, 0.5), const Color(0xFF9A6A3C), h: 0.7);
    s.strich(const Offset(-10, -0.25), const Offset(3.6, -0.25), const Color(0x66FFE0B0), 0.2);
    // Der Griff: ein Bügel mit einem Loch für die Hand.
    s.koerper(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(vieleck(const [Offset(-9.4, -0.75), Offset(-11.4, -2.5), Offset(-12.9, -2.5), Offset(-12.9, 2.5), Offset(-11.4, 2.5), Offset(-9.4, 0.75)]), Offset.zero)
        ..addPath(vieleck(const [Offset(-10.4, 0), Offset(-11.7, -1.35), Offset(-11.7, 1.35)]), Offset.zero),
      const Color(0xFF7A4E2A),
      h: 0.6,
    );
    s.metall(eckPfad(const Offset(5, 0), 3.4, 1.9, 0.4), f, h: 0.5);
    s.metall(Path()..moveTo(6, -3.7)..lineTo(10.6, -3.5)..quadraticBezierTo(13.4, -1.6, 13, 0)..quadraticBezierTo(13.4, 1.6, 10.6, 3.5)..lineTo(6, 3.7)..close(), f, h: 0.8);
    s.linie(Path()..moveTo(6.4, 0)..lineTo(11, 0), ton(f, -0.35), 0.26);
  }),
  'fingerhut': Fundstueck(4.4, 6, (s) {
    final f = s.wahl(const Color(0xFFC93A32));
    s.koerper(Path()..moveTo(-1.9, 2.6)..lineTo(-1.6, -1)..cubicTo(-1.4, -3.4, 1.4, -3.4, 1.6, -1)..lineTo(1.9, 2.6)..close(), f, h: 0.5, glanz: 0.35);
    for (var y = -1.8; y < 1.6; y += 0.7) {
      for (var x = -1.1; x < 1.3; x += 0.7) {
        s.kreis(Offset(x, y), 0.16, ton(f, 0.35));
      }
    }
    s.koerper(eckPfad(const Offset(0, 2.6), 4.2, 0.8, 0.4), ton(f, 0.08), h: 0.1);
  }),
  'angelfliege': Fundstueck(8, 6, (s) {
    s.strang(Path()..moveTo(-2.6, 0)..lineTo(1.6, 0)..cubicTo(3.8, 0, 3.8, 2.4, 1.8, 2.4)..lineTo(1.2, 1.7), _stahl, 0.26);
    s.linie(kreisPfad(const Offset(-2.9, 0), 0.34), _stahl, 0.2);
    s.koerper(eckPfad(const Offset(-0.4, 0), 3.4, 0.9, 0.4), s.wahl(const Color(0xFF2F8A7A)), h: 0.2);
    for (var i = 0; i < 4; i++) {
      s.strich(Offset(-1.6 + i * 0.8, -0.45), Offset(-1.4 + i * 0.8, 0.45), _gold, 0.16);
    }
    for (var i = 0; i < 18; i++) {
      final w = -2.5 + i * 0.11;
      s.linie(Path()..moveTo(-1.6, -0.2)..quadraticBezierTo(-0.6, -1.8, -1.6 + math.cos(w) * -4, -0.4 + math.sin(w) * 2.8), [const Color(0xFFE0682E), const Color(0xFFE9C44A), const Color(0xFF3E6FA8)][i % 3], 0.16);
    }
    for (var i = 0; i < 5; i++) {
      s.linie(Path()..moveTo(1.2, 0)..quadraticBezierTo(2.8, -0.8, 4, -1.4 + i * 0.4), const Color(0xFFD9463C), 0.16);
    }
  }),
  'glocke': Fundstueck(11, 14, (s) {
    final f = s.wahl(_messing);
    s.koerper(eckPfad(const Offset(0, -4.8), 1.9, 4.6, 0.8), const Color(0xFF5A3420), h: 0.6);
    s.kreis(const Offset(0, 5.6), 1, ton(f, -0.4));
    s.metall(Path()..moveTo(-1.6, -2.6)..cubicTo(-3.4, -1.6, -3.2, 2, -5, 4.4)..lineTo(5, 4.4)..cubicTo(3.2, 2, 3.4, -1.6, 1.6, -2.6)..close(), f, h: 0.9);
    s.metall(eckPfad(const Offset(0, 4.5), 10.4, 1.3, 0.6), f, h: 0.2);
    s.linie(Path()..moveTo(-3, 1.6)..quadraticBezierTo(0, 2.2, 3, 1.6), ton(f, -0.4), 0.18);
    s.linie(Path()..moveTo(-2.7, 0.6)..quadraticBezierTo(0, 1.2, 2.7, 0.6), ton(f, -0.4), 0.14);
  }),
  'pflanzschild': Fundstueck(6, 12, (s) {
    final f = s.wahl(const Color(0xFFEDE6D2));
    s.koerper(vieleck(const [Offset(-0.7, 0), Offset(0.7, 0), Offset(0.4, 5.6), Offset(0, 6.2), Offset(-0.4, 5.6)]), const Color(0xFFB98A54), h: 0.3);
    s.papier(eckPfad(const Offset(0, -2.8), 5.6, 5.6, 0.7), f, h: 0.3, fasern: 16);
    s.koerper(kreisPfad(const Offset(0, -3.4), 1.3), const Color(0xFFD2402E), h: 0.1, kante: 0.08);
    s.linie(Path()..moveTo(-0.7, -4.5)..lineTo(0, -4.1)..lineTo(0.7, -4.5), const Color(0xFF4C7A3A), 0.26);
    s.schrift(const Rect.fromLTRB(-2, -1.6, 2.2, -0.4), 1, _tinte);
  }),
  'tomate': Fundstueck(7.4, 7.4, (s) {
    final f = s.wahl(const Color(0xFFCF3B26));
    s.koerper(s.klecks(Offset.zero, 3.4, 3.2, ecken: 10, unruhe: 0.05), f, h: 0.9, glanz: 0.35, tief: 0.4);
    for (var i = 0; i < 5; i++) {
      final w = i * math.pi * 2 / 5 + 0.3;
      s.koerper(gedreht(Path()..moveTo(0, -0.4)..quadraticBezierTo(1.4, -0.7, 2.4, 0)..quadraticBezierTo(1.4, 0.7, 0, 0.4)..close(), w), const Color(0xFF4F7E38), h: 0.12, kante: 0.06);
    }
    s.kreis(const Offset(-1.3, -1.7), 0.5, const Color(0x99FFFFFF));
  }),
  'blumentopf': Fundstueck(14, 14, (s) {
    final f = s.wahl(_ton);
    s.koerper(kreisPfad(Offset.zero, 6.8), f, h: 1.3, glanz: 0.25, tief: 0.35);
    s.koerper(kreisPfad(Offset.zero, 5.6), ton(f, -0.4), h: 0, kante: 0.1);
    final erde = kreisPfad(const Offset(0.1, 0.1), 5.3);
    s.koerper(erde, const Color(0xFF3E2B1E), h: 0, kante: 0);
    s.koernung(erde, 150, const Color(0x55A07A52), const Color(0x66120A06), r: 0.13);
    s.linie(kreisPfad(const Offset(-0.1, -0.1), 6.3), ton(f, 0.35), 0.2);
  }, deckt: true),
  'rose': Fundstueck(11, 11, (s) {
    final f = s.wahl(const Color(0xFFC93A54));
    for (var i = 0; i < 4; i++) {
      final w = i * math.pi / 2 + 0.6;
      s.koerper(gedreht(Path()..moveTo(2.4, 0)..quadraticBezierTo(4.6, -1.7, 6, 0)..quadraticBezierTo(4.6, 1.7, 2.4, 0), w), const Color(0xFF4A7440), h: 0.3, kante: 0.08);
    }
    for (final (n, r, g, d) in const [(6, 2.6, 2.1, -0.18), (5, 1.7, 1.7, 0.0), (4, 0.9, 1.3, 0.14)]) {
      for (var i = 0; i < n; i++) {
        final w = i * math.pi * 2 / n + n;
        s.koerper(kreisPfad(Offset(math.cos(w), math.sin(w)) * r, g), ton(f, d), h: 0.25, kante: 0.1, tief: 0.3);
      }
    }
    s.linie(Path()..addArc(const Rect.fromLTRB(-0.8, -0.8, 0.8, 0.8), 0.6, 4.8), ton(f, -0.45), 0.26);
  }),
  'giesskanne': Fundstueck(20, 14, (s) {
    final f = s.wahl(const Color(0xFF5E8C86));
    s.strang(Path()..moveTo(-1, 2)..quadraticBezierTo(-6, 1, -8.4, -3.4), f, 1.4);
    s.metall(gedreht(ovalPfad(Offset.zero, 1.4, 4), 0.6, const Offset(-8.8, -3.8)), f, h: 0.4);
    s.metall(Path()..addRRect(RRect.fromLTRBR(-2.4, -3.6, 6, 5.6, const Radius.circular(1.4))), f, h: 1.1);
    s.linie(ovalPfad(const Offset(1.8, -3.2), 7.4, 1.8), ton(f, -0.5), 0.4);
    s.strang(Path()..moveTo(5.4, -2.6)..cubicTo(10, -3.4, 10, 4, 5.8, 4), ton(f, -0.1), 0.9);
    s.linie(Path()..moveTo(-2.2, 1.2)..lineTo(5.8, 1.2), ton(f, -0.35), 0.16);
  }),
  'pokal': Fundstueck(12, 15, (s) {
    final f = s.wahl(_gold);
    s.koerper(eckPfad(const Offset(0, 6), 7, 2.6, 0.4), const Color(0xFF3A2620), h: 0.7);
    for (final x in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(x * 3.4, -5.4)..cubicTo(x * 7, -5.6, x * 6, -0.6, x * 2.6, -0.8), f, 0.6);
    }
    s.metall(Path()..moveTo(-4, -6.6)..lineTo(4, -6.6)..cubicTo(4, -2, 2.6, 0.6, 0.7, 1.4)..lineTo(0.7, 3.4)..lineTo(2.6, 4.8)..lineTo(-2.6, 4.8)..lineTo(-0.7, 3.4)..lineTo(-0.7, 1.4)..cubicTo(-2.6, 0.6, -4, -2, -4, -6.6)..close(), f, h: 0.8);
    s.metall(ovalPfad(const Offset(0, -6.6), 8.2, 1.7), f, h: 0);
    s.c.drawPath(ovalPfad(const Offset(0, -6.6), 6.6, 1), Paint()..color = ton(f, -0.6));
  }),
  // Ausgrabung
  // Ein abgebrochenes Stück Siegellack: kantig, mit einem Rest vom Rand des Abdrucks.
  'siegellack': Fundstueck(5, 4, (s) {
    final f = s.wahl(const Color(0xFFB23A34)), stueck = vieleck(const [Offset(-2.1, 0.9), Offset(-1.7, -0.9), Offset(-0.2, -1.6), Offset(1.3, -1.1), Offset(0.9, 0.2), Offset(1.5, 1), Offset(-0.3, 1.5)]);
    s.koerper(stueck, f, h: 0.4, glanz: 0.35, kante: 0.12);
    s.c.save();
    s.c.clipPath(stueck);
    for (final (r, h) in const [(2.6, -0.3), (2.45, 0.45), (1.7, -0.3), (1.55, 0.4)]) {
      s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(-1.6, 2), radius: r), -2.4, 2.6), ton(f, h), 0.14);
    }
    s.c.restore();
    s.koerper(vieleck(const [Offset(1.6, -0.4), Offset(2.2, -0.7), Offset(2.3, 0), Offset(1.8, 0.2)]), f, h: 0.25, kante: 0.08);
    s.koerper(vieleck(const [Offset(-2.3, 1.5), Offset(-1.8, 1.3), Offset(-1.7, 1.8)]), f, h: 0.2, kante: 0.06);
  }),
  // Weiche Siegelmasse: ein Klumpen wie Knete, mit Daumenmulde und halbem Mond.
  'siegelmasse': Fundstueck(6.4, 5, (s) {
    final f = s.wahl(const Color(0xFFB5503C));
    s.koerper(s.klecks(Offset.zero, 2.9, 2.1, ecken: 9, unruhe: 0.16), f, h: 0.8, glanz: 0.12, kante: 0.16);
    s.koerper(Path()..addOval(Rect.fromCenter(center: const Offset(-0.9, 0.1), width: 2.2, height: 1.7)), ton(f, -0.14), h: 0, kante: 0.14);
    for (var i = 1; i < 5; i++) {
      s.linie(Path()..addArc(Rect.fromCenter(center: const Offset(-0.9, 0.35), width: i * 0.46, height: i * 0.36), 3.3, 2.8), ton(f, 0.22), 0.07);
    }
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(1.6, -0.2), radius: 0.8), 1.3, 3.6), ton(f, 0.35), 0.24);
    s.koerper(s.klecks(const Offset(2.7, 1.7), 0.5, 0.4, unruhe: 0.2), f, h: 0.3, kante: 0.08);
  }),
  // Frische Farbe, mit dem Pinsel verwischt: Borstenspuren und ein dicker, glänzender Rand.
  'farbstrich': Fundstueck(8, 4, (s) {
    final f = s.wahl(const Color(0xFFE2572B));
    for (var i = 0; i < 11; i++) {
      final y = (i - 5) * 0.27, l = s.z.zwischen(2.2, 3.7);
      s.strich(Offset(-3 + s.z.zwischen(-0.4, 0.4), y), Offset(l, y + s.z.zwischen(-0.12, 0.12)), ton(f, [0.0, 0.16, -0.12][i % 3]), 0.3);
    }
    s.koerper(s.klecks(const Offset(-2.7, 0), 0.8, 1.6, ecken: 9, unruhe: 0.14), f, h: 0.18, glanz: 0.5, kante: 0.06);
    s.linie(Path()..moveTo(-3, -1)..quadraticBezierTo(-3.2, -0.2, -2.9, 0.6), ton(f, 0.7), 0.16);
  }),
  'mondsiegel': Fundstueck(9, 9, (s) {
    final f = s.wahl(const Color(0xFFA8322C));
    s.koerper(s.klecks(Offset.zero, 4.1, 3.9, ecken: 14, unruhe: 0.07), f, h: 0.4);
    s.koerper(kreisPfad(Offset.zero, 2.9), ton(f, -0.18), h: 0, kante: 0.16);
    s.koerper(Path()..moveTo(0.8, -1.9)..arcToPoint(const Offset(0.8, 1.9), radius: const Radius.circular(1.95), largeArc: true, clockwise: false)..arcToPoint(const Offset(0.8, -1.9), radius: const Radius.circular(2.3)), ton(f, 0.3), h: 0.12, kante: 0.1);
  }),
  'teedose': Fundstueck(13, 10, (s) {
    final f = s.wahl(const Color(0xFFB02A28));
    s.koerper(eckPfad(const Offset(0, 0.4), 11.6, 8.4, 0.9), f, h: 1.2, glanz: 0.35);
    s.metall(eckPfad(const Offset(0, -3.4), 12, 1.9, 0.5), ton(f, 0.05), h: 0.2);
    s.linie(eckPfad(const Offset(0, 0.9), 9.8, 5.6, 0.5), _gold, 0.2);
    s.linie(kreisPfad(const Offset(0, 0.9), 2), _gold, 0.22);
    // Teeblatt statt Schrift.
    s.koerper(Path()..moveTo(-1.3, 1.9)..quadraticBezierTo(-1, -0.4, 1.3, -0.3)..quadraticBezierTo(1.2, 1.9, -1.3, 1.9), _gold, h: 0, kante: 0.06);
    for (final x in const [-3.6, 3.6]) {
      s.linie(Path()..moveTo(x, -0.8)..lineTo(x + 0.7, 0.9)..lineTo(x, 2.6)..lineTo(x - 0.7, 0.9)..close(), _gold, 0.2);
    }
  }),
  // Die Tuschezeichnung von Herrn Doktor, mit Brille.
  'kamelbild': Fundstueck(15, 13, (s) {
    s.papier(s.blatt(14.4, 12.4), s.wahl(const Color(0xFFEBDDB8)), h: 0.25, fasern: 50);
    const t = Color(0xFF4A3322);
    final k = Path()
      ..moveTo(-5, 3.8)..lineTo(-4.4, 0.2)
      ..cubicTo(-4.6, -1.4, -3.6, -1.6, -2.8, -2.8)..cubicTo(-2, -4.2, -0.8, -3.8, -0.2, -2)
      ..cubicTo(1, -1.4, 2.2, -0.6, 2.8, -1.6)..cubicTo(3.2, -3, 3.2, -4, 4, -4.4)
      ..cubicTo(5, -4.8, 6, -4, 6, -3.4)..cubicTo(5.6, -2.8, 4.8, -3, 4.4, -2.8)
      ..cubicTo(4.4, -0.6, 3.8, 0.8, 2.6, 1)..lineTo(2.8, 3.8)..moveTo(1.6, 1.2)..lineTo(1.6, 3.8)
      ..moveTo(2.6, 1)..cubicTo(0.6, 1.6, -1.6, 1.4, -3.2, 0.9)..lineTo(-3.6, 3.8)..moveTo(-4.5, 0.4)..quadraticBezierTo(-5.6, 0.6, -5.5, 2);
    s.linie(k, t, 0.3);
    s.linie(kreisPfad(const Offset(4.5, -3.7), 0.62), t, 0.2);
    s.linie(Path()..moveTo(5.1, -3.7)..lineTo(5.6, -3.7)..moveTo(3.9, -3.8)..lineTo(3.3, -4.1), t, 0.2);
    s.linie(Path()..moveTo(3.8, -4.4)..lineTo(3.6, -5), t, 0.26);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-3 + i * 0.5, -1.9 + i * 0.1), Offset(-2.6 + i * 0.5, -0.9), const Color(0x774A3322), 0.12);
    }
    s.linie(Path()..moveTo(-6, 4.2)..quadraticBezierTo(0, 3.6, 6, 4.3), const Color(0x994A3322), 0.18);
  }),
  // Emailschild eines Knopfladens.
  'ladenschild': Fundstueck(17, 10, (s) {
    final f = s.wahl(const Color(0xFF2F5E54));
    s.koerper(eckPfad(Offset.zero, 16, 9, 1), f, h: 0.7, glanz: 0.35);
    s.linie(eckPfad(Offset.zero, 14.6, 7.6, 0.7), _papierton, 0.24);
    s.schrift(const Rect.fromLTRB(-3.6, -2.6, 6.2, 2.4), 2, _papierton, breite: 0.34);
    s.koerper(kreisPfad(const Offset(-5.2, 0), 1.9), _gold, h: 0.15);
    s.linie(kreisPfad(const Offset(-5.2, 0), 1.4), ton(_gold, -0.4), 0.16);
    for (final o in const [Offset(-0.45, -0.45), Offset(0.45, -0.45), Offset(-0.45, 0.45), Offset(0.45, 0.45)]) {
      s.kreis(const Offset(-5.2, 0) + o, 0.24, const Color(0xFF3A2A14));
    }
    for (final x in const [-7.2, 7.2]) {
      s.kreis(Offset(x, -3.6), 0.3, const Color(0xFF1A2A26));
    }
  }),
  'stulle': Fundstueck(12, 10, (s) {
    final f = s.wahl(const Color(0xFFB98A54));
    Path scheibe(double k) => Path()..moveTo(-4.8 * k, 3.8 * k)..lineTo(-4.8 * k, -0.6 * k)..cubicTo(-6.4 * k, -3.6 * k, -3 * k, -4.6 * k, 0, -4.4 * k)..cubicTo(3 * k, -4.6 * k, 6.4 * k, -3.6 * k, 4.8 * k, -0.6 * k)..lineTo(4.8 * k, 3.8 * k)..close();
    s.koerper(scheibe(1), ton(f, -0.25), h: 0.8);
    s.koerper(scheibe(0.88), ton(f, 0.35), h: 0, kante: 0.06);
    s.koerper(s.klecks(const Offset(0, -0.2), 3.4, 2.7, ecken: 11, unruhe: 0.16), const Color(0xFFEBD27A), h: 0.1, kante: 0.06);
    for (var i = 0; i < 7; i++) {
      s.hauch(Offset(s.z.zwischen(-3.4, 3.4), s.z.zwischen(-2.8, 2.6)), s.z.zwischen(0.5, 1.2), const Color(0xAA6F8F6A));
    }
  }),
  'schachfigur': Fundstueck(6, 10, (s) {
    final f = s.wahl(const Color(0xFFE6D3AC));
    s.koerper(eckPfad(const Offset(0, 4), 5.4, 1.7, 0.7), f, h: 0.7);
    s.koerper(Path()..moveTo(-1.9, 3.3)..cubicTo(-1.2, 1, -2.6, -0.6, -2.2, -2.4)..cubicTo(-1.9, -4, -0.6, -4.8, 0.2, -4.9)..lineTo(0.5, -4.1)..cubicTo(2, -3.4, 2.9, -1.6, 2.7, -0.8)..lineTo(1.4, -0.4)..lineTo(0.4, -1.2)..cubicTo(0.9, 0.6, 1.4, 1.6, 1.9, 3.3)..close(), f, h: 0.6, glanz: 0.3);
    s.kreis(const Offset(0.5, -2.6), 0.28, ton(f, -0.7));
    for (var i = 0; i < 4; i++) {
      s.linie(Path()..moveTo(-2.1, -2.6 + i * 1.2)..lineTo(-1.1, -2.9 + i * 1.2), ton(f, -0.45), 0.18);
    }
  }),
  'stroh': Fundstueck(17, 12, (s) {
    s.hauch(const Offset(0.6, 0.8), 7.6, const Color(0x66180E04));
    for (var i = 0; i < 90; i++) {
      final m = Offset(s.z.zwischen(-5.4, 5.4), s.z.zwischen(-3.6, 3.6)), w = s.z.zwischen(-0.9, 0.9), l = s.z.zwischen(1.6, 3.4);
      final d = Offset(math.cos(w), math.sin(w)) * l;
      s.strich(m - d + const Offset(0.16, 0.2), m + d + const Offset(0.16, 0.2), const Color(0x55301C06), 0.24);
      s.strich(m - d, m + d, ton(s.wahl(_stroh), s.z.zwischen(-0.28, 0.3)), 0.26);
    }
  }, deckt: true),
  'glasstein': Fundstueck(5.4, 5.4, (s) {
    final f = s.wahl(const Color(0xFFC4202E));
    Offset e(int i, double r) => Offset(math.cos(i * math.pi / 4 + 0.39), math.sin(i * math.pi / 4 + 0.39)) * r;
    s.koerper(vieleck([for (var i = 0; i < 8; i++) e(i, 2.4)]), f, h: 0.5, glanz: 0.4);
    for (var i = 0; i < 8; i++) {
      s.c.drawPath(vieleck([e(i, 2.4), e(i + 1, 2.4), e(i + 1, 1.3), e(i, 1.3)]), Paint()..color = ton(f, const [0.0, -0.3, -0.4, -0.2, 0.1, 0.45, 0.6, 0.3][i]));
    }
    s.koerper(vieleck([for (var i = 0; i < 8; i++) e(i, 1.3)]), ton(f, 0.12), h: 0, kante: 0.08);
    s.kreis(const Offset(-0.5, -0.6), 0.3, const Color(0xEEFFFFFF));
    s.hauch(const Offset(1.8, 2), 1.8, f.withValues(alpha: 0.4));
  }),
  'quaste': Fundstueck(7, 12, (s) {
    final f = s.wahl(const Color(0xFF2F3F8C));
    s.strang(Path()..moveTo(0.6, -5.8)..quadraticBezierTo(-1, -4.8, 0, -3.4), f, 0.5);
    s.schatten(vieleck(const [Offset(-1.4, -1), Offset(1.4, -1), Offset(3, 5.6), Offset(-3, 5.6)]), h: 0.5);
    for (var i = 0; i < 17; i++) {
      final t = (i - 8) / 8;
      s.linie(Path()..moveTo(t * 1.2, -1.4)..quadraticBezierTo(t * 2.4, 2, t * 2.8 + s.z.zwischen(-0.3, 0.3), 5.4 + s.z.zwischen(-0.5, 0.4)), ton(f, i % 3 == 0 ? 0.3 : (i.isEven ? 0 : -0.25)), 0.36);
    }
    s.koerper(kreisPfad(const Offset(0, -2.6), 1.5), f, h: 0.3, glanz: 0.3);
    s.koerper(eckPfad(const Offset(0, -1.2), 2.7, 0.8, 0.3), _gold, h: 0.1);
  }),
  'radiergummi': Fundstueck(7, 4.6, (s) {
    s.koerper(eckPfad(Offset.zero, 6.4, 3.8, 0.7), s.wahl(const Color(0xFFE9A7A0)), h: 0.6, glanz: 0.3);
    s.koerper(eckPfad(const Offset(1, 0), 4.2, 3.9, 0.2), const Color(0xFF3E6A8C), h: 0, kante: 0.1);
    s.strich(const Offset(1, -1.8), const Offset(1, 1.8), const Color(0xFFE9E2CF), 0.5);
    s.kreis(const Offset(-2.6, 1.1), 0.6, const Color(0x66403030));
  }),
  'silberhammer': Fundstueck(20, 9, (s) {
    final f = s.wahl(_silber);
    s.koerper(eckPfad(const Offset(1.8, 0), 14.6, 1.5, 0.7), const Color(0xFF3A2620), h: 0.7);
    s.metall(eckPfad(const Offset(8.4, 0), 1.8, 1.9, 0.6), f, h: 0.2);
    s.metall(Path()..moveTo(-7.6, -4)..lineTo(-4.4, -4)..lineTo(-4.8, -1.4)..lineTo(-4.8, 1.4)..lineTo(-5.4, 4)..lineTo(-6.6, 4)..lineTo(-7.2, 1.4)..lineTo(-7.2, -1.4)..close(), f, h: 0.8);
    s.metall(eckPfad(const Offset(-6, -3.9), 3.8, 1, 0.3), f, h: 0);
    s.linie(Path()..moveTo(-6.9, 0)..lineTo(-5.1, 0), ton(f, -0.4), 0.2);
  }),
  'blechdose': Fundstueck(9, 11, (s) {
    final f = s.wahl(const Color(0xFFA8A29A));
    s.metall(eckPfad(const Offset(0, 0.6), 7.4, 8.8, 0.8), f, h: 1);
    for (var i = 0; i < 4; i++) {
      s.linie(Path()..moveTo(-3.6, -1.6 + i * 1.6)..quadraticBezierTo(0, -1 + i * 1.6, 3.6, -1.6 + i * 1.6), ton(f, -0.35), 0.16);
    }
    s.metall(ovalPfad(const Offset(0, -3.8), 7.6, 2.4), ton(f, 0.1), h: 0);
    s.c.drawPath(ovalPfad(const Offset(0, -3.7), 6.2, 1.6), Paint()..color = const Color(0xFF26221E));
    for (var i = 0; i < 5; i++) {
      s.hauch(Offset(s.z.zwischen(-3, 3), s.z.zwischen(-1, 4)), s.z.zwischen(0.5, 1.2), const Color(0x668A4A20));
    }
    s.strang(Path()..moveTo(-3.8, -3.8)..quadraticBezierTo(0, -7, 3.8, -3.8), const Color(0xFF6E6A62), 0.26);
  }),
  'kartenrolle': Fundstueck(26, 7, (s) {
    final f = s.wahl(const Color(0xFFDCCBA0));
    s.koerper(eckPfad(Offset.zero, 23, 5, 0.6), f, h: 1, glanz: 0.3, tief: 0.4);
    s.koerper(ovalPfad(const Offset(-11.5, 0), 2, 5), ton(f, -0.2), h: 0);
    s.linie(Path()..addArc(const Rect.fromLTRB(-12.1, -1.5, -10.9, 1.5), 0, 5), ton(f, -0.6), 0.2);
    s.linie(ovalPfad(const Offset(-11.5, 0), 2, 5), ton(f, -0.45), 0.16);
    s.strich(const Offset(-10, 1.3), const Offset(11, 1.3), ton(f, -0.3), 0.14);
    s.koerper(eckPfad(const Offset(2.6, 0), 1, 5.2, 0.2), const Color(0xFF8A3430), h: 0.1);
  }, deckt: true),
  'hutschleife': Fundstueck(14, 9, (s) {
    final f = s.wahl(const Color(0xFF7A4A86));
    s.koerper(Path()..moveTo(0, 0)..cubicTo(-3, -4.6, -7, -3.6, -6.4, 0)..cubicTo(-7, 3.4, -3, 4.2, 0, 0), f, h: 0.6);
    // Die andere Hälfte ist abgebissen.
    s.koerper(vieleck(const [Offset(0, -0.4), Offset(2.4, -2.6), Offset(3, -1.8), Offset(2.7, -1), Offset(3.6, -0.6), Offset(3, 0.2), Offset(3.5, 1), Offset(2.6, 1.3), Offset(2.6, 2.2), Offset(0, 0.5)]), f, h: 0.5);
    s.koerper(Path()..moveTo(-0.6, 0.6)..lineTo(-2.4, 4.4)..lineTo(-1.2, 3.9)..lineTo(-0.4, 4.6)..lineTo(0.7, 0.6)..close(), ton(f, -0.1), h: 0.3);
    s.linie(Path()..moveTo(-1.2, 0)..quadraticBezierTo(-3.6, -1.4, -5.2, -0.6), ton(f, -0.4), 0.24);
    s.linie(Path()..moveTo(-1.2, 0.3)..quadraticBezierTo(-3.4, 1.4, -5, 1), ton(f, -0.4), 0.2);
    s.koerper(eckPfad(Offset.zero, 1.9, 2.3, 0.7), ton(f, 0.1), h: 0.3);
  }),
  'tonkrug': Fundstueck(15, 18, (s) {
    final f = s.wahl(const Color(0xFFC0855A));
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(x * 2.6, -5.8)..cubicTo(x * 6.6, -5.6, x * 6.4, -1.8, x * 5.4, -1), ton(f, -0.25), 1.1);
    }
    s.koerper(Path()..moveTo(-2.4, -7.6)..cubicTo(-2.2, -4.6, -6.8, -3.4, -6.4, 1.6)..cubicTo(-6, 5.6, -3.4, 7.8, -2, 8)..lineTo(2, 8)..cubicTo(3.4, 7.8, 6, 5.6, 6.4, 1.6)..cubicTo(6.8, -3.4, 2.2, -4.6, 2.4, -7.6)..close(), f, h: 1.3, glanz: 0.25, tief: 0.4);
    s.koerper(ovalPfad(const Offset(0, -7.6), 6, 1.9), ton(f, 0.1), h: 0.2);
    s.c.drawPath(ovalPfad(const Offset(0, -7.6), 4.4, 1.1), Paint()..color = const Color(0xFF2A1A10));
    final band = Path()..moveTo(-6, -0.4);
    for (var i = 0; i < 12; i++) {
      band.lineTo(-5.5 + i, i.isEven ? 0.7 : -0.5);
    }
    s.linie(band, const Color(0xFF6A3420), 0.3);
    s.linie(Path()..moveTo(-6.2, 1.7)..quadraticBezierTo(0, 2.7, 6.2, 1.7), const Color(0xFF6A3420), 0.26);
  }),
  'dattel': Fundstueck(5, 3, (s) {
    final f = s.wahl(const Color(0xFF6E3A1E));
    s.koerper(ovalPfad(Offset.zero, 4.4, 2.3), f, h: 0.5, glanz: 0.35);
    for (var i = 0; i < 3; i++) {
      s.linie(Path()..moveTo(-1.6, -0.5 + i * 0.5)..quadraticBezierTo(0, -0.8 + i * 0.6, 1.6, -0.4 + i * 0.4), ton(f, -0.4), 0.12);
    }
    s.kreis(const Offset(-2.1, 0), 0.26, const Color(0xFFC79A6A));
  }),
  'eisbecher': Fundstueck(10, 10, (s) {
    s.metall(kreisPfad(Offset.zero, 4.8), _silber, h: 0.8);
    s.c.drawCircle(Offset.zero, 4, Paint()..color = const Color(0xFF6A6460));
    final f = s.wahl(const Color(0xFFD8B48A));
    s.koerper(s.klecks(const Offset(-0.7, 0.4), 2.5, 2.4, ecken: 12, unruhe: 0.08), f, h: 0.3, glanz: 0.35);
    s.koerper(s.klecks(const Offset(1.3, -0.9), 2, 1.9, ecken: 11, unruhe: 0.08), ton(f, 0.18), h: 0.3, glanz: 0.35);
    for (var i = 0; i < 9; i++) {
      s.kreis(Offset(s.z.zwischen(-2.4, 2.4), s.z.zwischen(-2.2, 2.2)), 0.2, const Color(0xFF6E3A1E));
    }
    s.strang(Path()..moveTo(1, 1)..lineTo(5.2, 4.6), _silber, 0.6);
  }),
  'teeblaetter': Fundstueck(16, 11, (s) {
    s.hauch(const Offset(0.6, 0.7), 7.2, const Color(0x77100A06));
    for (var i = 0; i < 95; i++) {
      final r = math.sqrt(s.z.naechste()), w = s.z.zwischen(0, math.pi * 2), m = Offset(math.cos(w) * 6.4 * r, math.sin(w) * 4.2 * r);
      s.koerper(gedreht(Path()..moveTo(-0.9, 0)..quadraticBezierTo(0, -0.6, 0.9, 0)..quadraticBezierTo(0, 0.4, -0.9, 0), s.z.zwischen(0, 3.1), m), ton(s.wahl(const Color(0xFF4A3524)), s.z.zwischen(-0.25, 0.3)), h: 0.12, kante: 0.04);
    }
  }, deckt: true),
  'seidenpapier': Fundstueck(19, 16, (s) {
    final f = s.wahl(const Color(0xFFF0DDE2)), p = s.klecks(Offset.zero, 8.6, 7.2, ecken: 13, unruhe: 0.16, eckig: true);
    s.schatten(p, h: 0.5, staerke: 0.35);
    s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.94));
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 16; i++) {
      final a = Offset(s.z.zwischen(-8, 8), s.z.zwischen(-7, 7)), b = Offset(s.z.zwischen(-8, 8), s.z.zwischen(-7, 7)), q = Offset(s.z.zwischen(-8, 8), s.z.zwischen(-7, 7));
      s.c.drawPath(vieleck([a, b, q]), Paint()..color = i.isEven ? const Color(0x2EFFFFFF) : ton(f, -0.4).withValues(alpha: 0.12));
      s.strich(a, b, const Color(0x55FFFFFF), 0.14);
    }
    s.c.restore();
    s.linie(p, ton(f, -0.3).withValues(alpha: 0.6), 0.1);
  }, deckt: true),
  'handy': Fundstueck(9, 17, (s) {
    // Es liegt auf dem Glas, man sieht die Hülle.
    final f = s.wahl(const Color(0xFF3B4A5C));
    s.koerper(eckPfad(Offset.zero, 8.4, 16.4, 1.5), f, h: 0.5, glanz: 0.22);
    s.linie(eckPfad(Offset.zero, 7.6, 15.6, 1.2), ton(f, 0.18), 0.14);
    s.koerper(eckPfad(const Offset(-2, -5.6), 3, 3.4, 0.8), ton(f, -0.35), h: 0.2);
    for (final (x, y) in const [(-2.7, -6.4), (-1.3, -5.6), (-2.7, -4.8)]) {
      s.kreis(Offset(x, y), 0.55, const Color(0xFF15171C));
      s.kreis(Offset(x - 0.14, y - 0.16), 0.17, const Color(0x99A9C8E6));
    }
  }, deckt: true),
  'eulenhandy': Fundstueck(9, 17, (s) {
    final f = s.wahl(const Color(0xFFE9C92E));
    s.koerper(eckPfad(Offset.zero, 8.4, 16.4, 1.5), f, h: 0.5, glanz: 0.22);
    s.linie(eckPfad(Offset.zero, 7.6, 15.6, 1.2), ton(f, 0.2), 0.14);
    s.koerper(eckPfad(const Offset(-2, -5.6), 3, 3.4, 0.8), ton(f, -0.45), h: 0.2);
    for (final (x, y) in const [(-2.7, -6.4), (-1.3, -5.6), (-2.7, -4.8)]) {
      s.kreis(Offset(x, y), 0.55, const Color(0xFF15171C));
    }
    // Der runde Aufkleber: eine Eule mit weit offenem Schnabel.
    const m = Offset(0.3, 2.6);
    s.koerper(kreisPfad(m, 3), const Color(0xFFF3EBD6), h: 0.1);
    s.linie(kreisPfad(m, 2.7), const Color(0xFF2B3350), 0.16);
    s.c.drawPath(vieleck([m + const Offset(-1.7, 1.8), m + const Offset(-1.8, -0.8), m + const Offset(-1.6, -2), m + const Offset(-0.8, -1.4), m + const Offset(0.8, -1.4), m + const Offset(1.6, -2), m + const Offset(1.8, -0.8), m + const Offset(1.7, 1.8), m + const Offset(0, 2.4)]), Paint()..color = const Color(0xFF2B3350));
    for (final x in const [-0.8, 0.8]) {
      s.kreis(m + Offset(x, -0.6), 0.66, const Color(0xFFF3EBD6));
      s.kreis(m + Offset(x, -0.6), 0.28, const Color(0xFF14182A));
    }
    s.c.drawPath(vieleck([m + const Offset(-0.75, 0.2), m + const Offset(0.75, 0.2), m + const Offset(0, 0.75)]), Paint()..color = const Color(0xFFE59A2C));
    s.c.drawPath(vieleck([m + const Offset(-0.62, 1.5), m + const Offset(0.62, 1.5), m + const Offset(0, 0.95)]), Paint()..color = const Color(0xFFE59A2C));
  }, deckt: true),
  'beschlag': Fundstueck(13, 8, (s) {
    // Eine kleine eiserne Ranke mit zwei Nagellöchern.
    final f = s.wahl(const Color(0xFF4B4A4E));
    final p = Path()
      ..moveTo(-6, 0.9)
      ..cubicTo(-6.2, -0.9, -4, -1.4, -2.6, -0.7)
      ..cubicTo(-0.6, 0.3, 1, -0.9, 1.4, -2)
      ..cubicTo(1.9, -3.6, 4.6, -3.7, 5, -1.9)
      ..cubicTo(5.2, -0.8, 3.8, -0.3, 3.4, -1.3)
      ..cubicTo(3.2, -0.2, 4.6, 0.6, 5.8, 0.3)
      ..cubicTo(5.2, 1.7, 3.2, 1.9, 1.8, 1.1)
      ..cubicTo(0.4, 2.3, -1.4, 2.2, -2.6, 1.2)
      ..cubicTo(-3.8, 2.4, -5.6, 2.3, -6, 0.9)
      ..close();
    s.metall(p, f, h: 0.5);
    for (final m in const [Offset(-4.3, 0.5), Offset(1.7, -0.3)]) {
      s.kreis(m, 0.52, const Color(0xFF17150F));
      s.linie(kreisPfad(m, 0.56), ton(f, 0.3), 0.1);
    }
    s.linie(Path()..moveTo(-3.4, 0.4)..cubicTo(-1.6, 1.4, 0.4, 0.9, 1.2, 0), ton(f, 0.28), 0.16);
    for (final (x, y) in const [(-5.2, 1.2), (2.9, 1.3), (4.4, -2.6)]) {
      s.kreis(Offset(x, y), 0.3, const Color(0xAA8A4F2A));
    }
  }),
  'schokolade': Fundstueck(17, 10, (s) {
    final f = s.wahl(const Color(0xFF5B3520)), zu = ton(f, -0.25);
    // Vorn offen und angebissen, hinten noch in Silberpapier und Hülle.
    final tafel = vieleck(const [Offset(-7.6, -3.6), Offset(-6.9, -2.7), Offset(-7.7, -1.8), Offset(-6.8, -0.7), Offset(-7.8, 0.3), Offset(-7, 1.4), Offset(-7.7, 2.5), Offset(-7.2, 3.6), Offset(1.6, 3.6), Offset(1.6, -3.6)]);
    s.koerper(tafel, f, h: 0.5, glanz: 0.25);
    for (final x in const [-4.9, -2.3, 0.3]) {
      s.strich(Offset(x, -3.4), Offset(x, 3.4), zu, 0.3);
      s.strich(Offset(x + 0.22, -3.4), Offset(x + 0.22, 3.4), ton(f, 0.22), 0.12);
    }
    for (final y in const [-1.2, 1.2]) {
      s.strich(Offset(-6.9, y), Offset(1.5, y), zu, 0.3);
      s.strich(Offset(-6.9, y + 0.22), Offset(1.5, y + 0.22), ton(f, 0.22), 0.12);
    }
    s.metall(vieleck(const [Offset(-0.6, -4.1), Offset(0.4, -3), Offset(-0.8, -1.6), Offset(0.5, -0.2), Offset(-0.6, 1.3), Offset(0.4, 2.7), Offset(-0.5, 4.1), Offset(7.6, 4.1), Offset(7.6, -4.1)]), const Color(0xFFC9CDD2), h: 0.3);
    s.koerper(vieleck(const [Offset(2.2, -4.2), Offset(8, -4.2), Offset(8, 4.2), Offset(2.6, 4.2)]), const Color(0xFF7D2F3A), h: 0.2);
    s.linie(eckPfad(const Offset(5.2, 0), 3.8, 6.4, 0.4), const Color(0xFFE3BC62), 0.2);
  }),
  'muenzschatulle': Fundstueck(23, 17, (s) {
    // Vier Zünfte haben sie bezahlt: Schlüssel, Waage, Feder und, ganz unten rechts, die Schere.
    final f = s.wahl(const Color(0xFFB98B38)), tief = ton(f, -0.5), hell = ton(f, 0.45);
    s.metall(eckPfad(Offset.zero, 22.4, 16.4, 1), ton(f, -0.3), h: 1.2);
    s.metall(eckPfad(const Offset(-0.1, -0.15), 21.4, 15.4, 0.7), f, h: 0.3);
    s.linie(eckPfad(const Offset(-0.1, -0.15), 20.4, 14.4, 0.5), tief, 0.16);
    s.linie(eckPfad(const Offset(0, -0.05), 20.4, 14.4, 0.5), hell, 0.08);
    void praege(Path p, [double b = 0.3]) {
      s.linie(p.shift(const Offset(0.1, 0.12)), tief, b);
      s.linie(p, hell, b * 0.55);
    }

    for (final x in const [-9.1, 0.0, 9.1]) {
      for (final y in const [-5.6, 0.0, 5.6]) {
        if (x == 0 && y == 0) continue;
        s.metall(kreisPfad(Offset(x, y), 0.95), ton(f, 0.08), h: 0.14);
        praege(kreisPfad(Offset(x, y), 0.6), 0.14);
      }
    }
    for (final m in const [Offset(-4.6, -3.5), Offset(4.6, -3.5), Offset(-4.6, 3.5), Offset(4.6, 3.5)]) {
      s.metall(kreisPfad(m, 3.2), ton(f, 0.12), h: 0.35);
      praege(kreisPfad(m, 2.85), 0.16);
    }
    praege(kreisPfad(const Offset(-6, -3.5), 0.75));
    praege(Path()..moveTo(-5.2, -3.5)..lineTo(-2.6, -3.5)..moveTo(-2.7, -3.5)..lineTo(-2.7, -2.5)..moveTo(-3.6, -3.5)..lineTo(-3.6, -2.7));
    praege(Path()..moveTo(4.6, -5.6)..lineTo(4.6, -1.7)..moveTo(3.8, -1.6)..lineTo(5.4, -1.6)..moveTo(2.8, -4.7)..lineTo(6.4, -4.7));
    praege(Path()..moveTo(2.8, -4.7)..lineTo(2.2, -3.1)..moveTo(2.8, -4.7)..lineTo(3.5, -3.1)..moveTo(2, -3.1)..quadraticBezierTo(2.85, -2.2, 3.7, -3.1), 0.2);
    praege(Path()..moveTo(6.4, -4.7)..lineTo(5.7, -2.9)..moveTo(6.4, -4.7)..lineTo(7, -2.9)..moveTo(5.5, -2.9)..quadraticBezierTo(6.35, -2, 7.2, -2.9), 0.2);
    praege(Path()..moveTo(-6.4, 5.3)..cubicTo(-5.6, 3.4, -4.4, 2.2, -2.8, 1.5)..cubicTo(-2.9, 3.2, -4.2, 4.4, -5.7, 4.5));
    for (var i = 0; i < 4; i++) {
      praege(Path()..moveTo(-5.3 + i * 0.55, 3.8 - i * 0.55)..lineTo(-4.6 + i * 0.5, 4 - i * 0.6), 0.14);
    }
    praege(kreisPfad(const Offset(3.6, 5.2), 0.65));
    praege(kreisPfad(const Offset(5.6, 5.2), 0.65));
    praege(Path()..moveTo(3.9, 4.6)..lineTo(5.8, 1.5)..moveTo(5.3, 4.6)..lineTo(3.4, 1.5));
    s.metall(eckPfad(const Offset(0, 7.7), 2.6, 1.6, 0.3), ton(f, -0.1), h: 0.35);
    s.kreis(const Offset(0, 7.7), 0.32, const Color(0xFF2A1C0A));
  }),
  'messingdaumen': Fundstueck(4, 5, (s) {
    // Der Daumen auf der Waage, so groß wie ein Reiskorn.
    final f = s.wahl(const Color(0xFFC79A3F));
    s.metall(Path()..moveTo(-1.5, 2.4)..cubicTo(-1.7, 0.8, -1.4, 0.2, -1.45, -0.8)..cubicTo(-1.4, -2.9, 1.4, -2.9, 1.45, -0.8)..cubicTo(1.4, 0.2, 1.75, 0.8, 1.55, 2.4)..close(), f, h: 0.4);
    s.koerper(ovalPfad(const Offset(0, -1.25), 1.7, 1.9), ton(f, 0.35), h: 0.12, glanz: 0.5);
    s.linie(ovalPfad(const Offset(0, -1.25), 1.7, 1.9), ton(f, -0.45), 0.1);
    for (final y in const [0.55, 0.95]) {
      s.linie(Path()..moveTo(-0.9, y)..quadraticBezierTo(0, y + 0.25, 0.9, y), ton(f, -0.4), 0.13);
    }
  }),
  'schal': Fundstueck(29, 13, (s) {
    final f = s.wahl(const Color(0xFF8E3355));
    double mitte(double x) => 1.1 * math.sin(x * 0.42);
    const halb = 5.0, ende = 12.2;
    for (final seite in const [-1.0, 1.0]) {
      for (var y = -halb + 0.4; y < halb; y += 0.8) {
        final o = Offset(seite * ende, y + mitte(seite * ende));
        s.strang(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + seite * 1.1, o.dy + s.z.zwischen(-0.5, 0.5), o.dx + seite * s.z.zwischen(1.6, 2.2), o.dy + s.z.zwischen(-0.6, 0.6)), ton(f, s.z.zwischen(-0.2, 0.12)), 0.3, h: 0.2);
      }
    }
    final band = vieleck([
      for (var x = -ende; x <= ende + 0.01; x += 0.61) Offset(x, mitte(x) - halb),
      for (var x = ende; x >= -ende - 0.01; x -= 0.61) Offset(x, mitte(x) + halb),
    ]);
    s.koerper(band, f, h: 0.8, glanz: 0.12, tief: 0.35);
    s.c.save();
    s.c.clipPath(band);
    for (final x in const [-9.6, -7.6, 7.6, 9.6]) {
      s.strich(Offset(x, mitte(x) - halb), Offset(x, mitte(x) + halb), ton(f, 0.38), 0.9);
    }
    // Rippenmuster: Reihe um Reihe kleine Maschen.
    for (var y = -halb + 0.35; y < halb; y += 0.72) {
      for (var x = -ende; x < ende; x += 0.5) {
        final o = Offset(x, mitte(x) + y);
        s.linie(Path()..moveTo(o.dx, o.dy - 0.2)..lineTo(o.dx + 0.24, o.dy + 0.12)..lineTo(o.dx + 0.48, o.dy - 0.2), const Color(0x40200510), 0.13);
      }
    }
    // Eine Falte quer durch die Mitte.
    s.linie(Path()..moveTo(-3.4, mitte(-3.4) - halb)..cubicTo(-1.6, -1.8, -3, 1.6, -1.2, mitte(-1.2) + halb), const Color(0x55200510), 0.7);
    s.linie(Path()..moveTo(-2.8, mitte(-2.8) - halb)..cubicTo(-1, -1.8, -2.4, 1.6, -0.6, mitte(-0.6) + halb), const Color(0x33FFE6F0), 0.4);
    s.c.restore();
  }, deckt: true),
  'knieabdruck': Fundstueck(13, 14, (s) {
    // Glatt und breit, der Stoff war nass.
    final f = s.wahl(const Color(0xFF2E3A44));
    s.hauch(Offset.zero, 7, f.withValues(alpha: 0.4));
    s.c.drawPath(s.klecks(Offset.zero, 5.4, 6.2, ecken: 18, unruhe: 0.05), Paint()..color = f.withValues(alpha: 0.42));
    s.c.drawPath(s.klecks(const Offset(-0.3, -0.4), 3.8, 4.4, ecken: 16, unruhe: 0.07), Paint()..color = f.withValues(alpha: 0.32));
    s.linie(Path()..addArc(const Rect.fromLTRB(-5.2, -6, 5.2, 6), 3.6, 1.8), const Color(0x55E6F2FA), 0.24);
  }, deckt: true),
  'cordabdruck': Fundstueck(9, 10, (s) {
    // Schmal, mit den Rippen vom Cord.
    final f = s.wahl(const Color(0xFF2E3A44)), p = s.klecks(Offset.zero, 3.8, 4.5, ecken: 16, unruhe: 0.05);
    s.hauch(Offset.zero, 5, f.withValues(alpha: 0.4));
    s.c.drawPath(p, Paint()..color = f.withValues(alpha: 0.3));
    s.c.save();
    s.c.clipPath(p);
    for (var x = -4.0; x < 4.2; x += 0.95) {
      s.strich(Offset(x, -5), Offset(x + 0.3, 5), f.withValues(alpha: 0.75), 0.5);
      s.strich(Offset(x + 0.42, -5), Offset(x + 0.72, 5), const Color(0x44E6F2FA), 0.12);
    }
    s.c.restore();
  }, deckt: true),
  'saege': Fundstueck(38, 11, (s) {
    // Ein Fuchsschwanz: breites Blatt mit Zähnen, Griff aus Buche.
    final f = s.wahl(const Color(0xFFB9C0C4)), holz = const Color(0xFFB07A45);
    final blatt = Path()
      ..moveTo(7.4, -3.6)
      ..lineTo(-18, -1.4)
      ..lineTo(-18.2, 1.6);
    for (var x = -18.2; x < 7; x += 0.7) {
      blatt
        ..lineTo(x + 0.18, 2.5 + (x + 18) * 0.045)
        ..lineTo(x + 0.7, 1.7 + (x + 18) * 0.045);
    }
    blatt
      ..lineTo(8, 3)
      ..close();
    s.metall(blatt, f, h: 0.35);
    s.strich(const Offset(-17.4, -0.9), const Offset(7, -2.9), const Color(0x99FFFFFF), 0.22);
    // Frisch geölt: ein goldener Schimmer in langen Schlieren.
    for (final (y, a) in const [(-1.3, 0.34), (0.1, 0.24), (1, 0.3)]) {
      s.linie(Path()..moveTo(-15.6, y * 0.7 + 0.3)..cubicTo(-8, y - 0.5, -2, y + 0.5, 6, y - 0.4), const Color(0xFFE2B347).withValues(alpha: a), 0.8);
    }
    final griff = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(6.2, -4.4)
      ..cubicTo(8.6, -5.4, 13.6, -5.2, 16.2, -4.4)
      ..cubicTo(18.6, -3.6, 17.2, -2.2, 17, -0.6)
      ..cubicTo(16.8, 1.2, 18.6, 3.2, 17.4, 4.4)
      ..cubicTo(15, 5.4, 9.6, 4.8, 7.4, 4)
      ..cubicTo(8.4, 1.6, 7.6, -1.6, 6.2, -4.4)
      ..close()
      ..addPath(vieleck(const [Offset(11, -2.6), Offset(14.4, -2.4), Offset(14.2, 0), Offset(14.8, 2.4), Offset(11.4, 2.2), Offset(10.8, 0)]), Offset.zero);
    s.koerper(griff, holz, h: 0.7, glanz: 0.3);
    for (var i = 0; i < 5; i++) {
      s.linie(Path()..moveTo(8.4 + i * 0.2, -4.4 + i * 0.35)..quadraticBezierTo(12.6, -4.8 + i * 0.4, 16.4, -4 + i * 0.3), const Color(0x33401F08), 0.14);
    }
    for (final m in const [Offset(9, -2.4), Offset(9.4, 2)]) {
      s.metall(kreisPfad(m, 0.62), _messing, h: 0.15);
      s.strich(m + const Offset(-0.4, -0.1), m + const Offset(0.4, 0.1), const Color(0xFF4A3410), 0.14);
    }
  }),
  'notentuch': Fundstueck(30, 17, (s) {
    // Ein Wachstuch, bedruckt mit kleinen Noten, einmal um etwas Langes geschlagen.
    final f = s.wahl(const Color(0xFFE9E2CC)), note = const Color(0xFF34406A);
    final p = vieleck(const [Offset(-14.4, -6.4), Offset(-6, -7.6), Offset(4, -6.8), Offset(14.2, -7.4), Offset(14.6, 1), Offset(13.8, 7.2), Offset(4, 6.8), Offset(-5, 7.8), Offset(-14, 6.6), Offset(-14.8, 0)]);
    s.koerper(p, f, h: 1, glanz: 0.35, tief: 0.28);
    s.c.save();
    s.c.clipPath(p);
    for (var y = -6.0; y < 8; y += 3.1) {
      for (var x = ((y + 6) / 3.1).round().isOdd ? -11.8 : -13.4; x < 15; x += 3.3) {
        final o = Offset(x + s.z.zwischen(-0.2, 0.2), y + s.z.zwischen(-0.2, 0.2));
        final achtel = s.z.zwischen(0, 1) < 0.5;
        s.c.drawPath(gedreht(ovalPfad(Offset.zero, 1.05, 0.74), -0.35, o), Paint()..color = note);
        s.strich(o + const Offset(0.46, -0.1), o + const Offset(0.46, -1.9), note, 0.16);
        if (achtel) s.linie(Path()..moveTo(o.dx + 0.46, o.dy - 1.9)..quadraticBezierTo(o.dx + 1.3, o.dy - 1.4, o.dx + 1.05, o.dy - 0.7), note, 0.18);
      }
    }
    // Falten, wo das Tuch umgeschlagen ist.
    for (final (y, a) in const [(-3.2, 0.5), (2.6, 0.62)]) {
      s.linie(Path()..moveTo(-15, y)..cubicTo(-6, y - 0.9, 5, y + 0.9, 15, y - 0.3), const Color(0xFF6E6348).withValues(alpha: a * 0.6), 0.7);
      s.linie(Path()..moveTo(-15, y + 0.6)..cubicTo(-6, y - 0.3, 5, y + 1.5, 15, y + 0.3), const Color(0x88FFFFFF), 0.4);
    }
    // Wassertropfen perlen ab.
    for (var i = 0; i < 9; i++) {
      final o = Offset(s.z.zwischen(-13, 13), s.z.zwischen(-6, 6));
      s.glas(kreisPfad(o, s.z.zwischen(0.3, 0.6)), const Color(0xFFBFD6E6), h: 0.1);
    }
    s.c.restore();
  }, deckt: true),
  'aushang': Fundstueck(26, 22, (s) {
    // Der Zettel an den Briefkästen: drei vergilbte Ränder, unten eine junge weiße Kante mit vier Stufen.
    final f = s.wahl(const Color(0xFFF1E6C8));
    final p = Path()
      ..moveTo(-12.6, -10.2)
      ..lineTo(12.6, -10.2)
      ..lineTo(12.6, 8.4)
      ..lineTo(8.2, 8.3)
      ..lineTo(8.2, 8.75)
      ..lineTo(2.9, 8.6)
      ..lineTo(2.9, 9.1)
      ..lineTo(-2.6, 8.95)
      ..lineTo(-2.6, 9.4)
      ..lineTo(-7.8, 9.3)
      ..lineTo(-7.8, 9.75)
      ..lineTo(-12.6, 9.6)
      ..close();
    s.papier(p, f, h: 0.3);
    s.c.save();
    s.c.clipPath(p);
    for (final r in const [Rect.fromLTRB(-13, -10.6, 13, -9.2), Rect.fromLTRB(-13, -10.6, -11.6, 10), Rect.fromLTRB(11.6, -10.6, 13, 10)]) {
      s.c.drawRect(r, Paint()..color = const Color(0x44A8772E)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    }
    s.c.restore();
    s.linie(Path()..moveTo(12.5, 8.25)..lineTo(8.3, 8.15)..moveTo(8.1, 8.6)..lineTo(3, 8.45)..moveTo(2.8, 8.95)..lineTo(-2.5, 8.8)..moveTo(-2.7, 9.25)..lineTo(-7.7, 9.15)..moveTo(-7.9, 9.6)..lineTo(-12.5, 9.45), const Color(0xFFFFFFFF), 0.3);
    // Mit Lineal geschrieben, mehr als das steht nicht mehr da.
    s.schrift(const Rect.fromLTRB(-9.6, -7.2, 4.4, -4), 1, const Color(0xFF26324A), breite: 0.42);
    s.schrift(const Rect.fromLTRB(-9.6, -1.6, 9.8, 4.4), 2, const Color(0xFF26324A), breite: 0.42);
    // Vier Streifen, gerade wie mit der Wasserwaage.
    for (final (x, y, w) in const [(-7.6, -10.0, math.pi / 2), (7.6, -10.0, math.pi / 2), (-12.2, 1.4, 0.0), (12.2, 1.4, 0.0)]) {
      s.c.drawPath(gedreht(eckPfad(Offset.zero, 3.6, 1.6, 0.1), w, Offset(x, y)), Paint()..color = const Color(0x99E9D9A6));
      s.linie(gedreht(eckPfad(Offset.zero, 3.6, 1.6, 0.1), w, Offset(x, y)), const Color(0x55A08A4C), 0.1);
    }
  }, deckt: true),
  'scherenstufe': Fundstueck(7, 3, (s) {
    // Vier kleine Stufen im Papier, vorn rund.
    final f = s.wahl(const Color(0xFF5B4A2C));
    s.linie(Path()..moveTo(-3.2, 0.9)..lineTo(-1.7, 0.9)..quadraticBezierTo(-1.4, 0.9, -1.4, 0.5)..lineTo(0, 0.5)..quadraticBezierTo(0.3, 0.5, 0.3, 0.1)..lineTo(1.6, 0.1)..quadraticBezierTo(1.9, 0.1, 1.9, -0.3)..lineTo(3.2, -0.3), f, 0.22);
  }, spur: true),
  'zinnsoldat': Fundstueck(7, 15, (s) {
    // Bemalt, gerade, ein wenig abgegriffen.
    final f = s.wahl(const Color(0xFF9A3B32)), zinn = const Color(0xFF9FA6AB);
    s.metall(eckPfad(const Offset(0, 6.6), 6.4, 1.3, 0.4), const Color(0xFF5E6B46), h: 0.6);
    for (final x in const [-0.85, 0.85]) {
      s.koerper(eckPfad(Offset(x, 4), 1.35, 4.6, 0.4), const Color(0xFFE6E0CF), h: 0.35, glanz: 0.25);
      s.koerper(eckPfad(Offset(x, 5.4), 1.5, 1.6, 0.3), const Color(0xFF23201F), h: 0.2, glanz: 0.4);
    }
    s.koerper(vieleck(const [Offset(-2.1, -2.2), Offset(2.1, -2.2), Offset(1.7, 2.4), Offset(-1.7, 2.4)]), f, h: 0.5, glanz: 0.35);
    s
      ..strich(const Offset(-1.8, -1.9), const Offset(1.6, 2), const Color(0xFFF0E9D6), 0.4)
      ..strich(const Offset(1.8, -1.9), const Offset(-1.6, 2), const Color(0xFFF0E9D6), 0.4)
      ..koerper(eckPfad(const Offset(-2.3, -0.1), 1, 4, 0.45), ton(f, -0.1), h: 0.3)
      ..koerper(eckPfad(const Offset(2.3, -0.4), 1, 3.6, 0.45), ton(f, -0.1), h: 0.3)
      ..koerper(kreisPfad(const Offset(0, -3.3), 1.15), const Color(0xFFE2B08C), h: 0.25)
      ..koerper(eckPfad(const Offset(0, -5.2), 2.5, 3, 0.7), const Color(0xFF1D1C22), h: 0.5, glanz: 0.35)
      ..kreis(const Offset(0, -4.9), 0.42, _messing)
      ..strang(Path()..moveTo(3, 3)..lineTo(3, -6.6), const Color(0xFF5A3A20), 0.55, h: 0.3)
      ..strich(const Offset(3, -6.4), const Offset(3, -7.4), zinn, 0.28);
    // Wo oft ein Finger war, schaut das Zinn durch.
    s.hauch(const Offset(-0.5, -0.6), 0.8, zinn.withValues(alpha: 0.7));
  }),
  'stiefel': Fundstueck(24, 21, (s) {
    // Ein Paar, von der Seite. Der hintere steht ein wenig versetzt.
    final f = s.wahl(const Color(0xFF3A261C));
    for (final (dx, dy, t) in const [(3.4, -1.0, -0.22), (0.0, 0.0, 0.0)]) {
      final d = Offset(dx - 2, dy);
      Path teil(List<Offset> o) => vieleck([for (final p in o) p + d]);
      final schaft = Path()
        ..moveTo(d.dx - 5.8, d.dy - 9)
        ..lineTo(d.dx + 1.6, d.dy - 9.4)
        ..cubicTo(d.dx + 1.4, d.dy - 4, d.dx + 1.2, d.dy - 0.6, d.dx + 2.2, d.dy + 1.6)
        ..cubicTo(d.dx + 4.4, d.dy + 3.6, d.dx + 8.6, d.dy + 3.8, d.dx + 9.4, d.dy + 6)
        ..cubicTo(d.dx + 9.8, d.dy + 7.4, d.dx + 9, d.dy + 7.8, d.dx + 8, d.dy + 7.8)
        ..lineTo(d.dx - 5.4, d.dy + 7.8)
        ..cubicTo(d.dx - 6.6, d.dy + 4, d.dx - 5.4, d.dy - 2, d.dx - 5.8, d.dy - 9)
        ..close();
      s
        ..koerper(teil(const [Offset(-5.6, 7.6), Offset(-1.4, 7.6), Offset(-1.6, 9.8), Offset(-5.4, 9.8)]), const Color(0xFF1A120E), h: 0.4)
        ..koerper(teil(const [Offset(-5.7, 7.3), Offset(9.2, 7.3), Offset(8.6, 8.5), Offset(-5.7, 8.3)]), const Color(0xFF241812), h: 0.4)
        ..koerper(schaft, ton(f, t), h: 0.9, glanz: 0.5)
        ..koerper(gedreht(ovalPfad(Offset.zero, 7.3, 1.7), -0.05, d + const Offset(-2.1, -9.2)), const Color(0xFF120B08), h: 0)
        ..linie(gedreht(ovalPfad(Offset.zero, 7.3, 1.7), -0.05, d + const Offset(-2.1, -9.2)), ton(f, 0.3), 0.3)
        ..linie(Path()..moveTo(d.dx - 4.4, d.dy - 7)..cubicTo(d.dx - 4.2, d.dy - 2, d.dx - 4.8, d.dy + 2, d.dx - 4.4, d.dy + 5.6), const Color(0x44FFFFFF), 0.7)
        ..linie(Path()..moveTo(d.dx + 1.2, d.dy + 1)..quadraticBezierTo(d.dx - 1, d.dy + 2.4, d.dx - 2.2, d.dy + 1.6)..moveTo(d.dx + 2, d.dy + 2.2)..quadraticBezierTo(d.dx, d.dy + 3.6, d.dx - 1.4, d.dy + 3), const Color(0x66000000), 0.28);
      s.strang(Path()..moveTo(d.dx - 4.6, d.dy - 9.4)..quadraticBezierTo(d.dx - 4.9, d.dy - 11, d.dx - 3.6, d.dy - 9.8), ton(f, 0.12), 0.5);
    }
  }),
  'pendel': Fundstueck(9, 34, (s) {
    final f = s.wahl(const Color(0xFFC79A3F));
    s.metall(eckPfad(const Offset(0, -5.4), 0.8, 23, 0.2), ton(f, -0.2), h: 0.5);
    s.metall(kreisPfad(const Offset(0, 10.4), 4.2), f, h: 0.9);
    s.linie(kreisPfad(const Offset(0, 10.4), 3.4), ton(f, -0.4), 0.16);
    s.linie(kreisPfad(const Offset(0, 10.4), 3.1), ton(f, 0.45), 0.12);
    s.metall(eckPfad(const Offset(0, 15.4), 1.1, 1.6, 0.3), ton(f, -0.1), h: 0.3);
    s.hauch(const Offset(-1.3, 9), 1.3, const Color(0x88FFFFFF));
  }),
  'motte': Fundstueck(8, 5, (s) {
    final f = s.wahl(const Color(0xFF9A8462));
    for (final m in const [-1.0, 1.0]) {
      s.koerper(vieleck([const Offset(0, -0.8), Offset(m * 3.6, -1.9), Offset(m * 3.1, 0.4), const Offset(0, 0.9)]), f, h: 0.12, glanz: 0.05);
      s.koerper(vieleck([const Offset(0, 0.2), Offset(m * 2.4, 0.5), Offset(m * 1.7, 2), const Offset(0, 1.4)]), ton(f, 0.12), h: 0.1, glanz: 0.05);
      s.kreis(Offset(m * 2.4, -0.8), 0.34, ton(f, -0.4));
      s.linie(Path()..moveTo(m * 0.1, -1.4)..quadraticBezierTo(m * 0.6, -2.2, m * 1.1, -2.2), const Color(0xFF4B3B28), 0.1);
    }
    s.koerper(ovalPfad(Offset.zero, 0.9, 3), ton(f, -0.3), h: 0.2);
  }),
  'inschrift': Fundstueck(24, 6, (s) {
    // In Stein gehauen und verwittert: Von jedem Buchstaben fehlt etwas, lesen muss man mit dem Finger.
    void zeile(Color f, Offset d) {
      final z = MaterialZufall(29);
      for (var x = -11.0; x < 11;) {
        final b = z.zwischen(0.7, 1.3), p = Path();
        for (final (von, bis) in [(Offset.zero, const Offset(0, 1)), (const Offset(1, 0), const Offset(1, 1)), (Offset.zero, const Offset(1, 0)), (const Offset(0, 0.5), const Offset(1, 0.5)), (const Offset(0, 1), const Offset(0.6, 0)), (const Offset(0, 1), const Offset(1, 1))]) {
          if (z.zwischen(0, 1) > 0.42) continue;
          p
            ..moveTo(x + von.dx * b + d.dx, -1.3 + von.dy * 2.6 + d.dy)
            ..lineTo(x + bis.dx * b + d.dx, -1.3 + bis.dy * z.zwischen(1.7, 2.6) + d.dy);
        }
        s.linie(p, f, 0.26);
        x += b + (z.zwischen(0, 1) < 0.2 ? 1.6 : 0.55);
      }
    }

    zeile(const Color(0x88FFFFFF), const Offset(0.16, 0.18));
    zeile(const Color(0xDD1D1A18), Offset.zero);
  }, spur: true),
  'stollen': Fundstueck(7, 6, (s) {
    // Ein Stück Profil von einer Stiefelsohle, an einer Seite abgebrochen.
    final f = s.wahl(const Color(0xFF26282C));
    s.koerper(vieleck(const [Offset(-2.9, -1.9), Offset(2.4, -2.3), Offset(3, 1.5), Offset(1.8, 1.9), Offset(1.1, 1.3), Offset(0.2, 2.2), Offset(-0.8, 1.5), Offset(-1.7, 2.3), Offset(-2.7, 1.7)]), f, h: 0.9, glanz: 0.3);
    s.koerper(vieleck(const [Offset(-2.2, -1.3), Offset(1.9, -1.6), Offset(2.2, 0.5), Offset(-2, 0.7)]), ton(f, 0.12), h: 0, kante: 0.12);
    for (final x in const [-1.2, 0.0, 1.2]) {
      s.strich(Offset(x, -1.3), Offset(x + 0.1, 0.5), ton(f, -0.6), 0.3);
    }
    s.linie(Path()..moveTo(1.8, 1.9)..lineTo(1.1, 1.3)..lineTo(0.2, 2.2)..lineTo(-0.8, 1.5)..lineTo(-1.7, 2.3), const Color(0x88C9CED6), 0.18);
  }),
  'hammerdruck': Fundstueck(20, 9, (s) {
    // Wo lange ein Hammer lag, ist der Samt flach gedrückt.
    final f = s.wahl(const Color(0xFF14070C));
    final form = verschneide(
      PathOperation.union,
      eckPfad(const Offset(1.8, 0), 14.6, 1.7, 0.8),
      Path()..moveTo(-7.8, -4.3)..lineTo(-4.2, -4.3)..lineTo(-4.6, -1.4)..lineTo(-4.6, 1.4)..lineTo(-5.2, 4.1)..lineTo(-6.8, 4.1)..lineTo(-7.4, 1.4)..lineTo(-7.4, -1.4)..close(),
    );
    s.linie(form.shift(const Offset(0.22, 0.28)), const Color(0x55FFFFFF), 0.3);
    s.c.drawPath(form, Paint()..color = f.withValues(alpha: 0.55)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.35));
    s.linie(form.shift(const Offset(-0.12, -0.16)), f.withValues(alpha: 0.7), 0.28);
  }, spur: true),
  'rotpinsel': Fundstueck(30, 7, (s) {
    // Ein Malerquast: dicke Borsten, rot getränkt, und am Stiel drei alte Ränder.
    final rot = s.wahl(const Color(0xFF9E3428));
    s.koerper(Path()..moveTo(-14.4, -0.8)..quadraticBezierTo(-8, -1.5, 3.4, -1.1)..lineTo(3.4, 1.1)..quadraticBezierTo(-8, 1.5, -14.4, 0.8)..quadraticBezierTo(-15.2, 0, -14.4, -0.8)..close(), const Color(0xFFB98A54), h: 0.9, glanz: 0.35);
    s.koerper(eckPfad(const Offset(4.8, 0), 3.4, 4.6, 0.4), const Color(0xFF8B8F92), h: 0.6, glanz: 0.5);
    s.koerper(Path()..moveTo(6.4, -2.3)..quadraticBezierTo(11, -3.3, 14.2, -2.2)..quadraticBezierTo(15, 0, 14, 2.3)..quadraticBezierTo(11, 3.2, 6.4, 2.3)..close(), rot, h: 0.6, kante: 0);
    for (var i = 0; i < 16; i++) {
      s.strich(Offset(6.6, -2.1 + i * 0.28), Offset(13.6 + (i % 3) * 0.3, -2.4 + i * 0.32), ton(rot, i.isEven ? -0.45 : 0.3).withValues(alpha: 0.55), 0.12);
    }
    for (final (x, a) in const [(2.4, 0.95), (0.4, 0.75), (-1.8, 0.55)]) {
      s.linie(Path()..moveTo(x, -1.2)..quadraticBezierTo(x + 0.35, 0, x, 1.2), rot.withValues(alpha: a), 0.55);
    }
  }),
};

/// Umriss eines Mantels auf dem Bügel. Oben sitzt der Haken, unten der Saum.
(Path, List<Path>) _mantelschnitt(double weit) => (
  Path()
    ..moveTo(-1.6, -14)
    ..quadraticBezierTo(-5, -13.4, -7.4, -11.4)
    ..quadraticBezierTo(-7, -2, -7.8 * weit, 17)
    ..quadraticBezierTo(0, 18.4, 7.8 * weit, 17)
    ..quadraticBezierTo(7, -2, 7.4, -11.4)
    ..quadraticBezierTo(5, -13.4, 1.6, -14)
    ..close(),
  [
    for (final r in const [-1.0, 1.0])
      Path()
        ..moveTo(6 * r, -12.6)
        ..quadraticBezierTo(9.6 * r, -11.4, 10.4 * r, -4)
        ..quadraticBezierTo(11.4 * r, 3, 11 * r, 8.4)
        ..quadraticBezierTo(9.4 * r, 9.2, 7.6 * r, 8.4)
        ..quadraticBezierTo(7.6 * r, 0, 6 * r, -8)
        ..close(),
  ],
);

void _haken(Stift s) => s.strang(
  Path()
    ..moveTo(0, -14)
    ..lineTo(0, -15.4)
    ..arcToPoint(const Offset(-1.6, -17), radius: const Radius.circular(1.7), clockwise: false),
  const Color(0xFFB9BEC4),
  0.4,
);

void _mantel(Stift s) {
  final f = s.wahl(const Color(0xFF5A4636));
  final (rumpf, aermel) = _mantelschnitt(1.06);
  _haken(s);
  for (final a in aermel) {
    s.koerper(a, ton(f, -0.08), h: 0.7);
  }
  s.koerper(rumpf, f, h: 0.8);
  s.c.save();
  s.c.clipPath(rumpf);
  // Falten, die nach unten weiter werden.
  for (final (x, d) in const [(-5.6, true), (-3.2, false), (3.6, true), (5.8, false)]) {
    final p = Path()
      ..moveTo(x * 0.8, -4)
      ..quadraticBezierTo(x, 6, x * 1.12, 18);
    s.c.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ton(f, d ? -0.4 : 0.24).withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7),
    );
  }
  s.koernung(rumpf, 1400, const Color(0x20FFFFFF), const Color(0x2A000000), r: 0.09);
  s.linie(Path()..moveTo(0.6, -8)..quadraticBezierTo(0.9, 4, 0.7, 18), ton(f, -0.55), 0.24);
  s.linie(Path()..moveTo(-8.4, 16.2)..quadraticBezierTo(0, 17.5, 8.4, 16.2), ton(f, -0.4).withValues(alpha: 0.7), 0.14);
  s.c.restore();
  for (final r in const [-1.0, 1.0]) {
    s.koerper(vieleck([Offset(0.6 * r, -13.8), Offset(3.4 * r, -13.6), Offset(4.6 * r, -8.2), Offset(2.6 * r, -8.6), Offset(0.5, -5.4)]), ton(f, 0.1), h: 0.35);
    s.koerper(eckPfad(Offset(4.5 * r, 4.6), 3.8, 1.1, 0.3), ton(f, 0.06), h: 0.3);
  }
  for (final y in const [-3.6, 0.2, 4.0]) {
    s.koerper(kreisPfad(Offset(-0.8, y), 0.52), ton(f, -0.45), h: 0.3);
  }
}

void _pelzmantel(Stift s) {
  final f = s.wahl(const Color(0xFF5B4030));
  final (rumpf, aermel) = _mantelschnitt(1.16);
  _haken(s);
  void fell(Path p, int n) {
    s.koerper(p, f, h: 0.9, kante: 0);
    final r = p.getBounds();
    for (var i = 0; i < n; i++) {
      final o = Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom));
      if (!p.contains(o)) continue;
      final w = math.pi / 2 + (o.dx - r.center.dx) * 0.05 + s.z.zwischen(-0.3, 0.3), l = s.z.zwischen(0.7, 1.7);
      final licht = -(o.dx - r.left) / r.width * 0.5 + 0.2;
      s.strich(o, o + Offset(math.cos(w), math.sin(w)) * l, ton(f, licht + s.z.zwischen(-0.35, 0.35)).withValues(alpha: 0.75), 0.16);
    }
  }

  for (final a in aermel) {
    fell(a, 420);
  }
  fell(rumpf, 1500);
  s.linie(Path()..moveTo(0.3, -8)..quadraticBezierTo(0.8, 4, 0.4, 17), ton(f, -0.6).withValues(alpha: 0.8), 0.4);
  final kragen = Path()
    ..moveTo(-4.6, -12.8)
    ..quadraticBezierTo(0, -16, 4.6, -12.8)
    ..quadraticBezierTo(5, -8, 1.4, -5.4)
    ..quadraticBezierTo(0, -7.6, -1.4, -5.4)
    ..quadraticBezierTo(-5, -8, -4.6, -12.8)
    ..close();
  fell(kragen, 420);
}
