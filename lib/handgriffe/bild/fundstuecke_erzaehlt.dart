part of 'fundstuecke.dart';

// Was in den langen Kapiteln beschrieben wird und bisher nur ungefähr zu sehen war.

/// Kleiner Haufen Kinderfarben für Konfetti und Buntes.
const _bunt = [Color(0xFFD9463C), Color(0xFFE9C44A), Color(0xFF3E86B8), Color(0xFF5FA45A), Color(0xFFE58AA8), Color(0xFFF4EFE2)];

/// Eine Münze, schräg von oben, für einen Stapel. [o] ist die Mitte der Oberseite.
void _stapelmuenze(Stift s, Offset o, double r, Color f) {
  final rand = Path()
    ..addOval(Rect.fromCenter(center: o + const Offset(0, 0.62), width: r * 2, height: r * 1.1))
    ..addRect(Rect.fromLTRB(o.dx - r, o.dy, o.dx + r, o.dy + 0.62));
  s.metall(rand, ton(f, -0.22), h: 0.3);
  s.metall(ovalPfad(o, r * 2, r * 1.1), f, h: 0);
  s.linie(ovalPfad(o, r * 1.56, r * 0.82), ton(f, -0.3), 0.12);
}

/// Eine Wolke wie aus dem Bilderbuch: unten flach, oben vier Bögen. [m] ist die Mitte, [b] die Breite.
Path _bilderwolke(Offset m, double b) {
  final e = b / 10;
  Offset p(double x, double y) => m + Offset(x, y) * e;
  Radius r(double x) => Radius.circular(x * e);
  return Path()
    ..moveTo(p(-3.6, 1.6).dx, p(-3.6, 1.6).dy)
    ..arcToPoint(p(-3.9, -1.2), radius: r(1.5))
    ..arcToPoint(p(-0.9, -2.7), radius: r(1.9))
    ..arcToPoint(p(2.7, -1.7), radius: r(2.1))
    ..arcToPoint(p(3.7, 1.6), radius: r(1.75))
    ..close();
}

