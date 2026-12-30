import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'gewoelbekeller.dart' show Keller;
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, halb eins: ein Kamin, der so tut, als hätte er nie etwas anderes getan, fünfzehn Minuten auf Diyars Handy und
/// lauter Gespräche, die aufhören, sobald du kommst.
class AnkunftGeisterstunde extends Ankunftsbild {
  AnkunftGeisterstunde(super.look);

  static const _wecker = 1, _still = 2;

  @override
  List<String> get atmo => const ['atmo_burgnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.tippen((l) => l.ankunft_gw3_nachlegen, Icons.local_fire_department_outlined, mal: 3, ab: 0.8, pause: 0.8, klang: (n) {
      Klang.instanz.spiele('hand_kiste', varianten: 1, laut: 0.45);
      n == 3 ? Klang.instanz.einmal('szene_feuergeht', laut: 0.9, nach: const Duration(milliseconds: 300)) : Klang.instanz.spiele('hand_feuer', varianten: 1, laut: 0.4 + 0.12 * n, nach: const Duration(milliseconds: 420));
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw3_stellen, Icons.timer_outlined, richtung: AxisDirection.up, dauer: 2.6, weg: 0.6, ab: 0.8, klang: (n) {
      Klang.instanz.spiele(n == 20 ? 'regung_stoppuhr' : 'rasten', varianten: n == 20 ? 1 : 3, laut: n == 20 ? 0.6 : 0.3, spuerbar: n % 4 == 0);
    })),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw3_naeher, Icons.directions_walk_rounded, dauer: 5, weg: 0.9, ab: 0.8, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.4);
      if (n == 1) Klang.instanz.einmal('szene_verstummt_1', laut: 0.8);
      if (n == 8) Klang.instanz.einmal('szene_verstummt_2', laut: 0.8);
      if (n == 14) Klang.instanz.einmal('szene_verstummt_3', laut: 0.8);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _wecker:
        _maleWecker(c, b, a);
      case _still:
        _maleStill(c, b, a);
      default:
        _maleFeuer(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Er tut so, als sei er immer schon so gewesen

  void _maleFeuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.92), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, wurf = n > 0 ? sanft(da, 0, 0.42) : 1.0;
    final alt = 0.34 + 0.24 * math.max(0, n - 1), neu = 0.34 + 0.24 * n, glut = n == 0 ? 0.34 : alt + (neu - alt) * Curves.easeOutBack.transform(sanft(da, 0.4, 0.9));
    Burg.raum(c, b, m, t, an: 0.34 + 0.3 * glut, kerzen: 0.6, wimpel: true);
    Burg.kamin(c, m, t, glut: glut);
    // Sehr zufrieden mit sich: Augenbrauen aus zwei Steinen und ein Feuer, das brummt.
    if (n >= 3) {
      final z = sanft(da, 0.9, 1.6);
      for (final s in const [-1.0, 1.0]) {
        c.drawLine(Offset(m + s * 8.4, -33.4 - 0.8 * z), Offset(m + s * 3.6, -32.6 - 1.6 * z), strich(Burg.hellstein.withValues(alpha: z), 1.4));
        c.drawArc(Rect.fromCenter(center: Offset(m + s * 6, -30.6), width: 3.4, height: 2.2), 0.2, math.pi - 0.4, false, strich(Burg.creme.withValues(alpha: z), 0.6));
      }
    }
    // Funken.
    if (n > 0 && da < 1.5) {
      for (var i = 0; i < 9; i++) {
        final w = sanft(da, 0.4 + 0.05 * i, 1.4);
        if (w > 0 && w < 1) c.drawCircle(Offset(m - 6 + 12 * wuerfel(i + n * 9) + 2 * math.sin(w * 9 + i), -6 - 15 * w), 0.45, Paint()..color = const Color(0xFFFFD35C).withValues(alpha: 1 - w));
      }
    }
    // Alle in Decken, im Halbkreis.
    final plaetze = weit ? const [(-50.0, 0.4, 0), (50.0, 0.4, 1), (-39.0, 2.4, 2), (39.0, 2.4, 3), (-28.0, 4.6, 4), (28.0, 4.6, 5)] : const [(-23.0, 1.4, 2), (23.0, 1.4, 3), (-15.0, 7.0, 4), (16.0, 7.0, 5)];
    final leute = [Burg.kamil, Burg.derya, Burg.lejla, Burg.tomasz, Burg.annika, Burg.berfin];
    for (final (x, y, i) in plaetze) {
      Burg.kiste(c, m + x, y: y + 0.4, b: 4, h: 5);
      leute[i].sitze(c, Offset(m + x, y), zeit: t + i, sitz: 5.4, links: x > 0, nickt: 0.05 + 0.04 * math.sin(t + i), hand: Offset(6.4, -14 - 1.4 * math.sin(t * 1.2 + i).abs() * glut), andere: const Offset(6, -12.6));
      Burg.umhang(c, Offset(m + x, y + 0.6), Burg.decken[i], links: x > 0, g: 0.96);
    }
    // Du legst nach.
    final dx = m - (weit ? 15 : 5), dy = weit ? 5.0 : 9.0;
    c
      ..save()
      ..translate(dx, dy);
    final holt = n > 0 ? stoss(da, 0.7) : 0.0;
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.05 + 0.12 * holt, hand: Offset.lerp(const Offset(5, -13), const Offset(9, -14), holt), andere: const Offset(4, -12.6), inDerHand: n < 3 && (n == 0 || da > 0.7) ? _scheit : null);
    c.restore();
    if (n > 0 && wurf < 1) {
      final von = Offset(dx + 9, dy - 14), o = Offset.lerp(von, Offset(m - 2 + 2.0 * n, -4), wurf)! + Offset(0, -9 * math.sin(wurf * math.pi));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(wurf * 5);
      _scheit(c);
      c.restore();
    }
    c.restore();
  }

  static void _scheit(Canvas c) => c
    ..drawLine(const Offset(-3, 0.6), const Offset(3, -0.6), strich(const Color(0xFF6A3E26), 2.2))
    ..drawCircle(const Offset(3.2, -0.6), 1, Paint()..color = const Color(0xFFD9A86A));

  // ------------------------------------------------------------------ Fünfzehn Minuten

  void _maleWecker(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_wecker), f = a.fertigHer(_wecker), sx = m - (weit ? 34 : 19), hx = m + (weit ? 26 : 10);
    Burg.raum(c, b, sx + 21, t, an: 0.5, kerzen: 0.8);
    schein(c, Offset(sx + 8, -10), 34, const Color(0xFFFF9A40), 0.4);
    // Wie ein König, nur mit Gemüse.
    Burg.sessel(c, Offset(sx, 3));
    Burg.kiste(c, sx + 14.6, y: 3.4, b: 3.4, h: 6);
    Burg.wartBlank.sitze(c, Offset(sx, 3), zeit: t, sitz: 7.4, nickt: 0.02, hand: const Offset(6.4, -13.8), andere: const Offset(5.6, -13.4), amKopf: (c) => Burg.erbsen(c, const Offset(-0.4, -4.4), g: 1.1, winkel: 0.06 * math.sin(t * 1.6)));
    c
      ..drawPath(Path()..moveTo(sx + 4.6, -4.6)..lineTo(sx + 13.4, -4.2), strich(const Color(0xFF23202A), 2.6))
      ..drawRRect(RRect.fromLTRBR(sx + 12.4, -8.4, sx + 14.8, -2.8, const Radius.circular(1)), Paint()..color = const Color(0xFF0E0C10));
    Burg.sessel(c, Offset(sx, 3), davor: true);
    // Diyar mit dem Handy, und das Handy noch einmal so, dass man es lesen kann.
    final dx = m + (weit ? 1 : 4);
    Burg.diyar.male(c, Offset(dx, 4), zeit: t, links: !weit ? true : false, nickt: 0.16, hand: const Offset(6, -17), andere: const Offset(4.6, -15.4), inDerHand: (c) => c
      ..drawRRect(RRect.fromLTRBR(-0.8, -3, 1.6, 1.6, const Radius.circular(0.4)), Paint()..color = const Color(0xFF17141C))
      ..drawRect(const Rect.fromLTRB(-0.5, -2.6, 1.3, 1.2), Paint()..color = const Color(0xFFCFE8F6)));
    final o = Offset(hx, weit ? -28 : -42), g = weit ? 2.05 : 1.62;
    schein(c, o, 34, const Color(0xFFBFE0FF), 0.35);
    c
      ..save()
      ..translate(o.dx, o.dy + 0.5 * math.sin(t * 1.3))
      ..rotate(0.05 + (f > 0 && f < 0.6 ? 0.05 * math.sin(f * 50) : 0));
    Keller.handy(c, g: g, darin: (c) {
      c.drawRect(const Rect.fromLTRB(-4.4, -8.3, 4.4, 8.3), Paint()..color = const Color(0xFF10162A));
      final zahl = p * 15, unten = zahl.floor(), rest = zahl - unten;
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(-4.4, -7.8, 4.4, 4.4));
      for (var k = -1; k <= 2; k++) {
        final z = unten + k;
        if (z < 0 || z > 15) continue;
        final y = (k - rest) * 5 - 0.6, nah = (1 - (y + 0.6).abs() / 6).clamp(0.0, 1.0);
        schreibe(c, '$z', Offset(0, y), gross: 3 + 1.4 * nah, farbe: mische(const Color(0xFF3A4666), f >= 0 ? const Color(0xFFFFD35C) : Colors.white, nah * nah), stil: const TextStyle(fontFamily: MSchriftFamilie.papierMaschine));
      }
      c
        ..restore()
        ..drawLine(const Offset(-3.6, -3.1), const Offset(3.6, -3.1), strich(const Color(0xFF6A7CA6), 0.18))
        ..drawLine(const Offset(-3.6, 1.9), const Offset(3.6, 1.9), strich(const Color(0xFF6A7CA6), 0.18))
        ..drawCircle(const Offset(0, 6), 1.3, Paint()..color = f >= 0 ? const Color(0xFF3FBF6A) : const Color(0xFF3A4666))
        ..drawPath(Path()..moveTo(-0.4, 5.4)..lineTo(0.6, 6)..lineTo(-0.4, 6.6)..close(), Paint()..color = Colors.white);
    });
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Jedes Mal, wenn du in die Nähe kommst

  static void _tuscheln(Canvas c, Offset o, double auf, double t, bool links) {
    if (auf <= 0.02) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -auf : auf, auf)
      ..drawRRect(RRect.fromLTRBR(-5, -8.6, 6, -2.4, const Radius.circular(3)), Paint()..color = Burg.creme)
      ..drawPath(Path()..moveTo(-2, -3)..lineTo(-3.4, 0)..lineTo(0.8, -3)..close(), Paint()..color = Burg.creme);
    for (var i = 0; i < 3; i++) {
      c.drawCircle(Offset(-2.2 + 2.7 * i, -5.5 - 0.6 * math.sin(t * 6 - i * 0.9)), 0.75, Paint()..color = Burg.tinte);
    }
    c.restore();
  }

  void _maleStill(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_still), f = a.fertigHer(_still);
    // Am Handy wandert der Raum mit, sonst passen die drei Grüppchen nicht hinein.
    final weg = weit ? 0.0 : 44.0 * p;
    c.translate(-weg, 0);
    Burg.raum(c, (e: b.e, y0: b.y0, breit: b.breit + 60, hoch: b.hoch, tief: b.tief), m + 21, t, an: 0.6, kerzen: 0.9);
    final abstand = weit ? 38.0 : 29.0, erste = weit ? m - 38 : m + 0, von = weit ? m - 66 : m - 24, bis = erste + 2 * abstand - 13, x = von + (bis - von) * p, geht = a.tempo > 0.05 || (p > 0.01 && p < 0.99 && f < 0) ? 1.0 : 0.0;
    final gruppen = [(Burg.paulina, Burg.dino), (Burg.zofia, Burg.henrik), (Burg.emre, Burg.selin)];
    for (final (i, (l, r)) in gruppen.indexed) {
      final gx = erste + i * abstand, fern = (x - gx).abs(), nah = 1 - sanft(fern, 14, 22), redet = 1 - nah;
      // Sobald du da bist, ist die Decke sehr interessant.
      l.male(c, Offset(gx - 5.4, 0.8), zeit: t + i, licht: 0.92, links: nah > 0.5 && i.isEven, nickt: 0.08 * math.sin(t * 4 + i) * redet - 0.34 * nah, beugt: 0.08 * redet, hand: Offset.lerp(const Offset(5.4, -20.6), const Offset(3, -12.6), nah), andere: const Offset(1.6, -11.6));
      r.male(c, Offset(gx + 5.4, 0.8), zeit: t + i * 2, licht: 0.92, links: nah < 0.5 || i.isOdd, nickt: 0.08 * math.sin(t * 4 + i + 2) * redet - 0.3 * nah * (i == 1 ? -1 : 1), beugt: 0.08 * redet, hand: Offset.lerp(const Offset(3.4, -14), i == 2 ? const Offset(5, -16) : const Offset(3, -12.6), nah), andere: const Offset(1.6, -11.6));
      final hoch = -30.0;
      _tuscheln(c, Offset(gx - 5, hoch), redet, t, false);
      _tuscheln(c, Offset(gx + 7, hoch - 3.4), sanft(redet, 0.3, 1), t + 0.7, true);
      if (nah > 0.6) {
        final w = sanft(nah, 0.6, 1);
        for (var k = 0; k < 3; k++) {
          c.drawCircle(Offset(gx - 2.4 + 2.4 * k, -32), 0.5, Paint()..color = Burg.creme.withValues(alpha: 0.7 * w));
        }
      }
    }
    c
      ..save()
      ..translate(x, 5);
    _du.male(c, weg: x, tempo: geht, licht: 1, zeit: t, nickt: 0.02, beugt: 0.04);
    c
      ..restore()
      ..restore();
  }
}
