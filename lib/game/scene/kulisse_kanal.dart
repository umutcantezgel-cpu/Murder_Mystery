part of 'kulisse_hafen.dart';

/// Kanal vor der Altstadt (Kulisse `altstadt`, wenn die Karte einen Raum `kai`
/// hat): Hinter dem Eisengeländer liegt eine Kaimauer, davor acht Kacheln
/// Wasser und gegenüber wieder Pflaster. Im Westen führt die Gasse mit der
/// Straßenbahn auf einer Steinbrücke hinüber.
class Stadtkanal extends Hafen {
  Stadtkanal(super.map, super.reichweite, super.pal, super.deckkraft, {this.schnee = false});

  final bool schnee;

  static bool passt(MapDef map) => map.rooms.any((r) => r.id == 'kai' && r.outdoor);

  /// Kennzeichen in [gelaender]: Gusseisen statt weißer Reling.
  static const eisen = 64;

  static const breite = 8;
  static const brueckeWest = -7, brueckeOst = -1;

  static const _tiefgruen = Color(0xFF1B3638), _hellgruen = Color(0xFF4F7672), _wolken = Color(0xFFA9C0C4);
  static const _eisen = Color(0xFF26302F), _eisenhell = Color(0xFF55635F);

  /// Zeile der Karte, auf der das Geländer steht.
  late final int kante = map.rooms.where((r) => r.id == 'kai').map((r) => r.y + r.h).first;

  @override
  bool _treibt(RoomDef r) => false;
  @override
  bool get offen => false;
  @override
  int get kaiOst => 400;
  @override
  int get kaiSued => kante + 1;
  int get jenseits => kaiSued + breite;

  /// Lampen an der Kaimauer, knapp über dem Wasser.
  late final List<int> lampen = [for (var x = 5; x < w + 8; x += 9) x];

  bool _aufBruecke(num x) => x >= brueckeWest && x < brueckeOst;

  @override
  bool nass(int x, int y) => y >= kaiSued && y < jenseits && !_aufBruecke(x);

  @override
  int gelaender(int x, int y) {
    if (y != kante) return 0;
    final g = super.gelaender(x, y);
    return g == 0 ? 0 : g | eisen;
  }

  @override
  bool pforte(int x, int y, {required bool alongX}) => false;

  /// Gusseisernes Gitter: zwei Holme, dünne Stäbe, dazwischen Ringe.
  static void maleEisen(IsoPen pen, int bits) {
    void strich(double u0, double v0, double z0, double u1, double v1, double z1, double d, [double licht = 0]) {
      c0(double du, double dv, double dz, Paint p) => pen.c.drawLine(pen.p(u0 + du, v0 + dv, z0 + dz), pen.p(u1 + du, v1 + dv, z1 + dz), p);
      c0(0, 0, 0, pen.stroke(_eisen, d));
      if (licht > 0) c0(-0.01, -0.01, 0.018, pen.stroke(withAlpha(_eisenhell, licht), d * 0.4));
    }

    void lauf(double u0, double v0, double u1, double v1) {
      pen.c.drawLine(pen.p(u0 + 0.14, v0 + 0.2, 0), pen.p(u1 + 0.14, v1 + 0.2, 0), pen.stroke(const Color(0x38000000), 5));
      for (final t in const [0.25, 0.5, 0.75]) {
        final u = u0 + (u1 - u0) * t, v = v0 + (v1 - v0) * t;
        strich(u, v, 0.08, u, v, 0.44, 1.3);
      }
      final m = pen.p((u0 + u1) / 2, (v0 + v1) / 2, 0.52);
      pen.c.drawCircle(m, 2.7, pen.stroke(_eisen, 1.3));
      strich(u0, v0, 0.09, u1, v1, 0.09, 1.8);
      strich(u0, v0, 0.44, u1, v1, 0.44, 1.5);
      strich(u0, v0, 0.62, u1, v1, 0.62, 3.2, 0.9);
    }

    if (bits & 4 != 0) lauf(0.5, 0, 0.5, 0.5);
    if (bits & 8 != 0) lauf(0, 0.5, 0.5, 0.5);
    final a = pen.p(0.5, 0.5, 0), b = pen.p(0.5, 0.5, 0.7);
    pen.oval(0.52, 0.54, 0, 0.13, pen.fill(const Color(0x55000000)));
    pen.c
      ..drawLine(a, b, pen.stroke(_eisen, 4.2))
      ..drawLine(a.translate(-0.9, 0), b.translate(-0.9, 0), pen.stroke(withAlpha(_eisenhell, 0.8), 1.2))
      ..drawOval(Rect.fromCenter(center: a.translate(0, -0.5), width: 9, height: 4.6), pen.fill(_eisen))
      ..drawCircle(b, 3.3, pen.fill(_eisen))
      ..drawCircle(b.translate(-0.9, -1.1), 1.2, pen.fill(_eisenhell));
    if (bits & 2 != 0) lauf(0.5, 0.5, 1, 0.5);
    if (bits & 1 != 0) lauf(0.5, 0.5, 0.5, 1);
  }

