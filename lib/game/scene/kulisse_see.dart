part of 'kulisse_hafen.dart';

/// See im Hochsommer (Kulisse `see`): In der Mitte liegt ein Ausflugsschiff.
/// Alle Räume mit „schiff“ am Anfang der Kennung bekommen zusammen einen Rumpf,
/// „ruderboot“ und „tretschwan“ haben einen niedrigen Bordrand, „badeinsel“
/// schwimmt auf Tonnen, und ein „steg“ steht auf Pfählen.
///
/// Räume an Land liegen am oberen Rand der Karte. Fehlen sie (weil ein Kapitel
/// sie noch verbirgt), ist ringsum nur Wasser. Nachts stehen die Sterne darin.
class See extends Hafen {
  See(super.map, super.reichweite, super.pal, super.deckkraft);

  /// Kennzeichen in [gelaender]: Bordrand statt Reling.
  static const niedrig = 32;

  static const _tiefblau = Color(0xFF16333F), _flach = Color(0xFF4E8074), _spiegel = Color(0xFF8FA9B8), _abendrot = Color(0xFFE0A183);

  static bool anBord(RoomDef r) => r.id.startsWith('schiff');
  static bool _boot(RoomDef r) => r.id.startsWith('ruderboot') || r.id.startsWith('tretschwan');
  static bool _aufPfaehlen(RoomDef r) => r.id.startsWith('steg');
  static bool _insel(RoomDef r) => r.id.startsWith('badeinsel');

  @override
  bool _treibt(RoomDef r) => anBord(r) || _boot(r) || _aufPfaehlen(r) || _insel(r);

  bool get hatUfer => _land.isNotEmpty;

  @override
  bool get offen => false;

  /// Das Deck des Schiffs: alle seine Räume samt Reling.
  late final Rect? deck = !map.rooms.any(anBord)
      ? null
      : map.rooms.where(anBord).map((r) => Rect.fromLTRB(r.x - 1.0, r.y - 1.0, r.x + r.w + 1.0, r.y + r.h + 1.0)).reduce((a, b) => a.expandToInclude(b));

  /// Uferlinie: Südlich davon ist Wasser. Links holt das Land zu einer Bucht aus.
  double ufer(double x) {
    if (!hatUfer) return -1e3;
    final links = math.max(0.0, -2 - x), rechts = math.max(0.0, x - _landOst - 3);
    return _landSued + 0.45 + 0.22 * math.sin(x * 0.83) + 0.13 * math.sin(x * 2.1 + 1) + 0.055 * links * links - 0.03 * rechts * rechts;
  }

  @override
  bool nass(int x, int y) => y >= ufer(x + 0.5) + 0.4;

  @override
  int gelaender(int x, int y) {
    final g = super.gelaender(x, y);
    if (g == 0) return 0;
    final nachbarn = [for (final (dx, dy) in Hafen._ringsum) map.roomAt(x + dx, y + dy)].nonNulls;
    return nachbarn.every((r) => _boot(r) || _insel(r)) ? g | niedrig : g;
  }

  /// Holzkante, eine Handbreit hoch.
  static void maleBordrand(IsoPen pen, int bits) {
    const holz = Color(0xFF7F6A4A);
    void kante(double u0, double v0, double u1, double v1) {
      const d = 0.07, z = 0.16;
      final laengs = (u1 - u0).abs() > (v1 - v0).abs();
      final (a, b, e, f) = laengs ? (u0, v0 - d, u1, v0 + d) : (u0 - d, v0, u0 + d, v1);
      pen.box(a, b, e, f, 0, z, holz, top: shade(holz, 0.28));
    }

    if (bits & 4 != 0) kante(0.5, 0, 0.5, 0.5);
    if (bits & 8 != 0) kante(0, 0.5, 0.5, 0.5);
    if (bits & 2 != 0) kante(0.5, 0.5, 1, 0.5);
    if (bits & 1 != 0) kante(0.5, 0.5, 0.5, 1);
  }

