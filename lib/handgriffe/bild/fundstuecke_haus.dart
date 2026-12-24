part of 'fundstuecke.dart';

/// Aus Küche, Werkstatt, Salon und Studio.
final Map<String, Fundstueck> _haus = {
  'tasse': Fundstueck(8, 7, (s) {
    final f = s.wahl(const Color(0xFFE9E6DC));
    s.koerper(kreisPfad(const Offset(-0.4, 0), 3.6), f, h: 0.4, tief: 0.2);
    s.linie(kreisPfad(const Offset(-0.4, 0), 3), ton(_blau, 0.2), 0.16);
    s.koerper(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: const Offset(2.7, -0.9), radius: 1))..addOval(Rect.fromCircle(center: const Offset(2.7, -0.9), radius: 0.55)), f, h: 0.4);
    s.koerper(kreisPfad(const Offset(-0.4, 0), 2.35), f, h: 0.5, tief: 0.3);
    s.koerper(kreisPfad(const Offset(-0.4, 0), 1.95), const Color(0xFF6A3E1C), h: 0, glanz: 0.25, kante: 0.1);
    s.hauch(const Offset(-1.1, -0.7), 0.8, const Color(0x66FFFFFF));
  }),
  'tasse_leer': Fundstueck(8, 7, (s) {
    final f = s.wahl(const Color(0xFFE9E6DC));
    s.koerper(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: const Offset(2.9, -0.9), radius: 1.1))..addOval(Rect.fromCircle(center: const Offset(2.9, -0.9), radius: 0.6)), f, h: 0.5);
    s.koerper(kreisPfad(const Offset(-0.4, 0), 2.9), f, h: 0.8, tief: 0.3);
    // Man sieht bis auf den Boden: Der Rand wirft innen einen Schatten.
    s.koerper(kreisPfad(const Offset(-0.4, 0), 2.45), ton(f, -0.28), h: 0, kante: 0.1);
    s.hauch(const Offset(-1, -0.7), 1.9, const Color(0x55000000));
    s.koerper(kreisPfad(const Offset(-0.25, 0.25), 1.75), ton(f, 0.12), h: 0, glanz: 0.3, kante: 0.06);
    s.linie(kreisPfad(const Offset(-0.4, 0), 2.7), ton(f, 0.4), 0.14);
  }),
  'teller': Fundstueck(12, 12, (s) {
    final f = s.wahl(const Color(0xFFEDEAE1));
    s.koerper(kreisPfad(Offset.zero, 6), f, h: 0.6, tief: 0.18);
    s.linie(kreisPfad(Offset.zero, 5.4), ton(_blau, 0.15), 0.2);
    s.linie(kreisPfad(Offset.zero, 3.9), const Color(0x44000000), 0.2);
    s.linie(kreisPfad(const Offset(0.12, 0.16), 3.9), const Color(0x99FFFFFF), 0.14);
    for (final o in const [Offset(1, 1.4), Offset(-1.2, 0.6), Offset(0.4, -1.2), Offset(1.9, -0.4)]) {
      s.koerper(s.klecks(o, 0.26, 0.2), const Color(0xFFB98A4C), h: 0.08, kante: 0);
    }
  }, deckt: true),
  'loeffel': Fundstueck(12, 2.8, (s) {
    s.metall(Path()..moveTo(-6, -0.36)..lineTo(1.6, -0.22)..lineTo(1.6, 0.22)..lineTo(-6, 0.5)..quadraticBezierTo(-6.6, 0, -6, -0.36)..close(), s.wahl(_silber));
    s.metall(ovalPfad(const Offset(3.6, 0), 4.4, 2.6), s.wahl(_silber));
    s.linie(ovalPfad(const Offset(3.7, 0.1), 3.5, 1.9), const Color(0x55000000), 0.12);
  }),
  'brieföffner': Fundstueck(14, 2.2, (s) {
    s.metall(Path()..moveTo(-1.8, -0.5)..lineTo(5.6, -0.42)..lineTo(7, 0)..lineTo(5.6, 0.42)..lineTo(-1.8, 0.5)..close(), _silber, h: 0.4);
    s.strich(const Offset(-1.6, 0), const Offset(6.4, 0), const Color(0x66FFFFFF), 0.1);
    s.metall(eckPfad(const Offset(-2, 0), 0.6, 2.2, 0.2), _messing, h: 0.4);
    s.koerper(eckPfad(const Offset(-4.6, 0), 4.8, 1.3, 0.6), s.wahl(_dunkelholz), h: 0.5, glanz: 0.35);
    s.metall(kreisPfad(const Offset(-7, 0), 0.7), _messing);
  }),
  'schere': Fundstueck(13, 7, (s) {
    for (final v in const [-1.0, 1.0]) {
      s.c.save();
      s.c.rotate(0.17 * v);
      s.metall(Path()..moveTo(-0.8, -0.5 * v)..lineTo(6.4, 0)..lineTo(-0.8, 0.4 * v)..close(), _stahl, h: 0.35);
      s.koerper(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(Rect.fromCenter(center: Offset(-4.4, 1.2 * v), width: 3.8, height: 2.7))
          ..addOval(Rect.fromCenter(center: Offset(-4.4, 1.2 * v), width: 2.5, height: 1.5)),
        s.wahl(const Color(0xFF1F1C20)),
        h: 0.4,
        glanz: 0.4,
      );
      s.metall(vieleck([Offset(-2.7, 0.7 * v), Offset(-0.6, 0.35 * v), Offset(-0.6, -0.4 * v), Offset(-3, 0.1 * v)]), _stahl, h: 0.2);
      s.c.restore();
    }
    s.metall(kreisPfad(Offset.zero, 0.42), _messing, h: 0.1);
  }),
  'garnrolle': Fundstueck(4, 5, (s) {
    final f = s.wahl(_blau);
    s.koerper(eckPfad(const Offset(0, -2), 3.6, 0.9, 0.2), _holz, h: 0.5);
    s.koerper(eckPfad(const Offset(0, 2), 3.6, 0.9, 0.2), _holz, h: 0.5);
    s.koerper(eckPfad(Offset.zero, 3, 3.3, 0.2), f, h: 0.3, glanz: 0.3);
    for (var i = 0; i < 11; i++) {
      s.strich(Offset(-1.45, -1.5 + i * 0.3), Offset(1.45, -1.38 + i * 0.3), i.isEven ? ton(f, -0.3) : ton(f, 0.22), 0.1);
    }
    s.strang(Path()..moveTo(1.4, 0.6)..cubicTo(3, 1, 2, 3.2, 3.6, 3), f, 0.14);
  }),
  'kerze': Fundstueck(5, 5, (s) {
    s.metall(kreisPfad(Offset.zero, 2.6), _messing, h: 0.5);
    s.koerper(s.klecks(Offset.zero, 1.7, 1.6, unruhe: 0.14), s.wahl(const Color(0xFFEFE4C6)), h: 0.7, glanz: 0.4);
    s.koerper(kreisPfad(const Offset(0.05, 0), 0.8), const Color(0xFFE2D2A8), h: 0, kante: 0.06);
    s.strang(Path()..moveTo(0, 0)..quadraticBezierTo(0.2, -0.5, 0.5, -0.5), const Color(0xFF1C1512), 0.22, h: 0.2);
  }),
  // Erstarrtes Kerzenwachs: dicker Rand, Mulde und ein heller Glanz, damit es auch
  // in Rot nach Kerze aussieht.
  'wachs': Fundstueck(4, 3, (s) {
    final f = s.wahl(const Color(0xFFEBDDBA));
    void tropfen(Offset o, double r) {
      s.koerper(s.klecks(o, r * 1.15, r * 0.95, unruhe: 0.1), ton(f, 0.12), h: r * 0.28, glanz: 0.55, kante: r * 0.1);
      s.linie(Path()..addOval(Rect.fromCenter(center: o, width: r * 1.5, height: r * 1.2)), ton(f, -0.22), r * 0.09);
      s.linie(Path()..addArc(Rect.fromCenter(center: o, width: r * 1.5, height: r * 1.2), 0.3, 1.8), ton(f, 0.5), r * 0.1);
      s.linie(Path()..addArc(Rect.fromCenter(center: o, width: r * 1.95, height: r * 1.6), 3.5, 0.9), ton(f, 0.75), r * 0.13);
    }

    tropfen(const Offset(-0.4, 0), 1.2);
    tropfen(const Offset(1.35, 0.6), 0.5);
    tropfen(const Offset(1.2, -0.75), 0.28);
  }),
  'glassplitter': Fundstueck(5, 4, (s) {
    const f = Color(0xFF9FC4C4);
    s.glas(vieleck(const [Offset(-2.2, 0.6), Offset(-0.6, -1.6), Offset(0.6, -0.4), Offset(-0.4, 1.2)]), s.wahl(f), dichte: 0.35);
    s.glas(vieleck(const [Offset(0.9, 0.2), Offset(2.3, -0.8), Offset(1.8, 1)]), s.wahl(f), dichte: 0.35);
    s.glas(vieleck(const [Offset(0.2, 1.6), Offset(0.9, 1.3), Offset(0.7, 2)]), s.wahl(f), dichte: 0.35);
    s.kreis(const Offset(-0.8, -0.8), 0.12, const Color(0xFFFFFFFF));
    s.kreis(const Offset(1.9, -0.2), 0.1, const Color(0xFFFFFFFF));
  }),
  'scherbe': Fundstueck(5, 4.4, (s) {
    final f = s.wahl(const Color(0xFFEAE6DB));
    final p = vieleck(const [Offset(-2.4, 0.4), Offset(-1.2, -1.9), Offset(1.4, -1.6), Offset(2.4, 0.2), Offset(0.4, 1), Offset(-0.6, 2)]);
    s.koerper(p, f, h: 0.4, tief: 0.16, kante: 0.16);
    s.c.save();
    s.c.clipPath(p);
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, 4), radius: 5), 3.8, 1.9), _blau, 0.35);
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, 4), radius: 4.3), 3.8, 1.9), _gold, 0.14);
    s.c.restore();
  }),
  'schraube': Fundstueck(4.4, 1.6, (s) {
    s.metall(Path()..moveTo(-1, -0.36)..lineTo(1.6, -0.3)..lineTo(2.2, 0)..lineTo(1.6, 0.3)..lineTo(-1, 0.36)..close(), _stahl);
    for (var i = 0; i < 7; i++) {
      s.strich(Offset(-0.8 + i * 0.38, -0.34), Offset(-0.62 + i * 0.38, 0.34), const Color(0x99302C2C), 0.09);
    }
    s.metall(eckPfad(const Offset(-1.5, 0), 0.9, 1.5, 0.3), _stahl, h: 0.3);
    s.strich(const Offset(-1.6, -0.5), const Offset(-1.6, 0.5), const Color(0xFF2A2624), 0.16);
  }),
  'zahnrad': Fundstueck(5, 5, (s) {
    final p = Path()..fillType = PathFillType.evenOdd;
    final o = <Offset>[];
    for (var i = 0; i < 24; i++) {
      for (final (dw, r) in const [(0.0, 2.5), (0.12, 2.5), (0.14, 2.0), (0.25, 2.0)]) {
        final w = i / 24 * math.pi * 2 + dw;
        o.add(Offset(math.cos(w) * r, math.sin(w) * r));
      }
    }
    p.addPolygon(o, true);
    p.addOval(Rect.fromCircle(center: Offset.zero, radius: 0.5));
    for (var i = 0; i < 4; i++) {
      final w = i * math.pi / 2 + 0.4;
      p.addOval(Rect.fromCircle(center: Offset(math.cos(w) * 1.25, math.sin(w) * 1.25), radius: 0.45));
    }
    s.metall(p, s.wahl(_messing));
  }),
  'draht': Fundstueck(8, 6, (s) {
    s.strang(Path()..moveTo(-4, 2)..cubicTo(-4, -3, 1, -3, 1, 0)..cubicTo(1, 2.4, -2, 2, -1.4, 0)..cubicTo(-0.8, -2, 3, -2, 4, 1.6), s.wahl(_kupfer), 0.26, h: 0.35);
  }),
  'gluehbirne': Fundstueck(5, 8, (s) {
    s.glas(Path()..moveTo(-1, 1.6)..quadraticBezierTo(-1.1, 0.6, -2, -0.4)..arcToPoint(const Offset(2, -0.4), radius: const Radius.circular(2.4))..quadraticBezierTo(1.1, 0.6, 1, 1.6)..close(), const Color(0xFFD8D2B8), h: 0.5, dichte: 0.32);
    s.linie(Path()..moveTo(-0.4, 1.6)..lineTo(-0.7, -1.4)..lineTo(-0.3, -1.9)..lineTo(0, -1.4)..lineTo(0.3, -1.9)..lineTo(0.7, -1.4)..lineTo(0.4, 1.6), const Color(0xAA5A5040), 0.08);
    s.metall(eckPfad(const Offset(0, 2.6), 2, 2.1, 0.2), _messing);
    for (var i = 0; i < 4; i++) {
      s.strich(Offset(-1, 1.9 + i * 0.45), Offset(1, 2.1 + i * 0.45), const Color(0x88502F0A), 0.12);
    }
    s.kreis(const Offset(0, 3.9), 0.4, const Color(0xFF2A2624));
  }),
  'filmrolle': Fundstueck(9, 9, (s) {
    final p = Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: Offset.zero, radius: 4.4));
    for (var i = 0; i < 5; i++) {
      final w = i / 5 * math.pi * 2;
      p.addOval(Rect.fromCircle(center: Offset(math.cos(w) * 2.5, math.sin(w) * 2.5), radius: 1.1));
    }
    p.addOval(Rect.fromCircle(center: Offset.zero, radius: 0.5));
    s.koerper(kreisPfad(Offset.zero, 4), const Color(0xFF2A1D16), h: 0.6);
    for (var r = 1.4; r < 3.9; r += 0.3) {
      s.linie(kreisPfad(Offset.zero, r), const Color(0x44A07850), 0.08);
    }
    s.metall(p, s.wahl(_stahl), h: 0.3);
  }, deckt: true),
  'tonband': Fundstueck(12, 12, (s) {
    s.koerper(kreisPfad(Offset.zero, 4.9), const Color(0xFF3E2618), h: 0.5, glanz: 0.12);
    for (var r = 2.2; r < 4.8; r += 0.18) {
      s.linie(kreisPfad(Offset.zero, r), r % 0.36 < 0.18 ? const Color(0x33000000) : const Color(0x22C89060), 0.09);
    }
    s.glas(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: Offset.zero, radius: 5.8))..addOval(Rect.fromCircle(center: Offset.zero, radius: 0.7)), const Color(0xFFCAD2D4), dichte: 0.12, h: 0);
    s.koerper(kreisPfad(Offset.zero, 1.9), s.wahl(const Color(0xFFD9D4C8)), h: 0.2);
    for (var i = 0; i < 3; i++) {
      final w = i / 3 * math.pi * 2 - 0.5;
      s.strich(Offset(math.cos(w) * 0.6, math.sin(w) * 0.6), Offset(math.cos(w) * 1.7, math.sin(w) * 1.7), const Color(0xFF3A342E), 0.35);
    }
    s.kreis(Offset.zero, 0.6, const Color(0xFF1C1614));
    s.strang(Path()..moveTo(4.6, 1.6)..cubicTo(6.6, 2.6, 5.4, 5, 7.2, 5.2), const Color(0xFF4A2C1A), 0.4);
  }, deckt: true),
  'mikrofon': Fundstueck(5, 12, (s) {
    s.koerper(eckPfad(const Offset(0, 2.8), 2, 6.4, 0.6), const Color(0xFF2A282C), h: 0.6, glanz: 0.35);
    s.metall(eckPfad(const Offset(0, -0.4), 2.9, 0.9, 0.2), _silber);
    s.metall(eckPfad(const Offset(0, -3), 3.6, 5, 1.7), s.wahl(_stahl), h: 0.6);
    for (var i = 0; i < 8; i++) {
      s.strich(Offset(-1.6, -5 + i * 0.56), Offset(1.6, -5 + i * 0.56), const Color(0x77201C20), 0.14);
      s.strich(Offset(-1.5 + i * 0.43, -5.2), Offset(-1.5 + i * 0.43, -0.9), const Color(0x55201C20), 0.12);
    }
  }),
  'lampe': Fundstueck(12, 4, (s) {
    s.metall(eckPfad(const Offset(-1.6, 0), 8.4, 2.5, 0.5), s.wahl(const Color(0xFF4A5A4E)), h: 0.6);
    s.metall(Path()..moveTo(2.4, -1.3)..lineTo(4.4, -1.9)..lineTo(5.2, -1.9)..lineTo(5.2, 1.9)..lineTo(4.4, 1.9)..lineTo(2.4, 1.3)..close(), s.wahl(const Color(0xFF4A5A4E)), h: 0.6);
    s.koerper(eckPfad(const Offset(-0.4, -0.3), 1.6, 0.8, 0.3), _rot, h: 0.2);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-5.2 + i * 0.5, -1.1), Offset(-5.2 + i * 0.5, 1.1), const Color(0x66000000), 0.14);
    }
  }),
  'seil': Fundstueck(12, 9, (s) {
    final f = s.wahl(const Color(0xFFB9945C));
    final p = Path()..moveTo(-5.4, 3)..cubicTo(-7, -4, 5, -5, 5, 0)..cubicTo(5, 4, -4, 4, -3.4, 0)..cubicTo(-2.8, -2.6, 3, -2.4, 2.6, 0.4)..cubicTo(2.2, 2, -0.6, 2, -0.4, 0.6);
    s.strang(p, f, 0.85, h: 0.5, glanz: false);
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 0.42) {
        final t = m.getTangentForOffset(d)!;
        final n = Offset(-t.vector.dy, t.vector.dx), v = t.vector;
        s.strich(t.position + n * 0.36 - v * 0.16, t.position - n * 0.36 + v * 0.16, ton(f, -0.45).withValues(alpha: 0.7), 0.1);
      }
    }
  }),
  'tuch': Fundstueck(22, 20, (s) => _hingeworfen(s, s.wahl(const Color(0xFF6E2434)), 10.6, 9.6), deckt: true),
  'kissen': Fundstueck(17, 14, (s) {
    final f = s.wahl(const Color(0xFF7B5A2E));
    final p = Path()..moveTo(-8, -6.4)..quadraticBezierTo(0, -5.2, 8, -6.4)..quadraticBezierTo(6.8, 0, 8, 6.4)..quadraticBezierTo(0, 5.4, -8, 6.4)..quadraticBezierTo(-6.8, 0, -8, -6.4)..close();
    s.koerper(p, f, h: 1, glanz: 0.22, tief: 0.4, kante: 0.3);
    s.c.save();
    s.c.clipPath(p);
    s.hauch(const Offset(-2, -2), 6, const Color(0x44FFFFFF));
    for (var i = -3; i <= 3; i++) {
      s.linie(Path()..moveTo(i * 2.4, -7)..quadraticBezierTo(i * 2.8, 0, i * 2.4, 7), ton(f, -0.35).withValues(alpha: 0.6), 0.28);
    }
    s.linie(Path()..addPath(p, Offset.zero), _gold, 0.4);
    s.c.restore();
  }, deckt: true),
  'schachtel': Fundstueck(10, 8, (s) {
    final f = s.wahl(const Color(0xFF5A3B4A));
    s.koerper(eckPfad(const Offset(0.3, 0.3), 10, 8, 0.4), ton(f, -0.25), h: 1);
    s.koerper(eckPfad(Offset.zero, 10, 8, 0.4), f, h: 0, kante: 0.2);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.3, -3.3, 4.3, 3.3), const Radius.circular(0.3))), _gold.withValues(alpha: 0.7), 0.14);
    s.koerper(s.klecks(const Offset(-0.7, 0), 1.2, 0.6), _gold, h: 0.2);
    s.koerper(s.klecks(const Offset(0.8, 0), 1.2, 0.6), _gold, h: 0.2);
  }, deckt: true),
};

