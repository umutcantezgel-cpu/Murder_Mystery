import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'mime.dart';
import 'stift.dart';

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Hinter dem Tisch steht jemand und grinst, davor liegt die Reihe auf dem Blech, und ganz vorn liegt eine Serviette.
class Krapfenplan {
  Krapfenplan(Rect frei, this.g, int zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final eng = g.height < g.width * 1.6;
      tisch = frei.top + (g.height - frei.top) * (eng ? 0.37 : 0.355);
      blech = Rect.fromCenter(center: Offset(g.width / 2, tisch + 9.4), width: math.min(g.width - 3, 13.0 * zahl + 3), height: 13);
      serviette = Offset(g.width / 2, tisch + (g.height * 0.79 - tisch) * 0.67);
      breit = math.min(44, frei.width * 0.68);
      wer = g.width / 2;
      gross = math.min(24, (g.height * 0.79 - serviette.dy) * 1.7);
    } else {
      // Links unten stehen Meldungen, darum spielt alles rechts.
      tisch = g.height * 0.43;
      blech = Rect.fromCenter(center: Offset(g.width * 0.725, tisch + 7.6), width: math.min(g.width * 0.52, 12.6 * zahl + 3), height: 12);
      serviette = Offset(g.width * 0.7, (blech.bottom + g.height) / 2 - 0.4);
      breit = math.min(40, tisch * 1.0);
      wer = g.width * 0.725;
      gross = math.min(26, (g.height - blech.bottom) * 0.92);
    }
    weite = (blech.width - 2) / zahl;
    klein = math.min(weite * 0.92, 11.4);
  }

  final Size g;
  late final bool hoch;

  /// Hinterkante des Tisches.
  late final double tisch;
  late final Rect blech;
  late final Offset serviette;

  /// So breit ist die Person, und da steht sie.
  late final double breit, wer;

  /// Größe eines Krapfens in der Reihe und vor einem.
  late final double klein, gross, weite;

  Offset platz(int i) => Offset(blech.left + 1 + weite * (i + 0.5), blech.center.dy + 1.6);

  /// Quer stehen Meldungen links unten.
  static double teil(Size g) => 0.44;
}

abstract final class Krapfenmaler {
  static const teig = Color(0xFFC9803A), hell = Color(0xFFF1CF93), krume = Color(0xFFF6E2B4), mus = Color(0xFF8A3A6E), senf = Color(0xFFE8BE1E);

