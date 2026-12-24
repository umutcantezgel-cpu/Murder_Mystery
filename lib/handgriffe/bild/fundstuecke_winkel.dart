part of 'fundstuecke.dart';

/// Was an Koffern, Wänden und in staubigen Ecken sitzt.
final Map<String, Fundstueck> _winkel = {
  // Eine Staubfluse, wie sie unter Betten und Schränken wohnt.
  'wollmaus': Fundstueck(12, 8, (s) {
    final f = s.wahl(const Color(0xFF9C9588));
    s.hauch(const Offset(0.3, 2.6), 4.6, const Color(0x55060404));
    s.hauch(Offset.zero, 3.6, f.withValues(alpha: 0.55));
    s.hauch(const Offset(-1.6, -0.6), 2.4, ton(f, 0.25).withValues(alpha: 0.45));
    for (var i = 0; i < 150; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = math.sqrt(s.z.naechste());
      final o = Offset(math.cos(w) * 4.4 * r, math.sin(w) * 2.8 * r), v = w + s.z.zwischen(0.9, 2.2), l = s.z.zwischen(1.2, 3.4);
      final ende = o + Offset(math.cos(v) * l, math.sin(v) * l * 0.7);
      s.linie(
        Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo((o.dx + ende.dx) / 2 + math.sin(v) * 1.1, (o.dy + ende.dy) / 2 - math.cos(v) * 1.1, ende.dx, ende.dy),
        ton(f, s.z.zwischen(-0.35, 0.5)).withValues(alpha: 0.7),
        s.z.zwischen(0.07, 0.17),
      );
    }
    for (var i = 0; i < 9; i++) {
      s.kreis(Offset(s.z.zwischen(-3.4, 3.4), s.z.zwischen(-1.8, 1.8)), s.z.zwischen(0.12, 0.26), const Color(0xAA4A443C));
    }
  }),
  // Eine Steppweste, flach ausgebreitet, vorn ein Reißverschluss.
  'weste': Fundstueck(20, 24, (s) {
    final f = s.wahl(const Color(0xFF55728C));
    s.koerper(gedreht(ovalPfad(Offset.zero, 7.4, 3), 0, const Offset(0, -9.6)), ton(f, -0.45), h: 0.3);
    for (final v in const [-1.0, 1.0]) {
      final p = Path()
        ..moveTo(v * 0.15, 11)
        ..lineTo(v * 0.15, -6.6)
        ..quadraticBezierTo(v * 1.8, -9, v * 3.2, -11)
        ..quadraticBezierTo(v * 6, -10.8, v * 7.6, -9.4)
        ..cubicTo(v * 6.2, -6.4, v * 6.6, -3.6, v * 9, -1.8)
        ..quadraticBezierTo(v * 9.6, 5, v * 9.2, 11)
        ..close();
      s.koerper(p, f, h: 0.8, glanz: 0.16);
      s.c.save();
      s.c.clipPath(p);
      for (var y = -8.0; y < 11; y += 3.1) {
        s.linie(Path()..moveTo(0, y)..quadraticBezierTo(v * 5, y + 0.9, v * 10, y), ton(f, -0.5), 0.28);
        s.linie(Path()..moveTo(0, y + 0.45)..quadraticBezierTo(v * 5, y + 1.35, v * 10, y + 0.45), ton(f, 0.35).withValues(alpha: 0.5), 0.22);
      }
      s.c.restore();
      // Eingriff der Tasche.
      s.strich(Offset(v * 3.4, 6.8), Offset(v * 7, 3.6), ton(f, -0.6), 0.5);
      s.strich(Offset(v * 3.7, 7.1), Offset(v * 7.3, 3.9), ton(f, 0.3), 0.2);
    }
    for (var y = -6.4; y < 10.8; y += 0.6) {
      s.strich(Offset(-0.3, y), Offset(0.3, y), const Color(0xFFC9CDD2), 0.24);
    }
    s.metall(eckPfad(const Offset(0, -6.2), 0.9, 1.9, 0.4), const Color(0xFFB9BEC6), h: 0.2);
  }),
  // Eine Schürze mit Latz und Tasche, die Bänder hängen lose.
  'schuerze': Fundstueck(22, 25, (s) {
    final f = s.wahl(const Color(0xFF6E4A8E));
    s.strang(Path()..moveTo(-3.6, -10)..cubicTo(-4.6, -13.4, 4.6, -13.4, 3.6, -10), ton(f, -0.12), 0.8, h: 0.2);
    for (final v in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(v * 8, -2.6)..cubicTo(v * 11.6, -3, v * 8.8, 2.4, v * 10.6, 5.6), ton(f, -0.12), 0.7, h: 0.2);
    }
    final p = Path()
      ..moveTo(-4.2, -10.4)
      ..lineTo(4.2, -10.4)
      ..cubicTo(4.4, -6, 5.6, -3.4, 8.4, -2.6)
      ..cubicTo(8.8, 3, 9.2, 7, 8.8, 11)
      ..quadraticBezierTo(0, 12.4, -8.8, 11)
      ..cubicTo(-9.2, 7, -8.8, 3, -8.4, -2.6)
      ..cubicTo(-5.6, -3.4, -4.4, -6, -4.2, -10.4)
      ..close();
    s.koerper(p, f, h: 0.6, glanz: 0.12);
    s.c.save();
    s.c.clipPath(p);
    for (final (x, t) in const [(-6.4, -0.3), (-2.6, 0.22), (1.6, -0.26), (6.2, 0.2)]) {
      s.linie(Path()..moveTo(x * 0.6, -4)..quadraticBezierTo(x * 0.9, 4, x * 1.2, 12), ton(f, t).withValues(alpha: 0.6), 0.6);
    }
    s.c.restore();
    s.koerper(eckPfad(const Offset(0, 4), 10, 6, 0.8), ton(f, 0.08), h: 0.3, glanz: 0.1);
    s.linie(eckPfad(const Offset(0, 4), 9.2, 5.2, 0.6), ton(f, 0.5).withValues(alpha: 0.7), 0.14);
    s.strich(const Offset(-5, 1.2), const Offset(5, 1.2), ton(f, -0.5), 0.36);
  }),
  // Ledergriff eines Koffers mit zwei Ringen.
  'koffergriff': Fundstueck(24, 8, (s) {
    final f = s.wahl(_leder);
    for (final x in const [-9.4, 9.4]) {
      s.metall(eckPfad(Offset(x, 1.6), 3.4, 3.4, 0.5), _messing, h: 0.4);
      s.kreis(Offset(x - 1, 2.6), 0.3, ton(_messing, -0.5));
      s.kreis(Offset(x + 1, 2.6), 0.3, ton(_messing, -0.5));
      s.strang(kreisPfad(Offset(x, -0.4), 1.5), _messing, 0.6, h: 0.5);
    }
    final p = Path()
      ..moveTo(-9.6, -1.4)
      ..quadraticBezierTo(-6, -4.2, 0, -4.2)
      ..quadraticBezierTo(6, -4.2, 9.6, -1.4)
      ..quadraticBezierTo(9.8, 0.4, 8.4, 0.5)
      ..quadraticBezierTo(5, -1.5, 0, -1.5)
      ..quadraticBezierTo(-5, -1.5, -8.4, 0.5)
      ..quadraticBezierTo(-9.8, 0.4, -9.6, -1.4)
      ..close();
    s.koerper(p, f, h: 1, glanz: 0.24);
    for (var i = -7; i <= 7; i++) {
      final x = i * 1.05, y = -3.7 + (x * x) * 0.024;
      s.strich(Offset(x - 0.3, y), Offset(x + 0.3, y), const Color(0xCCE0C49A), 0.16);
      s.strich(Offset(x - 0.3, y + 1.8), Offset(x + 0.3, y + 1.8), const Color(0xCCE0C49A), 0.16);
    }
  }),
  // Ein Stück Reißverschluss, halb offen.
  'reissverschluss': Fundstueck(28, 6, (s) {
    final f = s.wahl(const Color(0xFF3A2430));
    s.koerper(eckPfad(Offset.zero, 27, 4.6, 0.3), f, h: 0.3, glanz: 0.08);
    s.c.drawPath(vieleck(const [Offset(13.4, -1.3), Offset(2.6, 0), Offset(13.4, 1.3)]), Paint()..color = ton(f, -0.6));
    for (var i = 0; i < 38; i++) {
      final x = -13.0 + i * 0.7, offen = x > 2.6 ? (x - 2.6) * 0.115 : 0.0;
      for (final v in const [-1.0, 1.0]) {
        s.metall(eckPfad(Offset(x + (v > 0 ? 0.35 : 0), v * (0.32 + offen)), 0.42, 0.9, 0.1), _messing, h: 0.05, kante: 0);
      }
    }
    s.metall(eckPfad(const Offset(2.2, 0), 2.6, 2.7, 0.7), _messing, h: 0.5);
    s.metall(gedreht(eckPfad(const Offset(2.6, 0), 4.6, 1.3, 0.6), 0.5, const Offset(2.4, 0.4)), ton(_messing, 0.15), h: 0.6);
  }),
  // Schlossblech einer Lade, mit Schlüsselloch.
  'schlossblech': Fundstueck(8, 11, (s) {
    final f = s.wahl(_messing);
    final p = Path()
      ..moveTo(0, -5.2)
      ..quadraticBezierTo(1.4, -3.9, 3.2, -4)
      ..quadraticBezierTo(2.6, -1.6, 3.5, 0)
      ..quadraticBezierTo(2.6, 1.6, 3.2, 4)
      ..quadraticBezierTo(1.4, 3.9, 0, 5.2)
      ..quadraticBezierTo(-1.4, 3.9, -3.2, 4)
      ..quadraticBezierTo(-2.6, 1.6, -3.5, 0)
      ..quadraticBezierTo(-2.6, -1.6, -3.2, -4)
      ..quadraticBezierTo(-1.4, -3.9, 0, -5.2)
      ..close();
    s.metall(p, f, h: 0.4);
    for (final y in const [-3.6, 3.6]) {
      s.kreis(Offset(0, y), 0.42, ton(f, -0.5));
      s.strich(Offset(-0.26, y - 0.1), Offset(0.26, y + 0.1), const Color(0xAAFFF0C8), 0.12);
    }
    s.kreis(const Offset(0, -0.7), 0.95, const Color(0xFF0C0806));
    s.c.drawPath(vieleck(const [Offset(-0.4, -0.4), Offset(0.4, -0.4), Offset(0.72, 2), Offset(-0.72, 2)]), Paint()..color = const Color(0xFF0C0806));
    s.linie(kreisPfad(const Offset(0, -0.7), 1.1), ton(f, 0.4), 0.14);
  }),
  // Zwei Steckdosen in einer Blende, wie man sie in Amerika hat.
  'steckdose': Fundstueck(9, 14, (s) {
    final f = s.wahl(const Color(0xFFE9DFC6));
    s.koerper(eckPfad(Offset.zero, 8.4, 13.4, 0.9), f, h: 0.4, glanz: 0.3);
    s.linie(eckPfad(Offset.zero, 7.4, 12.4, 0.6), ton(f, -0.22), 0.14);
    for (final y in const [-3.2, 3.2]) {
      s.koerper(eckPfad(Offset(0, y), 5.6, 4.7, 1.8), ton(f, 0.16), h: 0.12, glanz: 0.3);
      for (final x in const [-1.1, 1.1]) {
        s.koerper(eckPfad(Offset(x, y - 0.6), 0.5, 1.7, 0.1), const Color(0xFF17130F), h: 0, glanz: 0);
      }
      s.kreis(Offset(0, y + 1.3), 0.5, const Color(0xFF17130F));
    }
    s.metall(kreisPfad(Offset.zero, 0.55), _stahl, h: 0.1);
  }),
  // Rückseite einer Jukebox: Pressholz mit Lüftungslöchern, am Rand leuchten die Röhren.
  'jukebox': Fundstueck(30, 38, (s) {
    final f = s.wahl(const Color(0xFF6A4530));
    Path bogen(double rand) => Path()
      ..moveTo(-15 + rand, 19)
      ..lineTo(-15 + rand, -5)
      ..arcToPoint(Offset(15 - rand, -5), radius: Radius.circular(15 - rand))
      ..lineTo(15 - rand, 19)
      ..close();
    s.hauch(const Offset(0, -4), 21, const Color(0x44FF5AA8));
    s.koerper(bogen(0), const Color(0xFF2A1A20), h: 2.2);
    for (final (rand, farbe, breit) in const [(1.1, Color(0xFFFF7AB8), 1.1), (1.1, Color(0xFFFFE3F0), 0.4), (2.7, Color(0xFFFFB04A), 0.8), (2.7, Color(0xFFFFF0CC), 0.3)]) {
      s.linie(bogen(rand), farbe, breit);
    }
    s.koerper(bogen(3.8), f, h: 0.4, glanz: 0.06);
    s.koernung(bogen(3.8), 900, const Color(0x33FFE0B8), const Color(0x44180C06), r: 0.12);
    // Aus den Schlitzen kommt warmes Licht.
    for (var i = 0; i < 6; i++) {
      final p = eckPfad(Offset(0, -9.0 + i * 2), 13, 0.8, 0.4);
      s.c.drawPath(p, Paint()..color = const Color(0xAAFFB65A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
      s.c.drawPath(p, Paint()..color = const Color(0xFFFFD794));
    }
    s.metall(eckPfad(const Offset(0, 9), 9, 6, 0.4), _stahl, h: 0.3);
    for (final o in const [Offset(-3.6, 7), Offset(3.6, 7), Offset(-3.6, 11), Offset(3.6, 11)]) {
      s.kreis(o, 0.4, const Color(0xFF3A3E44));
    }
    s.koerper(kreisPfad(const Offset(2, 9), 1.1), const Color(0xFF15120F), h: 0);
  }),
};
