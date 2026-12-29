import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../klebelade_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// An der gelochten Wand hängen die Karten mit den Bändern, darunter oder daneben steht die Klebelade mit Spule und Zeiger.
class Klebeplan {
  Klebeplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final h = g.height * 0.8 - frei.top, unten = frei.top + h;
      wand = Rect.fromLTRB(1.6, frei.top - 0.6, g.width - 1.6, frei.top + h * 0.46);
      final b = h * 0.22;
      lade = Rect.fromLTWH(-1, wand.bottom + 2.4, g.width + 2, b);
      final rest = unten - lade.bottom - 1.6;
      radius = math.min(rest / 2, 9.5);
      spule = Offset(radius + 4, lade.bottom + 1.2 + rest / 2);
      final w = math.min(g.width - spule.dx - radius - 6, rest * 1.7);
      zeiger = Rect.fromCenter(center: Offset((spule.dx + radius + g.width) / 2, spule.dy), width: w, height: math.min(rest - 1, w * 0.6));
    } else {
      final x = g.width * 0.44;
      wand = Rect.fromLTRB(2.4, frei.top - 0.8, x, g.height * 0.8);
      lade = Rect.fromLTWH(x + 2.6, frei.top - 0.4, g.width - x - 1.6, (g.height * 0.32).clamp(15.0, 20.0));
      final oben = lade.bottom + 2, rest = g.height - oben - 2;
      radius = math.min(rest / 2, 11);
      spule = Offset(x + 6 + radius, oben + rest / 2);
      final w = math.min(g.width - 14 - spule.dx - radius - 5, rest * 1.5);
      zeiger = Rect.fromCenter(center: Offset(spule.dx + radius + 5 + w / 2, spule.dy), width: w, height: math.min(rest - 2, w * 0.6));
    }
  }

  /// Quer bekommen Meldungen diesen Teil der Breite.
  static double teil(Size g) => 0.44;

  final Size g;
  final int zahl;
  late final bool hoch;
  late final Rect wand, lade, zeiger;
  late final Offset spule;
  late final double radius;

  /// In der Lade ist alles auf eine Höhe von 18 gezeichnet, die Mitte ist der Schlitz.
  double get mass => lade.height / 18;
  Offset get schlitz => lade.center;
  Offset hinein(Offset p) => (p - schlitz) / mass;
  Offset heraus(Offset p) => schlitz + p * mass;

  /// Die [n]te Karte an der Wand.
  Rect karte(int n) {
    final zeilen = (zahl / 2).ceil(), b = wand.width / 2, h = wand.height / zeilen;
    return Rect.fromLTWH(wand.left + (n % 2) * b, wand.top + (n ~/ 2) * h, b, h).deflate(0.6);
  }
}

abstract final class Klebemaler {
  /// So lang ist ein Stück, so hoch das Band, und da liegt die Klinge.
  static const laenge = 46.0, hoehe = 7.4, klinge = Offset(-6.4, 6.4);
  static const _braun = Color(0xFF6B4630), _gelb = Color(0xFFFFD84A);
  static const farben = [Color(0xFFE9E2D0), Color(0xFFD9A93A), Color(0xFF7FA6B8), Color(0xFF5B6E8C), Color(0xFF7FA05A), Color(0xFF5A4E78), Color(0xFFB9C4C8), Color(0xFFE58A6A)];

