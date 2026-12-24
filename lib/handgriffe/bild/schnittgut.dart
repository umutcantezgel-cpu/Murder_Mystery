import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../aufschneiden_spiel.dart';
import 'stift.dart';

/// Briefe, ein Buch in Folie und die Schere mit dem Kranich. Maße wie in [AufschneidenSpiel], die Mitte im Ursprung.
abstract final class Schnittbild {
  /// Wie viel Platz das Ding samt Schere braucht.
  static Rect platz(Schnittgut g) => switch (g) {
    Schnittgut.folie => const Rect.fromLTRB(-28, -36, 28, 40),
    _ => const Rect.fromLTRB(-32, -36, 32, 36),
  };

  static const _lavendel = Color(0xFFEFE8EA), _alt = Color(0xFFDFCDA4);

  /// Unten: was drin ist und der Rücken. [auf] 0 bis 1, wie weit es offen steht.
  static void unten(Canvas c, Schnittgut g, double auf) {
    final s = Stift(c, 41);
    switch (g) {
      case Schnittgut.lavendel:
        final r = Path()..addRect(const Rect.fromLTRB(-29, -18.9, 29, 19));
        s
          ..schatten(r, h: 1.4, staerke: 0.6)
          ..koerper(r, ton(_lavendel, -0.3), h: 0);
        _blaetter(c, s, auf, const Color(0xFFF6EFDF), 2, const Color(0xFF3A4A6A), 25);
      case Schnittgut.kranich:
        final r = Path()..addRect(const Rect.fromLTRB(-29, -20, 29, 20));
        s
          ..schatten(r, h: 1.4, staerke: 0.6)
          ..koerper(r, ton(_alt, -0.34), h: 0);
        // Offen liegt die Klappe hinter dem, was herauskommt.
        if (_kipp(auf) < 0) _klappe(c, s, null, auf);
        _blaetter(c, s, auf, const Color(0xFFEFE3C6), 3, const Color(0xFF2A2018), 25);
      case Schnittgut.folie:
        _buch(c, s);
    }
  }

  static void _blaetter(Canvas c, Stift s, double auf, Color papier, int n, Color tinte, double halb) {
    final hoch = Curves.easeOutCubic.transform(auf);
    for (var i = n - 1; i >= 0; i--) {
      c
        ..save()
        ..translate(i * 0.9 - 0.6, 1.5 - hoch * (15 - i * 3.2))
        ..rotate((i - (n - 1) / 2) * 0.012 * hoch);
      s
        ..papier(Path()..addRect(Rect.fromLTRB(-halb, -18, halb, 16)), ton(papier, -0.03 * i), h: 0.25, fasern: 40)
        ..schrift(Rect.fromLTRB(-halb + 4, -14, halb - 5, 10), 5, tinte.withValues(alpha: 0.75), breite: 0.2)
        // Der alte Knick.
        ..strich(Offset(-halb, -1), Offset(halb, -1), const Color(0x22000000), 0.35);
      c.restore();
    }
  }

  /// Oben: Vorderseite, Klappe oder Folie. [weit]: so weit ist geschnitten.
  static void oben(Canvas c, AufschneidenSpiel spiel, double auf) {
    final s = Stift(c, 43);
    switch (spiel.was) {
      case Schnittgut.lavendel:
        _vorderseite(c, s);
        _streifen(c, s, spiel, auf);
      case Schnittgut.kranich:
        _taschen(c, s);
        if (_kipp(auf) >= 0) _klappe(c, s, spiel, auf);
      case Schnittgut.folie:
        _folie(c, s, spiel, auf);
    }
  }