/// Ein hingeworfenes Tuch von [rx] mal [ry]: Von einem Knick laufen Falten zum Rand, wo es sich
/// wellt, darin ein Saum mit Stichen.
void _hingeworfen(Stift s, Color f, double rx, double ry) {
  final z = s.z, dreh = z.zwischen(-0.3, 0.3), beginn = z.zwischen(0, 6);
  const zahl = 9;
  final falten = [for (var i = 0; i < zahl; i++) beginn + (i + z.zwischen(-0.3, 0.3)) * 2 * math.pi / zahl];
  final knick = Offset(z.zwischen(-0.16, 0.16) * rx, z.zwischen(-0.16, 0.16) * ry);
  // Ein Viereck mit runden Ecken, an jeder Falte steht der Rand etwas vor.
  Offset rand(double w, [double weit = 1]) {
    final a = w - dreh, x = math.cos(a).abs(), y = math.sin(a).abs();
    var r = 0.88 / math.pow(math.pow(x, 3.4) + math.pow(y, 3.4), 1 / 3.4);
    for (final q in falten) {
      final u = (w - q + math.pi) % (2 * math.pi) - math.pi;
      r += 0.055 * math.exp(-u * u / 0.016) - 0.018;
    }
    return Offset(math.cos(w) * rx, math.sin(w) * ry) * r * weit;
  }

  Path umriss(double weit) => Path()..addPolygon([for (var i = 0; i < 150; i++) rand(i * math.pi / 75, weit)], true);
  final p = umriss(1);
  s.koerper(p, f, h: 0.8, tief: 0.34, kante: 0.16);
  s.c.save();
  s.c.clipPath(p);
  for (final (i, w) in falten.indexed) {
    final spitze = Offset.lerp(knick, rand(w), i.isEven ? z.zwischen(0.08, 0.26) : z.zwischen(0.42, 0.6))!;
    final ende = rand(w, 1.02), bogen = (spitze + ende) / 2 + Offset(-math.sin(w), math.cos(w)) * z.zwischen(-0.9, 0.9);
    // Die Seite zum Licht (links oben) ist hell, die andere liegt im Schatten.
    final hell = -math.sin(w) * -1 + math.cos(w) * -1 > 0 ? 1.0 : -1.0;
    for (final (seite, breite, farbe, dichte) in [(-hell, 0.24, ton(f, -0.62), 0.62), (hell, 0.17, ton(f, 0.42), 0.42)]) {
      final q = Path()
        ..moveTo(spitze.dx, spitze.dy)
        ..quadraticBezierTo(bogen.dx, bogen.dy, ende.dx, ende.dy);
      final aussen = rand(w + seite * breite, 1.02);
      q
        ..lineTo(aussen.dx, aussen.dy)
        ..quadraticBezierTo(bogen.dx, bogen.dy, spitze.dx, spitze.dy)
        ..close();
      s.c.drawPath(
        q,
        Paint()
          ..color = farbe.withValues(alpha: dichte)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.32),
      );
    }
    s.c.drawPath(
      Path()
        ..moveTo(spitze.dx, spitze.dy)
        ..quadraticBezierTo(bogen.dx, bogen.dy, ende.dx, ende.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..strokeCap = StrokeCap.round
        ..color = ton(f, 0.5).withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.26),
    );
  }
  s.hauch(knick + const Offset(0.5, 0.6), 1.5, ton(f, -0.6).withValues(alpha: 0.3));
  s.koernung(p, (rx * ry * 7).round(), const Color(0x0CFFFFFF), const Color(0x14000000), r: 0.006 * rx);
  final saum = umriss(0.925);
  s.linie(saum, ton(f, -0.5).withValues(alpha: 0.5), 0.12);
  for (final m in umriss(0.955).computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 1.0) {
      s.c.drawPath(m.extractPath(d, d + 0.5), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.11..color = ton(f, 0.45).withValues(alpha: 0.55));
    }
  }
  s.c.restore();
}
