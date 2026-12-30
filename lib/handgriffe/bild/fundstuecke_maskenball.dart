part of 'fundstuecke.dart';

const _gips = Color(0xFFEFEBE2), _wolle = Color(0xFFF1E8D6), _violett = Color(0xFF6A3FA0), _korkton = Color(0xFFC79560);

/// Verschnörkelte Zeile in Tinte, von [von] bis [bis] auf Höhe [y].
void _zeile(Stift s, double von, double bis, double y, Color f, [double d = 0.16]) {
  final p = Path()..moveTo(von, y);
  for (var x = von; x < bis - 0.6; x += 0.8) {
    p.cubicTo(x + 0.15, y - s.z.zwischen(0.3, 0.9), x + 0.5, y + s.z.zwischen(0.1, 0.4), x + 0.8, y - s.z.zwischen(0, 0.15));
  }
  s.linie(p, f, d);
}

/// Krause Wolle in der Form [p].
void _kraus(Stift s, Path p, Color f, int n) {
  final b = p.getBounds();
  s.c.save();
  s.c.clipPath(p);
  for (var i = 0; i < n; i++) {
    final o = Offset(s.z.zwischen(b.left, b.right), s.z.zwischen(b.top, b.bottom)), r = s.z.zwischen(0.35, 0.8);
    final a = s.z.zwischen(0, 6.2);
    s.linie(Path()..addArc(Rect.fromCircle(center: o, radius: r), a, 4.2), i.isEven ? ton(f, -0.2).withValues(alpha: 0.6) : ton(f, 0.5).withValues(alpha: 0.8), 0.16);
  }
  s.c.restore();
}

/// Notenzeilen von [von] bis [bis], je fünf Linien ab den Höhen [zeilen], dazu Köpfe und Hälse.
void _notenzeilen(Stift s, double von, double bis, List<double> zeilen) {
  const f = Color(0xC03A3024);
  for (final y in zeilen) {
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(von, y + i * 0.5), Offset(bis, y + i * 0.5), const Color(0x773A3024), 0.07);
    }
    for (var x = von + 0.9; x < bis - 0.4; x += s.z.zwischen(0.8, 1.5)) {
      final n = Offset(x, y + (s.z.zwischen(0, 4.9)).floor() * 0.5);
      s.c.drawOval(Rect.fromCenter(center: n, width: 0.62, height: 0.44), Paint()..color = f);
      final hoch = n.dy > y + 1;
      s.strich(n.translate(hoch ? 0.26 : -0.26, 0), n.translate(hoch ? 0.26 : -0.26, hoch ? -1.5 : 1.5), f, 0.1);
    }
  }
}

/// Umriss einer Halbmaske, [w] halb so breit.
Path _halbmaskenform(double w) => Path()
  ..moveTo(0, -w * 0.3)
  ..quadraticBezierTo(w * 0.55, -w * 0.66, w, -w * 0.42)
  ..quadraticBezierTo(w * 0.98, w * 0.34, w * 0.42, w * 0.4)
  ..quadraticBezierTo(w * 0.14, w * 0.34, 0, w * 0.06)
  ..quadraticBezierTo(-w * 0.14, w * 0.34, -w * 0.42, w * 0.4)
  ..quadraticBezierTo(-w * 0.98, w * 0.34, -w, -w * 0.42)
  ..quadraticBezierTo(-w * 0.55, -w * 0.66, 0, -w * 0.3)
  ..close();

/// Ein König oder eine Königin an Fäden, von vorn.
void _marionette(Stift s, {required Color kleid, required Color haar, required bool koenigin}) {
  for (final x in const [-3.2, 0.0, 3.2]) {
    s.strich(Offset(x * 0.5, -10), Offset(x, x == 0 ? -7 : 0.4), const Color(0x99E9E2D0), 0.1);
  }
  s.strang(Path()..moveTo(-3.4, -10)..lineTo(3.4, -10), _holz, 0.7);
  final rock = koenigin
      ? (Path()..moveTo(-1.5, -2.2)..lineTo(1.5, -2.2)..cubicTo(2.2, 1.5, 4.6, 4.6, 5, 8)..quadraticBezierTo(0, 9.4, -5, 8)..cubicTo(-4.6, 4.6, -2.2, 1.5, -1.5, -2.2)..close())
      : (Path()..moveTo(-1.8, -2.2)..lineTo(1.8, -2.2)..lineTo(3, 5)..quadraticBezierTo(0, 6, -3, 5)..close());
  if (!koenigin) {
    for (final x in const [-1.3, 1.3]) {
      s.koerper(eckPfad(Offset(x, 6.6), 1.3, 3.6, 0.5), const Color(0xFFF1E9DA), h: 0.4);
      s.koerper(ovalPfad(Offset(x + x.sign * 0.4, 8.5), 2.4, 1.1), const Color(0xFF3A2620), h: 0.3);
    }
  }
  s.koerper(rock, kleid, h: 0.7, glanz: 0.24, tief: 0.34);
  if (koenigin) {
    s.linie(Path()..moveTo(-4.5, 6.6)..quadraticBezierTo(0, 8, 4.5, 6.6), _gold, 0.5);
    s.linie(Path()..moveTo(0, -1.8)..lineTo(0, 7.4), ton(kleid, 0.4), 0.3);
  } else {
    s.linie(Path()..moveTo(-2.6, 2.4)..quadraticBezierTo(0, 3, 2.6, 2.4), _gold, 0.5);
    s.koerper(Path()..moveTo(-1.8, -2.2)..quadraticBezierTo(0, 0.6, 1.8, -2.2)..close(), const Color(0xFFF3EFE6), h: 0);
  }
  for (final x in const [-1.0, 1.0]) {
    s.strang(Path()..moveTo(x * 1.6, -1.6)..lineTo(x * 3.2, 0.6), kleid, 1, h: 0.3);
    s.koerper(kreisPfad(Offset(x * 3.3, 0.8), 0.6), const Color(0xFFE8B892), h: 0.2);
  }
  s.koerper(ovalPfad(const Offset(0, -4.6), 4, 4.6), const Color(0xFFF0C8A4), h: 0.5, glanz: 0.3);
  if (koenigin) {
    s.koerper(verschneide(PathOperation.difference, ovalPfad(const Offset(0, -5.4), 5.4, 4.6), ovalPfad(const Offset(0, -3.6), 3.7, 4.2)), haar, h: 0.2);
  } else {
    s.koerper(Path()..moveTo(-1.9, -4)..quadraticBezierTo(0, -0.4, 1.9, -4)..quadraticBezierTo(0, -2.6, -1.9, -4)..close(), haar, h: 0.15);
  }
  for (final x in const [-0.8, 0.8]) {
    s.kreis(Offset(x, -4.9), 0.24, const Color(0xFF241A16));
    s.kreis(Offset(x * 1.6, -3.9), 0.4, const Color(0x66D9584C));
  }
  s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, -4.1), radius: 0.7), 0.4, 2.3), const Color(0xFFA33A34), 0.2);
  s.metall(Path()..moveTo(-1.8, -6.4)..lineTo(-2.1, -8.4)..lineTo(-0.9, -7.4)..lineTo(0, -8.8)..lineTo(0.9, -7.4)..lineTo(2.1, -8.4)..lineTo(1.8, -6.4)..close(), _gold, h: 0.2);
}

