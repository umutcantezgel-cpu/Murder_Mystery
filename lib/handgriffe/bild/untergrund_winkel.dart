part of 'untergrund.dart';

/// Enge Winkel: an der Wand hinter einem Möbel, im Kasten einer Standuhr, vor
/// einem Münztelefon, im Handschuhfach.
extension _Winkel on Untergrund {
  /// Tapezierte Wand mit Fußleiste, davor ein Streifen gekachelter Boden.
  void _wand(Color f) {
    final boden = h * Untergrund.wandfuss, leiste = math.min(b, h) * 0.085;
    final wand = Rect.fromLTRB(0, 0, b, boden);
    c.drawRect(wand, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(f, 0.06), f, ton(f, -0.22)], stops: const [0, 0.55, 1]).createShader(wand));
    const bahn = 6.4;
    for (var i = 0; i * bahn < b; i++) {
      final r = Rect.fromLTWH(i * bahn, 0, bahn, boden);
      if (i.isEven) c.drawRect(r, Paint()..color = const Color(0x1AFFFFFF));
      s.strich(r.topLeft, r.bottomLeft, const Color(0x5CE9C27A), 0.16);
      // Kleine Rauten in jeder zweiten Bahn.
      for (var y = 5.0 + (i % 4) * 2.2; i.isOdd && y < boden - 6; y += 8.8) {
        final m = Offset(r.center.dx, y);
        c.drawPath(vieleck([m - const Offset(0, 1.5), m + const Offset(0.95, 0), m + const Offset(0, 1.5), m - const Offset(0.95, 0)]), Paint()..color = const Color(0x5CE9C27A));
        s.kreis(m, 0.34, ton(f, -0.3));
      }
    }
    s.koernung(_eck(wand), (b * h * 0.5).round(), const Color(0x12FFFFFF), const Color(0x1A000000));
    // Hinter Möbeln wischt niemand Staub.
    for (var i = 0; i < 16; i++) {
      s.hauch(Offset(z.zwischen(0, b), boden - z.zwischen(0, 8)), z.zwischen(3, 9), const Color(0x24B8AE9E));
    }
    // Der Boden läuft auf den Betrachter zu.
    c.save();
    c.clipRect(Rect.fromLTRB(0, boden, b, h));
    final flucht = Offset(b / 2, boden - h * 0.75), hell = misch(f, const Color(0xFFE4DED2), 0.82), dunkel = ton(misch(f, const Color(0xFF1A171E), 0.8), -0.1);
    Offset ort(double spalte, double y) => Offset(flucht.dx + (spalte * 9) * (y - flucht.dy) / (h - flucht.dy), y);
    final reihen = [boden, boden + (h - boden) * 0.26, boden + (h - boden) * 0.58, h + 1];
    final n = (b / 9).ceil() + 3;
    for (var j = 0; j < 3; j++) {
      for (var i = -n; i < n; i++) {
        final p = vieleck([ort(i + 0.0, reihen[j]), ort(i + 1.0, reihen[j]), ort(i + 1.0, reihen[j + 1]), ort(i + 0.0, reihen[j + 1])]);
        c.drawPath(p, Paint()..color = ton((i + j).isEven ? hell : dunkel, z.zwischen(-0.08, 0.05)));
      }
      s.strich(Offset(0, reihen[j]), Offset(b, reihen[j]), const Color(0x66000000), 0.14);
    }
    final kante = Rect.fromLTRB(0, boden, b, boden + 5);
    c.drawRect(kante, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x99050305), Color(0x00050305)]).createShader(kante));
    c.restore();
    // Fußleiste.
    final fl = Rect.fromLTRB(-1, boden - leiste, b + 1, boden + 0.3);
    c.drawRect(fl.translate(0, -0.7), Paint()..color = const Color(0x66080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
    s.koerper(_eck(fl), misch(f, const Color(0xFFEFE6D4), 0.72), h: 0.3, glanz: 0.2);
    s.strich(Offset(0, fl.top + leiste * 0.28), Offset(b, fl.top + leiste * 0.28), const Color(0x55000000), 0.2);
    s.strich(Offset(0, fl.top + leiste * 0.28 + 0.25), Offset(b, fl.top + leiste * 0.28 + 0.25), const Color(0x66FFFFFF), 0.16);
  }

  /// Im Kasten einer Standuhr: Pendel, zwei Gewichte an Ketten, unten der Boden.
  void _uhrkasten(Color f) {
    _schrankkasten(f);
    const messing = Color(0xFFC9A04A);
    final k = math.min(b, h), boden = h * Untergrund.schrankboden;
    // Pendel, eben zur Seite geschwungen.
    c.save();
    c.translate(b * 0.36, -h * 0.05);
    c.rotate(0.1);
    final lang = h * 0.62, r = k * 0.15;
    s.metall(_eck(Rect.fromLTRB(-0.55, 0, 0.55, lang)), ton(messing, -0.1), h: 1);
    s.metall(kreisPfad(Offset(0, lang), r), messing, h: 1.6);
    s.linie(kreisPfad(Offset(0, lang), r * 0.8), ton(messing, -0.4), 0.22);
    s.linie(kreisPfad(Offset(0, lang), r * 0.45), ton(messing, -0.3), 0.18);
    s.hauch(Offset(-r * 0.34, lang - r * 0.36), r * 0.34, const Color(0xAAFFF6DC));
    s.metall(eckPfad(Offset(0, lang + r + 0.9), 1.5, 2, 0.3), messing, h: 0.4);
    c.restore();
    // Gewichte an Ketten.
    for (final (x, y) in [(b * 0.13, h * 0.42), (b * 0.86, h * 0.3)]) {
      for (var i = 0.0; i < y; i += 1.5) {
        s.linie(ovalPfad(Offset(x, i), (i / 1.5).round().isEven ? 0.9 : 0.35, 1.4), ton(messing, -0.2), 0.22);
      }
      final p = _eck(Rect.fromLTWH(x - k * 0.048, y, k * 0.096, k * 0.27), 1);
      s.metall(p, messing, h: 1.5);
      for (final v in const [0.12, 0.88]) {
        s.strich(Offset(x - k * 0.047, y + k * 0.27 * v), Offset(x + k * 0.047, y + k * 0.27 * v), ton(messing, -0.45), 0.3);
      }
    }
    _bord(boden, f);
    _brett(Rect.fromLTRB(0, boden + k * 0.034, b, h), ton(f, -0.1));
  }

  /// Ein Münztelefon von vorn, unten das große Fach für das Rückgeld.
  void _muenztelefon(Color f) {
    _metall(ton(f, -0.45));
    final k = Rect.fromLTRB(b * 0.05, -4, b * 0.95, h * 0.985), e = math.min(b, h);
    s.koerper(_eck(k, 3), f, h: 1.4, glanz: 0.3, tief: 0.3);
    s.linie(_eck(k.deflate(1.1), 2.2), const Color(0x55FFFFFF), 0.18);
    final fach = Untergrund.muenzfach(groesse);
    // Oben: Hörer in der Gabel, Tasten, Schlitz.
    final oben = fach.top - e * 0.1;
    final hx = b * 0.17, hy = oben * 0.64, hl = math.min(oben * 0.6, e * 0.42);
    s.strang(Path()..moveTo(hx, hy + hl * 0.5)..cubicTo(hx - 1, fach.top + 6, b * 0.09, h * 0.8, b * 0.13, h + 2), const Color(0xFFA9AFB6), 1.1, h: 0.6);
    s.koerper(_eck(Rect.fromCenter(center: Offset(hx, hy), width: e * 0.055, height: hl), 1.4), const Color(0xFF17181C), h: 1.2, glanz: 0.4);
    for (final v in const [-0.42, 0.42]) {
      s.koerper(_eck(Rect.fromCenter(center: Offset(hx + e * 0.012, hy + hl * v), width: e * 0.12, height: hl * 0.24), 1.6), const Color(0xFF1D1E23), h: 1.2, glanz: 0.45);
    }
    final t = math.min(oben * 0.17, e * 0.075), tx = b * 0.44, ty = oben * 0.5 - t * 1.9;
    s.koerper(_eck(Rect.fromLTWH(tx - t * 0.8, ty - t * 0.8, t * 4.4, t * 5.4), 1), ton(f, -0.35), h: 0, tief: 0.1);
    for (var j = 0; j < 4; j++) {
      for (var i = 0; i < 3; i++) {
        final o = Offset(tx + i * t * 1.4, ty + j * t * 1.26);
        s.metall(eckPfad(o, t, t * 0.9, 0.5), const Color(0xFFC9CED4), h: 0.5);
        s.kreis(o, t * 0.13, const Color(0xAA2A2D33));
      }
    }
    // Einwurf und Hebel.
    final sx = b * 0.8;
    s.metall(_eck(Rect.fromCenter(center: Offset(sx, oben * 0.34), width: e * 0.17, height: oben * 0.32), 1), const Color(0xFFAEB4BB), h: 0.5);
    s.koerper(eckPfad(Offset(sx, oben * 0.34), 0.9, oben * 0.2, 0.4), const Color(0xFF0B0C0F), h: 0, glanz: 0);
    s.metall(kreisPfad(Offset(sx, oben * 0.76), e * 0.034), const Color(0xFFB9BEC4), h: 0.8);
    // Das Fach: tief, dunkel, die Klappe hochgeschoben.
    s.metall(_eck(fach.inflate(1.8), 2.4), const Color(0xFF9AA1A9), h: 0.7);
    c.save();
    c.clipPath(_eck(fach, 1.4));
    c.drawRect(fach, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF14161A), ton(f, -0.62), ton(f, -0.3)], stops: const [0, 0.4, 1]).createShader(fach));
    final p = Paint()..strokeWidth = 0.1;
    for (var i = 0; i < fach.height * 5; i++) {
      final y = z.zwischen(fach.top, fach.bottom), x = z.zwischen(fach.left - 10, fach.right);
      c.drawLine(Offset(x, y), Offset(x + z.zwischen(6, 30), y), p..color = i.isEven ? const Color(0x18FFFFFF) : const Color(0x1C000000));
    }
    s.linie(_eck(fach, 1.4), const Color(0xCC050608), 2.4);
    c.restore();
    s.metall(_eck(Rect.fromLTRB(fach.left + 1, fach.top - e * 0.055, fach.right - 1, fach.top + e * 0.025), 0.8), const Color(0xFFC4C9CF), h: 1.1);
  }

  /// Rahmen `handschuhfach`: genarbter Kunststoff, eine Naht, Lämpchen und Verschluss.
  void _handschuhfach() {
    const f = Color(0xFF3B3A42);
    final d = _wandstaerke, loch = _eck(innen, d * 0.9);
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(alles.inflate(1))
      ..addPath(loch, Offset.zero);
    c.drawPath(ring, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(f, 0.12), f, ton(f, -0.3), ton(f, 0.05)], stops: const [0, 0.12, 0.88, 1]).createShader(alles));
    s.koernung(ring, (b * h * 1.6).round(), const Color(0x24FFFFFF), const Color(0x40000000), r: 0.12);
    s.linie(loch, const Color(0xE6060608), 0.7);
    s.linie(_eck(innen.inflate(0.55), d), const Color(0x40FFFFFF), 0.2);
    // Naht rundum.
    final naht = innen.inflate(d * 0.55);
    for (var x = naht.left + 2; x < naht.right - 2; x += 1.9) {
      for (final y in [naht.top, naht.bottom]) {
        s.strich(Offset(x, y), Offset(x + 1.1, y), const Color(0x99B9A98C), 0.2);
      }
    }
    // Verschluss unten, Lämpchen oben.
    final m = Offset(b / 2, h - d * 0.5);
    s.metall(eckPfad(m, d * 3.4, d * 0.62, 0.7), const Color(0xFFC7CCD2), h: 0.6);
    s.koerper(kreisPfad(m, d * 0.13), const Color(0xFF15161A), h: 0);
    final licht = Offset(b * 0.5, d * 0.95);
    s.hauch(licht + Offset(0, d * 0.8), d * 5, const Color(0x3DFFD79A));
    s.koerper(eckPfad(licht, d * 2.2, d * 0.5, 0.8), const Color(0xFFFFE6B4), h: 0.2, glanz: 0.5);
  }
}
