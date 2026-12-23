part of 'fundstuecke.dart';

/// Papiere, Bücher, Schreibzeug.
final Map<String, Fundstueck> _papier = {
  'zettel': Fundstueck(9, 7, (s) {
    s.papier(s.blatt(9, 7), s.wahl(_papierton));
    s.schrift(const Rect.fromLTRB(-3.6, -2.6, 3.6, 2.4), 4, _tinte);
    s.linie(Path()..moveTo(-4.4, 0.4)..lineTo(4.4, 0.1), const Color(0x22503A20), 0.12);
  }),
  'halbblatt': Fundstueck(11, 8, (s) {
    // Unten sauber mit der Schere abgeschnitten, oben alt und wellig.
    final p = Path()
      ..moveTo(-5.4, -3.9)
      ..quadraticBezierTo(0, -4.2, 5.4, -3.8)
      ..lineTo(5.3, 3.4)
      ..lineTo(-5.3, 3.9)
      ..close();
    s.papier(p, s.wahl(_papierton));
    s.schrift(const Rect.fromLTRB(-4.4, -3, 4.4, 2.6), 4, _tinte);
    s.strich(const Offset(-5.3, 3.88), const Offset(5.3, 3.4), const Color(0x99FFFFFF), 0.12);
  }),
  'brief': Fundstueck(13, 17, (s) {
    s.papier(s.blatt(13, 17), s.wahl(_papierton), fasern: 110);
    s.schrift(const Rect.fromLTRB(-5, -7.2, 1, -5.8), 1, _tinte);
    s.schrift(const Rect.fromLTRB(-5, -4.8, 5.2, 5), 9, _tinte);
    s.schrift(const Rect.fromLTRB(0.6, 5.8, 4.8, 7.4), 1, _tinte, breite: 0.2);
    for (final y in const [-2.8, 2.9]) {
      s.strich(Offset(-6.4, y), Offset(6.4, y + 0.1), const Color(0x24503A20), 0.3);
      s.strich(Offset(-6.4, y + 0.2), Offset(6.4, y + 0.3), const Color(0x44FFFFFF), 0.14);
    }
  }, deckt: true),
  'umschlag': Fundstueck(15, 10, (s) {
    final f = s.wahl(const Color(0xFFE6D8B8));
    s.papier(eckPfad(Offset.zero, 15, 10, 0.2), f, h: 0.35);
    s.linie(Path()..moveTo(-7.4, -4.8)..lineTo(0, 1.2)..lineTo(7.4, -4.8), ton(f, -0.3), 0.14);
    s.linie(Path()..moveTo(-7.4, 4.8)..lineTo(-1.6, 0)..moveTo(7.4, 4.8)..lineTo(1.6, 0), ton(f, -0.18), 0.1);
    s.hauch(const Offset(0, 1.6), 2.4, const Color(0x33503A20));
    s.koerper(s.klecks(const Offset(0, 1), 1.25, 1.2, unruhe: 0.1), _rot, h: 0.22);
    s.kreis(const Offset(0, 1), 0.72, ton(_rot, -0.25));
    s.linie(Path()..addArc(Rect.fromCircle(center: const Offset(0, 1), radius: 0.72), 3.4, 2), ton(_rot, 0.3), 0.1);
  }, deckt: true),
  'telegramm': Fundstueck(14, 9.5, (s) {
    s.papier(s.blatt(14, 9.5), s.wahl(const Color(0xFFE8D79A)));
    s.c.drawRect(const Rect.fromLTRB(-6.4, -4.2, 6.4, -2.7), Paint()..color = const Color(0x552B2622));
    s.schrift(const Rect.fromLTRB(-6, -4, 2, -2.9), 1, const Color(0xCCEFE4B8), gedruckt: true);
    s.schrift(const Rect.fromLTRB(-6, -1.8, 6, 3.8), 4, _druck, gedruckt: true);
  }, deckt: true),
  'zeitung': Fundstueck(20, 26, (s) {
    final f = s.wahl(const Color(0xFFDDD5C2));
    s.papier(s.blatt(20, 26, wellig: 0.12), f, h: 0.5, fasern: 160);
    s.schrift(const Rect.fromLTRB(-8.4, -12, 8.4, -8.6), 1, _druck, gedruckt: true);
    s.c.drawRect(const Rect.fromLTRB(-9, -8.3, 9, -8.15), Paint()..color = _druck);
    for (var i = 0; i < 3; i++) {
      final x = -8.8 + i * 6.1;
      final oben = i == 1 ? -0.4 : -7.4;
      s.schrift(Rect.fromLTRB(x, oben, x + 5.5, 12), i == 1 ? 14 : 22, const Color(0xCC3A342E), gedruckt: true);
    }
    s.c.drawRect(const Rect.fromLTRB(-2.7, -7.4, 2.8, -1), Paint()..color = const Color(0xFF8C8478));
    s.koerper(ovalPfad(const Offset(0, -3.4), 3, 3.6), const Color(0xFF6B645A), h: 0);
    s.strich(const Offset(-10, 0.2), const Offset(10, 0), const Color(0x30201810), 0.5);
    s.strich(const Offset(-10, 0.5), const Offset(10, 0.3), const Color(0x55FFFFFF), 0.2);
  }, deckt: true),
  'papiere': Fundstueck(17, 20, (s) {
    for (final (w, o, f) in const [(0.16, Offset(0.8, 0.6), Color(0xFFDCCFB2)), (-0.11, Offset(-0.7, 0.3), Color(0xFFE9DFC6)), (0.03, Offset.zero, _weiss)]) {
      s.c.save();
      s.c.translate(o.dx, o.dy);
      s.c.rotate(w);
      s.papier(s.blatt(14.5, 18.5), f, h: 0.4);
      s.schrift(const Rect.fromLTRB(-5.8, -7.6, 5.8, 7), 13, const Color(0xB02A3350));
      s.c.restore();
    }
  }, deckt: true),
  'foto': Fundstueck(11, 9, (s) {
    s.papier(s.blatt(11, 9), _weiss, h: 0.35);
    const bild = Rect.fromLTRB(-4.8, -3.8, 4.8, 3.2);
    s.c.drawRect(bild, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFC9B48C), Color(0xFF6E5636)]).createShader(bild));
    s.c.save();
    s.c.clipRect(bild);
    s.c.drawPath(Path()..moveTo(-5, 0.6)..quadraticBezierTo(-2, -1.6, 1, 0)..quadraticBezierTo(3, 0.9, 5, -0.6)..lineTo(5, 4)..lineTo(-5, 4)..close(), Paint()..color = const Color(0xFF5A4429));
    for (final (x, h) in const [(-2.2, 3.4), (-0.1, 3.9), (2.0, 3.3)]) {
      s.c.drawOval(Rect.fromCenter(center: Offset(x, 3.4 - h), width: 1.25, height: 1.5), Paint()..color = const Color(0xFFD9C39A));
      s.c.drawPath(Path()..moveTo(x - 1.1, 3.4)..quadraticBezierTo(x - 1, 4.3 - h, x, 4.2 - h)..quadraticBezierTo(x + 1, 4.3 - h, x + 1.1, 3.4)..close(), Paint()..color = const Color(0xFF33261A));
    }
    s.c.restore();
    s.linie(Path()..addRect(bild), const Color(0x44FFFFFF), 0.1);
    s.strich(const Offset(-4.4, -3.4), const Offset(-1.6, -3.4), const Color(0x33FFFFFF), 0.6);
  }, deckt: true),
  // Der Herzbube: zweimal derselbe junge Mann mit Federmütze, einmal richtig herum, einmal auf dem Kopf.
  'herzbube': Fundstueck(6, 8.6, (s) {
    s.papier(eckPfad(Offset.zero, 6, 8.6, 0.5), _weiss, h: 0.25, fasern: 12);
    const rot = Color(0xFFB3202C), blau = Color(0xFF2B4570), gold = Color(0xFFD9A441), haut = Color(0xFFF1CFA8), tinte = Color(0xFF2A2024);
    void herz(Offset m, double g) => s.c.drawPath(
      Path()
        ..moveTo(m.dx, m.dy + g)
        ..cubicTo(m.dx - g * 1.7, m.dy - g * 0.2, m.dx - g * 0.8, m.dy - g * 1.3, m.dx, m.dy - g * 0.4)
        ..cubicTo(m.dx + g * 0.8, m.dy - g * 1.3, m.dx + g * 1.7, m.dy - g * 0.2, m.dx, m.dy + g),
      Paint()..color = rot,
    );
    final feld = Rect.fromCenter(center: Offset.zero, width: 4.1, height: 6.9);
    void haelfte() {
      s.c
        ..save()
        ..clipRect(Rect.fromLTRB(feld.left, feld.top, feld.right, 0));
      // Wams mit Kragen und zwei Streifen, die an der Mitte in die andere Hälfte übergehen.
      s.c.drawPath(Path()..moveTo(-2.05, 0.1)..lineTo(-1.75, -0.95)..quadraticBezierTo(0, -1.75, 1.75, -0.95)..lineTo(2.05, 0.1)..close(), Paint()..color = rot);
      s.c.drawPath(Path()..addPolygon(const [Offset(-0.55, -1.4), Offset(0.55, -1.4), Offset(0.95, 0.1), Offset(-0.95, 0.1)], true), Paint()..color = blau);
      for (final x in const [-0.42, 0.42]) {
        s.strich(Offset(x * 0.8, -1.3), Offset(x * 1.5, 0.1), gold, 0.16);
      }
      s.c.drawPath(Path()..addPolygon(const [Offset(-1.05, -1.32), Offset(0, -0.8), Offset(1.05, -1.32), Offset(0.6, -1.66), Offset(-0.6, -1.66)], true), Paint()..color = gold);
      // Haar, Gesicht, Mütze, Feder.
      s.c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.95, -2.85, 0.95, -1.45), const Radius.circular(0.4)), Paint()..color = const Color(0xFF8A5A24));
      s.c.drawOval(const Rect.fromLTRB(-0.66, -2.8, 0.66, -1.25), Paint()..color = haut);
      for (final x in const [-0.26, 0.26]) {
        s.c.drawCircle(Offset(x, -2.12), 0.075, Paint()..color = tinte);
      }
      s.strich(const Offset(0.02, -2.05), const Offset(-0.06, -1.8), const Color(0xFFB98A60), 0.07);
      s.strich(const Offset(-0.2, -1.58), const Offset(0.2, -1.6), rot, 0.1);
      s.c.drawPath(Path()..moveTo(-1.1, -2.6)..quadraticBezierTo(-0.9, -3.35, 0.1, -3.3)..quadraticBezierTo(1.0, -3.25, 1.1, -2.6)..close(), Paint()..color = blau);
      s.strich(const Offset(-1.12, -2.58), const Offset(1.12, -2.58), gold, 0.2);
      s.c.drawPath(Path()..moveTo(0.75, -2.7)..quadraticBezierTo(1.9, -3.1, 1.75, -1.9)..quadraticBezierTo(1.4, -2.5, 0.75, -2.7)..close(), Paint()..color = rot);
      s.c.restore();
    }

    haelfte();
    s.c
      ..save()
      ..rotate(math.pi);
    haelfte();
    s.c.restore();
    s.linie(Path()..addRect(feld), tinte.withValues(alpha: 0.7), 0.07);
    herz(const Offset(-1.45, -2.85), 0.4);
    herz(const Offset(-2.5, -3.6), 0.3);
    s.c
      ..save()
      ..rotate(math.pi);
    herz(const Offset(-1.45, -2.85), 0.4);
    herz(const Offset(-2.5, -3.6), 0.3);
    s.c.restore();
  }),
  // Spielkarte: Farbe und Zahl der Zeichen wechseln von Karte zu Karte.
  'karte': Fundstueck(6, 8.6, (s) {
    s.papier(eckPfad(Offset.zero, 6, 8.6, 0.5), _weiss, h: 0.25, fasern: 12);
    final art = (s.z.naechste() * 4).floor().clamp(0, 3), n = (s.z.naechste() * 5).floor().clamp(0, 4);
    final f = s.wahl(art < 2 ? _rot : const Color(0xFF1E1B20));
    void zeichen(Offset m, double g) {
      final p = Path();
      switch (art) {
        case 0 || 2:
          final k = art == 0 ? g : -g;
          p
            ..moveTo(m.dx, m.dy + k)
            ..cubicTo(m.dx - g * 1.7, m.dy - k * 0.2, m.dx - g * 0.8, m.dy - k * 1.3, m.dx, m.dy - k * 0.4)
            ..cubicTo(m.dx + g * 0.8, m.dy - k * 1.3, m.dx + g * 1.7, m.dy - k * 0.2, m.dx, m.dy + k);
        case 1:
          p.addPolygon([m + Offset(0, -g * 1.15), m + Offset(g * 0.85, 0), m + Offset(0, g * 1.15), m + Offset(-g * 0.85, 0)], true);
        default:
          for (final o in const [Offset(0, -0.55), Offset(-0.55, 0.2), Offset(0.55, 0.2)]) {
            p.addOval(Rect.fromCircle(center: m + o * g, radius: g * 0.48));
          }
      }
      s.c.drawPath(p, Paint()..color = f);
      if (art > 1) s.strich(m, m + Offset(0, g * 1.05), f, g * 0.28);
    }

    const bilder = [
      [Offset.zero],
      [Offset(0, -2), Offset(0, 2)],
      [Offset(0, -2.3), Offset.zero, Offset(0, 2.3)],
      [Offset(-1, -2), Offset(1, -2), Offset(-1, 2), Offset(1, 2)],
      [Offset(-1, -2.2), Offset(1, -2.2), Offset.zero, Offset(-1, 2.2), Offset(1, 2.2)],
    ];
    for (final o in bilder[n]) {
      zeichen(o, n == 0 ? 1.5 : 0.75);
    }
    for (final o in const [Offset(-2.3, -3.4), Offset(2.3, 3.4)]) {
      zeichen(o, 0.36);
    }
  }),
  'fahrkarte': Fundstueck(8, 4.4, (s) {
    final f = s.wahl(const Color(0xFFCFA26A));
    s.papier(eckPfad(Offset.zero, 8, 4.4, 0.3), f, h: 0.25, fasern: 40);
    s.linie(Path()..addRect(const Rect.fromLTRB(-3.6, -1.8, 3.6, 1.8)), ton(f, -0.5), 0.1);
    s.schrift(const Rect.fromLTRB(-3.1, -1.6, 1.8, 1.5), 3, _druck, gedruckt: true);
    s.kreis(const Offset(2.7, 0.2), 0.62, const Color(0xFF3A2A1C));
    s.kreis(const Offset(2.76, 0.28), 0.52, const Color(0xFF20160E));
  }),
  'buch': Fundstueck(13, 18, (s) {
    final f = s.wahl(const Color(0xFF5B2A2A));
    s.koerper(eckPfad(const Offset(0.5, 0.5), 12.6, 17.4, 0.3), const Color(0xFFE2D5B4), h: 1, tief: 0.35);
    s.koerper(eckPfad(Offset.zero, 12.8, 17.6, 0.4), f, h: 0, kante: 0.2);
    s.c.drawRect(const Rect.fromLTRB(-6.4, -8.8, -4.9, 8.8), Paint()..color = const Color(0x40000000));
    s.strich(const Offset(-4.8, -8.6), const Offset(-4.8, 8.6), ton(f, 0.25), 0.12);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-3.9, -7.7, 5.5, 7.7), const Radius.circular(0.4))), _gold.withValues(alpha: 0.75), 0.16);
    s.linie(Path()..moveTo(0.8, -5.2)..lineTo(3.2, -2.6)..lineTo(0.8, 0)..lineTo(-1.6, -2.6)..close(), _gold.withValues(alpha: 0.85), 0.2);
    s.strich(const Offset(-1.8, 3), const Offset(3.4, 3), _gold.withValues(alpha: 0.7), 0.35);
    s.koernung(eckPfad(Offset.zero, 12.4, 17.2), 220, const Color(0x14FFFFFF), const Color(0x22000000));
  }, deckt: true),
  'notizbuch': Fundstueck(9, 12.5, (s) {
    final f = s.wahl(const Color(0xFF2C2A2E));
    s.koerper(eckPfad(const Offset(0.3, 0.35), 8.8, 12.2, 0.4), _weiss, h: 0.7, tief: 0.3);
    s.koerper(eckPfad(Offset.zero, 8.8, 12.3, 0.6), f, h: 0, kante: 0.16);
    s.koernung(eckPfad(Offset.zero, 8.6, 12), 160, const Color(0x18FFFFFF), const Color(0x33000000));
    s.strich(const Offset(3.1, -6.1), const Offset(3.1, 6.1), ton(f, 0.18), 0.42);
    s.strich(const Offset(3.0, -6.1), const Offset(3.0, 6.1), ton(f, 0.4), 0.1);
    s.strich(const Offset(-1.6, 6), const Offset(-1.9, 7.6), _rot, 0.4);
  }, deckt: true),
  'fuellfeder': Fundstueck(13, 2, (s) {
    final f = s.wahl(const Color(0xFF26222B));
    s.koerper(Path()..addRRect(RRect.fromLTRBAndCorners(-6.5, -0.75, 2.6, 0.75, topLeft: const Radius.circular(0.7), bottomLeft: const Radius.circular(0.7))), f, h: 0.5, glanz: 0.35);
    s.metall(eckPfad(const Offset(-1.6, 0), 0.7, 1.7, 0.1), _gold, h: 0);
    s.metall(eckPfad(const Offset(2.6, 0), 0.5, 1.6, 0.1), _gold, h: 0);
    s.metall(Path()..moveTo(2.8, -0.55)..quadraticBezierTo(4.6, -0.7, 6.6, 0)..quadraticBezierTo(4.6, 0.7, 2.8, 0.55)..close(), _gold, h: 0.3);
    s.strich(const Offset(4.4, 0), const Offset(6.5, 0), const Color(0xFF3A2A10), 0.08);
    s.strich(const Offset(-5.8, -0.36), const Offset(2, -0.36), const Color(0x77FFFFFF), 0.16);
  }),
  'bleistift': Fundstueck(13, 1.4, (s) {
    final f = s.wahl(const Color(0xFFC98E2D));
    s.koerper(Path()..addRect(const Rect.fromLTRB(-5.4, -0.55, 4.2, 0.55)), f, h: 0.4);
    s.strich(const Offset(-5.4, -0.18), const Offset(4.2, -0.18), ton(f, 0.4), 0.12);
    s.strich(const Offset(-5.4, 0.2), const Offset(4.2, 0.2), ton(f, -0.3), 0.12);
    s.metall(Path()..addRect(const Rect.fromLTRB(-6, -0.58, -5.2, 0.58)), _silber, h: 0);
    s.koerper(eckPfad(const Offset(-6.3, 0), 0.8, 1.1, 0.2), const Color(0xFFC77A74), h: 0);
    s.koerper(vieleck(const [Offset(4.2, -0.55), Offset(6.2, 0), Offset(4.2, 0.55)]), const Color(0xFFE2BE8A), h: 0.2);
    s.c.drawPath(vieleck(const [Offset(5.6, -0.17), Offset(6.4, 0), Offset(5.6, 0.17)]), Paint()..color = const Color(0xFF2A2624));
  }),
  'tintenfass': Fundstueck(7, 7, (s) {
    s.glas(eckPfad(Offset.zero, 7, 7, 1.4), const Color(0xFF6B8796), h: 0.8, dichte: 0.6);
    s.koerper(kreisPfad(Offset.zero, 2.5), const Color(0xFF1C2238), h: 0.2, glanz: 0.3);
    s.metall(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: Offset.zero, radius: 2.6))..addOval(Rect.fromCircle(center: Offset.zero, radius: 1.9)), _messing, h: 0);
    s.hauch(const Offset(-0.7, -0.8), 0.9, const Color(0x88FFFFFF));
  }),
  'stempel': Fundstueck(6, 6, (s) {
    s.koerper(eckPfad(const Offset(0, 0.4), 6, 4.4, 0.4), const Color(0xFF3A2A20), h: 0.7);
    s.koerper(kreisPfad(const Offset(0, -0.2), 1.9), s.wahl(_holz), h: 0.9, glanz: 0.35);
    s.hauch(const Offset(-0.6, -0.8), 0.8, const Color(0x88FFFFFF));
  }),
  'siegel': Fundstueck(4.4, 4.4, (s) {
    final f = s.wahl(_rot);
    s.koerper(s.klecks(Offset.zero, 2.15, 2.1, unruhe: 0.12), f, h: 0.35, glanz: 0.3);
    s.kreis(Offset.zero, 1.45, ton(f, -0.2));
    s.linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 1.45), 0.4, 2.4), ton(f, 0.35), 0.12);
    s.linie(Path()..moveTo(-0.6, 0.6)..quadraticBezierTo(-0.2, -1.1, 0.8, -0.5)..moveTo(-0.7, -0.1)..lineTo(0.5, 0.5), ton(f, 0.25), 0.18);
  }),
  'schattenriss': Fundstueck(8, 10, (s) {
    s.papier(s.blatt(8, 10), _weiss, h: 0.3, fasern: 30);
    const f = Color(0xFF17141A);
    // Kopf im Profil, aus schwarzem Papier geschnitten.
    final p = Path()
      ..moveTo(-2.6, 3.7)
      ..quadraticBezierTo(-2.2, 1.8, -0.9, 1.5)
      ..quadraticBezierTo(-1.9, 0.4, -2, -1)
      ..quadraticBezierTo(-1.9, -3.6, 0.5, -3.7)
      ..quadraticBezierTo(2, -3.6, 2.1, -2)
      ..lineTo(2.2, -1.2)
      ..lineTo(2.9, -0.1)
      ..lineTo(2.2, 0.1)
      ..lineTo(2.3, 0.7)
      ..lineTo(1.9, 0.9)
      ..quadraticBezierTo(2.1, 1.9, 0.9, 1.7)
      ..quadraticBezierTo(0.8, 2.5, 2.4, 3.7)
      ..close();
    s.schatten(p, h: 0.1, staerke: 0.4);
    s.c.drawPath(p, Paint()..color = f);
  }),
};