  // --- Gebacken ----------------------------------------------------------------

  static const _schraeg = Hafen.tief * Hafen._je;

  @override
  double _weg(double x, double y) => math.max(0, math.min(y - _schraeg - kaiSued, jenseits + 1.2 - y));

  /// Zwei helle Bahnen, wo der Himmel zwischen den Häusern steht.
  @override
  double _sonne(double x, double y) {
    double bahn(double mitte, double weit) => math.exp(-math.pow((x - y - mitte) / weit, 2));
    return _weg(x, y) < 0.3 ? 0 : 0.42 * math.max(bahn(w * 0.4 - kaiSued, 3.2), bahn(w * 0.86 - kaiSued, 4.4));
  }

  @override
  Path get _wasser {
    final r = reichweite.toDouble(), a = kaiSued.toDouble(), b = jenseits.toDouble();
    return Path()
      ..addRect(Rect.fromLTRB(-r, a, brueckeWest.toDouble(), b))
      ..addRect(Rect.fromLTRB(brueckeOst.toDouble(), a, w + r, b));
  }

  @override
  Color _farbe(double x, double y) {
    final t = (_weg(x, y) / 3.6).clamp(0.0, 1.0);
    final q = x - y, s = x + y;
    final wolke = 0.5 + 0.5 * math.sin(s * 0.5 + 1.2 * math.sin(q * 0.17)) * math.sin(q * 0.26 + s * 0.08);
    var f = mix(_tiefgruen, _hellgruen, 0.1 + 0.7 * math.sqrt(t));
    f = mix(f, _wolken, (0.06 + 0.26 * wolke) * t);
    return mix(mix(f, const Color(0xFFE9E3CC), 0.55 * _sonne(x, y)), pal.fog, 0.08);
  }

  @override
  void _mauern(Canvas c) {
    final r = reichweite.toDouble(), a = kaiSued.toDouble();
    if (schnee) _eis(c);
    _kaimauer(c, Offset(-r, a), brueckeWest + r, ost: false);
    _kaimauer(c, Offset(brueckeOst.toDouble(), a), w + r - brueckeOst, ost: false);
    for (final x in lampen) {
      _mauerlampe(c, x + 0.5);
    }
    _steinbruecke(c);
    final stein = mix(schnee ? const Color(0xFFD9E0E8) : const Color(0xFFA29C90), pal.fog, 0.1);
    final rng = Rng(0x6b616e);
    for (final (x0, x1) in [(-r, brueckeWest.toDouble()), (brueckeOst.toDouble(), w + r)]) {
      Hafen._deckstein(c, Rect.fromLTRB(x0, a - 0.36, x1, a), true, stein, rng);
      Hafen._deckstein(c, Rect.fromLTRB(x0, jenseits.toDouble(), x1, jenseits + 0.4), true, stein, rng);
    }
  }

  /// Kleine Laterne an der Mauer; ihr Licht läuft als Streifen übers Wasser.
  void _mauerlampe(Canvas c, double x) {
    Hafen._anWand(c, Offset(x, kaiSued.toDouble()), false, () {
      const glas = Offset(0, -0.27);
      c
        ..drawRect(const Rect.fromLTRB(-0.03, -0.2, 0.03, 0.02), Paint()..color = _eisen)
        ..drawRect(Rect.fromCenter(center: glas, width: 0.2, height: 0.24), Paint()..color = _eisen)
        ..drawRect(Rect.fromCenter(center: glas, width: 0.13, height: 0.17), Paint()..color = const Color(0xFFFFE6AE));
    });
    for (final (weit, lang, breit, kraft) in const [(0.95, 1.0, 0.24, 0.3), (0.8, 0.5, 0.1, 0.5)]) {
      final m = Offset(x + _schraeg * 0.8 + weit * 0.6, kaiSued + _schraeg * 0.8 + weit * 0.6);
      weicherFleck(c, m, lang, breit, math.pi / 4, const Color(0xFFFFCF87), kraft);
    }
  }

