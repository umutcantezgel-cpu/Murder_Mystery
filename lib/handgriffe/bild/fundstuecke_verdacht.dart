part of 'fundstuecke.dart';

/// Was gegen jemanden spricht, und was dagegen spricht.
final Map<String, Fundstueck> _verdacht = {
  // Ein Stück Vorhang aus violettem Samt, darauf eine große Hand mit einem breiten Ring.
  'vorhanghand': Fundstueck(12, 14, (s) {
    final f = s.wahl(const Color(0xFF5E3F78));
    final p = Path()..moveTo(-5.4, -6.6)..lineTo(5.6, -6.4);
    for (var i = 0; i < 7; i++) {
      p.lineTo(5.5 - (i.isEven ? 0.5 : 0), -6.4 + (i + 1) * 1.8);
    }
    for (var i = 0; i < 9; i++) {
      p.lineTo(4.4 - i * 1.15, 6.4 - (i.isEven ? 0.7 : 0));
    }
    s.koerper(p..close(), f, h: 0.6, glanz: 0.22, tief: 0.34);
    for (var x = -4.2; x < 5; x += 1.9) {
      s.linie(Path()..moveTo(x, -6.3)..quadraticBezierTo(x + 0.5, 0, x - 0.2, 5.8), ton(f, -0.35), 0.4);
      s.linie(Path()..moveTo(x + 0.6, -6.3)..quadraticBezierTo(x + 1.1, 0, x + 0.4, 5.8), ton(f, 0.22), 0.22);
    }
    const sand = Color(0xFFD6BD8C);
    s.linie(ovalPfad(const Offset(0, 2.2), 2.8, 2.6), sand, 1.6);
    s.kreis(const Offset(0, 2.2), 1.6, sand);
    for (final (x, y, w, l) in const <(double, double, double, double)>[(-1.7, 0, -0.3, 3.4), (-0.55, -0.5, -0.1, 4.2), (0.6, -0.5, 0.1, 4), (1.7, 0.1, 0.32, 3.1), (-2.2, 2.2, -1.1, 2.4)]) {
      final a = Offset(x, y), e = a + Offset(math.sin(w), -math.cos(w)) * l;
      s.strich(a, e, sand, 1);
      s.kreis(e, 0.52, sand);
    }
    // Hier war der Ring: ein breiter leerer Streifen.
    s.strich(const Offset(0.1, -2), const Offset(1.4, -1.86), ton(f, -0.1), 0.85);
    s.strich(const Offset(0.1, -2.5), const Offset(1.4, -2.36), sand, 0.16);
    s.strich(const Offset(0.1, -1.5), const Offset(1.4, -1.36), sand, 0.16);
    s.koernung(p, 40, const Color(0x40E6CFA0), const Color(0x33000000), r: 0.1);
  }),
  // Ein Preisschild an seinem Faden.
  'preisetikett': Fundstueck(12, 11, (s) {
    final f = s.wahl(const Color(0xFFF1E4C2));
    s.linie(Path()..moveTo(-3.4, -2.6)..cubicTo(-5.6, -5.6, -1.6, -6, -3, -3.6), const Color(0xFFB5493A), 0.24);
    final p = gedreht(vieleck(const [Offset(-4.8, -1.2), Offset(-3.6, -2.6), Offset(4.6, -2.6), Offset(4.6, 2.8), Offset(-3.6, 2.8), Offset(-4.8, 1.4)]), 0.16);
    s.papier(p, f, h: 0.6, fasern: 14);
    s.linie(gedreht(eckPfad(const Offset(0.6, 0.1), 7, 4.4, 0.3), 0.16), const Color(0xFFB5493A), 0.2);
    s.kreis(const Offset(-3.7, -0.8), 0.42, const Color(0xFF6B4A30));
    s.c
      ..save()
      ..rotate(0.16);
    // Neunundzwanzig, von Hand.
    const t = Color(0xFF2A3350);
    s
      ..linie(Path()..moveTo(-1.7, -0.8)..quadraticBezierTo(-0.9, -2, 0, -0.9)..quadraticBezierTo(0.2, -0.2, -1.8, 1.6)..lineTo(0.3, 1.6), t, 0.42)
      ..linie(kreisPfad(const Offset(2.1, -0.5), 0.95), t, 0.42)
      ..linie(Path()..moveTo(3.05, -0.5)..quadraticBezierTo(3.1, 0.9, 2, 1.7), t, 0.42);
    s.c.restore();
  }),
  // Eine Geburtstagskarte: Torte, Kerzen, und innen wartet noch der Text.
  'geburtstagskarte': Fundstueck(11, 13, (s) {
    final f = s.wahl(const Color(0xFFBFE0DC));
    s.papier(vieleck(const [Offset(-3.8, -5.8), Offset(5, -5.2), Offset(5, 6), Offset(-3.8, 5.8)]), _weiss, h: 0.7, fasern: 10);
    s.papier(vieleck(const [Offset(-4.8, -5.6), Offset(4, -6), Offset(4, 5.6), Offset(-4.8, 6)]), f, h: 0.4, fasern: 14);
    s.koerper(eckPfad(const Offset(-0.4, 2.6), 6.2, 3, 0.4), const Color(0xFFF3D7C0), h: 0.2);
    s.koerper(eckPfad(const Offset(-0.4, 0.4), 4.4, 1.9, 0.4), const Color(0xFFF7E8D4), h: 0.2);
    s.linie(Path()..moveTo(-3.5, 1.7)..quadraticBezierTo(-2.7, 2.6, -1.9, 1.7)..quadraticBezierTo(-1.1, 2.6, -0.3, 1.7)..quadraticBezierTo(0.5, 2.6, 1.3, 1.7)..quadraticBezierTo(2, 2.6, 2.7, 1.7), const Color(0xFFD97A8A), 0.5);
    for (final x in const [-1.8, -0.4, 1.0]) {
      s
        ..strich(Offset(x, -0.6), Offset(x, -2.3), const Color(0xFF5E93B5), 0.5)
        ..koerper(vieleck([Offset(x - 0.42, -2.7), Offset(x, -3.9), Offset(x + 0.42, -2.7), Offset(x, -2.3)]), const Color(0xFFF2B33B), h: 0);
    }
    // Eine rote Zahl, die er nie vergisst.
    s.schrift(const Rect.fromLTRB(-3.4, 4.5, 2.6, 5.3), 1, const Color(0xFFC5553F), breite: 0.18);
  }),
  // Ein Anstecker, der jeden anlächelt, auch die, die es nicht verdient haben.
  'laechelknopf': Fundstueck(11, 11, (s) {
    final f = s.wahl(const Color(0xFFF2C53A));
    s
      ..metall(kreisPfad(Offset.zero, 5.2), const Color(0xFFC9CDD0), h: 0.8)
      ..koerper(kreisPfad(Offset.zero, 4.7), f, h: 0, glanz: 0.4, tief: 0.25)
      ..koerper(ovalPfad(const Offset(-1.5, -1.2), 0.9, 1.7), const Color(0xFF2B2622), h: 0)
      ..koerper(ovalPfad(const Offset(1.5, -1.2), 0.9, 1.7), const Color(0xFF2B2622), h: 0)
      ..linie(Path()..moveTo(-2.9, 0.8)..quadraticBezierTo(0, 4.6, 2.9, 0.8), const Color(0xFF2B2622), 0.5)
      ..linie(Path()..moveTo(-3.2, 0.5)..lineTo(-2.6, 1.1), const Color(0xFF2B2622), 0.36)
      ..linie(Path()..moveTo(3.2, 0.5)..lineTo(2.6, 1.1), const Color(0xFF2B2622), 0.36)
      ..linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 3.9), 3.6, 1), const Color(0xB3FFFFFF), 0.5);
  }),
  // Eine offene Hand. Es steckt nichts an ihr.
  'leerehand': Fundstueck(11, 14, (s) {
    final f = s.wahl(const Color(0xFFE8B996));
    final p = Path()..moveTo(-2.4, 6.6)..lineTo(-2.9, 2);
    void finger(double x, double y, double w, double l, double b) {
      final n = Offset(math.sin(w), -math.cos(w)), q = Offset(-n.dy, n.dx), a = Offset(x, y);
      p
        ..lineTo((a - q * b).dx, (a - q * b).dy)
        ..lineTo((a - q * b + n * l).dx, (a - q * b + n * l).dy)
        ..arcToPoint(a + q * b + n * l, radius: Radius.circular(b))
        ..lineTo((a + q * b).dx, (a + q * b).dy);
    }

    finger(-2.3, -0.6, -0.26, 3.4, 0.62);
    finger(-0.8, -1.2, -0.07, 4.4, 0.66);
    finger(0.75, -1.2, 0.08, 4.2, 0.66);
    finger(2.2, -0.5, 0.28, 3, 0.58);
    finger(2.8, 2.6, 0.95, 2.9, 0.68);
    p
      ..quadraticBezierTo(3.2, 4.6, 2.3, 5.2)
      ..lineTo(2.2, 6.6)
      ..close();
    s.koerper(p, f, h: 0.7, glanz: 0.2);
    final l = ton(f, -0.28);
    s
      ..linie(Path()..moveTo(-2.4, 1.2)..quadraticBezierTo(0, 0.2, 2.2, 1.3), l, 0.16)
      ..linie(Path()..moveTo(-2.4, 2.6)..quadraticBezierTo(-0.6, 1.8, 1.4, 3.4), l, 0.16)
      ..linie(Path()..moveTo(0.4, 1)..quadraticBezierTo(-0.8, 3.4, 0, 5.4), l, 0.16);
    for (final (x, y) in const [(-2.6, -1.9), (-0.9, -2.8), (0.95, -2.7), (2.6, -1.6)]) {
      s.strich(Offset(x - 0.45, y), Offset(x + 0.45, y), l, 0.13);
    }
    // Der Hemdärmel.
    s.koerper(eckPfad(const Offset(-0.1, 6.3), 5.8, 1.5, 0.3), const Color(0xFFF1EFE8), h: 0.4);
    s.kreis(const Offset(1.7, 6.3), 0.24, const Color(0xFFB9B4A6));
  }),
  // Helle Schuhe aus Wildleder, ohne einen einzigen Fleck.
  'wildlederschuh': Fundstueck(15, 9, (s) {
    final f = s.wahl(const Color(0xFFD9BE94));
    void schuh(Offset o, Color f) {
      final p = Path()..moveTo(-5.2, 2.4)..lineTo(-5.4, -2.4)..quadraticBezierTo(-4, -3.2, -2.2, -2.8)..quadraticBezierTo(-0.6, -0.4, 2.6, 0)..quadraticBezierTo(5.6, 0.4, 5.6, 2.4)..close();
      s.koerper(p.shift(o), f, h: 0.6, glanz: 0.1);
      s.koernung(p.shift(o), 60, const Color(0x40FFF6E0), const Color(0x2E6B4A20), r: 0.1);
      s
        ..koerper(eckPfad(o + const Offset(0.1, 2.8), 11.2, 0.9, 0.3), const Color(0xFF7A5533), h: 0.3)
        ..koerper(ovalPfad(o + const Offset(-3.8, -2.7), 3, 0.9), ton(f, -0.45), h: 0);
      for (var i = 0; i < 3; i++) {
        final a = o + Offset(-1.9 + i * 0.95, -2.1 + i * 0.75);
        s.strich(a + const Offset(-0.5, 0.45), a + const Offset(0.6, -0.1), const Color(0xFF6B4A2C), 0.2);
      }
      s.linie(Path()..moveTo((o + const Offset(2.6, 0.2)).dx, (o + const Offset(2.6, 0.2)).dy)..quadraticBezierTo((o + const Offset(2, 1.4)).dx, (o + const Offset(2, 1.4)).dy, (o + const Offset(2.6, 2.3)).dx, (o + const Offset(2.6, 2.3)).dy), ton(f, -0.25), 0.15);
    }

    schuh(const Offset(1.2, -0.9), ton(f, -0.12));
    schuh(const Offset(-1.2, 0.7), f);
  }),
};
