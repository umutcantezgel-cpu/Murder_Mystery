part of 'fundstuecke.dart';

/// Sachen, aus denen man etwas anderes bauen kann, als darauf steht.
final Map<String, Fundstueck> _basteln = {
  // Ein Eierschneider, aufgeklappt: unten die Mulde mit ihren Rillen, oben der Rahmen mit zehn Drähten.
  'eierschneider': Fundstueck(15, 15, (s) {
    final f = s.wahl(const Color(0xFFC3C9CC));
    s.metall(eckPfad(const Offset(0, 3.6), 13, 7, 1.6), f, h: 0.8);
    s.koerper(ovalPfad(const Offset(0, 3.6), 9.4, 5.4), ton(f, -0.22), h: 0, glanz: 0.1, tief: 0.3);
    for (var i = 0; i < 10; i++) {
      final x = -5.0 + i * 10 / 9;
      s.strich(Offset(x, 0.7), Offset(x, 6.5), ton(f, -0.62), 0.26);
      s.strich(Offset(x + 0.2, 0.7), Offset(x + 0.2, 6.5), ton(f, 0.6), 0.09);
    }
    // Der Rahmen.
    final bogen = Path()..moveTo(-6.2, 0.2)..lineTo(-6.2, -5.2)..quadraticBezierTo(-6.2, -6.8, -4.6, -6.8)..lineTo(4.6, -6.8)..quadraticBezierTo(6.2, -6.8, 6.2, -5.2)..lineTo(6.2, 0.2);
    s.strang(bogen, f, 1.1, h: 0.9);
    for (var i = 0; i < 10; i++) {
      final x = -5.0 + i * 10 / 9;
      s.strich(Offset(x + 0.25, -6.2), Offset(x + 0.25, 0.4), const Color(0x4D000000), 0.16);
      s.strich(Offset(x, -6.6), Offset(x, 0.2), const Color(0xFFF1F4F5), 0.15);
    }
    s.metall(eckPfad(const Offset(0, 0.1), 13.6, 1.3, 0.6), ton(f, -0.1), h: 0.5);
    for (final x in const [-5.6, 5.6]) {
      s.kreis(Offset(x, 0.1), 0.36, ton(f, -0.5));
    }
    s.metall(eckPfad(const Offset(0, -7.1), 3.2, 0.9, 0.4), ton(f, 0.1), h: 0.4);
  }),
  // Bleiglanz: lauter kleine Würfel, die sich nicht einig sind, und jeder spiegelt etwas anderes.
  'kristall': Fundstueck(10, 9, (s) => _brocken(s, s.wahl(const Color(0xFF8C939E)), const Color(0xFFE8EEF6))),
  // Katzengold, dasselbe in Gelb und in Betrug.
  'katzengold': Fundstueck(10, 9, (s) => _brocken(s, s.wahl(const Color(0xFFB08D3C)), const Color(0xFFFFF0B4))),
  // Ein Kleiderbügel ganz aus Draht.
  'drahtbuegel': Fundstueck(20, 13, (s) {
    final f = s.wahl(const Color(0xFFB9BEC2));
    s.strang(Path()..moveTo(0, -2.2)..lineTo(0, -3.8)..arcToPoint(const Offset(-1.9, -5), radius: const Radius.circular(1.6), largeArc: true, clockwise: false), f, 0.6, h: 0.6);
    s.strang(Path()..moveTo(0, -2.2)..quadraticBezierTo(-1.4, -1.6, -8.6, 3.4)..quadraticBezierTo(-10, 4.6, -8.2, 5)..lineTo(8.2, 5)..quadraticBezierTo(10, 4.6, 8.6, 3.4)..quadraticBezierTo(1.4, -1.6, 0, -2.2), f, 0.6, h: 0.6);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-0.45, -2.1 - i * 0.36), Offset(0.45, -2.3 - i * 0.36), ton(f, i.isEven ? 0.35 : -0.35), 0.24);
    }
  }),
  // Ein rundes Gitter, auf dem sonst der Kuchen auskühlt. Zwei Krümel sind geblieben.
  'kuchengitter': Fundstueck(15, 15, (s) {
    final f = s.wahl(const Color(0xFFC6CBCF));
    for (var i = -5; i <= 5; i++) {
      final x = i * 1.2, y = math.sqrt(math.max(0, 6.7 * 6.7 - x * x));
      s.strich(Offset(x + 0.25, -y + 0.3), Offset(x + 0.25, y + 0.3), const Color(0x4D000000), 0.22);
      s.strich(Offset(x, -y), Offset(x, y), f, 0.24);
    }
    s.strang(Path()..moveTo(-6.6, 0)..lineTo(6.6, 0), f, 0.4, h: 0.3);
    s.strang(kreisPfad(Offset.zero, 6.8), f, 0.7, h: 0.6);
    s.koerper(s.klecks(const Offset(2.4, 2.6), 0.6, 0.5), const Color(0xFFC08A48), h: 0.2);
    s.koerper(s.klecks(const Offset(-3, -1.8), 0.45, 0.4), const Color(0xFFD9A860), h: 0.2);
  }),
  // Was der Wind von einem Regenschirm übrig lässt: acht Speichen und an einer ein Fetzen Stoff.
  'schirmgestell': Fundstueck(16, 16, (s) {
    final f = s.wahl(const Color(0xFFAEB4B9));
    s.koerper(Path()..moveTo(0.4, -0.4)..lineTo(5.3, -5)..quadraticBezierTo(5.4, -2.6, 7.2, -0.3)..close(), const Color(0xFF3B4A7A), h: 0.3, glanz: 0.2);
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4 + (i == 3 ? 0.3 : 0), e = Offset.fromDirection(w, 7.3), m = Offset.fromDirection(w + 0.06, 3.6);
      s.strang(Path()..moveTo(0, 0)..quadraticBezierTo(m.dx, m.dy, e.dx, e.dy), f, 0.34, h: 0.5);
      s.kreis(e, 0.4, ton(f, 0.4));
    }
    for (var i = 0; i < 8; i++) {
      final a = Offset.fromDirection(i * math.pi / 4, 3.4), b = Offset.fromDirection((i + 1) * math.pi / 4, 3.4);
      if (i != 5) s.strich(a, b, ton(f, -0.25), 0.16);
    }
    s.metall(kreisPfad(Offset.zero, 1.1), const Color(0xFFC79A3F), h: 0.5);
    s.kreis(Offset.zero, 0.4, const Color(0xFF3A2A16));
  }),
  // Eine Zitrone mit einem Nagel und einer Münze. Sie macht wirklich Strom, sie erzählt es nur niemandem.
  'zitronenbatterie': Fundstueck(12, 10, (s) {
    final f = s.wahl(const Color(0xFFE9C63A));
    s.koerper(Path()..moveTo(-5.6, 1)..quadraticBezierTo(-4.6, 0.4, -4.2, -0.6)..cubicTo(-2.8, -3.8, 2.8, -3.8, 4.2, -0.6)..quadraticBezierTo(4.6, 0.4, 5.6, 1)..quadraticBezierTo(4.6, 1.8, 4.2, 2.6)..cubicTo(2.8, 5.2, -2.8, 5.2, -4.2, 2.6)..quadraticBezierTo(-4.6, 1.8, -5.6, 1)..close(), f, h: 0.8, glanz: 0.35);
    s.koernung(ovalPfad(const Offset(0, 1), 8, 6.4), 60, const Color(0x55FFF6C0), const Color(0x40A07A10), r: 0.12);
    // Links die Münze, rechts der Nagel.
    s.metall(gedreht(eckPfad(Offset.zero, 0.7, 3, 0.3), 0.12, const Offset(-1.9, -2.7)), const Color(0xFFB9713C), h: 0.5);
    s.metall(gedreht(eckPfad(Offset.zero, 0.55, 3.4, 0.2), -0.1, const Offset(1.9, -3)), _stahl, h: 0.5);
    s.metall(gedreht(eckPfad(Offset.zero, 1.6, 0.5, 0.2), -0.1, const Offset(1.7, -4.7)), _stahl, h: 0.3);
    s.hauch(const Offset(-1.8, 0), 1.1, const Color(0x99FFFFFF));
  }),
  'metronom': Fundstueck(11, 17, (s) {
    final f = s.wahl(const Color(0xFF8A4F2B));
    // Ein Turm aus Nussbaum, vorn offen, darin die Skala und das Pendel.
    s.koerper(vieleck(const [Offset(-2.1, -7.6), Offset(2.1, -7.6), Offset(4.7, 6.2), Offset(-4.7, 6.2)]), f, h: 0.9, glanz: 0.24);
    s.koerper(eckPfad(const Offset(0, 7), 10.4, 1.7, 0.4), ton(f, -0.2), h: 0.6);
    s.koerper(eckPfad(const Offset(0, -7.9), 4.8, 0.9, 0.3), ton(f, 0.08), h: 0.3);
    s.koerper(vieleck(const [Offset(-1.3, -6.3), Offset(1.3, -6.3), Offset(2.8, 3.4), Offset(-2.8, 3.4)]), const Color(0xFFF3E7C8), h: 0, tief: 0.12, glanz: 0.1);
    for (var i = 0; i < 9; i++) {
      final y = -5.4 + i * 0.95, w = 0.5 + i * 0.07;
      s
        ..strich(Offset(-w - 0.5, y), Offset(-0.45, y), const Color(0xFF4A3322), 0.14)
        ..strich(Offset(0.45, y + 0.4), Offset(w + 0.5, y + 0.4), const Color(0xFF4A3322), 0.14);
    }
    s.metall(gedreht(eckPfad(const Offset(0, -4.6), 0.34, 11, 0.15), 0.24, const Offset(0, 4.4)), _stahl, h: 0.6);
    s.metall(gedreht(vieleck(const [Offset(-0.9, -7.2), Offset(0.9, -7.2), Offset(0.6, -5.6), Offset(-0.6, -5.6)]), 0.24, const Offset(0, 4.4)), const Color(0xFFD9B04A), h: 0.5);
    s.metall(kreisPfad(const Offset(0, 4.6), 0.55), const Color(0xFFD9B04A), h: 0.3);
    // Der Schlüssel zum Aufziehen.
    s.metall(ovalPfad(const Offset(5, 3.2), 1, 1.7), const Color(0xFFD9B04A), h: 0.4);
  }),
};

