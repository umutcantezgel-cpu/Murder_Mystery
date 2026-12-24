import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Wo die Uhr und das Taschentuch liegen.
class Uhrplan {
  Uhrplan(Rect frei, Size g) {
    if (frei.height > frei.width) {
      m = math.min(frei.width / 50, frei.height / 86);
      uhr = Offset(frei.center.dx, frei.top + 32 * m);
      tuch = Rect.fromCenter(center: Offset(frei.center.dx, frei.top + 68 * m), width: 46 * m, height: 25 * m);
    } else {
      m = math.min(frei.width / 104, (g.height - frei.top) / 62);
      uhr = Offset(frei.center.dx - 22 * m, frei.top + 31.5 * m);
      tuch = Rect.fromCenter(center: Offset(frei.center.dx + 26 * m, frei.top + 26 * m), width: 42 * m, height: 36 * m);
    }
  }

  late final double m;
  late final Offset uhr;
  late final Rect tuch;

  Offset _an(Offset o) => uhr + o * m;
  Offset get krone => _an(const Offset(0, -23.4));

  /// Die Kerbe, an der ein Daumennagel Platz findet.
  Offset get kerbe => _an(Offset.fromDirection(kerbwinkel, 18.4));
  static const kerbwinkel = -0.45;
  Offset get sperrrad => _an(Uhrbild.sperrrad);
  Offset schraube(int i) => _an(Uhrbild.schrauben[i]);

  /// Wo die Teile am Ende liegen.
  Offset get deckelplatz => tuch.topLeft + Offset(tuch.width * 0.2, tuch.height * 0.36);
  Offset get werkplatz => tuch.topLeft + Offset(tuch.width * 0.62, tuch.height * 0.5);
  Offset schraubenplatz(int i) => tuch.topLeft + Offset(tuch.width * (0.1 + 0.09 * i), tuch.height * (0.82 - 0.04 * (i % 2)));
}

/// Eine silberne Taschenuhr von hinten, Stück für Stück zu öffnen. Die Mitte liegt bei null, das Gehäuse ist zwanzig groß.
abstract final class Uhrbild {
  static const sperrrad = Offset(-5, -5.6), schrauben = [Offset(9.4, -8.6), Offset(-11.8, 4.6), Offset(5.4, 12.2)];
  static const unruh = Offset(5.4, 3.4);
  static const _silber = Color(0xFFC3C7CB), _messing = Color(0xFFD0A95C), _stahl = Color(0xFF9BA3AA), _blau = Color(0xFF3E6A9C);

