import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, halb elf: eine Armlänge hinter Voss, fünfhundert Mark, ein Puzzleteil, das man drücken muss, und ein Bügel,
/// der nicht mehr da ist.
class AnkunftSiebenBuegel extends Ankunftsbild {
  AnkunftSiebenBuegel(super.look);

  static const _geld = 1, _teil = 2, _buegel = 3;

  @override
  List<String> get atmo => const ['atmo_regie', 'atmo_regie', 'atmo_regie', 'atmo_sendepause'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, klang: () => Klang.instanz.einmal('szene_bildwand', laut: 0.8), tat: Tat.halten((l) => l.ankunft_s4_naeher, Icons.directions_walk_rounded, dauer: 3.6, ab: 0.8, klang: (n) {
      if (n % 8 == 3) Klang.instanz.spiele('gang_gummi', varianten: 4, laut: 0.35);
    })),
    Augenblick(zeile: 1, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s4_hundert, Icons.payments_outlined, mal: 5, ab: 1, pause: 0.35, klang: (n) {
      Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.6);
      if (n == 5) Klang.instanz.einmal('szene_legtauf', laut: 0.8, nach: const Duration(milliseconds: 500));
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_s4_druecken, Icons.extension_outlined, dauer: 3, ab: 2, klang: (n) {
      if (n == 1 || n == 8 || n == 14) Klang.instanz.spiele('hand_spaene', varianten: 2, laut: 0.4);
      if (n == 19) Klang.instanz.einmal('szene_passtnicht', laut: 0.8);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s4_blinzeln, Icons.visibility_outlined, mal: 1, ab: 2.8, klang: (_) => Klang.instanz.einmal('szene_buegelweg', laut: 0.8))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _geld:
        _maleGeld(c, b, a);
      case _teil:
        _maleTeil(c, b, a);
      case _buegel:
        _maleBuegel(c, b, a);
      default:
        _maleRegie(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Eine Armlänge

  void _maleRegie(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.92), m = b.breit / 2 + (weit ? 12 : 8), t = a.zeit, p = a.anteil(0), f = a.fertigHer(0);
    Sender.regie(c, b, m, t, (c, i, r) {
      switch (i) {
        case 0 || 4:
          Sender.testbild(c, r);
        case 1:
          verlauf(c, r, const [Color(0xFF445566), Color(0xFF99AABB)]);
          c
            ..drawCircle(r.center + const Offset(0, -1), 2.4, Paint()..color = Sender.creme)
            ..drawPath(Path()..moveTo(r.center.dx - 5, r.bottom)..quadraticBezierTo(r.center.dx, r.center.dy - 1, r.center.dx + 5, r.bottom)..close(), Paint()..color = const Color(0xFF223344));
        default:
          c.drawRect(r, Paint()..color = const Color(0xFF445058));
          for (var k = 0; k < 60; k++) {
            c.drawRect(Rect.fromLTWH(r.left + r.width * wuerfel(k + (t * 12).floor() + i), r.top + r.height * wuerfel(k * 3 + (t * 12).floor()), 1, 0.5), Paint()..color = Colors.white.withValues(alpha: 0.5));
          }
      }
    });
    // Voss steht am Pult und merkt nichts. Fast nichts.
    final kratzt = f > 0 ? sanft(f, 0.3, 0.8) : 0.0, vx = m + 6;
    Sender.voss.male(c, Offset(vx, 1.4), zeit: t, licht: 0.95, nickt: 0.12 - 0.1 * kratzt, hand: Offset.lerp(const Offset(6, -14.4), Offset(-1.4 + 0.5 * math.sin(t * 14) * kratzt, -23.4), kratzt), andere: const Offset(6.6, -13.4));
    final dx = m - 26 + 19.4 * p;
    c
      ..save()
      ..translate(dx, 2);
    _du.male(c, weg: 19.4 * p, tempo: 0.45 * a.tempo, licht: 0.8, zeit: t, beugt: 0.05 + 0.1 * p, nickt: 0.05, hand: Offset(3 + 1.4 * p, -13 - 2 * p), andere: Offset(2 + p, -12.4 - 2 * p));
    c.restore();
    Sender.pult(c, m + 44, t);
    c.restore();
  }

  // ------------------------------------------------------------------ Fünfhundert Mark

  void _maleGeld(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.95), m = b.breit / 2, t = a.zeit, n = a.mal, f = a.fertigHer(_geld);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF3A2A22));
    schein(c, Offset(m, -24), 62, Sender.warm, 0.35);
    // Das Telefon: Die Schnur führt irgendwohin, wo jemand sehr gut bezahlt.
    c
      ..save()
      ..translate(m, -35 + 0.25 * math.sin(t * 40) * (f > 0 && f < 0.5 ? 1 : 0))
      ..drawPath(glatt([for (var i = 0; i <= 22; i++) Offset(15 + 2.4 * i, 6 + 5 * math.sin(i * 0.35) + (i.isEven ? 1.4 : -1.4))]), strich(const Color(0xFF14181D), 0.9))
      ..drawPath(Path()..moveTo(-13, 9)..lineTo(-9, -5)..lineTo(9, -5)..lineTo(13, 9)..close(), Paint()..color = const Color(0xFF1B2126))
      ..drawRRect(RRect.fromLTRBR(-17, -12.4, 17, -7, const Radius.circular(2.7)), Paint()..color = const Color(0xFF2B343C))
      ..drawRRect(RRect.fromLTRBR(-18, -12.6, -9.4, -4, const Radius.circular(2.4)), Paint()..color = const Color(0xFF2B343C))
      ..drawRRect(RRect.fromLTRBR(9.4, -12.6, 18, -4, const Radius.circular(2.4)), Paint()..color = const Color(0xFF2B343C))
      ..drawCircle(const Offset(0, 1.6), 6, Paint()..color = const Color(0xFFC9CED6));
    for (var i = 0; i < 10; i++) {
      final w = 0.5 + i * 0.52;
      c.drawCircle(Offset(4 * math.cos(w), 1.6 + 4 * math.sin(w)), 0.85, Paint()..color = const Color(0xFF1B2126));
    }
    c.restore();
    // Fünf Scheine, jeder mit einer großen Zahl.
    for (var i = 0; i < n && i < 5; i++) {
      final an = i == n - 1 ? sanft(a.seit, 0, 0.3) : 1.0, ziel = Offset(m + (i - 2) * (weit ? 13 : 9.6), -10 + 1.6 * (i - 2).abs());
      c
        ..save()
        ..translate(ziel.dx, ziel.dy + 30 * (1 - an))
        ..rotate((i - 2) * 0.13 + 0.5 * (1 - an))
        ..drawRect(const Rect.fromLTRB(-8.4, -4.4, 9.2, 5.2), Paint()..color = const Color(0x55000000))
        ..drawRect(const Rect.fromLTRB(-8.8, -5, 8.8, 5), Paint()..color = const Color(0xFFBBD0E2))
        ..drawRect(const Rect.fromLTRB(-7.8, -4, 7.8, 4), strich(const Color(0xFF4A6C94), 0.4))
        ..drawOval(const Rect.fromLTRB(1, -3, 6.4, 3), Paint()..color = const Color(0xFF8FAECB))
        ..drawCircle(const Offset(3.7, -0.8), 1.1, Paint()..color = const Color(0xFF4A6C94));
      schreibe(c, '100', const Offset(-3.6, 0), gross: 4.2, farbe: const Color(0xFF2F4F7A));
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Meistens drückt man

  void _maleTeil(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 1), m = b.breit / 2, p = a.anteil(_teil), f = a.fertigHer(_teil), drin = sanft(f, 0, 0.12), bebt = p > 0.05 && f < 0 ? 0.25 * math.sin(a.zeit * 44) * p : 0.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF26343A));
    schein(c, Offset(m, -24), 60, Sender.glas, 0.25);
    const g = 13.0;
    // Drei mal drei Teile, in der Mitte fehlt eines. Das Bild ist ein Fragezeichen, das schon fast stimmt.
    Path teil(int seed, {double loch = 0}) {
      final q = Path()..moveTo(-g / 2, -g / 2);
      for (var s = 0; s < 4; s++) {
        final w = s * math.pi / 2, d = (seed >> s) % 2 == 0 ? 1.0 : -1.0;
        Offset o(double x, double y) => Offset(x * math.cos(w) - y * math.sin(w), x * math.sin(w) + y * math.cos(w));
        final p1 = o(-1.8, -g / 2), k1 = o(-2.8, -g / 2 - 3.4 * d), k2 = o(2.8, -g / 2 - 3.4 * d), p2 = o(1.8, -g / 2), e = o(g / 2, -g / 2);
        q
          ..lineTo(p1.dx, p1.dy)
          ..cubicTo(k1.dx, k1.dy, k2.dx, k2.dy, p2.dx, p2.dy)
          ..lineTo(e.dx, e.dy);
      }
      return q..close();
    }

    c
      ..save()
      ..translate(m - (weit ? 8 : 0), -23);
    for (var i = 0; i < 9; i++) {
      final o = Offset((i % 3 - 1) * g, (i ~/ 3 - 1) * g);
      if (i == 4) continue;
      final weg = i % 3 == 2 && f > 0 ? 0.9 * drin : 0.0;
      c
        ..save()
        ..translate(o.dx + weg, o.dy)
        ..drawRect(const Rect.fromLTRB(-g / 2, -g / 2, g / 2, g / 2), Paint()..color = [const Color(0xFF7FA9B8), const Color(0xFF6F97A8)][i % 2])
        ..drawRect(const Rect.fromLTRB(-g / 2, -g / 2, g / 2, g / 2), strich(const Color(0xFF3F5F6C), 0.4))
        ..restore();
    }
    c.drawRect(const Rect.fromLTRB(-g / 2, -g / 2, g / 2, g / 2), Paint()..color = const Color(0xFF18242A));
    // Das Teil gehört nicht hierher. Aber es ist fast richtig.
    final weit2 = (1 - p) * 15 * (1 - drin);
    c
      ..save()
      ..translate(weit2 + 1.4 * (1 - drin) + bebt, -weit2 * 0.7 - 1.6 * (1 - drin))
      ..rotate(0.32 * (1 - 0.35 * p) * (1 - 0.6 * drin))
      ..scale(1.05 - 0.06 * p)
      ..drawPath(teil(5).shift(const Offset(0.8, 1.2)), Paint()..color = const Color(0x55000000))
      ..drawPath(teil(5), Paint()..color = const Color(0xFFE0904A))
      ..drawPath(teil(5), strich(const Color(0xFF8E4C22), 0.5));
    if (f > 0) {
      c
        ..drawPath(Path()..moveTo(-7, -3)..lineTo(-2.4, -1)..lineTo(-0.6, 2)..lineTo(4, 3), strich(const Color(0xFF6A3416), 0.5))
        ..drawLine(const Offset(-0.6, 2), const Offset(-2, 6), strich(const Color(0xFF6A3416), 0.4));
    }
    c.restore();
    // Dein Daumen.
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), weg = 26 * sanft(f, 0.4, 1.1);
    c
      ..translate(weit2 + bebt + weg, -weit2 * 0.7 + weg)
      ..drawLine(const Offset(18, 19), const Offset(50, 56), strich(mische(mantel, Colors.black, 0.1), 14))
      ..drawLine(const Offset(16.6, 17.4), const Offset(19, 20), strich(Sender.creme, 11))
      ..drawOval(const Rect.fromLTRB(7, 7, 20, 20), Paint()..color = haut)
      ..drawLine(const Offset(3, 2), const Offset(11, 11), strich(haut, 5.4))
      ..drawOval(const Rect.fromLTRB(1, 0, 4.4, 3.4), Paint()..color = mische(haut, Colors.white, 0.45));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Acht, sieben

  void _maleBuegel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1), m = b.breit / 2 + (weit ? 6 : 3), t = a.zeit, f = a.fertigHer(_buegel), zu = f < 0 ? 0.0 : stoss(f, 0.5), weg = f > 0.25;
    // Der Fundus: Backstein, eine Stange, links Kostüme aus sechs Jahrhunderten.
    c.drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, 1), Paint()..color = const Color(0xFF4A3A38));
    for (var y = 0; y < 18; y++) {
      for (var x = m % 9 - 80 + (y.isEven ? 0 : 4.5); x < b.breit + 70; x += 9) {
        c.drawRect(Rect.fromLTWH(x, -4.0 * y - 3.6, 8.4, 3.4), Paint()..color = mische(const Color(0xFF5E4844), const Color(0xFF543F3C), wuerfel(x.round() + y * 31)));
      }
    }
    Sender.boden(c, b, oben: const Color(0xFF5A4A44));
    schein(c, Offset(m + 4, -42), 44, Sender.warm, 0.7);
    c
      ..drawLine(Offset(m + 4, -b.hoch - 1), Offset(m + 4, -49), strich(const Color(0xFF14181D), 0.4))
      ..drawCircle(Offset(m + 4, -47.4), 1.7, Paint()..color = const Color(0xFFFFF6DC))
      ..drawLine(Offset(m - 60, -36), Offset(m + 34, -36), strich(const Color(0xFF93A5B0), 1.2))
      ..drawLine(Offset(m + 32, -36), Offset(m + 32, 1), strich(const Color(0xFF93A5B0), 1.2));
    const farben = [Color(0xFF9B1C3C), Color(0xFF3E7352), Color(0xFFD09A2C), Color(0xFF4A5E8A), Color(0xFF7A4A8A), Color(0xFFB9C7D0)];
    for (var i = 0; i < 7; i++) {
      final x = m - 14 - 6.4 * i, f = farben[i % 6];
      c
        ..drawPath(Path()..moveTo(x - 4.4, -31)..lineTo(x, -34)..lineTo(x + 4.4, -31)..lineTo(x + 5 + 0.6 * wuerfel(i), -9 - 5 * wuerfel(i + 4))..lineTo(x - 5, -9 - 5 * wuerfel(i + 4))..close(), Paint()..color = f)
        ..drawLine(Offset(x, -33), Offset(x, -12), strich(mische(f, Colors.black, 0.25), 0.5))
        ..drawPath(Path()..moveTo(x, -34)..lineTo(x, -35)..quadraticBezierTo(x + 1.6, -36.8, x, -37.2), strich(const Color(0xFF93A5B0), 0.5));
    }
    // Acht leere Bügel. Einmal blinzeln.
    for (var i = 0; i < 8; i++) {
      if (i == 5 && weg) continue;
      final x = m - 6 + 5.0 * i, w = 0.07 * math.sin(t * 1.6 + i) + (weg && (i == 4 || i == 6) ? 0.3 * math.sin(f * 7) * math.exp(-f * 0.9) * (i == 4 ? 1 : -1) : 0);
      c
        ..save()
        ..translate(x, -36)
        ..rotate(w)
        ..drawPath(Path()..moveTo(-0.6, 0.6)..quadraticBezierTo(-0.9, -1.4, 0.6, -1)..quadraticBezierTo(1.8, -0.2, 0, 1.4)..lineTo(0, 2.4), strich(const Color(0xFFC9CED6), 0.5))
        ..drawPath(Path()..moveTo(0, 2.4)..lineTo(-4.4, 5.8)..lineTo(4.4, 5.8)..close(), strich(const Color(0xFFC08A54), 0.9))
        ..restore();
    }
    if (weg) schreibe(c, '?', Offset(m + 19, -29 - 1.2 * math.sin(t * 2)), gross: 7, farbe: Sender.gelb, alpha: sanft(f, 0.9, 1.3));
    c
      ..save()
      ..translate(m - (weit ? 12 : 9), 2.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: -0.2, hand: Offset.lerp(const Offset(4, -14), const Offset(6, -25), 1 - sanft(f, 0.6, 1)), andere: const Offset(2, -12));
    c.restore();
    c.restore();
    // Blinzeln: Zwei Lider gehen einmal zu und wieder auf.
    if (zu > 0.02) {
      final h = (b0.hoch + b0.tief) / 2 * math.min(1, zu * 1.3), p = Paint()..color = const Color(0xFF0A0E13);
      c
        ..drawRect(Rect.fromLTRB(-2, -b0.hoch - 2, b0.breit + 2, -b0.hoch + h), p)
        ..drawRect(Rect.fromLTRB(-2, b0.tief - h, b0.breit + 2, b0.tief + 2), p);
    }
  }
}