  static Paint _p(Color f, double b, [StrokeCap ende = StrokeCap.round]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = ende
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // ------------------------------------------------------------------- Raum

  static void raum(Canvas c, Klebeplan p) {
    final s = Stift(c, 1501), alles = Rect.fromLTRB(-1, -1, p.g.width + 1, p.g.height + 1);
    maleHolz(s, Path()..addRect(alles), const Color(0xFF4A3526), h: 0);
    // Die Wand schluckt jedes Geräusch, darum hat sie Löcher.
    final w = p.hoch ? Rect.fromLTRB(-1, -1, p.g.width + 1, p.wand.bottom + 1.2) : Rect.fromLTRB(-1, -1, p.wand.right + 1.2, p.g.height + 1);
    s.schatten(Path()..addRect(w), h: 1, staerke: 0.6);
    c.drawRect(w, Paint()..shader = ui.Gradient.linear(w.topLeft, w.bottomRight, const [Color(0xFFCDBF9E), Color(0xFF9C8C6A)]));
    final loecher = <Offset>[];
    for (var y = w.top + 1.4; y < w.bottom - 0.6; y += 2.2) {
      for (var x = w.left + 1.6; x < w.right - 0.6; x += 2.2) {
        loecher.add(Offset(x, y));
      }
    }
    c
      ..drawPoints(ui.PointMode.points, [for (final o in loecher) o + const Offset(0.08, 0.1)], _p(const Color(0x55FFFFFF), 0.62))
      ..drawPoints(ui.PointMode.points, loecher, _p(const Color(0xFF5A4C36), 0.56));
    // Haken.
    for (var n = 0; n < p.zahl; n++) {
      final r = p.karte(n);
      s.metall(kreisPfad(Offset(r.left + 3.4, r.top + 0.5), 0.6), const Color(0xFFC9CDD0), h: 0.5);
    }
    _lade(s, p);
    // Das Gehäuse für den Zeiger.
    final z = p.zeiger;
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(z.inflate(1.2), const Radius.circular(1.4))), const Color(0xFF2B2826), h: 1);
    c.drawRRect(RRect.fromRectAndRadius(z, const Radius.circular(0.7)), Paint()..shader = ui.Gradient.radial(z.bottomCenter, z.width * 0.8, const [Color(0xFFFFF0C2), Color(0xFFE2C88A)]));
    final m = Offset(z.center.dx, z.bottom + z.height * 0.12), r = z.height * 0.86;
    for (var i = 0; i <= 10; i++) {
      final a = -0.86 + 1.72 * i / 10, d = Offset(math.sin(a), -math.cos(a)), rot = i > 7;
      c.drawLine(m + d * r, m + d * (r - (i.isEven ? 1.6 : 0.9)), _p(rot ? const Color(0xFFB4552A) : const Color(0xFF3A2C1E), i.isEven ? 0.3 : 0.18));
    }
    c
      ..drawArc(Rect.fromCircle(center: m, radius: r), -0.86 - math.pi / 2, 1.72 * 0.7, false, _p(const Color(0xFF3A2C1E), 0.2, StrokeCap.butt))
      ..drawArc(Rect.fromCircle(center: m, radius: r - 0.2), -0.86 - math.pi / 2 + 1.72 * 0.7, 1.72 * 0.3, false, _p(const Color(0xFFB4552A), 0.7, StrokeCap.butt));
  }

  static void _lade(Stift s, Klebeplan p) {
    final c = s.c;
    c
      ..save()
      ..translate(p.schlitz.dx, p.schlitz.dy)
      ..scale(p.mass);
    final b = p.lade.width / p.mass / 2;
    s.metall(Path()..addRRect(RRect.fromLTRBR(-b, -9, b, 9, const Radius.circular(1))), const Color(0xFFAEB3B6), h: 1.4);
    // Die Rinne.
    final rinne = Rect.fromLTRB(-b, -hoehe / 2 - 0.4, b, hoehe / 2 + 0.4);
    c.drawRect(rinne, Paint()..shader = ui.Gradient.linear(rinne.topLeft, rinne.bottomLeft, const [Color(0xFF4E5356), Color(0xFF83898C), Color(0xFF9DA3A6)], const [0, 0.2, 1]));
    c
      ..drawLine(rinne.topLeft, rinne.topRight, _p(const Color(0x99000000), 0.24))
      ..drawLine(rinne.bottomLeft, rinne.bottomRight, _p(const Color(0xAAFFFFFF), 0.24))
      // Der Schlitz für die Klinge.
      ..drawLine(const Offset(-6.6, 6.6), const Offset(6.6, -6.6), _p(const Color(0x88FFFFFF), 0.9))
      ..drawLine(const Offset(-6.6, 6.6), const Offset(6.6, -6.6), _p(const Color(0xFF24282A), 0.6));
    for (final x in [-b + 4, b - 4]) {
      if (b > 20) {
        maleSchraube(s, Offset(x, -6.8), 0.8);
        maleSchraube(s, Offset(x, 6.8), 0.8);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Karten

  static void karte(Canvas c, Size g, Bandstueck b, int nr) {
    final s = Stift(c, 1520 + nr), r = Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.7))), b.zart ? const Color(0xFFEBD9AE) : const Color(0xFFF7F0DF), h: 0.7, glanz: 0.1, tief: 0.1);
    if (b.zart) {
      // Die weiche Karte hat sie am öftesten in der Hand gehabt.
      for (final (a, e) in [(r.topLeft + Offset(g.width * 0.3, 0), r.bottomLeft + Offset(g.width * 0.36, 0)), (Offset(r.left, 0.4), Offset(r.right, -0.3)), (r.topRight - Offset(g.width * 0.22, 0), r.bottomRight - Offset(g.width * 0.16, 0))]) {
        c
          ..drawLine(a, e, _p(const Color(0x44705030), 0.2))
          ..drawLine(a + const Offset(0.16, 0.16), e + const Offset(0.16, 0.16), _p(const Color(0x88FFFFFF), 0.16));
      }
    }
    // Links das Röllchen Band mit dem Zeichen darauf.
    final m = Offset(r.left + math.min(4.2, g.height / 2), 0), rr = math.min(3.6, g.height / 2 - 0.5);
    s.koerper(kreisPfad(m, rr), _braun, h: 0.4);
    for (var i = 1; i < 5; i++) {
      c.drawCircle(m, rr * (0.62 + 0.09 * i), _p(const Color(0x33000000), 0.12));
    }
    c.drawCircle(m, rr * 0.7, Paint()..color = const Color(0xFF3E2718));
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(rr * 0.7 / 3.4);
    zeichen(c, b.zeichen);
    c.restore();
    // Rechts die Handschrift.
    final platz = Rect.fromLTRB(m.dx + rr + 1, r.top + 0.5, r.right - 0.7, r.bottom - 0.5);
    for (var grad = 2.9; ; grad -= 0.1) {
      final t = TextPainter(text: TextSpan(text: b.text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1.02, fontWeight: FontWeight.w700, color: const Color(0xFF2E3350))), textDirection: TextDirection.ltr)..layout(maxWidth: platz.width);
      if (t.height <= platz.height || grad < 1.2) {
        t
          ..paint(c, Offset(platz.left, platz.center.dy - t.height / 2))
          ..dispose();
        return;
      }
      t.dispose();
    }
  }

  // -------------------------------------------------------------------- Band

  /// Mit gelbem Fettstift, etwa sechs breit und sechs hoch.
  static void zeichen(Canvas c, Bandzeichen was) {
    final p = Path();
    switch (was) {
      case Bandzeichen.gabel:
        p
          ..moveTo(0, 3)
          ..lineTo(0, -0.4)
          ..moveTo(-1.5, -3)
          ..lineTo(-1.5, -1.4)
          ..quadraticBezierTo(-1.4, -0.3, 0, -0.3)
          ..quadraticBezierTo(1.4, -0.3, 1.5, -1.4)
          ..lineTo(1.5, -3)
          ..moveTo(0, -0.4)
          ..lineTo(0, -3);
      case Bandzeichen.duene:
        p
          ..moveTo(-3, 2.2)
          ..lineTo(-0.4, -2.2)
          ..lineTo(2.2, 2.2)
          ..close()
          ..moveTo(-0.4, -2.2)
          ..lineTo(0.8, 2.2)
          ..addOval(const Rect.fromLTRB(1.5, -2.9, 2.9, -1.5));
      case Bandzeichen.note:
        p
          ..addOval(const Rect.fromLTRB(-2.4, 1.2, -0.4, 2.8))
          ..addOval(const Rect.fromLTRB(0.9, 0.6, 2.9, 2.2))
          ..moveTo(-0.4, 2)
          ..lineTo(-0.4, -2.4)
          ..lineTo(2.9, -2.9)
          ..lineTo(2.9, 1.4);
      case Bandzeichen.fernseher:
        p
          ..addRRect(RRect.fromLTRBR(-2.8, -1.4, 2.8, 2.6, const Radius.circular(0.8)))
          ..moveTo(-1.5, -2.9)
          ..lineTo(0, -1.4)
          ..lineTo(1.6, -3)
          ..addOval(const Rect.fromLTRB(-2, -0.6, 1, 1.8));
      case Bandzeichen.blume:
        for (var i = 0; i < 5; i++) {
          final w = i * math.pi * 2 / 5;
          p.addOval(Rect.fromCircle(center: Offset(math.sin(w) * 1.3, -1.3 - math.cos(w) * 1.3), radius: 0.8));
        }
        p
          ..moveTo(0, -0.4)
          ..lineTo(0.1, 3)
          ..moveTo(0, 1.6)
          ..quadraticBezierTo(1.6, 1.4, 2, 0.4);
      case Bandzeichen.mond:
        p
          ..moveTo(0.8, -2.8)
          ..arcToPoint(const Offset(0.8, 2.8), radius: const Radius.circular(2.9), clockwise: false)
          ..quadraticBezierTo(-1.6, 0, 0.8, -2.8)
          ..moveTo(2, -1.2)
          ..lineTo(2, 0.2)
          ..moveTo(1.3, -0.5)
          ..lineTo(2.7, -0.5);
      case Bandzeichen.gespenst:
        p
          ..moveTo(-2, 2.8)
          ..lineTo(-2, -0.8)
          ..quadraticBezierTo(-1.9, -3, 0, -3)
          ..quadraticBezierTo(1.9, -3, 2, -0.8)
          ..lineTo(2, 2.8)
          ..lineTo(1, 1.8)
          ..lineTo(0, 2.8)
          ..lineTo(-1, 1.8)
          ..close()
          ..addOval(const Rect.fromLTRB(-1, -1.4, -0.4, -0.6))
          ..addOval(const Rect.fromLTRB(0.5, -1.4, 1.1, -0.6));
      case Bandzeichen.palme:
        p
          ..moveTo(-0.6, 3)
          ..quadraticBezierTo(0.6, 0.6, 0, -1.4)
          ..moveTo(0, -1.4)
          ..quadraticBezierTo(-1.6, -3, -2.9, -0.8)
          ..moveTo(0, -1.4)
          ..quadraticBezierTo(1.6, -3.2, 2.9, -1)
          ..moveTo(0, -1.4)
          ..quadraticBezierTo(-0.6, -0.6, -1.8, 0.4)
          ..moveTo(0, -1.4)
          ..quadraticBezierTo(1, -0.6, 1.9, 0.4);
    }
    c
      ..drawPath(p.shift(const Offset(0.14, 0.16)), _p(const Color(0x55000000), 0.5))
      ..drawPath(p, _p(_gelb, 0.46));
  }

  /// Von [x] bis [y] ein Stück Band. An beiden Enden schräg geschnitten, links auch gerade.
  static Path _band(double x, double y, {bool roh = false}) {
    const h = hoehe / 2;
    return Path()
      ..moveTo(x + (roh ? 0.0 : h), -h)
      ..lineTo(y + h, -h)
      ..lineTo(y - h, h)
      ..lineTo(x - (roh ? 0.0 : h), h)
      ..close();
  }

  static void _flaeche(Canvas c, Path p, {bool glanz = false, double schatten = 0.4}) {
    final s = Stift(c, 1540);
    s.koerper(p, glanz ? const Color(0xFF8C7A6E) : _braun, h: schatten, glanz: 0.1, tief: 0.14);
    c
      ..save()
      ..clipPath(p);
    final b = p.getBounds();
    if (glanz) {
      c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomLeft, const [Color(0x99FFFFFF), Color(0x11FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)], const [0, 0.35, 0.55, 1]));
    } else {
      for (final y in const [-2.6, -1.1, 0.6, 2.2]) {
        c.drawLine(Offset(b.left, y), Offset(b.right, y), _p(const Color(0x14FFFFFF), 0.3));
      }
    }
    c.restore();
  }

  /// Das Stück [b], dessen Anfang bei [x] liegt. [roh]: Davor hängt noch der Rest, der weg soll.
  static void stueck(Canvas c, Bandstueck b, double x, {bool roh = false, bool glanz = false, double wellig = 0}) {
    _flaeche(c, _band(roh ? x - 10 : x, x + laenge, roh: roh), glanz: glanz);
    if (b.zart && !glanz) {
      // Ein altes Band ist nicht mehr ganz glatt.
      for (var i = 0; i < 9; i++) {
        final o = x + 3 + i * 4.7;
        c.drawPath(Path()
          ..moveTo(o, -hoehe / 2)
          ..quadraticBezierTo(o + 0.9, 0, o - 0.3, hoehe / 2), _p(const Color(0x33FFE0B0), 0.24));
      }
    }
    if (glanz) return;
    for (var k = 0; k < 4; k++) {
      c
        ..save()
        ..translate(x + 9.4 + k * 9.6, 0)
        ..rotate(const [-0.08, 0.06, 0.03, -0.05][k])
        ..scale(0.92);
      zeichen(c, b.zeichen);
      c.restore();
    }
    if (roh) {
      // Bis zum Strich ist nichts drauf.
      for (var k = 0; k < 2; k++) {
        final m = Offset(x - 7 + k * 2.9 - 0.4, 0.8);
        for (final d in const [1.0, -1.0]) {
          c.drawLine(m + Offset(-0.7, -0.7 * d), m + Offset(0.7, 0.7 * d), _p(const Color(0x99FFFFFF), 0.34));
        }
      }
      c
        ..drawLine(Offset(x + hoehe / 2, -hoehe / 2), Offset(x - hoehe / 2, hoehe / 2), _p(const Color(0x66000000), 1, StrokeCap.butt))
        ..drawLine(Offset(x + hoehe / 2, -hoehe / 2), Offset(x - hoehe / 2, hoehe / 2), _p(_gelb, 0.62, StrokeCap.butt));
    }
  }

  /// Was abgeschnitten ist, fällt herunter.
  static void rest(Canvas c, double t) {
    if (t >= 1) return;
    c
      ..save()
      ..translate(-5 * t, 16 * t * t)
      ..rotate(-0.7 * t);
    const h = hoehe / 2;
    _flaeche(c, Path()
      ..moveTo(-10, -h)
      ..lineTo(h, -h)
      ..lineTo(-h, h)
      ..lineTo(-10, h)
      ..close(), schatten: 0.4 + 2 * t);
    c.restore();
  }

  /// Der Klebestreifen über der Naht bei [x]. Mit [fest] gehen die Falten heraus.
  static void kleber(Canvas c, double x, double fest, double kommt) {
    if (kommt <= 0) return;
    final hoch = 1 - Curves.easeOut.transform(kommt.clamp(0.0, 1.0));
    c
      ..save()
      ..translate(x, -5 * hoch)
      ..rotate(0.05 * (1 - fest) + 0.3 * hoch);
    const r = Rect.fromLTRB(-5.4, -hoehe / 2 + 0.35, 5.4, hoehe / 2 - 0.35);
    if (fest < 1) c.drawRect(r.shift(Offset(0.3 * (1 - fest), 0.5 * (1 - fest) + 2 * hoch)), Paint()..color = Color.fromRGBO(0, 0, 0, 0.3 * (1 - fest)));
    c
      ..drawRect(r, Paint()..color = Color.fromRGBO(250, 248, 240, 0.72 - 0.16 * fest))
      ..drawRect(r, _p(const Color(0x55FFFFFF), 0.16));
    final falten = 1 - fest;
    for (final (a, b, q) in const [(-4.0, -1.8, 0.9), (-2.2, 1.6, -0.8), (0.4, 0.8, 1.1), (2.4, -0.6, -1.0), (3.8, 2.0, 0.7)]) {
      if (falten <= 0.02) break;
      c.drawPath(Path()
        ..moveTo(a, -2.6)
        ..quadraticBezierTo(a + q, b, a - q * 0.4, 2.6), _p(Color.fromRGBO(120, 110, 96, 0.55 * falten), 0.36));
    }
    c
      ..drawLine(const Offset(hoehe / 2, -hoehe / 2), const Offset(-hoehe / 2, hoehe / 2), _p(const Color(0x44000000), 0.16))
      ..restore();
  }

  /// Eine Rasierklinge mit einem Rücken aus Blech, an der Stelle [a] zwischen den Enden des Schlitzes.
  static void messer(Canvas c, double a, bool dran) {
    final o = Offset.lerp(klinge, -klinge, a)!, s = Stift(c, 1560);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-math.pi / 4);
    if (dran) c.drawCircle(Offset.zero, 4.4, Paint()..color = const Color(0x33FFE9A0));
    s
      ..metall(vieleck(const [Offset(-2.8, -1.5), Offset(2.5, -1.5), Offset(3.2, 0.6), Offset(-2.8, 0.6)]), const Color(0xFFD5DADD), h: 0.6)
      ..koerper(Path()..addRRect(RRect.fromLTRBR(-3.1, 0.2, 2.6, 2.9, const Radius.circular(0.5))), const Color(0xFFB4552A), h: 0.5, glanz: 0.3);
    for (final x in const [-1.8, -0.8, 0.2, 1.2]) {
      c.drawLine(Offset(x, 0.8), Offset(x, 2.4), _p(const Color(0x55000000), 0.2));
    }
    c.restore();
  }

  // ----------------------------------------------------------- Spule, Zeiger

  /// Die Spule aus klarem Kunststoff wird mit jedem Stück dicker, und jedes hat vorn ein Stück Farbe.
  static void spule(Canvas c, double r, double stand, double w) {
    final s = Stift(c, 1570), voll = r * (0.34 + 0.07 * stand);
    s.koerper(kreisPfad(Offset.zero, r), const Color(0xFF5C5048), h: 1.2);
    if (stand > 0) s.koerper(kreisPfad(Offset.zero, voll), _braun, h: 0.5, glanz: 0.2);
    for (var k = 0; k < stand; k++) {
      c.drawCircle(Offset.zero, r * (0.34 + 0.07 * k) + 0.24, _p(farben[k % farben.length], 0.42));
    }
    c
      ..save()
      ..rotate(w);
    // Drei Fenster und dazwischen die Stege.
    final deckel = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi * 2 / 3;
      deckel
        ..moveTo(math.sin(a - 0.78) * r * 0.88, -math.cos(a - 0.78) * r * 0.88)
        ..arcToPoint(Offset(math.sin(a + 0.78) * r * 0.88, -math.cos(a + 0.78) * r * 0.88), radius: Radius.circular(r * 0.88))
        ..lineTo(math.sin(a + 0.5) * r * 0.36, -math.cos(a + 0.5) * r * 0.36)
        ..arcToPoint(Offset(math.sin(a - 0.5) * r * 0.36, -math.cos(a - 0.5) * r * 0.36), radius: Radius.circular(r * 0.36), clockwise: false)
        ..close();
    }
    c.drawPath(deckel, Paint()..color = const Color(0xE6D9DEE0));
    s
      ..linie(deckel, const Color(0x88404648), 0.2)
      ..koerper(kreisPfad(Offset.zero, r * 0.25), const Color(0xFFB4552A), h: 0.3)
      ..metall(kreisPfad(Offset.zero, r * 0.12), const Color(0xFFD5DADD), h: 0.2);
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi * 2 / 3 + math.pi / 3;
      c.drawCircle(Offset(math.sin(a), -math.cos(a)) * r * 0.185, r * 0.03, Paint()..color = const Color(0xFF3A1E10));
    }
    c.restore();
    // Der Glanz dreht sich nicht mit.
    c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r * 0.94), 3.5, 1.1, false, _p(const Color(0x99FFFFFF), r * 0.05));
  }

  static void nadel(Canvas c, Rect z, double wert) {
    final m = Offset(z.center.dx, z.bottom + z.height * 0.12), a = -0.86 + 1.72 * wert.clamp(0.0, 1.0), d = Offset(math.sin(a), -math.cos(a));
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(z, const Radius.circular(0.7)))
      ..drawLine(m + const Offset(0.4, 0.3), m + d * z.height * 0.9 + const Offset(0.4, 0.3), _p(const Color(0x44000000), 0.3))
      ..drawLine(m, m + d * z.height * 0.9, _p(const Color(0xFF1E1A17), 0.3))
      ..drawCircle(Offset(m.dx, z.bottom), z.height * 0.12, Paint()..color = const Color(0xFF2B2826))
      ..drawRect(z, Paint()..shader = ui.Gradient.linear(z.topLeft, z.bottomRight, const [Color(0x55FFFFFF), Color(0x00FFFFFF), Color(0x11000000)], const [0, 0.4, 1]))
      ..restore();
  }
}
