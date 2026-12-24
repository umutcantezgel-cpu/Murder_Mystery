import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../schleifen_spiel.dart';
import 'schnittgut.dart';
import 'stift.dart';

/// Wo am Schleifstein was ist.
class Schleifplan {
  Schleifplan(Rect frei) {
    if (frei.height > frei.width * 0.9) {
      m = math.min(frei.width / 52, frei.height / 84);
      radius = 18.5 * m;
      nabe = Offset(frei.center.dx, frei.top + (19 + 18.5) * m);
      pedal = Rect.fromCenter(center: Offset(frei.center.dx, nabe.dy + 30 * m), width: 26 * m, height: 8 * m);
    } else {
      m = math.min(frei.width / 92, frei.height / 46);
      radius = 15 * m;
      nabe = Offset(frei.center.dx - 12 * m, frei.top + (12.5 + 15) * m);
      pedal = Rect.fromCenter(center: Offset(nabe.dx + 36 * m, frei.top + 39 * m), width: 25 * m, height: 7.5 * m);
    }
  }

  late final double m, radius;
  late final Offset nabe;
  late final Rect pedal;

  /// Oben auf dem Stein liegt die Klinge auf.
  Offset get scheitel => nabe - Offset(0, radius);

  /// So lang ist eine Klinge, und so viel größer als sonst ist die Schere.
  double get gross => 1.22 * m;
  double get klinge => 13.4 * gross;
}

/// Der Heizungsraum mit einem Schleifstein, den man mit dem Fuß antreibt.
abstract final class Schleifbank {
  static const _holz = Color(0xFF7A5230), _eisen = Color(0xFF4B5058), _stein = Color(0xFFA79B86);