  static void _vorderseite(Canvas c, Stift s) {
    final r = Path()..addRect(const Rect.fromLTRB(-29, -18.2, 29, 19));
    s.papier(r, _lavendel, h: 0.12, fasern: 90);
    // Neun Jahre in einer Posttasche: runde Ecken und Falten.
    for (final (a, b) in const [(Offset(-29, 9), Offset(-19, 19)), (Offset(21, 19), Offset(29, 12)), (Offset(-12, 19), Offset(-7, 6))]) {
      s
        ..strich(a, b, const Color(0x33604A58), 0.22)
        ..strich(a + const Offset(0.2, 0.2), b + const Offset(0.2, 0.2), const Color(0x66FFFFFF), 0.18);
    }
    s
      ..hauch(const Offset(24, 16), 6, const Color(0x22806040))
      ..hauch(const Offset(-25, 12), 7, const Color(0x1C806040));
    // Ein Zweig Lavendel, mit einem Faden angebunden, längst trocken.
    c
      ..save()
      ..translate(20, 8.5)
      ..rotate(-0.5);
    s.strang(Path()..moveTo(-6, 5)..quadraticBezierTo(-1, 1, 1.5, -7), const Color(0xFF7F8A68), 0.4);
    for (var i = 0; i < 9; i++) {
      for (final v in const [-1.0, 1.0]) {
        s.koerper(ovalPfad(Offset(0.2 + i * 0.16 + v * 0.75, -1.4 - i * 0.72), 1.2, 0.95), misch(const Color(0xFF8B79A8), const Color(0xFFB0A0C4), i / 9), h: 0.12);
      }
    }
    c.restore();
  }

  /// Der abgeschnittene Rand rollt sich nach oben weg.
  static void _streifen(Canvas c, Stift s, AufschneidenSpiel spiel, double auf) {
    final x = spiel.durch ? 29.0 : spiel.ort.dx;
    if (x < 29) {
      final rest = Path()..addRect(Rect.fromLTRB(x, -19, 29, -18.1));
      s.papier(rest, _lavendel, h: 0, fasern: 10);
    }
    if (spiel.geschnitten <= 0.5) return;
    c.save();
    if (spiel.durch) {
      c
        ..translate(auf * 7, -auf * 16)
        ..rotate(auf * 0.28);
    }
    final p = Path()..moveTo(-29, -19.6);
    for (var i = 0; i <= 24; i++) {
      final t = i / 24;
      p.lineTo(-29 + (x + 29) * t, -19.2 - (1 - t) * 1.6 - math.sin(t * math.pi) * 0.7);
    }
    c
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Color.fromRGBO(70, 50, 66, 0.35 * (1 - auf)))
      ..drawPath(p.shift(const Offset(0, -0.35)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = ton(_lavendel, 0.1).withValues(alpha: 1 - auf))
      ..restore();
    s.strich(const Offset(-29, -18.1), Offset(x, -18.1), const Color(0xAA3B2A38), 0.3);
  }

  static void _taschen(Canvas c, Stift s) {
    // Die drei unteren Klappen eines gefalteten Bogens.
    final r = Path()..addPolygon(const [Offset(-29, -6), Offset(-9, 7), Offset(0, 11), Offset(9, 7), Offset(29, -6), Offset(29, 20), Offset(-29, 20)], true);
    s
      ..papier(r, _alt, h: 0.12, fasern: 110)
      ..strich(const Offset(-29, 20), const Offset(-4, 3), const Color(0x55604A28), 0.24)
      ..strich(const Offset(29, 20), const Offset(4, 3), const Color(0x55604A28), 0.24)
      ..hauch(const Offset(-22, 15), 7, const Color(0x2A7A5624))
      ..hauch(const Offset(20, 14), 9, const Color(0x227A5624));
  }

  static final _klappenform = Path()
    ..moveTo(-29, -20)
    ..lineTo(29, -20)
    ..lineTo(29, -5)
    ..lineTo(10, 7)
    ..quadraticBezierTo(0, 13.5, -10, 7)
    ..lineTo(-29, -5)
    ..close();

  static double _kipp(double auf) => math.cos(math.pi * 0.86 * Curves.easeInOut.transform(auf));

