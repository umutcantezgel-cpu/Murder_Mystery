part of 'untergrund.dart';

/// Ziegel für Kamine, in Einheiten der Szene.
const _ziegelbreite = 9.0, _ziegelhoehe = 4.2;

/// Orte, an denen man sucht, von vorn oder von oben gesehen: Fenster, Klavier,
/// Schreibmaschine, Schrank, Regal. Sie füllen jede Fläche, hoch wie quer.
extension _Orte on Untergrund {
  Path _eck(Rect r, [double rund = 0]) => rund == 0 ? (Path()..addRect(r)) : (Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(rund))));

  /// Ziegelmauer in [r], nach unten rußiger.
  void _ziegel(Rect r, Color f) {
    c.save();
    c.clipRect(r);
    c.drawRect(r, Paint()..color = ton(f, -0.55));
    var reihe = 0;
    for (var y = r.top; y < r.bottom; y += _ziegelhoehe) {
      for (var x = r.left - (reihe.isEven ? 0 : _ziegelbreite / 2) - z.zwischen(0, 0.4); x < r.right; x += _ziegelbreite) {
        final q = Rect.fromLTWH(x + 0.25, y + 0.25, _ziegelbreite - 0.5, _ziegelhoehe - 0.5);
        s.koerper(_eck(q, 0.35), ton(f, z.zwischen(-0.2, 0.14)), h: 0.12, kante: 0.1);
      }
      reihe++;
    }
    s.koernung(_eck(r), (r.width * r.height * 1.1).round(), const Color(0x22FFE8D0), const Color(0x40100804), r: 0.11);
    for (var i = 0; i < 14; i++) {
      s.hauch(Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), z.zwischen(4, 13), const Color(0x4A0A0706));
    }
    c.restore();
  }

  /// Fenster von innen: Nacht, Riegel, Fensterbank, Vorhänge. Bei [frost] wächst Eis aus den Ecken,
  /// mit [boden] sieht man unten noch den Teppich davor.
  void _fenster(Color f, {required bool frost, bool boden = false}) {
    c.drawRect(alles, _verlauf(ton(f, -0.35)));
    final ganz = this.h, h = ganz * (boden ? 1 - Untergrund.fensterteppich : 1);
    final d = math.min(b, h) * 0.055, bank = h * 0.8;
    final aussen = Rect.fromLTRB(b * 0.09, h * 0.03, b * 0.91, bank);
    // Nacht vor der Scheibe.
    final glas = aussen.deflate(d);
    c.save();
    c.clipRect(glas);
    c.drawRect(
      glas,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF16233F), Color(0xFF2B4266), Color(0xFF6D86A6)], stops: [0, 0.6, 1]).createShader(glas),
    );
    // Im Gebirge stehen Berge am Himmel, sonst nur eine niedrige Baumreihe.
    for (final (hoehe, schritt, farbe) in [(frost ? 0.34 : 0.17, frost ? 6.0 : 2.2, const Color(0xFF24395A)), (frost ? 0.22 : 0.11, frost ? 6.0 : 1.6, const Color(0xFF182840))]) {
      final p = Path()..moveTo(glas.left, glas.bottom);
      for (var x = glas.left; x <= glas.right + schritt; x += schritt) {
        p.lineTo(x, glas.bottom - glas.height * hoehe * z.zwischen(0.55, 1.1));
      }
      p
        ..lineTo(glas.right + 6, glas.bottom)
        ..close();
      c.drawPath(p, Paint()..color = farbe..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
    }
    for (var i = 0; frost && i < 70; i++) {
      s.hauch(Offset(z.zwischen(glas.left, glas.right), z.zwischen(glas.top, glas.bottom)), z.zwischen(0.3, 1.1), const Color(0x99FFFFFF));
    }
    // Spiegelung quer über das Glas.
    for (final (x, w, a) in [(0.18, 0.1, 0x16), (0.33, 0.03, 0x12), (0.66, 0.14, 0x12)]) {
      final l = glas.left + glas.width * x, q = glas.width * w, n = glas.height * 0.45;
      c.drawPath(vieleck([Offset(l + n, glas.top), Offset(l + n + q, glas.top), Offset(l + q - n * 0.4, glas.bottom), Offset(l - n * 0.4, glas.bottom)]), Paint()..color = Color(a << 24 | 0xFFFFFF));
    }
    // Eis wächst aus den Ecken.
    for (final (o, r) in !frost ? const <(Offset, double)>[] : [(glas.bottomLeft, 1.0), (glas.bottomRight, 1.15), (glas.topRight, 0.7), (glas.topLeft, 0.55), (glas.bottomCenter, 0.7)]) {
      final gross = math.min(glas.width, glas.height) * 0.42 * r;
      s.hauch(o, gross, const Color(0xB8EAF4FF));
      for (var i = 0; i < 26; i++) {
        final w = z.zwischen(0, math.pi * 2), l = gross * z.zwischen(0.3, 0.95), r2 = Offset(math.cos(w), math.sin(w));
        s.strich(o, o + r2 * l, const Color(0x55FFFFFF), 0.14);
        for (var k = 0.35; k < 1; k += 0.16) {
          final m = o + r2 * l * k, n = l * 0.14 * (1.2 - k);
          for (final v in const [0.9, -0.9]) {
            s.strich(m, m + Offset(math.cos(w + v), math.sin(w + v)) * n, const Color(0x66FFFFFF), 0.12);
          }
        }
      }
    }
    c.restore();
    // Rahmen, Mittelpfosten und Riegel.
    void leiste(Rect r) {
      s.schatten(_eck(r), h: 0.7);
      _brett(r, f, quer: r.width > r.height, dichte: 0.6);
      s.linie(_eck(r), const Color(0x99120A05), 0.2);
      s.linie(_eck(r.deflate(d * 0.28)), const Color(0x40FFE2B8), 0.16);
    }

    leiste(Rect.fromLTRB(aussen.left, aussen.top, aussen.right, aussen.top + d));
    leiste(Rect.fromLTRB(aussen.left, aussen.bottom - d, aussen.right, aussen.bottom));
    leiste(Rect.fromLTRB(aussen.left, aussen.top, aussen.left + d, aussen.bottom));
    leiste(Rect.fromLTRB(aussen.right - d, aussen.top, aussen.right, aussen.bottom));
    final m = b * 0.5;
    leiste(Rect.fromLTRB(m - d * 0.6, aussen.top + d, m + d * 0.6, aussen.bottom - d));
    final griff = Offset(m, glas.center.dy);
    s.metall(_eck(Rect.fromCenter(center: griff, width: d * 0.62, height: d * 1.9), 0.5), const Color(0xFFC79A3F), h: 0.3);
    s.metall(_eck(Rect.fromLTWH(griff.dx - d * 0.2, griff.dy - d * 0.2, d * 1.9, d * 0.4), 0.4), const Color(0xFFD9B25A), h: 0.6);
    // Fensterbank.
    final br = Rect.fromLTRB(0, bank, b, h);
    c.drawRect(br.translate(0, -0.6), Paint()..color = const Color(0x88080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));
    _brett(br, ton(f, 0.08));
    c.drawRect(Rect.fromLTWH(0, bank, b, 0.4), Paint()..color = const Color(0x55FFE8C4));
    if (boden) {
      // Unter der Bank ein Streifen Wand mit Leiste, davor der Teppich.
      final fuss = h + ganz * 0.035, teppich = Rect.fromLTRB(0, fuss, b, ganz);
      c.drawRect(Rect.fromLTRB(0, h, b, fuss), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF120D16), Color(0xFF3A2E40)]).createShader(Rect.fromLTRB(0, h, b, fuss)));
      const flor = Color(0xFF6A4678);
      c.drawRect(teppich, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(flor, -0.45), flor, ton(flor, 0.06)], stops: const [0, 0.35, 1]).createShader(teppich));
      s.koernung(Path()..addRect(teppich), (b * teppich.height * 5).round(), const Color(0x26FFFFFF), const Color(0x33000000), r: 0.16);
    }
    // Vorhänge links und rechts.
    for (final links in const [true, false]) {
      final w = b * 0.115, r = Rect.fromLTWH(links ? 0 : b - w, 0, w, bank + h * 0.03);
      const stoff = Color(0xFF5E1826);
      c.save();
      c.clipPath(_eck(r));
      const falten = 5;
      for (var i = 0; i < falten; i++) {
        final q = Rect.fromLTWH(r.left + w * i / falten, 0, w / falten + 0.1, r.height);
        c.drawRect(q, Paint()..shader = LinearGradient(colors: [ton(stoff, 0.2), stoff, ton(stoff, -0.5)], stops: const [0.1, 0.5, 1]).createShader(q));
      }
      s.koernung(_eck(r), (w * r.height * 1.2).round(), const Color(0x18FFFFFF), const Color(0x22000000), r: 0.1);
      c.restore();
      c.drawRect(
        Rect.fromLTWH(links ? r.right : r.left - 2.4, 0, 2.4, bank),
        Paint()..shader = LinearGradient(begin: links ? Alignment.centerLeft : Alignment.centerRight, end: links ? Alignment.centerRight : Alignment.centerLeft, colors: const [Color(0x88050302), Color(0x00050302)]).createShader(Rect.fromLTWH(links ? r.right : r.left - 2.4, 0, 2.4, bank)),
      );
    }
  }

  /// Im Klavier: Eisenrahmen, Saiten, oben eine Reihe Filzhämmer.
  void _klavier(Color f) {
    _brett(alles, ton(f, -0.2), dichte: 0.7);
    const eisen = Color(0xFFB08A3C);
    final oben = h * 0.24;
    s.metall(_eck(Rect.fromLTRB(-2, oben + h * 0.05, b + 2, h + 2)), ton(eisen, -0.32), h: 0.6);
    for (final x in [b * 0.3, b * 0.67]) {
      c.save();
      c.translate(x, 0);
      c.rotate(0.12);
      s.metall(_eck(Rect.fromLTRB(-1.8, oben, 1.8, h * 1.2), 0.6), eisen, h: 0.7);
      c.restore();
    }
    // Saiten, in den Tiefen dick und mit Kupfer umsponnen.
    for (var x = -h * 0.1; x < b + 4; x += 1.7) {
      final tief = x < b * 0.32, u = Offset(x + h * 0.09, h * 0.18), v = Offset(x - h * 0.02, h + 1);
      s.strich(u + const Offset(0.3, 0.4), v + const Offset(0.3, 0.4), const Color(0x66080503), tief ? 0.5 : 0.26);
      s.strich(u, v, tief ? const Color(0xFFB5713E) : const Color(0xFFC9CDD2), tief ? 0.46 : 0.2);
      s.strich(u - const Offset(0.08, 0), v - const Offset(0.08, 0), const Color(0x99FFFFFF), 0.08);
    }
    // Hammerleiste.
    s.koerper(_eck(Rect.fromLTRB(-1, 0, b + 1, h * 0.06)), const Color(0xFF3E2414), h: 1);
    for (var x = 1.2; x < b; x += 3.4) {
      final y = h * 0.05 + z.zwischen(0, 0.7), l = h * 0.13;
      s.koerper(_eck(Rect.fromLTWH(x + 0.9, y, 0.7, l)), const Color(0xFFD9B98A), h: 0.5);
      s.koerper(_eck(Rect.fromLTWH(x - 0.05, y + l - 0.4, 2.6, h * 0.045), 1), const Color(0xFFE9E2D4), h: 0.7);
      s.koerper(_eck(Rect.fromLTWH(x + 0.2, y + l - 0.6, 2.1, h * 0.014), 0.4), const Color(0xFF8E3B46), h: 0);
    }
  }

  /// Eine Reiseschreibmaschine von oben: Walze, Typenkorb, Spulen, Tasten.
  void _schreibmaschine(Color f) {
    _brett(alles, const Color(0xFF4A2D1B), dichte: 0.8);
    final gross = math.min(b * 0.96, h * 1.36), m = Offset(b / 2, h / 2);
    final k = Rect.fromCenter(center: m, width: gross, height: math.min(h * 0.97, gross * 1.05));
    double x(double v) => k.left + k.width * v;
    double y(double v) => k.top + k.height * v;
    s.koerper(_eck(Rect.fromLTRB(x(0.03), y(0.1), x(0.97), y(1)), 4), f, h: 1.6, glanz: 0.24);
    s.linie(_eck(Rect.fromLTRB(x(0.05), y(0.12), x(0.95), y(0.98)), 3), const Color(0x66C79A3F), 0.24);
    // Walze mit eingespanntem Bogen.
    s.metall(_eck(Rect.fromLTRB(x(0), y(0.09), x(1), y(0.17)), 1.2), const Color(0xFF8A9098), h: 1);
    s.papier(_eck(Rect.fromLTRB(x(0.24), y(-0.04), x(0.76), y(0.13))), const Color(0xFFEDE3CC), h: 0.4);
    s.koerper(_eck(Rect.fromLTRB(x(0.06), y(0.06), x(0.94), y(0.15)), 2), const Color(0xFF23262B), h: 0.8, glanz: 0.4);
    for (final v in const [0.0, 0.965]) {
      s.koerper(_eck(Rect.fromLTRB(x(v), y(0.045), x(v + 0.035), y(0.165)), 0.6), const Color(0xFF15171A), h: 0.6, glanz: 0.4);
    }
    // Typenkorb: offen, die Hebel stehen im Halbkreis.
    final korb = Offset(x(0.5), y(0.27)), r = k.width * 0.24;
    final mulde = Path()..addArc(Rect.fromCircle(center: korb, radius: r * 1.1), 0, math.pi)..close();
    c.drawPath(mulde, Paint()..color = const Color(0xFF0D0E10));
    for (var i = 0; i <= 30; i++) {
      final w = math.pi * (0.04 + 0.92 * i / 30), o = Offset(math.cos(w), math.sin(w));
      s.strich(korb + o * r * 0.24, korb + o * r * 1.02, i.isEven ? const Color(0xFFB4BAC2) : const Color(0xFF7D848C), 0.42);
      s.kreis(korb + o * r * 0.98, 0.42, const Color(0xFFD8DCE0));
    }
    s.linie(mulde, const Color(0xAA9AA0A8), 0.4);
    // Farbbandspulen.
    for (final v in const [0.155, 0.845]) {
      final o = Offset(x(v), y(0.3)), q = k.width * 0.085;
      s.metall(kreisPfad(o, q), const Color(0xFF6E757E), h: 0.6);
      s.koerper(kreisPfad(o, q * 0.72), const Color(0xFF1B1D22), h: 0);
      s.metall(kreisPfad(o, q * 0.2), const Color(0xFFC4C8CC), h: 0.2);
    }
    // Vier Reihen Tasten und die Leertaste.
    final t = k.width * 0.031;
    for (var reihe = 0; reihe < 4; reihe++) {
      for (var i = 0; i < 10; i++) {
        final o = Offset(x(0.135 + 0.078 * i + 0.012 * reihe), y(0.6 + 0.085 * reihe));
        s.metall(kreisPfad(o, t), const Color(0xFFB9BEC4), h: 0.8);
        s.koerper(kreisPfad(o, t * 0.8), const Color(0xFFEFE8D6), h: 0, kante: 0);
        // Nur angedeutete Zeichen: zwei, drei Striche.
        final ecken = [Offset(-t * 0.28, -t * 0.32), Offset(t * 0.28, -t * 0.32), Offset(-t * 0.28, t * 0.32), Offset(t * 0.28, t * 0.32), Offset(0, -t * 0.32), Offset(0, t * 0.32), Offset(-t * 0.28, 0)];
        Offset ecke() => ecken[(z.naechste() * ecken.length).floor()];
        final a = ecke(), e = ecke(), u = ecke();
        s.linie(Path()..moveTo(o.dx + a.dx, o.dy + a.dy)..lineTo(o.dx + e.dx, o.dy + e.dy)..lineTo(o.dx + u.dx, o.dy + u.dy), const Color(0xCC2B2622), 0.22);
      }
    }
    s.koerper(_eck(Rect.fromLTRB(x(0.27), y(0.925), x(0.73), y(0.965)), 0.8), const Color(0xFF15171A), h: 0.6, glanz: 0.4);
  }

  /// Rückwand und Seiten eines Schranks.
  void _schrankkasten(Color f) {
    final n = math.max(4, (b / 13).round()), w = b / n;
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTWH(i * w, 0, w, h);
      _brett(r, ton(f, -0.3), quer: false, dichte: 0.7);
      c.drawRect(Rect.fromLTWH(r.right - 0.35, 0, 0.4, h), Paint()..color = const Color(0xAA0F0804));
    }
    final d = math.min(b, h) * 0.06;
    for (final links in const [true, false]) {
      final r = Rect.fromLTWH(links ? 0 : b - d, 0, d, h);
      _brett(r, ton(f, links ? -0.12 : 0.12), quer: false, dichte: 0.8);
      final t = Rect.fromLTWH(links ? d : b - d - 4, 0, 4, h);
      c.drawRect(t, Paint()..shader = LinearGradient(begin: links ? Alignment.centerLeft : Alignment.centerRight, end: links ? Alignment.centerRight : Alignment.centerLeft, colors: const [Color(0xAA050302), Color(0x00050302)]).createShader(t));
    }
  }

  /// Ein Brett, auf dem etwas steht: Oberkante bei [y].
  void _bord(double y, Color f) {
    final dick = math.min(b, h) * 0.034;
    final unten = Rect.fromLTWH(0, y + dick, b, dick * 3);
    c.drawRect(unten, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xAA050302), Color(0x00050302)]).createShader(unten));
    final tiefe = Rect.fromLTWH(0, y - dick * 1.1, b, dick * 1.1);
    _brett(tiefe, ton(f, -0.18), dichte: 0.8);
    _brett(Rect.fromLTWH(0, y, b, dick), ton(f, 0.12), dichte: 0.9);
    c.drawRect(Rect.fromLTWH(0, y, b, 0.3), Paint()..color = const Color(0x55FFE6C0));
  }

  /// Kleiderschrank: Stange mit Bügeln, unten der Boden, in hohen Schränken darüber ein Fach.
  void _schrank(Color f) {
    _schrankkasten(f);
    final y = Untergrund.stange(h);
    if (y > 28) {
      // Auf dem Fach stehen zwei Hutschachteln.
      _bord(y - 8, f);
      for (final (x, w, l, farbe) in [(b * 0.34, 17.0, 11.0, const Color(0xFF6E7F8C)), (b * 0.7, 13.0, 8.5, const Color(0xFF9A6B62))]) {
        final u = y - 7.8;
        s.koerper(_eck(Rect.fromLTWH(x - w / 2, u - l, w, l), 0.8), farbe, h: 1);
        for (var i = 1; i < 6; i++) {
          s.strich(Offset(x - w / 2 + w * i / 6, u - l + 3), Offset(x - w / 2 + w * i / 6, u - 0.3), const Color(0x2EFFFFFF), 0.5);
        }
        s.koerper(_eck(Rect.fromLTWH(x - w / 2 - 0.5, u - l - 0.4, w + 1, 3), 0.8), ton(farbe, 0.12), h: 0.5);
        s.koerper(_eck(Rect.fromLTWH(x - 0.7, u - l, 1.4, l)), const Color(0xFFD9C9A4), h: 0.1);
      }
    }
    s.metall(_eck(Rect.fromLTRB(0, y - 0.7, b, y + 0.8)), const Color(0xFFB8963F), h: 1);
    for (var x = b * 0.12 + z.zwischen(0, 3); x < b * 0.92; x += z.zwischen(9, 16)) {
      final o = Offset(x, y - 0.2), l = z.zwischen(8, 9.5);
      s.strang(Path()..moveTo(o.dx - 0.9, o.dy + 0.4)..arcToPoint(o + const Offset(0.9, 0.6), radius: const Radius.circular(1.2))..quadraticBezierTo(o.dx + 0.6, o.dy + 2.4, o.dx, o.dy + 3), const Color(0xFFB9BEC4), 0.34);
      final p = Path()
        ..moveTo(o.dx, o.dy + 2.7)
        ..quadraticBezierTo(o.dx + l * 0.4, o.dy + 3.2, o.dx + l * 0.62, o.dy + 6.4)
        ..lineTo(o.dx - l * 0.62, o.dy + 6.4)
        ..quadraticBezierTo(o.dx - l * 0.4, o.dy + 3.2, o.dx, o.dy + 2.7);
      s.strang(p, const Color(0xFFA9793F), 0.8, h: 0.8);
    }
    final boden = h * Untergrund.schrankboden;
    _bord(boden, f);
    _brett(Rect.fromLTRB(0, boden + math.min(b, h) * 0.034, b, h), ton(f, -0.1));
  }

  /// Der Schrank mit den Rührlöffeln: oben eine Leiste mit Messinghaken, unten der Boden voller Kakaostaub.
  void _loeffelschrank(Color f) {
    _schrankkasten(f);
    final dick = math.min(b, h) * 0.07, y = Untergrund.loeffelhaken(h) - 1 - dick * 0.6;
    final schatten = Rect.fromLTWH(0, y + dick, b, dick * 0.8);
    c.drawRect(schatten, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x99050302), Color(0x00050302)]).createShader(schatten));
    _brett(Rect.fromLTWH(0, y, b, dick), ton(f, 0.16), dichte: 0.9);
    c.drawRect(Rect.fromLTWH(0, y, b, 0.3), Paint()..color = const Color(0x66FFE6C0));
    for (var i = 1; i <= 7; i++) {
      final o = Offset(b * i / 8, y + dick * 0.5);
      s.metall(_eck(Rect.fromCenter(center: o, width: 1.7, height: dick * 0.7), 0.4), const Color(0xFFB8963F), h: 0.4);
      s.strang(Path()..moveTo(o.dx, o.dy - 0.4)..cubicTo(o.dx + 0.2, o.dy + 2.4, o.dx + 2.2, o.dy + 2.4, o.dx + 1.9, o.dy + 0.5), const Color(0xFFC9A54A), 0.42);
    }
    final boden = h * 0.93;
    _bord(boden, f);
    _brett(Rect.fromLTRB(0, boden + math.min(b, h) * 0.034, b, h), ton(f, -0.1));
    for (var i = 0; i < 90; i++) {
      s.kreis(Offset(z.zwischen(b * 0.05, b * 0.95), boden - z.zwischen(0, 1.6)), z.zwischen(0.06, 0.2), const Color(0x884A2A1C));
    }
  }

  /// Offenes Regal mit drei Brettern.
  void _regal(Color f) {
    _schrankkasten(f);
    for (final y in Untergrund.borde) {
      _bord(h * y, f);
    }
  }

  /// Ofen: rußiges Eisen mit Nieten.
  void _ofenwand(Path p, double licht) {
    c.save();
    c.clipPath(p);
    final r = p.getBounds();
    const f = Color(0xFF3B3E45);
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ton(f, 0.2 + licht), ton(f, licht), ton(f, licht - 0.3)]).createShader(r));
    s.koernung(_eck(r), (r.width * r.height * 2).round(), const Color(0x26FFFFFF), const Color(0x55000000), r: 0.12);
    for (var i = 0; i < 9; i++) {
      s.hauch(Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), z.zwischen(2, 6), i.isEven ? const Color(0x558A4A22) : const Color(0x66050403));
    }
    final quer = r.width > r.height, lang = quer ? r.width : r.height;
    for (var t = 6.0; t < lang; t += 11) {
      s.metall(kreisPfad(quer ? Offset(r.left + t, r.center.dy) : Offset(r.center.dx, r.top + t), 0.75), const Color(0xFF6A6E76), h: 0.25);
    }
    c.restore();
    s.linie(p, const Color(0xCC060504), 0.3);
  }
}
