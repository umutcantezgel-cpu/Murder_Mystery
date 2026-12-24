import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import 'stift.dart';

/// Wo in einem Raum was hängt: oben die Uhr, daneben Tür, Fenster und Lautsprecher, unten der Tisch.
class Zaehlplan {
  Zaehlplan(Size flaeche, Rect frei) {
    final hochkant = frei.height > frei.width * 0.9;
    if (hochkant) {
      m = math.min(frei.width / 52, frei.height / 90);
      uhr = Offset(frei.center.dx, frei.top + 17.5 * m);
      radius = 14.5 * m;
      final y = frei.top + 38 * m;
      tuer = Rect.fromLTWH(frei.center.dx - 26 * m, y, 16 * m, 27 * m);
      fenster = Rect.fromLTWH(frei.center.dx + 10 * m, y + 1.5 * m, 16 * m, 18 * m);
      lautsprecher = Rect.fromCenter(center: Offset(frei.center.dx, y + 13 * m), width: 13 * m, height: 15 * m);
      tisch = y + 27 * m;
    } else {
      m = math.min(frei.width / 104, frei.height / 45);
      uhr = Offset(frei.center.dx, frei.top + 12.5 * m);
      radius = 12.5 * m;
      tisch = frei.top + 31 * m;
      tuer = Rect.fromLTWH(frei.center.dx - 50 * m, tisch - 27 * m, 16 * m, 27 * m);
      fenster = Rect.fromLTWH(frei.center.dx + 32 * m, frei.top + 3 * m, 17 * m, 19 * m);
      lautsprecher = Rect.fromCenter(center: Offset(frei.center.dx - 22 * m, tisch - 15 * m), width: 13 * m, height: 15 * m);
    }
    glocke = Offset(flaeche.width / 2, tisch + (hochkant ? 8.5 : 6.6) * m);
  }

  late final double m, radius, tisch;
  late final Offset uhr, glocke;
  late final Rect tuer, fenster, lautsprecher;

  Rect platz(String bild) => switch (bild) {
    'tuer' => tuer,
    'fenster' => fenster,
    _ => lautsprecher,
  };
}

/// Ein Studio kurz vor Mitternacht: große Uhr, offene Tür zum Foyer, Fenster zur Stadt, ein Lautsprecher und ein langer Tisch.
abstract final class Zaehlraum {
  static const _wand = Color(0xFF26443F), _holz = Color(0xFF6B4527), _messing = Color(0xFFC9A04A);

