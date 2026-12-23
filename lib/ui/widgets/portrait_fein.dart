part of 'portrait.dart';

/// Was nur große Büsten zeigen: einzelne Haare, Gewebe, Hautstruktur und das
/// Licht eines Filmsets (Führungslicht links, Schatten rechts, Kante von hinten).
extension _PortraetFein on PortraitPainter {
  /// Füllt [form] mit einzelnen Haaren. Ihre Richtung kommt aus den Bahnen von
  /// [von] nach [nach]; auch wo keine Bahn liegt, folgen sie der nächsten. Sie
  /// bündeln sich zu Strähnen, ein Glanzband läuft quer darüber.
  void _straehnen(Canvas c, FigurAussehen a, _Masse m, Path form, (Offset, Offset, Offset) von, (Offset, Offset, Offset) nach, {required Offset bauch, required double glanz}) {
    final f = _haarTon(a), z = math.Random(a.variante * 31 + form.getBounds().width.round());
    final feld = form.getBounds();
    c.drawPath(form, _stift(shade(f, -0.6).withValues(alpha: 0.5), 0.4));
    c.drawPath(form, _haarFarbe(a, feld));
    // Stützpunkte: Ort, Richtung, Lage quer (t) und längs (u).
    final stuetzen = <(Offset, Offset, double, double)>[];
    for (var i = 0; i <= 12; i++) {
      final t = i / 12, p = _aufKurve(von.$1, von.$2, von.$3, t), q = _aufKurve(nach.$1, nach.$2, nach.$3, t), k = Offset.lerp(p, q, 0.5)! + bauch * 0.9;
      for (var j = 0; j <= 8; j++) {
        final u = j / 8, d = (k - p) * (2 * (1 - u)) + (q - k) * (2 * u), l = d.distance;
        if (l > 0.01) stuetzen.add((_aufKurve(p, k, q, u), d / l, t, u));
      }
    }
    (Offset, double, double) fluss(Offset o) {
      var d = Offset.zero, t = 0.0, u = 0.0, g = 0.0;
      for (final s in stuetzen) {
        final w = 1 / (math.pow((s.$1 - o).distanceSquared, 2) + 0.05);
        d += s.$2 * w;
        t += s.$3 * w;
        u += s.$4 * w;
        g += w;
      }
      final l = d.distance;
      return (l < 1e-9 ? const Offset(0, 1) : d / l, t / g, u / g);
    }

    void haar(Offset o, double laenge, Color farbe, double breite) {
      final d1 = fluss(o).$1, k = o + d1 * laenge * 0.5, d2 = fluss(k + d1 * laenge * 0.25).$1;
      final e = k + d2 * laenge * 0.5;
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy)
          ..quadraticBezierTo(k.dx, k.dy, e.dx, e.dy),
        _stift(farbe, breite),
      );
    }

    // Abstehende Härchen nur am Umriss, nie im Gesicht.
    c.save();
    c.clipPath(Path.combine(PathOperation.difference, Path()..addRect(feld.inflate(4)), m.gesicht));
    for (final metrik in form.computeMetrics()) {
      for (var i = 0; i < 34; i++) {
        final n = metrik.getTangentForOffset(z.nextDouble() * metrik.length);
        if (n != null && n.position.dy < m.augenY - 6) haar(n.position.translate(z.nextDouble() * 0.6 - 0.3, -0.1 - z.nextDouble() * 0.3), 0.8 + z.nextDouble() * 1.5, shade(f, 0.08).withValues(alpha: 0.4), 0.11);
      }
    }
    c.restore();
    c.save();
    c.clipPath(form);
    final zahl = (feld.width * feld.height * 1.5).round().clamp(120, 1500), buendel = 9 + a.variante % 4;
    for (var i = 0; i < zahl; i++) {
      final o = Offset(feld.left + z.nextDouble() * feld.width, feld.top + z.nextDouble() * feld.height);
      final (_, t, u) = fluss(o);
      final w = z.nextDouble(), straehne = math.sin(t * buendel * 2 * math.pi + math.sin(u * 4 + buendel) * 0.9);
      final rechts = ((o.dx - 50) / (m.b * 2.2) + 0.5).clamp(0.0, 1.0);
      final band = glanz * math.exp(-math.pow((u - 0.42 - straehne * 0.05) / 0.13, 2)) * (1.05 - rechts * 0.85);
      final ton = -0.12 + straehne * 0.24 + (w - 0.5) * 0.5 + band * 0.75;
      haar(o, 3.5 + z.nextDouble() * 6, shade(f, ton.clamp(-0.6, 0.85)).withValues(alpha: 0.34 + band * 0.25), 0.14 + z.nextDouble() * 0.2);
    }
    c.restore();
  }

  /// Eine weiche Locke entlang der Kurve [o], [k], [e]: ein Bündel Haare, das in
  /// Wellen fällt. Wo die Welle nach vorn kommt, glänzt sie.
  void _locke(Canvas c, FigurAussehen a, Offset o, Offset k, Offset e, double breite, {double dunkel = 0, required math.Random z}) {
    final f = shade(_haarTon(a), -dunkel), l = (e - o).distance;
    final wellen = l / 13.5, start = z.nextDouble() * 6.28, hub = breite * 0.3;
    const n = 26;
    // Mittellinie, Querrichtung und Lage in der Welle.
    final mitte = <Offset>[], quer = <Offset>[], lage = <double>[], weit = <double>[];
    for (var i = 0; i <= n; i++) {
      final t = i / n, d = (k - o) * (2 * (1 - t)) + (e - k) * (2 * t), q = Offset(-d.dy, d.dx) / math.max(d.distance, 0.01), w = start + t * wellen * 2 * math.pi;
      mitte.add(_aufKurve(o, k, e, t) + q * (math.sin(w) * hub * (0.5 + t * 0.9)));
      quer.add(q);
      lage.add(w);
      weit.add(breite * 0.5 * (0.72 + 0.4 * math.sin(math.pi * math.min(1, 0.2 + t * 0.85)) + 0.2 * math.cos(w)) * (t > 0.82 ? 1 - (t - 0.82) * 4.2 : 1));
    }
    Path linie(double j, int von, int bis) {
      Offset p(int i) => mitte[i] + quer[i] * (j * weit[i]);
      final pfad = Path()..moveTo(p(von).dx, p(von).dy);
      for (var i = von + 1; i < bis; i++) {
        final g = Offset.lerp(p(i), p(i + 1), 0.5)!;
        pfad.quadraticBezierTo(p(i).dx, p(i).dy, g.dx, g.dy);
      }
      return pfad..lineTo(p(bis).dx, p(bis).dy);
    }

    final form = linie(-1, 0, n);
    for (var i = n; i >= 0; i--) {
      final p = mitte[i] + quer[i] * weit[i];
      form.lineTo(p.dx, p.dy);
    }
    form.close();
    c.drawPath(form.shift(const Offset(0.5, 0.8)), Paint()..color = shade(f, -0.75).withValues(alpha: 0.35));
    c.drawPath(form, Paint()..color = shade(f, -0.16));
    final haare = (breite * 7).round();
    for (var h = 0; h < haare; h++) {
      final j = z.nextDouble() * 2.1 - 1.05;
      c.drawPath(linie(j, 0, n), _stift(shade(f, (z.nextDouble() - 0.55) * 0.8 - j.abs() * 0.12).withValues(alpha: 0.42), 0.14 + z.nextDouble() * 0.2));
      // Licht und Tiefe wandern schräg über das Bündel.
      for (var i = 0; i < n - 3; i++) {
        final w = math.sin(lage[i] + j * 1.1);
        if (w > 0.72 && z.nextDouble() < 0.4) c.drawPath(linie(j, i, math.min(n, i + 3)), _stift(shade(f, 0.62).withValues(alpha: 0.4 * (1 - dunkel * 1.6).clamp(0.1, 1)), 0.18));
        if (w < -0.7 && z.nextDouble() < 0.4) c.drawPath(linie(j, i, math.min(n, i + 3)), _stift(shade(f, -0.6).withValues(alpha: 0.34), 0.2));
      }
    }
  }

  void _lockenHinten(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben, z = math.Random(a.variante + 5);
    for (final s in const [-1.0, 1.0]) {
      for (var i = 0; i < 4; i++) {
        _locke(c, a, Offset(50 + s * b * (1.0 - i * 0.12), o + 8), Offset(50 + s * b * (1.66 - i * 0.2), o + 26), Offset(50 + s * b * (1.46 - i * 0.3), o + 56 - i * 2.0 + z.nextDouble() * 3), 6.4, dunkel: 0.32, z: z);
      }
    }
  }

  void _lockenpracht(Canvas c, FigurAussehen a, _Masse m) {
    final b = m.b, o = m.oben, z = math.Random(a.variante + 9);
    if (a.weiblich) {
      final hut = a.hut != 'none', ab = switch (a.hut) { 'cloche' => m.augenY - 9, 'none' => o + 6, 'beret' => o + 5, _ => o + 8 };
      if (!hut) _lockenkappe(c, a, m, z);
      for (final s in const [-1.0, 1.0]) {
        for (final (x1, x2, x3, l, br) in const [(1.1, 1.62, 1.5, 36.0, 5.6), (1.06, 1.44, 1.36, 43.0, 6.2), (1.0, 1.26, 1.14, 41.0, 6.0), (0.94, 1.08, 0.98, 32.0, 5.0)]) {
          _locke(c, a, Offset(50 + s * b * x1, ab), Offset(50 + s * b * x2, ab + 14), Offset(50 + s * b * (x3 + z.nextDouble() * 0.08), math.min(o + 16 + l, 78) + z.nextDouble() * 3), br, dunkel: s > 0 ? 0.16 : 0, z: z);
        }
      }
      return;
    }
    _lockenkappe(c, a, m, z);
  }

  /// Kurze Locken auf dem Kopf: viele kleine Bögen, von hinten nach vorn.
  void _lockenkappe(Canvas c, FigurAussehen a, _Masse m, math.Random z) {
    final f = _haarTon(a), ab = switch (a.hut) { 'cloche' => m.augenY - 5, 'none' => 0.0, 'beret' => m.oben + 3, _ => m.oben + 7 };
    final punkte = [
      for (final p in _lockenPunkte(a, m).take(a.weiblich ? 36 : 99))
        if (p.dy > ab) p,
    ];
    for (final p in punkte) {
      c.drawCircle(p, 4.6, Paint()..color = shade(f, -0.5));
    }
    for (final p in punkte) {
      final t = ((p.dx - 50) / (m.b * 2.4) + 0.5).clamp(0.0, 1.0), ton = shade(f, 0.1 - t * 0.4);
      final w = z.nextDouble() * 2 * math.pi, r = 3.6 + z.nextDouble() * 1.5;
      c.drawCircle(p, r, Paint()..shader = ui.Gradient.radial(p.translate(-1, -1.3), r * 1.5, [shade(ton, 0.14), ton, shade(ton, -0.4)], const [0, 0.55, 1]));
      for (var i = 0; i < 16; i++) {
        final q = 0.25 + z.nextDouble() * 0.75, hell = z.nextDouble() > 0.5;
        c.drawArc(
          Rect.fromCenter(center: p.translate((1 - q) * 0.9, (1 - q) * 0.7), width: r * 2 * q, height: r * 1.8 * q),
          w + z.nextDouble() * 1.4,
          1.6 + z.nextDouble() * 1.8,
          false,
          _stift(shade(ton, hell ? 0.5 : -0.5).withValues(alpha: 0.42), 0.14 + z.nextDouble() * 0.14),
        );
      }
    }
  }

  static ui.Image? _stoffkachel, _hautkachel;

  /// Köper: schräge Fäden, etwas unregelmäßig. Einmal gezeichnet, dann gekachelt.
  static ui.Image get _koeper => _stoffkachel ??= _kachel(64, (c, z) {
    for (var y = 0; y < 64; y += 2) {
      for (var x = 0; x < 64; x += 4) {
        final d = (x + y) % 64, v = 0.5 + (z.nextDouble() - 0.5) * 0.34;
        c.drawRect(Rect.fromLTWH(d.toDouble(), y.toDouble(), 2.4, 2), Paint()..color = Color.from(alpha: 1, red: v + 0.12, green: v + 0.12, blue: v + 0.12));
      }
    }
  });

  /// Poren und feine Unruhe der Haut.
  static ui.Image get _poren => _hautkachel ??= _kachel(96, (c, z) {
    for (var i = 0; i < 1500; i++) {
      final v = 0.5 + (z.nextDouble() - 0.5) * 0.5;
      c.drawCircle(Offset(z.nextDouble() * 96, z.nextDouble() * 96), 0.5 + z.nextDouble() * 0.9, Paint()..color = Color.from(alpha: 0.5, red: v, green: v, blue: v));
    }
  });

  static ui.Image _kachel(int g, void Function(Canvas, math.Random) male) {
    final r = ui.PictureRecorder(), c = Canvas(r);
    c.drawColor(const Color(0xFF808080), BlendMode.src);
    male(c, math.Random(7));
    return r.endRecording().toImageSync(g, g);
  }

  Paint _belegt(ui.Image i, double masstab, double staerke) => Paint()
    ..blendMode = BlendMode.softLight
    ..color = Color.fromRGBO(0, 0, 0, staerke)
    ..shader = ImageShader(i, TileMode.repeated, TileMode.repeated, Matrix4.diagonal3Values(masstab, masstab, 1).storage, filterQuality: FilterQuality.medium);

  void _gewebe(Canvas c, Path p) => c.drawPath(p, _belegt(_koeper, 0.16, 0.5));

  void _hautstruktur(Canvas c, Path p) => c.drawPath(p, _belegt(_poren, 0.1, 0.42));

  /// Zeichnet [figur] und legt das Licht nur auf sie, nicht auf den Grund.
  void _imLicht(Canvas canvas, Size size, void Function(Canvas) figur, {bool mitKante = true}) {
    final feld = Rect.fromLTWH(0, 0, 100, 100 * size.height / size.width), rec = ui.PictureRecorder();
    figur(Canvas(rec));
    final bild = rec.endRecording();
    canvas.saveLayer(feld, Paint());
    canvas.drawPicture(bild);
    if (_fein) {
      // Die rechte Seite fällt in kühlen Schatten, nach unten wird es dunkler.
      canvas.drawRect(
        feld,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(const Offset(42, 32), const Offset(94, 60), const [Color(0x000A0C18), Color(0x380A0C18), Color(0x8C070914)], const [0, 0.5, 1]),
      );
      canvas.drawRect(
        feld,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(const Offset(0, 78), Offset(0, feld.bottom), const [Color(0x00070914), Color(0x4D070914)]),
      );
      canvas.drawRect(
        feld,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.radial(const Offset(30, 30), 46, const [Color(0x24FFE2B0), Color(0x00FFE2B0)]),
      );
    }
    canvas.restore();
    if (mitKante) _kantenlicht(canvas, feld, bild);
    bild.dispose();
  }

  /// Kante: die Figur ohne ihr leicht nach links unten verschobenes Selbst.
  void _kantenlicht(Canvas canvas, Rect feld, ui.Picture bild) {
    final k = kante;
    if (k == null) return;
    for (final (weg, deckung) in const [(Offset(-2.6, 1.2), 0.16), (Offset(-1.3, 0.6), 0.28), (Offset(-0.5, 0.25), 0.6)]) {
      canvas.saveLayer(feld, Paint()..colorFilter = ColorFilter.mode(k.withValues(alpha: k.a * deckung), BlendMode.srcIn));
      canvas.drawPicture(bild);
      canvas.saveLayer(feld, Paint()..blendMode = BlendMode.dstOut);
      canvas.translate(weg.dx, weg.dy);
      canvas.drawPicture(bild);
      canvas.restore();
      canvas.restore();
    }
  }
}
