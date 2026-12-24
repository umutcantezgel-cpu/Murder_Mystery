import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart' show FigureLook, aussehenAus;
import '../../ui/widgets/portrait.dart';
import 'stift.dart';

/// Wer auf dem Bild am Tisch sitzt.
class Hochzeitsgast {
  const Hochzeitsgast(this.look, {required this.x, required this.auge, this.gross = 46, this.nach = '', this.iris = const Color(0xFF6B4A2C), this.links = false, this.steht = false, this.neigt = 0});

  final LookDef look;

  /// Mitte des Kopfs und Höhe der Augen im Bild.
  final double x, auge;

  /// Breite der Büste.
  final double gross;

  /// Zu wem der Blick geht. Leer: zu dem, was alle zum Lachen bringt.
  final String nach;
  final Color iris;

  /// Schaut nach links.
  final bool links;
  final bool steht;

  /// So weit legt sich der Kopf beim Lachen zur Seite, im Bogenmaß.
  final double neigt;

  Offset get augen => Offset(x + (links ? -0.7 : 0.7), auge);
}

/// „Alle lachen über“: eine Hochzeitstafel im Garten, in Öl, drei Meter zwanzig
/// lang und einen Meter hoch. Eine Einheit ist ein Zentimeter. Rechts von
/// [schnitt] hat jemand vierzig Zentimeter abgetrennt.
abstract final class Hochzeitsbild {
  static const breite = 320.0, hoehe = 100.0, schnitt = 280.0;

  /// Der Kopf des Hunds mit der Wurstkette, der Punkt, den acht Leute ansehen.
  static const hund = Offset(310.5, 83.5);

  static const gaeste = <String, Hochzeitsgast>{
    'vater': Hochzeitsgast(LookDef(coat: '#4b4136', skin: '#e6b696', hair: '#a9a29a', build: 'broad', gender: 'm', clothing: 'Brauner Anzug, helles Hemd', feature: 'Schnurrbart, gescheitelt'), x: 25, auge: 39, neigt: -0.09, iris: Color(0xFF6E7F8C)),
    'edda': Hochzeitsgast(LookDef(coat: '#3f7d58', skin: '#f0cbae', hair: '#7a4a24', outfit: 'dress', gender: 'w', clothing: 'Grünes Kleid', feature: 'langer Zopf, glatt rasiert'), x: 56, auge: 43, neigt: 0.07, iris: Color(0xFF5D7B3E)),
    'siebenhaar': Hochzeitsgast(LookDef(coat: '#6d6a86', skin: '#ecc6a6', hair: '#2b2220', build: 'slim', gender: 'm', clothing: 'Graublauer Anzug', feature: 'runde Brille, glatt rasiert, lockig'), x: 86, auge: 40.5, neigt: -0.06, iris: Color(0xFF4A3526)),
    'oma': Hochzeitsgast(LookDef(coat: '#7a5a78', skin: '#e9c3a8', hair: '#d9d4cc', hat: 'bun', build: 'small', outfit: 'dress', gender: 'w', clothing: 'Fliederfarbenes Kleid', feature: 'Brosche, ohne Brille'), x: 113, auge: 46, gross: 43, neigt: 0.1, iris: Color(0xFF7C94A6)),
    'renate': Hochzeitsgast(LookDef(coat: '#f2ece0', skin: '#f3d0b4', hair: '#a8622c', outfit: 'dress', gender: 'w', clothing: 'Weißes Kleid', feature: 'lange Haare'), x: 150, auge: 43, neigt: 0.05, iris: Color(0xFF3F6E8C)),
    'gisbert': Hochzeitsgast(LookDef(coat: '#26262e', skin: '#ecc4a2', hair: '#4a3020', build: 'tall', gender: 'm', clothing: 'Schwarzer Anzug, weißes Hemd, Fliege', feature: 'Einstecktuch, glatt rasiert, gescheitelt'), x: 180, auge: 40, nach: 'renate', neigt: -0.07, iris: Color(0xFF50602F), links: true),
    'schorsch': Hochzeitsgast(LookDef(coat: '#a33d2e', skin: '#e3a37f', hair: '#8a5a2e', hat: 'cap', headColor: '#5b5a4a', build: 'broad', gender: 'm', clothing: 'Rotes Hemd', feature: 'Vollbart, Hosenträger'), x: 210, auge: 29, iris: Color(0xFF5B3C22), steht: true),
    'kind': Hochzeitsgast(LookDef(coat: '#d9a53c', skin: '#f2cdb0', hair: '#d8a860', build: 'child', outfit: 'dress', gender: 'w', clothing: 'Gelbes Kleid', feature: 'zwei Zöpfe'), x: 235, auge: 55, gross: 38, neigt: 0.12, iris: Color(0xFF4F87A8)),
    'tante': Hochzeitsgast(LookDef(coat: '#2f6f7c', skin: '#d8a582', hair: '#5a3b2a', hat: 'cloche', headColor: '#c2566a', outfit: 'dress', gender: 'w', clothing: 'Blaugrünes Kleid', feature: 'Locken, ohne Brille'), x: 260, auge: 42.5, neigt: -0.08, iris: Color(0xFF5A3A1E)),
  };

