part of 'fundstuecke.dart';

/// Dinge, die in den Verstecken der Akten liegen.
final Map<String, Fundstueck> _akten = {
  // Gespenstermaske aus Kunststoff, mit Gummiband.
  'maske': Fundstueck(12, 15, (s) {
    final f = s.wahl(const Color(0xFFE9EDE2));
    s.strang(Path()..moveTo(-5.2, -1)..quadraticBezierTo(-8, 1, -5.6, 5), const Color(0xFF2A2A2E), 0.35);
    s.strang(Path()..moveTo(5.2, -1)..quadraticBezierTo(8.2, 0, 7, 4), const Color(0xFF2A2A2E), 0.35);
    s.koerper(
      Path()
        ..moveTo(0, -7.2)
        ..cubicTo(4.6, -7.2, 5.9, -3.6, 5.5, 0)
        ..cubicTo(5.1, 3.6, 3.2, 7.2, 0, 7.4)
        ..cubicTo(-3.2, 7.2, -5.1, 3.6, -5.5, 0)
        ..cubicTo(-5.9, -3.6, -4.6, -7.2, 0, -7.2),
      f,
      h: 0.9,
      glanz: 0.5,
    );
    for (final x in const [-2.3, 2.3]) {
      final auge = Path()..addOval(Rect.fromCenter(center: Offset(x, -1.6), width: 2.7, height: 3.5));
      s.c.drawPath(auge, Paint()..color = const Color(0xFF15131A));
      s.linie(auge, ton(f, -0.3), 0.2);
    }
    final mund = Path()..addOval(Rect.fromCenter(center: const Offset(0, 3.7), width: 2.2, height: 3.1));
    s.c.drawPath(mund, Paint()..color = const Color(0xFF15131A));
    s.linie(mund, ton(f, -0.3), 0.2);
    s.linie(Path()..moveTo(-0.5, 0.2)..quadraticBezierTo(0, 1.1, 0.5, 0.2), ton(f, -0.32), 0.18);
  }),
  // Dickes Bündel Papiere mit Banderole.
  'buendel': Fundstueck(16, 11, (s) {
    final f = s.wahl(const Color(0xFFE6DAB8));
    for (var i = 5; i >= 0; i--) {
      s.koerper(eckPfad(Offset(i * 0.12, i * 0.16), 15.4, 10, 0.2), ton(f, i.isOdd ? -0.12 : 0), h: i == 5 ? 1.1 : 0, kante: 0.1);
    }
    s.linie(eckPfad(Offset.zero, 13.6, 8.2, 0.3), const Color(0xFF6E7F5A), 0.22);
    s.linie(eckPfad(Offset.zero, 12.8, 7.4, 0.3), const Color(0xAA6E7F5A), 0.1);
    for (var i = 0; i < 4; i++) {
      final y = -2.5 + i * 1.5;
      if (i != 1) s.strich(Offset(-5.4, y), Offset(5.4, y), const Color(0x665A5240), 0.16);
    }
    s.koerper(eckPfad(Offset.zero, 3, 10.3, 0.1), const Color(0xFF7C2B2B), h: 0.2, kante: 0.1);
    s.kreis(const Offset(4.9, 2.6), 1.15, const Color(0x88702A34));
    s.linie(kreisPfad(const Offset(4.9, 2.6), 1.15), const Color(0xCC702A34), 0.16);
  }),
  'tonkassette': Fundstueck(12, 7.6, (s) {
    final f = s.wahl(const Color(0xFF2E2C33));
    s.koerper(eckPfad(Offset.zero, 11.6, 7.3, 0.5), f, h: 0.6, glanz: 0.3);
    s.koerper(eckPfad(const Offset(0, -0.7), 10, 4.6, 0.3), const Color(0xFFE8DCC0), h: 0, kante: 0.08);
    s.strich(const Offset(-4.4, -2.1), const Offset(4.4, -2.1), const Color(0x99405070), 0.14);
    s.c.drawRect(const Rect.fromLTRB(-5, -1.4, 5, -0.9), Paint()..color = const Color(0xFFB0455F));
    s.koerper(eckPfad(const Offset(0, 0), 6.2, 1.9, 0.5), const Color(0xFF1B1A1F), h: 0, kante: 0.1);
    for (final x in const [-2.0, 2.0]) {
      s.kreis(Offset(x, 0), 0.78, const Color(0xFFDFDCD2));
      s.kreis(Offset(x, 0), 0.4, const Color(0xFF1B1A1F));
    }
    s.linie(Path()..moveTo(-3.6, 3.6)..lineTo(-3, 2.2)..lineTo(3, 2.2)..lineTo(3.6, 3.6), ton(f, 0.3), 0.14);
    for (final o in const [Offset(-5.2, -3), Offset(5.2, -3), Offset(-5.2, 3), Offset(5.2, 3)]) {
      s.kreis(o, 0.22, ton(f, 0.45));
    }
  }),
  'stimmgabel': Fundstueck(15, 4, (s) {
    final f = s.wahl(_stahl);
    s.metall(
      Path()
        ..addRRect(RRect.fromLTRBR(-7.4, -0.36, -1.6, 0.36, const Radius.circular(0.3)))
        ..addRRect(RRect.fromLTRBR(-0.6, -1.7, 7.2, -1, const Radius.circular(0.2)))
        ..addRRect(RRect.fromLTRBR(-0.6, 1, 7.2, 1.7, const Radius.circular(0.2))),
      f,
    );
    s.linie(Path()..addArc(const Rect.fromLTRB(-1.9, -1.35, 0.8, 1.35), math.pi / 2, math.pi), ton(f, -0.2), 0.75);
    s.linie(Path()..addArc(const Rect.fromLTRB(-1.95, -1.42, 0.75, 1.28), math.pi / 2 + 0.3, math.pi - 0.8), ton(f, 0.5), 0.18);
    s.metall(kreisPfad(const Offset(-7.5, 0), 0.6), f);
  }),
  'spinnwebe': Fundstueck(16, 15, (s) {
    const f = Color(0xB8E4E6EA);
    final strahl = [for (var i = 0; i < 9; i++) (i * math.pi * 2 / 9 + s.z.zwischen(-0.12, 0.12), s.z.zwischen(6.2, 8))];
    Offset o(int i, double t) => Offset(math.cos(strahl[i % 9].$1), math.sin(strahl[i % 9].$1)) * strahl[i % 9].$2 * t;
    for (var i = 0; i < 9; i++) {
      s.strich(Offset.zero, o(i, 1), f, 0.08);
    }
    for (final t in const [0.16, 0.28, 0.42, 0.56, 0.71, 0.87]) {
      for (var i = 0; i < 9; i++) {
        final a = o(i, t), b = o(i + 1, t), m = (a + b) / 2 * 0.88;
        s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy), f, 0.07);
      }
    }
    for (final p in [o(2, 0.56), o(5, 0.42), o(7, 0.87)]) {
      s.kreis(p, 0.16, const Color(0xDDFFFFFF));
    }
  }),
  'schatulle': Fundstueck(17, 12, (s) {
    final f = s.wahl(_holz);
    s.koerper(eckPfad(Offset.zero, 16.6, 11.6, 0.6), ton(f, -0.25), h: 1.2);
    s.koerper(eckPfad(const Offset(-0.1, -0.2), 15.2, 10.2, 0.4), f, h: 0.2);
    for (var i = -4; i <= 4; i++) {
      s.linie(Path()..moveTo(-7.4, i * 1.1)..cubicTo(-3, i * 1.1 + 0.5, 3, i * 1.1 - 0.5, 7.4, i * 1.1 + 0.1), const Color(0x33180A04), 0.12);
    }
    s.metall(kreisPfad(Offset.zero, 2.7), _messing, h: 0.3);
    s.linie(kreisPfad(Offset.zero, 2.1), ton(_messing, -0.45), 0.18);
    s.linie(Path()..moveTo(0, -1.4)..lineTo(1.2, -0.6)..lineTo(0.9, 0.9)..lineTo(0, 1.5)..lineTo(-0.9, 0.9)..lineTo(-1.2, -0.6)..close(), ton(_messing, -0.55), 0.24);
    for (final x in const [-1.0, 1.0]) {
      for (final y in const [-1.0, 1.0]) {
        s.metall(eckPfad(Offset(x * 7.4, y * 4.9), 1.7, 1.7, 0.2), _messing, h: 0.15);
      }
    }
  }),
  'brot': Fundstueck(16, 9, (s) {
    final f = s.wahl(const Color(0xFFB9793A));
    s.koerper(Path()..addRRect(RRect.fromLTRBR(-7.8, -4.2, 7.8, 4.2, const Radius.elliptical(5, 4))), f, h: 1, glanz: 0.28, tief: 0.4);
    for (var i = -2; i <= 2; i++) {
      s.linie(Path()..moveTo(i * 2.6 - 1.2, -2.7)..quadraticBezierTo(i * 2.6 + 0.9, -0.4, i * 2.6 + 0.4, 2.6), const Color(0xFFEBCB94), 0.75);
      s.linie(Path()..moveTo(i * 2.6 - 0.8, -2.6)..quadraticBezierTo(i * 2.6 + 1.3, -0.4, i * 2.6 + 0.8, 2.6), ton(f, -0.35), 0.2);
    }
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(s.z.zwischen(-6.6, 6.6), s.z.zwischen(-3.2, 3.2)), 0.12, const Color(0x99FFF4DC));
    }
  }),
  'eis': Fundstueck(6.5, 6.5, (s) {
    s.glas(eckPfad(Offset.zero, 6, 5.8, 0.9), const Color(0xFFBFE0F0), h: 0.5, dichte: 0.5);
    s.linie(eckPfad(const Offset(-0.3, -0.3), 4, 3.8, 0.7), const Color(0x99FFFFFF), 0.18);
    s.linie(Path()..moveTo(-1.6, 1.2)..lineTo(0.2, -0.4)..lineTo(1.5, 0.5), const Color(0x88FFFFFF), 0.14);
    s.kreis(const Offset(-1.7, -1.8), 0.4, const Color(0xCCFFFFFF));
  }),
  'kohle': Fundstueck(7, 6, (s) {
    final f = s.wahl(const Color(0xFF26242A));
    // Bruchflächen um eine höchste Stelle: Jede fängt das Licht anders.
    final ecken = [for (var i = 0; i < 9; i++) Offset(math.cos(i * math.pi * 2 / 9) * 3.4, math.sin(i * math.pi * 2 / 9) * 2.8) * s.z.zwischen(0.8, 1.08)];
    final p = vieleck(ecken), oben = Offset(s.z.zwischen(-0.8, 0), s.z.zwischen(-0.8, -0.1));
    final innen = [for (final e in ecken) Offset.lerp(oben, e, s.z.zwischen(0.42, 0.66))!];
    s.koerper(p, f, h: 0.8, glanz: 0.2, kante: 0);
    for (var i = 0; i < 9; i++) {
      final a = ecken[i], b = ecken[(i + 1) % 9], m = (a + b) / 2, licht = (-m.dx - m.dy) / 6;
      s.c.drawPath(vieleck([a, b, innen[(i + 1) % 9], innen[i]]), Paint()..color = ton(f, licht * 0.34 + s.z.zwischen(-0.12, 0.12)));
      s.c.drawPath(vieleck([innen[i], innen[(i + 1) % 9], oben]), Paint()..color = ton(f, 0.12 + licht * 0.22 + s.z.zwischen(-0.05, 0.12)));
    }
    s.c.save();
    s.c.clipPath(p);
    s.koernung(p, 60, const Color(0x40FFFFFF), const Color(0x66000000), r: 0.07);
    s.linie(Path()..moveTo(innen[5].dx, innen[5].dy)..lineTo(innen[6].dx, innen[6].dy)..lineTo(innen[7].dx, innen[7].dy), ton(f, 0.6).withValues(alpha: 0.6), 0.1);
    s.c.restore();
  }),
  // Verkohlter Rest eines beschriebenen Bogens: oben links noch Papier, zum Rand hin verbrannt.
  'brandrest': Fundstueck(12, 9, (s) {
    final rand = <Offset>[const Offset(-5.4, -3.9), const Offset(1.6, -4.2)];
    // Die Glut frisst kleine Bögen aus dem Blatt.
    const ecke = [Offset(1.6, -4.2), Offset(4.9, -2.6), Offset(4.2, 0.4), Offset(5.4, 2.6), Offset(1.8, 3.4), Offset(-1.4, 4.3), Offset(-3.6, 3), Offset(-5.5, 1.6)];
    for (var i = 0; i + 1 < ecke.length; i++) {
      final a = ecke[i], b = ecke[i + 1], n = Offset(-(b - a).dy, (b - a).dx) / (b - a).distance;
      for (var k = 1; k <= 9; k++) {
        final u = k / 9;
        rand.add(Offset.lerp(a, b, u)! + n * (k == 9 ? 0 : math.sin(u * math.pi) * 0.55 + s.z.zwischen(-0.16, 0.16)));
      }
    }
    final p = vieleck(rand);
    s.schatten(p, h: 0.35);
    s.c.drawPath(p, Paint()..color = const Color(0xFFE2CFA4));
    s.c.save();
    s.c.clipPath(p);
    for (final (breite, farbe, weich) in const [(5.2, Color(0x88A8713A), 1.1), (3.2, Color(0xCC5E371C), 0.7), (1.5, Color(0xFF1C100A), 0.32), (0.7, Color(0xFF0B0706), 0.12)]) {
      s.c.drawPath(
        Path()..addPolygon(rand.sublist(1), false),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = breite
          ..strokeJoin = StrokeJoin.round
          ..color = farbe
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, weich),
      );
    }
    for (var i = 0; i < 6; i++) {
      final y = -2.9 + i * 1.05, zeile = Path()..moveTo(-4.6, y);
      for (var x = -4.6; x < 2.6 - i * 0.5; x += 0.42) {
        zeile.quadraticBezierTo(x + 0.12, y - s.z.zwischen(0.1, 0.42), x + 0.3, y + s.z.zwischen(-0.05, 0.12));
        // Zwischen zwei Wörtern bleibt eine Lücke.
        if (s.z.zwischen(0, 1) < 0.24) zeile.relativeMoveTo(0.3, 0);
      }
      s.linie(zeile, const Color(0xB02A2030), 0.11);
    }
    s.linie(Path()..moveTo(-5.4, -0.4)..lineTo(5, -0.9), const Color(0x33402A14), 0.12);
    s.linie(Path()..moveTo(-5.4, -0.52)..lineTo(5, -1.02), const Color(0x44FFFFFF), 0.1);
    s.c.restore();
    for (var i = 0; i < 7; i++) {
      s.c.drawPath(s.klecks(Offset(s.z.zwischen(3.6, 6.2), s.z.zwischen(-2, 4)), 0.26, 0.18, ecken: 5, unruhe: 0.4, eckig: true), Paint()..color = const Color(0xCC15100E));
    }
  }),
  // Kerzenständer für drei Kerzen, liegend, der Schaft leicht verbogen.
  'leuchter': Fundstueck(32, 17, (s) {
    final f = s.wahl(_messing);
    s.strang(Path()..moveTo(10.4, 0.6)..quadraticBezierTo(2, -0.9, -6.8, 0), f, 1.7, h: 0.8);
    s.strang(Path()..moveTo(-6.4, 0)..cubicTo(-7.6, -6.6, -10.4, -6.4, -12, -6.4), f, 1.05, h: 0.7);
    s.strang(Path()..moveTo(-6.4, 0)..cubicTo(-7.6, 6.6, -10.4, 6.4, -12, 6.4), f, 1.05, h: 0.7);
    s.strang(Path()..moveTo(-6.4, 0)..lineTo(-12, 0), f, 1.05, h: 0.7);
    for (final y in const [-6.4, 0.0, 6.4]) {
      s.metall(eckPfad(Offset(-12.3, y), 0.9, 4.6, 0.4), f);
      s.metall(eckPfad(Offset(-13.9, y), 2.6, 2.3, 0.5), f);
    }
    for (final (x, r) in const [(-1.4, 1.45), (4.6, 1.6)]) {
      s.metall(ovalPfad(Offset(x, x < 0 ? -0.35 : 0), 1.3, r * 2), f, h: 0.3);
    }
    s.metall(Path()..moveTo(9.6, -1.6)..quadraticBezierTo(12.4, -2.4, 13, -6.8)..lineTo(14.6, -6.8)..lineTo(14.6, 7.6)..lineTo(13, 7.6)..quadraticBezierTo(12.4, 3.2, 9.6, 2.4)..close(), f, h: 0.8);
  }),
  // Geburtstagstorte von oben, in der Mitte ein kleiner Ritter aus Marzipan.
  'torte': Fundstueck(27, 27, (s) {
    s.koerper(kreisPfad(Offset.zero, 13.4), const Color(0xFFDADCE0), h: 0.8, glanz: 0.4);
    s.koerper(kreisPfad(Offset.zero, 11.4), s.wahl(const Color(0xFFF4E7D2)), h: 1.3, glanz: 0.4, tief: 0.12);
    for (var i = 0; i < 16; i++) {
      final w = i * math.pi / 8, o = Offset(math.cos(w), math.sin(w)) * 9.9;
      s.koerper(kreisPfad(o, 1.25), i.isEven ? const Color(0xFFFFF8EC) : const Color(0xFFC8505E), h: 0.3, glanz: 0.5);
    }
    s.linie(kreisPfad(Offset.zero, 7.6), const Color(0x99B98A4A), 0.3);
    const marzipan = Color(0xFFDCC58C);
    s.koerper(eckPfad(const Offset(0, 1.6), 4.4, 5.4, 1.2), marzipan, h: 0.7);
    s.koerper(eckPfad(const Offset(0, -2.6), 3.8, 3.8, 1.5), ton(marzipan, -0.08), h: 0.6);
    s.c.drawRect(const Rect.fromLTRB(-1.3, -2.9, 1.3, -2.3), Paint()..color = const Color(0xFF5B4726));
    s.koerper(ovalPfad(const Offset(0.6, -5.2), 1.3, 2.6), const Color(0xFFC8505E), h: 0.4);
    s.koerper(eckPfad(const Offset(3.4, 1.4), 2.4, 3, 0.8), ton(marzipan, -0.16), h: 0.5);
  }),
  // Schraubsicherung aus Porzellan, heil und durchgeschmort.
  'sicherung': Fundstueck(9, 9, (s) => _sicherung(s, heil: true)),
  'sicherung_durch': Fundstueck(9, 9, (s) => _sicherung(s, heil: false)),

  'heissluftpistole': Fundstueck(17, 12, (s) {
    final f = s.wahl(const Color(0xFFC9762B));
    s.strang(Path()..moveTo(3.6, 5.4)..quadraticBezierTo(4.6, 8, 8.4, 7), const Color(0xFF1C1B20), 0.6);
    s.koerper(Path()..moveTo(0.8, 0)..lineTo(4.6, 0)..lineTo(5.2, 5.6)..lineTo(1.8, 5.8)..close(), ton(f, -0.2), h: 0.8);
    s.koerper(eckPfad(const Offset(1.6, -2), 10.6, 4.8, 1.6), f, h: 0.9, glanz: 0.3);
    s.metall(Path()..addRect(const Rect.fromLTRB(-8.2, -3.3, -3.6, -0.7)), _stahl);
    s.hauch(const Offset(-7.6, -2), 1.5, const Color(0x99201410));
    s.c.drawRect(const Rect.fromLTRB(-0.2, -3.2, 2.6, -2.6), Paint()..color = const Color(0x66100804));
    s.c.drawRect(const Rect.fromLTRB(-0.2, -2, 2.6, -1.4), Paint()..color = const Color(0x66100804));
    s.koerper(eckPfad(const Offset(1.1, 1.6), 0.9, 1.9, 0.3), const Color(0xFF1C1B20), h: 0.2);
  }),
  // Offener Briefumschlag, ohne Siegel.
  'kuvert': Fundstueck(15, 13, (s) {
    final f = s.wahl(const Color(0xFFE6D8B8));
    s.papier(vieleck(const [Offset(-7.4, -3.2), Offset(-0.6, -6.6), Offset(0.6, -6.6), Offset(7.4, -3.2)]), ton(f, -0.1), h: 0.25);
    s.papier(eckPfad(const Offset(0, 1.6), 15, 9.8, 0.2), ton(f, -0.22), h: 0.35);
    s.papier(vieleck(const [Offset(-7.5, -3.3), Offset(0, 1.9), Offset(7.5, -3.3), Offset(7.5, 6.5), Offset(-7.5, 6.5)]), f, h: 0.12);
    s.linie(Path()..moveTo(-7.4, 6.4)..lineTo(-1.2, 1.2)..moveTo(7.4, 6.4)..lineTo(1.2, 1.2), ton(f, -0.18), 0.1);
    s.schrift(const Rect.fromLTRB(-4.4, 3, 4.4, 5.2), 2, _tinte);
  }, deckt: true),
  // Schwerer Ring mit flacher, gravierter Platte.
  'siegelring': Fundstueck(5, 5.2, (s) {
    final f = s.wahl(_gold);
    s.metall(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: const Offset(0, 0.6), radius: 1.9))..addOval(Rect.fromCircle(center: const Offset(0, 0.7), radius: 1.3)), f, h: 0.5);
    s.metall(ovalPfad(const Offset(0, -1.1), 3.3, 2.5), f, h: 0.35);
    s.linie(ovalPfad(const Offset(0, -1.1), 2.6, 1.85), ton(f, -0.5), 0.12);
    s.linie(Path()..moveTo(-0.6, -1.7)..lineTo(0.6, -1.7)..lineTo(0.5, -0.9)..lineTo(0, -0.45)..lineTo(-0.5, -0.9)..close()..moveTo(-0.55, -1.2)..lineTo(0.55, -1.2), ton(f, -0.6), 0.14);
    s.hauch(const Offset(-0.9, -1.6), 0.5, const Color(0xCCFFFFFF));
  }),
  // Wie `taschentuch`, aber ohne Monogramm.
  'schnupftuch': Fundstueck(12, 11, (s) => _taschentuch(s, zeichen: false), deckt: true),
  'zimtstange': Fundstueck(13, 3, (s) {
    final f = s.wahl(const Color(0xFF8A4E26));
    s.koerper(eckPfad(Offset.zero, 12.6, 2.2, 0.5), f, h: 0.5, glanz: 0.25, tief: 0.4);
    s.strich(const Offset(-6.2, 0.05), const Offset(6.2, 0.05), ton(f, -0.55), 0.32);
    for (var i = 0; i < 16; i++) {
      final x = s.z.zwischen(-6, 5), y = s.z.zwischen(-0.9, 0.9);
      s.strich(Offset(x, y), Offset(x + s.z.zwischen(0.5, 1.6), y), ton(f, -0.25), 0.08);
    }
    for (final y in const [-0.52, 0.55]) {
      s.linie(Path()..addArc(Rect.fromCircle(center: Offset(6.1, y), radius: 0.42), 0, 5), ton(f, -0.5), 0.14);
    }
  }),
  // Holzscheit, nass und dunkel.
  'scheit': Fundstueck(17, 6, (s) {
    final f = s.wahl(const Color(0xFF5A3D28));
    s.koerper(Path()..moveTo(-7.8, -2.2)..lineTo(6.8, -2.6)..lineTo(7.2, 2.4)..lineTo(-7.6, 2.6)..close(), f, h: 1.1, glanz: 0.2, tief: 0.4);
    for (var i = 0; i < 13; i++) {
      final x = s.z.zwischen(-7, 3), y = s.z.zwischen(-1.9, 2);
      s.linie(Path()..moveTo(x, y)..quadraticBezierTo(x + 1.6, y + 0.25, x + 3.4, y), ton(f, i.isEven ? -0.4 : 0.22), 0.15);
    }
    s.koerper(ovalPfad(const Offset(7, 0), 1.9, 5), const Color(0xFFB08A5A), h: 0);
    for (final g in const [0.75, 0.48, 0.22]) {
      s.linie(ovalPfad(const Offset(7, 0), 1.9 * g, 5 * g), const Color(0x99684628), 0.12);
    }
    for (final (x, y) in const [(-4.0, -1.2), (0.4, 0.8), (3.4, -1.4)]) {
      s.kreis(Offset(x, y), 0.3, const Color(0x99CFE4EC));
    }
  }),
  'splitter': Fundstueck(7, 4, (s) {
    final f = s.wahl(const Color(0xFFD0A66A));
    for (final (x, y, w, l) in const [(-1.6, -0.6, 0.3, 3.4), (0.8, 0.4, -0.2, 4.0), (1.4, -1.1, 0.6, 2.2), (-0.8, 1.2, -0.5, 2.4)]) {
      s.koerper(gedreht(vieleck([Offset(-l / 2, 0), Offset(l * 0.2, -0.24), Offset(l / 2, 0.04), Offset(l * 0.1, 0.22)]), w).shift(Offset(x, y)), f, h: 0.2, kante: 0.05);
    }
    for (var i = 0; i < 14; i++) {
      s.kreis(Offset(s.z.zwischen(-3, 3), s.z.zwischen(-1.7, 1.7)), s.z.zwischen(0.06, 0.18), const Color(0xEEF4F1E8));
    }
  }),
  // Schlüsselanhänger: eine kleine Sonne aus Messing am Ring.
  'sonnenanhaenger': Fundstueck(12, 8, (s) {
    final f = s.wahl(const Color(0xFFE2A93A));
    s.linie(kreisPfad(const Offset(-4.4, 0), 1.5), ton(_messing, 0.1), 0.34);
    s.linie(Path()..moveTo(-2.9, 0)..lineTo(-1.6, 0), ton(_messing, -0.1), 0.3);
    final strahlen = Path();
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, l = i.isEven ? 3.5 : 2.9;
      final aussen = const Offset(1.7, 0) + Offset.fromDirection(w, l);
      final a = const Offset(1.7, 0) + Offset.fromDirection(w - 0.22, 2.1), b = const Offset(1.7, 0) + Offset.fromDirection(w + 0.22, 2.1);
      strahlen
        ..moveTo(a.dx, a.dy)
        ..lineTo(aussen.dx, aussen.dy)
        ..lineTo(b.dx, b.dy)
        ..close();
    }
    s.metall(strahlen, ton(f, -0.08), h: 0.35);
    s.metall(kreisPfad(const Offset(1.7, 0), 2.2), f, h: 0.5);
    s.linie(kreisPfad(const Offset(1.7, 0), 1.75), ton(f, -0.3), 0.12);
    s.hauch(const Offset(1.1, -0.7), 0.7, const Color(0x99FFFFFF));
  }),
  // Eine Bratpfanne, in der Mitte durchgebrochen. Der Stiel ist noch dran.
  'halbe_pfanne': Fundstueck(40, 26, (s) {
    final f = s.wahl(const Color(0xFF3A3B3E));
    s.koerper(eckPfad(const Offset(-12, 0), 15, 3.2, 1.5), ton(f, 0.08), h: 1.0, glanz: 0.35);
    s.kreis(const Offset(-17.6, 0), 0.7, const Color(0xCC10151A));
    Path haelfte(double r, double kante) {
      final p = Path()..moveTo(6 + kante, -r)..arcToPoint(Offset(6 + kante, r), radius: Radius.circular(r), clockwise: false);
      for (final (x, y) in const [(7.4, 0.7), (5.4, 0.42), (8.0, 0.16), (5.6, -0.12), (7.6, -0.4), (5.2, -0.72)]) {
        p.lineTo(x + kante, y * r);
      }
      return p..close();
    }
    s.koerper(haelfte(12, 0), f, h: 1.5, glanz: 0.35, kante: 0.3);
    s.koerper(haelfte(10, -0.2), ton(f, -0.3), h: 0, glanz: 0.2, tief: 0.35);
    s.linie(haelfte(10, -0.2), ton(f, 0.35), 0.16);
    for (var i = 0; i < 16; i++) {
      s.kreis(Offset(s.z.zwischen(-2.5, 4.5), s.z.zwischen(-7, 7)), s.z.zwischen(0.2, 0.75), const Color(0x558A4F2C));
    }
  }, deckt: true),
  'topfdeckel': Fundstueck(36, 36, (s) {
    final f = s.wahl(_kupfer);
    s.metall(kreisPfad(Offset.zero, 17.6), f, h: 1.6);
    s.linie(kreisPfad(Offset.zero, 16), ton(f, -0.35), 0.4);
    s.linie(kreisPfad(const Offset(-0.15, -0.2), 15.5), ton(f, 0.45), 0.2);
    s.koerper(kreisPfad(Offset.zero, 11.6), f, h: 0, glanz: 0.4, tief: 0.3, kante: 0.12);
    s.metall(kreisPfad(Offset.zero, 2.9), _messing, h: 1.2);
    s.hauch(const Offset(-0.9, -1), 1.3, const Color(0xCCFFFFFF));
  }, deckt: true),
  'stecker': Fundstueck(22, 12, (s) {
    final f = s.wahl(const Color(0xFFE8DEC8));
    s.strang(Path()..moveTo(-1.4, 0.4)..cubicTo(-6, 1, -5, 5, -8.4, 4.4)..cubicTo(-11.4, 3.8, -9.6, -2.6, -10.8, -5), f, 0.85, h: 0.4);
    s.koerper(eckPfad(const Offset(1.4, 0), 6, 5, 1.3), f, h: 0.9, glanz: 0.35);
    s.koerper(eckPfad(const Offset(4.9, 0), 1.4, 6, 0.5), ton(f, -0.1), h: 0.7);
    for (final y in const [-1.35, 1.35]) {
      s.metall(eckPfad(Offset(7.3, y), 3.6, 0.75, 0.2), _messing);
    }
    s.linie(Path()..moveTo(-0.4, -1.4)..lineTo(-0.4, 1.4)..moveTo(0.7, -1.4)..lineTo(0.7, 1.4), ton(f, -0.3), 0.18);
    for (final (a, b) in const [(Offset(10, -2.6), Offset(11.2, -3.6)), (Offset(10.3, 0), Offset(11.8, 0)), (Offset(10, 2.6), Offset(11.2, 3.6))]) {
      s.strich(a, b, const Color(0xFFFFE08A), 0.28);
    }
  }),
  // Farbband der Schreibmaschine auf zwei Spulen.
  'farbband': Fundstueck(17, 8, (s) {
    final f = s.wahl(const Color(0xFF4A3A66));
    s.strang(Path()..moveTo(-4.4, 3.3)..quadraticBezierTo(0, 4.6, 4.4, 3.3), f, 0.9, h: 0.2);
    for (final x in const [-4.5, 4.5]) {
      s.metall(kreisPfad(Offset(x, 0), 3.7), _stahl, h: 0.6);
      s.koerper(kreisPfad(Offset(x, 0), 2.9), f, h: 0, glanz: 0.2);
      s.linie(kreisPfad(Offset(x, 0), 2.2), ton(f, 0.25), 0.1);
      s.metall(kreisPfad(Offset(x, 0), 1.1), _stahl, h: 0);
      s.kreis(Offset(x, 0), 0.4, const Color(0xFF17151A));
    }
  }),
  // Ein Stück Pelz, dicht und weich.
  'pelz': Fundstueck(26, 24, (s) {
    final f = s.wahl(const Color(0xFF4E372A));
    final p = s.klecks(Offset.zero, 12.2, 11, ecken: 26, unruhe: 0.12);
    s.koerper(p, f, h: 1.4, kante: 0);
    for (var i = 0; i < 520; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = math.sqrt(s.z.naechste()), o = Offset(math.cos(w) * 11.9 * r, math.sin(w) * 10.8 * r);
      final d = Offset(s.z.zwischen(0.2, 1), s.z.zwischen(1.1, 2.4));
      s.strich(o - d * 0.5, o + d * 0.5, ton(f, s.z.zwischen(-0.45, 0.34)).withValues(alpha: 0.75), 0.17);
    }
  }, deckt: true),
  'sack': Fundstueck(26, 20, (s) {
    final f = s.wahl(const Color(0xFF9A7E55));
    final p = Path()
      ..moveTo(-11.6, -7.6)
      ..cubicTo(-5, -9.6, 5, -9.4, 9.6, -7.4)
      ..cubicTo(12.4, -3, 12.4, 4, 10, 8.4)
      ..cubicTo(4, 10, -5, 9.8, -11.2, 8.2)
      ..cubicTo(-12.8, 3, -12.8, -3, -11.6, -7.6)
      ..close();
    s.koerper(p, f, h: 1.5, tief: 0.4);
    s.c.save();
    s.c.clipPath(p);
    for (var i = -26; i <= 26; i++) {
      s.strich(Offset(i * 0.5, -10), Offset(i * 0.5 + 0.4, 10), const Color(0x22301C08), 0.12);
      s.strich(Offset(-13, i * 0.5), Offset(13, i * 0.5 + 0.2), const Color(0x22FFF0D0), 0.12);
    }
    // Weiche Falten: erst der Schatten, daneben die Kante, die Licht fängt.
    final falten = Path()..moveTo(-9, -4.4)..quadraticBezierTo(-4, -1, -6.4, 6.4)..moveTo(-3, -7)..quadraticBezierTo(-0.6, -2, -2, 2.4)..moveTo(7, -6)..quadraticBezierTo(3.6, 0, 7.6, 5.4);
    for (final (ab, farbe, dicke) in const <(double, Color, double)>[(0, Color(0x55301C08), 1.1), (0.8, Color(0x33FFF0D0), 0.7)]) {
      s.c.drawPath(falten.shift(Offset(ab, 0)), Paint()..style = PaintingStyle.stroke..strokeWidth = dicke..strokeCap = StrokeCap.round..color = farbe..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.45));
    }
    s.c.restore();
    s.strang(Path()..moveTo(-10.4, -6.4)..quadraticBezierTo(0, -8.4, 9.4, -6), const Color(0xFFD9C79A), 0.35, h: 0.15);
  }, deckt: true),
  'muellsack': Fundstueck(24, 23, (s) {
    final f = s.wahl(const Color(0xFF24262D));
    final p = s.klecks(const Offset(0, 1), 11, 10.4, ecken: 13, unruhe: 0.14);
    s.koerper(p, f, h: 1.8, glanz: 0.2);
    s.c.save();
    s.c.clipPath(p);
    for (var i = 0; i < 15; i++) {
      final w = s.z.zwischen(0, math.pi * 2), a = Offset(math.cos(w), math.sin(w)) * 2, b = Offset(math.cos(w), math.sin(w)) * s.z.zwischen(6, 10.6);
      s.linie(Path()..moveTo(a.dx, a.dy - 1)..quadraticBezierTo(a.dx * 2 + s.z.zwischen(-1.5, 1.5), a.dy * 2 + s.z.zwischen(-1.5, 1.5), b.dx, b.dy), i.isEven ? const Color(0x55C8D4E4) : const Color(0x88000000), s.z.zwischen(0.2, 0.55));
    }
    s.c.restore();
    s.koerper(s.klecks(const Offset(0, -0.6), 2.3, 2, ecken: 9, unruhe: 0.25), ton(f, 0.12), h: 0.8, glanz: 0.35);
    s.linie(kreisPfad(const Offset(0, -0.6), 1.2), const Color(0xFFD9C04A), 0.42);
  }, deckt: true),
  'buegel': Fundstueck(24, 12, (s) {
    final f = s.wahl(const Color(0xFFB98A54));
    s.linie(Path()..moveTo(0, -1.8)..lineTo(0, -3.2)..arcToPoint(const Offset(-1.7, -4.4), radius: const Radius.circular(1.5), largeArc: true, clockwise: false), _stahl, 0.4);
    s.strang(Path()..moveTo(-11.2, 4.4)..quadraticBezierTo(-6, 0.2, 0, -1.6)..quadraticBezierTo(6, 0.2, 11.2, 4.4), f, 1.3, h: 0.7);
    s.strang(Path()..moveTo(-10.6, 4.6)..lineTo(10.6, 4.6), f, 0.7, h: 0.6);
  }),
  // Aufgerissener Pappdeckel: links noch die gerade Kante, am Riss schaut die Welle heraus.
  'karton': Fundstueck(20, 15, (s) {
    final f = s.wahl(const Color(0xFFA9804F));
    Path deckel(double vor, double unruhe) {
      final o = <Offset>[const Offset(-9, -6.6), const Offset(4.6, -6.8)];
      const riss = [Offset(4.6, -6.8), Offset(7.6, -3.4), Offset(6.8, 0.4), Offset(8.6, 3.2), Offset(6, 6.6)];
      for (var i = 0; i + 1 < riss.length; i++) {
        for (var k = 1; k <= 7; k++) {
          o.add(Offset.lerp(riss[i], riss[i + 1], k / 7)! + Offset(vor + s.z.zwischen(-unruhe, unruhe), s.z.zwischen(-unruhe, unruhe) * 0.5));
        }
      }
      return vieleck(o..add(const Offset(-9.1, 6.7)));
    }

    final unten = deckel(0.7, 0.26), p = deckel(0, 0.34);
    s.koerper(unten, ton(f, 0.22), h: 0.8, kante: 0);
    s.c.save();
    s.c.clipPath(unten);
    for (var y = -7.0; y < 7.2; y += 0.44) {
      s.strich(Offset(3, y), Offset(10, y), ton(f, -0.45).withValues(alpha: 0.75), 0.17);
    }
    s.c.restore();
    s.koerper(p, f, h: 0.1, kante: 0.1);
    s.c.save();
    s.c.clipPath(p);
    for (var y = -7.0; y < 7.2; y += 0.44) {
      s.strich(Offset(-10, y), Offset(9, y), const Color(0x14301A06), 0.16);
    }
    s.linie(Path()..moveTo(-9.2, -1.5)..lineTo(9, -1.9), const Color(0x66301A06), 0.3);
    s.linie(Path()..moveTo(-9.2, -1.25)..lineTo(9, -1.65), const Color(0x40FFFFFF), 0.16);
    // Ein Streifen Paketband.
    s.c.drawRect(const Rect.fromLTRB(-9.4, 1.6, 9.4, 3.9), Paint()..color = const Color(0x59D9A860));
    s.strich(const Offset(-9.4, 1.66), const Offset(9.4, 1.66), const Color(0x66FFFFFF), 0.1);
    s.koernung(p, 160, const Color(0x1CFFFFFF), const Color(0x2A2A1404), r: 0.09);
    s.c.restore();
  }, deckt: true),
};

