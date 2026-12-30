import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, Viertel nach eins: ein Handschlag statt einer Miete, ein Kugelschreiber, den man bis zum Kamin hört, und
/// einer, der geht, als wäre unter ihm etwas gesprungen.
class AnkunftWelcheMiete extends Ankunftsbild {
  AnkunftWelcheMiete(super.look);

  static const _stift = 1, _geht = 2, _alle = 3;

  @override
  List<String> get atmo => const ['atmo_burgnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.4, tat: Tat.tippen((l) => l.ankunft_gw4_nachfragen, Icons.help_outline_rounded, mal: 3, ab: 1, pause: 1.2, klang: (n) => Klang.instanz.spiele(const ['muenze', 'lampen_an', 'bunt_schlag'][(n - 1).clamp(0, 2)], varianten: 1, laut: 0.55, nach: const Duration(milliseconds: 250)))),
    Augenblick(zeile: 1, nach: 2.4, schnitt: true, tat: Tat.halten((l) => l.ankunft_gw4_still, Icons.hearing_rounded, dauer: 4.2, ab: 0.8, klang: (n) {
      if (n == 5) Klang.instanz.spiele('hand_feuer', varianten: 1, laut: 0.25);
      if (n == 15) Klang.instanz.spiele('schalter', varianten: 1, laut: 0.8, tonhoehe: 1.5);
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_gw4_nachsehen, Icons.visibility_outlined, dauer: 5.4, ab: 2.4, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.45 - 0.012 * n);
    })),
    Augenblick(zeile: 3, nach: 2.4, klang: () => Klang.instanz.spiele('tuer_eisen', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 350)), tat: Tat.tippen((l) => l.ankunft_gw4_mitreden, Icons.forum_outlined, mal: 5, ab: 1.6, pause: 0.35, klang: (n) {
      if (n == 1) Klang.instanz.einmal('szene_allereden', laut: 0.8);
      Klang.instanz.spiele(n.isEven ? 'probe_husten' : 'regung_stuhl', varianten: 1, laut: 0.3 + 0.05 * n, tonhoehe: 0.9 + 0.06 * n);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _stift:
        _maleStift(c, b, a);
      case _geht || _alle:
        _maleGeht(c, b, a);
      default:
        _maleHandschlag(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _thron(Canvas c, Offset o, double t, {bool links = false, Offset hand = const Offset(6.4, -13.8), double nickt = 0}) {
    Burg.sessel(c, o, links: links);
    Burg.wartBlank.sitze(c, o, zeit: t, links: links, sitz: 7.4, nickt: nickt, hand: hand, andere: const Offset(5.6, -13.4), amKopf: (c) => Burg.erbsen(c, const Offset(-0.4, -4.4), g: 1.1, winkel: 0.04 * math.sin(t * 1.6)));
    Burg.sessel(c, o, links: links, davor: true);
  }

  // ------------------------------------------------------------------ Mit Handschlag

  void _maleHandschlag(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.94), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, sx = m + (weit ? 16 : 11);
    Burg.raum(c, b, m, t, an: 0.52, kerzen: 0.9);
    if (weit) Burg.kamin(c, m + 48, t, glut: 0.9);
    schein(c, Offset(m + (weit ? 40 : 30), -10), 44, const Color(0xFFFF9A40), 0.36);
    _thron(c, Offset(sx, 3), t, links: true, nickt: n > 0 ? 0.06 * math.sin(da * 7) * (1 - sanft(da, 0.4, 1)) : 0.02, hand: n == 1 ? Offset(8.4, -17 + 0.5 * math.sin(da * 6)) : const Offset(6.4, -13.8));
    c
      ..save()
      ..translate(m - (weit ? 12 : 15), 4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.05 + 0.05 * (n > 0 ? stoss(da, 0.4) : 0), hand: Offset.lerp(const Offset(3.4, -13.4), const Offset(6.4, -18), n > 0 ? stoss(da, 0.6) : 0), andere: const Offset(2.4, -14.6), inDerAnderen: (c) => c.drawRect(const Rect.fromLTRB(-0.4, -2.8, 3, 1), Paint()..color = Burg.creme));
    c.restore();
    if (weit) {
      Burg.jonas.male(c, Offset(m - 34, 1), zeit: t, licht: 0.86, nickt: 0.05, hand: const Offset(3.6, -13.4), andere: const Offset(4, -13.6));
      Burg.paulina.male(c, Offset(m - 47, 0.6), zeit: t, licht: 0.8, nickt: 0.04, hand: const Offset(4.6, -15.4), andere: const Offset(4, -14.4));
    }
    // Drei Bilder über seinem Kopf: kein Cent, die Lampen im Sommer, der Handschlag.
    final d = weit ? 25.0 : 18.6, oy = weit ? -40.0 : -45.0, g = weit ? 1.0 : 0.8, mitte = weit ? sx - 6 : m;
    for (var i = 0; i < 3; i++) {
      if (n <= i) continue;
      final auf = n == i + 1 ? sanft(da, 0.1, 0.45) : 1.0, o = Offset(mitte + (i - 1) * d, oy + (i == 1 ? -2.4 : 0));
      Burg.gedanke(c, o, 23 * g, 17 * g, Offset(sx - 1, -28), auf);
      if (auf < 0.4) continue;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(g * auf);
      switch (i) {
        case 0:
          c
            ..drawCircle(Offset.zero, 4, Paint()..color = Burg.gold)
            ..drawCircle(Offset.zero, 3.1, strich(const Color(0xFFB98A22), 0.5));
          schreibe(c, '€', const Offset(0, 0), gross: 4.6, farbe: const Color(0xFF7A5A12));
          c.drawLine(const Offset(-5, 4), const Offset(5, -4), strich(const Color(0xFFD63A4A), 1.3));
        case 1:
          c.drawPath(Path()..moveTo(-8, -3)..quadraticBezierTo(0, 2, 8, -3), strich(Burg.tinte, 0.4));
          for (var k = 0; k < 5; k++) {
            final w = k / 4, p = Offset(-7 + 14 * w, -2.4 + 9 * w * (1 - w) * 1.0);
            schein(c, p, 3.4, Burg.warm, 0.8);
            c.drawCircle(p + const Offset(0, 0.6), 1, Paint()..color = Burg.bunt[const [0, 1, 2, 4, 1][k]]);
          }
          c.drawPath(Path()..moveTo(-3.6, 5.4)..lineTo(-3.6, 2.4)..lineTo(-2.4, 2.4)..lineTo(-2.4, 3.4)..lineTo(-0.6, 3.4)..lineTo(-0.6, 2.4)..lineTo(0.6, 2.4)..lineTo(0.6, 3.4)..lineTo(2.4, 3.4)..lineTo(2.4, 2.4)..lineTo(3.6, 2.4)..lineTo(3.6, 5.4)..close(), Paint()..color = const Color(0xFF8B94B0));
        case _:
          final sch = 0.6 * math.sin(t * 6);
          c
            ..drawLine(Offset(-8.4, 2 + sch * 0.4), Offset(-2.6, 0.4 + sch), strich(const Color(0xFF24242C), 3.6))
            ..drawLine(Offset(8.4, 2 + sch * 0.4), Offset(2.6, 0.4 + sch), strich(const Color(0xFF4E5A3C), 3.6))
            ..drawOval(Rect.fromCenter(center: Offset(-1, 0.2 + sch), width: 5, height: 3.8), Paint()..color = const Color(0xFFD9A983))
            ..drawOval(Rect.fromCenter(center: Offset(1.2, 0 + sch), width: 4.6, height: 3.6), Paint()..color = const Color(0xFFE2B594));
          for (var k = 0; k < 3; k++) {
            c.drawLine(Offset(0.2 + 1.1 * k, -1.2 + sch), Offset(-0.4 + 1.1 * k, 1.4 + sch), strich(const Color(0xFFC08E6C), 0.35));
          }
      }
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Klick

  void _maleStift(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1.02), m = b.breit / 2, t = a.zeit, p = a.anteil(_stift), klick = sanft(p, 0.68, 0.74), her = p > 0.7 ? 1.0 : 0.0, f = a.fertigHer(_stift);
    Burg.raum(c, b, m + 21, t, an: 0.4, kerzen: 0.7);
    final flackert = 0.42 + 0.05 * math.sin(t * 7) + 0.04 * math.sin(t * 11.3);
    schein(c, Offset(m - (weit ? 50 : 30), -14), 60, const Color(0xFFFF9A40), flackert);
    // Der Blazer, ganz nah. Davor eine Hand und ein Kugelschreiber.
    const blau = Color(0xFF2547A8);
    c
      ..drawPath(Path()..moveTo(m - 34, 40)..lineTo(m - 29, -26)..quadraticBezierTo(m - 26, -38, m - 9, -41)..lineTo(m + 9, -41)..quadraticBezierTo(m + 26, -38, m + 29, -26)..lineTo(m + 34, 40)..close(), Paint()..color = blau)
      ..drawPath(Path()..moveTo(m - 8, -41)..lineTo(m, -14)..lineTo(m + 8, -41)..close(), Paint()..color = const Color(0xFFF4F1EA))
      ..drawPath(Path()..moveTo(m - 9, -41)..lineTo(m - 16, -28)..lineTo(m - 10, -25)..lineTo(m, -8)..lineTo(m, -14)..close(), Paint()..color = const Color(0xFF1B3684))
      ..drawPath(Path()..moveTo(m + 9, -41)..lineTo(m + 16, -28)..lineTo(m + 10, -25)..lineTo(m, -8)..lineTo(m, -14)..close(), Paint()..color = const Color(0xFF1B3684))
      ..drawLine(Offset(m, -8), Offset(m, 40), strich(const Color(0xFF16296A), 0.7));
    for (var i = 0; i < 12; i++) {
      c.drawLine(Offset(m - 28 + 5.0 * i, -24), Offset(m - 30 + 5.4 * i, 40), strich(const Color(0x22000000), 0.5));
    }
    const haut = Color(0xFFF1D3BC), fuge = Color(0xFFD9AE90);
    final zittert = 0.12 * math.sin(t * 17) * sanft(p, 0.3, 0.68) * (1 - her), hy = -12 + zittert;
    c
      ..save()
      ..translate(m + 2, hy)
      ..rotate(-0.28);
    // Der Stift, senkrecht in der Faust, oben der Knopf.
    c
      ..drawRRect(RRect.fromLTRBR(-1.5, -13, 1.5, 13, const Radius.circular(0.8)), Paint()..color = const Color(0xFFD5DEE8))
      ..drawRect(const Rect.fromLTRB(-1.5, -3, 1.5, 12), Paint()..color = const Color(0xFF2A2F48))
      ..drawPath(Path()..moveTo(-1.4, 12.6)..lineTo(1.4, 12.6)..lineTo(0, 17)..close(), Paint()..color = const Color(0xFFD5DEE8))
      ..drawRect(Rect.fromLTRB(-0.9, -15.4 + 1.6 * klick, 0.9, -12.6), Paint()..color = const Color(0xFFD63A4A));
    if (klick > 0.5) c.drawLine(const Offset(0, 16.6), const Offset(0, 18.2), strich(Burg.tinte, 0.5));
    // Die Hand und der Daumen darüber.
    c
      ..drawPath(Path()..moveTo(6, 26)..lineTo(16, 24)..lineTo(10, 2)..lineTo(2, 2)..close(), Paint()..color = const Color(0xFF1F3E94))
      ..drawRRect(RRect.fromLTRBR(-5.4, -7.6, 8, 6.6, const Radius.circular(4)), Paint()..color = haut);
    for (var i = 0; i < 4; i++) {
      c
        ..drawRRect(RRect.fromLTRBR(-6.4, -7 + 3.3 * i, 3.6, -3.9 + 3.3 * i, const Radius.circular(1.6)), Paint()..color = haut)
        ..drawLine(Offset(-5.4, -3.8 + 3.3 * i), Offset(3, -3.8 + 3.3 * i), strich(fuge, 0.35));
    }
    final dy = -16.6 + 1.7 * klick + 0.8 * (1 - sanft(p, 0.2, 0.6));
    c
      ..drawLine(const Offset(6, -4), Offset(3.4, dy + 1.4), strich(haut, 4))
      ..drawLine(Offset(3.4, dy + 1.4), Offset(-0.2, dy + 0.6), strich(haut, 3.4))
      ..drawRRect(RRect.fromLTRBR(-2, dy - 0.8, 0.8, dy + 1, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF9E8DC))
      ..restore();
    // Der Klick geht durch den ganzen Keller.
    if (her > 0) {
      final w = f >= 0 ? sanft(f, 0, 1.4) : sanft(p, 0.7, 1) * 0.3;
      for (var i = 0; i < 9; i++) {
        final g = -math.pi * (0.02 + 0.96 * i / 8) - 0.28, o = Offset(m - 2, -27), r = 5 + 9 * w;
        c.drawLine(o + Offset(math.cos(g), math.sin(g)) * r, o + Offset(math.cos(g), math.sin(g)) * (r + 3.2), strich(Burg.warm.withValues(alpha: (1 - w).clamp(0.25, 1.0)), 0.8));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Nicht schnell. Und dann reden alle

  static const _worte = ['?', '€', '!', '…', '?!', '%', '€?', '!!', '???', '=', '€€', '?'];

  void _maleGeht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.92), m = b.breit / 2, t = a.zeit, alle = a.i == _alle, p = a.anteil(_geht), da = a.her(_geht), n = alle ? a.mal : 0, tx = m + (weit ? 44 : 19), zu = alle ? sanft(a.her(_alle), 0.05, 0.38) : 0.0, ruettelt = alle ? 0.5 * math.sin(a.her(_alle) * 60) * (1 - sanft(a.her(_alle), 0.38, 0.8)) * zu : 0.0;
    c.translate(ruettelt, 0);
    Burg.raum(c, b, tx - 21, t, an: 0.5, kerzen: 0.9, zug: 0.7 * sanft(p, 0.7, 1) * (1 - zu));
    Burg.turmbogen(c, tx, t, spalt: 1 - zu);
    final von = m + (weit ? 4 : -6), bis = tx - 1, x = von + (bis - von) * p;
    // Ein Sprung im Boden, er läuft ihm nach.
    if (p > 0.02 || alle) {
      final q = alle ? 1.0 : p, pts = <Offset>[];
      for (var i = 0; i <= 26 * q; i++) {
        final w = i / 26;
        pts.add(Offset(von + (bis - von) * w - 2, 3.6 + 1.2 * (wuerfel(i + 3) - 0.5) * 2 + (i.isEven ? 0.8 : -0.8)));
      }
      final riss = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final o in pts.skip(1)) {
        riss.lineTo(o.dx, o.dy);
      }
      c.drawPath(riss, strich(const Color(0xFF12131F), 0.7));
      for (var i = 3; i < pts.length; i += 5) {
        c.drawLine(pts[i], pts[i] + Offset(1.8, i % 2 == 0 ? 2.4 : -1.8), strich(const Color(0xFF12131F), 0.45));
      }
    }
    // Alle anderen: erst ganz still, dann gar nicht mehr.
    final leute = [Burg.kamil, Burg.annika, Burg.paulina, Burg.amar, Burg.zofia, Burg.dino], anzahl = weit ? 6 : 3, l = weit ? m - 72 : m - 27, d = weit ? 11.4 : 8.6;
    final redet = alle && a.her(_alle) > 0.9;
    for (var i = 0; i < anzahl; i++) {
      final wer = leute[weit ? i : i + 1], px = l + d * i, laut = redet ? math.sin(t * (6 + i) + i * 2) : 0.0;
      wer.male(c, Offset(px, i.isEven ? 1 : 3), zeit: t + i, links: redet && i.isOdd, licht: 0.92, nickt: 0.05 + 0.08 * laut, beugt: 0.05 * laut, hand: redet ? Offset(6 + 1.4 * laut, -17 - 3 * laut.abs()) : const Offset(3, -12.4), andere: redet ? Offset(4.6 - laut, -15) : const Offset(1.6, -11.6));
    }
    if (!alle || zu < 0.7) {
      final dreht = sanft(da, 1.5, 1.8), hinter = p > 0.86 ? 1 - sanft(p, 0.86, 0.99) * 0.55 : 1.0;
      c.save();
      if (p > 0.8) c.clipRect(Rect.fromLTRB(-40, -60, tx + 8, 10));
      Burg.jonas.male(c, Offset(x, 2.4 - 1.6 * sanft(p, 0.8, 1)), zeit: t, weg: x, tempo: p > 0.01 && p < 0.99 ? 0.55 : 0, licht: hinter, links: dreht < 0.5, nickt: 0.1 + 0.12 * dreht, beugt: 0.04 * dreht, hand: da < 1.5 ? Offset(6 + 1.4 * math.sin(da * 7), -17) : (p > 0.01 ? null : const Offset(2, -11.6)), andere: p > 0.01 ? null : const Offset(1.4, -11.4));
      c.restore();
      if (!alle && da < 2.3) blase(c, Offset(x - 3, -28), '…', sanft(da, 0.4, 0.7) * (1 - sanft(da, 1.7, 2)), gross: 5, links: true);
    }
    // Zeichen über Zeichen, bis man die Wand nicht mehr sieht.
    if (alle) {
      final viele = (n * (weit ? 5 : 3)).clamp(0, 25);
      for (var i = 0; i < viele; i++) {
        final jung = i >= (n - 1) * (weit ? 5 : 3), auf = jung ? sanft(a.seit, 0.03 * (i % 5), 0.26 + 0.03 * (i % 5)) : 1.0, spalte = i % (weit ? 5 : 3), reihe = i ~/ (weit ? 5 : 3);
        final o = Offset((weit ? m - 70 : m - 25) + (weit ? 13.6 : 11.6) * spalte + (reihe.isOdd ? 5 : 0) + 0.4 * math.sin(t * 3 + i), -29 - 7.4 * reihe + 0.5 * math.sin(t * 4 + i * 2));
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(0.09 * math.sin(i * 2.7))
          ..scale(auf)
          ..drawRRect(RRect.fromLTRBR(-5.4, -3.4, 5.4, 3.2, const Radius.circular(2)), Paint()..color = i % 4 == 3 ? const Color(0xFFFFE3A0) : Burg.creme)
          ..drawPath(Path()..moveTo(-1.6, 3)..lineTo(-2.8, 5.6)..lineTo(1, 3)..close(), Paint()..color = i % 4 == 3 ? const Color(0xFFFFE3A0) : Burg.creme);
        if (auf > 0.5) schreibe(c, _worte[i % _worte.length], Offset.zero, gross: 4.2, farbe: i % 3 == 0 ? const Color(0xFFB8243A) : Burg.tinte);
        c.restore();
      }
    }
    // Du stehst zwischen ihm und ihnen.
    if (weit) {
      c
        ..save()
        ..translate(m - 12, 5);
      _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.03, hand: const Offset(3, -12.6), andere: const Offset(1.4, -11.8));
      c.restore();
    }
    c.restore();
  }
}
