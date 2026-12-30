part of 'fundstuecke.dart';

/// Was man in Taschen trägt oder verliert.
final Map<String, Fundstueck> _kleinkram = {
  'knopf': Fundstueck(3.4, 3.4, (s) {
    final f = s.wahl(const Color(0xFF6E4A2E));
    s.koerper(kreisPfad(Offset.zero, 1.7), f, h: 0.35, glanz: 0.35);
    s.linie(kreisPfad(Offset.zero, 1.16), ton(f, -0.35), 0.16);
    s.linie(kreisPfad(const Offset(0.06, 0.08), 1.16), ton(f, 0.3), 0.07);
    for (final o in const [Offset(-0.4, -0.4), Offset(0.4, -0.4), Offset(-0.4, 0.4), Offset(0.4, 0.4)]) {
      s.kreis(o, 0.2, const Color(0xFF140C08));
    }
    s.strang(Path()..moveTo(-0.4, -0.4)..lineTo(0.4, 0.4)..quadraticBezierTo(1.6, 1.4, 1.2, 2.5), const Color(0xFF3B3A44), 0.14, h: 0.15);
  }),
  'haar': Fundstueck(8, 3, (s) {
    final f = s.wahl(const Color(0xFF8A5A2B));
    s.strang(Path()..moveTo(-4, 0.6)..cubicTo(-2, -2, 0, 2.2, 1.6, 0.1)..cubicTo(2.6, -1.2, 3.4, -1, 4, -0.2), f, 0.11, h: 0.18);
  }),
  'faden': Fundstueck(6, 4, (s) {
    final f = s.wahl(_rot);
    s.strang(Path()..moveTo(-3, 1.2)..cubicTo(-2.4, -2.4, 1.6, -1.6, 0.6, 0.4)..cubicTo(-0.4, 2, 2.2, 2.4, 3, -0.6), f, 0.2, h: 0.2);
    for (final (a, b) in const [(Offset(-3, 1.2), Offset(-3.5, 1.7)), (Offset(-3, 1.2), Offset(-3.3, 2)), (Offset(3, -0.6), Offset(3.2, -1.3)), (Offset(3, -0.6), Offset(3.5, -1.1))]) {
      s.strich(a, b, f, 0.08);
    }
  }),
  'stofffetzen': Fundstueck(6, 5, (s) {
    final f = s.wahl(const Color(0xFF3E5443));
    final p = s.klecks(Offset.zero, 2.8, 2.2, ecken: 18, unruhe: 0.22, eckig: true);
    // Am Riss stehen die Fäden heraus, längs und quer, wie sie gewebt sind.
    for (var i = 0; i < 46; i++) {
      final w = s.z.zwischen(0, math.pi * 2), d = Offset(math.cos(w) * 2.55, math.sin(w) * 2), quer = math.cos(w).abs() > 0.7;
      final weit = s.z.zwischen(0.25, 0.75);
      s.strich(d, d + (quer ? Offset(weit * math.cos(w).sign, s.z.zwischen(-0.12, 0.12)) : Offset(s.z.zwischen(-0.12, 0.12), weit * math.sin(w).sign)), ton(f, s.z.zwischen(-0.1, 0.35)), 0.07);
    }
    s.koerper(p, f, h: 0.25, kante: 0.06);
    s.c.save();
    s.c.clipPath(p);
    final laengs = Path(), quer = Path();
    for (var i = -18; i <= 18; i++) {
      laengs..moveTo(i * 0.18, -3)..lineTo(i * 0.18 + 0.1, 3);
      quer..moveTo(-3.6, i * 0.18)..lineTo(3.6, i * 0.18 - 0.1);
    }
    s.linie(laengs, ton(f, -0.4).withValues(alpha: 0.3), 0.06);
    s.linie(quer, ton(f, 0.4).withValues(alpha: 0.22), 0.06);
    for (final (a, k, b) in const [(Offset(-2.6, -0.6), Offset(-0.6, -0.9), Offset(0.6, 0.6)), (Offset(0.2, 2.2), Offset(0.7, 0.8), Offset(2.4, -0.9))]) {
      final q = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(k.dx, k.dy, b.dx, b.dy);
      s.c.drawPath(q, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..strokeCap = StrokeCap.round..color = ton(f, -0.55).withValues(alpha: 0.4)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3));
      s.c.drawPath(q.shift(const Offset(-0.26, -0.28)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = ton(f, 0.5).withValues(alpha: 0.3)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.24));
    }
    s.c.restore();
  }),
  'schluessel': Fundstueck(9, 3.4, (s) {
    final f = s.wahl(_messing);
    s.metall(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: const Offset(-2.9, 0), radius: 1.65))
        ..addOval(Rect.fromCircle(center: const Offset(-2.9, 0), radius: 0.85)),
      f,
      h: 0.4,
    );
    s.metall(Path()..addRect(const Rect.fromLTRB(-1.4, -0.34, 4.3, 0.34)), f, h: 0.4);
    s.metall(Path()..addRect(const Rect.fromLTRB(2.4, 0.3, 3, 1.5))..addRect(const Rect.fromLTRB(3.4, 0.3, 4.2, 1.8)), f, h: 0.35);
    s.metall(eckPfad(const Offset(-1.2, 0), 0.5, 1.1, 0.1), f, h: 0);
  }),
  'schluesselbund': Fundstueck(11, 10, (s) {
    s.linie(kreisPfad(const Offset(0.4, 0.5), 2.2).shift(const Offset(0.2, 0.3)), const Color(0x66000000), 0.6);
    s.linie(kreisPfad(const Offset(0.4, 0.5), 2.2), _stahl, 0.42);
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0.35, 0.42), radius: 2.2), 2.8, 2), _weiss, 0.12);
    for (final (w, f, l) in [(0.5, _messing, 5.2), (1.35, _stahl, 4.4), (2.3, _messing, 4.7), (3.6, _kupfer, 4.0)]) {
      s.c.save();
      s.c.translate(0.4 + math.cos(w) * 2.2, 0.5 + math.sin(w) * 2.2);
      s.c.rotate(w);
      s.metall(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: const Offset(0.9, 0), radius: 1.05))..addOval(Rect.fromCircle(center: const Offset(0.6, 0), radius: 0.42)), f);
      s.metall(Path()..addRect(Rect.fromLTRB(1.8, -0.24, l, 0.24)), f);
      s.metall(Path()..addRect(Rect.fromLTRB(l - 1.2, 0.2, l - 0.8, 0.9))..addRect(Rect.fromLTRB(l - 0.5, 0.2, l, 1.1)), f);
      s.c.restore();
    }
  }),
  'zahlenschloss': Fundstueck(8, 10.4, (s) {
    final f = s.wahl(_messing);
    final buegel = Path()..moveTo(-2.3, 0)..lineTo(-2.3, -2.4)..arcToPoint(const Offset(2.3, -2.4), radius: const Radius.circular(2.3))..lineTo(2.3, 0);
    s
      ..linie(buegel.shift(const Offset(0.25, 0.3)), const Color(0x55000000), 1.1)
      ..linie(buegel, const Color(0xFF6F767E), 1.05)
      ..linie(buegel.shift(const Offset(-0.12, -0.14)), const Color(0xFFDDE2E6), 0.34)
      ..metall(Path()..addRRect(RRect.fromLTRBR(-3.9, -0.4, 3.9, 5.1, const Radius.circular(0.8))), f, h: 0.4)
      ..linie(Path()..addRRect(RRect.fromLTRBR(-3.5, 0, 3.5, 4.7, const Radius.circular(0.5))), ton(f, -0.4), 0.1);
    // Vier Rädchen, auf jedem eine Ziffer aus geraden Strichen.
    const ziffern = [
      [Offset(-0.4, -0.7), Offset(0.4, -0.7), Offset(-0.1, 0.8)],
      [Offset(-0.1, -0.5), Offset(0.15, -0.8), Offset(0.15, 0.8)],
      [Offset(0.25, 0.8), Offset(0.25, -0.8), Offset(-0.45, 0.25), Offset(0.45, 0.25)],
      [Offset(-0.4, -0.7), Offset(0.4, -0.7), Offset(0, -0.05), Offset(0.4, 0.35), Offset(0.1, 0.8), Offset(-0.4, 0.7)],
    ];
    for (final (i, z) in ziffern.indexed) {
      final m = Offset(-2.4 + 1.6 * i, 2.35);
      s
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: 1.36, height: 3.3), const Radius.circular(0.25))), const Color(0xFF2B2A2E), h: 0, kante: 0.12, glanz: 0.5)
        ..linie(Path()..addPolygon([for (final p in z) p + m], false), _weiss, 0.24);
    }
  }),
  'muenze': Fundstueck(3.6, 3.6, (s) {
    final f = s.wahl(_silber);
    s.metall(kreisPfad(Offset.zero, 1.8), f, h: 0.25);
    s.linie(kreisPfad(Offset.zero, 1.5), ton(f, -0.35), 0.1);
    final kopf = Path()..moveTo(-0.7, 1)..quadraticBezierTo(-0.5, 0.4, -0.3, 0.3)..quadraticBezierTo(-1, -1, 0.1, -1.1)..quadraticBezierTo(0.9, -1, 0.7, -0.3)..lineTo(0.95, 0)..lineTo(0.6, 0.2)..quadraticBezierTo(0.6, 0.6, 0.8, 1)..close();
    s.koerper(kopf, ton(f, -0.08), h: 0.06, kante: 0.08, glanz: 0.35);
  }),
  'ring': Fundstueck(3.6, 4, (s) {
    final f = s.wahl(_gold);
    s.metall(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: const Offset(0, 0.4), radius: 1.6))..addOval(Rect.fromCircle(center: const Offset(0, 0.4), radius: 1.22)), f, h: 0.4);
    s.glas(vieleck(const [Offset(-0.75, -1.4), Offset(-0.4, -1.95), Offset(0.4, -1.95), Offset(0.75, -1.4), Offset(0, -0.7)]), const Color(0xFF2F8F6B), dichte: 0.75);
    s.kreis(const Offset(-0.25, -1.55), 0.16, const Color(0xEEFFFFFF));
  }),
  'ohrring': Fundstueck(2.4, 4.4, (s) {
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, -1.4), radius: 0.7), 2.2, 4.6), _gold, 0.2);
    final f = s.wahl(const Color(0xFFEDE6DA));
    s.koerper(kreisPfad(const Offset(0, 0.7), 1.1), f, h: 0.4, glanz: 0.5, kante: 0.05);
    s.hauch(const Offset(-0.35, 0.3), 0.5, const Color(0xEEFFFFFF));
  }),
  'perle': Fundstueck(1.8, 1.8, (s) {
    final f = s.wahl(const Color(0xFFE9E1D4));
    s.koerper(kreisPfad(Offset.zero, 0.9), f, h: 0.35, glanz: 0.5, tief: 0.4, kante: 0.04);
    s.hauch(const Offset(-0.3, -0.3), 0.42, const Color(0xF0FFFFFF));
  }),
  'kette': Fundstueck(10, 8, (s) {
    final f = s.wahl(_gold);
    for (var i = 0; i < 46; i++) {
      final w = i / 46 * math.pi * 2 + 0.3, r = 1 + 0.16 * math.sin(w * 3);
      final o = Offset(math.cos(w) * 4.6 * r, math.sin(w) * 3.2 * r - 0.4);
      s.c.save();
      s.c.translate(o.dx, o.dy);
      s.c.rotate(w + (i.isEven ? 1.57 : 1.2));
      s.linie(ovalPfad(const Offset(0.12, 0.2), 0.75, 0.4), const Color(0x55000000), 0.2);
      s.linie(ovalPfad(Offset.zero, 0.75, 0.4), i.isEven ? f : ton(f, 0.35), 0.17);
      s.c.restore();
    }
    s.metall(ovalPfad(const Offset(0.6, 3.8), 2.1, 2.7), f);
    s.linie(ovalPfad(const Offset(0.6, 3.8), 1.4, 1.9), ton(f, -0.4), 0.1);
  }),
  'uhr': Fundstueck(8, 10.5, (s) {
    final f = s.wahl(_gold);
    s.metall(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: const Offset(0, -4.4), radius: 0.95))..addOval(Rect.fromCircle(center: const Offset(0, -4.4), radius: 0.55)), f);
    s.metall(eckPfad(const Offset(0, -3.4), 0.9, 0.9, 0.2), f);
    s.metall(kreisPfad(const Offset(0, 0.8), 3.9), f, h: 0.7);
    s.koerper(kreisPfad(const Offset(0, 0.8), 3.25), const Color(0xFFF4EEDD), h: 0, tief: 0.12);
    for (var i = 0; i < 12; i++) {
      final w = i / 12 * math.pi * 2, d = Offset(math.sin(w), -math.cos(w));
      s.strich(const Offset(0, 0.8) + d * 2.4, const Offset(0, 0.8) + d * (i % 3 == 0 ? 2.95 : 2.75), _druck, i % 3 == 0 ? 0.24 : 0.12);
    }
    s.strich(const Offset(0, 0.8), const Offset(-1.1, -0.4), _druck, 0.24);
    s.strich(const Offset(0, 0.8), const Offset(0.5, -1.5), _druck, 0.16);
    s.kreis(const Offset(0, 0.8), 0.22, _gold);
    // Sprung im Glas.
    s.linie(Path()..moveTo(-2.6, -0.6)..lineTo(-0.6, 0.9)..lineTo(0.4, 2.6)..moveTo(-0.6, 0.9)..lineTo(2.4, 0.4), const Color(0x99FFFFFF), 0.08);
    s.c.drawPath(kreisPfad(const Offset(0, 0.8), 3.2), Paint()..shader = const LinearGradient(begin: Alignment(-1, -1), end: Alignment(0.2, 0.4), colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)]).createShader(const Rect.fromLTRB(-3.2, -2.4, 3.2, 4)));
  }),
  'armbanduhr': Fundstueck(5, 13, (s) {
    s.koerper(eckPfad(const Offset(0, -4.4), 2.6, 5, 0.6), _leder, h: 0.4);
    s.koerper(eckPfad(const Offset(0, 4.6), 2.6, 5.4, 0.6), _leder, h: 0.4);
    for (var i = 0; i < 4; i++) {
      s.kreis(Offset(0, 4.2 + i * 0.8), 0.17, const Color(0xFF1C0F08));
    }
    s.metall(kreisPfad(Offset.zero, 2.3), s.wahl(_silber), h: 0.5);
    s.koerper(kreisPfad(Offset.zero, 1.8), const Color(0xFFF1ECE0), h: 0, tief: 0.1);
    s.strich(Offset.zero, const Offset(0.9, -0.5), _druck, 0.2);
    s.strich(Offset.zero, const Offset(-0.3, -1.4), _druck, 0.13);
    s.hauch(const Offset(-0.7, -0.8), 1, const Color(0x77FFFFFF));
  }),
  'brille': Fundstueck(12, 5, (s) {
    final f = s.wahl(const Color(0xFF3A2A1E));
    s.strang(Path()..moveTo(-5, -0.4)..quadraticBezierTo(-6.4, -3, -3, -3.4)..moveTo(5, -0.4)..quadraticBezierTo(6.6, -2.6, 3.4, -3.3), f, 0.3);
    for (final x in const [-2.8, 2.8]) {
      s.glas(kreisPfad(Offset(x, 0.4), 2.15), const Color(0xFF9FC1C8), dichte: 0.14);
      s.linie(kreisPfad(Offset(x + 0.12, 0.56), 2.15), const Color(0x55000000), 0.34);
      s.linie(kreisPfad(Offset(x, 0.4), 2.15), f, 0.34);
      s.linie(Path()..addArc(Rect.fromCircle(center: Offset(x, 0.4), radius: 1.6), 3.3, 1), const Color(0xBBFFFFFF), 0.2);
    }
    s.strang(Path()..moveTo(-0.8, 0)..quadraticBezierTo(0, -0.8, 0.8, 0), f, 0.3);
  }),
  'handschuh': Fundstueck(9, 12, (s) {
    final f = s.wahl(const Color(0xFF4A3526));
    final p = Path()
      ..moveTo(-2.6, 5.6)
      ..lineTo(-2.9, 0.6)
      ..quadraticBezierTo(-3.4, -2, -3.3, -3.6)
      ..quadraticBezierTo(-2.8, -4.6, -2.2, -3.6)
      ..lineTo(-1.7, -1)
      ..quadraticBezierTo(-1.9, -4.4, -1.4, -5.4)
      ..quadraticBezierTo(-0.7, -6, -0.3, -5.2)
      ..lineTo(-0.1, -1.3)
      ..quadraticBezierTo(0.2, -4.6, 0.7, -5.2)
      ..quadraticBezierTo(1.4, -5.5, 1.6, -4.6)
      ..lineTo(1.4, -0.9)
      ..quadraticBezierTo(2, -3, 2.5, -3.6)
      ..quadraticBezierTo(3.2, -3.6, 3.1, -2.6)
      ..lineTo(2.5, 0.8)
      ..quadraticBezierTo(3.6, 0.2, 4.2, -0.4)
      ..quadraticBezierTo(5, -0.3, 4.6, 0.6)
      ..quadraticBezierTo(3.4, 2.6, 2.3, 3.4)
      ..lineTo(2.2, 5.6)
      ..close();
    s.koerper(p, f, h: 0.5, kante: 0.18);
    s.c.save();
    s.c.clipPath(p);
    for (final x in const [-1.5, 0.1, 1.7]) {
      s.strich(Offset(x, -0.6), Offset(x * 0.8, 1.8), const Color(0x44000000), 0.2);
      s.strich(Offset(x + 0.2, -0.6), Offset(x * 0.8 + 0.2, 1.8), const Color(0x22FFFFFF), 0.12);
    }
    s.c.drawRect(const Rect.fromLTRB(-3, 4.3, 3, 4.7), Paint()..color = const Color(0x55000000));
    s.koernung(p, 160, const Color(0x18FFFFFF), const Color(0x2A000000));
    s.c.restore();
  }),
  'taschentuch': Fundstueck(12, 11, (s) => _taschentuch(s, zeichen: true), deckt: true),
  'streichholz': Fundstueck(6, 0.8, (s) {
    s.koerper(Path()..addRect(const Rect.fromLTRB(-3, -0.17, 2.4, 0.17)), const Color(0xFFD9BE8C), h: 0.2, kante: 0.05);
    s.koerper(ovalPfad(const Offset(2.6, 0), 1, 0.62), s.wahl(const Color(0xFF241C1A)), h: 0.2);
  }),
  'streichholzschachtel': Fundstueck(7, 4.6, (s) {
    final f = s.wahl(const Color(0xFFB8432F));
    s.koerper(eckPfad(const Offset(0.7, 0), 6.6, 4.1, 0.1), const Color(0xFFD9C7A0), h: 0.6);
    s.koerper(eckPfad(const Offset(-0.3, 0), 6.4, 4.4, 0.1), f, h: 0.2);
    s.linie(Path()..addRect(const Rect.fromLTRB(-3, -1.7, 2.4, 1.7)), const Color(0xFFEBD9A6), 0.14);
    s.linie(Path()..moveTo(-1.8, 0.9)..lineTo(-0.3, -1)..lineTo(1.2, 0.9)..close(), const Color(0xFFEBD9A6), 0.22);
    s.c.drawRect(const Rect.fromLTRB(-3.5, 1.85, 2.9, 2.2), Paint()..color = const Color(0xFF3A2A24));
  }),
  'lippenstift': Fundstueck(7, 2, (s) {
    s.metall(eckPfad(const Offset(-1.6, 0), 3.6, 1.9, 0.2), _gold);
    s.metall(eckPfad(const Offset(0.8, 0), 1.6, 1.5, 0.1), _silber);
    s.koerper(Path()..moveTo(1.6, -0.62)..lineTo(2.9, -0.62)..quadraticBezierTo(3.7, -0.2, 3.5, 0.62)..lineTo(1.6, 0.62)..close(), s.wahl(const Color(0xFFB0203C)), h: 0.3, glanz: 0.35);
  }),
  'spiegel': Fundstueck(7, 13, (s) {
    final f = s.wahl(_silber);
    s.metall(eckPfad(const Offset(0, 4.2), 1.3, 5, 0.6), f, h: 0.5);
    s.metall(ovalPfad(const Offset(0, -2.2), 6.8, 7.8), f, h: 0.6);
    const r = Rect.fromLTRB(-2.7, -5.4, 2.7, 1);
    s.c.drawOval(r, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFDCE8EA), Color(0xFF7F979C), Color(0xFFB8CBCE)]).createShader(r));
    s.strich(const Offset(-1.6, -1.4), const Offset(0.7, -4), const Color(0xAAFFFFFF), 0.4);
    s.strich(const Offset(-0.9, -0.7), const Offset(1.2, -3), const Color(0x66FFFFFF), 0.18);
  }),
  'kamm': Fundstueck(9, 3, (s) {
    final f = s.wahl(const Color(0xFF7A4A26));
    final p = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.5, -1.4, 4.5, -0.3), const Radius.circular(0.5)));
    for (var i = 0; i < 22; i++) {
      if (i == 13) continue;
      p.addRect(Rect.fromLTRB(-4.2 + i * 0.39, -0.4, -4.0 + i * 0.39, 1.5));
    }
    s.koerper(p, f, h: 0.3, kante: 0.05, glanz: 0.35);
  }),
  'flaeschchen': Fundstueck(4, 8, (s) {
    final f = s.wahl(const Color(0xFF7A4A1E));
    s.glas(Path()..moveTo(-1.8, -1.6)..quadraticBezierTo(-1.8, -2.4, -0.8, -2.6)..lineTo(-0.8, -3.2)..lineTo(0.8, -3.2)..lineTo(0.8, -2.6)..quadraticBezierTo(1.8, -2.4, 1.8, -1.6)..lineTo(1.8, 3.6)..quadraticBezierTo(1.8, 4, 1.4, 4)..lineTo(-1.4, 4)..quadraticBezierTo(-1.8, 4, -1.8, 3.6)..close(), f, h: 0.5, dichte: 0.6);
    s.koerper(eckPfad(const Offset(0, -3.6), 1.4, 0.9, 0.2), const Color(0xFFB98F5E), h: 0.2);
    s.papier(eckPfad(const Offset(0, 1.2), 3.2, 3, 0.1), _papierton, h: 0.05, fasern: 12);
    s.schrift(const Rect.fromLTRB(-1.2, 0, 1.2, 2.3), 3, _druck, breite: 0.1);
    s.strich(const Offset(-1.3, -1.4), const Offset(-1.3, 3.3), const Color(0x88FFFFFF), 0.2);
  }),
  'pille': Fundstueck(1.6, 1.6, (s) {
    s.koerper(kreisPfad(Offset.zero, 0.8), s.wahl(_weiss), h: 0.2, tief: 0.2, kante: 0.05);
    s.strich(const Offset(-0.55, 0), const Offset(0.55, 0), const Color(0x55000000), 0.1);
  }),
  'nadel': Fundstueck(4.4, 0.8, (s) {
    s.strang(Path()..moveTo(-2.2, 0)..lineTo(1.8, 0), _silber, 0.13, h: 0.2);
    s.koerper(kreisPfad(const Offset(1.9, 0), 0.36), s.wahl(_rot), h: 0.2, glanz: 0.5);
  }),
  'krawattennadel': Fundstueck(6, 1.6, (s) {
    s.strang(Path()..moveTo(-3, 0)..lineTo(2, 0), _gold, 0.18, h: 0.25);
    s.glas(vieleck(const [Offset(1.6, 0), Offset(2.4, -0.8), Offset(3.2, 0), Offset(2.4, 0.8)]), s.wahl(const Color(0xFF9C1F34)), dichte: 0.8);
    s.kreis(const Offset(2.2, -0.25), 0.14, const Color(0xEEFFFFFF));
  }),
  // Zwei Rollen in Bankpapier, eine liegt an der anderen. Vorn sieht man die letzte Münze.
  'muenzrollen': Fundstueck(11, 8, (s) {
    final f = s.wahl(const Color(0xFFD9C49A));
    for (final (o, w, farbe) in [(const Offset(0.5, -1.7), -0.05, f), (const Offset(-0.5, 1.5), 0.07, ton(f, -0.08))]) {
      s.c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w);
      final rolle = Path()
        ..moveTo(-4, -1.5)
        ..lineTo(3.4, -1.5)
        ..quadraticBezierTo(4.4, 0, 3.4, 1.5)
        ..lineTo(-4, 1.5)
        ..close();
      s.koerper(rolle, farbe, h: 0.7, glanz: 0.1);
      s.c
        ..save()
        ..clipPath(rolle);
      // Rund wird die Rolle durch das Licht: oben hell, unten im Schatten.
      s.c.drawRect(const Rect.fromLTRB(-4, -1.5, 4.4, 1.5), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x2EFFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF), Color(0x73331F0C)], stops: [0, 0.24, 0.5, 1]).createShader(const Rect.fromLTRB(-4, -1.5, 4.4, 1.5)));
      s.c.drawRect(const Rect.fromLTRB(-1.3, -1.6, 0.9, 1.6), Paint()..color = const Color(0x8A3E6B58));
      // Unter dem Papier zeichnen sich die Ränder der Münzen ab.
      for (var x = -3.3; x < 3.6; x += 0.62) {
        s.strich(Offset(x, -1.4), Offset(x + 0.12, 1.4), const Color(0x1F3A2712), 0.08);
      }
      s.c.restore();
      // Am Ende ist das Papier eingeschlagen, in der Mitte bleibt die Münze frei.
      s.koerper(ovalPfad(const Offset(-4, 0), 1.5, 3), ton(farbe, 0.12), h: 0.1);
      s.metall(ovalPfad(const Offset(-4.05, 0), 1.05, 2.2), _silber, h: 0.08);
      s.linie(ovalPfad(const Offset(-4.05, 0), 0.78, 1.7), ton(_silber, -0.35), 0.08);
      s.c.restore();
    }
  }),
  'geldschein': Fundstueck(11, 5.6, (s) {
    final f = s.wahl(const Color(0xFFA9B78F));
    s.papier(s.blatt(11, 5.6), f, fasern: 40);
    s.linie(Path()..addRect(const Rect.fromLTRB(-5, -2.3, 5, 2.3)), ton(f, -0.45), 0.12);
    s.linie(ovalPfad(Offset.zero, 3, 3.6), ton(f, -0.45), 0.14);
    s.koerper(ovalPfad(const Offset(0, -0.2), 1.4, 1.9), ton(f, -0.3), h: 0);
    for (final x in const [-3.6, 3.6]) {
      s.linie(kreisPfad(Offset(x, 0), 0.8), ton(f, -0.4), 0.12);
    }
  }),
};
