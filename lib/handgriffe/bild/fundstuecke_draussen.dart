part of 'fundstuecke.dart';

/// Aus Garten, Moor, Wüste und Hof.
final Map<String, Fundstueck> _draussen = {
  'blatt': Fundstueck(6, 4, (s) {
    final f = s.wahl(const Color(0xFFB06A2A));
    final p = Path()..moveTo(-2.9, 0.2)..quadraticBezierTo(-0.8, -2.4, 2.8, -0.3)..quadraticBezierTo(0.2, 2.2, -2.9, 0.2)..close();
    s.koerper(p, f, h: 0.25, kante: 0.08);
    s.linie(Path()..moveTo(-3.7, 0.4)..quadraticBezierTo(0, -0.2, 2.6, -0.3), ton(f, -0.4), 0.13);
    for (var i = 0; i < 5; i++) {
      final x = -1.9 + i * 0.85;
      s.strich(Offset(x, 0.05 - i * 0.05), Offset(x + 0.8, -0.95 + (i - 2).abs() * 0.16), ton(f, -0.3), 0.07);
      s.strich(Offset(x, 0.05 - i * 0.05), Offset(x + 0.8, 0.75 - (i - 2).abs() * 0.12), ton(f, -0.3), 0.07);
    }
  }),
  'ahornblatt': Fundstueck(6, 6, (s) {
    final f = s.wahl(const Color(0xFFC4522A));
    // Die rechte Hälfte von der Spitze bis zum Stiel, die linke spiegelt sie.
    const halb = [
      (0.0, -3.1), (0.42, -2.1), (0.95, -2.3), (0.78, -1.05), (1.5, -1.95), (1.72, -1.5), (2.55, -1.72), (2.3, -0.95), (2.95, -0.62), //
      (1.72, 0.22), (1.92, 0.78), (0.95, 0.66), (0.1, 0.9),
    ];
    final o = [for (final (x, y) in halb) Offset(x, y), for (final (x, y) in halb.reversed) Offset(-x, y)];
    final p = vieleck([for (final e in o) e + Offset(s.z.zwischen(-0.07, 0.07), s.z.zwischen(-0.07, 0.07))]);
    s.strang(Path()..moveTo(0, 0.7)..quadraticBezierTo(0.1, 2, 0.7, 3), ton(f, -0.25), 0.17, h: 0.2);
    s.koerper(p, f, h: 0.3, kante: 0.09, glanz: 0.24, tief: 0.32);
    s.c.save();
    s.c.clipPath(p);
    s.hauch(const Offset(0, 0.4), 1.9, const Color(0x44F2C04A));
    for (final (x, y) in const [(0.0, -2.8), (1.75, -1.65), (-1.75, -1.65), (2.6, -0.6), (-2.6, -0.6), (1.6, 0.5), (-1.6, 0.5)]) {
      final ende = Offset(x, y), n = Offset(-y, x) / ende.distance;
      s.strich(const Offset(0, 0.7), ende, ton(f, -0.4).withValues(alpha: 0.8), 0.09);
      for (final (weit, seite) in const [(0.4, 1.0), (0.55, -1.0), (0.72, 1.0)]) {
        final a = Offset.lerp(const Offset(0, 0.7), ende, weit)!;
        s.strich(a, a + ende * 0.14 + n * 0.32 * seite, ton(f, -0.35).withValues(alpha: 0.5), 0.05);
      }
    }
    s.c.restore();
  }),
  'laub': Fundstueck(20, 17, (s) {
    const farben = [Color(0xFFB06A2A), Color(0xFF8A4A20), Color(0xFFC98A34), Color(0xFF6E3A1C), Color(0xFFA8842E), Color(0xFF7C5A2A)];
    s.hauch(Offset.zero, 10, const Color(0x66100804));
    for (var i = 0; i < 46; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = math.sqrt(s.z.naechste());
      var f = farben[(s.z.naechste() * farben.length).floor().clamp(0, 5)];
      final g = s.z.zwischen(0.75, 1.25);
      if (s.farbe case final eigen?) f = ton(eigen, (i * 7 % 11 - 5) * 0.05);
      s.c.save();
      s.c.translate(math.cos(w) * 7.8 * r, math.sin(w) * 6.4 * r);
      s.c.rotate(s.z.zwischen(0, math.pi * 2));
      s.c.scale(g);
      final p = Path()..moveTo(-2.4, 0)..quadraticBezierTo(-0.6, -1.7, 2.4, 0)..quadraticBezierTo(-0.4, 1.6, -2.4, 0)..close();
      s.koerper(p, f, h: 0.32, kante: 0.08);
      s.strich(const Offset(-2.8, 0), const Offset(2, 0), ton(f, -0.4), 0.1);
      s.c.restore();
    }
  }, deckt: true),
  'zweig': Fundstueck(13, 5, (s) {
    s.strang(Path()..moveTo(-6.4, 1.4)..quadraticBezierTo(-1, -0.6, 6.2, -0.8), s.wahl(_holz), 0.45);
    s.strang(Path()..moveTo(-1.4, 0)..lineTo(1.6, 2.2)..moveTo(1.8, -0.5)..lineTo(3.8, -2.4), s.wahl(_holz), 0.26);
    for (final (x, y, w) in const [(1.8, 2.3, 0.6), (4.0, -2.5, -0.7), (6.3, -0.9, 0.1)]) {
      s.c.save();
      s.c.translate(x, y);
      s.c.rotate(w);
      s.koerper(Path()..moveTo(0, 0)..quadraticBezierTo(1, -0.9, 2.2, 0)..quadraticBezierTo(1, 0.9, 0, 0)..close(), _gruen, h: 0.2, kante: 0.06);
      s.c.restore();
    }
  }),
  'bluete': Fundstueck(5, 5, (s) {
    final f = s.wahl(const Color(0xFFD7B6C8));
    for (var i = 0; i < 7; i++) {
      s.c.save();
      s.c.rotate(i / 7 * math.pi * 2);
      s.koerper(Path()..moveTo(0, 0)..quadraticBezierTo(-1.1, -1.5, 0, -2.5)..quadraticBezierTo(1.1, -1.5, 0, 0)..close(), f, h: 0.18, kante: 0.06);
      s.c.restore();
    }
    s.koerper(kreisPfad(Offset.zero, 0.75), const Color(0xFFD9A536), h: 0.15);
    s.koernung(kreisPfad(Offset.zero, 0.7), 30, const Color(0xFFF2D27A), const Color(0xFF8A5A18));
  }),
  'feder': Fundstueck(11, 3.4, (s) {
    final f = s.wahl(const Color(0xFF39404A));
    final p = Path()..moveTo(-3.4, 0.4)..cubicTo(-1.6, -2, 3.4, -2, 5.4, -0.6)..cubicTo(4, 1.2, -0.4, 1.7, -3.4, 0.4)..close();
    s.koerper(p, f, h: 0.3, glanz: 0.35, kante: 0.05);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 26; i++) {
      final x = -3.2 + i * 0.34;
      s.strich(Offset(x, 0.2), Offset(x + 1.2, -1.8), const Color(0x33FFFFFF), 0.05);
      s.strich(Offset(x, 0.2), Offset(x + 1.2, 1.7), const Color(0x44000000), 0.05);
    }
    s.c.restore();
    s.linie(Path()..moveTo(-5.4, 0.9)..quadraticBezierTo(0, 0, 5, -0.6), const Color(0xFFD9D2C2), 0.13);
  }),
  'kiesel': Fundstueck(3, 2.6, (s) {
    final f = s.wahl(const Color(0xFF8A857C));
    final p = s.klecks(Offset.zero, 1.4, 1.1, ecken: 8, unruhe: 0.16);
    s.koerper(p, f, h: 0.35, glanz: 0.3, tief: 0.35, kante: 0.05);
    s.koernung(p, 40, const Color(0x44FFFFFF), const Color(0x44000000), r: 0.06);
  }),
  'erdklumpen': Fundstueck(4, 3.4, (s) {
    final f = s.wahl(const Color(0xFF4A3220));
    for (final (o, r) in const [(Offset(-0.5, 0), 1.3), (Offset(0.9, 0.5), 0.8), (Offset(0.5, -0.9), 0.6), (Offset(-1.6, 1), 0.4), (Offset(1.8, -0.3), 0.3)]) {
      final p = s.klecks(o, r, r * 0.85, ecken: 11, unruhe: 0.28, eckig: true);
      s.koerper(p, f, h: 0.3, glanz: 0.2, tief: 0.4, kante: 0.05);
      s.koernung(p, 26, const Color(0x33C09A6A), const Color(0x55000000), r: 0.07);
    }
  }),
  'samen': Fundstueck(4, 3, (s) {
    for (var i = 0; i < 9; i++) {
      s.c.save();
      s.c.translate(s.z.zwischen(-1.8, 1.8), s.z.zwischen(-1.3, 1.3));
      s.c.rotate(s.z.zwischen(0, 3));
      s.koerper(ovalPfad(Offset.zero, 0.8, 0.4), s.wahl(const Color(0xFF9A7A46)), h: 0.12, kante: 0.05);
      s.c.restore();
    }
  }),
  'muschel': Fundstueck(4.4, 4, (s) {
    final f = s.wahl(const Color(0xFFE6C9AE));
    final p = Path()..moveTo(0, 1.9)..quadraticBezierTo(-2.8, 0.8, -2, -0.8)..quadraticBezierTo(0, -2.8, 2, -0.8)..quadraticBezierTo(2.8, 0.8, 0, 1.9)..close();
    s.koerper(p, f, h: 0.35, glanz: 0.35);
    s.c.save();
    s.c.clipPath(p);
    for (var i = -4; i <= 4; i++) {
      s.strich(const Offset(0, 1.9), Offset(i * 0.62, -2.2), ton(f, -0.25), 0.1);
    }
    s.c.restore();
  }),
  'skarabaeus': Fundstueck(4, 5, (s) {
    final f = s.wahl(const Color(0xFF2F8A86));
    s.koerper(ovalPfad(const Offset(0, 0.5), 3.4, 4), f, h: 0.5, glanz: 0.35);
    s.koerper(ovalPfad(const Offset(0, -1.8), 2.4, 1.6), ton(f, -0.1), h: 0.2, glanz: 0.35);
    s.strich(const Offset(0, -1), const Offset(0, 2.4), ton(f, -0.5), 0.13);
    s.linie(Path()..moveTo(-1.6, -0.7)..quadraticBezierTo(0, -1.4, 1.6, -0.7), ton(f, -0.5), 0.13);
    for (final x in const [-0.8, 0.8]) {
      s.linie(Path()..moveTo(x * 0.6, -0.4)..quadraticBezierTo(x * 1.9, 0.8, x * 0.7, 2.2), _gold.withValues(alpha: 0.7), 0.1);
    }
  }),
  'tonscherbe': Fundstueck(6, 5, (s) {
    final f = s.wahl(const Color(0xFFB5734A));
    final p = vieleck(const [Offset(-2.8, -0.6), Offset(-0.6, -2.2), Offset(2, -1.7), Offset(2.8, 0.6), Offset(0.8, 2.2), Offset(-1.6, 1.4)]);
    s.koerper(p, f, h: 0.45, tief: 0.3, kante: 0.2);
    s.koernung(p, 90, const Color(0x44FFE0C0), const Color(0x44301808), r: 0.06);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 6; i++) {
      s.linie(Path()..moveTo(-3 + i * 1.1, 0)..lineTo(-2.45 + i * 1.1, -0.8)..lineTo(-1.9 + i * 1.1, 0), const Color(0xCC3A1C10), 0.18);
    }
    s.c.restore();
  }),
  'papyrus': Fundstueck(12, 8, (s) {
    final f = s.wahl(const Color(0xFFCBA566));
    final p = s.klecks(Offset.zero, 5.8, 3.7, ecken: 22, unruhe: 0.09, eckig: true);
    s.papier(p, f, h: 0.35, fasern: 10);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 22; i++) {
      s.strich(Offset(-6 + i * 0.56, -4), Offset(-6 + i * 0.56, 4), const Color(0x22503010), 0.12);
    }
    for (var z = 0; z < 3; z++) {
      for (var i = 0; i < 7; i++) {
        final o = Offset(-4.2 + i * 1.35, -1.9 + z * 1.9), k = (s.z.naechste() * 5).floor();
        final q = switch (k) {
          0 => kreisPfad(o, 0.4),
          1 => Path()..moveTo(o.dx - 0.5, o.dy + 0.4)..lineTo(o.dx, o.dy - 0.5)..lineTo(o.dx + 0.5, o.dy + 0.4)..close(),
          2 => Path()..moveTo(o.dx - 0.5, o.dy)..quadraticBezierTo(o.dx, o.dy - 0.6, o.dx + 0.5, o.dy)..quadraticBezierTo(o.dx, o.dy + 0.6, o.dx - 0.5, o.dy),
          3 => Path()..moveTo(o.dx - 0.5, o.dy - 0.2)..lineTo(o.dx - 0.25, o.dy + 0.2)..lineTo(o.dx, o.dy - 0.2)..lineTo(o.dx + 0.25, o.dy + 0.2)..lineTo(o.dx + 0.5, o.dy - 0.2),
          _ => Path()..moveTo(o.dx, o.dy - 0.5)..lineTo(o.dx, o.dy + 0.5)..moveTo(o.dx - 0.35, o.dy - 0.2)..lineTo(o.dx + 0.35, o.dy - 0.2),
        };
        s.linie(q, z == 1 && i == 3 ? const Color(0xFF8A2A1C) : const Color(0xDD2A1A10), 0.16);
      }
    }
    s.c.restore();
  }, deckt: true),
  'pinsel': Fundstueck(12, 2.4, (s) {
    s.koerper(Path()..moveTo(-6, -0.3)..quadraticBezierTo(-1, -0.8, 1.6, -0.6)..lineTo(1.6, 0.6)..quadraticBezierTo(-1, 0.8, -6, 0.3)..close(), s.wahl(_holz), glanz: 0.35);
    s.metall(eckPfad(const Offset(2.3, 0), 1.5, 1.6, 0.1), _silber);
    s.koerper(Path()..moveTo(3, -0.75)..quadraticBezierTo(5, -1.2, 6.2, 0)..quadraticBezierTo(5, 1.2, 3, 0.75)..close(), const Color(0xFFC9A878), h: 0.3, kante: 0);
    for (var i = 0; i < 12; i++) {
      s.strich(Offset(3.1, -0.65 + i * 0.12), Offset(5.7, -0.7 + i * 0.13), const Color(0x55503018), 0.06);
    }
  }),
  'spachtel': Fundstueck(12, 3.6, (s) {
    s.koerper(eckPfad(const Offset(-3.8, 0), 4.6, 1.3, 0.6), s.wahl(_holz), glanz: 0.35);
    s.metall(Path()..moveTo(-1.6, -0.3)..lineTo(0.4, -0.3)..lineTo(1, -1.5)..lineTo(6, 0)..lineTo(1, 1.5)..lineTo(0.4, 0.3)..lineTo(-1.6, 0.3)..close(), _stahl, h: 0.4);
  }),
  'schildkroete': Fundstueck(9.4, 7, (s) => maleSchildkroete(s)),
  'loewenzahn': Fundstueck(8, 7, (s) {
    // Gezackte Blätter im Kreis, in der Mitte eine Blüte.
    for (var i = 0; i < 6; i++) {
      final w = i / 6 * math.pi * 2 + 0.3, l = 3.4 + s.z.zwischen(-0.4, 0.5);
      final p = Path()..moveTo(0.4, -0.3);
      for (var k = 1; k <= 4; k++) {
        p
          ..lineTo(l * (k - 0.35) / 4.4, -0.95 + k * 0.12)
          ..lineTo(l * k / 4.4, -0.3);
      }
      p.lineTo(l, 0);
      for (var k = 4; k >= 1; k--) {
        p
          ..lineTo(l * k / 4.4, 0.3)
          ..lineTo(l * (k - 0.35) / 4.4, 0.95 - k * 0.12);
      }
      final f = ton(const Color(0xFF5C8A3A), s.z.zwischen(-0.12, 0.14));
      s.koerper(gedreht(p..close(), w), f, h: 0.22, kante: 0.05);
      s.strich(Offset.zero, Offset(math.cos(w), math.sin(w)) * l * 0.85, ton(f, 0.35), 0.1);
    }
    for (final (n, r, f) in const [(20, 1.7, Color(0xFFE8A91E)), (15, 1.2, Color(0xFFF6C832)), (9, 0.7, Color(0xFFFFDE5E))]) {
      for (var i = 0; i < n; i++) {
        final w = i / n * math.pi * 2 + r;
        s.strich(Offset(math.cos(w), math.sin(w)) * r * 0.3, Offset(math.cos(w), math.sin(w)) * r, ton(f, i.isEven ? 0 : -0.12), 0.34);
      }
    }
  }),
  'basilikum': Fundstueck(7.4, 7.4, (s) {
    for (var ring = 0; ring < 3; ring++) {
      for (var i = 0; i < 4; i++) {
        final w = i * math.pi / 2 + ring * 0.78 + 0.2, l = 3.3 - ring * 0.95, f = ton(const Color(0xFF4E8C3C), ring * 0.13 + s.z.zwischen(-0.08, 0.06));
        final m = Offset(math.cos(w), math.sin(w)) * (2.1 - ring * 0.72);
        s.koerper(gedreht(ovalPfad(Offset.zero, l, l * 0.72), w, m), f, h: 0.35, glanz: 0.24, kante: 0.06);
        s.strich(m - Offset(math.cos(w), math.sin(w)) * l * 0.4, m + Offset(math.cos(w), math.sin(w)) * l * 0.42, ton(f, -0.2), 0.12);
      }
    }
  }),
  'zwiebel': Fundstueck(7, 8, (s) {
    for (final (x, w) in const [(-0.4, -0.35), (0.1, 0.05), (0.5, 0.42)]) {
      s.koerper(gedreht(Path()..moveTo(-0.4, 0)..quadraticBezierTo(-0.5, -2.6, 0.1, -3.6)..quadraticBezierTo(0.5, -2.2, 0.4, 0)..close(), w, Offset(x, -0.9)), ton(const Color(0xFF6B9B45), s.z.zwischen(-0.1, 0.1)), h: 0.25, kante: 0.05);
    }
    final p = Path()..moveTo(0, -1.9)..cubicTo(1.2, -1.2, 3, -0.6, 2.9, 1.2)..cubicTo(2.8, 2.9, 1.2, 3.4, 0, 3.4)..cubicTo(-1.2, 3.4, -2.8, 2.9, -2.9, 1.2)..cubicTo(-3, -0.6, -1.2, -1.2, 0, -1.9)..close();
    s.koerper(p, const Color(0xFFC98B3E), h: 0.6, glanz: 0.4, tief: 0.3, kante: 0.1);
    for (final x in const [-1.9, -1.0, 0.0, 1.0, 1.9]) {
      s.c.drawPath(Path()..moveTo(x * 0.1, -1.6)..quadraticBezierTo(x * 1.35, 0.8, x * 0.2, 3.2), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.13..color = const Color(0x778A5420));
    }
    for (final x in const [-0.6, -0.2, 0.2, 0.6]) {
      s.strich(Offset(x * 0.5, 3.3), Offset(x, 4.0), const Color(0xFFD9C69A), 0.1);
    }
  }),
  'bohne': Fundstueck(7.6, 7, (s) {
    for (final (x, y, w) in const [(-1.9, -1.2, 0.5), (1.8, -1.6, -0.5), (0.1, 1.6, 1.57)]) {
      final m = Offset(x, y);
      s.koerper(gedreht(Path()..moveTo(-1.7, 0)..quadraticBezierTo(-0.7, -1.7, 1.9, 0)..quadraticBezierTo(-0.7, 1.7, -1.7, 0)..close(), w, m), ton(const Color(0xFF4C7F3A), s.z.zwischen(-0.1, 0.1)), h: 0.25, kante: 0.05);
    }
    for (final (x, y, w) in const [(-0.7, -0.6, 0.5), (0.9, 0.5, 0.2), (-0.3, 1.9, -0.25)]) {
      final m = Offset(x, y);
      s.koerper(gedreht(Path()..moveTo(-3, 0.5)..quadraticBezierTo(0, -1.4, 3.1, 0.3)..quadraticBezierTo(0, 0.1, -3, 0.5)..close(), w, m), const Color(0xFF86B34E), h: 0.35, glanz: 0.3, kante: 0.07);
      for (final a in const [-1.4, -0.4, 0.6, 1.6]) {
        s.kreis(m + Offset(math.cos(w) * a, math.sin(w) * a - 0.22), 0.24, const Color(0x554C7F2A));
      }
    }
  }),
  'moehre': Fundstueck(6, 8.4, (s) {
    for (final (x, w) in const [(-0.7, -0.5), (0.0, 0.0), (0.7, 0.5)]) {
      final m = Offset(x * 0.4, -1.4);
      final spitze = m + Offset(math.sin(w), -math.cos(w)) * 2.7;
      s.strich(m, spitze, const Color(0xFF4C7F3A), 0.22);
      for (var i = 1; i < 6; i++) {
        final o = Offset.lerp(m, spitze, i / 5.5)!;
        for (final q in const [-1.0, 1.0]) {
          s.strich(o, o + Offset(math.cos(w) * 0.65 * q, -0.45 + math.sin(w) * 0.65 * q), ton(const Color(0xFF66A04A), s.z.zwischen(-0.12, 0.12)), 0.24);
        }
      }
    }
    s.koerper(Path()..moveTo(-1.35, -1.2)..quadraticBezierTo(0, -2.1, 1.35, -1.2)..quadraticBezierTo(1.3, 1.6, 0.1, 4.1)..quadraticBezierTo(-1.3, 1.6, -1.35, -1.2)..close(), const Color(0xFFE57A25), h: 0.5, glanz: 0.35, tief: 0.28, kante: 0.09);
    for (final (y, a, b) in const [(-0.4, -1.1, -0.1), (0.5, 0.1, 0.95), (1.3, -0.8, 0.0), (2.2, 0.0, 0.5)]) {
      s.strich(Offset(a, y), Offset(b, y + 0.08), const Color(0x88A24A10), 0.12);
    }
  }),
  'salat': Fundstueck(8, 8, (s) {
    for (var ring = 0; ring < 4; ring++) {
      final n = 7 - ring;
      for (var i = 0; i < n; i++) {
        final w = i / n * math.pi * 2 + ring * 0.5, r = 2.5 - ring * 0.72, f = ton(const Color(0xFF7FB04A), ring * 0.14 + s.z.zwischen(-0.08, 0.06));
        s.koerper(s.klecks(Offset(math.cos(w), math.sin(w)) * r, 1.75 - ring * 0.22, 1.5 - ring * 0.2, ecken: 11, unruhe: 0.17), f, h: 0.3, glanz: 0.2, kante: 0.05);
        s.strich(Offset(math.cos(w), math.sin(w)) * r * 0.5, Offset(math.cos(w), math.sin(w)) * (r + 1), ton(f, 0.35), 0.14);
      }
    }
  }),
  'erdbeere': Fundstueck(8, 7, (s) {
    for (final (x, y, w) in const [(-1.8, -1.4, 0.4), (1.7, -1.7, -0.5), (0.2, 1.7, 1.5)]) {
      final f = ton(const Color(0xFF3F7236), s.z.zwischen(-0.1, 0.12));
      for (final d in const [-0.9, 0.0, 0.9]) {
        final m = Offset(x, y) + Offset(math.cos(w + d), math.sin(w + d)) * 0.9;
        s.koerper(gedreht(ovalPfad(Offset.zero, 2.4, 1.6), w + d, m), f, h: 0.2, kante: 0.05);
      }
    }
    for (final (x, y, w) in const [(-0.9, 0.9, 0.3), (1.9, 0.5, -0.4), (0.3, -0.9, 0.1)]) {
      final p = gedreht(Path()..moveTo(0, 1.35)..cubicTo(-1.7, 0.3, -1.2, -1.1, 0, -0.9)..cubicTo(1.2, -1.1, 1.7, 0.3, 0, 1.35)..close(), w, Offset(x, y));
      s.koerper(p, s.wahl(const Color(0xFFC8242C)), h: 0.35, glanz: 0.3, kante: 0.08);
      for (final (a, b) in const [(-0.45, -0.3), (0.4, -0.35), (0.0, 0.1), (-0.3, 0.45), (0.35, 0.4)]) {
        s.kreis(Offset(x + a, y + b), 0.1, const Color(0xFFF2CF6A));
      }
      s.koerper(gedreht(vieleck(const [Offset(-0.8, -0.75), Offset(0, -1.35), Offset(0.8, -0.75), Offset(0.25, -0.65), Offset(0, -0.3), Offset(-0.25, -0.65)]), w, Offset(x, y)), const Color(0xFF6FA04A), h: 0.1, kante: 0.04);
    }
  }),
};

