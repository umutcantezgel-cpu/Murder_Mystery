import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'stift.dart';

part 'untergrund_orte.dart';
part 'untergrund_winkel.dart';
part 'untergrund_buehne.dart';
part 'untergrund_kleidung.dart';

/// Worauf die Spuren liegen (Feld `grund`). Gemalt wird einmal in ein Bild.
/// [groesse] ist die Fläche in Einheiten der Szene.
const untergruende = [
  'schreibtisch', 'dielen', 'parkett', 'teppich', 'laeufer', 'erde', 'gras', 'stein', 'pflaster', 'fliesen', 'sand', 'schnee', //
  'asphalt', 'samt', 'leinen', 'metall', 'papier', 'kork', 'wasser', 'schokolade', 'marmor', //
  'fenster', 'eisfenster', 'fensterplatz', 'klavier', 'schreibmaschine', 'schrank', 'regal', 'wand', 'uhrkasten', 'muenztelefon', //
  'sessel', 'steintuer', 'tor', 'kessel', 'hutschachtel', 'nische', 'liegestuhl', 'untermregal', 'puppenbuehne', 'zettelkante', //
  'jacke', 'kittel', 'helm', 'tischchen', 'spieltisch', 'loeffelschrank',
];

/// Wände um die Fläche (Feld `rahmen`): eine Schublade, ein Koffer, ein Kamin, eine Grube, ein Handschuhfach, eine Tasche.
const einfassungen = ['schublade', 'koffer', 'kiste', 'kamin', 'ofen', 'grube', 'handschuhfach', 'eimer', 'dose', 'tasche'];

class Untergrund {
  Untergrund(this.c, this.groesse, int samen, {this.farbe}) : s = Stift(c, samen);

  /// Oberkanten der drei Bretter im Regal, als Anteil der Höhe.
  static const borde = [0.36, 0.61, 0.855];
  static const schrankboden = 0.87, fensterbank = 0.88, wandfuss = 0.8, fensterteppich = 0.33, nischenboden = 0.84, buehnenboden = 0.8;

  /// Höhe der Kleiderstange, wenn die Fläche [h] hoch ist. Ein Mantel reicht fast bis zum Boden.
  static double stange(double h) => math.max(h * 0.13, h * schrankboden - 40);

  /// Höhe der Haken im Schrank mit den Rührlöffeln.
  static double loeffelhaken(double h) => h * 0.16 + 1;

  /// Worauf Dinge an diesem Ort stehen, als Anteil der Höhe. Leer, wo man von oben schaut.
  static List<double> standflaechen(String grund) => switch (grund) {
    'regal' => borde,
    'schrank' || 'uhrkasten' => const [schrankboden],
    'wand' => const [0.85],
    'nische' => const [nischenboden - 0.03],
    'puppenbuehne' => const [buehnenboden],
    'fenster' || 'eisfenster' => const [fensterbank],
    'fensterplatz' => const [fensterbank * (1 - fensterteppich)],
    _ => const [],
  };

  /// Das Rückgabefach des Münztelefons.
  static Rect muenzfach(Size g) => Rect.fromLTRB(g.width * 0.24, g.height * 0.52, g.width * 0.76, g.height * 0.92);

  final Canvas c;
  final Size groesse;
  final Stift s;
  final Color? farbe;

  MaterialZufall get z => s.z;
  double get b => groesse.width;
  double get h => groesse.height;
  Rect get alles => Offset.zero & groesse;

  void male(String grund) {
    switch (grund) {
      case 'dielen' || 'holz':
        _dielen(farbe ?? const Color(0xFF6B4427), breite: 13);
      case 'parkett':
        _parkett(farbe ?? const Color(0xFF8A5A30));
      case 'teppich':
        _teppich(farbe ?? const Color(0xFF6A1F2B));
      case 'laeufer':
        _dielen(const Color(0xFF4A2F1E), breite: 13);
        _laeufer(farbe ?? const Color(0xFF274338));
      case 'erde':
        _erde(farbe ?? const Color(0xFF4B3422));
      case 'gras':
        _gras(farbe ?? const Color(0xFF3C5228));
      case 'stein':
        _platten(farbe ?? const Color(0xFF6E6A66), 26, 20);
      case 'pflaster':
        _platten(farbe ?? const Color(0xFF5C5B60), 11, 9, rund: 2.2);
      case 'fliesen':
        _fliesen(farbe ?? const Color(0xFFD9D6CB));
      case 'sand':
        _sand(farbe ?? const Color(0xFFC79E62));
      case 'asche':
        _asche(farbe ?? const Color(0xFF6B6866));
      case 'schnee':
        _schnee(farbe ?? const Color(0xFFDCE4EC));
      case 'asphalt':
        _koernig(farbe ?? const Color(0xFF3A3C42), 5200, 0.2, nass: true);
      case 'samt':
        _stoff(farbe ?? const Color(0xFF3B1030), samt: true);
      case 'leinen':
        _stoff(farbe ?? const Color(0xFFD8D0BE));
      case 'metall':
        _metall(farbe ?? const Color(0xFF7C838A));
      case 'papier':
        _papier(farbe ?? const Color(0xFFE9DEC2));
      case 'kork':
        _koernig(farbe ?? const Color(0xFF9C6B3E), 5200, 0.34);
      case 'wasser':
        _wasser(farbe ?? const Color(0xFF3FA3BE));
      case 'schokolade':
        _schokolade(farbe ?? const Color(0xFF4A2A19));
      case 'marmor':
        maleMarmor(s, alles);
      case 'fenster':
        _fenster(farbe ?? const Color(0xFF6B4427), frost: false);
      case 'eisfenster':
        _fenster(farbe ?? const Color(0xFF6B4427), frost: true);
      case 'fensterplatz':
        _fenster(farbe ?? const Color(0xFF6B4427), frost: false, boden: true);
      case 'klavier':
        _klavier(farbe ?? const Color(0xFF4A2A18));
      case 'schreibmaschine':
        _schreibmaschine(farbe ?? const Color(0xFF23262C));
      case 'schrank':
        _schrank(farbe ?? const Color(0xFF6B4023));
      case 'loeffelschrank':
        _loeffelschrank(farbe ?? const Color(0xFF6D4A2E));
      case 'regal':
        _regal(farbe ?? const Color(0xFF6B4023));
      case 'wand':
        _wand(farbe ?? const Color(0xFF5B3F62));
      case 'uhrkasten':
        _uhrkasten(farbe ?? const Color(0xFF55321C));
      case 'muenztelefon':
        _muenztelefon(farbe ?? const Color(0xFF6E767E));
      case 'sessel':
        _sessel(farbe ?? const Color(0xFF7A2C36));
      case 'steintuer':
        _steintuer(farbe ?? const Color(0xFFB8976A));
      case 'tor':
        _tor(farbe ?? const Color(0xFF5E7258));
      case 'kessel':
        _kessel(farbe ?? const Color(0xFFB87340));
      case 'hutschachtel':
        _hutschachtel(farbe ?? const Color(0xFFA86A7C));
      case 'nische':
        _nische(farbe ?? const Color(0xFF7C7870));
      case 'puppenbuehne':
        _puppenbuehne(farbe ?? const Color(0xFF8C2440));
      case 'liegestuhl':
        _liegestuhl(farbe ?? const Color(0xFFD9A63A));
      case 'zettelkante':
        _zettelkante(farbe ?? const Color(0xFFE9DFC6));
      case 'untermregal':
        _untermregal(farbe ?? const Color(0xFF7C7870));
      case 'jacke':
        _jacke(farbe ?? const Color(0xFF34404C));
      case 'kittel':
        _kittel(farbe ?? const Color(0xFFC9C2B0));
      case 'helm':
        _helm(farbe ?? const Color(0xFF7C838A));
      case 'spieltisch':
        _spieltisch(farbe ?? const Color(0xFF1F4A33));
      case 'tischchen':
        _tischchen(farbe ?? const Color(0xFF7A4A28));
      default:
        _schreibtisch(farbe ?? const Color(0xFF5A351D));
    }
    _grosslicht();
  }

