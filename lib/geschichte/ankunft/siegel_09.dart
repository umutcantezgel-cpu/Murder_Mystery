import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'garten.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Montag in Kairo: anderthalb Tage auf Herrn Doktor, eine helle Mauer, zwei Frauen auf einer Bank und
/// ein Brief, der immer schwerer wird.
class AnkunftUndZwarMeinen extends Ankunftsbild {
  AnkunftUndZwarMeinen(super.look);

  static const _mauer = 1, _bank = 2, _tasche = 3, _schwer = 4;

  @override
  List<String> get atmo => const ['atmo_wueste', 'atmo_kairo', 'atmo_kairo', 'atmo_kairo', 'atmo_kairo'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg9_reiten, Icons.terrain_rounded, dauer: 8, ab: 0.8, klang: (n) {
      if (n.isOdd) Klang.instanz.spiele('schritt_sand', varianten: 5, laut: 0.45, tonhoehe: 0.8);
      if (n == 3) Klang.instanz.spiele('tisch_hupe', varianten: 1, laut: 0.3);
      if (n == 15) Klang.instanz.spiele('stamm_klatscht', varianten: 1, laut: 0.35);
    })),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg9_summen, Icons.music_note_rounded, mal: 3, ab: 1.2, pause: 0.8, klang: (n) => Klang.instanz.spiele('eigen_summt', varianten: 1, laut: 0.4, tonhoehe: 0.94 + 0.08 * n))),
    Augenblick(zeile: 2, nach: 2.2, tat: Tat.tippen((l) => l.ankunft_sg9_nicken, Icons.check_rounded, mal: 2, ab: 3.4, pause: 0.6, klang: (n) => Klang.instanz.spiele('regung_stoff', varianten: 1, laut: 0.35))),
    Augenblick(zeile: 3, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg9_festhalten, Icons.favorite_outline_rounded, dauer: 3.4, ab: 0.8, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.35, tonhoehe: 0.8);
      if (n == 3) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.35);
    })),
    Augenblick(zeile: 4, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg9_tragen, Icons.fitness_center_rounded, dauer: 5, ab: 1, klang: (n) {
      if (n % 4 == 1) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.5, tonhoehe: 0.8);
      if (n == 20) Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.6, tonhoehe: 0.6);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  static final _dame = Mensch('#3A3448', '#d8c4b4', '#2A2636', kleid: true, breit: 0.92, hoch: 1.02);
  static const putz = Color(0xFFF1DDB6), putzTief = Color(0xFFD9BC8A);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _mauer || _bank:
        _maleMauer(c, b, a);
      case _tasche:
        _maleTasche(c, b, a);
      case _schwer:
        _maleSchwer(c, b, a);
      default:
        _maleRitt(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Anderthalb Tage

  static void _haus(Canvas c, double x, double w, double h, {double an = 0, bool kuppel = false, double y = 1.5}) {
    c
      ..drawRect(Rect.fromLTRB(x, y - h, x + w, y), Paint()..color = mische(const Color(0xFFF3DDB2), const Color(0xFF4A4A84), 0.6 * an))
      ..drawRect(Rect.fromLTRB(x - 0.6, y - h - 1.2, x + w + 0.6, y - h), Paint()..color = mische(const Color(0xFFE2C48E), const Color(0xFF40407A), 0.6 * an));
    if (kuppel) c.drawArc(Rect.fromLTRB(x + 1.4, y - h - w * 0.5 - 0.6, x + w - 1.4, y - h + w * 0.5 - 1.8), math.pi, math.pi, true, Paint()..color = mische(const Color(0xFF6FB3B0), const Color(0xFF34457A), 0.5 * an));
    c
      ..drawRRect(RRect.fromLTRBR(x + w * 0.2, y - h * 0.76, x + w * 0.2 + 2.6, y - h * 0.76 + 3.4, const Radius.circular(1.2)), Paint()..color = mische(const Color(0xFF8A5A40), const Color(0xFFFFD27A), an))
      ..drawRRect(RRect.fromLTRBR(x + w * 0.56, y - 6.6, x + w * 0.56 + 4, y, const Radius.circular(1.8)), Paint()..color = mische(const Color(0xFF7A4A34), const Color(0xFFE09A4A), an));
  }

  static void _palme(Canvas c, double x, double h, double t, {double y = 1.5, double n = 0}) {
    final sp = Offset(x + 1.6, y - h);
    c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x - 1.4, y - h * 0.6, sp.dx, sp.dy), strich(mische(const Color(0xFF8A5A36), const Color(0xFF2B2A5A), 0.6 * n), 1.3));
    for (var i = 0; i < 6; i++) {
      final w = -3.1 + i * 0.62 + 0.04 * math.sin(t * 1.6 + i);
      c.drawPath(Path()..moveTo(sp.dx, sp.dy)..quadraticBezierTo(sp.dx + math.cos(w) * 4, sp.dy + math.sin(w) * 5, sp.dx + math.cos(w) * 7.6, sp.dy + math.sin(w) * 3 + 2.4), strich(mische(const Color(0xFF4E8A4A), const Color(0xFF26406A), 0.6 * n), 1.3));
    }
  }

  void _maleRitt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(0), reitet = p > 0 && a.fertigHer(0) < 0, weg = 380 * p, x = m - (weit ? 18 : 6);
    // Ein halber Tag, eine Nacht, noch ein halber Tag.
    final h = p < 0.32 ? 2.0 : (p < 0.44 ? 2 - 2 * sanft(p, 0.32, 0.44) : (p < 0.74 ? 0.0 : 2 * sanft(p, 0.74, 0.86))), n = 1.0 - math.min(1.0, h);
    Wueste.weite(c, b, weg, t, h: h, mond: n, mondx: m + (weit ? 58 : 20), mondhoch: weit ? 38 : 56);
    if (h > 1) {
      final o = Offset(m + (weit ? 60 : 20), weit ? -39 : -56);
      schein(c, o, 26, const Color(0xFFFFFBE0), 0.8 * (h - 1));
      c.drawCircle(o, 5, Paint()..color = const Color(0xFFFFFDF0).withValues(alpha: h - 1));
    }
    double ort(double q) => x + 380 * q - weg * 1.0 + (weit ? 40 : 26);
    // Erstes Dorf, zweites Dorf.
    for (final (q, k) in const [(0.14, false), (0.36, true)]) {
      final o = ort(q);
      if (o > -60 && o < b.breit + 50) {
        _palme(c, o - 6, 17, t, n: n);
        _haus(c, o, 13, 12, an: n);
        _haus(c, o + 14, 16, 9, an: n, kuppel: k);
        _haus(c, o + 31, 11, 14, an: n);
        _palme(c, o + 46, 14, t + 1, n: n);
        if (k) _haus(c, o + 50, 12, 8, an: n);
      }
    }
    // Und eine Hochzeit: Lampen, ein Zeltdach, ein Paar, das tanzt.
    final ho = ort(0.64);
    if (ho > -80 && ho < b.breit + 60) {
      schein(c, Offset(ho + 10, -14), 46, const Color(0xFFFFB45C), 0.6);
      Wueste.laternen(c, ho - 24, ho + 44, -26, t, abstand: 9);
      for (final (dx, f) in const [(-24.0, 0xFF6E4630), (44.0, 0xFF6E4630)]) {
        c.drawLine(Offset(ho + dx, 2), Offset(ho + dx, -27), strich(Color(f), 1));
      }
      final takt = math.sin(t * 5);
      Mensch('#F7F1E4', '#c08a5e', '#2a1c14', kopf: 'kopftuch', tuch: '#FFFFFF', kleid: true, breit: 0.92).male(c, Offset(ho + 5, 2), zeit: t, tempo: 0.25, weg: t * 9, hand: Offset(8, -17 - takt), licht: 0.95);
      Mensch('#2E5FA3', '#a8754c', '#1c1410', breit: 0.98, hoch: 1.04).male(c, Offset(ho + 21, 2), zeit: t, tempo: 0.25, weg: t * 9, links: true, hand: Offset(8, -17 + takt), licht: 0.95);
      Mensch('#C96F3B', '#b07a52', '#1c1410', breit: 1.1).male(c, Offset(ho - 12, 2), zeit: t, hand: Offset(6, -16 - 2 * takt.abs()), andere: Offset(6.4, -14 - 2 * takt.abs()), licht: 0.95);
      Mensch('#3F7F6A', '#9a6a45', '#c9c4ba', kleid: true, hoch: 0.86).male(c, Offset(ho + 36, 2), zeit: t, links: true, hand: Offset(6, -16 - 2 * takt.abs()), andere: Offset(6.4, -14 - 2 * takt.abs()), licht: 0.95);
      for (var i = 0; i < 6; i++) {
        final q = (t * 0.4 + i / 6) % 1;
        schreibe(c, i.isEven ? '♪' : '♫', Offset(ho - 16 + i * 10 + 2 * math.sin(t + i), -28 - 14 * q), gross: 5, farbe: const Color(0xFFFFE9A8), alpha: math.sin(q * math.pi));
      }
    }
    Wueste.sand(c, b, weg, h: h);
    // Der Lastwagen: überholt gleich am Anfang und ist längst da.
    final lx = x - 90 + 1500 * math.max(0.0, p - 0.02);
    if (lx < b.breit + 40 && p > 0) {
      final hupf = 0.5 * math.sin(t * 24);
      c
        ..save()
        ..translate(lx, 9.5 + hupf)
        ..drawRect(const Rect.fromLTRB(-24, -13, 2, -3), Paint()..color = const Color(0xFF7E8A5C))
        ..drawPath(Path()..moveTo(-24, -13)..quadraticBezierTo(-11, -23, 2, -13)..close(), Paint()..color = const Color(0xFFCBBE92))
        ..drawPath(Path()..moveTo(3, -3)..lineTo(3, -14)..lineTo(9, -14)..lineTo(11, -9)..lineTo(17, -8)..lineTo(17, -3)..close(), Paint()..color = const Color(0xFF6E7A4E))
        ..drawRect(const Rect.fromLTRB(4.4, -12.6, 8.4, -9), Paint()..color = const Color(0xFFCFE8EC));
      for (final r in const [-18.0, -8.0, 11.0]) {
        c
          ..drawCircle(Offset(r, -2), 3.4, Paint()..color = const Color(0xFF2B2430))
          ..drawCircle(Offset(r, -2), 1.4, Paint()..color = const Color(0xFFB9A98A));
      }
      for (var i = 0; i < 7; i++) {
        c.drawCircle(Offset(-28 - i * 7.0, -3 - 2 * wuerfel(i)), 3 + i * 0.9, Paint()..color = const Color(0xFFF0D29A).withValues(alpha: 0.6 - 0.07 * i));
      }
      c.restore();
    }
    // Herr Doktor hat Zeit. Du sitzt obendrauf und schaukelst.
    final wippt = reitet ? math.sin(weg / 9 * 4 * math.pi) : 0.0, kx = x, ky = 7.0;
    Wueste.kamel(c, Offset(kx, ky), t, g: 1.24, weg: weg / 1.2, geht: reitet ? 1 : 0, sattel: true, nacht: n * 0.7, hebt: 0.3);
    c
      ..save()
      ..translate(kx - 1, ky - 30 + 0.8 * wippt)
      ..rotate(0.05 * wippt)
      ..translate(0, 6);
    _du.sitze(c, licht: 1 - 0.3 * n, zeit: t, sitz: 6, nickt: n > 0.6 ? 0.24 : 0, augenZu: n > 0.6, hand: const Offset(6.4, -12.4), andere: const Offset(5.6, -12), amKopf: Wueste.nase);
    c.restore();
    if (n > 0.6) {
      for (var i = 0; i < 2; i++) {
        final q = (t * 0.36 + i * 0.5) % 1;
        schreibe(c, 'z', Offset(kx + 5 + 6 * q, ky - 50 - 9 * q), gross: 3.4 + 2 * q, farbe: Wueste.creme, alpha: math.sin(q * math.pi));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Vor der hellen Mauer

  /// Die Mauer mit dem Tor, dessen Mitte in [tx] liegt. [auf] schiebt es auf.
  static void _wand(Canvas c, Buehne b, double tx, double hoch, {double auf = 0}) {
    verlauf(c, Rect.fromLTRB(-10, -b.hoch - 2, b.breit + 10, 1), const [Color(0xFF57B3CF), Color(0xFFA9DCD6), Color(0xFFFBE8B8)], const [0, 0.6, 1]);
    // Dahinter die Stadt: Kuppeln und zwei Minarette, blass vom Morgen.
    for (var i = 0; i < 7; i++) {
      final x = -6 + i * (b.breit + 12) / 7, h = hoch + 3 + 7 * wuerfel(i + 3);
      c.drawRect(Rect.fromLTRB(x, -h, x + b.breit / 6, 0), Paint()..color = const Color(0xFFD9CDB0));
      if (i.isOdd) c.drawArc(Rect.fromCircle(center: Offset(x + b.breit / 12, -h), radius: 6), math.pi, math.pi, true, Paint()..color = const Color(0xFFA9C8BE));
    }
    for (final q in const [0.16, 0.88]) {
      final x = b.breit * q;
      c
        ..drawRect(Rect.fromLTRB(x - 1.8, -hoch - 20, x + 1.8, 0), Paint()..color = const Color(0xFFCFC09E))
        ..drawRect(Rect.fromLTRB(x - 2.8, -hoch - 14, x + 2.8, -hoch - 12.6), Paint()..color = const Color(0xFFBFAE88))
        ..drawPath(Path()..moveTo(x - 1.8, -hoch - 20)..quadraticBezierTo(x, -hoch - 26, x + 1.8, -hoch - 20)..close(), Paint()..color = const Color(0xFFA9C8BE));
    }
    c
      ..drawRect(Rect.fromLTRB(-10, -hoch, b.breit + 10, 3), Paint()..color = putz)
      ..drawRect(Rect.fromLTRB(-10, -hoch - 1.6, b.breit + 10, -hoch), Paint()..color = putzTief);
    for (var i = 0; i < 16; i++) {
      final x = b.breit * wuerfel(i + 40), y = -hoch * wuerfel(i + 60);
      c.drawPath(Path()..moveTo(x, y)..lineTo(x + 3, y + 1)..lineTo(x + 5, y + 0.4), strich(const Color(0x66C9A873), 0.5));
    }
    c
      ..drawPath(Path()..moveTo(tx - 12, 3)..lineTo(tx - 12, -20)..quadraticBezierTo(tx - 12, -31, tx, -34)..quadraticBezierTo(tx + 12, -31, tx + 12, -20)..lineTo(tx + 12, 3)..close(), Paint()..color = putzTief)
      ..save()
      ..clipPath(Path()..moveTo(tx - 9.6, 3)..lineTo(tx - 9.6, -19)..quadraticBezierTo(tx - 9.6, -28, tx, -30.6)..quadraticBezierTo(tx + 9.6, -28, tx + 9.6, -19)..lineTo(tx + 9.6, 3)..close());
    verlauf(c, Rect.fromLTRB(tx - 10, -31, tx + 10, 3), const [Color(0xFFFFF0C8), Color(0xFFE9C58A)]);
    for (final s in const [-1.0, 1.0]) {
      final r = s < 0 ? Rect.fromLTRB(tx - 10 - 9 * auf, -31, tx - 9 * auf, 3) : Rect.fromLTRB(tx + 9 * auf, -31, tx + 10 + 9 * auf, 3);
      c.drawRect(r, Paint()..color = const Color(0xFF3E7C8C));
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(r.center.dx - 2.6 + 5.2 * (i % 2), -24 + 9.4 * (i ~/ 2)), 0.8, Paint()..color = Wueste.gold);
      }
      c.drawLine(Offset(r.left, r.top), Offset(r.left, r.bottom), strich(const Color(0xFF2C5E6C), 0.4));
    }
    c.restore();
  }

  void _boden(Canvas c, Buehne b) {
    verlauf(c, Rect.fromLTRB(-10, 2, b.breit + 10, b.tief + 2), const [Color(0xFFEBCB92), Color(0xFFB98A54), Color(0xFF1C1412)], const [0, 0.45, 1]);
    for (var i = 0; i < 24; i++) {
      final x = b.breit * wuerfel(i + 5), y = 3.4 + 9 * wuerfel(i + 15);
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 1.4 + wuerfel(i), height: 0.6), Paint()..color = const Color(0x55906030));
    }
  }

  void _maleMauer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, bank = a.i == _bank, z = bank ? a.her(_bank) : 0.0, rutscht = bank ? Curves.easeInOut.transform(sanft(z, 0, 0.9)) : 0.0, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, hoch = weit ? 30.0 : 38.0;
    final tx = m - (weit ? 20 : 4) - (weit ? 12 : 30) * rutscht;
    _wand(c, b, tx, hoch);
    // Drinnen singt jemand beim Wischen: Noten steigen über die Mauer, dazu ein Wischmopp, der im Takt auftaucht.
    if (!bank || weit) {
      final mx = tx + (weit ? (bank ? -34 : 46) : 17) + 3 * math.sin(t * 1.4), my = -hoch - 2 - 4 * math.sin(t * 2.8).abs();
      c
        ..save()
        ..clipRect(Rect.fromLTRB(-10, -b.hoch - 2, b.breit + 10, -hoch - 1.6))
        ..drawLine(Offset(mx, my), Offset(mx + 3 * math.cos(t * 1.4), my + 12), strich(const Color(0xFF8A5A36), 1));
      for (var i = -3; i <= 3; i++) {
        c.drawPath(Path()..moveTo(mx, my)..quadraticBezierTo(mx + i * 1.2, my - 3.4, mx + i * 1.7 + 0.8 * math.sin(t * 3 + i), my - 0.4 + i.abs() * 0.3), strich(const Color(0xFFF7F1E4), 1.1));
      }
      c.restore();
      for (var i = 0; i < 4; i++) {
        final q = (t * 0.32 + i / 4) % 1;
        Villa.note(c, Offset(mx - 6 - 14 * q + 3 * math.sin(t * 1.6 + i), -hoch - 3 - 15 * q), math.sin(q * math.pi), g: 0.9, paar: i.isOdd);
      }
    }
    _boden(c, b);
    // Du summst mit, ein kleines bisschen falsch.
    final x = m - (weit ? 56 : 21) + (bank ? (weit ? 20 : 3) * rutscht : 0), nickt = bank && n > 0 ? 0.36 * stoss(da, 0.45) : 0.0;
    c
      ..save()
      ..translate(x, 6);
    _du.male(c, weg: 20 * rutscht, tempo: bank && z < 0.9 ? 0.7 : 0, licht: 1, zeit: t, nickt: nickt + (bank ? 0 : 0.05 * math.sin(t * 2.8)), amKopf: Wueste.nase);
    c.restore();
    if (!bank) {
      for (var i = 0; i < n; i++) {
        final q = i == n - 1 ? da / 1.6 : 1.0;
        if (q < 1) Villa.note(c, Offset(x + 6 + 9 * q, -24 - 14 * q + 2 * math.sin(q * 9)), math.sin(q * math.pi), g: 1.1, winkel: 0.4);
      }
    }
    // Die Bank vor dem Tor. Wer den Schleier trägt, sieht man nicht. Nur, dass sie sehr gerade sitzt.
    final bx = tx + (weit ? 52 : 42);
    if (bx < b.breit + 30) {
      c
        ..drawRect(Rect.fromLTRB(bx - 17, -5, bx + 17, -3.4), Paint()..color = const Color(0xFF9A6A44))
        ..drawRect(Rect.fromLTRB(bx - 17, -14, bx + 17, -12), Paint()..color = const Color(0xFFB07A50))
        ..drawRect(Rect.fromLTRB(bx - 17, -10.4, bx + 17, -8.6), Paint()..color = const Color(0xFFB07A50));
      for (final dx in const [-14.0, 14.0]) {
        c.drawRect(Rect.fromLTRB(bx + dx - 0.8, -14.6, bx + dx + 0.8, 5), Paint()..color = const Color(0xFF6E4630));
      }
      _dame.sitze(c, Offset(bx - 7, 4), zeit: t, links: true, sitz: 8, hand: const Offset(4.6, -11), andere: const Offset(4.2, -11), amKopf: (c) => c
        ..drawPath(Path()..moveTo(-5.4, -1.8)..quadraticBezierTo(0, -4.6, 5.4, -1.4)..quadraticBezierTo(0, -2, -5.4, -1.8)..close(), Paint()..color = const Color(0xFF2A2636))
        ..drawPath(Path()..moveTo(-2.7, -2)..cubicTo(-2.7, -5.8, 2.4, -6, 2.6, -2)..close(), Paint()..color = const Color(0xFF3A3448))
        ..drawPath(Path()..moveTo(-3.6, -2)..quadraticBezierTo(0.4, -3, 4.4, -1.6)..quadraticBezierTo(5 + 0.3 * math.sin(t), 3, 4.2, 7)..quadraticBezierTo(0, 9, -4.6, 7.4)..quadraticBezierTo(-4.6, 2, -3.6, -2)..close(), Paint()..color = const Color(0xF2C9C2D6)));
      Wueste.nadia.sitze(c, Offset(bx + 9, 4), zeit: t, links: true, sitz: 7.6, hand: const Offset(6.4, -10.4), andere: const Offset(5.6, -9.4), nickt: 0.08);
      c
        ..save()
        ..translate(bx + 3.4, -5.6)
        ..rotate(-0.06)
        ..drawRRect(RRect.fromLTRBR(-5, -2.4, 5, 2.2, const Radius.circular(2)), Paint()..color = const Color(0xFFF7F1E4))
        ..drawRRect(RRect.fromLTRBR(-4.2, -1.7, 4.2, 1.5, const Radius.circular(1.4)), strich(const Color(0xFFD9B27C), 0.4))
        ..restore();
      if (bank) {
        final frage = Garten.zitate(saetze[2]).firstOrNull ?? '';
        blase(c, Offset(bx - 8, -23), weit ? frage : zweizeilig(frage), sanft(z, 1.6, 2), gross: weit ? 4 : 3.4, links: true);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Nur festgehalten

  void _maleTasche(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_tasche), f = a.fertigHer(_tasche), oy = weit ? -26.0 : -32.0;
    final mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = mantel);
    for (var i = -12; i < b.breit / 5 + 4; i++) {
      c.drawLine(Offset(i * 5.0, -b.hoch - 2), Offset(i * 5.0 + 20, b.tief + 2), strich(mische(mantel, Colors.black, 0.1), 0.7));
    }
    // Der Schlag des Mantels, zwei Knöpfe, ein bisschen Wüste.
    c.drawPath(Path()..moveTo(m - (weit ? 62 : 31), -b.hoch - 2)..lineTo(m - (weit ? 26 : 16), -b.hoch - 2)..lineTo(m - (weit ? 48 : 27), b.tief + 2)..lineTo(m - (weit ? 80 : 40), b.tief + 2)..close(), Paint()..color = mische(mantel, Colors.black, 0.24));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i + 2), -b.hoch + (b.hoch + 4) * wuerfel(i + 33)), 0.4 + 0.4 * wuerfel(i), Paint()..color = const Color(0xAAF3D397));
    }
    // Es klopft darunter.
    final schlag = stoss(t % 1.15, 0.22) + 0.6 * stoss((t % 1.15) - 0.26, 0.22), o = Offset(m + (weit ? 6 : 2), oy), g = 1 + 0.025 * schlag;
    schein(c, o, 44, const Color(0xFFFFF0C8), 0.25 + 0.35 * p + 0.1 * schlag);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      // Der Brief schaut oben heraus, versiegelt und ungelesen.
      ..save()
      ..translate(1, -7 + 3 * p)
      ..rotate(0.06)
      ..drawRect(const Rect.fromLTRB(-12, -13, 14, 12), Paint()..color = const Color(0x44000000))
      ..drawRect(const Rect.fromLTRB(-13, -14, 13, 12), Paint()..color = const Color(0xFFFFF4D8))
      ..drawPath(Path()..moveTo(-13, -14)..lineTo(0, -3)..lineTo(13, -14), strich(const Color(0xFFC9AE7C), 0.7))
      ..drawCircle(const Offset(0, -3.6), 2.8, Paint()..color = Wueste.rot)
      ..drawCircle(const Offset(0, -3.6), 1.7, strich(const Color(0xFF8A1E1A), 0.5))
      ..restore()
      ..drawPath(Path()..moveTo(-17, -4)..lineTo(17, -4)..lineTo(16, 17)..quadraticBezierTo(0, 23, -16, 17)..close(), Paint()..color = mische(mantel, Colors.black, 0.18))
      ..drawPath(Path()..moveTo(-17, -4)..lineTo(17, -4), strich(mische(mantel, Colors.black, 0.45), 1.6));
    for (var i = 0; i < 14; i++) {
      c.drawLine(Offset(-15 + i * 2.2, -1.6), Offset(-13.8 + i * 2.2, -1.6), strich(const Color(0x88FFFFFF), 0.4));
    }
    c.restore();
    // Deine Hand legt sich darüber und bleibt da.
    final q = Curves.easeOut.transform(sanft(p, 0, 0.3)), hand = Offset.lerp(Offset(o.dx + 40, o.dy + 52), o + const Offset(2, 3), q)! + Offset(0, 0.4 * schlag);
    if (p > 0) {
      c
        ..drawLine(hand + const Offset(14, 12), hand + const Offset(70, 56), strich(mische(mantel, Colors.white, 0.12), 19))
        ..drawLine(hand + const Offset(10, 8.6), hand + const Offset(15, 12.8), strich(const Color(0xFFF1EADC), 19.6))
        ..save()
        ..translate(hand.dx, hand.dy)
        ..rotate(0.6)
        ..drawRRect(RRect.fromLTRBR(-4, -8, 13, 8.4, const Radius.circular(6.4)), Paint()..color = haut);
      for (var i = 0; i < 4; i++) {
        final y = -6 + i * 4.1, l = const [11.0, 13.4, 12.8, 10.0][i];
        c
          ..drawLine(Offset(0, y), Offset(-l, y * 1.12), strich(mische(haut, const Color(0xFF7A3A30), 0.26), 4.6))
          ..drawLine(Offset(0, y), Offset(-l, y * 1.12), strich(haut, 4));
      }
      c
        ..drawLine(const Offset(5, -6), const Offset(-2, -13), strich(haut, 4.4))
        ..restore();
    }
    if (f >= 0) {
      for (var i = 0; i < 3; i++) {
        final r = 20 + 9 * ((f * 0.8 + i / 3) % 1);
        c.drawCircle(o, r, strich(const Color(0xFFFFF0C8).withValues(alpha: 0.35 * (1 - (f * 0.8 + i / 3) % 1)), 0.7));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ So schwer war Papier noch nie

  void _maleSchwer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(_schwer), f = a.fertigHer(_schwer), hoch = weit ? 34.0 : 42.0, tx = m + (weit ? 40 : 14);
    _wand(c, b, tx, hoch, auf: f >= 0 ? 0.9 * Curves.easeInOut.transform(sanft(f, 0.5, 1.6)) : 0);
    _boden(c, b);
    if (f >= 0) schein(c, Offset(tx, -12), 34, const Color(0xFFFFF0C8), 0.7 * sanft(f, 0.5, 1.6));
    // Der Umschlag ist so groß, wie er sich anfühlt. Schritt für Schritt, Pause, Schritt.
    final weg = (weit ? 54.0 : 22.0) * p, x = m - (weit ? 50 : 17) + weg, geht = p > 0 && f < 0, stapft = geht ? math.sin(p * 10 * math.pi).abs() : 0.0, senkt = 1.4 * stapft;
    c
      ..drawOval(Rect.fromCenter(center: Offset(x + 2, 6.4), width: 34, height: 3), Paint()..color = const Color(0x44603010))
      ..save()
      ..translate(x, 6);
    _du.male(c, weg: weg * 1.4, tempo: geht ? 0.45 : 0, licht: 1, zeit: t, beugt: 0.34 + 0.05 * stapft, nickt: 0.12, hand: const Offset(-3.4, -21), andere: const Offset(5.4, -20.6), amKopf: Wueste.nase, schatten: false);
    c.restore();
    c
      ..save()
      ..translate(x + 3, -20 + senkt)
      ..rotate(-0.1 + 0.02 * math.sin(p * 20 * math.pi));
    const w = 17.0, h = 20.0;
    c
      ..drawRect(const Rect.fromLTRB(-w + 1, -h + 1, w + 1.4, 1.6), Paint()..color = const Color(0x44603010))
      ..drawRect(const Rect.fromLTRB(-w, -h, w, 0), Paint()..color = const Color(0xFFFFF4D8))
      ..drawPath(Path()..moveTo(w, -h)..lineTo(w + 2, -h + 1.6)..lineTo(w + 2, 1.6)..lineTo(-w + 2, 1.6)..lineTo(-w, 0)..lineTo(w, 0)..close(), Paint()..color = const Color(0xFFD9BC8A))
      ..drawPath(Path()..moveTo(-w, -h)..lineTo(0, -h * 0.42)..lineTo(w, -h), strich(const Color(0xFFC9AE7C), 0.8))
      ..drawCircle(const Offset(0, -h * 0.46), 3, Paint()..color = Wueste.rot)
      ..drawCircle(const Offset(0, -h * 0.46), 1.9, strich(const Color(0xFF8A1E1A), 0.5))
      ..restore();
    for (var i = 0; i < 3; i++) {
      final q = (t * 0.9 + i / 3) % 1;
      if (geht) c.drawOval(Rect.fromCenter(center: Offset(x - 5 - 5 * q - i, -20 + 9 * q * q), width: 1, height: 1.7), Paint()..color = const Color(0xFFBFE6F2).withValues(alpha: 1 - q));
    }
    c.restore();
  }
}
