import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, zwei Uhr: neunzehn Löffel, ein Gastgeber ohne Hunger und ein Spaziergang, bei dem man nie allein ist.
class AnkunftLinsensuppe extends Ankunftsbild {
  AnkunftLinsensuppe(super.look);

  static const _gastgeber = 1, _kamin = 2;

  @override
  List<String> get atmo => const ['atmo_saal', 'atmo_saal', 'atmo_saalstill'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, klang: () => Klang.instanz.einmal('szene_neunzehnloeffel', laut: 0.7), tat: Tat.tippen((l) => l.ankunft_sk4_loeffeln, Icons.soup_kitchen_outlined, mal: 5, ab: 0.8, pause: 0.3, klang: (n) => Klang.instanz.spiele(n.isEven ? 'butler_loeffel' : 'tisch_besteck', varianten: n.isEven ? 1 : 3, laut: 0.5, tonhoehe: 0.94 + 0.04 * n))),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sk4_anbieten, Icons.restaurant_rounded, mal: 3, ab: 1, pause: 1.3, klang: (n) => Klang.instanz.spiele(const ['hand_topfdeckel', 'hand_tuch', 'eigen_raeusper'][(n - 1).clamp(0, 2)], varianten: 1, laut: 0.45, nach: const Duration(milliseconds: 450)))),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sk4_kamin, Icons.fireplace_outlined, dauer: 4, weg: 0.9, ab: 0.8, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.5);
      if (n % 5 == 3) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.35, tonhoehe: 1.12);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _gastgeber:
        _maleGastgeber(c, b, a);
      case _kamin:
        _maleKamin(c, b, a);
      default:
        _maleSuppe(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _schuessel(Canvas c, Offset o, {double voll = 1}) {
    c
      ..drawPath(Path()..moveTo(o.dx - 3.2, o.dy - 2.4)..quadraticBezierTo(o.dx - 2.6, o.dy, o.dx, o.dy)..quadraticBezierTo(o.dx + 2.6, o.dy, o.dx + 3.2, o.dy - 2.4)..close(), Paint()..color = const Color(0xFF3F9CB0))
      ..drawOval(Rect.fromCenter(center: o - const Offset(0, 2.4), width: 6.4, height: 1.2), Paint()..color = const Color(0xFFF7FBFC));
    if (voll > 0) c.drawOval(Rect.fromCenter(center: o - const Offset(0, 2.35), width: 5.2 * voll, height: 0.8 * voll), Paint()..color = const Color(0xFFD98A34));
  }

  static void _loeffel(Canvas c, {bool suppe = true}) {
    c
      ..drawLine(const Offset(-1.6, 1.2), const Offset(2, -0.4), strich(const Color(0xFFC9D3DC), 0.6))
      ..drawOval(const Rect.fromLTRB(1.6, -1.2, 3.8, 0.2), Paint()..color = const Color(0xFFC9D3DC));
    if (suppe) c.drawOval(const Rect.fromLTRB(1.9, -1.2, 3.5, -0.3), Paint()..color = const Color(0xFFD98A34));
  }

  // ------------------------------------------------------------------ Neunzehn Löffel

  void _maleSuppe(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.92), m = b.breit / 2, t = a.zeit, n = a.mal, iss = n > 0 ? stoss(a.seit, 0.7) : 0.0;
    Keller.raum(c, b, m, t);
    final reihe = [Keller.kaan, Keller.leyla, Keller.murat, null, Keller.aylin, Keller.tim, Keller.selin], d = weit ? 17.0 : 12.5, l = m - 3.5 * d - 4, r = m + 3.5 * d + 4;
    Keller.bank(c, l + 2, r - 2, y: 0.4);
    for (final (i, wer) in reihe.indexed) {
      final x = m + (i - 3) * d, links = i > 3, takt = stoss((t * 0.8 + i * 0.37) % 1.6, 0.8), h = Offset(5.4 - 1.6 * takt, -15 - 7.4 * takt);
      if (wer == null) {
        c
          ..save()
          ..translate(x, 0.6);
        _du.sitze(c, licht: 1, zeit: t, nickt: 0.05 + 0.1 * iss, hand: Offset(5.4 - 1.6 * iss, -15 - 7.4 * iss), inDerHand: _loeffel);
        c.restore();
      } else {
        wer.sitze(c, Offset(x, 0.6), zeit: t + i, links: links, nickt: 0.05 + 0.1 * takt, hand: h, inDerHand: _loeffel);
      }
    }
    Keller.tafel(c, l, r, y: 5);
    for (var i = 0; i < 7; i++) {
      final x = m + (i - 3) * d + (i > 3 ? -5.4 : 5.4);
      _schuessel(c, Offset(x, -6.2), voll: i == 3 ? 1 - 0.17 * n : 0.9);
      // Kling. Jeder Löffel ein kleiner Ton.
      final kling = i == 3 ? (n > 0 ? 1 - sanft(a.seit, 0, 0.5) : 0.0) : 1 - ((t * 0.8 + i * 0.37) % 1.6) / 0.5;
      if (kling > 0) {
        for (final w in const [-0.6, 0.0, 0.6]) {
          final o = Offset(x, -9.4);
          c.drawLine(o + Offset(math.sin(w), -math.cos(w)) * (2 + 2 * (1 - kling)), o + Offset(math.sin(w), -math.cos(w)) * (3.4 + 2 * (1 - kling)), strich(Keller.warm.withValues(alpha: kling.clamp(0.0, 1.0)), 0.45));
        }
      }
    }
    if (weit) Keller.topf(c, Offset(r - 6, -6.4), t, g: 0.9);
    c.restore();
  }

  // ------------------------------------------------------------------ Nur Ahmet isst nicht

  void _maleGastgeber(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.32 : 1.02), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, reicht = n > 0 ? stoss(da, 1.2) : 0.0;
    Keller.raum(c, b, m + 6, t);
    Keller.tafel(c, m - (weit ? 26 : 22), m + (weit ? 34 : 24), y: 1.6);
    Keller.topf(c, Offset(m + (weit ? 24 : 17), -9.8), t, g: 0.95);
    _schuessel(c, Offset(m - 4, -9.8), voll: n == 1 ? 0.6 + 0.4 * sanft(da, 0.5, 1) : 0.9);
    // Du hältst ihm einen Löffel hin. Er hat jedes Mal gerade etwas anderes zu tun.
    final f = n == 0 ? 0.0 : sanft(da, 0.35, 0.7);
    Offset hand = const Offset(4, -14.4), andere = const Offset(3, -13.6);
    void Function(Canvas)? was;
    if (n == 1) {
      hand = Offset.lerp(hand, Offset(9 - 3 * math.sin(da * 3).abs(), -17 - 3 * math.sin(da * 3).abs()), f)!;
      was = (c) => c
        ..drawLine(const Offset(0, 0), const Offset(4.6, 2.4), strich(const Color(0xFFB9C4CC), 0.8))
        ..drawOval(const Rect.fromLTRB(3.4, 1.6, 7, 4), Paint()..color = const Color(0xFF8E9AA6))
        ..drawOval(const Rect.fromLTRB(3.8, 1.5, 6.6, 2.6), Paint()..color = const Color(0xFFD98A34));
    } else if (n == 2) {
      hand = Offset.lerp(hand, Offset(6.6 + 2.6 * math.sin(da * 8), -12.4), f)!;
      was = (c) => c
        ..drawRRect(RRect.fromLTRBR(-2.4, -0.6, 2.8, 1.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF1F6F8))
        ..drawLine(const Offset(-2, 0.4), const Offset(2.4, 0.4), strich(const Color(0xFFD6437F), 0.5));
    } else if (n >= 3) {
      hand = Offset.lerp(hand, Offset(6.4, -21.4 + 0.5 * math.sin(da * 6)), f)!;
      was = (c) => c
        ..drawOval(const Rect.fromLTRB(-1.4, -1.3, 1.4, 1.3), Paint()..color = const Color(0xFFD9AA83))
        ..drawLine(const Offset(0.2, -0.8), const Offset(0.5, -3), strich(const Color(0xFFD9AA83), 1.1));
      if (f > 0.5) {
        for (var i = 0; i < 3; i++) {
          final z = (t * 0.6 + i / 3) % 1, o = Offset(m + 2 - 5 * i.toDouble(), -29 - 7 * z);
          final st = Path();
          for (var k = 0; k < 10; k++) {
            final r = k.isEven ? 1.7 : 0.75, w = k * math.pi / 5 - math.pi / 2;
            k == 0 ? st.moveTo(o.dx + r * math.cos(w), o.dy + r * math.sin(w)) : st.lineTo(o.dx + r * math.cos(w), o.dy + r * math.sin(w));
          }
          c.drawPath(st..close(), Paint()..color = Keller.warm.withValues(alpha: math.sin(z * math.pi)));
        }
      }
    }
    Keller.ahmet.male(c, Offset(m + 9, 2.8), zeit: t, links: true, nickt: n >= 3 ? 0.1 * math.sin(da * 5) * f : 0.02, beugt: n == 2 ? 0.14 * f : 0.02, hand: hand, andere: andere, inDerHand: was, amKopf: (c) => c
      ..drawCircle(const Offset(1.5, -0.2), 0.95, strich(const Color(0xFF14121A), 0.3))
      ..drawLine(const Offset(0.5, -0.3), const Offset(-1.6, -0.4), strich(const Color(0xFF14121A), 0.3)));
    c
      ..save()
      ..translate(m - (weit ? 17 : 14.4), 3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.06 * reicht, hand: Offset.lerp(const Offset(3.6, -14.4), const Offset(9.4, -19), reicht), andere: const Offset(1.4, -11.8), inDerHand: _loeffel);
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Geht jemand zum Kamin, geht er mit

  void _maleKamin(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.96), m = b.breit / 2, t = a.zeit, p = a.anteil(_kamin), kx = m + (weit ? 34 : 17), f = a.fertigHer(_kamin);
    Keller.raum(c, b, kx, t, an: 0.86);
    Keller.kamin(c, kx, t, glut: 0.9);
    final von = weit ? m - 50 : m - 23, bis = kx - (weit ? 31 : 25), x = von + (bis - von) * p, geht = p > 0.02 && p < 0.98 ? 1.0 : 0.0;
    // Er ist immer genau zwei Schritte näher am Feuer als du.
    Keller.ahmet.male(c, Offset(x + 13.4, 1.6), zeit: t, weg: x + 5, tempo: geht, links: f > 0.3 || p == 0, nickt: 0.04, hand: geht > 0 ? null : const Offset(4, -13.4), andere: geht > 0 ? null : const Offset(3.4, -13), amKopf: (c) => c
      ..drawCircle(const Offset(1.5, -0.2), 0.95, strich(const Color(0xFF14121A), 0.3))
      ..drawLine(const Offset(0.5, -0.3), const Offset(-1.6, -0.4), strich(const Color(0xFF14121A), 0.3)));
    c
      ..save()
      ..translate(x, 3.4);
    _du.male(c, weg: x, tempo: geht, licht: 1, zeit: t, nickt: 0.02);
    c.restore();
    // Fußspuren im Staub, immer zu zweit.
    for (var i = 0; i < 12; i++) {
      final fx = von + (bis - von) * i / 12;
      if (fx > x - 3) break;
      c
        ..drawOval(Rect.fromCenter(center: Offset(fx, 4.6 + (i.isEven ? 0 : 1)), width: 2.4, height: 0.8), Paint()..color = const Color(0x44200F18))
        ..drawOval(Rect.fromCenter(center: Offset(fx + 7, 2.4 + (i.isEven ? 0 : 0.8)), width: 2.2, height: 0.7), Paint()..color = const Color(0x44200F18));
    }
    c.restore();
  }
}