  /// Ein Krapfen um den Ursprung, zehn breit.
  static void _einer(Canvas c, String art) {
    final s = Stift(c, 1411), leib = _leib();
    s.koerper(leib, teig, h: 0, glanz: 0.28, tief: 0.34);
    // Der helle Ring, an dem man guten Teig erkennt.
    c
      ..save()
      ..clipPath(leib)
      ..drawPath(
        Path()
          ..moveTo(-6, 0.5)
          ..quadraticBezierTo(0, 2.5, 6, 0.5)
          ..lineTo(6, 1.7)
          ..quadraticBezierTo(0, 3.7, -6, 1.7)
          ..close(),
        Paint()..color = hell.withValues(alpha: 0.85),
      );
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(s.z.zwischen(-5, 5), s.z.zwischen(-3.6, 3.8)), s.z.zwischen(0.08, 0.26), Paint()..color = i.isEven ? const Color(0x226A3410) : const Color(0x1AFFE8B8));
    }
    c.restore();
    Path guss([double tropft = 0.9]) {
      final p = Path()..moveTo(-4.5, -0.5);
      for (var i = 0; i < 6; i++) {
        final a = -4.5 + 1.5 * i, y = 0.5 + 0.9 * math.sqrt(math.max(0, 1 - math.pow((a + 0.75) / 5, 2)));
        p.quadraticBezierTo(a + 0.75, y + (i.isEven ? tropft : 0.1), a + 1.5, i == 5 ? -0.5 : y - 0.3);
      }
      return p
        ..cubicTo(4.6, -2.8, 2.6, -3.9, 0, -3.9)
        ..cubicTo(-2.6, -3.9, -4.6, -2.8, -4.5, -0.5)
        ..close();
    }

    void glanz() => c.drawPath(
      Path()
        ..moveTo(-3.2, -1.6)
        ..quadraticBezierTo(-2.6, -3, -0.6, -3.3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.42
        ..color = const Color(0x99FFFFFF),
    );
    switch (art) {
      case 'zucker':
        c
          ..save()
          ..clipPath(leib);
        for (var i = 0; i < 340; i++) {
          final o = Offset(s.z.zwischen(-5, 5), s.z.zwischen(-4, 2.6));
          c.drawRect(Rect.fromCenter(center: o, width: s.z.zwischen(0.1, 0.24), height: s.z.zwischen(0.1, 0.24)), Paint()..color = Color.fromRGBO(255, 255, 255, s.z.zwischen(0.45, 1) * (o.dy > 0.6 ? 0.5 : 1)));
        }
        c.restore();
      case 'glasur':
        s.koerper(guss(), const Color(0xFFF7F2EC), h: 0.15, glanz: 0.3, tief: 0.1);
        glanz();
      case 'schoko':
        s.koerper(guss(), const Color(0xFF4A2A1C), h: 0.15, glanz: 0.3);
        glanz();
      case 'streusel':
        s.koerper(guss(), const Color(0xFFF2A7C3), h: 0.15, glanz: 0.25, tief: 0.1);
        c
          ..save()
          ..clipPath(guss(0.4));
        for (var i = 0; i < 46; i++) {
          final o = Offset(s.z.zwischen(-4.4, 4.4), s.z.zwischen(-3.6, 0.8)), w = s.z.zwischen(0, math.pi);
          s.strich(o, o + Offset.fromDirection(w, 0.62), const [Color(0xFF3FA7D6), Color(0xFFFFD23F), Color(0xFF59C96B), Color(0xFFFF7A3D), Color(0xFF7B5BD6)][i % 5], 0.26);
        }
        c.restore();
      case 'kokos':
        s.koerper(guss(), const Color(0xFFFBF6EA), h: 0.15, glanz: 0.1, tief: 0.08);
        for (var i = 0; i < 80; i++) {
          final w = s.z.zwischen(0, 2 * math.pi), r = math.sqrt(s.z.zwischen(0, 1)), o = Offset(4.3 * r * math.cos(w), -1.6 + 2.1 * r * math.sin(w));
          s.strich(o, o + Offset.fromDirection(s.z.zwischen(0, math.pi), 0.8), i % 3 == 0 ? const Color(0xFFE4D8BC) : const Color(0xFFFFFFFF), 0.2);
        }
      case 'kirsche':
        // Ein Tupfer Sahne und obendrauf die Kirsche, dunkel wie Pflaumen.
        for (final (x, y, b) in const [(0.0, -3.3, 4.6), (0.0, -4.2, 3.4), (0.0, -5.0, 2.2)]) {
          s.koerper(ovalPfad(Offset(x, y), b, 1.7), const Color(0xFFFDF7EA), h: 0.12, glanz: 0.1, tief: 0.1);
        }
        s
          ..linie(Path()
            ..moveTo(0.1, -7)
            ..quadraticBezierTo(0.6, -8.6, 1.8, -9), const Color(0xFF5A7A32), 0.24)
          ..koerper(kreisPfad(const Offset(0, -6.2), 1.25), const Color(0xFF7A2A5A), h: 0.2, glanz: 0.5)
          ..kreis(const Offset(-0.4, -6.6), 0.26, const Color(0xCCFFFFFF));
      default:
        glanz();
    }
  }

  static Path _leib() => Path()
    ..moveTo(-5, 0.2)
    ..cubicTo(-5, -2.8, -2.8, -4.1, 0, -4.1)
    ..cubicTo(2.8, -4.1, 5, -2.8, 5, 0.2)
    ..cubicTo(5, 2.9, 2.9, 4.2, 0, 4.2)
    ..cubicTo(-2.9, 4.2, -5, 2.9, -5, 0.2)
    ..close();

  static const rand = Rect.fromLTRB(-6, -10, 6, 5);
  static ui.Image bild(String art, double dichte) => rastere(rand.size * dichte, (c) {
    c
      ..scale(dichte)
      ..translate(-rand.left, -rand.top);
    _einer(c, art);
  });

  /// Was die Zähne schon mitgenommen haben, von rechts nach links.
  static Iterable<(Offset, double)> _biss(int n) sync* {
    for (var k = 0; k < n; k++) {
      final x = 5.4 - k * 3.6;
      yield* [(Offset(x, -2.6), 2.4), (Offset(x - 0.7, 0.2), 2.3), (Offset(x, 2.9), 2.4), (Offset(x + 3, 0), 4.6)];
    }
  }

  /// Ein Krapfen bei [o], [g] breit. [bisse] fehlen schon, und dann sieht man, was darin ist.
  static void krapfen(Canvas c, ui.Image bild, Offset o, double g, {int bisse = 0, bool scharf = false, double druck = 0, double schatten = 1, double deckt = 1}) {
    final k = g / 10;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k * (1 + 0.05 * druck), k * (1 - 0.07 * druck));
    if (schatten > 0) {
      c.drawOval(Rect.fromCenter(center: Offset(0.3, 3.8 + 1.4 * (1 - schatten)), width: 10.4, height: 2.6), Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5)
        ..color = Color.fromRGBO(30, 14, 6, 0.4 * schatten * deckt));
    }
    final ganzes = Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), fein = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, deckt);
    if (bisse <= 0) {
      c
        ..drawImageRect(bild, ganzes, rand, fein)
        ..restore();
      return;
    }
    final leer = Paint()..blendMode = BlendMode.clear, x = 5.4 - (bisse - 1) * 3.6;
    // Innen: helle Krume und in der Mitte die Füllung.
    c
      ..saveLayer(rand, Paint())
      ..drawPath(_leib(), Paint()..shader = ui.Gradient.radial(Offset.zero, 6, const [krume, Color(0xFFE3B877)]))
      ..save()
      ..clipPath(_leib());
    final f = scharf ? senf : mus, z = MaterialZufall(1412 + bisse);
    for (var i = 0; i < 30; i++) {
      c.drawCircle(Offset(x + z.zwischen(-3.6, 0), z.zwischen(-3.4, 3.4)), z.zwischen(0.1, 0.3), Paint()..color = const Color(0x44A8702E));
    }
    c.drawPath(
      Path()
        ..moveTo(x - 4.2, -0.6)
        ..cubicTo(x - 3.6, -2.1, x - 1.6, -2, x + 0.4, -1.5)
        ..lineTo(x + 0.4, 1.9)
        ..cubicTo(x - 1.4, 2.3, x - 3.7, 2.1, x - 4.2, -0.6)
        ..close(),
      Paint()..color = f,
    );
    c.drawOval(Rect.fromCenter(center: Offset(x - 2.1, -0.5), width: 1.6, height: 0.6), Paint()..color = const Color(0x66FFFFFF));
    for (final (m, r) in _biss(bisse)) {
      c.drawCircle(m + const Offset(1.5, 0), r - 0.5, leer);
    }
    c
      ..restore()
      ..restore()
      ..saveLayer(rand, Paint())
      ..drawImageRect(bild, ganzes, rand, fein);
    for (final (m, r) in _biss(bisse)) {
      c.drawCircle(m, r, leer);
    }
    c.restore();
    if (scharf) {
      // Er quillt heraus.
      c
        ..drawPath(
          Path()
            ..moveTo(x - 1.6, 0.6)
            ..quadraticBezierTo(x - 0.4, 1.2, x - 0.8, 3.2)
            ..quadraticBezierTo(x - 1.1, 4.6, x - 1.9, 3.4)
            ..quadraticBezierTo(x - 2.4, 1.8, x - 1.6, 0.6)
            ..close(),
          Paint()..color = senf,
        )
        ..drawCircle(Offset(x - 1.4, 3), 0.24, Paint()..color = const Color(0x99FFFFFF));
    }
    c.restore();
  }

  static void kruemel(Canvas c, Offset o, double g, int wieviel, {double seit = 9}) {
    final z = MaterialZufall(1413), k = g / 10;
    for (var i = 0; i < wieviel; i++) {
      final hin = Offset(z.zwischen(-6.4, 6.4), z.zwischen(1.6, 6.2)) * k, u = math.min(1.0, seit * 2.6), r = z.zwischen(0.06, 0.24) * k * (i % 7 == 0 ? 1.5 : 1);
      c.drawCircle(o + Offset(hin.dx * u, hin.dy * u - 4 * k * math.sin(u * math.pi) * (1 - i / wieviel)), r, Paint()..color = [teig, hell, krume, const Color(0xFFFFFFFF)][i % 4]);
    }
  }

  // -------------------------------------------------------------- Der Raum

  /// Das Foyer beim Ball: warmes Licht, Luftschlangen, und ein Tischtuch voller Konfetti.
  static void raum(Canvas c, Krapfenplan p) {
    final g = p.g, s = Stift(c, 1420), hinten = Rect.fromLTRB(0, 0, g.width, p.tisch + 1);
    c.drawRect(hinten, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, p.tisch), const [Color(0xFF3A1E3E), Color(0xFF7A3E52), Color(0xFFB8764E)], const [0, 0.6, 1]));
    c.saveLayer(hinten, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 0.9, sigmaY: 0.9));
    for (var i = 0; i < 26; i++) {
      final o = Offset(s.z.zwischen(0, g.width), s.z.zwischen(0, p.tisch * 0.9)), r = s.z.zwischen(1, 3.6);
      c.drawCircle(o, r, Paint()..color = const [Color(0x44FFD98A), Color(0x33FF9E7A), Color(0x337AD6C8), Color(0x44FFF0C8)][i % 4]);
    }
    // Leute im Hintergrund, nur als Umriss.
    for (var x = 3.0, i = 0; x < g.width; x += 9.5, i++) {
      final h = p.tisch * (0.34 + 0.05 * (i * 7 % 3)), y = p.tisch - h;
      c
        ..drawCircle(Offset(x, y), 2.6, Paint()..color = const Color(0x77301828))
        ..drawPath(Path()
          ..moveTo(x - 4.6, p.tisch)
          ..quadraticBezierTo(x - 4.4, y + 3.4, x, y + 2.6)
          ..quadraticBezierTo(x + 4.4, y + 3.4, x + 4.6, p.tisch)
          ..close(), Paint()..color = const Color(0x77301828));
    }
    c.restore();
    for (final (x, f, w) in [(0.08, const Color(0xFFFFC94A), 1.0), (0.3, const Color(0xFF5BC8B8), -1.0), (0.72, const Color(0xFFFF8A6A), 1.0), (0.93, const Color(0xFFB79AF0), -1.0)]) {
      final w0 = Path()..moveTo(g.width * x, -2);
      var y = -2.0;
      for (var i = 0; y < p.tisch * 0.62; i++) {
        w0.relativeCubicTo((i.isEven ? 4.6 : -4.6) * w, 1, (i.isEven ? 4.6 : -4.6) * w, 3.6, 0.4 * w, 4.4);
        y += 4.4;
      }
      s.linie(w0, f.withValues(alpha: 0.85), 0.9);
      s.linie(w0.shift(const Offset(0.2, 0.3)), const Color(0x33000000), 0.3);
    }
  }

  /// Alles, was vor der Person ist: Tuch, Blech und Serviette.
  static void tisch(Canvas c, Krapfenplan p) {
    final g = p.g, s = Stift(c, 1430), t = Path()..addRect(Rect.fromLTRB(-2, p.tisch, g.width + 2, g.height + 2));
    s.schatten(t, h: 1.4, staerke: 0.8);
    c.drawPath(t, Paint()..shader = ui.Gradient.linear(Offset(0, p.tisch), Offset(0, g.height), const [Color(0xFFF5EEE0), Color(0xFFE6DAC4), Color(0xFFB9A88E)], const [0, 0.4, 1]));
    for (var i = 0; i < 7; i++) {
      final x = g.width * (i + 0.5) / 7;
      c.drawLine(Offset(x, p.tisch), Offset(x + (x - g.width / 2) * 0.35, g.height), Paint()
        ..strokeWidth = 0.3
        ..color = const Color(0x14604830));
    }
    c.drawRect(Rect.fromLTRB(0, p.tisch, g.width, p.tisch + 0.7), Paint()..color = const Color(0x88FFFFFF));
    const bunt = [Color(0xFFFFC94A), Color(0xFF5BC8B8), Color(0xFFFF8A6A), Color(0xFFB79AF0), Color(0xFF7ABF5A)];
    for (var i = 0; i < 90; i++) {
      final o = Offset(s.z.zwischen(0, g.width), s.z.zwischen(p.tisch + 1.4, g.height));
      c.drawOval(Rect.fromCenter(center: o, width: s.z.zwischen(0.6, 1.1), height: s.z.zwischen(0.4, 0.9)), Paint()..color = bunt[i % 5].withValues(alpha: 0.75));
    }
    if (!p.hoch) {
      // Wo links Platz ist, warten Teller auf Gäste.
      final o = Offset(g.width * 0.2, p.tisch + 7);
      for (var i = 0; i < 6; i++) {
        s.koerper(ovalPfad(o - Offset(0, i * 0.9), 21, 7.4), const [Color(0xFFFBF7EE), Color(0xFFF3E6CF)][i % 2], h: 0.5, glanz: 0.3, tief: 0.16);
      }
      s.linie(ovalPfad(o - const Offset(0, 4.5), 14, 4.4), const Color(0x44A88A60), 0.24);
      for (final (x, y, f) in const [(14.4, 1.0, Color(0xFF5BC8B8)), (19.2, 2.6, Color(0xFFFF8A6A)), (24.0, 0.6, Color(0xFFFFC94A))]) {
        final m = o + Offset(x, y);
        s
          ..koerper(vieleck([m + const Offset(-2.6, -6), m + const Offset(2.6, -6), m + const Offset(1.9, 1), m + const Offset(-1.9, 1)]), f, h: 0.7, glanz: 0.3)
          ..koerper(ovalPfad(m + const Offset(0, -6), 5.4, 1.5), const Color(0xFF6A3A4A), h: 0, glanz: 0.1)
          ..linie(ovalPfad(m + const Offset(0, -6), 5.4, 1.5), const Color(0xFFFFFFFF), 0.3);
      }
    }
    // Das Blech mit Spitzenpapier.
    final b = p.blech;
    s.metall(eckPfad(b.center + const Offset(0, 1.4), b.width, b.height, 2.4), const Color(0xFFC9CCD2), h: 1);
    s.metall(eckPfad(b.center + const Offset(0, 1.4), b.width - 1.4, b.height - 1.4, 1.9), const Color(0xFFDDE0E4), h: 0);
    final spitze = Path();
    final zacken = ((b.width - 4.8) / 1.5).round(), weit = (b.width - 4.8) / zacken;
    for (var i = 0; i <= zacken; i++) {
      final x = b.left + 2.4 + i * weit;
      spitze
        ..addOval(Rect.fromCircle(center: Offset(x, b.top + 3), radius: 0.95))
        ..addOval(Rect.fromCircle(center: Offset(x, b.bottom - 0.4), radius: 0.95));
    }
    c
      ..drawPath(spitze, Paint()..color = const Color(0xFFFDFBF5))
      ..drawRect(Rect.fromLTRB(b.left + 1.9, b.top + 3, b.right - 1.9, b.bottom - 0.4), Paint()..color = const Color(0xFFFDFBF5));
    // Eine Papierserviette, über Eck gelegt.
    final o = p.serviette + Offset(0, p.gross * 0.12), w = p.gross * (p.hoch ? 0.98 : 0.86);
    final tuch = vieleck([o + Offset(0, -w * 0.62), o + Offset(w, -w * 0.02), o + Offset(0, w * 0.6), o + Offset(-w, -w * 0.02)]);
    s.papier(tuch, const Color(0xFFF7C35A), h: 0.6);
    s
      ..linie(Path()
        ..moveTo(o.dx - w, o.dy - w * 0.02)
        ..lineTo(o.dx + w, o.dy - w * 0.02), const Color(0x33A86A10), 0.2)
      ..linie(Path()
        ..moveTo(o.dx, o.dy - w * 0.62)
        ..lineTo(o.dx, o.dy + w * 0.6), const Color(0x33A86A10), 0.2)
      ..linie(vieleck([o + Offset(0, -w * 0.52), o + Offset(w * 0.84, -w * 0.02), o + Offset(0, w * 0.5), o + Offset(-w * 0.84, -w * 0.02)]), const Color(0x99FFF6DC), 0.4);
  }

  // ------------------------------------------------------------- Wer da steht

  /// Er grinst, und wenn man dem Falschen zu nahe kommt, sieht er zur Decke und pfeift.
  static Haltung miene(Mime m, double t, {required double heikel, required double lacht, bool staunt = false}) {
    var h = ruhe(m, t)
      ..miene = 'froh'
      ..kopf = 0.03 * _s(t, 0.31);
    if (heikel > 0.01) {
      final x = ruhe(m, t)
        ..lid = 0
        ..miene = 'hoch'
        ..kopf = 0.1 + 0.03 * _s(t, 0.8)
        ..kopfweg = Offset(0.6, -1.2 + 0.4 * _s(t, 1.6))
        ..mund = 0.25
        ..a = Offset(37, h.a.dy)
        ..b = Offset(63, h.b.dy);
      h = Haltung.mische(h, x, heikel.clamp(0, 1));
    }
    if (lacht > 0.01) h = Haltung.mische(h, staunt ? (jubel(m, t)..miene = 'staunt') : jubel(m, t), lacht.clamp(0, 1));
    return h;
  }

  /// Wenn es brennt: Am Rand wird alles gelb und verschwimmt ein wenig.
  static void scharf(Canvas c, Size g, double u) {
    final a = math.sin((u / 3.6).clamp(0.0, 1.0) * math.pi);
    if (a <= 0.01) return;
    final m = Offset(g.width / 2, g.height / 2), r = g.longestSide * 0.62;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(m, r, [const Color(0x00E8BE1E), Color.fromRGBO(232, 170, 20, 0.16 * a), Color.fromRGBO(220, 130, 10, 0.72 * a)], const [0, 0.55, 1]));
    // Tränen.
    for (var i = 0; i < 6; i++) {
      final v = (u * (0.5 + 0.07 * i) + i * 0.31) % 1, x = (i.isEven ? 0.04 : 0.96) * g.width + (i - 2.5) * 0.9, y = g.height * (0.1 + 0.8 * v);
      c.drawPath(
        Path()
          ..moveTo(x, y - 2.4)
          ..quadraticBezierTo(x + 1.3, y - 0.2, x, y + 1)
          ..quadraticBezierTo(x - 1.3, y - 0.2, x, y - 2.4)
          ..close(),
        Paint()..color = Color.fromRGBO(190, 226, 246, 0.8 * a * math.sin(v * math.pi)),
      );
    }
  }
}
