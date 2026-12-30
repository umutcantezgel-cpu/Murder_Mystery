part of 'kulisse_hafen.dart';

/// Venedig bei Nacht (Kulisse `lagune`): Das Haus steht rundum im Wasser. Im
/// Süden und Osten liegt der breite Kanal mit dem Mond darin, im Norden und
/// Westen fließen zwei schmale Kanäle, gegenüber stehen Häuserzeilen mit
/// Spitzbogenfenstern. Dahinter ein Glockenturm und eine Kuppel.
///
/// Räume mit „steg“ in der Kennung stehen auf Pfählen im Wasser. Nur
/// Darstellung, für alle Täterpfade gleich.
class Lagune extends Hafen {
  Lagune(super.map, super.reichweite, super.pal, super.deckkraft);

  /// Uferweg am Haus auf Zeile 0, Wasser bis −4, gegenüber ein Weg auf −5, Häuser ab −6.
  static const kanal = -4, weg = -5, front = -6;

  static const _tiefblau = Color(0xFF11263B), _hellblau = Color(0xFF3C6A7C), _wolke = Color(0xFF93A8C6), _mond = Color(0xFFE9F0FF);
  static const _istrien = Color(0xFFCFC6B4), _warm = Color(0xFFFFC777), _hell = Color(0xFFFFE6B0);

  static final _pier = RegExp('steg|anleger');

  @override
  bool _treibt(RoomDef r) => r.outdoor && _pier.hasMatch(r.id);
  @override
  bool get offen => false;
  @override
  int get kaiOst => _landOst;
  @override
  int get kaiSued => _landSued;

  @override
  bool nass(int x, int y) => x >= kaiOst || y >= kaiSued || (y >= kanal && y < 0) || (x >= kanal && x < 0);

  @override
  int gelaender(int x, int y) {
    final g = super.gelaender(x, y);
    if (g == 0) return 0;
    for (final (dx, dy) in Hafen._ringsum) {
      final r = map.roomAt(x + dx, y + dy);
      if (r != null && !_treibt(r)) return 0;
    }
    return g | See.niedrig;
  }

  /// Die Brücke über den Kanal im Westen führt auf den Gang im Haus zu.
  late final double brueckeY = (map.rooms.where((r) => r.w > r.h * 6).map((r) => r.y + r.h / 2).firstOrNull ?? h * 0.4) - 1.1;
  static const brueckeBreit = 2.2;

  // --- Gebacken ----------------------------------------------------------------

  @override
  Path get _wasser {
    final r = reichweite.toDouble();
    Rect feld(num x0, num y0, num x1, num y1) => Rect.fromLTRB(x0.toDouble(), y0.toDouble(), x1.toDouble(), y1.toDouble());
    return Path()
      ..addRect(feld(kaiOst, -r, w + r, h + r))
      ..addRect(feld(-r, kaiSued, w + r, h + r))
      ..addRect(feld(-r, kanal, w + r, 0))
      ..addRect(feld(kanal, -r, 0, h + r));
  }

  @override
  double _weg(double x, double y) {
    const s = Hafen.tief * Hafen._je;
    final a = x - s, b = y - s;
    final aussen = math.sqrt(math.pow(math.max(0, a - kaiOst), 2) + math.pow(math.max(0, b - kaiSued), 2));
    if (aussen > 0) return aussen;
    if (b < 0) return math.max(0, b - kanal);
    return math.max(0, math.min(a - kanal, -a + 0.6));
  }

  /// Der Mond steht im Süden und zieht eine Silberbahn über den großen Kanal.
  @override
  double _sonne(double x, double y) {
    if (_weg(x, y) < 0.5 || y < kaiSued && x < kaiOst) return 0;
    final d = (x - y + kaiSued - w * 0.36) / (1.7 + 0.09 * math.max(0, x + y - kaiSued));
    return 0.95 * math.exp(-d * d);
  }

  @override
  Color _farbe(double x, double y) {
    final t = (_weg(x, y) / 6.5).clamp(0.0, 1.0), q = x - y, s = x + y;
    final wolke = 0.5 + 0.5 * math.sin(s * 0.55 + 1.3 * math.sin(q * 0.15)) * math.sin(q * 0.23 + s * 0.1);
    var f = mix(_tiefblau, _hellblau, 0.14 + 0.6 * math.sqrt(t));
    f = mix(f, _wolke, (0.06 + 0.24 * wolke) * t);
    return mix(mix(f, _mond, 0.5 * _sonne(x, y)), pal.fog, 0.06);
  }

  @override
  void _mauern(Canvas c) {
    final r = reichweite.toDouble(), rng = Rng(0x6c6167);
    final stein = mix(_istrien, pal.fog, 0.1);
    // Gegenüber: Mauern mit Stufen ins Wasser.
    _kaimauer(c, Offset(-r + 4, kanal.toDouble()), r + kanal - 4, ost: false);
    _kaimauer(c, Offset(0, kanal.toDouble()), w + r - 4, ost: false);
    _kaimauer(c, Offset(kanal.toDouble(), -r + 4), r + kanal - 4, ost: true);
    _kaimauer(c, Offset(kanal.toDouble(), 0), h + r - 4, ost: true);
    // Das Haus selbst steigt aus dem Wasser.
    _kaimauer(c, Offset(0, kaiSued.toDouble()), kaiOst.toDouble(), ost: false);
    _kaimauer(c, Offset(kaiOst.toDouble(), 0), kaiSued.toDouble(), ost: true);
    for (final (a, laengs) in [
      (Rect.fromLTRB(-r + 4, kanal - 0.36, kanal.toDouble(), kanal.toDouble()), true),
      (Rect.fromLTRB(0, kanal - 0.36, w + r - 4, kanal.toDouble()), true),
      (Rect.fromLTRB(kanal - 0.36, -r + 4, kanal.toDouble(), kanal.toDouble()), false),
      (Rect.fromLTRB(kanal - 0.36, 0, kanal.toDouble(), h + r - 4), false),
      (Rect.fromLTRB(0, kaiSued - 0.34, kaiOst.toDouble(), kaiSued.toDouble()), true),
      (Rect.fromLTRB(kaiOst - 0.34, 0, kaiOst.toDouble(), kaiSued.toDouble()), false),
      (Rect.fromLTRB(0, 0, kaiOst.toDouble(), 0.3), true),
      (Rect.fromLTRB(0, 0, 0.3, kaiSued.toDouble()), false),
    ]) {
      Hafen._deckstein(c, a, laengs, stein, rng);
    }
    _stufen(c, stein);
    _licht(c);
    _bogenbruecke(c, stein);
  }