  /// Die Seite der Brücke, die man sieht: zwei Bögen, darüber die Brüstung.
  void _steinbruecke(Canvas c) {
    const lang = breite * 1.0, o = brueckeOst * 1.0;
    final stein = mix(const Color(0xFF8A8175), pal.fog, 0.1);
    Hafen._anWand(c, Offset(o, kaiSued.toDouble()), true, () {
      const tief = Hafen.tief;
      c.drawRect(const Rect.fromLTRB(0, -tief, lang, 0.02), Paint()..color = stein);
      final rng = Rng(0x627275);
      for (var i = 0; i < 4; i++) {
        final z = -tief * (i + 1) / 4;
        for (var x = i.isOdd ? -0.35 : 0.0; x < lang; x += 0.7) {
          c.drawRect(Rect.fromLTRB(math.max(0, x) + 0.015, z + 0.015, math.min(lang, x + 0.7) - 0.015, z + tief / 4 - 0.015), Paint()..color = shade(stein, (rng.nextDouble() - 0.5) * 0.2));
        }
      }
      for (final m in const [2.1, 5.9]) {
        final bogen = Path()
          ..moveTo(m - 1.5, -tief - 0.05)
          ..quadraticBezierTo(m - 1.45, -0.13, m, -0.12)
          ..quadraticBezierTo(m + 1.45, -0.13, m + 1.5, -tief - 0.05)
          ..close();
        c
          ..drawPath(bogen, Paint()..color = shade(stein, 0.22)..style = PaintingStyle.stroke..strokeWidth = 0.13)
          ..drawPath(bogen, Paint()..color = const Color(0xFF0D1719));
      }
      c.drawRect(const Rect.fromLTRB(0, -tief - 0.7, lang, -tief), Paint()..shader = Gradient.linear(const Offset(0, -tief), const Offset(0, -tief - 0.7), const [Color(0x99101C20), Color(0x00101C20)]));
      Hafen._wasserlinie(c, lang, rng);
    });
    // Brüstungen auf beiden Seiten der Fahrbahn.
    final y0 = kaiSued - 0.3, y1 = jenseits + 0.3;
    for (final x in const [brueckeWest + 0.28, brueckeOst * 1.0]) {
      const d = 0.28, z = 0.42;
      Path eck(List<(double, double, double)> l) => Path()..addPolygon([for (final (a, b, e) in l) Hafen._g(a, b, e)], true);
      c
        ..drawRect(Rect.fromLTRB(x - d, y0 + 0.2, x + 0.3, y1 + 0.2), Paint()..color = const Color(0x30000000))
        ..drawPath(eck([(x, y0, 0), (x, y1, 0), (x, y1, z), (x, y0, z)]), Paint()..color = shade(stein, 0.04))
        ..drawPath(eck([(x - d, y1, 0), (x, y1, 0), (x, y1, z), (x - d, y1, z)]), Paint()..color = shade(stein, -0.2))
        ..drawPath(eck([(x - d, y0, z), (x, y0, z), (x, y1, z), (x - d, y1, z)]), Paint()..color = schnee ? const Color(0xFFDCE4EE) : shade(stein, 0.26));
      for (var y = y0 + 1; y < y1; y += 1) {
        c.drawLine(Hafen._g(x, y, 0), Hafen._g(x, y, z), Paint()..color = const Color(0x40000000)..strokeWidth = 0.025);
      }
    }
  }

  /// Im Winter treiben Schollen auf dem Wasser.
  void _eis(Canvas c) {
    final rng = Rng(0x656973);
    c.save();
    c.clipPath(_wasser);
    for (var i = 0; i < (w + reichweite) * 1.6; i++) {
      final m = Offset(rng.nextDouble() * (w + reichweite), kaiSued + _schraeg + 0.3 + rng.nextDouble() * (breite - _schraeg));
      final r = 0.25 + rng.nextDouble() * 0.6;
      final form = Path()
        ..addPolygon([for (var k = 0; k < 6; k++) m + Offset(math.cos(k * 1.05) * r * (0.7 + rng.nextDouble() * 0.4), math.sin(k * 1.05) * r * (0.7 + rng.nextDouble() * 0.4))], true);
      c
        ..drawPath(form.shift(const Offset(0.05, 0.05)), Paint()..color = const Color(0x660E2229))
        ..drawPath(form, Paint()..color = withAlpha(const Color(0xFFDDE8EF), 0.82));
    }
    c.restore();
  }

  // --- Bewegt ------------------------------------------------------------------

  @override
  List<(double, double, double, double, double)> get _moewen => [
    (w * 0.36, jenseits - 2.0, 2.6, 21, 0.0),
    (w * 0.82, jenseits - 1.0, 3.2, -25, 2.1),
  ];

  @override
  void leben(Canvas c, Rect cull, double t, {bool nacht = false}) {
    _glitzern(c, cull, t, nacht);
    for (var i = brueckeOst + 1; i < w + reichweite; i++) {
      _schwapp(c, cull, t, i + 0.4, kaiSued.toDouble(), false, i, nacht);
    }
    if (!nacht) _kreisen(c, cull, t, nacht);
  }
}