/// Dinge vom venezianischen Maskenball.
final Map<String, Fundstueck> _maskenball = {
  // Eine Wade aus Schafwolle zum Umbinden, oben und unten ein Band.
  'wollwade': Fundstueck(11, 17, (s) {
    final f = s.wahl(_wolle);
    for (final (y, x) in const <(double, double)>[(-5.6, 3.4), (6, 2.2)]) {
      s.strang(Path()..moveTo(-x, y)..cubicTo(-x - 2.4, y - 0.6, -x - 2.2, y + 1.8, -x - 1, y + 2), const Color(0xFFB8495C), 0.45);
      s.strang(Path()..moveTo(x, y)..cubicTo(x + 2.4, y - 0.6, x + 2.2, y + 1.6, x + 1.2, y + 2.2), const Color(0xFFB8495C), 0.45);
    }
    final p = Path()
      ..moveTo(-2.9, -7.6)
      ..cubicTo(-5.6, -4, -5.8, 0, -3.4, 3.4)
      ..cubicTo(-2.4, 5, -2, 6.4, -1.8, 7.8)
      ..quadraticBezierTo(0, 8.4, 1.8, 7.8)
      ..cubicTo(2, 6, 2.6, 4.6, 3.4, 3)
      ..cubicTo(5.4, -0.6, 5, -4.6, 2.9, -7.6)
      ..quadraticBezierTo(0, -8.4, -2.9, -7.6)
      ..close();
    s.koerper(p, f, h: 1.2, glanz: 0.4, tief: 0.26);
    _kraus(s, p, f, 90);
    s.hauch(const Offset(-1.4, -2.6), 2.2, const Color(0x55FFFFFF));
    for (final (y, x) in const <(double, double)>[(-5.6, 3.9), (6, 1.9)]) {
      s.linie(Path()..moveTo(-x, y)..quadraticBezierTo(0, y + 0.9, x, y), const Color(0xFFB8495C), 0.6);
    }
  }, deckt: true),
  // Maske mit langen Ohren und einem gutmütigen Maul.
  'eselsmaske': Fundstueck(12, 17, (s) {
    final f = s.wahl(const Color(0xFF9A8F88));
    for (final x in const [-1.0, 1.0]) {
      Offset q(double a, double b) => Offset(a * x, b);
      final ohr = Path()
        ..moveTo(q(1.2, -3.4).dx, -3.4)
        ..cubicTo(q(1.4, -6).dx, -6, q(3.6, -8.6).dx, -8.6, q(5, -8.2).dx, -8.2)
        ..cubicTo(q(5.6, -5.6).dx, -5.6, q(4.8, -3.4).dx, -3.4, q(3.2, -2).dx, -2)
        ..close();
      s.koerper(ohr, f, h: 0.6, glanz: 0.24);
      s.linie(Path()..moveTo(q(2.4, -3.6).dx, -3.6)..quadraticBezierTo(q(3.4, -6).dx, -6, q(4.5, -7.3).dx, -7.3), const Color(0xFFE3B3A4), 0.9);
    }
    s.koerper(
      Path()
        ..moveTo(0, -4.6)
        ..cubicTo(4.4, -4.6, 4.8, -1.4, 3.8, 1.4)
        ..cubicTo(3.4, 3, 3.8, 5.2, 3, 6.6)
        ..quadraticBezierTo(0, 9, -3, 6.6)
        ..cubicTo(-3.8, 5.2, -3.4, 3, -3.8, 1.4)
        ..cubicTo(-4.8, -1.4, -4.4, -4.6, 0, -4.6)
        ..close(),
      f,
      h: 0.8,
      glanz: 0.34,
    );
    s.koerper(ovalPfad(const Offset(0, 5.4), 6, 4.6), ton(f, 0.42), h: 0);
    for (final x in const [-1.0, 1.0]) {
      s.c.drawOval(Rect.fromCenter(center: Offset(x * 1.9, -1), width: 1.9, height: 1.5), Paint()..color = const Color(0xFF15131A));
      s.linie(Path()..moveTo(x * 0.9, -2.6)..quadraticBezierTo(x * 2.2, -3.4, x * 3.2, -2.3), ton(f, -0.45), 0.36);
      s.c.drawOval(Rect.fromCenter(center: Offset(x * 1.2, 4.8), width: 0.8, height: 1.2), Paint()..color = ton(f, -0.6));
    }
    s.linie(Path()..addArc(Rect.fromCenter(center: const Offset(0, 5.6), width: 3.4, height: 2.2), 0.3, 2.5), ton(f, -0.5), 0.24);
  }, deckt: true),
  // Dieselbe Maske mit der Mütze vom höchsten Herrn der Stadt.
  'dogenmaske': Fundstueck(12, 19, (s) {
    fundstuecke['eselsmaske']!.male(Stift(s.c, 5, farbe: const Color(0xFFD9C6AE)));
    s.koerper(
      Path()
        ..moveTo(-4, -2.6)
        ..cubicTo(-4.2, -5, -2.8, -6.4, -0.6, -6.8)
        ..cubicTo(1, -7.2, 1.4, -9.4, 2.9, -9.2)
        ..cubicTo(4.4, -8.6, 4.4, -5, 4, -2.6)
        ..quadraticBezierTo(0, -4, -4, -2.6)
        ..close(),
      const Color(0xFFB73A46),
      h: 0.5,
      glanz: 0.3,
    );
    s.metall(Path()..moveTo(-4.3, -2.1)..quadraticBezierTo(0, -3.6, 4.3, -2.1)..lineTo(4.2, -3.5)..quadraticBezierTo(0, -5, -4.2, -3.5)..close(), _gold, h: 0.2);
    for (final x in const [-2.6, 0.0, 2.6]) {
      s.kreis(Offset(x, x == 0 ? -4 : -3.4), 0.4, const Color(0xFF2F7C80));
    }
  }, deckt: true),
  // Weste aus Korkplatten, mit Bändern vorn.
  'korkweste': Fundstueck(16, 17, (s) {
    final f = s.wahl(_korkton);
    final p = Path()
      ..moveTo(-2.4, -7.6)
      ..lineTo(-6, -7)
      ..quadraticBezierTo(-4.8, -4, -7.4, -1.6)
      ..lineTo(-7, 7.6)
      ..quadraticBezierTo(0, 8.6, 7, 7.6)
      ..lineTo(7.4, -1.6)
      ..quadraticBezierTo(4.8, -4, 6, -7)
      ..lineTo(2.4, -7.6)
      ..quadraticBezierTo(0, -2.6, -2.4, -7.6)
      ..close();
    s.koerper(p, ton(f, -0.4), h: 1);
    s.c.save();
    s.c.clipPath(p);
    for (final x in const [-5.6, -2.0, 2.0, 5.6]) {
      for (final y in const [-5.2, -1.5, 2.2, 5.9]) {
        final platte = eckPfad(Offset(x, y), 3.2, 3.3, 0.5);
        s.koerper(platte, ton(f, s.z.zwischen(-0.08, 0.14)), h: 0.2, glanz: 0.24);
        s.koernung(platte, 26, const Color(0x55FFE9C4), const Color(0x775A3418), r: 0.14);
      }
    }
    s.c.restore();
    for (final y in const [-1.6, 2.2, 5.8]) {
      s.strang(Path()..moveTo(-1.6, y)..quadraticBezierTo(-0.6, y - 1.4, 0, y)..quadraticBezierTo(0.6, y - 1.4, 1.6, y), const Color(0xFFEFE6D2), 0.34, h: 0.15);
      s.strang(Path()..moveTo(0, y)..lineTo(-0.7, y + 1.3), const Color(0xFFEFE6D2), 0.3, h: 0.1);
      s.strang(Path()..moveTo(0, y)..lineTo(0.8, y + 1.2), const Color(0xFFEFE6D2), 0.3, h: 0.1);
    }
  }, deckt: true),
  // Kleine Ente aus Holz mit rotem Schnabel und einer Schnur.
  'holzente': Fundstueck(12, 9, (s) {
    final f = s.wahl(const Color(0xFFE9B94A));
    s.strang(Path()..moveTo(5, 2)..cubicTo(7.4, 0.6, 6, -2, 8, -2.6), const Color(0xFFEFE6D2), 0.24);
    s.koerper(Path()..moveTo(-3.4, -0.8)..cubicTo(-1, 0.4, 2.4, -0.4, 5.4, -1.8)..cubicTo(6, 1.8, 3.6, 4, 0, 4)..cubicTo(-3.6, 4, -5, 1.6, -3.4, -0.8)..close(), f, h: 0.7, glanz: 0.35);
    s.koerper(Path()..moveTo(-0.6, 0.4)..quadraticBezierTo(2, -0.2, 3.6, 0.8)..quadraticBezierTo(2, 2.8, -0.2, 2.2)..close(), ton(f, -0.18), h: 0.15);
    s.koerper(Path()..moveTo(-5.4, -1.9)..lineTo(-7.2, -1.3)..quadraticBezierTo(-6.6, -0.5, -4.8, -0.9)..close(), const Color(0xFFC94A32), h: 0.2);
    s.koerper(kreisPfad(const Offset(-3.6, -2.2), 2.1), f, h: 0.4, glanz: 0.4);
    s.kreis(const Offset(-4.2, -2.6), 0.36, const Color(0xFF1C1614));
    s.kreis(const Offset(-4.3, -2.7), 0.12, const Color(0xFFFFFFFF));
    for (final o in const [Offset(-1, 1.4), Offset(1.6, 2.8)]) {
      s.linie(Path()..moveTo(o.dx - 1.2, o.dy)..quadraticBezierTo(o.dx, o.dy - 0.4, o.dx + 1.6, o.dy), ton(f, -0.3).withValues(alpha: 0.5), 0.12);
    }
  }),
  // Die goldene Sonne: rundes Gesicht mit Strahlen.
  'sonnenmaske': Fundstueck(20, 20, (s) {
    final f = s.wahl(_gold);
    final strahlen = vieleck([for (var i = 0; i < 32; i++) Offset(math.cos(i * math.pi / 16), math.sin(i * math.pi / 16)) * (i.isOdd ? 6.4 : (i % 4 == 0 ? 9.8 : 8.4))]);
    s.metall(strahlen, ton(f, -0.12), h: 1);
    s.metall(kreisPfad(Offset.zero, 6.3), f, h: 0.4);
    for (final x in const [-1.0, 1.0]) {
      s.c.drawOval(Rect.fromCenter(center: Offset(x * 2.3, -1.2), width: 2.6, height: 1.5), Paint()..color = const Color(0xFF1A1512));
      s.linie(Path()..moveTo(x * 1, -2.7)..quadraticBezierTo(x * 2.4, -3.7, x * 3.9, -2.4), ton(f, -0.5), 0.34);
      s.hauch(Offset(x * 3.4, 1.4), 1.4, const Color(0x55D9584C));
    }
    s.linie(Path()..moveTo(0.2, -1.4)..quadraticBezierTo(-1.2, 1, 0.5, 1.3), ton(f, -0.42), 0.3);
    s.linie(Path()..addArc(Rect.fromCenter(center: const Offset(0, 1.8), width: 5, height: 3.4), 0.35, 2.4), ton(f, -0.55), 0.42);
    s.hauch(const Offset(-2.4, -3.6), 2, const Color(0x99FFFFFF));
  }, deckt: true),
  // Eine weiße Maske von innen: rau, mit Watte am Rand und Bändern.
  'maskeninnen': Fundstueck(24, 30, (s) {
    final f = s.wahl(const Color(0xFFE2DACB));
    for (final x in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(x * 10, -2)..cubicTo(x * 14, 0, x * 11.6, 6, x * 13.4, 10), const Color(0xFF8C2440), 0.7);
    }
    final rand = Path()
      ..moveTo(0, -14)
      ..cubicTo(9, -14, 11.6, -7, 10.8, 0)
      ..cubicTo(10, 7, 6.4, 14, 0, 14.4)
      ..cubicTo(-6.4, 14, -10, 7, -10.8, 0)
      ..cubicTo(-11.6, -7, -9, -14, 0, -14)
      ..close();
    s.koerper(rand, ton(f, 0.3), h: 1.1, glanz: 0.5);
    final innen = rand.transform((Matrix4.diagonal3Values(0.9, 0.92, 1)).storage);
    s.c.drawPath(innen, Paint()..shader = const RadialGradient(colors: [Color(0xFFBEB29E), Color(0xFFDDD3C0)], stops: [0.2, 1]).createShader(innen.getBounds()));
    s.c.save();
    s.c.clipPath(innen);
    s.koernung(innen, 380, const Color(0x44FFFFFF), const Color(0x33604A30), r: 0.12);
    s.hauch(const Offset(0, 2), 5, const Color(0x44503A24));
    s.c.restore();
    for (final x in const [-4.4, 4.4]) {
      final auge = ovalPfad(Offset(x, -3), 4.4, 2.8);
      s.c.drawPath(auge, Paint()..color = const Color(0xFF6A5644));
      s.linie(auge, ton(f, -0.4), 0.3);
    }
    // Die Nase wölbt sich hier nach hinten.
    s.linie(Path()..moveTo(-1.3, -2.4)..quadraticBezierTo(-3, 3.6, 0, 4.2)..quadraticBezierTo(3, 3.6, 1.3, -2.4), const Color(0x99806A50), 0.5);
    s.linie(Path()..moveTo(-3, 8.6)..quadraticBezierTo(0, 10, 3, 8.6), const Color(0xAA6A5240), 0.5);
  }),
  // Dieselbe Sonne von innen: matt, mit Stoff am Rand.
  'sonneninnen': Fundstueck(24, 24, (s) {
    final f = s.wahl(_gold);
    for (final x in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(x * 7, 1)..cubicTo(x * 12, 3, x * 9.6, 8, x * 11.6, 11.4), const Color(0xFF8C2440), 0.7);
    }
    final strahlen = vieleck([for (var i = 0; i < 32; i++) Offset(math.cos(i * math.pi / 16), math.sin(i * math.pi / 16)) * (i.isOdd ? 7.6 : (i % 4 == 0 ? 11.4 : 9.8))]);
    s.koerper(strahlen, ton(f, -0.36), h: 1, glanz: 0.16, tief: 0.3);
    s.koerper(kreisPfad(Offset.zero, 7.4), ton(f, 0.3), h: 0.4, glanz: 0.4);
    final innen = kreisPfad(Offset.zero, 6.6);
    s.c.drawPath(innen, Paint()..shader = const RadialGradient(colors: [Color(0xFF9C8460), Color(0xFFCDB68A)], stops: [0.2, 1]).createShader(innen.getBounds()));
    s.koernung(innen, 200, const Color(0x44FFFFFF), const Color(0x44604A30), r: 0.12);
    for (final x in const [-2.6, 2.6]) {
      final auge = ovalPfad(Offset(x, -1.4), 2.9, 1.8);
      s.c.drawPath(auge, Paint()..color = const Color(0xFF59422A));
      s.linie(auge, const Color(0xFF7A6038), 0.24);
    }
    s.linie(Path()..moveTo(-0.9, -1.2)..quadraticBezierTo(-1.9, 2, 0, 2.4)..quadraticBezierTo(1.9, 2, 0.9, -1.2), const Color(0x99604A2A), 0.36);
    s.linie(Path()..addArc(Rect.fromCenter(center: const Offset(0, 2.8), width: 5, height: 3), 0.4, 2.3), const Color(0xAA604A2A), 0.36);
  }),
  // Die weiße Maske von vorn, gleicher Umriss wie von innen: Gold an den Augen, rote Lippen.
  'weissmaske': Fundstueck(24, 30, (s) {
    final f = s.wahl(const Color(0xFFF7F3EC));
    final form = Path()
      ..moveTo(0, -14)
      ..cubicTo(9, -14, 11.6, -7, 10.8, 0)
      ..cubicTo(10, 7, 6.4, 14, 0, 14.4)
      ..cubicTo(-6.4, 14, -10, 7, -10.8, 0)
      ..cubicTo(-11.6, -7, -9, -14, 0, -14)
      ..close();
    s.koerper(form, f, h: 1.4, glanz: 0.6, tief: 0.22);
    s.hauch(const Offset(-3.4, -8.4), 3.4, const Color(0xCCFFFFFF));
    for (final x in const [-1.0, 1.0]) {
      s.hauch(Offset(x * 6, 3.4), 2.8, const Color(0x44D9584C));
      final auge = Path()..moveTo(x * 2, -2.6)..quadraticBezierTo(x * 4, -5.2, x * 7.2, -3.4)..quadraticBezierTo(x * 5, -1.2, x * 2, -2.6)..close();
      s.c.drawPath(auge, Paint()..color = const Color(0xFF17131A));
      s.linie(auge, _gold, 0.4);
      s.linie(Path()..moveTo(x * 7.2, -3.4)..quadraticBezierTo(x * 9, -4.6, x * 8.6, -6.4)..quadraticBezierTo(x * 7.6, -7.2, x * 7.4, -6), _gold, 0.32);
      s.linie(Path()..moveTo(x * 1.6, -5.8)..quadraticBezierTo(x * 4, -7.6, x * 7, -6.4), ton(f, -0.5), 0.4);
    }
    s.linie(Path()..moveTo(0.4, -3)..quadraticBezierTo(-1.8, 3.4, 0.2, 4.2)..quadraticBezierTo(1.4, 4.4, 1.7, 3.6), ton(f, -0.26), 0.34);
    s.koerper(Path()..moveTo(-2.6, 7.6)..quadraticBezierTo(-1, 6.4, 0, 7)..quadraticBezierTo(1, 6.4, 2.6, 7.6)..quadraticBezierTo(0, 9.8, -2.6, 7.6)..close(), const Color(0xFFB02A38), h: 0.15, glanz: 0.4);
    s.linie(Path()..moveTo(-2.4, 7.6)..quadraticBezierTo(0, 8.1, 2.4, 7.6), const Color(0xFF6A1420), 0.18);
    for (final o in const [Offset(0, -11.4), Offset(-1.6, -10.4), Offset(1.6, -10.4), Offset(0, -9.4)]) {
      s.metall(vieleck([o + const Offset(0, -0.9), o + const Offset(0.6, 0), o + const Offset(0, 0.9), o + const Offset(-0.6, 0)]), _gold, h: 0.1);
    }
  }, deckt: true),
  // Winzige Schrift, direkt auf den Gips geschrieben, mit einem Pfeil nach oben.
  'kinnschrift': Fundstueck(7, 3, (s) {
    final f = s.wahl(const Color(0xFF8A2436));
    _zeile(s, -3, 1.6, 0.2, f, 0.26);
    s.linie(Path()..moveTo(2.6, 1)..lineTo(2.6, -1.1)..moveTo(2, -0.4)..lineTo(2.6, -1.2)..lineTo(3.2, -0.4), f, 0.24);
  }, spur: true, eben: true),
  // Eine Hälfte vom Vorhang des Puppentheaters.
  'puppenvorhang': Fundstueck(30, 35, (s) {
    final f = s.wahl(const Color(0xFFB4283E));
    final p = Path()..moveTo(-14.4, -17)..lineTo(14.4, -17)..lineTo(14.4, 15.6);
    for (var i = 0; i < 6; i++) {
      final x = 14.4 - i * 4.8;
      p.quadraticBezierTo(x - 2.4, 18.4, x - 4.8, 15.6);
    }
    p.close();
    s.koerper(p, f, h: 1, glanz: 0.2, tief: 0.24);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 6; i++) {
      final x = -12 + i * 4.8;
      final r = Rect.fromLTRB(x - 2.4, -17, x + 2.4, 18);
      s.c.drawRect(r, Paint()..shader = LinearGradient(colors: [ton(f, -0.5).withValues(alpha: 0.75), ton(f, 0.24).withValues(alpha: 0.55), ton(f, -0.5).withValues(alpha: 0.75)], stops: const [0, 0.42, 1]).createShader(r));
    }
    s.c.restore();
    s.linie(Path()..moveTo(-14.2, 13.6)..lineTo(14.2, 13.6), _gold, 0.7);
    for (var x = -13.4; x < 14; x += 1.5) {
      s.strich(Offset(x, 13.8), Offset(x, 15.8), ton(_gold, -0.08), 0.4);
    }
    s.linie(Path()..moveTo(-14.2, -16.4)..lineTo(14.2, -16.4), _gold, 0.8);
  }, deckt: true),
  // Messinghaken an einem Brett.
  'mantelhaken': Fundstueck(11, 12, (s) {
    s.koerper(eckPfad(const Offset(0, -2), 10, 6, 0.8), _dunkelholz, h: 0.7);
    s.metall(ovalPfad(const Offset(0, -2), 3, 4.4), _messing, h: 0.3);
    s.strang(Path()..moveTo(0, -1.4)..cubicTo(0, 3, 0.4, 5, 2, 5)..cubicTo(3.6, 5, 3.6, 3.2, 3.4, 2.2), _messing, 1.1, h: 0.9);
    s.metall(kreisPfad(const Offset(3.4, 1.8), 0.9), ton(_messing, 0.1), h: 0.3);
  }),
  // Frisches Blattgold, das an etwas kleben blieb.
  'goldspur': Fundstueck(6, 6, (s) {
    final f = s.wahl(const Color(0xFFF0C23C));
    for (var i = 0; i < 13; i++) {
      final w = s.z.zwischen(0, 6.28), r = s.z.zwischen(0, 2.3);
      final m = Offset(math.cos(w) * r, math.sin(w) * r);
      final p = s.klecks(m, s.z.zwischen(0.4, 1.3), s.z.zwischen(0.3, 1), ecken: 7, unruhe: 0.4, eckig: true);
      s.c.drawPath(p, Paint()..color = ton(f, s.z.zwischen(-0.15, 0.35)));
    }
    for (var i = 0; i < 8; i++) {
      s.kreis(Offset(s.z.zwischen(-1.8, 1.8), s.z.zwischen(-1.8, 1.8)), 0.12, const Color(0xFFFFF6CF));
    }
  }, spur: true, eben: true),
  // Tintenfinger: fünf Tupfer, wo Fingerspitzen saßen.
  'tintentupfer': Fundstueck(9, 6, (s) {
    final f = s.wahl(_violett);
    for (final (x, y, r) in const <(double, double, double)>[(-3.4, 1.2, 0.8), (-1.8, -1, 0.95), (0, -1.6, 1), (1.8, -1.1, 0.95), (3.2, 1, 0.75)]) {
      s.c.drawPath(s.klecks(Offset(x, y), r, r * 1.25, ecken: 12, unruhe: 0.16), Paint()..color = f.withValues(alpha: 0.86));
      s.kreis(Offset(x + 0.3, y + r + 0.7), 0.16, f);
    }
  }, spur: true, eben: true),
  // Gipskopf von vorn, oben mit einem Deckel wie bei einem Ei.
  'gipskopf': Fundstueck(17, 22, (s) {
    final f = s.wahl(_gips);
    s.koerper(Path()..moveTo(-7.8, 10.6)..cubicTo(-7.4, 7.6, -3, 8, -2.8, 5.2)..lineTo(2.8, 5.2)..cubicTo(3, 8, 7.4, 7.6, 7.8, 10.6)..close(), ton(f, -0.1), h: 0.8, glanz: 0.2);
    s.koerper(Path()..moveTo(0, -10.6)..cubicTo(5.6, -10.6, 6.6, -5.6, 5.8, -1.2)..cubicTo(5.2, 3, 2.8, 7, 0, 7)..cubicTo(-2.8, 7, -5.2, 3, -5.8, -1.2)..cubicTo(-6.6, -5.6, -5.6, -10.6, 0, -10.6)..close(), f, h: 0.8, glanz: 0.5, tief: 0.24);
    for (final x in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(x * 1.2, -1.5)..quadraticBezierTo(x * 2.6, -0.8, x * 4, -1.6), ton(f, -0.4), 0.3);
      s.linie(Path()..moveTo(x * 1, -3.4)..quadraticBezierTo(x * 2.6, -4.2, x * 4.2, -3), ton(f, -0.24), 0.36);
    }
    s.linie(Path()..moveTo(0.2, -2.6)..quadraticBezierTo(-1.2, 1, 0.5, 1.4), ton(f, -0.3), 0.3);
    s.linie(Path()..moveTo(-1.6, 3.6)..quadraticBezierTo(0, 3.2, 1.6, 3.6), ton(f, -0.45), 0.34);
    s.koernung(ovalPfad(const Offset(0, -2), 10, 15), 120, const Color(0x44FFFFFF), const Color(0x22604A30));
  }, deckt: true),
  // Das kleine rote Buch mit Band.
  'rotbuch': Fundstueck(9, 12, (s) {
    final f = s.wahl(const Color(0xFFB02A38));
    s.strang(Path()..moveTo(1, 5.6)..cubicTo(1.6, 7.4, -0.2, 7.6, 0.6, 9), _gold, 0.5);
    s.koerper(eckPfad(const Offset(0.35, 0.4), 8.2, 11.2, 0.4), _papierton, h: 0.9);
    s.koerper(eckPfad(Offset.zero, 8.2, 11.2, 0.5), f, h: 0.2, glanz: 0.3, tief: 0.3);
    s.linie(eckPfad(const Offset(0.4, 0), 6.2, 9.4, 0.3), _gold, 0.22);
    s.linie(Path()..moveTo(-3.2, -5.6)..lineTo(-3.2, 5.6), ton(f, -0.4), 0.3);
    s.metall(vieleck([for (var i = 0; i < 16; i++) const Offset(0.4, -0.4) + Offset(math.cos(i * math.pi / 8), math.sin(i * math.pi / 8)) * (i.isEven ? 2.2 : 1.3)]), _gold, h: 0.1);
    s.kreis(const Offset(0.4, -0.4), 0.9, ton(_gold, 0.3));
  }),
  // Tanzschuh mit Absatz und Schnalle, von der Seite.
  'tanzschuh': Fundstueck(15, 9, (s) {
    final f = s.wahl(const Color(0xFF2F7C80));
    s.koerper(Path()..moveTo(-6.6, 0.4)..lineTo(-4.2, 1)..lineTo(-4.6, 4)..lineTo(-6.8, 4)..close(), ton(f, -0.4), h: 0.5);
    s.koerper(
      Path()
        ..moveTo(-6.8, -3.4)
        ..cubicTo(-4, -2, -1.6, -1.2, 0.6, -2.6)
        ..cubicTo(3, -1.2, 7, 0.4, 7.2, 2.4)
        ..quadraticBezierTo(7, 3.8, 4.6, 3.8)
        ..cubicTo(1, 3.8, -2, 1.6, -6.4, 1.6)
        ..quadraticBezierTo(-7.2, -1, -6.8, -3.4)
        ..close(),
      f,
      h: 0.8,
      glanz: 0.35,
    );
    s.koerper(Path()..moveTo(-6.4, -3)..cubicTo(-4, -1.4, -1.6, -0.6, 0.4, -2.2)..cubicTo(-1.2, -0.2, -4.6, 0, -6.4, -3)..close(), ton(f, -0.55), h: 0);
    s.koerper(Path()..moveTo(-0.8, -3.6)..lineTo(1.6, -4)..lineTo(2.6, -0.8)..quadraticBezierTo(1, -0.6, -0.2, -1.4)..close(), ton(f, 0.12), h: 0.3);
    s.linie(eckPfad(const Offset(1.4, -1.4), 2, 1.7, 0.3), ton(_gold, 0.2), 0.4);
    s.hauch(const Offset(4.4, 0.8), 1.2, const Color(0x66FFFFFF));
  }, deckt: true),
  // Derselbe Schuh für einen Riesen, von oben: Man schaut hinein.
  'riesenschuh': Fundstueck(20, 32, (s) {
    final f = s.wahl(const Color(0xFF6B3A24));
    s.koerper(
      Path()
        ..moveTo(-5, 14)
        ..cubicTo(-7.6, 8, -6.4, 4, -8, -2)
        ..cubicTo(-9.8, -9, -5.6, -15.4, 0.6, -15.4)
        ..cubicTo(7, -15.4, 9.4, -9, 8, -2)
        ..cubicTo(6.6, 4, 7.4, 8, 5, 14)
        ..quadraticBezierTo(0, 16.6, -5, 14)
        ..close(),
      f,
      h: 1.4,
      glanz: 0.3,
      tief: 0.34,
      kante: 0.3,
    );
    final loch = Path()..moveTo(-3.6, 12.6)..cubicTo(-5.4, 7, -4.6, 3, -4.8, 0)..quadraticBezierTo(0, -3.4, 4.8, 0)..cubicTo(4.6, 3, 5.4, 7, 3.6, 12.6)..quadraticBezierTo(0, 14.2, -3.6, 12.6)..close();
    s.c.drawPath(loch, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF120A07), ton(f, -0.45)]).createShader(loch.getBounds()));
    s.linie(loch, ton(f, 0.3), 0.3);
    s.koerper(Path()..moveTo(-5.4, -5)..quadraticBezierTo(0, -7, 5.4, -5)..lineTo(5, -1)..quadraticBezierTo(0, -3.6, -5, -1)..close(), ton(f, 0.1), h: 0.4);
    s.linie(eckPfad(const Offset(0, -4.4), 6.4, 3.6, 0.6), ton(_gold, 0.2), 0.8);
    s.strich(const Offset(-2.6, -4.4), const Offset(2.6, -4.4), ton(_gold, -0.1), 0.5);
    s.hauch(const Offset(-3, -10.6), 2.6, const Color(0x55FFFFFF));
  }),
  'puppenkoenigin': Fundstueck(11, 20, (s) => _marionette(s, kleid: s.wahl(_violett), haar: const Color(0xFFD9A24A), koenigin: true), deckt: true),
  'puppenkoenig': Fundstueck(9, 20, (s) => _marionette(s, kleid: s.wahl(const Color(0xFF8C2440)), haar: const Color(0xFFB9B2A6), koenigin: false)),
  // Der geflügelte Löwe aus Silber, schwer und beleidigt.
  'silberloewe': Fundstueck(24, 18, (s) {
    final f = s.wahl(_silber);
    s.metall(eckPfad(const Offset(0, 7.4), 19, 2.6, 0.5), ton(f, -0.2), h: 0.9);
    for (final (x, d) in const <(double, double)>[(5.6, -0.24), (-3.4, -0.24), (7.2, 0.0), (-5.4, 0.0)]) {
      s.metall(Path()..moveTo(x - 1.2, 0.6)..lineTo(x + 1.3, 0.6)..lineTo(x + 0.9, 6)..lineTo(x - 2, 6)..lineTo(x - 1.8, 5.2)..lineTo(x - 0.9, 4.8)..close(), ton(f, d), h: 0.4);
    }
    s.linie(Path()..moveTo(8.4, -0.4)..cubicTo(12, -0.6, 11.4, -4, 10, -5), ton(f, -0.1), 1);
    s.metall(kreisPfad(const Offset(9.8, -5.6), 1.2), ton(f, -0.2), h: 0.3);
    s.metall(Path()..moveTo(-6.6, -2.6)..cubicTo(-2, -4, 5, -3.4, 8.6, -2)..cubicTo(9.6, 1, 7, 2.4, 1, 2.2)..cubicTo(-4, 2.4, -7.6, 1.6, -6.6, -2.6)..close(), f, h: 0.5);
    for (var i = 3; i >= 0; i--) {
      s.metall(
        Path()
          ..moveTo(-3.6 + i * 0.9, -1.4)
          ..quadraticBezierTo(-2.6 + i * 1.8, -8.2 + i * 1.2, 2.2 + i * 1.7, -8.8 + i * 1.7)
          ..quadraticBezierTo(3 + i * 1.2, -4.8 + i * 0.9, 0.4 + i * 1, -1)
          ..close(),
        ton(f, i.isEven ? 0.12 : -0.12),
        h: 0.25,
      );
    }
    for (var i = 0; i < 11; i++) {
      final a = i * math.pi * 2 / 11;
      s.metall(kreisPfad(const Offset(-7, -3.4) + Offset(math.cos(a), math.sin(a)) * 3.1, 1.35), ton(f, -0.16), h: 0.2, kante: 0.1);
    }
    s.metall(kreisPfad(const Offset(-7.4, -3.4), 2.7), ton(f, 0.1), h: 0.3);
    s.metall(ovalPfad(const Offset(-8.8, -2.4), 2.8, 2), ton(f, 0.3), h: 0.2);
    s.kreis(const Offset(-10, -2.9), 0.42, const Color(0xFF4A4E54));
    s.linie(Path()..moveTo(-9.6, -1.6)..quadraticBezierTo(-8.6, -2, -7.8, -1.4), const Color(0xFF5A5F66), 0.22);
    // Beleidigter Blick: Die Braue sitzt tief.
    s.kreis(const Offset(-7.6, -4), 0.4, const Color(0xFF2A2C30));
    s.linie(Path()..moveTo(-8.8, -4.3)..lineTo(-6.6, -4.9), const Color(0xFF5A5F66), 0.34);
    s.hauch(const Offset(1, -2.2), 2.2, const Color(0x99FFFFFF));
  }),
  // Langer Eisenriegel in zwei Haltern.
  'eisenriegel': Fundstueck(52, 12, (s) {
    final f = s.wahl(const Color(0xFF4C555C));
    s.metall(eckPfad(Offset.zero, 50, 5, 1), f, h: 1.1, kante: 0.2);
    s.koernung(eckPfad(Offset.zero, 49, 4.4, 1), 320, const Color(0x22FFFFFF), const Color(0x55603A20), r: 0.16);
    for (final x in const [-17.0, 17.0]) {
      s.metall(eckPfad(Offset(x, 0), 5.4, 11, 0.8), ton(f, -0.14), h: 0.9, kante: 0.2);
      for (final y in const [-4.2, 4.2]) {
        s.metall(kreisPfad(Offset(x, y), 0.8), ton(f, 0.2), h: 0.2);
      }
    }
    s.metall(kreisPfad(const Offset(3, 0), 1.9), ton(f, 0.16), h: 0.9);
  }),
  // Grüner Schlick aus dem Kanal, glatt und unberührt.
  'schlick': Fundstueck(16, 6, (s) {
    final f = s.wahl(const Color(0xFF5E7A3A));
    final p = s.klecks(Offset.zero, 7.8, 2.5, ecken: 22, unruhe: 0.24);
    s.koerper(p, f, h: 0.12, glanz: 0.3, tief: 0.3, kante: 0.1);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 30; i++) {
      final o = Offset(s.z.zwischen(-7.4, 7.4), s.z.zwischen(-2.2, 2.2));
      s.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + 0.8, o.dy + s.z.zwischen(-0.5, 0.5), o.dx + 1.9, o.dy + 0.2), i.isEven ? ton(f, 0.3) : ton(f, -0.3), 0.14);
    }
    s.c.restore();
    s.hauch(const Offset(-3, -0.8), 1.4, const Color(0x66FFFFFF));
    s.hauch(const Offset(3.4, -0.4), 1, const Color(0x55FFFFFF));
  }, spur: true, eben: true),
  // Ein dickes Büschel Wolle, aus etwas herausgerissen.
  'wollbueschel': Fundstueck(9, 8, (s) {
    final f = s.wahl(_wolle);
    for (final (x, y, r) in const <(double, double, double)>[(-2.2, 0.6, 2.0), (0.4, -1.2, 2.3), (2.2, 0.8, 1.9), (0, 1.6, 2.0)]) {
      s.koerper(kreisPfad(Offset(x, y), r), f, h: 0.5, glanz: 0.35, tief: 0.2, kante: 0);
    }
    _kraus(s, s.klecks(Offset.zero, 4.2, 3.4), f, 60);
    for (var i = 0; i < 12; i++) {
      final a = i * 0.52 + 0.2, r = s.z.zwischen(3.2, 4.4);
      final m = Offset(math.cos(a) * r, math.sin(a) * r * 0.86);
      s.linie(Path()..moveTo(m.dx * 0.7, m.dy * 0.7)..quadraticBezierTo(m.dx + 0.5, m.dy - 0.5, m.dx, m.dy), ton(f, -0.1), 0.18);
    }
  }),
  // Abgebrochene Ecke Kork.
  'korkstueck': Fundstueck(6, 5, (s) {
    final f = s.wahl(_korkton);
    final p = Path()..moveTo(-2.7, -1.8)..lineTo(1.6, -2.1)..lineTo(2.7, -0.2)..lineTo(1.4, 0.6)..lineTo(1.9, 1.7)..lineTo(-0.4, 1.4)..lineTo(-1.6, 2.2)..lineTo(-2.8, 1.2)..close();
    s.koerper(p, f, h: 0.7, glanz: 0.3);
    s.koernung(p, 46, const Color(0x66FFE9C4), const Color(0x885A3418), r: 0.16);
    s.linie(Path()..moveTo(1.6, -2.1)..lineTo(2.7, -0.2)..lineTo(1.4, 0.6)..lineTo(1.9, 1.7)..lineTo(-0.4, 1.4), ton(f, 0.5), 0.2);
  }),
  // Breiter Gürtel aus Goldstoff mit Sonnenschnalle.
  'goldguertel': Fundstueck(44, 9, (s) {
    final f = s.wahl(const Color(0xFFD2A23A));
    s.koerper(eckPfad(Offset.zero, 43, 6.4, 0.8), f, h: 1, glanz: 0.35, tief: 0.3, kante: 0.2);
    for (final y in const [-2.4, 2.4]) {
      s.linie(Path()..moveTo(-21, y)..lineTo(21, y), ton(f, -0.35), 0.24);
    }
    for (var x = -19.0; x < 20; x += 3.2) {
      if (x.abs() < 5) continue;
      s.koerper(vieleck([Offset(x - 1, 0), Offset(x, -1.5), Offset(x + 1, 0), Offset(x, 1.5)]), const Color(0xFF8C2440), h: 0.15, glanz: 0.4);
    }
    s.metall(vieleck([for (var i = 0; i < 24; i++) Offset(math.cos(i * math.pi / 12), math.sin(i * math.pi / 12)) * (i.isEven ? 4.6 : 3.4)]), ton(_gold, 0.1), h: 0.6);
    s.metall(kreisPfad(Offset.zero, 2.7), ton(_gold, 0.25), h: 0.2);
    for (final x in const [-0.9, 0.9]) {
      s.kreis(Offset(x, -0.4), 0.26, const Color(0xFF4A3510));
    }
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, 0.3), radius: 1.1), 0.4, 2.3), const Color(0xFF4A3510), 0.24);
  }),
  // Ein Theaterstück in violetter Tinte, geheftet, mit Klecksen.
  'komoedie': Fundstueck(17, 22, (s) {
    for (final (w, d) in const [(0.05, -0.1), (-0.03, -0.04), (0.0, 0.0)]) {
      s.c.save();
      s.c.rotate(w);
      s.papier(eckPfad(Offset.zero, 16, 21, 0.3), ton(const Color(0xFFF1E8D2), d), h: 0.4, fasern: 30);
      s.c.restore();
    }
    final f = s.wahl(_violett);
    // Zwei Masken oben, eine lacht, eine weint
    for (final (x, froh) in const [(-2.4, true), (2.4, false)]) {
      s.linie(Path()..moveTo(x - 1.7, -9)..quadraticBezierTo(x, -9.6, x + 1.7, -9)..quadraticBezierTo(x + 1.6, -5.8, x, -5.6)..quadraticBezierTo(x - 1.6, -5.8, x - 1.7, -9)..close(), f, 0.22);
      for (final d in const [-0.7, 0.7]) {
        s.kreis(Offset(x + d, -8), 0.24, f);
      }
      s.linie(froh ? (Path()..addArc(Rect.fromCircle(center: Offset(x, -7.2), radius: 0.8), 0.4, 2.3)) : (Path()..addArc(Rect.fromCircle(center: Offset(x, -6), radius: 0.8), 3.6, 2.3)), f, 0.22);
    }
    _zeile(s, -5.4, 5.4, -3.4, f, 0.34);
    _zeile(s, -3.4, 3.4, -1.9, f, 0.26);
    for (var i = 0; i < 6; i++) {
      final y = 0.4 + i * 1.5;
      _zeile(s, i.isEven ? -6.4 : -4.6, s.z.zwischen(3, 6.4), y, f.withValues(alpha: 0.8), 0.14);
    }
    s.linie(Path()..moveTo(-4, 3.3)..lineTo(4.4, 3.5), f, 0.3);
    s.c.drawPath(s.klecks(const Offset(5.4, 7.6), 1.3, 1.1), Paint()..color = f);
    s.kreis(const Offset(3.6, 9), 0.3, f);
    s.linie(Path()..moveTo(-7, -9)..lineTo(-7, 9), const Color(0xFF8C2440), 0.24);
  }, deckt: true),
  // Krapfen mit Zucker.
  'krapfen': Fundstueck(9, 9, (s) {
    final f = s.wahl(const Color(0xFFC07F3A));
    s.koerper(s.klecks(Offset.zero, 4.3, 4.2, ecken: 18, unruhe: 0.05), f, h: 0.9, glanz: 0.36, tief: 0.32);
    s.linie(ovalPfad(Offset.zero, 7.4, 7.2), ton(f, 0.45), 0.6);
    s.koerper(s.klecks(const Offset(-0.2, -0.2), 2.9, 2.8, ecken: 16, unruhe: 0.16), const Color(0xFFFBF6EC), h: 0.1, glanz: 0.5, kante: 0);
    s.koernung(ovalPfad(Offset.zero, 7.6, 7.4), 90, const Color(0xCCFFFFFF), const Color(0x22FFFFFF), r: 0.14);
  }),
  // Kekse in Buchstabenform; einer ist angebissen.
  'buchstabenkeks': Fundstueck(17, 11, (s) {
    final f = s.wahl(const Color(0xFFD9A35C));
    // Drei Formen aus dem Setzkasten: ein A, ein S und ein Punkt, der eigentlich ein O werden sollte.
    void keks(Path p, double breit, double w, Offset o) {
      s.c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w);
      s
        ..linie(p.shift(const Offset(0.35, 0.5)), const Color(0x66100804), breit)
        ..linie(p, ton(f, -0.36), breit)
        ..linie(p.shift(const Offset(-0.1, -0.12)), f, breit * 0.84)
        ..linie(p.shift(const Offset(-0.22, -0.3)), ton(f, 0.34).withValues(alpha: 0.7), breit * 0.3);
      s.c.restore();
    }

    keks(Path()..moveTo(-2, 3)..lineTo(0, -3)..lineTo(2, 3)..moveTo(-1.2, 1)..lineTo(1.2, 1), 1.7, -0.14, const Offset(-5, 0.4));
    keks(Path()..moveTo(1.7, -2.4)..cubicTo(-1, -4.4, -3.2, -1, 0, -0.1)..cubicTo(3.2, 0.9, 1, 4.2, -1.9, 2.4), 1.7, 0.1, const Offset(1.2, -0.3));
    keks(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 2), 0.7, 4.9), 1.7, 0.3, const Offset(6, 1.2));
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(s.z.zwischen(-7.4, 7.6), s.z.zwischen(-3.4, 4.6)), s.z.zwischen(0.1, 0.2), i.isEven ? const Color(0xEEFFFFFF) : ton(f, -0.2));
    }
  }),
  // Ein runder Keks mit dem Gesicht eines Löwen.
  'loewenkeks': Fundstueck(12, 12, (s) {
    final f = s.wahl(const Color(0xFFCE8F43));
    for (var i = 0; i < 14; i++) {
      final w = i * math.pi / 7;
      s.koerper(gedreht(ovalPfad(const Offset(4.1, 0), 3, 2.3), w), ton(f, i.isEven ? -0.2 : -0.1), h: 0.6, glanz: 0.24);
    }
    s.koerper(s.klecks(Offset.zero, 3.9, 3.8, ecken: 18, unruhe: 0.04), ton(f, 0.12), h: 0.3, glanz: 0.34);
    for (final x in const [-1.0, 1.0]) {
      s
        ..koerper(kreisPfad(Offset(x * 2.9, -2.9), 0.9), f, h: 0.2)
        ..kreis(Offset(x * 1.4, -0.8), 0.44, const Color(0xFF3A2013))
        ..kreis(Offset(x * 1.3, -0.95), 0.13, const Color(0xFFFFFFFF))
        ..hauch(Offset(x * 2.2, 1), 1, const Color(0x55D9584C));
      for (var i = 0; i < 3; i++) {
        s.strich(Offset(x * 1.2, 1.2 + i * 0.3), Offset(x * 3.1, 0.8 + i * 0.7), const Color(0xAA5A3418), 0.12);
      }
      s.linie(Path()..moveTo(0, 1.1)..quadraticBezierTo(x * 0.3, 2.2, x * 1.4, 2), const Color(0xFF5A3418), 0.26);
    }
    s.koerper(Path()..moveTo(-0.8, 0.1)..lineTo(0.8, 0.1)..lineTo(0, 1.1)..close(), const Color(0xFF5A3418), h: 0);
    s.koernung(kreisPfad(Offset.zero, 4.6), 60, const Color(0xAAFFFFFF), const Color(0x33603A14), r: 0.11);
  }),
  // Baiser: Eischnee mit einer Spitze, ein wenig rosa.
  'baiser': Fundstueck(13, 10, (s) {
    final f = s.wahl(const Color(0xFFFBE9EC));
    for (final (o, g) in const [(Offset(-2.7, 0.7), 1.0), (Offset(3.1, 1.3), 0.82)]) {
      for (var i = 0; i < 4; i++) {
        final r = (3.4 - i * 0.92) * g, p = Path();
        for (var k = 0; k <= 36; k++) {
          final w = k * math.pi / 18, q = o + Offset(0, -i * 0.72 * g) + Offset(math.cos(w), math.sin(w) * 0.82) * r * (1 + 0.09 * math.cos(w * 7 + i));
          k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
        }
        s.koerper(p..close(), ton(f, i * 0.12 - 0.08), h: i == 0 ? 0.8 : 0.22, glanz: 0.6, tief: 0.16, kante: 0.1);
      }
      final t = o + Offset(0, -2.9 * g);
      s.koerper(Path()..moveTo(t.dx - 0.7 * g, t.dy + 0.3)..quadraticBezierTo(t.dx - 0.1, t.dy - 0.5, t.dx + 0.5 * g, t.dy - 1.5 * g)..quadraticBezierTo(t.dx + 0.6 * g, t.dy, t.dx + 0.7 * g, t.dy + 0.4)..close(), ton(f, 0.4), h: 0.1);
    }
  }),
  // Ein Kringel mit Zuckerguss, wie man ihn auf den Inseln backt. Ohne Rosinen.
  'inselkringel': Fundstueck(12, 11, (s) {
    final f = s.wahl(const Color(0xFFD8A65A));
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(s.klecks(Offset.zero, 5.2, 4.7, ecken: 20, unruhe: 0.03), Offset.zero)
      ..addPath(s.klecks(const Offset(0.1, 0.2), 1.9, 1.6, ecken: 12, unruhe: 0.05), Offset.zero);
    s.koerper(ring, f, h: 0.8, glanz: 0.36, tief: 0.34);
    // Der Guss ist an einer Seite heruntergelaufen.
    s.linie(Path()..addArc(Rect.fromCenter(center: const Offset(-0.1, -0.2), width: 7.2, height: 6.2), 0.4, 5.4), const Color(0xF2FFFDF6), 1.9);
    s.linie(Path()..moveTo(3.2, 1.4)..quadraticBezierTo(4.4, 2.2, 4.2, 3.3), const Color(0xF2FFFDF6), 1);
    s.linie(Path()..addArc(Rect.fromCenter(center: const Offset(-0.3, -0.5), width: 7, height: 6), 3.2, 1.7), const Color(0xFFFFFFFF), 0.5);
    const bunt = [Color(0xFFE07A5A), Color(0xFF6FA8C9), Color(0xFFE9C04E), Color(0xFF8DBB6A)];
    for (var i = 0; i < 13; i++) {
      final w = 0.5 + i * 0.42, o = Offset(math.cos(w) * 3.6, math.sin(w) * 3.1), d = s.z.zwischen(0, 3);
      s.strich(o, o + Offset(math.cos(d), math.sin(d)) * 0.6, bunt[i % 4], 0.3);
    }
  }),
  // Eine gedrehte Stange aus Blätterteig mit Käse.
  'kaesestange': Fundstueck(17, 7, (s) {
    final f = s.wahl(const Color(0xFFDDAE57));
    for (final (y, w) in const [(1.3, 0.05), (-1.2, -0.09)]) {
      s.c
        ..save()
        ..translate(0, y)
        ..rotate(w);
      s.schatten(eckPfad(Offset.zero, 15.6, 2.4, 1.1), h: 0.6);
      for (var i = 0; i < 11; i++) {
        final x = -7 + i * 1.4;
        s.koerper(Path()..moveTo(x - 0.5, 1.2)..quadraticBezierTo(x - 0.9, -0.2, x + 0.5, -1.25)..quadraticBezierTo(x + 1.7, -1.1, x + 1.3, 0.2)..quadraticBezierTo(x + 0.8, 1.3, x - 0.5, 1.2)..close(), ton(f, i.isEven ? 0.06 : -0.1), h: 0, glanz: 0.4, tief: 0.34, kante: 0.12);
      }
      for (var i = 0; i < 16; i++) {
        s.kreis(Offset(s.z.zwischen(-7, 7.4), s.z.zwischen(-0.9, 0.9)), s.z.zwischen(0.09, 0.2), i % 3 == 0 ? const Color(0xFF7A4A1C) : const Color(0xFFFFF1C0));
      }
      s.c.restore();
    }
  }),
  // Medaillon mit dem Bild eines alten Herzogs; jemand hat ihm einen Bart gemalt.
  'herzogbild': Fundstueck(12, 17, (s) {
    s.linie(Path()..moveTo(-1.4, -6)..cubicTo(-4, -9, -5.6, -7, -6, -9), _gold, 0.4);
    s.linie(Path()..moveTo(1.4, -6)..cubicTo(4, -9, 5.4, -6.6, 6, -9), _gold, 0.4);
    s.metall(kreisPfad(const Offset(0, -6.4), 1.2), _gold, h: 0.3);
    s.metall(ovalPfad(const Offset(0, 1), 10.6, 13), _gold, h: 0.9);
    final bild = ovalPfad(const Offset(0, 1), 8.6, 11);
    s.koerper(bild, const Color(0xFF3C5A6A), h: 0, glanz: 0.2);
    s.c.save();
    s.c.clipPath(bild);
    s.koerper(Path()..moveTo(-5, 8)..quadraticBezierTo(-3.6, 3.6, 0, 3.6)..quadraticBezierTo(3.6, 3.6, 5, 8)..close(), const Color(0xFF7A2A3C), h: 0.1);
    s.koerper(ovalPfad(const Offset(0, -0.8), 5.6, 4.8), const Color(0xFFE9E5DC), h: 0.1);
    s.koerper(ovalPfad(const Offset(0, 0.4), 3.6, 4.8), const Color(0xFFE6BE9E), h: 0.1);
    for (final x in const [-0.8, 0.8]) {
      s.kreis(Offset(x, -0.2), 0.2, const Color(0xFF2A1E18));
      s.linie(Path()..moveTo(x - 0.5, -0.9)..lineTo(x + 0.5, -0.8), const Color(0xFFBDB6A8), 0.2);
    }
    final f = s.wahl(_violett);
    for (var i = -4; i <= 4; i++) {
      s.linie(Path()..moveTo(i * 0.4, 1.9)..quadraticBezierTo(i * 0.5, 3, i * 0.46 + (i.isEven ? 0.2 : -0.2), 4.4 - i.abs() * 0.3), f, 0.26);
    }
    s.linie(Path()..moveTo(0, 1.3)..quadraticBezierTo(-1, 0.9, -2, 1.7)..moveTo(0, 1.3)..quadraticBezierTo(1, 0.9, 2, 1.7), f, 0.3);
    s.c.restore();
    s.hauch(const Offset(-2, -2.6), 1.2, const Color(0x66FFFFFF));
  }),
  // Eine Rechnung, die nicht aufhört.
  'langrechnung': Fundstueck(12, 34, (s) {
    s.papier(Path()..moveTo(-5.4, -16)..lineTo(5.4, -16.3)..lineTo(5.6, 13)..quadraticBezierTo(5.4, 16.6, 2, 16)..quadraticBezierTo(-4, 15.4, -5.6, 16.4)..close(), const Color(0xFFF0E6CD), h: 0.7);
    for (final y in const [-8.0, 0.0, 8.0]) {
      s.strich(Offset(-5.4, y), Offset(5.5, y), const Color(0x33604A30), 0.24);
    }
    final f = s.wahl(const Color(0xFFB4442E));
    _zeile(s, -3.6, 3.6, -14, f, 0.34);
    for (var i = 0; i < 7; i++) {
      final y = -11 + i * 3.4;
      // Je eine kleine goldene Maske, dahinter ein Strich
      s.c.save();
      s.c.translate(-3.6, y);
      s.koerper(_halbmaskenform(1.3), _gold, h: 0.1, glanz: 0.4);
      s.c.restore();
      _zeile(s, -1.6, 1.6, y + 0.3, const Color(0xFF3A3024), 0.18);
      _zeile(s, 2.2, 4.8, y + 0.4, const Color(0xFF34507E), 0.2);
    }
    s.strich(const Offset(-4.4, 12.6), const Offset(4.6, 12.4), const Color(0xFF3A3024), 0.24);
    s.strich(const Offset(-4.4, 13.2), const Offset(4.6, 13), const Color(0xFF3A3024), 0.24);
  }),
  // Zwei lose Blätter eines Menuetts: Notenzeilen mit Köpfen und Hälsen, unten ein abgerissener Rand.
  'menuett': Fundstueck(17, 20, (s) {
    for (final (w, o, f) in const [(-0.12, Offset(-0.7, 0.4), Color(0xFFDCCFB2)), (0.04, Offset.zero, Color(0xFFF3EAD4))]) {
      s.c.save();
      s.c.translate(o.dx, o.dy);
      s.c.rotate(w);
      final p = Path()..moveTo(-7.2, -9.2)..lineTo(7.2, -9.2)..lineTo(7.2, 8);
      for (var i = 1; i <= 9; i++) {
        p.lineTo(7.2 - i * 1.6, 8 + (i.isEven ? 0.7 : 0) + s.z.zwischen(0, 0.7));
      }
      s.papier(p..close(), f, h: 0.4);
      _notenzeilen(s, -5.6, 5.6, const [-6.6, -2.9, 0.8, 4.5]);
      s.c.restore();
    }
  }, deckt: true),
  // Ein selbst genähtes Heft aus Notenblättern: grober roter Faden am Rücken, vorn ein schiefes Schild.
  'naehheft': Fundstueck(13, 17, (s) {
    s.koerper(eckPfad(const Offset(0.5, 0.5), 11.6, 15.6, 0.3), const Color(0xFFCDBE9A), h: 0.7);
    s.papier(eckPfad(Offset.zero, 11.6, 15.6, 0.2), const Color(0xFFF0E5CB), h: 0.2, fasern: 60);
    _notenzeilen(s, -4, 5, const [-5.8, 3.4]);
    s.c.save();
    s.c.translate(0.6, -0.9);
    s.c.rotate(-0.05);
    s.papier(eckPfad(Offset.zero, 7.4, 4.4, 0.2), const Color(0xFFFBF6E8), h: 0.16, fasern: 20);
    _zeile(s, -2.8, 2.6, -0.6, const Color(0xFF4A3E2C), 0.26);
    _zeile(s, -1.6, 2, 1.1, const Color(0xFF4A3E2C), 0.2);
    s.c.restore();
    for (var i = 0; i < 6; i++) {
      final y = -6.4 + i * 2.5;
      s.strich(Offset(-5.8, y), Offset(-4.7, y + 0.5), const Color(0xFFA83A2E), 0.3);
      s.strich(Offset(-4.7, y + 0.5), Offset(-4.8, y + 2.2), const Color(0xAAA83A2E), 0.2);
    }
  }, deckt: true),
  // Ein Bleistift von früher: zwei Holzhälften um eine Mine geleimt, mit Garn umwickelt, mit dem Messer gespitzt.
  'garnstift': Fundstueck(13, 1.4, (s) {
    const holz = Color(0xFFB98A55);
    s.koerper(vieleck(const [Offset(-6.2, -0.5), Offset(4, -0.56), Offset(4, 0.56), Offset(-6.2, 0.5)]), holz, h: 0.4, glanz: 0.2);
    s.strich(const Offset(-6.2, 0.05), const Offset(4, 0.05), ton(holz, -0.4), 0.09);
    for (final (von, bis) in const [(-5.4, -3.6), (0.4, 2.4)]) {
      for (var x = von; x < bis; x += 0.26) {
        s.strich(Offset(x, -0.6), Offset(x + 0.12, 0.6), const Color(0xFF7A2E2A), 0.2);
      }
    }
    s.koerper(vieleck(const [Offset(4, -0.56), Offset(4.7, -0.5), Offset(6, 0), Offset(4.6, 0.5), Offset(4, 0.56)]), const Color(0xFFE2C392), h: 0.2);
    s.strich(const Offset(4.2, -0.2), const Offset(5.3, -0.05), const Color(0x66805A30), 0.1);
    s.c.drawPath(vieleck(const [Offset(5.4, -0.22), Offset(6.4, 0), Offset(5.4, 0.22)]), Paint()..color = const Color(0xFF2A2624));
  }),
  // Eine Orange mit Stiel und einem Blatt.
  'orange': Fundstueck(9, 9.6, (s) {
    final f = s.wahl(const Color(0xFFE98A24));
    final p = s.klecks(const Offset(0, 0.4), 4.1, 4, ecken: 20, unruhe: 0.025);
    s.koerper(p, f, h: 0.9, glanz: 0.5, tief: 0.34);
    s.koernung(p, 170, const Color(0x44FFE2A8), const Color(0x4A8A3E08), r: 0.11);
    s.hauch(const Offset(-1.4, -1.2), 1.3, const Color(0x99FFF3D8));
    s.kreis(const Offset(0.3, -2.9), 0.5, const Color(0xFF6C7A2C));
    s.strang(Path()..moveTo(0.3, -2.9)..quadraticBezierTo(0.5, -3.8, 0.2, -4.4), const Color(0xFF6B5227), 0.42, h: 0.2);
    s.koerper(Path()..moveTo(0.4, -3.7)..quadraticBezierTo(2.4, -5.2, 4.2, -3.5)..quadraticBezierTo(2.2, -2.5, 0.4, -3.7)..close(), const Color(0xFF4E7A34), h: 0.3, glanz: 0.4);
    s.linie(Path()..moveTo(0.6, -3.7)..quadraticBezierTo(2.4, -4.1, 3.9, -3.5), const Color(0xAA9CC06A), 0.14);
  }),
  // Fünf Stufen aus dem Wasser herauf. Die dritte liegt schief, und in der Fuge fehlt der Mörtel.
  'steinstufen': Fundstueck(20, 17, (s) {
    const stein = Color(0xFFB3A793);
    s.koerper(eckPfad(const Offset(0, 6.9), 19.4, 3, 0.3), const Color(0xFF2F5A60), h: 0.2, glanz: 0.5);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-8.6 + i * 3.6, 6.6 + i % 2 * 0.8), Offset(-6.8 + i * 3.6, 6.4 + i % 2 * 0.8), const Color(0x88CFE8E4), 0.18);
    }
    for (var i = 0; i < 5; i++) {
      final b = 18.4 - i * 1.7, o = Offset(0, 5 - i * 2.7);
      s.c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(i == 2 ? -0.075 : 0);
      s
        ..koerper(eckPfad(const Offset(0, 0.75), b, 1.7, 0.16), ton(stein, -0.34 + i * 0.03), h: 0.5)
        ..koerper(eckPfad(const Offset(0, -0.6), b + 0.5, 1.5, 0.3), ton(stein, i * 0.05), h: 0.4, glanz: 0.3)
        ..koernung(eckPfad(const Offset(0, -0.4), b, 2, 0.2), 60, const Color(0x44FFFFFF), const Color(0x44000000));
      if (i < 2) {
        for (var k = 0; k < 7; k++) {
          s.hauch(Offset(s.z.zwischen(-b / 2 + 1, b / 2 - 1), 0.4), 0.7, const Color(0x8A5C7A3A));
        }
      }
      s.c.restore();
    }
    // Der Spalt unter der dritten.
    s.linie(Path()..moveTo(1, 1)..quadraticBezierTo(5, 1, 7.7, 0.55), const Color(0xEE171310), 0.44);
    s.kreis(const Offset(6.4, 1.3), 0.3, ton(stein, 0.2));
    s.kreis(const Offset(7.5, 1.5), 0.2, ton(stein, 0.1));
  }),
  // Ein hoher Spiegel, der einen Spalt offen steht. Dahinter brennt Licht.
  'spiegeltuer': Fundstueck(11, 18, (s) {
    final rahmen = RRect.fromRectAndCorners(const Rect.fromLTWH(-5, -8.6, 10, 17.2), topLeft: const Radius.circular(5), topRight: const Radius.circular(5));
    s.metall(Path()..addRRect(rahmen), _messing, h: 0.6);
    final innen = RRect.fromRectAndCorners(const Rect.fromLTWH(-4.1, -7.7, 8.2, 16), topLeft: const Radius.circular(4.1), topRight: const Radius.circular(4.1));
    s.c
      ..save()
      ..clipRRect(innen)
      ..drawRect(const Rect.fromLTWH(-4.2, -8, 8.4, 17), Paint()..color = const Color(0xFF24150C));
    s
      ..hauch(const Offset(2.6, 2), 4.6, const Color(0xAAFFC25E))
      ..koerper(Path()..moveTo(3.2, -3)..lineTo(3.7, -3)..lineTo(3.7, 1)..lineTo(3.2, 1)..close(), const Color(0xFFF4EAD0), h: 0)
      ..kreis(const Offset(3.45, -3.6), 0.36, const Color(0xFFFFF3C4));
    final glas = vieleck(const [Offset(-4.2, -8), Offset(1.5, -8), Offset(1.5, 8.4), Offset(-4.2, 8.4)]);
    s.c.drawPath(glas, Paint()..color = const Color(0xFF8D98A2));
    for (final (x, b) in const [(-3.2, 0.8), (-1.9, 0.4)]) {
      s.strich(Offset(x, 7), Offset(x + 2.8, -7), const Color(0x55FFFFFF), b);
    }
    for (var i = 0; i < 9; i++) {
      s.hauch(Offset(s.z.zwischen(-3.6, 1), s.z.zwischen(-6, 0)), 0.6, const Color(0x88FFDB94));
    }
    s
      ..strich(const Offset(1.6, -8), const Offset(1.6, 8.4), const Color(0xFFE6C36C), 0.5)
      ..strich(const Offset(1.95, -8), const Offset(1.95, 8.4), const Color(0xAA0A0502), 0.3);
    s.c.restore();
    s.linie(Path()..addRRect(innen), const Color(0x99442A08), 0.2);
    s.metall(kreisPfad(const Offset(0, -8.5), 1), ton(_messing, 0.2), h: 0.2);
  }),
  // Ein Sprachrohr aus Messing, so lang wie ein Arm. Am Mundstück ist es blank geküsst.
  'sprachrohr': Fundstueck(20, 11, (s) {
    s.metall(
      Path()
        ..moveTo(-9, -0.9)
        ..lineTo(-3, -1.2)
        ..cubicTo(2, -1.5, 5.4, -2.8, 7.6, -5)
        ..quadraticBezierTo(9.4, 0, 7.6, 5)
        ..cubicTo(5.4, 2.8, 2, 1.5, -3, 1.2)
        ..lineTo(-9, 0.9)
        ..close(),
      _messing,
      h: 0.8,
    );
    s
      ..metall(ovalPfad(const Offset(7.7, 0), 2.6, 10.2), ton(_messing, 0.16), h: 0)
      ..koerper(ovalPfad(const Offset(7.8, 0), 1.9, 8.9), const Color(0xFF3A230E), h: 0, glanz: 0.02, tief: 0.5)
      ..metall(ovalPfad(const Offset(-9.1, 0), 1.3, 3.4), ton(_messing, 0.3), h: 0.2)
      ..koerper(ovalPfad(const Offset(-9.3, 0), 0.6, 1.7), const Color(0xFF3A230E), h: 0);
    for (final (x, b) in const [(-3.1, 2.7), (-6.4, 2.3)]) {
      s.metall(eckPfad(Offset(x, 0), 0.7, b, 0.2), ton(_messing, 0.2), h: 0.2);
    }
    s
      ..strang(Path()..moveTo(-6.4, 1.2)..quadraticBezierTo(-4.6, 4.6, -1.8, 4)..quadraticBezierTo(0.6, 3.4, 1.4, 1.4), const Color(0xFF8E3A2C), 0.5, h: 0.3)
      ..strich(const Offset(-2, -0.7), const Offset(4.6, -1.7), const Color(0x88FFF6D8), 0.3);
  }),
  // Eine dicke Kerze mit einem Strich für jede Minute, halb heruntergebrannt.
  'stundenkerze': Fundstueck(9, 19, (s) {
    const wachs = Color(0xFFF2E6C8);
    s.metall(ovalPfad(const Offset(0, 7.6), 8.6, 2.8), _messing, h: 0.7);
    final p = Path()
      ..moveTo(-2.3, 7.4)
      ..lineTo(-2.3, -3.4)
      ..quadraticBezierTo(-1.6, -4.4, -0.4, -4)
      ..quadraticBezierTo(1.2, -4.8, 2.3, -3.2)
      ..lineTo(2.3, 7.4)
      ..quadraticBezierTo(0, 8.4, -2.3, 7.4)
      ..close();
    s.koerper(p, wachs, h: 0.7, glanz: 0.4, tief: 0.2);
    for (var i = 0; i < 20; i++) {
      final y = 6.8 - i * 0.5, lang = i % 5 == 0;
      s.linie(Path()..moveTo(-1.9, y)..quadraticBezierTo(-1, y + 0.3, lang ? 1.4 : -0.2, y + (lang ? 0.26 : 0.28)), lang ? const Color(0xFF8A2E22) : const Color(0xCC5A4630), lang ? 0.22 : 0.13);
    }
    s
      ..strang(Path()..moveTo(2, -3)..quadraticBezierTo(2.7, -1, 2.4, 1.2), ton(wachs, 0.2), 0.8, h: 0.2)
      ..strich(const Offset(0, -3.8), const Offset(0.1, -5.2), const Color(0xFF2A2018), 0.24)
      ..hauch(const Offset(0, -6.6), 3.4, const Color(0x66FFC862));
    s.c.drawPath(Path()..moveTo(0, -9.2)..cubicTo(1.6, -6.8, 1.3, -5, 0.05, -4.8)..cubicTo(-1.2, -5, -1.4, -6.8, 0, -9.2)..close(), Paint()..color = const Color(0xFFFFB63C));
    s.c.drawPath(Path()..moveTo(0, -7.6)..cubicTo(0.8, -6.2, 0.7, -5.2, 0.05, -5)..cubicTo(-0.6, -5.2, -0.7, -6.2, 0, -7.6)..close(), Paint()..color = const Color(0xFFFFF6D2));
  }),
  // Der leere Platz, auf dem etwas mit vier Tatzen stand: vier blanke Flecken im Staub.
  'loewensockel': Fundstueck(19, 11, (s) {
    s
      ..metall(eckPfad(const Offset(0, 3.4), 18.4, 3.2, 0.5), ton(_messing, -0.2), h: 0.8)
      ..metall(ovalPfad(const Offset(0, 0.2), 17.4, 7.4), _messing, h: 0.4)
      ..hauch(const Offset(0, 0), 5.6, const Color(0x77C9BFAF));
    s.koernung(ovalPfad(const Offset(0, 0.1), 16.4, 6.6), 260, const Color(0x99E8E0D2), const Color(0x44000000), r: 0.16);
    for (final (x, y) in const [(-4.6, -1.3), (3.8, -1.5), (-5.2, 1.4), (4.6, 1.3)]) {
      s
        ..koerper(ovalPfad(Offset(x, y), 2.5, 1.3), ton(_messing, 0.34), h: 0, kante: 0.2)
        ..kreis(Offset(x - 0.9, y - 0.8), 0.32, ton(_messing, 0.3))
        ..kreis(Offset(x, y - 1), 0.34, ton(_messing, 0.3))
        ..kreis(Offset(x + 0.9, y - 0.8), 0.32, ton(_messing, 0.3));
    }
  }),
  // Schwarze Umhänge an einer Stange. Ein Bügel ist leer.
  'umhangstange': Fundstueck(22, 15, (s) {
    s.metall(eckPfad(const Offset(0, -6), 21.4, 0.8, 0.4), _messing, h: 0.7);
    for (final x in const [-10.4, 10.4]) {
      s.metall(kreisPfad(Offset(x, -6), 0.8), ton(_messing, 0.1), h: 0.2);
    }
    for (var i = 0; i < 6; i++) {
      final x = -8.4 + i * 3.4;
      s.linie(Path()..moveTo(x, -6.4)..quadraticBezierTo(x + 0.7, -6.8, x + 0.6, -5.8)..lineTo(x, -5.2), const Color(0xFFB9BEC2), 0.26);
      if (i == 3) {
        s.strang(Path()..moveTo(x - 1.5, -3.9)..lineTo(x, -5.1)..lineTo(x + 1.5, -3.9), const Color(0xFF8A5A30), 0.4, h: 0.3);
        continue;
      }
      final f = i.isEven ? const Color(0xFF221D29) : const Color(0xFF2C2734);
      s.koerper(
        Path()
          ..moveTo(x, -5.3)
          ..quadraticBezierTo(x + 1.6, -4.8, x + 1.7, -3.4)
          ..quadraticBezierTo(x + 1.8, 2, x + 2.3, 6.8)
          ..quadraticBezierTo(x, 7.4, x - 2.2, 6.7)
          ..quadraticBezierTo(x - 1.8, 2, x - 1.7, -3.4)
          ..quadraticBezierTo(x - 1.6, -4.8, x, -5.3)
          ..close(),
        f,
        h: 0.7,
        glanz: 0.24,
      );
      for (final k in const [-0.8, 0.1, 0.9]) {
        s.linie(Path()..moveTo(x + k, -3.6)..quadraticBezierTo(x + k * 1.2, 2, x + k * 1.7, 6.6), const Color(0x33FFFFFF), 0.2);
      }
      s.metall(kreisPfad(Offset(x, -4.4), 0.36), _messing, h: 0.1);
    }
  }),
  // Ein Tablett mit zwei Gläsern: eines leer getrunken, eines voll bis zum Rand.
  'saftglaeser': Fundstueck(20, 15, (s) {
    s
      ..metall(ovalPfad(const Offset(0, 3.6), 19.4, 7), const Color(0xFFC9CDD2), h: 0.9)
      ..metall(ovalPfad(const Offset(0, 3.4), 16.6, 5.4), const Color(0xFFDDE1E4), h: 0);
    for (final (x, voll) in const [(-4.4, false), (4.2, true)]) {
      final glas = Path()
        ..moveTo(x - 2.7, -6.2)
        ..lineTo(x - 2.1, 3.6)
        ..quadraticBezierTo(x, 4.8, x + 2.1, 3.6)
        ..lineTo(x + 2.7, -6.2)
        ..close();
      s
        ..hauch(Offset(x + 0.8, 4.4), 2.6, const Color(0x55000000))
        ..koerper(glas, const Color(0x55DCEAF0), h: 0.3, glanz: 0.5, tief: 0.1);
      if (voll) {
        s.koerper(
          Path()
            ..moveTo(x - 2.6, -5.5)
            ..lineTo(x - 2, 3.3)
            ..quadraticBezierTo(x, 4.4, x + 2, 3.3)
            ..lineTo(x + 2.6, -5.5)
            ..close(),
          const Color(0xFFF29A26),
          h: 0,
          glanz: 0.36,
          tief: 0.2,
        );
        s
          ..koerper(ovalPfad(Offset(x, -5.6), 5.2, 1.3), const Color(0xFFFFC257), h: 0, glanz: 0.2)
          ..kreis(Offset(x - 0.8, -5.7), 0.26, const Color(0xCCFFF0C0))
          ..kreis(Offset(x + 0.9, -5.4), 0.2, const Color(0xCCFFF0C0));
      } else {
        // Der letzte Schluck und ein Stückchen Orange auf dem Boden.
        s
          ..koerper(ovalPfad(Offset(x, 3.4), 3.6, 1.1), const Color(0xFFE99322), h: 0, glanz: 0.2)
          ..koerper(ovalPfad(Offset(x + 0.4, 2.9), 1.5, 0.9), const Color(0xFFFFB03A), h: 0.1)
          ..strich(Offset(x - 2.2, -4.2), Offset(x - 2, -1), const Color(0x77F2A63A), 0.5);
      }
      s
        ..linie(ovalPfad(Offset(x, -6.2), 5.4, 1.4), const Color(0xEEFFFFFF), 0.24)
        ..strich(Offset(x - 1.8, -4.6), Offset(x - 1.4, 2), const Color(0xAAFFFFFF), 0.42)
        ..strich(Offset(x + 1.9, -4.4), Offset(x + 1.6, 0), const Color(0x66FFFFFF), 0.22);
    }
  }),
  // Eine rote Livree mit Tressen und Messingknöpfen, die Ärmel hängen leer herab.
  'livree': Fundstueck(17, 21, (s) {
    const rot = Color(0xFF8E2C34);
    for (final v in const [-1.0, 1.0]) {
      final arm = Path()
        ..moveTo(v * 3.6, -8.2)
        ..quadraticBezierTo(v * 6.6, -7.6, v * 7, -4)
        ..lineTo(v * 7.8, 5.2)
        ..lineTo(v * 4.9, 5.6)
        ..lineTo(v * 4.2, -2.4)
        ..close();
      s
        ..koerper(arm, ton(rot, -0.12), h: 0.6, glanz: 0.2)
        ..koerper(vieleck([Offset(v * 7.6, 3), Offset(v * 7.9, 5.6), Offset(v * 4.8, 6), Offset(v * 4.6, 3.4)]), const Color(0xFFE9DDC4), h: 0.2)
        ..strich(Offset(v * 7.55, 3.1), Offset(v * 4.65, 3.5), const Color(0xFFD8B24E), 0.34);
    }
    s.koerper(
      Path()
        ..moveTo(-3.8, -8.4)
        ..quadraticBezierTo(0, -7.2, 3.8, -8.4)
        ..quadraticBezierTo(4.8, -2, 4, 1.6)
        ..lineTo(5.6, 9.4)
        ..quadraticBezierTo(0, 10.4, -5.6, 9.4)
        ..lineTo(-4, 1.6)
        ..quadraticBezierTo(-4.8, -2, -3.8, -8.4)
        ..close(),
      rot,
      h: 0.9,
      glanz: 0.24,
      tief: 0.24,
    );
    s
      ..koerper(vieleck(const [Offset(-1.5, -7.8), Offset(1.5, -7.8), Offset(0.8, 1.4), Offset(-0.8, 1.4)]), const Color(0xFFE9DDC4), h: 0.1)
      ..strich(const Offset(0, 1.6), const Offset(0, 9.8), const Color(0x99300A10), 0.34);
    for (final v in const [-1.0, 1.0]) {
      s.linie(Path()..moveTo(v * 1.7, -7.8)..lineTo(v * 1, 1.6)..quadraticBezierTo(v * 1.8, 6, v * 2.4, 9.6), const Color(0xFFD8B24E), 0.4);
      for (var i = 0; i < 4; i++) {
        s.metall(kreisPfad(Offset(v * (2.2 - i * 0.12), -6 + i * 2.1), 0.42), _messing, h: 0.2);
      }
      s
        ..koerper(vieleck([Offset(v * 1.9, 4), Offset(v * 4.3, 3.6), Offset(v * 4.5, 5), Offset(v * 2.1, 5.4)]), ton(rot, -0.18), h: 0.2)
        ..strich(Offset(v * 1.9, 4), Offset(v * 4.3, 3.6), const Color(0xFFD8B24E), 0.26);
    }
    s.metall(Path()..addOval(Rect.fromCircle(center: const Offset(0, -9.2), radius: 0.9))..addOval(Rect.fromCircle(center: const Offset(0, -9.2), radius: 0.5))..fillType = PathFillType.evenOdd, _messing, h: 0.2);
  }),
  // Dieselbe Kerze, umgefallen und aus. Oben fehlt am Rand ein Stück.
  'stundenstumpf': Fundstueck(19, 9, (s) {
    const wachs = Color(0xFFF0E4C6);
    final p = Path()
      ..moveTo(-8.6, -2.6)
      ..lineTo(5.6, -2.6)
      ..quadraticBezierTo(6.4, -2.4, 6.5, -1.6)
      ..lineTo(5.2, -1)
      ..lineTo(5.5, 0.2)
      ..lineTo(7, 0.5)
      ..quadraticBezierTo(7.2, 2.2, 6.2, 2.7)
      ..lineTo(-8.6, 2.7)
      ..quadraticBezierTo(-9.6, 0, -8.6, -2.6)
      ..close();
    s.koerper(p, wachs, h: 1, glanz: 0.4, tief: 0.26);
    for (var i = 0; i < 24; i++) {
      final x = -7.8 + i * 0.56, rot = i % 6 == 0;
      s.linie(Path()..moveTo(x, -2)..quadraticBezierTo(x - 0.34, -0.8, x - 0.3, rot ? 1.4 : 0), rot ? const Color(0xFFB02A22) : const Color(0xCC4C3A26), rot ? 0.24 : 0.15);
    }
    // Die Bruchstelle ist heller als der Rand, und der Docht ist kurz und schwarz.
    s
      ..koerper(vieleck(const [Offset(6.5, -1.6), Offset(5.2, -1), Offset(5.5, 0.2), Offset(7, 0.5), Offset(6.2, -0.4)]), const Color(0xFFFFF8E4), h: 0, kante: 0.2)
      ..strang(Path()..moveTo(6.2, 1)..quadraticBezierTo(7.6, 0.9, 8.4, 1.6), const Color(0xFF241C16), 0.36, h: 0.2)
      ..koerper(ovalPfad(const Offset(7.6, 3), 2.6, 1), wachs, h: 0.2, glanz: 0.4)
      ..koerper(ovalPfad(const Offset(9, 3.5), 0.9, 0.5), wachs, h: 0.1);
  }),
  // Eine gepuderte Perücke, und im Puder vier kleine Tatzen.
  'tatzenpuder': Fundstueck(18, 15, (s) {
    const puder = Color(0xFFECE8E2);
    for (final v in const [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        s
          ..koerper(eckPfad(Offset(v * 7, -0.6 + i * 2.5), 3.8, 2.2, 1.1), ton(puder, -0.04 - i * 0.03), h: 0.5, glanz: 0.2)
          ..linie(ovalPfad(Offset(v * 7.8, -0.6 + i * 2.5), 1.1, 1.3), const Color(0x778C857C), 0.2);
      }
    }
    s.koerper(
      Path()
        ..moveTo(-6.4, 6)
        ..cubicTo(-8.4, -1, -5.8, -7, 0, -7)
        ..cubicTo(5.8, -7, 8.4, -1, 6.4, 6)
        ..quadraticBezierTo(0, 4, -6.4, 6)
        ..close(),
      puder,
      h: 0.9,
      glanz: 0.16,
      tief: 0.16,
    );
    for (final x in const [-4.6, -3.2, 3.4, 4.8]) {
      s.linie(Path()..moveTo(x, 4.4)..quadraticBezierTo(x * 1.1, -1, x * 0.62, -5), const Color(0x44857D74), 0.2);
    }
    s.koernung(ovalPfad(const Offset(0, -1), 11, 9), 220, const Color(0xBBFFFFFF), const Color(0x33908880), r: 0.15);
    for (final (x, y) in const [(-1.8, -3.4), (1.9, -3.5), (-2.1, 0.5), (2.1, 0.4)]) {
      s.kreis(Offset(x, y + 0.3), 0.92, const Color(0xBB948C84));
      for (final (a, b) in const [(-0.95, -0.7), (-0.32, -1.1), (0.36, -1.1), (0.98, -0.7)]) {
        s.kreis(Offset(x + a, y + b), 0.34, const Color(0xBB948C84));
      }
    }
  }),
  // Das Ende eines gerissenen Taus: ein ordentlicher Knoten, dahinter nur noch Fransen.
  'tauende': Fundstueck(20, 10, (s) {
    const hanf = Color(0xFFB59A66);
    s
      ..koerper(eckPfad(const Offset(-7.4, 0), 4.6, 9.4, 0.5), const Color(0xFFE8E0D0), h: 0.9, glanz: 0.3, tief: 0.3)
      ..koerper(vieleck(const [Offset(-9.7, -3.4), Offset(-5.1, -4.6), Offset(-5.1, -2.2), Offset(-9.7, -1)]), const Color(0xFFB23A3A), h: 0)
      ..koerper(vieleck(const [Offset(-9.7, 2.6), Offset(-5.1, 1.4), Offset(-5.1, 3.8), Offset(-9.7, 4.7)]), const Color(0xFFB23A3A), h: 0);
    void seil(Path p) {
      s.strang(p, hanf, 1.5, h: 0.6);
      for (final m in p.computeMetrics()) {
        for (var d = 0.4; d < m.length; d += 0.9) {
          final t = m.getTangentForOffset(d);
          if (t == null) continue;
          final n = Offset(-t.vector.dy, t.vector.dx);
          s.strich(t.position - n * 0.56 - t.vector * 0.3, t.position + n * 0.56 + t.vector * 0.3, const Color(0x88604A26), 0.18);
        }
      }
    }

    seil(Path()..moveTo(-9.8, -0.7)..quadraticBezierTo(-7, 0.2, -4.6, -0.5));
    seil(Path()..moveTo(-9.8, 0.9)..quadraticBezierTo(-7, 1.8, -4.4, 0.9));
    seil(Path()..moveTo(-4.8, -1.5)..quadraticBezierTo(-2.6, -0.2, -4.6, 1.8));
    seil(Path()..moveTo(-3.9, 0.2)..cubicTo(-1, 0.4, 0.4, 2.4, 3, 1.6)..quadraticBezierTo(4.6, 1.1, 5.8, 0.4));
    for (var i = 0; i < 13; i++) {
      final w = -0.62 + i * 0.1, l = 2.2 + s.z.zwischen(0, 1.8);
      s.linie(
        Path()
          ..moveTo(5.5, 0.5 + (i - 6) * 0.08)
          ..quadraticBezierTo(5.5 + l * 0.6, 0.3 + w * l * 0.4, 5.6 + l, 0.4 + w * l * 1.1),
        ton(hanf, i.isEven ? 0.16 : -0.12),
        0.2,
      );
    }
  }),
  // Halbmonde im Wachs des Parketts: ein Absatz mit Eisen, im Kreis linksherum.
  'halbmonde': Fundstueck(20, 14, (s) {
    s.koerper(eckPfad(Offset.zero, 19.6, 13.6, 0.4), const Color(0xFFB07E48), h: 0.3, glanz: 0.14, tief: 0.16);
    s.c.save();
    s.c.clipPath(eckPfad(Offset.zero, 19.6, 13.6, 0.4));
    for (var i = -6; i < 7; i++) {
      final x = i * 2.8;
      s
        ..strich(Offset(x - 7, 7), Offset(x + 7, -7), const Color(0x553A2008), 0.2)
        ..strich(Offset(x + 7, 7), Offset(x - 7, -7), const Color(0x333A2008), 0.16);
    }
    s.hauch(const Offset(-6.4, 3.6), 9, const Color(0x55FFE2A0));
    for (var i = 0; i < 9; i++) {
      final w = 0.35 - i * 0.5;
      final o = Offset(6.6 * math.cos(w), 4.4 * math.sin(w) + 0.6) * 1.0;
      final seite = i.isEven ? 0.5 : -0.5;
      s.c.save();
      s.c.translate(o.dx * (1 + seite * 0.12), o.dy * (1 + seite * 0.12));
      s.c.rotate(w - math.pi / 2);
      final mond = Path()
        ..moveTo(-0.95, -0.3)
        ..quadraticBezierTo(-0.9, 1.1, 0, 1.1)
        ..quadraticBezierTo(0.9, 1.1, 0.95, -0.3)
        ..quadraticBezierTo(0.6, 0.56, 0, 0.56)
        ..quadraticBezierTo(-0.6, 0.56, -0.95, -0.3)
        ..close();
      s.c.drawPath(mond, Paint()..color = const Color(0xDD4A2A0C));
      s.c.drawPath(mond.shift(const Offset(0, 0.18)), Paint()..color = const Color(0x55FFF0C8));
      s.c.restore();
    }
    s.c.restore();
  }),
  // Eine leere Brusttasche in violetter Seide. Die Beule darin ist viereckig geblieben.
  'brusttasche': Fundstueck(16, 16, (s) {
    const seide = Color(0xFF5B3A86);
    s.koerper(
      Path()
        ..moveTo(-7, -7.6)
        ..quadraticBezierTo(0, -7, 7.2, -7.8)
        ..quadraticBezierTo(6.6, 0, 7.6, 7.4)
        ..quadraticBezierTo(0, 8.2, -7.6, 7.2)
        ..quadraticBezierTo(-6.6, 0, -7, -7.6)
        ..close(),
      seide,
      h: 0.7,
      glanz: 0.34,
      tief: 0.24,
    );
    for (final x in const [-5.4, 5.6]) {
      s.linie(Path()..moveTo(x, -7)..quadraticBezierTo(x * 0.92, 0, x * 1.04, 7), const Color(0x44FFFFFF), 0.24);
    }
    // Die Tasche steht offen, innen ist nur Futter.
    s
      ..koerper(eckPfad(const Offset(0, 1.6), 9.6, 9, 0.8), ton(seide, 0.06), h: 0.5, glanz: 0.3, tief: 0.2)
      ..koerper(ovalPfad(const Offset(0, -2.8), 8.8, 2.4), const Color(0xFF231232), h: 0, tief: 0.4)
      ..koerper(eckPfad(const Offset(0, 1.9), 5.4, 5.8, 0.4), ton(seide, 0.12), h: 0.5, glanz: 0.36, tief: 0.24)
      ..strich(const Offset(-2.5, -0.8), const Offset(-2.5, 4.6), const Color(0x55FFFFFF), 0.2)
      ..strich(const Offset(2.6, -0.8), const Offset(2.6, 4.6), const Color(0x66140A22), 0.3);
    for (var i = 0; i < 12; i++) {
      s.strich(Offset(-4.5 + i * 0.78, 5.7), Offset(-4.1 + i * 0.78, 5.7), const Color(0xFFE2C66A), 0.18);
    }
    s
      ..linie(Path()..moveTo(-4.8, -3.2)..quadraticBezierTo(0, -4.6, 4.8, -3.2), const Color(0xFFE2C66A), 0.34)
      ..metall(kreisPfad(const Offset(5.9, -4), 0.8), _messing, h: 0.3)
      ..metall(kreisPfad(const Offset(5.9, 2.4), 0.8), _messing, h: 0.3);
  }),
  // Ein Regalbrett mit vier alten, hellen Flecken. Hier hat lange etwas gestanden.
  'brettflecken': Fundstueck(20, 10, (s) {
    const holz = Color(0xFF6E4526);
    s
      ..koerper(vieleck(const [Offset(-9.6, -3.6), Offset(9.6, -3.6), Offset(9.6, 2.6), Offset(-9.6, 2.6)]), holz, h: 0.8, glanz: 0.12, tief: 0.2)
      ..koerper(vieleck(const [Offset(-9.6, 2.6), Offset(9.6, 2.6), Offset(9.6, 4.4), Offset(-9.6, 4.4)]), ton(holz, -0.2), h: 0.2);
    for (var i = 0; i < 6; i++) {
      final y = -3 + i * 0.96;
      s.linie(Path()..moveTo(-9.4, y)..cubicTo(-4, y + 0.4, 2, y - 0.4, 9.4, y + 0.1), const Color(0x442A1408), 0.16);
    }
    s.koernung(eckPfad(const Offset(0, -0.5), 18.6, 5.6, 0.2), 300, const Color(0x88D8CCB8), const Color(0x33000000), r: 0.14);
    for (final (x, y) in const [(-3.8, -1.9), (3.4, -2.0), (-4.4, 1.0), (4.0, 0.9)]) {
      s
        ..koerper(ovalPfad(Offset(x, y), 2.4, 1.3), const Color(0xFFD9B686), h: 0, kante: 0.1)
        ..kreis(Offset(x - 0.9, y - 0.75), 0.3, const Color(0xFFD9B686))
        ..kreis(Offset(x, y - 0.95), 0.32, const Color(0xFFD9B686))
        ..kreis(Offset(x + 0.9, y - 0.75), 0.3, const Color(0xFFD9B686));
    }
  }),
  // Zwei winzige goldene Tanzschuhe, an einem hängt ein Zettel.
  'goldschuhe': Fundstueck(18, 13, (s) {
    const gold = Color(0xFFE0B247);
    void schuh(Offset o, double d) {
      s.c.save();
      s.c.translate(o.dx, o.dy);
      s.c.rotate(d);
      s.koerper(Path()..moveTo(-6.4, 0.4)..lineTo(-4.4, 1)..lineTo(-4.7, 3.4)..lineTo(-6.6, 3.4)..close(), ton(gold, -0.34), h: 0.5);
      s.koerper(
        Path()
          ..moveTo(-6.6, -3)
          ..cubicTo(-4, -1.8, -1.6, -1, 0.4, -2.4)
          ..cubicTo(2.4, -1.2, 5.4, 0.2, 5.6, 2)
          ..quadraticBezierTo(5.4, 3.3, 3.4, 3.3)
          ..cubicTo(0.6, 3.3, -2, 1.4, -6.2, 1.4)
          ..quadraticBezierTo(-7, -1, -6.6, -3)
          ..close(),
        gold,
        h: 0.8,
        glanz: 0.5,
      );
      s
        ..koerper(Path()..moveTo(-6.2, -2.7)..cubicTo(-4, -1.2, -1.6, -0.5, 0.2, -2)..cubicTo(-1.2, 0, -4.6, 0.1, -6.2, -2.7)..close(), const Color(0xFF7A2E3A), h: 0)
        ..kreis(const Offset(1, -1.3), 0.9, const Color(0xFFB03246))
        ..kreis(const Offset(1, -1.3), 0.4, const Color(0xFFF6DE9A))
        ..hauch(const Offset(3.4, 0.6), 1.1, const Color(0x88FFFFFF));
      s.c.restore();
    }

    schuh(const Offset(-1.6, -2.4), -0.06);
    schuh(const Offset(1.8, 2.2), 0.1);
    s
      ..linie(Path()..moveTo(-4.6, 0.4)..quadraticBezierTo(-6.4, 3, -5.8, 4), const Color(0xFFB03246), 0.24)
      ..papier(vieleck(const [Offset(-8.6, 3.4), Offset(-3.2, 4), Offset(-3.6, 6.4), Offset(-8.8, 5.8)]), const Color(0xFFF4EAD2), h: 0.3, fasern: 4);
    _zeile(s, -8, -4, 5, const Color(0xCC3A2A1A), 0.14);
  }),
  // Der Fuß eines Kleiderständers: drei hölzerne Zehen, und an einer davon steckt ein Tanzschuh.
  'standfuss': Fundstueck(22, 17, (s) {
    const holz = Color(0xFF8A5A34);
    void zehe(double w, double l) {
      s.c.save();
      s.c.translate(0, -1);
      s.c.rotate(w);
      s.koerper(Path()..moveTo(-1.5, 0)..cubicTo(-1.3, 3, -1.1, l - 3, -1.7, l - 1)..quadraticBezierTo(0, l + 1.3, 1.7, l - 1)..cubicTo(1.1, l - 3, 1.3, 3, 1.5, 0)..close(), holz, h: 0.9, glanz: 0.3, tief: 0.24);
      s.linie(Path()..moveTo(-0.5, 1)..lineTo(-0.5, l - 1.4), ton(holz, 0.18), 0.22);
      s.c.restore();
    }

    zehe(math.pi * 0.98, 7.2);
    zehe(-1.02, 8.6);
    zehe(1.06, 7);
    // Der Schuh auf der linken Zehe.
    s.c.save();
    s.c.translate(6.6, 4.1);
    s.c.rotate(0.42);
    s
      ..koerper(Path()..moveTo(-4, -2.2)..cubicTo(-1, -2.8, 3.8, -2, 5.4, 0.4)..cubicTo(4.6, 2.6, 0, 2.9, -4, 2.2)..quadraticBezierTo(-5, 0, -4, -2.2)..close(), const Color(0xFF2E8790), h: 1, glanz: 0.5)
      ..koerper(Path()..moveTo(-3.7, -1.5)..cubicTo(-1.6, -2, 0.2, -1.6, 0.9, 0)..cubicTo(0.2, 1.6, -1.6, 2, -3.7, 1.5)..close(), const Color(0xFF123A40), h: 0)
      ..koerper(eckPfad(const Offset(1.7, 0), 1.3, 2.2, 0.3), const Color(0xFFE2B657), h: 0.3, glanz: 0.6)
      ..koerper(eckPfad(const Offset(1.7, 0), 0.6, 1.3, 0.2), const Color(0xFF2E8790), h: 0);
    s.c.restore();
    s
      ..koerper(eckPfad(const Offset(0, -1), 6, 6, 3), ton(holz, -0.1), h: 1.6, glanz: 0.4, tief: 0.3)
      ..koerper(eckPfad(const Offset(0, -1), 3.4, 3.4, 1.7), ton(holz, 0.1), h: 1.2, glanz: 0.5)
      ..linie(Path()..addOval(Rect.fromCircle(center: const Offset(0, -1), radius: 2.4)), ton(holz, -0.26), 0.2);
  }),
  // Der Nachbar aus Holz: ein Kleiderständer mit Umhang, Hut und weißer Maske.
  'holznachbar': Fundstueck(15, 28, (s) {
    const holz = Color(0xFF8A5A34), stoff = Color(0xFF2A2734);
    s
      ..koerper(Path()..moveTo(-0.6, 8)..lineTo(-5.4, 13.4)..lineTo(-4.4, 13.9)..lineTo(0, 10.6)..lineTo(4.4, 13.9)..lineTo(5.4, 13.4)..lineTo(0.6, 8)..close(), holz, h: 0.6, glanz: 0.3)
      ..koerper(eckPfad(const Offset(0, 6), 1.3, 9, 0.5), holz, h: 0.6, glanz: 0.3)
      ..koerper(
        Path()
          ..moveTo(-1.4, -6.6)
          ..cubicTo(-4.6, -6, -6, -3.6, -6.2, 0)
          ..cubicTo(-6.4, 4, -6.9, 7, -6.4, 9.4)
          ..cubicTo(-4, 8.6, -3, 9.8, -1.2, 9)
          ..cubicTo(1, 8.4, 3, 10, 6.2, 9.2)
          ..cubicTo(6.9, 6, 6.3, 3, 6.2, 0)
          ..cubicTo(6, -3.6, 4.6, -6, 1.4, -6.6)
          ..close(),
        stoff,
        h: 1,
        glanz: 0.18,
        tief: 0.3,
      );
    for (final x in const [-3.6, -1.6, 1.8, 3.8]) {
      s.linie(Path()..moveTo(x * 0.5, -4.6)..quadraticBezierTo(x, 0, x * 1.1, 8), ton(stoff, 0.16), 0.24);
    }
    s
      ..kreis(const Offset(0, -5.4), 0.6, const Color(0xFFE2B657))
      ..koerper(Path()..moveTo(0, -12.4)..cubicTo(3.4, -12.4, 3, -8.6, 1.8, -7)..quadraticBezierTo(0, -5.6, -1.8, -7)..cubicTo(-3, -8.6, -3.4, -12.4, 0, -12.4)..close(), const Color(0xFFF6F1E8), h: 0.7, glanz: 0.3)
      ..koerper(eckPfad(const Offset(-1.1, -9.4), 1.2, 0.7, 0.35), const Color(0xFF1C1A22), h: 0)
      ..koerper(eckPfad(const Offset(1.1, -9.4), 1.2, 0.7, 0.35), const Color(0xFF1C1A22), h: 0)
      ..linie(Path()..moveTo(-0.6, -7.2)..quadraticBezierTo(0, -6.9, 0.6, -7.2), const Color(0xFFB8455A), 0.3)
      ..koerper(Path()..moveTo(-5.6, -11.4)..quadraticBezierTo(-2.4, -11.4, 0, -14)..quadraticBezierTo(2.4, -11.4, 5.6, -11.4)..quadraticBezierTo(3, -10, 0, -10.6)..quadraticBezierTo(-3, -10, -5.6, -11.4)..close(), const Color(0xFF1F1C28), h: 0.9, glanz: 0.2)
      ..linie(Path()..moveTo(-5.2, -11.3)..quadraticBezierTo(-2.2, -11.2, 0, -13.5)..quadraticBezierTo(2.2, -11.2, 5.2, -11.3), const Color(0xFFD9B25A), 0.26);
  }),
  // Dieselbe Verkleidung, darunter aber ein Kopf aus Gips auf einem Sockel.
  'gipsnachbar': Fundstueck(15, 24, (s) {
    const stoff = Color(0xFF2A2734), gips = Color(0xFFE9E6DE);
    s
      ..koerper(eckPfad(const Offset(0, 9), 9.4, 5.6, 0.6), const Color(0xFFB9B2A4), h: 0.8, glanz: 0.12)
      ..koerper(eckPfad(const Offset(0, 11.4), 11, 1.4, 0.4), const Color(0xFFA69F90), h: 0.6)
      ..koerper(Path()..moveTo(-1.6, -3)..lineTo(-1.8, 0)..quadraticBezierTo(-5.4, 0.8, -6, 4.4)..lineTo(-6, 6.4)..lineTo(6, 6.4)..lineTo(6, 4.4)..quadraticBezierTo(5.4, 0.8, 1.8, 0)..lineTo(1.6, -3)..close(), gips, h: 1, glanz: 0.16)
      ..koerper(Path()..moveTo(0, -11.4)..cubicTo(3.8, -11.4, 3.6, -6.4, 2.4, -4.2)..quadraticBezierTo(0, -1.6, -2.4, -4.2)..cubicTo(-3.6, -6.4, -3.8, -11.4, 0, -11.4)..close(), gips, h: 1, glanz: 0.2)
      ..linie(Path()..moveTo(-1.9, -7.2)..quadraticBezierTo(-1.2, -6.6, -0.5, -7.2), const Color(0xFFA9A498), 0.24)
      ..linie(Path()..moveTo(0.5, -7.2)..quadraticBezierTo(1.2, -6.6, 1.9, -7.2), const Color(0xFFA9A498), 0.24)
      ..linie(Path()..moveTo(-0.7, -4.6)..quadraticBezierTo(0, -4.3, 0.7, -4.6), const Color(0xFFA9A498), 0.24)
      // Der Umhang ist auf einer Seite heruntergerutscht.
      ..koerper(Path()..moveTo(-1.8, -0.8)..cubicTo(-5.6, -0.4, -7, 3, -7, 7.6)..cubicTo(-5.6, 8.6, -4.4, 7.4, -2.8, 8.2)..cubicTo(-2.4, 5, -1.2, 2, 0.8, 0.6)..close(), stoff, h: 0.9, glanz: 0.18)
      ..koerper(Path()..moveTo(6.9, 9.6)..cubicTo(5.4, 7.6, 3, 7.8, 0.6, 9.2)..cubicTo(1.6, 11.4, 4.8, 12, 7.2, 11.4)..close(), stoff, h: 0.8, glanz: 0.18)
      ..linie(Path()..moveTo(-3, 0.6)..quadraticBezierTo(-5.2, 3, -5.2, 7.4), ton(stoff, 0.18), 0.24)
      ..linie(Path()..moveTo(2, 9.6)..quadraticBezierTo(4, 9, 6, 10.4), ton(stoff, 0.18), 0.24);
    // Die Maske baumelt am Hals.
    s
      ..linie(Path()..moveTo(-1.8, -1.6)..quadraticBezierTo(0.6, 0.4, 3.2, 1.4), const Color(0xFF7A2E3A), 0.24)
      ..koerper(eckPfad(const Offset(3.4, 3.4), 3.2, 4.2, 1.6), const Color(0xFFF8F4EC), h: 0.5, glanz: 0.3)
      ..koerper(eckPfad(const Offset(2.7, 2.8), 0.8, 0.5, 0.25), const Color(0xFF1C1A22), h: 0)
      ..koerper(eckPfad(const Offset(4.1, 2.8), 0.8, 0.5, 0.25), const Color(0xFF1C1A22), h: 0)
      ..linie(Path()..moveTo(3, 4.6)..quadraticBezierTo(3.4, 4.8, 3.8, 4.6), const Color(0xFFB8455A), 0.22);
  }),
  // Eine einzelne Pfauenfeder mit ihrem Auge.
  'pfauenfeder': Fundstueck(20, 7, (s) {
    const gruen = Color(0xFF2F8F63);
    for (var i = 0; i < 26; i++) {
      final x = -6 + i * 0.52, l = 0.8 + 1.6 * math.sin(i / 26 * math.pi * 0.9);
      for (final d in const [-1.0, 1.0]) {
        s.linie(Path()..moveTo(x, 0)..quadraticBezierTo(x + 0.9, d * l * 0.5, x + 2, d * l), i.isEven ? gruen : const Color(0xFF58B27A), 0.24);
      }
    }
    s
      ..koerper(Path()..moveTo(3.6, 0)..cubicTo(4.4, -3.2, 8.4, -3.2, 9.6, 0)..cubicTo(8.4, 3.2, 4.4, 3.2, 3.6, 0)..close(), const Color(0xFF6FAE4A), h: 0.4, glanz: 0.3)
      ..koerper(eckPfad(const Offset(6.8, 0), 4, 3.9, 1.9), const Color(0xFFC79A3E), h: 0, glanz: 0.3)
      ..koerper(eckPfad(const Offset(6.9, 0), 3, 2.9, 1.4), const Color(0xFF1F8FA6), h: 0, glanz: 0.4)
      ..koerper(eckPfad(const Offset(7.1, 0), 1.7, 1.7, 0.85), const Color(0xFF1B2C74), h: 0, glanz: 0.4)
      ..linie(Path()..moveTo(-9.6, 0.7)..quadraticBezierTo(-4, 0.2, 4.4, 0), const Color(0xFFEFE6C8), 0.3)
      ..hauch(const Offset(6.4, -0.8), 0.7, const Color(0x99FFFFFF));
  }),
  // Casanova von vorn, mit offenem Rad.
  'pfauenrad': Fundstueck(24, 20, (s) {
    for (final (r, f, n) in const [(9.4, Color(0xFF2B7F5A), 17), (7.2, Color(0xFF3B9C6A), 13), (5.0, Color(0xFF4FB07C), 9)]) {
      for (var i = 0; i < n; i++) {
        final w = -math.pi + i * math.pi / (n - 1), o = Offset(math.cos(w) * r * 1.12, 6 + math.sin(w) * r * 1.42);
        s
          ..linie(Path()..moveTo(0, 6)..lineTo(o.dx, o.dy), ton(f, -0.12), 0.34)
          ..koerper(eckPfad(o, 2.2, 2.2, 1.1), f, h: 0.3, glanz: 0.3)
          ..kreis(o, 0.72, const Color(0xFFD0A244))
          ..kreis(o, 0.48, const Color(0xFF1C3C92));
      }
    }
    const blau = Color(0xFF1F5FC0);
    s
      ..koerper(Path()..moveTo(-1.1, -2.4)..cubicTo(-1.4, 1, -3.8, 3.4, -3.6, 6.4)..cubicTo(-3, 9, 3, 9, 3.6, 6.4)..cubicTo(3.8, 3.4, 1.4, 1, 1.1, -2.4)..close(), blau, h: 0.9, glanz: 0.5)
      ..koerper(eckPfad(const Offset(0, -3.4), 3, 3, 1.5), blau, h: 0.8, glanz: 0.5)
      ..koerper(vieleck(const [Offset(-0.6, -3), Offset(0.6, -3), Offset(0, -1.6)]), const Color(0xFFE8C982), h: 0.3)
      ..kreis(const Offset(-0.8, -3.8), 0.52, const Color(0xFFFFFFFF))
      ..kreis(const Offset(0.8, -3.8), 0.52, const Color(0xFFFFFFFF))
      ..kreis(const Offset(-0.7, -3.7), 0.26, const Color(0xFF14121A))
      ..kreis(const Offset(0.7, -3.7), 0.26, const Color(0xFF14121A));
    for (final x in const [-0.8, 0.0, 0.8]) {
      s
        ..strich(Offset(x * 0.3, -4.8), Offset(x, -6.4), const Color(0xFF17407F), 0.2)
        ..kreis(Offset(x, -6.5), 0.34, const Color(0xFF35A0C4));
    }
    s
      ..strich(const Offset(-1.2, 8.2), const Offset(-1.4, 9.8), const Color(0xFFC79A5A), 0.4)
      ..strich(const Offset(1.2, 8.2), const Offset(1.4, 9.8), const Color(0xFFC79A5A), 0.4);
  }),
  // Der Brunnen im Hof, von der Seite: Stein, ein Bogen aus Eisen, ein Eimer.
  'hofbrunnen': Fundstueck(17, 20, (s) {
    const stein = Color(0xFFB4AA98);
    s
      ..linie(Path()..moveTo(-5.4, 1)..cubicTo(-5.4, -10, 5.4, -10, 5.4, 1), const Color(0xFF3A3A42), 0.7)
      ..kreis(const Offset(0, -7.2), 1, const Color(0xFF4A4A54))
      ..strich(const Offset(0, -6.4), const Offset(0, -2.8), const Color(0xFFB59A66), 0.3)
      ..koerper(vieleck(const [Offset(-1.7, -2.8), Offset(1.7, -2.8), Offset(1.3, 0.6), Offset(-1.3, 0.6)]), const Color(0xFF8A5A34), h: 0.6, glanz: 0.2)
      ..strich(const Offset(-1.6, -1.8), const Offset(1.6, -1.8), const Color(0xFF55555E), 0.3)
      ..koerper(vieleck(const [Offset(-6.6, 1.6), Offset(6.6, 1.6), Offset(5.8, 9.2), Offset(-5.8, 9.2)]), stein, h: 1, glanz: 0.12, tief: 0.22)
      ..koerper(eckPfad(const Offset(0, 1.4), 15, 2.2, 0.8), ton(stein, 0.14), h: 0.8, glanz: 0.16);
    for (final (x, y) in const [(-3.6, 4.6), (0.2, 4.4), (3.8, 4.7), (-1.8, 7.0), (2.0, 7.0)]) {
      s.linie(eckPfad(Offset(x, y), 3.2, 1.9, 0.4), ton(stein, -0.22), 0.18);
    }
  }),
  // Die Truhe mit dem Samtdeckel, einen Spalt offen: Es sehen Ohren heraus.
  'samttruhe': Fundstueck(24, 18, (s) {
    const samt = Color(0xFF7A2440), holz = Color(0xFF6A4428), grau = Color(0xFF9A8F88);
    s.koerper(eckPfad(const Offset(0, -3.4), 21, 5, 1), const Color(0xFF17121A), h: 0);
    void ohr(double x, double w, Color f) {
      s.c.save();
      s.c.translate(x, -1.6);
      s.c.rotate(w);
      s
        ..koerper(Path()..moveTo(-1, 0)..cubicTo(-1.8, -3, -0.8, -5.4, 0, -6)..cubicTo(0.8, -5.4, 1.8, -3, 1, 0)..close(), f, h: 0.5, glanz: 0.1)
        ..koerper(Path()..moveTo(-0.4, -0.4)..cubicTo(-0.9, -2.6, -0.4, -4, 0, -4.6)..cubicTo(0.4, -4, 0.9, -2.6, 0.4, -0.4)..close(), const Color(0xFFE2AFA2), h: 0);
      s.c.restore();
    }

    ohr(-6.6, -0.3, grau);
    ohr(-4.2, 0.2, grau);
    ohr(0.6, -0.12, const Color(0xFFD8C4A6));
    ohr(2.8, 0.28, const Color(0xFFD8C4A6));
    ohr(6.8, 0.1, ton(grau, -0.12));
    s
      ..koerper(eckPfad(const Offset(0, 3.4), 22, 10.4, 0.8), holz, h: 1.4, glanz: 0.2, tief: 0.24)
      ..koerper(Path()..moveTo(-11.4, -5.2)..quadraticBezierTo(-10.8, -8.8, -8, -8.8)..lineTo(8, -8.8)..quadraticBezierTo(10.8, -8.8, 11.4, -5.2)..close(), samt, h: 1.2, glanz: 0.2, tief: 0.3);
    for (final x in const [-7.4, 7.4]) {
      s.koerper(eckPfad(Offset(x, 3.4), 1.6, 10.4, 0.2), const Color(0xFFC79A3E), h: 0.3, glanz: 0.5);
    }
    s
      ..koerper(eckPfad(const Offset(0, 0.4), 3, 3.4, 0.5), const Color(0xFFD9B25A), h: 0.5, glanz: 0.6)
      ..kreis(const Offset(0, 0.2), 0.5, const Color(0xFF2A1A10))
      ..strich(const Offset(0, 0.4), const Offset(0, 1.4), const Color(0xFF2A1A10), 0.34);
    for (final x in const [-6.0, -2.0, 2.0, 6.0]) {
      s.kreis(Offset(x, -7.4), 0.34, const Color(0xFFD9B25A));
    }
  }),
  // Der Schrank im Speisesaal: beide Türen offen, zwischen den Gläsern hat jemand gesucht.
  'speiseschrank': Fundstueck(24, 20, (s) {
    const holz = Color(0xFF7C5030);
    s
      ..koerper(eckPfad(Offset.zero, 13, 18, 0.5), holz, h: 1, glanz: 0.16)
      ..koerper(eckPfad(const Offset(0, 0.3), 11, 15.6, 0.3), const Color(0xFF2A1A12), h: 0);
    for (final y in const [-3.0, 2.4]) {
      s.koerper(eckPfad(Offset(0, y), 11, 0.8, 0.1), ton(holz, 0.1), h: 0.4);
    }
    // Gläser aus Murano, in allen Farben. Einige sind verrückt.
    for (final (x, y, w, f) in const [
      (-4.4, -3.4, 0.0, Color(0xFFC8485A)),
      (-2.6, -3.4, 0.0, Color(0xFF3F8FC2)),
      (0.8, -3.4, 0.12, Color(0xFFD9A63C)),
      (4.2, -3.4, 0.0, Color(0xFF4FA56E)),
      (-3.8, 2.0, -0.1, Color(0xFF8A5AB0)),
      (-0.4, 2.0, 0.0, Color(0xFF3FA6A0)),
      (1.4, 2.0, 0.0, Color(0xFFC8485A)),
      (4.0, 2.0, 0.16, Color(0xFF3F8FC2)),
    ]) {
      s.c.save();
      s.c.translate(x, y);
      s.c.rotate(w);
      s
        ..koerper(Path()..moveTo(-0.9, -3.6)..lineTo(0.9, -3.6)..quadraticBezierTo(0.9, -1.7, 0, -1.6)..quadraticBezierTo(-0.9, -1.7, -0.9, -3.6)..close(), f, h: 0.3, glanz: 0.6)
        ..strich(const Offset(0, -1.6), const Offset(0, -0.3), ton(f, 0.3), 0.3)
        ..koerper(eckPfad(const Offset(0, -0.2), 1.6, 0.44, 0.2), ton(f, 0.2), h: 0.2, glanz: 0.5)
        ..strich(const Offset(-0.5, -3.3), const Offset(-0.4, -2.3), const Color(0xAAFFFFFF), 0.2);
      s.c.restore();
    }
    s
      ..koerper(Path()..moveTo(-4.6, 7.6)..cubicTo(-3.4, 4.4, -1, 6.4, 0.4, 5)..cubicTo(2, 4.4, 4.4, 5.4, 4.8, 7.6)..close(), const Color(0xFFDCD6CA), h: 0.6)
      ..koerper(vieleck(const [Offset(-6.4, -8.8), Offset(-11.4, -7.4), Offset(-11.4, 9.6), Offset(-6.4, 8.8)]), ton(holz, 0.06), h: 0.8, glanz: 0.18)
      ..koerper(vieleck(const [Offset(6.4, -8.8), Offset(11.4, -7.4), Offset(11.4, 9.6), Offset(6.4, 8.8)]), ton(holz, 0.06), h: 0.8, glanz: 0.18)
      ..linie(vieleck(const [Offset(-7.4, -6.8), Offset(-10.5, -5.8), Offset(-10.5, 7.8), Offset(-7.4, 7)]), ton(holz, -0.2), 0.24)
      ..linie(vieleck(const [Offset(7.4, -6.8), Offset(10.5, -5.8), Offset(10.5, 7.8), Offset(7.4, 7)]), ton(holz, -0.2), 0.24)
      ..kreis(const Offset(-7, 1), 0.5, const Color(0xFFD9B25A))
      ..kreis(const Offset(7, 1), 0.5, const Color(0xFFD9B25A));
  }),
  // Der Bug eines leeren Bootes, darauf etwas Rundes, Blaues. Eine Auster, wenn man es weiß.
  'austernboot': Fundstueck(24, 14, (s) {
    const holz = Color(0xFF4A3A34);
    s
      ..koerper(eckPfad(Offset.zero, 23.4, 13.4, 1.4), const Color(0xFF1D3444), h: 0)
      ..koerper(Path()..moveTo(-11.4, -3.4)..cubicTo(-6, -4.6, 2, -4.4, 9.8, -6)..cubicTo(8.6, -1.6, 6.4, 2.4, 2.4, 3.8)..lineTo(-11.4, 4)..close(), holz, h: 1, glanz: 0.18, tief: 0.3)
      ..koerper(Path()..moveTo(-11.4, -3.6)..cubicTo(-6, -4.9, 2, -4.7, 9.8, -6.2)..lineTo(9.4, -5)..cubicTo(2, -3.5, -6, -3.6, -11.4, -2.4)..close(), ton(holz, 0.2), h: 0.5, glanz: 0.2)
      ..linie(Path()..moveTo(-11, 0.4)..cubicTo(-5, -0.2, 3, -0.4, 7, -1.4), ton(holz, -0.2), 0.2)
      ..koerper(Path()..moveTo(-2, 0)..cubicTo(-2.6, -2.8, 1.6, -3.4, 2.6, -1.6)..cubicTo(3.8, 0.6, 1.8, 2.8, -0.2, 2.6)..cubicTo(-1.6, 2.4, -1.8, 1.2, -2, 0)..close(), const Color(0xFF3F86C6), h: 0.2, glanz: 0.3)
      ..linie(Path()..moveTo(-1, 0.1)..cubicTo(-1.2, -1.6, 1.2, -2, 1.8, -0.8)..cubicTo(2.4, 0.4, 1.2, 1.6, 0, 1.6), const Color(0xFFCFE4F4), 0.24)
      ..linie(Path()..moveTo(7.8, -4.2)..cubicTo(8.6, -2, 6.6, -0.6, 7.6, 2)..quadraticBezierTo(8, 3.4, 7, 4.6), const Color(0xFFB59A66), 0.4);
    for (final (x, y, b) in const [(-8.0, 4.8, 5.0), (0.0, 5.0, 6.0), (7.4, 5.2, 4.0), (9.0, 1.6, 2.4)]) {
      s.linie(Path()..moveTo(x - b / 2, y)..quadraticBezierTo(x, y - 0.7, x + b / 2, y), const Color(0x99A8C8D8), 0.26);
    }
  }),
  // Ein schwarzer Umhang, ausgebreitet, mit goldener Schließe und rotem Futter.
  'umhang': Fundstueck(24, 22, (s) {
    const stoff = Color(0xFF282532), futter = Color(0xFF7A2438);
    s
      ..koerper(Path()..moveTo(-3.4, -9.6)..cubicTo(-8, -6, -10.8, 2, -11.6, 9)..cubicTo(-8, 7.4, -6, 10.6, -2.6, 9.6)..cubicTo(1, 8.4, 3, 11, 6, 9.8)..cubicTo(8.4, 8.8, 9.6, 9.6, 11.4, 8.4)..cubicTo(10.4, 1.4, 8, -6, 3.4, -9.6)..close(), stoff, h: 1.2, glanz: 0.16, tief: 0.3)
      ..koerper(Path()..moveTo(11.4, 8.4)..cubicTo(10.9, 4.8, 10, 1.4, 8.8, -1.6)..cubicTo(7.2, 2, 6.6, 5.4, 7.4, 9.2)..quadraticBezierTo(9.4, 9, 11.4, 8.4)..close(), futter, h: 0.5, glanz: 0.2)
      ..koerper(Path()..moveTo(-3.6, -9.8)..quadraticBezierTo(0, -7.4, 3.6, -9.8)..quadraticBezierTo(4.4, -8, 3, -6.6)..quadraticBezierTo(0, -5, -3, -6.6)..quadraticBezierTo(-4.4, -8, -3.6, -9.8)..close(), ton(stoff, 0.08), h: 0.6, glanz: 0.2);
    for (final (x, x2) in const [(-2.4, -8.0), (-1.2, -4.4), (0.4, -0.4), (1.6, 3.6), (2.6, 6.4)]) {
      s
        ..linie(Path()..moveTo(x, -5.6)..cubicTo(x * 1.2, -1, x2 * 0.8, 3, x2, 8), ton(stoff, 0.16), 0.3)
        ..linie(Path()..moveTo(x + 0.5, -5.4)..cubicTo(x * 1.2 + 0.7, -1, x2 * 0.8 + 0.8, 3, x2 + 0.9, 8), ton(stoff, -0.2), 0.34);
    }
    s
      ..kreis(const Offset(-1.2, -6.6), 0.8, const Color(0xFFD9B25A))
      ..kreis(const Offset(1.2, -6.6), 0.8, const Color(0xFFD9B25A))
      ..strich(const Offset(-0.8, -6.5), const Offset(0.8, -6.5), const Color(0xFFD9B25A), 0.34)
      ..hauch(const Offset(-1.4, -6.8), 0.4, const Color(0xCCFFFFFF));
  }),
  // Ein weißer Handschuh mit weiter Stulpe und Spitze.
  'stulpenhandschuh': Fundstueck(9, 14, (s) {
    const weiss = Color(0xFFF1EBDE);
    s.koerper(
      Path()
        ..moveTo(-2.6, 1.6)
        ..cubicTo(-3, -0.6, -2.8, -3, -2.6, -4.6)
        ..quadraticBezierTo(-2, -5.6, -1.6, -4.6)
        ..lineTo(-1.5, -2.2)
        ..lineTo(-1.3, -6)
        ..quadraticBezierTo(-0.7, -7, -0.2, -6)
        ..lineTo(-0.1, -2.2)
        ..lineTo(0.3, -5.8)
        ..quadraticBezierTo(0.9, -6.6, 1.3, -5.6)
        ..lineTo(1.2, -2)
        ..lineTo(1.8, -4.2)
        ..quadraticBezierTo(2.5, -4.9, 2.7, -3.9)
        ..lineTo(2.3, -0.8)
        ..quadraticBezierTo(3.4, -2, 4.1, -1.4)
        ..quadraticBezierTo(3.6, 0.8, 2.2, 1.8)
        ..close(),
      weiss,
      h: 0.7,
      glanz: 0.2,
      tief: 0.18,
    );
    s.koerper(Path()..moveTo(-2.5, 1.4)..lineTo(2.2, 1.6)..quadraticBezierTo(3.2, 4, 3.9, 6)..quadraticBezierTo(0, 7.4, -4, 5.8)..quadraticBezierTo(-3.2, 3.6, -2.5, 1.4)..close(), ton(weiss, 0.02), h: 0.8, glanz: 0.2);
    for (var i = 0; i < 9; i++) {
      final x = -3.8 + i * 0.95;
      s
        ..kreis(Offset(x, 6.3 - 0.05 * (i - 4) * (i - 4) * 0.5), 0.62, const Color(0xFFFBF8F0))
        ..kreis(Offset(x, 6.3 - 0.05 * (i - 4) * (i - 4) * 0.5), 0.22, const Color(0xFFCFC6B2));
    }
    s
      ..linie(Path()..moveTo(-2.5, 1.7)..quadraticBezierTo(0, 2.2, 2.3, 1.9), const Color(0xFFC79A3E), 0.3)
      ..kreis(const Offset(1.4, 3.2), 0.4, const Color(0xFFC79A3E));
    for (final x in const [-1.4, -0.2, 1.0]) {
      s.linie(Path()..moveTo(x, -1.6)..lineTo(x * 0.9, 0.2), const Color(0x55806A48), 0.16);
    }
  }),
  // Ein Ruder, dem jemand Hut, Maske und Umhang angezogen hat. Es lehnt sehr treu an der Wand.
  'ruderfigur': Fundstueck(13, 34, (s) {
    s
      ..koerper(eckPfad(const Offset(0, 6), 1.1, 22, 0.5), const Color(0xFF9A6B3C), h: 0.5)
      ..koerper(eckPfad(const Offset(0, 13.4), 3.6, 7.4, 1.6), const Color(0xFFA97844), h: 0.6)
      ..koerper(eckPfad(const Offset(0, 15.8), 3.6, 1.3, 0.3), const Color(0xFFB2403A), h: 0.1)
      ..koerper(Path()..moveTo(-1.6, -7.6)..cubicTo(-5.4, -6.4, -5.8, 0, -5, 7)..quadraticBezierTo(-2.4, 8.2, 0, 7.4)..quadraticBezierTo(2.6, 8.4, 4.8, 6.6)..cubicTo(5.6, 0, 5, -6.4, 1.6, -7.6)..close(), const Color(0xFF23222E), h: 0.9, glanz: 0.12)
      ..koerper(ovalPfad(const Offset(0, -10.4), 4.6, 6), const Color(0xFFF3EEE4), h: 0.5, glanz: 0.3);
    for (final d in const [-1.0, 1.0]) {
      s
        ..koerper(ovalPfad(Offset(d * 1.05, -10.8), 1.2, 0.8), const Color(0xFF1B1A22), h: 0)
        ..linie(Path()..moveTo(d * 2.6, -5)..quadraticBezierTo(d * 3.6, 1, d * 3.1, 6.6), const Color(0x55FFFFFF), 0.18);
    }
    s
      ..linie(Path()..moveTo(-0.8, -8.7)..quadraticBezierTo(0, -8.3, 0.8, -8.7), const Color(0xFFB2403A), 0.34)
      ..koerper(Path()..moveTo(-6, -12.6)..quadraticBezierTo(-3.2, -16.8, 0, -16)..quadraticBezierTo(3.2, -16.8, 6, -12.6)..quadraticBezierTo(0, -14.8, -6, -12.6)..close(), const Color(0xFF26232E), h: 0.7)
      ..linie(Path()..moveTo(-5.8, -12.8)..quadraticBezierTo(0, -15, 5.8, -12.8), const Color(0xFFD9B25A), 0.4)
      ..kreis(const Offset(0, -7), 0.7, const Color(0xFFD9B25A));
  }),
  // Ein Besen mit Haltung: unten Reisig, oben Umhang, Maske und eine einzelne Feder.
  'besenfigur': Fundstueck(13, 34, (s) {
    s.koerper(eckPfad(const Offset(0, 6.6), 1, 12, 0.4), const Color(0xFFB08A56), h: 0.4);
    s.koerper(Path()..moveTo(-1.2, 9)..lineTo(1.2, 9)..cubicTo(3, 11, 4, 14, 4.6, 16.8)..quadraticBezierTo(0, 17.6, -4.6, 16.8)..cubicTo(-4, 14, -3, 11, -1.2, 9)..close(), const Color(0xFFC99B4E), h: 0.5);
    for (var i = -4; i <= 4; i++) {
      s.strich(Offset(i * 0.24, 9.8), Offset(i * 1.0, 16.8), const Color(0x99704A1E), 0.2);
    }
    s
      ..strich(const Offset(-1.9, 11), const Offset(1.9, 11), const Color(0xFF6A3A86), 0.5)
      ..koerper(Path()..moveTo(-1.4, -7.4)..cubicTo(-4.6, -6, -4.6, 0, -4.2, 8)..quadraticBezierTo(-2, 9.2, 0, 8.4)..quadraticBezierTo(2.2, 9.4, 4.2, 7.8)..cubicTo(4.8, 0, 4.4, -6, 1.4, -7.4)..close(), const Color(0xFF3C2A55), h: 0.9, glanz: 0.14)
      ..koerper(ovalPfad(const Offset(0, -10.2), 4.4, 6), const Color(0xFFF3EEE4), h: 0.5, glanz: 0.3);
    for (final d in const [-1.0, 1.0]) {
      s
        ..koerper(ovalPfad(Offset(d * 1.0, -10.6), 1.2, 0.8), const Color(0xFF1B1A22), h: 0)
        ..linie(Path()..moveTo(d * 2.2, -5)..quadraticBezierTo(d * 3, 1, d * 2.6, 7.4), const Color(0x55FFFFFF), 0.18);
    }
    s
      ..linie(Path()..moveTo(-0.8, -8.3)..quadraticBezierTo(0, -7.7, 0.8, -8.3), const Color(0xFFB2403A), 0.34)
      ..koerper(Path()..moveTo(0.6, -12.8)..cubicTo(1.4, -16.6, 4.6, -17.4, 6, -15.6)..cubicTo(4.4, -15.4, 2.4, -14.6, 0.6, -12.8)..close(), const Color(0xFFF4F0E6), h: 0.3)
      ..linie(Path()..moveTo(0.4, -12.4)..quadraticBezierTo(2.6, -15.6, 5.6, -15.8), const Color(0xFFB9A98A), 0.16)
      ..kreis(const Offset(0, -6.8), 0.7, const Color(0xFFD9B25A));
  }),
  // Ein Schreibtisch, an dem jede Schublade offen steht. An den Knöpfen klebt Gold.
  'schreibschubladen': Fundstueck(26, 18, (s) {
    const f = Color(0xFF7A4E2C);
    for (final d in const [-1.0, 1.0]) {
      s.koerper(eckPfad(Offset(d * 8.4, 2), 8, 13, 0.4), ton(f, -0.18), h: 0.6);
    }
    s
      ..koerper(eckPfad(const Offset(0, -4), 9, 3, 0.3), ton(f, -0.3), h: 0.3)
      ..koerper(eckPfad(const Offset(0, -6.4), 25.4, 2.2, 0.5), f, h: 0.6, glanz: 0.3)
      ..papier(gedreht(eckPfad(Offset.zero, 6, 1.4, 0), -0.05, const Offset(-3, -7.8)), const Color(0xFFF4EAD2), fasern: 4)
      ..strich(const Offset(4.4, -7.4), const Offset(8, -8.8), const Color(0xFFF4F0E6), 0.6);
    for (final (x, y, w, t) in const [(-8.4, -2.2, 7.0, 1.5), (-8.4, 1.6, 7.0, 2.3), (-8.4, 5.6, 7.0, 1.1), (8.4, -2.2, 7.0, 2.0), (8.4, 1.6, 7.0, 0.9), (8.4, 5.6, 7.0, 2.4), (0.0, -3.4, 7.4, 1.8)]) {
      s
        ..koerper(eckPfad(Offset(x, y), w, 2.4, 0.1), const Color(0xFF1E130C), h: 0)
        ..papier(gedreht(eckPfad(Offset.zero, w * 0.6, 1.2, 0), 0.08, Offset(x + 0.4, y - 0.2 + t * 0.2)), const Color(0xFFEFE3C6), fasern: 2)
        ..koerper(eckPfad(Offset(x, y + t * 0.5 + 0.5), w + 0.6, 2.5, 0.2), ton(f, 0.1), h: 0.5, glanz: 0.2)
        ..hauch(Offset(x, y + t * 0.5 + 0.5), 1.2, const Color(0x88FFD25E))
        ..kreis(Offset(x, y + t * 0.5 + 0.5), 0.55, const Color(0xFFE2B23E))
        ..hauch(Offset(x - 0.15, y + t * 0.5 + 0.35), 0.3, const Color(0xCCFFFFFF));
    }
  }),
  // Eine Titelseite, so klein zusammengeknüllt, wie man nur etwas zusammenknüllt, das wehtut.
  'titelknuell': Fundstueck(9, 8, (s) {
    final p = vieleck(const [Offset(-3.6, -0.6), Offset(-2.4, -2.8), Offset(-0.4, -3.4), Offset(1.6, -3), Offset(3.4, -1.4), Offset(3.7, 0.9), Offset(2.4, 2.7), Offset(0.2, 3.4), Offset(-2.2, 2.6), Offset(-3.5, 1.2)]);
    s.koerper(p, const Color(0xFFF1E7D0), h: 0.7, glanz: 0.15);
    s.c
      ..save()
      ..clipPath(p);
    for (final (a, b) in const [(Offset(-3.4, -0.6), Offset(0.4, 0.4)), (Offset(0.4, 0.4), Offset(1.6, -3)), (Offset(0.4, 0.4), Offset(3.6, 1)), (Offset(0.4, 0.4), Offset(-0.8, 3.2)), (Offset(-2.2, -2.6), Offset(-0.6, 0.1)), (Offset(-0.6, 0.1), Offset(-2.4, 2.4)), (Offset(2.2, -0.4), Offset(2.2, 2.6))]) {
      s
        ..strich(a, b, const Color(0x66806A48), 0.2)
        ..strich(a + const Offset(0.14, 0.18), b + const Offset(0.14, 0.18), const Color(0x88FFFFFF), 0.14);
    }
    s
      ..linie(gedreht(Path()..moveTo(-1.4, 0)..quadraticBezierTo(-1, -0.7, -0.6, 0)..quadraticBezierTo(-0.2, 0.6, 0.2, 0)..quadraticBezierTo(0.7, -0.6, 1.2, 0), 0.5, const Offset(1.4, -1.6)), const Color(0xFF6A3FA0), 0.3)
      ..linie(gedreht(Path()..moveTo(-1.4, 0)..quadraticBezierTo(-0.8, -0.6, -0.2, 0)..quadraticBezierTo(0.4, 0.5, 1, 0), -0.4, const Offset(-1.8, -1)), const Color(0xFF6A3FA0), 0.26)
      ..linie(gedreht(ovalPfad(Offset.zero, 1.5, 1.7), 0.3, const Offset(1.2, 1.7)), const Color(0xFF6A3FA0), 0.24);
    s.c.restore();
  }),
  // Eine winzige Weste aus Kork, mit Löchern für zwei Flügel.
  'pfauenweste': Fundstueck(9, 8, (s) {
    s.koerper(Path()..moveTo(-3.4, -2.6)..quadraticBezierTo(-1.6, -3.6, -1, -2)..quadraticBezierTo(0, -0.8, 1, -2)..quadraticBezierTo(1.6, -3.6, 3.4, -2.6)..quadraticBezierTo(4, 0.4, 3, 3)..quadraticBezierTo(0, 3.8, -3, 3)..quadraticBezierTo(-4, 0.4, -3.4, -2.6)..close(), const Color(0xFFC99A62), h: 0.6);
    for (final x in const [-2.2, 0.0, 2.2]) {
      for (final y in const [0.2, 2.0]) {
        s.linie(eckPfad(Offset(x, y), 1.9, 1.5, 0.3), const Color(0x88704A24), 0.16);
      }
    }
    s
      ..linie(ovalPfad(const Offset(-2.5, -1.3), 1.3, 1.7), const Color(0xFF6E4A2A), 0.3)
      ..linie(ovalPfad(const Offset(2.5, -1.3), 1.3, 1.7), const Color(0xFF6E4A2A), 0.3)
      ..kreis(const Offset(0, 0.4), 0.8, const Color(0xFF2E9A78))
      ..kreis(const Offset(0, 0.4), 0.42, const Color(0xFF2146A8))
      ..strich(const Offset(-0.6, 2.4), const Offset(0.6, 3.1), const Color(0xFFF1EBDE), 0.24)
      ..strich(const Offset(0.6, 2.4), const Offset(-0.6, 3.1), const Color(0xFFF1EBDE), 0.24);
  }),
  // Eine Tasse warme Milch, darin ein Löffel, an dem noch Honig hängt.
  'honigmilch': Fundstueck(17, 13, (s) {
    s
      ..koerper(ovalPfad(const Offset(-0.6, 3.6), 15.6, 5.4), const Color(0xFFF4EEE2), h: 0.6)
      ..linie(ovalPfad(const Offset(-0.6, 3.5), 13.4, 4.2), const Color(0xAA3E6FA8), 0.3)
      ..linie(Path()..addArc(const Rect.fromLTRB(2.8, -3.6, 8, 2), -1.3, 2.9), const Color(0xFFF4EEE2), 1.1)
      ..koerper(Path()..moveTo(-6, -4)..lineTo(5, -4)..quadraticBezierTo(4.8, 2.4, 1.8, 3.6)..lineTo(-2.8, 3.6)..quadraticBezierTo(-5.8, 2.4, -6, -4)..close(), const Color(0xFFF7F2E8), h: 0.4)
      ..koerper(ovalPfad(const Offset(-0.5, -4), 11, 3.6), const Color(0xFFF7F2E8), h: 0)
      ..koerper(ovalPfad(const Offset(-0.5, -3.8), 9.4, 2.7), const Color(0xFFFBF3DC), h: 0, glanz: 0.3)
      ..hauch(const Offset(-2, -3.8), 2, const Color(0x88E2A63A));
    for (final x in const [-3.4, -0.6, 2.2]) {
      s.linie(Path()..moveTo(x - 1, 0.2)..quadraticBezierTo(x, -1.6, x + 1, 0.2)..quadraticBezierTo(x, 1.6, x - 1, 0.2), const Color(0xAA3E6FA8), 0.24);
    }
    s
      ..strang(Path()..moveTo(-1, -3.6)..lineTo(-5.6, -6.4), const Color(0xFFD9A93C), 0.7)
      ..koerper(gedreht(ovalPfad(Offset.zero, 2.6, 1.5), 0.55, const Offset(-6.4, -6.9)), const Color(0xFFE2B75C), h: 0.2)
      ..kreis(const Offset(-6.2, -6.8), 0.5, const Color(0xCCF0B43C));
  }),
  // Ein rundes Loch im Holz, von vielen Augen blank gescheuert. Dahinter ist Licht.
  'guckloch': Fundstueck(14, 16, (s) {
    s.koerper(eckPfad(Offset.zero, 13, 15, 0.4), const Color(0xFF7A4E2C), h: 0.5);
    for (var i = 0; i < 13; i++) {
      final x = -6 + i * 1.0 + s.z.zwischen(-0.2, 0.2);
      s.linie(Path()..moveTo(x, -7.2)..cubicTo(x + s.z.zwischen(-0.5, 0.5), -2, x + s.z.zwischen(-0.5, 0.5), 2, x, 7.2), i.isEven ? const Color(0x33301A0C) : const Color(0x33E2B07A), 0.14);
    }
    for (final x in const [-2.4, 2.6]) {
      s.strich(Offset(x, -7.3), Offset(x, 7.3), const Color(0x99301A0C), 0.2);
    }
    s
      ..hauch(const Offset(0, -0.6), 4.4, const Color(0x66FFD98A))
      ..koerper(ovalPfad(const Offset(0, -0.6), 5, 5.2), const Color(0xFFB07A44), h: 0, glanz: 0.4)
      ..koerper(ovalPfad(const Offset(0.1, -0.5), 3.7, 3.9), const Color(0xFFFFE7A8), h: 0)
      ..strich(const Offset(-0.9, 0.8), const Offset(-0.9, -0.8), const Color(0xFFF7F0DC), 0.5)
      ..strich(const Offset(0.7, 0.8), const Offset(0.7, -0.4), const Color(0xFFF7F0DC), 0.5)
      ..kreis(const Offset(-0.9, -1.2), 0.3, const Color(0xFFFFFFFF))
      ..kreis(const Offset(0.7, -0.8), 0.3, const Color(0xFFFFFFFF))
      ..linie(Path()..moveTo(-3.4, 4.6)..lineTo(-2.2, 4.6)..moveTo(-2.8, 4)..lineTo(-2.8, 5.2), const Color(0xAAF4EAD2), 0.2);
  }),
  // Ein halbes Notenblatt. Fünf Linien, ein Schlüssel und eine einzige, sehr hohe Note.
  'einzelnote': Fundstueck(16, 10, (s) {
    s.papier(s.blatt(15.4, 9.2), const Color(0xFFF3E8CE), h: 0.4, fasern: 20);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-6.6, -0.4 + i * 0.85), Offset(6.6, -0.4 + i * 0.85), const Color(0xAA3A3024), 0.12);
    }
    const t = Color(0xFF2E2418);
    s
      ..linie(Path()..moveTo(-5, 3.8)..cubicTo(-6.4, 3.4, -4, -1.4, -4.8, -2)..cubicTo(-5.6, -1.6, -5.4, 0, -4.4, 0.8)..cubicTo(-3.4, 1.8, -4.8, 2.8, -5.4, 2)..quadraticBezierTo(-5.6, 1.2, -4.8, 1), t, 0.24)
      ..strich(const Offset(0.6, -1.25), const Offset(3, -1.25), const Color(0xAA3A3024), 0.12)
      ..strich(const Offset(0.6, -2.1), const Offset(3, -2.1), const Color(0xAA3A3024), 0.12)
      ..koerper(gedreht(ovalPfad(Offset.zero, 1.5, 1.05), -0.35, const Offset(1.8, -2.1)), t, h: 0)
      ..strich(const Offset(1.15, -1.9), const Offset(1.15, 1.6), t, 0.2)
      ..linie(ovalPfad(const Offset(1.7, -1.9), 4.4, 2.8), const Color(0xCCA5303A), 0.26);
  }),
  // Ein Gläschen mit weißen Kristallen und einem Korken. Es riecht durch das Glas hindurch.
  'kampferglas': Fundstueck(9, 14, (s) {
    final p = Path()..moveTo(-1.6, -3.6)..lineTo(1.6, -3.6)..lineTo(1.6, -2.4)..quadraticBezierTo(3.9, -1.6, 3.9, 0.6)..lineTo(3.9, 5.4)..quadraticBezierTo(3.9, 6.5, 2.8, 6.5)..lineTo(-2.8, 6.5)..quadraticBezierTo(-3.9, 6.5, -3.9, 5.4)..lineTo(-3.9, 0.6)..quadraticBezierTo(-3.9, -1.6, -1.6, -2.4)..close();
    s.glas(p, const Color(0xFFBFD6DC), dichte: 0.4);
    for (var i = 0; i < 15; i++) {
      final o = Offset(s.z.zwischen(-3, 3), 2.2 + s.z.zwischen(0, 3.6)), r = s.z.zwischen(0.5, 1);
      s.koerper(gedreht(vieleck([Offset(-r, 0), Offset(-r * 0.2, -r * 0.8), Offset(r, -r * 0.2), Offset(r * 0.4, r * 0.7)]), s.z.zwischen(0, 6), o), const Color(0xFFF8FBFC), h: 0.1, kante: 0.06);
    }
    s
      ..koerper(eckPfad(const Offset(0, -4.6), 2.9, 2.8, 0.4), _korkton, h: 0.2)
      ..linie(Path()..moveTo(-1.8, -3.2)..quadraticBezierTo(0, -2.6, 1.8, -3.2), const Color(0xFF8A6A3C), 0.34)
      ..strich(const Offset(-2.8, 0.6), const Offset(-2.8, 4.8), const Color(0x99FFFFFF), 0.4);
    for (final (x, y, h) in const [(-2.2, -6.4, 1.6), (0.4, -7.0, 2.0), (2.6, -6.2, 1.4)]) {
      s.linie(Path()..moveTo(x, y + h)..quadraticBezierTo(x + 0.9, y + h * 0.5, x, y)..quadraticBezierTo(x - 0.7, y - h * 0.3, x + 0.2, y - h * 0.4), const Color(0x66E6F4F8), 0.3);
    }
  }),
  // Samtkragen, rotes Futter und zwei Löwenköpfe, die sich an einer Kette festhalten.
  'loewenschliesse': Fundstueck(20, 15, (s) {
    for (final k in const [-1.0, 1.0]) {
      s
        ..koerper(Path()..moveTo(k * 0.5, 7)..lineTo(k * 1.4, -2)..quadraticBezierTo(k * 4, -4, k * 9.4, -5)..lineTo(k * 9.4, 7)..close(), const Color(0xFF221E2A), h: 0.5)
        ..koerper(Path()..moveTo(k * 0.5, 7)..lineTo(k * 1.4, -1.6)..quadraticBezierTo(k * 2.6, 1.6, k * 4.6, 7)..close(), const Color(0xFFA5222C), h: 0.2, glanz: 0.26)
        ..koerper(Path()..moveTo(k * 1.2, -1.2)..quadraticBezierTo(k * 4, -2.6, k * 9.4, -2.6)..lineTo(k * 9.4, -6.8)..quadraticBezierTo(k * 5, -7, k * 2.6, -5.4)..quadraticBezierTo(k * 1.2, -4, k * 1.2, -1.2)..close(), const Color(0xFF3F1C2A), h: 0.4, glanz: 0.24);
    }
    s
      ..strang(Path()..moveTo(-2.6, -0.2)..quadraticBezierTo(0, 2.6, 2.6, -0.2), const Color(0xFFD9A93C), 0.5)
      ..strang(Path()..moveTo(-2.6, 0.2)..quadraticBezierTo(0, 4, 2.6, 0.2), const Color(0xFFD9A93C), 0.4);
    for (final k in const [-1.0, 1.0]) {
      final o = Offset(k * 3.1, -1.6);
      for (var i = 0; i < 11; i++) {
        final a = i * math.pi * 2 / 11;
        s.metall(kreisPfad(o + Offset(math.cos(a), math.sin(a)) * 1.7, 0.8), const Color(0xFFCF9A34), h: 0.1, kante: 0.08);
      }
      s
        ..metall(kreisPfad(o, 1.7), const Color(0xFFEFC766), h: 0.1, kante: 0.1)
        ..kreis(o + const Offset(-0.6, -0.35), 0.24, const Color(0xFF3A2410))
        ..kreis(o + const Offset(0.6, -0.35), 0.24, const Color(0xFF3A2410))
        ..koerper(vieleck([o + const Offset(-0.45, 0.15), o + const Offset(0.45, 0.15), o + const Offset(0, 0.65)]), const Color(0xFF6A431A), h: 0)
        ..linie(Path()..moveTo(o.dx - 0.6, o.dy + 0.9)..quadraticBezierTo(o.dx, o.dy + 1.2, o.dx + 0.6, o.dy + 0.9), const Color(0xFF6A431A), 0.16);
    }
  }),
  // Ein leerer Teller, auf dem Rand sieben Rosinen, in einer Reihe und mit Abstand.
  'rosinenteller': Fundstueck(17, 17, (s) {
    s
      ..koerper(kreisPfad(Offset.zero, 8.2), const Color(0xFFF3EDE0), h: 0.7)
      ..linie(kreisPfad(Offset.zero, 7.6), const Color(0xAA3E6FA8), 0.3)
      ..koerper(kreisPfad(Offset.zero, 5.3), const Color(0xFFF8F4EA), h: 0, kante: 0.2);
    for (var i = 0; i < 16; i++) {
      s.koerper(s.klecks(Offset(s.z.zwischen(-3.6, 3.6), s.z.zwischen(-3.6, 3)), 0.24, 0.18, ecken: 6, unruhe: 0.4), const Color(0xFFC99A5A), h: 0.05, kante: 0);
    }
    for (var i = 0; i < 7; i++) {
      final a = 0.55 + i * 0.34, o = Offset(math.cos(a), math.sin(a)) * 6.5;
      s
        ..koerper(gedreht(s.klecks(Offset.zero, 0.85, 0.6, ecken: 9, unruhe: 0.14), a, o), const Color(0xFF4A2230), h: 0.2)
        ..strich(o + const Offset(-0.3, -0.1), o + const Offset(0.2, 0.12), const Color(0x55000000), 0.14)
        ..kreis(o + const Offset(-0.24, -0.24), 0.14, const Color(0x99FFFFFF));
    }
  }),
  // Ein Hufeisen, blank vom Gebrauch, mit einem Schleifchen daran.
  'hufeisen': Fundstueck(13, 14, (s) {
    final p = Path()
      ..moveTo(-3.4, 6)
      ..cubicTo(-7.6, 0, -6.4, -6.4, 0, -6.4)
      ..cubicTo(6.4, -6.4, 7.6, 0, 3.4, 6)
      ..lineTo(1.6, 5.2)
      ..cubicTo(4.4, 0.4, 3.8, -3.6, 0, -3.6)
      ..cubicTo(-3.8, -3.6, -4.4, 0.4, -1.6, 5.2)
      ..close();
    s.metall(p, const Color(0xFF9AA0A8), h: 0.6);
    for (final (x, y) in const [(-4.3, 2.0), (-4.7, -0.8), (-3.7, -3.5), (3.7, -3.5), (4.7, -0.8), (4.3, 2.0)]) {
      s.koerper(eckPfad(Offset(x, y), 0.7, 0.9, 0.1), const Color(0xFF2B2E36), h: 0);
    }
    for (final k in const [-1.0, 1.0]) {
      s.koerper(Path()..moveTo(0, -5)..quadraticBezierTo(k * 2.2, -7.4, k * 3.2, -5.4)..quadraticBezierTo(k * 2.4, -3.8, 0, -5)..close(), const Color(0xFFBF3A48), h: 0.2);
    }
    s.koerper(kreisPfad(const Offset(0, -5), 0.7), const Color(0xFFA52C3A), h: 0.1);
  }),
  // Ein großer Topf Salbe für Knie. Auf dem Deckel ein Pferd, das sehr zufrieden aussieht.
  'pferdesalbe': Fundstueck(14, 13, (s) {
    s
      ..koerper(eckPfad(const Offset(0, 1.6), 12, 8.4, 1.6), const Color(0xFFEFE6D0), h: 0.7)
      ..linie(Path()..moveTo(-5.8, -0.4)..lineTo(5.8, -0.4), const Color(0xAA3F7A52), 0.3)
      ..linie(Path()..moveTo(-5.8, 4.4)..lineTo(5.8, 4.4), const Color(0xAA3F7A52), 0.3)
      ..koerper(eckPfad(const Offset(0, -3.6), 12.8, 2.8, 0.9), const Color(0xFFE4D8BC), h: 0.4)
      ..koerper(kreisPfad(const Offset(0, -5.3), 0.9), const Color(0xFFE4D8BC), h: 0.2);
    const f = Color(0xFF6A4630);
    s
      ..koerper(Path()..moveTo(-1.6, 3.8)..quadraticBezierTo(-1.8, 1.2, 0, 0.4)..lineTo(0.3, -0.3)..lineTo(0.9, 0.5)..quadraticBezierTo(2.6, 1.4, 3, 2.3)..quadraticBezierTo(2.8, 3, 2, 2.8)..quadraticBezierTo(1, 2.6, 0.8, 2.4)..quadraticBezierTo(1, 3.2, 1.2, 3.8)..close(), f, h: 0.1, kante: 0.06)
      ..linie(Path()..moveTo(-0.2, 0.5)..quadraticBezierTo(-1.9, 1.4, -1.9, 3.4), const Color(0xFF2E1C12), 0.5)
      ..linie(Path()..moveTo(1.1, 1.3)..quadraticBezierTo(1.4, 1.1, 1.7, 1.4), const Color(0xFF1E120A), 0.16)
      ..linie(gedreht(ovalPfad(Offset.zero, 1.8, 0.8), -0.6, const Offset(-3.8, 1.8)), const Color(0xFF3F7A52), 0.3)
      ..linie(gedreht(ovalPfad(Offset.zero, 1.8, 0.8), 0.5, const Offset(-3.6, 3)), const Color(0xFF3F7A52), 0.3);
  }),
  // Ein großer offener Fächer, bemalt mit einem Brunnen, der eine Frau ist.
  'brunnenfaecher': Fundstueck(19, 13, (s) {
    const fuss = Offset(0, 5.6);
    Offset auf(double a, double r) => fuss + Offset(math.sin(a), -math.cos(a)) * r;
    for (var i = -7; i < 7; i++) {
      final a = i * 0.165, b = (i + 1) * 0.165;
      s.koerper(vieleck([auf(a, 4.6), auf(a, 11.2), auf((a + b) / 2, 11.6), auf(b, 11.2), auf(b, 4.6)]), i.isEven ? const Color(0xFF2F6E78) : const Color(0xFF3B818A), h: i == -7 ? 0.5 : 0, kante: 0.05);
    }
    for (var i = -7; i <= 7; i++) {
      s.strich(fuss, auf(i * 0.165, 4.8), const Color(0xFFE2C070), 0.4);
    }
    s
      ..linie(Path()..addArc(Rect.fromCircle(center: fuss, radius: 10.7), -math.pi / 2 - 1.15, 2.3), const Color(0xFFE2BC62), 0.3)
      ..koerper(ovalPfad(auf(0, 7.4), 1.5, 3.4), const Color(0xFFF4E8D6), h: 0, kante: 0.05)
      ..kreis(auf(0, 9.6), 0.6, const Color(0xFFF4E8D6));
    for (final k in const [-1.0, 1.0]) {
      for (final w in const [0.18, 0.34, 0.5]) {
        s.linie(Path()..moveTo(auf(0, 9.8).dx, auf(0, 9.8).dy)..quadraticBezierTo(auf(k * w, 10.4).dx, auf(k * w, 10.4).dy, auf(k * w * 1.6, 6.4).dx, auf(k * w * 1.6, 6.4).dy), const Color(0xCCD6F0F4), 0.18);
      }
    }
    s.metall(kreisPfad(fuss, 0.7), const Color(0xFFD9A93C), h: 0.2);
  }),
  // Schwerer Damast in Falten. Oben hat jemand sein Gesicht hineingedrückt, und dort riecht man es.
  'duftvorhang': Fundstueck(15, 19, (s) {
    const f = Color(0xFF7A2436);
    s.koerper(eckPfad(Offset.zero, 13.6, 18, 0.3), f, h: 0.5);
    s.c.save();
    s.c.clipPath(eckPfad(Offset.zero, 13.6, 18, 0.3));
    for (var i = 0; i < 6; i++) {
      final x = -6.8 + i * 2.72;
      s
        ..koerper(Path()..moveTo(x, -9.4)..quadraticBezierTo(x + 0.9, 0, x + 0.2, 9.4)..lineTo(x + 1.6, 9.4)..quadraticBezierTo(x + 2.2, 0, x + 1.5, -9.4)..close(), ton(f, 0.16), h: 0.2, glanz: 0.3, kante: 0)
        ..linie(Path()..moveTo(x + 2.3, -9.4)..quadraticBezierTo(x + 2.8, 0, x + 2.2, 9.4), const Color(0x77200810), 0.5);
      for (var y = -7.0; y < 9; y += 4.4) {
        s.linie(Path()..moveTo(x + 0.5, y + (i.isOdd ? 2.2 : 0))..quadraticBezierTo(x + 1.1, y - 1.4 + (i.isOdd ? 2.2 : 0), x + 1.7, y + (i.isOdd ? 2.2 : 0)), const Color(0x66E2B98A), 0.18);
      }
    }
    s
      ..hauch(const Offset(0.6, -4.4), 3.6, const Color(0x55180408))
      ..linie(ovalPfad(const Offset(0.6, -4.4), 4.2, 5.2), const Color(0x44F0D8C8), 0.24);
    s.c.restore();
    for (final (x, y, k) in const [(-2.2, -5.0, 1.0), (0.4, -6.0, -1.0), (3.0, -5.2, 1.0)]) {
      s.linie(Path()..moveTo(x, y + 3)..cubicTo(x + k * 1.2, y + 2, x - k * 1.2, y + 0.8, x, y - 0.4), const Color(0xCCE4F2F4), 0.34);
    }
  }),
  // Ein hoher Spiegel im Goldrahmen, auf Rädern.
  'goldspiegel': Fundstueck(16, 30, (s) {
    for (final x in const [-5.4, 5.4]) {
      s
        ..koerper(eckPfad(Offset(x, 12.6), 1.2, 2.6, 0.3), const Color(0xFF9A7426), h: 0.3)
        ..metall(kreisPfad(Offset(x, 14.2), 0.9), const Color(0xFF6E5A34), h: 0.2);
    }
    s
      ..koerper(Path()..moveTo(-6.8, 12)..lineTo(-6.8, -8)..cubicTo(-6.8, -13, -3, -12, 0, -14.4)..cubicTo(3, -12, 6.8, -13, 6.8, -8)..lineTo(6.8, 12)..close(), const Color(0xFFD2A540), h: 0.8, glanz: 0.4)
      ..koerper(Path()..moveTo(-5.2, 10.6)..lineTo(-5.2, -7.6)..cubicTo(-5.2, -11, -2.6, -10.6, 0, -11.8)..cubicTo(2.6, -10.6, 5.2, -11, 5.2, -7.6)..lineTo(5.2, 10.6)..close(), const Color(0xFF8FA6B2), h: 0, glanz: 0.5)
      ..koerper(vieleck(const [Offset(-5, 2), Offset(1, -9.4), Offset(3.4, -9.8), Offset(-5, 6.6)]), const Color(0x55FFFFFF), h: 0, kante: 0)
      ..metall(ovalPfad(const Offset(0, -13.6), 3, 2), const Color(0xFFEAC668), h: 0.2)
      ..linie(Path()..moveTo(-6, 11.2)..lineTo(6, 11.2), const Color(0x99FFF0B8), 0.24);
  }),
  // Ein Weidenkorb, aus dem lauter Stoffe hängen.
  'stoffkorb': Fundstueck(18, 15, (s) {
    for (final (x, f, h) in const [(-5.4, Color(0xFFD98AA0), 5.0), (-2.0, Color(0xFF2F8A7C), 6.4), (1.8, Color(0xFFF2ECDF), 5.6), (5.2, Color(0xFF5A2036), 6.0)]) {
      s
        ..koerper(s.klecks(Offset(x, -2.6), 2.9, h * 0.5, ecken: 11, unruhe: 0.12), f, h: 0.4, glanz: 0.24)
        ..linie(Path()..moveTo(x - 1.6, -3.4)..quadraticBezierTo(x, -1.6, x + 1.4, -4), ton(f, -0.3), 0.24);
    }
    final p = Path()..moveTo(-8, -1)..lineTo(8, -1)..lineTo(6.6, 6.6)..quadraticBezierTo(0, 7.6, -6.6, 6.6)..close();
    s.koerper(p, const Color(0xFFB98A4C), h: 0.7);
    s.c.save();
    s.c.clipPath(p);
    for (var y = 0; y < 5; y++) {
      for (var x = -8; x < 9; x += 2) {
        s.linie(Path()..addArc(Rect.fromCenter(center: Offset(x + (y.isOdd ? 1.0 : 0.0), 0.4 + y * 1.5), width: 2.3, height: 1.7), math.pi, math.pi), y.isEven ? const Color(0xFF7E5A2A) : const Color(0xFFDDB878), 0.42);
      }
    }
    s.c.restore();
    s
      ..strang(Path()..moveTo(-8.2, -1)..quadraticBezierTo(0, 0.4, 8.2, -1), const Color(0xFFCFA05C), 0.9)
      ..koerper(Path()..moveTo(3.6, -1.8)..quadraticBezierTo(6.6, -1.6, 6.8, 1)..quadraticBezierTo(7, 3.6, 5.2, 4)..quadraticBezierTo(4.6, 1.4, 3.6, -1.8)..close(), const Color(0xFF5A2036), h: 0.4, glanz: 0.3);
  }),
  // Eine Quaste aus dunkelrotem Samt, abgerissen.
  'samtquaste': Fundstueck(7, 12, (s) {
    const f = Color(0xFF6A2036);
    s.strang(Path()..moveTo(1.4, -5.8)..quadraticBezierTo(-1.4, -5, 0, -3.4), f, 0.5);
    s.schatten(vieleck(const [Offset(-1.4, -1), Offset(1.4, -1), Offset(3, 5.6), Offset(-3, 5.6)]), h: 0.5);
    for (var i = 0; i < 17; i++) {
      final t = (i - 8) / 8;
      s.linie(Path()..moveTo(t * 1.2, -1.4)..quadraticBezierTo(t * 2.4, 2, t * 2.8 + s.z.zwischen(-0.3, 0.3), 5.4 + s.z.zwischen(-0.5, 0.4)), ton(f, i % 3 == 0 ? 0.3 : (i.isEven ? 0 : -0.25)), 0.36);
    }
    s
      ..koerper(kreisPfad(const Offset(0, -2.6), 1.5), f, h: 0.3, glanz: 0.3)
      ..metall(eckPfad(const Offset(0, -1.2), 2.7, 0.8, 0.3), const Color(0xFFE2BC62), h: 0.1);
  }),
  // Ein hölzerner Zuber voll Schaum. Darauf schwimmt eine einzelne Wade.
  'waschzuber': Fundstueck(24, 18, (s) {
    s.schatten(ovalPfad(const Offset(0, 6.8), 22, 5), h: 0.8);
    final p = Path()..moveTo(-10.4, -2.2)..lineTo(-8.6, 6.4)..quadraticBezierTo(0, 9.6, 8.6, 6.4)..lineTo(10.4, -2.2)..close();
    s.koerper(p, const Color(0xFFB07C48), h: 0.8);
    s.c.save();
    s.c.clipPath(p);
    for (var x = -9; x <= 9; x += 2) {
      s.linie(Path()..moveTo(x * 1.12, -3)..lineTo(x * 0.92, 9), const Color(0xFF6E4520), 0.22);
      s.linie(Path()..moveTo(x * 1.12 + 0.8, -3)..lineTo(x * 0.92 + 0.7, 9), const Color(0x55F2CFA0), 0.2);
    }
    s
      ..strang(Path()..moveTo(-10.4, 0.8)..quadraticBezierTo(0, 4.2, 10.4, 0.8), const Color(0xFF7D838C), 0.8)
      ..strang(Path()..moveTo(-9.4, 4.6)..quadraticBezierTo(0, 8, 9.4, 4.6), const Color(0xFF7D838C), 0.8);
    s.c.restore();
    s
      ..koerper(ovalPfad(const Offset(0, -2.4), 21, 6.4), const Color(0xFFC08C54), h: 0.2)
      ..koerper(ovalPfad(const Offset(0, -2.3), 18.8, 5), const Color(0xFF3E6ACB), h: 0, kante: 0.1)
      ..hauch(const Offset(-3, -1.6), 4, const Color(0x8898B8F4));
    for (var i = 0; i < 46; i++) {
      final a = s.z.zwischen(0, 6.28), r = math.sqrt(s.z.zwischen(0, 1)), o = Offset(math.cos(a) * r * 8.4 - 0.6, math.sin(a) * r * 1.9 - 2.8 - s.z.zwischen(0, 1.6)), g = s.z.zwischen(0.5, 1.4);
      s
        ..kreis(o, g, i % 3 == 0 ? const Color(0xEEDDE8FC) : const Color(0xF2FAFCFF))
        ..linie(kreisPfad(o, g), const Color(0x446A8AC8), 0.12)
        ..kreis(o.translate(-g * 0.3, -g * 0.3), g * 0.24, const Color(0xFFFFFFFF));
    }
    final wade = gedreht(Path()..moveTo(-3.4, -0.8)..cubicTo(-1.4, -2.4, 1.8, -1.9, 3.4, -0.8)..lineTo(3.4, 0.8)..cubicTo(1.6, 1.3, -1.6, 1.2, -3.4, 0.7)..close(), -0.12, const Offset(3.4, -4.4));
    s.koerper(wade, _wolle, h: 0.4);
    _kraus(s, wade, _wolle, 40);
    s.strich(const Offset(6.2, -5.4), const Offset(6.4, -4.1), const Color(0xFFC23A3A), 0.3);
  }),
  // Ein Samtkragen von innen. Im Futter ist ein viereckiges Loch, und der Rand ist sauber umgenäht.
  'kragenloch': Fundstueck(20, 15, (s) {
    final p = Path()
      ..moveTo(-9.2, 2)
      ..cubicTo(-8.6, -4.6, -4.6, -6.8, 0, -6.8)
      ..cubicTo(4.6, -6.8, 8.6, -4.6, 9.2, 2)
      ..lineTo(7.4, 6.8)
      ..cubicTo(5.4, 1.8, 3, 0.8, 0, 0.8)
      ..cubicTo(-3, 0.8, -5.4, 1.8, -7.4, 6.8)
      ..close();
    s
      ..koerper(p, const Color(0xFF231C26), h: 0.8, glanz: 0.3)
      ..koerper(Path()..moveTo(-7.6, 1.6)..cubicTo(-7, -3.8, -3.8, -5.6, 0, -5.6)..cubicTo(3.8, -5.6, 7, -3.8, 7.6, 1.6)..lineTo(6.6, 4)..cubicTo(4.8, 0.6, 2.6, -0.2, 0, -0.2)..cubicTo(-2.6, -0.2, -4.8, 0.6, -6.6, 4)..close(), const Color(0xFF9A2234), h: 0.1, glanz: 0.34);
    for (var i = -3; i <= 3; i++) {
      s.linie(Path()..moveTo(i * 2.1, -5.4 + i.abs() * 0.5)..quadraticBezierTo(i * 1.9, -3, i * 1.7, -0.6 + i.abs() * 0.6), const Color(0x44300810), 0.4);
    }
    final loch = eckPfad(const Offset(0.2, -3), 3.8, 2.7, 0.1);
    s
      ..koerper(eckPfad(const Offset(0.2, -3), 4.9, 3.8, 0.2), const Color(0xFFB43448), h: 0.1)
      ..koerper(loch, const Color(0xFF120C10), h: 0, kante: 0.1);
    for (var i = 0; i < 9; i++) {
      final x = -2.0 + i * 0.55;
      s
        ..strich(Offset(x, -4.95), Offset(x + 0.16, -4.3), const Color(0xFFF2D9B8), 0.16)
        ..strich(Offset(x, -1.7), Offset(x + 0.16, -1.05), const Color(0xFFF2D9B8), 0.16);
    }
    for (var i = 0; i < 5; i++) {
      final y = -4.2 + i * 0.6;
      s
        ..strich(Offset(-2.3, y), Offset(-1.7, y + 0.14), const Color(0xFFF2D9B8), 0.16)
        ..strich(Offset(2.1, y), Offset(2.7, y + 0.14), const Color(0xFFF2D9B8), 0.16);
    }
    for (final k in const [-1.0, 1.0]) {
      s.metall(kreisPfad(Offset(k * 7.6, 4.4), 1), const Color(0xFFE2BC62), h: 0.2);
    }
  }),
  // Ein brauner Reiserock von hinten: oben blau vom Waschwasser, am Saum ein grüner Rand.
  'reiserock': Fundstueck(20, 25, (s) {
    const f = Color(0xFF6B513F);
    s
      ..strang(Path()..moveTo(0, -9.6)..quadraticBezierTo(0.2, -12, 1.6, -11.6), const Color(0xFF8A8F98), 0.5)
      ..koerper(Path()..moveTo(-5.6, -8)..cubicTo(-9.4, -6, -9.4, 1, -8.6, 6)..lineTo(-6, 6.2)..cubicTo(-6.4, 1, -5.8, -3, -4.6, -5)..close(), ton(f, -0.12), h: 0.5)
      ..koerper(Path()..moveTo(5.6, -8)..cubicTo(9.4, -6, 9.4, 1, 8.6, 6)..lineTo(6, 6.2)..cubicTo(6.4, 1, 5.8, -3, 4.6, -5)..close(), ton(f, -0.16), h: 0.5);
    final p = Path()
      ..moveTo(-2.4, -9.6)
      ..quadraticBezierTo(-5.4, -9, -6, -7)
      ..cubicTo(-5.2, -3, -4.8, -1, -4.6, 1)
      ..quadraticBezierTo(-7, 6, -7.6, 11)
      ..quadraticBezierTo(0, 12.6, 7.6, 11)
      ..quadraticBezierTo(7, 6, 4.6, 1)
      ..cubicTo(4.8, -1, 5.2, -3, 6, -7)
      ..quadraticBezierTo(5.4, -9, 2.4, -9.6)
      ..quadraticBezierTo(0, -10.4, -2.4, -9.6)
      ..close();
    s.koerper(p, f, h: 0.7);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 15; i++) {
      final x = s.z.zwischen(-5.6, 5.6), l = s.z.zwischen(4, 11);
      s.linie(Path()..moveTo(x, -10)..quadraticBezierTo(x + s.z.zwischen(-0.5, 0.5), -8 + l * 0.5, x + s.z.zwischen(-0.3, 0.3), -9 + l), Color.fromRGBO(62, 106, 203, s.z.zwischen(0.55, 0.95)), s.z.zwischen(0.5, 1.4));
    }
    s
      ..hauch(const Offset(0, -6.4), 5, const Color(0xAA3E6ACB))
      ..linie(Path()..moveTo(-8, 11.4)..quadraticBezierTo(0, 12.9, 8, 11.4), const Color(0xFF7C9A5C), 1.5)
      ..linie(Path()..moveTo(-8, 10.4)..quadraticBezierTo(0, 11.8, 8, 10.4), const Color(0x55A8C27C), 0.5)
      ..linie(Path()..moveTo(0, -9.4)..lineTo(0, 12), const Color(0x99301E14), 0.3)
      ..linie(Path()..moveTo(-2.6, 2)..quadraticBezierTo(-3.6, 7, -3.4, 12), const Color(0x77301E14), 0.3)
      ..linie(Path()..moveTo(2.6, 2)..quadraticBezierTo(3.6, 7, 3.4, 12), const Color(0x77301E14), 0.3);
    s.c.restore();
    s
      ..koerper(Path()..moveTo(-2.8, -9.8)..quadraticBezierTo(0, -8.2, 2.8, -9.8)..lineTo(2.4, -8)..quadraticBezierTo(0, -6.8, -2.4, -8)..close(), ton(f, -0.2), h: 0.2)
      ..metall(kreisPfad(const Offset(-1.8, 1.6), 0.6), const Color(0xFFC9A24A), h: 0.1)
      ..metall(kreisPfad(const Offset(1.8, 1.6), 0.6), const Color(0xFFC9A24A), h: 0.1);
    for (final (x, y) in const [(-3.2, 13.2), (2.6, 13.4)]) {
      s.koerper(Path()..moveTo(x, y - 1)..quadraticBezierTo(x + 0.7, y + 0.2, x, y + 0.5)..quadraticBezierTo(x - 0.7, y + 0.2, x, y - 1)..close(), const Color(0xFF5E86DC), h: 0, kante: 0.04);
    }
  }),
  // Ein Stück Wand: rote Tapete hängt herunter, darunter ist sie blau, mit goldenen Sternen und Bleistiftstrichen.
  'sternwand': Fundstueck(19, 23, (s) {
    const blau = Color(0xFF2C4A86);
    final p = eckPfad(Offset.zero, 17.4, 21.6, 0.2);
    s.koerper(p, blau, h: 0.4);
    s.c.save();
    s.c.clipPath(p);
    for (var y = 0; y < 6; y++) {
      for (var x = 0; x < 5; x++) {
        final o = Offset(-7 + x * 3.7 + (y.isOdd ? 1.8 : 0), -9 + y * 3.7), stern = Path();
        for (var i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5, r = i.isEven ? 0.85 : 0.36, q = o + Offset(math.cos(a), math.sin(a)) * r;
          i == 0 ? stern.moveTo(q.dx, q.dy) : stern.lineTo(q.dx, q.dy);
        }
        s.koerper(stern..close(), const Color(0xFFE6C267), h: 0, kante: 0.05);
      }
    }
    for (final (i, y) in const [7.4, 4.8, 1.4, -4.6].indexed) {
      s.strich(Offset(-8.4, y), Offset(-4.2, y - 0.1), const Color(0xEEF2EEE2), 0.26);
      _zeile(s, -3.8, 0.6 + (i == 3 ? 1.4 : 0), y + 0.2, const Color(0xDDF2EEE2), 0.16);
    }
    s.c.restore();
    // Die roten und bunten Lagen darüber, eingerollt.
    for (final (i, f) in const [Color(0xFFB9C98A), Color(0xFFE9D49A), Color(0xFFD98C6A), Color(0xFF97293A)].indexed) {
      final d = i * 1.0;
      s.koerper(
        Path()
          ..moveTo(9.4, -11.4 + d * 0.2)
          ..lineTo(1.6 + d, -11.4 + d * 0.2)
          ..cubicTo(3.4 + d, -5, 3.0 + d, 1, 4.4 + d, 11 - d)
          ..quadraticBezierTo(7, 12.4 - d, 9.4, 10.6 - d)
          ..close(),
        f,
        h: 0.4,
      );
    }
    for (var y = -8.0; y < 9; y += 4.4) {
      s.linie(Path()..moveTo(6.4, y)..cubicTo(7.4, y - 1.6, 8.6, y - 0.6, 7.6, y + 0.6)..cubicTo(8.6, y + 0.6, 8.8, y + 2, 7.4, y + 1.8), const Color(0xAAE8A39A), 0.24);
    }
    s.strang(Path()..moveTo(4.8, -11.2)..cubicTo(6.6, -5, 5.6, 1, 7.4, 8), const Color(0xFFB4404E), 1);
  }),
  // Die Rückseite von einem Gedicht: darauf eine Waage, und auf der leichteren Seite sitzt jemand mit Feder im Haar.
  'waageblatt': Fundstueck(17, 21, (s) {
    s
      ..papier(s.blatt(15.6, 19.6), const Color(0xFFF0E4C6))
      ..linie(Path()..moveTo(-6.4, -7.4)..lineTo(6.4, -7.8), const Color(0x33745C3A), 0.3);
    for (var i = 0; i < 6; i++) {
      _zeile(s, -5.6, i.isEven ? 4.8 : 3, -7.6 + i * 1.5, const Color(0x22745C3A));
    }
    const t = Color(0xFF5B3A93);
    s
      ..linie(Path()..moveTo(0, 7.4)..lineTo(0, -4.6), t, 0.34)
      ..linie(Path()..moveTo(-2.6, 7.6)..quadraticBezierTo(0, 5.8, 2.6, 7.6)..close(), t, 0.26)
      ..linie(Path()..moveTo(-5, -1.8)..lineTo(5, -6.8), t, 0.34)
      ..linie(Path()..moveTo(-5, -1.8)..lineTo(-6.8, 3)..moveTo(-5, -1.8)..lineTo(-3, 3), t, 0.18)
      ..linie(Path()..moveTo(-7.2, 3)..quadraticBezierTo(-4.9, 5.4, -2.6, 3)..close(), t, 0.28)
      ..linie(Path()..moveTo(5, -6.8)..lineTo(3, -1.4)..moveTo(5, -6.8)..lineTo(7, -1.4), t, 0.18)
      ..linie(Path()..moveTo(2.6, -1.4)..quadraticBezierTo(4.9, 1, 7.2, -1.4)..close(), t, 0.28)
      ..linie(kreisPfad(const Offset(5, -4.3), 0.7), t, 0.22)
      ..linie(Path()..moveTo(4.4, -1.6)..lineTo(4.6, -3.5)..lineTo(5.4, -3.5)..lineTo(6, -1.6), t, 0.22)
      ..linie(Path()..moveTo(5.4, -4.8)..quadraticBezierTo(6.6, -5.4, 6.9, -6.4), t, 0.24);
    for (final (x, y, b) in const [(-6.0, 2.2, 1.3), (-4.4, 2.2, 1.4), (-5.2, 1.0, 1.4)]) {
      s.linie(eckPfad(Offset(x, y), b, 1.0, 0.1), t, 0.2);
    }
    s
      ..koerper(s.klecks(const Offset(5.4, 6.4), 1.5, 1.2, unruhe: 0.3), t, h: 0, kante: 0)
      ..kreis(const Offset(3.4, 7.9), 0.26, t)
      ..kreis(const Offset(6.8, 8.4), 0.18, t);
  }),
  // In einen Türrahmen geritzt: ein kleiner Löwe mit sechs Beinen und einem sehr guten Schwanz.
  'kinderloewe': Fundstueck(20, 15, (s) {
    const f = Color(0xFF7A5634);
    final p = eckPfad(Offset.zero, 18.6, 13.4, 0.3);
    s.koerper(p, f, h: 0.6);
    s.c.save();
    s.c.clipPath(p);
    for (var y = -6.4; y < 7; y += 1.1) {
      s.linie(Path()..moveTo(-10, y)..cubicTo(-4, y + s.z.zwischen(-0.6, 0.6), 4, y + s.z.zwischen(-0.6, 0.6), 10, y + s.z.zwischen(-0.3, 0.3)), s.z.zwischen(0, 1) > 0.5 ? const Color(0x553A2412) : const Color(0x44D8A870), 0.22);
    }
    s.c.restore();
    void ritz(Path q) => s
      ..linie(q.shift(const Offset(0.16, 0.18)), const Color(0xBBE9C492), 0.42)
      ..linie(q, const Color(0xFF2E1B0E), 0.4);
    ritz(Path()..addOval(Rect.fromCenter(center: const Offset(-4.4, -1), width: 3.4, height: 3.2)));
    for (var i = 0; i < 11; i++) {
      final a = i * math.pi * 2 / 11;
      ritz(Path()..moveTo(-4.4 + math.cos(a) * 1.9, -1 + math.sin(a) * 1.8)..lineTo(-4.4 + math.cos(a) * 3, -1 + math.sin(a) * 2.8));
    }
    ritz(Path()..moveTo(-1.6, -0.6)..lineTo(4.6, -0.8)..lineTo(4.8, 2)..lineTo(-1.4, 2.2));
    for (var i = 0; i < 6; i++) {
      ritz(Path()..moveTo(-1.2 + i * 1.15, 2.1)..lineTo(-1.3 + i * 1.18, 4.2 + (i.isOdd ? 0.4 : 0)));
    }
    ritz(Path()..moveTo(4.8, -0.4)..cubicTo(8, -0.6, 7.6, -4.6, 5.4, -4)..cubicTo(4.2, -3.6, 5, -2.2, 6, -2.8));
    s
      ..kreis(const Offset(-5, -1.4), 0.26, const Color(0xFF2E1B0E))
      ..kreis(const Offset(-3.8, -1.4), 0.26, const Color(0xFF2E1B0E));
    ritz(Path()..moveTo(-5.2, -0.4)..quadraticBezierTo(-4.4, 0.4, -3.6, -0.4));
  }),
  // Blaue Abdrücke von Strümpfen auf Stein. Man kann jede Zehe zählen.
  'blauspur': Fundstueck(24, 13, (s) {
    for (final (i, (x, y)) in const [(-8.6, 2.4), (-3.2, -2.0), (2.8, 2.2), (8.4, -2.2)].indexed) {
      final deckt = 0.92 - i * 0.14, f = Color.fromRGBO(62, 106, 203, deckt), k = y < 0 ? -1.0 : 1.0;
      s.c.save();
      s.c.translate(x, y);
      s.c.rotate(0.06 * k);
      s
        ..koerper(Path()..moveTo(-2.6, 0)..cubicTo(-2.6, -1.5, -0.8, -1.2, 0.4, -1.1 * 1)..cubicTo(1.6, -1.6, 2.6, -1.2, 2.5, 0.1)..cubicTo(2.4, 1.4, 1.2, 1.4, 0.2, 0.8)..cubicTo(-0.8, 0.5, -2.6, 1.4, -2.6, 0)..close(), f, h: 0, kante: 0, glanz: 0.1)
        ..hauch(const Offset(0.6, 0.2), 2.6, Color.fromRGBO(120, 160, 240, deckt * 0.35));
      for (var z = 0; z < 5; z++) {
        s.kreis(Offset(3.0 + (z == 0 ? 0.2 : 0.1) - z * 0.16, k * (-1.2 + z * 0.62)), 0.5 - z * 0.06, f);
      }
      s.c.restore();
    }
    for (final (x, y, r) in const [(-6.0, -0.6, 0.4), (-0.4, 1.6, 0.3), (5.4, -0.8, 0.34), (0.8, -3.8, 0.22), (10.6, 1.2, 0.2)]) {
      s.kreis(Offset(x, y), r, const Color(0xBB3E6ACB));
    }
  }, spur: true),
};