  /// Nasse Stufen am Kanal gegenüber, alle paar Häuser eine Treppe.
  void _stufen(Canvas c, Color stein) {
    void treppe(double x, double y, {required bool ost}) => Hafen._anWand(c, Offset(x, y), ost, () {
          for (var i = 0; i < 5; i++) {
            final z = -Hafen.tief * i / 5;
            c
              ..drawRect(Rect.fromLTRB(-0.75 - i * 0.05, z - 0.15, 0.75 + i * 0.05, z), Paint()..color = shade(mix(stein, const Color(0xFF39492F), i * 0.13), ost ? -0.06 : -0.16 - i * 0.03))
              ..drawRect(Rect.fromLTRB(-0.75 - i * 0.05, z - 0.035, 0.75 + i * 0.05, z), Paint()..color = shade(stein, 0.24 - i * 0.07));
          }
        });
    for (var x = 5; x < w; x += 11) {
      treppe(x + 0.5, kanal.toDouble(), ost: false);
    }
    for (var y = 5; y < h; y += 13) {
      treppe(kanal.toDouble(), y + 0.5, ost: true);
    }
  }

  /// Helle Fenster des Hauses stehen als Streifen im Wasser.
  void _licht(Canvas c) {
    const s = Hafen.tief * Hafen._je;
    for (final r in map.rooms) {
      if (r.outdoor) continue;
      if (r.y + r.h + 1 >= kaiSued) {
        for (var x = r.x + 1.5; x < r.x + r.w; x += 3) {
          for (final (weit, lang, breit, kraft) in const [(1.4, 1.5, 0.34, 0.24), (1.1, 0.8, 0.13, 0.4)]) {
            weicherFleck(c, Offset(x + s + weit * 0.62, kaiSued + s + weit * 0.62), lang, breit, math.pi / 4, _warm, kraft);
          }
        }
      }
      if (r.x + r.w + 1 >= kaiOst) {
        for (var y = r.y + 1.5; y < r.y + r.h; y += 3) {
          weicherFleck(c, Offset(kaiOst + s + 0.85, y + s + 0.85), 1.5, 0.32, math.pi / 4, _warm, 0.26);
          weicherFleck(c, Offset(kaiOst + s + 0.65, y + s + 0.65), 0.8, 0.12, math.pi / 4, _hell, 0.4);
        }
      }
    }
    // Schmale Bahnen vor den Häusern gegenüber.
    final rng = Rng(0x6c6963);
    for (var x = 1.0; x < w + 8; x += 1.7 + rng.nextDouble() * 1.6) {
      weicherFleck(c, Offset(x + 1.2, kanal + 1.5), 1.1, 0.16, math.pi / 4, _warm, 0.2 + rng.nextDouble() * 0.2);
    }
    for (var y = 1.0; y < h + 8; y += 1.9 + rng.nextDouble() * 1.7) {
      if ((y - brueckeY - 0.6).abs() < 2) continue;
      weicherFleck(c, Offset(kanal + 1.5, y + 1.2), 1.1, 0.16, math.pi / 4, _warm, 0.2 + rng.nextDouble() * 0.2);
    }
  }

  /// Eine Bogenbrücke mit Stufen über den Kanal im Westen.
  void _bogenbruecke(Canvas c, Color stein) {
    final y0 = brueckeY, y1 = brueckeY + brueckeBreit;
    const x0 = kanal - 0.7, x1 = 0.7, hoch = 0.78, n = 14;
    double z(double x) => hoch * math.sin(math.pi * ((x - x0) / (x1 - x0)).clamp(0.0, 1.0));
    // Schatten und Spiegelbild im Wasser.
    c.drawRect(Rect.fromLTRB(kanal.toDouble(), y0 + 0.9, 0, y1 + 1.1), Paint()..color = const Color(0x66060F18));
    Path flaeche(double y, double Function(double) unten, double Function(double) oben) => Path()
      ..addPolygon([
        for (var i = 0; i <= n; i++) Hafen._g(x0 + (x1 - x0) * i / n, y, oben(x0 + (x1 - x0) * i / n)),
        for (var i = n; i >= 0; i--) Hafen._g(x0 + (x1 - x0) * i / n, y, unten(x0 + (x1 - x0) * i / n)),
      ], true);
    double bogen(double x) => x <= kanal + 0.35 || x >= -0.35 ? -Hafen.tief : -Hafen.tief + 1.18 * math.sqrt(math.max(0, 1 - math.pow((x - kanal / 2) / (-kanal / 2 - 0.35), 2)));
    // Gewölbe innen, dann die Stirnseite nach Süden.
    c.drawPath(flaeche(y1 - 0.02, (_) => -Hafen.tief, bogen), Paint()..color = const Color(0xFF0A1620));
    c.drawPath(flaeche(y1, bogen, z), Paint()..color = shade(stein, -0.22));
    final fuge = Paint()
      ..color = const Color(0x40000000)
      ..strokeWidth = 0.02;
    for (var i = 1; i < 12; i++) {
      final x = x0 + (x1 - x0) * i / 12;
      c.drawLine(Hafen._g(x, y1, bogen(x)), Hafen._g(x, y1, z(x)), fuge);
    }
    // Stufen, jede mit heller Kante.
    const stufen = 16;
    for (var i = 0; i < stufen; i++) {
      final a = x0 + (x1 - x0) * i / stufen, b = x0 + (x1 - x0) * (i + 1) / stufen, h = math.max(z(a), z(b));
      final tritt = Path()..addPolygon([Hafen._g(a, y0, h), Hafen._g(b, y0, h), Hafen._g(b, y1, h), Hafen._g(a, y1, h)], true);
      c.drawPath(tritt, Paint()..color = shade(stein, i.isEven ? 0.08 : 0.0));
      // Was zum Haus hin abfällt, zeigt seine Stirn.
      if (i >= stufen / 2 && i < stufen - 1) {
        final n = z(b + (x1 - x0) / stufen), t = math.max(z(b), n);
        c.drawPath(Path()..addPolygon([Hafen._g(b, y0, h), Hafen._g(b, y1, h), Hafen._g(b, y1, t), Hafen._g(b, y0, t)], true), Paint()..color = shade(stein, -0.3));
      }
      final kante = i < stufen / 2 ? a : b;
      c.drawLine(Hafen._g(kante, y0, h), Hafen._g(kante, y1, h), Paint()
        ..color = shade(stein, 0.42)
        ..strokeWidth = 0.05);
    }
    // Niedrige Brüstung auf beiden Seiten.
    for (final y in [y0, y1]) {
      c
        ..drawPath(flaeche(y, z, (x) => z(x) + 0.34), Paint()..color = shade(stein, y == y1 ? -0.1 : -0.3))
        ..drawPath(
          Path()
            ..addPolygon([
              for (var i = 0; i <= n; i++) Hafen._g(x0 + (x1 - x0) * i / n, y - 0.14, z(x0 + (x1 - x0) * i / n) + 0.34),
              for (var i = n; i >= 0; i--) Hafen._g(x0 + (x1 - x0) * i / n, y, z(x0 + (x1 - x0) * i / n) + 0.34),
            ], true),
          Paint()..color = shade(stein, 0.3),
        );
    }
  }

