import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, Viertel nach sieben: ein Himmel aus Zuckerguss, siebzehn Nachrichten für alle und eine, die lange unterwegs war.
class AnkunftZuckerguss extends Ankunftsbild {
  AnkunftZuckerguss(super.look);

  static const _kreis = 1, _pling = 2, _lies = 3;

  @override
  List<String> get atmo => const ['atmo_schneemorgen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.halten((l) => l.ankunft_sk9_durchatmen, Icons.air_rounded, dauer: 4.4, ab: 0.6, klang: (n) {
      if (n == 1) Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.35, tonhoehe: 1.1);
      if (n == 9) Klang.instanz.spiele('vogel_entwischt', varianten: 1, laut: 0.3);
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, klang: () => Klang.instanz.einmal('szene_nachrichtenflut', laut: 0.6), tat: Tat.tippen((l) => l.ankunft_sk9_mitlesen, Icons.mark_chat_unread_outlined, mal: 4, ab: 1, pause: 0.5, klang: (n) {
      for (var i = 0; i < (n == 4 ? 1 : 3); i++) {
        Klang.instanz.spiele('tisch_glocke', varianten: 1, laut: 0.25, tonhoehe: 1.2 + 0.1 * ((n * 3 + i) % 5), nach: Duration(milliseconds: 110 * i), spuerbar: false);
      }
    })),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, klang: () => Klang.instanz.spiele('tisch_glocke', varianten: 1, laut: 0.45, tonhoehe: 1.5, nach: const Duration(milliseconds: 500)), tat: Tat.tippen((l) => l.ankunft_sk9_naeher, Icons.directions_walk_rounded, mal: 2, ab: 2.4, pause: 0.6, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 4, laut: 0.6))),
    Augenblick(zeile: 3, nach: 2.8, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sk9_nehmen, Icons.smartphone_rounded, richtung: AxisDirection.left, dauer: 2, weg: 0.5, ab: 1.6, klang: (n) {
      if (n == 19) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.4);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: true);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _kreis:
        _maleKreis(c, b, a);
      case _pling:
        _malePling(c, b, a);
      case _lies:
        _maleLies(c, b, a);
      default:
        _maleHimmel(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _himmel(Canvas c, Buehne b, double rosa) => verlauf(c, Rect.fromLTRB(-4, -b.hoch - 4, b.breit + 4, 2), [mische(const Color(0xFF2A3266), const Color(0xFF9AA8E0), rosa), mische(const Color(0xFF5A5A92), const Color(0xFFFFA8C4), rosa), mische(const Color(0xFF8E7AA6), const Color(0xFFFFE0C0), rosa)]);

  static void _schnee(Canvas c, Buehne b, double t) {
    verlauf(c, Rect.fromLTRB(-4, 0, b.breit + 4, b.tief + 4), const [Color(0xFFFFF0F2), Color(0xFFD9CCE6), Color(0xFFA89CC4)]);
    for (var i = 0; i < 26; i++) {
      final an = 0.5 + 0.5 * math.sin(t * 2 + i * 1.7);
      c.drawCircle(Offset(b.breit * wuerfel(i), 1.5 + (b.tief - 2) * wuerfel(i + 40)), 0.3, Paint()..color = Colors.white.withValues(alpha: an));
    }
  }

  // ------------------------------------------------------------------ Rosa wie der Zuckerguss

  void _maleHimmel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.02 : 0.86), m = b.breit / 2, t = a.zeit, p = a.anteil(0), rosa = 0.3 + 0.7 * sanft(p, 0, 1), sx = m + (weit ? 22 : 9);
    _himmel(c, b, rosa);
    schein(c, Offset(sx - 34, -12), 46, const Color(0xFFFFF0C8), 0.85 * rosa);
    for (var i = 0; i < 4; i++) {
      final x = m - 60 + 38.0 * i + 1.5 * t, y = -40 - 5 * wuerfel(i + 7);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 8, y - 4, x + 15, y - 1)..quadraticBezierTo(x + 22, y - 3, x + 27, y + 0.6)..quadraticBezierTo(x + 13, y + 2.4, x, y)..close(), Paint()..color = Colors.white.withValues(alpha: 0.35));
    }
    // Der Schlossberg, und oben drauf etwas, das nach Geburtstag aussieht.
    c
      ..drawPath(Path()..moveTo(-4, 2)..quadraticBezierTo(sx - 60, -1, sx - 36, -10)..quadraticBezierTo(sx, -15, sx + 36, -10)..quadraticBezierTo(sx + 60, -2, b.breit + 4, 1)..close(), Paint()..color = mische(const Color(0xFF8A88B4), const Color(0xFFF6DCE6), rosa))
      ..save();
    Keller.schloss(c, Offset(sx, -11), g: weit ? 0.92 : 0.86, guss: 0.25 + 0.95 * p, rosa: rosa);
    c.restore();
    _schnee(c, b, t);
    for (final (x, g) in [(m - (weit ? 72.0 : 27), 1.1), (m + (weit ? 70.0 : 33), 0.9)]) {
      for (var k = 0; k < 3; k++) {
        final w = (9 - 2.4 * k) * g, y = 1 - 6.4 * k * g;
        c
          ..drawPath(Path()..moveTo(x - w, y)..lineTo(x, y - 11 * g)..lineTo(x + w, y)..close(), Paint()..color = const Color(0xFF4A6A74))
          ..drawPath(Path()..moveTo(x - w * 0.45, y - 6 * g)..lineTo(x, y - 11 * g)..lineTo(x + w * 0.45, y - 6 * g)..quadraticBezierTo(x, y - 4.6 * g, x - w * 0.45, y - 6 * g)..close(), Paint()..color = const Color(0xFFFFF0F2));
      }
    }
    // Einatmen. Und die Wolke, die wieder herauskommt.
    final ein = stoss(p * 2.2, 1), aus = sanft(p, 0.5, 0.62);
    c
      ..save()
      ..translate(m - (weit ? 40 : 17), 5)
      ..scale(1.12);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.12 - 0.14 * ein, beugt: -0.05 * ein, augenZu: ein > 0.4, hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
    if (aus > 0) {
      for (var i = 0; i < 6; i++) {
        final z = ((p - 0.5) * 2 + (a.fertigHer(0) > 0 ? a.fertigHer(0) * 0.4 : 0) - i * 0.06).clamp(0.0, 1.0);
        if (z <= 0) continue;
        c.drawCircle(Offset(4 + 12 * z + 1.4 * (i % 2), -23.4 - 5 * z - 1.2 * i), 1 + 2.8 * z, Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - z)));
      }
    }
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Was die Welt ihnen geschrieben hat

  void _maleKreis(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.9), m = b.breit / 2, t = a.zeit, n = a.mal;
    _himmel(c, b, 1);
    c.drawPath(Path()..moveTo(-4, 2)..quadraticBezierTo(m, -9, b.breit + 4, 1)..close(), Paint()..color = const Color(0xFFF6DCE6));
    Keller.schloss(c, Offset(m + (weit ? 44 : 15), -4), g: 0.42);
    _schnee(c, b, t);
    // Zwei Reihen: die hinteren schauen her, die vorderen zeigen den Rücken und den Hut.
    final hinten = [Keller.baran, Keller.johanna, Keller.serkan, Keller.leyla, Keller.murat, Keller.dilara, Keller.tim, Keller.emine], vorn = [Keller.selin, Keller.can, Keller.aylin, Keller.kaan, Keller.zeynep], d = weit ? 11.5 : 7.4;
    void handy(Canvas c) {
      c
        ..drawRRect(RRect.fromLTRBR(-0.8, -2.2, 1, 1.4, const Radius.circular(0.3)), Paint()..color = const Color(0xFF17141C))
        ..drawRect(const Rect.fromLTRB(-1.1, -1.9, -0.7, 1.1), Paint()..color = const Color(0xFFBFE6FF));
    }

    for (final (i, wer) in hinten.indexed) {
      wer.male(c, Offset(m + (i - 3.5) * d, 1.2 + 1.6 * math.cos((i - 3.5) * 0.5)), zeit: t + i, links: i > 3, nickt: 0.2, hand: const Offset(5.6, -17), andere: const Offset(4.6, -15), inDerHand: handy);
    }
    for (final (i, wer) in vorn.indexed) {
      wer.male(c, Offset(m + (i - 2) * d * 1.5, 8 - 1.2 * (i - 2).abs()), zeit: t + i * 2, links: i > 2, nickt: 0.2, hand: const Offset(5.6, -17), andere: const Offset(4.6, -15), inDerHand: handy);
    }
    // Zwölf Glückwünsche, vier Rabatte und eine Mütze.
    for (var i = 0; i < 17; i++) {
      final runde = i < 4 ? 1 : i < 8 ? 2 : i < 12 ? 3 : 4, art = i < 12 ? 0 : i < 16 ? 1 : 2, da = runde < n ? 9.0 : runde == n ? a.seit - 0.07 * (i % 4) - (art == 2 ? 0.4 : 0) : -1.0;
      if (da <= 0) continue;
      final auf = Curves.easeOutBack.transform((da / 0.35).clamp(0.0, 1.0)), spalte = i == 16 ? 0.0 : (i % 8 - 3.5), o = i == 16 ? Offset(m, -47) : Offset(m + spalte * d * (i < 8 ? 1 : 1.02) + (i < 8 ? 0 : d * 0.3), (i < 8 ? -31.0 : -38.6) + 0.5 * math.sin(t * 1.7 + i));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(auf * (i == 16 ? 1.5 : (weit ? 1.05 : 0.86)))
        ..drawPath(Path()..addRRect(RRect.fromLTRBR(-3, -3, 3, 2.6, const Radius.circular(1.5)))..addPath(Path()..moveTo(-1, 2.2)..lineTo(-0.4, 4.4)..lineTo(1, 2.2)..close(), Offset.zero), Paint()..color = art == 2 ? const Color(0xFFFFF3C0) : Colors.white);
      switch (art) {
        case 0:
          c
            ..drawRRect(RRect.fromLTRBR(-1.8, -0.4, 1.8, 1.6, const Radius.circular(0.4)), Paint()..color = const Color(0xFFD6437F))
            ..drawRect(const Rect.fromLTRB(-1.8, -0.4, 1.8, 0.3), Paint()..color = const Color(0xFFFFB4CE))
            ..drawLine(const Offset(0, -0.4), const Offset(0, -1.6), strich(const Color(0xFF5CC8F0), 0.4))
            ..drawCircle(const Offset(0, -2), 0.4, Paint()..color = const Color(0xFFFFB03C));
        case 1:
          c
            ..drawLine(const Offset(-1.3, 1.2), const Offset(1.3, -1.6), strich(const Color(0xFF2F9C64), 0.6))
            ..drawCircle(const Offset(-1.1, -1), 0.7, strich(const Color(0xFF2F9C64), 0.5))
            ..drawCircle(const Offset(1.1, 0.6), 0.7, strich(const Color(0xFF2F9C64), 0.5));
        default:
          c
            ..drawPath(Path()..moveTo(-1.8, 0.6)..quadraticBezierTo(-1.8, -1.8, 0, -1.8)..quadraticBezierTo(1.8, -1.8, 1.8, 0.6)..close(), Paint()..color = const Color(0xFFC8323A))
            ..drawRRect(RRect.fromLTRBR(-2.1, 0.3, 2.1, 1.4, const Radius.circular(0.5)), Paint()..color = const Color(0xFFFFF0F2))
            ..drawCircle(const Offset(0, -2), 0.6, Paint()..color = const Color(0xFFFFF0F2));
      }
      c.restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Pling

  static void _leuchtet(Canvas c, double an, {double glanz = 0.7}) {
    schein(c, Offset.zero, 6, const Color(0xFFBFE6FF), glanz * an);
    c
      ..drawRRect(RRect.fromLTRBR(-1.2, -2.8, 1.4, 1.8, const Radius.circular(0.4)), Paint()..color = const Color(0xFF17141C))
      ..drawRect(const Rect.fromLTRB(-0.9, -2.4, 1.1, 1.4), Paint()..color = mische(const Color(0xFF4A5868), const Color(0xFFE8F6FF), an));
  }

  void _strasse(Canvas c, Buehne b, double m, double t, bool weit) {
    _himmel(c, b, 1);
    c.drawPath(Path()..moveTo(-4, 2)..quadraticBezierTo(m, -8, b.breit + 4, 1)..close(), Paint()..color = const Color(0xFFF6DCE6));
    Keller.schloss(c, Offset(m - (weit ? 40 : 18), -4), g: 0.42);
    schein(c, Offset(m + 10, -10), 40, const Color(0xFFFFF0C8), 0.7);
    _schnee(c, b, t);
  }

  void _malePling(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.32 : 1.04), m = b.breit / 2, t = a.zeit, da = a.her(_pling), n = a.mal;
    _strasse(c, b, m, t, weit);
    final sieht = sanft(da, 0.7, 1.1), reicht = sanft(da, 1.9, 2.5), fx = m + (weit ? 12 : 10);
    Keller.fatma.male(c, Offset(fx, 2), zeit: t, links: true, nickt: 0.24 * sieht * (1 - reicht), hand: Offset.lerp(Offset.lerp(const Offset(3, -12.6), const Offset(4.6, -17.6), sieht), const Offset(9.4, -20), reicht), andere: Offset.lerp(const Offset(2, -12.4), const Offset(4, -16), sieht * (1 - reicht)), inDerHand: (c) => _leuchtet(c, sanft(da, 0.45, 0.6)));
    // Pling.
    final pl = da - 0.5;
    if (pl > 0 && pl < 1.4) {
      final o = Offset(fx - 3.4 - 1.4 * sieht, -14.6 - 3 * sieht);
      for (var i = 0; i < 7; i++) {
        final w = -math.pi * (0.1 + 0.8 * i / 6), r = 5 + 7 * sanft(pl, 0, 0.6);
        c.drawLine(o + Offset(math.cos(w), math.sin(w)) * r, o + Offset(math.cos(w), math.sin(w)) * (r + 2.4), strich(const Color(0xFFD6437F).withValues(alpha: 1 - sanft(pl, 0.6, 1.4)), 0.6));
      }
    }
    final geht = n == 0 ? 0.0 : (n - 1 + sanft(a.seit, 0, 0.5)) / 2, x = m - (weit ? 24 : 21) + (weit ? 10 : 8.6) * geht;
    c
      ..save()
      ..translate(x, 3);
    _du.male(c, weg: x, tempo: n > 0 && a.seit < 0.5 ? 0.7 : 0, licht: 1, zeit: t, nickt: 0.04, hand: n > 0 && a.seit < 0.5 ? null : const Offset(2, -12), andere: n > 0 && a.seit < 0.5 ? null : const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Lies du

  void _maleLies(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.5 : 1.16), m = b.breit / 2, t = a.zeit, da = a.her(_lies), p = a.anteil(_lies), f = a.fertigHer(_lies), fx = m + (weit ? 11 : 9.6), dx = m - (weit ? 11 : 9.6), liest = sanft(f, 0, 0.5);
    _strasse(c, b, m, t, weit);
    blase(c, Offset(fx - 4, -29.4), zitat(3), sanft(da, 0.4, 0.7) * (f < 0 ? 1 : 1 - sanft(f, 0.4, 0.8)), gross: 3.8, links: !weit ? true : false);
    final bei = Offset(m + 1.2 - 5.4 * p, -18.4 + 0.6 * math.sin(p * math.pi));
    Keller.fatma.male(c, Offset(fx, 2), zeit: t, links: true, nickt: 0.04 + 0.1 * liest, hand: Offset.lerp(const Offset(9.4, -20), const Offset(4.4, -17), sanft(p, 0.7, 1) * 0.6 + 0.4 * liest), andere: Offset.lerp(const Offset(2, -12.4), const Offset(4, -16.6), liest));
    c
      ..save()
      ..translate(dx, 3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.04 + 0.2 * liest, hand: Offset.lerp(Offset.lerp(const Offset(2, -12), Offset(math.min(9.4, bei.dx - dx), -20.6), sanft(p, 0, 0.25))!, const Offset(5.2, -17.4), liest), andere: Offset.lerp(const Offset(1.4, -11.8), const Offset(4.6, -16), liest));
    c.restore();
    final o = Offset.lerp(bei, Offset(dx + 5.8, -15.6), liest)!;
    c
      ..save()
      ..translate(o.dx, o.dy);
    _leuchtet(c, 1, glanz: 0.7 - 0.55 * liest);
    c.restore();
    c.restore();
  }
}