void _sicherung(Stift s, {required bool heil}) {
  s.koerper(kreisPfad(Offset.zero, 4.3), s.wahl(const Color(0xFFEDE8DC)), h: 0.8, glanz: 0.4);
  for (var i = 0; i < 12; i++) {
    final w = i * math.pi / 6;
    s.strich(Offset(math.cos(w), math.sin(w)) * 3.5, Offset(math.cos(w), math.sin(w)) * 4.2, const Color(0x55403828), 0.24);
  }
  if (heil) {
    s.metall(kreisPfad(Offset.zero, 1.7), _messing, h: 0.2);
    s.glas(kreisPfad(Offset.zero, 1), const Color(0xFFBFE0D0), h: 0, dichte: 0.5);
    return;
  }
  s.c.save();
  s.c.clipPath(kreisPfad(Offset.zero, 4.3));
  for (final (x, y, r) in const [(0.6, 0.4, 4.4), (-1.2, 1.6, 3.2), (1.8, -1.4, 3.0)]) {
    s.hauch(Offset(x, y), r, const Color(0xF0100B09));
  }
  s.c.restore();
  s.metall(kreisPfad(Offset.zero, 1.7), const Color(0xFF6A4A24), h: 0.2);
  s.kreis(Offset.zero, 1.05, const Color(0xFF0C0807));
  s.linie(Path()..moveTo(-3.4, -1.7)..lineTo(-1.5, -0.6)..lineTo(-0.4, 0.5)..lineTo(1.2, 0.1)..lineTo(3.3, 1.8), const Color(0xFF0C0807), 0.26);
  s.hauch(const Offset(0.2, 0.1), 0.6, const Color(0xCCFF9A3C));
}

/// Zusammengeknülltes Taschentuch, mit oder ohne gesticktes Zeichen.
void _taschentuch(Stift s, {required bool zeichen}) {
  _hingeworfen(s, s.wahl(const Color(0xFFE8E4DA)), 5.9, 5.3);
  if (zeichen) s.linie(Path()..moveTo(1.6, 2)..quadraticBezierTo(2.2, 0.6, 2.8, 2)..quadraticBezierTo(3.3, 3, 2.1, 2.8), const Color(0xFF7A3040), 0.18);
}
