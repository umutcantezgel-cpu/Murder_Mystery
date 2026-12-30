import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Abendfrieden, zwei Uhr nachts: drei sehen geradeaus, einer gesteht, einer isst eine Gurke, und ein Satz sieht falsch aus.
class AnkunftDreizehnterZwerg extends Ankunftsbild {
  AnkunftDreizehnterZwerg(super.look);

  static const _war = 1, _drei = 2, _stift = 3, _schreibt = 4;

  @override
  List<String> get atmo => const ['atmo_gartennacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, tat: Tat.tippen((l) => l.ankunft_af5_dazu, Icons.chair_outlined, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.spiele('regung_stuhl', varianten: 1, laut: 0.5))),
    Augenblick(zeile: 1, nach: 1.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af5_wie, Icons.question_mark_rounded, mal: 2, ab: 0.9, pause: 0.7, klang: (n) => Klang.instanz.spiele(n == 1 ? 'tisch_besteck' : 'hand_porzellan', varianten: 1, laut: 0.35))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af5_vergleichen, Icons.compare_rounded, mal: 4, ab: 0.9, pause: 0.7, klang: (n) => n == 4 ? Klang.instanz.einmal('szene_gurkenbiss', laut: 0.8) : Klang.instanz.spiele(const ['eigen_schnief', 'tisch_knoechel', 'eigen_schnief', 'tisch_sellerie'][n - 1], varianten: 1, laut: 0.5, tonhoehe: n == 3 ? 1.2 : 1))),
    Augenblick(zeile: 3, nach: 1.8, tat: Tat.ziehen((l) => l.ankunft_af5_stift, Icons.edit_outlined, richtung: AxisDirection.left, dauer: 1.6, weg: 0.5, ab: 1, klang: (n) {
      if (n == 3) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.4);
      if (n == 19) Klang.instanz.spiele('stiftsitz', varianten: 1, laut: 0.5);
    })),
    Augenblick(zeile: 4, nach: 2.8, tat: Tat.halten((l) => l.ankunft_af5_schreiben, Icons.draw_outlined, dauer: 3.4, ab: 0.5, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('stift', varianten: 3, laut: 0.45);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _war:
        _maleTheke(c, b, a, nah: true);
      case _drei:
        _maleDrei(c, b, a);
      case _schreibt:
        _maleSchreibt(c, b, a);
      default:
        _maleTheke(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Beide sehen geradeaus

  /// Ein Glas Gurken, unten in [o].
  static void _glas(Canvas c, Offset o, {int gurken = 3}) {
    c.drawRRect(RRect.fromLTRBR(o.dx - 2.8, o.dy - 6.4, o.dx + 2.8, o.dy, const Radius.circular(0.8)), Paint()..color = const Color(0xB3D9ECC4));
    for (var i = 0; i < gurken; i++) {
      c.drawRRect(RRect.fromLTRBR(o.dx - 2 + 1.5 * i, o.dy - 5.2 + 0.6 * (i % 2), o.dx - 0.9 + 1.5 * i, o.dy - 0.8, const Radius.circular(0.6)), Paint()..color = const Color(0xFF5E8A3A));
    }
    c
      ..drawRect(Rect.fromLTRB(o.dx - 3, o.dy - 7.4, o.dx + 3, o.dy - 6.2), Paint()..color = Garten.creme)
      ..drawLine(Offset(o.dx - 1.8, o.dy - 5.4), Offset(o.dx - 1.8, o.dy - 1.4), strich(const Color(0x99FFFFFF), 0.4));
  }

  /// Eine halbe Gurke in einer Hand.
  static void _gurke(Canvas c) => c
    ..drawRRect(RRect.fromLTRBR(-1, -4, 1, 1, const Radius.circular(1)), Paint()..color = const Color(0xFF5E8A3A))
    ..drawOval(const Rect.fromLTRB(-1, -4.4, 1, -3.2), Paint()..color = const Color(0xFFC9DD8E));

  void _maleTheke(Canvas c, Buehne b0, Ankunftsstand a, {bool nah = false}) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, (weit ? 1.12 : 0.98) * (nah ? 1.22 : 1)), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, her = a.her(a.i), y = nah ? 8.0 : 4.6;
    Garten.heim(c, b, m + 23, t, regnet: 0);
    final ty = y - 13.8, zx = m - (weit ? 12 : 9), rx = m + (weit ? 9 : 9), dx = m - (weit ? 34 : 24.4);
    Garten.lampe(c, b, m, nah ? -44 : (weit ? -46 : -56));
    // Hinten sitzen die anderen. Bei „Ich war's“ drehen sich alle um.
    final gestanden = nah && n > 0;
    for (final (i, wer) in (weit ? [Garten.hilde, Garten.walter, Garten.swantje, Garten.hannes] : [Garten.hilde, Garten.hannes]).indexed) {
      final x = weit ? m + 26 + 9.6 * i : m - 4 + 25.0 * i, ruck = gestanden ? stoss(da - 0.05 * i, 0.4) : 0.0;
      if (!weit && !nah) continue;
      wer.male(c, Offset(x, 0.8 - 1.4 * ruck), zeit: t + i, links: weit ? gestanden : i == 1, licht: 0.62, nickt: gestanden ? -0.08 : 0.24, augenZu: !gestanden && i.isEven, hand: const Offset(3, -12.4), andere: const Offset(2, -12.6));
    }
    // Rüdiger sitzt auf dem hohen Hocker hinter der Theke und schaut geradeaus.
    final spricht = nah && n > 0 ? stoss(da, 0.8) : 0.0, bietet = a.i == _stift ? sanft(her, 0.5, 1.1) : 0.0;
    Garten.ruediger.sitze(c, Offset(rx, y - 3.4), zeit: t, links: true, sitz: 9.4, licht: 1, nickt: 0.03 - 0.06 * spricht, hand: Offset.lerp(const Offset(6, -14), const Offset(9, -15.4), bietet)!, andere: const Offset(6.6, -14.2));
    Garten.theke(c, weit ? m - 27 : m - 18, weit ? m + 24 : m + 21, y: y);
    _glas(c, Offset(weit ? rx + 9 : rx + 9.4, ty - 0.6));
    c
      ..drawOval(Rect.fromCenter(center: Offset(m - (weit ? 1 : 0.4), ty - 0.2), width: 8, height: 1.6), Paint()..color = Garten.creme)
      ..drawOval(Rect.fromCenter(center: Offset(m - (weit ? 1 : 0.4), ty - 0.8), width: 5, height: 1.4), Paint()..color = const Color(0xFFE2B96A));
    // Der Zwerg. Seine Mütze glänzt, und er blinzelt nie, wenn man hinsieht.
    final blinkt = math.max(0.0, math.sin(t * 1.1)) * 0.6 + 0.4 * (nah ? stoss(da, 0.6) : 0);
    schein(c, Offset(zx, ty - 9), 13, Garten.rot, 0.24);
    Garten.zwerg(c, Offset(zx, ty - 0.4), g: 1.06, glanz: blinkt, schaut: a.i == _stift ? 0.8 : 0);
    if (nah && n > 0) blase(c, Offset(rx - 5, y - 30), n >= 2 ? '${zitat(1)}!' : zitat(1), sanft(da, 0.05, 0.25), gross: n >= 2 ? 6 : 5, links: true);
    // Du setzt dich dazu und schaust auch geradeaus. Dann blinzeln alle zugleich.
    final setzt = a.i == 0 ? (n > 0 ? sanft(da, 0.1, 0.6) : 0.0) : 1.0, zu = (t % 3.4) < 0.18;
    if (!nah || weit) {
      c
        ..drawRect(Rect.fromLTRB(dx - 3.6, y - 8.4, dx + 3.6, y - 7), Paint()..color = const Color(0xFFC08A58))
        ..drawLine(Offset(dx - 2.4, y - 7), Offset(dx - 3.4, y + 1), strich(const Color(0xFF7A4F34), 1))
        ..drawLine(Offset(dx + 2.4, y - 7), Offset(dx + 3.4, y + 1), strich(const Color(0xFF7A4F34), 1))
        ..save()
        ..translate(dx - 7 * (1 - setzt), y + 1);
      if (setzt < 0.5) {
        _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.04, hutDafuer: Garten.strohhut);
      } else {
        _du.sitze(c, licht: 0.95, zeit: t, sitz: 9.2, nickt: -0.02, augenZu: zu, hand: a.i == _stift ? const Offset(8, -14) : const Offset(5.6, -14.2), hutDafuer: Garten.strohhut);
      }
      c.restore();
    }
    if (a.i == _stift) {
      // Notizbuch und Stift rutschen über die Theke zu dir.
      final p = a.anteil(_stift), von = rx - 9.5, bis = weit ? m - 21.0 : m - 15.4, x = von + (bis - von) * p;
      if (bietet > 0.3) {
        c
          ..save()
          ..translate(x, ty - 0.8);
        if (weit || p < 0.3 || p > 0.7) c.translate(0, 0);
        c
          ..drawPath(Path()..moveTo(-3.6, 0)..lineTo(3, 0)..lineTo(4.2, -1.8)..lineTo(-2.4, -1.8)..close(), Paint()..color = Garten.papier)
          ..drawLine(const Offset(-2, -0.9), const Offset(2.4, -0.9), strich(const Color(0xFF8A7A9A), 0.3))
          ..drawLine(const Offset(-1.4, -2.2), const Offset(3.6, -1.6), strich(const Color(0xFFF2A03A), 0.9))
          ..drawLine(const Offset(-2, -2.3), const Offset(-1.4, -2.2), strich(Garten.tinte, 0.6))
          ..restore();
      }
      final z = Garten.zitate(saetze[3]);
      if (z.isNotEmpty) blase(c, Offset(rx - 3, y - 29), z[p > 0.6 && z.length > 1 ? 1 : 0], p > 0.6 ? sanft(p, 0.6, 0.75) : sanft(her, 0.3, 0.6) * (1 - sanft(p, 0.45, 0.58)), gross: 4.2, links: true);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Geweint, geschimpft, geweint, und eine Gurke

  static final _andere = [
    Mensch('#6A7A9A', '#e6bf9d', '#4a3222', breit: 1.06),
    Mensch('#9A4A5A', '#d9a983', '#1b1212', kopf: 'bun', kleid: true, breit: 0.94),
    Mensch('#7A6A4A', '#f0d2bd', '#b9b3a8', breit: 0.96, hoch: 1.04),
  ];

  void _maleDrei(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.06 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Garten.heim(c, b, m, t, an: 0.4, regnet: 0);
    schein(c, Offset(m, -24), 60, Garten.warm, 0.3);
    // Drei gerahmte Erinnerungen und einer, der nicht dazu passt.
    final wo = weit ? [Offset(m - 54, -20), Offset(m - 18, -20), Offset(m + 18, -20), Offset(m + 54, -20)] : [Offset(m - 14, -46), Offset(m + 14, -46), Offset(m - 14, -13), Offset(m + 14, -13)], hb = weit ? 15.4 : 12.6, hh = weit ? 17.0 : 15.4;
    for (final (i, o) in wo.indexed) {
      final auf = n > i ? (n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.35)) : 1.0) : 0.0, r = Rect.fromCenter(center: Offset.zero, width: hb * 2, height: hh * 2);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(const [-0.04, 0.03, -0.02, 0.05][i]);
      if (auf <= 0) {
        c
          ..drawRect(r, Paint()..color = const Color(0x33FFFFFF))
          ..drawRect(r, strich(const Color(0x66F7EFD9), 0.5))
          ..restore();
        continue;
      }
      final hier = i == 3;
      c
        ..scale(auf)
        ..drawRect(r.inflate(1.6).shift(const Offset(0.8, 1)), Paint()..color = const Color(0x55000000))
        ..drawRect(r.inflate(1.6), Paint()..color = hier ? const Color(0xFFF2A03A) : Garten.creme)
        ..drawRect(r, Paint()..color = hier ? const Color(0xFF4F7F6A) : const Color(0xFF8E8496))
        ..save()
        ..clipRect(r)
        ..translate(0, hh + 6);
      final y = weit ? 1.0 : 0.0, wackelt = i == 1 ? 0.8 * math.sin(t * 22) : (hier ? 0.0 : 0.3 * math.sin(t * 9));
      if (hier) {
        final beisst = stoss((t * 0.6) % 1.6, 0.5);
        Garten.ruediger.male(c, Offset(-2, y), zeit: t, nickt: 0.02 + 0.05 * beisst, hand: Offset(3.4 - 0.2 * beisst, -17.4 - 2.2 * beisst), andere: const Offset(2, -12), inDerHand: _gurke);
        for (var k = 0; k < 3; k++) {
          final z = (t * 0.6) % 1.6 - 0.25 - 0.05 * k;
          if (z > 0 && z < 0.5) c.drawCircle(Offset(4 + 9 * z + k, -21 + y + 30 * z * z - 3 * k * z), 0.45, Paint()..color = const Color(0xFFC9DD8E));
        }
      } else {
        _andere[i].male(c, Offset(-1.6 + wackelt, y), zeit: t, licht: 0.92, nickt: i == 1 ? -0.14 : 0.28, beugt: i == 1 ? 0.06 : 0.1, augenZu: i != 1, hand: i == 1 ? Offset(8, -20 + math.sin(t * 11)) : const Offset(2.6, -20.4), andere: i == 1 ? const Offset(4, -13) : const Offset(1.8, -13.4));
        if (i == 1) {
          // Schimpfen sieht überall gleich aus.
          for (var k = 0; k < 3; k++) {
            final q = Offset(5.4 + 2.6 * k, -28.6 - 1.6 * (k % 2) + y);
            switch (k) {
              case 0:
                c.drawPath(Path()..moveTo(q.dx - 1, q.dy - 1.4)..lineTo(q.dx + 0.6, q.dy - 0.4)..lineTo(q.dx - 0.4, q.dy)..lineTo(q.dx + 1.2, q.dy + 1.4), strich(const Color(0xFFFFD35C), 0.6));
              case 1:
                c.drawArc(Rect.fromCircle(center: q, radius: 1.2), 0.4, 5, false, strich(const Color(0xFFFF8A5C), 0.6));
              default:
                c
                  ..drawLine(q - const Offset(1, 1), q + const Offset(1, 1), strich(const Color(0xFFFFD35C), 0.6))
                  ..drawLine(q - const Offset(-1, 1), q + const Offset(-1, 1), strich(const Color(0xFFFFD35C), 0.6));
            }
          }
        } else {
          for (var k = 0; k < 3; k++) {
            final z = (t * 0.9 + k / 3 + i * 0.2) % 1;
            c.drawOval(Rect.fromCenter(center: Offset(1 + 1.6 * z, -21.4 + y + 15 * z * z), width: 0.9, height: 1.4), Paint()..color = const Color(0xFFBFE6F7).withValues(alpha: 1 - z));
          }
        }
      }
      c
        ..restore()
        ..restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Es sieht falsch aus

  void _maleSchreibt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_schreibt), f = a.fertigHer(_schreibt), oy = weit ? -29.0 : -38.0, hb = weit ? 38.0 : 26.0;
    // Die Theke von oben: Maserung, Wasserring, ein Gurkenteller. Der Schatten einer Zipfelmütze fällt aufs Papier.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFFA0683F));
    for (var i = -1; i < 14; i++) {
      final y = -b.hoch + 8.0 * i;
      c.drawPath(Path()..moveTo(-2, y)..quadraticBezierTo(m * 0.6, y + 3 * math.sin(i * 1.7), m, y + 1)..quadraticBezierTo(m * 1.5, y - 2, b.breit + 2, y + 1), strich(const Color(0xFF85532F), 0.7));
    }
    schein(c, Offset(m - 20, oy - 20), 70, Garten.warm, 0.5);
    c.drawCircle(Offset(m + (weit ? 54 : 19), oy + (weit ? 14 : 32)), 6, strich(const Color(0x66FFFFFF), 0.8));
    c
      ..save()
      ..translate(m, oy)
      ..rotate(-0.03 + (f > 0 ? 0.05 * math.sin(f * 1.6) * math.exp(-f * 0.4) : 0));
    final r = Rect.fromLTRB(-hb, -16, hb, 24);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(1, 1.6)), const Radius.circular(1)), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)), Paint()..color = Garten.papier);
    for (var i = 0; i < (weit ? 13 : 9); i++) {
      final x = -hb + 4 + i * 6.0;
      c
        ..drawCircle(Offset(x, -14), 0.9, Paint()..color = const Color(0xFF85532F))
        ..drawArc(Rect.fromLTRB(x - 1, -18.6, x + 1, -13.6), math.pi * 0.9, math.pi * 1.3, false, strich(const Color(0xFFB9B3C4), 0.6));
    }
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset(-hb + 4, -6.6 + 5.4 * i), Offset(hb - 4, -6.6 + 5.4 * i), strich(const Color(0x445A7AB0), 0.3));
    }
    // Ein Gurkenfleck, wo er vorhin lag.
    c
      ..drawOval(Rect.fromCenter(center: Offset(hb - 9, 16), width: 8, height: 7), Paint()..color = const Color(0x558FB04A))
      ..drawOval(Rect.fromCenter(center: Offset(hb - 9, 16), width: 5, height: 4.4), Paint()..color = const Color(0x448FB04A));
    // Der Satz entsteht Buchstabe für Buchstabe. Danach stimmt etwas mit den Zeilen nicht.
    final satz = '${zitat(1)}.', zahl = (satz.length * sanft(p, 0.02, 0.92)).floor(), gross = weit ? 11.0 : 8.6, breit = (satz.length - 1) * gross * 0.52;
    for (var i = 0; i < zahl; i++) {
      final wackelt = f > 0 ? sanft(f, 0.3, 1.2) : 0.0;
      schreibe(c, satz[i], Offset(-breit / 2 + i * gross * 0.52, 3.4 + wackelt * 1.3 * math.sin(t * 1.7 + i * 1.3)), gross: gross, farbe: const Color(0xFF2F3A6A), stil: Burg.hand, winkel: wackelt * 0.13 * math.sin(t * 1.3 + i * 2.1));
    }
    final spitze = Offset(-breit / 2 + zahl * gross * 0.52 - 1 + 0.8 * math.sin(t * 24) * (p > 0.02 && p < 0.98 ? 1 : 0), 7.4);
    // Ein Fragezeichen läuft über das Blatt und findet die Stelle nicht.
    if (f > 0.8) {
      final z = f - 0.8, o = Offset(hb * 0.62 * math.sin(z * 1.1), -6 + 16 * (0.5 + 0.5 * math.sin(z * 1.7 + 1)));
      c.drawCircle(o + const Offset(0, 0.4), 4.4, Paint()..color = Garten.rot.withValues(alpha: 0.9 * sanft(z, 0, 0.3)));
      schreibe(c, '?', o + const Offset(0, 0.4), gross: 6, farbe: Colors.white, alpha: sanft(z, 0, 0.3), stil: Burg.hand);
    }
    if (f < 0.6) {
      // Deine Hand mit dem Stift.
      final weg = f > 0 ? sanft(f, 0, 0.6) : 0.0, haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), h = spitze + Offset(30 * weg, 30 * weg);
      c
        ..drawLine(h, h + const Offset(8, -11), strich(const Color(0xFFF2A03A), 1.7))
        ..drawLine(h, h + const Offset(1.1, -1.5), strich(Garten.tinte, 1))
        ..drawLine(h + const Offset(13, 11), h + const Offset(38, 40), strich(mantel, 11))
        ..drawOval(Rect.fromCenter(center: h + const Offset(9.4, 5.6), width: 13, height: 11), Paint()..color = haut)
        ..drawLine(h + const Offset(5, 2), h + const Offset(3, -2.4), strich(haut, 3))
        ..drawLine(h + const Offset(8, 0), h + const Offset(4.6, -4.4), strich(haut, 2.8));
    }
    c.restore();
    // Der Schatten der Mütze.
    c.drawPath(Path()..moveTo(m - (weit ? 62 : 31), 14)..quadraticBezierTo(m - (weit ? 50 : 22), -8, m - (weit ? 34 : 13), oy + 13)..quadraticBezierTo(m - (weit ? 40 : 15), -4, m - (weit ? 38 : 13), 14)..close(), Paint()..color = const Color(0x2A1A0E08));
    c.restore();
  }
}
