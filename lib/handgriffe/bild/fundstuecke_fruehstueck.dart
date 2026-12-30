part of 'fundstuecke.dart';

/// Was auf einem Tablett steht, wonach ein Fläschchen riecht und was ein Kind auf einem Schiff findet.
final Map<String, Fundstueck> _fruehstueck = {
  // Ein silbernes Tablett, schräg von oben, mit einem Deckchen aus Spitze.
  'silbertablett': Fundstueck(24, 13, (s) {
    final f = s.wahl(const Color(0xFFC4C9CE));
    for (final x in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(10.2 * x, 1)..cubicTo(12.6 * x, 0.6, 12.6 * x, 4.8, 10.2 * x, 4.4), ton(f, -0.12), 0.7);
    }
    s.metall(ovalPfad(const Offset(0, 2.7), 21.6, 7), f, h: 0.7);
    s.linie(ovalPfad(const Offset(0, 2.5), 19.6, 5.7), ton(f, -0.4), 0.2);
    s.koerper(ovalPfad(const Offset(0, 2.45), 18.6, 5.1), const Color(0xFFF6F1E4), h: 0.12, tief: 0.08);
    for (var i = 0; i < 40; i++) {
      final a = i * math.pi / 20, o = Offset(math.cos(a) * 9.1, 2.45 + math.sin(a) * 2.45);
      s.kreis(o, 0.42, const Color(0xFFF6F1E4));
      s.kreis(o, 0.14, const Color(0xFFB9B2A2));
    }
  }, deckt: true),
  // Ein weiches Ei im Becher.
  'fruehstuecksei': Fundstueck(5, 7.4, (s) {
    s.koerper(Path()..moveTo(-1.7, -0.4)..cubicTo(-1.8, -4.6, 1.8, -4.6, 1.7, -0.4)..close(), const Color(0xFFEBC9A2), h: 0.4, glanz: 0.3, tief: 0.25);
    s.hauch(const Offset(-0.6, -2.2), 0.7, const Color(0x99FFFFFF));
    final f = s.wahl(_weiss);
    s.koerper(Path()..moveTo(-2.1, -0.8)..cubicTo(-2, 1.4, -0.8, 1.7, -0.5, 2.2)..lineTo(-1.5, 3.4)..quadraticBezierTo(0, 3.9, 1.5, 3.4)..lineTo(0.5, 2.2)..cubicTo(0.8, 1.7, 2, 1.4, 2.1, -0.8)..quadraticBezierTo(0, -0.2, -2.1, -0.8)..close(), f, h: 0.4);
    s.linie(Path()..moveTo(-1.95, 0.1)..quadraticBezierTo(0, 0.7, 1.95, 0.1), _blau, 0.22);
  }),
  // Drei Scheiben trockenes Brot, der Größe nach.
  'brotscheiben': Fundstueck(14, 7, (s) {
    for (final (x, k) in const [(-4.1, 1.12), (0.5, 0.92), (4.3, 0.72)]) {
      s.c
        ..save()
        ..translate(x, 3.1 - 2.8 * k)
        ..scale(k);
      final p = Path()
        ..moveTo(-2.2, 2.8)
        ..lineTo(-2.2, -0.8)
        ..cubicTo(-3.4, -3.4, 3.4, -3.4, 2.2, -0.8)
        ..lineTo(2.2, 2.8)
        ..close();
      s.koerper(p, const Color(0xFFA0642E), h: 0.4);
      s.c.save();
      s.c.scale(0.84);
      s.koerper(p, const Color(0xFFEBCF9C), h: 0, kante: 0.05, tief: 0.12);
      s.c.restore();
      for (var i = 0; i < 9; i++) {
        s.kreis(Offset(s.z.zwischen(-1.5, 1.5), s.z.zwischen(-1.9, 2)), s.z.zwischen(0.08, 0.22), const Color(0x88B98A4C));
      }
      s.c.restore();
    }
  }),
  // Ein Veilchen in einem Eierbecher.
  'veilchenbecher': Fundstueck(6, 9, (s) {
    const gruen = Color(0xFF4F7A3E), lila = Color(0xFF6B4BB0);
    s.linie(Path()..moveTo(0, 0.6)..quadraticBezierTo(-0.4, -1.4, 0.5, -2.6), gruen, 0.3);
    s.koerper(Path()..moveTo(0, 0.6)..cubicTo(-3.4, 0.2, -3, -2.6, -1.8, -2.4)..cubicTo(-1.2, -1.6, -0.4, -0.6, 0, 0.6)..close(), gruen, h: 0.2);
    s.koerper(Path()..moveTo(0.1, 0.6)..cubicTo(3, 0.6, 3.2, -1.4, 2.3, -1.7)..cubicTo(1.4, -1.2, 0.6, -0.4, 0.1, 0.6)..close(), ton(gruen, 0.1), h: 0.2);
    for (final (w, l) in const [(-2.3, 1.7), (-0.85, 1.7), (2.9, 1.4), (0.25, 1.4), (1.57, 1.9)]) {
      final o = const Offset(0.6, -3) + Offset.fromDirection(w, l * 0.55);
      s.koerper(gedreht(ovalPfad(Offset.zero, l, 1.25), w, o), ton(lila, w == 1.57 ? 0.16 : 0.02), h: 0.15, tief: 0.2);
    }
    s.kreis(const Offset(0.6, -2.9), 0.32, const Color(0xFFF2C94C));
    final f = s.wahl(_weiss);
    s.koerper(Path()..moveTo(-2.1, 0.2)..cubicTo(-2, 2.2, -0.8, 2.5, -0.5, 3)..lineTo(-1.5, 4.2)..quadraticBezierTo(0, 4.7, 1.5, 4.2)..lineTo(0.5, 3)..cubicTo(0.8, 2.5, 2, 2.2, 2.1, 0.2)..quadraticBezierTo(0, 0.8, -2.1, 0.2)..close(), f, h: 0.4);
    s.linie(Path()..moveTo(-1.95, 1)..quadraticBezierTo(0, 1.6, 1.95, 1), _blau, 0.22);
  }),
  // Ein roter Apfel mit einem Blatt.
  'apfel': Fundstueck(7, 8, (s) {
    final f = s.wahl(const Color(0xFFC63B2C));
    s.strang(Path()..moveTo(0, -1.8)..quadraticBezierTo(0.1, -3.2, 0.8, -3.8), const Color(0xFF5A3A1E), 0.4);
    s.koerper(Path()..moveTo(0.5, -2.7)..quadraticBezierTo(2, -4.2, 3.4, -3)..quadraticBezierTo(2, -1.8, 0.5, -2.7)..close(), const Color(0xFF5B8A3A), h: 0.2);
    final p = Path()
      ..moveTo(0, -1.9)
      ..cubicTo(-1.4, -3.1, -3.6, -2.2, -3.4, 0.4)
      ..cubicTo(-3.2, 3, -1.4, 4, 0, 3.4)
      ..cubicTo(1.4, 4, 3.2, 3, 3.4, 0.4)
      ..cubicTo(3.6, -2.2, 1.4, -3.1, 0, -1.9)
      ..close();
    s.koerper(p, f, h: 0.5, glanz: 0.35, tief: 0.35);
    s.c
      ..save()
      ..clipPath(p);
    s.hauch(const Offset(1.6, 1.4), 2, const Color(0x77F2B84C));
    for (var i = 0; i < 16; i++) {
      s.kreis(Offset(s.z.zwischen(-3, 3), s.z.zwischen(-2, 3.4)), 0.08, const Color(0xAAF6D9A0));
    }
    s.c.restore();
    s.hauch(const Offset(-1.6, -0.7), 0.9, const Color(0xBFFFFFFF));
  }),
  // Ein Becher so groß wie ein Eimer.
  'riesenbecher': Fundstueck(12, 10, (s) {
    final f = s.wahl(const Color(0xFF4C6B7A));
    s.strang(Path()..moveTo(3.4, -2.6)..cubicTo(7.4, -3.4, 7, 3.4, 3.2, 2.4), ton(f, -0.2), 1.2);
    s.koerper(Path()..moveTo(-4.4, -3.8)..lineTo(-4, 4)..quadraticBezierTo(0, 5.2, 4, 4)..lineTo(4.4, -3.8)..close(), f, h: 0.8, glanz: 0.3, tief: 0.35);
    s.koerper(ovalPfad(const Offset(0, -3.8), 8.8, 2), ton(f, 0.2), h: 0.1);
    s.koerper(ovalPfad(const Offset(0, -3.6), 7.8, 1.5), const Color(0xFF7A431C), h: 0, glanz: 0.25);
    for (final y in const [-1.4, 2.6]) {
      s.linie(Path()..moveTo(-4.25, y)..quadraticBezierTo(0, y + 1.1, 4.25, y), const Color(0xFFE9DFC4), 0.34);
    }
    s.kreis(const Offset(-2.6, 0.7), 0.5, const Color(0xFF22323A));
    s.kreis(const Offset(-2.75, 0.55), 0.18, const Color(0x66FFFFFF));
  }, deckt: true),
  // Schwarzer Kaffee in einer Tasse ohne Schnörkel.
  'kaffeetasse': Fundstueck(9, 6.4, (s) {
    final f = s.wahl(const Color(0xFF7A2F2A));
    s.koerper(ovalPfad(const Offset(0, 2.6), 9, 1.1), ton(f, 0.05), h: 0.3);
    s.linie(Path()..moveTo(2.4, -1.6)..lineTo(4.3, -1.5)..quadraticBezierTo(4.4, 1, 2.3, 1.1), ton(f, -0.2), 0.62);
    s.koerper(Path()..moveTo(-2.9, -2.6)..lineTo(-2.5, 1.7)..quadraticBezierTo(-2.4, 2.5, -1.6, 2.5)..lineTo(1.6, 2.5)..quadraticBezierTo(2.4, 2.5, 2.5, 1.7)..lineTo(2.9, -2.6)..close(), f, h: 0.4, glanz: 0.35);
    s.koerper(ovalPfad(const Offset(0, -2.6), 5.8, 1.2), ton(f, 0.25), h: 0);
    s.koerper(ovalPfad(const Offset(0, -2.5), 5, 0.85), const Color(0xFF1E120B), h: 0, glanz: 0.3, kante: 0.1);
    s.hauch(const Offset(-1.6, -0.2), 0.8, const Color(0x55FFFFFF));
  }),
  // Eine gefaltete Zeitung mit einem Pferd darauf.
  'rennzeitung': Fundstueck(11, 7, (s) {
    s.papier(gedreht(eckPfad(Offset.zero, 10.4, 6.2, 0.1), -0.05), const Color(0xFFEFE3C6), h: 0.35);
    s.schrift(const Rect.fromLTWH(-4.6, -2.4, 9, 1), 1, const Color(0xFF33291E), breite: 0.5, gedruckt: true);
    s.schrift(const Rect.fromLTWH(1, -0.9, 3.6, 3.2), 5, const Color(0xFF5A4C3A), gedruckt: true);
    s.koerper(eckPfad(const Offset(-2, 0.7), 4.8, 3.2, 0.1), const Color(0xFFCDBB92), h: 0);
    // Ein Pferd im Galopp, so gut man es in Holz schneiden kann.
    const t = Color(0xFF3A2C1E);
    s.koerper(ovalPfad(const Offset(-2.1, 0.5), 2.3, 0.95), t, h: 0);
    s.linie(Path()..moveTo(-1.2, 0.2)..lineTo(-0.4, -0.5)..lineTo(0.1, -0.3), t, 0.5);
    s.linie(Path()..moveTo(-3.1, 0.8)..lineTo(-3.9, 1.7)..moveTo(-2.8, 0.9)..lineTo(-3.2, 1.9)..moveTo(-1.3, 0.8)..lineTo(-0.4, 1.5)..moveTo(-1.5, 0.9)..lineTo(-0.9, 1.9), t, 0.24);
    s.linie(Path()..moveTo(-3.2, 0.2)..quadraticBezierTo(-4, 0, -4.2, 0.5), t, 0.26);
    s.linie(ovalPfad(const Offset(2.8, 1.6), 3.2, 1), const Color(0xFF2F5D8A), 0.2);
  }, deckt: true),
  // Ein gelbes Maßband, halb ausgezogen.
  'massband': Fundstueck(13, 8, (s) {
    final f = s.wahl(const Color(0xFFF0C02E));
    s.koerper(vieleck(const [Offset(1, 1.7), Offset(6.4, 1.7), Offset(6.4, 3.4), Offset(1, 3.4)]), ton(f, 0.25), h: 0.3);
    for (var i = 0; i < 10; i++) {
      s.strich(Offset(1.6 + i * 0.5, 1.75), Offset(1.6 + i * 0.5, i % 5 == 0 ? 2.8 : 2.3), const Color(0xFF2A241A), 0.12);
    }
    s.metall(eckPfad(const Offset(6.3, 2.7), 0.5, 2.2, 0.1), _stahl, h: 0.2);
    s.koerper(eckPfad(const Offset(-2.2, 0), 7.4, 7, 1.6), f, h: 0.8, glanz: 0.35);
    s.koerper(kreisPfad(const Offset(-2.2, -0.1), 2.3), const Color(0xFF2B2A2E), h: 0.2, glanz: 0.3);
    s.metall(kreisPfad(const Offset(-2.2, -0.1), 0.6), _stahl, h: 0.2);
    s.koerper(eckPfad(const Offset(0.6, -3.2), 1.6, 1, 0.3), const Color(0xFF2B2A2E), h: 0.3);
  }, deckt: true),
  // Rote Folie, in Quadrate geschnitten, durch die man hindurchsieht.
  'rotfolie': Fundstueck(10, 9, (s) {
    for (final (o, w) in const [(Offset(-1.6, 0.9), -0.3), (Offset(1.5, 0.6), 0.22), (Offset(0.1, -1.2), 0.02)]) {
      final p = gedreht(eckPfad(Offset.zero, 5.6, 5.6, 0.1), w, o);
      s.schatten(p, h: 0.2, staerke: 0.3);
      s.c.drawPath(p, Paint()..color = const Color(0xB3E0364A));
      s.linie(p, const Color(0x99FF9AA4), 0.14);
      s.linie(gedreht(Path()..moveTo(-2.2, 1.6)..lineTo(0.4, -2.2)..moveTo(-1.4, 2)..lineTo(0.9, -1.4), w, o), const Color(0x66FFFFFF), 0.3);
    }
  }),
  // Ein Samtbeutel, oben zugezogen.
  'samtbeutel': Fundstueck(10, 12, (s) {
    final f = s.wahl(const Color(0xFF3C3A78));
    s.koerper(Path()..moveTo(-2.4, -2.6)..quadraticBezierTo(-3.8, -4.8, -2.8, -5.4)..quadraticBezierTo(-1.4, -4.8, 0, -5.6)..quadraticBezierTo(1.4, -4.8, 2.8, -5.4)..quadraticBezierTo(3.8, -4.8, 2.4, -2.6)..close(), ton(f, 0.12), h: 0.4);
    s.koerper(Path()..moveTo(-2.2, -2.6)..cubicTo(-6.4, 1, -5.4, 5.6, 0, 5.8)..cubicTo(5.4, 5.6, 6.4, 1, 2.2, -2.6)..close(), f, h: 0.8, glanz: 0.12, tief: 0.4);
    for (final x in const [-1.4, 0.0, 1.4]) {
      s.linie(Path()..moveTo(x, -2.2)..quadraticBezierTo(x * 2, 0, x * 2.1, 2.6), ton(f, -0.4).withValues(alpha: 0.6), 0.3);
    }
    s.strang(Path()..moveTo(-2.5, -2.5)..quadraticBezierTo(0, -1.8, 2.5, -2.5), _gold, 0.5);
    s.linie(Path()..moveTo(1.6, -2.2)..quadraticBezierTo(3.4, -1, 3, 1)..moveTo(1.6, -2.2)..quadraticBezierTo(2, -0.6, 1.5, 0.6), _gold, 0.3);
    s.kreis(const Offset(3, 1.2), 0.45, _gold);
    s.kreis(const Offset(1.5, 0.8), 0.45, _gold);
  }, deckt: true),
  // Ein bauchiges Fläschchen Öl mit Korken.
  'oelflasche': Fundstueck(9, 12, (s) {
    final f = s.wahl(const Color(0xFFD9A93A));
    final leib = Path()
      ..moveTo(-1.1, -4.2)
      ..lineTo(-1.1, -2.4)
      ..cubicTo(-4.2, -1.4, -4.4, 0.6, -4.2, 4.4)
      ..quadraticBezierTo(-4.2, 5.6, -3, 5.6)
      ..lineTo(3, 5.6)
      ..quadraticBezierTo(4.2, 5.6, 4.2, 4.4)
      ..cubicTo(4.4, 0.6, 4.2, -1.4, 1.1, -2.4)
      ..lineTo(1.1, -4.2)
      ..close();
    s.koerper(eckPfad(const Offset(0, -4.9), 1.9, 2, 0.3), const Color(0xFFB98F5E), h: 0.3);
    s.glas(leib, const Color(0xFFDDE8E4), h: 0.5, dichte: 0.55);
    s.c
      ..save()
      ..clipPath(leib);
    s.koerper(Path()..moveTo(-5, 0.2)..quadraticBezierTo(0, 0.9, 5, 0.2)..lineTo(5, 6)..lineTo(-5, 6)..close(), f, h: 0, glanz: 0.4, tief: 0.3);
    s.koerper(ovalPfad(const Offset(0, 0.4), 8.2, 0.9), ton(f, 0.3), h: 0, kante: 0.06);
    s.c.restore();
    s.metall(eckPfad(const Offset(0, -4.1), 2.7, 0.7, 0.3), const Color(0xFFDDE8E4), h: 0.2);
    s.papier(eckPfad(const Offset(0.4, 3), 4, 2.6, 0.2), _papierton, h: 0.1, fasern: 14);
    s.schrift(const Rect.fromLTRB(-1.2, 2.3, 2, 3.8), 2, _druck, breite: 0.14);
    s.linie(Path()..moveTo(-3.3, 0)..quadraticBezierTo(-3.5, 2, -3.3, 4.4), const Color(0xAAFFFFFF), 0.45);
  }, deckt: true),
  // Ein Taschentuch mit einem gelben Tropfen darin.
  'oeltuch': Fundstueck(12, 10, (s) {
    final f = s.wahl(const Color(0xFFF0EEE6));
    s.koerper(Path()..moveTo(-5.4, -1.6)..lineTo(-1.6, -4)..lineTo(4.4, -3.2)..lineTo(5.6, 1.4)..lineTo(2, 4.6)..lineTo(-4, 3.8)..close(), f, h: 0.5, tief: 0.2);
    for (final (a, b) in const [(Offset(-5.4, -1.6), Offset(1, 0.4)), (Offset(4.4, -3.2), Offset(-1, 1)), (Offset(-4, 3.8), Offset(0.4, -0.2)), (Offset(5.6, 1.4), Offset(0.6, 0.6))]) {
      s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2 + 0.5, (a.dy + b.dy) / 2 - 0.4, b.dx, b.dy), ton(f, -0.25).withValues(alpha: 0.7), 0.3);
    }
    s.linie(Path()..moveTo(-4.7, -1.4)..lineTo(-1.4, -3.4)..lineTo(3.9, -2.7), const Color(0xAA5A7A9A), 0.22);
    s.koerper(s.klecks(const Offset(0.4, 0.4), 2, 1.6), const Color(0xCCF0D048), h: 0, kante: 0);
    s.hauch(const Offset(0, 0), 0.9, const Color(0x99FFF6B0));
  }, deckt: true),
  // Zwei Oliven am Zweig.
  'olive': Fundstueck(9, 8, (s) {
    s.linie(Path()..moveTo(-3.8, -2.8)..quadraticBezierTo(0, -3.6, 3.8, -1.6), const Color(0xFF6A5A3A), 0.34);
    for (final (o, w) in const [(Offset(-2.4, -3.2), -0.5), (Offset(0.6, -3.5), 0.3), (Offset(3, -2.8), -0.2), (Offset(3.4, -0.6), 0.9)]) {
      s.koerper(gedreht(ovalPfad(Offset.zero, 3, 0.9), w, o), const Color(0xFF7F9470), h: 0.15);
    }
    for (final (o, f) in const [(Offset(-1.6, 1.2), Color(0xFF7D8A2E)), (Offset(1.7, 1.7), Color(0xFF4E4468))]) {
      s.koerper(gedreht(ovalPfad(Offset.zero, 2.8, 3.8), 0.2, o), f, h: 0.45, glanz: 0.4, tief: 0.3);
      s.hauch(o + const Offset(-0.5, -0.8), 0.55, const Color(0xB3FFFFFF));
    }
  }),
  // Eine halbe Zitrone vor einer ganzen.
  'zitrone': Fundstueck(10, 8, (s) {
    const gelb = Color(0xFFF2CC35);
    s.koerper(gedreht(Path()..moveTo(-4, 0)..cubicTo(-3.2, -0.8, -2.6, -2.7, 0, -2.7)..cubicTo(2.6, -2.7, 3.2, -0.8, 4, 0)..cubicTo(3.2, 0.8, 2.6, 2.7, 0, 2.7)..cubicTo(-2.6, 2.7, -3.2, 0.8, -4, 0)..close(), -0.3, const Offset(-0.8, -0.9)), gelb, h: 0.5, glanz: 0.3);
    const m = Offset(1.9, 1.2);
    s.koerper(kreisPfad(m, 2.7), gelb, h: 0.4);
    s.kreis(m, 2.4, const Color(0xFFFBF3D2));
    for (var i = 0; i < 9; i++) {
      final w = i * math.pi * 2 / 9;
      s.koerper(Path()..moveTo(m.dx + math.cos(w) * 0.3, m.dy + math.sin(w) * 0.3)..lineTo(m.dx + math.cos(w - 0.27) * 2, m.dy + math.sin(w - 0.27) * 2)..quadraticBezierTo(m.dx + math.cos(w) * 2.3, m.dy + math.sin(w) * 2.3, m.dx + math.cos(w + 0.27) * 2, m.dy + math.sin(w + 0.27) * 2)..close(), const Color(0xFFF5DB62), h: 0, kante: 0.06);
    }
  }),
  // Ein Glas Honig mit Stoffhaube und Löffel.
  'honigglas': Fundstueck(8, 9, (s) {
    s.koerper(eckPfad(const Offset(0, 1), 6.4, 6.4, 1.2), const Color(0xFFD98A1E), h: 0.5, glanz: 0.45, tief: 0.35);
    s.hauch(const Offset(-1.6, 0.4), 1.2, const Color(0x99FFE9A8));
    s.koerper(eckPfad(const Offset(0, 1.4), 4.2, 2.8, 0.3), const Color(0xFFF6EBCB), h: 0.15);
    // Eine Biene, von der Seite.
    s.koerper(ovalPfad(const Offset(-0.7, 0.7), 0.9, 1.1), const Color(0x99B8C8D0), h: 0);
    s.koerper(ovalPfad(const Offset(0, 1.5), 2, 1.2), const Color(0xFFE9B02C), h: 0.1);
    for (final x in const [-0.3, 0.35]) {
      s.strich(Offset(x, 1), Offset(x, 2), const Color(0xFF2B2118), 0.3);
    }
    s.koerper(Path()..moveTo(-3.4, -2)..quadraticBezierTo(-3.9, -1.1, -3, -1)..quadraticBezierTo(0, -1.7, 3, -1)..quadraticBezierTo(3.9, -1.1, 3.4, -2)..cubicTo(3, -4.4, -3, -4.4, -3.4, -2)..close(), const Color(0xFFC24B3A), h: 0.3);
    for (final x in const [-2.0, 0.0, 2.0]) {
      s.strich(Offset(x, -3.4), Offset(x * 1.2, -1.4), const Color(0x99FFF3E0), 0.4);
    }
    s.linie(Path()..moveTo(-3.3, -1.9)..quadraticBezierTo(0, -2.6, 3.3, -1.9), const Color(0xFFE9DCC0), 0.3);
  }, deckt: true),
  // Butter auf einem Teller, darin der Abdruck einer Pfote.
  'butterstueck': Fundstueck(11, 7, (s) {
    s.koerper(ovalPfad(const Offset(0, 2), 10.6, 3), _weiss, h: 0.4);
    s.linie(ovalPfad(const Offset(0, 1.9), 9, 2.2), _blau, 0.2);
    s.koerper(vieleck(const [Offset(-3.4, -1), Offset(2.2, -1), Offset(2.2, 2), Offset(-3.4, 2)]), const Color(0xFFF2D671), h: 0.3);
    s.koerper(vieleck(const [Offset(-3.4, -1), Offset(-1.8, -2.8), Offset(3.8, -2.8), Offset(2.2, -1)]), const Color(0xFFFBE799), h: 0);
    s.koerper(vieleck(const [Offset(2.2, -1), Offset(3.8, -2.8), Offset(3.8, 0.4), Offset(2.2, 2)]), const Color(0xFFD9B24C), h: 0);
    const m = Offset(-0.6, 0.8);
    s.koerper(ovalPfad(m, 1.5, 1.1), const Color(0xFFC79A34), h: 0);
    for (final (x, y) in const [(-0.95, -0.75), (-0.35, -1.15), (0.35, -1.15), (0.95, -0.75)]) {
      s.koerper(ovalPfad(m + Offset(x, y), 0.5, 0.62), const Color(0xFFC79A34), h: 0);
    }
  }, deckt: true),
};