  // --- Gebacken ----------------------------------------------------------------

  /// So weit reicht die Böschung im Bild vom Rasen bis ans Wasser.
  static const _hang = Hafen.tief * Hafen._je;

  List<Offset> _uferlinie([double weiter = 0]) => [
        for (var x = -reichweite - 2.0; x <= w + reichweite + 2.0; x += 0.25) Offset(x + weiter, ufer(x) + weiter),
      ];

  /// Liegt die Uferlinie bei [x] noch im Bild der Kulisse?
  bool _imBild(double x) => _abstand(x, ufer(x)) < reichweite - 1.5;

  @override
  double _weg(double x, double y) => hatUfer ? math.max(0, y - _hang - ufer(x - _hang)) : 9;

  /// Nachts gibt es keinen Mond: Der helle Streif ist der letzte Rest vom Abend.
  @override
  double _sonne(double x, double y) {
    final d = (x - y - w * 0.75) / (3.0 + 0.10 * math.max(0, x + y));
    return 0.8 * math.exp(-d * d);
  }

  @override
  void male(Canvas c, List<Pt> tiles) {
    final nah = [for (final t in tiles) if (t.y + 1 >= ufer(t.x + 0.5) - 0.4) t];
    if (nah.isNotEmpty) {
      c.save();
      if (hatUfer) {
        final linie = _uferlinie(_hang);
        c.clipPath(Path()..addPolygon([...linie, Offset(linie.last.dx, h + reichweite + 4.0), Offset(linie.first.dx, h + reichweite + 4.0)], true));
      }
      _wasserflaeche(c, nah);
      for (final t in nah) {
        _wellen(c, t);
      }
      c.restore();
    }
    if (hatUfer) _boeschung(c);
    for (final r in map.rooms.where(_aufPfaehlen)) {
      _steg(c, r);
    }
    if (deck case final d?) {
      _rumpf(c, d, lack: const Color(0xFF26506B), schlank: 1.05);
      _bullaugen(c, d);
    }
    for (final r in _schwimmend) {
      if (_insel(r)) _badeinsel(c, r);
      if (_boot(r)) _kleinesBoot(c, r);
    }
  }

  void _wasserflaeche(Canvas c, List<Pt> tiles) {
    const n = 2;
    final pos = Float32List(tiles.length * 12 * n * n);
    final farben = Int32List(tiles.length * 6 * n * n);
    var k = 0, f = 0;
    int ecke(double x, double y) {
      final t = (_weg(x, y) / 5).clamp(0.0, 1.0);
      final q = x - y, s = x + y;
      final wolke = 0.5 + 0.5 * math.sin(s * 0.31 + 1.1 * math.sin(q * 0.11)) * math.sin(q * 0.17 + s * 0.07);
      var farbe = mix(_flach, _tiefblau, math.sqrt(t));
      farbe = mix(farbe, _spiegel, (0.05 + 0.2 * wolke) * t);
      farbe = mix(farbe, _abendrot, 0.3 * _sonne(x, y));
      return mix(farbe, pal.fog, 0.08).toARGB32();
    }

    for (final t in tiles) {
      for (var j = 0; j < n; j++) {
        for (var i = 0; i < n; i++) {
          final x0 = t.x + i / n, y0 = t.y + j / n, x1 = x0 + 1 / n, y1 = y0 + 1 / n;
          final a = ecke(x0, y0), b = ecke(x1, y0), d = ecke(x1, y1), e = ecke(x0, y1);
          for (final (x, y, col) in [(x0 - 0.02, y0 - 0.02, a), (x1 + 0.02, y0 - 0.02, b), (x1 + 0.02, y1 + 0.02, d), (x0 - 0.02, y0 - 0.02, a), (x1 + 0.02, y1 + 0.02, d), (x0 - 0.02, y1 + 0.02, e)]) {
            pos[k++] = x;
            pos[k++] = y;
            farben[f++] = col;
          }
        }
      }
    }
    final v = Vertices.raw(VertexMode.triangles, pos, colors: farben);
    c.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
  }

