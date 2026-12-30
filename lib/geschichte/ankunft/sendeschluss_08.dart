import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'stand.dart';
import 'villa.dart';
import 'winter.dart';

/// Sendeschluss, fünf vor halb eins: eine Seilbahn, die nirgendwohin fährt, ein Haus voller Schläfer und ein Blatt, das zu früh
/// aufhört.
class AnkunftZuFrueh extends Ankunftsbild {
  AnkunftZuFrueh(super.look);

  static const _haus = 1, _blatt = 2;

  @override
  List<String> get atmo => const ['atmo_tannenhoehe', 'atmo_sendepause'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, klang: () => Klang.instanz.einmal('szene_gondelschlaeft', laut: 0.9), tat: Tat.tippen((l) => l.ankunft_s8_ruetteln, Icons.cable_rounded, mal: 3, ab: 1, pause: 0.6, klang: (n) => Klang.instanz.spiele(n == 3 ? 'ankunft_stuetze' : 'tuer_quietsch', varianten: n == 3 ? 1 : 2, laut: 0.45))),
    Augenblick(zeile: 1, nach: 1.6, schnitt: true, klang: () => Klang.instanz.einmal('szene_hausschlaeft', laut: 0.9), tat: Tat.halten((l) => l.ankunft_s8_leise, Icons.nightlight_outlined, dauer: 9, ab: 0.8, klang: (n) {
      if (n % 9 == 4) Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.2);
    })),
    Augenblick(zeile: 2, nach: 2.8, schnitt: true, klang: () => Klang.instanz.einmal('szene_nichtsmehr', laut: 0.6), tat: Tat.ziehen((l) => l.ankunft_s8_lesen, Icons.arrow_downward_rounded, richtung: AxisDirection.down, dauer: 2.6, weg: 0.5, ab: 1.4, klang: (n) {
      if (n % 6 == 2 && n < 18) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.35);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _haus:
        _maleHaus(c, b, a);
      case _blatt:
        _maleBlatt(c, b, a);
      default:
        _maleSeilbahn(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Vor sechs kommt hier niemand weg

  void _maleSeilbahn(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.88), m = b.breit / 2 + (weit ? 14 : 9), t = a.zeit, zieht = a.mal > 0 ? stoss(a.seit, 0.5) : 0.0;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 2), const [Color(0xFF0C1428), Color(0xFF1F2C4E), Color(0xFF3A4A74)]);
    for (var i = 0; i < 40; i++) {
      c.drawCircle(Offset(wuerfel(i) * b.breit, -b.hoch + wuerfel(i + 50) * b.hoch * 0.6), 0.25 + 0.25 * wuerfel(i + 9), Paint()..color = Colors.white.withValues(alpha: 0.7));
    }
    // Unten im Tal ein paar Lichter, sehr weit weg.
    c.drawPath(Path()..moveTo(-2, -14)..lineTo(b.breit * 0.2, -30)..lineTo(b.breit * 0.42, -15)..lineTo(b.breit * 0.62, -24)..lineTo(b.breit * 0.8, -12)..lineTo(b.breit + 2, -26)..lineTo(b.breit + 2, 2)..lineTo(-2, 2)..close(), Paint()..color = const Color(0xFF2A3860));
    for (var i = 0; i < 9; i++) {
      final o = Offset(b.breit * (0.06 + 0.3 * wuerfel(i + 3)), -3 - 6 * wuerfel(i + 8));
      schein(c, o, 1.8, Sender.warm, 0.6);
      c.drawCircle(o, 0.3, Paint()..color = Sender.warm);
    }
    for (var i = 0; i < 7; i++) {
      Winter.tanne(c, Offset(b.breit * wuerfel(i * 5 + 2), 0.6), 10 + 8 * wuerfel(i + 4));
    }
    Winter.boden(c, b, 0);
    // Die Straße ist zu, sagt ein Schild. Der Schnee sagt es auch.
    final sx = m - (weit ? 62 : 33);
    c
      ..drawLine(Offset(sx - 6, 3), Offset(sx - 6, -12), strich(const Color(0xFF14181D), 1))
      ..drawLine(Offset(sx + 9, 3), Offset(sx + 9, -12), strich(const Color(0xFF14181D), 1));
    for (var i = 0; i < 6; i++) {
      c.drawPath(Path()..moveTo(sx - 9 + 3.6 * i, -13)..lineTo(sx - 5.4 + 3.6 * i, -13)..lineTo(sx - 6.6 + 3.6 * i, -9)..lineTo(sx - 10.2 + 3.6 * i, -9)..close(), Paint()..color = i.isEven ? Sender.rot : Sender.creme);
    }
    c
      ..drawOval(Rect.fromLTRB(sx - 11, -14.6, sx + 13, -12.2), Paint()..color = Winter.weiss)
      ..drawOval(Rect.fromLTRB(sx - 16, 0, sx + 18, 7), Paint()..color = Winter.weiss);
    // Die Gondel hängt am Seil und schläft.
    const oben = -46.0;
    final w = 0.012 * math.sin(t * 1.1) + 0.05 * zieht * math.sin(a.seit * 11), sg = Paint()..color = const Color(0xFF14181D);
    c
      ..drawLine(Offset(-2, oben + (m + 2) * 0.1), Offset(b.breit + 2, oben - (b.breit + 2 - m) * 0.1), strich(const Color(0xFF14181D), 0.8))
      ..drawPath(Path()..moveTo(m + 25, 2)..lineTo(m + 29, -58)..lineTo(m + 33, -58)..lineTo(m + 37, 2)..close(), Paint()..color = const Color(0xFF1D2740))
      ..save()
      ..translate(m, oben)
      ..rotate(w)
      ..drawCircle(const Offset(-2, 0.6), 1.3, sg)
      ..drawCircle(const Offset(2, 0.6), 1.3, sg)
      ..drawLine(const Offset(0, 0.6), const Offset(0, 14), strich(const Color(0xFF14181D), 1.4))
      ..drawRRect(RRect.fromLTRBR(-15, 14, 15, 45, const Radius.circular(4)), Paint()..color = const Color(0xFFC8323A))
      ..drawRect(const Rect.fromLTRB(-15, 33, 15, 35), Paint()..color = Sender.creme)
      ..drawRRect(RRect.fromLTRBR(-12, 18, -1.4, 31, const Radius.circular(1.4)), Paint()..color = const Color(0xFF26324E))
      ..drawRRect(RRect.fromLTRBR(1.4, 18, 12, 31, const Radius.circular(1.4)), Paint()..color = const Color(0xFF26324E))
      ..drawPath(Path()..moveTo(-15.6, 16)..quadraticBezierTo(-14, 10.6, -6, 11.6)..quadraticBezierTo(0, 9.6, 7, 11.4)..quadraticBezierTo(14, 10.8, 15.6, 16)..close(), Paint()..color = Winter.weiss);
    for (var i = 0; i < 8; i++) {
      final x = -13 + 3.7 * i, q = 1.6 + 3 * wuerfel(i + 2);
      c.drawPath(Path()..moveTo(x - 0.6, 45)..lineTo(x + 0.6, 45)..lineTo(x, 45 + q)..close(), Paint()..color = const Color(0xFFDDEFF6));
    }
    c.restore();
    // Du ziehst am Griff. Sie schaukelt. Mehr ist es nicht.
    if (zieht > 0.05) {
      for (var i = 0; i < 9; i++) {
        final f = a.seit;
        c.drawCircle(Offset(m - 13 + 3.3 * i, -33 + 34 * f * (0.7 + 0.5 * wuerfel(i))), 0.7 * (1 - 0.5 * f), Paint()..color = Colors.white.withValues(alpha: 0.9));
      }
    }
    c
      ..save()
      ..translate(m - 24, 3);
    _du.male(c, weg: 0, tempo: 0, licht: 0.7, zeit: t, beugt: 0.04 - 0.12 * zieht, nickt: -0.06, hand: Offset(8.6 + 0.6 * zieht, -15), andere: Offset(7 + 0.6 * zieht, -13));
    c.restore();
    schnee(c, b, t, flocken: 70);
    c.restore();
  }

  // ------------------------------------------------------------------ Wie Gäste nach einem zu langen Fest

  /// Vier Räume nebeneinander: der Flur, der Salon von Schloss Dover, die Maske und der Stuhl davor.
  void _maleHaus(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_haus), t = a.zeit, b = Villa.naeher(c, b0, weit ? 1.15 : 0.92), x = 12 + 172 * p, k = x - b.breit * (weit ? 0.42 : 0.4);
    c.translate(-k, 0);
    final l0 = k - 4, r0 = k + b.breit + 4;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(l0, -b.hoch - 2, r0, b.tief + 2));
    // Der Flur mit den Brüdern, Rücken an Rücken, unter einer Postjacke.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(l0, -b.hoch - 2, 70, b.tief + 2))
      ..translate(l0, 0);
    Sender.flur(c, b, 30 - l0, an: 0.35);
    Sender.tuer(c, 6 - l0, an: 0.35, schild: 'FUNDUS');
    c.restore();
    _atem(c, const Offset(38, -21), t, 0);
    _atem(c, const Offset(52, -20), t, 1.7);
    final hebt = 0.3 * math.sin(t * 1.5);
    Sender.karl.sitze(c, Offset(49, 1.8 + 0.2 * hebt), zeit: t, sitz: 2.6, licht: 0.7, augenZu: true, nickt: 0.24 + 0.03 * math.sin(t * 1.5), beugt: 0.06, hand: const Offset(6, -6), andere: const Offset(5, -5.6));
    Sender.bruno.sitze(c, Offset(41, 1.8 - 0.2 * hebt), zeit: t, links: true, sitz: 2.6, licht: 0.7, augenZu: true, nickt: 0.2 + 0.03 * math.sin(t * 1.5 + 2), beugt: 0.04, hand: const Offset(6, -6), andere: const Offset(5, -5.6));
    // Der Salon ist aus Pappe, aber der Sessel ist echt.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(70, -b.hoch - 2, 136, b.tief + 2))
      ..drawRect(Rect.fromLTRB(70, -b.hoch - 2, 136, 2), Paint()..color = const Color(0xFF1B232C));
    Sender.boden(c, (e: b.e, y0: b.y0, breit: 140, hoch: b.hoch, tief: b.tief), oben: const Color(0xFF2A3640));
    Sender.salon(c, 103, t, an: 0.45);
    Sender.ohrensessel(c, 101, licht: 0.7, darin: (c) => Sender.enzo.sitze(c, const Offset(0, 0), zeit: t, sitz: 7.4, licht: 0.8, augenZu: true, nickt: -0.3 + 0.02 * math.sin(t * 1.4), beugt: -0.1, hand: const Offset(2, -9), andere: const Offset(1, -8.6)));
    c.restore();
    _atem(c, const Offset(108, -27), t, 0.9);
    // Vera in der Maske, die Birnen glimmen nur noch.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(136, -b.hoch - 2, 182, b.tief + 2))
      ..drawRect(Rect.fromLTRB(136, -b.hoch - 2, 182, 1), Paint()..color = const Color(0xFF34484C))
      ..drawRect(const Rect.fromLTRB(136, -15, 182, 1), Paint()..color = const Color(0xFF2A3B40))
      ..drawRect(const Rect.fromLTRB(142, -44, 158, -14), Paint()..color = const Color(0xFF6E442A))
      ..drawRect(const Rect.fromLTRB(144, -42, 156, -16), Paint()..color = const Color(0xFF7C99A0));
    Sender.boden(c, (e: b.e, y0: b.y0, breit: 190, hoch: b.hoch, tief: b.tief), oben: const Color(0xFF4A443E));
    for (var i = 0; i < 6; i++) {
      final o = Offset(i.isEven ? 143 : 157, -40 + 11.0 * (i ~/ 2));
      schein(c, o, 4, Sender.warm, 0.4);
      c.drawCircle(o, 1, Paint()..color = const Color(0xFFE0B878));
    }
    // Das Sofa der Maske: Sie liegt gerade, wie sie sitzt.
    c
      ..drawRRect(RRect.fromLTRBR(140, -7, 180, 0, const Radius.circular(2)), Paint()..color = const Color(0xFF5E3A48))
      ..drawRRect(RRect.fromLTRBR(172, -14, 180, 0, const Radius.circular(2.4)), Paint()..color = const Color(0xFF6E4656))
      ..drawOval(const Rect.fromLTRB(165, -12.4, 173, -7), Paint()..color = const Color(0xFFD8D2C6))
      ..drawOval(const Rect.fromLTRB(163.6, -14.4, 170, -8), Paint()..color = const Color(0xFFD9B46A))
      ..drawOval(const Rect.fromLTRB(163.4, -13.4, 168.4, -8), Paint()..color = const Color(0xFFE6CBBB))
      ..drawLine(const Offset(164.6, -11), const Offset(165.8, -10.8), strich(const Color(0xFF5A3A30), 0.3))
      ..drawPath(glatt([const Offset(142, -7), Offset(146, -10 - 0.2 * hebt), Offset(154, -11.6 - 0.5 * hebt), Offset(161, -11 - 0.5 * hebt), const Offset(164, -7)]), Paint()..color = const Color(0xFF7A3A4A));
    _atem(c, const Offset(164, -18), t, 2.4);
    c.restore();
    // Und vor der Tür: Thea. Sie sitzt da und schläft nicht.
    c
      ..save()
      ..clipRect(Rect.fromLTRB(182, -b.hoch - 2, math.max(183, r0), b.tief + 2))
      ..translate(l0, 0);
    Sender.flur(c, b, 214 - l0, an: 0.45);
    Sender.tuer(c, 196 - l0, an: 0.45, schild: 'MASKE');
    c.restore();
    c
      ..drawRect(const Rect.fromLTRB(208, -8.6, 216, -7.4), Paint()..color = const Color(0xFF6E442A))
      ..drawLine(const Offset(209, -7.6), const Offset(208.4, 1.6), strich(const Color(0xFF6E442A), 0.9))
      ..drawLine(const Offset(215, -7.6), const Offset(215.6, 1.6), strich(const Color(0xFF6E442A), 0.9))
      ..drawLine(const Offset(215.4, -8), const Offset(216.6, -21), strich(const Color(0xFF6E442A), 0.9));
    Sender.thea.sitze(c, const Offset(212, 1.8), zeit: t, links: true, sitz: 8.6, licht: 0.75, nickt: 0.04, hand: const Offset(5, -13), andere: const Offset(4.4, -12.8));
    // Zwischen den Räumen stehen die Wände im Schnitt.
    for (final x in const [70.0, 136.0, 182.0]) {
      c
        ..drawRect(Rect.fromLTRB(x - 1.2, -b.hoch - 2, x + 1.2, b.tief + 2), Paint()..color = const Color(0xFF0E1319))
        ..drawRect(Rect.fromLTRB(x + 1.2, -b.hoch - 2, x + 1.6, 2), Paint()..color = const Color(0x44FFFFFF));
    }
    c
      ..save()
      ..translate(x, 6);
    _du.male(c, weg: 172 * p, tempo: 0.4 * a.tempo, licht: 0.8, zeit: t, beugt: 0.1, nickt: 0.04 + (p > 0.2 && p < 0.3 ? 0.1 : 0), hand: const Offset(4, -14), andere: const Offset(3, -13.4), inDerHand: (c) => _zettel(c, const Offset(1.8, -2), 0.12, 1));
    c
      ..restore()
      ..restore()
      ..restore();
  }

  static void _zettel(Canvas c, Offset o, double rot, double g) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(rot)
      ..scale(g)
      ..drawRect(const Rect.fromLTRB(-2.4, -3.2, 2.4, 3.2), Paint()..color = Sender.creme);
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(-1.7, -2.3 + 0.9 * i), Offset(1.7 - (i == 3 ? 1.6 : 0), -2.3 + 0.9 * i), strich(const Color(0xFF7A7484), 0.25));
    }
    c.restore();
  }

  /// Wer schläft, atmet. Ein kleines z steigt auf.
  static void _atem(Canvas c, Offset o, double t, double versatz) {
    for (var i = 0; i < 2; i++) {
      final h = ((t + versatz) * 0.35 + i / 2) % 1;
      schreibe(c, 'z', o + Offset(2.4 * math.sin(h * 5), -9 * h), gross: 2.4 + 1.6 * h, farbe: Sender.creme, alpha: 0.8 * math.sin(h * math.pi));
    }
  }

  // ------------------------------------------------------------------ Ein Blatt, das zu früh aufhört

  void _maleBlatt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.9), m = b.breit / 2, t = a.zeit, p = a.anteil(_blatt), f = a.fertigHer(_blatt);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF0F151C));
    // Ein Fernseher läuft noch. Es kommt nichts mehr, aber das kommt sehr zuverlässig.
    final tv = weit ? Rect.fromLTRB(m - 70, -41, m - 34, -12) : Rect.fromLTRB(m - 17, -b.hoch + 13, m + 17, -b.hoch + 40);
    schein(c, tv.center, 50 + 1.5 * math.sin(t * 9), Sender.glas, 0.4);
    Sender.fernseher(c, tv, (c) => Sender.testbild(c, tv), t: t);
    if (weit) c.drawRect(Rect.fromLTRB(m - 76, -10, m - 28, -8), Paint()..color = const Color(0xFF2B1F1A));
    // Vier Zeilen, und dann ist das Papier zu Ende. Der Finger liest trotzdem weiter.
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), hell = mische(haut, Colors.white, 0.45);
    c
      ..save()
      ..translate(m + (weit ? 14 : 0), weit ? -20 : -9)
      ..rotate(-0.04 + 0.012 * math.sin(t * 1.1))
      ..drawLine(const Offset(-32, 36), const Offset(-22, 8), strich(mantel, 11))
      ..drawOval(const Rect.fromLTRB(-26, -6, -15, 9), Paint()..color = mische(haut, Colors.black, 0.12))
      ..drawRect(const Rect.fromLTRB(-18, -17, 22, 5), Paint()..color = const Color(0x66000000))
      ..drawRect(const Rect.fromLTRB(-19, -18, 21, 4), Paint()..color = Sender.creme);
    for (var i = 0; i < 4; i++) {
      final gelesen = p * 5.4 > i + 0.6, w = 30 + 4 * wuerfel(i + 20);
      var x = -15.6;
      for (var k = 0; x < -15.6 + w; k++) {
        final q = 1.6 + 3.4 * wuerfel(i * 11 + k);
        c.drawRect(Rect.fromLTWH(x, -14.4 + 4.6 * i, math.min(q, 18 - x), 1.5), Paint()..color = const Color(0xFF3A3F52).withValues(alpha: gelesen ? 0.95 : 0.6));
        x += q + 1;
      }
    }
    c.drawLine(const Offset(-19.6, 1), const Offset(-13.6, -1.6), strich(haut, 4.4));
    final y = -13.4 + 23 * p, tippt = f > 0.3 ? 1.1 * math.sin(t * 5).abs() * math.exp(-math.max(0, f - 2)) : 0.0, x = 9 + 1.4 * math.sin(p * 26) * (1 - p);
    if (f > 0) schreibe(c, '?', Offset(-3, 13.6 - 0.5 * math.sin(t * 2)), gross: 8, farbe: Sender.gelb, alpha: sanft(f, 0.5, 1));
    c
      ..drawLine(Offset(x + 27, y + 32), Offset(x + 12, y + 12.6), strich(mische(mantel, Colors.black, 0.08), 11))
      ..drawOval(Rect.fromLTRB(x + 3.6, y + 3.4, x + 15, y + 14.4), Paint()..color = haut)
      ..drawLine(Offset(x + 1, y + 1.4 - tippt), Offset(x + 7.4, y + 7.4), strich(haut, 3.4))
      ..drawOval(Rect.fromLTRB(x - 0.6, y - 0.4 - tippt, x + 1.6, y + 1.8 - tippt), Paint()..color = hell)
      ..restore()
      ..restore();
  }
}