/// Ein Stein aus lauter kleinen Würfeln.
void _brocken(Stift s, Color f, Color blitz) {
  s.koerper(vieleck(const [Offset(-4.4, 1.6), Offset(-3.6, -2), Offset(-1.2, -3.8), Offset(2.4, -3.6), Offset(4.4, -0.8), Offset(3.8, 2.6), Offset(0.8, 4), Offset(-2.8, 3.6)]), ton(f, -0.3), h: 0.9, glanz: 0.2, tief: 0.35);
  for (final (x, y, g, w) in const <(double, double, double, double)>[(-2.4, 1.2, 1.7, 0.2), (1.9, 1.3, 1.9, -0.3), (-1.4, -1.6, 1.8, -0.15), (1.8, -1.6, 1.6, 0.35), (0.2, 0.3, 1.6, 0.1), (-3.2, -0.6, 1, 0.5), (3.2, 0, 1, 0.1), (0.2, 2.8, 1, 0.4)]) {
    // Jeder Würfel: oben hell, links mittel, rechts dunkel.
    Offset o(double a, double b) => Offset(x, y) + Offset(a * math.cos(w) - b * math.sin(w), a * math.sin(w) + b * math.cos(w)) * g;
    final oben = vieleck([o(-1, -0.4), o(0, -1), o(1, -0.4), o(0, 0.2)]), links = vieleck([o(-1, -0.4), o(0, 0.2), o(0, 1.1), o(-1, 0.5)]), rechts = vieleck([o(1, -0.4), o(0, 0.2), o(0, 1.1), o(1, 0.5)]);
    final h = s.z.zwischen(0, 0.3);
    s
      ..schatten(vieleck([o(-1, -0.4), o(0, -1), o(1, -0.4), o(1, 0.5), o(0, 1.1), o(-1, 0.5)]), h: 0.2, staerke: 0.5)
      ..koerper(oben, misch(f, blitz, 0.35 + h), h: 0, glanz: 0.3)
      ..koerper(links, misch(f, blitz, h * 0.5), h: 0, glanz: 0.12)
      ..koerper(rechts, ton(f, -0.35), h: 0, glanz: 0.1)
      ..linie(Path()..moveTo(o(-1, -0.4).dx, o(-1, -0.4).dy)..lineTo(o(0, 0.2).dx, o(0, 0.2).dy)..lineTo(o(1, -0.4).dx, o(1, -0.4).dy), blitz.withValues(alpha: 0.7), 0.1);
  }
  for (final o in const [Offset(-1.6, -2.7), Offset(2.2, 0.3), Offset(-2.6, 0.6)]) {
    s
      ..strich(o - const Offset(0.7, 0), o + const Offset(0.7, 0), const Color(0xCCFFFFFF), 0.1)
      ..strich(o - const Offset(0, 0.7), o + const Offset(0, 0.7), const Color(0xCCFFFFFF), 0.1);
  }
}