  @override
  void _ponton(Canvas c, RoomDef r) {
    final d = _deck(r);
    const s = Hafen.tief * Hafen._je;
    c.drawRect(d.shift(const Offset(s + 0.2, s + 0.2)), Paint()..color = const Color(0x55040C16));
    const holz = Color(0xFF6B5847);
    void pfaehle(Offset a, double lang, bool ost) => Hafen._anWand(c, a, ost, () {
          c.drawRect(Rect.fromLTRB(0, -Hafen.tief, lang, 0), Paint()..color = const Color(0xB3081420));
          for (var x = 0.25; x < lang; x += 1.45) {
            final f = Rect.fromLTRB(x - 0.11, -Hafen.tief - 0.05, x + 0.11, 0);
            c
              ..drawRect(f, Paint()..shader = Gradient.linear(f.topLeft, f.topRight, [shade(holz, -0.42), shade(holz, ost ? 0.1 : -0.06), shade(holz, -0.4)], const [0, 0.4, 1]))
              ..drawRect(Rect.fromLTRB(f.left, f.top, f.right, f.top + 0.2), Paint()..color = const Color(0xCC39492F));
          }
          c.drawRect(Rect.fromLTRB(0, -0.15, lang, 0), Paint()..color = shade(holz, ost ? 0.02 : -0.14));
          Hafen._wasserlinie(c, lang, Rng((lang * 23).round()));
        });
    pfaehle(d.bottomLeft, d.width, false);
    pfaehle(d.topRight, d.height, true);
    Hafen._bohlen(c, Path()..addRect(d), d, const Color(0xFF7A6552));
  }

  // --- Dinge der Kulisse ---------------------------------------------------------

  static const _putz = [Color(0xFFC98F7E), Color(0xFFD2A86C), Color(0xFFB9615A), Color(0xFFD9C3A0), Color(0xFF8FA79C), Color(0xFFC7A0A6), Color(0xFFB98254)];

  static double traufe(int samen) => 1.3 + 1.12 * (2 + (samen >> 4) % 2);

