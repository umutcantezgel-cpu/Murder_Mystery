part of 'fundstuecke.dart';

const _graufilz = Color(0xFF77736E), _bronze = Color(0xFF8A6A3E), _blech = Color(0xFF8C9094), _tafel = Color(0xFF23201E);

/// Ein Bart mit Reide, an einem Haken hängend. [o] ist der Haken.
void _haengeschluessel(Stift s, Offset o, Color f) {
  s.metall(Path.from(kreisPfad(o + const Offset(0, 0.9), 0.95))..addPath(kreisPfad(o + const Offset(0, 0.9), 0.5), Offset.zero)..fillType = PathFillType.evenOdd, f, h: 0.3);
  s.metall(eckPfad(o + const Offset(0, 3.4), 0.42, 3.2, 0.1), f, h: 0.3);
  s.metall(eckPfad(o + const Offset(0.55, 4.4), 0.8, 0.95, 0.08), f, h: 0.2);
}

/// Ein Bilderrahmen um die Mitte. Was darin hängt, malt man danach.
void _rahmen(Stift s, double b, double h, Color f, {Color innen = const Color(0xFF3A3029)}) {
  s.koerper(eckPfad(Offset.zero, b, h, 0.2), f, h: 0.8);
  s.linie(eckPfad(Offset.zero, b - 1, h - 1, 0.1), ton(f, 0.45), 0.22);
  s.linie(eckPfad(Offset.zero, b - 2.4, h - 2.4, 0.1), ton(f, -0.45), 0.3);
  s.c.drawRect(Rect.fromCenter(center: Offset.zero, width: b - 2.7, height: h - 2.7), Paint()..color = innen);
}

/// Hut von oben: Krempe, Krone, Band.
void _hut(Stift s, Color f, Color band) {
  final krempe = s.klecks(Offset.zero, 9, 7.6, ecken: 18, unruhe: 0.025);
  s.koerper(krempe, f, h: 0.8);
  for (var i = 1; i < 6; i++) {
    s.linie(ovalPfad(Offset.zero, 18 - i * 1.3, 15.2 - i * 1.1), ton(f, i.isEven ? 0.25 : -0.25).withValues(alpha: 0.55), 0.13);
  }
  s.koerper(ovalPfad(const Offset(0, -0.5), 9.8, 8.4), band, h: 0.6);
  s.koerper(ovalPfad(const Offset(-0.1, -1.1), 9, 7.5), f, h: 0.2, glanz: 0.28);
  for (var i = 1; i < 4; i++) {
    s.linie(ovalPfad(const Offset(-0.1, -1.1), 9 - i * 1.9, 7.5 - i * 1.6), ton(f, i.isEven ? 0.3 : -0.25).withValues(alpha: 0.6), 0.13);
  }
}