  static const ansgar = Hochzeitsgast(LookDef(coat: '#3a62a8', skin: '#efc6a4', hair: '#b0713a', build: 'slim', gender: 'm', clothing: 'Blauer Anzug, weißes Hemd', feature: 'glatt rasiert, wuschelig'), x: 295, auge: 31, links: true, steht: true);

  static Offset ziel(String id) => switch (gaeste[id]?.nach) {
    final String n when n.isNotEmpty => gaeste[n]!.augen,
    _ => hund,
  };

  /// Winkel des Blicks, 0 nach rechts, im Uhrzeigersinn.
  static double winkel(String id) => (ziel(id) - gaeste[id]!.augen).direction;

  static void male(Canvas c) {
    final s = Stift(c, 5711);
    _garten(s);
    _girlande(s);
    _tor(s);
    _stuhl(s);
    for (final id in const ['vater', 'siebenhaar', 'schorsch', 'edda', 'oma', 'gisbert', 'tante', 'renate', 'kind']) {
      _gast(c, gaeste[id]!, winkel(id));
    }
    _ansgar(s);
    _tisch(s);
    _hund(s);
    _firnis(s);
  }

  // --- Garten ------------------------------------------------------------------------

  static void _tupfer(Stift s, Rect r, int n, List<Color> f, double b, double h, {double dreh = 0.5, double alpha = 0.8}) {
    final z = s.z, p = Paint();
    for (var i = 0; i < n; i++) {
      final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), k = z.zwischen(0.6, 1.4);
      s.c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(z.zwischen(-dreh, dreh));
      s.c.drawOval(Rect.fromCenter(center: Offset.zero, width: b * k, height: h * k), p..color = f[(z.naechste() * f.length).floor().clamp(0, f.length - 1)].withValues(alpha: alpha * z.zwischen(0.6, 1)));
      s.c.restore();
    }
  }

  static void _garten(Stift s) {
    const r = Rect.fromLTWH(-4, -4, 328, 108);
    s.c.drawRect(r, Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 62), const [Color(0xFF8FBBD0), Color(0xFFCFE0CF), Color(0xFFF0E3B4)], const [0, 0.55, 1]));
    // Ferne Hügel und Bäume.
    _tupfer(s, const Rect.fromLTRB(0, 20, 320, 34), 260, const [Color(0xFF9DBB9A), Color(0xFF86AA88), Color(0xFFB7C99F)], 9, 5);
    // Hecke.
    s.c.drawRect(const Rect.fromLTRB(-4, 34, 324, 70), Paint()..color = const Color(0xFF4F7A48));
    _tupfer(s, const Rect.fromLTRB(-2, 31, 322, 60), 1500, const [Color(0xFF5E8D4C), Color(0xFF3F6B3E), Color(0xFF7CA95A), Color(0xFF355C38), Color(0xFF9CBF63)], 3.6, 2.2, dreh: 1.4);
    // Fliederdolden in der Hecke.
    _tupfer(s, const Rect.fromLTRB(-2, 32, 300, 50), 150, const [Color(0xFFC9A9D6), Color(0xFFE7D3EC), Color(0xFFF7EEF4)], 1.9, 1.9, alpha: 0.9);
    // Stamm und Krone der Linde links.
    s.c.drawPath(
      Path()
        ..moveTo(1, 72)
        ..quadraticBezierTo(5, 40, 3, 0)
        ..lineTo(11, 0)
        ..quadraticBezierTo(11, 40, 16, 72)
        ..close(),
      Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(16, 0), const [Color(0xFF4E3A2A), Color(0xFF8A6A48), Color(0xFF57402E)], const [0, 0.55, 1]),
    );
    _tupfer(s, const Rect.fromLTRB(-4, -4, 120, 9), 520, const [Color(0xFF6E9E48), Color(0xFF8DBB55), Color(0xFF4F7F3E), Color(0xFFB6D36B)], 4.4, 2.6, dreh: 1.2);
    _tupfer(s, const Rect.fromLTRB(-4, 6, 60, 18), 240, const [Color(0xFF6E9E48), Color(0xFF8DBB55), Color(0xFF4F7F3E), Color(0xFFB6D36B)], 4, 2.4, dreh: 1.2);
    _tupfer(s, const Rect.fromLTRB(100, -5, 324, 3), 420, const [Color(0xFF6E9E48), Color(0xFF9CC65E), Color(0xFF4F7F3E)], 4, 2.2, dreh: 1.2);
    // Wiese.
    s.c.drawRect(const Rect.fromLTRB(-4, 66, 324, 104), Paint()..shader = ui.Gradient.linear(const Offset(0, 66), const Offset(0, 100), const [Color(0xFF86A84E), Color(0xFF5F8A3C)]));
    _tupfer(s, const Rect.fromLTRB(-2, 68, 322, 101), 1300, const [Color(0xFF9CBE5A), Color(0xFF6D9A43), Color(0xFF517C36), Color(0xFFC3D372)], 3.4, 0.9, dreh: 0.35);
    _tupfer(s, const Rect.fromLTRB(-2, 90, 322, 100), 60, const [Color(0xFFFFFFFF), Color(0xFFF5DE73)], 0.9, 0.9);
  }

  static void _girlande(Stift s) {
    const boegen = [(Offset(8, 6), Offset(78, 27), Offset(150, 5)), (Offset(150, 5), Offset(228, 27), Offset(317, 4))];
    const farben = [Color(0xFFE58A4A), Color(0xFFF2CB5B), Color(0xFFD9606A), Color(0xFF7FB3C9), Color(0xFFF4EBD6)];
    var n = 0;
    for (final (a, m, b) in boegen) {
      s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(m.dx, m.dy, b.dx, b.dy), const Color(0xFF4A4334), 0.4);
      for (var i = 1; i < 9; i++) {
        final t = i / 9, o = a * ((1 - t) * (1 - t)) + m * (2 * t * (1 - t)) + b * (t * t), f = farben[n++ % 5], u = o.translate(0, 3.6);
        s.c.drawOval(Rect.fromCenter(center: u, width: 6, height: 6.6), Paint()..shader = ui.Gradient.radial(u.translate(-0.8, -0.8), 4.4, [ton(f, 0.5), f, ton(f, -0.25)], const [0, 0.5, 1]));
        for (final d in const [-1.6, 0.0, 1.6]) {
          s.c.drawArc(Rect.fromCenter(center: u, width: d.abs() * 2 + 0.2, height: 6.4), d < 0 ? 1.57 : -1.57, 3.14, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = ton(f, -0.35).withValues(alpha: 0.6));
        }
        s.kreis(o.translate(0, 0.3), 0.7, const Color(0xFF4A4334));
      }
    }
  }

  /// Das weiße Gartentor steht offen.
  static void _tor(Stift s) {
    for (final x in const [299.0, 316.0]) {
      s.koerper(eckPfad(Offset(x, 51), 2.6, 37, 0.4), const Color(0xFFF0ECE0), h: 0.6);
      s.koerper(kreisPfad(Offset(x, 31.4), 1.9), const Color(0xFFF7F3E8), h: 0.4);
    }
    // Der Weg dahinter liegt in der Sonne.
    s.c.drawPath(vieleck(const [Offset(301, 46), Offset(314.6, 46), Offset(314.6, 70), Offset(301, 70)]), Paint()..shader = ui.Gradient.linear(const Offset(308, 44), const Offset(308, 70), const [Color(0xFFF7EBBE), Color(0xFFD9C98A)]));
    for (var i = 0; i < 4; i++) {
      s.koerper(vieleck([Offset(315.4 + i * 1.5, 38.0 + i * 0.6), Offset(316.3 + i * 1.5, 38.4 + i * 0.6), Offset(316.3 + i * 1.5, 67 + i * 0.9), Offset(315.4 + i * 1.5, 66.6 + i * 0.9)]), const Color(0xFFF4F0E4), h: 0.2);
    }
  }

  /// Der zehnte Stuhl ist leer.
  static void _stuhl(Stift s) {
    const f = Color(0xFF8A5E38);
    for (final x in const [273.4, 285.6]) {
      s.koerper(eckPfad(Offset(x, 60), 1.5, 24, 0.5), f, h: 0.5);
    }
    for (final y in const [50.5, 55.5]) {
      s.koerper(eckPfad(Offset(279.5, y), 12.6, 2.4, 0.8), f, h: 0.4);
    }
  }

  // --- Leute -------------------------------------------------------------------------

  static void _gast(Canvas c, Hochzeitsgast g, double winkel) {
    const lachen = Miene(hoch: 0.8, aussen: 0.5, weite: 0.94, unterlid: 0.55, winkel: 1.1, breite: 1.24, offen: 0.62, roete: 0.75);
    final still = Miene(hoch: 0.35, aussen: 0.3, weite: 0.98, unterlid: 0.4, winkel: 1, breite: 1.12, offen: 0.12, roete: 0.7, blick: Offset(math.cos(winkel).abs() * 0.8, math.sin(winkel) * 0.8));
    final m = g.nach.isEmpty && !identical(g, ansgar) ? lachen.mit(blick: Offset(math.cos(winkel).abs() * 1.0, math.sin(winkel) * 1.35)) : (identical(g, ansgar) ? lachen.mit(offen: 0.78, blick: const Offset(0.5, 0.1)) : still);
    if (g.steht) _rumpf(c, g);
    const px = 300.0;
    final p = PortraitPainter(look: g.look, background: false, fein: true, miene: m);
    final nachRechts = aussehenAus(FigureLook.fromLook(g.look)).variante.isEven;
    c
      ..save()
      ..translate(g.x, g.auge)
      ..rotate(g.neigt)
      ..translate(0, -p.augenhoehe(px) * g.gross)
      ..scale((nachRechts == g.links ? -1 : 1) * g.gross / px, g.gross / px)
      ..translate(-px / 2, 0);
    p.paint(c, const Size.square(px));
    c.restore();
    if (g.nach.isEmpty) _lachen(c, g);
  }

  /// Der Mund steht so weit offen, wie es kein Bildnis im Spiel sonst tut.
  static void _lachen(Canvas c, Hochzeitsgast g) {
    final kind = g.look.build == 'child', k = g.gross / 100 * (kind || g.look.build == 'small' ? 0.98 : 1.09);
    c
      ..save()
      ..translate(g.x, g.auge)
      ..rotate(g.neigt)
      ..translate((g.links ? -1.5 : 1.5) * k, (kind ? 9.7 : 13.4) * k)
      ..scale(k * (kind ? 0.8 : (g.look.gender == 'w' ? 0.94 : 1.06)));
    final mund = Path()
      ..moveTo(-7, -2.2)
      ..quadraticBezierTo(0, 0.4, 7, -2.2)
      ..cubicTo(6.6, 3.6, 3.4, 6.4, 0, 6.4)
      ..cubicTo(-3.4, 6.4, -6.6, 3.6, -7, -2.2)
      ..close();
    c
      ..drawPath(mund, Paint()..color = const Color(0xFF54201C))
      ..save()
      ..clipPath(mund)
      ..drawOval(Rect.fromCenter(center: const Offset(0, 6), width: 8.4, height: 5), Paint()..color = const Color(0xFFD9766C))
      ..drawPath(
        Path()
          ..moveTo(-7, -3)
          ..lineTo(7, -3)
          ..lineTo(6.2, -0.2)
          ..quadraticBezierTo(0, 2.6, -6.2, -0.2)
          ..close(),
        Paint()..color = const Color(0xFFFBF6EA),
      );
    // Dem Kind fehlt vorn ein Zahn.
    if (kind) c.drawRect(const Rect.fromLTRB(0.4, -2, 2.8, 1.6), Paint()..color = const Color(0xFF54201C));
    c.restore();
    final lippe = g.look.gender == 'w' && !kind ? const Color(0xFFB54A48) : const Color(0xFF9A5A44);
    c.drawPath(mund, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.85..strokeJoin = StrokeJoin.round..color = lippe);
    // Lachfalten bis ans Kinn.
    for (final x in const [-1.0, 1.0]) {
      c.drawPath(Path()..moveTo(x * 6.6, -5.6)..quadraticBezierTo(x * 9.6, -3, x * 8.8, 1.6), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..strokeCap = StrokeCap.round..color = const Color(0x88904C38));
    }
    c.restore();
  }

  static void _rumpf(Canvas c, Hochzeitsgast g) {
    final f = Color(0xFF000000 | int.parse(g.look.coat.substring(1), radix: 16)), b = g.gross * 0.36, u = g.auge + g.gross * 0.56;
    c.drawRect(Rect.fromLTRB(g.x - b, u - 3, g.x + b, 74), Paint()..shader = ui.Gradient.linear(Offset(g.x - b, 0), Offset(g.x + b, 0), [ton(f, -0.18), ton(f, -0.3), ton(f, -0.5)], const [0, 0.5, 1]));
  }

  static void _ansgar(Stift s) {
    const blau = Color(0xFF3A62A8), hose = Color(0xFF2C3A5C);
    // Hosenbeine und Schuhe.
    for (final (x, d) in const [(290.6, 0.0), (299.4, 1.2)]) {
      s.koerper(vieleck([Offset(x - 3.6, 70), Offset(x + 3.6, 70), Offset(x + 2.8 + d, 93), Offset(x - 2.8 + d, 93)]), hose, h: 0.5);
      s.koerper(ovalPfad(Offset(x - 1.4 + d, 93.6), 9, 3.2), const Color(0xFF2A211C), h: 0.4);
    }
    final jacke = Path()
      ..moveTo(281.5, 55)
      ..lineTo(308.5, 55)
      ..quadraticBezierTo(309, 66, 306.5, 77)
      ..lineTo(284, 77)
      ..quadraticBezierTo(281, 66, 281.5, 55)
      ..close();
    s.koerper(jacke, ton(blau, -0.24), h: 0.3, glanz: 0.06, kante: 0);
    s.linie(Path()..moveTo(295, 58)..lineTo(295.4, 77), ton(blau, -0.55), 0.4);
    _gast(s.c, ansgar, 0);
    // Rechts hängt der Arm, links hebt er die Karte mit der Rede. Der Ellbogen ragt ins Bild der anderen.
    s.c.drawPath(
      Path()
        ..moveTo(307, 57)
        ..quadraticBezierTo(311.5, 64, 309, 75)
        ..lineTo(304.8, 74.6)
        ..quadraticBezierTo(306, 66, 303, 59)
        ..close(),
      Paint()..shader = ui.Gradient.linear(const Offset(303, 60), const Offset(311, 64), [blau, ton(blau, -0.4)]),
    );
    s.koerper(ovalPfad(const Offset(306.8, 76.4), 4.2, 4.8), const Color(0xFFEFC6A4), h: 0.2, kante: 0.1);
    final arm = Path()
      ..moveTo(284.5, 55)
      ..quadraticBezierTo(277.6, 58, 275.2, 64.4)
      ..quadraticBezierTo(275.6, 67.4, 278.6, 67)
      ..lineTo(284.4, 55.6 + 0.6)
      ..lineTo(281.6, 49.6)
      ..lineTo(277.4, 51.4)
      ..close();
    s.koerper(arm, ton(blau, 0.06), h: 0.7);
    s.koerper(eckPfad(const Offset(279.6, 50.2), 5, 1.8, 0.4), const Color(0xFFF5F0E4), h: 0.2);
    s.koerper(ovalPfad(const Offset(279.4, 47.4), 4.4, 5), const Color(0xFFEFC6A4), h: 0.2, kante: 0.1);
    s.papier(gedreht(eckPfad(Offset.zero, 9.6, 6.6, 0.2), -0.16, const Offset(283.4, 43)), const Color(0xFFF8F1DE), h: 0.5, fasern: 0);
    s.c.save();
    s.c
      ..translate(283.4, 43)
      ..rotate(-0.16);
    s.schrift(const Rect.fromLTRB(-3.9, -2.4, 3.9, 2.2), 4, const Color(0xB33A4F8A), breite: 0.18);
    s.c.restore();
  }

  // --- Tisch -------------------------------------------------------------------------

  static void _tisch(Stift s) {
    const tuch = Color(0xFFF6F1E4);
    final platte = vieleck(const [Offset(7, 65), Offset(287, 65), Offset(290, 73), Offset(3, 73)]);
    s.c.drawPath(platte, Paint()..shader = ui.Gradient.linear(const Offset(0, 65), const Offset(0, 73), const [Color(0xFFE3DFD6), Color(0xFFFBF7EC)]));
    // Das Tuch fällt in Falten.
    final vorn = Path()..moveTo(3, 73)..lineTo(290, 73)..lineTo(291, 90);
    for (var x = 291.0; x > 2; x -= 9) {
      vorn.quadraticBezierTo(x - 4.5, 92.6 + (x ~/ 9).isEven.toString().length * 0.2, x - 9, 90);
    }
    vorn.close();
    s.schatten(vorn, h: 1.6, staerke: 0.35);
    s.c
      ..drawPath(vorn, Paint()..color = tuch)
      ..save()
      ..clipPath(vorn);
    for (var x = 4.0; x < 292; x += 9) {
      s.c.drawRect(Rect.fromLTRB(x, 72, x + 9, 94), Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + 9, 0), const [Color(0x00FFFFFF), Color(0x24788CAA), Color(0x4A6B7E9E), Color(0x10FFFFFF)], const [0, 0.45, 0.78, 1]));
    }
    s.c.drawRect(const Rect.fromLTRB(0, 73, 294, 75.4), Paint()..shader = ui.Gradient.linear(const Offset(0, 73), const Offset(0, 75.4), const [Color(0x33617493), Color(0x00617493)]));
    // Ein Schatten liegt auf dem Tuch: ein Arm mit einer Karte. Wer ihn wirft, sieht man erst rechts vom Schnitt.
    s.c.drawPath(
      Path()
        ..moveTo(296, 77)
        ..lineTo(272, 76)
        ..lineTo(268.5, 79)
        ..lineTo(259, 75.6)
        ..lineTo(256.4, 81.2)
        ..lineTo(266.6, 84.6)
        ..lineTo(270, 82.4)
        ..lineTo(277, 85)
        ..lineTo(275, 93)
        ..lineTo(296, 93)
        ..close(),
      Paint()
        ..color = const Color(0x665A6C92)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
    );
    s.c.restore();
    // Zehn Gedecke.
    for (final (i, x) in const [24.0, 53.0, 84.0, 111.0, 151.0, 180.0, 210.0, 236.0, 259.0, 279.6].indexed) {
      s.koerper(ovalPfad(Offset(x, 69.6), 12, 3.8), const Color(0xFFFDFBF4), h: 0.4);
      s.linie(ovalPfad(Offset(x, 69.4), 8.4, 2.4), const Color(0x885E86A8), 0.22);
      if (i < 9 && i.isEven) s.koerper(vieleck([Offset(x - 2.6, 69.8), Offset(x + 1.8, 70.2), Offset(x + 0.6, 67.2)]), const Color(0xFFE8C98A), h: 0.2);
      final g = Offset(x + 8.4, 67.6);
      s.glas(vieleck([g.translate(-1.5, -4.4), g.translate(1.5, -4.4), g.translate(1.1, 1.6), g.translate(-1.1, 1.6)]), const Color(0xFFEAD27A), h: 0.3, dichte: 0.5);
    }
    // Schorschs Platte ist leer bis auf die Petersilie.
    s.metall(ovalPfad(const Offset(222, 71), 17, 3.6), const Color(0xFFB9BDC2), h: 0.4);
    for (final o in const [Offset(217, 70.6), Offset(219.4, 71.6), Offset(228, 70.4)]) {
      s.hauch(o, 1.5, const Color(0xFF4F8A3C));
    }
    // Limonade und Flieder.
    s.glas(Path()..addRRect(RRect.fromLTRBR(94, 55, 101, 71, const Radius.circular(1.8))), const Color(0xFFF0CF55), h: 0.6, dichte: 0.75);
    s.linie(Path()..moveTo(101, 58)..quadraticBezierTo(105, 61, 101, 66), const Color(0xCCF7F3E0), 0.9);
    s.koerper(vieleck(const [Offset(162.4, 62), Offset(168.6, 62), Offset(167.6, 71), Offset(163.4, 71)]), const Color(0xFF5E86A8), h: 0.5);
    _tupfer(s, const Rect.fromLTRB(159, 53.5, 172, 62), 46, const [Color(0xFFB48CC8), Color(0xFFDCC2E6), Color(0xFFF4EAF6), Color(0xFF6D9A43)], 2.2, 2, alpha: 1);
    _torte(s);
  }

  /// Drei Stockwerke, und im mittleren steckt ein Zipfel vom Schleier.
  static void _torte(Stift s) {
    const m = 130.5;
    for (final (y, b, h) in const [(68.0, 21.0, 8.0), (60.4, 15.0, 7.4), (53.4, 9.4, 6.6)]) {
      final p = Path()
        ..moveTo(m - b / 2, y - h)
        ..lineTo(m - b / 2, y)
        ..quadraticBezierTo(m, y + 2.6, m + b / 2, y)
        ..lineTo(m + b / 2, y - h)
        ..close();
      s
        ..koerper(p, const Color(0xFFFBF1DE), h: 0.6)
        ..koerper(ovalPfad(Offset(m, y - h), b, 2.6), const Color(0xFFFFFAEE), h: 0);
      for (var i = 0; i < b ~/ 2; i++) {
        final x = m - b / 2 + 1 + i * 2.0, t = (x - m) / (b / 2);
        s.kreis(Offset(x, y + 1.5 * (1 - t * t)), 0.95, i.isEven ? const Color(0xFFF2B8B4) : const Color(0xFFFFFFFF));
      }
    }
    for (final (x, y) in const [(-2.0, 45.6), (0.4, 44.8), (2.4, 45.8)]) {
      s.kreis(Offset(m + x, y), 1.5, const Color(0xFFD9606A));
      s.kreis(Offset(m + x - 0.4, y - 0.4), 0.5, const Color(0xFFF3B0AE));
    }
    // Der Schleier: von Renates Haar in die Torte.
    final v = Path()
      ..moveTo(144, 27)
      ..cubicTo(136, 34, 141, 46, 134, 55)
      ..cubicTo(133.4, 58, 135, 59.6, 137.4, 59)
      ..cubicTo(142, 56, 143, 50, 146, 45)
      ..cubicTo(146, 38, 147, 32, 152, 25.6)
      ..close();
    s.c
      ..drawPath(v, Paint()..shader = ui.Gradient.linear(const Offset(148, 27), const Offset(135, 59), const [Color(0xAAFFFFFF), Color(0x77FFFFFF), Color(0xDDFFFFFF)], const [0, 0.5, 1]))
      ..drawPath(v, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0xCCFFFFFF));
    for (var i = 0; i < 5; i++) {
      s.kreis(Offset(145 + i * 2.2, 25.6 - math.sin(i / 4 * math.pi) * 1.5), 1.2, i.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFF2C8CC));
    }
  }

  // --- Der Hund ----------------------------------------------------------------------

  static void _wurst(Stift s, Offset m, double w) {
    s.koerper(gedreht(eckPfad(Offset.zero, 6.4, 2.9, 1.45), w, m), const Color(0xFFB5573A), h: 0.4, glanz: 0.35);
  }

  static void _hund(Stift s) {
    const fell = Color(0xFFF4EBDC), fleck = Color(0xFF8A5530);
    // Die Kette kommt unter dem Tuch hervor. Der erste Zipfel liegt noch links vom Schnitt.
    for (final (x, y, w) in const [(279.4, 95.8, 0.1), (286.4, 96.4, -0.05), (293.2, 95.6, -0.2), (299.6, 93.2, -0.45), (304.6, 89.4, -0.75)]) {
      _wurst(s, Offset(x, y), w);
    }
    s.schatten(ovalPfad(const Offset(306, 97), 20, 2.4), h: 0.6, staerke: 0.4);
    s.c.save();
    s.c.translate(0, 0.6);
    // Er rennt nach rechts und schaut sich im Rennen um.
    for (final (a, b, d) in const [(Offset(301, 88), Offset(295.6, 94.6), 2.3), (Offset(302.6, 89), Offset(299.4, 96), 2.4), (Offset(311, 90), Offset(317.6, 94.6), 2.2), (Offset(309.4, 90.4), Offset(313.6, 96.4), 2.3)]) {
      s.linie(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy), ton(fell, -0.12), d);
    }
    s.linie(Path()..moveTo(299.4, 86)..quadraticBezierTo(294, 84, 294.6, 78.6), ton(fell, -0.05), 1.6);
    s.koerper(ovalPfad(const Offset(305.6, 88.4), 15.4, 7.2), fell, h: 0.4);
    s.hauch(const Offset(302.4, 87), 3.6, fleck);
    s.hauch(const Offset(303.6, 86.4), 2.6, fleck);
    const k = hund;
    s.koerper(ovalPfad(k.translate(0.4, 0), 8.6, 7.8), fell, h: 0.4);
    // Schnauze nach links, mit der ersten Wurst.
    s.koerper(ovalPfad(k.translate(-3.6, 1.8), 5.4, 3.8), ton(fell, 0.1), h: 0.2);
    s.koerper(ovalPfad(k.translate(-6, 0.9), 1.7, 1.4), const Color(0xFF2A1F1A), h: 0.1);
    _wurst(s, k.translate(-3.6, 4.6), 0.3);
    s.koerper(Path()..moveTo(k.dx + 0.6, k.dy - 3.6)..quadraticBezierTo(k.dx + 2, k.dy - 8.4, k.dx + 5.8, k.dy - 6.2)..quadraticBezierTo(k.dx + 5.2, k.dy - 2.4, k.dx + 3.4, k.dy - 1.4)..close(), fleck, h: 0.3);
    s.koerper(Path()..moveTo(k.dx - 1.4, k.dy - 3.4)..quadraticBezierTo(k.dx - 2.6, k.dy - 8, k.dx - 4.8, k.dy - 7.6)..quadraticBezierTo(k.dx - 5, k.dy - 4, k.dx - 3, k.dy - 1.8)..close(), fleck, h: 0.3);
    for (final x in const [-1.9, 1.5]) {
      s.kreis(k.translate(x, -0.6), 0.95, const Color(0xFF221814));
      s.kreis(k.translate(x - 0.3, -0.9), 0.3, const Color(0xFFFFFFFF));
    }
    s.c.restore();
  }

  // --- Oberfläche --------------------------------------------------------------------

  /// Pinselzüge, Leinwand und alter Firnis über allem.
  static void _firnis(Stift s) {
    final z = s.z;
    for (var i = 0; i < 2600; i++) {
      final o = Offset(z.zwischen(0, breite), z.zwischen(0, hoehe)), w = math.sin(o.dx / 37) * 0.6 + math.cos(o.dy / 19) * 0.5 + z.zwischen(-0.4, 0.4), l = z.zwischen(1.6, 5);
      s.c.drawLine(o, o + Offset(math.cos(w), math.sin(w)) * l, Paint()..strokeWidth = z.zwischen(0.3, 1)..strokeCap = StrokeCap.round..color = (i.isEven ? const Color(0xFFFFFFFF) : const Color(0xFF2A1A08)).withValues(alpha: i.isEven ? 0.07 : 0.045));
    }
    final faden = Paint()..strokeWidth = 0.16..color = const Color(0x12201408);
    for (var x = 0.0; x < breite; x += 0.8) {
      s.c.drawLine(Offset(x, 0), Offset(x, hoehe), faden);
    }
    for (var y = 0.0; y < hoehe; y += 0.8) {
      s.c.drawLine(Offset(0, y), Offset(breite, y), faden);
    }
    s.c.drawRect(const Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0x14C08A30));
  }
}