  /// Sie klappt nach oben, dabei sieht man irgendwann die Innenseite.
  static void _klappe(Canvas c, Stift s, AufschneidenSpiel? spiel, double auf) {
    final kipp = _kipp(auf), innen = kipp < 0;
    c
      ..save()
      ..translate(0, -20)
      ..scale(1, kipp.abs() < 0.03 ? 0.03 : kipp)
      ..translate(0, 20);
    s.schatten(_klappenform, h: 0.35 + auf, staerke: 0.5);
    s.papier(_klappenform, innen ? ton(_alt, 0.16) : ton(_alt, 0.05), h: 0, fasern: 90);
    if (!innen) {
      s.strich(const Offset(-29, -12), const Offset(29, -12.6), const Color(0x22604A28), 0.3);
      _siegel(c, s, const Offset(0, 5.4));
    }
    c.restore();
    // Was die Schere schon gelöst hat, steht ein wenig ab.
    if (auf <= 0 && spiel != null && spiel.geschnitten > 0.5) {
      final p = Path();
      for (final (i, o) in spiel.bahn.indexed) {
        if (spiel.stelle(spiel.geschnitten).dx < o.dx) break;
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c
        ..drawPath(p.shift(const Offset(0.1, 0.5)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0x77301D0C)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.35))
        ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0xCC3A2612));
    }
  }

  /// Ein Siegel mit einem Kranich auf einem Bein.
  static void _siegel(Canvas c, Stift s, Offset o) {
    const wachs = Color(0xFF7A4A2E);
    c
      ..save()
      ..translate(o.dx, o.dy);
    s
      ..koerper(s.klecks(Offset.zero, 7.4, 7.1, ecken: 22, unruhe: 0.07), wachs, h: 0.7, glanz: 0.4)
      ..linie(kreisPfad(Offset.zero, 5.5), ton(wachs, -0.42), 0.36)
      ..linie(kreisPfad(const Offset(0.12, 0.16), 5.5), ton(wachs, 0.4).withValues(alpha: 0.7), 0.2);
    for (final (d, f) in [(const Offset(0.16, 0.2), ton(wachs, -0.5)), (Offset.zero, ton(wachs, 0.34))]) {
      c
        ..save()
        ..translate(d.dx, d.dy)
        ..scale(0.44);
      kranich(c, f);
      c.restore();
    }
    c.restore();
  }

  /// Der Kranich im Ganzen, etwa zwanzig Einheiten hoch.
  static void kranich(Canvas c, Color f) {
    final voll = Paint()..color = f, linie = Paint()..color = f..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 1.1;
    c
      ..drawPath(
        Path()
          ..moveTo(-1.5, 1.6)
          ..cubicTo(-0.6, -2.4, 4.4, -2.6, 8.4, 1.8)
          ..cubicTo(6.4, 1.8, 5.4, 2.4, 4.8, 3.6)
          ..cubicTo(2.6, 4.6, -0.6, 4, -1.5, 1.6)
          ..close(),
        voll,
      )
      ..drawPath(Path()..moveTo(-0.9, 1.4)..cubicTo(-4.8, -0.4, 0.4, -4.4, -2.4, -7.4), linie)
      ..drawCircle(const Offset(-2.7, -7.9), 1.05, voll)
      ..drawPath(Path()..moveTo(-3.2, -8.5)..lineTo(-7.6, -7.4)..lineTo(-3.2, -7.4)..close(), voll)
      ..drawPath(Path()..moveTo(1.6, 3.8)..lineTo(1.4, 10), linie..strokeWidth = 0.7)
      ..drawPath(Path()..moveTo(2.8, 3.8)..lineTo(4.6, 6.2)..lineTo(1.8, 7.4), linie)
      ..drawPath(Path()..moveTo(-0.4, 10.2)..lineTo(3, 10), linie);
  }

  static void _buch(Canvas c, Stift s) {
    const leinen = Color(0xFF34485A);
    s
      ..schatten(Path()..addRect(const Rect.fromLTRB(-20, -26.5, 20, 26.5)), h: 2.2, staerke: 0.6)
      // Der Schnitt der Seiten.
      ..koerper(Path()..addRect(const Rect.fromLTRB(-18.4, -25.4, 20.7, 27.4)), const Color(0xFFE8DDC4), h: 0);
    for (var i = 0; i < 6; i++) {
      s.strich(Offset(-18, 26.5 + i * 0.15), Offset(20.6, 26.5 + i * 0.15), const Color(0x44806A48), 0.06);
    }
    final deckel = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-20, -26.5, 20, 26.5), const Radius.circular(0.7)));
    s
      ..koerper(deckel, leinen, h: 0.3)
      ..koernung(deckel, 900, const Color(0x22FFFFFF), const Color(0x33000000));
    c.drawRect(const Rect.fromLTRB(-20, -26.5, -15.6, 26.5), Paint()..color = const Color(0x44101820));
    s.strich(const Offset(-15.6, -26.5), const Offset(-15.6, 26.5), const Color(0x55000000), 0.3);
    // Das Schild mit der Zahl, sonst steht nichts darauf.
    s.papier(eckPfad(const Offset(2, -9), 19, 12, 0.4), const Color(0xFFF2E9D2), h: 0.1, fasern: 30);
    c.drawRect(Rect.fromCenter(center: const Offset(2, -9), width: 17.4, height: 10.4), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..color = const Color(0xFF6B2F3C));
    final t = TextPainter(text: const TextSpan(text: '100', style: TextStyle(fontFamily: 'Alegreya', fontSize: 70, color: Color(0xFF2B2A33))), textDirection: TextDirection.ltr)..layout();
    c
      ..save()
      ..translate(2, -9)
      ..scale(0.1);
    t.paint(c, Offset(-t.width / 2, -t.height / 2));
    c.restore();
    t.dispose();
  }

  static void _folie(Canvas c, Stift s, AufschneidenSpiel spiel, double auf) {
    c.saveLayer(const Rect.fromLTRB(-60, -60, 80, 70), Paint()..color = Color.fromRGBO(0, 0, 0, 1 - math.max(0, auf - 0.55) / 0.45));
    if (auf > 0) {
      // Sie rutscht nach rechts vom Buch und knautscht dabei.
      final k = Curves.easeIn.transform(auf);
      c
        ..translate(k * 34, k * 5)
        ..rotate(k * 0.16)
        ..scale(1 - k * 0.35, 1);
    }
    const r = Rect.fromLTRB(-21.2, -27.6, 21.6, 28.2);
    c
      ..drawRect(r, Paint()..color = const Color(0x24DCEBF5))
      ..drawRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.45..color = const Color(0x66F4FAFF));
    // Glanz in breiten Bahnen und kleine Falten an den Ecken.
    c
      ..save()
      ..clipRect(r);
    for (final (x, w, a) in const [(-16.0, 5.0, 0.2), (-8.0, 1.6, 0.14), (9.0, 7.0, 0.13), (17.5, 1.2, 0.22)]) {
      c.drawPath(Path()..addPolygon([Offset(x, -28), Offset(x + w, -28), Offset(x + w - 13, 29), Offset(x - 13, 29)], true), Paint()..color = Color.fromRGBO(255, 255, 255, a));
    }
    for (final e in [r.topRight, r.bottomLeft, r.bottomRight, r.topLeft]) {
      for (var i = 0; i < 6; i++) {
        final w = (Offset.zero - e).direction + s.z.zwischen(-0.6, 0.6), l = s.z.zwischen(4, 11);
        s
          ..strich(e, e + Offset.fromDirection(w, l), const Color(0x55FFFFFF), 0.16)
          ..strich(e + const Offset(0.2, 0.25), e + Offset.fromDirection(w, l * 0.9), const Color(0x2A000000), 0.16);
      }
    }
    c.restore();
    // Der Schnitt klafft.
    if (spiel.geschnitten > 0.5) {
      final p = Path();
      var w = 0.0;
      for (final (i, o) in spiel.bahn.indexed) {
        if (i > 0) w += (o - spiel.bahn[i - 1]).distance;
        if (w > spiel.geschnitten) break;
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c
        ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..strokeJoin = StrokeJoin.round..color = const Color(0x55101820))
        ..drawPath(p.shift(const Offset(-0.5, -0.3)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.35..strokeJoin = StrokeJoin.round..color = const Color(0xCCFFFFFF));
    }
    c.restore();
  }

  /// Wo noch geschnitten wird: eine feine Strichlinie.
  static void linie(Canvas c, AufschneidenSpiel spiel, double uhr) {
    final p = Paint()..strokeWidth = 0.42..strokeCap = StrokeCap.round..color = const Color(0xB0C0561E);
    for (var w = spiel.geschnitten + 2.6; w < spiel.laenge; w += 2.4) {
      c.drawLine(spiel.stelle(w), spiel.stelle(math.min(spiel.laenge, w + 1.2)), p);
    }
  }

  /// Die Schere mit dem Kranich, die Spitze im Ursprung, sie zeigt nach rechts. [offen] 0 bis 1.
  static void schere(Canvas c, double offen) {
    const gold = Color(0xFFC79A3E), stahl = Color(0xFFC9D0D6);
    final s = Stift(c, 17), w = 0.05 + offen * 0.3;
    for (final v in const [1.0, -1.0]) {
      c
        ..save()
        ..translate(-14, 0)
        ..rotate(w * v);
      // Die Klinge ist der Schnabel, der Griff sind Hals, Leib und Beine.
      s.metall(Path()..moveTo(14.4, 0)..lineTo(0.4, -1.5 * v)..lineTo(-1.6, 0.4 * v)..close(), stahl, h: 0.5);
      if (v > 0) {
        s
          ..koerper(Path()..moveTo(1.8, 1.4)..cubicTo(-1, 2.7, -6, 1.6, -9, 3.4)..cubicTo(-7, 5.2, -2.4, 4.6, 0.6, 2.8)..close(), gold, h: 0.5, glanz: 0.5)
          ..strang(Path()..moveTo(-8, 3.6)..quadraticBezierTo(-12, 4.4, -14, 4), gold, 1.1);
      } else {
        s
          ..strang(Path()..moveTo(-1, -1)..cubicTo(-5, -1.4, -8, -5, -13.6, -4.2), gold, 1.5)
          ..kreis(const Offset(-1.2, -1), 1.7, gold);
      }
      final ring = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCenter(center: Offset(-17.4, 4.4 * v), width: 8.6, height: 6.6))
        ..addOval(Rect.fromCenter(center: Offset(-17.4, 4.4 * v), width: 6, height: 4.1));
      s.koerper(ring, gold, h: 0.55, glanz: 0.5);
      c.restore();
    }
    // Der Kopf sitzt über der Schraube, das Auge ist die Schraube.
    c
      ..save()
      ..translate(-14.4, 0);
    s
      ..koerper(ovalPfad(Offset.zero, 5.4, 4.4), gold, h: 0.45, glanz: 0.6)
      ..kreis(const Offset(0.5, -0.4), 0.95, const Color(0xFF2B1D0C))
      ..kreis(const Offset(0.25, -0.7), 0.3, const Color(0xFFFFFFFF))
      ..linie(Path()..moveTo(-2.1, 1)..quadraticBezierTo(-0.6, 1.9, 1.6, 1.3), ton(gold, -0.45), 0.22);
    c.restore();
  }

  /// Der Tisch darunter.
  static void tisch(Canvas c, Size s, Rect frei, Offset mitte) {
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.radial(mitte + const Offset(-8, -12), s.longestSide * 0.62, const [Color(0x33FFE2B0), Color(0x00000000), Color(0xB0060308)], const [0, 0.42, 1]));
  }
}