  /// Ein Haus der Zeile: unten Wassertor und kleine Gitterfenster, darüber der
  /// Saal mit einer Reihe von Spitzbögen und Balkon, oben schlichte Fenster.
  void palazzo(IsoPen pen, Rng rng, int samen, {required int breit, required bool ecke, double tief = 3.4}) {
    final c = pen.c;
    final u0 = pen.east ? 1.0 - breit : 0.0, u1 = u0 + breit;
    const v1 = 1.0;
    final v0 = v1 - tief, seite = pen.sideU(u0, u1);
    final ht = traufe(samen), stock = ((ht - 1.3) / 1.12).round();
    final wand = mix(_putz[(samen >> 7) % _putz.length], pal.fog, 0.18);
    final vorn = pen.east ? shade(wand, -0.2) : wand, neben = pen.east ? shade(wand, -0.02) : shade(wand, -0.36);
    final stein = mix(_istrien, pal.fog, 0.12), rand = shade(stein, pen.east ? -0.16 : 0.04);
    final ziegel = mix(const Color(0xFF8E4F3B), pal.fog, 0.14);

    pen.onSide(seite, () {
      final r = Rect.fromLTRB(v0, 0, v1, ht);
      c.drawRect(r, Paint()..shader = Gradient.linear(r.topLeft, r.bottomLeft, [shade(neben, -0.35), neben]));
      if (!ecke) return;
      for (var s = 0; s < stock; s++) {
        for (var i = 0; i < 3; i++) {
          _spitzfenster(c, v0 + 0.6 + i * 1.05, 1.52 + s * 1.12, 0.36, 0.66, rng, shade(stein, pen.east ? 0 : -0.3), dunkler: 0.15);
        }
      }
    });

    // Flaches Walmdach mit Mönch und Nonne.
    const ue = 0.2;
    final gh = 0.62 + tief * 0.06, vm = (v0 + v1) / 2, l = u0 - ue, r = u1 + ue, k = math.min(breit / 2, tief / 2) * 0.8;
    final a = pen.p(l, v1 + ue, ht), b = pen.p(r, v1 + ue, ht), d = pen.p(l + k + ue, vm, ht + gh), e = pen.p(r - k - ue, vm, ht + gh);
    pen.poly([a, b, e, d], pen.fill(shade(ziegel, pen.east ? -0.14 : 0.1)));
    pen.poly(pen.east ? [a, d, pen.p(l, v0 - ue, ht)] : [b, e, pen.p(r, v0 - ue, ht)], pen.fill(shade(ziegel, pen.east ? 0.06 : -0.24)));
    final rille = pen.stroke(withAlpha(shade(ziegel, -0.6), 0.42), 0.9);
    for (var i = 1; i < breit * 4; i++) {
      final t = i / (breit * 4);
      c.drawLine(Offset.lerp(a, b, t)!, Offset.lerp(d, e, t)!, rille);
    }
    for (var i = 0; i < 9; i++) {
      final t = rng.nextDouble(), q = rng.nextDouble() * 0.8;
      final m = Offset.lerp(Offset.lerp(a, b, t)!, Offset.lerp(d, e, t)!, q)!;
      c.drawLine(m, m.translate(2.4, pen.east ? -1.2 : 1.2), pen.stroke(withAlpha(shade(ziegel, 0.5), 0.45), 1.3));
    }
    c.drawLine(d, e, pen.stroke(shade(ziegel, 0.34), 1.8));

    // Schornstein wie ein umgedrehter Eimer, manchmal eine Holzterrasse auf dem Dach.
    void kamin(double u, double v) {
      final z = ht + gh * 0.45;
      pen.box(u - 0.13, v - 0.13, u + 0.13, v + 0.13, z, z + 0.7, shade(vorn, -0.06));
      final o = pen.p(u, v, z + 0.7), h = pen.p(u, v, z + 1.16);
      c
        ..drawPath(Path()..addPolygon([o.translate(-4.4, 0), h.translate(-9.4, 0), h.translate(9.4, 0), o.translate(4.4, 0)], true), pen.fill(shade(vorn, 0.1)))
        ..drawPath(Path()..addPolygon([o.translate(1, 0), h.translate(2, 0), h.translate(9.4, 0), o.translate(4.4, 0)], true), pen.fill(shade(vorn, -0.24)))
        ..drawOval(Rect.fromCenter(center: h, width: 18.8, height: 7), pen.fill(shade(vorn, 0.28)))
        ..drawOval(Rect.fromCenter(center: h, width: 13, height: 4.4), pen.fill(const Color(0xFF241B1C)));
    }

    if ((samen >> 11) % 3 == 0 && breit > 3) {
      final m = (u0 + u1) / 2, z = ht + gh + 0.22, holz = mix(const Color(0xFF6B5040), pal.fog, 0.12);
      for (final (u, v) in [(m - 0.8, vm - 0.5), (m + 0.8, vm - 0.5), (m - 0.8, vm + 0.6), (m + 0.8, vm + 0.6)]) {
        c.drawLine(pen.p(u, v, ht + gh * 0.4), pen.p(u, v, z), pen.stroke(shade(holz, -0.3), 2.2));
      }
      pen.box(m - 0.95, vm - 0.65, m + 0.95, vm + 0.75, z, z + 0.07, holz, top: shade(holz, 0.22));
      for (var i = 0; i <= 6; i++) {
        final u = m - 0.95 + 1.9 * i / 6;
        c.drawLine(pen.p(u, vm + 0.75, z + 0.07), pen.p(u, vm + 0.75, z + 0.42), pen.stroke(holz, 1.2));
      }
      c.drawLine(pen.p(m - 0.95, vm + 0.75, z + 0.42), pen.p(m + 0.95, vm + 0.75, z + 0.42), pen.stroke(shade(holz, 0.2), 1.8));
      // Wäsche vom Karneval trocknet noch.
      for (final (i, f) in const [Color(0xFFD9C27A), Color(0xFFC0506A), Color(0xFFE8E2D4)].indexed) {
        final o = pen.p(m - 0.6 + i * 0.52, vm - 0.1, z + 0.62);
        c.drawPath(Path()..addPolygon([o.translate(-4, 0), o.translate(4, 0), o.translate(3, 9), o.translate(-3, 9)], true), pen.fill(f));
      }
      c.drawLine(pen.p(m - 0.9, vm - 0.1, z + 0.64), pen.p(m + 0.9, vm - 0.1, z + 0.64), pen.stroke(const Color(0xFF3A3532), 0.8));
    }
    kamin(u0 + breit * (rng.chance(0.5) ? 0.2 : 0.8), vm + 0.55);

    pen.onFront(v1, () {
      final f = Rect.fromLTRB(u0, 0, u1, ht);
      c.drawRect(f, Paint()..shader = Gradient.linear(f.topLeft, f.bottomLeft, [shade(vorn, -0.4), vorn, shade(vorn, 0.06)], const [0, 0.35, 1]));
      c.save();
      c.clipRect(f);
      // Unten hat das Wasser den Putz geholt, da liegt der Backstein frei.
      for (var i = 0; i < breit * 2; i++) {
        final m = Offset(u0 + rng.nextDouble() * breit, 0.1 + rng.nextDouble() * (i.isEven ? 0.7 : ht));
        weicherFleck(c, m, 0.24 + rng.nextDouble() * 0.4, 0.14 + rng.nextDouble() * 0.2, 0, i.isEven ? shade(ziegel, -0.1) : shade(vorn, rng.chance(0.5) ? 0.2 : -0.22), 0.5);
      }
      c.restore();
      final heller = Paint()..color = rand, dunkel = Paint()..color = const Color(0x42000000);
      for (final z in [1.24, ht - 0.1]) {
        c
          ..drawRect(Rect.fromLTRB(u0, z - 0.06, u1, z), dunkel)
          ..drawRect(Rect.fromLTRB(u0 - 0.03, z, u1 + 0.03, z + 0.08), heller);
      }
      for (var z = 0.0; z < ht - 0.1; z += 0.3) {
        final lang = (z / 0.3).round().isEven ? 0.22 : 0.14;
        c
          ..drawRect(Rect.fromLTRB(u0, z + 0.02, u0 + lang, z + 0.27), heller)
          ..drawRect(Rect.fromLTRB(u1 - lang, z + 0.02, u1, z + 0.27), heller);
      }
      final mitte = (u0 + u1) / 2;
      // Haustor mit Laterne, daneben Gitterfenster.
      final tor = Path()
        ..moveTo(mitte - 0.32, 0)
        ..lineTo(mitte - 0.32, 0.62)
        ..arcToPoint(Offset(mitte + 0.32, 0.62), radius: const Radius.circular(0.32), clockwise: false)
        ..lineTo(mitte + 0.32, 0)
        ..close();
      final offen = samen % 3 == 0;
      c
        ..drawPath(tor, Paint()..color = rand..style = PaintingStyle.stroke..strokeWidth = 0.14)
        ..drawPath(tor, Paint()..color = offen ? shade(_warm, -0.12) : const Color(0xFF2C2A33));
      if (!offen) c.drawLine(Offset(mitte, 0), Offset(mitte, 0.92), Paint()..color = const Color(0xFF14131A)..strokeWidth = 0.025);
      for (var u = u0 + 0.55; u < u1 - 0.4; u += 0.9) {
        if ((u - mitte).abs() < 0.62) continue;
        final g = Rect.fromLTWH(u - 0.16, 0.5, 0.32, 0.4);
        c
          ..drawRect(g.inflate(0.05), heller)
          ..drawRect(g, Paint()..color = rng.chance(0.4) ? shade(_warm, -0.25) : const Color(0xFF1B2230));
        for (var i = 1; i < 3; i++) {
          c
            ..drawLine(Offset(g.left + 0.107 * i, g.top), Offset(g.left + 0.107 * i, g.bottom), Paint()..color = const Color(0xFF14131A)..strokeWidth = 0.02)
            ..drawLine(Offset(g.left, g.top + 0.133 * i), Offset(g.right, g.top + 0.133 * i), Paint()..color = const Color(0xFF14131A)..strokeWidth = 0.02);
        }
      }
      // Der Saal: Fenster dicht an dicht in der Mitte, davor ein Balkon.
      final reihe = breit <= 3 ? 2 : breit == 4 ? 3 : 4, an = rng.chance(0.7);
      for (var s = 0; s < stock; s++) {
        final z = 1.52 + s * 1.12;
        if (s == 0) {
          for (var i = 0; i < reihe; i++) {
            _spitzfenster(c, mitte + (i - (reihe - 1) / 2) * 0.46, z, 0.36, 0.72, rng, rand, licht: an);
          }
          final halb = reihe * 0.23 + 0.1;
          c
            ..drawRect(Rect.fromLTRB(mitte - halb, z - 0.2, mitte + halb, z - 0.11), Paint()..color = const Color(0x55000000))
            ..drawRect(Rect.fromLTRB(mitte - halb, z - 0.12, mitte + halb, z - 0.04), heller)
            ..drawRect(Rect.fromLTRB(mitte - halb, z + 0.16, mitte + halb, z + 0.21), heller);
          for (var u = mitte - halb + 0.05; u < mitte + halb; u += 0.105) {
            c.drawRect(Rect.fromLTRB(u - 0.022, z - 0.04, u + 0.022, z + 0.16), heller);
          }
          for (final u in [u0 + 0.46, u1 - 0.46]) {
            if ((u - mitte).abs() > halb + 0.2) _spitzfenster(c, u, z, 0.32, 0.66, rng, rand);
          }
        } else {
          final zahl = breit <= 3 ? 2 : breit - 1;
          for (var i = 0; i < zahl; i++) {
            _spitzfenster(c, u0 + breit * (i + 0.5) / zahl, z, 0.32, 0.58, rng, rand, laeden: samen.isEven);
          }
        }
      }
    });
    // Laterne am Tor.
    final m = pen.p((u0 + u1) / 2 + 0.55, v1 + 0.08, 0.98);
    c
      ..drawCircle(m, 8, Paint()..shader = Gradient.radial(m, 8, [withAlpha(_hell, 0.5), withAlpha(_hell, 0)]))
      ..drawRect(Rect.fromCenter(center: m, width: 4, height: 5.4), pen.fill(const Color(0xFF2A2320)))
      ..drawRect(Rect.fromCenter(center: m, width: 2.6, height: 3.8), pen.fill(_hell));
  }