final Map<String, Fundstueck> _erzaehlt = {
  // Der Schnitt läuft gerade, nur an einer Stelle macht er einen Hopser: Dort fehlt der Klinge ein Splitter.
  'zacken': Fundstueck(9, 3, (s) {
    final f = s.wahl(const Color(0xFF5B4A2C));
    final schnitt = Path()
      ..moveTo(-4.2, 0.3)
      ..lineTo(-0.7, 0.24)
      ..lineTo(-0.2, -0.75)
      ..lineTo(0.35, 0.55)
      ..lineTo(0.7, 0.2)
      ..lineTo(4.2, 0.1);
    s.linie(schnitt, f, 0.26);
    s.linie(schnitt.shift(const Offset(0.05, 0.24)), ton(f, 0.75).withValues(alpha: 0.6), 0.1);
  }, spur: true),
  // Von der nächsten Zeile sind nur die Köpfe der hohen Buchstaben auf dem Zettel geblieben. Unten hat die Schere sie geköpft.
  'buchstabenspitzen': Fundstueck(16, 5, (s) {
    final f = s.wahl(_tinte);
    s.c.save();
    s.c.clipRect(const Rect.fromLTRB(-8, -2.6, 8, 2.4));
    for (final (x, hoch) in const [(-5.6, 4.0), (-0.4, 4.7), (4.9, 3.6)]) {
      final o = 2.4 - hoch;
      s.linie(
        Path()
          ..moveTo(x - 0.9, 3)
          ..cubicTo(x + 0.6, 1.2, x + 1.7, o + 0.6, x + 0.9, o)
          ..cubicTo(x + 0.2, o - 0.3, x - 0.2, o + 1.6, x - 0.1, 3),
        f,
        0.52,
      );
    }
    s.c.restore();
  }, spur: true),
  // Eine Scharte in der Klinge: Der Schnitt springt ein Stück ins Papier und gleich wieder zurück.
  'scharte': Fundstueck(6, 3.4, (s) {
    final f = s.wahl(const Color(0xFF2C1A10));
    final kerbe = Path()
      ..moveTo(-1.5, 0.9)
      ..lineTo(-0.5, -1.1)
      ..lineTo(0.1, 0)
      ..lineTo(0.7, -0.5)
      ..lineTo(1.4, 0.9)
      ..close();
    s.c.drawPath(kerbe, Paint()..color = f);
    s.linie(Path()..moveTo(-1.5, 0.9)..lineTo(-0.5, -1.1)..lineTo(0.1, 0)..lineTo(0.7, -0.5)..lineTo(1.4, 0.9), const Color(0xF2FFFAEC), 0.22);
    s.strich(const Offset(-0.4, 1.3), const Offset(0.5, 1.7), const Color(0xFFE9DFC6), 0.3);
  }, spur: true, eben: true),
  // Kein Pelz, keine Faser: Im Streiflicht glänzt der Rand wie ein Fingernagel.
  'glatter_rand': Fundstueck(18, 2.4, (s) {
    final f = s.wahl(const Color(0xFFFFF8E2));
    s.c.drawRect(const Rect.fromLTRB(-8.6, -0.9, 8.6, 0.5), Paint()..shader = LinearGradient(colors: [f.withValues(alpha: 0), f, f, f.withValues(alpha: 0)], stops: const [0, 0.3, 0.7, 1]).createShader(const Rect.fromLTRB(-8.6, -0.9, 8.6, 0.5)));
    s.strich(const Offset(-7.4, 0.45), const Offset(7.4, 0.35), const Color(0xFFFFFFFF), 0.3);
    s.strich(const Offset(-7.8, 0.85), const Offset(7.8, 0.8), const Color(0x884A3420), 0.18);
  }, spur: true, eben: true),
  // Zum Abreißen, wie bei einer Briefmarke.
  'lochreihe': Fundstueck(2, 14, (s) {
    final f = s.wahl(const Color(0xFF3A2D20));
    for (var y = -6.6; y < 6.8; y += 0.66) {
      s
        ..kreis(Offset(0.07, y + 0.08), 0.24, const Color(0xAAFFFFFF))
        ..kreis(Offset(0, y), 0.22, f);
    }
  }, spur: true),
  'kreide': Fundstueck(8.4, 3, (s) {
    final f = s.wahl(const Color(0xFFF4F1E8));
    s.hauch(const Offset(2.6, 0.5), 2.2, ton(f, 0.2).withValues(alpha: 0.4));
    s.koerper(Path()..moveTo(-3.6, -1)..lineTo(2.8, -1)..quadraticBezierTo(4, -0.7, 3.6, 0.2)..quadraticBezierTo(3.3, 1, 2.5, 1)..lineTo(-3.6, 1)..quadraticBezierTo(-4, 0, -3.6, -1)..close(), f, h: 0.6, glanz: 0.05);
    s.linie(Path()..moveTo(2.8, -1)..quadraticBezierTo(2.2, 0, 2.5, 1), ton(f, -0.25), 0.12);
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(s.z.zwischen(2, 4.1), s.z.zwischen(0.7, 1.4)), s.z.zwischen(0.05, 0.13), ton(f, s.z.zwischen(-0.1, 0.2)));
    }
  }),
  'strohhalm': Fundstueck(12, 3, (s) {
    final f = s.wahl(const Color(0xFFE0BE5C));
    s.strang(Path()..moveTo(-5.4, 0.6)..lineTo(1.2, -0.2)..lineTo(5.4, -1), f, 0.62, h: 0.35);
    s.koerper(gedreht(eckPfad(Offset.zero, 0.5, 0.86, 0.2), -0.14, const Offset(1.2, -0.2)), ton(f, -0.18), h: 0.1, kante: 0.05);
    s.linie(Path()..moveTo(1.4, -0.3)..quadraticBezierTo(2.8, 0.3, 4, 1.1), ton(f, -0.12), 0.2);
    s.kreis(const Offset(5.45, -1), 0.2, ton(f, -0.6));
  }),
  'konfetti': Fundstueck(13, 10, (s) {
    for (var i = 0; i < 46; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = math.sqrt(s.z.naechste());
      final o = Offset(math.cos(w) * r * 5.8, math.sin(w) * r * 4.3), f = _bunt[i % _bunt.length];
      // Manche liegen flach, manche stehen halb auf.
      s.koerper(gedreht(ovalPfad(Offset.zero, 1.1, s.z.zwischen(0.55, 1.1)), s.z.zwischen(0, 3), o), ton(f, s.z.zwischen(-0.15, 0.1)), h: 0.14, kante: 0.05, glanz: 0.08);
    }
  }),
  'pommes': Fundstueck(10, 3, (s) {
    final f = s.wahl(const Color(0xFFE9BE52));
    final p = vieleck(const [Offset(-4.5, -0.7), Offset(3.9, -1), Offset(4.6, -0.6), Offset(4.5, 0.7), Offset(3.8, 1), Offset(-4.4, 0.9)]);
    s.koerper(p, f, h: 0.6, glanz: 0.22);
    s.c.save();
    s.c.clipPath(p);
    s
      ..hauch(const Offset(4.4, 0), 1.7, const Color(0x99A5631C))
      ..hauch(const Offset(-4.4, 0.4), 1.2, const Color(0x77A5631C))
      ..strich(const Offset(-4.4, -0.05), const Offset(4.4, -0.2), ton(f, 0.35), 0.18);
    // Druckstellen, vom Schnabel.
    for (final x in const [-1.6, -0.6, 1.9]) {
      s.linie(Path()..moveTo(x, -0.6)..quadraticBezierTo(x + 0.4, 0, x - 0.05, 0.6), ton(f, -0.42), 0.2);
    }
    s.c.restore();
  }),
  'pflaster': Fundstueck(13, 4.4, (s) {
    final f = s.wahl(const Color(0xFFDDB489)), p = eckPfad(Offset.zero, 12, 3.6, 1.7);
    s.koerper(p, f, h: 0.25, glanz: 0.1);
    for (final x in const [-4.7, -3.9, -3.1, 3.1, 3.9, 4.7]) {
      for (final y in const [-0.8, 0.0, 0.8]) {
        s.kreis(Offset(x, y), 0.15, ton(f, -0.35));
      }
    }
    s.koerper(eckPfad(Offset.zero, 4, 3, 0.3), ton(f, 0.14), h: 0.08, kante: 0.06);
    s.schrift(const Rect.fromLTRB(-1.4, -0.7, 1.7, 0.7), 1, const Color(0xFF27407E), breite: 0.24);
  }),
  'strichcode': Fundstueck(8, 6, (s) {
    final p = s.klecks(Offset.zero, 3.8, 2.8, ecken: 11, unruhe: 0.13, eckig: true);
    s.papier(p, s.wahl(const Color(0xFFF1EEE4)), fasern: 18);
    s.c.save();
    s.c.clipPath(p);
    var x = -3.1;
    while (x < 3.1) {
      final b = s.z.zwischen(0.1, 0.42);
      s.c.drawRect(Rect.fromLTWH(x, -2, b, 3.5), Paint()..color = const Color(0xF0201C1A));
      x += b + s.z.zwischen(0.12, 0.34);
    }
    s.c.restore();
  }),
  // Ein Draht als Rute, eine Schnur und ein Karpfen aus Blech, der winkt.
  'drahtangel': Fundstueck(16, 12, (s) {
    s.strang(Path()..moveTo(-7.2, 4.4)..lineTo(4.6, -4.4)..quadraticBezierTo(5.8, -5.2, 6, -4), _stahl, 0.34);
    s.linie(kreisPfad(const Offset(-7.2, 4.7), 0.6), _stahl, 0.3);
    s.linie(Path()..moveTo(6, -4)..quadraticBezierTo(6.6, -1.4, 5, 0.2), const Color(0xFFE9E1CE), 0.14);
    s.linie(Path()..moveTo(5, 0.2)..quadraticBezierTo(5.5, 1.1, 4.7, 1.2), _stahl, 0.18);
    final f = s.wahl(const Color(0xFFCB7A2E));
    s.metall(Path()..moveTo(-1.3, 1.4)..lineTo(-3, 0)..quadraticBezierTo(-2.6, 1.6, -3.1, 3.4)..close(), ton(f, -0.1), h: 0.3);
    s.metall(Path()..moveTo(-1.8, 1.7)..quadraticBezierTo(1.2, -1.2, 4.7, 1.3)..quadraticBezierTo(1.6, 4.6, -1.8, 1.7)..close(), f, h: 0.5);
    for (var i = 0; i < 3; i++) {
      s.linie(Path()..addArc(Rect.fromCircle(center: Offset(-0.4 + i * 1.1, 1.6), radius: 0.8), -1.1, 2.2), ton(f, -0.35), 0.12);
    }
    s.kreis(const Offset(3.4, 1), 0.3, const Color(0xFF1C1512));
    s.metall(Path()..moveTo(1, 3.1)..quadraticBezierTo(1.2, 5, 2.8, 5.2)..quadraticBezierTo(2.7, 3.8, 2.1, 2.9)..close(), ton(f, 0.1), h: 0.2);
  }),
  'plakette': Fundstueck(9, 9, (s) {
    final f = s.wahl(_messing);
    s.metall(kreisPfad(Offset.zero, 4.2), f, h: 0.4);
    s.linie(kreisPfad(Offset.zero, 3.6), ton(f, -0.35), 0.16);
    s.linie(kreisPfad(const Offset(0.06, 0.08), 3.6), ton(f, 0.4), 0.07);
    s.schrift(const Rect.fromLTRB(-2.2, -1.5, 2.3, 1.3), 2, ton(f, -0.6), breite: 0.24);
    for (final y in const [-2.9, 2.9]) {
      s
        ..kreis(Offset(0, y), 0.36, ton(f, -0.3))
        ..strich(Offset(-0.25, y - 0.12), Offset(0.25, y + 0.12), const Color(0xFF2A2014), 0.12);
    }
  }),
  // Aus dem Silber der eigenen Grube geprägt: ein Bergmann mit seinem Geleucht, darunter Schlägel und Eisen.
  'ausbeutetaler': Fundstueck(10, 10, (s) {
    final f = s.wahl(const Color(0xFFC9CDD2)), tief = ton(f, -0.4);
    s.metall(kreisPfad(Offset.zero, 4.8), f, h: 0.4);
    for (var i = 0; i < 72; i++) {
      final w = i * math.pi / 36, d = Offset(math.cos(w), math.sin(w));
      s.strich(d * 4.5, d * 4.76, tief, 0.09);
    }
    s.linie(kreisPfad(Offset.zero, 4.4), tief, 0.1);
    s.linie(kreisPfad(Offset.zero, 3.45), tief, 0.08);
    // Der Berg dahinter und der Boden, auf dem er steht.
    s.koerper(Path()..moveTo(-3.3, 1)..lineTo(-1.6, -0.9)..lineTo(-0.4, 0.4)..lineTo(1.5, -1.6)..lineTo(3.3, 1)..close(), ton(f, -0.1), h: 0.04, kante: 0.05, glanz: 0.3);
    s.linie(Path()..moveTo(-3.1, 1.5)..lineTo(3.1, 1.5), tief, 0.1);
    final mann = ton(f, 0.06);
    s.koerper(Path()..moveTo(-0.9, 1.45)..lineTo(-0.75, -0.6)..quadraticBezierTo(0.1, -1.2, 0.95, -0.6)..lineTo(1.1, 1.45)..lineTo(0.3, 1.45)..lineTo(0.1, 0.5)..lineTo(-0.1, 1.45)..close(), mann, h: 0.1, kante: 0.07, glanz: 0.4);
    // Der Arm, der das Geleucht hochhält.
    s.linie(Path()..moveTo(-0.6, -0.5)..lineTo(-1.5, 0)..lineTo(-2.1, -0.7), ton(f, -0.25), 0.5);
    s.linie(Path()..moveTo(-0.6, -0.55)..lineTo(-1.5, -0.05)..lineTo(-2.1, -0.75), mann, 0.34);
    s.koerper(kreisPfad(const Offset(0.1, -1.55), 0.62), mann, h: 0.1, kante: 0.06, glanz: 0.4);
    s.koerper(Path()..moveTo(-0.85, -1.75)..quadraticBezierTo(-0.6, -2.75, 0.1, -2.75)..quadraticBezierTo(0.8, -2.75, 1.05, -1.75)..close(), ton(f, -0.08), h: 0.1, kante: 0.06, glanz: 0.4);
    // Schlägel und Eisen.
    for (final v in const [-1.0, 1.0]) {
      s.strich(Offset(-0.75 * v, 3.1), Offset(0.6 * v, 1.95), tief, 0.16);
      s.koerper(eckPfad(Offset(0.62 * v, 1.98), 0.62, 0.36, 0.05), ton(f, -0.15), h: 0.05, kante: 0.05);
    }
  }),
  // Winzig, ins Silber geprägt: Lampe, Bügel, Flamme.
  'geleucht': Fundstueck(3, 4, (s) {
    final f = s.wahl(const Color(0xFFC9CDD2)), tief = ton(f, -0.5);
    s.linie(Path()..moveTo(-0.6, -0.5)..quadraticBezierTo(0, -2.1, 0.6, -0.5), tief, 0.16);
    s.koerper(eckPfad(const Offset(0, 0.75), 1.9, 1.5, 0.35), ton(f, 0.12), h: 0.14, kante: 0.1, glanz: 0.5);
    s.linie(Path()..moveTo(-0.95, 0.5)..lineTo(0.95, 0.5), tief, 0.09);
    s.koerper(Path()..moveTo(0.95, 0.35)..quadraticBezierTo(1.7, -0.3, 1.25, -1.3)..quadraticBezierTo(0.75, -0.6, 0.6, -0.1)..close(), ton(f, 0.35), h: 0.08, kante: 0.08, glanz: 0.6);
  }),
  // Ein Stück der Umschrift, im Bogen am Rand entlang. Lesen muss man es mit der Lupe.
  'umschrift': Fundstueck(9, 4, (s) {
    final f = s.wahl(const Color(0xFF6E747C)), z = MaterialZufall(41);
    for (var i = 0; i < 13; i++) {
      if (i == 4 || i == 9) continue;
      final w = -math.pi / 2 + (i - 6) * 0.105, m = Offset(math.cos(w), math.sin(w)) * 8.2 + const Offset(0, 8);
      final q = Offset(-math.sin(w), math.cos(w)), r = Offset(math.cos(w), math.sin(w));
      final a = m - q * 0.24 - r * 0.45, b = m - q * 0.24 + r * 0.45, c = m + q * 0.24 - r * 0.45, d = m + q * 0.24 + r * 0.45;
      for (final (von, bis) in [(a, b), if (z.zwischen(0, 1) > 0.3) (c, d), if (z.zwischen(0, 1) > 0.4) (b, d), if (z.zwischen(0, 1) > 0.5) (Offset.lerp(a, b, 0.5)!, Offset.lerp(c, d, 0.5)!), if (z.zwischen(0, 1) > 0.6) (a, c)]) {
        s.strich(von + const Offset(0.05, 0.07), bis + const Offset(0.05, 0.07), const Color(0x99FFFFFF), 0.13);
        s.strich(von, bis, f, 0.13);
      }
    }
  }, spur: true),
  'pappwolke': Fundstueck(13, 11, (s) {
    final f = s.wahl(const Color(0xFFD8E2EA));
    for (final (x, l) in const [(-3.4, 3.2), (-0.6, 4.2), (2.4, 3.4)]) {
      s.linie(Path()..moveTo(x, 1)..lineTo(x, 1 + l), const Color(0xFFBFB6A2), 0.1);
      s.koerper(Path()..moveTo(x, 0.4 + l)..quadraticBezierTo(x + 1, 2 + l, x, 2.2 + l)..quadraticBezierTo(x - 1, 2 + l, x, 0.4 + l)..close(), const Color(0xFF4E86B4), h: 0.2, kante: 0.06);
    }
    final wolke = _bilderwolke(const Offset(0, -0.6), 12);
    s.papier(wolke, f, h: 0.5, fasern: 30);
  }),
  'zuckerdose': Fundstueck(12, 11, (s) {
    final f = s.wahl(_silber);
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(x * 3.8, -0.6)..quadraticBezierTo(x * 6.2, -0.8, x * 5.4, 1.4)..quadraticBezierTo(x * 4.8, 2.4, x * 3.4, 2), ton(f, -0.15), 0.5);
    }
    s.metall(Path()..moveTo(-4, -1.4)..quadraticBezierTo(-4.6, 3.8, -1.6, 4.2)..lineTo(1.6, 4.2)..quadraticBezierTo(4.6, 3.8, 4, -1.4)..close(), f, h: 0.8);
    // Leer und blank geleckt: Innen spiegelt sich das Licht.
    s.metall(ovalPfad(const Offset(0, -1.4), 8, 3.4), ton(f, 0.1), h: 0);
    s.c.drawPath(ovalPfad(const Offset(0, -1.2), 6.8, 2.6), Paint()..shader = LinearGradient(colors: [ton(f, -0.6), ton(f, -0.2), ton(f, 0.7)]).createShader(const Rect.fromLTRB(-3.4, -2.6, 3.4, 0.2)));
    s.linie(Path()..moveTo(-2.9, 0.6)..quadraticBezierTo(-3, 2.6, -1.8, 3.4), const Color(0xCCFFFFFF), 0.36);
    s.metall(ovalPfad(const Offset(3.6, 4.2), 5, 1.9), ton(f, 0.05), h: 0.3);
    s.metall(kreisPfad(const Offset(3.6, 3.5), 0.6), f, h: 0.2);
  }),
  'kartoffelschuessel': Fundstueck(15, 12, (s) {
    final f = s.wahl(const Color(0xFF6E8FA6));
    s.koerper(ovalPfad(Offset.zero, 14, 11), f, h: 1, glanz: 0.3);
    s.koerper(ovalPfad(Offset.zero, 12, 9), ton(f, -0.4), h: 0, glanz: 0);
    s.linie(ovalPfad(Offset.zero, 13, 10), ton(f, 0.5), 0.2);
    for (final (x, y, b) in const [(-2.8, -1.8, 3.6), (1.2, -2.4, 3.4), (3.8, -0.2, 3.0), (-4.0, 1.0, 3.0), (-1.0, 0.8, 3.9), (2.4, 2.0, 3.4), (-1.4, 3.0, 2.8)]) {
      final k = s.klecks(Offset(x, y), b * 0.5, b * 0.39, ecken: 9, unruhe: 0.09);
      s.koerper(k, const Color(0xFFEBD894), h: 0.4, glanz: 0.25, kante: 0.08);
      // Mit dem Messer in Bahnen geschält.
      s.linie(Path()..moveTo(x - b * 0.3, y - b * 0.12)..quadraticBezierTo(x, y - b * 0.26, x + b * 0.32, y - b * 0.08), const Color(0x66FFFFFF), 0.18);
    }
  }),
  'muenzturm': Fundstueck(8, 9, (s) {
    final f = s.wahl(_messing);
    for (var i = 0; i < 7; i++) {
      _stapelmuenze(s, Offset(s.z.zwischen(-0.35, 0.35), 2.7 - i * 0.86), 3 - (i > 4 ? 0.35 : 0), i.isEven ? f : ton(f, i == 3 ? 0.18 : -0.14));
    }
  }),
  'muenzreihe': Fundstueck(12, 5, (s) {
    final f = s.wahl(_messing);
    for (final (x, r, t) in const [(-3.7, 2.1, 0.0), (0.4, 1.7, 0.12), (3.7, 1.3, -0.16)]) {
      s.metall(kreisPfad(Offset(x, 2.1 - r), r), ton(f, t), h: 0.3);
      s.linie(kreisPfad(Offset(x, 2.1 - r), r * 0.78), ton(f, t - 0.3), 0.12);
    }
  }),
  'notenzettel': Fundstueck(11, 7, (s) {
    s.papier(s.blatt(10.4, 6.4), s.wahl(_papierton));
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-4.6, -1.7 + i * 0.62), Offset(4.6, -1.7 + i * 0.62), const Color(0xAA3A3029), 0.07);
    }
    for (final x in const [-1.6, 1.6]) {
      s.strich(Offset(x, -1.7), Offset(x, 0.78), _tinte, 0.09);
    }
    for (final (x, y) in const [(-4.0, 0.2), (-3.2, -0.4), (-2.4, -0.7), (-0.9, -1.0), (0.0, -0.4), (0.9, 0.2), (2.3, -0.4), (3.2, -1.0), (4.1, -1.3)]) {
      s.c.drawPath(gedreht(ovalPfad(Offset.zero, 0.62, 0.46), -0.35, Offset(x, y)), Paint()..color = _tinte);
      s.strich(Offset(x + 0.27, y), Offset(x + 0.27, y - 1.5), _tinte, 0.09);
    }
    s.schrift(const Rect.fromLTRB(-3.6, 1.5, 3, 2.6), 1, _tinte);
  }),
  'schuhumriss': Fundstueck(9, 13, (s) {
    s.papier(s.blatt(8.6, 12.6), s.wahl(_papierton));
    final sohle = Path()
      ..moveTo(-0.4, -5)
      ..cubicTo(2.4, -5.2, 2.8, -1.8, 1.9, 0.4)
      ..cubicTo(1.6, 1.4, 1.9, 2.8, 1.6, 4)
      ..cubicTo(1.2, 5.4, -1.2, 5.4, -1.5, 4)
      ..cubicTo(-1.8, 2.6, -1.4, 1.6, -2, 0)
      ..cubicTo(-2.8, -2.4, -2.4, -4.8, -0.4, -5);
    s
      ..linie(sohle, const Color(0xCC4A4A50), 0.2)
      ..linie(sohle.shift(const Offset(0.14, -0.1)), const Color(0x664A4A50), 0.12)
      ..schrift(const Rect.fromLTRB(2.4, 1.4, 4, 3.6), 2, const Color(0xCC4A4A50));
  }, deckt: true),
  // Mit Wachsmalstiften gemalt: ein Hund, der einer Wolke die Welt erklärt.
  'hundebild': Fundstueck(14, 11, (s) {
    s.papier(s.blatt(13.4, 10.4), s.wahl(const Color(0xFFF6F1E2)));
    void stift(Path p, Color f, [double b = 0.36]) {
      s
        ..linie(p, f.withValues(alpha: 0.85), b)
        ..linie(p.shift(const Offset(0.12, 0.08)), f.withValues(alpha: 0.4), b * 0.7);
    }

    for (var i = 0; i < 9; i++) {
      s.strich(Offset(-5.6 + i * 1.3, -4.4 + (i % 3) * 0.3), Offset(-4.8 + i * 1.3, -4.6 + (i % 2) * 0.4), const Color(0x885A9BD0), 0.4);
    }
    stift(_bilderwolke(const Offset(0.2, 2), 11), const Color(0xFF5A9BD0));
    const braun = Color(0xFF9A5F2E);
    final hund = Path()
      ..moveTo(-1.9, -0.6)
      ..quadraticBezierTo(-2, -1.8, -0.8, -1.8)
      ..lineTo(1.4, -1.9)
      ..quadraticBezierTo(1.6, -3.2, 2.8, -3)
      ..quadraticBezierTo(3.4, -2.8, 3.5, -2.2)
      ..lineTo(4.1, -1.7)
      ..quadraticBezierTo(3.8, -1.1, 2.8, -1.1)
      ..quadraticBezierTo(2.4, -0.2, 1.4, -0.1)
      ..lineTo(-1.3, -0.1)
      ..close();
    s.c.drawPath(hund, Paint()..color = braun.withValues(alpha: 0.55));
    stift(hund, braun);
    stift(Path()..moveTo(-1.9, -1.4)..quadraticBezierTo(-3.2, -2, -3, -3.2)..moveTo(-1.2, -0.2)..lineTo(-1.2, 0.8)..moveTo(1.3, -0.2)..lineTo(1.3, 0.8)..moveTo(2, -2.8)..lineTo(1.6, -1.4), braun);
    s
      ..kreis(const Offset(2.9, -2.2), 0.2, const Color(0xFF2A1C12))
      ..kreis(const Offset(3.8, -1.8), 0.26, const Color(0xFF2A1C12))
      ..kreis(const Offset(-0.6, 2), 0.18, const Color(0xFF2F5F8F))
      ..kreis(const Offset(0.9, 2), 0.18, const Color(0xFF2F5F8F));
    stift(Path()..moveTo(-0.5, 2.7)..quadraticBezierTo(0.2, 3.2, 0.9, 2.7), const Color(0xFF2F5F8F), 0.24);
  }, deckt: true),
};
