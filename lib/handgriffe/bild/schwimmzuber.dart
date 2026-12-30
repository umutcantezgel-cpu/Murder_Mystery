import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../schwimmprobe_spiel.dart' show Schwimmer, Schwimmkoerper, Schwimmlast;
import 'stift.dart';

/// Ein aufgeschnittener Zuber im Bootshaus, eine Puppe am Seil, eine Weste mit sechs Taschen und ein Korb voller Korken.
abstract final class Schwimmzuber {
  static const holz = Color(0xFF8A5C34), kork = Color(0xFFC99A62), messing = Color(0xFFD2A24A), leinen = Color(0xFFE3D3AE);

  /// Wand, Regal und Laterne, dazu der leere Zuber: alles, was stillsteht.
  static void still(Canvas c, Size g, Rect zuber, double wasser, double k, Offset korb, Offset kurbel) {
    final s = Stift(c, 41), z = math.Random(17), boden = zuber.bottom + 0.6 * k;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, g.height), const [Color(0xFF1C1A20), Color(0xFF3A2E28), Color(0xFF2A211E)], const [0, 0.62, 1]));
    // Bretterwand.
    for (var x = 0.0; x < g.width; x += (6.4 + z.nextDouble() * 2.2) * k) {
      c.drawRect(Rect.fromLTRB(x, 0, x + 0.26 * k, boden), Paint()..color = const Color(0x66100C0C));
      for (var i = 0; i < 3; i++) {
        final y = z.nextDouble() * boden;
        c.drawLine(Offset(x + 2 * k, y), Offset(x + 2.2 * k, y + 8 * k), Paint()..strokeWidth = 0.14 * k..color = const Color(0x22FFE0B0));
      }
    }
    // Zwei Ruder lehnen an der Wand, daneben hängt ein Tau.
    for (final (x, w) in [(zuber.left - 7 * k, 0.09), (zuber.right + 6.4 * k, -0.07)]) {
      if (x < -2 || x > g.width + 2) continue;
      c
        ..save()
        ..translate(x, boden)
        ..rotate(w);
      s
        ..koerper(eckPfad(Offset(0, -24 * k), 1.1 * k, 46 * k, 0.5 * k), const Color(0xFF6E4A2B), h: 0.5 * k)
        ..koerper(eckPfad(Offset(0, -52 * k), 3.4 * k, 15 * k, 1.5 * k), const Color(0xFF7C5532), h: 0.5 * k)
        ..koerper(eckPfad(Offset(0, -56 * k), 3.4 * k, 2.4 * k, 0.4 * k), const Color(0xFFB2403A), h: 0);
      c.restore();
    }
    // Der Fußboden, nass vom Üben.
    c.drawRect(Rect.fromLTRB(0, boden, g.width, g.height), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, g.height), const [Color(0xFF4A3626), Color(0xFF241A14)]));
    for (var i = 0; i < 5; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(z.nextDouble() * g.width, boden + (1.6 + z.nextDouble() * 3) * k), width: (6 + z.nextDouble() * 8) * k, height: 1.1 * k), Paint()..color = const Color(0x3389B4C4));
    }
    // Laternenlicht von oben links.
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset(zuber.center.dx, wasser - 14 * k), 58 * k, const [Color(0x66FFC46E), Color(0x22FFB050), Color(0x00FFB050)], const [0, 0.5, 1]));
    // Hinterwand des Zubers.
    final innen = Rect.fromLTRB(zuber.left + 1.8 * k, zuber.top, zuber.right - 1.8 * k, zuber.bottom - 2 * k);
    c.drawRect(innen, Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.bottomLeft, const [Color(0xFF6B4527), Color(0xFF3A2618)]));
    for (var x = innen.left; x < innen.right; x += 3.6 * k) {
      c.drawRect(Rect.fromLTWH(x, innen.top, 0.2 * k, innen.height), Paint()..color = const Color(0x55180E08));
    }
    c.drawRect(Rect.fromLTRB(innen.left, innen.top, innen.right, innen.top + 3 * k), Paint()..shader = ui.Gradient.linear(innen.topLeft, innen.topLeft + Offset(0, 3 * k), const [Color(0x88000000), Color(0x00000000)]));
    _korb(s, korb, k, hinten: true);
    // Ständer der Kurbel.
    s
      ..koerper(eckPfad(kurbel + Offset(0, 5.4 * k), 2.6 * k, 12 * k, 0.5 * k), const Color(0xFF5E3F27), h: 0.7 * k)
      ..koerper(eckPfad(kurbel + Offset(0, 11.2 * k), 9 * k, 1.8 * k, 0.6 * k), const Color(0xFF4C331F), h: 0.7 * k);
  }

  static void _korb(Stift s, Offset o, double k, {required bool hinten}) {
    final c = s.c;
    if (hinten) {
      c.drawOval(Rect.fromCenter(center: o, width: 15 * k, height: 4.4 * k), Paint()..color = const Color(0xFF3E2A18));
      return;
    }
    final p = Path()
      ..moveTo(o.dx - 7.6 * k, o.dy)
      ..quadraticBezierTo(o.dx, o.dy + 3.6 * k, o.dx + 7.6 * k, o.dy)
      ..lineTo(o.dx + 6 * k, o.dy + 7.6 * k)
      ..quadraticBezierTo(o.dx, o.dy + 9.6 * k, o.dx - 6 * k, o.dy + 7.6 * k)
      ..close();
    s.koerper(p, const Color(0xFFA9773F), h: 0.9 * k, glanz: 0.2);
    c
      ..save()
      ..clipPath(p);
    for (var y = 0; y < 6; y++) {
      for (var x = -4; x <= 4; x++) {
        final m = o + Offset((x + (y.isEven ? 0 : 0.5)) * 1.9 * k, (1.4 + y * 1.5) * k);
        c.drawArc(Rect.fromCenter(center: m, width: 1.8 * k, height: 1.3 * k), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.34 * k..color = const Color(0x77432B14));
      }
    }
    c.restore();
    s.strang(Path()..moveTo(o.dx - 7.6 * k, o.dy)..quadraticBezierTo(o.dx, o.dy + 3.6 * k, o.dx + 7.6 * k, o.dy), const Color(0xFFC08A4C), 1 * k, h: 0.4 * k);
  }

  /// Wo im Korb der Korken [i] liegt.
  static Offset imKorb(Offset korb, int i, double k) => korb + Offset(((i % 4) - 1.5) * 3.2 + (i ~/ 4) * 0.8, -0.6 - (i ~/ 4) * 2.2 + (i % 2) * 0.5) * k;

  static void korb(Canvas c, Offset o, int korken, double k) {
    for (var i = math.min(korken, 8) - 1; i >= 0; i--) {
      korkscheibe(c, imKorb(o, i, k), 1.7 * k, saat: i);
    }
    _korb(Stift(c, 7), o, k, hinten: false);
  }

  static void korkscheibe(Canvas c, Offset o, double r, {int saat = 0}) {
    final z = math.Random(saat * 7 + 3);
    c
      ..drawCircle(o + Offset(0.12 * r, 0.2 * r), r, Paint()..color = const Color(0x55000000))
      ..drawCircle(o, r, Paint()..color = ton(kork, -0.26))
      ..drawCircle(o - Offset(0.05, 0.08) * r, r * 0.9, Paint()..shader = ui.Gradient.radial(o - Offset(0.3, 0.4) * r, r * 1.4, [ton(kork, 0.12), kork]));
    for (var i = 0; i < 9; i++) {
      final a = z.nextDouble() * math.pi * 2, d = math.sqrt(z.nextDouble()) * r * 0.75;
      c.drawCircle(o + Offset.fromDirection(a, d), r * (0.05 + z.nextDouble() * 0.07), Paint()..color = const Color(0x99704A24));
    }
  }

  /// Die Kurbel: [dreh] in Bogenmaß. Sie leuchtet, wenn sie dran ist.
  static void kurbel(Canvas c, Offset o, double k, double dreh, {required bool bereit, required double t}) {
    final s = Stift(c, 5);
    if (bereit) s.hauch(o, (8 + math.sin(t * 3)) * k, const Color(0x55FFCB6B));
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k)
      ..rotate(dreh);
    s.koerper(Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: Offset.zero, radius: 5))..addOval(Rect.fromCircle(center: Offset.zero, radius: 3.9)), messing, h: 0.7, glanz: 0.5);
    for (var i = 0; i < 4; i++) {
      final d = Offset.fromDirection(i * math.pi / 2, 4.2);
      s.strang(Path()..moveTo(0, 0)..lineTo(d.dx, d.dy), ton(messing, -0.1), 0.9, h: 0.3);
    }
    s
      ..koerper(kreisPfad(Offset.zero, 1.3), const Color(0xFF6B4A2C), h: 0.4)
      ..koerper(kreisPfad(const Offset(4.5, 0), 1.5), const Color(0xFF9C3A30), h: 0.8, glanz: 0.5);
    c.restore();
  }

  static void wasserHinten(Canvas c, Rect zuber, double wasser, double k) {
    final r = Rect.fromLTRB(zuber.left + 1.8 * k, wasser, zuber.right - 1.8 * k, zuber.bottom - 2 * k);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF3F8C92), Color(0xFF1D4F60), Color(0xFF12333F)], const [0, 0.55, 1]));
    for (var i = 0; i < 3; i++) {
      final x = r.left + r.width * (0.2 + 0.28 * i);
      c.drawPath(vieleck([Offset(x, r.top), Offset(x + 5 * k, r.top), Offset(x + 9 * k, r.bottom), Offset(x - 1 * k, r.bottom)]), Paint()..color = const Color(0x12E8FFE8));
    }
  }

  /// Was vor der Puppe liegt: der Wasserschleier, die Wellen und der vordere Rand.
  static void wasserVorn(Canvas c, Rect zuber, double wasser, double k, double t, double wucht) {
    final l = zuber.left + 1.8 * k, r = zuber.right - 1.8 * k, u = zuber.bottom - 2 * k;
    double hoch(double x) => wasser + (math.sin(x / k * 0.42 + t * 2.1) * (0.24 + wucht * 1.1) + math.sin(x / k * 0.9 - t * 3.3) * (0.12 + wucht * 0.6)) * k;
    final p = Path()..moveTo(l, u)..lineTo(l, hoch(l)), kamm = Path()..moveTo(l, hoch(l));
    for (var x = l + k; x <= r; x += k) {
      p.lineTo(x, hoch(x));
      kamm.lineTo(x, hoch(x));
    }
    p..lineTo(r, hoch(r))..lineTo(r, u)..close();
    kamm.lineTo(r, hoch(r));
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(0, wasser), Offset(0, u), const [Color(0x553FA0A4), Color(0x88204F5E)]))
      ..drawPath(kamm.shift(Offset(0, 0.5 * k)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9 * k..color = const Color(0x44BFF2EA))
      ..drawPath(kamm, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.36 * k..color = const Color(0xCCE6FFF8));
    // Der aufgeschnittene Rand: links, rechts und unten Holz mit Reifen.
    final s = Stift(c, 9);
    for (final x in [zuber.left + 0.9 * k, zuber.right - 0.9 * k]) {
      s.koerper(eckPfad(Offset(x, zuber.center.dy), 2.2 * k, zuber.height, 0.6 * k), holz, h: 0.9 * k, glanz: 0.3);
      for (final f in const [0.16, 0.82]) {
        s.metall(eckPfad(Offset(x, zuber.top + zuber.height * f), 2.8 * k, 1.5 * k, 0.3 * k), messing, h: 0.4 * k);
      }
    }
    s.koerper(eckPfad(Offset(zuber.center.dx, zuber.bottom - 1 * k), zuber.width, 2.2 * k, 0.6 * k), ton(holz, -0.12), h: 0.9 * k, glanz: 0.2);
  }

  static void blasen(Canvas c, Offset o, double k, double t) {
    for (var i = 0; i < 7; i++) {
      final f = (t * 0.55 + i * 0.37) % 1, y = o.dy - f * 24 * k;
      c.drawCircle(Offset(o.dx + math.sin(t * 3 + i * 2) * 1.4 * k + (i - 3) * 0.9 * k, y), (0.4 + (i % 3) * 0.22) * k, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18 * k..color = Color.fromRGBO(220, 255, 250, 0.8 * (1 - f)));
    }
  }

  static void spritzer(Canvas c, Offset o, double k, double f) {
    if (f <= 0 || f >= 1) return;
    for (var i = 0; i < 12; i++) {
      final a = -math.pi / 2 + (i - 5.5) * 0.2, v = (13 + (i * 5) % 7) * k, p = o + Offset(math.cos(a) * v * f, math.sin(a) * v * f + 17 * k * f * f);
      c.drawCircle(p, 0.55 * k * (1 - f * 0.6), Paint()..color = Color.fromRGBO(210, 246, 244, 1 - f));
    }
  }

  // --- Die Puppen ----------------------------------------------------------------------------------

  static const _farbe = {'kartoffel': Color(0xFF3E6E8E), 'ruebe': Color(0xFF6A8A3E), 'sack': Color(0xFF96433C), 'holz': Color(0xFF5B4A8C)};

  /// Malt die Puppe um ihre Mitte. [laune] von minus eins (entsetzt) bis eins (stolz).
  static void puppe(Canvas c, Schwimmer p, Set<int> korken, {double laune = 0, int? glimmt, double t = 0}) {
    final s = Stift(c, 23), stoff = _farbe[p.art] ?? _farbe['kartoffel']!;
    bool traegt(Schwimmlast l) => p.lasten.contains(l);
    // Beine und Füße.
    for (final d in const [-1.0, 1.0]) {
      s.koerper(eckPfad(Offset(d * 2.1, 8.6), 2.7, 6.4, 1.2), ton(stoff, -0.2), h: 0.5);
      if (traegt(Schwimmlast.stiefel)) {
        s
          ..koerper(Path()..moveTo(d * 2.1 - 1.8, 8)..lineTo(d * 2.1 + 1.8, 8)..lineTo(d * 2.1 + 1.7, 11.6)..quadraticBezierTo(d * 2.1 + d * 4.4, 12, d * 2.1 + d * 4.2, 13.8)..lineTo(d * 2.1 - d * 1.8, 13.8)..close(), const Color(0xFF3A2A22), h: 0.8, glanz: 0.4)
          ..koerper(eckPfad(Offset(d * 2.1, 8.2), 4.2, 1.5, 0.5), const Color(0xFF6B4A34), h: 0.4);
      } else {
        s.koerper(ovalPfad(Offset(d * 2.5, 12), 3.6, 2), const Color(0xFF5A3E2A), h: 0.5);
      }
    }
    // Arme aus Stoff, sie stehen immer ein wenig ab.
    for (final d in const [-1.0, 1.0]) {
      s
        ..strang(Path()..moveTo(d * 4, -4.6)..quadraticBezierTo(d * 7.6, -3, d * 7.2, 0.6), stoff, 2.5, h: 0.5)
        ..koerper(kreisPfad(Offset(d * 7.2, 1.2), 1.5), const Color(0xFFEAD9B4), h: 0.4);
    }
    s.koerper(Path()..moveTo(-3, -6.8)..cubicTo(-6, -6, -5.8, 0, -5.2, 6.6)..quadraticBezierTo(0, 8.6, 5.2, 6.6)..cubicTo(5.8, 0, 6, -6, 3, -6.8)..close(), stoff, h: 0.8);
    _weste(s, korken, glimmt, t);
    _lasten(s, p);
    _kopf(s, p.art, laune, t);
  }

  static void _weste(Stift s, Set<int> korken, int? glimmt, double t) {
    final c = s.c;
    for (final d in const [-1.0, 1.0]) {
      s.koerper(
        Path()
          ..moveTo(d * 0.5, -1.8)
          ..lineTo(d * 2.6, -7)
          ..quadraticBezierTo(d * 6.6, -7.2, d * 7.2, -4.4)
          ..quadraticBezierTo(d * 8.2, 0, d * 7.2, 7.2)
          ..quadraticBezierTo(d * 3.6, 8.2, d * 0.5, 7.6)
          ..close(),
        leinen,
        h: 0.7,
        glanz: 0.12,
      );
      s.linie(Path()..moveTo(d * 1, -1.4)..lineTo(d * 1, 7.2), const Color(0x66704E2A), 0.16);
    }
    // Die Schnur, die alles zusammenhält.
    for (final y in const [-0.6, 2.4, 5.4]) {
      s
        ..strich(Offset(-1.1, y), Offset(1.1, y + 1.2), const Color(0xFFB2403A), 0.34)
        ..strich(Offset(1.1, y), Offset(-1.1, y + 1.2), const Color(0xFF8E2F2A), 0.34);
    }
    for (final (i, (x, y)) in Schwimmkoerper.taschen.indexed) {
      final o = Offset(x * 0.94, y), voll = korken.contains(i);
      if (glimmt == i) {
        s.hauch(o, 4.4 + 0.5 * math.sin(t * 5), const Color(0xAAFFD070));
      }
      c.drawCircle(o - const Offset(0, 0.3), 1.9, Paint()..color = const Color(0x66543A1E));
      if (voll) korkscheibe(c, o - const Offset(0, 0.7), 1.86, saat: i + 11);
      s
        ..koerper(Path()..moveTo(o.dx - 2.2, o.dy - 0.2)..quadraticBezierTo(o.dx, o.dy + 0.7, o.dx + 2.2, o.dy - 0.2)..lineTo(o.dx + 1.9, o.dy + 1.9)..quadraticBezierTo(o.dx, o.dy + 2.7, o.dx - 1.9, o.dy + 1.9)..close(), ton(leinen, voll ? 0.02 : -0.05), h: voll ? 0.6 : 0.2)
        ..linie(Path()..moveTo(o.dx - 1.9, o.dy + 0.3)..quadraticBezierTo(o.dx, o.dy + 1.1, o.dx + 1.9, o.dy + 0.3), const Color(0x88805A30), 0.16);
    }
  }

  static void _lasten(Stift s, Schwimmer p) {
    for (final l in p.lasten) {
      final o = Offset(l.x, l.y);
      switch (l) {
        case Schwimmlast.saebel:
          s
            ..koerper(Path()..moveTo(-6.4, -0.4)..cubicTo(-7.4, 4, -9.4, 8, -12.4, 10.2)..cubicTo(-9.6, 9.8, -6.4, 6, -5.2, 0)..close(), const Color(0xFF6E6A78), h: 0.6, glanz: 0.6)
            ..strang(Path()..moveTo(-7.4, -0.2)..quadraticBezierTo(-5.8, -1.4, -4.4, 0.4), messing, 0.8, h: 0.4)
            ..strang(Path()..moveTo(-5.8, -0.4)..lineTo(-5.2, -3.4), const Color(0xFF3A2A22), 1.1, h: 0.4)
            ..koerper(kreisPfad(const Offset(-5.1, -3.8), 0.8), messing, h: 0.3);
        case Schwimmlast.laterne:
          s
            ..hauch(o + const Offset(0.4, 2.6), 6, const Color(0x55FFC45E))
            ..linie(Path()..addArc(Rect.fromCircle(center: o + const Offset(0.4, -0.2), radius: 1.6), math.pi, math.pi), const Color(0xFF3A3036), 0.4)
            ..koerper(vieleck([o + const Offset(-1.7, 0), o + const Offset(2.5, 0), o + const Offset(1.4, -1.6), o + const Offset(-0.6, -1.6)]), const Color(0xFF4A4048), h: 0.4)
            ..koerper(eckPfad(o + const Offset(0.4, 2.4), 3.6, 4.6, 0.4), const Color(0xFFFFD685), h: 0.4)
            ..koerper(eckPfad(o + const Offset(0.4, 5.1), 4.6, 1, 0.3), const Color(0xFF4A4048), h: 0.4);
          for (final x in const [-1.2, 0.4, 2.0]) {
            s.strich(o + Offset(x, 0.1), o + Offset(x, 4.8), const Color(0xFF4A4048), 0.3);
          }
        case Schwimmlast.eimer:
          s
            ..linie(Path()..addArc(Rect.fromCenter(center: o + const Offset(0, -0.6), width: 5, height: 5.4), math.pi, math.pi), const Color(0xFF3A3036), 0.36)
            ..koerper(vieleck([o + const Offset(-2.7, -0.4), o + const Offset(2.7, -0.4), o + const Offset(2, 5), o + const Offset(-2, 5)]), const Color(0xFF9A6B3C), h: 0.7)
            ..koerper(ovalPfad(o + const Offset(0, -0.4), 5.4, 1.5), const Color(0xFF57A0A8), h: 0.2)
            ..strich(o + const Offset(-2.5, 1.2), o + const Offset(2.5, 1.2), messing, 0.5)
            ..strich(o + const Offset(-2.2, 3.7), o + const Offset(2.2, 3.7), messing, 0.5);
        case Schwimmlast.fernrohr:
          s.c
            ..save()
            ..translate(o.dx, o.dy)
            ..rotate(-0.5);
          s
            ..metall(eckPfad(const Offset(-1.6, 0), 4.6, 2, 0.4), const Color(0xFFB98A3C), h: 0.5)
            ..koerper(eckPfad(const Offset(1.8, 0), 3.4, 2.7, 0.4), const Color(0xFF6A2F2A), h: 0.5)
            ..metall(eckPfad(const Offset(4, 0), 1.2, 3.3, 0.4), messing, h: 0.5);
          s.c.restore();
        case Schwimmlast.orden:
          s
            ..koerper(vieleck([o + const Offset(-1.2, -2.6), o + const Offset(1.2, -2.6), o + const Offset(0.7, 0.2), o + const Offset(-0.7, 0.2)]), const Color(0xFF2F5FA8), h: 0.3)
            ..koerper(vieleck([for (var i = 0; i < 16; i++) o + const Offset(0, 1.8) + Offset.fromDirection(i * math.pi / 8, i.isEven ? 2.4 : 1.7)]), messing, h: 0.6, glanz: 0.6)
            ..koerper(kreisPfad(o + const Offset(0, 1.8), 1), const Color(0xFFB2403A), h: 0.2);
        case Schwimmlast.stiefel:
          break;
      }
    }
  }

  static void _kopf(Stift s, String art, double laune, double t) {
    const o = Offset(0, -10);
    var auge = const Offset(0, -10.4);
    switch (art) {
      case 'ruebe':
        for (final (a, l) in const [(-0.7, 6.0), (0.05, 7.4), (0.75, 6.2)]) {
          s.c
            ..save()
            ..translate(0, -14)
            ..rotate(a);
          s
            ..koerper(Path()..moveTo(-0.4, 0)..cubicTo(-3, -l * 0.4, -2.2, -l, 0, -l)..cubicTo(2.2, -l, 3, -l * 0.4, 0.4, 0)..close(), const Color(0xFF5E9440), h: 0.4)
            ..strich(Offset.zero, Offset(0, -l * 0.8), const Color(0xFFB4567A), 0.4);
          s.c.restore();
        }
        s.koerper(Path()..moveTo(0, -5)..cubicTo(-2, -6.2, -5.4, -7.6, -5.2, -11)..cubicTo(-5, -14.4, -2.4, -14.8, 0, -14.4)..cubicTo(2.4, -14.8, 5, -14.4, 5.2, -11)..cubicTo(5.4, -7.6, 2, -6.2, 0, -5)..close(), const Color(0xFFA8436B), h: 0.9, glanz: 0.3);
        for (final y in const [-12.8, -8.2]) {
          s.linie(Path()..moveTo(-3.6, y)..quadraticBezierTo(0, y + 0.8, 3.4, y), const Color(0x44FFD8E4), 0.18);
        }
      case 'sack':
        s
          ..koerper(Path()..moveTo(-2.4, -6)..cubicTo(-6, -7, -5.2, -13, -3.4, -14.2)..quadraticBezierTo(0, -15.4, 3.4, -14.2)..cubicTo(5.2, -13, 6, -7, 2.4, -6)..close(), const Color(0xFFDCC79A), h: 0.8)
          ..strang(Path()..moveTo(-2.6, -6.4)..quadraticBezierTo(0, -5.6, 2.6, -6.4), const Color(0xFF8A6A3C), 0.8, h: 0.3);
        // Der Strohhut eines Gondoliere, mit Band.
        s
          ..koerper(ovalPfad(const Offset(0, -13.6), 13, 2.6), const Color(0xFFE6C46C), h: 0.6)
          ..koerper(Path()..moveTo(-3.6, -13.8)..lineTo(-3.4, -17)..quadraticBezierTo(0, -18, 3.4, -17)..lineTo(3.6, -13.8)..quadraticBezierTo(0, -13, -3.6, -13.8)..close(), const Color(0xFFEBCB78), h: 0.6)
          ..koerper(Path()..moveTo(-3.6, -13.8)..lineTo(-3.54, -15)..quadraticBezierTo(0, -14.2, 3.54, -15)..lineTo(3.6, -13.8)..quadraticBezierTo(0, -13, -3.6, -13.8)..close(), const Color(0xFFB2403A), h: 0.2)
          ..koerper(vieleck(const [Offset(3.4, -14.2), Offset(6.4, -12.2), Offset(5.4, -11.6), Offset(3, -13.4)]), const Color(0xFFB2403A), h: 0.2);
        auge = const Offset(0, -10);
      case 'holz':
        s
          ..koerper(eckPfad(o, 7.6, 8.4, 2.6), const Color(0xFFD9A870), h: 0.8, glanz: 0.4)
          ..kreis(o + const Offset(-2.6, 1.4), 0.9, const Color(0x99D2584A))
          ..kreis(o + const Offset(2.6, 1.4), 0.9, const Color(0x99D2584A))
          ..koerper(Path()..moveTo(-4.4, -12)..lineTo(-4, -17.4)..quadraticBezierTo(0, -18.4, 4, -17.4)..lineTo(4.4, -12)..quadraticBezierTo(0, -13.4, -4.4, -12)..close(), const Color(0xFF2F4A7C), h: 0.7)
          ..strang(Path()..moveTo(-4.4, -12.2)..quadraticBezierTo(0, -13.5, 4.4, -12.2), messing, 0.8, h: 0.3)
          ..koerper(Path()..moveTo(0, -17.8)..cubicTo(-2.4, -20, -1.6, -23, 0.8, -23.4)..cubicTo(2.8, -22, 1.8, -19, 0, -17.8)..close(), const Color(0xFFD2583E), h: 0.4);
        auge = const Offset(0, -9.8);
      default:
        s.koerper(Path()..moveTo(-1.6, -5.6)..cubicTo(-5.6, -6, -5.8, -10.4, -4.4, -12.8)..cubicTo(-3, -15.2, 2.4, -15.4, 4.2, -13)..cubicTo(6, -10.6, 4.8, -6, 1.8, -5.6)..close(), const Color(0xFFC79A5C), h: 0.9, glanz: 0.2);
        for (final (x, y) in const [(-3.4, -8.0), (3.2, -7.4), (1.4, -13.0), (-2.6, -12.6), (0.4, -6.6)]) {
          s.linie(Path()..moveTo(x - 0.5, y)..quadraticBezierTo(x, y + 0.5, x + 0.5, y), const Color(0x99704A24), 0.24);
        }
        // Ein Dreispitz, zu klein.
        s
          ..koerper(Path()..moveTo(-6, -12.6)..quadraticBezierTo(-3.4, -17.6, 0, -16.2)..quadraticBezierTo(3.4, -17.6, 6, -12.6)..quadraticBezierTo(0, -15.2, -6, -12.6)..close(), const Color(0xFF26232E), h: 0.8)
          ..linie(Path()..moveTo(-5.8, -12.8)..quadraticBezierTo(0, -15.4, 5.8, -12.8), messing, 0.4);
    }
    _gesicht(s, auge, laune, t);
  }

  /// Aufgemalt mit Kohle: zwei Augen, ein Mund, manchmal ein Schnurrbart.
  static void _gesicht(Stift s, Offset o, double laune, double t) {
    const kohle = Color(0xFF231A18);
    final schreck = laune < -0.3, zu = laune > 0.5 || (t % 4.3) < 0.12;
    for (final d in const [-1.0, 1.0]) {
      final a = o + Offset(d * 1.7, 0);
      if (zu) {
        s.linie(Path()..moveTo(a.dx - 0.8, a.dy + 0.1)..quadraticBezierTo(a.dx, a.dy - (laune > 0.5 ? 1 : -0.4), a.dx + 0.8, a.dy + 0.1), kohle, 0.36);
      } else {
        s
          ..kreis(a, schreck ? 1.15 : 0.86, const Color(0xFFFFFDF4))
          ..linie(kreisPfad(a, schreck ? 1.15 : 0.86), kohle, 0.22)
          ..kreis(a + Offset(0, schreck ? 0.1 : 0.2), schreck ? 0.36 : 0.44, kohle);
      }
      s.strich(a + Offset(d * -0.7, schreck ? -2 : -1.5), a + Offset(d * 0.9, schreck ? -1.5 : -1.7), kohle, 0.3);
    }
    final m = o + const Offset(0, 2.5);
    if (schreck) {
      s.koerper(ovalPfad(m + const Offset(0, 0.3), 1.3, 1.7), const Color(0xFF4A2420), h: 0);
    } else {
      s.linie(Path()..moveTo(m.dx - 1.4, m.dy)..quadraticBezierTo(m.dx, m.dy + 0.3 + laune * 1.3, m.dx + 1.4, m.dy), kohle, 0.36);
    }
  }
}
