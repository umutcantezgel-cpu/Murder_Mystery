part of 'fundstuecke.dart';

/// Vom Tisch des Geräuschemachers: womit es im Hörspiel donnert, regnet und trabt.
final Map<String, Fundstueck> _geraeusche = {
  'kokosnuss': Fundstueck(12, 7, (s) {
    for (final (x, w) in const [(-3.0, -0.2), (3.0, 0.25)]) {
      s.c.save();
      s.c.translate(x, 0);
      s.c.rotate(w);
      s.koerper(s.klecks(Offset.zero, 3, 2.9, unruhe: 0.05), s.wahl(const Color(0xFF6A4526)), h: 0.8, glanz: 0.1);
      for (var i = 0; i < 46; i++) {
        final d = Offset.fromDirection(s.z.zwischen(0, 2 * math.pi));
        s.strich(d * s.z.zwischen(2.3, 2.8), d * s.z.zwischen(2.8, 3.25), i.isEven ? const Color(0xAA8A6238) : const Color(0xAA3E2512), 0.1);
      }
      s.koerper(kreisPfad(Offset.zero, 2.35), const Color(0xFFF2EBDC), h: 0, tief: 0.12);
      s.c.drawCircle(const Offset(0.1, 0.1), 1.75, Paint()..shader = const RadialGradient(center: Alignment(0.4, 0.5), colors: [Color(0xFFE9E0CC), Color(0xFF9C8B70)]).createShader(Rect.fromCircle(center: Offset.zero, radius: 1.75)));
      s.c.restore();
    }
  }),
  'donnerblech': Fundstueck(13, 9, (s) {
    final p = Path()..moveTo(-6, -4)..quadraticBezierTo(-2, -4.7, 1, -4)..quadraticBezierTo(4, -3.4, 6.2, -4.1)..lineTo(6, 3.8)..quadraticBezierTo(2.5, 4.6, 0, 3.8)..quadraticBezierTo(-3, 3.1, -6.2, 4)..close();
    s.metall(p, s.wahl(const Color(0xFFA9B0B6)), h: 1);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 5; i++) {
      final x = -5 + i * 2.5;
      s.linie(Path()..moveTo(x, -5)..quadraticBezierTo(x + 1.3, 0, x - 0.2, 5), i.isEven ? const Color(0x55FFFFFF) : const Color(0x44000000), 0.7);
    }
    s.c.restore();
    for (final x in const [-3.6, 3.6]) {
      s.kreis(Offset(x, -3.4), 0.36, const Color(0xFF1A1A1C));
      s.strang(Path()..moveTo(x, -3.4)..quadraticBezierTo(x * 0.6, -6, 0, -5.6), const Color(0xFFB59A66), 0.32);
    }
  }, deckt: true),
  'erbsensieb': Fundstueck(10, 10, (s) {
    s.koerper(kreisPfad(Offset.zero, 4.9), s.wahl(const Color(0xFFB07A44)), h: 0.9, glanz: 0.3);
    s.kreis(Offset.zero, 4.2, const Color(0xFF3A2C20));
    s.c.save();
    s.c.clipPath(kreisPfad(Offset.zero, 4.2));
    for (var i = -10; i <= 10; i++) {
      s.strich(Offset(i * 0.42, -5), Offset(i * 0.42, 5), const Color(0x99C9C2B2), 0.09);
      s.strich(Offset(-5, i * 0.42), Offset(5, i * 0.42), const Color(0x99A8A294), 0.09);
    }
    for (var i = 0; i < 54; i++) {
      final d = Offset.fromDirection(s.z.zwischen(0, 2 * math.pi)) * 4.0 * math.sqrt(s.z.naechste());
      final o = d * 0.8 + const Offset(0.6, 0.7);
      s.koerper(kreisPfad(o, 0.38), i % 5 == 0 ? const Color(0xFFD0B65A) : const Color(0xFFA8B457), h: 0.18, glanz: 0.4, kante: 0.05);
    }
    s.c.restore();
  }),
  'windmaschine': Fundstueck(12, 9, (s) {
    for (final y in const [-3.6, 3.6]) {
      s.koerper(eckPfad(Offset(0, y), 11, 1, 0.2), _holz, h: 0.7);
    }
    final w = s.wahl(const Color(0xFF9A6A3A));
    s.koerper(eckPfad(Offset.zero, 8.4, 5.8, 0.3), w, h: 0.6);
    for (var i = 0; i < 9; i++) {
      s.koerper(eckPfad(Offset(0, -2.6 + i * 0.65), 8.2, 0.42, 0.1), ton(w, 0.15 - (i - 3).abs() * 0.07), h: 0.12, kante: 0.05);
    }
    // Leinen über der Trommel, es reibt beim Drehen.
    final t = Path()..moveTo(-2.6, -4.2)..quadraticBezierTo(0, -4.5, 2.6, -4.2)..lineTo(2.9, 3.2)..quadraticBezierTo(0, 3.9, -2.8, 3.3)..close();
    s.koerper(t, const Color(0xFFE2D7BC), h: 0.35, tief: 0.16);
    for (var i = 0; i < 6; i++) {
      s.linie(Path()..moveTo(-2.2 + i * 0.9, -4)..quadraticBezierTo(-2 + i * 0.85, 0, -2.3 + i * 0.95, 3.2), const Color(0x225A4426), 0.14);
    }
    s.metall(eckPfad(const Offset(5.4, 0), 2, 0.5), _stahl);
    s.metall(eckPfad(const Offset(6.2, 1.1), 0.5, 2.6, 0.2), _stahl);
    s.koerper(eckPfad(const Offset(6.6, 2.6), 1.7, 0.8, 0.4), _dunkelholz, h: 0.5, glanz: 0.4);
  }, deckt: true),
  'zellophan': Fundstueck(9, 7, (s) {
    final f = s.wahl(const Color(0xFFDCE8EC));
    final p = s.klecks(Offset.zero, 4.2, 3.2, ecken: 17, unruhe: 0.24, eckig: true);
    s.glas(p, f, h: 0.7, dichte: 0.34);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 34; i++) {
      final a = Offset(s.z.zwischen(-4, 4), s.z.zwischen(-3, 3)), d = Offset.fromDirection(s.z.zwischen(0, 2 * math.pi)), b = a + d * s.z.zwischen(0.8, 2.6), e = b + Offset.fromDirection(d.direction + s.z.zwischen(0.8, 2)) * s.z.zwischen(0.5, 1.8);
      s.c.drawPath(vieleck([a, b, e]), Paint()..color = i.isEven ? const Color(0x3DFFFFFF) : const Color(0x26405A66));
      s.strich(a, b, const Color(0xB3FFFFFF), 0.09);
    }
    s.c.restore();
  }),
  'staerkebeutel': Fundstueck(8, 8, (s) {
    final f = s.wahl(const Color(0xFFE8E1D0));
    s.koerper(s.klecks(const Offset(0, 1), 3.6, 3, ecken: 11, unruhe: 0.08), f, h: 1, tief: 0.26);
    s.koerper(Path()..moveTo(-1, -1.6)..quadraticBezierTo(-2.4, -3.4, -1.7, -3.9)..quadraticBezierTo(0, -3.2, 1.8, -3.9)..quadraticBezierTo(2.4, -3.3, 1, -1.6)..close(), ton(f, 0.1), h: 0.4);
    s.strang(Path()..moveTo(-1.2, -1.7)..quadraticBezierTo(0, -1.2, 1.2, -1.7), const Color(0xFFA3242F), 0.42);
    for (final o in const [Offset(-1.8, 0.4), Offset(1.6, 0.9), Offset(0.1, 2.3), Offset(-0.6, 0.6)]) {
      s.linie(Path()..moveTo(o.dx - 0.8, o.dy)..quadraticBezierTo(o.dx, o.dy + 0.5, o.dx + 0.8, o.dy - 0.1), const Color(0x40503C20), 0.2);
    }
    s.koernung(kreisPfad(const Offset(2.9, 3.3), 1.2), 60, const Color(0xCCFFFFFF), const Color(0x88D8D0BE));
  }),
  'tuerchen': Fundstueck(8, 11, (s) {
    final f = s.wahl(const Color(0xFF6E4326));
    s.koerper(eckPfad(Offset.zero, 7.6, 10.6, 0.2), ton(f, -0.25), h: 0.9);
    s.kreis(const Offset(-2.7, -4.4), 0.2, const Color(0xFF2A1A10));
    s.koerper(eckPfad(const Offset(0, 0.2), 5.8, 9, 0.12), f, h: 0.35, glanz: 0.24);
    for (final (y, h) in const [(-2.2, 3.2), (2.2, 3.4)]) {
      s.koerper(eckPfad(Offset(0, y), 4, h, 0.1), ton(f, -0.16), h: 0, kante: 0.2);
    }
    for (final y in const [-3.0, 3.0]) {
      s.metall(eckPfad(Offset(-2.9, y), 0.7, 1.3, 0.1), _messing, h: 0.15);
    }
    s.metall(kreisPfad(const Offset(2.2, 0.3), 0.48), _messing, h: 0.45);
    s.metall(eckPfad(const Offset(2.95, -0.9), 1.5, 0.4, 0.1), _stahl, h: 0.2);
  }, deckt: true),
  'kieskiste': Fundstueck(12, 8, (s) {
    s.koerper(eckPfad(Offset.zero, 11.4, 7.4, 0.3), s.wahl(_holz), h: 1, glanz: 0.22);
    final p = eckPfad(Offset.zero, 10, 6, 0.2);
    s.c.drawPath(p, Paint()..color = const Color(0xFF4A4238));
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 210; i++) {
      final o = Offset(s.z.zwischen(-5, 5), s.z.zwischen(-3, 3)), r = s.z.zwischen(0.24, 0.5);
      s.koerper(s.klecks(o, r, r * 0.8, ecken: 6), [const Color(0xFFB2A894), const Color(0xFF8E887C), const Color(0xFFC9BDA4), const Color(0xFF766E62)][i % 4], h: 0.12, kante: 0.04);
    }
    s.c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
    s.c.restore();
  }, deckt: true),
  'lineal': Fundstueck(14, 2.4, (s) {
    s.koerper(eckPfad(Offset.zero, 13.6, 2, 0.12), s.wahl(const Color(0xFFD9B063)), h: 0.3, glanz: 0.28);
    for (var i = 0; i <= 60; i++) {
      final x = -6.4 + i * 12.8 / 60;
      s.strich(Offset(x, -1), Offset(x, i % 5 == 0 ? -0.35 : -0.66), const Color(0xCC2A1E10), 0.07);
    }
    s.kreis(const Offset(6.2, 0.5), 0.2, const Color(0xFF3A2814));
  }),
  'salzstreuer': Fundstueck(6, 9, (s) {
    s.glas(vieleck(const [Offset(-1.7, -1.6), Offset(1.7, -1.6), Offset(2.6, 4), Offset(-2.6, 4)]), const Color(0xFFBFD3DA), h: 0.7, dichte: 0.4);
    s.koerper(vieleck(const [Offset(-2, 0.7), Offset(2, 0.4), Offset(2.4, 3.7), Offset(-2.4, 3.7)]), s.wahl(const Color(0xFFF6F3EC)), h: 0, tief: 0.1);
    for (var i = 0; i < 30; i++) {
      s.kreis(Offset(s.z.zwischen(-1.9, 1.9), s.z.zwischen(0.9, 3.5)), 0.12, i.isEven ? const Color(0xCCFFFFFF) : const Color(0x55808890));
    }
    for (final x in const [-0.8, 0.8]) {
      s.strich(Offset(x, -1.5), Offset(x * 1.6, 3.9), const Color(0x66FFFFFF), 0.12);
    }
    s.metall(Path()..moveTo(-1.9, -1.4)..lineTo(-1.8, -2.8)..quadraticBezierTo(-1.4, -4.4, 0, -4.4)..quadraticBezierTo(1.4, -4.4, 1.8, -2.8)..lineTo(1.9, -1.4)..close(), _silber, h: 0.3);
    for (final (x, y) in const [(-0.7, -3.3), (0.0, -3.7), (0.7, -3.3), (-0.35, -2.8), (0.35, -2.8)]) {
      s.kreis(Offset(x, y), 0.16, const Color(0xFF2A2C30));
    }
  }),
  'wasserschuessel': Fundstueck(10, 10, (s) {
    s.koerper(kreisPfad(Offset.zero, 4.8), s.wahl(const Color(0xFFE4E6E4)), h: 1, glanz: 0.3);
    s.linie(kreisPfad(Offset.zero, 4.55), ton(_blau, 0.1), 0.24);
    s.c.drawCircle(Offset.zero, 3.9, Paint()..shader = const RadialGradient(center: Alignment(-0.3, -0.4), colors: [Color(0xFF9CC4CC), Color(0xFF4F8792), Color(0xFF2E5A66)]).createShader(Rect.fromCircle(center: Offset.zero, radius: 3.9)));
    for (final r in const [0.8, 1.7, 2.7]) {
      s.linie(ovalPfad(const Offset(0.5, 0.4), r * 2, r * 1.86), Color.fromRGBO(255, 255, 255, 0.5 - r * 0.12), 0.16);
    }
    s.hauch(const Offset(-1.6, -1.8), 1.2, const Color(0x99FFFFFF));
  }),
};
