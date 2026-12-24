part of 'fundstuecke.dart';

const _graphit = Color(0xFF55524E);

/// Ein aufgeschlagenes Heft um die Mitte: Einband, zwei Lagen Seiten, der Knick dazwischen.
/// Danach malt man die Seiten selbst, links von null und rechts davon.
void _aufgeschlagen(Stift s, double b, double h, Color einband, {Color papier = _papierton}) {
  s.koerper(eckPfad(Offset.zero, b + 0.9, h + 0.8, 0.5), einband, h: 0.8);
  for (final v in const [-1.0, 1.0]) {
    Path seite(double x, double y) => Path()
      ..moveTo(0, -h / 2 + 0.25)
      ..quadraticBezierTo(v * b * 0.14, -h / 2 - 0.3, v * (b / 2 - x), -h / 2 + y)
      ..lineTo(v * (b / 2 - x), h / 2 - y)
      ..quadraticBezierTo(v * b * 0.14, h / 2 - 0.35, 0, h / 2 + 0.2)
      ..close();
    s.c.drawPath(seite(0, 0.05), Paint()..color = ton(papier, -0.28));
    s.papier(seite(0.25, 0.15), papier, h: 0.12, fasern: 40);
  }
  // Zum Falz hin wird es dunkler.
  final falz = Rect.fromLTRB(-b * 0.13, -h / 2, b * 0.13, h / 2);
  s.c.drawRect(
    falz,
    Paint()..shader = const LinearGradient(colors: [Color(0x00302010), Color(0x55302010), Color(0x66302010), Color(0x00302010)], stops: [0, 0.48, 0.52, 1]).createShader(falz),
  );
}

