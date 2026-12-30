import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, Viertel vor zwei: eine Jukebox gegen den Wind, zwei Namen auf einer Serviette und eine Kasse, die auch beim
/// dritten Mal nicht mehr wird.
class AnkunftEineStrophe extends Ankunftsbild {
  AnkunftEineStrophe(super.look);

  static const _serviette = 1, _kasse = 2;

  @override
  List<String> get atmo => const ['atmo_hurrikan', 'atmo_neon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, tat: Tat.tippen((l) => l.ankunft_bp3_lied, Icons.queue_music_rounded, mal: 3, ab: 1, pause: 1.1, klang: (n) {
      Klang.instanz.spiele('muenze', varianten: 2, laut: 0.4);
      if (n < 3) Klang.instanz.spiele('taste_klavier_69', varianten: 1, laut: 0.5, tonhoehe: n == 1 ? 0.8 : 1.0, nach: const Duration(milliseconds: 260));
      if (n == 3) Klang.instanz.einmal('szene_jukeboxfalsch', laut: 0.9, nach: const Duration(milliseconds: 300));
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp3_kreis, Icons.gesture_rounded, mal: 2, ab: 3, pause: 1, klang: (_) => Klang.instanz.spiele('stift', varianten: 3, laut: 0.7))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp3_zaehlen, Icons.calculate_outlined, mal: 3, ab: 1, pause: 1.5, klang: (n) {
      if (n == 3) Klang.instanz.einmal('szene_tastenleer', laut: 0.7, nach: const Duration(milliseconds: 1700));
      for (var i = 0; i < 4; i++) {
        Klang.instanz.spiele('muenze', varianten: 2, laut: 0.35, nach: Duration(milliseconds: 160 + 260 * i));
      }
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _serviette:
        _maleServiette(c, b, a);
      case _kasse:
        _maleKasse(c, b, a);
      default:
        _maleJukebox(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Eine neue Tonart

  void _maleJukebox(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1), m = b.breit / 2 + (weit ? 4 : 5), t = a.zeit, n = a.mal, puls = n > 0 ? 1 - sanft(a.seit, 0, 1.2) : 0.0;
    Motel.diner(c, b, m, t, an: 0.8);
    Motel.fenster(c, Rect.fromLTRB(m - 40, -40, m - 24, -21), t);
    if (weit) Motel.fenster(c, Rect.fromLTRB(m + 26, -40, m + 42, -21), t);
    Motel.jukebox(c, Offset(m + 4, 1), t, lied: n, puls: puls);
    final drueckt = n > 0 ? stoss(a.seit, 0.5) : 0.0;
    c
      ..save()
      ..translate(m - 19, 2.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.1, beugt: 0.05 + 0.08 * drueckt, hand: Offset(6 + 5.4 * drueckt, -14.4 + 1 * drueckt), andere: const Offset(2, -12));
    c.restore();
    // Jede Note will nach oben. Der Wind hat andere Pläne.
    for (var i = 0; i < n; i++) {
      final alt = a.seit + (n - 1 - i) * 1.3;
      for (var k = 0; k < 3; k++) {
        final f = alt - 0.25 - 0.3 * k;
        if (f < 0 || f > 4) continue;
        final weht = 30 * sanft(f, 0.9, 3.2);
        Villa.note(c, Offset(m + 8 + 4.0 * k - weht, -34 - 7 * sanft(f, 0, 1.4) + 5 * math.sin(f * 4 + k) * sanft(f, 1, 2)), sanft(f, 0, 0.2) * (1 - sanft(f, 2.6, 4)), g: 1.25, winkel: -1.1 * sanft(f, 0.9, 2.4), paar: k == 1);
      }
    }
    // Und so sieht es aus, wenn der Wind eine Tonart findet: fünf Linien, alle schief.
    for (var i = 0; i < 5; i++) {
      final y = -33 + 2.4 * i;
      c.drawPath(glatt([for (var k = 0; k <= 12; k++) Offset(b.breit * k / 12, y + 2.6 * math.sin(k * 0.8 + t * 1.7) + 0.8 * math.sin(k * 2.1 - t * 3 + i))]), strich(const Color(0xFFBFD8EA).withValues(alpha: 0.16 + 0.1 * math.sin(t * 2 + i)), 0.35));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Zwei Namen

  void _maleServiette(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.95), m = b.breit / 2, n = a.mal, da = a.her(_serviette);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFFC0A69C));
    for (var i = 0; i < 60; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i), -b.hoch + (b.hoch + b.tief) * wuerfel(i + 70)), 0.4 + 0.5 * wuerfel(i + 9), Paint()..color = [Motel.tuerkis, Motel.rosa, Motel.gelb][i % 3].withValues(alpha: 0.35));
    }
    // Das Lied von draußen: Es liegt als Schein auf der Theke, und dann ist er weg.
    final singt = 1 - sanft(da, 1.6, 2.2);
    for (var i = 0; i < 4; i++) {
      final h = (da * 0.4 + i / 4) % 1;
      if (singt > 0.02) Villa.note(c, Offset(m - (weit ? 60 : 24) + 26 * h, -38 - 8 * math.sin(h * 3)), singt * math.sin(h * math.pi), g: 1.4);
    }
    // Die Serviette, zweimal gefaltet und an einer Ecke nass.
    c
      ..save()
      ..translate(m, -21)
      ..rotate(-0.05);
    const r = Rect.fromLTRB(-22, -19, 22, 19);
    c
      ..drawRect(r.shift(const Offset(1.2, 1.8)), Paint()..color = const Color(0x44301828))
      ..drawRect(r, Paint()..color = const Color(0xFFFBF8F2))
      ..drawPath(Path()..moveTo(22, 6)..quadraticBezierTo(12, 8, 10, 19)..lineTo(22, 19)..close(), Paint()..color = const Color(0xFFE2E6E4))
      ..drawLine(const Offset(0, -19), const Offset(0, 19), strich(const Color(0x22301828), 0.4))
      ..drawLine(const Offset(-22, 0), const Offset(22, 0), strich(const Color(0x22301828), 0.4));
    for (var i = 0; i < 22; i++) {
      c
        ..drawCircle(Offset(-21 + 2.0 * i, -18), 0.3, Paint()..color = const Color(0x22301828))
        ..drawCircle(Offset(-21 + 2.0 * i, 18), 0.3, Paint()..color = const Color(0x22301828));
    }
    const hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1);
    for (final (i, name) in const ['Viv', 'Sol'].indexed) {
      final o = [const Offset(-7, -8), const Offset(6, 7)][i];
      schreibe(c, name, o, gross: 11, farbe: const Color(0xFF2F4A7A), stil: hand);
      final wie = i < n - 1 ? 1.0 : (i == n - 1 ? sanft(a.seit, 0.1, 0.8) : 0.0);
      if (wie > 0) {
        final k = (44 * wie).round();
        c.drawPath(glatt([for (var q = 0; q <= k; q++) o + Offset((10.4 + q * 0.03) * math.cos(-2.4 + q * 0.16), (6.4 + 0.6 * math.sin(q * 0.5)) * math.sin(-2.4 + q * 0.16))]), strich(const Color(0xFFC8323A), 0.9));
      }
    }
    c.restore();
    // Deine Hand mit dem Kuli.
    final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), malt = n > 0 && a.seit < 0.9 ? sanft(a.seit, 0.1, 0.8) : 1.0;
    final mitte = [Offset(m + 20, -4), Offset(m - 7, -29), Offset(m + 6, -14)][n], w = -2.4 + 7 * malt, ruhe = Offset(m + 20, -4);
    final o = n == 0 ? ruhe : Offset.lerp(mitte + Offset(10.4 * math.cos(w), 6.4 * math.sin(w)), ruhe, n > 0 ? sanft(a.seit, 0.9, 1.3) : 1)!;
    c
      ..drawLine(o + const Offset(14, 15), o + const Offset(44, 48), strich(mantel, 12))
      ..drawLine(o + const Offset(12, 13), o + const Offset(14, 15.4), strich(Motel.creme, 10))
      ..drawOval(Rect.fromCenter(center: o + const Offset(8.4, 8.6), width: 12, height: 11), Paint()..color = haut)
      ..drawLine(o, o + const Offset(9, 2), strich(const Color(0xFFC8323A), 1.7))
      ..drawLine(o, o + const Offset(1.8, 0.4), strich(Motel.tinte, 0.8))
      ..drawLine(o + const Offset(3.6, 1.6), o + const Offset(8, 6), strich(haut, 3.2))
      ..drawLine(o + const Offset(4.6, 4.4), o + const Offset(8, 8), strich(mische(haut, Colors.black, 0.08), 3))
      ..restore();
  }

  // ------------------------------------------------------------------ Zum dritten Mal

  void _maleKasse(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.02), m = b.breit / 2 - (weit ? 6 : 0), t = a.zeit, n = a.mal, da = a.her(_kasse);
    Motel.diner(c, b, m, t, an: 0.85);
    // Sol hinter der Theke. Ihre Lippen zählen mit.
    final sx = m - (weit ? 22 : 17), zaehlt = n > 0 ? 1 - sanft(a.seit, 1.2, 1.5) : 0.0, takt = zaehlt * math.sin(a.seit * 11);
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTRB(sx - 24, -40.0 + 7 * i, sx + 8, -39.2 + 7 * i), Paint()..color = const Color(0xFFC9D3DC));
      for (var k = 0; k < 6; k++) {
        c.drawRRect(RRect.fromLTRBR(sx - 22 + 5.0 * k, -43.4 + 7 * i, sx - 18.6 + 5.0 * k, -40.0 + 7 * i, const Radius.circular(0.8)), Paint()..color = [Motel.creme, Motel.rosa, Motel.tuerkis, Motel.gelb][(i + k) % 4].withValues(alpha: 0.75));
      }
    }
    Motel.sol.male(c, Offset(sx - 6, 1), zeit: t, nickt: 0.16 + 0.04 * takt, hand: Offset(8.4 + 0.8 * takt, -16 - 0.8 * takt.abs()), andere: const Offset(6, -15.6), amKopf: (c) => c.drawLine(const Offset(2, 1.7), Offset(3.2, 1.7 + 0.5 * takt), strich(const Color(0xFF7A3A34), 0.4)));
    Motel.theke(c, sx - 60, sx + 20);
    Motel.kasse(c, Offset(sx + 13, -15.4), auf: 0.9);
    // Drei Türmchen aus Münzen. Es werden nicht mehr.
    for (var k = 0; k < 3; k++) {
      final hoch = const [7, 5, 3][k];
      for (var i = 0; i < hoch; i++) {
        final fliegt = n > 0 && a.seit < 1.3 && k == ((a.seit * 6).floor() % 3) && i == hoch - 1;
        c.drawOval(Rect.fromLTRB(sx + 0.4 + 3.2 * k - 1.3, -16.6 - 0.75 * i - (fliegt ? 1.6 : 0.0), sx + 0.4 + 3.2 * k + 1.3, -15.4 - 0.75 * i - (fliegt ? 1.6 : 0.0)), Paint()..color = i.isEven ? const Color(0xFFD7DDE4) : const Color(0xFFAAB4C0));
      }
    }
    if (n > 0) schreibe(c, '$n×', Offset(sx + 15, -32), gross: 8, farbe: Motel.gelb, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
    // Viv sitzt am Klavier. Ihre Hände liegen im Schoß.
    final kx = m + (weit ? 40 : 21);
    if (weit) {
      schein(c, Offset(kx - 4, -20), 26, Motel.rosa, 0.18);
      Motel.klavier(c, kx + 2);
    }
    c
      ..drawRRect(RRect.fromLTRBR(kx - 11, -7.6, kx - 1, -6, const Radius.circular(0.6)), Paint()..color = const Color(0xFF2B1B33))
      ..drawLine(Offset(kx - 9.6, -6), Offset(kx - 9.6, 1.6), strich(const Color(0xFF2B1B33), 1))
      ..drawLine(Offset(kx - 2.4, -6), Offset(kx - 2.4, 1.6), strich(const Color(0xFF2B1B33), 1));
    Motel.viv.sitze(c, Offset(kx - 6, 1.8), zeit: t, sitz: 7.6, nickt: 0.22, beugt: 0.04, hand: const Offset(5.6, -9.4), andere: const Offset(4.6, -9.2));
    if (!weit) Motel.klavier(c, kx + 2);
    for (var i = 0; i < 3; i++) {
      final an = sanft(da, 1 + 0.5 * i, 1.4 + 0.5 * i);
      c.drawCircle(Offset(kx - 6 + 2.6 * i, -30), 0.8 * an, Paint()..color = Motel.creme);
    }
    c.restore();
  }
}