  static void tisch(Canvas c, Size g, Uhrplan p) {
    final s = Stift(c, 161), z = MaterialZufall(161), m = p.m, alles = Offset.zero & g;
    // Eine Filzunterlage, wie Uhrmacher sie mögen.
    c.drawRect(alles, Paint()..shader = RadialGradient(center: Alignment(p.uhr.dx / g.width * 2 - 1, p.uhr.dy / g.height * 2 - 1), radius: 1.1, colors: const [Color(0xFF5F7F6A), Color(0xFF3B5546), Color(0xFF1C2A24)], stops: const [0, 0.5, 1]).createShader(alles));
    for (var i = 0; i < 900; i++) {
      final o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height));
      c.drawLine(o, o + Offset(z.zwischen(-0.8, 0.8), z.zwischen(-0.8, 0.8)) * m, Paint()..strokeWidth = 0.09 * m..color = i.isEven ? const Color(0x18FFFFFF) : const Color(0x1E000000));
    }
    // Das Taschentuch, weiß mit blauem Rand, frisch gefaltet.
    final t = p.tuch;
    c
      ..save()
      ..translate(t.center.dx, t.center.dy)
      ..rotate(-0.03)
      ..translate(-t.center.dx, -t.center.dy);
    final tuch = Path()..moveTo(t.left, t.top + 0.6 * m);
    for (var i = 1; i <= 8; i++) {
      tuch.lineTo(t.left + t.width * i / 8, t.top + z.zwischen(-0.5, 0.5) * m);
    }
    for (var i = 1; i <= 6; i++) {
      tuch.lineTo(t.right + z.zwischen(-0.5, 0.5) * m, t.top + t.height * i / 6);
    }
    for (var i = 7; i >= 0; i--) {
      tuch.lineTo(t.left + t.width * i / 8, t.bottom + z.zwischen(-0.5, 0.5) * m);
    }
    tuch.close();
    s.koerper(tuch, const Color(0xFFEFEDE6), h: 1 * m, glanz: 0.1, tief: 0.12, kante: 0.12 * m);
    c
      ..save()
      ..clipPath(tuch);
    for (final d in const [1.6, 2.6]) {
      c.drawRect(t.deflate(d * m), Paint()..style = PaintingStyle.stroke..strokeWidth = (d < 2 ? 0.7 : 0.22) * m..color = const Color(0xAA6C8FB0));
    }
    for (final x in const [0.34, 0.67]) {
      c.drawRect(Rect.fromLTWH(t.left + t.width * x - 1.4 * m, t.top, 2.8 * m, t.height), Paint()..shader = const LinearGradient(colors: [Color(0x00000000), Color(0x1C000000), Color(0x22FFFFFF), Color(0x00FFFFFF)]).createShader(Rect.fromLTWH(t.left + t.width * x - 1.4 * m, t.top, 2.8 * m, t.height)));
    }
    c.drawRect(Rect.fromLTWH(t.left, t.center.dy - 1.4 * m, t.width, 2.8 * m), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x1A000000), Color(0x22FFFFFF), Color(0x00FFFFFF)]).createShader(Rect.fromLTWH(t.left, t.center.dy - 1.4 * m, t.width, 2.8 * m)));
    c
      ..restore()
      ..restore();
  }

  static const blatt = Rect.fromLTRB(-24, -36, 24, 24);

  /// Das leere Gehäuse mit Bügel, ohne Krone. Am Boden liegt etwas, das nicht dorthin gehört.
  static void gehaeuse(Canvas c) {
    final s = Stift(c, 162), z = MaterialZufall(162);
    c.drawOval(Rect.fromCenter(center: const Offset(1.4, 2.4), width: 43, height: 43), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8));
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCenter(center: const Offset(0, -28.4), width: 13, height: 12))
      ..addOval(Rect.fromCenter(center: const Offset(0, -28.6), width: 9.6, height: 8.6));
    s
      ..metall(ring, _silber, h: 0.8)
      ..metall(eckPfad(const Offset(0, -20.4), 5, 4, 0.6), _silber, h: 0.4)
      ..metall(kreisPfad(Offset.zero, 20), _silber, h: 0.6)
      ..metall(kreisPfad(Offset.zero, 18.6), ton(_silber, 0.12), h: 0)
      ..koerper(kreisPfad(Offset.zero, 17), const Color(0xFF6E7479), h: 0, glanz: 0.1, tief: 0.5, kante: 0.4);
    c.drawCircle(Offset.zero, 17, Paint()..shader = const RadialGradient(colors: [Color(0x00000000), Color(0x00000000), Color(0x99000000)], stops: [0, 0.72, 1]).createShader(Rect.fromCircle(center: Offset.zero, radius: 17)));
    for (var r = 2.0; r < 15; r += 1.1) {
      s.linie(kreisPfad(Offset.zero, r), const Color(0x18FFFFFF), 0.12);
    }
    // Ein Stück Papier, gefaltet, und ein dunkler Rand, der ein Profil sein könnte.
    s
      ..papier(gedreht(eckPfad(Offset.zero, 12, 14, 0.2), 0.22, const Offset(-1, 1)), const Color(0xFFEDE4CF), h: 0.5, fasern: 14)
      ..koerper(gedreht(Path()..moveTo(-6, -7)..lineTo(-0.8, -7)..cubicTo(0.8, -6, 0.9, -4.4, 0.8, -3.4)..cubicTo(0.6, -2.8, 0.5, -2.6, 0.8, -2.2)..lineTo(2.3, 0)..quadraticBezierTo(2, 0.5, 1.1, 0.5)..lineTo(1.6, 1.3)..lineTo(1, 1.7)..lineTo(1.5, 2.3)..quadraticBezierTo(0.9, 2.7, 1.1, 3.2)..cubicTo(1.6, 4.4, 0.4, 5, -1.2, 4.8)..cubicTo(-2, 5.4, -1.6, 6.2, -0.6, 7)..lineTo(-6, 7)..close(), 0.22, const Offset(-1, 1)), const Color(0xFF2A2725), h: 0, glanz: 0.04, tief: 0.1, kante: 0);
    for (var i = 0; i < 12; i++) {
      final a = z.zwischen(0, 2 * math.pi), q = Offset.fromDirection(a, z.zwischen(18.8, 19.7));
      s.strich(q, q + Offset(z.zwischen(-0.6, 0.6), z.zwischen(-0.6, 0.6)), const Color(0x55404448), 0.1);
    }
  }

  /// Die Krone, [d] ist, wie weit sie draußen ist.
  static void krone(Canvas c, double d) {
    final s = Stift(c, 163), y = -23.4 - 2.6 * d;
    if (d > 0.02) s.metall(eckPfad(Offset(0, (-21.4 + y + 1.8) / 2), 1.6, (-21.4 - y).abs(), 0.2), _messing, h: 0.1);
    final k = eckPfad(Offset(0, y), 6.4, 3.8, 0.9);
    s.metall(k, _silber, h: 0.4);
    for (var i = -5; i <= 5; i++) {
      final x = 3 * math.sin(i * 0.28);
      s.strich(Offset(x, y - 1.6), Offset(x, y + 1.6), const Color(0x66404448), 0.22);
    }
    s.strich(Offset(-2.6, y - 1.1), Offset(2.6, y - 1.1), const Color(0x88FFFFFF), 0.24);
  }

  /// Der hintere Deckel, mit einem Strahlenmuster und drei Beulen.
  static void deckel(Canvas c) {
    final s = Stift(c, 164);
    s
      ..metall(kreisPfad(Offset.zero, 18.6), _silber, h: 0.7)
      ..koerper(kreisPfad(Offset.zero, 17.4), ton(_silber, 0.05), h: 0, glanz: 0.35, tief: 0.24, kante: 0.12);
    // Guilloche: feine Wellen, die im Licht wandern.
    for (var i = 0; i < 72; i++) {
      final a = i / 72 * 2 * math.pi, p = Path();
      for (var r = 6.4; r <= 16.4; r += 0.8) {
        final q = Offset.fromDirection(a + 0.05 * math.sin(r * 1.6), r);
        r == 6.4 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      s.linie(p, i.isEven ? const Color(0x40505860) : const Color(0x50FFFFFF), 0.16);
    }
    s
      ..koerper(kreisPfad(Offset.zero, 6), ton(_silber, 0.16), h: 0.1, glanz: 0.3, tief: 0.2, kante: 0.14)
      ..linie(kreisPfad(Offset.zero, 5.2), const Color(0x66505860), 0.14);
    // Ein Monogramm: ein geschwungenes L.
    s
      ..linie(Path()..moveTo(1.8, -2.9)..cubicTo(-0.6, -4.6, -1.6, -1.4, -0.8, 0.8)..cubicTo(-0.4, 2.6, -2.6, 3.4, -3, 2.2)..cubicTo(-3, 1, 0, 2.4, 1.6, 2.8)..cubicTo(2.6, 3, 3.2, 2.4, 3.2, 1.8), const Color(0xCC4A5158), 0.5)
      ..linie(Path()..moveTo(1.9, -2.7)..cubicTo(-0.4, -4.3, -1.4, -1.3, -0.6, 0.9), const Color(0x88FFFFFF), 0.14);
    for (final (o, r) in const [(Offset(-10, 8), 2.6), (Offset(9.6, -9.4), 1.9), (Offset(-7.6, -11), 1.5)]) {
      c.drawCircle(o, r, Paint()..shader = RadialGradient(center: const Alignment(0.3, 0.4), colors: const [Color(0x44000000), Color(0x18000000), Color(0x00FFFFFF)], stops: const [0, 0.6, 1]).createShader(Rect.fromCircle(center: o, radius: r)));
      c.drawArc(Rect.fromCircle(center: o, radius: r * 0.8), 0.2, 1.4, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = const Color(0x88FFFFFF));
    }
    // Die Kerbe für den Daumennagel.
    final k = Offset.fromDirection(Uhrplan.kerbwinkel, 18);
    s.koerper(gedreht(eckPfad(Offset.zero, 1.6, 5.4, 0.7), Uhrplan.kerbwinkel, k), const Color(0xFF50565C), h: 0, glanz: 0, tief: 0.2, kante: 0.1);
  }

  static Path _zahnrad(double r, int n, double tief) {
    final p = Path();
    for (var i = 0; i < n; i++) {
      final a = i / n * 2 * math.pi, w = math.pi / n;
      final o = [Offset.fromDirection(a - w * 0.9, r - tief), Offset.fromDirection(a - w * 0.3, r), Offset.fromDirection(a + w * 0.3, r), Offset.fromDirection(a + w * 0.9, r - tief)];
      if (i == 0) p.moveTo(o[0].dx, o[0].dy);
      for (final q in o) {
        p.lineTo(q.dx, q.dy);
      }
    }
    return p..close();
  }

  /// Ein Rad aus Messing mit Speichen und Zähnen.
  static void raedchen(Canvas c, Stift s, Offset o, double r, int n, Color f, {int speichen = 5}) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    final p = _zahnrad(r, n, r * 0.09)..fillType = PathFillType.evenOdd;
    for (var i = 0; i < speichen; i++) {
      final a = i / speichen * 2 * math.pi, w = math.pi / speichen * 0.74;
      p.addPath(Path()..moveTo(math.cos(a - w) * r * 0.34, math.sin(a - w) * r * 0.34)..arcTo(Rect.fromCircle(center: Offset.zero, radius: r * 0.76), a - w, 2 * w, false)..lineTo(math.cos(a + w) * r * 0.34, math.sin(a + w) * r * 0.34)..close(), Offset.zero);
    }
    s
      ..metall(p, f, h: 0.4)
      ..metall(kreisPfad(Offset.zero, r * 0.2), _stahl, h: 0.1);
    c.restore();
  }

  static void _stein(Stift s, Offset o, [double r = 0.9]) => s
    ..metall(kreisPfad(o, r * 1.6), const Color(0xFFE3C988), h: 0)
    ..koerper(kreisPfad(o, r), const Color(0xFFC77A94), h: 0, glanz: 0.6, tief: 0.3, kante: 0.08)
    ..kreis(o, r * 0.3, const Color(0xFF3A2A30));

  /// Das Werk ohne Sperrrad, Unruh und Schrauben.
  static void werk(Canvas c) {
    final s = Stift(c, 165);
    c.drawCircle(const Offset(0.6, 0.9), 16.4, Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    s.metall(kreisPfad(Offset.zero, 16.2), ton(_messing, -0.12), h: 0);
    // Perlschliff auf der Platine.
    c
      ..save()
      ..clipPath(kreisPfad(Offset.zero, 15.8));
    for (var y = -16.0, r = 0; y < 17; y += 1.5, r++) {
      for (var x = -17.0 + (r.isEven ? 0 : 0.85); x < 17; x += 1.7) {
        c.drawCircle(Offset(x, y), 0.95, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.14..color = r.isEven ? const Color(0x2EFFFFFF) : const Color(0x26000000));
      }
    }
    c.restore();
    raedchen(c, s, const Offset(4.6, -4.4), 5, 40, ton(_messing, 0.12));
    raedchen(c, s, const Offset(-6.6, 6.8), 4, 30, ton(_messing, 0.06));
    raedchen(c, s, const Offset(-1.2, 9.4), 3.2, 24, ton(_messing, 0.2), speichen: 4);
    // Zwei Brücken mit Streifenschliff.
    void bruecke(Path p) {
      s.metall(p, const Color(0xFFD9BC7C), h: 0.7);
      c
        ..save()
        ..clipPath(p);
      for (var x = -22.0; x < 22; x += 1.7) {
        c.drawPath(vieleck([Offset(x, -20), Offset(x + 0.85, -20), Offset(x + 10.85, 20), Offset(x + 10, 20)]), Paint()..color = const Color(0x22FFFFFF));
      }
      c.restore();
    }

    bruecke(Path()..moveTo(-15.2, 1.6)..arcToPoint(const Offset(12.6, -8.6), radius: const Radius.circular(15.3), largeArc: false)..cubicTo(10.4, -7, 8, -9.4, 5.4, -8.4)..cubicTo(2.4, -7, 2.4, -1.6, -0.6, 0.6)..cubicTo(-4, 3, -10, -0.4, -15.2, 1.6)..close());
    bruecke(Path()..moveTo(-13.4, 7.4)..cubicTo(-12, 3, -9.4, 4, -7.4, 5)..cubicTo(-5, 6.4, -2.4, 6.4, -1, 8)..cubicTo(0.4, 9.8, -1.4, 13, -4, 14.8)..arcToPoint(const Offset(-13.4, 7.4), radius: const Radius.circular(15.3))..close());
    _stein(s, const Offset(4.6, -6.4), 0.8);
    _stein(s, const Offset(-6.6, 7.6));
    _stein(s, const Offset(-2.6, 9.4), 0.7);
    _stein(s, const Offset(1.4, -11.6), 0.7);
    // Eine Gravur, die außer Uhrmachern niemand je gesehen hat.
    s.linie(Path()..moveTo(-12, -1.6)..cubicTo(-10, -4, -10.6, 0, -9, -1.4)..cubicTo(-8, -2.4, -8.4, 0.2, -7, -1), const Color(0x885A4320), 0.24);
    for (final o in schrauben) {
      s
        ..metall(kreisPfad(o, 2.5), ton(_messing, 0.2), h: 0.2)
        ..koerper(kreisPfad(o, 1.7), const Color(0xFF3A3026), h: 0, glanz: 0, tief: 0.3, kante: 0.1);
    }
    s.koerper(kreisPfad(sperrrad, 5.9), const Color(0xFF6A5430), h: 0, glanz: 0, tief: 0.2, kante: 0.1);
  }

  static const radblatt = Rect.fromLTRB(-6.4, -6.4, 6.4, 6.4);

  /// Das Rad auf der Feder. Es hat sehr viele Zähne und eine blaue Schraube.
  static void rad(Canvas c) {
    final s = Stift(c, 166), p = _zahnrad(5.6, 30, 0.6);
    s.metall(p, _stahl, h: 0.3);
    for (var i = 0; i < 40; i++) {
      final a = i / 40 * 2 * math.pi;
      s.linie(Path()..moveTo(math.cos(a) * 2.2, math.sin(a) * 2.2)..quadraticBezierTo(math.cos(a + 0.3) * 3.6, math.sin(a + 0.3) * 3.6, math.cos(a + 0.36) * 4.8, math.sin(a + 0.36) * 4.8), const Color(0x36FFFFFF), 0.18);
    }
    s
      ..metall(kreisPfad(Offset.zero, 2), _blau, h: 0.2)
      ..strich(const Offset(-1.4, 0), const Offset(1.4, 0), const Color(0xFF15273D), 0.42);
  }

  static const unruhblatt = Rect.fromLTRB(-7, -7, 7, 7);

  static void unruhrad(Canvas c) {
    final s = Stift(c, 167), p = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 6))
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 5));
    s
      ..metall(p, ton(_messing, 0.3), h: 0.5)
      ..metall(eckPfad(Offset.zero, 10.6, 0.9, 0.2), ton(_messing, 0.3), h: 0.3);
    for (var i = 0; i < 12; i++) {
      s.metall(kreisPfad(Offset.fromDirection(i * math.pi / 6 + 0.26, 6.1), 0.42), ton(_messing, 0.1), h: 0.1);
    }
    s.kreis(Offset.zero, 0.8, _stahl);
  }

  /// Die Spirale unter dem Kloben atmet mit der Unruh.
  static void kloben(Canvas c, double w) {
    final s = Stift(c, 168), spirale = Path();
    for (var a = 0.0; a < 5.5 * 2 * math.pi; a += 0.2) {
      final q = unruh + Offset.fromDirection(a + w * (1 - a / 35), 0.6 + a * (0.082 - 0.006 * w));
      a == 0 ? spirale.moveTo(q.dx, q.dy) : spirale.lineTo(q.dx, q.dy);
    }
    s
      ..linie(spirale, _blau, 0.2)
      ..metall(Path()..moveTo(15, 5)..cubicTo(11, 3.4, 8, 5.4, 5.8, 5.4)..arcToPoint(const Offset(5.6, 1.4), radius: const Radius.circular(2))..cubicTo(8, 1.4, 11, -0.4, 15.2, -1.4)..arcToPoint(const Offset(15, 5), radius: const Radius.circular(15.6))..close(), const Color(0xFFDDC184), h: 0.8);
    _stein(s, unruh);
  }

  /// Eine der drei Schrauben. [d] ist, wie weit sie heraus ist.
  static void schraube(Canvas c, Offset o, double d, {double gross = 1}) {
    final s = Stift(c, 169), r = 1.9 * gross * (1 + 0.22 * d), h = 1.6 * d;
    if (h > 0.05) s.kreis(o + Offset(0.4, 0.5 + h * 0.5), r, const Color(0x55000000));
    final q = o - Offset(0, h);
    s
      ..metall(kreisPfad(q, r), _blau, h: 0.2)
      ..strich(q + Offset.fromDirection(-d * 2.6 * math.pi, r * 0.8), q - Offset.fromDirection(-d * 2.6 * math.pi, r * 0.8), const Color(0xFF15273D), 0.44 * gross);
  }

  /// Ein Bogen mit Pfeil, der zeigt, wohin man dreht.
  static void pfeil(Canvas c, Offset o, double r, double t, double m) {
    final a = 0.55 + 0.4 * math.sin(t * 5), f = Color.fromRGBO(255, 214, 130, a), p = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7 * m..strokeCap = StrokeCap.round..color = f;
    c.drawArc(Rect.fromCircle(center: o, radius: r), -0.4, -2.3, false, p);
    final e = o + Offset.fromDirection(-2.7, r), v = Offset.fromDirection(-2.7 - math.pi / 2), n = Offset(-v.dy, v.dx);
    c.drawPath(vieleck([e + v * 1.8 * m, e + n * 1.2 * m, e - n * 1.2 * m]), Paint()..color = f);
  }
}
