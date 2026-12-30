part of 'fundstuecke.dart';

/// Taschen, wie man sie hinstellt: von vorn, die Griffe oben. Dazu, was darin steckt.
final Map<String, Fundstueck> _taschen = {
  // Die braune Tasche einer Apothekerin: breiter Boden, Bügel aus Messing, zwei runde Ledergriffe.
  'apothekertasche': Fundstueck(17, 15, (s) {
    final f = s.wahl(const Color(0xFF7A4A2A));
    for (final (y, k) in const [(-0.5, 0.92), (0.4, 1.0)]) {
      s.strang(Path()..moveTo(-3.6 * k, -2.6 + y)..cubicTo(-3.6 * k, -7.8 + y, 3.6 * k, -7.8 + y, 3.6 * k, -2.6 + y), ton(f, y < 0 ? -0.45 : -0.2), 0.9);
    }
    final leib = Path()
      ..moveTo(-6.2, -2.8)
      ..quadraticBezierTo(0, -3.8, 6.2, -2.8)
      ..cubicTo(7.4, 0.4, 8.2, 4, 8, 6.6)
      ..quadraticBezierTo(0, 7.6, -8, 6.6)
      ..cubicTo(-8.2, 4, -7.4, 0.4, -6.2, -2.8)
      ..close();
    s.koerper(leib, f, h: 1.2, glanz: 0.35, tief: 0.4);
    s.c
      ..save()
      ..clipPath(leib);
    // Falten an den Seiten, vom vielen Hinstellen.
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(5.2 * x, -2)..quadraticBezierTo(4.6 * x, 2, 6 * x, 6.8), ton(f, -0.4).withValues(alpha: 0.7), 0.4);
      s.linie(Path()..moveTo(4.6 * x, -1)..quadraticBezierTo(4 * x, 2.4, 5.2 * x, 6.8), ton(f, 0.3).withValues(alpha: 0.35), 0.4);
    }
    s.c.restore();
    s.metall(Path()..moveTo(-6.6, -3.2)..quadraticBezierTo(0, -4.4, 6.6, -3.2)..lineTo(6.5, -2.1)..quadraticBezierTo(0, -3.2, -6.5, -2.1)..close(), _messing, h: 0.35);
    s.metall(eckPfad(const Offset(0, -2.4), 2.2, 1.7, 0.3), ton(_messing, 0.15), h: 0.35);
    s.kreis(const Offset(0, -2.2), 0.3, const Color(0xFF4A3414));
    // Ein kleines Kreuz aus hellem Leder.
    s.koerper(vieleck(const [Offset(-0.6, 0.8), Offset(0.6, 0.8), Offset(0.6, 2), Offset(1.8, 2), Offset(1.8, 3.2), Offset(0.6, 3.2), Offset(0.6, 4.4), Offset(-0.6, 4.4), Offset(-0.6, 3.2), Offset(-1.8, 3.2), Offset(-1.8, 2), Offset(-0.6, 2)]), const Color(0xFFE6D2AC), h: 0.15);
    for (final x in const [-6.6, 6.6]) {
      s.kreis(Offset(x, 6.7), 0.5, ton(_messing, -0.2));
    }
  }, deckt: true),
  // Grauer Filz, von Hand genäht, ein kurzer Henkel.
  'filztasche': Fundstueck(15, 13, (s) {
    final f = s.wahl(const Color(0xFF7C8288));
    s.strang(Path()..moveTo(-2.6, -3.4)..cubicTo(-2.4, -6.8, 2.4, -6.8, 2.6, -3.4), ton(f, -0.25), 1.3, glanz: false);
    final p = Path()
      ..moveTo(-7, -3.8)
      ..quadraticBezierTo(0, -4.3, 7, -3.8)
      ..lineTo(6.6, 5.4)
      ..quadraticBezierTo(0, 6.4, -6.6, 5.4)
      ..close();
    s.koerper(p, f, h: 0.9, glanz: 0.04, tief: 0.25);
    s.c
      ..save()
      ..clipPath(p);
    // Filz ist ein einziges Gewirr.
    for (var i = 0; i < 260; i++) {
      final o = Offset(s.z.zwischen(-7, 7), s.z.zwischen(-4.2, 6)), w = s.z.zwischen(0, math.pi);
      s.strich(o, o + Offset.fromDirection(w, s.z.zwischen(0.3, 0.9)), ton(f, s.z.zwischen(-0.3, 0.35)).withValues(alpha: 0.4), 0.07);
    }
    s.c.restore();
    // Die Klappe mit einem Holzknopf und groben Stichen.
    final klappe = Path()
      ..moveTo(-7.1, -4)
      ..quadraticBezierTo(0, -4.5, 7.1, -4)
      ..quadraticBezierTo(5.6, 0.2, 0, 1.4)
      ..quadraticBezierTo(-5.6, 0.2, -7.1, -4)
      ..close();
    s.koerper(klappe, ton(f, 0.1), h: 0.35, glanz: 0.04);
    for (var i = 0; i < 15; i++) {
      final a = -1.0 + i / 7, o = Offset(a * 5.9, 0.7 - 3.9 * a * a);
      s.strich(o, o + Offset(0.42, -0.42 * a), const Color(0xFFE0B04A), 0.16);
    }
    s.koerper(kreisPfad(const Offset(0, 0.4), 0.9), const Color(0xFF9A6A3A), h: 0.3, glanz: 0.3);
    s.kreis(const Offset(-0.25, 0.4), 0.14, const Color(0xFF3A2412));
    s.kreis(const Offset(0.25, 0.4), 0.14, const Color(0xFF3A2412));
  }, deckt: true),
  // Schwarze Ledermappe ohne Griff und ohne Gurt, alles rechtwinklig.
  'ledermappe': Fundstueck(17, 12, (s) {
    final f = s.wahl(const Color(0xFF2E2B33));
    s.papier(eckPfad(const Offset(0.3, -5), 14.4, 2.4, 0.1), const Color(0xFFF3EEDF), h: 0.2);
    s.koerper(eckPfad(const Offset(0, 0.6), 16.4, 10.6, 0.5), f, h: 0.8, glanz: 0.4);
    s.linie(eckPfad(const Offset(0, 0.6), 15.6, 9.8, 0.4), ton(f, 0.3), 0.12);
    s.koerper(Path()..moveTo(-8.2, -4.7)..lineTo(8.2, -4.7)..lineTo(8.2, -1)..quadraticBezierTo(0, 0.6, -8.2, -1)..close(), ton(f, 0.08), h: 0.3, glanz: 0.45);
    s.metall(eckPfad(const Offset(0, -0.4), 2.6, 1.5, 0.25), _silber, h: 0.3);
    s.strich(const Offset(-0.8, -0.4), const Offset(0.8, -0.4), const Color(0xFF5A5E64), 0.2);
  }, deckt: true),
  // Bunter Rucksack mit zwei Polstern, eine Tasche vorn, daran ein gelber Zettel.
  'rucksack': Fundstueck(14, 17, (s) {
    final f = s.wahl(const Color(0xFF2F7F86));
    for (final x in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(3.4 * x, -5.4)..cubicTo(7.6 * x, -5, 7.4 * x, 4, 5.4 * x, 6.4), ton(f, -0.35), 1.5, glanz: false);
    }
    s.strang(Path()..moveTo(-1.5, -6.8)..cubicTo(-1.4, -8.6, 1.4, -8.6, 1.5, -6.8), ton(f, -0.4), 0.7);
    final p = Path()
      ..moveTo(-5.6, 7)
      ..cubicTo(-6.4, 0, -6, -7.2, 0, -7.2)
      ..cubicTo(6, -7.2, 6.4, 0, 5.6, 7)
      ..quadraticBezierTo(0, 8, -5.6, 7)
      ..close();
    s.koerper(p, f, h: 1.1, glanz: 0.18, tief: 0.35);
    s.linie(Path()..moveTo(-5.2, 0)..cubicTo(-4.6, -5.8, 4.6, -5.8, 5.2, 0), ton(f, -0.4), 0.34);
    s.metall(eckPfad(const Offset(4.6, -1.6), 0.6, 1.5, 0.2), _silber, h: 0.2);
    s.koerper(eckPfad(const Offset(0, 3.8), 8.4, 5.6, 1), ton(f, 0.12), h: 0.5, glanz: 0.15);
    s.linie(Path()..moveTo(-3.8, 2)..lineTo(3.8, 2), ton(f, -0.4), 0.3);
    s.koerper(gedreht(eckPfad(Offset.zero, 2.8, 2.6, 0.1), 0.12, const Offset(1.4, 4.4)), const Color(0xFFF3CF4A), h: 0.2);
    s.linie(Path()..moveTo(0.5, 4)..lineTo(2.3, 4.2)..moveTo(0.4, 4.8)..lineTo(1.8, 5), const Color(0xFF5A4A1A), 0.16);
  }, deckt: true),
  // Ein Beutel aus lauter Perlen, an einer dünnen Kette.
  'perlenbeutel': Fundstueck(13, 15, (s) {
    final f = s.wahl(const Color(0xFF6E3A78));
    for (var i = 0; i <= 26; i++) {
      final a = math.pi + math.pi * i / 26, o = Offset(math.cos(a) * 3.8, -2.8 + math.sin(a) * 4.4);
      s.kreis(o + const Offset(0.1, 0.14), 0.36, const Color(0x55000000));
      s.kreis(o, 0.34, i.isEven ? _gold : ton(_gold, -0.3));
    }
    final p = Path()
      ..moveTo(-4, -2.8)
      ..quadraticBezierTo(0, -3.4, 4, -2.8)
      ..cubicTo(6.6, 0.6, 6.2, 5.6, 0, 6.6)
      ..cubicTo(-6.2, 5.6, -6.6, 0.6, -4, -2.8)
      ..close();
    s.koerper(p, ton(f, -0.25), h: 0.9, tief: 0.4);
    s.c
      ..save()
      ..clipPath(p);
    for (var y = 0; y < 14; y++) {
      for (var x = -9; x < 10; x++) {
        final o = Offset(x * 0.72 + (y.isEven ? 0 : 0.36), -2.6 + y * 0.68), muster = (x + (y ~/ 2)).abs() % 5 == 0 || (x - (y ~/ 2)).abs() % 5 == 0;
        final g = muster ? const Color(0xFFE2B75A) : ton(f, 0.1 + 0.12 * math.sin(x * 1.7 + y));
        s.kreis(o, 0.31, g);
        s.kreis(o + const Offset(-0.09, -0.1), 0.1, const Color(0xCCFFFFFF));
      }
    }
    s.c.restore();
    s.metall(Path()..moveTo(-4.4, -3.3)..quadraticBezierTo(0, -4, 4.4, -3.3)..lineTo(4.2, -2.4)..quadraticBezierTo(0, -3, -4.2, -2.4)..close(), _gold, h: 0.3);
    s.kreis(const Offset(-0.35, -3.9), 0.45, ton(_gold, 0.2));
    s.kreis(const Offset(0.4, -3.9), 0.45, ton(_gold, -0.1));
    for (final x in const [-1.2, 0.0, 1.2]) {
      s.strich(Offset(x, 6.2), Offset(x * 1.2, 7.4), _gold, 0.16);
      s.kreis(Offset(x * 1.2, 7.4), 0.3, const Color(0xFFE2B75A));
    }
  }, deckt: true),
  // Ein Kochlöffel, der schon viel gerührt hat.
  'kochloeffel': Fundstueck(4, 16, (s) {
    final f = s.wahl(const Color(0xFFC08A50));
    s.koerper(eckPfad(const Offset(0, 2.6), 1.1, 10.6, 0.5), f, h: 0.4);
    s.koerper(ovalPfad(const Offset(0, -4.8), 3.6, 5.4), f, h: 0.5, tief: 0.3);
    s.koerper(ovalPfad(const Offset(0.1, -4.8), 2.4, 4), ton(f, -0.22), h: 0);
    s.linie(Path()..moveTo(-0.2, -1.6)..lineTo(-0.1, 7), ton(f, -0.25), 0.12);
  }),
  // Eine Lupe mit Horngriff.
  'lupe': Fundstueck(9, 12, (s) {
    final f = s.wahl(const Color(0xFF5A3A22));
    s.koerper(eckPfad(const Offset(0, 4), 1.4, 5.4, 0.6), f, h: 0.4, glanz: 0.4);
    s.metall(eckPfad(const Offset(0, 1), 1.1, 1.2, 0.2), _messing, h: 0.3);
    s.glas(kreisPfad(const Offset(0, -2.6), 3.1), const Color(0xFFBFD8DC), h: 0.3);
    s.metall(Path()..addOval(Rect.fromCircle(center: const Offset(0, -2.6), radius: 3.7))..addOval(Rect.fromCircle(center: const Offset(0, -2.6), radius: 3))..fillType = PathFillType.evenOdd, _messing, h: 0.35);
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, -2.6), radius: 2.3), -2.7, 1), const Color(0xBFFFFFFF), 0.35);
  }),
};
