import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, vier Uhr: ein Brot in beiden Händen, das Traurigste, was man darüber sagen kann, und ein geschnitzter Vogel.
class AnkunftZwoelftesBrot extends Ankunftsbild {
  AnkunftZwoelftesBrot(super.look);

  static const _frisch = 1, _weg = 2, _tuer = 3;

  @override
  List<String> get atmo => const ['atmo_keller'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, tat: Tat.halten((l) => l.ankunft_sk6_ansehen, Icons.visibility_outlined, dauer: 3.6, ab: 0.8, klang: (n) {
      if (n == 8) Klang.instanz.spiele('regung_glas', varianten: 1, laut: 0.4, tonhoehe: 1.2);
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sk6_riechen, Icons.air_rounded, mal: 3, ab: 1, pause: 0.7, klang: (n) {
      Klang.instanz.spiele('eigen_schnief', varianten: 1, laut: 0.35);
      if (n == 3) Klang.instanz.einmal('szene_brotkruste', laut: 0.9, nach: const Duration(milliseconds: 600));
    })),
    Augenblick(zeile: 2, nach: 3.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sk6_mitgehen, Icons.directions_walk_rounded, dauer: 4, weg: 0.9, ab: 0.6, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.45);
      if (n % 5 == 4) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.35, tonhoehe: 0.9);
      if (n == 20) Klang.instanz.spiele('hand_streichen', varianten: 2, laut: 0.4);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sk6_nicken, Icons.check_rounded, mal: 1, ab: 1.8, klang: (_) => Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.4))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _frisch:
        _maleFrisch(c, b, a);
      case _weg:
        _maleWeg(c, b, a);
      case _tuer:
        _maleTuer(c, b, a);
      default:
        _maleHaende(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ So, wie er die Schatulle halten würde

  void _maleHaende(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(0), y = weit ? -16.0 : -17.0, atmet = 0.5 * math.sin(t * 1.4);
    Keller.raum(c, b, m, t, an: 0.5, kette: false);
    schein(c, Offset(m, y - 6), 42, Keller.warm, 0.55);
    // Seine Jacke, zwei Ärmel, zwei Hände.
    const jacke = Color(0xFF2E473B), tief = Color(0xFF223529), haut = Color(0xFFE6BE9E);
    c
      ..drawPath(Path()..moveTo(m - 34, b.tief + 4)..quadraticBezierTo(m - 32, y - 18, m - 13, y - 24)..lineTo(m + 13, y - 24)..quadraticBezierTo(m + 32, y - 18, m + 34, b.tief + 4)..close(), Paint()..color = tief)
      ..drawPath(Path()..moveTo(m - 7, y - 25)..lineTo(m, y - 14)..lineTo(m + 7, y - 25)..close(), Paint()..color = const Color(0xFF8E8E8C))
      ..drawLine(Offset(m, y - 14), Offset(m, b.tief + 4), strich(const Color(0xFF18261D), 0.7));
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawLine(Offset(m + s * 30, y + 8), Offset(m + s * 15, y + 10 + atmet), strich(jacke, 12))
        ..drawLine(Offset(m + s * 17.4, y + 9.6 + atmet), Offset(m + s * 15.8, y + 9.8 + atmet), strich(const Color(0xFF8E8E8C), 10.4));
    }
    // Das Brot. Wer lange hinsieht, sieht, was dort liegen sollte.
    Keller.brot(c, Offset(m, y + 1.4 + atmet), g: 2.3);
    final an = sanft(p, 0.15, 0.7) * (0.72 + 0.28 * math.sin(t * 3)) * (a.fertigHer(0) >= 0 ? 1 - 0.55 * sanft(a.fertigHer(0), 0.4, 1.6) : 1);
    if (an > 0.01) {
      final st = strich(const Color(0xFFF6D477).withValues(alpha: an), 0.75), r = Rect.fromLTRB(m - 15, y - 6 + atmet, m + 15, y + 7.6 + atmet);
      schein(c, r.center, 24, const Color(0xFFF6D477), 0.45 * an);
      c
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.4)), Paint()..color = const Color(0xFFD7AE5C).withValues(alpha: 0.3 * an))
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.4)), st)
        ..drawLine(Offset(r.left, r.top + 5), Offset(r.right, r.top + 5), st);
      for (var i = 0; i < 5; i++) {
        c
          ..drawCircle(Offset(m - 11 + 5.5 * i, r.top + 2.5), 1.6, st)
          ..drawCircle(Offset(m - 11 + 5.5 * i, r.top + 9.4), 1.9, st);
      }
      c.drawRRect(RRect.fromLTRBR(m - 1.6, r.top + 3.6, m + 1.6, r.top + 7.4, const Radius.circular(0.6)), st);
    }
    for (final s in const [-1.0, 1.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(m + s * 13, y + 7.4 + atmet), width: 9, height: 8), Paint()..color = haut);
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(m + s * (12.6 - i * 0.4), y + 5.2 + 1.9 * i + atmet), Offset(m + s * (6.6 + 0.6 * (i - 1.2).abs()), y + 4.6 + 1.8 * i + atmet), strich(mische(haut, Colors.white, 0.08 + 0.05 * (i % 2)), 2));
      }
      c.drawLine(Offset(m + s * 13.4, y + 4 + atmet), Offset(m + s * 11, y - 2.6 + atmet), strich(haut, 2.4));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Es ist noch frisch

  void _maleFrisch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.06), m = b.breit / 2, t = a.zeit, n = a.mal, riecht = n > 0 ? stoss(a.seit, 0.9) : 0.0, da = a.her(_frisch);
    Keller.raum(c, b, m - 4, t, an: 0.72, kette: false);
    schein(c, Offset(m + 6, -16), 30, Keller.warm, 0.4);
    Keller.schneider.male(c, Offset(m + 9, 2), zeit: t, links: true, nickt: 0.22, beugt: 0.06, hand: const Offset(6.2, -15.4), andere: const Offset(7, -14.4), inDerHand: (c) => Keller.brot(c, const Offset(1.6, -1.6), g: 0.85));
    // Der Duft zieht dahin, wo jemand schnuppert.
    for (var i = 0; i < 4; i++) {
      final z = (t * 0.35 + i / 4) % 1, zug = 10 * z * (0.25 + 0.75 * (n > 0 ? 1 - sanft(a.seit, 0.8, 2.4) : 0)), o = Offset(m + 0.6 + 1.6 * i - zug, -20 - 9 * z + 3 * z * riecht);
      c.drawPath(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + 1.8, o.dy - 1.8, o.dx, o.dy - 3.4)..quadraticBezierTo(o.dx - 1.8, o.dy - 5, o.dx, o.dy - 6.6), strich(const Color(0xFFF3DDB0).withValues(alpha: 0.75 * math.sin(z * math.pi)), 0.6));
    }
    blase(c, Offset(m + 4, -30), weit ? zitat(1) : zweizeilig(zitat(1)), sanft(da, 0.4, 0.7) * (1 - sanft(da, 5.4, 6)), gross: 3.4, links: !weit ? false : true);
    c
      ..save()
      ..translate(m - (weit ? 14 : 12) + 2 * riecht, 3);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, beugt: 0.05 + 0.2 * riecht, nickt: -0.12 * riecht, augenZu: riecht > 0.4, hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Den ganzen Weg zurück

  void _maleWeg(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.96), m = b.breit / 2, t = a.zeit, p = a.anteil(_weg), f = a.fertigHer(_weg), tx = m + (weit ? 26 : 12), geht = p > 0.02 && p < 0.98 ? 1.0 : 0.0;
    Keller.raum(c, b, tx, t, an: 0.62, kette: false);
    Keller.bogentuer(c, tx, t);
    schein(c, Offset(tx, -20), 24, Keller.warm, 0.35);
    // Links bleiben die anderen zurück und sagen auch nichts.
    if (weit) {
      for (final (i, wer) in [Keller.dilara, Keller.tim, Keller.selin].indexed) {
        wer.male(c, Offset(m - 60 + 9.0 * i, 0.6), zeit: t + i, licht: 0.6, nickt: 0.14, hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
      }
    }
    final von = weit ? m - 22 : m - 13, x = von + (tx - 9.4 - von) * p, streicht = f > 0.4 ? math.sin((f - 0.4) * 2.4) : 0.0, hoch = sanft(f, 0.1, 0.5);
    Keller.schneider.male(c, Offset(x, 2.2), zeit: t, weg: x, tempo: geht * 0.7, nickt: 0.2 - 0.3 * hoch, beugt: 0.08, hand: Offset.lerp(const Offset(5.6, -15), Offset(8.4 + 1.2 * streicht, -25.4 - 0.5 * streicht.abs()), hoch), andere: const Offset(6.4, -14.4), inDerAnderen: (c) => Keller.brot(c, const Offset(1, -1.4), g: 0.8));
    c
      ..save()
      ..translate(x - (weit ? 17 : 14.6), 4);
    _du.male(c, weg: x + 6, tempo: geht * 0.7, licht: 0.9, zeit: t, nickt: 0.1);
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Der Kopf ist mir egal

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.42 : 1.12), m = b.breit / 2, t = a.zeit, da = a.her(_tuer), f = a.fertigHer(_tuer), tx = m + (weit ? 17 : 11.5);
    Keller.raum(c, b, tx, t, an: 0.62, kette: false);
    Keller.bogentuer(c, tx, t);
    schein(c, Offset(m, -22), 26, Keller.warm, 0.4);
    Keller.schneider.male(c, Offset(m + (weit ? 6 : 5), 2.2), zeit: t, links: true, nickt: 0.02, hand: const Offset(5.6, -15), andere: const Offset(6.4, -14.4), inDerHand: (c) => Keller.brot(c, const Offset(1.4, -1.6), g: 0.8), amKopf: (c) {
      // Ein Pflaster über der Beule. Er hat es vergessen.
      c
        ..save()
        ..translate(-0.6, -3.4)
        ..rotate(-0.3)
        ..drawRRect(RRect.fromLTRBR(-1.5, -0.6, 1.5, 0.6, const Radius.circular(0.4)), Paint()..color = const Color(0xFFF3DDB0))
        ..drawRect(const Rect.fromLTRB(-0.5, -0.5, 0.5, 0.5), Paint()..color = const Color(0xFFE0BE8A))
        ..restore();
    });
    blase(c, Offset(m + 2, -30), weit ? zitat(3) : zweizeilig(zitat(3)), sanft(da, 0.4, 0.7), gross: 3.6, links: weit);
    c
      ..save()
      ..translate(m - (weit ? 15 : 13), 3);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: f < 0 ? 0.02 : 0.02 + 0.22 * stoss(f, 0.45) + 0.2 * stoss(f - 0.5, 0.45), hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }
}
