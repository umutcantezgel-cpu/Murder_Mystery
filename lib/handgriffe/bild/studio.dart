import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Wo Kamera, Lampen und Leute stehen, wenn man im Sessel sitzt.
class Studioplan {
  Studioplan(Rect frei, Size g) {
    final hoch = frei.height > frei.width * 0.9;
    m = hoch ? math.min(frei.width / 52, frei.height / 84) : math.min(frei.width / 90, frei.height / 52);
    kamera = Offset(g.width / 2, frei.top + (hoch ? 38 : 24) * m);
    boden = kamera.dy + 21 * m;
    kopf = 19 * m;
    leute = hoch ? [kamera + Offset(-15.5, -9) * m, kamera + Offset(16.5, -5) * m] : [kamera + Offset(-20, -4) * m, kamera + Offset(22, -1) * m];
    wand = math.max(4 * m, g.width / 2 - (hoch ? 25 : 37) * m);
    streifen = hoch ? Offset(g.width / 2, boden + 13 * m) : Offset(frei.right - 10 * m, frei.top + 3 * m);
    rotlicht = kamera + Offset(0, -12.4) * m;
  }

  /// [wand] ist, wie weit die gemalten Wände links und rechts hereinreichen.
  late final double m, boden, kopf, wand;
  late final Offset kamera, rotlicht, streifen;
  late final List<Offset> leute;
}

/// Ein Fernsehstudio, aus einem Ohrensessel gesehen: drei Wände gemalt, die vierte fehlt.
abstract final class Studio {
  static const samt = Color(0xFF6E2C33), licht = Color(0xFFFFE2B0);

