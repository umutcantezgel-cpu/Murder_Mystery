import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'winter.dart';

/// Abendfrieden, einen Tag später: eine Mauer, deren Flure du schon kennst, eine Schere vor hundert Jahren, eine sehr
/// kleine Münze und ein Busch im rosa Mantel.
class AnkunftBelegVierhundertzwoelf extends Ankunftsbild {
  AnkunftBelegVierhundertzwoelf(super.look);

  static const _damals = 1, _tasche = 2, _busch = 3;

  @override
  List<String> get atmo => const ['atmo_wind', 'atmo_wind', 'atmo_wind', 'atmo_schneemorgen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, schnitt: true, tat: Tat.halten((l) => l.ankunft_af9_erinnern, Icons.alt_route_rounded, dauer: 4.4, ab: 1, klang: (n) {
      if (n % 4 == 1) Klang.instanz.spiele('schritt_stein', varianten: 4, laut: 0.4, tonhoehe: 0.9);
      if (n == 19) Klang.instanz.spiele('schalter', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 1, nach: 2.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af9_damals, Icons.history_rounded, mal: 3, ab: 1, pause: 0.7, klang: (n) => Klang.instanz.spiele(n == 1 ? 'hand_uhrdeckel' : 'regung_schere', varianten: 1, laut: 0.45, tonhoehe: n == 3 ? 0.9 : 1))),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af9_leeren, Icons.back_hand_outlined, mal: 3, ab: 0.7, pause: 0.6, klang: (n) {
      Klang.instanz.spiele(n == 3 ? 'muenze' : 'hand_blatt', varianten: n == 3 ? 1 : 3, laut: n == 3 ? 0.6 : 0.45);
    })),
    Augenblick(zeile: 3, nach: 2.8, tat: Tat.tippen((l) => l.ankunft_af9_zuknoepfen, Icons.checkroom_rounded, mal: 3, ab: 0.9, pause: 0.55, klang: (n) => Klang.instanz.spiele('hand_tuch', varianten: 1, laut: 0.4, tonhoehe: 0.94 + 0.08 * n))),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static final _vale = Fussgaenger(const LookDef(coat: '#5A4636', skin: '#e0c0a0', hair: '#4a3a2c', hat: 'fedora'), karton: false, schal: true);
  static final _drinnen = Fussgaenger(const LookDef(coat: '#7A6A52', skin: '#d9b896', hair: '#5a4a3a', hat: 'none'), karton: false, schal: false);

  static const stein = Color(0xFF8A8FA6), steinTief = Color(0xFF6C7190), steinHell = Color(0xFFA6ABC0);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _damals:
        _maleDamals(c, b, a);
      case _tasche:
        _maleTasche(c, b, a);
      case _busch:
        _maleBusch(c, b, a);
      default:
        _maleMauer(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  /// Eine hohe Mauer aus Quadern mit Schnee obendrauf, von [l] bis [r]. [alt] zieht sie ins Braune.
  static void _mauer(Canvas c, double l, double r, double hoch, {double alt = 0, int saat = 0}) {
    Color f(Color x) => mische(x, const Color(0xFF9A7E5A), 0.62 * alt);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(l, -hoch - 4, r, 3))
      ..drawRect(Rect.fromLTRB(l, -hoch, r, 3), Paint()..color = f(stein));
    for (var reihe = 0; reihe * 5.4 < hoch; reihe++) {
      final y = -5.0 - 5.4 * reihe;
      for (var i = -1; l + i * 11 < r + 11; i++) {
        final x = l + i * 11 + (reihe.isOdd ? 5.5 : 0), w = wuerfel(i * 7 + reihe * 31 + saat);
        c.drawRRect(RRect.fromLTRBR(x + 0.4, y, x + 10.6, y + 4.8, const Radius.circular(0.6)), Paint()..color = f(mische(stein, w > 0.5 ? steinHell : steinTief, 0.24 + 0.3 * (w - 0.5).abs())));
      }
    }
    c
      ..drawRect(Rect.fromLTRB(l, -hoch - 1, r, -hoch + 1.4), Paint()..color = f(steinTief))
      ..drawRRect(RRect.fromLTRBR(l - 2, -hoch - 3.6, r + 2, -hoch, const Radius.circular(1.6)), Paint()..color = mische(const Color(0xFFF2F7FF), const Color(0xFFEADBC0), alt))
      ..restore();
  }

  // ------------------------------------------------------------------ Du warst noch nie hier

  void _maleMauer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.96), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), hoch = weit ? 41.0 : 50.0;
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, 2), const [Color(0xFF6E86B0), Color(0xFFB9C6DC), Color(0xFFEFE2D8)], const [0, 0.6, 1]);
    _mauer(c, -6, b.breit + 6, hoch);
    // Das Tor mit der Uhr darüber: fünf vor zwei.
    final tx = m - (weit ? 34 : 14);
    c
      ..drawPath(Path()..moveTo(tx - 10, 3)..lineTo(tx - 10, -17)..quadraticBezierTo(tx - 10, -27, tx, -27)..quadraticBezierTo(tx + 10, -27, tx + 10, -17)..lineTo(tx + 10, 3)..close(), Paint()..color = steinHell)
      ..drawPath(Path()..moveTo(tx - 8, 3)..lineTo(tx - 8, -16)..quadraticBezierTo(tx - 8, -24.6, tx, -24.6)..quadraticBezierTo(tx + 8, -24.6, tx + 8, -16)..lineTo(tx + 8, 3)..close(), Paint()..color = const Color(0xFF3E5A54));
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(tx - 5.4 + 3.6 * i, -21), Offset(tx - 5.4 + 3.6 * i, 3), strich(const Color(0xFF2F4640), 0.6));
    }
    c
      ..drawRRect(RRect.fromLTRBR(tx + 1, -16, tx + 6, -11, const Radius.circular(0.5)), Paint()..color = const Color(0xFFFFE3A0))
      ..drawCircle(Offset(tx, -33), 4.6, Paint()..color = const Color(0xFF2B2E48))
      ..drawCircle(Offset(tx, -33), 3.8, Paint()..color = Garten.creme);
    void zeiger(double w, double l, double d) => c.drawLine(Offset(tx, -33), Offset(tx + math.sin(w) * l, -33 - math.cos(w) * l), strich(Garten.tinte, d));
    zeiger((1 + 55 / 60) * math.pi / 6, 2, 0.7);
    zeiger(55 / 60 * 2 * math.pi, 3.1, 0.45);
    // Dein Kopf zeichnet den Rest dazu, durch die Steine hindurch: Pforte, Flur, zwei Ecken, eine Tür.
    final wege = weit ? [Offset(tx + 9, -8), Offset(m + 4, -8), Offset(m + 4, -26), Offset(m + 40, -26), Offset(m + 40, -9), Offset(m + 58, -9)] : [Offset(tx + 9, -8), Offset(m + 9, -8), Offset(m + 9, -40), Offset(m - 12, -40), Offset(m - 12, -45), Offset(m + 20, -45)];
    var gesamt = 0.0;
    for (var i = 1; i < wege.length; i++) {
      gesamt += (wege[i] - wege[i - 1]).distance;
    }
    var rest = gesamt * sanft(p, 0.02, 0.96), spitze = wege.first;
    for (var i = 1; i < wege.length && rest > 0; i++) {
      final d = (wege[i] - wege[i - 1]).distance, w = math.min(1.0, rest / d), hin = Offset.lerp(wege[i - 1], wege[i], w)!;
      c
        ..drawLine(wege[i - 1], hin, strich(const Color(0x44FFF3C4), 9))
        ..drawLine(wege[i - 1], hin, strich(const Color(0x66FFF3C4), 5.4));
      final n = (d * w / 4).floor();
      for (var k = 0; k <= n; k++) {
        final o = Offset.lerp(wege[i - 1], wege[i], (k * 4 / d).clamp(0.0, 1.0))!;
        c.drawCircle(o, 0.75, Paint()..color = Colors.white);
      }
      spitze = hin;
      rest -= d;
    }
    if (p > 0.03 && f < 0) schein(c, spitze, 7, Colors.white, 0.9);
    if (f >= 0) {
      final w = Curves.easeOutBack.transform(sanft(f, 0, 0.4)), o = wege.last + const Offset(1, 0);
      schein(c, o, 14, const Color(0xFFFFF3C4), 0.8);
      c
        ..drawRect(Rect.fromLTRB(o.dx - 3 * w, o.dy - 6 * w, o.dx + 3 * w, o.dy + 4 * w), Paint()..color = const Color(0xFFFFF3C4))
        ..drawRect(Rect.fromLTRB(o.dx - 2.2 * w, o.dy - 5.2 * w, o.dx + 2.2 * w, o.dy + 4 * w), Paint()..color = const Color(0xFF8A6A50))
        ..drawCircle(o + Offset(1.3 * w, 0), 0.5, Paint()..color = const Color(0xFFFFF3C4));
    }
    Winter.boden(c, b, 40);
    final dx = weit ? tx - 26 : m + 13;
    c
      ..save()
      ..translate(dx, 5)
      ..scale(weit ? 1 : -1, 1);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.08, hand: Offset.lerp(const Offset(3, -12), const Offset(8.4, -19), sanft(p, 0, 0.2) * (f > 0.4 ? 1 - sanft(f, 0.4, 0.8) : 1)));
    c.restore();
    if (f >= 0) blase(c, Offset(dx + (weit ? 2 : -1), -27), '?!', sanft(f, 0.5, 0.75), gross: 5.4, links: weit);
    schnee(c, b, t, flocken: 26, wind: 2, tempo: 5);
    c.restore();
  }

  // ------------------------------------------------------------------ Vor über hundert Jahren

  void _maleDamals(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, alt = n == 0 ? 0.0 : (n == 1 ? sanft(da, 0, 0.7) : 1.0), hoch = weit ? 40.0 : 52.0;
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, 2), [mische(const Color(0xFF6E86B0), const Color(0xFFB39468), alt), mische(const Color(0xFFB9C6DC), const Color(0xFFE2C898), alt), mische(const Color(0xFFEFE2D8), const Color(0xFFF6E6C2), alt)], const [0, 0.6, 1]);
    _mauer(c, -6, b.breit + 6, hoch, alt: alt, saat: 3);
    // Drinnen: ein Lichtkreis in der Mauer, und einer mit einer Schere.
    final kx = m + (weit ? 34 : 8), ky = weit ? -18.0 : -36.0, r = (weit ? 17.0 : 15.0) * (n >= 2 ? (n == 2 ? sanft(da, 0, 0.5) : 1) : 0);
    if (r > 0.4) {
      schein(c, Offset(kx, ky), r * 1.7, const Color(0xFFFFD98A), 0.7);
      c
        ..save()
        ..clipPath(Path()..addOval(Rect.fromCircle(center: Offset(kx, ky), radius: r)))
        ..drawRect(Rect.fromCircle(center: Offset(kx, ky), radius: r), Paint()..color = const Color(0xFF8E6E48));
      for (var i = -2; i <= 2; i++) {
        c.drawLine(Offset(kx - 9 + i * 2.0, ky - 17), Offset(kx - 9 + i * 2.0, ky - 5), strich(const Color(0xFFF6E6C2), 0.6));
      }
      final fuss = Offset(kx - 4, ky + 15);
      c
        ..drawRect(Rect.fromLTRB(kx - 1, ky + 4, kx + 18, ky + 5.6), Paint()..color = const Color(0xFF5E4630))
        ..drawRect(Rect.fromLTRB(kx + 9, ky + 5.6, kx + 11, ky + 16), Paint()..color = const Color(0xFF5E4630))
        ..drawLine(Offset(kx + 11, ky + 4), Offset(kx + 11, ky), strich(const Color(0xFFF6E6C2), 1.2))
        ..drawCircle(Offset(kx + 11, ky - 1.4), 1, Paint()..color = const Color(0xFFFFD35C));
      // Die Schere schneidet, ein Streifen fällt.
      final schnitt = n >= 3 ? stoss(da, 0.5) : 0.4 + 0.3 * math.sin(t * 2.4), offen = 0.5 * (1 - (n >= 3 && da < 0.5 ? schnitt : 0.5));
      c
        ..save()
        ..translate(fuss.dx, fuss.dy);
      _drinnen.sitze(c, licht: 0.9, zeit: t, sitz: 6.4, nickt: 0.2, beugt: 0.06, hand: const Offset(8.6, -15.4), andere: const Offset(7.6, -13.4), inDerHand: (c) {
        for (final s in const [-1.0, 1.0]) {
          c
            ..save()
            ..rotate(s * offen * 0.7)
            ..drawLine(const Offset(0, 0), const Offset(5.4, 0), strich(const Color(0xFFEDEFF4), 0.7))
            ..drawCircle(Offset(-1.6, s * 0.9), 1, strich(const Color(0xFF4A3A2C), 0.5))
            ..restore();
        }
      }, inDerAnderen: (c) {
        c
          ..drawRect(const Rect.fromLTRB(0.6, -4.4, 6.4, 0.4), Paint()..color = const Color(0xFFFFF6DC))
          ..drawLine(const Offset(1.4, -3), const Offset(5.4, -3), strich(const Color(0xFF8A7A60), 0.3))
          ..drawLine(const Offset(1.4, -1.8), const Offset(4.6, -1.8), strich(const Color(0xFF8A7A60), 0.3));
      });
      c.restore();
      if (n >= 3 && da > 0.3) {
        final z = da - 0.3, o = Offset(kx + 8 + math.sin(z * 5), math.min(ky + 13.6, ky + 1 + 7 * z));
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(0.5 * math.sin(z * 4) * (z < 1.8 ? 1 : 0))
          ..drawRect(const Rect.fromLTRB(-3, -0.8, 3, 0.8), Paint()..color = const Color(0xFFFFF6DC))
          ..restore();
      }
      c
        ..restore()
        ..drawCircle(Offset(kx, ky), r, strich(const Color(0xFFF6E6C2), 0.9));
    }
    verlauf(c, Rect.fromLTRB(-4, 2, b.breit + 4, b.tief + 2), [mische(const Color(0xFFDCE6F4), const Color(0xFFEFDDB8), alt), mische(const Color(0xFF7E90B8), const Color(0xFFA08458), alt), const Color(0xFF231C18)], const [0, 0.4, 1]);
    // Eine Laterne: erst elektrisch, dann Gas.
    final lx = m - (weit ? 62 : 26);
    c
      ..drawLine(Offset(lx, 4), Offset(lx, -30), strich(const Color(0xFF2B2A34), 1))
      ..drawPath(Path()..moveTo(lx - 2, -30)..lineTo(lx + 2, -30)..lineTo(lx + 3, -36)..lineTo(lx - 3, -36)..close(), Paint()..color = const Color(0xFFFFE9A8))
      ..drawPath(Path()..moveTo(lx - 3.8, -36)..lineTo(lx, -39.4)..lineTo(lx + 3.8, -36)..close(), Paint()..color = const Color(0xFF2B2A34));
    schein(c, Offset(lx, -33), 15, const Color(0xFFFFE9A8), 0.5);
    // Du stehst da, und auf einmal steht dort Vale, mit einem ganzen Brief.
    final x = m - (weit ? 26 : 13);
    c
      ..save()
      ..translate(x, 5);
    if (alt < 1) {
      c.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: 1 - alt));
      _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.04, hand: const Offset(2.6, -12));
      c.restore();
    }
    if (alt > 0) {
      c.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: alt));
      _vale.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: -0.04, hand: const Offset(2.4, -12.4));
      // Der Brief schaut aus der Tasche.
      c
        ..save()
        ..translate(1.6, -12.4)
        ..rotate(0.16)
        ..drawRect(const Rect.fromLTRB(-2, -4, 2.4, 1), Paint()..color = const Color(0xFFFFF6DC))
        ..drawPath(Path()..moveTo(-2, -4)..lineTo(0.2, -2)..lineTo(2.4, -4), strich(const Color(0xFFB9A67E), 0.3))
        ..drawCircle(const Offset(0.2, -2), 0.6, Paint()..color = const Color(0xFFB2333C))
        ..restore();
      c.restore();
    }
    c.restore();
    // Kratzer, wie auf einem alten Film.
    if (alt > 0) {
      for (var i = 0; i < 4; i++) {
        final sx = b.breit * wuerfel(i + (t * 7).floor() * 3), sy = -b.hoch * wuerfel(i + (t * 7).floor() * 5);
        c.drawLine(Offset(sx, sy), Offset(sx + 0.3, sy + 9), strich(const Color(0xFFFFF6DC).withValues(alpha: 0.3 * alt), 0.25));
      }
    }
    schnee(c, b, t, flocken: 24, wind: 2, tempo: 5, farbe: mische(const Color(0xE6FFFFFF), const Color(0xE6FFF3D6), alt));
    c.restore();
  }

  // ------------------------------------------------------------------ Vierzig Minuten in der Teeküche

  void _maleTasche(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, oy = weit ? -26.0 : -34.0;
    final mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
    // Dein Mantel, sehr nah: Stoff, Naht, eine Tasche.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = mantel);
    for (var i = -6; i < b.breit / 4; i++) {
      c.drawLine(Offset(i * 5.0, -b.hoch - 2), Offset(i * 5.0 + 34, b.tief + 2), strich(mische(mantel, Colors.black, 0.12), 0.7));
    }
    schein(c, Offset(m, oy), 70, Colors.white, 0.14);
    for (final y in [oy - 34, oy + 38]) {
      final o = Offset(m - (weit ? 62 : 25), y);
      c
        ..drawCircle(o, 4, Paint()..color = mische(mantel, Colors.black, 0.55))
        ..drawCircle(o + const Offset(-1, 0), 0.7, Paint()..color = mantel)
        ..drawCircle(o + const Offset(1, 0), 0.7, Paint()..color = mantel);
    }
    // Drei Dinge steigen nacheinander aus der Tasche.
    final wo = weit ? [Offset(m - 42, oy - 10), Offset(m - 9, oy - 12), Offset(m + 13, oy - 10)] : [Offset(m - 12, oy - 17), Offset(m + 11, oy - 12), Offset(m + 1, oy + 3)];
    for (var i = 0; i < 3; i++) {
      if (n <= i) continue;
      final auf = n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.45)) : 1.0, o = Offset.lerp(Offset(m, oy + 24), wo[i], auf)!;
      c
        ..save()
        ..translate(o.dx, o.dy + 0.5 * math.sin(t * 1.4 + i * 2))
        ..rotate(const [-0.12, 0.09, 0.0][i]);
      switch (i) {
        case 0:
          c
            ..drawRRect(RRect.fromLTRBR(-14.4, -9.4, 15.6, 11.2, const Radius.circular(0.7)), Paint()..color = const Color(0x44000000))
            ..drawRRect(RRect.fromLTRBR(-15, -10, 15, 10, const Radius.circular(0.7)), Paint()..color = const Color(0xFFB98A54))
            ..drawPath(Path()..moveTo(-15, -10)..lineTo(0, 2)..lineTo(15, -10), strich(const Color(0xFF8A5F34), 0.8))
            ..drawCircle(const Offset(0, 1.6), 2, Paint()..color = const Color(0xFFC8433C));
        case 1:
          c
            ..drawRect(const Rect.fromLTRB(-10.4, -6, 11.4, 7.4), Paint()..color = const Color(0x44000000))
            ..drawRect(const Rect.fromLTRB(-11, -6.6, 11, 6.4), Paint()..color = const Color(0xFFFFF6DC));
          Burg.zeile(c, const Offset(-8, -2.6), 15, const Color(0xFF3F5C3A), saat: 3, d: 0.6);
          Burg.zeile(c, const Offset(-8, 1.6), 8, const Color(0xFF3F5C3A), saat: 4, d: 0.6);
        default:
          // Zwei Cent. Sehr klein, und sehr stolz darauf.
          final dreht = n == 3 && da < 1.4 ? math.cos(da * 9 * math.exp(-da)).abs() : 1.0;
          schein(c, Offset.zero, 13, const Color(0xFFFFE9B0), 0.8);
          c
            ..drawOval(Rect.fromCenter(center: const Offset(0.4, 0.7), width: 9 * dreht + 0.6, height: 9), Paint()..color = const Color(0x55000000))
            ..drawOval(Rect.fromCenter(center: Offset.zero, width: 9 * dreht + 0.6, height: 9), Paint()..color = const Color(0xFFC9743C))
            ..drawOval(Rect.fromCenter(center: Offset.zero, width: 7.4 * dreht + 0.4, height: 7.4), strich(const Color(0xFFF2B07A), 0.5));
          if (dreht > 0.5) schreibe(c, '2', const Offset(0, 0.3), gross: 5, farbe: const Color(0xFF6E3416));
          final z = (t * 0.7) % 1;
          c
            ..drawLine(Offset(3, -5 - 2 * z), Offset(3, -2 - 0 * z), strich(Colors.white.withValues(alpha: math.sin(z * math.pi)), 0.5))
            ..drawLine(const Offset(1.6, -4.4), const Offset(4.4, -4.4), strich(Colors.white.withValues(alpha: math.sin(z * math.pi)), 0.5));
      }
      c.restore();
    }
    // Die Tasche davor, und deine Hand darin.
    final hx = m + 4 + (n < 3 ? 1.6 * math.sin(t * 3.1) : 0), hy = oy + 22 + (n < 3 ? 1.2 * math.sin(t * 4.3) : 5) - (n > 0 ? 9 * stoss(da, 0.4) : 0);
    c
      ..drawLine(Offset(hx + 4, hy), Offset(hx + 38, hy - 38), strich(mische(mantel, Colors.white, 0.1), 13))
      ..drawLine(Offset(hx + 7.4, hy - 3.8), Offset(hx + 10, hy - 6.6), strich(const Color(0xFFEADFC6), 13.4))
      ..drawOval(Rect.fromCenter(center: Offset(hx, hy + 3), width: 12, height: 11), Paint()..color = haut);
    final tl = m - (weit ? 24.0 : 20.0), tr = m + (weit ? 26.0 : 22.0), to = oy + 23.0;
    c
      ..drawPath(Path()..moveTo(tl, to)..quadraticBezierTo(m, to + 5, tr, to - 1)..lineTo(tr - 2, to + 34)..lineTo(tl + 2, to + 34)..close(), Paint()..color = mische(mantel, Colors.black, 0.16))
      ..drawPath(Path()..moveTo(tl, to)..quadraticBezierTo(m, to + 5, tr, to - 1), strich(mische(mantel, Colors.black, 0.45), 1.8));
    for (var i = 0; i < 14; i++) {
      final w = i / 14, x = tl + (tr - tl) * w;
      c.drawLine(Offset(x + 1, to + 3.4 + 10 * w * (1 - w)), Offset(x + 2.6, to + 3.4 + 10 * w * (1 - w)), strich(const Color(0x88FFFFFF), 0.35));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Ein rosa Mantel

  void _maleBusch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, hoch = weit ? 41.0 : 50.0;
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, 2), const [Color(0xFF6E86B0), Color(0xFFB9C6DC), Color(0xFFEFE2D8)], const [0, 0.6, 1]);
    _mauer(c, -6, b.breit + 6, hoch, saat: 9);
    for (var i = 0; i < (weit ? 7 : 3); i++) {
      final x = weit ? 9.0 + i * (b.breit - 18) / 6 : m - 20 + 20.0 * i, r = Rect.fromCenter(center: Offset(x, weit ? -30 : -38), width: 7.4, height: 8);
      c
        ..drawRect(r.inflate(0.9), Paint()..color = steinTief)
        ..drawRect(r, Paint()..color = i % 3 == 1 ? const Color(0xFFFFE3A0) : const Color(0xFF3E4668));
      for (var k = -1; k <= 1; k++) {
        c.drawLine(Offset(x + 2.0 * k, r.top), Offset(x + 2.0 * k, r.bottom), strich(const Color(0xFF2B2E48), 0.5));
      }
      c.drawRRect(RRect.fromLTRBR(r.left - 1.4, r.bottom, r.right + 1.4, r.bottom + 1.6, const Radius.circular(0.7)), Paint()..color = const Color(0xFFF2F7FF));
    }
    Winter.boden(c, b, 80);
    // Der Busch: kahle Zweige oben und unten, dazwischen ein Mantel mit Zopfmuster. Er friert ein wenig.
    final bx = m + (weit ? 8 : 5), zu = n + (n > 0 ? sanft(da, 0, 0.3) - 1 : 0), friert = 0.35 * (1 - zu / 3) * math.sin(t * 27);
    schein(c, Offset(bx, -13), 30, const Color(0xFFFFB3CC), 0.45);
    c
      ..save()
      ..translate(bx + friert, 4);
    for (var i = 0; i < 15; i++) {
      final w = -math.pi / 2 + (i - 7) * 0.155, l = 24 + 5 * wuerfel(i + 3), hin = Offset(math.cos(w) * l * 0.95, math.sin(w) * l);
      c
        ..drawPath(Path()..moveTo((i - 7) * 0.4, 0)..quadraticBezierTo(hin.dx * 0.3, hin.dy * 0.6, hin.dx, hin.dy), strich(const Color(0xFF6E5648), 0.9))
        ..drawLine(hin * 0.86, hin * 0.86 + Offset(2 * math.cos(w - 0.7), 2.6 * math.sin(w - 0.7)), strich(const Color(0xFF6E5648), 0.6))
        ..drawOval(Rect.fromCenter(center: hin + const Offset(0, -0.4), width: 2.6, height: 1.4), Paint()..color = const Color(0xFFF4F8FF));
    }
    const rosa = Color(0xFFF58FB4), rosaTief = Color(0xFFD9668F), rosaHell = Color(0xFFFFB9D0);
    final leib = Path()..moveTo(-11, -2.4)..cubicTo(-15.4, -8, -15, -17, -9, -20.6)..quadraticBezierTo(0, -23, 9, -20.6)..cubicTo(15, -17, 15.4, -8, 11, -2.4)..quadraticBezierTo(0, 0.4, -11, -2.4)..close();
    c
      ..drawPath(leib, Paint()..color = rosa)
      ..save()
      ..clipPath(leib);
    for (var i = -6; i <= 6; i++) {
      if (i == 0) continue;
      final x = i * 2.6;
      for (var k = 0; k < 9; k++) {
        final y = -22 + 2.6 * k;
        c.drawPath(Path()..moveTo(x - 0.9, y)..lineTo(x, y + 1.3)..lineTo(x + 0.9, y), strich(i.isEven ? rosaTief : rosaHell, 0.5));
      }
    }
    // Vorn klafft er noch auf, Knopf für Knopf geht er zu.
    final spalt = 3.4 * (1 - zu / 3);
    if (spalt > 0.05) c.drawPath(Path()..moveTo(-spalt * 0.5, -23)..lineTo(spalt * 0.5, -23)..lineTo(spalt * 1.1, 1)..lineTo(-spalt * 1.1, 1)..close(), Paint()..color = const Color(0xFF5E4A44));
    c
      ..drawLine(Offset(spalt * 0.5, -22), Offset(spalt * 1.1, 0), strich(rosaTief, 1))
      ..restore();
    for (var i = 0; i < 3; i++) {
      final y = -16.6 + 5.6 * i, an = n > i ? (n == i + 1 ? Curves.easeOutBack.transform(sanft(da, 0, 0.3)) : 1.0) : 0.0, x = 0.9 + spalt * (0.6 + 0.2 * i) * (1 - an);
      c
        ..drawCircle(Offset(x, y), 1.5 + 0.3 * (an > 0 && n == i + 1 ? stoss(da, 0.4) : 0), Paint()..color = const Color(0xFFFFF3D6))
        ..drawCircle(Offset(x - 0.45, y), 0.25, Paint()..color = rosaTief)
        ..drawCircle(Offset(x + 0.45, y), 0.25, Paint()..color = rosaTief);
    }
    // Rollkragen, Saum, zwei Taschen. In einer sitzt jemand.
    c
      ..drawRRect(RRect.fromLTRBR(-9.8, -23, 9.8, -19.4, const Radius.circular(1.7)), Paint()..color = rosaHell)
      ..drawRRect(RRect.fromLTRBR(-12, -3.6, 12, -0.8, const Radius.circular(1.3)), Paint()..color = rosaHell);
    for (var i = -4; i <= 4; i++) {
      c.drawLine(Offset(i * 2.1, -22.4), Offset(i * 2.1, -20), strich(rosaTief, 0.4));
    }
    final schaut = 0.6 + 0.4 * math.sin(t * 0.9);
    c
      ..save()
      ..clipRect(const Rect.fromLTRB(-14, -22, -2, -9.2));
    Garten.spatz(c, Offset(-7.4, -7.2 + 2 * (1 - schaut)), t, links: n.isOdd, g: 1.05);
    c.restore();
    for (final x in const [-7.4, 7.4]) {
      c
        ..drawRRect(RRect.fromLTRBR(x - 3.4, -9.4, x + 3.4, -4.6, const Radius.circular(0.9)), Paint()..color = rosaTief)
        ..drawRRect(RRect.fromLTRBR(x - 3.6, -10, x + 3.6, -8.6, const Radius.circular(0.6)), Paint()..color = rosaHell);
    }
    c.restore();
    // Du kniest dich nicht hin, aber beinahe.
    final dx = bx - (weit ? 25 : 21), greift = n > 0 ? 0.6 + 0.4 * stoss(da, 0.5) : 0.3;
    c
      ..save()
      ..translate(dx, 6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.16 + 0.08 * greift, nickt: 0.1, hand: Offset.lerp(const Offset(4, -12), const Offset(9, -14.4), greift), andere: const Offset(5, -13));
    c.restore();
    schnee(c, b, t, flocken: 30, wind: 1.4, tempo: 4);
    c.restore();
  }
}