  Paint _verlauf(Color f, {double hell = 0.12, double dunkel = 0.16}) =>
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ton(f, hell), f, ton(f, -dunkel)]).createShader(alles);

  /// Weiches Licht von links oben über allem.
  void _grosslicht() {
    c.drawRect(
      alles,
      Paint()
        ..blendMode = BlendMode.softLight
        ..shader = RadialGradient(center: const Alignment(-0.5, -0.7), radius: 1.3, colors: const [Color(0x88FFF1D6), Color(0x00808080), Color(0x99000000)], stops: const [0, 0.5, 1]).createShader(alles),
    );
  }

  /// Ein Brett mit Maserung, Ästen und Fasern.
  void _brett(Rect r, Color grund, {bool quer = true, double dichte = 1}) {
    final f = ton(grund, z.zwischen(-0.12, 0.1));
    c.save();
    c.clipRect(r);
    c.drawRect(r, Paint()..color = f);
    final lang = quer ? r.width : r.height, kurz = quer ? r.height : r.width;
    Offset p(double u, double v) => quer ? Offset(r.left + u, r.top + v) : Offset(r.left + v, r.top + u);
    // Äste biegen die Maserung um sich herum.
    final aeste = [for (var i = 0; i < (lang * kurz / 900 * dichte).ceil(); i++) if (z.naechste() < 0.55) (z.zwischen(0, lang), z.zwischen(kurz * 0.15, kurz * 0.85), z.zwischen(0.7, 1.7))];
    final n = (kurz * 2.4 * dichte).ceil();
    for (var i = 0; i < n; i++) {
      final v0 = i / n * kurz + z.zwischen(-0.2, 0.2), w = z.zwischen(0, 6), k = z.zwischen(0.2, 0.9);
      final q = Path();
      for (var u = 0.0; u <= lang + 2; u += 2) {
        var v = v0 + math.sin(u * 0.05 + w) * k;
        for (final (au, av, ar) in aeste) {
          final du = (u - au) / (ar * 3.4), dv = v - av;
          v += (dv >= 0 ? 1 : -1) * ar * 1.15 * math.exp(-du * du) * math.exp(-dv.abs() / (ar * 2.2));
        }
        final o = p(u, v);
        u == 0 ? q.moveTo(o.dx, o.dy) : q.lineTo(o.dx, o.dy);
      }
      final dunkel = z.naechste() < 0.68;
      s.linie(q, dunkel ? ton(f, -0.5).withValues(alpha: z.zwischen(0.1, 0.42)) : ton(f, 0.35).withValues(alpha: z.zwischen(0.06, 0.22)), z.zwischen(0.07, 0.32));
    }
    for (final (au, av, ar) in aeste) {
      final m = p(au, av);
      c.save();
      c.translate(m.dx, m.dy);
      if (!quer) c.rotate(math.pi / 2);
      c.scale(1.5, 1);
      s.hauch(Offset.zero, ar * 1.3, ton(f, -0.6).withValues(alpha: 0.8));
      for (var k = 0.3; k < 1; k += 0.24) {
        s.linie(ovalPfad(Offset.zero, ar * 1.5 * k, ar * 1.5 * k), ton(f, -0.65).withValues(alpha: 0.5), 0.1);
      }
      c.restore();
    }
    final fasern = Paint()..strokeWidth = 0.07;
    for (var i = 0; i < lang * kurz * 0.35 * dichte; i++) {
      final a = z.zwischen(0, lang), v = z.zwischen(0, kurz);
      c.drawLine(p(a, v), p(a + z.zwischen(0.5, 3), v), fasern..color = i.isEven ? const Color(0x1C000000) : const Color(0x12FFE8C8));
    }
    c.restore();
  }

  void _dielen(Color f, {required double breite}) {
    for (var y = -z.zwischen(0, breite); y < h; y += breite) {
      var x = -z.zwischen(0, 60);
      while (x < b) {
        final l = z.zwischen(50, 95), r = Rect.fromLTWH(x, y, l, breite);
        _brett(r, f);
        c.drawRect(Rect.fromLTWH(x, y, l, 0.3), Paint()..color = const Color(0x2EFFE6C0));
        c.drawRect(Rect.fromLTWH(x, y + breite - 0.4, l, 0.45), Paint()..color = const Color(0xCC140A05));
        c.drawRect(Rect.fromLTWH(x + l - 0.35, y, 0.4, breite), Paint()..color = const Color(0xCC140A05));
        for (final nx in [x + 1.8, x + l - 2.2]) {
          for (final ny in [y + breite * 0.22, y + breite * 0.78]) {
            s.kreis(Offset(nx, ny), 0.36, const Color(0xFF1C120C));
            s.kreis(Offset(nx - 0.1, ny - 0.1), 0.16, const Color(0x66E8D8C0));
          }
        }
        x += l;
      }
    }
  }

  void _parkett(Color f) {
    const l = 21.0, q = 5.2;
    c.save();
    c.translate(b / 2, h / 2);
    c.rotate(math.pi / 4);
    final weit = (b + h) * 0.75;
    for (var y = -weit; y < weit; y += q) {
      final i = (y / q).round();
      for (var x = -weit - (i % 4) * q; x < weit; x += l) {
        final k = ((x + (i % 4) * q) / l).round();
        final r = Rect.fromLTWH(x, y, l, q);
        _brett(r, k.isEven ? f : ton(f, -0.14), dichte: 0.6);
        c.drawRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..color = const Color(0xAA1C0F07));
      }
    }
    c.restore();
  }

  /// Schreibtisch: dunkle Platte, in der Mitte eine Lederauflage mit Goldrand.
  void _schreibtisch(Color f) {
    _brett(alles, f, dichte: 0.9);
    final r = Rect.fromLTRB(b * 0.07, h * 0.08, b * 0.93, h * 0.93), p = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.4)));
    s.schatten(p, h: 0.3, staerke: 0.7);
    const l = Color(0xFF243D33);
    c.drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ton(l, 0.12), l, ton(l, -0.25)]).createShader(r));
    c.save();
    c.clipPath(p);
    s.koernung(p, (b * h * 0.9).round(), const Color(0x12FFFFFF), const Color(0x26000000), r: 0.12);
    for (var i = 0; i < 26; i++) {
      final a = Offset(z.zwischen(0, b), z.zwischen(0, h));
      s.linie(Path()..moveTo(a.dx, a.dy)..relativeQuadraticBezierTo(z.zwischen(-3, 3), z.zwischen(-3, 3), z.zwischen(-8, 8), z.zwischen(-6, 6)), const Color(0x16FFFFFF), 0.1);
    }
    c.restore();
    for (final (d, w) in const [(1.6, 0.42), (2.5, 0.16)]) {
      s.linie(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(d), const Radius.circular(0.8))), const Color(0xB3C79A3F), w);
    }
  }

  void _teppich(Color f) {
    c.drawRect(alles, _verlauf(f));
    const gold = Color(0xFFC59A4E), nacht = Color(0xFF1C2438), creme = Color(0xFFDCCBA4);
    // Rand mit Ranken, innen ein Rautenmuster mit Blüten.
    final innen = alles.deflate(11);
    c.drawRect(innen, Paint()..color = ton(f, 0.05));
    c.drawPath(Path()..fillType = PathFillType.evenOdd..addRect(alles.deflate(2.4))..addRect(alles.deflate(9)), Paint()..color = nacht);
    for (final d in const [2.2, 9.2, 10.4]) {
      s.linie(Path()..addRect(alles.deflate(d)), d == 10.4 ? creme.withValues(alpha: 0.6) : gold, d == 10.4 ? 0.3 : 0.55);
    }
    void bluete(Offset m, double r, Color a, Color k) {
      for (var i = 0; i < 8; i++) {
        c.save();
        c.translate(m.dx, m.dy);
        c.rotate(i / 8 * math.pi * 2);
        c.drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(-r * 0.34, -r * 0.7, 0, -r)..quadraticBezierTo(r * 0.34, -r * 0.7, 0, 0)..close(), Paint()..color = i.isEven ? a : ton(a, -0.3));
        c.restore();
      }
      s.kreis(m, r * 0.26, k);
    }

    for (var x = 5.7; x < b - 4; x += 7.4) {
      for (final y in [5.7, h - 5.7]) {
        bluete(Offset(x, y), 2, creme, f);
        s.linie(Path()..moveTo(x + 2, y)..relativeQuadraticBezierTo(1.7, -1.7, 3.4, 0), gold, 0.3);
      }
    }
    for (var y = 13.0; y < h - 10; y += 7.4) {
      for (final x in [5.7, b - 5.7]) {
        bluete(Offset(x, y), 2, creme, f);
        s.linie(Path()..moveTo(x, y + 2)..relativeQuadraticBezierTo(1.7, 1.7, 0, 3.4), gold, 0.3);
      }
    }
    c.save();
    c.clipRect(innen);
    const raster = 19.0;
    for (var y = 0; y < h / raster * 2 + 2; y++) {
      for (var x = -1; x < b / raster + 1; x++) {
        final m = Offset(b / 2 % raster + x * raster + (y.isOdd ? raster / 2 : 0), h / 2 % (raster / 2) + (y - 1) * raster / 2);
        final r = raster * 0.46;
        s.linie(vieleck([m + Offset(0, -r), m + Offset(r, 0), m + Offset(0, r), m + Offset(-r, 0)]), gold.withValues(alpha: 0.55), 0.36);
        bluete(m, 3.6, y % 3 == 0 ? nacht : creme.withValues(alpha: 0.85), y % 3 == 0 ? gold : f);
        for (final d in const [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)]) {
          bluete(m + d * r * 0.72, 1.2, gold, nacht);
        }
      }
    }
    c.restore();
    _flor();
  }

  void _laeufer(Color f) {
    final r = Rect.fromLTRB(b * 0.1, -2, b * 0.9, h + 2);
    s.schatten(Path()..addRect(r), h: 0.5, staerke: 0.8);
    c.drawRect(r, Paint()..color = f);
    for (final (d, w, k) in const [(2.0, 1.6, Color(0xFFB08A42)), (4.4, 0.4, Color(0xFFE0CFA6)), (6.0, 0.8, Color(0xFFB08A42))]) {
      for (final x in [r.left + d, r.right - d]) {
        c.drawRect(Rect.fromCenter(center: Offset(x, h / 2), width: w, height: h + 4), Paint()..color = k);
      }
    }
    for (var y = 0.0; y < h + 8; y += 11) {
      for (var x = r.left + 13; x < r.right - 8; x += 11) {
        s.linie(vieleck([Offset(x, y - 3.4), Offset(x + 3.4, y), Offset(x, y + 3.4), Offset(x - 3.4, y)]), ton(f, 0.28), 0.4);
        s.kreis(Offset(x, y), 0.8, const Color(0xAAB08A42));
      }
    }
    _flor(r);
  }

  /// Kurze Fasern über einem gewebten Muster.
  void _flor([Rect? wo]) {
    final r = wo ?? alles, p = Paint()..strokeWidth = 0.1;
    for (var i = 0; i < r.width * r.height * 1.1; i++) {
      final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom));
      c.drawLine(o, o + Offset(z.zwischen(-0.2, 0.2), z.zwischen(0.3, 0.8)), p..color = i.isEven ? const Color(0x24000000) : const Color(0x16FFFFFF));
    }
    for (var y = r.top; y < r.bottom; y += 0.62) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), Paint()..strokeWidth = 0.12..color = const Color(0x18000000));
    }
  }

  void _erde(Color f) {
    c.drawRect(alles, _verlauf(f));
    for (var i = 0; i < 60; i++) {
      s.hauch(Offset(z.zwischen(0, b), z.zwischen(0, h)), z.zwischen(4, 14), i.isEven ? const Color(0x22000000) : const Color(0x1AC89A60));
    }
    final voll = Path()..addRect(alles);
    s.koernung(voll, (b * h * 0.8).round(), const Color(0x2ED0A878), const Color(0x4A000000), r: 0.14);
    for (var i = 0; i < b * h * 0.03; i++) {
      final o = Offset(z.zwischen(0, b), z.zwischen(0, h)), r = math.pow(z.naechste(), 3) * 1.5 + 0.2;
      s.koerper(s.klecks(o, r.toDouble(), r * 0.8, ecken: 8, unruhe: 0.25), z.naechste() < 0.75 ? ton(f, z.zwischen(-0.15, 0.2)) : const Color(0xFF7E766A), h: r * 0.2, glanz: 0.22, tief: 0.35, kante: 0);
    }
    for (var i = 0; i < 14; i++) {
      final a = Offset(z.zwischen(0, b), z.zwischen(0, h));
      s.strang(Path()..moveTo(a.dx, a.dy)..relativeCubicTo(z.zwischen(-3, 3), z.zwischen(-3, 3), z.zwischen(-6, 6), z.zwischen(-4, 4), z.zwischen(-9, 9), z.zwischen(-6, 6)), const Color(0xFF8A6B48), z.zwischen(0.08, 0.2), h: 0.15);
    }
  }

  void _gras(Color f) {
    _erde(ton(f, -0.45));
    for (var i = 0; i < b * h * 0.95; i++) {
      final o = Offset(z.zwischen(-2, b + 2), i / (b * h * 0.95) * (h + 6)), l = z.zwischen(2, 5), w = z.zwischen(-0.7, 0.7);
      final k = ton(misch(f, const Color(0xFF8A8A3A), z.naechste() * 0.4), z.zwischen(-0.35, 0.22));
      final spitze = o + Offset(math.sin(w) * l, -math.cos(w) * l * 0.8), m = o + Offset(math.sin(w) * l * 0.35 + 0.12, -l * 0.5);
      c.drawPath(Path()..moveTo(o.dx - 0.17, o.dy)..quadraticBezierTo(m.dx - 0.15, m.dy, spitze.dx, spitze.dy)..quadraticBezierTo(m.dx + 0.2, m.dy, o.dx + 0.17, o.dy)..close(), Paint()..color = k);
    }
  }

  void _platten(Color f, double pb, double ph, {double rund = 1}) {
    c.drawRect(alles, Paint()..color = ton(f, -0.62));
    var reihe = 0;
    for (var y = -z.zwischen(0, ph); y < h; y += ph) {
      var x = -z.zwischen(0, pb) - (reihe.isEven ? pb / 2 : 0);
      while (x < b) {
        final l = pb * z.zwischen(0.75, 1.3), r = Rect.fromLTWH(x + 0.35, y + 0.35, l - 0.7, ph - 0.7);
        final g = ton(misch(f, const Color(0xFF7A6A52), z.naechste() * 0.3), z.zwischen(-0.14, 0.14));
        final o = <Offset>[
          for (final (px, py) in const [(0.0, 0.08), (0.08, 0.0), (0.5, 0.0), (0.92, 0.0), (1.0, 0.1), (1.0, 0.9), (0.92, 1.0), (0.5, 1.0), (0.08, 1.0), (0.0, 0.92)])
            Offset(r.left + r.width * px + z.zwischen(-0.3, 0.3) * rund, r.top + r.height * py + z.zwischen(-0.3, 0.3) * rund),
        ];
        final p = rund > 1.5 ? Stift.weich(o) : vieleck(o);
        s.koerper(p, g, h: 0.2, glanz: 0.14, tief: 0.2, kante: 0.24);
        c.save();
        c.clipPath(p);
        s.koernung(p, (r.width * r.height * 1.2).round(), const Color(0x2AFFFFFF), const Color(0x38000000), r: 0.1);
        for (var i = 0; i < 3; i++) {
          s.hauch(Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), z.zwischen(1.5, 5), i.isEven ? const Color(0x26000000) : const Color(0x1EFFFFFF));
        }
        if (rund <= 1.5 && z.naechste() < 0.35) {
          final a = Offset(z.zwischen(r.left, r.right), r.top);
          final q = Path()..moveTo(a.dx, a.dy);
          for (var i = 0; i < 6; i++) {
            q.relativeLineTo(z.zwischen(-1.6, 1.6), ph / 6);
          }
          s.linie(q, const Color(0x99100C0A), 0.14);
          s.linie(q.shift(const Offset(0.12, 0.1)), const Color(0x33FFFFFF), 0.08);
        }
        c.restore();
        x += l;
      }
      reihe++;
    }
    // Etwas Moos in den Fugen.
    for (var i = 0; i < b * h * 0.012; i++) {
      s.hauch(Offset(z.zwischen(0, b), z.zwischen(0, h)), z.zwischen(0.5, 1.8), const Color(0x2A5A6E34));
    }
  }

  void _fliesen(Color f) {
    const k = 17.0;
    c.drawRect(alles, Paint()..color = const Color(0xFF6A665E));
    for (var y = -0.0; y < h; y += k) {
      for (var x = 0.0; x < b; x += k) {
        final dunkel = ((x / k).round() + (y / k).round()).isOdd, g = dunkel ? const Color(0xFF2F4A4C) : f;
        final p = eckPfad(Offset(x + k / 2, y + k / 2), k - 0.5, k - 0.5, 0.35);
        s.koerper(p, ton(g, z.zwischen(-0.05, 0.05)), h: 0.1, glanz: 0.16, tief: 0.12, kante: 0.2);
        c.save();
        c.clipPath(p);
        s.strich(Offset(x + 1.5, y + k * 0.7), Offset(x + k * 0.7, y + 1.5), const Color(0x22FFFFFF), 2.2);
        s.koernung(p, 60, const Color(0x18FFFFFF), const Color(0x20000000), r: 0.08);
        c.restore();
      }
    }
  }

  /// Becken von oben: helle Fliesen am Grund, darüber tanzendes Licht.
  void _wasser(Color f) {
    c.drawRect(alles, Paint()..color = ton(f, -0.25));
    const k = 13.0;
    for (var y = 0.0; y < h; y += k) {
      for (var x = 0.0; x < b; x += k) {
        c.drawRect(Rect.fromLTWH(x + 0.35, y + 0.35, k - 0.7, k - 0.7), Paint()..color = ton(f, z.zwischen(-0.06, 0.1)));
      }
    }
    // Lichtnetz: verschobene Gitterpunkte, weich verbunden.
    const n = 11.0;
    final zeilen = (h / n).ceil() + 2, spalten = (b / n).ceil() + 2;
    final o = [for (var j = 0; j < zeilen; j++) [for (var i = 0; i < spalten; i++) Offset((i - 0.5) * n + z.zwischen(-4, 4), (j - 0.5) * n + z.zwischen(-4, 4))]];
    void bogen(Offset a, Offset e) {
      final m = (a + e) / 2 + Offset(z.zwischen(-1.8, 1.8), z.zwischen(-1.8, 1.8)), p = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, e.dx, e.dy);
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.7..color = const Color(0x30E8FFFF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
      s.linie(p, const Color(0x66F2FFFF), z.zwischen(0.2, 0.5));
    }

    for (var j = 0; j < zeilen; j++) {
      for (var i = 0; i < spalten; i++) {
        if (i + 1 < spalten) bogen(o[j][i], o[j][i + 1]);
        if (j + 1 < zeilen && (i + j).isEven) bogen(o[j][i], o[j + 1][i]);
      }
    }
    c.drawRect(alles, _verlauf(f.withValues(alpha: 0.24)));
  }

  void _sand(Color f) {
    c.drawRect(alles, _verlauf(f));
    for (var y = -4.0; y < h + 6; y += 3.4) {
      final q = Path()..moveTo(-2, y), w = z.zwischen(0, 6);
      for (var x = 0.0; x <= b + 4; x += 4) {
        q.lineTo(x, y + math.sin(x * 0.09 + w) * 1.1 + math.sin(x * 0.23 + w * 2) * 0.4);
      }
      c.drawPath(q, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = const Color(0x24FFF0CC)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
      c.drawPath(q.shift(const Offset(0, 1.2)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0x2A5A3510)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
    }
    s.koernung(Path()..addRect(alles), (b * h * 1.6).round(), const Color(0x4AFFF3D8), const Color(0x334A2C10), r: 0.09);
    for (var i = 0; i < 26; i++) {
      final r = z.zwischen(0.2, 0.8);
      s.koerper(s.klecks(Offset(z.zwischen(0, b), z.zwischen(0, h)), r, r * 0.8, ecken: 8), ton(f, z.zwischen(-0.4, -0.1)), h: r * 0.4, kante: 0);
    }
  }

  /// Weiche Haufen, darüber Flocken und kleine verkohlte Reste.
  void _asche(Color f) {
    c.drawRect(alles, _verlauf(f, hell: 0.06, dunkel: 0.3));
    for (var i = 0; i < 70; i++) {
      final o = Offset(z.zwischen(-4, b + 4), z.zwischen(-4, h + 4)), r = z.zwischen(4, 12);
      s.hauch(o + Offset(r * 0.25, r * 0.4), r, const Color(0x40100D0C));
      s.hauch(o - Offset(r * 0.2, r * 0.3), r * 0.8, const Color(0x2EE6E0D8));
    }
    s.koernung(Path()..addRect(alles), (b * h * 1.8).round(), const Color(0x3CF2EEE8), const Color(0x3A14100E), r: 0.1);
    for (var i = 0; i < 90; i++) {
      final o = Offset(z.zwischen(0, b), z.zwischen(0, h)), r = z.zwischen(0.35, 1.3);
      final p = s.klecks(o, r, r * z.zwischen(0.5, 0.9), ecken: 7, unruhe: 0.34, eckig: true);
      c.drawPath(p.shift(const Offset(0.12, 0.2)), Paint()..color = const Color(0x55100C0A));
      c.drawPath(p, Paint()..color = ton(f, z.zwischen(0.12, 0.42)).withValues(alpha: 0.85));
    }
    for (var i = 0; i < 34; i++) {
      final r = z.zwischen(0.25, 1.1);
      s.koerper(s.klecks(Offset(z.zwischen(0, b), z.zwischen(0, h)), r, r * 0.75, ecken: 6, eckig: true), const Color(0xFF221E1D), h: r * 0.4, kante: 0);
    }
  }

  void _schnee(Color f) {
    c.drawRect(alles, _verlauf(f, hell: 0.4, dunkel: 0.1));
    for (var i = 0; i < 46; i++) {
      final o = Offset(z.zwischen(0, b), z.zwischen(0, h)), r = z.zwischen(4, 13);
      s.hauch(o, r, const Color(0x225C7CA8));
      s.hauch(o - Offset(r * 0.3, r * 0.3), r * 0.8, const Color(0x44FFFFFF));
    }
    s.koernung(Path()..addRect(alles), (b * h * 0.7).round(), const Color(0xAAFFFFFF), const Color(0x2A6A86AC), r: 0.09);
  }

  void _koernig(Color f, int n, double r, {bool nass = false}) {
    c.drawRect(alles, _verlauf(f));
    s.koernung(Path()..addRect(alles), n, ton(f, 0.3).withValues(alpha: 0.5), ton(f, -0.45).withValues(alpha: 0.6), r: r);
    s.koernung(Path()..addRect(alles), n, const Color(0x22FFFFFF), const Color(0x44000000), r: r * 0.45);
    if (nass) {
      for (var i = 0; i < 5; i++) {
        final p = s.klecks(Offset(z.zwischen(0, b), z.zwischen(0, h)), z.zwischen(8, 18), z.zwischen(4, 9), unruhe: 0.24);
        c.drawPath(p, Paint()..color = const Color(0x55101420));
        c.drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: const [Color(0x55B8C8E8), Color(0x0A8090B0), Color(0x33B0A0D8)]).createShader(p.getBounds()));
        s.linie(p, const Color(0x44D8E4FF), 0.14);
      }
    }
  }

  void _stoff(Color f, {bool samt = false}) {
    c.drawRect(alles, _verlauf(f));
    for (var i = 0; i < 11; i++) {
      final a = Offset(z.zwischen(-10, b), z.zwischen(-10, h)), e = a + Offset(z.zwischen(-50, 70), z.zwischen(-40, 60)), k = (a + e) / 2 + Offset(z.zwischen(-14, 14), z.zwischen(-14, 14));
      final q = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(k.dx, k.dy, e.dx, e.dy);
      final breit = z.zwischen(2, 5);
      c.drawPath(q.shift(Offset(breit * 0.4, breit * 0.4)), Paint()..style = PaintingStyle.stroke..strokeWidth = breit..strokeCap = StrokeCap.round..color = ton(f, -0.6).withValues(alpha: samt ? 0.5 : 0.2)..maskFilter = MaskFilter.blur(BlurStyle.normal, breit * 0.6));
      c.drawPath(q, Paint()..style = PaintingStyle.stroke..strokeWidth = breit * 0.7..strokeCap = StrokeCap.round..color = ton(f, 0.5).withValues(alpha: samt ? 0.3 : 0.4)..maskFilter = MaskFilter.blur(BlurStyle.normal, breit * 0.5));
    }
    if (samt) {
      s.koernung(Path()..addRect(alles), (b * h * 0.8).round(), const Color(0x14FFFFFF), const Color(0x26000000), r: 0.12);
      return;
    }
    final p = Paint()..strokeWidth = 0.13;
    for (var y = 0.0; y < h; y += 0.55) {
      c.drawLine(Offset(0, y), Offset(b, y + z.zwischen(-0.1, 0.1)), p..color = Color.fromRGBO(60, 48, 30, z.zwischen(0.04, 0.16)));
    }
    for (var x = 0.0; x < b; x += 0.55) {
      c.drawLine(Offset(x, 0), Offset(x + z.zwischen(-0.1, 0.1), h), p..color = Color.fromRGBO(255, 252, 240, z.zwischen(0.05, 0.2)));
    }
  }

  /// Fest gewordene Schokolade, glatt wie ein Spiegel: Oben hängen die Lampen des Saals kopfüber darin.
  void _schokolade(Color f) {
    c.drawRect(alles, Paint()..shader = LinearGradient(begin: const Alignment(-0.6, -1), end: const Alignment(0.6, 1), colors: [ton(f, 0.16), f, ton(f, -0.28)], stops: const [0, 0.45, 1]).createShader(alles));
    for (final (x, k) in const [(0.16, 0.9), (0.5, 0.6), (0.83, 1.0)]) {
      final o = Offset(b * x, h * 0.1 * k), laenge = h * (0.42 + 0.26 * k);
      final schein = Rect.fromCenter(center: o + Offset(0, laenge * 0.42), width: b * 0.1, height: laenge);
      c
        ..save()
        ..translate(schein.center.dx, schein.center.dy)
        ..scale(schein.width / 2, schein.height / 2)
        ..drawCircle(Offset.zero, 1, Paint()..shader = const RadialGradient(colors: [Color(0x66FFD69A), Color(0x26E8A860), Color(0x00E8A860)], stops: [0, 0.45, 1]).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)))
        ..restore()
        ..drawOval(Rect.fromCenter(center: o, width: b * 0.05, height: h * 0.03), Paint()..color = const Color(0xAAFFF0D0));
    }
    // Zwei weite, ruhige Wellen, wo sie zuletzt gelaufen ist.
    for (final (y, d) in const [(0.62, 0.05), (0.86, -0.04)]) {
      final p = Path()..moveTo(-2, h * y)..cubicTo(b * 0.3, h * (y + d), b * 0.66, h * (y - d), b + 2, h * (y + d * 0.4));
      s
        ..linie(p, const Color(0x24FFE2BC), 1.6)
        ..linie(p.shift(const Offset(0, 1.1)), const Color(0x2A140904), 1.4);
    }
    for (var i = 0; i < 7; i++) {
      s.hauch(Offset(z.zwischen(0, b), z.zwischen(0, h)), z.zwischen(8, 22), i.isEven ? const Color(0x18FFD9A8) : const Color(0x1E120703));
    }
  }

  void _metall(Color f) {
    c.drawRect(alles, _verlauf(f, hell: 0.3, dunkel: 0.3));
    final p = Paint()..strokeWidth = 0.1;
    for (var i = 0; i < h * 9; i++) {
      final y = z.zwischen(0, h), x = z.zwischen(-20, b);
      c.drawLine(Offset(x, y), Offset(x + z.zwischen(10, 60), y), p..color = i.isEven ? const Color(0x18FFFFFF) : const Color(0x1C000000));
    }
    for (final o in [const Offset(4, 4), Offset(b - 4, 4), Offset(4, h - 4), Offset(b - 4, h - 4)]) {
      s.metall(kreisPfad(o, 1.5), f, h: 0.3);
      s.strich(o - const Offset(0.8, 0.5), o + const Offset(0.8, 0.5), const Color(0xAA1A1C20), 0.34);
    }
  }

  void _papier(Color f) {
    c.drawRect(alles, _verlauf(f));
    for (var i = 0; i < b * h * 0.4; i++) {
      final o = Offset(z.zwischen(0, b), z.zwischen(0, h)), w = z.zwischen(0, 3.2);
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * z.zwischen(0.4, 2.4), Paint()..strokeWidth = 0.07..color = i.isEven ? const Color(0x16503A20) : const Color(0x33FFFFFF));
    }
    for (var i = 0; i < 9; i++) {
      s.hauch(Offset(z.zwischen(0, b), z.zwischen(0, h)), z.zwischen(4, 14), const Color(0x1C8A5A20));
    }
  }

  /// Wo ein abgeschnittener Zettel unten aufhört, als Anteil der Höhe.
  static const schnittkante = 0.66;

  /// Der untere Rand eines Zettels unter der Lupe: oben riesig die Schrift, darunter das Holz, dazwischen ein glatter Schnitt.
  void _zettelkante(Color f) {
    _schreibtisch(const Color(0xFF4A2D1B));
    final y = h * schnittkante;
    final blatt = Path()
      ..moveTo(-4, -4)
      ..lineTo(b + 4, -4)
      ..lineTo(b + 4, y - 0.2)
      ..lineTo(-4, y + 0.2)
      ..close();
    c.drawPath(blatt.shift(const Offset(0.8, 2.2)), Paint()..color = const Color(0x40080402));
    c.drawPath(blatt.shift(const Offset(0.4, 1)), Paint()..color = const Color(0x66080402));
    c.save();
    c.clipPath(blatt);
    c.drawRect(alles, _verlauf(f, hell: 0.1, dunkel: 0.08));
    for (var i = 0; i < b * h * 0.3; i++) {
      final o = Offset(z.zwischen(0, b), z.zwischen(0, y)), w = z.zwischen(0, 3.2);
      c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * z.zwischen(0.8, 4), Paint()..strokeWidth = 0.1..color = i.isEven ? const Color(0x1C503A20) : const Color(0x40FFFFFF));
    }
    // Die letzten Worte, so nah, dass man nur noch Bögen sieht.
    for (final (zeile, bis) in [(y * 0.33, 0.97), (y * 0.69, 0.6)]) {
      _nahschrift(zeile, y * 0.15, b * bis);
    }
    for (var i = 0; i < 5; i++) {
      s.hauch(Offset(z.zwischen(0, b), z.zwischen(0, y)), z.zwischen(5, 14), const Color(0x1C8A5A20));
    }
    c.restore();
    // Dickes Papier: Der Schnitt glänzt.
    s.strich(Offset(-2, y + 0.18), Offset(b + 2, y - 0.22), const Color(0xF2FFFAEC), 0.42);
    s.strich(Offset(-2, y + 0.5), Offset(b + 2, y + 0.1), ton(f, -0.42), 0.2);
  }

  /// Eine Zeile Schreibschrift in Riesengröße: Bögen, Schleifen und Unterlängen, keine Buchstaben.
  void _nahschrift(double zeile, double hoch, double bis) {
    final q = Path()..moveTo(4, zeile);
    var x = 4.0;
    while (x < bis) {
      final w = hoch * z.zwischen(0.5, 0.95), art = z.naechste();
      if (art < 0.16) {
        q.cubicTo(x + w * 0.9, zeile - hoch * 1.4, x + w * 0.5, zeile - hoch * 2.3, x + w * 0.3, zeile - hoch * 1.6);
        q.quadraticBezierTo(x + w * 0.15, zeile - hoch * 0.6, x + w, zeile);
      } else if (art < 0.28) {
        q.cubicTo(x + w * 0.7, zeile - hoch * 0.9, x + w * 0.8, zeile + hoch * 1.3, x + w * 0.3, zeile + hoch * 0.9);
        q.quadraticBezierTo(x + w * 0.2, zeile + hoch * 0.4, x + w, zeile);
      } else {
        q.cubicTo(x + w * 0.35, zeile - hoch * z.zwischen(0.8, 1.3), x + w * 0.7, zeile - hoch, x + w * 0.62, zeile - hoch * 0.3);
        q.quadraticBezierTo(x + w * 0.7, zeile + hoch * 0.1, x + w, zeile);
      }
      x += w;
      if (z.naechste() < 0.14) {
        x += hoch * 0.7;
        q.moveTo(x, zeile);
      }
    }
    s.linie(q, const Color(0xE62A3350), hoch * 0.13);
  }

  double get _wandstaerke => math.min(b, h) * 0.075;

  /// Was innerhalb der Wände liegt.
  Rect get innen => alles.deflate(_wandstaerke);

  /// Die Öffnung der Einfassung [art]: Eimer und Dose sind oval, die Tasche hat runde Ecken, alles andere ist eckig.
  Path oeffnung(String art) => _eck(innen, innen.shortestSide * switch (art) { 'eimer' || 'dose' => 0.46, 'tasche' => 0.24, _ => 0 });

  /// Die Wände werfen Schatten nach innen.
  void wandschatten([String art = '']) {
    final loch = oeffnung(art), ring = Path()..fillType = PathFillType.evenOdd..addRect(alles)..addPath(loch, Offset.zero);
    c.save();
    c.clipPath(loch);
    c.drawPath(
      ring.shift(const Offset(1.4, 2)),
      Paint()
        ..color = const Color(0xB3060403)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, _wandstaerke * 0.36),
    );
    c.restore();
  }

  /// Wände ringsum: tiefer als die Fläche, mit Schatten nach innen.
  void fasse(String art) {
    final d = _wandstaerke, innen = this.innen;
    wandschatten(art);
    if (art == 'handschuhfach') return _handschuhfach();
    if (art == 'eimer' || art == 'dose') return _eimer(henkel: art == 'eimer');
    if (art == 'tasche') return _tasche();
    if (art == 'grube') {
      c.save();
      c.clipPath(Path()..fillType = PathFillType.evenOdd..addRect(alles)..addPath(s.klecks(innen.center, innen.width / 2 + d * 0.2, innen.height / 2 + d * 0.2, ecken: 30, unruhe: 0.04), Offset.zero));
      _erde(const Color(0xFF6B4A2C));
      c.restore();
      return;
    }
    final f = switch (art) {
      'koffer' => const Color(0xFF7A4A28),
      'kiste' => const Color(0xFF8A6A42),
      _ => const Color(0xFF6B4023),
    };
    void wand(Path p, double licht) {
      if (art == 'ofen') return _ofenwand(p, licht);
      if (art == 'kamin') {
        c.save();
        c.clipPath(p);
        _ziegel(p.getBounds(), ton(const Color(0xFF7A3E2C), licht));
        c.restore();
        s.linie(p, const Color(0xCC0A0504), 0.3);
        return;
      }
      c.save();
      c.clipPath(p);
      final r = p.getBounds();
      _brett(r, ton(f, licht), quer: r.width > r.height, dichte: 0.8);
      if (art == 'koffer') c.drawPath(p, Paint()..color = const Color(0x885A2E16));
      c.restore();
      s.linie(p, const Color(0x99100804), 0.25);
    }

    wand(vieleck([Offset.zero, Offset(b, 0), innen.topRight, innen.topLeft]), -0.32);
    wand(vieleck([Offset.zero, innen.topLeft, innen.bottomLeft, Offset(0, h)]), -0.22);
    wand(vieleck([Offset(b, 0), Offset(b, h), innen.bottomRight, innen.topRight]), 0.1);
    wand(vieleck([Offset(0, h), innen.bottomLeft, innen.bottomRight, Offset(b, h)]), 0.16);
    if (art == 'koffer') {
      for (final r in [Rect.fromLTWH(b * 0.24, 0, 2.6, h), Rect.fromLTWH(b * 0.76 - 2.6, 0, 2.6, h)]) {
        for (final y in [r.top, r.bottom - d]) {
          s.koerper(Path()..addRect(Rect.fromLTWH(r.left, y, r.width, d)), const Color(0xFF4A2814), h: 0.2);
          s.metall(eckPfad(Offset(r.center.dx, y + d / 2), 3.4, 1.6, 0.3), const Color(0xFFC79A3F), h: 0.2);
        }
      }
    }
    s.linie(Path()..addRect(innen), const Color(0x77FFE2B4), 0.2);
  }
}

