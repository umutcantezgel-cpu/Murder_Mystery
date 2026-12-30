import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Abendfrieden, halb eins: jemand dreht den Regen zu, ein Delfin lächelt, ein Salat braucht eine Hand, und eine von neun
/// geht hinaus.
class AnkunftUnterDerPlane extends Ankunftsbild {
  AnkunftUnterDerPlane(super.look);

  static const _becken = 1, _salat = 2, _hinaus = 3;

  @override
  List<String> get atmo => const ['atmo_nachsturm', 'atmo_gartennacht', 'atmo_garten', 'atmo_gartennacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_af4_zudrehen, Icons.water_drop_outlined, dauer: 2.6, weg: 0.7, ab: 0.8, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('hand_schraube', varianten: 3, laut: 0.4, tonhoehe: 0.8);
      if (n == 20) Klang.instanz.spiele('tau', varianten: 1, laut: 0.7, nach: const Duration(milliseconds: 500));
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af4_lampen, Icons.lightbulb_outline_rounded, mal: 4, ab: 0.8, pause: 0.45, klang: (n) {
      Klang.instanz.spiele('schalter', varianten: 1, laut: 0.4, tonhoehe: 0.9 + 0.08 * n);
      if (n == 4) Klang.instanz.spiele('hand_platsch', varianten: 1, laut: 0.35, nach: const Duration(milliseconds: 600));
    })),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_af4_hand, Icons.volunteer_activism_outlined, dauer: 3.4, ab: 1, klang: (n) {
      if (n == 3 || n == 13) Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.3, tonhoehe: 1.5);
    })),
    Augenblick(zeile: 3, nach: 2.4, tat: Tat.halten((l) => l.ankunft_af4_nachsehen, Icons.visibility_outlined, dauer: 5, ab: 0.8, klang: (n) {
      if (n == 1) Klang.instanz.spiele('tuer_quietsch', varianten: 1, laut: 0.35);
      if (n > 5 && n.isOdd) Klang.instanz.spiele('schritt_gras', varianten: 4, laut: 0.4);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = a.i == _becken ? buehne(c, s, sicht: 62, boden: 0.4, bodenSchmal: 0.3) : buehne(c, s, sicht: 62);
    switch (a.i) {
      case _becken:
        _maleBecken(c, b, a);
      case _salat:
        _maleSalat(c, b, a);
      case _hinaus:
        _maleHinaus(c, b, a);
      default:
        _maleHahn(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Als hätte jemand den Hahn zugedreht

  void _maleHahn(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.96), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), nass = 1 - sanft(p, 0.2, 0.95);
    Garten.nacht(c, b, 20, t, nass: 1);
    // Links ein Baum, der nachtropft. Rechts Walters Hecke: kerzengerade und trocken.
    final bx = m - (weit ? 40 : 20), hx = m + (weit ? 24 : 5), hb = weit ? 46.0 : 28.0;
    c.drawPath(Path()..moveTo(bx - 2, 3)..lineTo(bx - 1, -20)..lineTo(bx + 1, -20)..lineTo(bx + 2, 3)..close(), Paint()..color = const Color(0xFF3A2C34));
    for (final (x, y, r) in const [(-7.0, -22.0, 7.0), (7.0, -22.0, 7.4), (0.0, -29.0, 8.4), (0.0, -20.0, 7.0)]) {
      c.drawCircle(Offset(bx + x, y), r, Paint()..color = mische(const Color(0xFF2B5A50), const Color(0xFF1F4340), (x + 7) / 14));
    }
    for (var i = 0; i < 9; i++) {
      final z = (t * 0.55 + wuerfel(i + 4)) % 1, x = bx - 12 + 24 * wuerfel(i + 9);
      if (z < 0.5) {
        c.drawCircle(Offset(x, -15), 0.7 * z * 2, Paint()..color = const Color(0xFFBFD4F5));
      } else {
        final y = -15 + 18 * math.pow((z - 0.5) * 2, 2).toDouble();
        c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 0.9, height: 1.7), Paint()..color = const Color(0xFFBFD4F5));
        if (z > 0.94) c.drawOval(Rect.fromCenter(center: Offset(x, 3.4), width: 4, height: 1), strich(const Color(0x99BFD4F5), 0.3));
      }
    }
    c
      ..drawRect(Rect.fromLTRB(hx, -17, hx + hb, 3), Paint()..color = const Color(0xFF2F7050))
      ..drawRect(Rect.fromLTRB(hx, -17, hx + hb, -15.4), Paint()..color = const Color(0xFF4C9A70));
    for (var i = 0; i < 44; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(hx + 1 + (hb - 2) * wuerfel(i + 5), -14 + 15 * wuerfel(i + 60)), width: 2.2, height: 1.3), Paint()..color = i.isEven ? const Color(0xFF3E8A62) : const Color(0xFF24583F));
    }
    // Ein sauberer Glanz läuft darüber.
    if (f > 0.4) {
      final w = sanft(f, 0.5, 1.4), x = hx - 6 + (hb + 12) * w;
      c
        ..save()
        ..clipRect(Rect.fromLTRB(hx, -17, hx + hb, 3))
        ..drawPath(Path()..moveTo(x, -17)..lineTo(x + 4, -17)..lineTo(x - 2, 3)..lineTo(x - 6, 3)..close(), Paint()..color = const Color(0x66FFFFFF))
        ..restore();
      for (final (i, dx) in const [0.24, 0.62, 0.86].indexed) {
        final z = stoss(f - 0.7 - 0.25 * i, 0.7);
        if (z <= 0) continue;
        final o = Offset(hx + hb * dx, -11 + 3.0 * i);
        c
          ..drawLine(o - Offset(0, 2.6 * z), o + Offset(0, 2.6 * z), strich(const Color(0xFFF2FFF0), 0.5))
          ..drawLine(o - Offset(2.6 * z, 0), o + Offset(2.6 * z, 0), strich(const Color(0xFFF2FFF0), 0.5));
      }
    }
    Garten.regen(c, b, t, wie: nass);
    // Und am Himmel ein Hahn, so groß wie eine Laube.
    final o = Offset(m - (weit ? 4 : 0), weit ? -37 : -58), g = weit ? 0.94 : 1.16;
    const messing = Color(0xFFD9A84C), hell = Color(0xFFF7DC94), dunkel = Color(0xFF9A6E2C);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    if (nass > 0.02) c.drawPath(Path()..moveTo(10.4 - 1.6 * nass, 8)..lineTo(13.6 + 1.6 * nass, 8)..lineTo(13.6 + 5 * nass, 24)..lineTo(10.4 - 5 * nass, 24)..close(), Paint()..shader = ui.Gradient.linear(const Offset(0, 8), const Offset(0, 24), const [Color(0xB3BFD4F5), Color(0x00BFD4F5)]));
    c
      ..drawRect(const Rect.fromLTRB(-60, -4, -6, 3), Paint()..color = messing)
      ..drawRect(const Rect.fromLTRB(-60, -3, -6, -1.6), Paint()..color = hell)
      ..drawPath(Path()..moveTo(-8, -4)..lineTo(6, -4)..quadraticBezierTo(15.4, -4, 15.4, 5)..lineTo(15.4, 7.4)..lineTo(8.6, 7.4)..lineTo(8.6, 5)..quadraticBezierTo(8.6, 3, 6, 3)..lineTo(-8, 3)..close(), Paint()..color = messing)
      ..drawRect(const Rect.fromLTRB(7.8, 6.6, 16.2, 8.6), Paint()..color = dunkel)
      ..drawRRect(RRect.fromLTRBR(-9.6, -5, -6, 4, const Radius.circular(0.8)), Paint()..color = dunkel)
      ..drawRect(const Rect.fromLTRB(-1.6, -9, 2, -3.6), Paint()..color = dunkel);
    // Der Griff dreht sich zwei Mal ganz herum.
    final w = p * 4 * math.pi, breit = math.cos(w);
    c
      ..drawLine(Offset(0.2 - 8 * breit, -10), Offset(0.2 + 8 * breit, -10), strich(hell, 2.4))
      ..drawCircle(Offset(0.2 - 8 * breit, -10), 2, Paint()..color = Garten.rot)
      ..drawCircle(Offset(0.2 + 8 * breit, -10), 2, Paint()..color = Garten.rot)
      ..drawCircle(const Offset(0.2, -10), 1.7, Paint()..color = messing);
    // Ein allerletzter Tropfen.
    if (f >= 0) {
      final z = f < 0.8 ? sanft(f, 0, 0.8) : 1.0, y = 9.4 + (f < 0.8 ? 0 : 70 * math.pow(f - 0.8, 2).toDouble());
      if (y < 60) c.drawOval(Rect.fromCenter(center: Offset(12, y), width: 2 * z, height: 3 * z), Paint()..color = const Color(0xFFD6E5FA));
    }
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Himmelblau, so groß wie dein Wohnzimmer

  void _maleBecken(Canvas c, Buehne b0, Ankunftsstand a) {
    final weit = b0.breit > 100, b = b0, m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, an = n == 0 ? 0.0 : (n - 1 + sanft(da, 0, 0.3)) / 4;
    Garten.nacht(c, b, 60, t);
    final hx = weit ? 62.0 : 29.0, oben = 4.0, unten = weit ? 30.0 : 34.0, eng = weit ? 0.74 : 0.7;
    Path rand(double um) => Path()
      ..moveTo(m - hx * eng - um, oben - um * 0.5)
      ..lineTo(m + hx * eng + um, oben - um * 0.5)
      ..lineTo(m + hx + um * 1.3, unten + um * 0.6)
      ..lineTo(m - hx - um * 1.3, unten + um * 0.6)
      ..close();
    schein(c, Offset(m, (oben + unten) / 2), hx * 1.3, Garten.blau, 0.16 + 0.44 * an);
    c
      ..drawPath(rand(3.4), Paint()..color = const Color(0xFFD9D2C4))
      ..drawPath(rand(2.6), Paint()..color = const Color(0xFFF1EADA))
      ..save()
      ..clipPath(rand(0));
    verlauf(c, Rect.fromLTRB(m - hx - 4, oben, m + hx + 4, unten), [mische(const Color(0xFF2A6A94), const Color(0xFF7DE6F7), an), mische(const Color(0xFF1C4A74), const Color(0xFF2FB2DC), an)]);
    // Fugen am Boden, sie wackeln im Wasser.
    for (var i = 0; i < 9; i++) {
      final w = i / 8, y = oben + (unten - oben) * w * w;
      c.drawPath(glatt([for (var k = 0; k <= 10; k++) Offset(m - hx + 2 * hx * k / 10, y + 0.4 * math.sin(t * 1.6 + k + i))]), strich(const Color(0x40FFFFFF), 0.3));
    }
    for (var i = -7; i <= 7; i++) {
      c.drawLine(Offset(m + i * hx * eng / 7, oben), Offset(m + i * hx / 7, unten), strich(const Color(0x33FFFFFF), 0.3));
    }
    // Der Delfin aus kleinen Steinen. Er lächelt, erst recht, wenn alle Lampen an sind.
    final lacht = n >= 4 ? sanft(da, 0.4, 0.8) : 0.0;
    c
      ..save()
      ..translate(m, (oben + unten) / 2 + 2)
      ..scale(weit ? 1.5 : 1.12, weit ? 1.05 : 0.95)
      ..rotate(0.05 * math.sin(t * 0.9) - 0.1 * lacht);
    final leib = Path()..moveTo(-16, 6.4)..cubicTo(-12, -5, -1, -13, 9, -8)..quadraticBezierTo(13.4, -6, 13.6, -2.8)..quadraticBezierTo(17, -2.4, 19.4, -0.6)..quadraticBezierTo(20, 0.9, 18.2, 1.2)..lineTo(12.6, 1.4)..cubicTo(8, 5.6, -4, 2.4, -16, 6.4)..close();
    c
      ..drawPath(Path()..moveTo(-15, 5.4)..quadraticBezierTo(-18, 2.4, -22, 3)..quadraticBezierTo(-19.4, 5.4, -20.6, 10.6)..quadraticBezierTo(-17, 9.4, -15, 5.4)..close(), Paint()..color = const Color(0xFF2C6FB8))
      ..drawPath(Path()..moveTo(1.4, -9)..quadraticBezierTo(-0.6, -13.4, -4.6, -13.6)..quadraticBezierTo(-3.4, -10.6, -5, -6.6)..close(), Paint()..color = const Color(0xFF2C6FB8))
      ..drawPath(leib, Paint()..color = const Color(0xFF3F8FD8))
      ..save()
      ..clipPath(leib);
    for (var i = 0; i < 120; i++) {
      final x = -18 + (i % 20) * 1.95, y = -8 + (i ~/ 20) * 2.3;
      c.drawRect(Rect.fromLTWH(x, y, 1.6, 1.9), Paint()..color = mische(const Color(0xFF4F9FE2), wuerfel(i) > 0.5 ? Colors.white : const Color(0xFF1F5AA0), 0.16));
    }
    c
      ..restore()
      ..drawPath(Path()..moveTo(2, 2.6)..quadraticBezierTo(1, 7.4, -3.6, 8.6)..quadraticBezierTo(-2.6, 5, -3, 2.8)..close(), Paint()..color = const Color(0xFF2C6FB8))
      ..drawPath(Path()..moveTo(12.6, 1.4)..cubicTo(8, 5.6, -4, 2.4, -12, 5)..cubicTo(-4, 0.6, 6, 2.2, 12.6, 1.4)..close(), Paint()..color = const Color(0xFFD6F0FA))
      ..drawCircle(const Offset(10.2, -3.4), 1.3, Paint()..color = Garten.tinte)
      ..drawCircle(const Offset(10.6, -3.9), 0.45, Paint()..color = Colors.white)
      ..drawOval(const Rect.fromLTRB(7.2, -1.8, 9.8, -0.4), Paint()..color = const Color(0x99FF9AB8))
      ..drawPath(Path()..moveTo(18.8, 0.1)..quadraticBezierTo(14, 1.8 + 0.8 * lacht, 10.8, -0.2 - 1.2 * lacht), strich(const Color(0xFF16386A), 0.6));
    c.restore();
    // Lichtnetze.
    for (var i = 0; i < 7; i++) {
      final y = oben + 3 + (unten - oben - 4) * wuerfel(i + 3), x = m - hx + 2 * hx * wuerfel(i + 12) + 4 * math.sin(t * 0.8 + i);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 5, y - 2, x + 10, y)..quadraticBezierTo(x + 15, y + 2, x + 20, y), strich(Colors.white.withValues(alpha: 0.12 + 0.3 * an), 0.6));
    }
    c.restore();
    // Lampen am Rand, bei jedem Druck gehen einige an.
    final orte = <Offset>[
      for (var i = 0; i < 4; i++) Offset(m - hx * eng + 2 * hx * eng * (i + 0.5) / 4, oben - 1),
      for (var i = 0; i < 2; i++) Offset(m + hx * (eng + (1 - eng) * (0.3 + 0.4 * i)) + 2, oben + (unten - oben) * (0.3 + 0.4 * i)),
      for (var i = 1; i >= 0; i--) Offset(m - hx * (eng + (1 - eng) * (0.3 + 0.4 * i)) - 2, oben + (unten - oben) * (0.3 + 0.4 * i)),
    ];
    for (final (i, o) in orte.indexed) {
      final auf = n > i ~/ 2 ? (n == i ~/ 2 + 1 ? sanft(da, 0.08 * (i % 2), 0.2 + 0.08 * (i % 2)) : 1.0) : 0.0;
      if (auf > 0) schein(c, o, 12, const Color(0xFFFFF0B0), 0.7 * auf);
      c
        ..drawOval(Rect.fromCenter(center: o, width: 4.4, height: 2.2), Paint()..color = const Color(0xFF6A6480))
        ..drawOval(Rect.fromCenter(center: o - const Offset(0, 0.5), width: 3.2, height: 1.6), Paint()..color = mische(const Color(0xFF9A94A8), const Color(0xFFFFF6CF), auf));
    }
    // Ein Liegestuhl und du, mit den Zehen am Rand.
    if (weit) {
      final lx = m + hx + 1.0;
      c
        ..drawPath(Path()..moveTo(lx, 0)..lineTo(lx + 12, -13)..lineTo(lx + 14, -11.6)..lineTo(lx + 3, 1)..close(), Paint()..color = const Color(0xFFF58FB4))
        ..drawLine(Offset(lx + 9, -9), Offset(lx + 13, 2), strich(const Color(0xFF8A5F40), 1))
        ..drawLine(Offset(lx - 1, 2), Offset(lx + 6, -5), strich(const Color(0xFF8A5F40), 1));
    }
    c
      ..save()
      ..translate(weit ? m - hx - 1 : m - hx + 5, weit ? 5 : 1.6)
      ..scale(weit ? 1 : 0.82);
    _du.male(c, weg: 0, tempo: 0, licht: 0.7 + 0.3 * an, zeit: t, beugt: 0.1, nickt: 0.16, hand: Offset.lerp(const Offset(3, -12.4), const Offset(5, -18 + 0), lacht), andere: const Offset(1.6, -12), hutDafuer: Garten.strohhut);
    Garten.stiefel(c, licht: 0.7 + 0.3 * an);
    c.restore();
  }

  // ------------------------------------------------------------------ Und ihm dabei die Hand gehalten

  void _maleSalat(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_salat), oy = 6.0, her = a.her(_salat);
    // Fünf Wochen Sonne: rissige Erde, flirrende Luft.
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, 1), const [Color(0xFF5FB2DC), Color(0xFFF2DFA0), Color(0xFFF7CF80)], const [0, 0.7, 1]);
    final sonne = Offset(m + (weit ? 46 : 16), weit ? -44 : -58);
    schein(c, sonne, 40, const Color(0xFFFFF6C0), 0.9);
    c.drawCircle(sonne, 7, Paint()..color = const Color(0xFFFFFBE4));
    c.drawPath(huegel(-4, b.breit + 8, 6, 3, 15, 2), Paint()..color = const Color(0xFFC9B56A));
    verlauf(c, Rect.fromLTRB(-4, 0, b.breit + 4, b.tief + 2), const [Color(0xFFC79A66), Color(0xFF9A6E48), Color(0xFF3A281C)], const [0, 0.4, 1]);
    for (var i = 0; i < 16; i++) {
      final x = b.breit * wuerfel(i + 2), y = 2 + 14 * wuerfel(i + 30), g = 3 + 4 * wuerfel(i + 9);
      c.drawPath(Path()..moveTo(x, y)..lineTo(x + g * 0.4, y + 0.8)..lineTo(x + g, y + 0.2)..moveTo(x + g * 0.4, y + 0.8)..lineTo(x + g * 0.5, y + 2), strich(const Color(0xFF6E4A30), 0.5));
    }
    // Ein Schild: Gießkanne, durchgestrichen.
    final sx = m + (weit ? 40 : 21);
    c
      ..drawLine(Offset(sx, 3), Offset(sx, -20), strich(const Color(0xFF8A5F40), 1.2))
      ..drawCircle(Offset(sx, -24), 6.6, Paint()..color = Garten.creme)
      ..drawRRect(RRect.fromLTRBR(sx - 2.4, -25.4, sx + 2.2, -20.8, const Radius.circular(0.6)), Paint()..color = const Color(0xFF4F7F86))
      ..drawLine(Offset(sx + 2, -22.4), Offset(sx + 5, -25.6), strich(const Color(0xFF4F7F86), 0.9))
      ..drawArc(Rect.fromLTRB(sx - 2.6, -28, sx + 1.4, -23.4), math.pi, math.pi, false, strich(const Color(0xFF4F7F86), 0.7))
      ..drawCircle(Offset(sx, -24), 6.2, strich(Garten.rot, 1.2))
      ..drawLine(Offset(sx - 4.4, -28.4), Offset(sx + 4.4, -19.6), strich(Garten.rot, 1.2));
    // Der Salat, sehr schlapp. Mit einer Hand geht es ihm ein wenig besser.
    final o = Offset(m - (weit ? 4 : 5), oy), schlapp = 1 - 0.45 * p, g = weit ? 1.35 : 1.15;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawOval(const Rect.fromLTRB(-13, -1, 13, 2), Paint()..color = const Color(0x44301C10));
    for (var i = 0; i < 9; i++) {
      final s = (i - 4) / 4.0, w = s * (0.7 + 0.75 * schlapp) + 0.03 * math.sin(t * 1.2 + i), f = i.isEven ? const Color(0xFFA9C25E) : const Color(0xFF8FB04E);
      c
        ..save()
        ..translate(s * 3, -0.6)
        ..rotate(w);
      final laenge = 14.0 - 2 * s.abs();
      c
        ..drawPath(Path()..moveTo(0, 0)..cubicTo(-5, -4, -5.4, -laenge * 0.8, -1.6, -laenge)..quadraticBezierTo(0, -laenge - 1.6, 1.6, -laenge)..cubicTo(5.4, -laenge * 0.8, 5, -4, 0, 0)..close(), Paint()..color = mische(f, const Color(0xFFC9A860), 0.55 * schlapp))
        ..drawLine(Offset.zero, Offset(0, -laenge * 0.8), strich(const Color(0xFFDDE8A8), 0.6))
        ..restore();
    }
    // Ein Gesicht, müde, dann dankbar.
    final zu = p < 0.35 || (t % 3.1) < 0.14;
    for (final x in const [-2.4, 2.4]) {
      zu ? c.drawArc(Rect.fromCenter(center: Offset(x, -5), width: 2, height: 1.4), 0.3, 2.5, false, strich(Garten.tinte, 0.5)) : c.drawCircle(Offset(x + 0.4, -5.2), 0.7, Paint()..color = Garten.tinte);
    }
    c
      ..drawArc(p > 0.6 ? const Rect.fromLTRB(-1.6, -4.4, 1.6, -2) : const Rect.fromLTRB(-1.6, -2.8, 1.6, -0.8), p > 0.6 ? 0.4 : math.pi + 0.4, 2.3, false, strich(Garten.tinte, 0.5))
      ..restore();
    // Das Blatt, das er dir hinhält, und deine Hand.
    final blattAus = o + Offset(10 * g, -4 * g), hin = Offset(m + (weit ? 21 : 16), oy - 9 - 2 * p), kommt = 1 - sanft(her, 0.3, 1.2);
    c
      ..drawPath(Path()..moveTo(blattAus.dx - 4, blattAus.dy + 1)..quadraticBezierTo(blattAus.dx + 3, blattAus.dy - 5, hin.dx + 1, hin.dy - 0.6)..quadraticBezierTo(blattAus.dx + 4, blattAus.dy + 3, blattAus.dx - 4, blattAus.dy + 1)..close(), Paint()..color = const Color(0xFFA9C25E))
      ..drawPath(Path()..moveTo(blattAus.dx - 3, blattAus.dy + 0.6)..quadraticBezierTo(blattAus.dx + 3, blattAus.dy - 2.4, hin.dx, hin.dy - 0.4), strich(const Color(0xFFDDE8A8), 0.5));
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), h = hin + Offset(16 * kommt, 14 * kommt + 0.4 * math.sin(t * 1.6));
    c
      ..drawLine(h + const Offset(11, 8), h + const Offset(44, 34), strich(mantel, 10))
      ..drawOval(Rect.fromCenter(center: h + const Offset(6.6, 4.4), width: 11, height: 9), Paint()..color = haut)
      ..drawLine(h + const Offset(4, 3), h + Offset(-3 + 1.6 * (1 - p), 1.4), strich(haut, 2.6))
      ..drawLine(h + const Offset(5, 1.6), h + Offset(-1 + 1.4 * (1 - p), -1.8), strich(haut, 2.4));
    if (p > 0.5) {
      for (var i = 0; i < 2; i++) {
        final z = (t * 0.4 + i * 0.5) % 1, q = o + Offset(-6 + 12.0 * i + 2 * math.sin(z * 5), -22 - 12 * z), r = 1.7 * sanft(p, 0.5, 0.8) * math.sin(z * math.pi);
        c.drawPath(Path()..moveTo(q.dx, q.dy + r)..cubicTo(q.dx - 2 * r, q.dy - 0.4 * r, q.dx - r, q.dy - 1.6 * r, q.dx, q.dy - 0.5 * r)..cubicTo(q.dx + r, q.dy - 1.6 * r, q.dx + 2 * r, q.dy - 0.4 * r, q.dx, q.dy + r)..close(), Paint()..color = const Color(0xFFE85D75));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Sehr aufrecht, wie zum Vorlesen

  void _maleHinaus(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.96), m = b.breit / 2, t = a.zeit, p = a.anteil(_hinaus), hx = weit ? m - 30 : m - 12, hb = weit ? 40.0 : 21.0;
    Garten.nacht(c, b, 30, t, nass: 0.8, lichter: false);
    // Rechts leuchtet es blau aus dem Boden.
    final px = weit ? m + 52 : m + 25;
    schein(c, Offset(px, 2), 44, Garten.blau, 0.6 + 0.05 * math.sin(t * 2));
    c.drawOval(Rect.fromCenter(center: Offset(px + 4, 6), width: weit ? 46 : 30, height: 5), Paint()..color = const Color(0xFF7DE6F7));
    // Das Vereinsheim von außen: ein langes Fenster, darin alle nebeneinander, nur Köpfe.
    c
      ..drawRect(Rect.fromLTRB(hx - hb, -33, hx + hb, 3), Paint()..color = const Color(0xFF5E4638))
      ..drawPath(Path()..moveTo(hx - hb - 4, -32)..lineTo(hx - hb + 5, -43)..lineTo(hx + hb - 5, -43)..lineTo(hx + hb + 4, -32)..close(), Paint()..color = const Color(0xFF7A3B38));
    for (var x = hx - hb + 4; x < hx + hb; x += 5) {
      c.drawLine(Offset(x, -33), Offset(x, 3), strich(const Color(0xFF4A362C), 0.5));
    }
    final tuer = Rect.fromLTRB(hx + hb - (weit ? 14 : 10), -26, hx + hb - (weit ? 2 : 1), 3), r = Rect.fromLTRB(hx - hb + 3, -27, tuer.left - 3, -12);
    schein(c, r.center, 34, Garten.warm, 0.34);
    c
      ..drawRect(r.inflate(1.2), Paint()..color = Garten.creme)
      ..drawRect(r, Paint()..color = const Color(0xFFFFDF98))
      ..save()
      ..clipRect(r);
    final n = weit ? 8 : 5, d = r.width / n;
    for (var i = 0; i < n; i++) {
      Garten.alle[i].male(c, Offset(r.left + d * (i + 0.45), 3.4 + 1.2 * math.sin(i * 2.4)), zeit: t + i, licht: 0.7, nickt: 0.04 + 0.04 * math.sin(t + i), schatten: false, hand: const Offset(3, -11), andere: const Offset(2, -11));
    }
    c
      ..drawRect(Rect.fromLTRB(r.left, r.bottom - 4, r.right, r.bottom), Paint()..color = const Color(0x55FFFFFF))
      ..restore();
    for (var i = 1; i < (weit ? 4 : 3); i++) {
      final x = r.left + r.width * i / (weit ? 4 : 3);
      c.drawLine(Offset(x, r.top), Offset(x, r.bottom), strich(Garten.creme, 0.9));
    }
    c.drawRect(tuer, Paint()..color = const Color(0xFFFFE6AE));
    // Eine geht. Vor dem Licht ist sie nur ein Umriss, sehr gerade.
    schein(c, Offset(px - 14, -10), 34, Garten.blau, 0.4);
    final von = tuer.center.dx, bis = px - (weit ? 25 : 12), x = von + (bis - von) * p, blau = sanft(p, 0.3, 1);
    c.drawPath(Path()..moveTo(tuer.left, 3)..lineTo(tuer.right, 3)..lineTo(tuer.right + 9, 11)..lineTo(tuer.left - 4, 11)..close(), Paint()..color = const Color(0x55FFE6AE));
    Garten.umriss.male(c, Offset(x, 4.6), zeit: t, weg: x * 0.95, tempo: a.tempo, licht: 0.8, nickt: -0.1, beugt: -0.04);
    // Ein blauer Saum auf der Seite, zu der sie geht.
    c.drawLine(Offset(x + 2.6, -19), Offset(x + 3.4, -8), strich(Garten.blau.withValues(alpha: 0.95 * blau), 0.8));
    c.drawLine(Offset(x + 3, -21.6), Offset(x + 3.6, -19.4), strich(Garten.blau.withValues(alpha: 0.95 * blau), 0.7));
    if (weit) {
      c
        ..save()
        ..translate(hx - hb - 12, 6);
      _du.male(c, weg: 0, tempo: 0, licht: 0.7, zeit: t, nickt: -0.03, hand: const Offset(3, -12.6), hutDafuer: Garten.strohhut);
      Garten.stiefel(c, licht: 0.7);
      c.restore();
    }
    c.restore();
  }
}
