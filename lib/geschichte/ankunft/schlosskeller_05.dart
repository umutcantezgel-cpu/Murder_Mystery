import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, drei Uhr: ein Handschuh wie aus der Speisekarte, ein Halbkreis aus Stühlen und einer, der stehen muss.
class AnkunftDerFalsche extends Ankunftsbild {
  AnkunftDerFalsche(super.look);

  static const _halbkreis = 1, _mitte = 2;

  @override
  List<String> get atmo => const ['atmo_saalstill'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.ziehen((l) => l.ankunft_sk5_haube, Icons.room_service_outlined, richtung: AxisDirection.up, dauer: 1.8, weg: 0.4, ab: 0.8, klang: (n) {
      if (n == 2) Klang.instanz.spiele('hand_topfdeckel', varianten: 1, laut: 0.5);
      if (n == 20) Klang.instanz.spiele('tisch_glocke', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sk5_stuhl, Icons.chair_alt_outlined, mal: 4, ab: 0.8, pause: 0.55, klang: (_) => Klang.instanz.spiele('regung_stuhl', varianten: 2, laut: 0.6))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, klang: () => Klang.instanz.einmal('szene_ollisteht', laut: 0.9), tat: Tat.halten((l) => l.ankunft_sk5_aushalten, Icons.hourglass_bottom_rounded, dauer: 5, ab: 0.8, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.3);
      if (n == 11) Klang.instanz.spiele('eigen_raeusper', varianten: 1, laut: 0.3);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _halbkreis:
        _maleHalbkreis(c, b, a);
      case _mitte:
        _maleMitte(c, b, a);
      default:
        _maleHandschuh(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Als könnte man ihn bestellen

  void _maleHandschuh(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(0), y = weit ? -10.0 : -12.0;
    Keller.raum(c, b, m, t, an: 0.7);
    schein(c, Offset(m, y - 14), 40, Keller.warm, 0.5);
    c
      ..drawRect(Rect.fromLTRB(-4, y - 2, b.breit + 4, b.tief + 4), Paint()..color = const Color(0xFFC08A54))
      ..drawRect(Rect.fromLTRB(-4, y + 13, b.breit + 4, b.tief + 4), Paint()..color = Keller.holz)
      ..drawRect(Rect.fromLTRB(-4, y + 13, b.breit + 4, y + 14.4), Paint()..color = const Color(0x55200F18));
    for (var i = 0; i < 10; i++) {
      final x = b.breit * wuerfel(i), w = 8 + 16 * wuerfel(i + 9);
      c.drawLine(Offset(x, y + 1 + 11 * wuerfel(i + 20)), Offset(x + w, y + 1.2 + 11 * wuerfel(i + 20)), strich(const Color(0x33703A20), 0.4));
    }
    // Teller, gefaltete Serviette, Handschuh.
    c.drawOval(Rect.fromCenter(center: Offset(m + 1, y + 8), width: 45, height: 12), Paint()..color = const Color(0x44200F18));
    Keller.teller(c, Offset(m, y + 6), g: 4.8);
    c
      ..drawPath(Path()..moveTo(m - 15, y + 6)..lineTo(m - 3, y + 1.4)..lineTo(m + 15.6, y + 4)..lineTo(m + 4, y + 9.6)..close(), Paint()..color = const Color(0xFFD6437F))
      ..drawPath(Path()..moveTo(m - 15, y + 6)..lineTo(m - 3, y + 1.4)..lineTo(m + 1, y + 8.4)..close(), Paint()..color = const Color(0xFFE2679A))
      ..save()
      ..translate(m, y + 4)
      ..rotate(-0.12);
    const leder = Color(0xFFC99A5C), tief = Color(0xFF9A6E3A);
    c.drawRRect(RRect.fromLTRBR(-12, -4.4, -5.6, 2.6, const Radius.circular(1)), Paint()..color = const Color(0xFF6E4A2A));
    for (var i = 0; i < 4; i++) {
      c
        ..drawLine(Offset(3, -2.8 + 1.7 * i), Offset(11.6 - (i - 1.4).abs() * 1.4, -3.4 + 2.1 * i), strich(tief, 2.5))
        ..drawLine(Offset(3, -3 + 1.7 * i), Offset(11.4 - (i - 1.4).abs() * 1.4, -3.6 + 2.1 * i), strich(leder, 2));
    }
    c
      ..drawLine(const Offset(-2, -2), const Offset(3.4, -7), strich(tief, 3))
      ..drawLine(const Offset(-2, -2.2), const Offset(3.2, -7), strich(leder, 2.4))
      ..drawRRect(RRect.fromLTRBR(-7, -4.8, 5, 3, const Radius.circular(2.4)), Paint()..color = leder)
      ..drawPath(Path()..moveTo(-4, -3)..lineTo(2.6, -2.6)..moveTo(-4, -1)..lineTo(3, -0.6)..moveTo(-4, 1)..lineTo(2.6, 1.4), strich(tief, 0.35))
      ..restore();
    // Die Haube. Darunter könnte alles sein.
    final h = 34 * Curves.easeInOut.transform(p), kipp = 0.35 * p;
    if (p < 1 || a.fertigHer(0) < 0.4) {
      final weg = a.fertigHer(0) > 0 ? sanft(a.fertigHer(0), 0, 0.4) : 0.0;
      c
        ..save()
        ..translate(m + 8 * p + 60 * weg, y + 5.6 - h)
        ..rotate(kipp)
        ..drawPath(Path()..moveTo(-19.6, 0)..cubicTo(-19.6, -24, 19.6, -24, 19.6, 0)..close(), Paint()..color = const Color(0xFFB9C4CC))
        ..drawPath(Path()..moveTo(-16, -3)..cubicTo(-15, -17, -4, -18.6, 1, -18)..cubicTo(-8, -16, -12, -9, -12.4, -3)..close(), Paint()..color = const Color(0xFFE6EDF1))
        ..drawRRect(RRect.fromLTRBR(-21, -1.4, 21, 1.2, const Radius.circular(1)), Paint()..color = const Color(0xFF93A1AC))
        ..drawCircle(const Offset(0, -19.4), 2, Paint()..color = const Color(0xFF93A1AC))
        ..drawCircle(const Offset(-0.5, -19.9), 0.7, Paint()..color = Colors.white)
        ..restore();
    }
    if (p > 0.6) {
      for (var i = 0; i < 7; i++) {
        final w = -math.pi + math.pi * (i + 0.5) / 7, an = sanft(p, 0.6, 1) * (0.5 + 0.5 * math.sin(t * 3 + i)), o = Offset(m, y + 2);
        c.drawLine(o + Offset(math.cos(w) * 27, math.sin(w) * 15), o + Offset(math.cos(w) * 32, math.sin(w) * 19), strich(Keller.warm.withValues(alpha: an), 0.7));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Er nennt es eine Aussprache

  /// Zehn Plätze im Halbkreis, von hinten außen nach vorn: Mitte, Tiefe, wer da sitzt.
  static List<(double, double)> _plaetze(bool weit) => weit
      ? const [(-46.0, 7.0), (-39.0, 3.4), (-29.0, 0.6), (-17.0, -0.8), (-5.6, -1.2), (5.6, -1.2), (17.0, -0.8), (29.0, 0.6), (39.0, 3.4), (46.0, 7.0)]
      : const [(-24.0, 6.0), (-17.0, 1.6), (-8.6, -0.6), (0.0, -1.2), (8.6, -0.6), (17.0, 1.6), (24.0, 6.0)];

  static final _runde = [Keller.murat, Keller.leyla, Keller.kaan, Keller.dilara, Keller.johanna, Keller.serkan, Keller.selin, Keller.tim, Keller.aylin, Keller.baran];

  void _maleHalbkreis(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.92), m = b.breit / 2, t = a.zeit, n = a.mal, plaetze = _plaetze(weit), mitte = plaetze.length ~/ 2;
    Keller.raum(c, b, m, t, kette: false);
    Keller.lampe(c, Offset(m, -40), t, weit: 30);
    final reihe = [for (var i = 0; i < plaetze.length; i++) i]..sort((p, q) => plaetze[p].$2.compareTo(plaetze[q].$2));
    for (final i in reihe) {
      final (x, y) = plaetze[i];
      final runde = plaetze.length > 8 ? (i < 2 ? 0 : i < 5 ? 1 : i < 8 ? 2 : 3) : (i < 2 ? 0 : i < 4 ? 1 : i < 6 ? 2 : 3), da = runde < n ? (runde == n - 1 ? a.seit : 9.0) : -1.0;
      if (da < 0) continue;
      final schub = 1 - Curves.easeOut.transform((da / 0.45).clamp(0.0, 1.0)), links = i >= mitte && plaetze.length > 8 || plaetze.length < 8 && i > 3, px = m + x + (links ? 14 : -14) * schub;
      Keller.stuhl(c, px, links: links, y: y + 1.6);
      if (da > 0.5) {
        final setzt = sanft(da, 0.5, 0.75);
        _runde[i].sitze(c, Offset(m + x, y + 1.6 - 1.6 * (1 - setzt)), zeit: t + i, links: links, nickt: 0.05);
      }
    }
    // Pawel rückt zurecht, bis es stimmt. Es stimmt nicht.
    final seite = n.isOdd ? -1.0 : 1.0, px = m + (n == 0 ? 0 : seite * (weit ? 22 : 11));
    Keller.hakan.male(c, Offset(px, 8.4), zeit: t, links: n > 0 && seite < 0, beugt: n > 0 ? 0.12 * stoss(a.seit, 0.6) : 0, hand: n > 0 && a.seit < 0.6 ? const Offset(8.6, -14) : const Offset(3, -12.4), andere: const Offset(2, -12));
    c.restore();
  }

  // ------------------------------------------------------------------ Also steht er

  void _maleMitte(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.24 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_mitte), plaetze = _plaetze(weit);
    Keller.raum(c, b, m, t, kette: false, an: 0.62 - 0.12 * p);
    Keller.lampe(c, Offset(m, -36), t, weit: 24);
    c
      ..drawPath(Path()..moveTo(m - 3, -34)..lineTo(m + 3, -34)..lineTo(m + 17, 6)..lineTo(m - 17, 6)..close(), Paint()..color = const Color(0x1FFFF6DC))
      ..drawOval(Rect.fromCenter(center: Offset(m, 5.4), width: 36, height: 7), Paint()..color = const Color(0x55FFF6DC));
    // Einer nach dem anderen sieht lieber woandershin.
    for (final (i, (x0, y)) in plaetze.indexed) {
      final links = x0 > 0 || (x0 == 0 && i.isEven), x = x0 * (weit ? 0.92 : 1);
      if (x.abs() < 7) continue;
      final weg = sanft(p, 0.08 * i, 0.08 * i + 0.1), dreht = weg > 0.5;
      Keller.stuhl(c, m + x, links: links != dreht, y: y + 1.6);
      _runde[i].sitze(c, Offset(m + x, y + 1.6), zeit: t + i, links: links != dreht, nickt: 0.05 + 0.2 * weg, licht: 0.7);
    }
    final tritt = math.sin(t * 1.3);
    Keller.olli.male(c, Offset(m + 0.5 * tritt, 5.8), zeit: t, nickt: 0.2 + 0.03 * tritt, beugt: 0.05, hand: Offset(3 + 0.4 * math.sin(t * 5), -13), andere: Offset(4 - 0.4 * math.sin(t * 5), -12.6));
    c.restore();
    if (weit) {
      // Du sitzt nicht. Du stehst auch.
      c
        ..save()
        ..translate(b0.breit * 0.13, 6)
        ..scale(1.5);
      _du.male(c, weg: 0, tempo: 0, licht: 0.5, zeit: t, nickt: 0.02, hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
      c.restore();
    }
  }
}