/// Eine Platte aus hellem Marmor mit grauen Adern, so groß, dass man ihr Ende nicht sieht.
void maleMarmor(Stift s, Rect r) {
  final c = s.c, z = s.z;
  c
    ..save()
    ..clipRect(r)
    ..drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: const [Color(0xFFF1EEE9), Color(0xFFDCD7D0)]).createShader(r));
  for (var i = 0; i < 26; i++) {
    s.hauch(Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), z.zwischen(6, 17), i.isEven ? const Color(0x20FFFFFF) : const Color(0x187E8790));
  }
  void ader(Offset o, double w, double l, double dick, int tiefe) {
    final p = Path()..moveTo(o.dx, o.dy);
    var q = o, richtung = w;
    for (var i = 0; i < l; i++) {
      richtung += z.zwischen(-0.42, 0.42);
      final n = q + Offset.fromDirection(richtung, z.zwischen(3, 6)), k = q + Offset.fromDirection(richtung + z.zwischen(-0.5, 0.5), 2.4);
      p.quadraticBezierTo(k.dx, k.dy, n.dx, n.dy);
      q = n;
      if (tiefe > 0 && z.naechste() < 0.22) ader(q, richtung + z.zwischen(-1.2, 1.2), l * 0.4, dick * 0.5, tiefe - 1);
    }
    c
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = dick * 4..color = const Color(0x167A8088)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1))
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = dick..strokeCap = StrokeCap.round..color = const Color(0x4A6C727B));
  }

  for (var i = 0; i < 9; i++) {
    ader(Offset(r.left + r.width * z.naechste(), r.top - 2), 0.9 + z.zwischen(-0.4, 0.5), 22, z.zwischen(0.16, 0.42), 2);
  }
  c.restore();
}
