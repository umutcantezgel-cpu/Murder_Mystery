import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, ein Uhr: Tee gegen ausgestreckte Finger, eine Torhüterin auf der Bank und das schlechteste Lächeln der Welt.
class AnkunftSchlechtesLaecheln extends Ankunftsbild {
  AnkunftSchlechtesLaecheln(super.look);

  static const _bank = 1, _laecheln = 2;

  @override
  List<String> get atmo => const ['atmo_saalstill'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, klang: () => Klang.instanz.einmal('szene_einschenken', laut: 0.7), tat: Tat.tippen((l) => l.ankunft_sk3_tee, Icons.emoji_food_beverage_outlined, mal: 4, ab: 1, pause: 0.6, klang: (_) => Klang.instanz.spiele('hand_porzellan', varianten: 3, laut: 0.45))),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sk3_vorbei, Icons.swap_horiz_rounded, mal: 3, ab: 1, pause: 0.7, klang: (_) => Klang.instanz.spiele('schritt_holz', varianten: 3, laut: 0.5))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sk3_hinsehen, Icons.visibility_outlined, dauer: 4.4, ab: 0.8, klang: (n) {
      if (n % 6 == 3) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.3);
      if (n == 20) Klang.instanz.einmal('szene_bauchtasche', laut: 0.8);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static const _can = LookDef(coat: '#F5C400', hair: '#191412', skin: '#d9a983', hat: 'none', outfit: 'suit');

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _bank:
        _maleBank(c, b, a);
      case _laecheln:
        _maleLaecheln(c, b, a);
      default:
        _maleTee(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Jeder zeigt auf jeden

  void _maleTee(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.84), m = b.breit / 2, t = a.zeit, n = a.mal;
    Keller.raum(c, b, m, t);
    final d = weit ? 15.0 : 8.6;
    final leute = [(Keller.murat, -2.0, false), (Keller.johanna, -1.0, false), (Keller.kaan, 1.0, true), (Keller.selin, 2.0, true)];
    for (final (i, (wer, wo, links)) in leute.indexed) {
      final da = i < n ? (i == n - 1 ? a.seit : 9.0) : -1.0, hat = sanft(da, 0.25, 0.5), zeigt = 1 - sanft(da, 0, 0.35), schluck = da > 1 ? stoss((da - 1 + i * 0.7) % 4.4, 0.9) : 0.0;
      wer.male(
        c,
        Offset(m + wo * d * 1.35, 1.8),
        zeit: t + i,
        links: links,
        nickt: -0.05 * zeigt - 0.06 * schluck,
        beugt: 0.05 * zeigt,
        hand: Offset.lerp(Offset(5, -16.4 - 6 * schluck), Offset(9.6, -20.4 + 0.6 * math.sin(t * 7 + i)), zeigt),
        andere: Offset.lerp(const Offset(4, -14.6), const Offset(-1.4, -13), zeigt),
        inDerHand: hat > 0 ? (c) => Keller.tee(c, const Offset(0.8, 1.6), t + i, g: 0.95 * hat) : null,
      );
    }
    // Damir geht mit dem Tablett herum, eigentlich ohne sich zu bewegen.
    final ziel = m + (n >= 4 ? 0 : const [-2.0, -1.0, 1.0, 2.0][n]) * d * 0.55, vorher = n == 0 ? m : m + const [-2.0, -1.0, 1.0, 2.0][n - 1] * d * 0.55, x = n == 0 ? m : vorher + (ziel - vorher) * sanft(a.seit, 0.4, 0.9);
    Keller.enes.male(c, Offset(x, 6), zeit: t, links: n > 1, hand: const Offset(6.4, -17), andere: const Offset(5, -16.6), inDerHand: (c) {
      c.drawOval(const Rect.fromLTRB(-5, -0.4, 6, 1), Paint()..color = const Color(0xFFC9A24A));
      for (var k = 0; k < 4 - n; k++) {
        Keller.tee(c, Offset(-3 + 2.5 * k, 0.1), t + k, g: 0.75, dampf: k == 0);
      }
    });
    c.restore();
  }

  // ------------------------------------------------------------------ Wie vor einem Elfmeter

  void _maleBank(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, h = n > 0 ? sanft(a.seit, 0, 0.35) : 0.0;
    Keller.raum(c, b, m + 10, t);
    final cx = m + (weit ? 17 : 13);
    Keller.bank(c, cx - 16, cx + 12);
    Keller.can.sitze(c, Offset(cx + 4, 1.8), zeit: t, links: true, nickt: 0.05, hand: const Offset(4, -13.4), andere: const Offset(4.6, -12.6), wippt: 0.5 + 0.5 * math.sin(t * 8));
    // Du willst an ihr vorbeischauen. Sie ist immer schon da.
    double seite(int k) => k == 0 ? 0 : (k.isOdd ? 1 : -1);
    final von = seite(math.max(0, n - 1)), nach = seite(n), du = von + (nach - von) * h, sie = von + (nach - von) * sanft(a.seit, 0.12, 0.42);
    c.save();
    final zx = cx - 8.6, steht = n > 0;
    if (steht) {
      Keller.zeynep.male(c, Offset(zx + 1.5 * sie, 2.6), zeit: t, links: true, beugt: 0.05 + 0.13 * sie, nickt: 0.04, hand: const Offset(4.2, -15.6), andere: const Offset(3.4, -17));
    } else {
      Keller.zeynep.sitze(c, Offset(zx, 1.8), zeit: t, links: true, hand: const Offset(4.2, -15.6), andere: const Offset(3.4, -17));
    }
    c
      ..restore()
      ..save()
      ..translate(m - (weit ? 20 : 17) + 2.4 * du, 4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.04 + 0.15 * du, nickt: -0.05 * du, hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
    c.restore();
    // Zwei Blicke, dazwischen eine Kappe.
    if (n > 0 && a.seit < 0.9) {
      final an = stoss(a.seit, 0.9), y = -23 - 3 * nach;
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset(m - (weit ? 12 : 10) + i * 2.6, y + 0.2 * i), Offset(m - (weit ? 10.6 : 8.6) + i * 2.6, y + 0.2 * i + 0.1), strich(Keller.warm.withValues(alpha: 0.9 * an), 0.5));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Das schlechteste Lächeln, das du je gesehen hast

  void _maleLaecheln(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.2), m = b.breit / 2, t = a.zeit, p = a.anteil(_laecheln), y = weit ? -20.0 : -20.0, zeigt = 1 - sanft(a.her(_laecheln), 1.0, 1.5);
    Keller.raum(c, b, m + 8, t, an: 0.8);
    Nachtzug.gesicht(c, Offset(m, y), _can, t, g: 1.02, zu: (t % 3.1) < 0.13 ? 1 : 0.1 * p);
    // Kordeln und die Bauchtasche. Daraus schaut ein Stück Gummiband.
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(Path()..moveTo(m + s * 3.4, y + 14.6)..quadraticBezierTo(m + s * 4, y + 19, m + s * 3.2, y + 23), strich(const Color(0xFFFFF3C0), 0.7));
    }
    c
      ..drawPath(Path()..moveTo(m - 10, y + 27)..lineTo(m + 10, y + 27)..lineTo(m + 13.6, y + 44)..lineTo(m - 13.6, y + 44)..close(), Paint()..color = const Color(0xFFD9AC00))
      ..drawPath(Path()..moveTo(m - 10, y + 27)..lineTo(m + 10, y + 27), strich(const Color(0xFFA88400), 0.6));
    final wackelt = 0.5 * math.sin(t * 2.6) * zeigt;
    c
      ..drawPath(Path()..moveTo(m + 4.6, y + 27.6)..cubicTo(m + 3 + wackelt, y + 21, m + 10 + wackelt, y + 21, m + 8.6, y + 27.6), strich(const Color(0xFF14121A), 1))
      ..drawPath(Path()..moveTo(m + 4.6, y + 27.6)..cubicTo(m + 3 + wackelt, y + 21, m + 10 + wackelt, y + 21, m + 8.6, y + 27.6), strich(const Color(0x88FFFFFF), 0.25));
    // Er legt die Hand darauf. Ganz zufällig.
    final o = Offset(m + 6.4 + 13 * zeigt, y + 26 + 12 * zeigt);
    c
      ..drawLine(o + const Offset(4, 5), Offset(m + 19, y + 34), strich(const Color(0xFFE6B800), 8))
      ..drawOval(Rect.fromCenter(center: o, width: 9, height: 7), Paint()..color = const Color(0xFFD9A983));
    for (var i = 0; i < 4; i++) {
      c.drawLine(o + Offset(-3 + 1.9 * i, -0.6), o + Offset(-4 + 1.9 * i, 3.4), strich(const Color(0xFFE3B794), 1.7));
    }
    // Das Lächeln: Es fängt schief an und hört nicht auf.
    final w = 2.4 + 3.4 * p, hoch = 0.9 + 1.5 * p, zittert = 0.14 * math.sin(t * 19) * p, my = y + 7.7;
    c.drawOval(Rect.fromCenter(center: Offset(m, my), width: 7.2, height: 2.4), Paint()..color = const Color(0xFFD9A983));
    final mund = Path()..moveTo(m - w, my - 0.5 - 0.5 * p + zittert)..quadraticBezierTo(m, my + 0.3, m + w, my - 0.9 - 0.9 * p - zittert)..quadraticBezierTo(m + w * 0.5, my + hoch, m, my + hoch)..quadraticBezierTo(m - w * 0.5, my + hoch, m - w, my - 0.5 - 0.5 * p + zittert)..close();
    c
      ..drawPath(mund, Paint()..color = const Color(0xFFFFFDF6))
      ..save()
      ..clipPath(mund);
    for (var i = -3; i <= 3; i++) {
      c.drawLine(Offset(m + i * 1.5, my - 2), Offset(m + i * 1.5, my + 3), strich(const Color(0x66907060), 0.2));
    }
    c
      ..restore()
      ..drawPath(mund, strich(const Color(0xFF7A3A30), 0.45));
    // Schweiß.
    for (var i = 0; i < 3; i++) {
      final z = (t * 0.5 + i / 3) % 1;
      if (p < 0.2 + 0.2 * i) continue;
      final q = Offset(m + const [-7.6, 7.8, -5.4][i], y - 5 + 11 * z);
      c.drawPath(Path()..moveTo(q.dx, q.dy - 1.2)..quadraticBezierTo(q.dx + 0.9, q.dy + 0.4, q.dx, q.dy + 0.9)..quadraticBezierTo(q.dx - 0.9, q.dy + 0.4, q.dx, q.dy - 1.2)..close(), Paint()..color = const Color(0xFF9BD8EE).withValues(alpha: 0.9 * math.sin(z * math.pi)));
    }
    c.restore();
  }
}
