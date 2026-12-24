part of 'untergrund.dart';

/// Was jemand trägt oder bei sich hat: eine offene Tasche, das Futter einer Jacke, ein Kittel, ein
/// Helm von innen. Dazu das Tischchen, auf dem so etwas liegt.
extension _Kleidung on Untergrund {
  /// Gestrichelte Naht entlang [p].
  void _naht(Path p, Color f, {double stich = 1.3, double luecke = 0.8, double breite = 0.24}) {
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += stich + luecke) {
        final q = m.extractPath(d, math.min(d + stich, m.length));
        s.linie(q.shift(const Offset(0.1, 0.16)), const Color(0x66000000), breite);
        s.linie(q, f, breite);
      }
    }
  }

  /// Von oben in eine offene Stofftasche geschaut: ein dicker Saum, der nach innen fällt, Riemen und Schnalle.
  void _tasche() {
    final d = _wandstaerke, f = farbe ?? const Color(0xFF7A5B42), loch = oeffnung('tasche');
    Path rund(double raus) => _eck(innen.inflate(raus), innen.shortestSide * 0.24 + raus);
    // Nach unten wird es dunkler, der Stoff hängt in Falten.
    c
      ..save()
      ..clipPath(loch);
    for (final (breit, dunkel) in const [(0.34, 0x2E000000), (0.18, 0x44000000), (0.08, 0x66000000)]) {
      c.drawPath(
        loch,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = innen.shortestSide * breit
          ..color = Color(dunkel)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, innen.shortestSide * 0.03),
      );
    }
    final mitte = innen.center;
    for (final m in loch.computeMetrics()) {
      for (var i = 0; i < 26; i++) {
        final t = m.getTangentForOffset(m.length * (i + z.zwischen(-0.3, 0.3)) / 26);
        if (t == null) continue;
        final rein = (mitte - t.position) / (mitte - t.position).distance, l = z.zwischen(0.1, 0.24) * innen.shortestSide, seit = Offset(-rein.dy, rein.dx) * z.zwischen(-3, 3);
        final e = t.position + rein * l + seit, breit = z.zwischen(0.9, 1.8), q = t.position + rein * l * 0.5;
        final falte = Path()..moveTo(t.position.dx, t.position.dy)..quadraticBezierTo(q.dx, q.dy, e.dx, e.dy);
        for (final (weg, farbe) in [(Offset(breit * 0.6, breit * 0.4), ton(f, -0.7).withValues(alpha: 0.5)), (Offset.zero, ton(f, 0.4).withValues(alpha: 0.3))]) {
          c.drawPath(falte.shift(weg), Paint()..style = PaintingStyle.stroke..strokeWidth = breit..strokeCap = StrokeCap.round..color = farbe..maskFilter = MaskFilter.blur(BlurStyle.normal, breit * 0.6));
        }
      }
    }
    c.restore();

    final aussen = rund(d * 0.55);
    c
      ..save()
      ..clipPath(Path()..fillType = PathFillType.evenOdd..addRect(alles)..addPath(aussen, Offset.zero));
    _dielen(const Color(0xFF3E2718), breite: 15);
    c
      ..drawPath(
        aussen.shift(const Offset(0.8, 1.2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = d * 1.1
          ..color = const Color(0xA6040302)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, d * 0.32),
      )
      ..restore();

    // Der Riemen kommt auf beiden Seiten hinter dem Saum hervor.
    for (final (x, raus) in [(innen.left + d * 0.2, -d * 0.1), (innen.right - d * 0.2, b + d * 0.1)]) {
      s.strang(Path()..moveTo(x, innen.top + d * 1.7)..quadraticBezierTo(raus, h * 0.5, x, innen.bottom - d * 1.7), ton(f, -0.42), d * 0.5, h: 0.5, glanz: false);
    }

    // Der Saum: dicker Stoff, einmal umgeschlagen.
    final saum = Path()..fillType = PathFillType.evenOdd..addPath(aussen, Offset.zero)..addPath(loch, Offset.zero);
    c.drawPath(saum, Paint()..shader = SweepGradient(colors: [for (final t in const [0.02, -0.12, 0.2, 0.26, 0.1, -0.06, 0.02]) ton(f, t)]).createShader(alles));
    s.koernung(saum, (b * h * 0.35).round(), const Color(0x22FFFFFF), const Color(0x30000000), r: 0.1);
    s.linie(loch, const Color(0xCC0A0604), 0.5);
    s.linie(aussen, const Color(0x99000000), 0.25);
    s.linie(rund(d * 0.5), ton(f, 0.5).withValues(alpha: 0.5), 0.2);
    _naht(rund(d * 0.14), ton(f, 0.55));
    _naht(rund(d * 0.4), ton(f, 0.55));

    // Lasche mit Schnalle, unten in der Mitte.
    final u = Offset(b / 2, innen.bottom + d * 0.32), sb = innen.shortestSide * 0.1;
    s.koerper(eckPfad(u, sb * 1.05, d * 1.25, 0.7), ton(f, -0.35), h: 0.5);
    final rahmen = Path()..fillType = PathFillType.evenOdd..addPath(eckPfad(u, sb * 1.5, d * 0.78, 0.6), Offset.zero)..addPath(eckPfad(u, sb * 1.08, d * 0.44, 0.3), Offset.zero);
    s.metall(rahmen, const Color(0xFFC79A3F), h: 0.4);
    s.metall(eckPfad(u + Offset(0, d * 0.05), 0.55, d * 0.72, 0.2), const Color(0xFFC79A3F), h: 0.3);
  }

  /// Die aufgeschlagene Innenseite einer Jacke: links das Revers aus dem Oberstoff, sonst glänzendes
  /// Futter, in der Mitte die Innentasche. Ihr Beutel zeichnet sich unter dem Futter ab.
  void _jacke(Color f) {
    final futter = Color.lerp(ton(f, 0.12), const Color(0xFF6A3A44), 0.55)!;
    c.drawRect(alles, _verlauf(futter));
    // Webstreifen im Futter.
    for (var x = 0.0; x < b; x += 5.2) {
      s.strich(Offset(x, 0), Offset(x - 2, h), ton(futter, 0.35).withValues(alpha: 0.28), 0.34);
      s.strich(Offset(x + 0.7, 0), Offset(x - 1.3, h), ton(futter, -0.4).withValues(alpha: 0.24), 0.22);
    }
    // Weiche Falten, die von der Schulter fallen.
    for (var i = 0; i < 9; i++) {
      final x = b * (0.22 + i * 0.1) + z.zwischen(-2, 2), breit = z.zwischen(2.5, 5.5);
      final q = Path()..moveTo(x, -4)..quadraticBezierTo(x + z.zwischen(-9, 9), h * 0.5, x + z.zwischen(-7, 7), h + 4);
      c.drawPath(q, Paint()..style = PaintingStyle.stroke..strokeWidth = breit..color = ton(futter, 0.6).withValues(alpha: 0.2)..maskFilter = MaskFilter.blur(BlurStyle.normal, breit * 0.6));
      c.drawPath(q.shift(Offset(breit, 0)), Paint()..style = PaintingStyle.stroke..strokeWidth = breit..color = ton(futter, -0.7).withValues(alpha: 0.3)..maskFilter = MaskFilter.blur(BlurStyle.normal, breit * 0.6));
    }

    // Der Beutel der Tasche: eine Naht, die sich durchdrückt.
    final m = Offset(b * 0.47, h * 0.36), tb = math.min(b * 0.52, 58.0), hoch = h * 0.4;
    final beutel = Path()
      ..moveTo(m.dx - tb / 2, m.dy)
      ..lineTo(m.dx - tb / 2 + 1, m.dy + hoch - 4)
      ..quadraticBezierTo(m.dx - tb / 2 + 1, m.dy + hoch, m.dx - tb / 2 + 5, m.dy + hoch)
      ..lineTo(m.dx + tb / 2 - 5, m.dy + hoch)
      ..quadraticBezierTo(m.dx + tb / 2 - 1, m.dy + hoch, m.dx + tb / 2 - 1, m.dy + hoch - 4)
      ..lineTo(m.dx + tb / 2, m.dy)
      ..close();
    s.schatten(beutel, h: 1.6, staerke: 0.5);
    c.drawPath(beutel, Paint()..shader = _senkrecht(beutel.getBounds(), [ton(futter, -0.34), ton(futter, -0.06), ton(futter, 0.1)], const [0, 0.35, 1]));
    c.save();
    c.clipPath(beutel);
    for (var x = m.dx - tb / 2; x < m.dx + tb / 2; x += 5.2) {
      s.strich(Offset(x, m.dy), Offset(x - 1, m.dy + hoch), ton(futter, 0.35).withValues(alpha: 0.24), 0.3);
    }
    c.restore();
    _naht(beutel, ton(futter, 0.5).withValues(alpha: 0.8));
    // Der Eingriff steht offen, der Schlitz ist mit Oberstoff eingefasst.
    final schlitz = Path()
      ..moveTo(m.dx - tb / 2 - 1, m.dy)
      ..quadraticBezierTo(m.dx, m.dy - h * 0.045, m.dx + tb / 2 + 1, m.dy)
      ..quadraticBezierTo(m.dx, m.dy + h * 0.075, m.dx - tb / 2 - 1, m.dy)
      ..close();
    c.drawPath(schlitz, Paint()..color = const Color(0xE60A0608));
    final lippe = Path()
      ..moveTo(m.dx - tb / 2 - 2, m.dy + 0.2)
      ..quadraticBezierTo(m.dx, m.dy + h * 0.075, m.dx + tb / 2 + 2, m.dy + 0.2);
    s.strang(lippe, ton(f, 0.1), 2.4, h: 0.7, glanz: false);
    _naht(lippe.shift(const Offset(0, 0.9)), ton(f, 0.6), breite: 0.18);
    s.strang(Path()..moveTo(m.dx - tb / 2 - 2, m.dy)..quadraticBezierTo(m.dx, m.dy - h * 0.045, m.dx + tb / 2 + 2, m.dy), ton(f, -0.05), 2.2, h: 0.5, glanz: false);
    // Knopf und Schlaufe.
    s.strang(Path()..moveTo(m.dx - 1.2, m.dy - h * 0.03)..quadraticBezierTo(m.dx, m.dy + h * 0.02, m.dx + 1.2, m.dy - h * 0.03), ton(f, 0.3), 0.4, h: 0.3);

    // Ein gewebtes Schildchen über der Tasche.
    final schild = eckPfad(Offset(m.dx, h * 0.17), 17, math.min(7, h * 0.1), 0.4);
    s.koerper(schild, const Color(0xFFE2D5B8), h: 0.3);
    _naht(eckPfad(Offset(m.dx, h * 0.17), 15.6, math.min(5.6, h * 0.08), 0.3), const Color(0xFFB08A3E), breite: 0.2);
    s.metall(gedreht(eckPfad(Offset.zero, 2.6, 2.6, 0.2), math.pi / 4, Offset(m.dx, h * 0.17)), const Color(0xFFB08A3E), h: 0.1);

    // Rechts das Revers aus Oberstoff mit Knopflöchern, links der Ärmelansatz.
    void oberstoff(Path p) {
      s.koerper(p, f, h: 1.6, glanz: 0.08);
      c.save();
      c.clipPath(p);
      final g = p.getBounds();
      final w = Paint()..strokeWidth = 0.14;
      for (var x = g.left - g.height; x < g.right; x += 0.9) {
        c.drawLine(Offset(x, g.top), Offset(x + g.height, g.bottom), w..color = const Color(0x1EFFFFFF));
        c.drawLine(Offset(x + 0.4, g.top), Offset(x + 0.4 + g.height, g.bottom), w..color = const Color(0x24000000));
      }
      c.restore();
    }

    final revers = Path()
      ..moveTo(b * 0.86, -2)
      ..quadraticBezierTo(b * 0.82, h * 0.3, b * 0.88, h * 0.5)
      ..quadraticBezierTo(b * 0.9, h * 0.8, b * 0.89, h + 2)
      ..lineTo(b + 2, h + 2)
      ..lineTo(b + 2, -2)
      ..close();
    oberstoff(revers);
    _naht(
      Path()
        ..moveTo(b * 0.875, -2)
        ..quadraticBezierTo(b * 0.835, h * 0.3, b * 0.893, h * 0.5)
        ..quadraticBezierTo(b * 0.913, h * 0.8, b * 0.903, h + 2),
      ton(f, 0.55),
    );
    for (final y in [h * 0.62, h * 0.86]) {
      s.strang(Path()..moveTo(b * 0.93, y)..lineTo(b * 0.97, y - 0.4), ton(f, 0.4), 0.9, h: 0.1, glanz: false);
      s.strich(Offset(b * 0.934, y), Offset(b * 0.966, y - 0.35), const Color(0xEE050506), 0.34);
    }
    final aermel = Path()
      ..moveTo(-2, h * 0.02)
      ..quadraticBezierTo(b * 0.13, h * 0.2, b * 0.1, h * 0.56)
      ..quadraticBezierTo(b * 0.07, h * 0.72, -2, h * 0.76)
      ..close();
    s.schatten(aermel, h: 1.4, staerke: 0.6);
    c.drawPath(aermel, Paint()..shader = RadialGradient(center: Alignment.centerLeft, radius: 1.1, colors: [const Color(0xFF07060A), ton(futter, -0.72), ton(futter, -0.2)], stops: const [0, 0.55, 1]).createShader(aermel.getBounds()));
    s.strang(Path()..moveTo(-2, h * 0.02)..quadraticBezierTo(b * 0.13, h * 0.2, b * 0.1, h * 0.56)..quadraticBezierTo(b * 0.07, h * 0.72, -2, h * 0.76), ton(futter, 0.12), 1.2, h: 0.4, glanz: false);
  }

  /// Ein Kittel, auf dem Tisch ausgebreitet: Knopfleiste, zwei Taschen, die Ärmel nach außen gelegt.
  void _kittel(Color f) {
    _dielen(const Color(0xFF5A3B24), breite: 13);
    c.drawRect(alles, Paint()..color = const Color(0x40100804));
    void stoff(Path p, {double hoehe = 1.2, double t = 0}) {
      s.koerper(p, ton(f, t), h: hoehe, glanz: 0.1, tief: 0.16);
      s.koernung(p, (p.getBounds().width * p.getBounds().height * 0.8).round(), const Color(0x2AFFFFFF), const Color(0x1E4A3A20), r: 0.09);
    }

    void falte(Offset a, Offset e, double biegung) {
      final q = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + e.dx) / 2 + biegung, (a.dy + e.dy) / 2, e.dx, e.dy);
      c.drawPath(q.shift(const Offset(0.7, 0.5)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..strokeCap = StrokeCap.round..color = ton(f, -0.6).withValues(alpha: 0.34)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
      c.drawPath(q, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..strokeCap = StrokeCap.round..color = ton(f, 0.6).withValues(alpha: 0.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
    }

    // Die Ärmel liegen unter dem Rumpf hervor, die Bündchen unten.
    for (final links in const [true, false]) {
      double x(double t) => links ? b * t : b * (1 - t);
      final arm = Path()
        ..moveTo(x(0.36), h * 0.04)
        ..quadraticBezierTo(x(0.14), h * 0.1, x(0.05), h * 0.8)
        ..lineTo(x(0.25), h * 0.86)
        ..quadraticBezierTo(x(0.28), h * 0.5, x(0.38), h * 0.4)
        ..close();
      s.schatten(arm, h: 2, staerke: 0.6);
      stoff(arm, t: -0.05);
      c.save();
      c.clipPath(arm);
      for (var i = 0; i < 5; i++) {
        final y = h * (0.2 + i * 0.13);
        falte(Offset(x(0.07 + i * 0.004), y + 3), Offset(x(0.27), y - 1), links ? 1.5 : -1.5);
      }
      c.restore();
      final buendchen = Path()
        ..moveTo(x(0.045), h * 0.78)
        ..lineTo(x(0.255), h * 0.84)
        ..lineTo(x(0.25), h * 0.94)
        ..lineTo(x(0.035), h * 0.88)
        ..close();
      stoff(buendchen, t: 0.08);
      _naht(Path()..moveTo(x(0.055), h * 0.8)..lineTo(x(0.245), h * 0.855), ton(f, -0.3));
      s.koerper(kreisPfad(Offset(x(0.215), h * 0.885), 0.9), const Color(0xFFE9E0CC), h: 0.3);
    }
    final rumpf = Path()
      ..moveTo(b * 0.36, -2)
      ..quadraticBezierTo(b * 0.29, h * 0.1, b * 0.3, h * 0.36)
      ..lineTo(b * 0.275, h + 2)
      ..lineTo(b * 0.725, h + 2)
      ..lineTo(b * 0.7, h * 0.36)
      ..quadraticBezierTo(b * 0.71, h * 0.1, b * 0.64, -2)
      ..close();
    s.schatten(rumpf, h: 2.4, staerke: 0.6);
    stoff(rumpf);
    c.save();
    c.clipPath(rumpf);
    falte(Offset(b * 0.33, h * 0.12), Offset(b * 0.42, h * 0.62), 3);
    falte(Offset(b * 0.66, h * 0.16), Offset(b * 0.6, h * 0.7), -3);
    falte(Offset(b * 0.32, h * 0.56), Offset(b * 0.31, h), 1);
    falte(Offset(b * 0.67, h * 0.5), Offset(b * 0.69, h), -1);
    c.restore();
    // Kragen, Leiste und Knöpfe.
    for (final links in const [true, false]) {
      double x(double t) => links ? b * t : b * (1 - t);
      stoff(vieleck([Offset(x(0.5), h * 0.1), Offset(x(0.385), -2), Offset(x(0.35), h * 0.02), Offset(x(0.43), h * 0.19)]), hoehe: 0.8, t: 0.1);
    }
    final leiste = _eck(Rect.fromLTRB(b / 2 - 2.6, h * 0.11, b / 2 + 2.6, h + 2));
    stoff(leiste, hoehe: 0.4, t: 0.06);
    _naht(Path()..moveTo(b / 2 - 1.9, h * 0.13)..lineTo(b / 2 - 1.9, h), ton(f, -0.3));
    for (final y in [0.24, 0.45, 0.66, 0.87]) {
      s.koerper(kreisPfad(Offset(b / 2 + 0.3, h * y), 1.15), const Color(0xFFE9E0CC), h: 0.35);
      for (final o in const [Offset(-0.3, 0), Offset(0.3, 0)]) {
        s.kreis(Offset(b / 2 + 0.3, h * y) + o, 0.16, const Color(0xCC2A2018));
      }
    }
    // Zwei aufgesetzte Taschen.
    for (final x in [b * 0.385, b * 0.615]) {
      final t = Rect.fromCenter(center: Offset(x, h * 0.76), width: b * 0.13, height: h * 0.25);
      stoff(_eck(t, 0.8), hoehe: 0.6, t: 0.03);
      _naht(_eck(t.deflate(0.7), 0.6), ton(f, -0.3));
      s.strich(t.topLeft + const Offset(0.4, 0.3), t.topRight + const Offset(-0.4, 0.3), const Color(0x88201408), 0.5);
    }
  }

  /// Von unten in einen Helm geschaut: rundum Stahl, ein Lederband, vorn der Sehschlitz, durch den es hell wird.
  void _helm(Color f) {
    c.drawRect(alles, Paint()..color = const Color(0xFF15120F));
    final aussen = _eck(alles.deflate(math.min(b, h) * 0.02), math.min(b, h) * 0.44);
    s.metall(aussen, f, h: 1.4);
    final loch = _eck(alles.deflate(math.min(b, h) * 0.07), math.min(b, h) * 0.4), g = loch.getBounds();
    c.save();
    c.clipPath(loch);
    c.drawRect(alles, Paint()..shader = RadialGradient(center: const Alignment(0, 0.1), radius: 0.8, colors: [ton(f, -0.1), ton(f, -0.3), ton(f, -0.66)], stops: const [0, 0.55, 1]).createShader(g));
    // Getriebener Stahl: flache Dellen vom Hammer.
    for (var i = 0; i < b * h * 0.05; i++) {
      final o = Offset(z.zwischen(0, b), z.zwischen(0, h)), r = z.zwischen(1.2, 2.8);
      s.hauch(o, r, const Color(0x16FFFFFF));
      s.hauch(o + const Offset(0.7, 0.8), r, const Color(0x24000000));
    }
    // Der Grat läuft von vorn nach hinten.
    s.strich(Offset(b / 2, g.top), Offset(b / 2, g.bottom), const Color(0x66000000), 1.1);
    s.strich(Offset(b / 2 - 0.7, g.top), Offset(b / 2 - 0.7, g.bottom), const Color(0x44FFFFFF), 0.4);
    // Sehschlitz und Atemlöcher.
    final y = h * 0.3;
    for (final links in const [true, false]) {
      final r = Rect.fromLTRB(links ? b * 0.2 : b * 0.535, y - 1, links ? b * 0.465 : b * 0.8, y + 1);
      s.hauch(r.center, r.width * 0.5, const Color(0x2EFFE2B0));
      s.linie(_eck(r.inflate(0.5), 1.2), ton(f, 0.3), 0.5);
      c.drawPath(_eck(r, 0.9), Paint()..shader = _senkrecht(r, const [Color(0xFFFFE9BE), Color(0xFFD9A45A)]));
    }
    for (var i = 0; i < 12; i++) {
      final o = Offset(b * (0.3 + (i % 6) * 0.08), h * (0.4 + (i ~/ 6) * 0.055) + (i.isEven ? 0 : 0.6));
      s.kreis(o, 0.9, ton(f, 0.25));
      s.kreis(o, 0.62, const Color(0xFFE0B06A));
    }
    c.restore();
    // Das Lederband, das den Kopf hält.
    final band = Path()..fillType = PathFillType.evenOdd..addPath(loch, Offset.zero)..addPath(_eck(g.deflate(3.6), math.min(b, h) * 0.36), Offset.zero);
    s.koerper(band, const Color(0xFF5A3A24), h: 0.8);
    _naht(_eck(g.deflate(2.9), math.min(b, h) * 0.37), const Color(0xFFC9A06A));
    for (final m in _eck(alles.deflate(math.min(b, h) * 0.045), math.min(b, h) * 0.42).computeMetrics()) {
      for (var i = 0; i < 18; i++) {
        if (m.getTangentForOffset(m.length * i / 18) case final t?) s.metall(kreisPfad(t.position, 0.75), ton(f, 0.2), h: 0.4);
      }
    }
  }

  /// Ein Spieltisch von oben: Tuch in der Farbe [f], breiter Holzrand mit Einlage, in den Ecken
  /// die Mulden für das Spielgeld.
  void _spieltisch(Color f) {
    _teppich(const Color(0xFF3A2226));
    c.drawRect(alles, Paint()..color = const Color(0x59080406));
    const holz = Color(0xFF5E3520);
    final k = math.min(b, h), r = alles.deflate(k * 0.035), rund = k * 0.1, rand = k * 0.085;
    s.schatten(_eck(r, rund), h: 4, staerke: 0.8);
    c.save();
    c.clipPath(_eck(r, rund));
    _brett(r, holz, dichte: 1.3);
    c.restore();
    s.linie(_eck(r.deflate(0.4), rund), ton(holz, 0.45).withValues(alpha: 0.8), 0.7);
    s.linie(_eck(r.deflate(rand * 0.46), rund * 0.8), const Color(0xCCD9B06A), 0.45);
    final innen = r.deflate(rand), tuch = _eck(innen, rund * 0.55);
    c.save();
    c.clipPath(tuch);
    c.drawRect(innen, Paint()..color = f);
    // Kurzer Flor, an manchen Stellen blank gespielt.
    for (var i = 0; i < 1500; i++) {
      final o = Offset(z.zwischen(innen.left, innen.right), z.zwischen(innen.top, innen.bottom));
      s.strich(o, o + Offset(z.zwischen(-0.5, 0.5), z.zwischen(0.2, 0.8)), ton(f, z.zwischen(-0.3, 0.26)).withValues(alpha: 0.5), 0.16);
    }
    s.hauch(innen.center, k * 0.5, const Color(0x1FFFF3D0));
    s.hauch(Offset(innen.left + innen.width * 0.26, innen.bottom), k * 0.2, const Color(0x1AFFF3D0));
    s.linie(tuch, const Color(0x99060A06), 2.6);
    c.restore();
    s.linie(tuch, ton(holz, -0.6), 0.5);
    final mulde = k * 0.062;
    for (final (x, y) in const <(double, double)>[(0, 0), (1, 0), (0, 1), (1, 1)]) {
      final m = Offset(x == 0 ? innen.left + mulde * 1.5 : innen.right - mulde * 1.5, y == 0 ? innen.top + mulde * 1.5 : innen.bottom - mulde * 1.5);
      _einlass(kreisPfad(m, mulde), ton(holz, -0.25));
    }
  }

  /// Eine ausgedrehte Mulde im Holz: oben Schatten, unten fängt der Rand Licht.
  void _einlass(Path p, Color f) {
    s.koerper(p, f, h: 0, glanz: 0, tief: 0.3);
    c.save();
    c.clipPath(p);
    final r = p.getBounds();
    c.drawRect(r, Paint()..shader = _senkrecht(r, const [Color(0x99000000), Color(0x22000000), Color(0x22FFE6C0)]));
    c.restore();
    s.linie(p, ton(f, 0.5).withValues(alpha: 0.7), 0.35);
  }

  /// Ein kleiner Tisch aus poliertem Holz, von oben: gedrechselter Rand, eingelegtes Band.
  void _tischchen(Color f) {
    _teppich(const Color(0xFF35252A));
    c.drawRect(alles, Paint()..color = const Color(0x59080406));
    final r = alles.deflate(math.min(b, h) * 0.055), rund = math.min(b, h) * 0.36;
    s.schatten(_eck(r, rund), h: 4, staerke: 0.8);
    c.save();
    c.clipPath(_eck(r, rund));
    _brett(r, f, dichte: 1.2);
    c.restore();
    s.linie(_eck(r.deflate(0.5), rund), ton(f, 0.4).withValues(alpha: 0.75), 0.7);
    s.linie(_eck(r.deflate(1.5), rund), ton(f, -0.55), 0.6);
    s.linie(_eck(r.deflate(4.2), rund - 3), const Color(0xCCD9B06A), 0.5);
    s.linie(_eck(r.deflate(5), rund - 3.6), ton(f, -0.5), 0.3);
    s.hauch(Offset(b * 0.3, h * 0.24), math.min(b, h) * 0.34, const Color(0x24FFF1DC));
  }
}
