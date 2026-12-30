part of 'fundstuecke.dart';

const _kakao = Color(0xFF4A2A1C), _marzipan = Color(0xFFEBD3A0);

/// Ein Herz um die Mitte, [r] halb so breit.
Path _herzform(double r) => Path()
  ..moveTo(0, r * 0.95)
  ..cubicTo(-r * 0.5, r * 0.55, -r * 1.08, r * 0.1, -r, -r * 0.38)
  ..cubicTo(-r * 0.92, -r * 0.95, -r * 0.2, -r * 1.02, 0, -r * 0.44)
  ..cubicTo(r * 0.2, -r * 1.02, r * 0.92, -r * 0.95, r, -r * 0.38)
  ..cubicTo(r * 1.08, r * 0.1, r * 0.5, r * 0.55, 0, r * 0.95)
  ..close();

/// Dinge aus der Schokoladenfabrik.
final Map<String, Fundstueck> _schokolade = {
  // Saure Gurke mit Warzen, nass vom Saft.
  'gurke': Fundstueck(9, 4, (s) {
    final f = s.wahl(const Color(0xFF6F8A3A));
    final p = Path()
      ..moveTo(-4.3, 0.5)
      ..cubicTo(-4.5, -1.6, -1.8, -2, 0.6, -1.7)
      ..cubicTo(3, -1.4, 4.6, -0.4, 4.3, 0.8)
      ..cubicTo(4, 1.9, 1.6, 1.9, -0.6, 1.8)
      ..cubicTo(-2.6, 1.7, -4.2, 1.8, -4.3, 0.5)
      ..close();
    s.koerper(p, f, h: 0.7, glanz: 0.4, tief: 0.4);
    s.c.save();
    s.c.clipPath(p);
    for (final y in const [-0.9, 0.1, 1.0]) {
      s.linie(Path()..moveTo(-4, y + 0.3)..quadraticBezierTo(0, y - 0.35, 4.2, y + 0.4), ton(f, 0.24).withValues(alpha: 0.6), 0.22);
    }
    for (var i = 0; i < 26; i++) {
      final o = Offset(s.z.zwischen(-3.8, 3.8), s.z.zwischen(-1.4, 1.5));
      s.kreis(o + const Offset(0.07, 0.08), 0.17, ton(f, -0.4));
      s.kreis(o, 0.13, ton(f, 0.35));
    }
    s.c.restore();
    s.linie(Path()..moveTo(-3, -0.9)..quadraticBezierTo(-0.6, -1.5, 1.8, -1.15), const Color(0xB3FFFFFF), 0.24);
    s.kreis(const Offset(-4.2, 0.4), 0.34, ton(f, -0.35));
  }),
  // Praline mit heller Zierlinie, im Papierförmchen.
  'praline': Fundstueck(5.4, 5.4, (s) {
    final f = s.wahl(_kakao);
    final foermchen = vieleck([for (var i = 0; i < 40; i++) Offset(math.cos(i * math.pi / 20), math.sin(i * math.pi / 20)) * (i.isEven ? 2.65 : 2.35)]);
    s.koerper(foermchen, const Color(0xFFC7A06A), h: 0.35);
    for (var i = 0; i < 20; i++) {
      final r = Offset(math.cos(i * math.pi / 10), math.sin(i * math.pi / 10));
      s.strich(r * 1.9, r * 2.6, const Color(0x55402410), 0.09);
    }
    s.koerper(kreisPfad(Offset.zero, 1.95), f, h: 0.3, glanz: 0.35, tief: 0.4);
    s.linie(Path()..moveTo(-1.3, 0.5)..cubicTo(-0.7, -1.3, -0.3, 1.4, 0.1, -0.3)..cubicTo(0.4, -1.4, 0.8, 1.2, 1.3, -0.5), const Color(0xFFF3E3C6), 0.26);
    s.hauch(const Offset(-0.7, -0.9), 0.7, const Color(0x80FFFFFF));
  }),
  // Das Hagebuttenherz: außen dunkel, oben ein roter Tupfen.
  'herzpraline': Fundstueck(6, 6, (s) {
    final f = s.wahl(_kakao);
    final foermchen = vieleck([for (var i = 0; i < 40; i++) Offset(math.cos(i * math.pi / 20), math.sin(i * math.pi / 20)) * (i.isEven ? 2.95 : 2.6)]);
    s.koerper(foermchen, const Color(0xFFD8C3A0), h: 0.35);
    for (var i = 0; i < 20; i++) {
      final r = Offset(math.cos(i * math.pi / 10), math.sin(i * math.pi / 10));
      s.strich(r * 2.1, r * 2.9, const Color(0x55402410), 0.09);
    }
    s.koerper(_herzform(2.15), f, h: 0.35, glanz: 0.5, tief: 0.4);
    s.linie(_herzform(1.6), ton(f, 0.22).withValues(alpha: 0.7), 0.12);
    s.koerper(ovalPfad(const Offset(0, 0.1), 0.9, 1.05), const Color(0xFFC23A22), h: 0.1, glanz: 0.6, kante: 0.06);
    s.hauch(const Offset(-0.9, -0.9), 0.55, const Color(0x80FFFFFF));
  }),
  // Gießform aus Kupfer mit einem Herzen darin, am Rand zwei Klammern.
  'herzform': Fundstueck(11, 11, (s) {
    final f = s.wahl(const Color(0xFFB4683C));
    s.koerper(eckPfad(Offset.zero, 10.4, 10.2, 1.4), f, h: 0.6, glanz: 0.5, tief: 0.36);
    s.linie(eckPfad(Offset.zero, 9.3, 9.1, 1.1), ton(f, 0.3).withValues(alpha: 0.7), 0.16);
    for (final x in const [-5.0, 5.0]) {
      s.koerper(eckPfad(Offset(x, 0), 1.1, 3.2, 0.3), const Color(0xFF8E9296), h: 0.3, glanz: 0.5);
    }
    s.koerper(_herzform(3.9), ton(f, 0.12), h: 0, glanz: 0.3, kante: 0.24);
    s.koerper(_herzform(3.3), ton(f, -0.42), h: 0, glanz: -0.2, tief: -0.25, kante: 0.1);
    // Innen eingeritzt, winzig und verkehrt herum.
    for (final (y, w) in const [(-0.9, 1.7), (-0.1, 1.9), (0.7, 1.3)]) {
      s.linie(Path()..moveTo(-w, y)..quadraticBezierTo(-w * 0.5, y - 0.3, 0, y)..quadraticBezierTo(w * 0.5, y + 0.3, w, y), ton(f, 0.36).withValues(alpha: 0.8), 0.13);
    }
    s.hauch(const Offset(-3.2, -3.6), 1.2, const Color(0x66FFFFFF));
  }),
  // Gießform für einen Hasen, aus Blech, mit zwei Klammern an der Seite.
  'hasenform': Fundstueck(9, 14, (s) {
    final f = s.wahl(const Color(0xFFA9B0B4));
    final hase = Path()
      ..moveTo(-2.6, 6.6)
      ..cubicTo(-4.6, 5.6, -4.2, 1.4, -2.2, -0.2)
      ..cubicTo(-3.2, -1.4, -2.8, -2.8, -1.8, -3.3)
      ..cubicTo(-3.1, -5.4, -2.6, -7, -1.7, -6.9)
      ..cubicTo(-0.8, -6.8, -0.4, -5.2, -0.3, -3.8)
      ..cubicTo(-0.1, -5.4, 0.8, -7, 1.6, -6.8)
      ..cubicTo(2.5, -6.4, 2, -4.6, 1.1, -3.4)
      ..cubicTo(2.6, -3, 3, -1.6, 2, -0.5)
      ..cubicTo(3.7, 0.8, 4.3, 4.8, 3, 6.6)
      ..close();
    s.koerper(hase, f, h: 0.8, glanz: 0.6, tief: 0.4, kante: 0.16);
    s.c.save();
    s.c.clipPath(hase);
    final tief = ton(f, -0.34).withValues(alpha: 0.75), hell = ton(f, 0.45).withValues(alpha: 0.7);
    for (final (farbe, o) in [(hell, const Offset(0.12, 0.14)), (tief, Offset.zero)]) {
      s
        ..linie((Path()..moveTo(-1.5, -4)..quadraticBezierTo(-2, -5.4, -1.6, -6.2)..moveTo(0.6, -4)..quadraticBezierTo(1, -5.4, 1.5, -6)).shift(o), farbe, 0.2)
        ..linie((Path()..moveTo(-0.9, -1.5)..quadraticBezierTo(-0.1, -0.9, 0.7, -1.5)).shift(o), farbe, 0.18)
        ..linie((Path()..moveTo(-0.6, 5.9)..cubicTo(-3.2, 5.4, -3, 2, -0.6, 2.2)).shift(o), farbe, 0.24)
        ..linie((Path()..moveTo(1.4, 1.4)..quadraticBezierTo(2.4, 3, 1.4, 4.6)).shift(o), farbe, 0.22);
      s.kreis(const Offset(-0.9, -2.3) + o, 0.26, farbe);
      s.kreis(const Offset(0.8, -2.3) + o, 0.26, farbe);
    }
    s.c.restore();
    for (final (x, y) in const [(-3.6, 3.2), (3.6, 3.2)]) {
      s.koerper(eckPfad(Offset(x, y), 0.9, 1.9, 0.25), const Color(0xFF7C8388), h: 0.3, glanz: 0.5);
    }
    s.hauch(const Offset(-1.4, 1.6), 1, const Color(0x77FFFFFF));
  }),
  // Karteikarte: liniert, mit Reiter und einer Zeile in alter Schrift.
  'karteikarte': Fundstueck(14, 9.6, (s) {
    final f = s.wahl(const Color(0xFFEBDDB8));
    s.papier(Path()..moveTo(-6.6, -3.4)..lineTo(-6.6, 4.4)..lineTo(6.6, 4.4)..lineTo(6.6, -3.4)..lineTo(-1.6, -3.4)..lineTo(-2.2, -4.6)..lineTo(-5.4, -4.6)..lineTo(-6, -3.4)..close(), f, h: 0.25, fasern: 26);
    s.strich(const Offset(-6.6, -1.7), const Offset(6.6, -1.7), const Color(0x99B4503C), 0.1);
    for (var y = -0.5; y < 4.2; y += 1.15) {
      s.strich(Offset(-6.6, y), Offset(6.6, y), const Color(0x446A86A0), 0.08);
    }
    const tinte = Color(0xFF4A3524);
    s.linie(Path()..moveTo(-5.6, -2.3)..cubicTo(-5, -3.4, -4.6, -1.6, -4, -2.4)..cubicTo(-3.4, -3.2, -3, -1.8, -2.4, -2.4)..cubicTo(-1.6, -3.1, -1, -1.9, 0.2, -2.4), tinte, 0.2);
    for (final (y, w) in const [(-0.75, 4.8), (0.4, 3.4), (1.55, 4.2)]) {
      final p = Path()..moveTo(-5.6, y);
      for (var x = -5.6; x < w - 1; x += 0.9) {
        p.quadraticBezierTo(x + 0.45, y - 0.5, x + 0.9, y);
      }
      s.linie(p, tinte.withValues(alpha: 0.7), 0.12);
    }
  }),
  // Ein Zweig mit drei Hagebutten.
  'hagebutte': Fundstueck(10, 9, (s) {
    final f = s.wahl(const Color(0xFFC63A22));
    s
      ..strang(Path()..moveTo(-4.6, 4)..quadraticBezierTo(-1, 1.4, 3.8, -3.6), const Color(0xFF6B4A2C), 0.42, h: 0.2)
      ..strang(Path()..moveTo(-1.4, 1.8)..quadraticBezierTo(-2.6, 0, -2.4, -1.4), const Color(0xFF6B4A2C), 0.26, h: 0.1)
      ..strang(Path()..moveTo(1, -0.6)..quadraticBezierTo(2.4, 0.4, 2.8, 1.4), const Color(0xFF6B4A2C), 0.26, h: 0.1);
    for (final (x, y, w) in const [(-3.4, 1.0, 0.9), (0.2, 3.0, -0.6), (4.0, -0.8, 1.8)]) {
      s.koerper(gedreht(Path()..moveTo(0, -1.5)..cubicTo(1.2, -0.9, 1, 0.9, 0, 1.6)..cubicTo(-1, 0.9, -1.2, -0.9, 0, -1.5)..close(), w, Offset(x, y)), const Color(0xFF55743A), h: 0.1, glanz: 0.3, kante: 0.06);
    }
    for (final (x, y, w) in const [(-2.3, -2.6, -0.1), (3.0, 2.6, 2.9), (3.9, -3.4, 0.7)]) {
      final p = gedreht(Path()..moveTo(0, 1.5)..cubicTo(1.5, 1.1, 1.4, -1.3, 0.5, -1.7)..lineTo(-0.5, -1.7)..cubicTo(-1.4, -1.3, -1.5, 1.1, 0, 1.5)..close(), w, Offset(x, y));
      s.koerper(p, f, h: 0.4, glanz: 0.6, tief: 0.36);
      final o = Offset(x, y) + Offset(math.sin(w), -math.cos(w)) * 1.8;
      for (var i = -1; i <= 1; i++) {
        final r = w + i * 0.5;
        s.strich(o, o + Offset(math.sin(r), -math.cos(r)) * 0.8, const Color(0xFF4A3A20), 0.16);
      }
      s.hauch(Offset(x - 0.4, y - 0.5), 0.35, const Color(0x99FFFFFF));
    }
  }),
  'haselnuss': Fundstueck(4.4, 4.6, (s) {
    final f = s.wahl(const Color(0xFFA5683A));
    s.koerper(
      Path()
        ..moveTo(0, -2.2)
        ..cubicTo(1.7, -2, 2.2, -0.4, 1.9, 0.9)
        ..cubicTo(1.5, 2.2, -1.5, 2.2, -1.9, 0.9)
        ..cubicTo(-2.2, -0.4, -1.7, -2, 0, -2.2)
        ..close(),
      f,
      h: 0.6,
      glanz: 0.5,
      tief: 0.4,
    );
    for (final x in const [-1.1, -0.4, 0.4, 1.1]) {
      s.linie(Path()..moveTo(x * 0.3, -1.9)..quadraticBezierTo(x * 1.5, -0.2, x * 1.1, 1), ton(f, -0.25), 0.09);
    }
    s.koerper(Path()..addArc(const Rect.fromLTRB(-1.75, 0.1, 1.75, 2.1), 0.1, math.pi - 0.2)..close(), const Color(0xFFD9B98C), h: 0, kante: 0.08);
    s.hauch(const Offset(-0.8, -0.9), 0.6, const Color(0x99FFFFFF));
  }),
  // Kakaobohnen, eine Handvoll.
  'kakaobohnen': Fundstueck(12, 9, (s) {
    final f = s.wahl(const Color(0xFF7A4427));
    for (var i = 0; i < 15; i++) {
      final m = i == 14 ? Offset.zero : Offset(math.cos(i * 2.4) * (1.2 + i * 0.31), math.sin(i * 2.4) * (0.9 + i * 0.22)), w = s.z.zwischen(0, math.pi), g = ton(f, s.z.zwischen(-0.22, 0.16));
      s.koerper(gedreht(ovalPfad(Offset.zero, 2.7, 1.5), w, m), g, h: 0.3, glanz: 0.3, tief: 0.35, kante: 0.08);
      s.linie(gedreht(Path()..moveTo(-1, 0.05)..quadraticBezierTo(0, -0.3, 1, 0.05), w, m), ton(g, -0.35), 0.1);
    }
  }, deckt: true),
  // Abgebrochene Ecke aus Stahl.
  'stahlecke': Fundstueck(4, 3.6, (s) {
    final f = s.wahl(_stahl);
    final p = vieleck(const [Offset(-1.8, -1.6), Offset(1.7, -1.5), Offset(0.9, -0.5), Offset(1.0, 0.1), Offset(-0.1, 0.7), Offset(-0.5, 1.6), Offset(-1.7, 1.5)]);
    s.metall(p, f, h: 0.35);
    s.linie(Path()..moveTo(1.7, -1.5)..lineTo(0.9, -0.5)..lineTo(1.0, 0.1)..lineTo(-0.1, 0.7)..lineTo(-0.5, 1.6), ton(f, 0.7), 0.18);
  }),
  // Das Ende eines Holzlineals mit zwei Zahlen.
  'linealstueck': Fundstueck(6.4, 2.6, (s) {
    final f = s.wahl(const Color(0xFFD9B26A));
    final p = vieleck(const [Offset(-3, -1.1), Offset(3, -1.1), Offset(3, 1.1), Offset(-2.2, 1.1), Offset(-2.7, 0.5), Offset(-1.9, 0.2), Offset(-2.9, -0.4)]);
    s.koerper(p, f, h: 0.35, glanz: 0.3);
    for (var i = 0; i < 11; i++) {
      final x = -2.3 + i * 0.5;
      s.strich(Offset(x, -1.05), Offset(x, i % 5 == 1 ? -0.3 : -0.65), _druck, 0.08);
    }
    void zahl(String t, double x) {
      const strich = {
        '1': [Offset(-0.12, -0.2), Offset(0.06, -0.36), Offset(0.06, 0.36)],
        '2': [Offset(-0.2, -0.22), Offset(0.02, -0.36), Offset(0.2, -0.18), Offset(-0.2, 0.36), Offset(0.22, 0.36)],
        '3': [Offset(-0.2, -0.34), Offset(0.18, -0.34), Offset(-0.02, -0.04), Offset(0.2, 0.14), Offset(0.02, 0.36), Offset(-0.2, 0.26)],
      };
      for (final (i, z) in t.split('').indexed) {
        s.linie(Path()..addPolygon([for (final o in strich[z]!) o + Offset(x + i * 0.52, 0.45)], false), _druck, 0.1);
      }
    }

    zahl('12', -1.7);
    zahl('13', 0.8);
  }),
  // Winzige Papierrollen mit Sprüchen.
  'spruchrollen': Fundstueck(12, 9, (s) {
    final f = s.wahl(_papierton);
    for (var i = 0; i < 13; i++) {
      final m = Offset(math.cos(i * 2.4) * (0.6 + i * 0.36), math.sin(i * 2.4) * (0.5 + i * 0.26)), w = s.z.zwischen(-0.9, 0.9);
      s.koerper(gedreht(eckPfad(Offset.zero, 3.6, 0.95, 0.4), w, m), ton(f, s.z.zwischen(-0.1, 0.12)), h: 0.28, glanz: 0.3, kante: 0.08);
      s.linie(gedreht(ovalPfad(const Offset(1.7, 0), 0.32, 0.8), w, m), ton(f, -0.4), 0.1);
      s.linie(gedreht(Path()..moveTo(-0.3, -0.5)..lineTo(-0.3, 0.5), w, m), _rot, 0.2);
    }
  }),
  // Ein zufriedenes Schwein auf seinem Kissen.
  'schwein': Fundstueck(26, 18, (s) {
    final f = s.wahl(const Color(0xFFE9A8A0));
    s.koerper(eckPfad(const Offset(0, 1.6), 25, 13.6, 4), const Color(0xFF5B7A8C), h: 1, glanz: 0.24);
    for (var i = -2; i <= 2; i++) {
      s.linie(Path()..moveTo(i * 5, -4.8)..quadraticBezierTo(i * 5 + 0.8, 1.6, i * 5, 8), const Color(0x33FFFFFF), 0.24);
    }
    s.koerper(ovalPfad(const Offset(2.4, 0.4), 17.6, 11), f, h: 1, glanz: 0.35, tief: 0.26);
    // Ringelschwanz und Beine.
    s.strang(Path()..moveTo(10.6, -1.2)..cubicTo(13, -2.6, 12.8, 0.4, 11.6, -0.4)..cubicTo(11, -1.4, 13.2, -2.6, 13.6, -0.8), f, 0.5);
    for (final x in const [-1.4, 7.0]) {
      s.koerper(eckPfad(Offset(x, 5.4), 4.2, 2.4, 1.1), ton(f, -0.06), h: 0.4);
      s.koerper(eckPfad(Offset(x - 1.7, 5.5), 1.2, 2.1, 0.5), const Color(0xFF8A5A52), h: 0);
    }
    // Kopf mit Rüssel, geschlossenen Augen und Schlappohren.
    s.koerper(ovalPfad(const Offset(-6.6, 0.6), 9.4, 8.6), f, h: 0.7, glanz: 0.4);
    for (final (x, y, w) in const [(-9.4, -3.0, -0.5), (-3.6, -3.2, 0.5)]) {
      s.koerper(gedreht(vieleck(const [Offset(-1.6, 0.6), Offset(0, -2.4), Offset(1.8, 0.8)]), w, Offset(x, y)), ton(f, -0.12), h: 0.3);
    }
    s.koerper(ovalPfad(const Offset(-7.4, 2.2), 4.2, 3), ton(f, -0.14), h: 0.25);
    for (final x in const [-8.2, -6.6]) {
      s.c.drawOval(Rect.fromCenter(center: Offset(x, 2.2), width: 0.6, height: 1), Paint()..color = const Color(0xFF7A3F3C));
    }
    for (final x in const [-9.4, -4.8]) {
      s.linie(Path()..moveTo(x - 0.8, -0.6)..quadraticBezierTo(x, 0.3, x + 0.8, -0.6), const Color(0xFF4A2A2A), 0.3);
    }
    s.hauch(const Offset(-10, 1.6), 1.3, const Color(0x66E0605A));
    s.hauch(const Offset(-3.6, 1.8), 1.3, const Color(0x66E0605A));
    // Die schiefe Praline.
    s.koerper(gedreht(eckPfad(Offset.zero, 2.4, 1.9, 0.6), 0.3, const Offset(-9.8, 5)), _kakao, h: 0.3, glanz: 0.3);
  }),
  // Medaille aus Pappe am Band.
  'pappmedaille': Fundstueck(8, 13, (s) {
    s.koerper(vieleck(const [Offset(-2.6, -6.2), Offset(-0.6, -6.2), Offset(1.6, 0.2), Offset(-0.2, 0.8)]), const Color(0xFF3C6E9E), h: 0.3);
    s.koerper(vieleck(const [Offset(2.6, -6.2), Offset(0.6, -6.2), Offset(-1.6, 0.2), Offset(0.2, 0.8)]), const Color(0xFFB8433F), h: 0.3);
    final zacken = vieleck([for (var i = 0; i < 28; i++) const Offset(0, 2.4) + Offset(math.cos(i * math.pi / 14), math.sin(i * math.pi / 14)) * (i.isEven ? 3.9 : 3.4)]);
    s.koerper(zacken, const Color(0xFFE3B84E), h: 0.45);
    s.koerper(kreisPfad(const Offset(0, 2.4), 2.6), const Color(0xFFF3E2B0), h: 0, kante: 0.12);
    // Ein gemaltes Schwein: Kreis, Ohren, Rüssel.
    s.linie(kreisPfad(const Offset(0, 2.6), 1.4), const Color(0xFFB4605A), 0.2);
    s.linie(ovalPfad(const Offset(0, 3), 1.1, 0.8), const Color(0xFFB4605A), 0.18);
    s.linie(Path()..moveTo(-1.2, 1.9)..lineTo(-1.1, 1)..lineTo(-0.4, 1.4)..moveTo(1.2, 1.9)..lineTo(1.1, 1)..lineTo(0.4, 1.4), const Color(0xFFB4605A), 0.2);
  }),
  // Dickes Ofenrohr mit Falz.
  'ofenrohr': Fundstueck(26, 8, (s) {
    final f = s.wahl(const Color(0xFF5A5E64));
    final p = eckPfad(Offset.zero, 25, 6.8, 0.6);
    s.schatten(p, h: 1);
    s.c.drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(f, -0.1), ton(f, 0.5), f, ton(f, -0.55)], stops: const [0, 0.24, 0.55, 1]).createShader(p.getBounds()));
    s.linie(p, ton(f, -0.6), 0.14);
    for (final x in const [-9.4, 0.6, 9.6]) {
      s.strich(Offset(x, -3.3), Offset(x, 3.3), ton(f, -0.5), 0.3);
      s.strich(Offset(x - 0.35, -3.3), Offset(x - 0.35, 3.3), ton(f, 0.55).withValues(alpha: 0.6), 0.16);
    }
    s.koerper(ovalPfad(const Offset(12.4, 0), 2, 6.8), const Color(0xFF1E1D20), h: 0, kante: 0.3);
    s.koernung(p, 80, const Color(0x22FFFFFF), const Color(0x44000000));
  }, deckt: true),
  // Eine kleine eiserne Feuertür, hinter der nichts mehr brennt: Reif am Rand, Eiszapfen an der Unterkante.
  'eisklappe': Fundstueck(17, 15, (s) {
    final f = s.wahl(const Color(0xFF3A3D42));
    s
      ..koerper(eckPfad(const Offset(0, -1), 16, 12.6, 2), f, h: 0.6, glanz: 0.3)
      ..koerper(eckPfad(const Offset(0.6, -1), 10.4, 7.4, 1.2), const Color(0xFF1B1E24), h: 0.2)
      ..strich(const Offset(-6.6, -2.6), const Offset(-6.6, 0.6), const Color(0xFFB9BDC2), 0.8);
    for (var i = 0; i < 4; i++) {
      s.strich(Offset(-3 + i * 2.4, -3.8), Offset(-3 + i * 2.4, 1.8), const Color(0xFF50555E), 0.6);
    }
    final reif = Paint()..color = const Color(0xCCEAF3FA);
    for (var i = 0; i < 90; i++) {
      final oben = i % 3 != 0, x = s.z.zwischen(-8, 8);
      s.c.drawCircle(oben ? Offset(x, -7.2 + s.z.zwischen(0, 1) * s.z.zwischen(0, 2.6)) : Offset(x, 5.1 - s.z.zwischen(0, 1.2)), s.z.zwischen(0.14, 0.5), reif);
    }
    for (var i = 0; i < 9; i++) {
      final x = -7 + i * 1.75, l = s.z.zwischen(0.8, 2.3);
      s.c.drawPath(vieleck([Offset(x - 0.5, 5.1), Offset(x + 0.5, 5.1), Offset(x, 5.1 + l)]), reif);
    }
  }, deckt: true),
  // Turm aus Marzipan mit Zinnen und Fähnchen.
  'marzipanturm': Fundstueck(11, 19, (s) {
    final f = s.wahl(_marzipan);
    s.koerper(eckPfad(const Offset(0, 3), 7.6, 12, 0.6), f, h: 1, glanz: 0.3);
    for (var y = 0; y < 5; y++) {
      for (var x = 0; x < 3; x++) {
        s.linie(eckPfad(Offset(-2.4 + x * 2.4 + (y.isOdd ? 0.7 : 0), -1.4 + y * 2.2), 2, 1.8, 0.3), ton(f, -0.18), 0.1);
      }
    }
    s.koerper(eckPfad(const Offset(0, -3.8), 9.2, 2.4, 0.4), ton(f, 0.1), h: 0.4);
    for (final x in const [-3.7, -1.25, 1.25, 3.7]) {
      s.koerper(eckPfad(Offset(x, -5.6), 1.6, 1.9, 0.3), ton(f, 0.1), h: 0.2);
    }
    s.koerper(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-1.3, 4.8, 1.3, 9), topLeft: const Radius.circular(1.3), topRight: const Radius.circular(1.3))), _kakao, h: 0, kante: 0.16);
    s.strich(const Offset(0, -5), const Offset(0, -9.2), const Color(0xFF8A5A34), 0.26);
    s.koerper(vieleck(const [Offset(0.1, -9.2), Offset(3.4, -8.2), Offset(0.1, -7.1)]), const Color(0xFFD8567E), h: 0.2);
  }, deckt: true),
  // Prinzessin aus Zucker.
  'zuckerprinzessin': Fundstueck(6, 10, (s) {
    s.koerper(Path()..moveTo(-0.9, -0.8)..lineTo(0.9, -0.8)..quadraticBezierTo(1.4, 2, 2.8, 4.7)..lineTo(-2.8, 4.7)..quadraticBezierTo(-1.4, 2, -0.9, -0.8)..close(), const Color(0xFFF2B6CC), h: 0.5, glanz: 0.4);
    for (final (x, y) in const [(-1.6, 3.7), (0.0, 3.9), (1.6, 3.7), (-0.7, 1.9), (0.8, 2.0)]) {
      s.kreis(Offset(x, y), 0.28, const Color(0xFFFFF4F0));
    }
    s.koerper(kreisPfad(const Offset(0, -2.3), 1.75), const Color(0xFFB4562F), h: 0.3);
    s.koerper(kreisPfad(const Offset(0, -2.1), 1.3), const Color(0xFFF8DFCB), h: 0);
    s.kreis(const Offset(-0.45, -2.2), 0.14, _druck);
    s.kreis(const Offset(0.45, -2.2), 0.14, _druck);
    s.linie(Path()..moveTo(-0.4, -1.6)..quadraticBezierTo(0, -1.25, 0.4, -1.6), const Color(0xFFB4454A), 0.14);
    s.metall(vieleck(const [Offset(-1.1, -3.4), Offset(-1.2, -4.6), Offset(-0.5, -4), Offset(0, -4.9), Offset(0.5, -4), Offset(1.2, -4.6), Offset(1.1, -3.4)]), _gold, h: 0.15);
  }),
  // Igel aus Marzipan, der streng schaut.
  'marzipanigel': Fundstueck(9, 7, (s) {
    s.koerper(ovalPfad(const Offset(0.8, -0.2), 7, 5.6), _kakao, h: 0.8, glanz: 0.2);
    for (var i = 0; i < 46; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = math.sqrt(s.z.naechste()), o = Offset(0.8 + math.cos(w) * r * 3.2, -0.2 + math.sin(w) * r * 2.5);
      s.strich(o, o + Offset(0.55, -0.35), i.isEven ? const Color(0xFFD9B98C) : const Color(0xFF8A5A3A), 0.16);
    }
    s.koerper(Path()..moveTo(-1.2, -1.6)..quadraticBezierTo(-3.6, -1, -4.4, 0.6)..quadraticBezierTo(-3.4, 2.2, -1.2, 2)..close(), _marzipan, h: 0.3);
    s.kreis(const Offset(-4.3, 0.5), 0.42, const Color(0xFF2A1A14));
    s.kreis(const Offset(-2.5, -0.1), 0.24, const Color(0xFF2A1A14));
    s.strich(const Offset(-3.2, -0.9), const Offset(-2.1, -0.4), const Color(0xFF2A1A14), 0.2);
  }),
  // Rührlöffel aus Buche, so lang wie ein Arm. Er hängt an einer Schlaufe, die Kelle unten.
  'ruehrloeffel': Fundstueck(7, 31, (s) {
    final f = s.wahl(const Color(0xFFC69A64));
    s.strang(Path()..moveTo(-0.1, -13.2)..cubicTo(-1.5, -15.6, 1.5, -15.6, 0.1, -13.2), const Color(0xFF8E7A58), 0.3);
    final stiel = Path()
      ..moveTo(-0.75, -13.9)
      ..quadraticBezierTo(0, -14.6, 0.75, -13.9)
      ..lineTo(0.55, 5.6)
      ..lineTo(-0.55, 5.6)
      ..close();
    s.koerper(stiel, f, h: 0.7, glanz: 0.26);
    s.kreis(const Offset(0, -13.2), 0.26, const Color(0xCC2A1709));
    final kelle = Path()
      ..moveTo(-0.6, 4.6)
      ..cubicTo(-1.2, 6.4, -3, 7.2, -3, 10.2)
      ..cubicTo(-3, 13.4, -1.6, 14.9, 0, 14.9)
      ..cubicTo(1.6, 14.9, 3, 13.4, 3, 10.2)
      ..cubicTo(3, 7.2, 1.2, 6.4, 0.6, 4.6)
      ..close();
    s.koerper(kelle, f, h: 0.8, glanz: 0.26);
    s.koerper(ovalPfad(const Offset(0, 10.7), 4.4, 6.4), ton(f, -0.16), h: 0, tief: 0.3);
    // Vom Rühren ist das Holz unten dunkel geworden.
    s.c.save();
    s.c.clipPath(kelle);
    s.hauch(const Offset(0, 14.6), 4.6, const Color(0x99402012));
    s.c.restore();
    for (final x in const [-0.24, 0.2]) {
      s.linie(Path()..moveTo(x, -12)..quadraticBezierTo(x + 0.14, -4, x, 4.6), ton(f, -0.26).withValues(alpha: 0.6), 0.09);
    }
    for (final x in const [-1.1, 0.0, 1.1]) {
      s.linie(Path()..moveTo(x * 0.7, 8.2)..quadraticBezierTo(x * 1.3, 10.8, x * 0.7, 13.2), ton(f, -0.32).withValues(alpha: 0.55), 0.1);
    }
  }),
  // Der Preis der Weltausstellung.
  'goldloeffel': Fundstueck(21, 4.6, (s) {
    final p = verschneide(
      PathOperation.union,
      ovalPfad(const Offset(-7.6, 0), 5.8, 4.2),
      Path()
        ..moveTo(-5.2, -0.5)
        ..lineTo(6.8, -0.42)
        ..cubicTo(8, -1.5, 10, -1.3, 10.2, 0)
        ..cubicTo(10, 1.3, 8, 1.5, 6.8, 0.42)
        ..lineTo(-5.2, 0.5)
        ..close(),
    );
    s.metall(p, s.wahl(_gold), h: 0.6);
    s.linie(ovalPfad(const Offset(-7.7, 0), 4.2, 2.8), ton(_gold, -0.35), 0.2);
    s.hauch(const Offset(-8.4, -0.6), 1.1, const Color(0xB3FFFFFF));
    for (var i = 0; i < 6; i++) {
      s.linie(Path()..moveTo(-3.6 + i * 1.7, -0.36)..lineTo(-3 + i * 1.7, 0.36), ton(_gold, -0.45), 0.14);
    }
    s.kreis(const Offset(8.7, 0), 0.5, _rot);
  }),
  // Nikolaus aus Schokolade, rot verpackt.
  'nikolaus': Fundstueck(8, 14, (s) {
    s.koerper(Path()..moveTo(0, -6.6)..cubicTo(2.4, -5.8, 2.2, -3, 2.6, -1)..cubicTo(3.8, 1.6, 3.6, 5.4, 2.8, 6.6)..lineTo(-2.8, 6.6)..cubicTo(-3.6, 5.4, -3.8, 1.6, -2.6, -1)..cubicTo(-2.2, -3, -2.4, -5.8, 0, -6.6)..close(), const Color(0xFFC23A45), h: 0.8, glanz: 0.5, tief: 0.35);
    s.koerper(ovalPfad(const Offset(0, -1.3), 3.6, 3), const Color(0xFFF6D6BA), h: 0, kante: 0);
    s.koerper(Path()..moveTo(-2, -1)..quadraticBezierTo(0, 0.4, 2, -1)..quadraticBezierTo(2.2, 2.6, 0, 3.4)..quadraticBezierTo(-2.2, 2.6, -2, -1)..close(), const Color(0xFFFBF7EE), h: 0.1, kante: 0.06);
    s.kreis(const Offset(-0.7, -1.8), 0.17, _druck);
    s.kreis(const Offset(0.7, -1.8), 0.17, _druck);
    s.linie(Path()..moveTo(-2, -3)..quadraticBezierTo(0, -3.8, 2, -3), const Color(0xFFF3D78A), 0.6);
    s.metall(vieleck(const [Offset(-0.45, -5.8), Offset(0.45, -5.8), Offset(0.45, -4), Offset(-0.45, -4)]), _gold, h: 0);
    s.linie(Path()..moveTo(-1.4, -4.8)..quadraticBezierTo(-2, 0.6, -2.6, 5.4), const Color(0x66FFFFFF), 0.3);
  }),  // Dieselbe Figur, aber von hinten ein Hase: zwei lange Ohren und ein runder Schwanz.
  'hasenikolaus': Fundstueck(10, 20, (s) {
    for (final d in const [-1.0, 1.0]) {
      s
        ..koerper(Path()..moveTo(d * 0.4, -2)..cubicTo(d * 0.5, -5.6, d * 0.9, -9.4, d * 1.9, -9.8)..cubicTo(d * 3.3, -9.6, d * 3.1, -4.8, d * 2.2, -2)..close(), _kakao, h: 0.5, glanz: 0.5, tief: 0.35)
        ..koerper(Path()..moveTo(d * 1, -3.6)..cubicTo(d * 1.1, -6, d * 1.5, -8, d * 2, -8.6)..cubicTo(d * 2.6, -7.8, d * 2.4, -5.4, d * 1.9, -3.6)..close(), const Color(0xFFE3A9A0), h: 0, glanz: 0.1, kante: 0);
    }
    s
      ..koerper(kreisPfad(const Offset(3.9, 6.6), 0.95), const Color(0xFFF3ECE0), h: 0.4)
      ..koerper(Path()..moveTo(-2.2, 1.4)..cubicTo(-4.4, 3.4, -4.4, 7.4, -4, 9.4)..lineTo(4, 9.4)..cubicTo(4.4, 7.4, 4.4, 3.4, 2.2, 1.4)..close(), const Color(0xFFC23A45), h: 0.8, glanz: 0.5, tief: 0.35)
      ..koerper(Path()..moveTo(-4.1, 8.4)..quadraticBezierTo(0, 9.2, 4.1, 8.4)..lineTo(4, 9.6)..quadraticBezierTo(0, 10.2, -4, 9.6)..close(), const Color(0xFFFBF7EE), h: 0.2)
      ..koerper(ovalPfad(const Offset(0, 0), 5.8, 5.2), _kakao, h: 0.6, glanz: 0.45, tief: 0.3)
      ..koerper(ovalPfad(const Offset(0, 0.1), 4.4, 3.5), const Color(0xFFF6D6BA), h: 0, kante: 0)
      ..koerper(Path()..moveTo(-2.4, 0.4)..cubicTo(-3.2, 3, -1.8, 5.6, 0, 6.3)..cubicTo(1.8, 5.6, 3.2, 3, 2.4, 0.4)..quadraticBezierTo(1.2, 1.5, 0, 1.1)..quadraticBezierTo(-1.2, 1.5, -2.4, 0.4)..close(), const Color(0xFFFBF7EE), h: 0.25, glanz: 0.2)
      ..kreis(const Offset(-0.95, -0.5), 0.26, _druck)
      ..kreis(const Offset(0.95, -0.5), 0.26, _druck)
      ..kreis(const Offset(0, 0.2), 0.34, const Color(0xFFE79A86))
      ..linie(Path()..moveTo(-0.7, 1.6)..quadraticBezierTo(0, 2.1, 0.7, 1.6), const Color(0xFF8A4A3A), 0.16);
    for (final x in const [-1.7, 1.7]) {
      s.hauch(Offset(x, 0.4), 0.6, const Color(0x55E0605A));
    }
  }),
  // Zum Umhängen, mit einem Gummi hinter den Ohren.
  'bart': Fundstueck(23, 18, (s) {
    s.c.translate(0, -2.6);
    maleFalschenBart(s, 1);
  }),
  'melone': Fundstueck(28, 18, (s) => maleMelone(s, const Offset(0, 4.4), 1)),
  // Silberpapier, erst zerknüllt und dann wieder glatt gestrichen, weil es zu schade zum Wegwerfen ist.
  'silberpapier': Fundstueck(17, 14, (s) {
    final z = s.z, o = [for (final (x, y) in const [(-7.4, -5.8), (-2.0, -6.4), (3.4, -5.6), (7.6, -6.0), (7.0, -0.6), (7.8, 5.4), (2.0, 6.2), (-3.0, 5.4), (-7.8, 6.0), (-7.0, 0.4)]) Offset(x + z.zwischen(-0.4, 0.4), y + z.zwischen(-0.4, 0.4))];
    s.metall(vieleck(o), s.wahl(const Color(0xFFC9CED6)), h: 0.4);
    s.c.save();
    s.c.clipPath(vieleck(o));
    for (var i = 0; i < 26; i++) {
      final a = Offset(z.zwischen(-8, 8), z.zwischen(-6.4, 6.4)), b = a + Offset.fromDirection(z.zwischen(0, 6.3), z.zwischen(2, 5)), q = a + Offset.fromDirection(z.zwischen(0, 6.3), z.zwischen(1.5, 4));
      s.c.drawPath(vieleck([a, b, q]), Paint()..color = i.isEven ? const Color(0x3CFFFFFF) : const Color(0x2A3E4656));
      s.strich(a, b, i % 3 == 0 ? const Color(0xAAFFFFFF) : const Color(0x55525A68), 0.16);
    }
    // Acht flache Felder: So viele Stücke hat eine Tafel.
    for (var i = 1; i < 4; i++) {
      s.strich(Offset(-6.4 + i * 3.2, -4.6), Offset(-6.4 + i * 3.2, 4.6), const Color(0x44404858), 0.2);
    }
    s.strich(const Offset(-6.4, 0), const Offset(6.4, 0), const Color(0x44404858), 0.2);
    s.c.restore();
  }, deckt: true),
  // Eine Visitenkarte mit einer kleinen Mausefalle darauf.
  'visitenkarte': Fundstueck(16, 10, (s) {
    s.papier(eckPfad(Offset.zero, 15.4, 9.4, 0.3), const Color(0xFFF4EDDC), h: 0.35, fasern: 24);
    s.linie(Path()..addRect(Rect.fromCenter(center: Offset.zero, width: 14, height: 8)), const Color(0x885A3A26), 0.14);
    for (final (y, b) in const [(-1.9, 6.6), (0.3, 4.8), (1.7, 5.6)]) {
      s.strich(Offset(-5.8, y), Offset(-5.8 + b, y), const Color(0xCC3A2A22), y < -1 ? 0.62 : 0.26);
    }
    s
      ..koerper(eckPfad(const Offset(4.2, 0.4), 4.4, 3, 0.2), const Color(0xFFC79A66), h: 0.15)
      ..linie(Path()..moveTo(2.8, -0.6)..lineTo(5.4, -0.6)..lineTo(5.4, 1.4)..lineTo(2.8, 1.4), const Color(0xFF5E646C), 0.24)
      ..kreis(const Offset(3.6, 0.4), 0.42, const Color(0xFFE9C25A));
  }, deckt: true),
  'streichprobe': Fundstueck(24, 17, (s) {
    final f = s.wahl(_kakao);
    s.papier(eckPfad(Offset.zero, 23.4, 16.4, 0.3), const Color(0xFFF3ECDB), h: 0.3, fasern: 40);
    final p = Path()..moveTo(-9.6, -5.4);
    p
      ..cubicTo(-5, -7, 2, -5.8, 8.8, -6.2)
      ..cubicTo(11, -5, 10, 0, 10.2, 4.6)
      ..cubicTo(8, 6.8, 0, 5.6, -8.6, 6.2)
      ..cubicTo(-11, 5, -10.2, 0, -9.6, -5.4)
      ..close();
    s.koerper(p, f, h: 0.7, glanz: 0.35, tief: 0.32);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 7; i++) {
      final y = -5 + i * 1.8;
      s.linie(Path()..moveTo(-11, y + s.z.zwischen(-0.3, 0.3))..cubicTo(-4, y - 0.8, 3, y + 0.9, 11, y + s.z.zwischen(-0.4, 0.4)), ton(f, 0.18).withValues(alpha: 0.4), 0.22);
    }
    s.hauch(const Offset(-4, -2.4), 5, const Color(0x38FFF0E0));
    s.c.restore();
  }, deckt: true),
  'osterei': Fundstueck(5.4, 7, (s) {
    final f = s.wahl(const Color(0xFF7FB4C9)), p = Path()..moveTo(0, -3.3)..cubicTo(2, -3.2, 2.6, -0.4, 2.5, 0.8)..cubicTo(2.3, 3.9, -2.3, 3.9, -2.5, 0.8)..cubicTo(-2.6, -0.4, -2, -3.2, 0, -3.3)..close();
    s.koerper(p, f, h: 0.6, glanz: 0.5, tief: 0.3);
    s.c.save();
    s.c.clipPath(p);
    s.linie(Path()..moveTo(-3, 0.5)..lineTo(-1.8, -0.4)..lineTo(-0.6, 0.5)..lineTo(0.6, -0.4)..lineTo(1.8, 0.5)..lineTo(3, -0.4), const Color(0xFFF7F1E2), 0.4);
    for (final (x, y) in const [(-1.2, -1.6), (0.2, -2.1), (1.3, -1.4), (-1.5, 1.7), (0.0, 2.1), (1.4, 1.6)]) {
      s.kreis(Offset(x, y), 0.36, const Color(0xFFF2C14E));
    }
    s.c.restore();
    s.hauch(const Offset(-0.9, -1.4), 0.8, const Color(0x99FFFFFF));
  }),
  // „Kupferglanz, die gute Politur“, darunter ein Topf, der lacht.
  'politurdose': Fundstueck(10, 12, (s) {
    final f = s.wahl(const Color(0xFFB87340));
    s
      ..koerper(eckPfad(const Offset(0, 0.9), 9, 9.8, 0.5), f, h: 1, glanz: 0.45, tief: 0.4)
      ..metall(eckPfad(const Offset(0, -4.6), 9.6, 2.2, 0.6), ton(f, 0.1), h: 0.5)
      ..strich(const Offset(-4.6, -4.2), const Offset(4.6, -4.2), ton(f, -0.4), 0.16)
      ..koerper(eckPfad(const Offset(0, 1.1), 8.9, 7, 0.1), const Color(0xFFF1E3C2), h: 0, glanz: 0.12, tief: 0.24, kante: 0.05)
      ..koerper(eckPfad(const Offset(0, -1.3), 8.9, 1.7, 0.05), const Color(0xFF8E2F2A), h: 0, glanz: 0.1, tief: 0.2, kante: 0);
    for (var i = 0; i < 9; i++) {
      s.strich(Offset(-3.2 + i * 0.8, -1.65), Offset(-3.2 + i * 0.8 + (i.isEven ? 0.1 : 0.34), -0.95), const Color(0xFFF7E9C8), 0.2);
    }
    // Der Topf.
    s
      ..linie(Path()..addArc(const Rect.fromLTRB(-2.9, 0.8, 2.9, 3.2), math.pi, math.pi * 0.02), _druck, 0.2)
      ..koerper(Path()..moveTo(-2, 0.7)..lineTo(2, 0.7)..lineTo(1.7, 3.6)..quadraticBezierTo(0, 4.3, -1.7, 3.6)..close(), const Color(0xFFC77B4A), h: 0, glanz: 0.35, tief: 0.3)
      ..strich(const Offset(-2.4, 0.7), const Offset(2.4, 0.7), const Color(0xFF7A4524), 0.36)
      ..linie(Path()..addOval(const Rect.fromLTRB(-3.1, 1.2, -1.9, 2.4)), const Color(0xFF7A4524), 0.24)
      ..linie(Path()..addOval(const Rect.fromLTRB(1.9, 1.2, 3.1, 2.4)), const Color(0xFF7A4524), 0.24)
      ..kreis(const Offset(-0.7, 1.7), 0.2, _druck)
      ..kreis(const Offset(0.7, 1.7), 0.2, _druck)
      ..linie(Path()..moveTo(-1, 2.4)..quadraticBezierTo(0, 3.6, 1, 2.4), _druck, 0.22);
  }),

  // Eisernes Rad am großen Hahn.
  'absperrrad': Fundstueck(38, 38, (s) {
    final f = s.wahl(const Color(0xFF7E3B34));
    for (final (r, b, h) in const [(17.0, 3.2, 1.3)]) {
      final kranz = verschneide(PathOperation.difference, kreisPfad(Offset.zero, r + b / 2), kreisPfad(Offset.zero, r - b / 2));
      s.koerper(kranz, f, h: h, glanz: 0.4, tief: 0.4);
      s.linie(kreisPfad(const Offset(-0.2, -0.25), r), ton(f, 0.4).withValues(alpha: 0.7), 0.3);
    }
    for (var i = 0; i < 5; i++) {
      final w = i * math.pi * 2 / 5 - math.pi / 2;
      s.koerper(gedreht(vieleck(const [Offset(2.6, -1.3), Offset(15.6, -0.9), Offset(15.6, 0.9), Offset(2.6, 1.3)]), w), f, h: 0.9, glanz: 0.3, tief: 0.35);
    }
    s.metall(kreisPfad(Offset.zero, 3.8), _messing, h: 0.8);
    s.koerper(vieleck([for (var i = 0; i < 6; i++) Offset(math.cos(i * math.pi / 3), math.sin(i * math.pi / 3)) * 1.7]), _stahl, h: 0.3);
  }),
  // Ein großes Stück vom Schokoladenboden, zum Abheben.
  // Eine frisch gestrichene Platte auf einem Bogen Papier, noch nicht in Tafeln gebrochen.
  'schokoplatte': Fundstueck(26, 20, (s) {
    final f = s.wahl(_kakao);
    final p = s.klecks(Offset.zero, 12.6, 9.6, ecken: 11, unruhe: 0.12, eckig: true);
    s.koerper(p, f, h: 0.9, glanz: 0.3, tief: 0.3, kante: 0.3);
    s.c.save();
    s.c.clipPath(p);
    s.linie(Path()..moveTo(-11, -3)..quadraticBezierTo(-2, -8, 9, -7), const Color(0x59FFFFFF), 0.7);
    s.linie(Path()..moveTo(-9, 1)..quadraticBezierTo(0, -4, 11, -3), const Color(0x26FFFFFF), 1.2);
    s.c.restore();
  }, deckt: true),
  // Deckel einer Pralinenschachtel, mehrmals gefaltet, mit goldener Schrift.
  'schachteldeckel': Fundstueck(14, 10, (s) {
    final f = s.wahl(const Color(0xFF8E2F45));
    s.koerper(eckPfad(Offset.zero, 13.6, 9.6, 0.4), f, h: 0.5, glanz: 0.25);
    s.linie(eckPfad(Offset.zero, 12.2, 8.2, 0.3), _gold, 0.2);
    for (final x in const [-2.3, 2.3]) {
      s.strich(Offset(x, -4.8), Offset(x, 4.8), ton(f, -0.4), 0.18);
      s.strich(Offset(x + 0.18, -4.8), Offset(x + 0.18, 4.8), ton(f, 0.3), 0.1);
    }
    s.linie(Path()..moveTo(-5, -1.6)..cubicTo(-4, -3.4, -3.4, 0, -2.6, -1.8)..cubicTo(-1.6, -3.2, -1, 0, 0, -1.7)..cubicTo(1, -3.2, 1.8, 0, 2.8, -1.8)..cubicTo(3.6, -3, 4.2, -0.4, 5, -1.7), _gold, 0.34);
    s.linie(Path()..moveTo(-2.4, 1.6)..cubicTo(-1.6, 0.2, -1, 2.8, 0, 1.3)..cubicTo(0.8, 0.3, 1.4, 2.6, 2.4, 1.3), _gold, 0.3);
    s.strich(const Offset(-3, 1.6), const Offset(3, 1.4), _druck, 0.3);
  }),
  // Der neue Deckel, ganz in Gold. Zwei Namen, genau gleich lang, mit dem Lineal gezogen.
  'golddeckel': Fundstueck(15, 11, (s) {
    final f = s.wahl(const Color(0xFFCB9F48));
    s.koerper(eckPfad(Offset.zero, 14.6, 10.6, 0.5), f, h: 0.6, glanz: 0.7);
    s.linie(eckPfad(Offset.zero, 13.2, 9.2, 0.35), ton(f, -0.45), 0.2);
    s.linie(eckPfad(Offset.zero, 12.5, 8.5, 0.3), ton(f, 0.4), 0.12);
    const l = Color(0xFF5A3716);
    s.linie(Path()..moveTo(-4.8, -1.5)..cubicTo(-4.1, -3.4, -3.4, -0.1, -2.6, -1.7)..cubicTo(-1.7, -3.1, -1, -0.1, 0, -1.6)..cubicTo(1, -3.1, 1.8, -0.1, 2.7, -1.7)..cubicTo(3.5, -2.9, 4.1, -0.5, 4.8, -1.6), l, 0.36);
    s.linie(Path()..moveTo(-4.8, 1.8)..cubicTo(-4, 0.2, -3.2, 3.1, -2.4, 1.6)..cubicTo(-1.6, 0.3, -0.8, 3, 0.1, 1.6)..cubicTo(1, 0.3, 1.8, 3, 2.6, 1.6)..cubicTo(3.4, 0.5, 4.1, 2.7, 4.8, 1.7), l, 0.36);
    // Oben und unten eine Bohne als Zierde.
    for (final y in const [-3.5, 3.6]) {
      s.linie(Path()..addOval(Rect.fromCenter(center: Offset(0, y), width: 1.5, height: 0.9)), l, 0.18);
      s.strich(Offset(-0.6, y), Offset(0.6, y), l, 0.12);
    }
    for (final x in const [-3.2, 3.2]) {
      s.strich(Offset(x - 1.9, -3.5), Offset(x + 1.9, -3.5), l, 0.1);
      s.strich(Offset(x - 1.9, 3.6), Offset(x + 1.9, 3.6), l, 0.1);
    }
  }),
  // Derselbe Bauplan noch einmal, ordentlich gefaltet und mit allen Ecken. Man sieht nur das Dach und etwas Kleines daneben.
  'bauplan_zu': Fundstueck(17, 13, (s) {
    s
      ..papier(s.blatt(16.2, 12.2, wellig: 0.05).shift(const Offset(0.35, 0.3)), ton(const Color(0xFFE9DFC4), -0.14), h: 0.3, fasern: 20)
      ..papier(s.blatt(16.2, 12.2, wellig: 0.05), s.wahl(const Color(0xFFE9DFC4)), h: 0.4, fasern: 80);
    const l = Color(0xFF7B4B33);
    s.c
      ..save()
      ..clipRect(const Rect.fromLTRB(-7.8, -5.8, 7.8, 5.8));
    s
      ..linie(Path()..moveTo(-9.8, 3.4)..lineTo(-2, -1)..lineTo(5.8, 3.4)..close(), l, 0.24)
      ..linie(Path()..addRect(const Rect.fromLTRB(-9, 3.4, 5, 12)), l, 0.24)
      ..linie(Path()..addRect(const Rect.fromLTRB(1.8, -2.6, 3.4, 2)), l, 0.2)
      ..schrift(const Rect.fromLTRB(-7, -5, 0.6, -2.4), 2, const Color(0xAA7B4B33), gedruckt: true);
    for (final x in const [-6.4, -3.4, 1.1]) {
      s.linie(Path()..moveTo(x, 7)..lineTo(x, 6)..quadraticBezierTo(x + 1.5, 3.9, x + 3, 6)..lineTo(x + 3, 7), l, 0.2);
    }
    s.c.restore();
    // Zweimal gefaltet: ein Knick quer, einer längs.
    s
      ..strich(const Offset(-8, 0.1), const Offset(8, 0), const Color(0x387B4B33), 0.16)
      ..strich(const Offset(-8, 0.3), const Offset(8, 0.2), const Color(0x66FFFFFF), 0.14)
      ..strich(const Offset(0.1, -6), const Offset(0, 6), const Color(0x2E7B4B33), 0.16)
      ..linie(Path()..moveTo(-8, 5.9)..lineTo(8, 5.9), const Color(0x447B4B33), 0.16);
  }),
  // Eine Kesselhausfront mit sehr großen Fenstern. Unten fehlt ein Bissen, und zwar mehr als einer.
  'bauplan': Fundstueck(26, 20, (s) {
    var p = s.blatt(25.4, 19.4, wellig: 0.1);
    for (final (x, y, r) in const [(-11.6, 9.8, 1.7), (-8.6, 10.3, 2.3), (-4.6, 9.9, 2.6), (-0.4, 9.1, 2.7), (3.9, 9.3, 2.6), (7.8, 8.3, 2.9), (11.6, 7.2, 2.8), (13.4, 4.2, 1.6)]) {
      p = verschneide(PathOperation.difference, p, kreisPfad(Offset(x, y), r));
    }
    s.papier(p, s.wahl(const Color(0xFFE9DFC4)), h: 0.35, fasern: 120);
    s.c
      ..save()
      ..clipPath(p);
    const l = Color(0xFF7B4B33);
    // Boden, Haus, Dach, Schornstein.
    s
      ..strich(const Offset(-12, 6.2), const Offset(13, 6.2), l, 0.2)
      ..linie(Path()..addRect(const Rect.fromLTRB(-9, -2.6, 5, 6.2)), l, 0.24)
      ..linie(Path()..moveTo(-9.8, -2.6)..lineTo(-2, -7)..lineTo(5.8, -2.6)..close(), l, 0.24)
      ..linie(Path()..addRect(const Rect.fromLTRB(1.8, -8.6, 3.4, -4)), l, 0.2);
    for (final x in const [-7.9, -3.4, 1.1]) {
      final f = Path()
        ..moveTo(x, 5)
        ..lineTo(x, 0.2)
        ..quadraticBezierTo(x + 1.5, -1.9, x + 3, 0.2)
        ..lineTo(x + 3, 5)
        ..close();
      s.c.drawPath(f, Paint()..color = const Color(0x33E0A23C));
      s
        ..linie(f, l, 0.2)
        ..strich(Offset(x + 1.5, -0.9), Offset(x + 1.5, 5), l, 0.12)
        ..strich(Offset(x, 1.6), Offset(x + 3, 1.6), l, 0.12)
        ..strich(Offset(x, 3.3), Offset(x + 3, 3.3), l, 0.12);
    }
    // Rechts fing noch etwas Kleines an, mit einem eigenen Dach.
    s
      ..linie(Path()..moveTo(6.6, 3)..lineTo(9.2, 1)..lineTo(12.4, 3.2), l, 0.2)
      ..strich(const Offset(7.2, 2.7), const Offset(7.2, 6.2), l, 0.2);
    // Maße am Rand, und quer über das Haus ein Wort in brauner Tinte, bergauf.
    for (final x in const [-9.0, -2.0, 5.0]) {
      s.strich(Offset(x, 7), Offset(x, 7.8), l, 0.12);
    }
    s
      ..strich(const Offset(-9, 7.4), const Offset(5, 7.4), l, 0.1)
      ..schrift(const Rect.fromLTRB(-12, -9, -4.6, -6.6), 2, const Color(0xAA7B4B33), gedruckt: true);
    // Eine dicke Feder, unleserlich genug für jede Sprache.
    s.c
      ..save()
      ..translate(-2, -0.4)
      ..rotate(-0.17);
    final w = Path()
      ..moveTo(-7, 1.8)
      ..cubicTo(-6.4, -0.4, -5.4, -4.2, -4.9, -2.8)
      ..cubicTo(-4.5, -1.4, -4.7, 1.3, -4.1, 1.2);
    for (var i = 0; i < 7; i++) {
      final x = -4.1 + i * 1.42, h = i == 1 || i == 4 ? 3.4 : 1.7;
      w
        ..cubicTo(x + 0.3, 1.1, x + 0.7, 1 - h, x + 0.95, 1.1 - h)
        ..cubicTo(x + 1.2, 1.3 - h, x + 0.8, 1.2, x + 1.42, 1.1);
    }
    s
      ..linie(w, const Color(0xFF4A2412), 0.46)
      ..strich(const Offset(-6.6, 0.4), const Offset(-4, 0.1), const Color(0xFF4A2412), 0.34);
    s.c.restore();
    s.c.restore();
    s
      ..strich(const Offset(-0.1, -9.6), const Offset(0.1, 6.4), const Color(0x22503A20), 0.3)
      ..linie(kreisPfad(const Offset(0, -9), 0.35), const Color(0xAA3A2A20), 0.18);
  }, deckt: true),
  // Eine Nacht auf Papier: Ringe für die Stunden, Löcher für alles, was nachts war.
  'lochscheibe': Fundstueck(17, 17, (s) {
    s.papier(kreisPfad(Offset.zero, 8.4), s.wahl(const Color(0xFFEFE3C6)), h: 0.3, fasern: 70);
    const l = Color(0x776A4A3A);
    for (var i = 0; i < 7; i++) {
      s.linie(kreisPfad(Offset.zero, 7.4 - i * 0.8), l, 0.07);
    }
    for (var i = 0; i < 60; i++) {
      final d = Offset.fromDirection(i * math.pi / 30);
      s.strich(d * (i % 5 == 0 ? 7.5 : 7.8), d * 8.1, l, i % 5 == 0 ? 0.14 : 0.08);
    }
    s.koerper(kreisPfad(Offset.zero, 0.7), const Color(0xFF3A2A20), h: 0, kante: 0);
    for (var i = 0; i < 12; i++) {
      s.koerper(kreisPfad(Offset.fromDirection(-0.3 + i * 0.105, 6.6), 0.2), const Color(0xFF3A2418), h: 0, kante: 0);
    }
    for (var i = 0; i < 9; i++) {
      s.koerper(kreisPfad(Offset.fromDirection(1.7 + s.z.zwischen(0, 3.6), 6.6 - (i % 5) * 0.8), 0.19), const Color(0xFF3A2418), h: 0, kante: 0);
    }
  }, deckt: true),
  'kartoffel': Fundstueck(8, 6, (s) {
    final f = s.wahl(const Color(0xFFB98B56));
    s.koerper(s.klecks(Offset.zero, 3.6, 2.5, ecken: 9, unruhe: 0.1), f, h: 1.6, glanz: 0.2, tief: 0.42);
    for (final (x, y) in const [(-1.7, -0.7), (0.5, -1.1), (1.6, 0.5), (-0.4, 0.9)]) {
      s
        ..linie(Path()..addArc(Rect.fromCenter(center: Offset(x, y), width: 0.9, height: 0.5), 0.2, 2.6), ton(f, -0.45), 0.16)
        ..koerper(kreisPfad(Offset(x, y + 0.05), 0.14), ton(f, -0.6), h: 0, kante: 0);
    }
  }),
};