  /// Windstille: wenige lange, flache Streifen statt Wellen.
  void _wellen(Canvas c, Pt t) {
    final rng = Rng((t.x * 73856093) ^ (t.y * 19349663) ^ 0x736565);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final s = _sonne(t.x + 0.5, t.y + 0.5);
    for (var i = 0; i < 2; i++) {
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), l = 0.2 + rng.nextDouble() * 0.5;
      c.drawLine(o + Offset(-l, l), o + Offset(l, -l), p
        ..color = withAlpha(rng.chance(0.5) ? _spiegel : const Color(0xFF0B1E27), 0.10 + rng.nextDouble() * 0.12)
        ..strokeWidth = 0.02 + rng.nextDouble() * 0.03);
    }
    for (var i = 0; i < 5; i++) {
      if (!rng.chance(s)) continue;
      final o = Offset(t.x + rng.nextDouble(), t.y + rng.nextDouble()), l = 0.1 + rng.nextDouble() * 0.25;
      c.drawLine(o + Offset(-l, l), o + Offset(l, -l), p
        ..color = withAlpha(const Color(0xFFF6D2B0), 0.18 + rng.nextDouble() * 0.3)
        ..strokeWidth = 0.03 + rng.nextDouble() * 0.03);
    }
  }

  /// Vom Rasen zum Wasser: Grasnarbe, Sand, nasser Saum und Kiesel.
  void _boeschung(Canvas c) {
    final oben = [for (final o in _uferlinie()) if (_imBild(o.dx)) o], unten = [for (final o in oben) o + const Offset(_hang, _hang)];
    final sand = mix(const Color(0xFFC3AC80), pal.fog, 0.14);
    Path band(double a, double b) => Path()
      ..addPolygon([
        for (final (i, o) in oben.indexed) Offset.lerp(o, unten[i], a)!,
        for (var i = oben.length - 1; i >= 0; i--) Offset.lerp(oben[i], unten[i], b)!,
      ], true);
    c
      ..drawPath(band(0, 1.02), Paint()..color = shade(sand, -0.08))
      ..drawPath(band(0, 0.16), Paint()..color = const Color(0xFF3B4A28))
      ..drawPath(band(0.16, 0.24), Paint()..color = const Color(0x66302A1A))
      ..drawPath(band(0.72, 1.02), Paint()..color = const Color(0x665A4A30))
      ..drawPath(band(0.98, 1.06), Paint()..color = const Color(0x88E6F0EA));
    final rng = Rng(0x756665);
    for (var i = 0; i < oben.length * 2; i++) {
      final k = rng.nextInt(oben.length), o = Offset.lerp(oben[k], unten[k], 0.3 + rng.nextDouble() * 0.75)!;
      final g = 0.04 + rng.nextDouble() * 0.09, f = rng.chance(0.5) ? const Color(0xFF8D897F) : const Color(0xFFB6AE9C);
      c
        ..drawOval(Rect.fromCenter(center: o.translate(0.03, 0.03), width: g * 2, height: g * 1.6), Paint()..color = const Color(0x55000000))
        ..drawOval(Rect.fromCenter(center: o, width: g * 2, height: g * 1.6), Paint()..color = shade(f, (rng.nextDouble() - 0.5) * 0.3));
    }
  }

  /// Bohlensteg auf Pfählen, unter dem man das Wasser sieht.
  void _steg(Canvas c, RoomDef r) {
    final d = Rect.fromLTRB(r.x - 0.7, r.y - 1.0, r.x + r.w + 0.7, r.y + r.h + 1.0);
    c.drawRect(d.shift(const Offset(_hang + 0.1, _hang + 0.1)), Paint()..color = const Color(0x500A1417));
    final pfahl = Paint()..strokeCap = StrokeCap.round;
    for (var y = d.top + 0.6; y <= d.bottom; y += 1.5) {
      for (final x in [d.left + 0.2, d.right - 0.2]) {
        c
          ..drawLine(Hafen._g(x, y, -Hafen.tief - 0.4), Hafen._g(x, y, 0), pfahl..color = const Color(0xFF2B211A)..strokeWidth = 0.3)
          ..drawLine(Hafen._g(x - 0.03, y - 0.03, -Hafen.tief), Hafen._g(x - 0.03, y - 0.03, 0), pfahl..color = const Color(0xFF5C4838)..strokeWidth = 0.18);
      }
    }
    Hafen._anWand(c, d.topRight, true, () => c.drawRect(Rect.fromLTRB(0, -0.14, d.height, 0), Paint()..color = const Color(0xFF4A3A2C)));
    Hafen._bohlen(c, Path()..addRect(d), Rect.fromLTRB(d.left, d.top, d.right, d.bottom), const Color(0xFF93795A));
  }

  /// Runde Fenster unter der Reling, hinter denen Licht brennt.
  void _bullaugen(Canvas c, Rect d) => Hafen._anWand(c, d.bottomLeft, false, () {
        for (var x = 8.6; x < d.width - 6; x += 2.4) {
          final o = Offset(x, -0.33);
          c
            ..drawCircle(o, 0.17, Paint()..color = const Color(0xFFD9C48A))
            ..drawCircle(o, 0.13, Paint()..color = const Color(0xFF2B2118))
            ..drawCircle(o, 0.12, Paint()..shader = Gradient.radial(o.translate(0, 0.02), 0.13, const [Color(0xFFFFF0C2), Color(0xFFF2A94A)]));
        }
      });

  /// Badeinsel: Bohlen auf Tonnen, rundum ein Tau.
  void _badeinsel(Canvas c, RoomDef r) {
    final d = _deck(r);
    c.drawRect(d.shift(const Offset(_hang + 0.2, _hang + 0.2)), Paint()..color = const Color(0x400A1417));
    void seite(Offset a, double lang, bool ost) => Hafen._anWand(c, a, ost, () {
          c.drawRect(Rect.fromLTRB(0, -Hafen.tief - 0.4, lang, -0.12), Paint()..color = const Color(0x800A1820));
          for (var x = 0.9; x < lang; x += 1.7) {
            final t = Rect.fromCenter(center: Offset(x, -0.44), width: 1.2, height: 0.56);
            c
              ..drawRRect(RRect.fromRectAndRadius(t, const Radius.circular(0.12)), Paint()..shader = Gradient.linear(t.bottomLeft, t.topLeft, [shade(const Color(0xFF3D7F9C), ost ? 0.25 : 0.12), const Color(0xFF1D4356)]))
              ..drawRect(Rect.fromLTRB(t.left + 0.2, t.top, t.left + 0.27, t.bottom), Paint()..color = const Color(0x55000000))
              ..drawRect(Rect.fromLTRB(t.right - 0.27, t.top, t.right - 0.2, t.bottom), Paint()..color = const Color(0x55000000));
          }
          c.drawRect(Rect.fromLTRB(0, -0.16, lang, 0), Paint()..color = const Color(0xFF6B563F));
          Hafen._wasserlinie(c, lang, Rng((lang * 13).round()));
        });

    seite(d.bottomLeft, d.width, false);
    seite(d.topRight, d.height, true);
    Hafen._bohlen(c, Path()..addRect(d), d, const Color(0xFFA48A68));
    c.drawRect(d.deflate(0.06), Paint()..color = const Color(0xFF6B563F)..style = PaintingStyle.stroke..strokeWidth = 0.12);
  }

  /// Ruderboot und Tretschwan: ein kleiner Rumpf, der dem Raum folgt.
  void _kleinesBoot(Canvas c, RoomDef r) => _rumpf(c, _deck(r).deflate(0.18), lack: r.id.startsWith('tretschwan') ? const Color(0xFFF0EFEA) : const Color(0xFF3F7A4E), schlank: 1.1, ausruestung: false);

  // --- Was herumsteht ------------------------------------------------------------

  /// Schilf am Ufer: dünne Halme mit braunen Kolben.
  static void schilf(IsoPen pen, Rng rng) {
    final c = pen.c;
    c.drawOval(Rect.fromCenter(center: pen.p(0.5, 0.5, 0), width: 40, height: 16), pen.fill(const Color(0x44101C14)));
    for (var i = 0; i < 15; i++) {
      final u = 0.1 + rng.nextDouble() * 0.8, v = 0.1 + rng.nextDouble() * 0.8, hoch = 0.5 + rng.nextDouble() * 0.6, neigung = (rng.nextDouble() - 0.5) * 12;
      final a = pen.p(u, v, 0), b = pen.p(u, v, hoch).translate(neigung, 0);
      final f = shade(const Color(0xFF6E8A45), (rng.nextDouble() - 0.5) * 0.4);
      c.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(a.dx, (a.dy + b.dy) / 2, b.dx, b.dy),
          pen.stroke(f, 1.7));
      if (rng.chance(0.4)) c.drawLine(Offset.lerp(a, b, 0.8)!, b, pen.stroke(const Color(0xFF5D3E24), 3.4));
    }
  }

  /// Seerosen: runde Blätter mit Kerbe, dazwischen eine Blüte.
  static void seerosen(IsoPen pen, Rng rng) {
    final c = pen.c;
    for (var i = 0; i < 7; i++) {
      final o = pen.p(rng.nextDouble() * 1.4 - 0.2, rng.nextDouble() * 1.4 - 0.2, 0), g = 6.0 + rng.nextDouble() * 5;
      final a = rng.nextDouble() * 6.28;
      final feld = Rect.fromCenter(center: o, width: g * 2, height: g);
      c
        ..drawArc(feld.shift(const Offset(1, 1.6)), a, 5.7, true, pen.fill(const Color(0x55061216)))
        ..drawArc(feld, a, 5.7, true, pen.fill(shade(const Color(0xFF4C7B46), (rng.nextDouble() - 0.4) * 0.4)));
      if (i % 3 != 0) continue;
      for (var k = 0; k < 6; k++) {
        final w = k * math.pi / 3 + a;
        c.drawOval(Rect.fromCenter(center: o.translate(3.4 * math.cos(w), -2 + 1.7 * math.sin(w)), width: 5.4, height: 3.2), pen.fill(k.isEven ? const Color(0xFFFBF1F4) : const Color(0xFFEFC9D6)));
      }
      c.drawCircle(o.translate(0, -2.4), 1.7, pen.fill(const Color(0xFFF2C24D)));
    }
  }

  /// Ein Schwan, der schläft: den Kopf unter dem Flügel.
  static void schwan(IsoPen pen, Rng rng) {
    final c = pen.c, o = pen.p(0.5, 0.5, 0), s = rng.chance(0.5) ? 1.0 : -1.0;
    const weiss = Color(0xFFF7F6F1), schatten = Color(0xFFC6CED3);
    c
      ..drawOval(Rect.fromCenter(center: o.translate(0, 5), width: 40, height: 9), pen.fill(const Color(0x33E8F2F4)))
      ..drawOval(Rect.fromCenter(center: o.translate(1, 2), width: 34, height: 12), pen.fill(const Color(0x55061216)))
      ..drawOval(Rect.fromCenter(center: o.translate(0, -4), width: 32, height: 15), pen.fill(schatten))
      ..drawOval(Rect.fromCenter(center: o.translate(0, -6), width: 31, height: 13), pen.fill(weiss))
      ..drawPath(
          Path()
            ..moveTo(o.dx - 13 * s, o.dy - 7)
            ..lineTo(o.dx - 21 * s, o.dy - 11)
            ..lineTo(o.dx - 9 * s, o.dy - 11)
            ..close(),
          pen.fill(weiss))
      ..drawPath(
          Path()
            ..moveTo(o.dx + 12 * s, o.dy - 6)
            ..cubicTo(o.dx + 21 * s, o.dy - 18, o.dx + 10 * s, o.dy - 24, o.dx + 5 * s, o.dy - 13),
          pen.stroke(schatten, 5.4))
      ..drawPath(
          Path()
            ..moveTo(o.dx + 11.6 * s, o.dy - 6.4)
            ..cubicTo(o.dx + 20 * s, o.dy - 18, o.dx + 10 * s, o.dy - 23, o.dx + 5 * s, o.dy - 13),
          pen.stroke(weiss, 4))
      ..drawOval(Rect.fromCenter(center: o.translate(3.5 * s, -11.5), width: 8, height: 6), pen.fill(weiss))
      ..drawLine(o.translate(0, -10.6), o.translate(-3.4 * s, -9.2), pen.stroke(const Color(0xFFDC7A33), 2));
    for (var i = 0; i < 3; i++) {
      c.drawArc(Rect.fromCenter(center: o.translate(-3.0 * s, -5.0 + i * 1.6), width: 18.0 - i * 3, height: 8), s > 0 ? 0.6 : 0.9, 1.6, false, pen.stroke(const Color(0x55808E96), 0.9));
    }
  }

  /// Kleine Segeljolle an der Boje, das Segel ist aufgerollt.
  static void jolle(IsoPen pen, Rng rng) {
    final c = pen.c;
    final f = rng.chance(0.5) ? const Color(0xFFB8452F) : const Color(0xFFE9E2CF);
    final heck = pen.p(-0.4, 0.5, 0), spitze = pen.p(2.4, 0.5, 0);
    c.drawOval(Rect.fromCenter(center: pen.p(1.05, 0.75, 0), width: 104, height: 34), pen.fill(const Color(0x40061216)));
    final links = pen.p(0.4, 0.05, 0.26), rechts = pen.p(0.4, 0.95, 0.26);
    final rand = Path()
      ..moveTo(heck.dx, heck.dy - 10)
      ..quadraticBezierTo(links.dx, links.dy, spitze.dx, spitze.dy - 12)
      ..quadraticBezierTo(rechts.dx + 22, rechts.dy + 14, heck.dx, heck.dy - 10)
      ..close();
    c
      ..drawPath(rand.shift(const Offset(0, 9)), pen.fill(shade(f, -0.45)))
      ..drawPath(rand.shift(const Offset(0, 4)), pen.fill(shade(f, -0.15)))
      ..drawPath(rand, pen.fill(const Color(0xFF9C7D5A)))
      ..drawPath(rand, pen.stroke(shade(f, 0.2), 2));
    final fuss = pen.p(1.0, 0.5, 0.2), top = pen.p(1.0, 0.5, 2.5), baum = pen.p(-0.3, 0.5, 0.55);
    c
      ..drawLine(fuss, top, pen.stroke(const Color(0xFF4A3A2C), 3))
      ..drawLine(fuss.translate(0, -12), baum, pen.stroke(const Color(0xFFE9E4D6), 6))
      ..drawLine(top, spitze.translate(0, -12), pen.stroke(const Color(0x88D5DAD9), 0.8))
      ..drawLine(top, heck.translate(0, -10), pen.stroke(const Color(0x88D5DAD9), 0.8));
  }

  // --- Bewegt ------------------------------------------------------------------

  bool _offen(double x, double y) {
    if (y < ufer(x) + _hang + 0.6) return false;
    if (map.charAt(x.floor(), y.floor()) != TileChar.void_) return false;
    if (deck case final d?) {
      // Rumpf samt Bug und dem, was er im Bild verdeckt.
      if (Rect.fromLTRB(d.left - 1, d.top - 1, d.right + d.height * 0.55, d.bottom + 2).contains(Offset(x, y))) return false;
    }
    return !_schwimmend.any((r) => _deck(r).inflate(1.6).contains(Offset(x, y)));
  }

  /// Sterne im Wasser: Ort, Deckkraft, Phase und Größe.
  late final List<(Offset, double, double, double)> _sterne = () {
    final rng = Rng(0x737465);
    final liste = <(Offset, double, double, double)>[];
    for (var i = 0; i < 3000 && liste.length < 300; i++) {
      final x = rng.nextDouble() * (w + 2 * reichweite) - reichweite, y = rng.nextDouble() * (h + 2 * reichweite) - reichweite;
      final k = deckkraft(_abstand(x, y));
      if (k < 0.25 || !_offen(x, y)) continue;
      liste.add((Iso.toScreen(x, y), k, rng.nextDouble() * 6.28, math.pow(rng.nextDouble(), 3) * 1.3 + 0.7));
    }
    return liste;
  }();

  /// Bahnen, auf denen sich eine Sternschnuppe spiegelt: Anfang und Ende.
  late final List<(Offset, Offset)> _schnuppen = () {
    final rng = Rng(0x706572);
    final liste = <(Offset, Offset)>[];
    for (var i = 0; i < 600 && liste.length < 9; i++) {
      final x = rng.nextDouble() * (w + 20) - 10, y = rng.nextDouble() * (h + 20) - 10, a = rng.nextDouble() * 6.28, l = 5 + rng.nextDouble() * 5;
      final frei = [for (var k = 0; k <= 8; k++) (x + math.cos(a) * l * k / 8, y + math.sin(a) * l * k / 8)].every((p) => _offen(p.$1, p.$2) && deckkraft(_abstand(p.$1, p.$2)) > 0.6);
      if (frei) liste.add((Iso.toScreen(x, y), Iso.toScreen(x + math.cos(a) * l, y + math.sin(a) * l)));
    }
    return liste;
  }();

  @override
  void leben(Canvas c, Rect cull, double t, {bool nacht = false}) {
    final p = Paint();
    if (!nacht) {
      for (final (o, k, ph, g) in _sterne) {
        if (!cull.contains(o)) continue;
        final a = math.sin(t * 1.3 + ph);
        if (a < 0.4) continue;
        p.color = withAlpha(const Color(0xFFFFF1D6), (a - 0.4) * k * 0.9);
        c.drawOval(Rect.fromCenter(center: o, width: 6 + 3 * g, height: 1.5), p);
      }
      return;
    }
    // Kein Wind: Die Sterne stehen fast still im Wasser und zittern nur ein wenig.
    for (final (o, k, ph, g) in _sterne) {
      if (!cull.contains(o)) continue;
      final a = 0.62 + 0.38 * math.sin(t * (0.7 + g * 0.3) + ph);
      final f = ph < 1 ? const Color(0xFFFFE2B8) : (ph < 2 ? const Color(0xFFBFD8FF) : const Color(0xFFF2F6FF));
      final wo = o.translate(math.sin(t * 0.5 + ph) * 0.8, 0);
      c.drawOval(Rect.fromCenter(center: wo, width: g * 7, height: g * 3.4), p..color = withAlpha(f, 0.13 * a * k));
      c.drawOval(Rect.fromCenter(center: wo, width: g * 2.2, height: g * 1.5), p..color = withAlpha(f, 0.9 * a * k));
    }
    if (_schnuppen.isEmpty) return;
    const alle = 6.5, dauer = 0.9;
    final n = (t / alle).floor(), s = (t - n * alle) / dauer;
    if (s > 1.6) return;
    final (von, bis) = _schnuppen[(n * 7) % _schnuppen.length];
    final kopf = Offset.lerp(von, bis, math.min(1, s))!, ende = Offset.lerp(von, bis, math.max(0, s - 0.45).clamp(0, 1).toDouble())!;
    if (!cull.contains(kopf) && !cull.contains(ende)) return;
    final kraft = (1.6 - s).clamp(0.0, 1.0);
    c.drawLine(
      ende,
      kopf,
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2
        ..shader = Gradient.linear(ende, kopf.translate(0.01, 0), [const Color(0x00FFFFFF), withAlpha(const Color(0xFFFFFFFF), kraft)]),
    );
    c.drawCircle(kopf, 2.4, p..color = withAlpha(const Color(0xFFFFFFFF), kraft));
  }
}
