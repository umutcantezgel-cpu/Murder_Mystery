import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, der Morgen danach: ein Frühstück voller Hände, ein Gedeck für zwei, ein Fenster und eine halbe Wahrheit.
class AnkunftVierKerben extends Ankunftsbild {
  AnkunftVierKerben(super.look);

  static const _haende = 0, _tee = 1, _fenster = 2, _halb = 3;

  @override
  List<String> get atmo => const ['atmo_salon', 'atmo_salon', 'atmo_moor'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.6,
      schnitt: true,
      klang: () => Klang.instanz.spiele('sache_schelle', varianten: 1, laut: 0.6),
      tat: Tat.tippen((l) => l.ankunft_ra6_haende, Icons.back_hand_outlined, mal: 3, pause: 0.75, klang: (n) => n.isOdd ? Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.6) : Klang.instanz.spiele('regung_geschirr', varianten: 2, laut: 0.5)),
    ),
    Augenblick(zeile: 1, nach: 4.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_ra6_tee, Icons.emoji_food_beverage_outlined, richtung: AxisDirection.down, weg: 0.4, dauer: 3.4, ab: 0.8, klang: (n) {
      if (n == 2 || n == 12) Klang.instanz.spiele('ding_tasse', varianten: 1, laut: 0.7);
    })),
    Augenblick(zeile: 2, nach: 3, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_ra6_fenster, Icons.north_rounded, richtung: AxisDirection.up, weg: 0.4, dauer: 1.8, ab: 0.5, klang: (n) {
      if (n == 1) Klang.instanz.spiele('schublade', varianten: 2, laut: 0.6);
      if (n == 20) Klang.instanz.spiele('sache_vogel', varianten: 1, laut: 0.6);
    })),
    Augenblick(zeile: 3, nach: 2.6, tat: Tat.tippen((l) => l.ankunft_ra6_nicken, Icons.check_rounded, mal: 1, ab: 1.2)),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _haende:
        _maleHaende(c, b, a);
      case _tee:
        _maleTee(c, b, a);
      case _fenster:
        _maleFenster(c, b, a);
      default:
        _maleHalb(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _morgenlicht(Canvas c, Buehne b, double x, double breit, double wie, {double oben = -44}) => c.drawPath(
    Path()
      ..moveTo(x, oben)
      ..lineTo(x + breit, oben)
      ..lineTo(x + breit * 0.4, b.tief)
      ..lineTo(x - breit * 1.3, b.tief)
      ..close(),
    Paint()..color = const Color(0xFFFFEBB0).withValues(alpha: 0.13 * wie),
  );

  // ------------------------------------------------------------------ Wohin mit den Händen

  /// Alles, was man mit zwei Händen am Tisch machen kann, ohne dass es natürlich aussieht (vordere, hintere).
  static const _haltungen = [
    (Offset(6.4, -14.4), Offset(5, -14.2)),
    (Offset(-3, -23.4), Offset(-3.6, -22.4)),
    (Offset(2.6, -20.4), Offset(5.4, -14.2)),
    (Offset(4, -16.4), Offset(2.4, -17.6)),
    (Offset(6, -23.6), Offset(-4.6, -24)),
    (Offset(6.6, -16.2), Offset(-4, -14)),
    (Offset(1, -11), Offset(0, -11)),
  ];

  void _maleHaende(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.28 : 1), m = b.breit / 2, t = a.zeit, um = sanft(a.seit, 0, 0.32);
    Villa.raum(c, b, m, ton: const Color(0xFF7A2E3A), hell: 0.8);
    for (final dx in const [-60.0, 0.0, 60.0]) {
      Villa.fenster(c, Rect.fromLTRB(m + dx - 10, -52, m + dx + 10, -27), (c, r) => Villa.flut(c, r, t));
    }
    Villa.ahne(c, Offset(m - 30, -40), 0, hell: 0.8, g: 1.1);
    Villa.ahne(c, Offset(m + 30, -40), 1, hell: 0.8, g: 1.1);
    final leute = <(double, bool, Mensch?)>[(-24, false, Villa.constance), (-12.6, false, Villa.julian), (0, false, null), (13, true, Villa.crane), (24.6, true, Villa.hobbs), if (b.breit > 100) ...[(-37, false, Villa.marsh), (37, true, Villa.tilly)]];
    if (b.breit > 100) {
      final laeutet = 0.5 * math.sin(t * 13) * (1 - sanft(a.her(_haende), 1.2, 2.4));
      Villa.pell.male(c, Offset(m - 55, 0.6), zeit: t, licht: 1, hand: const Offset(5, -15), inDerHand: (c) => c
        ..save()
        ..rotate(laeutet)
        ..drawPath(Path()..moveTo(-1.4, 3.6)..quadraticBezierTo(-1.2, 0.8, 0, 0.6)..quadraticBezierTo(1.2, 0.8, 1.4, 3.6)..close(), Paint()..color = Villa.messing)
        ..drawLine(Offset.zero, const Offset(0, 0.8), strich(const Color(0xFF6E4630), 0.7))
        ..restore());
    }
    for (final (k, (dx, links, wer)) in leute.indexed) {
      Offset hand(int n, bool vorn) {
        final h = _haltungen[(k * 2 + n * 3) % _haltungen.length];
        return vorn ? h.$1 : h.$2;
      }

      // Einer nach dem anderen, nie alle zugleich.
      final u = sanft(a.seit, 0.05 * k, 0.05 * k + 0.32), z = Offset(0, 0.25 * math.sin(t * 2.2 + k * 2)), vorher = math.max(0, a.mal - 1), jetzt = a.mal, wie = a.mal == 0 ? 1.0 : math.min(um, 1.0) * u;
      final h = Offset.lerp(hand(vorher, true), hand(jetzt, true), wie)! + z, h2 = Offset.lerp(hand(vorher, false), hand(jetzt, false), wie)! - z, blick = 0.05 * math.sin(t * 0.9 + k * 1.7);
      if (wer != null) {
        wer.sitze(c, Offset(m + dx, -5), zeit: t, links: links, licht: 1, sitz: 7, hand: h, andere: h2, nickt: blick);
      } else {
        c
          ..save()
          ..translate(m + dx, -5);
        _du.sitze(c, licht: 1, zeit: t, sitz: 7, hand: h, andere: h2, nickt: blick);
        c.restore();
      }
    }
    // Die lange Tafel.
    final l = b.breit > 100 ? m - 46 : -2.0, r = b.breit > 100 ? m + 47 : b.breit + 2;
    c
      ..drawRect(Rect.fromLTRB(l, -13.6, r, -11), Paint()..color = const Color(0xFFFBF4E2))
      ..drawRect(Rect.fromLTRB(l, -11, r, 3.6), Paint()..color = const Color(0xFFDCCFB2));
    for (var x = l + 5; x < r - 1; x += 7) {
      c.drawLine(Offset(x, -10.2), Offset(x + 0.7, 3.6), strich(const Color(0x22201018), 0.6));
    }
    for (final (k, (dx, links, _)) in leute.indexed) {
      final x = m + dx + (links ? -5.4 : 5.4);
      c
        ..drawOval(Rect.fromLTRB(x - 3.2, -14, x + 3.2, -12.6), Paint()..color = Colors.white)
        ..drawOval(Rect.fromLTRB(x - 2.2, -13.7, x + 2.2, -12.9), Paint()..color = const Color(0xFFD9D0BE));
      // Niemand hat etwas angerührt: Toast, Toast, Toast.
      c.drawPath(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 1.4 + wuerfel(k), -15, 2.8, 1.8), const Radius.circular(0.5))), Paint()..color = const Color(0xFFC98A48));
    }
    _morgenlicht(c, b, m - 10, 20, 0.9, oben: 3.6);
    c.restore();
  }

  // ------------------------------------------------------------------ Ein Gedeck für zwei

  static void _kanne(Canvas c, double kippt) {
    const silber = Color(0xFFD5DAE0);
    c
      ..save()
      ..rotate(kippt)
      ..drawPath(Path()..moveTo(5.4, 0.8)..quadraticBezierTo(8, 0, 8.6, -2.6)..lineTo(9.6, -2.4)..quadraticBezierTo(9.2, 1.6, 5.6, 2.6)..close(), Paint()..color = const Color(0xFFB4BBC4))
      ..drawOval(const Rect.fromLTRB(0.6, -2, 6.8, 3.6), Paint()..color = silber)
      ..drawRect(const Rect.fromLTRB(2, -2.8, 5.4, -1.4), Paint()..color = const Color(0xFFB4BBC4))
      ..drawCircle(const Offset(3.7, -3.4), 0.7, Paint()..color = silber)
      ..drawArc(const Rect.fromLTRB(-1.4, -1.8, 2.6, 2.8), math.pi * 0.55, math.pi * 0.95, false, strich(const Color(0xFF8D949E), 0.7))
      ..drawLine(const Offset(2, -0.4), const Offset(1.8, 1.4), strich(Colors.white, 0.5))
      ..restore();
  }

  void _maleTee(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.35 : 1.05), m = b.breit / 2, t = a.zeit, p = a.anteil(_tee), da = a.fertigHer(_tee), raus = sanft(da, 2.2, 4.8);
    // Das ganze Bild ist gespiegelt gemalt: So hat Pell die Kanne in der linken Hand, wie immer (Kapitel 7).
    c
      ..translate(b.breit, 0)
      ..scale(-1, 1);
    Villa.raum(c, b, m, ton: const Color(0xFF7A2E3A), hell: 0.72);
    Villa.fenster(c, Rect.fromLTRB(m + 24, -48, m + 46, -20), (c, r) => Villa.flut(c, r, t));
    Villa.ahne(c, Offset(m - 2, -41), 2, hell: 0.8, g: 1.2);
    // Der leere Stuhl am Kopfende, höher als alle anderen.
    c
      ..drawRRect(RRect.fromLTRBAndCorners(m - 28, -26, m - 25, 1, topLeft: const Radius.circular(2)), Paint()..color = const Color(0xFF5A3426))
      ..drawRRect(RRect.fromLTRBR(m - 27.6, -24, m - 25, -10, const Radius.circular(1)), Paint()..color = const Color(0xFF8A2F3A))
      ..drawRect(Rect.fromLTRB(m - 27, -7.6, m - 15, -5.8), Paint()..color = const Color(0xFF5A3426))
      ..drawRect(Rect.fromLTRB(m - 17, -6, m - 15.4, 1), Paint()..color = const Color(0xFF5A3426));

    const tassen = [-7.0, 9.0];
    // Er geht erst zur einen Tasse, dann zur anderen, dann mit beiden hinaus.
    final gehtZu = sanft(p, 0.44, 0.56), x = m + tassen[0] + (tassen[1] - tassen[0]) * gehtZu - 11 + 46 * raus, traegt = sanft(da, 1.2, 1.8);
    final giesst = p > 0.02 && da < 0 ? math.max(0.0, 1 - 5 * (p - 0.5).abs() < 0 ? 1.0 : 5 * (p - 0.5).abs().clamp(0.0, 0.2)) : 0.0, kippt = 0.5 * giesst;
    final hand = Offset.lerp(const Offset(3.4, -17.6), const Offset(5.4, -15.4), traegt)!;
    Villa.pell.male(
      c,
      Offset(x, 0),
      zeit: t,
      weg: 46 * raus + 16 * gehtZu,
      tempo: 0.8 * stoss(da - 2.2, 2.6) + 0.5 * stoss(p - 0.44, 0.12),
      nickt: 0.14 - 0.1 * raus,
      hand: hand,
      andere: Offset.lerp(const Offset(-2.6, -12), const Offset(4.6, -15.2), traegt),
      inDerHand: (c) {
        if (traegt < 0.3) {
          _kanne(c, kippt);
          return;
        }
        // Das Tablett mit beiden Tassen.
        c.drawRRect(RRect.fromLTRBR(-1.4, 0.2, 13, 1, const Radius.circular(0.4)), Paint()..color = const Color(0xFFAEB4BC));
        for (final dx in const [2.6, 9.0]) {
          Haus.tasse(c, Offset(dx, 0.2), const Color(0xFFF7F1E2), g: 0.8, dampf: 0.5, zeit: t);
        }
      },
    );

    c
      ..drawRect(Rect.fromLTRB(m - 14, -12.4, b.breit + 4, -9.8), Paint()..color = const Color(0xFFFBF4E2))
      ..drawRect(Rect.fromLTRB(m - 14, -9.8, b.breit + 4, 4), Paint()..color = const Color(0xFFDCCFB2));
    for (var x = m - 8; x < b.breit; x += 7.4) {
      c.drawLine(Offset(x, -9), Offset(x + 0.6, 4), strich(const Color(0x22201018), 0.6));
    }
    // Zwei Teller, ein Ei. Genau vier Minuten.
    for (final dx in const [-12.0, 14.0]) {
      c
        ..drawOval(Rect.fromLTRB(m + dx - 3.4, -12.9, m + dx + 3.4, -11.5), Paint()..color = Colors.white)
        ..drawOval(Rect.fromLTRB(m + dx - 2.2, -12.6, m + dx + 2.2, -11.8), Paint()..color = const Color(0xFFE2D8C4));
    }
    final ei = Offset(m + 1, -12.2);
    c
      ..drawPath(Path()..moveTo(ei.dx - 1.3, ei.dy - 2.4)..lineTo(ei.dx + 1.3, ei.dy - 2.4)..lineTo(ei.dx + 0.4, ei.dy - 0.8)..lineTo(ei.dx + 1.2, ei.dy)..lineTo(ei.dx - 1.2, ei.dy)..lineTo(ei.dx - 0.4, ei.dy - 0.8)..close(), Paint()..color = const Color(0xFF4F7FA0))
      ..drawOval(Rect.fromCenter(center: ei + const Offset(0, -3.2), width: 2.5, height: 3.3), Paint()..color = const Color(0xFFF3DCC0));
    schein(c, ei + const Offset(0, -3), 6, const Color(0xFFFFF0C4), 0.5);
    for (final (i, dx) in tassen.indexed) {
      final voll = ((p - i * 0.55) / 0.42).clamp(0.0, 1.0);
      if (traegt < 0.3) Haus.tasse(c, Offset(m + dx, -12.2), const Color(0xFFF7F1E2), dampf: voll, zeit: t);
      // Der Strahl aus der Tülle.
      if (giesst > 0.6 && (i == 0) == (p < 0.5)) {
        c.drawPath(Path()..moveTo(m + dx + 1.2, -18.4)..quadraticBezierTo(m + dx + 1.8, -16.6, m + dx + 0.6, -14.6), strich(const Color(0xFFB0682C), 0.7));
      }
    }
    _morgenlicht(c, b, m + 24, 22, 1, oben: -20);
    c.restore();
  }

  // ------------------------------------------------------------------ Vier von sechs

  void _maleFenster(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, auf = a.anteil(_fenster), da = sanft(a.fertigHer(_fenster), 0, 1.4), r = Rect.fromLTRB(m - 10, -47, m + 22, -11.4);
    Villa.raum(c, b, m, ton: const Color(0xFF7A2E3A), hell: 0.62 + 0.25 * auf, taefel: 9);
    if (b.breit > 100) {
      for (final dx in const [-62.0, 68.0]) {
        Villa.fenster(c, Rect.fromLTRB(m + dx - 11, -46, m + dx + 11, -14), (c, r) => Villa.flut(c, r, t));
      }
      Villa.ahne(c, Offset(m - 34, -36), 1, hell: 0.8, g: 1.2);
    }
    Villa.fenster(c, r, (c, r) {
      Villa.flut(c, r, t, frei: 4, pegel: 0.72);
      // Der Morgen ist frisch gewaschen, zwei Möwen haben ihn schon entdeckt.
      for (var i = 0; i < 2; i++) {
        final x = r.left + (t * 3.4 + i * 9) % (r.width + 12) - 6, y = r.top + 6 + 4 * i + 1.4 * math.sin(t * 1.3 + i), f = 1.1 * math.sin(t * 6 + i);
        c.drawPath(Path()..moveTo(x - 2, y - f)..quadraticBezierTo(x - 0.8, y - 0.8, x, y)..quadraticBezierTo(x + 0.8, y - 0.8, x + 2, y - f), strich(Colors.white, 0.5));
      }
      // Eine Ente zählt mit.
      final e = Offset(r.left + 5 + 1.8 * math.sin(t * 0.4), r.top + r.height * 0.8 + 0.2 * math.sin(t * 2));
      c
        ..drawOval(Rect.fromCenter(center: e, width: 4, height: 1.8), Paint()..color = const Color(0xFF7A5A40))
        ..drawCircle(e + const Offset(1.7, -1.4), 0.8, Paint()..color = const Color(0xFF2F6A4A))
        ..drawPath(Path()..moveTo(e.dx + 2.3, e.dy - 1.6)..lineTo(e.dx + 3.6, e.dy - 1.2)..lineTo(e.dx + 2.3, e.dy - 1)..close(), Paint()..color = const Color(0xFFE8A83A));
    }, auf: auf);
    _morgenlicht(c, b, m - 10, 32, 0.6 + 0.8 * auf, oben: -11.4);
    // Wind: Die Luft kommt herein und bringt den Mantel in Bewegung.
    for (var i = 0; i < 4; i++) {
      final h = (t * 0.32 + i / 4) % 1, y = -20.0 + 4 * i, x = r.left - 2 - 34 * h, w = math.sin(h * math.pi) * auf;
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x - 3, y - 1.4, x - 6, y)..quadraticBezierTo(x - 9, y + 1.4, x - 12, y), strich(Colors.white.withValues(alpha: 0.5 * w), 0.45));
    }
    c
      ..save()
      ..translate(m - 14 - 1.6 * da, 1.4);
    _du.male(c, weg: 0, tempo: 0.24 * da * (0.5 + 0.5 * math.sin(t * 2.4)), licht: 1, zeit: t, beugt: 0.12 - 0.17 * da, nickt: -0.1 * da, hand: Offset.lerp(Offset(7.6, -13.6 - 8.6 * auf), const Offset(3, -11), da), andere: Offset.lerp(Offset(7, -13 - 8.6 * auf), const Offset(-2.4, -11), da), augenZu: da > 0.8 && a.fertigHer(_fenster) < 2.6);
    c.restore();
  }

  // ------------------------------------------------------------------ Die halbe Wahrheit

  void _maleHalb(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.25 : 1), m = b.breit / 2, t = a.zeit, da = a.her(_halb), nick = stoss(a.fertigHer(_halb), 0.7), zurueck = stoss(a.fertigHer(_halb) - 0.8, 0.8), leichter = sanft(a.fertigHer(_halb), 0.8, 2);
    Villa.raum(c, b, m, hell: 0.72);
    Villa.ahne(c, Offset(m - 38, -38), 0, hell: 0.7, g: 1.2);
    Villa.standuhr(c, Offset(m - 24, 0), 7, pendel: math.sin(t * 2.6), hell: 0.75);
    Villa.tuer(c, Offset(m + 34, 0), auf: 0.8, hell: 0.8, breit: 18, drin: (c, r) => Villa.flut(c, Rect.fromLTRB(r.left, r.top, r.right, r.bottom + 10), t));
    Villa.teppichlaeufer(c, m - 22, m + 28, const Color(0xFF8A2F3A), hell: 0.7);
    // Die andere Hälfte seiner Sprechblase: Sie liegt ihm als Stein auf dem Rücken.
    final sx = m + 12.0, schwer = Offset(sx + 5.6, -22.6 - 0.8 * leichter + 0.25 * math.sin(t * 1.6));
    Villa.silasOhneKappe.male(
      c,
      Offset(sx, 1),
      zeit: t,
      links: true,
      beugt: 0.2 - 0.06 * leichter + 0.02 * math.sin(t * 1.6),
      nickt: 0.18 + 0.24 * zurueck - 0.1 * leichter,
      hand: Offset(4.4 + 0.5 * math.sin(t * 2.2), -11.6 + 0.4 * math.cos(t * 2.2)),
      andere: Offset(5.6 - 0.5 * math.sin(t * 2.2), -11.2 - 0.4 * math.cos(t * 2.2)),
      inDerHand: (c) => c
        ..save()
        ..rotate(t * 2.2 % (2 * math.pi))
        ..drawOval(const Rect.fromLTRB(-2.6, -1.8, 2.6, 1.8), Paint()..color = const Color(0xFF3A472A))
        ..drawLine(const Offset(1.6, -1.6), const Offset(3.4, -0.6), strich(const Color(0xFF2A331F), 0.8))
        ..restore(),
    );
    Path haelfte(bool erste) {
      final p = Path();
      if (erste) {
        p
          ..moveTo(0, -5)
          ..lineTo(-9, -5)
          ..quadraticBezierTo(-11, -5, -11, -3)
          ..lineTo(-11, 3)
          ..quadraticBezierTo(-11, 5, -9, 5)
          ..lineTo(0.4, 5);
      } else {
        p
          ..moveTo(0, -5)
          ..lineTo(9, -5)
          ..quadraticBezierTo(11, -5, 11, -3)
          ..lineTo(11, 3)
          ..quadraticBezierTo(11, 5, 9, 5)
          ..lineTo(0.4, 5);
      }
      return p
        ..lineTo(-0.9, 2.6)
        ..lineTo(1.2, 0.6)
        ..lineTo(-0.8, -1.4)
        ..lineTo(0.9, -3.2)
        ..close();
    }

    c
      ..save()
      ..translate(schwer.dx, schwer.dy)
      ..rotate(0.34 + 0.015 * math.sin(t * 1.6))
      ..drawPath(haelfte(false).shift(const Offset(-3, 0)), Paint()..color = const Color(0xFF7D7A80))
      ..drawPath(haelfte(false).shift(const Offset(-3, -0.6)), Paint()..color = const Color(0xFFA5A1A6))
      ..restore();
    // Kiesel rieseln herunter.
    for (var i = 0; i < 3; i++) {
      final h = (t * 0.5 + i / 3) % 1;
      c.drawCircle(Offset(schwer.dx + 2 + 2.4 * i, schwer.dy + 5 + 18 * h * h), 0.35, Paint()..color = const Color(0xFFA5A1A6).withValues(alpha: 1 - h));
    }
    // Die erste Hälfte schwebt leicht vor ihm.
    final auf = sanft(da, 0.4, 0.8), o = Offset(m + 1.4, -34 + 0.5 * math.sin(t * 1.4));
    if (auf > 0.01) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(auf)
        ..drawPath(haelfte(true), Paint()..color = const Color(0xFFF7F0DF))
        ..drawPath(Path()..moveTo(-3, 4.8)..lineTo(-0.4, 4.8)..lineTo(4.4, 9)..close(), Paint()..color = const Color(0xFFF7F0DF));
      for (final (y, w) in const [(-2.4, 7.2), (0.0, 7.6), (2.4, 6.2)]) {
        final p = Path()..moveTo(-9, y);
        for (var x = 0.0; x <= w; x += 0.6) {
          p.lineTo(-9 + x, y + 0.45 * math.sin(x * 3.1 + y));
        }
        c.drawPath(p, strich(Villa.tinte, 0.45));
      }
      c.restore();
    }
    c
      ..save()
      ..translate(m - 11, 1.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.32 * nick, beugt: 0.04);
    c.restore();
    _morgenlicht(c, b, m + 27, 15, 1, oben: 0);
    c.restore();
  }
}