  /// Venezianischer Spitzbogen um [u], Unterkante [z].
  void _spitzfenster(Canvas c, double u, double z, double b, double h, Rng rng, Color rahmen, {bool? licht, bool laeden = false, double dunkler = 0}) {
    final an = licht ?? rng.chance(0.4), x = b / 2;
    final form = Path()
      ..moveTo(u - x, z)
      ..lineTo(u - x, z + h * 0.62)
      ..cubicTo(u - x, z + h * 0.8, u - x * 0.22, z + h * 0.8, u, z + h)
      ..cubicTo(u + x * 0.22, z + h * 0.8, u + x, z + h * 0.8, u + x, z + h * 0.62)
      ..lineTo(u + x, z)
      ..close();
    if (laeden) {
      final f = Paint()..color = shade(const Color(0xFF3F6457), -0.1 - dunkler);
      for (final s in const [-1, 1]) {
        c.drawRect(Rect.fromCenter(center: Offset(u + s * (b * 0.78), z + h * 0.32), width: b * 0.42, height: h * 0.66), f);
      }
    }
    c.drawPath(form, Paint()..color = rahmen..style = PaintingStyle.stroke..strokeWidth = 0.1..strokeJoin = StrokeJoin.round);
    c.drawPath(
      form,
      Paint()
        ..shader = Gradient.linear(Offset(u, z), Offset(u, z + h), an ? [shade(_warm, -0.1 - dunkler * 0.4), shade(_hell, -dunkler * 0.4)] : const [Color(0xFF2E3F55), Color(0xFF172030)]),
    );
    c
      ..drawLine(Offset(u, z), Offset(u, z + h * 0.7), Paint()..color = shade(rahmen, -0.3)..strokeWidth = 0.025)
      ..drawLine(Offset(u - x, z + h * 0.36), Offset(u + x, z + h * 0.36), Paint()..color = shade(rahmen, -0.3)..strokeWidth = 0.02);
    // Ab und zu tanzt jemand hinter der Scheibe.
    if (an && rng.chance(0.24)) {
      final s = Paint()..color = const Color(0xB3402418);
      c
        ..drawCircle(Offset(u + b * 0.08, z + h * 0.42), b * 0.13, s)
        ..drawPath(Path()..addPolygon([Offset(u - b * 0.02, z + h * 0.34), Offset(u + b * 0.18, z + h * 0.34), Offset(u + b * 0.3, z), Offset(u - b * 0.16, z)], true), s);
    }
  }

