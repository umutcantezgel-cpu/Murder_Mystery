import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../kochen_spiel.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'stift.dart';

/// Wo Topf und Zutaten stehen. Gemessen wird in [m], die Mitte des Topfrands ist der Nullpunkt der Bilder.
class Kochplan {
  Kochplan(Rect frei, Size g, this.zahl) {
    hoch = frei.height > frei.width;
    if (hoch) {
      m = math.min(frei.width / 51, frei.height / 80);
      topf = Offset(frei.center.dx, frei.top + 54.5 * m);
      _ecke = Offset(frei.center.dx - 25.5 * m, frei.top + (zahl > 3 ? 0 : 8) * m);
      _feld = Size(17 * m, 18 * m);
    } else {
      m = math.min(frei.width / 112, (g.height - frei.top) / 50);
      topf = Offset(frei.center.dx + 25 * m, frei.top + 21 * m);
      _ecke = Offset(frei.center.dx - 54 * m, frei.top + (zahl > 3 ? 0 : 7) * m);
      _feld = Size(17.5 * m, 19 * m);
    }
  }

  final int zahl;
  late final bool hoch;
  late final double m;
  late final Offset topf, _ecke;
  late final Size _feld;

  /// Drei nebeneinander, die letzte Reihe in der Mitte.
  Offset platz(int i) {
    final reihe = i ~/ 3, voll = math.min(3, zahl - reihe * 3), luecke = (3 - voll) / 2;
    return _ecke + Offset((i % 3 + 0.5 + luecke) * _feld.width, (reihe + 0.44) * _feld.height);
  }

  Offset schild(int i) => platz(i) + Offset(0, 8.9 * m);

  /// Wo man etwas hält, das in den Topf läuft.
  Offset get ueber => topf + Offset(5, -15) * m;

  /// Wo [p] im Topf ist: eins ist der Rand.
  Offset imTopf(Offset p) => Offset((p.dx - topf.dx) / (18 * m), (p.dy - topf.dy - 1.5 * m) / (12.4 * m));
  Offset ausTopf(Offset v) => topf + Offset(v.dx * 18, v.dy * 12.4 + 1.5) * m;

  /// Platz für einen Fladen auf der Platte.
  Offset fladen(int i) => i == 0 ? topf : topf + Offset(math.cos((i - 1) * math.pi / 3.5 - 1.2) * 14.2, math.sin((i - 1) * math.pi / 3.5 - 1.2) * 9.4) * m;
}

/// Was eine Zutat aus dem Topf macht: Farbe, wie hoch er danach steht, wie sehr sie färbt, und was darin schwimmt.
class Kochstoff {
  const Kochstoff(this.farbe, this.stand, this.deckt, [this.stueck = '', this.zahl = 0]);

  final Color farbe;
  final double stand, deckt;
  final String stueck;
  final int zahl;

  static const alle = {
    'zwiebeln': Kochstoff(Color(0xFFB98A45), 0.2, 1, 'zwiebel', 46),
    'kurkuma': Kochstoff(Color(0xFFE0A11C), 0.24, 0.9),
    'linsen': Kochstoff(Color(0xFFB9853F), 0.5, 0.25, 'linse', 90),
    'wasser': Kochstoff(Color(0xFFCBB37C), 0.78, 0.35),
    'zitrone': Kochstoff(Color(0xFFE8BE55), 0.82, 0.4),
    'koriander': Kochstoff(Color(0xFFB5A344), 0.84, 0.05, 'blatt', 26),
    'harz': Kochstoff(Color(0xFFB9772C), 0.45, 1, 'harz', 1),
    'pulver': Kochstoff(Color(0xFFC2452B), 0.62, 1, 'klumpen', 24),
    'oel': Kochstoff(Color(0xFFCB4E30), 0.66, 0.6, 'auge', 14),
    'mehl': Kochstoff(Color(0xFFEFE4CF), 0.55, 1),
    'milch': Kochstoff(Color(0xFFF4ECDC), 0.5, 1),
    'kakao': Kochstoff(Color(0xFF63391F), 0.6, 0.95, 'brocken', 26),
    'zucker': Kochstoff(Color(0xFF7A4A2B), 0.64, 0.3, 'kristall', 60),
    'vanille': Kochstoff(Color(0xFF6B4026), 0.66, 0.12, 'schote', 2),
    'butter': Kochstoff(Color(0xFF54301C), 0.66, 0.5, 'auge', 14),
    'salz': Kochstoff(Color(0xFF6B4026), 0.66, 0.02),
    'mus': Kochstoff(Color(0xFFB4321E), 0.52, 1, 'klumpen', 18),
    'honig': Kochstoff(Color(0xFFC8501F), 0.62, 0.5, 'auge', 12),
  };
}

/// Ein Stück, das im Topf schwimmt.
class Kochstueck {
  Kochstueck(this.art, this.winkel, this.r, this.gross, this.dreh, this.hell);

  final String art;
  double winkel;
  final double r, gross, dreh, hell;
}

/// Was im Topf ist, und wie es sich dreht.
class Topfinhalt {
  Color _von = const Color(0xFF3A2C20), _nach = const Color(0xFF3A2C20);
  double stand = 0, _ziel = 0, schwung = 0, gedreht = 0, fremd = 0, beult = 0, _beule = 0, beulwinkel = 0;
  Color neu = const Color(0xFF3A2C20);
  final stuecke = <Kochstueck>[];
  bool teig = false;
  final _z = MaterialZufall(77);

  Color farbe(double glatt) => misch(_von, _nach, 0.2 + 0.8 * glatt);

  /// [boden] ist die Farbe der Schüssel, wenn noch nichts darin schwimmt.
  void gib(String id, double glatt, {Color? boden}) {
    final s = Kochstoff.alle[id];
    if (s == null) return;
    _von = farbe(glatt);
    if (boden != null) _von = boden;
    _nach = boden ?? misch(_nach, s.farbe, s.deckt);
    neu = s.farbe;
    fremd = s.deckt > 0.1 && boden == null ? 1 : 0;
    _ziel = math.max(_ziel, s.stand);
    for (var i = 0; i < s.zahl; i++) {
      stuecke.add(Kochstueck(s.stueck, _z.zwischen(0, 2 * math.pi), s.zahl == 1 ? 0.12 : math.sqrt(_z.naechste()) * 0.92, _z.zwischen(0.75, 1.25), _z.zwischen(0, 6.3), _z.zwischen(-0.12, 0.14)));
    }
  }

  void stosse(double winkel) {
    beulwinkel = winkel;
    _beule = 0.24;
  }

  void schritt(double dt) {
    stand += (_ziel - stand) * math.min(1, dt * 3);
    schwung *= math.exp(-dt * 1.6);
    gedreht += schwung * dt;
    for (final s in stuecke) {
      s.winkel += schwung * dt * (1.25 - 0.6 * s.r);
    }
    beult += (_beule - beult) * math.min(1, dt * 14);
    _beule *= math.exp(-dt * 3.4);
  }
}

/// Tisch, Topf und Zutaten, schräg von oben gesehen.
abstract final class Kochbild {
  /// Blatt für alles, was auf dem Tisch liegt, und für alles, was so groß ist wie der Topf.
  static const klein = Rect.fromLTRB(-10, -11, 10, 10), gross = Rect.fromLTRB(-29, -25, 29, 31), brettblatt = Rect.fromLTRB(-25, -15, 25, 16), zwiebelblatt = Rect.fromLTRB(-8, -8, 8, 8);
  static const _tinte = Color(0xFF4A3A28);

  // ------------------------------------------------------------------ Tisch

  static void tisch(Canvas c, Size g, Kochplan p, String ort, List<Kochschritt> dinge) {
    final s = Stift(c, 61), m = p.m;
    switch (ort) {
      case 'zelt':
        _teppich(c, s, g, p);
      case 'grabung' || 'garten':
        _bretter(c, s, g, p, garten: ort == 'garten');
      default:
        _kacheln(c, s, g, p);
    }
    for (var i = 0; i < dinge.length; i++) {
      final o = p.schild(i), b = math.max(9.0, dinge[i].name.length * 1.32 + 2.6) * m;
      s.papier(gedreht(eckPfad(Offset.zero, math.min(b, 16.4 * m), 3.7 * m, 0.4 * m), (i % 3 - 1) * 0.02, o), const Color(0xFFEFE3C6), h: 0.4 * m, fasern: 8);
      maleText(c, dinge[i].name, o, 2.25 * m, _tinte, breite: 15.6 * m, schrift: MSchriftFamilie.papierHand, zeilen: 1);
    }
    // Es wird zum Topf hin warm und zu den Ecken hin dunkel.
    c
      ..drawRect(Offset.zero & g, Paint()..blendMode = BlendMode.softLight..shader = RadialGradient(colors: const [Color(0x88FFD9A0), Color(0x00FFD9A0)]).createShader(Rect.fromCircle(center: p.topf - Offset(0, 14 * m), radius: 56 * m)))
      ..drawRect(Offset.zero & g, Paint()..shader = RadialGradient(colors: const [Color(0x00000000), Color(0x8A0A0604)], stops: const [0.5, 1]).createShader(Rect.fromCenter(center: g.center(Offset.zero), width: g.width * 1.5, height: g.height * 1.35)));
  }

