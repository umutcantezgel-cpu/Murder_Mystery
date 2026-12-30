import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'geraet.dart' show maleText;
import 'stift.dart';

/// Mit Filzstift gemalte Kostüme und Beine für das Klappbuch. Die Mitte der Figur liegt bei `x = 0`, jeder Streifen fängt oben bei `y = 0` an.
/// Am Hals sind alle fünf breit, an der Hüfte zwölf: So passt jeder Streifen an jeden.
class Filz {
  Filz(this.c, int samen) : s = Stift(c, samen);

  final Canvas c;
  final Stift s;

  static const tinte = Color(0xFF2B2533), leder = Color(0xFF8A5A34), hell = Color(0xFFFBF8F0);

  /// Eine ausgemalte Fläche: Man sieht die Striche, und an einer Ecke ging der Stift daneben.
  void f(Path p, Color farbe, {double rand = 0.42, bool striche = true}) {
    final r = p.getBounds();
    c.drawPath(p.shift(const Offset(0.16, 0.12)), Paint()..color = farbe);
    if (striche && r.longestSide > 1.6) {
      c
        ..save()
        ..clipPath(p);
      final dunkel = ton(farbe, farbe.computeLuminance() > 0.75 ? -0.09 : -0.16).withValues(alpha: 0.55);
      for (var x = r.left - r.height; x < r.right; x += s.z.zwischen(0.85, 1.35)) {
        s.strich(Offset(x, r.bottom), Offset(x + r.height * 0.8, r.top), dunkel, 0.42);
      }
      c.restore();
    }
    if (rand > 0) l(p, rand);
  }

  void l(Path p, [double breite = 0.42, Color farbe = tinte]) => s.linie(p, farbe, breite);
  void g(double x, double y, double a, double b, [double breite = 0.42, Color farbe = tinte]) => s.strich(Offset(x, y), Offset(a, b), farbe, breite);
  void k(double x, double y, double r, Color farbe, {double rand = 0.42}) => f(kreisPfad(Offset(x, y), r), farbe, rand: rand, striche: r > 1.4);
  void punkt(double x, double y, double r, [Color farbe = tinte]) => s.kreis(Offset(x, y), r, farbe);

  Path zug(List<(double, double)> o, {bool zu = true}) => Path()..addPolygon([for (final (x, y) in o) Offset(x, y)], zu);
  Path weich(List<(double, double)> o) => Stift.weich([for (final (x, y) in o) Offset(x, y)]);
  Path bogen(double x, double y, double mx, double my, double a, double b) => Path()
    ..moveTo(x, y)
    ..quadraticBezierTo(mx, my, a, b);

  /// Ein Oberkörper von der Schulter bis zur Hüfte.
  Path rumpf({double schulter = 8.6, double hueft = 6, double bauch = 0}) {
    final p = Path()..moveTo(-2.5, -1);
    p
      ..lineTo(-2.7, 0.4)
      ..quadraticBezierTo(-schulter * 0.92, 0.9, -schulter, 3.4)
      ..lineTo(-schulter + 1.6, 9)
      ..quadraticBezierTo(-hueft - bauch - 0.4, 14, -hueft, 21)
      ..lineTo(hueft, 21)
      ..quadraticBezierTo(hueft + bauch + 0.4, 14, schulter - 1.6, 9)
      ..lineTo(schulter, 3.4)
      ..quadraticBezierTo(schulter * 0.92, 0.9, 2.7, 0.4)
      ..lineTo(2.5, -1);
    return p..close();
  }

  /// Ein Arm aus einem Strich, mit Fäustling. [r] ist minus eins für links.
  void arm(double r, (double, double) knie, (double, double) hand, Color aermel, {Color faust = hell, double dick = 3.2, double schulter = 7.4}) {
    final p = Path()
      ..moveTo(r * schulter, 3.8)
      ..quadraticBezierTo(r * knie.$1, knie.$2, r * hand.$1, hand.$2);
    l(p, dick + 0.84);
    s.linie(p, aermel, dick);
    s.linie(p.shift(Offset(-0.5 * r, 0.3)), ton(aermel, -0.14).withValues(alpha: 0.5), 0.5);
    k(r * hand.$1, hand.$2, 1.75, faust);
    g(r * hand.$1 - r * 1.2, hand.$2 - 0.9, r * hand.$1 - r * 0.5, hand.$2 - 1.8, 0.36);
  }

  void stern(double x, double y, double r, Color farbe) => f(
    Path()..addPolygon([
      for (var i = 0; i < 10; i++) Offset(x, y) + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? r : r * 0.45),
    ], true),
    farbe,
    rand: 0.28,
    striche: false,
  );

  void flocke(double x, double y, double r, [Color farbe = const Color(0xFF7FA6C9)]) {
    for (var i = 0; i < 3; i++) {
      final d = Offset.fromDirection(i * math.pi / 3 + 0.2, r);
      s.strich(Offset(x, y) - d, Offset(x, y) + d, farbe, 0.3);
    }
  }

  // ------------------------------------------------------------------- Beine

  /// Zwei Hosenbeine bis zum Knöchel, mit Schuhen.
  void hose(Color farbe, {double weit = 0, Color schuh = tinte, double bis = 15.4, bool schuhe = true}) {
    for (final r in const [-1.0, 1.0]) {
      if (schuhe) _schuh(r, bis, schuh);
      f(
        Path()
          ..moveTo(-0.1 * r, -1)
          ..lineTo(6 * r, -1)
          ..quadraticBezierTo((6.1 + weit * 0.5) * r, bis * 0.5, (5.4 + weit) * r, bis)
          ..lineTo((1.5 - weit * 0.3) * r, bis)
          ..quadraticBezierTo(0.9 * r, bis * 0.5, -0.1 * r, 2.4)
          ..close(),
        farbe,
      );
    }
  }

  void _schuh(double r, double bis, Color farbe) => f(
    Path()
      ..moveTo(1.7 * r, bis - 0.6)
      ..lineTo(4.8 * r, bis - 0.6)
      ..quadraticBezierTo(5 * r, bis + 0.7, 7.4 * r, bis + 1)
      ..quadraticBezierTo(8.3 * r, bis + 1.7, 7.8 * r, bis + 2.3)
      ..lineTo(1.7 * r, bis + 2.3)
      ..close(),
    farbe,
  );

  /// Strümpfe statt Hosen, an der Hüfte noch ein Stück Rock.
  void struempfe(Color rock, Color a, Color b, {double bis = 15.4, Color schuh = tinte}) {
    for (final r in const [-1.0, 1.0]) {
      _schuh(r, bis, schuh);
      final p = Path()
        ..moveTo(1.6 * r, 3)
        ..lineTo(5 * r, 3)
        ..lineTo(4.6 * r, bis)
        ..lineTo(2 * r, bis)
        ..close();
      f(p, a, striche: false, rand: 0);
      c
        ..save()
        ..clipPath(p);
      if (a != b) {
        for (var y = 4.4; y < bis; y += 2.4) {
          s.strich(Offset(r * 0.6, y), Offset(r * 6, y + 0.3), b, 1.1);
        }
      }
      c.restore();
      l(p);
    }
    f(zug([(-6, -1), (6, -1), (7.8, 5.2), (4, 6), (0, 5.4), (-4, 6), (-7.8, 5.2)]), rock);
  }

  void boden([Color farbe = const Color(0xFF8D8697)]) {
    for (final (x, b, y) in const [(-13.0, 9.0, 18.1), (-1.0, 7.0, 18.4), (8.5, 5.0, 18.1)]) {
      g(x, y, x + b, y + 0.1, 0.34, farbe);
    }
  }
}