  /// Der Glockenturm: Backstein, helle Glockenstube, grüne Spitze, goldener Engel.
  void campanile(IsoPen pen, Rng rng) {
    final c = pen.c;
    final ziegel = mix(const Color(0xFF9A5A44), pal.fog, 0.24), stein = mix(_istrien, pal.fog, 0.2), kupfer = mix(const Color(0xFF5C9482), pal.fog, 0.2);
    const a = -1.1, b = 1.1, z = 7.4;
    pen.box(a, a, b, b, 0, z, ziegel);
    for (final sued in const [true, false]) {
      void ebene() {
        final lise = Paint()..color = shade(ziegel, sued ? 0.16 : -0.32);
        for (var i = 0; i < 4; i++) {
          final u = a + 0.14 + i * 0.64;
          c.drawRect(Rect.fromCenter(center: Offset(u, z / 2), width: 0.2, height: z), lise);
        }
        for (var i = 0; i < 6; i++) {
          c.drawRect(Rect.fromCenter(center: Offset(0, 1.2 + i * 1.02), width: 0.12, height: 0.26), Paint()..color = const Color(0xFF241C22));
        }
      }

      sued ? pen.onFront(b, ebene) : pen.onSide(b, ebene);
    }
    pen.box(a - 0.14, a - 0.14, b + 0.14, b + 0.14, z, z + 0.16, stein);
    pen.box(a, a, b, b, z + 0.16, z + 1.5, stein);
    for (final sued in const [true, false]) {
      void ebene() {
        for (var i = 0; i < 4; i++) {
          final u = a + 0.32 + i * 0.52;
          c.drawPath(
            Path()
              ..moveTo(u - 0.18, z + 0.32)
              ..lineTo(u - 0.18, z + 1.02)
              ..arcToPoint(Offset(u + 0.18, z + 1.02), radius: const Radius.circular(0.18), clockwise: false)
              ..lineTo(u + 0.18, z + 0.32)
              ..close(),
            Paint()..color = sued ? shade(_warm, -0.05) : shade(_warm, -0.35),
          );
        }
      }

      sued ? pen.onFront(b, ebene) : pen.onSide(b, ebene);
    }
    pen.box(a - 0.14, a - 0.14, b + 0.14, b + 0.14, z + 1.5, z + 1.66, stein);
    pen.box(a + 0.1, a + 0.1, b - 0.1, b - 0.1, z + 1.66, z + 2.5, ziegel);
    const d = 1.06, u = z + 2.5;
    final s = pen.p(0, 0, u + 2.5);
    pen.poly([pen.p(-d, d, u), pen.p(d, d, u), s], pen.fill(shade(kupfer, 0.14)));
    pen.poly([pen.p(d, d, u), pen.p(d, -d, u), s], pen.fill(shade(kupfer, -0.26)));
    const gold = Color(0xFFF0C867);
    c
      ..drawCircle(s.translate(0, -5), 12, Paint()..shader = Gradient.radial(s.translate(0, -5), 12, [withAlpha(gold, 0.4), withAlpha(gold, 0)]))
      ..drawPath(Path()..addPolygon([s.translate(-2.6, 1), s.translate(0, -11), s.translate(2.6, 1)], true), pen.fill(gold))
      ..drawCircle(s.translate(0, -12), 2, pen.fill(gold))
      ..drawPath(Path()..addPolygon([s.translate(0, -8), s.translate(-8, -13), s.translate(-4, -5)], true), pen.fill(gold))
      ..drawPath(Path()..addPolygon([s.translate(0, -8), s.translate(8, -13), s.translate(4, -5)], true), pen.fill(shade(gold, -0.2)));
  }