/// Was in den langen Kapiteln ins Notizbuch kommt und bisher nur ein gelbes Schild hatte.
final Map<String, Fundstueck> _notizbuch = {
  // Fünf Haken, vier Schlüssel. Der zweite von rechts ist leer.
  'hakenbrett': Fundstueck(20, 11, (s) {
    final f = s.wahl(_holz);
    s.koerper(eckPfad(const Offset(0, -2.6), 19.4, 4.6, 0.4), f, h: 0.7);
    for (final y in const [-3.9, -2.4, -1.3]) {
      s.linie(Path()..moveTo(-9.3, y)..quadraticBezierTo(-2, y + 0.3, 9.3, y - 0.1), ton(f, -0.3).withValues(alpha: 0.5), 0.1);
    }
    for (var i = 0; i < 5; i++) {
      final o = Offset(-7.4 + i * 3.7, -2);
      s.kreis(o + const Offset(0, -0.4), 0.5, ton(_messing, -0.3));
      s.linie(Path()..moveTo(o.dx, o.dy - 0.3)..quadraticBezierTo(o.dx + 0.1, o.dy + 1.1, o.dx + 0.8, o.dy + 0.4), _messing, 0.36);
      if (i != 3) _haengeschluessel(s, o + const Offset(0, 0.3), i.isEven ? _messing : _stahl);
    }
  }),
  'strohhut': Fundstueck(19, 16, (s) => _hut(s, s.wahl(_stroh), const Color(0xFF3A4E7A))),
  // Eine Büste mit Hut und hohem Kragen, die Nase blank gerieben.
  'bueste': Fundstueck(12, 19, (s) {
    final f = s.wahl(_bronze);
    s.koerper(eckPfad(const Offset(0, 7.9), 9, 2.6, 0.3), const Color(0xFF4A443E), h: 0.8);
    s.koerper(eckPfad(const Offset(0, 6), 5, 1.6, 0.2), const Color(0xFF5C554D), h: 0.2);
    s.koerper(Path()..moveTo(-5.4, 5.4)..quadraticBezierTo(-5, 1.8, -1.8, 1.2)..lineTo(1.8, 1.2)..quadraticBezierTo(5, 1.8, 5.4, 5.4)..close(), f, h: 0.4);
    s.koerper(vieleck(const [Offset(-2.3, 2.4), Offset(-2, -0.4), Offset(2, -0.4), Offset(2.3, 2.4), Offset(0, 1.4)]), ton(f, 0.12), h: 0.1);
    s.koerper(ovalPfad(const Offset(0, -2.4), 5.2, 6), f, h: 0.2);
    s.koerper(ovalPfad(const Offset(0, -4.6), 9.4, 2), ton(f, -0.16), h: 0.3);
    s.koerper(Path()..moveTo(-3, -4.7)..lineTo(-2.7, -8)..quadraticBezierTo(0, -9.1, 2.7, -8)..lineTo(3, -4.7)..close(), ton(f, -0.08), h: 0);
    s.linie(Path()..moveTo(-2.9, -5.6)..quadraticBezierTo(0, -4.9, 2.9, -5.6), ton(f, -0.5), 0.5);
    for (final x in const [-1.15, 1.15]) {
      s.linie(Path()..moveTo(x - 0.6, -2.9)..quadraticBezierTo(x, -3.3, x + 0.6, -2.9), ton(f, -0.55), 0.24);
    }
    s.koerper(ovalPfad(const Offset(0, -1.8), 1, 1.7), const Color(0xFFE9C987), h: 0.1, glanz: 0.5);
    s.linie(Path()..moveTo(-1, -0.4)..quadraticBezierTo(0, -0.1, 1, -0.4), ton(f, -0.5), 0.22);
  }),
  // Nur die Nase, aus Bronze. Hinten sitzt ein Schlüsselbart.
  'bronzenase': Fundstueck(10, 8, (s) {
    final f = s.wahl(const Color(0xFFC79A55));
    s.metall(eckPfad(const Offset(3, 0.4), 4.6, 0.9, 0.2), _bronze, h: 0.5);
    s.metall(eckPfad(const Offset(4.4, 1.4), 1.4, 1.8, 0.1), _bronze, h: 0.4);
    s.koerper(Path()..moveTo(-1.4, -3.6)..quadraticBezierTo(0.8, -3.2, 1.2, 2.6)..quadraticBezierTo(-0.6, 4, -3, 3)..quadraticBezierTo(-4.6, 1.8, -3.4, 0.6)..quadraticBezierTo(-2.2, -1, -1.4, -3.6)..close(), f, h: 0.7, glanz: 0.5);
    s.kreis(const Offset(-1.2, 2.7), 0.42, ton(_bronze, -0.6));
    s.hauch(const Offset(-2.4, 0.8), 1.3, const Color(0x99FFF3D0));
  }),
  // Ein kleines geschnitztes Gesicht. Wo die Nase war, ist ein Loch.
  'holzgesicht': Fundstueck(11, 13, (s) {
    final f = s.wahl(_dunkelholz);
    s.koerper(eckPfad(Offset.zero, 10.6, 12.6, 0.6), ton(f, -0.1), h: 0.7);
    s.linie(eckPfad(Offset.zero, 9.4, 11.4, 0.5), ton(f, 0.3), 0.2);
    s.koerper(ovalPfad(const Offset(0, 0.2), 6.6, 8.6), ton(f, 0.22), h: 0.5);
    s.koerper(Path()..moveTo(-3.6, -2)..quadraticBezierTo(-3.2, -5.6, 0, -5.4)..quadraticBezierTo(3.2, -5.6, 3.6, -2)..quadraticBezierTo(0, -4, -3.6, -2)..close(), ton(f, 0.05), h: 0.2);
    for (final x in const [-1.5, 1.5]) {
      s.linie(Path()..moveTo(x - 0.8, -0.9)..quadraticBezierTo(x, -1.4, x + 0.8, -0.9)..quadraticBezierTo(x, -0.5, x - 0.8, -0.9), ton(f, -0.5), 0.2);
    }
    s.kreis(const Offset(0, 0.9), 0.85, const Color(0xFF0E0907));
    s.linie(kreisPfad(const Offset(0, 0.9), 0.9), ton(f, 0.5), 0.14);
    s.linie(Path()..moveTo(-1.3, 2.9)..quadraticBezierTo(0, 3.4, 1.3, 2.9), ton(f, -0.5), 0.26);
  }),
  // Eine schwere graue Schreibmaschine von oben, ein Blatt ist eingespannt.
  'schreibmaschine': Fundstueck(18, 17, (s) {
    final f = s.wahl(const Color(0xFF6D7276));
    s.papier(eckPfad(const Offset(0, -5.6), 9, 5.6, 0.1), const Color(0xFFF2EBDB), h: 0.3);
    s.schrift(const Rect.fromLTRB(-3.6, -7.8, 3.6, -4.4), 3, _druck, gedruckt: true);
    s.koerper(eckPfad(const Offset(0, 2.2), 16.4, 11.6, 1.4), f, h: 1);
    s.koerper(eckPfad(const Offset(0, -2.8), 17.4, 2, 0.9), const Color(0xFF2C2B2C), h: 0.5);
    for (final x in const [-8.7, 8.7]) {
      s.metall(eckPfad(Offset(x, -2.8), 1, 1.5, 0.3), _stahl, h: 0.2);
    }
    s.koerper(eckPfad(const Offset(0, -0.4), 7.4, 1.8, 0.8), ton(f, -0.45), h: 0);
    for (var r = 0; r < 4; r++) {
      for (var i = 0; i < 9; i++) {
        final o = Offset(-6.1 + i * 1.45 + (r.isOdd ? 0.5 : 0), 2 + r * 1.5);
        if (o.dx > 6.6) continue;
        s.kreis(o + const Offset(0.1, 0.16), 0.58, const Color(0x66000000));
        s.kreis(o, 0.54, _stahl);
        s.kreis(o, 0.42, const Color(0xFF26231F));
        s.kreis(o, 0.13, const Color(0xFFE9E2D0));
      }
    }
    s.koerper(eckPfad(const Offset(0, 7.6), 8, 0.8, 0.4), const Color(0xFF2C2B2C), h: 0.1);
  }),
  // Messing unter rosa Lack, mit einer Delle.
  'flamingo': Fundstueck(12, 19, (s) {
    final f = s.wahl(const Color(0xFFE58AA0));
    s.koerper(ovalPfad(const Offset(0.4, 8), 8.6, 3), _bronze, h: 0.7, glanz: 0.35);
    s.strang(Path()..moveTo(0.2, 1.8)..lineTo(-0.3, 7.6), ton(f, -0.2), 0.5);
    s.strang(Path()..moveTo(1.2, 1.8)..lineTo(2.6, 4.4)..lineTo(0.6, 5.2), ton(f, -0.2), 0.5);
    s.koerper(Path()..moveTo(-3.4, -0.6)..quadraticBezierTo(-1.6, -3.4, 2.4, -2.2)..quadraticBezierTo(5.8, -1.2, 5.6, 1.4)..quadraticBezierTo(2.2, 3.6, -1.2, 2.4)..quadraticBezierTo(-3.6, 1.4, -3.4, -0.6)..close(), f, h: 0.6, glanz: 0.35);
    s.linie(Path()..moveTo(-0.4, -0.6)..quadraticBezierTo(2.6, -0.8, 4.6, 1), ton(f, -0.3), 0.24);
    s.linie(Path()..moveTo(-0.6, 0.6)..quadraticBezierTo(1.6, 0.8, 3.4, 1.9), ton(f, -0.3), 0.2);
    s.strang(Path()..moveTo(-2.8, -0.4)..cubicTo(-5.6, -3, -0.8, -4.6, -2, -7)..quadraticBezierTo(-2.6, -8.2, -3.9, -7.6), f, 1.15, h: 0.5);
    s.koerper(ovalPfad(const Offset(-3.6, -7.5), 2.2, 1.7), f, h: 0.2);
    s.koerper(Path()..moveTo(-4.4, -7.9)..quadraticBezierTo(-6.2, -7.4, -5.6, -5.6)..quadraticBezierTo(-4.8, -6.2, -4.1, -6.8)..close(), const Color(0xFF2A2324), h: 0.2);
    s.kreis(const Offset(-3.5, -7.8), 0.2, const Color(0xFF1A1414));
    s.hauch(const Offset(2.8, 0.2), 1.2, const Color(0x99502030));
  }),
  'koffer': Fundstueck(19, 15, (s) {
    final f = s.wahl(const Color(0xFF8A5A34));
    s.strang(Path()..moveTo(-2.6, -5.4)..quadraticBezierTo(-2.4, -7.2, 0, -7.2)..quadraticBezierTo(2.4, -7.2, 2.6, -5.4), ton(f, -0.4), 0.8);
    s.koerper(eckPfad(const Offset(0, 1), 18, 12.4, 1), f, h: 1);
    for (final x in const [-5.6, 5.6]) {
      s.koerper(eckPfad(Offset(x, 1), 1.5, 12.4, 0.1), ton(f, -0.3), h: 0.15);
      s.metall(eckPfad(Offset(x, -2.6), 1.9, 1.5, 0.2), _messing, h: 0.2);
    }
    s.linie(Path()..moveTo(-9, -1.8)..lineTo(9, -1.8), ton(f, -0.5), 0.26);
    for (final (x, y) in const [(-8.2, -4.4), (8.2, -4.4), (-8.2, 6.4), (8.2, 6.4)]) {
      s.koerper(eckPfad(Offset(x, y), 1.8, 1.8, 0.7), ton(f, -0.42), h: 0.1);
    }
    s.metall(eckPfad(const Offset(0, -1.8), 1.8, 1.3, 0.2), _messing, h: 0.2);
  }, deckt: true),
  // Eine Serviette, zum Schwan gefaltet.
  'serviettenschwan': Fundstueck(14, 13, (s) {
    final f = s.wahl(const Color(0xFFF4F0E8));
    s.koerper(vieleck(const [Offset(6.6, -3.6), Offset(4.4, 5.6), Offset(-4.8, 5.8), Offset(-3, 0.4)]), ton(f, -0.1), h: 0.8);
    s.koerper(vieleck(const [Offset(6, -5), Offset(5, 3.8), Offset(-2.4, 3.6)]), f, h: 0.3);
    s.koerper(vieleck(const [Offset(4, -5.4), Offset(3.8, 2.4), Offset(-1.6, 2.2)]), ton(f, 0.3), h: 0.3);
    s.koerper(vieleck(const [Offset(-4.8, 5.8), Offset(-5.8, 0), Offset(-3.4, -5.2), Offset(-2.4, -4.8), Offset(-4, 0), Offset(-1.6, 4.6)]), ton(f, 0.2), h: 0.4);
    s.koerper(vieleck(const [Offset(-3.6, -5.6), Offset(-2, -5), Offset(-5.8, -2.8)]), f, h: 0.3);
    s.strich(const Offset(-3.6, -4.6), const Offset(-4.2, 4.6), ton(f, -0.3), 0.12);
  }),
  // Ein kleiner Theaterscheinwerfer aus schwarzem Blech, mit Messingring.
  'scheinwerfer': Fundstueck(16, 14, (s) {
    final f = s.wahl(const Color(0xFF2B2A2C));
    s.linie(Path()..moveTo(-3.6, -5.2)..quadraticBezierTo(0.4, -8.4, 3.6, -4.6), _stahl, 0.6);
    s.koerper(Path()..moveTo(-7.4, -2.6)..lineTo(-1.4, -4.6)..lineTo(4.6, -5)..lineTo(4.6, 5)..lineTo(-1.4, 4.6)..lineTo(-7.4, 2.6)..close(), f, h: 0.9, glanz: 0.3);
    for (final x in const [-5.6, -4.2, -2.8]) {
      s.linie(Path()..moveTo(x, -2.4)..lineTo(x, 2.4), ton(f, -0.6), 0.36);
    }
    s.metall(ovalPfad(const Offset(5, 0), 4.6, 10.6), _messing, h: 0.4);
    s.koerper(ovalPfad(const Offset(5.3, 0), 3.4, 8.6), const Color(0xFFD9E4E4), h: 0);
    for (var i = 1; i < 4; i++) {
      s.linie(ovalPfad(const Offset(5.3, 0), 3.4 - i * 0.8, 8.6 - i * 2), const Color(0x66506064), 0.14);
    }
    s.hauch(const Offset(4.7, -2), 1.3, const Color(0xCCFFFFFF));
    s.kreis(const Offset(0.8, -4), 0.55, _stahl);
  }),
  // Ein Brieföffner, blank und schwer, mit verziertem Griff.
  'oeffner': Fundstueck(18, 4.4, (s) {
    final f = s.wahl(_silber);
    s.metall(Path()..moveTo(-1.6, -0.9)..quadraticBezierTo(5, -1, 8.8, 0)..quadraticBezierTo(5, 1, -1.6, 0.9)..close(), f, h: 0.5);
    s.strich(const Offset(-1.2, 0), const Offset(7.6, 0), ton(f, -0.35), 0.12);
    s.metall(eckPfad(const Offset(-1.8, 0), 0.9, 3.8, 0.4), _gold, h: 0.4);
    s.metall(Path()..moveTo(-2.2, -0.7)..quadraticBezierTo(-4.6, -1.7, -7, -0.8)..quadraticBezierTo(-8.8, 0, -7, 0.8)..quadraticBezierTo(-4.6, 1.7, -2.2, 0.7)..close(), _gold, h: 0.5);
    for (final x in const [-3.2, -4.4, -5.6]) {
      s.linie(Path()..moveTo(x, -1)..quadraticBezierTo(x - 0.6, 0, x, 1), ton(_gold, -0.45), 0.2);
    }
    s.kreis(const Offset(-7.4, 0), 0.5, _rot);
  }),
  'akkordeon': Fundstueck(19, 13, (s) {
    final f = s.wahl(const Color(0xFF7E1F2B));
    s.koerper(eckPfad(const Offset(0.4, 0), 9.6, 11, 0.2), const Color(0xFF241A1A), h: 0.8);
    for (var x = -3.8; x < 5; x += 1.1) {
      s.koerper(eckPfad(Offset(x, 0), 0.7, 11.2, 0.2), const Color(0xFF4A3432), h: 0.1);
      s.strich(Offset(x - 0.3, -5.4), Offset(x - 0.3, 5.4), const Color(0x99D9A93C), 0.1);
    }
    s.koerper(eckPfad(const Offset(-6.6, 0), 5.2, 12.4, 0.9), f, h: 0.9, glanz: 0.35);
    s.koerper(eckPfad(const Offset(7, 0), 4.4, 12.4, 0.9), f, h: 0.9, glanz: 0.35);
    s.koerper(eckPfad(const Offset(-7.6, 0), 2.6, 11.2, 0.1), const Color(0xFFF3EFE2), h: 0.1);
    for (var i = 0; i < 9; i++) {
      final y = -4.8 + i * 1.2;
      s.strich(Offset(-8.8, y + 0.6), Offset(-6.4, y + 0.6), const Color(0xFF6A6458), 0.08);
      if (i % 7 != 2 && i % 7 != 6) s.koerper(eckPfad(Offset(-6.9, y + 0.6), 1.4, 0.6, 0.1), const Color(0xFF1C1918), h: 0.1);
    }
    for (var i = 0; i < 12; i++) {
      s.kreis(Offset(6.2 + (i % 3) * 0.9, -4 + (i ~/ 3) * 2.5), 0.32, const Color(0xFFF3EFE2));
    }
  }),
  // Eine alte Schirmmütze mit Anker oder Posthorn, je nach Haus.
  'schirmmuetze': Fundstueck(16, 13, (s) {
    final f = s.wahl(const Color(0xFF26304A));
    s.koerper(Path()..moveTo(-6.4, 2.6)..quadraticBezierTo(0, 7.6, 6.4, 2.6)..quadraticBezierTo(4, 6.4, 0, 6.5)..quadraticBezierTo(-4, 6.4, -6.4, 2.6)..close(), const Color(0xFF15130F), h: 0.7, glanz: 0.5);
    s.koerper(ovalPfad(const Offset(0, -1.2), 15, 10.4), f, h: 0.9);
    s.linie(ovalPfad(const Offset(0, -1.6), 12.4, 7.8), ton(f, 0.35).withValues(alpha: 0.6), 0.14);
    s.koerper(Path()..moveTo(-6.8, 0.8)..quadraticBezierTo(0, 5.4, 6.8, 0.8)..lineTo(6.5, 2.8)..quadraticBezierTo(0, 7, -6.5, 2.8)..close(), ton(f, -0.4), h: 0.15);
    s.strang(Path()..moveTo(-6, 2.6)..quadraticBezierTo(0, 6.6, 6, 2.6), _gold, 0.34, h: 0.1);
    s.metall(kreisPfad(const Offset(0, 2.7), 0.95), _gold, h: 0.2);
    for (final x in const [-6.1, 6.1]) {
      s.metall(kreisPfad(Offset(x, 2.5), 0.42), _gold, h: 0.1);
    }
  }),
  // Eine Krone aus Blech, ein bisschen zu groß.
  'krone': Fundstueck(14, 11, (s) {
    final f = s.wahl(_gold);
    s.koerper(ovalPfad(const Offset(0, 2.6), 12.4, 4.6), ton(f, -0.5), h: 0.7);
    s.metall(Path()..moveTo(-6.4, 3)..lineTo(-6.8, -3.4)..lineTo(-3.6, 0.2)..lineTo(-2.2, -4.8)..lineTo(0, -0.2)..lineTo(2.2, -4.8)..lineTo(3.6, 0.2)..lineTo(6.8, -3.4)..lineTo(6.4, 3)..quadraticBezierTo(0, 6.4, -6.4, 3)..close(), f, h: 0.5);
    s.linie(Path()..moveTo(-6.3, 1.8)..quadraticBezierTo(0, 5.2, 6.3, 1.8), ton(f, -0.4), 0.18);
    for (final (x, y) in const [(-6.8, -3.7), (-2.2, -5.0), (2.2, -5.0), (6.8, -3.7)]) {
      s.kreis(Offset(x, y), 0.55, ton(f, 0.4));
    }
    for (final (x, y, c) in const [(-3.8, 3.3, _rot), (0.0, 4.0, _blau), (3.8, 3.3, _gruen)]) {
      s.koerper(kreisPfad(Offset(x, y), 0.62), c, h: 0.1, glanz: 0.6);
    }
  }),
  // Eine kleine Grubenlampe: Haken, Korb, Glas, Topf.
  'grubenlampe': Fundstueck(8, 18, (s) {
    final f = s.wahl(_messing);
    s.linie(Path()..moveTo(-1.3, -8.4)..quadraticBezierTo(1.4, -10, 1.3, -7.6)..quadraticBezierTo(1.2, -6.8, 0, -6.4), _stahl, 0.42);
    s.metall(Path()..moveTo(-2.6, -4.4)..lineTo(-1.7, -6.3)..lineTo(1.7, -6.3)..lineTo(2.6, -4.4)..close(), f, h: 0.5);
    s.koerper(eckPfad(const Offset(0, -1.8), 4.6, 5, 0.3), const Color(0xFF3B342B), h: 0.5);
    for (var x = -1.8; x < 2; x += 0.6) {
      s.strich(Offset(x, -4), Offset(x, 0.4), const Color(0xAAB9A77A), 0.1);
    }
    s.metall(eckPfad(const Offset(0, 0.9), 6, 0.9, 0.3), f, h: 0.3);
    s.glas(eckPfad(const Offset(0, 3.1), 5, 3.6, 0.5), const Color(0xFFE8D9A6), dichte: 0.4);
    s.koerper(Path()..moveTo(-0.6, 4.4)..quadraticBezierTo(-0.7, 3, 0, 2)..quadraticBezierTo(0.7, 3, 0.6, 4.4)..close(), const Color(0xFFF7C04A), h: 0, kante: 0);
    s.metall(eckPfad(const Offset(0, 6.9), 6.4, 3.8, 0.5), f, h: 0.6);
    s.linie(Path()..moveTo(-3, 6)..lineTo(3, 6), ton(f, -0.4), 0.18);
  }),
  'grubenhelm': Fundstueck(16, 12, (s) {
    final f = s.wahl(const Color(0xFFC9B48A));
    s.koerper(ovalPfad(const Offset(0, 2.4), 15.4, 6.6), ton(f, -0.2), h: 0.8);
    s.koerper(Path()..moveTo(-6, 2.6)..quadraticBezierTo(-6, -5.4, 0, -5.6)..quadraticBezierTo(6, -5.4, 6, 2.6)..quadraticBezierTo(0, 5, -6, 2.6)..close(), f, h: 0.3, glanz: 0.35);
    s.linie(Path()..moveTo(0, -5.5)..quadraticBezierTo(0.5, -1, 0, 3.6), ton(f, -0.3), 0.4);
    s.metall(kreisPfad(const Offset(0, -0.6), 2), _stahl, h: 0.5);
    s.kreis(const Offset(0, -0.6), 1.5, const Color(0xFFF5E6B0));
    s.hauch(const Offset(-0.4, -1), 1.1, const Color(0xFFFFFFFF));
  }),
  'thermometer': Fundstueck(7, 18, (s) {
    final f = s.wahl(const Color(0xFFF1EAD6));
    s.koerper(eckPfad(Offset.zero, 6.4, 17.4, 1.4), _holz, h: 0.7);
    s.koerper(eckPfad(const Offset(0, -0.2), 4.8, 15.4, 0.8), f, h: 0.1);
    for (var i = 0; i < 21; i++) {
      final y = 4.4 - i * 0.56, l = i % 5 == 0 ? 1.3 : 0.75;
      s.strich(Offset(-0.9 - l, y), Offset(-0.9, y), _druck, 0.1);
      s.strich(Offset(0.9, y), Offset(0.9 + l, y), _druck, 0.1);
    }
    s.glas(eckPfad(const Offset(0, -1), 0.9, 12.4, 0.4), const Color(0xFFD8E0E0), dichte: 0.5);
    s.strich(const Offset(0, 5.4), const Offset(0, -3.4), const Color(0xFFC22B33), 0.42);
    s.koerper(kreisPfad(const Offset(0, 5.8), 0.95), const Color(0xFFC22B33), h: 0.1, glanz: 0.6);
  }),
  'batterie': Fundstueck(9, 14, (s) {
    final f = s.wahl(const Color(0xFF3E5A76));
    s.koerper(eckPfad(const Offset(0, 1.2), 8.4, 11, 0.5), f, h: 0.8);
    s.koerper(eckPfad(const Offset(0, 2), 8.4, 4.6, 0.1), const Color(0xFFD9B65A), h: 0);
    s.linie(Path()..moveTo(0.6, 0.2)..lineTo(-0.9, 2.3)..lineTo(0.5, 2.1)..lineTo(-0.5, 3.9), _tafel, 0.4);
    s.metall(eckPfad(const Offset(-2.2, -5.4), 1.1, 2.6, 0.2), _messing, h: 0.3);
    s.metall(Path()..moveTo(1.2, -4.4)..lineTo(1.4, -6.6)..lineTo(3.4, -6.2)..lineTo(3.2, -4.4)..close(), _messing, h: 0.3);
    s.strang(Path()..moveTo(-2.2, -6.2)..cubicTo(-3.4, -8, -5, -5.6, -4.3, -3.4), _rot, 0.36);
  }),
  'trichter': Fundstueck(15, 12, (s) {
    final f = s.wahl(_blech);
    s.metall(Path()..moveTo(-7, -4.6)..quadraticBezierTo(-1.6, -2.4, 1.6, -0.9)..lineTo(7, -0.7)..lineTo(7, 0.7)..lineTo(1.6, 0.9)..quadraticBezierTo(-1.6, 2.4, -7, 4.6)..close(), f, h: 0.8);
    s.koerper(ovalPfad(const Offset(-7, 0), 2.6, 9.6), ton(f, -0.45), h: 0);
    s.linie(ovalPfad(const Offset(-7, 0), 2.6, 9.6), ton(f, 0.55), 0.3);
    s.linie(Path()..moveTo(1.6, -0.9)..quadraticBezierTo(2, 0, 1.6, 0.9), ton(f, -0.4), 0.2);
  }),
  // Eine Handkurbel. Der Holzgriff ist an zwei Stellen blank.
  'kurbel': Fundstueck(16, 11, (s) {
    s.metall(eckPfad(const Offset(-1.6, 2.8), 10.4, 1.5, 0.7), _stahl, h: 0.6);
    s.metall(kreisPfad(const Offset(-6.4, 2.8), 1.7), _stahl, h: 0.5);
    s.kreis(const Offset(-6.4, 2.8), 0.75, _tafel);
    s.metall(eckPfad(const Offset(3.4, 0.6), 1.1, 5.2, 0.4), _stahl, h: 0.5);
    final f = s.wahl(_holz);
    s.koerper(gedreht(Path()..moveTo(-3.8, -1)..quadraticBezierTo(0, -1.9, 3.8, -1.1)..quadraticBezierTo(4.6, 0, 3.8, 1.1)..quadraticBezierTo(0, 1.9, -3.8, 1)..close(), 0, const Offset(3.4, -3)), f, h: 0.7, glanz: 0.3);
    s.hauch(const Offset(2, -3.4), 1.2, const Color(0x99F1D9A8));
    s.hauch(const Offset(5.4, -3.3), 1.1, const Color(0x99F1D9A8));
  }),
  'spieluhr': Fundstueck(17, 12, (s) {
    final f = s.wahl(const Color(0xFF7A3B2A));
    s.koerper(eckPfad(const Offset(0, 1.4), 13, 9, 0.5), f, h: 0.9, glanz: 0.3);
    s.koerper(eckPfad(const Offset(0, 1.4), 11.2, 7.2, 0.2), const Color(0xFF2A1712), h: 0);
    s.metall(eckPfad(const Offset(-1.6, 0.4), 6.4, 2.6, 1.1), _messing, h: 0.4);
    for (var i = 0; i < 26; i++) {
      s.kreis(Offset(-4.4 + s.z.zwischen(0, 5.6), -0.6 + s.z.zwischen(0, 2)), 0.13, ton(_messing, -0.5));
    }
    s.metall(eckPfad(const Offset(-1.6, 3.4), 6.4, 1.8, 0.1), _silber, h: 0.3);
    for (var x = -4.5; x < 1.6; x += 0.45) {
      s.strich(Offset(x, 2.5), Offset(x, 3.7), const Color(0xFF50555A), 0.09);
    }
    s.metall(kreisPfad(const Offset(3.6, 1.2), 1.5), _messing, h: 0.3);
    s.kreis(const Offset(3.6, 1.2), 0.4, _tafel);
    // Der Schlüssel zum Aufziehen steckt an der Seite.
    s.metall(eckPfad(const Offset(7.2, 1.4), 1.6, 0.5, 0.1), _messing, h: 0.3);
    for (final y in const [0.5, 2.3]) {
      s.metall(ovalPfad(Offset(8.4, y), 1.5, 1.7), _messing, h: 0.3);
    }
  }),
  // Eine lange Bratgabel. An einem Zinken klebt gelber Lack.
  'bratgabel': Fundstueck(20, 5, (s) {
    s.koerper(eckPfad(const Offset(-6.8, 0), 6, 1.8, 0.8), s.wahl(_dunkelholz), h: 0.5);
    s.metall(eckPfad(const Offset(0.4, 0), 9, 0.7, 0.3), _stahl, h: 0.5);
    for (final v in const [-1.0, 1.0]) {
      s.metall(Path()..moveTo(4.4, 0.3 * v)..quadraticBezierTo(5, 1.7 * v, 6.4, 1.6 * v)..lineTo(9.6, 1.2 * v)..lineTo(6.4, 0.95 * v)..quadraticBezierTo(5.6, 0.9 * v, 5.4, -0.2 * v)..close(), _stahl, h: 0.4);
    }
    s.koerper(eckPfad(const Offset(8.3, -1.3), 1.9, 0.6, 0.3), const Color(0xFFF0C22C), h: 0.1);
  }),
  'schraubenschluessel': Fundstueck(19, 6, (s) {
    final f = s.wahl(_stahl);
    s.metall(eckPfad(Offset.zero, 12, 1.9, 0.6), f, h: 0.6);
    s.metall(Path()..moveTo(5, -1)..quadraticBezierTo(5.6, -2.8, 8.4, -2.6)..lineTo(9, -1)..lineTo(6.9, -0.9)..lineTo(6.9, 0.9)..lineTo(9, 1)..lineTo(8.4, 2.6)..quadraticBezierTo(5.6, 2.8, 5, 1)..close(), f, h: 0.6);
    s.metall(Path.from(kreisPfad(const Offset(-7, 0), 2.3))..addPath(vieleck([for (var i = 0; i < 6; i++) const Offset(-7, 0) + Offset.fromDirection(i * math.pi / 3, 1.25)]), Offset.zero)..fillType = PathFillType.evenOdd, f, h: 0.6);
    s.strich(const Offset(-3.6, 0), const Offset(3.6, 0), ton(f, -0.3), 0.3);
  }),
  // Eine Büchse der Rohrpost: Messing, an beiden Enden Filz.
  'rohrpostbuechse': Fundstueck(18, 7, (s) {
    final f = s.wahl(_messing);
    s.metall(eckPfad(Offset.zero, 14, 4.8, 0.6), f, h: 0.8);
    for (final x in const [-7.4, 7.4]) {
      s.koerper(eckPfad(Offset(x, 0), 2, 6, 0.6), _graufilz, h: 0.6);
    }
    s.koerper(eckPfad(const Offset(0, 0), 5.4, 3, 0.2), _papierton, h: 0.1);
    s.schrift(const Rect.fromLTRB(-2.2, -1.1, 2.2, 1.2), 2, _tinte);
    for (final x in const [-5, 5]) {
      s.linie(Path()..moveTo(x.toDouble(), -2.3)..lineTo(x.toDouble(), 2.3), ton(f, -0.45), 0.24);
    }
  }),
  // Eine Laterne aus Papier und Pappe, an einem Stock.
  'papierlaterne': Fundstueck(13, 18, (s) {
    final f = s.wahl(const Color(0xFFE0702C));
    s.koerper(gedreht(eckPfad(Offset.zero, 0.8, 9, 0.3), 0.9, const Offset(3.4, -5.6)), _holz, h: 0.5);
    s.linie(Path()..moveTo(-3.4, -2.6)..quadraticBezierTo(0, -5.8, 3.4, -2.6), _stahl, 0.24);
    s.koerper(eckPfad(const Offset(0, 3), 8.6, 10.6, 1.6), f, h: 0.9, glanz: 0.3);
    s.hauch(const Offset(0, 3.2), 4.4, const Color(0xBBFFE9A0));
    for (final x in const [-2.4, 2.4]) {
      s.linie(Path()..moveTo(x.toDouble(), -1.6)..quadraticBezierTo(x * 1.5, 3, x.toDouble(), 7.6), ton(f, -0.4), 0.2);
    }
    s.koerper(eckPfad(const Offset(0, -2.1), 8, 1.3, 0.3), _tafel, h: 0.1);
    s.koerper(eckPfad(const Offset(0, 8.1), 8, 1.3, 0.3), _tafel, h: 0.1);
  }),
  'kuchenstueck': Fundstueck(14, 12, (s) {
    final f = s.wahl(const Color(0xFFE7B96B));
    s.koerper(ovalPfad(const Offset(0, 1), 13.6, 10), const Color(0xFFEFEAE0), h: 0.7);
    s.linie(ovalPfad(const Offset(0, 1), 10.6, 7.6), const Color(0xFFB9C2CC), 0.2);
    s.koerper(vieleck(const [Offset(-4.6, 1), Offset(4.4, -1.2), Offset(4.4, 1.6), Offset(-4.6, 3.8)]), f, h: 0.5);
    s.strich(const Offset(-4.5, 2.4), const Offset(4.4, 0.2), _rot, 0.5);
    s.koerper(vieleck(const [Offset(-4.6, 1), Offset(4.4, -1.2), Offset(2.2, -4.2)]), const Color(0xFFFBF3E4), h: 0.1);
    s.koerper(kreisPfad(const Offset(2, -2.6), 0.85), _rot, h: 0.2, glanz: 0.6);
    for (final o in const [Offset(-5.2, 5), Offset(-3, 5.2), Offset(5.2, 3.2)]) {
      s.kreis(o, 0.22, ton(f, -0.2));
    }
  }),
  'schwimmweste': Fundstueck(13, 15, (s) {
    final f = s.wahl(const Color(0xFFE8622C));
    s.koerper(Path()..moveTo(-2, -6.8)..lineTo(-5.6, -5.8)..lineTo(-5.4, -1.6)..lineTo(-6, 6.8)..lineTo(6, 6.8)..lineTo(5.4, -1.6)..lineTo(5.6, -5.8)..lineTo(2, -6.8)..quadraticBezierTo(1.8, -3, 0, -2)..quadraticBezierTo(-1.8, -3, -2, -6.8)..close(), f, h: 0.9, glanz: 0.3);
    s.strich(const Offset(0, -2), const Offset(0, 6.8), ton(f, -0.45), 0.3);
    for (final y in const [0.4, 4.0]) {
      s.koerper(eckPfad(Offset(0, y), 11.6, 1.1, 0.1), const Color(0xFF26304A), h: 0.1);
      s.koerper(eckPfad(Offset(0, y), 2, 1.6, 0.3), _tafel, h: 0.2);
    }
    for (final x in const [-3.8, 3.8]) {
      s.koerper(eckPfad(Offset(x, -3.2), 1.8, 0.8, 0.1), const Color(0xFFE6EAEA), h: 0);
    }
    s.papier(gedreht(s.blatt(2.8, 1.8), 0.3, const Offset(3.4, 6)), _papierton);
  }),
  // Eine gefaltete Decke. Auch Handtücher liegen so da.
  'decke': Fundstueck(17, 13, (s) {
    final f = s.wahl(const Color(0xFF8A4B46));
    for (var i = 3; i >= 0; i--) {
      s.koerper(eckPfad(Offset(0, 1.6 + i * 0.95), 16 - i * 0.2, 9, 1), ton(f, i.isEven ? -0.05 : -0.22), h: i == 3 ? 0.9 : 0.15);
    }
    s.koerper(eckPfad(const Offset(0, -0.4), 15.8, 9.6, 1), f, h: 0.2);
    for (final x in const [-5.4, -4.2, 4.2, 5.4]) {
      s.strich(Offset(x, -5), Offset(x, 4.2), ton(f, 0.5).withValues(alpha: 0.75), 0.34);
    }
    s.koernung(eckPfad(const Offset(0, -0.4), 15.4, 9.2, 1), 160, ton(f, 0.35).withValues(alpha: 0.4), ton(f, -0.4).withValues(alpha: 0.4));
  }, deckt: true),
  // Eine kleine graue Eule aus Filz, die Augen sind zwei Knöpfe.
  'filzeule': Fundstueck(10, 12, (s) {
    final f = s.wahl(_graufilz);
    s.koerper(Path()..moveTo(-3.8, -5.2)..lineTo(-1.8, -4.2)..lineTo(1.8, -4.2)..lineTo(3.8, -5.2)..quadraticBezierTo(5.2, 0, 3.8, 4)..quadraticBezierTo(0, 6.6, -3.8, 4)..quadraticBezierTo(-5.2, 0, -3.8, -5.2)..close(), f, h: 0.7);
    s.koerper(ovalPfad(const Offset(0, 2.4), 4.8, 5.4), ton(f, 0.35), h: 0.1);
    for (final v in const [-1.0, 1.0]) {
      s.koerper(kreisPfad(Offset(v * 1.75, -1.9), 1.55), ton(f, 0.5), h: 0.1);
      s.koerper(kreisPfad(Offset(v * 1.75, -1.9), 1), v < 0 ? const Color(0xFF3B2A20) : _blau, h: 0.2, glanz: 0.5);
      for (final o in const [Offset(-0.3, 0), Offset(0.3, 0)]) {
        s.kreis(Offset(v * 1.75, -1.9) + o, 0.16, const Color(0xFFEDE3CC));
      }
      s.linie(Path()..moveTo(v * 4, -0.6)..quadraticBezierTo(v * 4.2, 2.4, v * 2.9, 4), ton(f, -0.4), 0.24);
    }
    s.koerper(vieleck(const [Offset(-0.6, -0.9), Offset(0.6, -0.9), Offset(0, 0.5)]), _messing, h: 0.1);
    s.koernung(ovalPfad(Offset.zero, 8, 9.6), 90, ton(f, 0.5).withValues(alpha: 0.4), ton(f, -0.4).withValues(alpha: 0.4), r: 0.06);
  }),
  // Ein Igel mit sieben Stacheln, mit Filzstift gemalt.
  'igelbild': Fundstueck(12, 10, (s) {
    s.papier(s.blatt(11.6, 9.4), s.wahl(const Color(0xFFF6F0DF)));
    const t = Color(0xFF2B3A6A);
    s.linie(Path()..moveTo(-4.4, 1.8)..quadraticBezierTo(-3.6, 0, -2.4, -0.4)..quadraticBezierTo(0.6, -3.4, 3.6, 0)..quadraticBezierTo(4.2, 1.4, 3.6, 2.2)..lineTo(-4.4, 2.2)..close(), t, 0.3);
    for (var i = 0; i < 7; i++) {
      final w = -2.75 + i * 0.4;
      s.strich(const Offset(0.8, 1) + Offset.fromDirection(w, 2.6), const Offset(0.8, 1) + Offset.fromDirection(w, 4), t, 0.28);
    }
    s.kreis(const Offset(-4.4, 1.9), 0.36, t);
    s.kreis(const Offset(-2.9, 0.9), 0.24, t);
    for (final x in const [-1.8, 0.2, 2.4]) {
      s.strich(Offset(x, 2.2), Offset(x - 0.1, 3), t, 0.26);
    }
  }, deckt: true),
  // Himmelblaues Papier, aus dem lauter Sterne fehlen.
  'sternpapier': Fundstueck(15, 12, (s) {
    final f = s.wahl(const Color(0xFF7FB4DC));
    final p = s.blatt(14.4, 11.2);
    s.papier(p, f);
    for (final (x, y, r, w) in const [(-4.6, -2.6, 1.7, 0.2), (0.2, -2.8, 1.5, 0.9), (4.6, -2.2, 1.8, 0.4), (-3.4, 2.6, 1.6, 0.7), (1.4, 2.4, 1.8, 0.1), (5.2, 2.8, 1.2, 0.5)]) {
      final stern = vieleck([for (var i = 0; i < 10; i++) Offset(x, y) + Offset.fromDirection(w + i * math.pi / 5, i.isEven ? r : r * 0.45)]);
      s.c.drawPath(stern, Paint()..color = const Color(0xFF4A3B2C));
      s.linie(stern, ton(f, -0.45), 0.12);
    }
  }, deckt: true),
  // Eine Buchseite. Am rechten Rand läuft eine Reihe winziger Löcher.
  'lochrand': Fundstueck(12, 15, (s) {
    s.papier(s.blatt(11, 14.4), s.wahl(_papierton));
    for (final x in const [-1.8, 1.2]) {
      s.strich(Offset(x, -6.6), Offset(x, 6.6), const Color(0x77A3242F), 0.09);
    }
    for (var y = -5.4; y < 6.4; y += 1.3) {
      s.strich(Offset(-5, y), Offset(3.6, y), const Color(0x334A5A80), 0.07);
    }
    s.schrift(const Rect.fromLTRB(-4.8, -6.2, -2.2, 5.8), 9, _tinte, breite: 0.14);
    s.schrift(const Rect.fromLTRB(-1.4, -6.2, 0.9, 5.8), 9, _tinte, breite: 0.14);
    for (var y = -6.6; y < 6.8; y += 0.62) {
      s.kreis(Offset(4.4, y), 0.19, const Color(0xFF3A2D20));
    }
  }, deckt: true),
  // Drei Zehen, dazwischen Haut.
  'schwimmfuss': Fundstueck(12, 13, (s) {
    final f = s.wahl(const Color(0xFF3A3026));
    for (final (o, w) in const [(Offset(-2.6, 2.4), -0.15), (Offset(2.6, -2.4), 0.12)]) {
      s.c.drawPath(
        gedreht(Path()..moveTo(0, 3)..lineTo(-2.6, -2)..quadraticBezierTo(-1.3, -1.3, 0, -3)..quadraticBezierTo(1.3, -1.3, 2.6, -2)..close(), w, o),
        Paint()..color = f.withValues(alpha: 0.45),
      );
      for (final x in const [-2.6, 0.0, 2.6]) {
        s.c.drawPath(gedreht(Path()..moveTo(0, 3)..lineTo(x, x == 0 ? -3.2 : -2.2), w, o), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..strokeCap = StrokeCap.round..color = f.withValues(alpha: 0.8));
      }
    }
  }, spur: true),
  // Ein kleiner grauer Kasten mit Schalter und roter Lampe.
  'graukasten': Fundstueck(14, 10, (s) {
    final f = s.wahl(const Color(0xFF7D8285));
    s.koerper(eckPfad(Offset.zero, 13, 8.8, 0.6), f, h: 0.9);
    s.koerper(eckPfad(const Offset(-2.6, -0.4), 6, 5, 0.3), const Color(0xFFEFE8D4), h: 0.1);
    s.linie(Path()..moveTo(-5, 0.6)..quadraticBezierTo(-2.6, -2.4, -0.2, 0.6), _druck, 0.14);
    s.strich(const Offset(-2.6, 1.6), const Offset(-1.4, -1.2), _rot, 0.2);
    s.koerper(kreisPfad(const Offset(3.4, -1.6), 0.95), const Color(0xFFE23B32), h: 0.2, glanz: 0.7);
    s.hauch(const Offset(3.4, -1.6), 2.4, const Color(0x66FF5A40));
    s.metall(kreisPfad(const Offset(3.4, 1.8), 1.1), _stahl, h: 0.3);
    s.strich(const Offset(3.4, 1.8), const Offset(4.1, 1.1), _tafel, 0.2);
    for (final (x, y) in const [(-5.8, -3.7), (5.8, -3.7), (-5.8, 3.7), (5.8, 3.7)]) {
      s.kreis(Offset(x, y), 0.3, _stahl);
    }
  }),
  // Ein leerer Bilderrahmen.
  'rahmen': Fundstueck(14, 17, (s) {
    _rahmen(s, 13.4, 16.4, s.wahl(const Color(0xFFB08A3E)), innen: const Color(0xFF5A4A3A));
    s.hauch(const Offset(0, -0.4), 4.6, const Color(0x55E8D9B0));
  }, deckt: true),
  // Ein gerahmtes Bild. Rechts hört die Wiese einfach auf.
  'gemaelde': Fundstueck(17, 13, (s) {
    _rahmen(s, 16.4, 12.4, s.wahl(const Color(0xFFB08A3E)), innen: const Color(0xFFBFD6DC));
    s.c.save();
    s.c.clipRect(Rect.fromCenter(center: Offset.zero, width: 13.7, height: 9.7));
    s.c.drawRect(const Rect.fromLTRB(-7, 0.4, 7, 5), Paint()..color = const Color(0xFF7E9A4C));
    s.c.drawPath(s.klecks(const Offset(-4.6, -0.6), 2.6, 2, unruhe: 0.12), Paint()..color = const Color(0xFF4E6E3A));
    s.strich(const Offset(-4.6, 0.8), const Offset(-4.6, 2.6), _dunkelholz, 0.5);
    for (var i = 0; i < 6; i++) {
      final x = -1.8 + i * 1.35;
      s.c.drawPath(eckPfad(Offset(x, 2.4), 1, 2.4, 0.4), Paint()..color = const [_rot, _blau, Color(0xFFE0C060), _gruen, Color(0xFF6A4A7A), Color(0xFFF0E4D0)][i]);
      s.kreis(Offset(x, 0.8), 0.5, const Color(0xFFE6BE98));
    }
    s.c.restore();
  }, deckt: true),
  // Ein Fenster, und was man daraus sieht.
  'fensterblick': Fundstueck(14, 15, (s) {
    s.koerper(eckPfad(Offset.zero, 13.6, 14.6, 0.3), const Color(0xFFEDE6D6), h: 0.8);
    const glas = Rect.fromLTRB(-5.9, -6.4, 5.9, 6.4);
    s.c.drawRect(glas, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF31456A), const Color(0xFF6D86A0), s.wahl(const Color(0xFF55703F))], stops: const [0, 0.55, 0.6]).createShader(glas));
    s.c.drawPath(vieleck(const [Offset(1.6, 2.2), Offset(1.6, 0), Offset(3.2, -1.4), Offset(4.8, 0), Offset(4.8, 2.2)]), Paint()..color = const Color(0xFF4A3528));
    s.kreis(const Offset(3.2, 0.9), 0.4, const Color(0xFFF7D37A));
    s.c.drawPath(s.klecks(const Offset(-3.4, 0.6), 1.8, 2.2, unruhe: 0.12), Paint()..color = const Color(0xFF2F4A2E));
    s.kreis(const Offset(-2.8, -4.4), 0.8, const Color(0xFFF4EBC8));
    s.strich(const Offset(0, -6.4), const Offset(0, 6.4), const Color(0xFFEDE6D6), 0.6);
    s.strich(const Offset(-5.9, -1), const Offset(5.9, -1), const Color(0xFFEDE6D6), 0.6);
    s.hauch(const Offset(-3.6, 3.6), 2, const Color(0x66FFFFFF));
  }),
  // Ein Papierstreifen, auf den ein Gerät eine Kurve gezeichnet hat.
  'kurvenblatt': Fundstueck(19, 9, (s) {
    s.papier(s.blatt(18.4, 8.2), s.wahl(const Color(0xFFF1EAD2)));
    for (var x = -8.4; x < 9; x += 1.2) {
      s.strich(Offset(x, -3.8), Offset(x, 3.8), const Color(0x44B0503A), 0.06);
    }
    for (var y = -3.0; y < 3.6; y += 1) {
      s.strich(Offset(-8.8, y), Offset(8.8, y), const Color(0x44B0503A), 0.06);
    }
    final p = Path()..moveTo(-8.8, 0.4);
    for (final (x, y) in const [(-6.6, 0.1), (-5.0, 0.5), (-4.2, -2.7), (-3.4, 2.4), (-2.8, -0.6), (-0.8, 0.3), (0.6, 0.1), (1.4, -2.7), (2.2, 2.4), (2.8, -0.6), (4.8, 0.3), (6.0, 0.0), (6.8, -2.7), (7.6, 2.4), (8.8, 0.1)]) {
      p.lineTo(x, y);
    }
    s.linie(p, _tinte, 0.24);
  }, deckt: true),
  'eimer': Fundstueck(14, 15, (s) {
    final f = s.wahl(_blech);
    s.linie(Path()..moveTo(-5.6, -3.6)..quadraticBezierTo(0, -9.4, 5.6, -3.6), _stahl, 0.36);
    s.metall(Path()..moveTo(-6, -3.4)..lineTo(-4.4, 6)..quadraticBezierTo(0, 7.6, 4.4, 6)..lineTo(6, -3.4)..close(), f, h: 0.9);
    s.koerper(ovalPfad(const Offset(0, -3.4), 12, 4.4), ton(f, -0.4), h: 0);
    s.koerper(ovalPfad(const Offset(0, -3), 10.6, 3.4), const Color(0xFF5E8CA6), h: 0, glanz: 0.5);
    s.linie(ovalPfad(const Offset(-0.6, -3), 5.4, 1.4), const Color(0x99FFFFFF), 0.16);
    s.linie(Path()..moveTo(-5.3, 1)..quadraticBezierTo(0, 2.8, 5.3, 1), ton(f, -0.35), 0.24);
  }),
  'eisenplatte': Fundstueck(16, 12, (s) {
    final f = s.wahl(const Color(0xFF45464A));
    final p = eckPfad(Offset.zero, 15.4, 11.2, 0.8);
    s.metall(p, f, h: 0.8);
    s.koernung(p, 160, const Color(0x558A5A3A), const Color(0x66201C1A), r: 0.11);
    for (final (x, y) in const [(-6.6, -4.5), (6.6, -4.5), (-6.6, 4.5), (6.6, 4.5)]) {
      s.kreis(Offset(x, y), 0.6, const Color(0xFF1A1716));
    }
    s.hauch(const Offset(3.4, 2), 2.6, const Color(0x559A5030));
  }, deckt: true),
  // Ein schwerer Haken an einem Stück Seil.
  'lasthaken': Fundstueck(9, 17, (s) {
    s.strang(Path()..moveTo(0.2, -8.2)..lineTo(0, -3.4), const Color(0xFFB79A6A), 0.9);
    s.metall(eckPfad(const Offset(0, -2.8), 2.4, 1.8, 0.5), _stahl, h: 0.5);
    s.strang(Path()..moveTo(0, -2)..lineTo(0, 0.6)..cubicTo(3.8, 1.6, 3.6, 7, -0.2, 6.8)..quadraticBezierTo(-3, 6.4, -2.9, 3.6), s.wahl(const Color(0xFF6E7276)), 1.5, h: 0.6);
    s.hauch(const Offset(-0.2, 6.6), 1.3, const Color(0xEEF0C22C));
    s.koerper(s.klecks(const Offset(0, 6.8), 1.3, 0.55), const Color(0xFFF0C22C), h: 0);
  }),
  'karabiner': Fundstueck(8, 15, (s) {
    final f = s.wahl(_stahl);
    s.koerper(eckPfad(const Offset(0, -5.8), 3, 3.6, 0.3), _leder, h: 0.4);
    s.strang(Path()..moveTo(0.4, -3.8)..quadraticBezierTo(3.2, -3, 2.8, 1.4)..quadraticBezierTo(2.4, 6.4, 0, 6.4)..quadraticBezierTo(-2.4, 6.4, -2.7, 2.8), f, 1, h: 0.6);
    s.strang(Path()..moveTo(-0.4, -3.8)..lineTo(-3.3, 1.4), ton(f, 0.1), 0.7, h: 0.5);
    s.kreis(const Offset(-0.2, -3.7), 0.5, ton(f, -0.5));
  }),
  // Ein Gewicht aus Messing, wie es an Uhren und auf Waagen sitzt.
  'gewicht': Fundstueck(9, 13, (s) {
    final f = s.wahl(_messing);
    s.metall(Path()..moveTo(-3.6, -2)..lineTo(-3.6, 5)..quadraticBezierTo(0, 6.9, 3.6, 5)..lineTo(3.6, -2)..close(), f, h: 0.8);
    s.koerper(ovalPfad(const Offset(0, -2), 7.2, 2.4), ton(f, 0.3), h: 0);
    s.metall(eckPfad(const Offset(0, -3.4), 1.2, 2.4, 0.2), f, h: 0.2);
    s.metall(kreisPfad(const Offset(0, -5), 1.4), f, h: 0.3);
    for (final y in const [0.2, 3.6]) {
      s.linie(Path()..moveTo(-3.5, y)..quadraticBezierTo(0, y + 1.8, 3.5, y), ton(f, -0.45), 0.2);
    }
  }),
  // Ein Teppich mit Fransen, an einer Ecke umgeschlagen.
  'teppich': Fundstueck(19, 13, (s) {
    final f = s.wahl(const Color(0xFF6A3F7E));
    for (var y = -5.0; y <= 5.2; y += 0.5) {
      for (final x in const [-8.4, 8.4]) {
        s.strich(Offset(x, y), Offset(x + (x < 0 ? -0.9 : 0.9), y + s.z.zwischen(-0.2, 0.2)), const Color(0xFFD9CBA8), 0.13);
      }
    }
    final p = eckPfad(Offset.zero, 17, 11.4, 0.2);
    s.koerper(p, f, h: 0.5);
    s.linie(eckPfad(Offset.zero, 14.6, 9, 0.2), const Color(0xFFD9B65A), 0.4);
    s.linie(vieleck(const [Offset(-5, 0), Offset(0, -3.2), Offset(5, 0), Offset(0, 3.2)]), const Color(0xFFD9B65A), 0.4);
    s.koerper(vieleck(const [Offset(-2.4, 0), Offset(0, -1.6), Offset(2.4, 0), Offset(0, 1.6)]), ton(f, 0.35), h: 0);
    s.koernung(p, 220, ton(f, 0.4).withValues(alpha: 0.45), ton(f, -0.45).withValues(alpha: 0.45), r: 0.07);
    s.koerper(vieleck(const [Offset(8.6, 1.8), Offset(8.6, 5.8), Offset(4, 5.8)]), const Color(0xFF4A3B2C), h: 0);
    s.koerper(vieleck(const [Offset(8.6, 1.8), Offset(4, 5.8), Offset(4.4, 2.2)]), const Color(0xFFB9A988), h: 0.4);
  }, deckt: true),
  // Ein krummer Nagel.
  'nagel': Fundstueck(12, 6, (s) {
    s.strang(Path()..moveTo(-4.6, -1.4)..lineTo(0.4, -1)..quadraticBezierTo(2.6, -0.6, 4.8, 2), s.wahl(_stahl), 0.8, h: 0.4);
    s.metall(gedreht(ovalPfad(Offset.zero, 0.9, 2.6), 0.08, const Offset(-4.9, -1.4)), _stahl, h: 0.3);
  }),
  // Ein Kranich, aus Papier gefaltet.
  'papierkranich': Fundstueck(15, 12, (s) {
    final f = s.wahl(const Color(0xFFF1E9DA));
    s.koerper(vieleck(const [Offset(1, 2.4), Offset(6.8, -3.6), Offset(3, 3.4)]), ton(f, -0.14), h: 0.7);
    s.koerper(vieleck(const [Offset(-1, 2.4), Offset(-5.4, -3.8), Offset(-2.8, 3.4)]), ton(f, -0.06), h: 0.7);
    s.koerper(vieleck(const [Offset(-5.4, -3.8), Offset(-7, -2.4), Offset(-4.8, -2.7)]), f, h: 0.3);
    s.koerper(vieleck(const [Offset(-3, 3.4), Offset(0, 1), Offset(3, 3.4), Offset(0, 5)]), ton(f, -0.2), h: 0.6);
    s.koerper(vieleck(const [Offset(-1.6, 2.6), Offset(-2.6, -5.2), Offset(2.4, 1.8)]), f, h: 0.5);
    s.koerper(vieleck(const [Offset(-0.6, 2.8), Offset(3.4, -5.4), Offset(2.6, 2.4)]), ton(f, 0.4), h: 0.5);
    s.strich(const Offset(-2.6, -5.2), const Offset(0.4, 2.2), ton(f, -0.35), 0.1);
    s.strich(const Offset(3.4, -5.4), const Offset(1, 2.6), ton(f, -0.35), 0.1);
  }),
  // Ein Adventskranz, der seine besten Tage hinter sich hat: vier Stummel, eine Schleife, viele Nadeln.
  'adventskranz': Fundstueck(15, 14, (s) {
    final f = s.wahl(const Color(0xFF3F6B45));
    s.c.drawPath(kreisPfad(const Offset(0.4, 0.7), 5), Paint()..style = PaintingStyle.stroke..strokeWidth = 3.4..color = const Color(0x66100C08)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
    s.linie(kreisPfad(Offset.zero, 4.9), ton(f, -0.45), 3);
    for (var i = 0; i < 420; i++) {
      final w = s.z.zwischen(0, math.pi * 2), r = s.z.zwischen(3.5, 6.2), o = Offset(math.cos(w), math.sin(w)) * r, d = w + 1.2 + s.z.zwischen(-0.7, 0.7);
      s.strich(o, o + Offset(math.cos(d), math.sin(d)) * s.z.zwischen(0.7, 1.4), ton(f, s.z.zwischen(-0.35, 0.4)), 0.16);
    }
    for (var i = 0; i < 4; i++) {
      final o = Offset.fromDirection(-2.3 + i * math.pi / 2, 4.9), h = 1.4 + i * 0.7;
      s.koerper(eckPfad(o + Offset(0, -h / 2), 1.7, h + 0.8, 0.35), const Color(0xFFF3E3C0), h: 0.3);
      s.koerper(ovalPfad(o + Offset(0, -h - 0.3), 1.7, 0.7), const Color(0xFFFFF4DA), h: 0);
      s.strich(o + Offset(0, -h - 0.3), o + Offset(0.12, -h - 1), const Color(0xFF2B2320), 0.16);
    }
    for (final (x, y) in const [(-1.4, 5.4), (2.2, 5.0), (-5.0, 0.6), (5.2, -0.4), (0.6, -5.0)]) {
      s.koerper(kreisPfad(Offset(x, y), 0.55), const Color(0xFFE08A3C), h: 0.2, glanz: 0.6);
    }
    final b = const Color(0xFFCB5A3C);
    s.koerper(Path()..moveTo(0.4, 5)..quadraticBezierTo(-3, 3.2, -3.2, 5.2)..quadraticBezierTo(-3, 6.8, 0.4, 5)..close(), b, h: 0.3);
    s.koerper(Path()..moveTo(0.4, 5)..quadraticBezierTo(3.6, 3, 4, 5)..quadraticBezierTo(3.8, 6.8, 0.4, 5)..close(), b, h: 0.3);
    s.linie(Path()..moveTo(0.3, 5.2)..quadraticBezierTo(-0.6, 6.4, -1.4, 6.9)..moveTo(0.5, 5.2)..quadraticBezierTo(1.6, 6.2, 1.9, 7), b, 0.6);
    s.koerper(kreisPfad(const Offset(0.4, 5), 0.7), ton(b, 0.1), h: 0.2);
  }),
  // Goldene Luftschlangen, zerknautscht und ein wenig feucht.
  'luftschlangen': Fundstueck(15, 13, (s) {
    final f = s.wahl(const Color(0xFFE2B040));
    void locke(Offset a, double w, int n, double r, Color g) {
      final p = Path()..moveTo(a.dx, a.dy);
      for (var i = 1; i <= n * 12; i++) {
        final x = i / 12, m = a + Offset.fromDirection(w, x * r * 0.95), o = m + Offset(math.cos(x * math.pi * 2 + w), math.sin(x * math.pi * 2 + w)) * r * (0.8 + 0.2 * math.sin(x));
        p.lineTo(o.dx, o.dy);
      }
      s.strang(p, g, 0.72, h: 0.35);
    }

    locke(const Offset(-5.4, -3.4), 0.5, 5, 1.7, ton(f, -0.12));
    locke(const Offset(-5, 3.6), -0.42, 5, 1.8, f);
    locke(const Offset(0.4, -5), 1.45, 4, 1.6, ton(f, 0.18));
    locke(const Offset(-2.2, 0.8), 0.16, 4, 1.5, const Color(0xFFF1CE72));
    for (var i = 0; i < 22; i++) {
      s.koerper(kreisPfad(Offset(s.z.zwischen(-6.4, 6.4), s.z.zwischen(-5.4, 5.4)), 0.36), [const Color(0xFFE58A6B), const Color(0xFF6FA8B8), const Color(0xFFF6EFD8)][i % 3], h: 0.1);
    }
  }),
  // Eine Brötchentüte, oben zweimal umgeschlagen.
  'broetchentuete': Fundstueck(12, 15, (s) {
    final f = s.wahl(const Color(0xFFCDA46C));
    s.papier(vieleck(const [Offset(-5, -5), Offset(5, -5), Offset(5.4, 6.8), Offset(-5.3, 7)]), f, h: 0.8);
    s.koerper(eckPfad(const Offset(0, -5.4), 10.4, 2.4, 0.1), ton(f, 0.12), h: 0.3);
    s.linie(Path()..moveTo(-5.2, -4.2)..quadraticBezierTo(0, -3.8, 5.2, -4.3), const Color(0xFFB03A2E), 0.42);
    s.linie(Path()..moveTo(-2.4, -3)..lineTo(-1.8, 2)..lineTo(-2.6, 6.4), ton(f, -0.3).withValues(alpha: 0.6), 0.14);
    s.linie(Path()..moveTo(2.6, -3.2)..lineTo(2, 0.6)..lineTo(3, 5.6), ton(f, -0.3).withValues(alpha: 0.6), 0.14);
    // Eine Brezel als Zeichen des Ladens.
    s.linie(Path()..moveTo(-1.7, 3.6)..cubicTo(0.6, 2.4, 3.4, -0.4, 1.5, -0.6)..quadraticBezierTo(0.4, -0.6, 0, 0.7)..quadraticBezierTo(-0.4, -0.6, -1.5, -0.6)..cubicTo(-3.4, -0.4, -0.6, 2.4, 1.7, 3.6), const Color(0xFF7A4A22), 0.42);
  }, deckt: true),
  // Ein Kopierer von oben. Unter dem Deckel klebt gelbe Farbe.
  'kopierer': Fundstueck(18, 14, (s) {
    final f = s.wahl(const Color(0xFFD5D0C4));
    s.koerper(eckPfad(Offset.zero, 17.4, 13, 0.9), f, h: 1);
    s.koerper(eckPfad(const Offset(-2, -1), 11.6, 9.4, 0.3), const Color(0xFF2B3336), h: 0, glanz: 0.5);
    s.papier(gedreht(s.blatt(6.4, 7.6), 0.08, const Offset(-2.4, -0.8)), const Color(0xFFF7F3E8));
    s.koerper(s.klecks(const Offset(-5.6, -3.8), 1.3, 0.8), const Color(0xFFF0C22C), h: 0);
    for (var i = 0; i < 9; i++) {
      s.koerper(eckPfad(Offset(5.4 + (i % 3) * 1.1, -1 + (i ~/ 3) * 1.1), 0.8, 0.8, 0.15), const Color(0xFF6A6A66), h: 0.1);
    }
    s.koerper(eckPfad(const Offset(6.4, 3.4), 2.6, 1.3, 0.3), _gruen, h: 0.2, glanz: 0.4);
    s.koerper(eckPfad(const Offset(6.4, -3.6), 3, 1.4, 0.2), const Color(0xFF9FB48A), h: 0);
    s.linie(Path()..moveTo(-8, 5)..lineTo(8, 5), ton(f, -0.3), 0.16);
  }, deckt: true),
  // Ein altes Telefon mit Wählscheibe, der Hörer liegt daneben.
  'telefon': Fundstueck(18, 15, (s) {
    final f = s.wahl(const Color(0xFF2A2829));
    s.koerper(Path()..moveTo(-7.4, 6)..quadraticBezierTo(-7, 0, -4.4, -3)..lineTo(4.4, -3)..quadraticBezierTo(7, 0, 7.4, 6)..quadraticBezierTo(0, 7.6, -7.4, 6)..close(), f, h: 1, glanz: 0.45);
    s.koerper(kreisPfad(const Offset(0, 2), 3.7), ton(f, 0.18), h: 0.2, glanz: 0.4);
    s.koerper(kreisPfad(const Offset(0, 2), 2.9), const Color(0xFFEDE6D4), h: 0);
    for (var i = 0; i < 10; i++) {
      s.kreis(const Offset(0, 2) + Offset.fromDirection(-2.6 + i * 0.5, 2.15), 0.52, ton(f, 0.05));
    }
    s.metall(kreisPfad(const Offset(0, 2), 1.1), _messing, h: 0.1);
    s.strang(Path()..moveTo(-6.2, 4)..cubicTo(-9.6, 2, -9, -2, -7.2, -4), const Color(0xFF3A3532), 0.5);
    s.koerper(gedreht(eckPfad(Offset.zero, 12, 1.9, 0.9), -0.12, const Offset(0, -5)), f, h: 0.8, glanz: 0.5);
    for (final (x, y) in const [(-6.2, -3.8), (6.2, -5.3)]) {
      s.koerper(gedreht(ovalPfad(Offset.zero, 3.6, 3), -0.12, Offset(x, y)), f, h: 0.6, glanz: 0.5);
    }
  }),
  // Eine Türklinke aus Messing auf ihrem Schild.
  'klinke': Fundstueck(16, 14, (s) {
    final f = s.wahl(_messing);
    s.metall(eckPfad(const Offset(-5, 0), 3.8, 13.4, 1.4), ton(f, -0.15), h: 0.5);
    for (final y in const [-5.4, 5.4]) {
      s.kreis(Offset(-5, y), 0.42, ton(f, -0.55));
    }
    s.kreis(const Offset(-5, 3), 0.62, _tafel);
    s.c.drawPath(vieleck(const [Offset(-5.2, 3), Offset(-4.8, 3), Offset(-4.5, 4.6), Offset(-5.5, 4.6)]), Paint()..color = _tafel);
    s.metall(kreisPfad(const Offset(-5, -2.4), 1.5), f, h: 0.4);
    s.metall(Path()..moveTo(-5.2, -3.3)..quadraticBezierTo(1, -4.2, 6.6, -2.9)..quadraticBezierTo(8, -2.2, 6.8, -1.3)..quadraticBezierTo(1, -1.6, -5.2, -1.5)..close(), f, h: 0.8);
    s.hauch(const Offset(4.4, -2.6), 1.5, const Color(0x88FFF6D0));
  }),
  // Eine Karteikarte, wie man sie verschickt: links leer, rechts Linien und ein Feld für die Marke.
  'postkarte': Fundstueck(17, 11.4, (s) {
    s.papier(s.blatt(16.4, 10.8, wellig: 0.03), s.wahl(const Color(0xFFF5EEDD)), h: 0.35);
    s.strich(const Offset(0.4, -4), const Offset(0.4, 4.2), const Color(0x66503A20), 0.1);
    s.linie(eckPfad(const Offset(6, -3), 2.2, 2.7), const Color(0x99503A20), 0.12);
    for (var y = 0.2; y < 4.4; y += 1.3) {
      s.strich(Offset(1.6, y), Offset(7.2, y), const Color(0x77503A20), 0.1);
    }
  }, deckt: true),
  // Zerrissenes Papier.
  'papierschnipsel': Fundstueck(15, 11, (s) {
    for (final (x, y, w, b) in const [(-4.6, -2.0, 0.3, 4.4), (0.4, -2.8, -0.4, 3.8), (4.9, -1.2, 0.7, 3.6), (-3.2, 2.7, -0.7, 3.8), (1.8, 2.2, 0.2, 4.4), (6.1, 3.3, -0.2, 2.4)]) {
      s.c.save();
      s.c.translate(x, y);
      s.c.rotate(w);
      final p = s.klecks(Offset.zero, b * 0.56, b * 0.42, ecken: 5, unruhe: 0.24, eckig: true);
      s.papier(p, s.wahl(_papierton), h: 0.3, fasern: 16);
      s.c.clipPath(p);
      s.schrift(Rect.fromCenter(center: Offset.zero, width: b * 0.9, height: b * 0.5), 2, _tinte, breite: 0.16);
      s.c.restore();
    }
  }),
  'schraubenzieher': Fundstueck(17, 4, (s) {
    s.koerper(Path()..moveTo(-8, -1)..quadraticBezierTo(-5, -1.9, -2, -1)..lineTo(-2, 1)..quadraticBezierTo(-5, 1.9, -8, 1)..quadraticBezierTo(-8.7, 0, -8, -1)..close(), s.wahl(const Color(0xFFB0562C)), h: 0.6, glanz: 0.4);
    for (final y in const [-0.6, 0.0, 0.6]) {
      s.strich(Offset(-7.4, y), Offset(-2.6, y), const Color(0x66301408), 0.14);
    }
    s.metall(eckPfad(const Offset(-1.4, 0), 1.3, 1.5, 0.2), _messing, h: 0.4);
    s.metall(vieleck(const [Offset(-0.8, -0.36), Offset(6.4, -0.36), Offset(8.4, -0.7), Offset(8.4, 0.7), Offset(6.4, 0.36), Offset(-0.8, 0.36)]), _stahl, h: 0.4);
  }),
  // Jemand mit Hut, mit Bleistift gezeichnet, und ein bisschen freundlicher als in echt.
  'strichbild': Fundstueck(12, 14, (s) {
    s.papier(s.blatt(11.4, 13.4), s.wahl(const Color(0xFFF3EBD8)));
    const t = Color(0xDD4A4642);
    s.linie(ovalPfad(const Offset(0, 0.4), 5, 6), t, 0.22);
    s.linie(Path()..moveTo(-4.6, -1.6)..quadraticBezierTo(0, -2.9, 4.6, -1.6)..quadraticBezierTo(0, -0.5, -4.6, -1.6), t, 0.26);
    s.linie(Path()..moveTo(-2.6, -2.1)..quadraticBezierTo(-2.6, -5, 0, -4.7)..quadraticBezierTo(2.6, -5, 2.6, -2.1), t, 0.26);
    for (final x in const [-1.05, 1.05]) {
      s.linie(Path()..moveTo(x - 0.5, 0.2)..quadraticBezierTo(x, -0.35, x + 0.5, 0.2), t, 0.22);
    }
    s.linie(Path()..moveTo(0, 0.3)..lineTo(0.35, 1.2)..lineTo(-0.1, 1.3), t, 0.18);
    s.linie(Path()..moveTo(-1.3, 1.9)..quadraticBezierTo(0, 3.1, 1.3, 1.9), t, 0.26);
    s.linie(Path()..moveTo(-4.4, 6)..quadraticBezierTo(-3.4, 3.7, -1.3, 3.5)..moveTo(4.4, 6)..quadraticBezierTo(3.4, 3.7, 1.3, 3.5), t, 0.24);
    for (var i = 0; i < 6; i++) {
      s.strich(Offset(1.2 + i * 0.24, -2.6 - i * 0.05), Offset(0.7 + i * 0.24, -4.2), const Color(0x664A4642), 0.12);
    }
  }, deckt: true),
  // Ein breiter, glatter Ring ohne Stein.
  'silberring': Fundstueck(11, 10, (s) {
    final f = s.wahl(_silber);
    s.metall(Path.from(ovalPfad(Offset.zero, 9.6, 8.6))..addPath(ovalPfad(const Offset(0, -0.5), 7.4, 6), Offset.zero)..fillType = PathFillType.evenOdd, f, h: 0.7);
    s.linie(Path()..moveTo(-3.6, -1)..quadraticBezierTo(0, -4.6, 3.6, -1), ton(f, -0.5), 0.5);
    s.strich(const Offset(-1.6, 3.6), const Offset(0.6, 3.7), const Color(0xCCFFFFFF), 0.34);
  }),
  // Eine Tüte aus Zeitungspapier, aus der ein Fisch schaut.
  'fischtuete': Fundstueck(13, 15, (s) {
    final fisch = Path()..moveTo(-1.6, 4)..cubicTo(-4, -0.6, -3.4, -5, -0.4, -7)..cubicTo(2.8, -5.2, 3.2, -0.8, 1.2, 4)..close();
    for (final (x, y, w) in const [(-3.4, 1.4, -0.46), (3.1, 1.6, 0.42)]) {
      final q = gedreht(fisch, w, Offset(x, y));
      s.koerper(q, const Color(0xFFD9A24E), h: 0.5, glanz: 0.3);
      s.c
        ..save()
        ..clipPath(q);
      s.koernung(q, 90, const Color(0x66FFE9B8), const Color(0x55704010), r: 0.16);
      s.c.restore();
    }
    s.koerper(fisch.shift(const Offset(0, -0.2)), const Color(0xFF8FB0BE), h: 0.6, glanz: 0.45, tief: 0.3);
    s.linie(Path()..moveTo(-2.4, -3.2)..quadraticBezierTo(-0.3, -2.2, 1.9, -3.2), const Color(0x88405A66), 0.22);
    for (final (x, y) in const [(-1.2, -1.4), (0.3, -1.6), (-0.5, -0.4), (0.9, -0.3)]) {
      s.linie(Path()..moveTo(x - 0.5, y)..quadraticBezierTo(x, y + 0.6, x + 0.5, y), const Color(0x77F2FAFF), 0.16);
    }
    s.kreis(const Offset(-1, -4.5), 0.62, const Color(0xFFF7F4E6));
    s.kreis(const Offset(-0.9, -4.5), 0.32, const Color(0xFF1C1A18));
    s.linie(Path()..moveTo(-0.9, -6)..quadraticBezierTo(-0.2, -5.6, 0.5, -6), const Color(0xAA405A66), 0.2);
    final tuete = vieleck(const [Offset(-6, -1.4), Offset(-2.6, 0.7), Offset(0.4, -0.5), Offset(3.4, 0.9), Offset(6, -1.2), Offset(1, 7.2), Offset(-1, 7.2)]);
    s.papier(tuete, s.wahl(const Color(0xFFE6DDC6)), h: 0.7);
    s.c
      ..save()
      ..clipPath(tuete);
    for (var i = 0; i < 11; i++) {
      s.strich(Offset(-5, 1.2 + i * 0.62), Offset(-0.7, 1.5 + i * 0.6), const Color(0x66403A34), i == 1 ? 0.42 : 0.16);
      s.strich(Offset(0.6, 1.6 + i * 0.6), Offset(5, 1.1 + i * 0.62), const Color(0x66403A34), 0.16);
    }
    s.c.restore();
    s.linie(Path()..moveTo(0, -0.3)..quadraticBezierTo(-0.5, 3, 0.1, 7.1), const Color(0x55403A34), 0.2);
  }, deckt: true),
  // Ein Rettungsring mit Tau und einem Namen darauf.
  'rettungsring': Fundstueck(15, 15, (s) {
    Path ring(double a, double i) => Path.from(kreisPfad(Offset.zero, a))..addPath(kreisPfad(Offset.zero, i), Offset.zero)..fillType = PathFillType.evenOdd;
    s.schatten(ring(6.6, 3.3), h: 0.9, staerke: 0.6);
    s.koerper(ring(6.6, 3.3), const Color(0xFFF4EEDF), h: 0, glanz: 0.4, tief: 0.24);
    final f = s.wahl(const Color(0xFFE0713A));
    for (var i = 0; i < 4; i++) {
      final w = i * math.pi / 2 + 0.48, q = Path()..arcTo(Rect.fromCircle(center: Offset.zero, radius: 6.6), w, 0.62, true)..arcTo(Rect.fromCircle(center: Offset.zero, radius: 3.3), w + 0.62, -0.62, false)..close();
      s.koerper(q, f, h: 0, glanz: 0.24, tief: 0.26);
      // Das Tau hängt in Bögen zwischen den Streifen.
      final a = Offset.fromDirection(w + 0.31, 6.8), b = Offset.fromDirection(w + 0.31 + math.pi / 2, 6.8), m = Offset.fromDirection(w + 0.31 + math.pi / 4, 7.7);
      s.strang(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy), const Color(0xFFCDB98C), 0.42);
    }
    s.linie(kreisPfad(Offset.zero, 4.9), const Color(0x55FFFFFF), 0.5);
    s.linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 4.6), -2.05, 0.96), const Color(0xCC2C4A66), 0.7, rund: false);
  }, deckt: true),
  // Der Abdruck von einem Hausschuh, auf Papier genommen.
  'pantoffelkarte': Fundstueck(11, 15, (s) {
    s.papier(gedreht(s.blatt(10, 14.4), 0.04), const Color(0xFFF1E8D2), h: 0.5);
    final f = s.wahl(const Color(0xFF5A4634));
    final sohle = gedreht(Path()..moveTo(0, -5.6)..cubicTo(2.4, -5.6, 2.9, -3.6, 2.6, -2)..cubicTo(2.3, -0.4, 1.7, 0.6, 1.8, 2.4)..cubicTo(2, 4.6, 1.3, 5.6, 0, 5.6)..cubicTo(-1.4, 5.6, -2.1, 4.6, -2, 2.4)..cubicTo(-2, 0.6, -2.5, -0.4, -2.6, -2)..cubicTo(-2.8, -3.8, -2.3, -5.6, 0, -5.6)..close(), 0.12, const Offset(0.2, -0.4));
    s.c
      ..drawPath(sohle, Paint()..color = f.withValues(alpha: 0.75))
      ..save()
      ..clipPath(sohle);
    s.koernung(sohle, 220, const Color(0x99F1E8D2), const Color(0x44201408), r: 0.2);
    for (var y = -6.0; y < 6; y += 0.8) {
      s.strich(Offset(-4, y), Offset(4, y + 0.5), const Color(0x33F1E8D2), 0.2);
    }
    s.c.restore();
    s.strich(const Offset(-3.2, 6.2), const Offset(2.6, 6.4), const Color(0x88553F2A), 0.18);
  }, deckt: true),
};