typedef Filzbild = void Function(Filz z);

const _blau = Color(0xFF3F7CC0), _rot = Color(0xFFD2583E), _gelb = Color(0xFFF4C53C), _gruen = Color(0xFF5E9C58), _grau = Color(0xFF9AA0A8), _braun = Color(0xFFA06A3C), _rosa = Color(0xFFEBA0B4), _schwarz = Color(0xFF4A4656), _messing = Color(0xFFDDA83C);

/// Die Mitte der Figur, zwanzig Einheiten hoch.
final Map<String, Filzbild> klappkleider = {
  'eule': (z) {
    for (final r in const [-1.0, 1.0]) {
      z.f(z.weich([(r * 6.4, 1.8), (r * 11.6, 5.4), (r * 13.2, 12), (r * 11.4, 18.6), (r * 9.6, 15.4), (r * 8, 17.4), (r * 6.6, 13)]), const Color(0xFF8A5C38));
      for (final (x, y) in const [(9.0, 7.6), (10.6, 11.6), (9.2, 12.6)]) {
        z.l(z.bogen(r * (x - 1.3), y, r * x, y + 2, r * (x + 1.3), y - 0.2), 0.34);
      }
    }
    final p = z.rumpf(schulter: 8.4, hueft: 6.6, bauch: 2);
    z.f(p, const Color(0xFFC08A55));
    z.c
      ..save()
      ..clipPath(p);
    for (var i = 0; i < 7; i++) {
      for (var x = -9.0 + (i.isOdd ? 1.35 : 0); x < 9; x += 2.7) {
        z.l(z.bogen(x, 2.2 + i * 2.9, x + 1.35, 5.2 + i * 2.9, x + 2.7, 2.2 + i * 2.9), 0.32, const Color(0xFF6B4527));
      }
    }
    z.c.restore();
    // Die Maske hängt an der Schnur.
    z.l(z.bogen(-2.4, 0, -4.6, 3.4, -4.4, 6.6), 0.32);
    z.l(z.bogen(2.4, 0, 4.6, 3.4, 4.4, 6.6), 0.32);
    z.f(z.zug([(-5.4, 4.4), (-2.6, 6.2), (2.6, 6.2), (5.4, 4.4), (5.2, 10.6), (2.4, 13.6), (0, 14.6), (-2.4, 13.6), (-5.2, 10.6)]), const Color(0xFF8A5C38));
    for (final r in const [-1.0, 1.0]) {
      z.k(r * 2.45, 9.2, 2.2, _gelb);
      z.punkt(r * 2.2, 9.2, 1);
      z.punkt(r * 2.2 - 0.3, 8.8, 0.3, Filz.hell);
    }
    z.f(z.zug([(-0.9, 10.4), (0.9, 10.4), (0, 12.8)]), const Color(0xFFE98A3A), striche: false);
  },
  'schneemann': (z) {
    for (final r in const [-1.0, 1.0]) {
      z.g(r * 8, 6, r * 13.6, 3.2, 0.9, const Color(0xFF6B4527));
      z.g(r * 12, 4, r * 14, 5.2, 0.55, const Color(0xFF6B4527));
      z.g(r * 11.6, 4.2, r * 12.4, 1.8, 0.55, const Color(0xFF6B4527));
    }
    z.f(ovalPfad(const Offset(0, 11.4), 20.4, 21), const Color(0xFFFDFEFF));
    z.l(z.bogen(-7.4, 15.6, -3, 19.4, 3.4, 18.6), 0.7, const Color(0x66A9C4DE));
    for (final y in const [6.6, 10.6, 14.6]) {
      z.f(z.weich([(-0.9, y - 0.5), (0.4, y - 1), (1.1, y), (0.4, y + 0.9), (-0.8, y + 0.7)]), _schwarz, striche: false);
    }
    // Der Schal, und die Nase in der Tasche.
    z.f(z.weich([(-5, 0.4), (0, 2.2), (5, 0.4), (5.2, 2.6), (0, 4.4), (-5.2, 2.6)]), _rot);
    z.f(z.zug([(2.6, 3.4), (5, 2.8), (6.4, 9.4), (3.8, 10)]), _rot);
    for (final y in const [5.0, 7.2]) {
      z.g(3 + (y - 5) * 0.3, y + 0.2, 5.4 + (y - 5) * 0.3, y - 0.4, 0.7, Filz.hell);
    }
    z.f(z.zug([(-7.8, 9.4), (-6.2, 8.2), (-3, 13.4)]), const Color(0xFFEE8B34));
    z.g(-7.2, 9, -8.2, 7.4, 0.5, _gruen);
    z.g(-6.8, 8.6, -6.8, 6.8, 0.5, _gruen);
  },
  'wetter': (z) {
    z
      ..arm(-1, (12.4, 6), (12.6, 12.6), _gelb, faust: const Color(0xFFFBE7A0))
      ..arm(1, (12.4, 6), (12.6, 12.6), const Color(0xFF6E93B8), faust: const Color(0xFFBFD3E6));
    final p = z.rumpf(schulter: 8.2, hueft: 6.6, bauch: 1);
    z.c
      ..save()
      ..clipRect(const Rect.fromLTRB(-20, -2, 0, 22));
    z.f(p, _gelb);
    z.c
      ..restore()
      ..save()
      ..clipRect(const Rect.fromLTRB(0, -2, 20, 22));
    z.f(p, const Color(0xFF7C9FC2));
    z.c.restore();
    z.l(z.zug([(0, 0.4), (-0.7, 3), (0.7, 6), (-0.7, 9), (0.7, 12), (-0.7, 15), (0.5, 18), (0, 21)], zu: false), 0.42);
    for (var i = 0; i < 9; i++) {
      final d = Offset.fromDirection(i * math.pi * 2 / 9, 1);
      z.g(-4 + d.dx * 2.5, 7.4 + d.dy * 2.5, -4 + d.dx * 3.5, 7.4 + d.dy * 3.5, 0.5, const Color(0xFFE07B2C));
    }
    z.k(-4, 7.4, 1.9, const Color(0xFFF6A033));
    z.f(z.weich([(1.4, 8.4), (1.8, 6), (3.6, 5), (5.4, 5.6), (6.8, 7.2), (6.2, 8.8), (3.6, 9.2)]), Filz.hell);
    for (final (x, a, b) in const [(1.9, 10.2, 17.2), (3.1, 10.0, 19.4), (4.3, 10.2, 16.2), (5.5, 9.8, 18.4)]) {
      z.g(x, a, x, b, 0.42, const Color(0xFF2F5F9A));
      z.f(z.weich([(x, b), (x + 0.55, b + 1.1), (x, b + 1.6), (x - 0.55, b + 1.1)]), const Color(0xFFA9D0F0), rand: 0.24, striche: false);
    }
  },
  'umschlag': (z) {
    for (final r in const [-1.0, 1.0]) {
      z.f(z.zug([(r * 10, 7.4), (r * 13.6, 8.6), (r * 13.2, 12.2), (r * 10, 11.6)]), const Color(0xFFD9BE8A));
      z.g(r * 13.3, 9.2, r * 13.1, 11.6, 0.8, const Color(0xFF8E7448));
    }
    z.f(z.zug([(-10.6, 1.6), (10.6, 1.6), (10.2, 21), (-10.2, 21)]), const Color(0xFFDDC391));
    z.l(z.zug([(-10.4, 20.6), (-1.4, 11.4)], zu: false), 0.36, const Color(0xFF9A7E4E));
    z.l(z.zug([(10.4, 20.6), (1.4, 11.4)], zu: false), 0.36, const Color(0xFF9A7E4E));
    z.f(z.zug([(-10.6, 1.6), (10.6, 1.6), (1, 12.2), (-1, 12.2)]), const Color(0xFFE8D2A4));
    z.k(0, 11.4, 1.5, _rot);
    z.punkt(-0.3, 11, 0.35, const Color(0x99FFFFFF));
    // Eine Briefmarke mit einem Mond, von Hand.
    z.f(z.zug([(5, 12.4), (9, 12.2), (9.2, 17.4), (5.2, 17.6)]), const Color(0xFF4C6FA8));
    z.f(
      Path()
        ..moveTo(7.6, 13.2)
        ..quadraticBezierTo(5.6, 14.8, 7.8, 16.6)
        ..quadraticBezierTo(6.9, 14.9, 7.6, 13.2)
        ..close(),
      _gelb,
      rand: 0.2,
      striche: false,
    );
    for (var i = 0; i < 3; i++) {
      z.l(z.weich([(0.8, 13.8 + i * 1.2), (2.2, 13.3 + i * 1.2), (3.6, 13.9 + i * 1.2), (4.6, 13.4 + i * 1.2), (3.6, 13.9 + i * 1.2), (2.2, 13.4 + i * 1.2)]), 0.26, const Color(0xAA2B2533));
    }
  },
  'overall': (z) {
    z
      ..arm(-1, (12.8, 6), (12, 13), const Color(0xFFF1EBDD), faust: const Color(0xFFD8B06A), dick: 3.6)
      ..arm(1, (12.8, 6), (10.6, 12.4), const Color(0xFFF1EBDD), faust: const Color(0xFFD8B06A), dick: 3.6);
    z.f(z.rumpf(schulter: 8.2), const Color(0xFFF1EBDD));
    // Viel zu weit: Er steht an den Seiten ab.
    z.f(z.zug([(-5, 7.2), (5, 7.2), (6, 12), (9.4, 14), (9.6, 21), (-9.6, 21), (-9.4, 14), (-6, 12)]), _blau);
    for (final r in const [-1.0, 1.0]) {
      z.f(z.zug([(r * 3.4, 0.6), (r * 5, 0.8), (r * 4.8, 8.6), (r * 3.2, 8.6)]), _blau);
      z.k(r * 4, 8.4, 0.75, _messing, rand: 0.3);
    }
    z.f(z.zug([(-2.6, 10), (2.6, 10), (2.3, 13.6), (0, 14.6), (-2.3, 13.6)]), ton(_blau, 0.14));
    z.g(-1, 10.6, -1.4, 7.6, 0.8, _gelb);
    z.g(0.8, 10.8, 1, 8.4, 0.5, _rot);
    // Die Werkzeugtasche zieht nach rechts.
    z.f(z.zug([(-9.4, 16.2), (9.6, 18), (9.6, 19.6), (-9.4, 17.8)]), Filz.leder);
    z.g(9.4, 13.4, 10.4, 18, 1.1, _grau);
    z.l(z.bogen(8.4, 13.2, 9.4, 11.4, 10.6, 13), 0.9, _grau);
    z.g(12.6, 13, 12.2, 18, 0.9, const Color(0xFFC79055));
    z.f(eckPfad(const Offset(12.7, 12.8), 3.4, 1.5, 0.3), _grau);
    z.f(z.zug([(7.6, 16.2), (13.8, 17), (13.4, 21), (7.8, 21)]), Filz.leder);
  },
  'anzug': (z) {
    const f = Color(0xFF8C8070);
    z.arm(-1, (12, 7), (11.8, 13.4), f);
    z.f(z.rumpf(schulter: 9.2, hueft: 7, bauch: 1.4), f);
    z.f(z.zug([(-2.6, 0), (2.6, 0), (0.6, 12), (-0.6, 12)]), Filz.hell);
    z.f(z.zug([(-0.8, 1.4), (0.8, 1.4), (1.2, 8.6), (0, 10.4), (-1.2, 8.6)]), const Color(0xFF5B7F9A));
    for (final r in const [-1.0, 1.0]) {
      z.f(z.zug([(r * 2.5, -0.4), (r * 5, 2), (r * 3.8, 5), (r * 4.6, 5.8), (r * 0.5, 12.2)]), ton(f, 0.1));
      // Es spannt.
      for (final (a, b) in const [(11.0, 9.6), (12.6, 12.6), (14.2, 15.6)]) {
        z.g(r * 1.4, 12.6 + (a - 12.6) * 0.3, r * 4.4, b, 0.3);
      }
    }
    z.g(0, 12.2, 0, 21, 0.36);
    z.k(0, 12.6, 0.8, _braun);
    // Dieser Knopf hat aufgegeben.
    z.k(8.8, 17.4, 0.8, _braun);
    for (final (a, b) in const [(6.4, 16.8), (6.6, 18.0)]) {
      z.g(a, b, a - 2.4, b + (b < 17 ? -0.5 : 0.4), 0.28);
    }
    z.arm(1, (12.6, 8), (9.6, 9.4), f);
    z.f(z.zug([(7.4, 3.4), (12.2, 4.2), (11.4, 9.4), (6.8, 8.6)]), Filz.hell, striche: false);
    for (var i = 0; i < 3; i++) {
      z.g(8.2 - i * 0.1, 4.8 + i * 1.1, 11.2 - i * 0.2, 5.3 + i * 1.1, 0.26, const Color(0xFF6B7FA8));
    }
  },
  'frack': (z) {
    z.f(z.zug([(-8.2, 12), (-9.8, 21), (9.8, 21), (8.2, 12)]), _schwarz);
    z.arm(-1, (12.4, 6), (12, 13), _schwarz);
    z.f(z.rumpf(schulter: 8.8, hueft: 6), _schwarz);
    z.f(z.zug([(-2.8, 0), (2.8, 0), (3.6, 7), (1.4, 14.6), (0, 16), (-1.4, 14.6), (-3.6, 7)]), Filz.hell);
    for (final y in const [6.0, 9.0, 12.0]) {
      z.k(0, y, 0.55, _messing, rand: 0.26);
    }
    z.f(z.zug([(0, 2.4), (-3.2, 0.9), (-3.2, 4.1)]), _rot);
    z.f(z.zug([(0, 2.4), (3.2, 0.9), (3.2, 4.1)]), _rot);
    z.k(0, 2.4, 0.8, _rot);
    z.arm(1, (13.4, 8), (11.6, 3.6), _schwarz);
    z.g(11.2, 5, 14.4, -0.6, 0.6, Filz.leder);
  },
  'koch': (z) {
    z.arm(-1, (12.4, 6), (12, 13), Filz.hell, faust: const Color(0xFFF0C7A6));
    z.f(z.rumpf(schulter: 8.8, hueft: 7, bauch: 2), Filz.hell);
    z.l(z.zug([(-4.6, 1.4), (-3.4, 21)], zu: false), 0.34);
    for (var i = 0; i < 4; i++) {
      z.k(-1.8, 6 + i * 3.8, 0.75, _rot, rand: 0.3);
      z.k(3, 6 + i * 3.8, 0.75, _rot, rand: 0.3);
    }
    z.f(z.zug([(-3.4, 0), (3.4, 0), (0.6, 3.2), (2.2, 6.4), (0, 5.2), (-2.2, 6.4), (-0.6, 3.2)]), _rot);
    // Der Fleck erzählt vom Mittagessen.
    z.f(z.weich([(5, 12), (6.6, 11.4), (7.2, 13), (6, 14.2), (4.8, 13.4)]), const Color(0xFFE38A3A), rand: 0.2, striche: false);
    z.arm(1, (13.4, 8), (11.8, 5.4), Filz.hell, faust: const Color(0xFFF0C7A6));
    z.g(11.6, 7, 13, 0.8, 0.8, const Color(0xFFC79055));
    z.f(ovalPfad(const Offset(13.2, 0), 2.6, 3.4), const Color(0xFFC79055));
  },
  'ringel': (z) {
    z
      ..arm(-1, (12.4, 6), (12, 13), Filz.hell, faust: const Color(0xFFD9A77E))
      ..arm(1, (12.4, 6), (12, 13), Filz.hell, faust: const Color(0xFFD9A77E));
    for (final r in const [-1.0, 1.0]) {
      for (final (x, y) in const [(9.4, 5.2), (10.8, 7.8), (11.6, 10.4)]) {
        z.g(r * (x - 1.4), y + 0.6, r * (x + 1.5), y - 0.3, 0.9, _blau);
      }
    }
    final p = z.rumpf(schulter: 8.4);
    z.f(p, Filz.hell, striche: false, rand: 0);
    z.c
      ..save()
      ..clipPath(p);
    for (var y = 3.4; y < 21; y += 2.9) {
      z.l(z.bogen(-10, y, 0, y + 0.9, 10, y), 1.3, _blau);
    }
    z.c.restore();
    z.l(p);
    z.f(z.zug([(-4.6, 0.2), (4.6, 0.2), (0.7, 5), (-0.7, 5)]), _rot);
    z.f(z.zug([(-0.8, 4.6), (0.8, 4.6), (2.6, 8.8), (0.4, 7.8), (-1.6, 9)]), _rot);
    // Ein Tau über der Schulter.
    z.l(z.bogen(6.6, 1.4, 1, 10, -6.4, 17), 1.9);
    z.l(z.bogen(6.6, 1.4, 1, 10, -6.4, 17), 1.15, const Color(0xFFD9BE8A));
  },
  'ritter': (z) {
    const f = Color(0xFFB9C2CC);
    z
      ..arm(-1, (12.6, 6), (12, 13), f, faust: ton(f, -0.15), dick: 3.6)
      ..arm(1, (12.6, 6), (12, 13), f, faust: ton(f, -0.15), dick: 3.6);
    z.f(z.zug([(-6.6, 14), (6.6, 14), (8.2, 21), (-8.2, 21)]), ton(f, -0.12));
    z.g(-7, 17.4, 7, 17.4, 0.36);
    for (final x in const [-3.4, 0.0, 3.4]) {
      z.g(x * 0.9, 14.4, x * 1.2, 21, 0.3);
    }
    z.f(z.weich([(-7, 2), (0, 0.8), (7, 2), (7.6, 8), (5.8, 14), (0, 16), (-5.8, 14), (-7.6, 8)]), f);
    z.g(0, 1.4, 0, 15.6, 0.36);
    z.l(z.bogen(-5, 4.6, -6, 8, -4.4, 12), 0.9, const Color(0xCCFFFFFF));
    for (final r in const [-1.0, 1.0]) {
      z.f(z.weich([(r * 5.8, 1.4), (r * 9, 0.8), (r * 11, 3.8), (r * 9.8, 6.4), (r * 6.6, 5.4)]), ton(f, 0.1));
      z.punkt(r * 8.6, 3.4, 0.45);
      z.punkt(r * 1.2, 13.4, 0.3);
    }
    // Eine Beule mit Pflaster.
    final p = gedreht(eckPfad(Offset.zero, 4.8, 1.8, 0.8), -0.5, const Offset(3.4, 8));
    z.f(p, const Color(0xFFF0C7A6), striche: false);
    z.punkt(3.4, 8, 0.5, const Color(0xFFC99A74));
  },
  'ballett': (z) {
    z
      ..arm(-1, (13.6, 3), (13.6, 9.4), _rosa, faust: const Color(0xFFF7D9DF), dick: 2)
      ..arm(1, (13.6, 3), (13.6, 9.4), _rosa, faust: const Color(0xFFF7D9DF), dick: 2);
    z.f(z.rumpf(schulter: 7.4, hueft: 4.8), _rosa);
    z.l(z.zug([(-3, 4.6), (3, 7.4), (-3, 9.6), (2.8, 12)], zu: false), 0.4, const Color(0xFFB24E6A));
    z.l(z.zug([(3, 4.6), (-3, 7.4), (3, 9.6), (-2.8, 12)], zu: false), 0.4, const Color(0xFFB24E6A));
    for (final (b, y, h) in const [(13.6, 16.6, 0.06), (12.4, 15.2, 0.16)]) {
      z.f(z.weich([(-b, y + 2), (-b * 0.5, y - 2), (0, y - 2.6), (b * 0.5, y - 2), (b, y + 2), (b * 0.66, y + 4), (b * 0.33, y + 2.6), (0, y + 4.2), (-b * 0.33, y + 2.6), (-b * 0.66, y + 4)]), ton(_rosa, 0.3 + h));
    }
    for (var i = -4; i <= 4; i++) {
      z.g(i * 0.9, 13.6, i * 2.7, 18.4, 0.24, const Color(0xFFB24E6A));
    }
    z.f(z.zug([(-0.2, 13.4), (-3.4, 11.8), (-3.2, 15.2)]), const Color(0xFFD0607F));
    z.f(z.zug([(0.2, 13.4), (3.4, 11.8), (3.2, 15.2)]), const Color(0xFFD0607F));
  },
  'garten': (z) {
    const h = Color(0xFFE4B45A);
    z
      ..arm(-1, (12.4, 6), (12, 13), h, faust: const Color(0xFFB9C77A))
      ..arm(1, (12.4, 6), (12, 13), h, faust: const Color(0xFFB9C77A));
    final p = z.rumpf(schulter: 8.4, hueft: 6.8, bauch: 0.8);
    z.f(p, h, striche: false);
    z.c
      ..save()
      ..clipPath(p);
    for (var i = -10.0; i < 22; i += 2.6) {
      z
        ..g(i, -1, i, 22, 0.55, const Color(0x99B4552E))
        ..g(-12, i, 12, i, 0.55, const Color(0x99B4552E));
    }
    z.c.restore();
    z.l(p);
    z.f(z.zug([(-4.6, 6), (4.6, 6), (5.4, 12), (8.4, 13.4), (8.8, 21), (-8.8, 21), (-8.4, 13.4), (-5.4, 12)]), _gruen);
    z.g(-4.4, 6.2, -2.4, 0.4, 0.8, _gruen);
    z.g(4.4, 6.2, 2.4, 0.4, 0.8, _gruen);
    z.g(1.6, 15, 0.4, 7, 0.7, const Color(0xFF3F7A3C));
    for (var i = 0; i < 9; i++) {
      z.f(gedreht(ovalPfad(const Offset(2.6, 0), 2.6, 1.4), i * math.pi * 2 / 9, const Offset(0.2, 5.6)), _gelb, rand: 0.26, striche: false);
    }
    z.k(0.2, 5.6, 1.7, const Color(0xFF7A4A26));
    z.f(z.zug([(-4.6, 14), (4.6, 14), (4.2, 20), (-4.2, 20)]), ton(_gruen, 0.14));
  },
  'taucher': (z) {
    const f = Color(0xFFE9A33A);
    z
      ..arm(-1, (13, 6), (12.4, 13), f, faust: _schwarz, dick: 4)
      ..arm(1, (13, 6), (12.4, 13), f, faust: _schwarz, dick: 4);
    z.f(z.rumpf(schulter: 9.4, hueft: 7.4, bauch: 1.6), f);
    z.g(-7.2, 15.6, 7.2, 15.6, 1.6, Filz.leder);
    for (final x in const [-5.4, -1.8, 1.8, 5.4]) {
      z.f(eckPfad(Offset(x, 15.8), 2.2, 3, 0.3), _grau);
    }
    z.f(z.weich([(-7, 1.4), (0, -1), (7, 1.4), (6.6, 5), (0, 7.2), (-6.6, 5)]), const Color(0xFFD08A3E));
    for (final (x, y) in const [(-5.4, 3.0), (-2.8, 4.8), (0.0, 5.6), (2.8, 4.8), (5.4, 3.0)]) {
      z.punkt(x, y, 0.5);
    }
    z.l(z.bogen(6.4, 2, 15, -3, 14.6, 10), 1.8);
    z.l(z.bogen(6.4, 2, 15, -3, 14.6, 10), 1.05, _rot);
  },
};