/// Eine Landschildkröte von oben, der Kopf zeigt nach rechts. [phase] bewegt die
/// Beine (0 bis 1 ist ein Schritt), [kopf] ist, wie weit sie ihn herausstreckt.
void maleSchildkroete(Stift s, {double phase = 0, double kopf = 1}) {
  const haut = Color(0xFF8A7B4E), panzer = Color(0xFF7A5A2E);
  final a = math.sin(phase * math.pi * 2);
  // Beine, immer zwei über Kreuz.
  for (final (x, y, w, v) in [(2.1, -2.3, -0.7, a), (-2.0, -2.2, -2.3, -a), (2.1, 2.3, 0.7, -a), (-2.0, 2.2, 2.3, a)]) {
    final m = Offset(x + v * 0.5, y);
    s.koerper(gedreht(eckPfad(const Offset(0.5, 0), 2.6, 1.25, 0.6), w + v * 0.24, m), haut, h: 0.35, kante: 0.08);
    for (final k in const [-0.32, 0.0, 0.32]) {
      s.kreis(m + Offset(math.cos(w + v * 0.24 + k * 0.5), math.sin(w + v * 0.24 + k * 0.5)) * 1.75, 0.13, const Color(0xFFD9CFA8));
    }
  }
  s.koerper(Path()..moveTo(-3, -0.4)..lineTo(-4.3, 0.05)..lineTo(-3, 0.4)..close(), haut, h: 0.2, kante: 0.05);
  final k = 2.5 + 1.75 * kopf;
  s.koerper(eckPfad(Offset(k - 0.9, 0), 2.6, 1.15, 0.5), ton(haut, -0.08), h: 0.3, kante: 0.06);
  s.koerper(Path()..moveTo(k - 0.9, -0.85)..quadraticBezierTo(k + 0.9, -0.85, k + 1.05, 0)..quadraticBezierTo(k + 0.9, 0.85, k - 0.9, 0.85)..quadraticBezierTo(k - 1.3, 0, k - 0.9, -0.85)..close(), ton(haut, 0.08), h: 0.35, kante: 0.08);
  for (final y in const [-0.58, 0.58]) {
    s.kreis(Offset(k + 0.2, y), 0.2, const Color(0xFF15110A));
    s.kreis(Offset(k + 0.14, y - 0.07), 0.07, const Color(0xCCFFFFFF));
  }
  // Panzer: Rand aus kleinen Schilden, darauf fünf große in der Mitte.
  final rand = Path()..moveTo(3.2, 0)..cubicTo(3.2, -2.5, 1.2, -2.95, -0.3, -2.95)..cubicTo(-2.4, -2.95, -3.5, -1.7, -3.5, 0)..cubicTo(-3.5, 1.7, -2.4, 2.95, -0.3, 2.95)..cubicTo(1.2, 2.95, 3.2, 2.5, 3.2, 0)..close();
  s.koerper(rand, ton(panzer, -0.18), h: 0.9, glanz: 0.2, tief: 0.34, kante: 0.12);
  s.c
    ..save()
    ..clipPath(rand);
  for (var i = 0; i < 20; i++) {
    final w = i / 20 * math.pi * 2;
    s.strich(Offset(math.cos(w) * 2.5 - 0.15, math.sin(w) * 2.2), Offset(math.cos(w) * 3.8 - 0.15, math.sin(w) * 3.3), const Color(0x99241608), 0.13);
    s.kreis(Offset(math.cos(w + 0.157) * 3.05 - 0.15, math.sin(w + 0.157) * 2.62), 0.2, const Color(0x77D9B45C));
  }
  s.c.restore();
  void schild(List<Offset> o) {
    final p = vieleck(o);
    var m = Offset.zero;
    for (final e in o) {
      m += e / o.length.toDouble();
    }
    s.koerper(p, panzer, h: 0.12, glanz: 0.28, tief: 0.24, kante: 0.09);
    for (final (g, f) in const [(0.72, Color(0xFFB8893F)), (0.46, Color(0xFFD9B45C)), (0.24, Color(0xFF6B4A22))]) {
      s.c.drawPath(vieleck([for (final e in o) Offset.lerp(m, e, g)!]), Paint()..color = f.withValues(alpha: 0.72));
    }
  }

  for (final x in const [-1.95, -0.25, 1.4]) {
    schild([Offset(x - 0.55, -0.78), Offset(x + 0.55, -0.78), Offset(x + 0.92, 0), Offset(x + 0.55, 0.78), Offset(x - 0.55, 0.78), Offset(x - 0.92, 0)]);
  }
  for (final y in const [-1.0, 1.0]) {
    for (final (x, e) in const [(-1.55, 0.35), (-0.05, 0.12), (1.4, 0.4)]) {
      schild([Offset(x - 0.68, y * 0.92), Offset(x + 0.68, y * 0.92), Offset(x + 0.72 - e * 0.5, y * (2.05 - e)), Offset(x - 0.7 + (x < -1 ? e : 0), y * (2.05 - e * 0.6))]);
    }
  }
}
