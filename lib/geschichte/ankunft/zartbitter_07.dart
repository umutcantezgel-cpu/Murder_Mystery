import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'schokolade.dart';
import 'stand.dart';
import 'villa.dart';

/// Zartbitter 1908, Nikolausmorgen um fünf: Schnee auf Zehenspitzen, ein warmer Spachtel und eine Decke aus Schokolade.
class AnkunftKnopfMitFlamme extends Ankunftsbild {
  AnkunftKnopfMitFlamme(super.look);

  static const _spachtel = 1, _decke = 2;

  @override
  List<String> get atmo => const ['atmo_schokofrueh', 'atmo_schokonacht', 'atmo_schokonacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_zb7_pst, Icons.volume_off_outlined, mal: 4, ab: 1.2, pause: 0.7, klang: (n) {
      Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.16, tonhoehe: 1.5);
      Klang.instanz.spiele('taste_spieluhr_${const [87, 81, 75, 69][(n - 1) % 4]}', varianten: 1, laut: 0.3, nach: const Duration(milliseconds: 200));
    })),
    Augenblick(zeile: _spachtel, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_zb7_waermen, Icons.local_fire_department_outlined, dauer: 5, ab: 1.2, klang: (n) {
      if (n == 1) Klang.instanz.spiele('laterne_an', varianten: 3, laut: 0.35);
      if (n % 6 == 3) Klang.instanz.spiele('hand_messer', varianten: 3, laut: 0.14, tonhoehe: 1.3);
      if (n == 18) Klang.instanz.spiele('hand_zisch', varianten: 3, laut: 0.25);
    })),
    Augenblick(zeile: _decke, nach: 4.4, tat: Tat.ziehen((l) => l.ankunft_zb7_anheben, Icons.north_rounded, richtung: AxisDirection.up, weg: 0.35, dauer: 3.4, ab: 1.6, klang: (n) {
      if (n % 4 == 1) Klang.instanz.spiele('hand_teig', varianten: 3, laut: 0.3, tonhoehe: 0.9);
      if (n == 17) Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.3, tonhoehe: 1.7);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _spachtel:
        _maleSpachtel(c, b, a);
      case _decke:
        _maleDecke(c, b, a);
      default:
        _maleSchnee(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Als wollte er niemanden wecken

  /// Eine Schneeflocke mit Gesicht. Wer gelandet ist, hat zwei Beine und geht auf den Zehenspitzen.
  static void _flocke(Canvas c, Offset o, double g, double winkel, {bool pst = false, double geht = -1, double t = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    if (geht >= 0) {
      for (final v in const [0.0, math.pi]) {
        final s = math.sin(geht + v), h = math.max(0, math.cos(geht + v)) * 1.1;
        c
          ..drawLine(const Offset(0, 2.6), Offset(1.3 * s, 6.6 - h), strich(const Color(0xFF9FB3D6), 0.5))
          ..drawLine(Offset(1.3 * s, 6.6 - h), Offset(1.3 * s + 0.9, 6.9 - h), strich(const Color(0xFF9FB3D6), 0.6));
      }
    }
    c.save();
    c.rotate(winkel);
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset.zero, const Offset(0, -4.6), strich(Colors.white, 0.8));
      for (final (y, l) in const [(-3.6, 1.3), (-2.3, 1.0)]) {
        c
          ..drawLine(Offset(0, y + 0.5), Offset(-l, y - 0.6), strich(Colors.white, 0.5))
          ..drawLine(Offset(0, y + 0.5), Offset(l, y - 0.6), strich(Colors.white, 0.5));
      }
      c.rotate(math.pi / 3);
    }
    c
      ..restore()
      ..drawCircle(Offset.zero, 2.1, Paint()..color = const Color(0xFFEFF5FF));
    for (final v in const [-0.8, 0.8]) {
      pst ? c.drawCircle(Offset(v, -0.4), 0.28, Paint()..color = Schoko.eisen) : c.drawArc(Rect.fromCenter(center: Offset(v, -0.5), width: 0.9, height: 0.7), 0.2, 2.7, false, strich(Schoko.eisen, 0.25));
    }
    if (pst) {
      c
        ..drawCircle(const Offset(0, 0.9), 0.32, Paint()..color = Schoko.eisen)
        ..drawLine(const Offset(0.1, 2.6), const Offset(0.05, 0.6), strich(const Color(0xFF9FB3D6), 0.5));
    } else {
      c.drawArc(const Rect.fromLTRB(-0.5, 0.3, 0.5, 1), 0.2, 2.7, false, strich(Schoko.eisen, 0.25));
    }
    c.restore();
  }

  void _maleSchnee(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, hx = m + (weit ? 36 : 14);
    Schoko.fabrik(c, b, hx, t, nacht: 0.85, tor: false);
    // Der Schneemann im Hof schläft, mit einer Zipfelmütze.
    final sx = hx - (weit ? 6 : 0), atmet = 0.12 * math.sin(t * 1.3);
    c
      ..drawOval(Rect.fromCenter(center: Offset(sx, 4.4), width: 20, height: 2.6), Paint()..color = const Color(0x44101830))
      ..drawCircle(Offset(sx, -3), 7.4 + atmet, Paint()..color = const Color(0xFFDCE6F4))
      ..drawCircle(Offset(sx - 0.3, -13.6 - atmet), 5 + atmet, Paint()..color = const Color(0xFFE9F0FA));
    final kopf = Offset(sx - 0.4, -21.6 - 2 * atmet);
    c
      ..drawCircle(kopf, 3.7, Paint()..color = const Color(0xFFF1F6FD))
      ..drawPath(Path()..moveTo(kopf.dx - 0.4, kopf.dy)..lineTo(kopf.dx - 5.4, kopf.dy + 1)..lineTo(kopf.dx - 0.4, kopf.dy + 1.2)..close(), Paint()..color = const Color(0xFFE88F4A))
      ..drawArc(Rect.fromCenter(center: kopf + const Offset(-1.9, -0.8), width: 1.4, height: 1), 0.2, 2.7, false, strich(Schoko.eisen, 0.35))
      ..drawArc(Rect.fromCenter(center: kopf + const Offset(1.2, -0.8), width: 1.4, height: 1), 0.2, 2.7, false, strich(Schoko.eisen, 0.35))
      ..drawPath(Path()..moveTo(kopf.dx - 3.8, kopf.dy - 1.8)..quadraticBezierTo(kopf.dx - 1, kopf.dy - 9, kopf.dx + 5, kopf.dy - 7)..quadraticBezierTo(kopf.dx + 8, kopf.dy - 5.6, kopf.dx + 7.4, kopf.dy - 2)..quadraticBezierTo(kopf.dx + 6, kopf.dy - 4.6, kopf.dx + 3.8, kopf.dy - 1.8)..close(), Paint()..color = const Color(0xFF8C6BC8))
      ..drawRRect(RRect.fromLTRBR(kopf.dx - 4.2, kopf.dy - 2.8, kopf.dx + 4.2, kopf.dy - 1.2, const Radius.circular(0.8)), Paint()..color = Colors.white)
      ..drawCircle(Offset(kopf.dx + 7.4, kopf.dy - 1.4), 1.1, Paint()..color = Colors.white);
    for (var i = 0; i < 2; i++) {
      final q = (t * 0.3 + i * 0.5) % 1;
      schreibe(c, 'z', kopf + Offset(3 + 6 * q, -7 - 9 * q), gross: 3 + 2 * q, farbe: const Color(0xFFDCE6F4), alpha: math.sin(q * math.pi) * 0.8);
    }
    // Eine niedrige Mauer vorn. Dort landen sie, eine nach der anderen, und schleichen weiter.
    final my = weit ? -9.0 : -13.0, mr = weit ? hx - 24 : m + 1;
    c
      ..drawRect(Rect.fromLTRB(-3, my, mr, 4), Paint()..color = const Color(0xFF3E2E48))
      ..drawRRect(RRect.fromLTRBR(-4, my - 1.8, mr + 1, my + 1.4, const Radius.circular(1.6)), Paint()..color = const Color(0xFFDCE6F4));
    final leise = n / 4;
    schnee(c, b, t, flocken: weit ? 130 : 80, wind: -7 * (1 - leise) - 1, tempo: 9 - 4.5 * leise);
    // Am Handy ist die Mauer kurz, also sind die vier etwas kleiner.
    final gross = weit ? 1.05 : 0.74;
    for (var i = 0; i < 4; i++) {
      final ziel = Offset((weit ? 6 : 1) + (mr - (weit ? 12 : 2)) * (i + 0.5) / 4, my - 1.8 - 6.9 * gross), an = n > i, seit = n == i + 1 ? da : 9.0;
      if (!an) {
        final o = ziel + Offset(6 * math.sin(t * 0.9 + i * 2), -13 - i * 6.0 + 1.6 * math.sin(t * 1.4 + i));
        _flocke(c, o, gross, t * 0.5 + i);
      } else {
        final q = sanft(seit, 0, 0.45), geht = seit > 0.7 || seit == 9 ? (seit == 9 ? t : seit) * 5 : 0.0, schritt = 2.4 * math.sin((seit == 9 ? t : seit) * 0.5 + i);
        _flocke(c, Offset.lerp(ziel + const Offset(4, -14), ziel, q)! + Offset(q == 1 ? schritt * (weit ? 1 : 0.4) : 0, 0), gross, 0.1 * math.sin(t * 2 + i), pst: seit < 1.6, geht: geht, t: t);
        if (seit < 1.8) schreibe(c, l.ankunft_zb7_pssst, ziel + Offset(3, -9 - 3 * seit), gross: 3, farbe: Colors.white, winkel: -0.1, alpha: sanft(seit, 0.2, 0.5) * (1 - sanft(seit, 1.2, 1.8)));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Schon eine ganze Weile

  static Color _glut(double w) => mische(const Color(0xFFC3CCD8), const Color(0xFFFF9A4A), w);

  void _maleSpachtel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1.04), m = b.breit / 2, t = a.zeit, p = a.anteil(_spachtel);
    Schoko.flur(c, b, m, t, an: 0.62);
    final tx = m + (weit ? 26 : 12);
    Schoko.giesstuer(c, tx, 0.7);
    // Er steht davor, groß und vorsichtig. Links die Laterne, rechts der Spachtel, dazwischen Geduld.
    final vx = m + (weit ? -2 : -3), l1 = Offset(vx + 11.5, -20.4), hin = 1.6 * math.sin(t * 1.3), sp = l1 + Offset(hin - 0.6, -3.4);
    schein(c, l1 + const Offset(0, 5), 30, const Color(0xFFFFC766), 0.5 + 0.2 * p);
    Offset hand(Offset o) => Offset((o.dx - vx) / 1.24, (o.dy - 4) / 1.2);
    Schoko.valentin.male(c, Offset(vx, 4), zeit: t, nickt: 0.12 + 0.02 * math.sin(t * 1.3), hand: hand(l1), andere: hand(sp + const Offset(-4.4, 0.4)), licht: 1);
    Schoko.schuerze(c, Offset(vx, 4));
    c
      ..save()
      ..translate(l1.dx, l1.dy);
    Schoko.laterne(c, t: t, g: 1.25);
    c
      ..restore()
      ..save()
      ..translate(sp.dx, sp.dy)
      ..rotate(0.12)
      ..drawRRect(RRect.fromLTRBR(-6, -0.7, -1.4, 0.7, const Radius.circular(0.6)), Paint()..color = const Color(0xFF5E3420))
      ..drawPath(Path()..moveTo(-1.6, -0.5)..lineTo(1, -1.5)..lineTo(6.2, -1.7)..lineTo(6.2, 1.3)..lineTo(1, 1.1)..lineTo(-1.6, 0.4)..close(), Paint()..color = _glut(0.85 * p))
      ..restore();
    if (p > 0.1) {
      for (var i = 0; i < 4; i++) {
        final q = (t * 0.5 + i / 4) % 1, x = sp.dx + 1.4 * i - 0.4;
        c.drawPath(Path()..moveTo(x, sp.dy - 2.4 - 6 * q)..quadraticBezierTo(x + 1.2, sp.dy - 4 - 6 * q, x, sp.dy - 5.6 - 6 * q), strich(const Color(0xFFFFE6C8).withValues(alpha: 0.6 * p * math.sin(q * math.pi)), 0.5));
      }
    }
    // Du wartest mit. Das macht man so.
    final x = m - (weit ? 30 : 21);
    c
      ..save()
      ..translate(x, 4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: -0.12 + 0.04 * math.sin(t), hand: const Offset(1, -10.6));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Wer darunter schläft

  void _maleDecke(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_decke), f = a.fertigHer(_decke), z = a.her(_decke), hebt = p * (f < 0 ? 1 : 1 - 0.55 * sanft(f, 2.2, 3.4));
    // Ein Boden, darauf eine Decke, glänzend und dunkel. So stellt er sich das vor.
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFF4A2A2E), Color(0xFF7A4438)]);
    schein(c, Offset(m - (weit ? 20 : 6), -34), 60, const Color(0xFFFFC766), 0.4);
    final dy = weit ? -2.0 : -10.0, l = weit ? m - 58 : -6.0, r = weit ? m + 62 : b.breit + 6;
    verlauf(c, Rect.fromLTRB(-2, dy - 1, b.breit + 2, b.tief + 2), const [Color(0xFFC98A58), Color(0xFF5E3420)]);
    // Unter der Ecke ist es warm, und da liegt eine Maus.
    final ecke = l + (weit ? 8 : 10), hoch = 27.0 * hebt, falte = ecke + (weit ? 46 : 38) * (0.35 + 0.65 * hebt);
    if (hebt > 0.02) {
      c
        ..save()
        ..clipPath(Path()..moveTo(ecke - 2, dy + 4)..quadraticBezierTo(ecke + 6, dy - hoch * 1.15 - 3, falte + 2, dy - 8)..lineTo(falte + 2, dy + 4)..close());
      verlauf(c, Rect.fromLTRB(ecke - 4, dy - 34, falte + 4, dy + 4), const [Color(0xFF2A1410), Color(0xFF6A3420)]);
      schein(c, Offset(ecke + 17, dy - 2), 22, const Color(0xFFFFC766), 0.55);
      _maus(c, Offset(ecke + (weit ? 20 : 19), dy + 2.4), t, weit ? 1.15 : 1, f >= 0 ? sanft(f, 1.2, 1.8) - sanft(f, 3, 3.4) : 0);
      c.restore();
    }
    final decke = Path()
      ..moveTo(ecke, dy + 4 - hoch)
      ..quadraticBezierTo(ecke + 9, dy - 10 - hoch * 1.12, falte, dy - 9.6)
      ..quadraticBezierTo((falte + r) / 2, dy - 13, r - 10, dy - 9)
      ..quadraticBezierTo(r, dy - 8, r + 1, dy + 4)
      ..lineTo(falte + 3, dy + 4)
      ..quadraticBezierTo(falte - 4, dy + 3 - hoch * 0.1, falte - 8, dy - 4 - hoch * 0.3)
      ..quadraticBezierTo(ecke + 10, dy - 6 - hoch * 0.96, ecke, dy + 4 - hoch)
      ..close();
    if (hebt < 0.06) {
      decke.addPath(Path()..moveTo(ecke, dy + 4)..lineTo(falte + 6, dy + 4)..lineTo(falte + 6, dy - 9)..quadraticBezierTo(ecke + 4, dy - 9.6, ecke, dy + 4)..close(), Offset.zero);
    }
    c
      ..drawPath(decke.shift(const Offset(0, 1.6)), Paint()..color = const Color(0x55200C08))
      ..drawPath(decke, Paint()..color = Schoko.dunkel)
      ..save()
      ..clipPath(decke);
    // Der Glanz läuft mit, dazu ein paar Tropfen am Rand und ein Muster wie von Karos.
    for (var i = 0; i < 9; i++) {
      final x = falte + 4 + i * 12.0;
      c.drawLine(Offset(x, dy - 14), Offset(x - 5, dy + 5), strich(const Color(0xFF5A3422), 0.8));
    }
    c
      ..drawPath(Path()..moveTo(ecke + 3, dy + 1 - hoch)..quadraticBezierTo(ecke + 12, dy - 8 - hoch * 1.08, falte, dy - 8)..quadraticBezierTo((falte + r) / 2, dy - 11.4, r - 12, dy - 7.4), strich(const Color(0xFF9A6A48), 1.1))
      ..drawPath(Path()..moveTo(ecke + 9, dy - 5 - hoch * 1.02)..quadraticBezierTo(ecke + 14, dy - 8.6 - hoch * 1.02, ecke + 22, dy - 8.4 - hoch * 0.8), strich(const Color(0xCCFFFFFF), 0.9))
      ..restore();
    // Der Spachtel, ganz flach, und dahinter seine große Hand.
    final o = Offset(ecke - 0.5, dy + 3.4 - hoch);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.2 * hebt)
      ..drawPath(Path()..moveTo(9, -0.6)..lineTo(9, 1)..lineTo(-7, 1.8)..lineTo(-10, 0.8)..lineTo(-7, -0.8)..close(), Paint()..color = _glut(0.6))
      ..drawRRect(RRect.fromLTRBR(-23, -1.4, -9, 2.4, const Radius.circular(1.6)), Paint()..color = const Color(0xFF5E3420))
      ..drawLine(const Offset(-26, 3), const Offset(-60, 26), strich(const Color(0xFFC58A3C), 14))
      ..drawLine(const Offset(-24, 2), const Offset(-29, 5.4), strich(const Color(0xFFEEBFA0), 11))
      ..drawRRect(RRect.fromLTRBR(-27, -4.6, -14, 6, const Radius.circular(4.6)), Paint()..color = const Color(0xFFEEBFA0));
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(-23.4 + i * 3, 5), Offset(-22.6 + i * 3, 0.4), strich(const Color(0xFFD9A080), 0.5));
    }
    c.restore();
    final satz = Garten.zitate(saetze[_decke]).firstOrNull ?? '';
    blase(c, weit ? Offset(ecke - 12, dy - 28) : const Offset(8, -44), satz, sanft(z, 0.3, 0.6) * (1 - sanft(p, 0.1, 0.2)), gross: 4.2);
    c.restore();
  }

  /// Eine Maus im Schlaf, Bauch unten in [o]. [zieht] lässt sie nach der Decke langen.
  static void _maus(Canvas c, Offset o, double t, double g, double zieht) {
    final atmet = 0.35 * math.sin(t * 1.8);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(9, -1)..cubicTo(15, -1, 14, -6, 18, -4.6), strich(const Color(0xFFE0A79A), 0.7))
      ..drawOval(Rect.fromLTRB(-5, -8.6 - atmet, 10, 0), Paint()..color = const Color(0xFFB9ACA4))
      ..drawOval(const Rect.fromLTRB(-10, -6.6, 0, 0), Paint()..color = const Color(0xFFC9BDB4))
      ..drawCircle(const Offset(-1.8, -6.6), 2.6, Paint()..color = const Color(0xFFB9ACA4))
      ..drawCircle(const Offset(-1.8, -6.6), 1.6, Paint()..color = const Color(0xFFE8B8AE))
      ..drawCircle(const Offset(-10, -2.6), 0.8, Paint()..color = const Color(0xFFD9756A))
      ..drawArc(const Rect.fromLTRB(-7.6, -4.6, -5.4, -3), 0.2, 2.7, false, strich(Schoko.dunkel, 0.4))
      ..drawLine(const Offset(-8.6, -2), const Offset(-11.6, -0.8), strich(const Color(0x88FFFFFF), 0.25))
      ..drawLine(const Offset(-8.6, -2.6), const Offset(-12, -2.6), strich(const Color(0x88FFFFFF), 0.25))
      // Die Zipfelmütze.
      ..drawPath(Path()..moveTo(-7, -5.8)..quadraticBezierTo(-6, -11.6, -1, -12.4)..quadraticBezierTo(1.8, -12.6, 2.6, -10)..quadraticBezierTo(-0.6, -10.4, -2.6, -6.6)..close(), Paint()..color = Schoko.rot)
      ..drawCircle(const Offset(2.8, -9.6), 1, Paint()..color = Schoko.creme)
      ..drawLine(const Offset(-7.4, -5.8), const Offset(-2.4, -6.8), strich(Schoko.creme, 1.2))
      ..drawLine(const Offset(-3, -1.6), Offset.lerp(const Offset(-6, -0.6), const Offset(-9, -12), zieht)!, strich(const Color(0xFFE0A79A), 0.9));
    for (var i = 0; i < 2; i++) {
      final q = (t * 0.4 + i * 0.5) % 1;
      schreibe(c, 'z', Offset(-10 - 3 * q, -8 - 7 * q), gross: 2.4 + 1.4 * q, farbe: Schoko.creme, alpha: math.sin(q * math.pi));
    }
    c.restore();
  }
}