/// Was jemand im Gespräch herzeigt: Hefte, Belege, die eigene Puderdose.
final Map<String, Fundstueck> _gezeigt = {
  // Ein Rezeptheft voller Flecken. Innen klebt ein Zettel, dreimal durchgestrichen.
  'rezeptheft': Fundstueck(22, 15, (s) {
    _aufgeschlagen(s, 21, 14, s.wahl(const Color(0xFF7C8F4E)));
    for (final (o, r) in const [(Offset(6.6, 3.8), 1.9), (Offset(3.2, -4.6), 1.1), (Offset(-8, 4.9), 1.4)]) {
      s.hauch(o, r * 1.2, const Color(0x33B07A2A));
      s.linie(s.klecks(o, r, r * 0.9, unruhe: 0.1), const Color(0x44905E1C), 0.16);
    }
    s.schrift(const Rect.fromLTRB(1.8, -5.6, 7.4, -4.2), 1, _tinte, breite: 0.2);
    s.schrift(const Rect.fromLTRB(1.8, -3.6, 9, 5.4), 7, _tinte);
    s.c.save();
    s.c.translate(-5.4, -0.9);
    s.c.rotate(-0.06);
    s.papier(s.blatt(7.6, 5), const Color(0xFFF6F1E4), h: 0.35);
    s.schrift(const Rect.fromLTRB(-3, -1.3, 3.4, 1.5), 1, const Color(0xFF3B2A5A), breite: 0.22);
    for (final (y, d) in const [(-0.1, 0.5), (0.45, -0.35), (0.95, 0.3)]) {
      s.strich(Offset(-3.2, y + d / 2), Offset(3.2, y - d / 2), _tinte, 0.24);
    }
    for (final v in const [-1.0, 1.0]) {
      s.c.drawPath(gedreht(eckPfad(Offset.zero, 2.2, 0.8), v * 0.7, Offset(v * 3.5, -2.2)), Paint()..color = const Color(0x88E8DDB0));
    }
    s.c.restore();
    s.schrift(const Rect.fromLTRB(-8.6, 3, -3, 5.6), 2, _tinte);
  }, deckt: true),
  // Ein alter Zollstock, halb ausgeklappt. Auf dem dritten Glied ein Kreuz mit Bleistift.
  'zollstock': Fundstueck(22, 13, (s) {
    final f = s.wahl(const Color(0xFFE2C268));
    const punkte = [Offset(-9.8, 5), Offset(-4.6, -4.8), Offset(0.4, 4.8), Offset(5.4, -4.6), Offset(9.8, 4.4)];
    for (var i = 0; i < punkte.length - 1; i++) {
      final a = punkte[i], e = punkte[i + 1], l = (e - a).distance;
      s.c.save();
      s.c.translate(a.dx, a.dy);
      s.c.rotate((e - a).direction);
      s.koerper(eckPfad(Offset(l / 2, 0), l + 1.5, 1.7, 0.7), i.isEven ? f : ton(f, -0.1), h: i.isEven ? 0.45 : 0.7, glanz: 0.2);
      for (var t = 0.9; t < l - 0.6; t += 0.42) {
        final lang = ((t - 0.9) / 0.42).round() % 5 == 0;
        s.strich(Offset(t, -0.8), Offset(t, lang ? -0.05 : -0.42), const Color(0xCC2B2622), 0.08);
      }
      if (i == 2) {
        for (final w in const [0.8, -0.8]) {
          s.strich(Offset(l * 0.52 - 0.6, -w * 0.75), Offset(l * 0.52 + 0.6, w * 0.75), _graphit, 0.26);
        }
      }
      s.c.restore();
    }
    for (final p in punkte.sublist(1, 4)) {
      s.metall(kreisPfad(p, 0.52), _messing, h: 0.15);
      s.kreis(p + const Offset(-0.1, -0.12), 0.14, const Color(0xAAFFFFFF));
    }
    for (final (p, w) in [(punkte.first, 2.05), (punkte.last, 1.1)]) {
      s.metall(gedreht(eckPfad(Offset.zero, 0.6, 1.7, 0.2), w, p), _messing, h: 0);
    }
  }),
  // Ein Briefblock, auf dem nichts steht. Die Füllfeder ist zugeschraubt.
  'briefblock': Fundstueck(17, 18, (s) {
    s.koerper(eckPfad(const Offset(0.25, 0.4), 13, 17, 0.2), const Color(0xFFCDBE9C), h: 1);
    s.papier(eckPfad(Offset.zero, 13, 16.8, 0.15), s.wahl(const Color(0xFFF4ECD8)), h: 0.1, fasern: 90);
    s.koerper(eckPfad(const Offset(0, -7.7), 13.2, 1.7, 0.2), const Color(0xFF4C2F54), h: 0.15);
    for (var y = -4.6; y < 7.6; y += 1.35) {
      s.strich(Offset(-5.4, y), Offset(5.4, y), const Color(0x2A5A4A70), 0.09);
    }
    // Ein kleines Wappen oben, wie auf teurem Papier.
    s.linie(Path()..moveTo(-0.7, -6.4)..lineTo(0.7, -6.4)..lineTo(0.6, -5.5)..quadraticBezierTo(0, -4.9, -0.6, -5.5)..close(), _gold, 0.16);
    s.c.save();
    s.c.translate(5.2, 2.2);
    s.c.rotate(1.25);
    _papier['fuellfeder']!.male(s);
    s.c.restore();
  }, deckt: true),
  // Eine Karte, wie sie an einem Rosenstrauß hängt.
  'rosenkarte': Fundstueck(16, 11, (s) {
    s.papier(eckPfad(Offset.zero, 14.4, 9.4, 0.25), const Color(0xFFFBF5E8), h: 0.45);
    s.linie(Path()..addRect(const Rect.fromLTRB(-6.6, -4.1, 6.6, 4.1)), _gold.withValues(alpha: 0.85), 0.14);
    s.schrift(const Rect.fromLTRB(-5.8, -2.8, 1.6, 2.6), 3, const Color(0xFF3B2A5A), breite: 0.18);
    s.c.save();
    s.c.translate(4.1, 0.5);
    s.c.scale(0.52);
    _schauplatz['rose']!.male(Stift(s.c, 3, farbe: s.farbe));
    s.c.restore();
    s.metall(kreisPfad(const Offset(-6, -3.5), 0.42), _gold, h: 0.1);
    s.kreis(const Offset(-6, -3.5), 0.2, const Color(0xFF3A2A1C));
    s.strang(Path()..moveTo(-6, -3.5)..cubicTo(-8, -5.4, -6.4, -6.2, -4.2, -5.6)..cubicTo(-2.8, -5.2, -3.4, -4.4, -6, -3.5), const Color(0xFF9E2F4A), 0.28);
  }, deckt: true),
  // Eine Quittung aus dem Block, unten schief abgerissen.
  'quittung': Fundstueck(10, 15, (s) {
    final p = Path()
      ..moveTo(-4.6, -7.2)
      ..lineTo(4.6, -7.2)
      ..lineTo(4.6, 6.4);
    for (var i = 1; i <= 12; i++) {
      p.lineTo(4.6 - i * 9.2 / 12, 6.4 + i * 0.05 + (i.isOdd ? 0.45 : 0));
    }
    s.papier(p..close(), s.wahl(const Color(0xFFF7F3EA)), h: 0.35);
    s.schrift(const Rect.fromLTRB(-3.2, -6.6, 3.8, -5.2), 1, _druck, gedruckt: true);
    for (var y = -4.2; y < 2.4; y += 1.3) {
      s.strich(Offset(-3.8, y), Offset(3.8, y), const Color(0x335A4A3A), 0.08);
    }
    s.schrift(const Rect.fromLTRB(-3.6, -4.6, 0.6, 0.8), 4, _tinte);
    // Die Summe: eine dicke Null, dahinter ein Strich.
    s.linie(ovalPfad(const Offset(2.6, -0.1), 1.1, 1.5), _tinte, 0.24);
    s.strich(const Offset(-3.8, 1.5), const Offset(3.8, 1.5), _druck, 0.12);
    s.strich(const Offset(-3.8, 1.8), const Offset(3.8, 1.8), _druck, 0.12);
    s.linie(Path()..moveTo(-1.4, 4.4)..cubicTo(-0.4, 2.2, 0.4, 2.6, 0, 4.2)..cubicTo(-0.2, 5.2, 1.2, 3.2, 1.6, 3.8)..cubicTo(1.8, 4.4, 2.6, 3.6, 3.8, 3.5), _tinte, 0.2);
  }, deckt: true),
  // Ein goldenes Notizbuch mit einer Namensliste: abgehakt, wer da war, die anderen mit Fragezeichen.
  'namensliste': Fundstueck(21, 15, (s) {
    _aufgeschlagen(s, 20, 14, s.wahl(const Color(0xFFCFA23A)), papier: const Color(0xFFF6F1E4));
    // Links der Sitzplan: ein langer Tisch mit Stühlen.
    s.linie(eckPfad(const Offset(-5, -0.2), 2.6, 9, 0.3), _tinte, 0.16);
    for (var i = 0; i < 6; i++) {
      for (final v in const [-1.0, 1.0]) {
        final m = Offset(-5 + v * 2.3, -3.9 + i * 1.48);
        s.linie(kreisPfad(m, 0.48), _tinte, 0.13);
        if ((i + (v > 0 ? 1 : 0)) % 4 == 0) s.kreis(m, 0.3, const Color(0xFF3E7A3A));
      }
    }
    s.schrift(const Rect.fromLTRB(1.6, -6.2, 6.4, -4.7), 1, _tinte, breite: 0.2);
    for (var i = 0; i < 7; i++) {
      final y = -3.7 + i * 1.42;
      s.schrift(Rect.fromLTRB(2.8, y - 0.55, 8.8 - (i * 7 % 5) * 0.6, y + 0.5), 1, _tinte);
      if (i.isEven || i == 5) {
        s.linie(Path()..moveTo(1.4, y)..lineTo(1.8, y + 0.4)..lineTo(2.4, y - 0.6), const Color(0xFF3E7A3A), 0.24);
      } else {
        s.linie(Path()..moveTo(1.55, y - 0.35)..quadraticBezierTo(1.9, y - 0.8, 2.15, y - 0.35)..quadraticBezierTo(2.2, y - 0.1, 1.85, y + 0.1)..lineTo(1.85, y + 0.25), const Color(0xFFB8552A), 0.2);
        s.kreis(Offset(1.85, y + 0.58), 0.13, const Color(0xFFB8552A));
      }
    }
    s.strich(const Offset(0.5, -7), const Offset(0.7, 8.2), const Color(0xFFA3242F), 0.4);
  }, deckt: true),
  // Eine offene Puderdose: unten Puder und Quaste, oben der Spiegel. Darin klebt ein Zettel.
  'puderdose': Fundstueck(14, 20, (s) {
    final f = s.wahl(_gold);
    s.metall(eckPfad(Offset.zero, 4.4, 1.6, 0.3), ton(f, -0.2), h: 0.5);
    s.metall(kreisPfad(const Offset(0, -5), 5), f, h: 0.8);
    s.metall(kreisPfad(const Offset(0, 5), 5), f, h: 0.8);
    final spiegel = kreisPfad(const Offset(0, -5), 4.2), b = spiegel.getBounds();
    s.c.drawPath(spiegel, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFDDE8EE), Color(0xFF8FA6B4), Color(0xFFC8D6DE)]).createShader(b));
    s.c.save();
    s.c.clipPath(spiegel);
    s.c.drawPath(vieleck(const [Offset(-4, -4), Offset(-1.4, -10), Offset(0.4, -10), Offset(-2.6, -3)]), Paint()..color = const Color(0x66FFFFFF));
    s.c.restore();
    s.c.save();
    s.c.translate(0.5, -4.6);
    s.c.rotate(0.08);
    s.papier(s.blatt(5.2, 3.4), const Color(0xFFF8F2E2), h: 0.2);
    s.schrift(const Rect.fromLTRB(-2.1, -1.2, 2.2, 1.2), 2, _tinte, breite: 0.16);
    s.c.restore();
    s.koerper(kreisPfad(const Offset(0, 5), 4.2), const Color(0xFFE8BFA0), h: 0, tief: 0.1);
    s.koernung(kreisPfad(const Offset(0, 5), 4), 160, const Color(0x40FFFFFF), const Color(0x22905030));
    s.koerper(s.klecks(const Offset(0.9, 5.3), 2.6, 2.5, ecken: 22, unruhe: 0.05), const Color(0xFFF6E4E0), h: 0.5);
    s.koernung(kreisPfad(const Offset(0.9, 5.3), 2.4), 120, const Color(0x88FFFFFF), const Color(0x22A06060));
    s.koerper(eckPfad(const Offset(0.9, 5.2), 3.2, 0.7, 0.3), const Color(0xFFC77F92), h: 0.15, glanz: 0.35);
  }),
  // Ein Textheft der Schauspieler. Eine Zeile ist dick eingekreist, daneben steht etwas am Rand.
  'textheft': Fundstueck(13, 18, (s) {
    s.koerper(eckPfad(const Offset(0.4, 0.5), 12.2, 17, 0.2), const Color(0xFFD8CDB0), h: 0.7);
    s.papier(eckPfad(Offset.zero, 12.2, 17, 0.12), s.wahl(const Color(0xFFF5EFDF)), h: 0.1, fasern: 80);
    s.metall(eckPfad(const Offset(-5, -7.6), 1.3, 0.32, 0.1), _silber, h: 0.1);
    for (final (y, n) in const <(double, int)>[(-7.2, 2), (-4, 3), (4.6, 2)]) {
      s.schrift(Rect.fromLTRB(-1.6, y, 2, y + 0.9), 1, _druck, gedruckt: true);
      s.schrift(Rect.fromLTRB(-3.6, y + 1, 4.6, y + 1 + n * 0.86), n, _druck, gedruckt: true);
    }
    s.schrift(const Rect.fromLTRB(-1.8, 0.7, 2.4, 1.9), 1, _druck, gedruckt: true);
    const stift = Color(0xFF2F5FA8);
    for (final (d, w) in const <(double, double)>[(0, 0.42), (0.35, 0.3)]) {
      s.linie(gedreht(ovalPfad(Offset(0.3 + d, 1.4 - d * 0.4), 7.2 + d, 2.9 + d), -0.05 - d * 0.1), stift, w);
    }
    s.strich(const Offset(3.9, 2.2), const Offset(4.6, 3), stift, 0.24);
    s.schrift(const Rect.fromLTRB(2.6, 2.7, 5.8, 3.9), 1, stift, breite: 0.18);
  }, deckt: true),
  // Ein Scheckheft, die Schecks heraus, links die Abschnitte. Der letzte war schon einmal zerknüllt.
  'scheckheft': Fundstueck(21, 10, (s) {
    s.koerper(eckPfad(const Offset(0.1, 0.2), 20.4, 9.6, 0.5), s.wahl(const Color(0xFF2F4A3C)), h: 0.8);
    s.papier(eckPfad(const Offset(3.2, 0), 13, 8.6, 0.1), const Color(0xFFDDE6D8), h: 0.1);
    final muster = Paint()..color = const Color(0x224A7A5A)..style = PaintingStyle.stroke..strokeWidth = 0.1;
    s.c.save();
    s.c.clipRect(const Rect.fromLTRB(-3.2, -4.2, 9.6, 4.2));
    for (var i = 0; i < 9; i++) {
      s.c.drawOval(Rect.fromCenter(center: const Offset(3.2, 0), width: 2 + i * 1.7, height: 1.4 + i), muster);
    }
    s.c.restore();
    s.linie(Path()..addRect(const Rect.fromLTRB(-2.7, -3.8, 9.2, 3.8)), const Color(0x664A6A52), 0.1);
    s.schrift(const Rect.fromLTRB(-2.2, -3.4, 2.6, -2.3), 1, _druck, gedruckt: true);
    for (final (x, y, e) in const <(double, double, double)>[(-2.2, -0.6, 8.6), (-2.2, 0.9, 8.6), (4, 2.9, 8.6)]) {
      s.strich(Offset(x, y), Offset(e, y), const Color(0x886A6A5A), 0.09);
    }
    s.c.drawRect(const Rect.fromLTRB(5.6, -3.2, 8.7, -1.9), Paint()..color = const Color(0x55FFFFFF));
    s.linie(Path()..addRect(const Rect.fromLTRB(5.6, -3.2, 8.7, -1.9)), const Color(0x886A6A5A), 0.1);
    // Die gestanzte Reißkante.
    for (var y = -4.1; y < 4.2; y += 0.5) {
      s.kreis(Offset(-3.35, y), 0.1, const Color(0xAA2A3A30));
    }
    final rest = s.klecks(const Offset(-6.6, 0), 3.1, 4.2, ecken: 18, unruhe: 0.06, eckig: true);
    final ecke = Path()..addPolygon([const Offset(-9.6, -4.2), const Offset(-3.6, -4.3), const Offset(-3.5, 4.2), const Offset(-9.7, 4.1)], true);
    s.papier(ecke, const Color(0xFFF3EEDD), h: 0.25);
    s.c.save();
    s.c.clipPath(ecke);
    final b = rest.getBounds();
    for (var i = 0; i < 11; i++) {
      final a = Offset(s.z.zwischen(b.left, b.right), s.z.zwischen(b.top, b.bottom)), w = s.z.zwischen(0, math.pi), d = Offset(math.cos(w), math.sin(w)) * s.z.zwischen(1.4, 3.4);
      s.strich(a - d, a + d, const Color(0x3A5A4630), 0.16);
      s.strich(a - d + const Offset(-0.1, -0.14), a + d + const Offset(-0.1, -0.14), const Color(0x99FFFFFF), 0.12);
    }
    s.c.restore();
    s.schrift(const Rect.fromLTRB(-9, -2.6, -4.2, 1.8), 3, _tinte, breite: 0.17);
  }, deckt: true),
  // Ein Skizzenbuch: links wird die Schrift mit jeder Zeile größer, rechts ein Herr mit Eselsohren.
  'skizzenbuch': Fundstueck(23, 15, (s) {
    _aufgeschlagen(s, 22, 14, s.wahl(const Color(0xFF3A3026)), papier: const Color(0xFFF1E9D6));
    var y = -6.2;
    for (var i = 0; i < 7; i++) {
      final h = 0.85 + i * 0.27;
      s.schrift(Rect.fromLTRB(-10, y, -1.4, y + h), 1, _graphit, breite: 0.13 + i * 0.03);
      y += h + 0.12;
    }
    void l(Path p, [double b = 0.2]) => s.linie(p.shift(const Offset(5.7, 0.4)), _graphit, b);
    // Kopf, Bart, Zwicker, Ohren.
    l(ovalPfad(const Offset(0, 0.2), 5, 6));
    for (final v in const [-1.0, 1.0]) {
      l(Path()..moveTo(v * 1.2, -2.3)..cubicTo(v * 1.2, -5.6, v * 3, -7, v * 3.2, -5.6)..cubicTo(v * 3.4, -4.2, v * 2.4, -2.6, v * 2.1, -1.6), 0.24);
      l(Path()..moveTo(v * 1.7, -3)..quadraticBezierTo(v * 2.1, -4.8, v * 2.8, -5.4), 0.12);
      l(kreisPfad(Offset(v * 1.05, -0.5), 0.72));
      s.kreis(Offset(5.7 + v * 0.95, -0.02), 0.16, _graphit);
      l(Path()..moveTo(v * 0.5, -1.8)..quadraticBezierTo(v * 1.2, -2.1, v * 1.8, -1.5), 0.24);
      l(Path()..moveTo(0, 1.4)..quadraticBezierTo(v * 1, 0.9, v * 1.8, 1.7), 0.32);
    }
    l(Path()..moveTo(-0.34, -0.5)..lineTo(0.34, -0.5));
    l(Path()..moveTo(0.1, -0.2)..quadraticBezierTo(0.6, 0.6, -0.1, 0.8));
    l(Path()..moveTo(-0.6, 2.1)..quadraticBezierTo(0, 1.8, 0.6, 2.1));
    for (var x = -1.4; x < 1.6; x += 0.4) {
      l(Path()..moveTo(x, 2.5)..lineTo(x * 0.8, 4.4 - x.abs() * 0.5), 0.12);
    }
    l(Path()..moveTo(-3.4, 6)..quadraticBezierTo(-2.6, 3.8, -1, 3.6), 0.2);
    l(Path()..moveTo(3.4, 6)..quadraticBezierTo(2.6, 3.8, 1, 3.6), 0.2);
    s.c.save();
    s.c.translate(-3.8, 5.9);
    s.c.rotate(-0.12);
    s.c.scale(0.7);
    _papier['bleistift']!.male(Stift(s.c, 4));
    s.c.restore();
  }, deckt: true),
  // Ein alter Reisepass, aufgeklappt: links das Bild mit Stempel, rechts die Angaben.
  'reisepass': Fundstueck(20, 14, (s) {
    _aufgeschlagen(s, 18, 12.6, s.wahl(const Color(0xFF5A2A34)), papier: const Color(0xFFE9E2C8));
    s.papier(eckPfad(const Offset(-5, -1.6), 5, 6.2, 0.1), const Color(0xFFD9C8A4), h: 0.15, fasern: 10);
    const bild = Rect.fromLTRB(-7.2, -4.4, -2.8, 1.2);
    s.c.drawRect(bild, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCDBB95), Color(0xFF8A7350)]).createShader(bild));
    s.c.save();
    s.c.clipRect(bild);
    s.c.drawPath(Path()..moveTo(-7.4, 1.3)..quadraticBezierTo(-6.8, -0.9, -5, -0.9)..quadraticBezierTo(-3.2, -0.9, -2.6, 1.3)..close(), Paint()..color = const Color(0xFF3E3022));
    s.c.drawOval(Rect.fromCenter(center: const Offset(-5, -2), width: 1.9, height: 2.5), Paint()..color = const Color(0xFFE2CDA4));
    // Ein Hut mit breiter Krempe.
    s.c.drawOval(Rect.fromCenter(center: const Offset(-5, -2.9), width: 3.8, height: 0.9), Paint()..color = const Color(0xFF33261A));
    s.c.drawPath(eckPfad(const Offset(-5, -3.5), 2, 1.3, 0.5), Paint()..color = const Color(0xFF33261A));
    s.c.restore();
    s.schrift(const Rect.fromLTRB(-8, 2.6, -1.8, 5.2), 2, _tinte);
    const stempel = Color(0xCC4A3C86);
    s.linie(kreisPfad(const Offset(-2.4, 1.4), 1.9), stempel, 0.24);
    s.linie(kreisPfad(const Offset(-2.4, 1.4), 1.3), stempel, 0.12);
    s.c.drawPath(_stern(const Offset(-2.4, 1.4), 0.75), Paint()..color = stempel);
    for (var i = 0; i < 6; i++) {
      final y = -4.4 + i * 1.7;
      s.schrift(Rect.fromLTRB(1.4, y - 0.5, 3.4, y + 0.3), 1, _druck.withValues(alpha: 0.7), gedruckt: true);
      s.strich(Offset(3.8, y + 0.35), Offset(8, y + 0.35), const Color(0x555A4A3A), 0.08);
      s.schrift(Rect.fromLTRB(4, y - 0.7, 7.8, y + 0.4), 1, _tinte);
    }
    s.linie(gedreht(eckPfad(Offset.zero, 4.6, 2, 0.2), -0.2, const Offset(6, 3.4)), const Color(0xAA9C4A2A), 0.22);
  }, deckt: true),
  // Ein Sofortbild aus der Nacht: Einer prallt gegen die Rüstung, dahinter steht jemand mit der Hand an der Tasche.
  'sofortbild': Fundstueck(13, 15, (s) {
    s.papier(eckPfad(Offset.zero, 12, 14.2, 0.25), _weiss, h: 0.45, fasern: 20);
    const bild = Rect.fromLTRB(-5.2, -6.3, 5.2, 4);
    s.c.drawRect(bild, Paint()..shader = const RadialGradient(center: Alignment(-0.2, 0), radius: 1, colors: [Color(0xFF9A8A6C), Color(0xFF4A3F3A), Color(0xFF1E1A22)]).createShader(bild));
    s.c.save();
    s.c.clipRect(bild);
    // Mauersteine und Boden.
    for (var r = 0; r < 6; r++) {
      for (var i = -1; i < 5; i++) {
        s.linie(eckPfad(Offset(-4.6 + i * 2.6 + (r.isEven ? 0 : 1.3), -5.6 + r * 1.3), 2.5, 1.2, 0.2), const Color(0x33100C10), 0.12);
      }
    }
    s.c.drawRect(const Rect.fromLTRB(-5.2, 1.9, 5.2, 4), Paint()..color = const Color(0xFF3A2E28));
    // Die Vitrine im Hintergrund, ihre Samtmulde ist leer.
    s.c.drawRect(const Rect.fromLTRB(2.9, -2.6, 5, 0.3), Paint()..color = const Color(0x55BFD4DC));
    s.linie(Path()..addRect(const Rect.fromLTRB(2.9, -2.6, 5, 0.3)), const Color(0xFFB09A6A), 0.18);
    s.c.drawRect(const Rect.fromLTRB(2.9, 0.3, 5, 2.3), Paint()..color = const Color(0xFF3E2A1E));
    s.c.drawOval(Rect.fromCenter(center: const Offset(3.95, -0.1), width: 1.5, height: 0.5), Paint()..color = const Color(0xFF6A1E34));
    void kopf(Offset m, double r, Color haut, Color haar) {
      s.kreis(m + Offset(0, -r * 0.25), r * 1.12, haar);
      s.c.drawOval(Rect.fromCenter(center: m + Offset(0, r * 0.15), width: r * 1.7, height: r * 1.8), Paint()..color = haut);
    }

    // Hinten: die Hand an der Tasche der Strickjacke.
    s.c.drawPath(Path()..moveTo(0.5, 3.4)..lineTo(0.7, -0.6)..quadraticBezierTo(1.5, -1.4, 2.3, -0.6)..lineTo(2.6, 3.4)..close(), Paint()..color = const Color(0xFF6E8A5E));
    kopf(const Offset(1.5, -2), 0.8, const Color(0xFFE6C6A2), const Color(0xFF7A3E22));
    s.strich(const Offset(2.3, -0.3), const Offset(2.6, 1), const Color(0xFF5E7A50), 0.5);
    s.kreis(const Offset(2.35, 1.3), 0.28, const Color(0xFFE6C6A2));
    // Links die Rüstung, sie kippt schon.
    s.c.save();
    s.c.translate(-3.2, 0);
    s.c.rotate(-0.16);
    s.metall(eckPfad(const Offset(0, 0), 2.2, 3, 0.7), _stahl, h: 0.2);
    s.metall(eckPfad(const Offset(-0.6, 2.8), 0.8, 2.8, 0.3), _stahl, h: 0);
    s.metall(eckPfad(const Offset(0.6, 2.8), 0.8, 2.8, 0.3), _stahl, h: 0);
    s.metall(eckPfad(const Offset(0, -2.4), 1.6, 1.9, 0.7), _stahl, h: 0.1);
    s.strich(const Offset(-0.6, -2.4), const Offset(0.6, -2.4), const Color(0xFF14141A), 0.26);
    s.c.restore();
    // Davor einer mit erschrockenen Armen, vom Blitz hell.
    s.c.save();
    s.c.translate(-0.9, 0.6);
    s.c.rotate(-0.34);
    s.c.drawPath(Path()..moveTo(-1, 3.6)..lineTo(-0.9, -0.4)..quadraticBezierTo(0, -1.2, 0.9, -0.4)..lineTo(1, 3.6)..close(), Paint()..color = const Color(0xFFC98B3C));
    for (final v in const [-1.0, 1.0]) {
      s.strich(Offset(v * 0.8, -0.2), Offset(v * 2, -1.6), const Color(0xFFC98B3C), 0.55);
      s.kreis(Offset(v * 2.1, -1.8), 0.3, const Color(0xFFF2D6B6));
    }
    kopf(const Offset(0, -1.9), 0.85, const Color(0xFFF2D6B6), const Color(0xFF3A2A1E));
    for (final v in const [-0.3, 0.3]) {
      s.kreis(Offset(v, -1.95), 0.17, _weiss);
      s.kreis(Offset(v, -1.95), 0.08, _druck);
    }
    s.c.drawOval(Rect.fromCenter(center: const Offset(0, -1.35), width: 0.36, height: 0.44), Paint()..color = const Color(0xFF5A2A26));
    s.c.restore();
    s.hauch(const Offset(-1, -1), 5, const Color(0x33FFF4D8));
    s.c.restore();
    s.linie(Path()..addRect(bild), const Color(0x55000000), 0.1);
    s.strich(const Offset(-4.6, -5.9), const Offset(-0.8, -5.9), const Color(0x30FFFFFF), 0.5);
  }, deckt: true),
  // Ein Foto auf dem Handy: zwei an einer Theke, einer hält einen Umschlag.
  'handyfoto': Fundstueck(19, 10.5, (s) {
    s.koerper(eckPfad(Offset.zero, 18.4, 9.8, 1.5), s.wahl(const Color(0xFF2B2D34)), h: 0.6, glanz: 0.3);
    s.c.drawPath(eckPfad(Offset.zero, 17.8, 9.2, 1.2), Paint()..color = const Color(0xFF0E0E12));
    s.c.save();
    s.c.translate(1.9, 0.1);
    const bild = Rect.fromLTRB(-9.7, -4.4, 5.9, 4.2);
    s.c.drawRect(bild, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3A2C4A), Color(0xFF8A5A3A)]).createShader(bild));
    s.c.save();
    s.c.clipRect(bild);
    for (final (x, f) in const [(-8.6, Color(0xFF9ED0FF)), (-6.0, Color(0xFFFFD27A)), (-3.4, Color(0xFFFF9E7A)), (-0.8, Color(0xFF9ED0FF)), (1.8, Color(0xFFFFD27A)), (4.4, Color(0xFFFF9E7A))]) {
      s.hauch(Offset(x, -3.4), 1.1, f.withValues(alpha: 0.6));
      s.kreis(Offset(x, -3.4), 0.24, f);
    }
    void mensch(double x, double v, Color hemd, Color haut, Color haar) {
      s.c.drawPath(Path()..moveTo(x - 1.5, 3)..lineTo(x - 1.3, 0.2)..quadraticBezierTo(x, -0.9, x + 1.3, 0.2)..lineTo(x + 1.5, 3)..close(), Paint()..color = hemd);
      s.strich(Offset(x + v * 1.1, 0.5), Offset(x + v * 2.1, 0.9), hemd, 0.7);
      s.kreis(Offset(x + v * 2.3, 0.9), 0.34, haut);
      s.kreis(Offset(x - v * 0.1, -1.85), 1, haar);
      s.c.drawOval(Rect.fromCenter(center: Offset(x + v * 0.2, -1.5), width: 1.5, height: 1.7), Paint()..color = haut);
      s.strich(Offset(x + v * 0.2, -1.8), Offset(x + v * 0.75, -1.6), _druck, 0.13);
      s.c.drawOval(Rect.fromCenter(center: Offset(x + v * 0.55, -1), width: 0.4, height: 0.32), Paint()..color = const Color(0xFF5A2A26));
    }

    mensch(-4.8, 1, const Color(0xFF5A6A7A), const Color(0xFFF0D2B0), const Color(0xFFB9B3A8));
    mensch(0.9, -1, const Color(0xFF2F6A5A), const Color(0xFFD9A878), const Color(0xFF2A1E18));
    s.papier(gedreht(eckPfad(Offset.zero, 1.9, 1.2, 0.06), -0.2, const Offset(-1.6, 0.8)), const Color(0xFFEFE2C0), h: 0.12, fasern: 0);
    s.koerper(Path()..addRect(const Rect.fromLTRB(-9.8, 2.2, 6, 4.4)), const Color(0xFF5A3A26), h: 0);
    s.strich(const Offset(-9.6, 2.3), const Offset(5.8, 2.3), const Color(0xFF9A6E48), 0.2);
    s.c.restore();
    // Der Spiegelstreif auf dem Glas.
    s.c.drawPath(vieleck(const [Offset(-4.6, -4.4), Offset(-2.2, -4.4), Offset(-6.8, 4.2), Offset(-9.2, 4.2)]), Paint()..color = const Color(0x16FFFFFF));
    s.c.restore();
    s.kreis(const Offset(8.35, 0), 0.24, const Color(0xFF2A2C36));
  }, deckt: true),
  // Eine Stablampe, um deren Griff jemand beschriftetes Klebeband gewickelt hat. Der Schalter steht vorn, auf AN.
  'klebebandlampe': Fundstueck(24, 8, (s) {
    final f = s.wahl(const Color(0xFF3C4A54));
    s.metall(eckPfad(const Offset(-3.2, 0), 16.8, 5, 0.9), f, h: 1);
    for (var i = 0; i < 5; i++) {
      s.strich(Offset(-10.9 + i * 0.6, -2.2), Offset(-10.9 + i * 0.6, 2.2), const Color(0x77000000), 0.2);
    }
    s.metall(Path()..moveTo(4.8, -2.6)..lineTo(8.8, -3.8)..lineTo(10.6, -3.8)..lineTo(10.6, 3.8)..lineTo(8.8, 3.8)..lineTo(4.8, 2.6)..close(), f, h: 1);
    s.koerper(eckPfad(const Offset(10.9, 0), 0.8, 7.2, 0.3), const Color(0xFFB9C4C8), h: 0.2, glanz: 0.5);
    // Zwei Lagen Kreppband, die obere etwas schief, das Ende leicht abgelöst.
    s.koerper(eckPfad(const Offset(-3.8, 0), 7.6, 5.3, 0.15), const Color(0xFFD9C48E), h: 0.15, kante: 0.12);
    s.koerper(vieleck(const [Offset(-7.4, -2.5), Offset(0, -2.75), Offset(0.35, -1.6), Offset(-0.05, -0.4), Offset(0.3, 0.8), Offset(0, 2.45), Offset(-7.4, 2.7)]), const Color(0xFFEAD9A8), h: 0.2, kante: 0.1);
    for (var i = 0; i < 7; i++) {
      s.strich(Offset(-7.2 + i * 1.04, -2.4), Offset(-7.24 + i * 1.04, 2.4), const Color(0x18604010), 0.14);
    }
    // Mit dem Filzstift beschriftet, wie überall nur als Schriftzug angedeutet.
    s.linie(
      Path()
        ..moveTo(-6.7, 0.1)..quadraticBezierTo(-6.3, -1.7, -6, -0.2)..quadraticBezierTo(-5.7, 0.9, -5.3, -0.5)..quadraticBezierTo(-4.9, -1.4, -4.6, -0.2)..quadraticBezierTo(-4.3, 0.6, -3.7, -0.4)
        ..moveTo(-3, -0.9)..lineTo(-2.7, 0)..lineTo(-2.2, -1)..moveTo(-1.5, -0.5)..quadraticBezierTo(-0.9, -1, -0.9, -0.2)
        ..moveTo(-6.3, 1.5)..quadraticBezierTo(-4.6, 1.1, -2.8, 1.5),
      const Color(0xFF20242E),
      0.28,
    );
    s.koerper(eckPfad(const Offset(2.6, 0), 3.4, 1.9, 0.9), const Color(0xFF14181C), h: 0);
    s.koerper(eckPfad(const Offset(3.3, 0), 1.6, 1.5, 0.6), const Color(0xFFC2323A), h: 0.35, glanz: 0.5);
  }),
  // Eine alte Mehrfachsteckdose, ein Platz ist schwarz geworden.
  'mehrfachsteckdose': Fundstueck(24, 9, (s) {
    final f = s.wahl(const Color(0xFFE6DFCC));
    s.strang(Path()..moveTo(9.4, 0)..cubicTo(12, 0.4, 11.6, 4, 8.4, 4)..cubicTo(4, 4, 5, 2.6, 1, 4.2), const Color(0xFFCFC6B0), 0.7);
    s.koerper(eckPfad(const Offset(-1, 0), 20.4, 5, 1), f, h: 1, glanz: 0.25);
    for (var i = 0; i < 4; i++) {
      final m = Offset(-8.4 + i * 4.5, 0);
      s.koerper(kreisPfad(m, 1.85), ton(f, -0.08), h: 0, kante: 0.18);
      s.c.drawCircle(m, 1.5, Paint()..color = ton(f, -0.22));
      for (final v in const [-0.62, 0.62]) {
        s.kreis(m + Offset(v, 0), 0.26, const Color(0xFF1E1A18));
      }
      for (final v in const [-1.0, 1.0]) {
        s.strich(m + Offset(-0.24, v * 1.36), m + Offset(0.24, v * 1.36), _silber, 0.24);
      }
    }
    s.hauch(const Offset(0.6, 0), 2.7, const Color(0xCC17120F));
    s.hauch(const Offset(1.2, -1.2), 2, const Color(0x99201812));
    s.koerper(eckPfad(const Offset(8.2, 0), 1.3, 2.4, 0.3), const Color(0xFF9A3A2A), h: 0.2, glanz: 0.35);
  }),
};

/// Fünfzackiger Stern um [m].
Path _stern(Offset m, double r) => vieleck([
  for (var i = 0; i < 10; i++) m + Offset(math.sin(i * math.pi / 5), -math.cos(i * math.pi / 5)) * (i.isEven ? r : r * 0.42),
]);