  static void raum(Canvas c, Size g, Schleifplan p) {
    final s = Stift(c, 51), z = MaterialZufall(51), m = p.m, boden = p.nabe.dy + p.radius + 4 * m;
    // Ziegel, weiß getüncht und alt.
    final wand = Rect.fromLTRB(0, 0, g.width, boden);
    c.drawRect(wand, Paint()..color = const Color(0xFF3A342E));
    for (var y = 0.0, r = 0; y < boden; y += 3.5 * m, r++) {
      for (var x = r.isEven ? -4 * m : -8 * m; x < g.width; x += 8 * m) {
        final f = misch(const Color(0xFF7B6A58), const Color(0xFF5E5145), z.naechste());
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.2 * m, y + 0.2 * m, 7.6 * m, 3.1 * m), Radius.circular(0.3 * m)), Paint()..color = f);
        c.drawRect(Rect.fromLTWH(x + 0.4 * m, y + 0.3 * m, 7 * m, 0.25 * m), Paint()..color = const Color(0x22FFFFFF));
      }
    }
    // Zwei Rohre mit Muffen, an einem hängt eine Uhr für den Druck.
    for (final (i, y) in [p.scheitel.dy - 15 * m, p.scheitel.dy - 9.5 * m].indexed) {
      final f = i == 0 ? const Color(0xFF9A6A3C) : const Color(0xFF6E7A80), d = (i == 0 ? 2.4 : 1.7) * m;
      s.metall(Path()..addRect(Rect.fromLTRB(-2, y - d / 2, g.width + 2, y + d / 2)), f, h: 0.6 * m);
      for (var x = 7 * m + i * 9 * m; x < g.width; x += 31 * m) {
        s.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 2.2 * m, height: d * 1.5), Radius.circular(0.3 * m))), ton(f, 0.12), h: 0.2 * m);
      }
    }
    final uhr = Offset(g.width - 8 * m, p.scheitel.dy - 9.5 * m);
    s
      ..koerper(Path()..addOval(Rect.fromCircle(center: uhr, radius: 3.6 * m)), const Color(0xFFB98F43), h: 0.6 * m)
      ..koerper(Path()..addOval(Rect.fromCircle(center: uhr, radius: 2.9 * m)), const Color(0xFFEDE3CB), h: 0, tief: 0.1);
    for (var i = 0; i < 9; i++) {
      final d = Offset.fromDirection(math.pi * 0.75 + i * math.pi * 1.5 / 8);
      s.strich(uhr + d * 2 * m, uhr + d * 2.5 * m, const Color(0xFF2B221A), 0.2 * m);
    }
    s.strich(uhr, uhr + Offset.fromDirection(math.pi * 0.8) * 2 * m, const Color(0xFF8A3A1A), 0.3 * m);

    // Der Boden aus Steinplatten.
    final unten = Rect.fromLTRB(0, boden, g.width, g.height);
    c.drawRect(unten, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5C564E), Color(0xFF2B2723)]).createShader(unten));
    for (var i = 1; i < 7; i++) {
      final y = boden + math.pow(i / 6.5, 1.5) * (g.height - boden);
      s.strich(Offset(0, y), Offset(g.width, y), const Color(0x55000000), 0.25 * m);
    }
    for (var i = -7; i < 8; i++) {
      s.strich(Offset(g.width / 2 + i * 9 * m, boden), Offset(g.width / 2 + i * 22 * m, g.height), const Color(0x44000000), 0.25 * m);
    }
    // Das Licht einer nackten Birne.
    final alles = Offset.zero & g, hell = Alignment((p.nabe.dx / g.width) * 2 - 1, (p.scheitel.dy / g.height) * 2 - 1);
    c
      ..drawRect(alles, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(center: hell, radius: 0.75, colors: const [Color(0x40FFD9A0), Color(0x00FFD9A0)]).createShader(alles))
      ..drawRect(alles, Paint()..shader = RadialGradient(center: hell, radius: 1.05, colors: const [Color(0x00000000), Color(0xB3050403)], stops: const [0.35, 1]).createShader(alles));

    // Der hintere Bock.
    _bein(s, p.nabe + Offset(-3 * m, 0), Offset(p.nabe.dx - 17 * m, boden + 1.5 * m), 3.2 * m, ton(_holz, -0.35));
    _bein(s, p.nabe + Offset(3 * m, 0), Offset(p.nabe.dx + 17 * m, boden + 1.5 * m), 3.2 * m, ton(_holz, -0.35));
  }

  static void _bein(Stift s, Offset a, Offset b, double d, Color f) {
    final q = Offset.fromDirection((b - a).direction + math.pi / 2, d / 2);
    s.koerper(Path()..addPolygon([a + q, b + q, b - q, a - q], true), f, h: d * 0.2);
  }

  /// Der Stein selbst, als Bild, das sich dann dreht. Die Mitte liegt in der Mitte.
  static void rad(Canvas c, double r) {
    final s = Stift(c, 23), z = MaterialZufall(23), kreis = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    c.drawPath(kreis, Paint()..shader = RadialGradient(colors: [ton(_stein, -0.12), _stein, ton(_stein, -0.3)], stops: const [0.2, 0.86, 1]).createShader(Rect.fromCircle(center: Offset.zero, radius: r)));
    c
      ..save()
      ..clipPath(kreis);
    for (var i = 0; i < 620; i++) {
      final o = Offset.fromDirection(z.zwischen(0, math.pi * 2), r * math.sqrt(z.naechste()));
      c.drawCircle(o, r * z.zwischen(0.004, 0.016), Paint()..color = i % 3 == 0 ? const Color(0x55FFF4DC) : const Color(0x44302418));
    }
    // Rillen und ein paar Scharten, an denen man sieht, dass er läuft.
    for (var i = 0; i < 7; i++) {
      c.drawCircle(Offset.zero, r * (0.4 + i * 0.09), Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.008..color = const Color(0x22000000));
    }
    for (final (w, lang) in const [(0.4, 0.2), (1.9, 0.12), (3.1, 0.26), (4.6, 0.15), (5.5, 0.1)]) {
      final d = Offset.fromDirection(w), q = Offset.fromDirection(w + 1.3);
      s.strich(d * r * 0.72, d * r * 0.72 + q * r * lang, const Color(0x66403020), r * 0.022);
    }
    c.restore();
    s
      ..metall(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.27)), _eisen, h: 0)
      ..koerper(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r * 0.11)), ton(_eisen, 0.2), h: 0);
    for (var i = 0; i < 4; i++) {
      s.koerper(Path()..addOval(Rect.fromCircle(center: Offset.fromDirection(i * math.pi / 2 + 0.4, r * 0.19), radius: r * 0.032)), const Color(0xFF8D949C), h: 0);
    }
  }

  /// Was vor dem Stein steht: Kurbel, Stange, Trog, Pedal.
  static void gestell(Canvas c, Schleifplan p, double lauf, double tritt) {
    final s = Stift(c, 31), m = p.m, kurbel = p.nabe + Offset.fromDirection(lauf, p.radius * 0.2), senkt = tritt * 1.6 * m;
    // Der Trog mit Wasser, durch den der Stein läuft.
    final trog = Rect.fromCenter(center: p.nabe + Offset(0, p.radius * 0.94), width: p.radius * 1.5, height: p.radius * 0.4);
    s.koerper(Path()..addPolygon([trog.topLeft, trog.topRight, trog.bottomRight - Offset(2 * m, 0), trog.bottomLeft + Offset(2 * m, 0)], true), _holz, h: 0.8 * m);
    s
      ..strich(trog.centerLeft + Offset(1.1 * m, 0.4 * m), trog.centerRight - Offset(1.1 * m, -0.4 * m), const Color(0x44000000), 0.3 * m)
      ..metall(Path()..addRect(Rect.fromLTRB(trog.left - 0.4 * m, trog.top - 0.1 * m, trog.right + 0.4 * m, trog.top + 1.1 * m)), _eisen, h: 0.2 * m);
    // Die Stange vom Pedal zur Kurbel, danach das Pedal selbst, gusseisern wie an einer Nähmaschine.
    final r = p.pedal.translate(0, senkt * 0.4), gelenk = Offset(r.center.dx, r.top + 1.2 * m);
    s.strang(Path()..moveTo(kurbel.dx, kurbel.dy)..lineTo(gelenk.dx, gelenk.dy), _eisen, 1.2 * m, h: 0.5 * m);
    s.koerper(Path()..addOval(Rect.fromCircle(center: kurbel, radius: 1.3 * m)), ton(_eisen, 0.25), h: 0.3 * m);
    final platte = Path()
      ..fillType = PathFillType.evenOdd
      ..addPolygon([r.topLeft + Offset(2.4 * m, senkt), r.topRight + Offset(-2.4 * m, senkt), r.bottomRight + Offset(0, senkt * 0.3), r.bottomLeft + Offset(0, senkt * 0.3)], true);
    s.schatten(Path()..addPolygon([r.topLeft + Offset(2 * m, 1.5 * m), r.topRight + Offset(-2 * m, 1.5 * m), r.bottomRight + Offset(0.6 * m, 1.5 * m), r.bottomLeft + Offset(-0.6 * m, 1.5 * m)], true), h: 0.8 * m, staerke: 0.55);
    for (var i = 0; i < 6; i++) {
      for (var k = 0; k < 2; k++) {
        final t = (k + 0.5) / 2, w = ui.lerpDouble(r.width - 6 * m, r.width - 2.4 * m, t)!, x = r.center.dx + ((i + 0.5) / 6 - 0.5) * w;
        platte.addOval(Rect.fromCenter(center: Offset(x, ui.lerpDouble(r.top + senkt, r.bottom + senkt * 0.3, 0.25 + t * 0.5 + (k == 0 ? -0.02 : 0.04))!), width: w / 6 * 0.62, height: r.height * 0.27));
      }
    }
    s.metall(platte, ton(_eisen, 0.06), h: 0);
  }

  /// Die Schere quer über dem Stein. Die Klinge unten zeigt noch Glanz, wo sie scharf ist.
  static void schere(Canvas c, Schleifplan p, SchleifenSpiel spiel, double t) {
    final k = p.gross, lang = p.klinge, dreh = spiel.wende;
    // Beim Umdrehen wird sie in der Mitte schmal, wie eine Karte.
    final flach = dreh > 0 ? (2 * dreh - 1).abs().clamp(0.06, 1.0) : 1.0;
    final spitze = p.scheitel + Offset((1 - spiel.wo) * lang, -spiel.hoch * lang * 0.62 - 0.3 * k);
    c
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..scale(k, k * flach)
      // Um die Schraube gedreht, bis die untere Klinge waagerecht liegt.
      ..translate(-14, 0)
      ..rotate(-0.245)
      ..translate(14, 0);
    Schnittbild.schere(c, 0.65);
    c
      ..restore()
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..scale(k, k * flach);
    // Der Rand der unteren Klinge, Stück für Stück, vom Gelenk zur Spitze.
    final werte = spiel.scharf[dreh > 0.5 ? 0 : spiel.klinge];
    for (var i = 0; i < SchleifenSpiel.stuecke; i++) {
      final a = Offset(-13.4 + i * 13.4 / SchleifenSpiel.stuecke, 0.3 - 0.012 * i), b = Offset(-13.4 + (i + 1) * 13.4 / SchleifenSpiel.stuecke, 0.288 - 0.012 * i), s = werte[i];
      c.drawLine(a, b, Paint()..strokeWidth = 0.55..color = Color.lerp(const Color(0xFF5E5A54), const Color(0xFFF7FBFF), s)!);
      if (s <= 0) c.drawLine(a + const Offset(0.12, 0.2), b + const Offset(-0.12, 0.28), Paint()..strokeWidth = 0.16..color = const Color(0xFF3A3630));
      // Ein Blitzen dort, wo sie noch schneiden würde.
      final blitz = math.pow(math.max(0, math.sin(t * 2.6 - i * 0.5)), 14) * s;
      if (blitz > 0.04) {
        final o = Offset.lerp(a, b, 0.5)!, f = Paint()..strokeWidth = 0.14..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 255, 255, blitz.toDouble());
        c
          ..drawLine(o - Offset(0, 1.5 * blitz), o + Offset(0, 1.5 * blitz), f)
          ..drawLine(o - Offset(0.9 * blitz, 0), o + Offset(0.9 * blitz, 0), f);
      }
    }
    c.restore();
  }

  /// Funken fliegen dorthin, wohin der Stein läuft.
  static void funken(Canvas c, Offset o, double m, double t, double kraft) {
    if (kraft <= 0) return;
    double wuerfel(int a, int b) {
      final h = math.sin(a * 127.1 + b * 311.7) * 43758.5453;
      return h - h.floorToDouble();
    }

    final gruppen = [<Offset>[], <Offset>[], <Offset>[]];
    for (var i = 0; i < (30 + 46 * kraft).round(); i++) {
      final leben = 0.32 + 0.4 * wuerfel(i, 1), takt = t / leben + wuerfel(i, 2), nr = takt.floor(), q = takt - nr;
      final w = -0.52 + 0.62 * wuerfel(i * 3 + nr, 4), v = (15 + 24 * wuerfel(i + nr * 5, 6)) * m * (0.5 + 0.5 * kraft);
      Offset wo(double x) => o + Offset.fromDirection(w, v * Curves.easeOut.transform(x)) + Offset(0, 11 * m * x * x);
      gruppen[q < 0.3 ? 0 : (q < 0.66 ? 1 : 2)]
        ..add(wo(math.max(0, q - 0.16)))
        ..add(wo(q));
    }
    for (final (i, (f, b)) in const [(Color(0xFFFFF6DC), 0.34), (Color(0xEEFFC45E), 0.28), (Color(0xAAFF8632), 0.2)].indexed) {
      c.drawPoints(ui.PointMode.lines, gruppen[i], Paint()..blendMode = BlendMode.plus..strokeCap = StrokeCap.round..strokeWidth = b * m..color = f);
    }
    final r = (3.4 + 1.2 * math.sin(t * 47)) * m * (0.6 + 0.4 * kraft);
    c
      ..drawCircle(o, r, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0xFFFFFFFF), Color(0xAAFFD583), Color(0x00FF9A3C)], stops: [0.08, 0.36, 1]).createShader(Rect.fromCircle(center: o, radius: r)))
      ..drawCircle(o, 24 * m, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 170, 80, 0.26 * kraft), const Color(0x00FFAA50)]).createShader(Rect.fromCircle(center: o, radius: 24 * m)));
  }
}