  /// Kirche mit großer Kuppel und zwei Schnecken aus Stein.
  void kuppelkirche(IsoPen pen, Rng rng) {
    final c = pen.c;
    final stein = mix(const Color(0xFFD8D0C0), pal.fog, 0.24), blei = mix(const Color(0xFF7D94A8), pal.fog, 0.18);
    const r = 2.1;
    pen.box(-r, -r, r, r, 0, 3.0, stein);
    for (final sued in const [true, false]) {
      void ebene() {
        final hell = Paint()..color = shade(stein, sued ? 0.2 : -0.2), f = Paint()..color = sued ? shade(_warm, -0.12) : shade(_warm, -0.4);
        for (final u in const [-1.95, -0.85, 0.85, 1.95]) {
          c.drawRect(Rect.fromCenter(center: Offset(u, 1.5), width: 0.22, height: 3), hell);
        }
        for (final (u, z) in const [(-1.4, 1.4), (0.0, 1.0), (1.4, 1.4)]) {
          final b = u == 0 ? 0.42 : 0.24, h = u == 0 ? 1.1 : 0.7;
          c.drawPath(
            Path()
              ..moveTo(u - b, z - 0.7)
              ..lineTo(u - b, z - 0.7 + h)
              ..arcToPoint(Offset(u + b, z - 0.7 + h), radius: Radius.circular(b), clockwise: false)
              ..lineTo(u + b, z - 0.7)
              ..close(),
            f,
          );
        }
        c.drawPath(Path()..addPolygon(const [Offset(-1.0, 2.5), Offset(1.0, 2.5), Offset(0, 3.2)], true), hell);
      }

      sued ? pen.onFront(r, ebene) : pen.onSide(r, ebene);
    }
    final fuss = pen.p(0, 0, 3.2), breit = 2 * r * Iso.halfW * 0.94;
    final trommel = Rect.fromCenter(center: fuss.translate(0, -12), width: breit, height: 40);
    c
      ..drawRRect(RRect.fromRectAndRadius(trommel, const Radius.circular(10)), Paint()..shader = Gradient.linear(trommel.centerLeft, trommel.centerRight, [shade(stein, 0.05), shade(stein, 0.2), shade(stein, -0.4)], const [0, 0.35, 1]))
      ..drawOval(Rect.fromCenter(center: trommel.bottomCenter, width: breit, height: 22), pen.fill(shade(stein, -0.2)));
    for (var i = 0; i < 6; i++) {
      final x = trommel.left + breit * (0.12 + i * 0.152);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, trommel.center.dy + 2), width: breit * 0.06, height: 22), const Radius.circular(4)), pen.fill(i < 4 ? shade(_warm, -0.08) : shade(_warm, -0.4)));
    }
    final o = trommel.topCenter.translate(0, 6), hoch = breit * 0.5;
    final kuppel = Path()
      ..moveTo(o.dx - breit * 0.5, o.dy)
      ..cubicTo(o.dx - breit * 0.52, o.dy - hoch * 0.8, o.dx - breit * 0.2, o.dy - hoch, o.dx, o.dy - hoch * 1.04)
      ..cubicTo(o.dx + breit * 0.2, o.dy - hoch, o.dx + breit * 0.52, o.dy - hoch * 0.8, o.dx + breit * 0.5, o.dy)
      ..quadraticBezierTo(o.dx, o.dy + 18, o.dx - breit * 0.5, o.dy)
      ..close();
    c.drawPath(kuppel, Paint()..shader = Gradient.radial(o.translate(-breit * 0.18, -hoch * 0.7), breit * 0.8, [shade(blei, 0.42), blei, shade(blei, -0.5)], const [0, 0.4, 1]));
    for (var i = -3; i <= 3; i++) {
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - hoch * 1.03)
          ..quadraticBezierTo(o.dx + i * breit * 0.13, o.dy - hoch * 0.8, o.dx + i * breit * 0.155, o.dy + 7 - i.abs() * 2),
        pen.stroke(withAlpha(shade(blei, -0.5), 0.4), 1),
      );
    }
    final l = o.translate(0, -hoch * 1.02);
    c
      ..drawRect(Rect.fromCenter(center: l.translate(0, -9), width: 15, height: 20), pen.fill(stein))
      ..drawRect(Rect.fromCenter(center: l.translate(-1, -8), width: 5, height: 13), pen.fill(_hell))
      ..drawOval(Rect.fromCenter(center: l.translate(0, -19), width: 18, height: 14), pen.fill(shade(blei, 0.1)))
      ..drawLine(l.translate(0, -24), l.translate(0, -36), pen.stroke(const Color(0xFFF0C867), 1.8))
      ..drawCircle(l.translate(0, -28), 2.4, pen.fill(const Color(0xFFF0C867)));
  }

  static const _gondelschwarz = Color(0xFF14131C), _gondelglanz = Color(0xFF4A5568);

  /// Eine Gondel, der Bug zeigt nach Süden, mit [quer] nach Osten; [sinn] −1 dreht sie um.
  static void gondel(IsoPen pen, Rng rng, {bool quer = false, bool leute = false, int sinn = 1}) {
    final c = pen.c;
    Offset p(double l, double b, double z) => quer ? pen.p(0.5 + l * sinn, 0.5 + b, z) : pen.p(0.5 + b, 0.5 + l * sinn, z);
    const lang = 2.6, halb = 0.36;
    double weit(double t) => halb * math.pow(math.max(0.0, 1 - t * t), 0.62);
    double hub(double t) => 0.16 + 0.62 * math.pow(t.abs(), 3.4);
    const n = 18;
    final links = [for (var i = 0; i <= n; i++) (-1 + 2 * i / n)];
    c.drawPath(
      Path()..addPolygon([for (final t in links) p(t * lang * 0.96 + 0.1, -weit(t) + 0.18, 0), for (final t in links.reversed) p(t * lang * 0.96 + 0.1, weit(t) + 0.2, 0)], true),
      pen.fill(const Color(0x59040A12)),
    );
    // Bordwand auf der Seite, die man sieht, dann das Deck.
    c.drawPath(
      Path()..addPolygon([for (final t in links) p(t * lang, weit(t), hub(t)), for (final t in links.reversed) p(t * lang * 0.9, weit(t) * 0.72, 0)], true),
      pen.fill(_gondelschwarz),
    );
    c.drawPath(Path()..addPolygon([for (final t in links) p(t * lang, weit(t), hub(t)), for (final t in links.reversed) p(t * lang, -weit(t), hub(t))], true), pen.fill(const Color(0xFF23222E)));
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(Path()..addPolygon([for (final t in links) p(t * lang, s * weit(t), hub(t))], false), pen.stroke(_gondelglanz, 1.5));
    }
    // Rote Polster und ein Teppich.
    c.drawPath(Path()..addPolygon([p(-0.75, -0.26, 0.13), p(0.75, -0.26, 0.13), p(0.75, 0.26, 0.13), p(-0.75, 0.26, 0.13)], true), pen.fill(const Color(0xFF7A2136)));
    for (final l in const [-0.62, 0.42]) {
      c.drawPath(Path()..addPolygon([p(l, -0.24, 0.3), p(l + 0.24, -0.24, 0.3), p(l + 0.24, 0.24, 0.3), p(l, 0.24, 0.3)], true), pen.fill(const Color(0xFFB53A50)));
      c.drawLine(p(l, -0.24, 0.3), p(l, 0.24, 0.3), pen.stroke(const Color(0xFFE2C06A), 1.4));
    }
    // Der Bugschmuck: ein silberner Kamm mit sechs Zinken.
    final bug = p(lang, 0, hub(1)), oben = bug.translate(0, -13);
    c
      ..drawLine(bug.translate(0, 3), oben, pen.stroke(const Color(0xFFD6DEE6), 2.6))
      ..drawArc(Rect.fromCenter(center: oben.translate(1.6, 0), width: 8, height: 8), math.pi, 3.6, false, pen.stroke(const Color(0xFFD6DEE6), 2.4));
    for (var i = 0; i < 5; i++) {
      c.drawLine(oben.translate(0, 3.0 + i * 2.2), oben.translate((quer ? 5 : -5) * sinn * 1.0, 3.0 + i * 2.2), pen.stroke(const Color(0xFFD6DEE6), 1.1));
    }
    if (leute) {
      final o = p(-lang * 0.62, 0, 0.3);
      c
        ..drawOval(Rect.fromCenter(center: o.translate(0, -12), width: 8, height: 18), pen.fill(const Color(0xFFD9D4CC)))
        ..drawRect(Rect.fromCenter(center: o.translate(0, -2), width: 6, height: 10), pen.fill(const Color(0xFF22242E)))
        ..drawCircle(o.translate(0, -24), 3.8, pen.fill(const Color(0xFFC99B7C)))
        ..drawOval(Rect.fromCenter(center: o.translate(0, -27), width: 13, height: 3.6), pen.fill(const Color(0xFFE2C98F)))
        ..drawLine(o.translate(5, -22), p(-lang * 0.9, 0.75, -0.2), pen.stroke(const Color(0xFF8A6B4A), 1.8));
    }
    final l = p(lang * 0.7, 0, 0.56);
    c
      ..drawCircle(l, 9, Paint()..shader = Gradient.radial(l, 9, [withAlpha(_hell, 0.55), withAlpha(_hell, 0)]))
      ..drawCircle(l, 2.2, pen.fill(_hell));
  }

  /// Zwei bunt geringelte Pfähle im Wasser, oben eine goldene Kugel.
  static void pali(IsoPen pen, Rng rng, {bool rot = false}) {
    final c = pen.c;
    final farbe = rot ? const Color(0xFFB4374A) : const Color(0xFF2F5C98);
    for (final (u, v, h) in [(0.25, 0.3, 1.5), (0.8, 0.62, 1.72)]) {
      final a = pen.p(u, v, 0), b = pen.p(u, v, h + rng.nextDouble() * 0.14);
      c
        ..drawOval(Rect.fromCenter(center: a, width: 15, height: 6), pen.fill(const Color(0x66040A12)))
        ..drawLine(a, b, pen.stroke(const Color(0xFFE9E3D6), 5.4)..strokeCap = StrokeCap.butt);
      final n = ((a.dy - b.dy) / 7).round();
      for (var i = 0; i < n; i++) {
        final y = a.dy - 2 - i * 7.0;
        c.drawPath(Path()..addPolygon([Offset(a.dx - 2.7, y), Offset(a.dx + 2.7, y - 3), Offset(a.dx + 2.7, y - 6.4), Offset(a.dx - 2.7, y - 3.4)], true), pen.fill(farbe));
      }
      c
        ..drawLine(a.translate(1.7, 0), b.translate(1.7, 0), pen.stroke(const Color(0x40000000), 2)..strokeCap = StrokeCap.butt)
        ..drawCircle(b.translate(0, -2), 3.3, pen.fill(const Color(0xFFE3B64E)))
        ..drawCircle(b.translate(-0.9, -3), 1.1, pen.fill(const Color(0xFFFFF0C0)))
        ..drawLine(a.translate(-2.7, -1), a.translate(2.7, -1), pen.stroke(const Color(0xFF39492F), 3));
    }
  }

  // --- Bewegt ------------------------------------------------------------------

  @override
  List<(double, double, double, double, double)> get _moewen => [
        (kaiOst + 4.0, kaiSued * 0.5, 2.6, 23, 0.0),
        (w * 0.24, kaiSued + 5.5, 3.2, -27, 2.1),
      ];

  /// Zwei Gondeln ziehen langsam über den großen Kanal, am Bug eine Laterne.
  static const _fahrten = [(7.5, 74.0, 0.0, 1), (11.0, 96.0, 0.55, -1)];

  @override
  void leben(Canvas c, Rect cull, double t, {bool nacht = false}) {
    _glitzern(c, cull, t, nacht);
    for (var i = 0; i < kaiOst; i++) {
      _schwapp(c, cull, t, i + 0.5, kaiSued.toDouble(), false, i, nacht);
    }
    for (var i = 0; i < kaiSued; i++) {
      _schwapp(c, cull, t, kaiOst.toDouble(), i + 0.4, true, i, nacht);
    }
    for (final (weit, um, ph, sinn) in _fahrten) {
      final s = (t / um + ph) % 1.0, x = -reichweite + 3 + (w + 2 * reichweite - 6) * (sinn > 0 ? s : 1 - s), y = kaiSued + weit;
      final k = deckkraft(_abstand(x, y));
      if (k < 0.12) continue;
      final o = Iso.toScreen(x, y, -Hafen.tief + 0.025 * math.sin(t * 1.1 + ph * 9));
      if (!cull.inflate(110).contains(o)) continue;
      c.save();
      final feld = Rect.fromCenter(center: o, width: 260, height: 190);
      c.saveLayer(feld, Paint()..color = Color.fromRGBO(0, 0, 0, k));
      c.translate(o.dx, o.dy);
      final m = Iso.toScreen(0.5, 0.5);
      c.translate(-m.dx, -m.dy);
      gondel(IsoPen(c, 0, 0), Rng(7), quer: true, leute: true, sinn: sinn);
      c.restore();
      c.restore();
      // Die Laterne zieht eine zitternde Spur.
      final l = Iso.toScreen(x + sinn * 1.8, y, -Hafen.tief);
      for (var i = 0; i < 5; i++) {
        final a = 0.34 * k * (1 - i / 5) * (0.7 + 0.3 * math.sin(t * 3 + i * 1.7));
        c.drawOval(Rect.fromCenter(center: l.translate(2 * math.sin(t * 1.6 + i), 5.0 + i * 5.5), width: 9 - i * 1.1, height: 2.2), Paint()..color = withAlpha(_hell, a));
      }
    }
    _kreisen(c, cull, t, nacht);
  }
}