  static void _kacheln(Canvas c, Stift s, Size g, Kochplan p) {
    final m = p.m, z = s.z, b = 11.0 * m, h = 7.8 * m;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF9C9382));
    final x0 = (p.topf.dx % b) - b * 1.5, y0 = (p.topf.dy % h) - h;
    for (var y = y0, r = 0; y < g.height + h; y += h, r++) {
      for (var x = x0, i = 0; x < g.width + b; x += b, i++) {
        final o = Offset(x + b / 2, y + h / 2), f = misch(const Color(0xFFE4DCC8), const Color(0xFFD3C9B0), z.naechste());
        s.koerper(eckPfad(o, b - 0.5 * m, h - 0.5 * m, 0.6 * m), f, h: 0, glanz: 0.18, tief: 0.08, kante: 0.14 * m);
        if ((i * 3 + r * 5) % 7 == 0) {
          // Hier und da eine blaue Blume, wie bei Großmüttern.
          final q = Paint()..color = const Color(0xAA4C6C93);
          for (var k = 0; k < 4; k++) {
            c.drawPath(gedreht(Path()..moveTo(0, 0)..quadraticBezierTo(1.1 * m, -1.4 * m, 0, -2.5 * m)..quadraticBezierTo(-1.1 * m, -1.4 * m, 0, 0), k * math.pi / 2, o), q);
          }
          s.kreis(o, 0.5 * m, const Color(0xFFD9A544));
        }
      }
    }
    // Der Herd unter dem Topf.
    final o = p.topf + Offset(0, 9 * m);
    s
      ..koerper(eckPfad(o, 50 * m, 37 * m, 3 * m), const Color(0xFF33343A), h: 1 * m, glanz: 0.16, tief: 0.35, kante: 0.4 * m)
      ..linie(eckPfad(o, 47 * m, 34 * m, 2.4 * m), const Color(0x3CFFFFFF), 0.2 * m);
    s.metall(ovalPfad(o + Offset(0, 2 * m), 30 * m, 21 * m), const Color(0xFF6A6B70), h: 0.4 * m, kante: 0.2 * m);
    s.kreis(o + Offset(0, 2 * m), 0.1 * m, const Color(0xFF17171A));
    for (var k = 0; k < 4; k++) {
      final w = k * math.pi / 2 + math.pi / 4, r = Offset(math.cos(w) * 22, math.sin(w) * 15.4) * m;
      s.strich(o + Offset(0, 2 * m) + r * 0.45, o + Offset(0, 2 * m) + r, const Color(0xFF111114), 1.5 * m);
      s.strich(o + Offset(0, 1.6 * m) + r * 0.45, o + Offset(0, 1.6 * m) + r, const Color(0xFF4B4C52), 0.5 * m);
    }
  }

  /// Im Kräutergarten liegt überall etwas herum, das man hineintun könnte.
  static void _kraeuter(Stift s, Size g, Kochplan p) {
    final m = p.m, z = s.z;
    for (var i = 0; i < 34; i++) {
      final links = i.isEven, x = links ? z.zwischen(-1, 4) * m : g.width - z.zwischen(-1, 4) * m, y = z.zwischen(0.28, 1) * g.height, f = misch(const Color(0xFF4F7F38), const Color(0xFF8DAE5A), z.naechste()), w = (links ? 1.1 : -1.1) + z.zwischen(-0.7, 0.7);
      for (var k = 0; k < 5; k++) {
        s.koerper(gedreht(ovalPfad(Offset((k.isEven ? 0.8 : -0.8) * m, (1.4 - k * 1.5) * m), 1.5 * m, 2.4 * m), w, Offset(x, y)), ton(f, 0.05 * k), h: 0.3 * m, kante: 0.08 * m);
      }
    }
  }

  static void _gasring(Stift s, Kochplan p) {
    final m = p.m, o = p.topf + Offset(0, 12 * m);
    s.koerper(eckPfad(o, 46 * m, 33 * m, 5 * m), const Color(0xFF3F6E4C), h: 1.2 * m, glanz: 0.3, tief: 0.35, kante: 0.3 * m);
    s.metall(ovalPfad(o, 36 * m, 25 * m), const Color(0xFF6A6B70), h: 0.4 * m, kante: 0.2 * m);
    for (var k = 0; k < 4; k++) {
      final w = k * math.pi / 2 + math.pi / 4, r = Offset(math.cos(w) * 21, math.sin(w) * 14.6) * m;
      s.strich(o + r * 0.5, o + r, const Color(0xFF17171A), 1.4 * m);
    }
    // Der Schlauch verschwindet unter dem Tisch.
    s.strang(Path()..moveTo(o.dx + 21 * m, o.dy + 9 * m)..cubicTo(o.dx + 27 * m, o.dy + 10 * m, o.dx + 25 * m, o.dy + 20 * m, o.dx + 34 * m, o.dy + 22 * m), const Color(0xFFC9742E), 1.2 * m, h: 0.5 * m);
  }

  static void _teppich(Canvas c, Stift s, Size g, Kochplan p) {
    final m = p.m, z = s.z;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF8E5F35));
    // Streifen, Rauten, Zickzack: so ein Teppich erzählt mehr als sein Besitzer.
    const farben = [Color(0xFF2F4A5E), Color(0xFFC08A3A), Color(0xFF8A4A2C), Color(0xFFD9C08C), Color(0xFF2F4A5E), Color(0xFF9A5A32)];
    var y = -3.0 * m;
    for (var r = 0; y < g.height + 6 * m; r++) {
      final h = (const [7.0, 2.0, 9.0, 1.6, 6.0, 2.2][r % 6]) * m, f = farben[r % 6];
      c.drawRect(Rect.fromLTWH(0, y, g.width, h + 0.1), Paint()..color = f);
      if (r % 6 == 0 || r % 6 == 4) {
        for (var x = -4.0 * m; x < g.width + 4 * m; x += 7 * m) {
          final o = Offset(x + (r % 12 == 0 ? 0 : 3.5 * m), y + h / 2), k = h * 0.4;
          c
            ..drawPath(vieleck([o + Offset(-k * 1.2, 0), o + Offset(0, -k), o + Offset(k * 1.2, 0), o + Offset(0, k)]), Paint()..color = const Color(0xFFD9C08C))
            ..drawPath(vieleck([o + Offset(-k * 0.6, 0), o + Offset(0, -k * 0.5), o + Offset(k * 0.6, 0), o + Offset(0, k * 0.5)]), Paint()..color = const Color(0xFF9A4F2B));
        }
      } else if (r % 6 == 2) {
        final q = Path()..moveTo(-4 * m, y + h * 0.7);
        for (var x = -4.0 * m, i = 0; x < g.width + 8 * m; x += 4 * m, i++) {
          q.lineTo(x, y + h * (i.isEven ? 0.75 : 0.25));
        }
        s.linie(q, const Color(0xFFD9B469), 0.9 * m, rund: false);
      }
      y += h;
    }
    // Fäden.
    final faden = Paint()..strokeWidth = 0.16 * m;
    for (var x = 0.0; x < g.width; x += 0.62 * m) {
      c.drawLine(Offset(x, 0), Offset(x, g.height), faden..color = Color.fromRGBO(20, 10, 4, z.zwischen(0.05, 0.17)));
    }
    // Die Feuerstelle: Sand, Steine, Glut.
    final o = p.topf + Offset(0, 9 * m);
    final sand = gedreht(s.klecks(Offset.zero, 27 * m, 19.5 * m, ecken: 22, unruhe: 0.05), 0, o);
    s.koerper(sand, const Color(0xFFB08B58), h: 0.6 * m, kante: 0.2 * m);
    s.koernung(sand, 260, const Color(0x55FFE6B8), const Color(0x553A2410), r: 0.24 * m);
    c.drawPath(ovalPfad(o, 44 * m, 31 * m), Paint()..color = const Color(0xFF2A1A12));
    for (var i = 0; i < 120; i++) {
      final w = z.zwischen(0, 6.3), r = math.sqrt(z.naechste());
      final q = o + Offset(math.cos(w) * 20 * r, math.sin(w) * 14 * r) * m;
      s.koerper(gedreht(eckPfad(Offset.zero, z.zwischen(1.6, 3.4) * m, z.zwischen(1.1, 2) * m, 0.4 * m), z.zwischen(0, 3), q), misch(const Color(0xFF3A231A), const Color(0xFFE0702A), math.pow(z.naechste(), 1.4).toDouble()), h: 0, kante: 0.1 * m);
    }
    s.hauch(o, 22 * m, const Color(0x33FF8A3A));
    for (var i = 0; i < 17; i++) {
      final w = i / 17 * 2 * math.pi, q = o + Offset(math.cos(w) * 23.5, math.sin(w) * 16.6) * m;
      s.koerper(gedreht(s.klecks(Offset.zero, z.zwischen(3.4, 4.6) * m, z.zwischen(2.4, 3.2) * m, unruhe: 0.1), w, q), misch(const Color(0xFFA39A8A), const Color(0xFF7D7466), z.naechste()), h: 0.7 * m, tief: 0.4, kante: 0.16 * m);
    }
  }

  static void _bretter(Canvas c, Stift s, Size g, Kochplan p, {required bool garten}) {
    final m = p.m, z = s.z;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF4F3A24));
    for (var y = -2.0 * m; y < g.height + 9 * m; y += 10.4 * m) {
      maleHolz(s, Path()..addRect(Rect.fromLTWH(-2 * m, y, g.width + 4 * m, 9.9 * m)), garten ? misch(const Color(0xFF9A9480), const Color(0xFF857C66), z.naechste()) : misch(const Color(0xFFA47B4C), const Color(0xFF8D6539), z.naechste()), h: 0.4 * m);
      for (final x in [p.topf.dx - 23 * m, p.topf.dx + 22 * m]) {
        s.kreis(Offset(x, y + 2.4 * m), 0.4 * m, const Color(0xAA2A1D12));
        s.kreis(Offset(x, y + 7.6 * m), 0.4 * m, const Color(0xAA2A1D12));
      }
    }
    if (garten) {
      _kraeuter(s, g, p);
      _gasring(s, p);
      return;
    }
    // Sand kommt überall hin.
    for (var i = 0; i < 420; i++) {
      s.kreis(Offset(z.zwischen(0, g.width), z.zwischen(0, g.height)), z.zwischen(0.08, 0.26) * m, z.naechste() < 0.7 ? const Color(0x88E8CB93) : const Color(0x663A2817));
    }
    // Die warme Platte: ein kleiner Petroleumkocher mit Eisenring.
    final o = p.topf + Offset(0, 15 * m);
    s
      ..koerper(ovalPfad(o + Offset(0, 3 * m), 46 * m, 29 * m), const Color(0xFF8E7236), h: 1.2 * m, glanz: 0.4, tief: 0.4, kante: 0.3 * m)
      ..koerper(ovalPfad(o + Offset(0, 0.6 * m), 44 * m, 27.4 * m), const Color(0xFF2E2D2F), h: 0.3 * m, glanz: 0.2, kante: 0.3 * m);
    for (final k in const [0.92, 0.76]) {
      s.linie(ovalPfad(o + Offset(0, 0.6 * m), 44 * k * m, 27.4 * k * m), const Color(0x3CFFFFFF), 0.24 * m);
    }
    c.drawPath(ovalPfad(o + Offset(0, 0.6 * m), 38 * m, 23 * m), Paint()..shader = ui.Gradient.radial(o, 19 * m, const [Color(0xCCD96A2A), Color(0x00D96A2A)]));
  }

  // ------------------------------------------------------------------ Gefäße

  static void gefaess(Canvas c, String art) {
    final s = Stift(c, 62);
    switch (art) {
      case 'eimer':
        _bauch(s, const Color(0xFF9BA0A2), oben: 18.6, unten: 14.6, tief: 17, metall: true);
        for (final y in const [5.0, 14.0]) {
          s.linie(_bogen(18.6 - y * 0.235, y), const Color(0x66FFFFFF), 0.5);
          s.linie(_bogen(18.6 - y * 0.235, y + 0.6), const Color(0x55000000), 0.4);
        }
        _rand(s, const Color(0xFFB9BEC0), 19, 13.2, 1.1, const Color(0xFF4F5254), metall: true);
        // Der Henkel ist nach hinten umgelegt.
        s.strang(Path()..moveTo(-18.6, -0.5)..cubicTo(-19, -19, 19, -19, 18.6, -0.5), const Color(0xFF6E7274), 0.9, h: 0.5);
        for (final x in const [-18.6, 18.6]) {
          s.metall(kreisPfad(Offset(x, -0.4), 1.4), const Color(0xFFA6ABAD), h: 0.3);
        }
      case 'schuessel':
        _bauch(s, const Color(0xFFB9764A), oben: 19, unten: 12.5, tief: 12);
        for (final (y, f) in const [(3.4, Color(0xFFE6CFA0)), (5.2, Color(0xFF6B3E24)), (6.4, Color(0xFFE6CFA0))]) {
          s.linie(_bogen(19 - y * 0.42, y), f.withValues(alpha: 0.8), 0.55);
        }
        _rand(s, const Color(0xFFC98556), 19.4, 13.4, 1.5, const Color(0xFF8A5433));
      default:
        for (final x in const [-1.0, 1.0]) {
          s.strang(Path()..moveTo(17.6 * x, 2)..cubicTo(25.5 * x, 0, 25.5 * x, 8.6, 17 * x, 6.6), const Color(0xFF2F5270), 2.2, h: 0.7);
        }
        _bauch(s, const Color(0xFF3E6A8E), oben: 19, unten: 17, tief: 13.5);
        // Email mit weißen Sprenkeln.
        final z = s.z;
        for (var i = 0; i < 130; i++) {
          final w = z.zwischen(0.05, math.pi - 0.05), t = z.zwischen(1.5, 12.4), r = 18.7 - t * 0.14;
          s.kreis(Offset(math.cos(w) * r, math.sin(w) * r * 0.695 + t), z.zwischen(0.1, 0.3), const Color(0xB0EAF1F5));
        }
        _rand(s, const Color(0xFF24435C), 19.4, 13.4, 1.2, const Color(0xFFD9D4C6));
    }
  }

  static Path _bogen(double r, double y) => Path()..addArc(Rect.fromCenter(center: Offset(0, y), width: 2 * r, height: 2 * r * 0.695), 0.06, math.pi - 0.12);

  /// Die Außenwand, von vorn beleuchtet.
  static void _bauch(Stift s, Color f, {required double oben, required double unten, required double tief, bool metall = false}) {
    final p = Path()
      ..moveTo(-oben, 0)
      ..cubicTo(-oben, tief * 0.5, -unten - 0.6, tief * 0.8, -unten, tief)
      ..arcTo(Rect.fromCenter(center: Offset(0, tief), width: 2 * unten, height: 2 * unten * 0.695), math.pi, -math.pi, false)
      ..cubicTo(unten + 0.6, tief * 0.8, oben, tief * 0.5, oben, 0)
      ..close();
    s.c
      ..drawPath(p.shift(const Offset(1.4, 2)), Paint()..color = const Color(0x99080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6))
      ..drawPath(
        p,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(-oben, 0),
            Offset(oben, 0),
            metall ? [ton(f, -0.3), ton(f, 0.35), ton(f, -0.1), ton(f, 0.12), ton(f, -0.35), ton(f, -0.55)] : [ton(f, -0.2), ton(f, 0.3), f, ton(f, -0.12), ton(f, -0.32), ton(f, -0.5)],
            const [0, 0.2, 0.42, 0.6, 0.84, 1],
          ),
      )
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(0, unten * 0.4), Offset(0, tief + unten * 0.7), const [Color(0x00000000), Color(0x66000000)]));
  }

  static void _rand(Stift s, Color f, double rx, double ry, double dick, Color innen, {bool metall = false}) {
    final aussen = ovalPfad(Offset.zero, 2 * rx, 2 * ry), loch = ovalPfad(Offset.zero, 2 * (rx - dick), 2 * (ry - dick));
    final ring = Path.from(aussen)..fillType = PathFillType.evenOdd;
    ring.addPath(loch, Offset.zero);
    s.c.drawPath(loch, Paint()..shader = ui.Gradient.linear(Offset(0, -ry), Offset(0, ry), [ton(innen, -0.45), ton(innen, -0.12), ton(innen, 0.08)], const [0, 0.55, 1]));
    metall ? s.metall(ring, f, h: 0) : s.koerper(ring, f, h: 0, glanz: 0.4, tief: 0.3);
  }

  /// So weit reicht, was man vom Inneren sieht.
  static final loch = ovalPfad(Offset.zero, 35.8, 24.2);

  /// Was unter dem Topf brennt: Gas, Glut oder die Platte.
  static void feuer(Canvas c, String ort, double t) {
    if (ort == 'zelt' || ort == 'grabung') {
      final a = 0.22 + 0.08 * math.sin(t * 3.1) + 0.05 * math.sin(t * 7.3);
      c.drawOval(Rect.fromCenter(center: const Offset(0, 14), width: 56, height: 38), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(const Offset(0, 14), 28, [Color.fromRGBO(255, 122, 40, a), const Color(0x00FF7A28)]));
      return;
    }
    for (var i = 0; i < 17; i++) {
      final w = math.pi * (i + 0.5) / 17, h = 2.6 + 0.7 * math.sin(t * 9 + i * 2.3), o = Offset(math.cos(w) * 17.6, math.sin(w) * 12.4 + 13.2);
      final p = Path()..moveTo(o.dx - 1, o.dy)..quadraticBezierTo(o.dx - 0.9, o.dy - h * 0.4, o.dx + math.cos(w) * 1.6, o.dy + h * 0.55)..quadraticBezierTo(o.dx + 1, o.dy - h * 0.2, o.dx + 1, o.dy)..close();
      c.drawPath(p, Paint()..blendMode = BlendMode.plus..color = const Color(0xB03C8CFF));
      c.drawCircle(o + Offset(math.cos(w) * 0.3, 0.3), 0.55, Paint()..color = const Color(0xAAD6EEFF));
    }
  }

  // ------------------------------------------------------------------ Inhalt

  static Offset _mitte(double stand) => Offset(0, 6.4 - 5 * stand);
  static double _weit(double stand) => 0.84 + 0.1 * stand;

  /// Der Punkt auf der Oberfläche, eins ist ihr Rand.
  static Offset oberflaeche(double stand, double winkel, double r) => _mitte(stand) + Offset(math.cos(winkel) * 17.9 * r, math.sin(winkel) * 12.1 * r) * _weit(stand);

  static void inhalt(Canvas c, Topfinhalt i, double glatt, double t, {required bool heiss}) {
    if (i.stand < 0.02) return;
    final o = _mitte(i.stand), k = _weit(i.stand), r = Rect.fromCenter(center: o, width: 35.8 * k, height: 24.2 * k), f = i.farbe(glatt);
    c
      ..save()
      ..clipPath(loch)
      ..drawOval(r, Paint()..shader = ui.Gradient.radial(o + const Offset(-5, -5), 21, [ton(f, 0.2), f, ton(f, -0.2)], const [0, 0.55, 1]));
    // Was noch nicht untergerührt ist, zieht Schlieren.
    final fremd = i.fremd * (1 - glatt);
    if (fremd > 0.02) {
      c
        ..save()
        ..clipPath(Path()..addOval(r));
      for (var a = 0; a < 3; a++) {
        final p = Path();
        for (var j = 0; j <= 26; j++) {
          final x = j / 26, w = i.gedreht * (1.2 - 0.5 * x) + a * 2.094 + x * (1.2 + 5 * glatt), q = oberflaeche(i.stand, w, 0.06 + x * 0.94);
          j == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
        }
        c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 5.2 - 2.4 * glatt..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..color = i.neu.withValues(alpha: 0.75 * fremd));
      }
      c.restore();
    }
    // Glanz, der sich mitdreht.
    for (var a = 0; a < 4; a++) {
      final w = i.gedreht * 0.9 + a * 1.7, x = 0.32 + 0.18 * a;
      c.drawArc(Rect.fromCenter(center: o, width: 35.8 * k * x, height: 24.2 * k * x), w, 0.7 + 0.2 * a, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.42..strokeCap = StrokeCap.round..color = const Color(0x38FFFFFF));
    }
    for (final s in i.stuecke) {
      _stueck(c, s, oberflaeche(i.stand, s.winkel, s.r), glatt, f, letzte: i.neu);
    }
    if (heiss && i.stand > 0.3) {
      for (var b = 0; b < 9; b++) {
        final u = (t * (0.5 + 0.06 * b) + b * 0.37) % 1, n = (t * (0.5 + 0.06 * b) + b * 0.37).floor() * 7 + b * 13;
        final q = oberflaeche(i.stand, (n * 2.399) % 6.283, 0.25 + 0.65 * ((n * 0.618) % 1)), g = 1.15 * math.sin(u * math.pi * 0.85);
        c
          ..drawCircle(q, g, Paint()..color = ton(f, 0.22).withValues(alpha: 0.75))
          ..drawCircle(q + Offset(-g * 0.3, -g * 0.35), g * 0.3, Paint()..color = const Color(0x99FFFFFF));
      }
    }
    c
      ..drawOval(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = ton(f, -0.4).withValues(alpha: 0.55))
      ..drawPath(loch, Paint()..shader = ui.Gradient.linear(const Offset(0, -12), const Offset(0, 1), const [Color(0x77000000), Color(0x00000000)]))
      ..restore();
  }

  static void _stueck(Canvas c, Kochstueck s, Offset o, double glatt, Color f, {required Color letzte}) {
    void da(Path p, Color x) {
      c
        ..drawPath(p.shift(const Offset(0.16, 0.24)), Paint()..color = const Color(0x44201008))
        ..drawPath(p, Paint()..color = ton(x, s.hell));
    }

    final g = s.gross, w = s.dreh + s.winkel;
    switch (s.art) {
      case 'zwiebel':
        final p = Path()..moveTo(-1.3 * g, 0.2)..quadraticBezierTo(0, -1.5 * g, 1.3 * g, 0.2)..quadraticBezierTo(0, -0.5 * g, -1.3 * g, 0.2)..close();
        da(gedreht(p, w, o), misch(const Color(0xFFF6EFDC), f, 0.45));
      case 'linse':
        da(gedreht(ovalPfad(Offset.zero, 1.5 * g, 1.0 * g), w, o), misch(const Color(0xFF8A5A2C), f, 0.25));
        c.drawCircle(o + const Offset(-0.2, -0.2), 0.2, Paint()..color = const Color(0x77FFF1D0));
      case 'blatt':
        for (var k = 0; k < 3; k++) {
          da(gedreht(ovalPfad(Offset(0, -0.75 * g), 0.95 * g, 1.3 * g), w + (k - 1) * 0.95, o), const Color(0xFF4F8F3A));
        }
      case 'klumpen':
        final r = 1.25 * g * math.pow(1 - glatt, 0.6);
        // Nur solange das Pulver das Letzte war.
        if (r > 0.12 && letzte == Kochstoff.alle['pulver']!.farbe) da(gedreht(ovalPfad(Offset.zero, 2 * r, 1.5 * r), w, o), const Color(0xFFD96A4C));
      case 'brocken':
        final r = 1.3 * g * math.pow(1 - glatt, 0.6).toDouble();
        if (r > 0.12 && letzte == Kochstoff.alle['kakao']!.farbe) da(gedreht(ovalPfad(Offset.zero, 2 * r, 1.5 * r), w, o), const Color(0xFF7D4B2B));
      case 'kristall':
        if (glatt < 0.95) da(gedreht(eckPfad(Offset.zero, 0.6 * g, 0.6 * g, 0.1), w, o), Color.fromRGBO(250, 244, 232, 1 - glatt));
      case 'schote':
        da(gedreht(Path()..moveTo(-4.6 * g, 0.5)..quadraticBezierTo(0, -1.3, 4.6 * g, 0.3)..quadraticBezierTo(0, -0.2, -4.6 * g, 0.5)..close(), w, o), const Color(0xFF2E1B12));
      case 'harz':
        final r = 8.4 * math.pow(1 - (letzte == Kochstoff.alle['harz']!.farbe ? glatt : 1), 0.7);
        if (r < 0.3) return;
        final p = gedreht(vieleck([Offset(-r, 0.1 * r), Offset(-0.6 * r, -0.6 * r), Offset(0.2 * r, -0.72 * r), Offset(0.95 * r, -0.25 * r), Offset(0.8 * r, 0.42 * r), Offset(0, 0.68 * r), Offset(-0.7 * r, 0.5 * r)]), 0.4 * math.sin(w), o);
        c
          ..drawPath(p.shift(const Offset(0.4, 0.7)), Paint()..color = const Color(0x55201008))
          ..drawPath(p, Paint()..shader = ui.Gradient.linear(o - Offset(r, r), o + Offset(r, r), const [Color(0xFFF3BE5C), Color(0xFFC9822B), Color(0xFF8A4E16)], const [0, 0.5, 1]))
          ..drawPath(gedreht(vieleck([Offset(-0.5 * r, -0.4 * r), Offset(0.15 * r, -0.55 * r), Offset(-0.1 * r, 0.05 * r)]), 0.4 * math.sin(w), o), Paint()..color = const Color(0x66FFF0C8));
      case 'auge':
        final r = 0.9 * g * (1 - glatt);
        if (r > 0.08) {
          c
            ..drawOval(Rect.fromCenter(center: o, width: 2.6 * r, height: 1.9 * r), Paint()..color = const Color(0xAAF0C24A))
            ..drawOval(Rect.fromCenter(center: o, width: 2.6 * r, height: 1.9 * r), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.14..color = const Color(0xCCFFE9A8));
        }
    }
  }

  /// Ein Teigklumpen: erst lauter Fetzen, am Ende glatt wie ein Kieselstein.
  static void teig(Canvas c, Topfinhalt i, double glatt, {double gross = 1, Offset ort = const Offset(0, 3)}) {
    c
      ..save()
      ..translate(ort.dx, ort.dy)
      ..scale(gross)
      ..rotate(i.beulwinkel)
      ..scale(1 + i.beult, 1 - 0.8 * i.beult)
      ..rotate(-i.beulwinkel);
    final z = MaterialZufall(5), p = Path();
    for (var k = 0; k <= 40; k++) {
      final w = k / 40 * 2 * math.pi, r = 1 + (1 - glatt) * (0.09 * math.sin(w * 5 + 1) + 0.07 * math.sin(w * 9 + 2) + 0.05 * math.sin(w * 13));
      final q = Offset(math.cos(w) * 12.6 * r, math.sin(w) * 8.6 * r);
      k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    c
      ..drawPath(p.shift(const Offset(0.7, 1.5)), Paint()..color = const Color(0x55301808)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9))
      ..drawPath(p, Paint()..shader = ui.Gradient.radial(const Offset(-4, -4), 17, const [Color(0xFFF8EFD9), Color(0xFFE6D2A8), Color(0xFFB9966A)], const [0, 0.55, 1]))
      ..save()
      ..clipPath(p);
    for (var k = 0; k < 24; k++) {
      final o = Offset(z.zwischen(-11, 11), z.zwischen(-7.4, 7.4)), a = z.zwischen(0.8, 2.6);
      if (glatt < 1) c.drawOval(Rect.fromCenter(center: o, width: a * 2.4, height: a * 1.4), Paint()..color = (k.isEven ? const Color(0xFFFFFAEE) : const Color(0xFFC9AC74)).withValues(alpha: 0.6 * (1 - glatt)));
    }
    for (var k = 0; k < 22; k++) {
      final o = Offset(z.zwischen(-10.5, 10.5), z.zwischen(-7, 7)), w = z.zwischen(0, 6.3);
      c.drawPath(gedreht(Path()..moveTo(-0.9, 0)..quadraticBezierTo(0, -1, 0.9, 0), w, o), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = const Color(0x88B98A45));
    }
    c
      ..restore()
      ..drawOval(const Rect.fromLTWH(-8, -6.6, 7, 3.2), Paint()..color = Color.fromRGBO(255, 255, 255, 0.12 + 0.3 * glatt)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8))
      ..restore();
  }

  /// Mehl, das noch trocken obenauf liegt, und Wasser, das noch nicht weiß, wohin.
  static void haufen(Canvas c, double mehl, double wasser) {
    if (wasser > 0) c.drawOval(Rect.fromCenter(center: const Offset(0, 5), width: 30 * wasser, height: 19 * wasser), Paint()..color = const Color(0x889FC0C9));
    if (mehl <= 0) return;
    final p = Path()..moveTo(-12, 7)..cubicTo(-9, 1, -5, -3.4, 0, -3.6)..cubicTo(5, -3.4, 10, 1, 12.4, 7)..cubicTo(9, 11.4, -9, 11.4, -12, 7)..close();
    c
      ..save()
      ..clipPath(loch)
      ..translate(0, 9 * (1 - mehl))
      ..scale(0.4 + 0.6 * mehl, mehl)
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(-8, -4), const Offset(9, 10), const [Color(0xFFFFFBF0), Color(0xFFEFE2C8), Color(0xFFC9B68E)], const [0, 0.5, 1]))
      ..restore();
  }

  /// Der Kochlöffel steckt bei [spitze] im Topf, der Stiel zeigt nach rechts oben.
  static void loeffel(Canvas c, Offset spitze, {required Color? nass}) {
    final weit = (spitze.dx / 18).clamp(-1.0, 1.0), ende = spitze + Offset(8 + 4 * weit, -22.5), q = (ende - spitze) / (ende - spitze).distance, n = Offset(-q.dy, q.dx);
    final p = Path()
      ..moveTo((spitze - n * 0.8).dx, (spitze - n * 0.8).dy)
      ..lineTo((ende - n * 0.95).dx, (ende - n * 0.95).dy)
      ..arcToPoint(ende + n * 0.95, radius: const Radius.circular(1))
      ..lineTo((spitze + n * 0.8).dx, (spitze + n * 0.8).dy)
      ..close();
    c
      ..drawOval(Rect.fromCenter(center: spitze + const Offset(0.3, 0.6), width: 5.4, height: 3), Paint()..color = const Color(0x44180C04))
      ..drawPath(p.shift(const Offset(1.2, 1.6)), Paint()..color = const Color(0x33000000))
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(spitze - n, spitze + n, const [Color(0xFFE2B778), Color(0xFFC08D4C), Color(0xFF8A5E2C)], const [0, 0.5, 1]));
    if (nass == null) return;
    c
      ..drawLine(spitze, Offset.lerp(spitze, ende, 0.2)!, Paint()..strokeWidth = 1.7..color = nass.withValues(alpha: 0.6))
      ..drawOval(Rect.fromCenter(center: spitze, width: 3.6, height: 1.7), Paint()..color = ton(nass, 0.15));
  }

  // ------------------------------------------------------------------ Brett

  static void brett(Canvas c) {
    final s = Stift(c, 63);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-23, -12.6, 23, 12.6), const Radius.circular(2.4))), const Color(0xFFC79A5E), h: 1.3);
    s
      ..kreis(const Offset(-20, -9.6), 1.3, const Color(0xFF4A3018))
      ..linie(kreisPfad(const Offset(-20, -9.6), 1.3), const Color(0x88FFE6B8), 0.2);
    for (var i = 0; i < 16; i++) {
      final o = Offset(s.z.zwischen(-16, 16), s.z.zwischen(-9, 9));
      s.strich(o, o + Offset(s.z.zwischen(-1, 1), s.z.zwischen(2, 5)), const Color(0x445A3A18), 0.16);
    }
  }

  /// Eine geschälte Zwiebel, von oben, der Wurzelansatz zeigt nach links.
  static void zwiebel(Canvas c) {
    final s = Stift(c, 64), p = Path()..moveTo(-6.6, 0)..cubicTo(-5.4, -4.6, -1.6, -5.8, 1.4, -5.2)..cubicTo(4.8, -4.6, 6.2, -2, 6.6, 0)..cubicTo(6.2, 2, 4.8, 4.6, 1.4, 5.2)..cubicTo(-1.6, 5.8, -5.4, 4.6, -6.6, 0)..close();
    s.koerper(p, const Color(0xFFEFE6D2), h: 0.6, glanz: 0.5, tief: 0.22, kante: 0.16);
    for (final y in const [-3.8, -2.4, -0.9, 0.9, 2.4, 3.8]) {
      s.linie(Path()..moveTo(-6, y * 0.12)..quadraticBezierTo(0.8, y * 1.9, 6.1, y * 0.3), const Color(0x66A8B07A), 0.2);
    }
    for (final y in const [-0.6, 0.0, 0.6]) {
      s.strich(Offset(-6.4, y * 0.4), Offset(-7.6, y * 1.6), const Color(0xFFB49A68), 0.18);
    }
  }

  /// Kleine Würfel, [menge] von eins.
  static void wuerfel(Canvas c, double menge, Offset ort) {
    final z = MaterialZufall(9), n = (60 * menge).round();
    for (var i = 0; i < n; i++) {
      final w = z.zwischen(0, 6.3), r = math.sqrt(z.naechste()), o = ort + Offset(math.cos(w) * 5.4 * r, math.sin(w) * 4.2 * r - 1.6 * (1 - r)), p = gedreht(eckPfad(Offset.zero, 1.3, 1.0, 0.2), z.zwischen(0, 3), o);
      c
        ..drawPath(p.shift(const Offset(0.15, 0.25)), Paint()..color = const Color(0x55301808))
        ..drawPath(p, Paint()..color = misch(const Color(0xFFFFFBEF), const Color(0xFFDDD6B4), z.naechste()));
    }
  }

  /// Das Küchenmesser, die Schneide liegt bei [o].
  static void messer(Canvas c, Offset o) {
    final s = Stift(c, 65);
    s.metall(Path()..moveTo(o.dx, o.dy - 11)..quadraticBezierTo(o.dx + 3.4, o.dy - 7, o.dx + 3.5, o.dy + 5)..lineTo(o.dx, o.dy + 5)..close(), const Color(0xFFC4C9CC), h: 0.8);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx + 0.5, o.dy + 5, o.dx + 3.3, o.dy + 16), const Radius.circular(1.1))), const Color(0xFF4A3020), h: 0.8, glanz: 0.3);
    for (final y in const [7.6, 12.6]) {
      s.kreis(o + Offset(1.9, y), 0.36, const Color(0xFFD9C48A));
    }
  }

  // ------------------------------------------------------------------ Platte, Fladen, Deckel

  static void platte(Canvas c) {
    final s = Stift(c, 66), g = Path.from(ovalPfad(const Offset(0, 1.8), 46, 31.6));
    s
      ..schatten(g, h: 1.6, staerke: 0.7)
      ..koerper(g, const Color(0xFF222022), h: 0, kante: 0.2)
      ..koerper(ovalPfad(Offset.zero, 46, 31.6), const Color(0xFF3B3838), h: 0, glanz: 0.22, tief: 0.35, kante: 0.34)
      ..linie(ovalPfad(Offset.zero, 42.6, 29), const Color(0x33FFFFFF), 0.3);
    for (var i = 0; i < 60; i++) {
      final w = s.z.zwischen(0, 6.3), r = math.sqrt(s.z.naechste()) * 0.9;
      s.kreis(Offset(math.cos(w) * 21 * r, math.sin(w) * 14.4 * r), s.z.zwischen(0.1, 0.34), const Color(0x33B98A5A));
    }
    s.c.drawOval(Rect.fromCenter(center: Offset.zero, width: 44, height: 30), Paint()..shader = ui.Gradient.radial(const Offset(0, 2), 20, const [Color(0x55D9662A), Color(0x00D9662A)]));
  }

  /// Ein Fladen, [braun] ist null bis eins, [platt] wie weit er schon auseinandergedrückt ist.
  static void fladen(Canvas c, Offset o, double platt, double braun, int samen) {
    final z = MaterialZufall(samen + 20), b = (5.4 + 0) * (0.62 + 0.38 * platt), h = 3.75 * (0.8 + 0.2 * platt), f = misch(const Color(0xFFF1E3C2), const Color(0xFFD59A4A), braun);
    final p = Path();
    for (var k = 0; k <= 24; k++) {
      final w = k / 24 * 2 * math.pi, r = 1 + 0.04 * math.sin(w * 3 + samen) + 0.03 * math.sin(w * 5 + samen * 2), q = o + Offset(math.cos(w) * b * r, math.sin(w) * h * r);
      k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    c
      ..drawPath(p.shift(const Offset(0.4, 0.9)), Paint()..color = const Color(0x88100804))
      ..drawPath(p, Paint()..shader = ui.Gradient.radial(o + const Offset(-1.6, -1.4), b * 1.3, [ton(f, 0.25), f, ton(f, -0.22)], const [0, 0.6, 1]));
    for (var k = 0; k < 7; k++) {
      final w = z.zwischen(0, 6.3), r = z.zwischen(0.1, 0.75), q = o + Offset(math.cos(w) * b * r, math.sin(w) * h * r);
      c.drawOval(Rect.fromCenter(center: q, width: z.zwischen(0.7, 1.7), height: z.zwischen(0.5, 1.1)), Paint()..color = Color.fromRGBO(110, 58, 20, 0.12 + 0.5 * braun));
    }
  }

  /// Ein schwerer Deckel mit Knauf, von schräg oben.
  static void deckel(Canvas c) {
    final s = Stift(c, 67);
    final p = Path()..moveTo(-22.6, 0)..cubicTo(-21.5, -13, -10, -20.5, 0, -20.5)..cubicTo(10, -20.5, 21.5, -13, 22.6, 0)..arcTo(Rect.fromCenter(center: Offset.zero, width: 45.2, height: 31), 0, math.pi, false)..close();
    s.schatten(p, h: 2, staerke: 0.6);
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.radial(const Offset(-8, -11), 34, const [Color(0xFF8D8F92), Color(0xFF55575A), Color(0xFF2B2B2E)], const [0, 0.45, 1]))
      ..drawPath(Path()..addArc(Rect.fromCenter(center: const Offset(0, -0.4), width: 43, height: 28.6), 0.15, math.pi - 0.3), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..color = const Color(0x66FFFFFF))
      ..drawPath(Path()..addArc(Rect.fromCenter(center: const Offset(0, -3), width: 33, height: 20), 0.4, math.pi - 0.8), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0x44FFFFFF));
    s
      ..koerper(ovalPfad(const Offset(0, -13.4), 8.4, 4.6), const Color(0xFF3A3A3D), h: 0.5)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-3.4, -20, 3.4, -13.4), const Radius.circular(2.6))), const Color(0xFF6B4526), h: 0.5, glanz: 0.4);
  }

  /// Ein nasses Tuch über dem Eimer.
  static void bedeckt(Canvas c) {
    final p = Path()..moveTo(-20.4, -1)..cubicTo(-19, -17.5, 19, -17.5, 20.4, -1);
    const n = 9;
    for (var i = 0; i <= n; i++) {
      final w = math.pi * i / n, x = math.cos(w) * 20.4, y = math.sin(w) * 13.6 + (i.isEven ? 6.4 : 9.6);
      if (i > 0) {
        final v = math.pi * (i - 0.5) / n;
        p.quadraticBezierTo(math.cos(v) * 21.4, math.sin(v) * 14 + (i.isEven ? 9.6 : 7.4), x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    p.close();
    c
      ..drawPath(p.shift(const Offset(1.2, 1.8)), Paint()..color = const Color(0x77080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2))
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(-18, -12), const Offset(18, 18), const [Color(0xFFC9D2D0), Color(0xFF9AA8A8), Color(0xFF6C7A7C)], const [0, 0.5, 1]))
      ..save()
      ..clipPath(p);
    for (final (f, y) in const [(Color(0x887A4A3A), -7.0), (Color(0x887A4A3A), 5.0)]) {
      c.drawPath(Path()..moveTo(-24, y)..quadraticBezierTo(0, y + 5, 24, y), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = f);
    }
    for (var i = 1; i < n; i++) {
      final w = math.pi * i / n;
      c.drawLine(Offset(math.cos(w) * 18, math.sin(w) * 12), Offset(math.cos(w) * 20.4, math.sin(w) * 13.6 + 8.5), Paint()..strokeWidth = 0.7..color = i.isEven ? const Color(0x55000000) : const Color(0x55FFFFFF));
    }
    c
      ..drawOval(Rect.fromCenter(center: const Offset(0, -1), width: 37, height: 25), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0x33000000))
      ..restore();
  }

  // ------------------------------------------------------------------ Zutaten

  /// Wo es herausläuft, wenn man es kippt.
  static const muendung = {'kurkuma': Offset(0, -5.6), 'linsen': Offset(-7, -1.5), 'wasser': Offset(-6.6, -5.6), 'oel': Offset(0, -8.4), 'pulver': Offset(0, -7), 'mehl': Offset(0, -6.6), 'zitrone': Offset(0, 1), 'koriander': Offset(0, 0)};

  /// Wie weit man es dafür kippt.
  static const kippt = {'kurkuma': -2.3, 'linsen': -1.0, 'wasser': -1.05, 'oel': -2.1, 'pulver': -2.2, 'mehl': -2.1, 'zitrone': 0.0, 'koriander': 0.0};

  /// Was dabei fällt.
  static const faellt = {
    'kurkuma': Color(0xFFE9AE2A),
    'linsen': Color(0xFF8E5E30),
    'wasser': Color(0xCCBFE0E6),
    'oel': Color(0xDDE0B23C),
    'pulver': Color(0xFFD2553A),
    'mehl': Color(0xFFF6EDDB),
    'zitrone': Color(0xDDF4E27A),
    'koriander': Color(0xFF4F8F3A),
    'milch': Color(0xEEF8F2E6),
    'kakao': Color(0xFF6E4024),
    'zucker': Color(0xFFFBF8F0),
    'butter': Color(0xFFF2DE9C),
    'salz': Color(0xFFFFFFFF),
    'mus': Color(0xFFB4321E),
    'honig': Color(0xFFE0A030),
  };

  static void ding(Canvas c, String id, {bool leer = false}) {
    final s = Stift(c, id.length * 7 + 3);
    switch (id) {
      case 'zwiebeln':
        for (final (x, y, w) in const [(-4.4, -2.6, -0.3), (4.6, -2.0, 0.35), (0.0, 2.8, 0.05)]) {
          final p = Path()..moveTo(0, -4.8)..cubicTo(0.6, -3.6, 4.6, -3, 4.6, 0.6)..cubicTo(4.6, 3.6, 1.8, 4.6, 0, 4.6)..cubicTo(-1.8, 4.6, -4.6, 3.6, -4.6, 0.6)..cubicTo(-4.6, -3, -0.6, -3.6, 0, -4.8)..close();
          s.koerper(gedreht(p, w, Offset(x, y)), const Color(0xFFC98B3E), h: 0.9, glanz: 0.45, tief: 0.34, kante: 0.16);
          for (final k in const [-3.0, -1.4, 0.0, 1.4, 3.0]) {
            s.linie(gedreht(Path()..moveTo(k * 0.1, -4)..quadraticBezierTo(k * 1.35, 0.6, k * 0.2, 4.4), w, Offset(x, y)), const Color(0x778A5420), 0.2);
          }
        }
      case 'kurkuma':
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-5, -5, 5, 7), const Radius.circular(1.6))), const Color(0xFFD8942A), h: 0.9, glanz: 0.35, tief: 0.35);
        s.glas(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-5.4, -5.4, 5.4, 7.4), const Radius.circular(1.9))), const Color(0xFFDCE8E8), h: 0, dichte: 0.22);
        s
          ..papier(eckPfad(const Offset(0, 2), 8.4, 5, 0.3), const Color(0xFFF0E6CC), h: 0.1, fasern: 6)
          ..linie(eckPfad(const Offset(0, 2), 7.4, 4, 0.2), const Color(0xAA8A5A2A), 0.2)
          ..koerper(gedreht(ovalPfad(Offset.zero, 2.6, 1.3), 0.5, const Offset(0, 2)), const Color(0xFFCF8A22), h: 0, kante: 0.1)
          ..koerper(ovalPfad(const Offset(0, -5.4), 10.6, 4), const Color(0xFFC9CFCF), h: 0, kante: 0.2)
          ..koerper(ovalPfad(const Offset(0, -5.3), 9, 3.1), const Color(0xFFE9AE2A), h: 0, glanz: 0.3, tief: 0.3);
        s.koernung(ovalPfad(const Offset(0, -5.3), 8, 2.6), 40, const Color(0x88FFE08A), const Color(0x77A8690E), r: 0.16);
      case 'linsen':
        _schale(s, const Color(0xFF8C6A48), 7.8, 7.4);
        s.koerper(ovalPfad(const Offset(0, -1.6), 13.4, 7), leer ? const Color(0xFF6B4C30) : const Color(0xFF7A4E26), h: 0, glanz: leer ? -0.3 : 0.2, tief: leer ? -0.1 : 0.22);
        for (var i = 0; i < (leer ? 3 : 120); i++) {
          final w = s.z.zwischen(0, 6.3), r = math.sqrt(s.z.naechste()), o = Offset(math.cos(w) * 6 * r, math.sin(w) * 3 * r - 1.8 - 1.2 * (1 - r));
          s.koerper(gedreht(ovalPfad(Offset.zero, 1.35, 0.85), s.z.zwischen(-0.4, 0.4), o), misch(const Color(0xFF9C6A38), const Color(0xFF74481F), s.z.naechste()), h: 0, glanz: 0.4, kante: 0.05);
        }
      case 'wasser':
        s.strang(Path()..moveTo(5, -3.4)..cubicTo(10, -4.4, 10, 4.6, 5.2, 4), const Color(0xFFE6E6DE), 1.3, h: 0.5);
        final k = Path()..moveTo(-5.2, -5.6)..cubicTo(-5.6, -1, -6.4, 1, -6, 5.6)..quadraticBezierTo(0, 9.6, 6, 5.6)..cubicTo(6.4, 1, 5.4, -1, 5.2, -5.6)..close();
        s
          ..koerper(k, const Color(0xFFE9E9E1), h: 1, glanz: 0.3, tief: 0.3)
          ..koerper(vieleck(const [Offset(-4.4, -7), Offset(-8.6, -6.6), Offset(-4.6, -3.6)]), const Color(0xFFDFDFD6), h: 0.1)
          ..koerper(ovalPfad(const Offset(0, -5.8), 11, 4.2), const Color(0xFF2E5A85), h: 0, glanz: 0.3)
          ..koerper(ovalPfad(const Offset(0, -5.7), 9.6, 3.3), const Color(0xFF8FBCC8), h: 0, glanz: 0.5, tief: 0.3)
          ..linie(Path()..moveTo(-6, 3)..quadraticBezierTo(0, 6.4, 6, 3), const Color(0xCC2E5A85), 0.7)
          ..strich(const Offset(-3, -6.2), const Offset(0, -6.5), const Color(0xCCFFFFFF), 0.4);
      case 'zitrone':
        final ganz = Path()..moveTo(-6.4, 0)..cubicTo(-5, -4.4, 4.4, -4.6, 6, -0.8)..lineTo(7.2, 0)..lineTo(6, 0.8)..cubicTo(4.4, 4.6, -5, 4.4, -6.4, 0)..close();
        s.koerper(gedreht(ganz, -0.35, const Offset(-2.6, -3)), const Color(0xFFF0C930), h: 0.9, glanz: 0.45, tief: 0.28);
        s.koernung(gedreht(ganz, -0.35, const Offset(-2.6, -3)), 60, const Color(0x55FFFFFF), const Color(0x55A87A00), r: 0.16);
        zitronenhaelfte(c, const Offset(2.8, 2.8));
      case 'koriander':
        for (var i = 0; i < 9; i++) {
          final x = (i - 4) * 0.45;
          s.linie(Path()..moveTo(x * 0.6 + 0.4, 8)..quadraticBezierTo(x * 1.2, 2, x * 3, -4 + (i % 3)), const Color(0xFF7DA650), 0.42);
        }
        for (var i = 0; i < 46; i++) {
          final w = s.z.zwischen(math.pi * 0.95, math.pi * 2.05), r = math.sqrt(s.z.naechste()), o = Offset(math.cos(w) * 7.6 * r, math.sin(w) * 7 * r + 0.4), f = misch(const Color(0xFF3F7A2E), const Color(0xFF7DB548), s.z.naechste()), d = s.z.zwischen(0, 6);
          for (var k = 0; k < 3; k++) {
            s.koerper(gedreht(ovalPfad(const Offset(0, -0.9), 1.2, 1.7), d + (k - 1) * 0.9, o), f, h: 0, glanz: 0.2, kante: 0.06);
          }
        }
        s.strang(Path()..moveTo(-1.7, 5)..quadraticBezierTo(0, 5.8, 1.8, 5), const Color(0xFFD9C08C), 0.7, h: 0.1);
      case 'harz':
        final p = vieleck(const [Offset(-7, 2), Offset(-5.4, -4), Offset(0.6, -6.4), Offset(6.4, -3), Offset(7, 2.6), Offset(2, 6.2), Offset(-4.4, 5.6)]);
        s.schatten(p, h: 1);
        c
          ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(-7, -6), const Offset(7, 6), const [Color(0xFFF5C76A), Color(0xFFC77F27), Color(0xFF7E4412)], const [0, 0.5, 1]))
          ..drawPath(vieleck(const [Offset(-5.4, -4), Offset(0.6, -6.4), Offset(1.4, -1.6), Offset(-3.4, -0.4)]), Paint()..color = const Color(0x77FFF0C0))
          ..drawPath(vieleck(const [Offset(1.4, -1.6), Offset(7, 2.6), Offset(2, 6.2)]), Paint()..color = const Color(0x445A2A08))
          ..drawPath(vieleck(const [Offset(1.4, -1.6), Offset(6.4, -3), Offset(7, 2.6)]), Paint()..color = const Color(0x44FFE2A0));
      case 'pulver':
        final p = Path()..moveTo(-5.4, -5.4)..lineTo(-6.2, 7)..quadraticBezierTo(0, 8.6, 6.2, 7)..lineTo(5.4, -5.4)..close();
        s
          ..papier(p, const Color(0xFFB98F5A), h: 1, fasern: 40)
          ..koerper(ovalPfad(const Offset(0, -5.6), 11, 4), const Color(0xFFA57C48), h: 0)
          ..koerper(ovalPfad(const Offset(0, -5.3), 9.4, 3), const Color(0xFFCB4E30), h: 0, glanz: 0.3, tief: 0.3);
        s.koernung(ovalPfad(const Offset(0, -5.3), 8.6, 2.6), 50, const Color(0x99F0906A), const Color(0x887A2412), r: 0.16);
        s.linie(Path()..moveTo(-3.6, -2)..lineTo(-4.2, 6)..moveTo(3, -2.6)..lineTo(3.8, 5.6), const Color(0x55583A18), 0.24);
        s.koerper(ovalPfad(const Offset(0, 2.4), 5, 3.6), const Color(0xFFCB4E30), h: 0, kante: 0.1);
      case 'oel':
        final p = Path()..moveTo(-1.6, -8)..lineTo(-1.6, -4)..cubicTo(-4.8, -2.6, -4.8, 0, -4.8, 6)..quadraticBezierTo(0, 8.8, 4.8, 6)..cubicTo(4.8, 0, 4.8, -2.6, 1.6, -4)..lineTo(1.6, -8)..close();
        s
          ..koerper(Path()..moveTo(-4.3, 0)..lineTo(-4.3, 6)..quadraticBezierTo(0, 8, 4.3, 6)..lineTo(4.3, 0)..quadraticBezierTo(0, 1.6, -4.3, 0)..close(), const Color(0xFFD9A62E), h: 0.8, glanz: 0.4)
          ..glas(p, const Color(0xFFB9D0B4), h: 0.2, dichte: 0.34)
          ..koerper(ovalPfad(const Offset(0, -8), 4, 1.6), const Color(0xFFA9C0A4), h: 0)
          ..papier(eckPfad(const Offset(0, 3), 6.4, 3.4, 0.2), const Color(0xFFEFE3C6), h: 0.1, fasern: 5)
          ..linie(Path()..moveTo(-2.2, 3.4)..quadraticBezierTo(0, 1, 2.2, 3.2), const Color(0xFF6B7A3A), 0.4);
      case 'mehl':
        final p = Path()..moveTo(-5.6, -4.8)..cubicTo(-8.4, 0, -8, 6, -6, 7.6)..quadraticBezierTo(0, 9.4, 6, 7.6)..cubicTo(8, 6, 8.4, 0, 5.6, -4.8)..close();
        s
          ..papier(p, const Color(0xFFDCCBA4), h: 1, fasern: 70)
          ..koerper(ovalPfad(const Offset(0, -5), 13.4, 5.2), const Color(0xFFCDB98E), h: 0.2, glanz: 0.3)
          ..koerper(ovalPfad(const Offset(0, -5.2), 10.4, 3.6), const Color(0xFFF8F1E2), h: 0, glanz: 0.5, tief: 0.12);
        s.linie(Path()..moveTo(0, -0.4)..lineTo(0, 5)..moveTo(-2, 1.6)..quadraticBezierTo(0, 0.6, 0, 2.6)..quadraticBezierTo(0, 0.6, 2, 1.6)..moveTo(-2, 3.6)..quadraticBezierTo(0, 2.6, 0, 4.6)..quadraticBezierTo(0, 2.6, 2, 3.6), const Color(0xAA8A6A34), 0.36);
      case 'milch':
        // Eine Kanne aus Blech mit Deckel, wie sie morgens vor der Tür steht.
        final k = Path()..moveTo(-2.6, -5.4)..cubicTo(-2.8, -3, -6, -2.6, -6, 0.8)..lineTo(-5.8, 6.4)..quadraticBezierTo(0, 9.2, 5.8, 6.4)..lineTo(6, 0.8)..cubicTo(6, -2.6, 2.8, -3, 2.6, -5.4)..close();
        s
          ..linie(Path()..moveTo(-4.6, -2)..cubicTo(-8, -11, 8, -11, 4.6, -2), const Color(0xFF7E878B), 0.6)
          ..koerper(k, const Color(0xFFC3CBCE), h: 1, glanz: 0.55, tief: 0.34)
          ..koerper(ovalPfad(const Offset(0, -5.6), 6.4, 2.6), const Color(0xFF9FA9AD), h: 0, glanz: 0.4)
          ..koerper(ovalPfad(const Offset(0, -5.5), 5, 1.8), const Color(0xFFF8F2E6), h: 0, glanz: 0.4, tief: 0.12)
          ..linie(Path()..moveTo(-5.9, 3)..quadraticBezierTo(0, 5.6, 5.9, 3), const Color(0x88606A70), 0.3)
          ..strich(const Offset(-3.6, -1), const Offset(-3.9, 5), const Color(0x99FFFFFF), 0.7);
      case 'kakao':
        // Eine Dose, der Deckel daneben.
        s
          ..koerper(ovalPfad(const Offset(5.4, 5.6), 8, 5), const Color(0xFFB88A3A), h: 0.5, glanz: 0.5)
          ..koerper(Path()..moveTo(-7, -4.4)..lineTo(-6.8, 5.4)..quadraticBezierTo(-1.4, 8.4, 4, 5.4)..lineTo(4.2, -4.4)..close(), const Color(0xFF7A3524), h: 1, glanz: 0.4, tief: 0.34)
          ..koerper(ovalPfad(const Offset(-1.4, -4.4), 11.4, 4.6), const Color(0xFFB88A3A), h: 0, glanz: 0.4)
          ..koerper(ovalPfad(const Offset(-1.4, -4.4), 9.8, 3.6), const Color(0xFF63391F), h: 0, glanz: 0.25, tief: 0.3)
          ..papier(eckPfad(const Offset(-1.4, 1.6), 7.4, 4.6, 0.6), const Color(0xFFF1E3C0), h: 0.1, fasern: 6);
        s.koernung(ovalPfad(const Offset(-1.4, -4.4), 9, 3), 46, const Color(0x668F5C38), const Color(0x66301A0E), r: 0.16);
        s.koerper(gedreht(ovalPfad(Offset.zero, 2.2, 3.6), 0.4, const Offset(-1.4, 1.6)), const Color(0xFF8A5530), h: 0, kante: 0.1);
        s.linie(gedreht(Path()..moveTo(0, -1.7)..quadraticBezierTo(0.5, 0, 0, 1.7), 0.4, const Offset(-1.4, 1.6)), const Color(0xAA3A2012), 0.22);
      case 'zucker':
        // Ein Zuckerhut im blauen Papier. So kaufte man ihn damals.
        final hut = Path()..moveTo(-1.6, -8)..quadraticBezierTo(0, -9.6, 1.6, -8)..lineTo(5, 5.6)..quadraticBezierTo(0, 8.2, -5, 5.6)..close();
        s
          ..koerper(hut, const Color(0xFFF9F5EB), h: 1, glanz: 0.5, tief: 0.2)
          ..papier(Path()..moveTo(-3.6, 0)..lineTo(-1.2, 1.6)..lineTo(1, -0.4)..lineTo(3.6, 0.2)..lineTo(5.4, 5.8)..quadraticBezierTo(0, 8.8, -5.4, 5.8)..close(), const Color(0xFF3F5E94), h: 0.3, fasern: 24);
        s.koernung(hut, 40, const Color(0x99FFFFFF), const Color(0x33A89878), r: 0.16);
        for (final (x, y) in const [(-7.4, 6.6), (7.0, 7.2), (6.4, 5.4)]) {
          s.koerper(gedreht(eckPfad(Offset.zero, 1.6, 1.4, 0.3), x, Offset(x, y)), const Color(0xFFFBF8F0), h: 0.2, kante: 0.08);
        }
      case 'vanille':
        for (final (x, w) in const [(-2.0, -0.28), (0.2, 0.02), (2.4, 0.3)]) {
          s.koerper(gedreht(Path()..moveTo(-0.7, 7.4)..cubicTo(-1.5, 2, -1, -4, 0.4, -8)..cubicTo(1.3, -4, 1.1, 2, 0.7, 7.4)..close(), w, Offset(x, 0)), const Color(0xFF3A2217), h: 0.5, glanz: 0.5, tief: 0.3);
          s.linie(gedreht(Path()..moveTo(0, 6)..cubicTo(-0.4, 1, -0.1, -3, 0.4, -6.4), w, Offset(x, 0)), const Color(0x889A6A48), 0.2);
        }
        s.strang(Path()..moveTo(-3, 3.2)..quadraticBezierTo(0.2, 4.6, 3.4, 3), const Color(0xFFD9C08C), 0.7, h: 0.1);
      case 'butter':
        // Kakaobutter: ein gelber Brocken auf Pergament.
        s
          ..papier(gedreht(eckPfad(Offset.zero, 16, 11, 0.4), -0.08, const Offset(0, 3)), const Color(0xFFEDE4CC), h: 0.2, fasern: 30)
          ..koerper(vieleck(const [Offset(-6, 4.6), Offset(-6.2, -1), Offset(-4, -4), Offset(4.6, -4.4), Offset(6.2, -1.4), Offset(6, 4.4)]), const Color(0xFFE7CC7C), h: 0.8, glanz: 0.4)
          ..koerper(vieleck(const [Offset(-6.2, -1), Offset(-4, -4), Offset(4.6, -4.4), Offset(6.2, -1.4)]), const Color(0xFFF6E7B0), h: 0, glanz: 0.5, kante: 0.1);
      case 'salz':
        _schale(s, const Color(0xFFD9DEE2), 6.4, 6.4);
        s.koerper(ovalPfad(const Offset(0, -2), 10.6, 5.2), const Color(0xFFFFFFFF), h: 0.1, glanz: 0.4, tief: 0.1);
        s.koernung(ovalPfad(const Offset(0, -2), 9.6, 4.4), 60, const Color(0xAAFFFFFF), const Color(0x44808A90), r: 0.14);
      case 'mus':
        // Hagebuttenmus im Glas, mit Tuch und Schnur zugebunden.
        final glas = Path()..moveTo(-5.4, -4.2)..cubicTo(-6.6, -3, -6.4, 2, -6, 7)..quadraticBezierTo(0, 9, 6, 7)..cubicTo(6.4, 2, 6.6, -3, 5.4, -4.2)..close();
        s
          ..koerper(glas, leer ? const Color(0xFFD9C8BE) : const Color(0xFFB4321E), h: 0.9, glanz: 0.45, tief: 0.34)
          ..glas(glas, const Color(0xFFDCE8E8), h: 0, dichte: 0.2)
          ..papier(eckPfad(const Offset(0, 2), 8.4, 5, 0.3), const Color(0xFFF0E6CC), h: 0.1, fasern: 6);
        for (final (x, y) in const [(-1.6, 2.4), (1.6, 2.7), (0.1, 1.0)]) {
          s.koerper(ovalPfad(Offset(x, y), 1.9, 2.2), const Color(0xFFC63A22), h: 0, kante: 0.1);
        }
        s
          ..koerper(vieleck([for (var i = 0; i < 28; i++) Offset(math.cos(i * math.pi / 14) * (i.isEven ? 7.6 : 6.9), math.sin(i * math.pi / 14) * (i.isEven ? 3.5 : 3.0) - 5)]), const Color(0xFFE9E2D2), h: 0.3, glanz: 0.3, tief: 0.2)
          ..koerper(ovalPfad(const Offset(0, -5.6), 10.4, 3.8), const Color(0xFFF5F0E4), h: 0, glanz: 0.4, tief: 0.1)
          ..linie(Path()..moveTo(-5.4, -4.4)..quadraticBezierTo(0, -2.2, 5.4, -4.4), const Color(0xFFB08A50), 0.44);
        for (var x = -4.0; x <= 4; x += 2) {
          s.strich(Offset(x, -7.2), Offset(x * 1.08, -4), const Color(0x66B4321E), 0.4);
        }
      case 'honig':
        // Ein Honigtopf aus Ton, der Löffel mit den Rillen steckt noch darin.
        final topf = Path()..moveTo(-5, -4)..cubicTo(-8.4, -1, -7.4, 6, -4.6, 7.4)..quadraticBezierTo(0, 9, 4.6, 7.4)..cubicTo(7.4, 6, 8.4, -1, 5, -4)..close();
        s
          ..strich(const Offset(1.4, -4.4), const Offset(5.6, -10.4), const Color(0xFFB98A52), 0.9)
          ..koerper(topf, const Color(0xFFC98F4A), h: 1, glanz: 0.45, tief: 0.34)
          ..koerper(ovalPfad(const Offset(0, -4.2), 11, 4), const Color(0xFFB57C3A), h: 0, glanz: 0.35)
          ..koerper(ovalPfad(const Offset(0, -4.1), 9.4, 3), const Color(0xFFE9AA2E), h: 0, glanz: 0.5, tief: 0.3)
          ..koerper(Path()..moveTo(-3, -3.4)..cubicTo(-3.4, 0, -2.6, 2.4, -2, 2.4)..cubicTo(-1.4, 2.4, -1.2, 0, -1, -3)..close(), const Color(0xFFEDB53C), h: 0.1, glanz: 0.6);
        for (final (x, y) in const [(2.0, 1.4), (4.0, 4.0)]) {
          s
            ..koerper(ovalPfad(Offset(x, y), 2.2, 1.5), const Color(0xFFF0C24A), h: 0, kante: 0.1)
            ..strich(Offset(x - 0.2, y - 0.7), Offset(x - 0.2, y + 0.7), const Color(0xFF5A3A1A), 0.34)
            ..kreis(Offset(x - 0.5, y - 1.0), 0.5, const Color(0xAAFFFFFF))
            ..kreis(Offset(x + 0.4, y - 1.0), 0.5, const Color(0xAAFFFFFF));
        }
      case 'tuch':
        s.koerper(eckPfad(const Offset(0, 1.6), 15, 9.4, 1.6), const Color(0xFF93A2A2), h: 0.9, glanz: 0.35);
        s.koerper(eckPfad(const Offset(-0.4, 0), 14.4, 8.6, 1.6), const Color(0xFFABB8B6), h: 0.3, glanz: 0.35);
        for (final x in const [-4.4, 4.0]) {
          s.strich(Offset(x, -4), Offset(x + 0.2, 4), const Color(0x887A4A3A), 0.9);
        }
        for (final (x, y) in const [(-8.4, 5.4), (7.8, 6.6), (2.0, 7.6)]) {
          s.kreis(Offset(x, y), 0.6, const Color(0x99BFE0E6));
          s.kreis(Offset(x - 0.15, y - 0.2), 0.18, const Color(0xEEFFFFFF));
        }
    }
  }

  static void _schale(Stift s, Color f, double r, double h) {
    final p = Path()..moveTo(-r, -1.6)..cubicTo(-r, h * 0.6, -r * 0.5, h, 0, h)..cubicTo(r * 0.5, h, r, h * 0.6, r, -1.6)..close();
    s
      ..koerper(p, f, h: 1, glanz: 0.35, tief: 0.4)
      ..koerper(ovalPfad(const Offset(0, -1.6), 2 * r, r * 1.12), ton(f, 0.12), h: 0, glanz: 0.3);
  }

  static void zitronenhaelfte(Canvas c, Offset o, {double druck = 0}) {
    final s = Stift(c, 68), k = 1 - 0.2 * druck;
    s
      ..koerper(ovalPfad(o, 10.4, 9 * k), const Color(0xFFEFC52E), h: 0.8, glanz: 0.3)
      ..koerper(ovalPfad(o + const Offset(-0.1, -0.3), 9, 7.6 * k), const Color(0xFFFBF4D2), h: 0, kante: 0)
      ..koerper(ovalPfad(o + const Offset(-0.1, -0.3), 8, 6.6 * k), const Color(0xFFF4DE66), h: 0, glanz: 0.4, tief: 0.1, kante: 0);
    for (var i = 0; i < 9; i++) {
      final w = i / 9 * 2 * math.pi;
      s.strich(o + const Offset(-0.1, -0.3), o + Offset(math.cos(w) * 4 - 0.1, math.sin(w) * 3.3 * k - 0.3), const Color(0xFFFBF4D2), 0.42);
    }
  }

  // ------------------------------------------------------------------ Luft

  static void dampf(Canvas c, double staerke, double t, {double oben = 0}) {
    if (staerke <= 0) return;
    for (var i = 0; i < 6; i++) {
      final u = (t * 0.22 + i / 6) % 1, x = 9 * math.sin(i * 2.4) + 3.4 * math.sin(t * 0.8 + i + u * 3), r = 4 + 7 * u, a = staerke * 0.17 * math.sin(u * math.pi);
      final o = Offset(x, -2 + oben - 26 * u);
      c.drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o, r, [Color.fromRGBO(255, 250, 240, a), const Color(0x00FFFAF0)]));
    }
  }

  /// Wer Zwiebeln schneidet, sieht so: verschwommen, und dann läuft es.
  static void traenen(Canvas c, Size g, double wie, double t) {
    if (wie <= 0.05) return;
    final r = Offset.zero & g, z = MaterialZufall(31), e = g.shortestSide;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(0, g.height * 0.2), Offset(0, g.height), [const Color(0x00DDEBEE), Color.fromRGBO(214, 230, 236, 0.62 * wie)]));
    final n = (16 * wie).round();
    for (var i = 0; i < n; i++) {
      final v = z.zwischen(0.03, 0.09), x = z.zwischen(0, 1), y0 = z.naechste(), s = z.zwischen(0.03, 0.075) * e, o = Offset(x * g.width + 0.01 * e * math.sin(t * 2 + i), ((y0 + t * v) % 1.1) * g.height);
      final p = Path()..moveTo(o.dx, o.dy - s * 1.25)..cubicTo(o.dx + s * 0.4, o.dy - s * 0.5, o.dx + s * 0.8, o.dy, o.dx + s * 0.7, o.dy + s * 0.35)..cubicTo(o.dx + s * 0.55, o.dy + s, o.dx - s * 0.55, o.dy + s, o.dx - s * 0.7, o.dy + s * 0.35)..cubicTo(o.dx - s * 0.8, o.dy, o.dx - s * 0.4, o.dy - s * 0.5, o.dx, o.dy - s * 1.25)..close();
      c
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(o - Offset(s, s), o + Offset(s, s), const [Color(0x66FFFFFF), Color(0x22C6DDE6), Color(0x559FBFCC)], const [0, 0.5, 1]))
        ..drawCircle(o + Offset(-s * 0.25, s * 0.1), s * 0.16, Paint()..color = const Color(0xCCFFFFFF));
    }
  }
}
