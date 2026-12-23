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
    final o = <Offset>[];
    const r = <double>[2.9, 1.3, 2.5, 1.1, 2.1, 0.7, 2.1, 1.1, 2.5, 1.3];
    for (var i = 0; i < 10; i++) {
      final w = -math.pi / 2 + i / 10 * math.pi * 2;
      o.add(Offset(math.cos(w) * r[i], math.sin(w) * r[i]));
    }
    s.koerper(vieleck(o), f, h: 0.28, kante: 0.1);
    for (final i in const [0, 2, 4, 6, 8]) {
      s.strich(const Offset(0, 0.6), o[i] * 0.85, ton(f, -0.35), 0.08);
    }
    s.strich(const Offset(0, 0.6), const Offset(0.4, 3.2), ton(f, -0.4), 0.16);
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
};