/// Der untere Streifen, neunzehn Einheiten hoch: Beine und woran man sie erkennt.
final Map<String, Filzbild> klappbeine = {
  'luke': (z) {
    z.f(z.zug([(-14, 4), (14, 4), (14.6, 20), (-14.6, 20)]), const Color(0xFFC99A63));
    for (final y in const [7.6, 11.2, 14.8]) {
      z.g(-14.2, y, 14.3, y, 0.32);
    }
    z.f(z.zug([(-9, 3), (-7.6, -0.6), (7.6, -0.6), (9, 3)]), const Color(0xFFA9763F));
    z.f(z.zug([(-9, 3.4), (9, 3.4), (9.8, 15), (-9.8, 15)]), const Color(0xFF2A2333), striche: false);
    z.f(z.zug([(-6, -1), (6, -1), (6.4, 8), (4.4, 13), (-4.4, 13), (-6.4, 8)]), const Color(0xFF6E5B86));
    z.c.drawRect(const Rect.fromLTRB(-9.4, 9, 9.4, 14.8), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x002A2333), Color(0xFF2A2333)]).createShader(const Rect.fromLTRB(-9.4, 8, 9.4, 13)));
    // Das Buch auf dem Rand, und das kleine grüne Licht.
    z.f(z.zug([(-11.6, 13.4), (-6.2, 12.6), (-0.6, 13.6), (-1.2, 17.4), (-6.4, 16.4), (-12, 17.2)]), Filz.hell);
    z.g(-6.2, 12.8, -6.4, 16.4, 0.34);
    for (var i = 0; i < 3; i++) {
      z
        ..g(-11 - i * 0.1, 14.4 + i * 0.8, -7.2, 13.9 + i * 0.8, 0.24, const Color(0xFF7B7486))
        ..g(-5.4, 13.9 + i * 0.8, -1.8, 14.5 + i * 0.8, 0.24, const Color(0xFF7B7486));
    }
    z.s.hauch(const Offset(7.6, 12.8), 5, const Color(0x8074D68A));
    z.g(7.6, 17, 7.6, 13.6, 0.7);
    z.f(z.zug([(5.4, 14), (6.6, 11.4), (8.6, 11.4), (9.8, 14)]), const Color(0xFF58B36C));
    z.f(eckPfad(const Offset(7.6, 17.3), 3.6, 1, 0.3), _messing);
  },
  'schnee': (z) {
    z.f(z.weich([(-15, 17), (-8, 15.6), (2, 16.6), (10, 15.2), (15, 17), (15, 21), (-15, 21)]), const Color(0xFFF2F8FD));
    z.hose(const Color(0xFF6E84A6), schuh: _rot, bis: 14.4);
    z.f(z.zug([(6.2, 6.8), (13.6, 6.8), (14, 15.6), (6, 15.6)]), _rot);
    z.f(z.zug([(7.4, 3.4), (12.6, 3.4), (11, 6.8), (9, 6.8)]), _grau);
    z.k(10, 11.4, 2.4, _gelb);
    maleText(z.c, '6', const Offset(10, 11.5), 3.4, Filz.tinte);
    z.g(6, 12.4, 3.6, 12.4, 0.8, _grau);
    z.g(3.6, 12.4, 3.6, 9.8, 0.8, _grau);
    z.k(3.6, 9.6, 0.8, _braun);
    for (final (x, y, r) in const [(-12.0, 3.0, 1.4), (-9.0, 8.4, 1.1), (-13.0, 11.6, 1.2), (12.8, 1.4, 1.2), (-10.6, 14.0, 0.9), (4.4, 2.0, 1.0)]) {
      z.flocke(x, y, r);
    }
  },
  'regen': (z) {
    z.boden();
    // Links Sommer, rechts Gummistiefel.
    for (final r in const [-1.0, 1.0]) {
      z.f(z.zug([(r * 1.6, 3), (r * 5, 3), (r * 4.6, 15), (r * 2, 15)]), const Color(0xFFF3D3B4));
    }
    z.f(z.zug([(-6, -1), (0, -1), (-0.4, 5.6), (-7.6, 5)]), _gelb);
    z.f(z.zug([(0, -1), (6, -1), (7.6, 5), (0.4, 5.6)]), const Color(0xFF7C9FC2));
    z.f(z.zug([(-8.2, 16.2), (-1.6, 16.2), (-1.6, 17.4), (-8.2, 17.4)]), Filz.leder);
    z.f(z.weich([(-4.8, 14.4), (-1.9, 14.4), (-2, 16), (-7.8, 16), (-7, 15)]), const Color(0xFFF3D3B4));
    z.l(z.bogen(-6.2, 16.2, -4.8, 13.6, -3, 16.2), 0.9, _rot);
    z.f(z.weich([(-15, 18.6), (-1, 18.6), (-1, 19.6), (-15, 19.6)]), const Color(0xFFF7DE8C), rand: 0);
    for (var i = 0; i < 7; i++) {
      final d = Offset.fromDirection(0.2 + i * math.pi * 2 / 7, 1);
      z.g(-11.6 + d.dx * 2.2, 8 + d.dy * 2.2, -11.6 + d.dx * 3.2, 8 + d.dy * 3.2, 0.5, const Color(0xFFE07B2C));
    }
    z.k(-11.6, 8, 1.6, const Color(0xFFF6A033));
    z.f(ovalPfad(const Offset(6.4, 18), 16, 3), const Color(0xFFA9CBE6));
    z.f(z.zug([(1.4, 8.6), (5.6, 8.6), (5.4, 14), (8.6, 15), (9, 17.4), (1.6, 17.4)]), const Color(0xFF3C6EA6));
    z.g(1.6, 10, 5.4, 10, 0.7, Filz.hell);
    for (final (x, y) in const [(9.4, 2.0), (12.4, 5.0), (8.6, 7.0), (11.4, 9.8), (13.8, 12.0), (10.6, 13.2)]) {
      z.g(x, y, x - 0.7, y + 2, 0.5, const Color(0xFF3F7CC0));
    }
  },
  'papier': (z) {
    z.boden();
    z.struempfe(const Color(0xFF7A5B8E), const Color(0xFFF6EBD8), const Color(0xFFD2583E), schuh: _schwarz);
    for (final (i, (x, y)) in const [(-12.4, 15.6), (-9.6, 17.6), (-13.0, 11.8), (9.4, 12.4), (12.6, 9.6), (-10.4, 8.2), (8.6, 8.0), (0.2, 18.2)].indexed) {
      final w = i * 0.9;
      z.f(gedreht(z.zug([(-1.3, -0.8), (1.1, -1), (1.4, 0.7), (-1, 1)]), w, Offset(x, y)), [_gelb, _blau, _rosa, _gruen, _rot][i % 5], rand: 0.28, striche: false);
    }
    // Der Kleistertopf mit Pinsel, und die Schere.
    z.g(11.6, 14, 14, 8.8, 0.8, const Color(0xFFC79055));
    z.f(z.zug([(8.8, 13.6), (14, 13.6), (13.4, 18.4), (9.4, 18.4)]), const Color(0xFFE6E2F0));
    z.f(ovalPfad(const Offset(11.4, 13.6), 5.2, 1.6), Filz.hell);
    z.f(z.weich([(12.6, 13.8), (13.8, 13.8), (13.6, 16), (13.1, 16.8), (12.7, 15.6)]), Filz.hell, rand: 0.24, striche: false);
    z
      ..g(-13.8, 5.6, -8.8, 1.8, 0.8, _grau)
      ..g(-13.8, 1.8, -8.8, 5.6, 0.8, _grau);
    z.l(kreisPfad(const Offset(-14, 1), 1.1), 0.7, _rot);
    z.l(kreisPfad(const Offset(-14, 6.4), 1.1), 0.7, _rot);
  },
  'gong': (z) {
    z.boden();
    z.hose(const Color(0xFF3F6EA8), weit: 1.4, schuh: const Color(0xFF6B4527), bis: 14.6);
    z.f(z.zug([(-7.2, 12.8), (-0.9, 12.8), (-0.8, 14.8), (-7.4, 14.8)]), ton(const Color(0xFF3F6EA8), 0.3));
    z.f(z.zug([(7.2, 12.8), (0.9, 12.8), (0.8, 14.8), (7.4, 14.8)]), ton(const Color(0xFF3F6EA8), 0.3));
    z
      ..g(7.6, 18, 7.6, 1, 0.9, Filz.leder)
      ..g(15, 18, 15, 1, 0.9, Filz.leder)
      ..g(6.6, 1, 16, 1, 1.1, Filz.leder)
      ..g(9.6, 1.4, 9.9, 5, 0.3)
      ..g(13, 1.4, 12.7, 5, 0.3);
    z.k(11.3, 8.8, 4.4, _messing);
    z.l(kreisPfad(const Offset(11.3, 8.8), 2.9), 0.34, const Color(0xFF8A6420));
    z.k(11.3, 8.8, 1.2, ton(_messing, 0.25), rand: 0.3);
    for (final (r, w) in const [(6.0, 0.4), (7.2, 0.34)]) {
      z.c.drawArc(Rect.fromCircle(center: const Offset(11.3, 8.8), radius: r), math.pi - w, w * 2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = Filz.tinte);
    }
    // Das war keine Absicht.
    for (final (x, y) in const [(-9.6, 2.4), (-11.6, 4.8), (-9.2, 6.6)]) {
      z.f(z.weich([(x, y - 1.2), (x + 0.7, y + 0.3), (x, y + 0.9), (x - 0.7, y + 0.3)]), const Color(0xFFA9D0F0), rand: 0.28, striche: false);
    }
  },
  'heizung': (z) {
    z.boden();
    z.hose(const Color(0xFF7A7064), weit: 0.2, schuh: const Color(0xFF6B4527));
    for (var i = 0; i < 4; i++) {
      z.f(eckPfad(Offset(-13.4 + i * 1.9, 9.6), 1.9, 12, 0.8), const Color(0xFFF1EEE6));
    }
    z
      ..g(-13.4, 15.8, -13.4, 18, 0.7)
      ..g(-7.8, 15.8, -7.8, 18, 0.7)
      ..g(-6.8, 5.2, -5.4, 5.2, 0.9, _grau);
    z.f(eckPfad(const Offset(-5.2, 5.2), 1.6, 2.6, 0.4), _rot);
    // Die Zange klopft, der Heizkörper antwortet.
    z.g(12.8, 12.6, 9, 4.8, 1.3, _grau);
    z.l(z.weich([(8.6, 5), (7.2, 3.6), (7.6, 1.8), (9, 2.6), (9.6, 1.4), (10.8, 2.8), (10, 4.8)]), 0.9, _grau);
    z.g(12.8, 12.6, 13.8, 14.8, 1.9, _rot);
    for (final (a, b, x, y) in const [(-10.6, 1.8, -10.6, -0.4), (-12.8, 2.2, -13.9, 0.4), (-8.4, 2.2, -7.4, 0.4)]) {
      z.g(a, b, x, y, 0.42);
    }
  },
  'spitze': (z) {
    z.f(ovalPfad(const Offset(0, 17.6), 22, 3.6), const Color(0xFFFBE7A0), rand: 0, striche: false);
    for (final r in const [-1.0, 1.0]) {
      z.f(z.zug([(r * 1, 2.4), (r * 4.4, 2.4), (r * 2.8, 13), (r * 0.6, 13)]), const Color(0xFFF7D9DF));
      z.f(z.zug([(r * 0.4, 12.4), (r * 3, 12.4), (r * 1.6, 18), (r * 0.7, 18)]), const Color(0xFFD0607F));
      z
        ..g(r * 0.7, 11.6, r * 3.4, 9.4, 0.42, const Color(0xFFB24E6A))
        ..g(r * 3.2, 11.6, r * 0.9, 9.4, 0.42, const Color(0xFFB24E6A));
    }
    z.f(z.zug([(-6, -1), (6, -1), (6.4, 2.4), (3, 3.8), (0, 2.8), (-3, 3.8), (-6.4, 2.4)]), ton(_rosa, 0.3));
    for (final r in const [-1.0, 1.0]) {
      z.l(z.bogen(r * 6.6, 9, r * 9.8, 12, r * 7.4, 15.6), 0.42);
      z.l(z.bogen(r * 8.8, 8, r * 12.8, 12, r * 9.8, 16.4), 0.34);
    }
  },
  'beet': (z) {
    z.hose(const Color(0xFF6B7F5A), schuhe: false, bis: 11);
    for (final r in const [-1.0, 1.0]) {
      z.f(z.zug([(r * 1.2, 9), (r * 5.8, 9), (r * 5.6, 14.6), (r * 8.4, 15.6), (r * 8.6, 18), (r * 1.4, 18)]), const Color(0xFF3F7A3C));
    }
    z.f(z.weich([(-15, 17), (-9, 15.8), (0, 16.8), (9, 15.8), (15, 17), (15, 21), (-15, 21)]), const Color(0xFF7A5232));
    for (final (x, h, f) in const [(-12.6, 6.0, _rot), (-9.6, 9.6, _gelb), (-13.8, 11.8, _rosa)]) {
      z.g(x, 16.6, x, h, 0.6, _gruen);
      z.f(gedreht(ovalPfad(const Offset(1.2, 0), 2.4, 1), -0.6, Offset(x, (16.6 + h) / 2)), _gruen, rand: 0.24, striche: false);
      for (var i = 0; i < 5; i++) {
        z.f(kreisPfad(Offset(x, h) + Offset.fromDirection(i * math.pi * 2 / 5, 1.3), 0.95), f, rand: 0.26, striche: false);
      }
      z.k(x, h, 0.8, const Color(0xFFFBF0C8), rand: 0.26);
    }
    // Die Kanne gießt vor allem den Stiefel.
    z.l(z.bogen(9.6, 4, 13.4, -0.4, 14.6, 6), 0.9, _blau);
    z.f(z.zug([(9.4, 4), (14.8, 4), (15, 10.4), (9.2, 10.4)]), _blau);
    z.f(z.zug([(9.4, 8.6), (6.6, 4.4), (7.6, 3.6), (9.6, 6)]), _blau);
    for (final (x, y) in const [(5.8, 6.0), (6.6, 7.6), (5.4, 8.4), (6.2, 10.4)]) {
      z.g(x, y, x - 0.3, y + 1.2, 0.45, const Color(0xFF3F7CC0));
    }
  },
  'topf': (z) {
    z.boden();
    z.hose(const Color(0xFFE9E6EE), schuh: const Color(0xFFD9D2C4));
    for (final r in const [-1.0, 1.0]) {
      for (var y = 1.4; y < 15; y += 2.4) {
        for (var i = 0; i < 2; i++) {
          z.c.drawRect(Rect.fromLTWH(r * 3.3 - 1.7 + i * 1.8 + ((y ~/ 2.4).isEven ? 0.0 : 0.6), y, 1.1, 1.1), Paint()..color = const Color(0xFF6B6678));
        }
      }
    }
    z.f(z.zug([(7, 8.6), (15, 8.6), (14.4, 17), (7.6, 17)]), _rot);
    z.f(eckPfad(const Offset(11, 8.6), 9, 1.6, 0.6), ton(_rot, -0.12));
    // Übergekocht.
    for (final (x, h, w) in const [(8.0, 16.4, -1.8), (10.0, 13.4, -0.8), (12.2, 17.6, 0.8), (14.0, 14.4, 1.8)]) {
      z.l(z.bogen(x, 7.6, x + w * 1.6, 5.4, x + w, h), 1.15);
      z.l(z.bogen(x, 7.6, x + w * 1.6, 5.4, x + w, h), 0.62, const Color(0xFFF7DC8E));
    }
    for (final x in const [8.6, 11.0, 13.4]) {
      z.l(z.weich([(x, 5), (x + 0.8, 3.6), (x, 2.2), (x + 0.6, 0.8), (x, 2.2), (x + 0.7, 3.6)]), 0.34, const Color(0xFF8D8697));
    }
    z.f(z.weich([(-13.6, 17), (-9, 16), (-8, 17.6), (-12, 18.6)]), const Color(0xFFF7DC8E), striche: false, rand: 0.3);
  },
  'anker': (z) {
    z.f(z.zug([(-15, 15.4), (15, 15.4), (15, 21), (-15, 21)]), const Color(0xFFC99A63));
    z.g(-15, 18, 15, 18, 0.32);
    z.hose(const Color(0xFF34568A), weit: 2.4, bis: 14.8);
    z
      ..g(11, 3.4, 11, 14.6, 1.5)
      ..g(11, 3.4, 11, 14.6, 0.8, _grau)
      ..g(8.8, 6, 13.2, 6, 1.4)
      ..g(8.8, 6, 13.2, 6, 0.7, _grau);
    z.l(z.bogen(6.8, 11.6, 11, 18.4, 15.2, 11.6), 1.7);
    z.l(z.bogen(6.8, 11.6, 11, 18.4, 15.2, 11.6), 0.95, _grau);
    z.l(kreisPfad(const Offset(11, 2.2), 1.3), 1);
    z.l(kreisPfad(const Offset(11, 2.2), 1.3), 0.5, _grau);
    // Das Tau hat ein Bein gefangen.
    final t = z.weich([(11, 1), (4, 4), (-7.6, 9), (-7, 11.6), (0.6, 10.6), (-1, 13), (-8.4, 13), (-13, 16.8), (-9, 12.6), (-1.6, 12.4), (0, 10.4), (-7, 11), (-7.2, 9.4), (4, 4.6)]);
    z.l(t, 1.2);
    z.l(t, 0.7, const Color(0xFFD9BE8A));
  },
  'noten': (z) {
    z.boden();
    z.hose(_schwarz);
    z
      ..g(11, 6, 11, 14.8, 0.8, _grau)
      ..g(11, 14.8, 7.8, 18, 0.7, _grau)
      ..g(11, 14.8, 14.2, 18, 0.7, _grau)
      ..g(11, 14.8, 11, 18.2, 0.7, _grau);
    z.f(z.zug([(7.4, 0.6), (15, 1.6), (14.2, 7), (6.8, 6)]), _grau);
    for (final (x, y, w) in const [(-10.4, 3.4, -0.3), (-12.0, 10.6, 0.5), (-9.4, 16.2, -0.1), (10.8, 3.6, 0.13)]) {
      z.f(gedreht(eckPfad(Offset.zero, 5, 3.8), w, Offset(x, y)), Filz.hell, striche: false);
      z.c
        ..save()
        ..translate(x, y)
        ..rotate(w);
      for (final v in const [-0.9, 0.5]) {
        z.g(-1.9, v, 1.9, v, 0.2, const Color(0xFF7B7486));
      }
      for (final (a, b) in const [(-1.2, -0.7), (0.4, -1.1), (1.2, 0.7)]) {
        z
          ..punkt(a, b, 0.42)
          ..g(a + 0.36, b, a + 0.36, b - 1.1, 0.2);
      }
      z.c.restore();
    }
  },
  'hund': (z) {
    z.boden();
    const f = Color(0xFFB98A5E);
    z.hose(const Color(0xFF7C8F6A));
    // Er lässt nicht los.
    z.f(z.weich([(8.6, 9), (13, 9.4), (14.6, 12), (14, 15), (9.6, 15), (7.6, 12.4)]), f);
    for (final x in const [9.4, 12.8]) {
      z.f(eckPfad(Offset(x, 16.2), 1.5, 3.4, 0.6), f);
    }
    z.l(z.bogen(14.2, 10.4, 16, 8, 14.6, 5.8), 1.5);
    z.l(z.bogen(14.2, 10.4, 16, 8, 14.6, 5.8), 0.8, f);
    z.f(z.weich([(5, 10.6), (6.4, 7.6), (9.4, 6.8), (11, 9), (10, 11.6), (7, 12.2)]), f);
    z.f(z.weich([(9, 7), (11.6, 7), (12.2, 10.2), (10.8, 11.4), (9.8, 9)]), ton(f, -0.25));
    z.punkt(7.6, 9, 0.42);
    z.punkt(5.2, 10.2, 0.75);
    z.f(z.zug([(4.6, 11.2), (6.8, 11.8), (6.2, 13), (4.4, 12.6)]), const Color(0xFF7C8F6A), striche: false);
    for (final (a, b, x, y) in const [(3.4, 8.4, 2.4, 7.0), (4.4, 7.4, 4.0, 5.8)]) {
      z.g(a, b, x, y, 0.36);
    }
  },
  'rollen': (z) {
    z.hose(const Color(0xFF4F9A97), schuhe: false, bis: 13);
    for (final r in const [-1.0, 1.0]) {
      final x = r > 0 ? 1.4 : -6.6;
      z.f(z.zug([(x, 11), (x + 3.6, 11), (x + 3.6, 13.4), (x + 6.6, 14.4), (x + 6.8, 16), (x, 16)]), _rot);
      z.g(x + 0.8, 12.6, x + 3, 12.6, 0.5, Filz.hell);
      z
        ..k(x + 1.2, 17, 1, _gelb, rand: 0.34)
        ..k(x + 5.4, 17, 1, _gelb, rand: 0.34);
    }
    for (final (y, a, b) in const [(5.0, -14.0, -9.4), (9.0, -12.6, -8.4), (13.0, -14.6, -9.6), (16.8, -13.0, -8.8)]) {
      z.g(a, y, b, y, 0.42);
    }
    z.g(-14, 18.4, 14, 18.4, 0.34, const Color(0xFF8D8697));
  },
};