  /// Alles hinter den Leuten.
  static void raum(Canvas c, Size g, Studioplan p) {
    final s = Stift(c, 71), z = MaterialZufall(71), m = p.m, alles = Offset.zero & g;
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF14171D), Color(0xFF262A31), Color(0xFF17181C)], stops: [0, 0.55, 1]).createShader(alles));
    // Hinten eine Ziegelwand, die niemand je im Bild haben wird.
    for (var y = p.boden - 4 * m, i = 0; y > -4 * m; y -= 3 * m, i++) {
      for (var x = (i.isEven ? 0 : -4) * m; x < g.width; x += 8 * m) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.2 * m, y + 0.2 * m, 7.6 * m, 2.6 * m), Radius.circular(0.3 * m)), Paint()..color = misch(const Color(0xFF2B2E35), const Color(0xFF343841), z.naechste()));
      }
    }
    // Der Boden glänzt, wo die Lampen hinfallen.
    final boden = Rect.fromLTRB(0, p.boden, g.width, g.height);
    c.drawRect(boden, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3A3D42), Color(0xFF1C1C1F)]).createShader(boden));
    c
      ..save()
      ..translate(p.kamera.dx, p.boden + 9 * m)
      ..scale(1, 0.24);
    s.hauch(Offset.zero, 38 * m, const Color(0x66FFE2B0));
    c.restore();
    // Kabel, über die jeder schon einmal gestolpert ist.
    for (var i = 0; i < 3; i++) {
      final y = p.boden + (4 + 4 * i) * m;
      s.strang(
        Path()
          ..moveTo(-2, y)
          ..cubicTo(g.width * 0.24, y + z.zwischen(2, 9) * m, g.width * 0.3, y - 3 * m, p.kamera.dx, y + z.zwischen(-1, 3) * m)
          ..cubicTo(g.width * 0.7, y + 8 * m, g.width * 0.8, y - 4 * m, g.width + 2, y + z.zwischen(0, 5) * m),
        const Color(0xFF15161A),
        0.9 * m,
        h: 0.3 * m,
      );
    }
    // Rohre unter der Decke, daran die Scheinwerfer.
    for (final y in [p.kamera.dy - 31 * m, p.kamera.dy - 27 * m]) {
      s.metall(Path()..addRect(Rect.fromLTWH(-2, y, g.width + 4, 1.1 * m)), const Color(0xFF6A6F78), h: 0.4 * m);
    }
    final breit = g.width / m;
    for (final (i, x) in (breit > 70 ? const [-34.0, -14.0, 13.0, 33.0] : const [-19.0, -1.0, 18.0]).indexed) {
      _scheinwerfer(c, s, Offset(p.kamera.dx + x * m, p.kamera.dy - (i.isEven ? 22.5 : 25) * m), m * (i.isEven ? 1 : 0.86), -x / 60);
    }
  }

  static void _scheinwerfer(Canvas c, Stift s, Offset o, double m, double w) {
    s.hauch(o + Offset(0, 2 * m), 15 * m, const Color(0x59FFE2B0));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    s
      ..linie(Path()..addArc(Rect.fromCenter(center: Offset(0, -1.4 * m), width: 9.4 * m, height: 8 * m), math.pi, math.pi), const Color(0xFF3C4047), 0.7 * m)
      ..koerper(eckPfad(Offset(0, -0.6 * m), 8 * m, 7.4 * m, 1.4 * m), const Color(0xFF4A4F57), h: 0.6 * m, glanz: 0.3)
      ..koerper(kreisPfad(Offset(0, 0.2 * m), 3.4 * m), const Color(0xFF26282D), h: 0);
    for (final (r, a) in const [(2.9, 0.7), (2.1, 0.85), (1.2, 1.0)]) {
      s.kreis(Offset(0, 0.2 * m), r * m, Color.fromRGBO(255, 240, 208, a));
    }
    for (final x in const [-1.0, 1.0]) {
      s.koerper(vieleck([Offset(x * 4.1, -3.6) * m, Offset(x * 6.2, -4.6) * m, Offset(x * 6.2, 4.8) * m, Offset(x * 4.1, 3.4) * m]), const Color(0xFF2B2E34), h: 0.3 * m, glanz: 0.2);
    }
    c.restore();
  }

  /// Alles vor den Leuten: die Kamera, die Kanten der gemalten Wände und der Sessel.
  static void vorn(Canvas c, Size g, Studioplan p) {
    final s = Stift(c, 72), m = p.m, k = p.kamera;
    // Der Fuß mit dem Steuerring.
    s
      ..koerper(vieleck([k + Offset(-9, 22) * m, k + Offset(9, 22) * m, k + Offset(12, 26.4) * m, k + Offset(-12, 26.4) * m]), const Color(0xFF50565F), h: 1 * m, glanz: 0.24)
      ..metall(Path()..addRect(Rect.fromLTRB(k.dx - 2.4 * m, k.dy + 8 * m, k.dx + 2.4 * m, k.dy + 22.4 * m)), const Color(0xFF7C828C), h: 0.5 * m)
      ..linie(ovalPfad(k + Offset(0, 14) * m, 17 * m, 4 * m), const Color(0xFF1C1E22), 1.3 * m)
      ..linie(ovalPfad(k + Offset(0, 13.7) * m, 17 * m, 4 * m), const Color(0xFF8E949D), 0.5 * m);
    for (final x in const [-9.0, 0.0, 9.0]) {
      s.kreis(k + Offset(x, 27) * m, 1.5 * m, const Color(0xFF111214));
    }
    // Das Gehäuse.
    final kasten = eckPfad(k, 25 * m, 19 * m, 2.2 * m);
    s
      ..koerper(kasten, const Color(0xFF6B7682), h: 1.4 * m, glanz: 0.26, tief: 0.34)
      ..koerper(eckPfad(k + Offset(0, 0.4) * m, 22.6 * m, 16 * m, 1.4 * m), const Color(0xFF55606B), h: 0, glanz: 0.12)
      ..koerper(eckPfad(k + Offset(0, -10.4) * m, 13 * m, 2.4 * m, 0.6 * m), const Color(0xFF3B424B), h: 0.4 * m);
    for (final o in const [Offset(-10.2, -6.4), Offset(10.2, -6.4), Offset(-10.2, 7.2), Offset(10.2, 7.2)]) {
      s.metall(kreisPfad(k + o * m, 0.55 * m), const Color(0xFFA9B0B8), h: 0.1 * m);
    }
    // Vier Linsen auf einer Drehscheibe, die oberste schaut dich an.
    s.metall(kreisPfad(k + Offset(0, 0.6) * m, 7.8 * m), const Color(0xFF8B929B), h: 0.6 * m);
    for (final (o, r) in const [(Offset(0, -2.8), 3.7), (Offset(-4.6, 3), 2.3), (Offset(4.6, 3), 2.3), (Offset(0, 5.4), 1.7)]) {
      final q = k + (o + const Offset(0, 0.6)) * m;
      s
        ..koerper(kreisPfad(q, r * m), const Color(0xFF202327), h: 0.5 * m, glanz: 0.3)
        ..koerper(kreisPfad(q, r * 0.74 * m), const Color(0xFF0B0D12), h: 0, glanz: 0)
        ..hauch(q + Offset(-r * 0.2, -r * 0.24) * m, r * 0.6 * m, const Color(0x997FA9C9))
        ..kreis(q + Offset(-r * 0.28, -r * 0.32) * m, r * 0.13 * m, const Color(0xE6FFFFFF))
        ..kreis(q + Offset(r * 0.26, r * 0.3) * m, r * 0.08 * m, const Color(0x99D8A7E0));
    }
    _waende(c, s, g, p);
    _sessel(c, s, g, p);
  }

  /// Links und rechts hören die Wände des Salons einfach auf: Tapete, eine rohe Latte, dahinter nichts.
  static void _waende(Canvas c, Stift s, Size g, Studioplan p) {
    final m = p.m, weit = p.wand;
    for (final x in const [-1.0, 1.0]) {
      c.save();
      if (x > 0) {
        c
          ..translate(g.width, 0)
          ..scale(-1, 1);
      }
      final wand = vieleck([Offset.zero, Offset(weit, 6 * m), Offset(weit, p.boden + 6 * m), Offset(0, p.boden + 20 * m)]);
      s.koerper(wand, const Color(0xFF3F5A4B), h: 0, glanz: 0.02, tief: 0.4);
      c
        ..save()
        ..clipPath(wand);
      for (var y = -4.0, i = 0; y * m < p.boden + 20 * m; y += 5, i++) {
        for (var u = i.isEven ? 0.0 : 2.5; u * m < weit; u += 5) {
          final o = Offset(u, y) * m;
          c.drawPath(
            Path()
              ..moveTo(o.dx, o.dy - 1.7 * m)
              ..quadraticBezierTo(o.dx + 1.5 * m, o.dy, o.dx, o.dy + 1.7 * m)
              ..quadraticBezierTo(o.dx - 1.5 * m, o.dy, o.dx, o.dy - 1.7 * m)
              ..close(),
            Paint()..color = const Color(0x33D9C48A),
          );
        }
      }
      c.restore();
      s.koerper(vieleck([Offset(weit - 0.2 * m, 6 * m), Offset(weit + 1.8 * m, 6.6 * m), Offset(weit + 1.8 * m, p.boden + 5.4 * m), Offset(weit - 0.2 * m, p.boden + 6 * m)]), const Color(0xFFB08A5A), h: 0.4 * m);
      c.restore();
    }
  }

  static void _sessel(Canvas c, Stift s, Size g, Studioplan p) {
    final m = p.m, unten = g.height;
    for (final x in const [-1.0, 1.0]) {
      c.save();
      if (x > 0) {
        c
          ..translate(g.width, 0)
          ..scale(-1, 1);
      }
      // Das Ohr am Rand und die Lehne, auf der gleich die Hand liegt.
      final ohr = Path()
        ..moveTo(-3 * m, p.kamera.dy - 20 * m)
        ..cubicTo(5 * m, p.kamera.dy - 22 * m, 5.6 * m, p.kamera.dy - 4 * m, 3 * m, p.kamera.dy + 12 * m)
        ..quadraticBezierTo(2 * m, p.kamera.dy + 24 * m, -3 * m, p.kamera.dy + 30 * m)
        ..close();
      final lehne = Path()
        ..moveTo(-4 * m, p.boden + 12 * m)
        ..cubicTo(6 * m, p.boden + 8 * m, 15 * m, p.boden + 9 * m, 15.6 * m, p.boden + 14 * m)
        ..cubicTo(16.4 * m, p.boden + 20 * m, 10 * m, unten - 4 * m, 11 * m, unten + 4 * m)
        ..lineTo(-4 * m, unten + 4 * m)
        ..close();
      s
        ..koerper(ohr, samt, h: 1 * m, glanz: 0.12, tief: 0.5)
        ..koerper(lehne, samt, h: 1.4 * m, glanz: 0.2, tief: 0.55);
      for (var i = 0; i < 8; i++) {
        final t = i / 7, o = Offset(15.2 - 4.6 * t * t, 0) * m + Offset(-1.2 * m, p.boden + 15 * m + t * (unten - p.boden - 17 * m));
        s.metall(kreisPfad(o, 0.55 * m), const Color(0xFFC79B45), h: 0.15 * m);
      }
      c.restore();
    }
  }

  /// Das rote Licht auf der Kamera, die drei Lämpchen davor und der Bogen, der zeigt, wie lange es noch dauert.
  static void rotlicht(Canvas c, Studioplan p, {required bool an, required int lampen, required double anteil}) {
    final m = p.m, o = p.rotlicht;
    if (an) c.drawCircle(o, 12 * m, Paint()..shader = const RadialGradient(colors: [Color(0xB3FF3B25), Color(0x00FF3B25)]).createShader(Rect.fromCircle(center: o, radius: 12 * m)));
    final s = Stift(c, 73);
    s
      ..koerper(kreisPfad(o, 2.5 * m), const Color(0xFF2A2D33), h: 0.3 * m)
      ..koerper(kreisPfad(o, 1.9 * m), an ? const Color(0xFFFF4A2E) : const Color(0xFF5A1D18), h: 0, glanz: an ? 0.7 : 0.25);
    if (an) {
      c.drawArc(
        Rect.fromCircle(center: o, radius: 3.5 * m),
        -math.pi / 2,
        2 * math.pi * anteil,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.6 * m
          ..color = const Color(0xFFFFD9B8),
      );
    }
    for (var i = 0; i < 3; i++) {
      final q = o + Offset((i - 1) * 2.6, 3.9) * m, hell = i < lampen;
      if (hell) c.drawCircle(q, 2.4 * m, Paint()..shader = const RadialGradient(colors: [Color(0x99FFE9B8), Color(0x00FFE9B8)]).createShader(Rect.fromCircle(center: q, radius: 2.4 * m)));
      c.drawCircle(q, 0.75 * m, Paint()..color = hell ? const Color(0xFFFFF1CC) : const Color(0xFF23262B));
    }
  }

  /// Welche Aufnahmen schon im Kasten sind: Filmbilder am unteren Rand.
  static void streifen(Canvas c, Offset o, int alle, int gut, double m) {
    final b = 5.4 * m, r = Rect.fromCenter(center: o, width: alle * b + 1.2 * m, height: 5.6 * m);
    c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(0.5 * m)), Paint()..color = const Color(0xF0141210));
    for (var i = 0; i < alle; i++) {
      final f = Rect.fromLTWH(r.left + 0.6 * m + i * b + 0.4 * m, r.top + 1.2 * m, b - 0.8 * m, r.height - 2.4 * m);
      c.drawRRect(RRect.fromRectAndRadius(f, Radius.circular(0.4 * m)), Paint()..color = i < gut ? const Color(0xFFFFDFA6) : const Color(0xFF3A3530));
      if (i < gut) {
        // Darauf ein offenes Auge.
        final e = f.center;
        c
          ..drawPath(Path()..moveTo(e.dx - 1.5 * m, e.dy)..quadraticBezierTo(e.dx, e.dy - 1.5 * m, e.dx + 1.5 * m, e.dy)..quadraticBezierTo(e.dx, e.dy + 1.5 * m, e.dx - 1.5 * m, e.dy)..close(), Paint()..color = const Color(0xFF3A2A1A))
          ..drawCircle(e, 0.5 * m, Paint()..color = const Color(0xFFFFDFA6));
      }
      for (var k = 0; k < 3; k++) {
        for (final y in [r.top + 0.55 * m, r.bottom - 0.55 * m]) {
          c.drawRect(Rect.fromCenter(center: Offset(f.left + (k + 0.5) * f.width / 3, y), width: 0.8 * m, height: 0.5 * m), Paint()..color = const Color(0xFF6B6258));
        }
      }
    }
  }

  /// Die eigenen Lider, von innen gesehen. [offen] eins bis null, [trocken] eins: Es brennt.
  static void lider(Canvas c, Size g, double offen, double trocken, double m) {
    if (trocken > 0.45) {
      // Alles wird milchig, am Rand zuerst.
      final a = ((trocken - 0.45) / 0.55).clamp(0.0, 1.0);
      final alles = Offset.zero & g;
      c.drawRect(alles, Paint()..shader = RadialGradient(radius: 0.75, colors: [Color.fromRGBO(255, 238, 222, 0.06 * a), Color.fromRGBO(255, 226, 210, 0.4 * a)]).createShader(alles));
    }
    final zu = 1 - offen;
    void lid(bool oben) {
      final weg = g.height * (oben ? 0.6 : 0.4), mitte = weg * (zu * 1.12 - 0.12), ecke = mitte + g.height * 0.16 * (0.35 + 0.65 * math.min(1, zu * 2)) * (1 - zu * 0.8);
      double y(double v) => oben ? v : g.height - v;
      final p = Path()
        ..moveTo(-2, y(-4))
        ..lineTo(-2, y(ecke))
        ..cubicTo(g.width * 0.22, y(mitte), g.width * 0.78, y(mitte), g.width + 2, y(ecke))
        ..lineTo(g.width + 2, y(-4))
        ..close();
      final b = Rect.fromLTRB(0, y(oben ? 0 : math.max(ecke, 1)), g.width, y(oben ? math.max(ecke, 1) : 0));
      c.drawPath(
        p,
        Paint()..shader = LinearGradient(begin: oben ? Alignment.bottomCenter : Alignment.topCenter, end: oben ? Alignment.topCenter : Alignment.bottomCenter, colors: const [Color(0xFF7A3E2C), Color(0xFF3A1A13), Color(0xFF170A08)], stops: const [0, 0.3, 1]).createShader(b),
      );
      final rand = Path()
        ..moveTo(-2, y(ecke))
        ..cubicTo(g.width * 0.22, y(mitte), g.width * 0.78, y(mitte), g.width + 2, y(ecke));
      c.drawPath(rand, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7 * m..color = const Color(0xFF241009));
      // Wimpern.
      final w = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.34 * m
        ..color = const Color(0xE6120A08);
      for (var i = 1; i < 26; i++) {
        final t = i / 26, n = 1 - t;
        final x = -2 * n * n * n + 3 * g.width * 0.22 * n * n * t + 3 * g.width * 0.78 * n * t * t + (g.width + 2) * t * t * t;
        final v = ecke * (n * n * n + t * t * t) + mitte * 3 * n * t, lang = (oben ? 3.4 : 1.8) * m * (0.75 + 0.25 * math.sin(i * 2.3));
        c.drawPath(
          Path()
            ..moveTo(x, y(v))
            ..quadraticBezierTo(x + (t - 0.5) * lang * 0.5, y(v + lang * 0.7), x + (t - 0.5) * lang * 1.8, y(v + lang)),
          w,
        );
      }
    }

    lid(false);
    lid(true);
  }

  /// Staub, der aus der Lampe rieselt.
  static void staub(Canvas c, Size g, double zeit, double m, double kraft) {
    final z = MaterialZufall(5);
    for (var i = 0; i < 46; i++) {
      final x = z.zwischen(0, 1), v = z.zwischen(0.16, 0.34), ab = z.naechste(), r = z.zwischen(0.14, 0.42) * m;
      final y = ((zeit * v + ab) % 1.1) * g.height;
      c.drawCircle(Offset(x * g.width + math.sin(zeit * 1.3 + i) * 2 * m, y), r, Paint()..color = Color.fromRGBO(255, 236, 205, 0.55 * kraft * (0.5 + 0.5 * math.sin(zeit * 2 + i * 1.7))));
    }
  }

  /// Eine Fliege. Erst kreist sie, dann sitzt sie genau dort, wo man seine eigene Nase sieht.
  static void fliege(Canvas c, Size g, double seit, double zeit, double m) {
    final an = Curves.easeInOut.transform((seit / 1.7).clamp(0.0, 1.0)), ziel = Offset(g.width * 0.5, g.height * 0.7);
    final kreis = Offset(g.width * (0.5 + 0.42 * math.sin(seit * 4.6)), g.height * (0.3 + 0.16 * math.cos(seit * 6.1)));
    final sitzt = an >= 1, o = Offset.lerp(kreis, ziel, an)! + (sitzt ? Offset(math.sin((zeit * 2).floorToDouble() * 2.4) * 0.7 * m, 0) : Offset.zero);
    final s = Stift(c, 74), r = 1.7 * m;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(sitzt ? 0.25 * math.sin((zeit * 1.4).floorToDouble() * 1.9) : math.sin(seit * 5) * 0.9);
    for (final x in const [-1.0, 1.0]) {
      final f = sitzt ? 0.0 : math.sin(zeit * 90) * 0.35;
      for (final y in const [-0.5, 0.1, 0.7]) {
        s.linie(Path()..moveTo(x * r * 0.4, y * r)..quadraticBezierTo(x * r * 1.2, (y - 0.2) * r, x * r * 1.5, (y + 0.5) * r), const Color(0xFF15120F), 0.16 * m);
      }
      c.drawPath(gedreht(ovalPfad(Offset(0, r * 0.9), r * 0.85, r * 2), x * (-0.5 - f), Offset(x * r * 0.25, -r * 0.2)), Paint()..color = const Color(0x8CC9D6DE));
    }
    s
      ..koerper(ovalPfad(Offset(0, r * 0.5), r * 1.05, r * 1.7), const Color(0xFF2C2F38), h: sitzt ? 0.25 * m : 1.2 * m, glanz: 0.4)
      ..koerper(kreisPfad(Offset(0, -r * 0.5), r * 0.5), const Color(0xFF1E1F25), h: 0)
      ..kreis(Offset(-r * 0.3, -r * 0.62), r * 0.24, const Color(0xFF7A2E22))
      ..kreis(Offset(r * 0.3, -r * 0.62), r * 0.24, const Color(0xFF7A2E22));
    if (sitzt) {
      // Sie putzt sich die Hände.
      final k = math.sin(zeit * 14) * 0.2;
      for (final x in const [-1.0, 1.0]) {
        s.linie(Path()..moveTo(x * r * 0.3, -r * 0.8)..lineTo(x * r * (0.12 + k * x), -r * 1.35), const Color(0xFF15120F), 0.17 * m);
      }
    }
    c.restore();
  }
}