  static void raum(Canvas c, Size g, Zaehlplan p) {
    final s = Stift(c, 77), z = MaterialZufall(77), m = p.m, wand = Rect.fromLTWH(0, 0, g.width, p.tisch + 1);
    c.drawRect(wand, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(_wand, -0.35), _wand, ton(_wand, -0.2)]).createShader(wand));
    // Feine senkrechte Streifen auf der Tapete.
    for (var x = 0.0; x < g.width; x += 3.2 * m) {
      c.drawRect(Rect.fromLTWH(x, 0, 1.5 * m, wand.bottom), Paint()..color = const Color(0x0AFFFFFF));
    }
    // Das Licht einer Lampe über dem Tisch.
    c.drawRect(wand, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(center: Alignment(0, (p.uhr.dy / wand.height) * 2 - 1), radius: 0.8, colors: const [Color(0x36FFD9A0), Color(0x00FFD9A0)]).createShader(wand));
    _tuer(c, s, p.tuer, m);
    _fenster(c, s, z, p.fenster, m);
    _kasten(c, s, p.lautsprecher, m);
    _uhr(c, s, p);
    // Luftschlangen, von der Uhr zu beiden Seiten.
    for (final (i, f) in const [Color(0xFFE0A33C), Color(0xFF5FA89A), Color(0xFFD9714A)].indexed) {
      for (final r in const [-1.0, 1.0]) {
        final von = p.uhr + Offset(r * p.radius * 0.7, -p.radius * (0.85 - i * 0.07)), nach = Offset(r < 0 ? -2 : g.width + 2, p.uhr.dy - p.radius * (0.9 - i * 0.24));
        final weg = Path()..moveTo(von.dx, von.dy);
        const n = 110;
        for (var k = 1; k <= n; k++) {
          final t = k / n, o = Offset.lerp(von, nach, t)!;
          weg.lineTo(o.dx, o.dy + math.sin(t * math.pi) * (5 + i) * m + math.sin(t * 40 + i * 2) * 0.55 * m);
        }
        s
          ..linie(weg.shift(Offset(0.3, 0.5) * m), const Color(0x44000000), 0.6 * m)
          ..linie(weg, f, 0.5 * m);
      }
    }
    // Der Tisch mit dem weißen Tuch.
    final tisch = Rect.fromLTRB(-1, p.tisch, g.width + 1, g.height + 1);
    c.drawRect(tisch.translate(0, -0.7 * m), Paint()..color = const Color(0x55000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, m));
    c.drawRect(tisch, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(_holz, 0.16), _holz, ton(_holz, -0.62)], stops: const [0, 0.3, 1]).createShader(tisch));
    for (var i = 0; i < 40; i++) {
      final y = p.tisch + math.pow(z.zwischen(0, 1), 1.5) * (g.height - p.tisch), x = z.zwischen(-10, g.width);
      s.strich(Offset(x, y), Offset(x + z.zwischen(8, 30), y + z.zwischen(-0.15, 0.15)), i.isEven ? const Color(0x22000000) : const Color(0x18FFD9A8), z.zwischen(0.08, 0.25));
    }
    final laeufer = Path()..moveTo(p.glocke.dx - 17 * m, p.tisch)..lineTo(p.glocke.dx + 17 * m, p.tisch)..lineTo(p.glocke.dx + 25 * m, g.height)..lineTo(p.glocke.dx - 25 * m, g.height)..close();
    c.drawPath(laeufer, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE8DEC8), Color(0xFFB9AC92), Color(0xFF4B4234)], stops: [0, 0.35, 1]).createShader(laeufer.getBounds()));
    s
      ..linie(Path()..moveTo(p.glocke.dx - 15.6 * m, p.tisch)..lineTo(p.glocke.dx - 23 * m, g.height), const Color(0x66A8432C), 0.45 * m)
      ..linie(Path()..moveTo(p.glocke.dx + 15.6 * m, p.tisch)..lineTo(p.glocke.dx + 23 * m, g.height), const Color(0x66A8432C), 0.45 * m);
    c.drawRect(Rect.fromLTRB(-1, p.tisch, g.width + 1, p.tisch + 0.35 * m), Paint()..color = const Color(0x55FFE2B8));
    // Konfetti, das schon seit zehn Uhr da liegt.
    for (var i = 0; i < 60; i++) {
      final y = p.tisch + z.zwischen(0.04, 0.6) * (g.height - p.tisch);
      c
        ..save()
        ..translate(z.zwischen(0, g.width), y)
        ..rotate(z.zwischen(0, 3))
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: 0.9 * m, height: 0.5 * m), Paint()..color = const [Color(0xFFE0A33C), Color(0xFF5FA89A), Color(0xFFD9714A), Color(0xFFE8DEC8), Color(0xFF6C86B8)][i % 5])
        ..restore();
    }
    final alles = Offset.zero & g;
    c.drawRect(alles, Paint()..shader = RadialGradient(radius: 1.0, colors: const [Color(0x00000000), Color(0x99050403)], stops: const [0.5, 1]).createShader(alles));
  }

  static void _tuer(Canvas c, Stift s, Rect r, double m) {
    s.koerper(Path()..addRect(Rect.fromLTRB(r.left - 1.5 * m, r.top - 1.5 * m, r.right + 1.5 * m, r.bottom)), const Color(0xFF7A5130), h: 0.4 * m);
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB9803E), Color(0xFFF2C579), Color(0xFFC98C45)]).createShader(r));
    // Hinten im Foyer: Girlande und Lampe.
    c
      ..drawCircle(Offset(r.center.dx, r.top + 4 * m), 1.3 * m, Paint()..color = const Color(0xFFFFECBE))
      ..drawCircle(Offset(r.center.dx, r.top + 4 * m), 6 * m, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0x88FFE9B0), Color(0x00FFE9B0)]).createShader(Rect.fromCircle(center: Offset(r.center.dx, r.top + 4 * m), radius: 6 * m)));
  }

  static void _fenster(Canvas c, Stift s, MaterialZufall z, Rect r, double m) {
    s.koerper(Path()..addRect(r.inflate(1.3 * m)), const Color(0xFFD9CDB2), h: 0.4 * m);
    c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0A1024), Color(0xFF23305A)]).createShader(r));
    s.koerper(Path()..addRect(Rect.fromLTRB(r.left - 2.2 * m, r.bottom + 1.1 * m, r.right + 2.2 * m, r.bottom + 2.4 * m)), const Color(0xFFE6DCC4), h: 0.3 * m);
  }

  static void _kasten(Canvas c, Stift s, Rect r, double m) {
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.4 * m))), const Color(0xFF8A5A33), h: 0.8 * m)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left + 1.2 * m, r.bottom - 3.6 * m, r.right - 1.2 * m, r.bottom - 1 * m), Radius.circular(0.4 * m))), const Color(0xFFE9DFC6), h: 0);
    // Drei Punkte statt einer Nummer, jeder weiß, welche Station das ist.
    for (var i = 0; i < 3; i++) {
      c.drawCircle(Offset(r.center.dx + (i - 1) * 2 * m, r.bottom - 2.3 * m), 0.5 * m, Paint()..color = const Color(0xFF4A3524));
    }
  }

  static void _uhr(Canvas c, Stift s, Zaehlplan p) {
    final o = p.uhr, r = p.radius;
    s
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r)), _messing, h: 0.9 * p.m)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r * 0.92)), const Color(0xFF4A3017), h: 0)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r * 0.88)), const Color(0xFFF3EBD6), h: 0, tief: 0.1);
    for (var i = 0; i < 60; i++) {
      final d = Offset.fromDirection(i * math.pi / 30 - math.pi / 2), gross = i % 5 == 0;
      s.strich(o + d * r * (gross ? 0.71 : 0.78), o + d * r * 0.83, const Color(0xFF2B221A), (gross ? 0.045 : 0.016) * r);
    }
  }

  // ------------------------------------------------------------------ Bewegtes

  static void uhrzeiger(Canvas c, Zaehlplan p, double sekunden, double zittern) {
    final o = p.uhr, r = p.radius, s = Stift(c, 3);
    void zeiger(double w, double lang, double dick, Color f) {
      final d = Offset.fromDirection(w - math.pi / 2);
      s
        ..strich(o - d * r * 0.12 + Offset(0.2, 0.35) * p.m, o + d * lang * r + Offset(0.2, 0.35) * p.m, const Color(0x33000000), dick * r)
        ..strich(o - d * r * 0.12, o + d * lang * r, f, dick * r);
    }

    zeiger(-0.012, 0.44, 0.075, const Color(0xFF241B14));
    zeiger((sekunden - 60) / 60 * math.pi / 30, 0.68, 0.05, const Color(0xFF241B14));
    zeiger(sekunden * math.pi / 30 + zittern, 0.78, 0.022, const Color(0xFFD9480F));
    c
      ..drawCircle(o, r * 0.06, Paint()..color = const Color(0xFFD9480F))
      ..drawCircle(o, r * 0.022, Paint()..color = const Color(0xFFF3EBD6));
  }

  /// Leute in der Tür: Sie heben die Arme, wenn sie rufen.
  static void leute(Canvas c, Rect r, double m, double ruf, bool dabei) {
    c
      ..save()
      ..clipRect(r);
    for (final (i, x) in const [0.1, 0.36, 0.62, 0.88, 0.24, 0.5, 0.76].indexed) {
      final vorn = i >= 4, k = (vorn ? 1.25 : 1.0) * m, hub = ruf * (1.0 + (i * 7 % 3) * 0.5) * m;
      final o = Offset(r.left + r.width * x, r.bottom - (vorn ? 7.5 : 12.5 - (i * 5 % 3)) * m - hub);
      final f = Paint()..color = vorn ? const Color(0xFF2A1A12) : const Color(0xFF4A2E1C);
      c
        ..drawCircle(o, 1.75 * k, f)
        ..drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(o.dx - 2.7 * k, o.dy + 2 * k, o.dx + 2.7 * k, r.bottom + 4 * m), topLeft: Radius.circular(2 * k), topRight: Radius.circular(2 * k)), f);
      if (i.isEven) {
        final arm = o + Offset((i % 4 == 0 ? 2.4 : -2.4) * k, 3 * k), hand = arm + Offset((i % 4 == 0 ? 1 : -1) * k, -(2 + 5.5 * ruf) * k);
        c.drawLine(arm, hand, Paint()..strokeWidth = 1.1 * k..strokeCap = StrokeCap.round..color = f.color);
      }
    }
    if (dabei) c.drawRect(r, Paint()..blendMode = BlendMode.plus..color = Color.fromRGBO(255, 220, 150, 0.06 + 0.22 * ruf));
    c.restore();
  }

  /// Dächer im Schnee. Beim Rufen gehen überall die Fenster an.
  static void stadt(Canvas c, Rect r, double m, double t, double ruf, bool dabei) {
    final z = MaterialZufall(12);
    c
      ..save()
      ..clipRect(r);
    for (var reihe = 0; reihe < 2; reihe++) {
      var x = r.left - 1 * m;
      while (x < r.right) {
        final w = z.zwischen(3, 5) * m, h = z.zwischen(4.5, 8.5) * m * (reihe == 0 ? 1.35 : 0.85), o = r.bottom - h;
        final haus = Path()..moveTo(x, r.bottom)..lineTo(x, o)..lineTo(x + w / 2, o - 1.8 * m)..lineTo(x + w, o)..lineTo(x + w, r.bottom)..close();
        c
          ..drawPath(haus, Paint()..color = reihe == 0 ? const Color(0xFF1C2747) : const Color(0xFF111932))
          ..drawPath(Path()..moveTo(x - 0.2 * m, o)..lineTo(x + w / 2, o - 1.8 * m)..lineTo(x + w + 0.2 * m, o), Paint()..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round..strokeWidth = 0.7 * m..color = const Color(0xFFB9C6E4));
        for (var fy = o + 1.2 * m; fy < r.bottom - 0.6 * m; fy += 1.8 * m) {
          for (var fx = x + 0.7 * m; fx < x + w - 1 * m; fx += 1.4 * m) {
            final an = z.naechste(), hell = an < 0.35 ? 1.0 : (ruf * (dabei ? 1 : 0.55) * (an < 0.9 ? 1 : 0));
            c.drawRect(Rect.fromLTWH(fx, fy, 0.75 * m, 0.95 * m), Paint()..color = Color.lerp(const Color(0xFF26335C), const Color(0xFFFFC768), hell)!);
          }
        }
        x += w + 0.1 * m;
      }
    }
    // Es schneit noch, aber nur noch höflich.
    for (var i = 0; i < 34; i++) {
      final x = r.left + (i * 0.618 % 1) * r.width + math.sin(t * 0.8 + i) * 0.7 * m, y = r.top + ((t * (0.05 + 0.03 * (i % 3)) + i * 0.377) % 1) * r.height;
      c.drawCircle(Offset(x, y), (0.16 + 0.1 * (i % 3)) * m, Paint()..color = const Color(0xCCEAF0FF));
    }
    c.restore();
    // Das Fensterkreuz liegt davor.
    final p = Paint()..color = const Color(0xFFD9CDB2);
    c
      ..drawRect(Rect.fromCenter(center: r.center, width: 0.8 * m, height: r.height), p)
      ..drawRect(Rect.fromLTWH(r.left, r.top + r.height * 0.42, r.width, 0.8 * m), p);
  }

  /// Der Stoff des Lautsprechers bebt.
  static void stoff(Canvas c, Rect r, double m, double t, double ruf, bool dabei) {
    final o = Offset(r.center.dx, r.top + 5.9 * m), k = 4.7 * m;
    c
      ..drawCircle(o, k + 0.4 * m, Paint()..color = const Color(0xFF3A2415))
      ..drawCircle(o, k, Paint()..shader = RadialGradient(colors: const [Color(0xFF6E5636), Color(0xFFC6A973), Color(0xFFA98B58)], stops: [0.1 + 0.2 * ruf, 0.55, 1]).createShader(Rect.fromCircle(center: o, radius: k)));
    for (var i = 1; i < 5; i++) {
      final w = ruf * 0.35 * math.sin(t * 60 + i * 2) * m;
      c.drawCircle(o, math.max(0.1, k * i / 5 + w), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.16 * m..color = const Color(0x66402A18));
    }
    c.drawCircle(Offset(r.right - 1.6 * m, r.top + 1.5 * m), 0.55 * m, Paint()..color = dabei ? const Color(0xFFFFD27A) : const Color(0xFF7A5A34));
  }

  /// Die Glocke auf dem Tisch, links und rechts zwei Teegläser. [sprung] ist, wie hoch das Klopfen sie wirft.
  static void gedeck(Canvas c, Zaehlplan p, double sprung) {
    final m = p.m, s = Stift(c, 15);
    void schatten(Offset o, double w) => c.drawOval(Rect.fromCenter(center: o, width: w * (1 - 0.2 * sprung), height: w * 0.22), Paint()..color = const Color(0x55150C06)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 * m));
    for (final r in const [-1.0, 1.0]) {
      final o = p.glocke + Offset(r * 11.5 * m, -1 * m), hoch = Offset(0, -sprung * (r < 0 ? 1.5 : 1.1) * m);
      schatten(o + Offset(0, 2.2 * m), 6.4 * m);
      c
        ..save()
        ..translate(o.dx + hoch.dx, o.dy + hoch.dy)
        ..rotate(r * sprung * 0.06);
      s
        ..koerper(Path()..addOval(Rect.fromCenter(center: Offset(0, 1.9 * m), width: 6.2 * m, height: 1.5 * m)), const Color(0xFFE9E2D2), h: 0, kante: 0.08 * m)
        ..koerper(Path()..moveTo(-1.7 * m, -3 * m)..quadraticBezierTo(-0.9 * m, -0.6 * m, -1.5 * m, 1.6 * m)..quadraticBezierTo(0, 2.3 * m, 1.5 * m, 1.6 * m)..quadraticBezierTo(0.9 * m, -0.6 * m, 1.7 * m, -3 * m)..close(), const Color(0xFFB4642C), h: 0, kante: 0.1 * m, glanz: 0.3);
      c
        ..drawOval(Rect.fromCenter(center: Offset(0, -3 * m), width: 3.4 * m, height: 0.9 * m), Paint()..color = const Color(0xFFD98A48))
        ..drawLine(Offset(-1.05 * m, -2.2 * m), Offset(-0.75 * m, 1 * m), Paint()..strokeWidth = 0.3 * m..strokeCap = StrokeCap.round..color = const Color(0x88FFFFFF))
        ..restore();
    }
    final o = p.glocke;
    schatten(o + Offset(0, 2.6 * m), 10 * m);
    c
      ..save()
      ..translate(o.dx, o.dy - sprung * 0.7 * m);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-4.7 * m, 1.6 * m, 4.7 * m, 2.7 * m), Radius.circular(0.5 * m))), const Color(0xFF3A2415), h: 0)
      ..metall(Path()..moveTo(-4.1 * m, 1.7 * m)..cubicTo(-4 * m, -3.6 * m, 4 * m, -3.6 * m, 4.1 * m, 1.7 * m)..close(), _messing, h: 0)
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(-0.8 * m, -3.7 * m, 0.8 * m, -2.1 * m), Radius.circular(0.5 * m))), ton(_messing, 0.1), h: 0);
    c
      ..drawPath(Path()..moveTo(-2.7 * m, 0.4 * m)..quadraticBezierTo(-2.5 * m, -1.5 * m, -1.1 * m, -1.9 * m), Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 0.5 * m..color = const Color(0xB3FFF6DC))
      ..restore();
  }

  /// Eine gerufene Zahl in einer gezackten Blase. [seit] Sekunden, seit sie heraus ist.
  static void zahl(Canvas c, Offset o, double m, int n, double seit, {required bool dabei, int saat = 0}) {
    if (seit > 0.85) return;
    final auf = seit < 0.16 ? Curves.easeOutBack.transform(seit / 0.16) : 1.0, a = seit < 0.55 ? 1.0 : 1 - (seit - 0.55) / 0.3;
    final f = dabei ? const Color(0xFFFFD98A) : const Color(0xFFC3CBD6), z = MaterialZufall(saat * 31 + n);
    final r = 5.6 * m, blase = Path();
    const zacken = 13;
    for (var i = 0; i < zacken * 2; i++) {
      final d = Offset.fromDirection(i * math.pi / zacken, i.isEven ? r * z.zwischen(0.98, 1.18) : r * 0.8);
      i == 0 ? blase.moveTo(d.dx * 1.08, d.dy * 0.92) : blase.lineTo(d.dx * 1.08, d.dy * 0.92);
    }
    blase.close();
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dabei ? 0 : (saat.isEven ? -0.16 : 0.14))
      ..scale(auf * (dabei ? 1.12 : 0.92))
      ..drawPath(blase.shift(Offset(0.4, 0.7) * m), Paint()..color = Color.fromRGBO(0, 0, 0, 0.35 * a))
      ..drawPath(blase, Paint()..color = f.withValues(alpha: a))
      ..drawPath(blase, Paint()..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round..strokeWidth = 0.35 * m..color = const Color(0xFF2A1D14).withValues(alpha: a));
    final t = TextPainter(text: TextSpan(text: '$n', style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 60, height: 1, fontWeight: FontWeight.w700, color: const Color(0xFF2A1D14).withValues(alpha: a))), textDirection: ui.TextDirection.ltr)..layout();
    final k = 7.4 * m / t.height;
    c
      ..scale(k)
      ..translate(-t.width / 2, -t.height / 2);
    t.paint(c, Offset.zero);
    c.restore();
    t.dispose();
  }
}
