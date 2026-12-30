import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'winter.dart';

/// Abendfrieden im Winter: eine leere Straßenbahn, eine Lupe um Mitternacht, eine Kante, die zu gerade ist, und ein Weg wie
/// mit dem Lineal.
class AnkunftDieBlattlaus extends Ankunftsbild {
  AnkunftDieBlattlaus(super.look);

  static const _lupe = 1, _kante = 2, _tor = 3;

  @override
  List<String> get atmo => const ['atmo_schneemorgen', 'atmo_buero', 'atmo_buero', 'atmo_schneemorgen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_af8_hinaus, Icons.tram_outlined, dauer: 7, ab: 0.8, klang: (n) {
      if (n == 1) Klang.instanz.spiele('strab_klingel', varianten: 1, laut: 0.5);
      if (n == 14) Klang.instanz.spiele('strab_bremse', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 1, nach: 1.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_af8_lupe, Icons.search_rounded, dauer: 2.8, weg: 0.65, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.4);
      if (n == 18) Klang.instanz.spiele('ticken', varianten: 1, laut: 0.35);
    })),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_af8_kante, Icons.straighten_rounded, dauer: 2.4, weg: 0.6, ab: 0.6, klang: (n) {
      if (n % 6 == 1) Klang.instanz.spiele('hand_streichen', varianten: 3, laut: 0.35);
      if (n == 20) Klang.instanz.spiele('ding_pendel', varianten: 1, laut: 0.35);
    })),
    Augenblick(zeile: 3, nach: 2.2, tat: Tat.halten((l) => l.ankunft_af8_weg, Icons.directions_walk_rounded, dauer: 5, ab: 1.4, klang: (n) {
      if (n == 1) Klang.instanz.spiele('gitter', varianten: 1, laut: 0.35);
      if (n > 1 && n.isOdd) Klang.instanz.spiele('schritt_schnee', varianten: 4, laut: 0.5);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = a.i == _tor ? buehne(c, s, sicht: 62, boden: 0.5, bodenSchmal: 0.4) : buehne(c, s, sicht: 62);
    switch (a.i) {
      case _lupe:
        _maleLupe(c, b, a);
      case _kante:
        _maleKante(c, b, a);
      case _tor:
        _maleTor(c, b, a);
      default:
        _maleBahn(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Nur eine Person steigt aus

  /// Ein gelbroter Wagen, die Mitte unten in [o], 58 lang. [tuer] schiebt die vordere Tür auf.
  static void _wagen(Canvas c, Offset o, double t, double weg, {double tuer = 0, void Function(Canvas c)? drin}) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    schein(c, const Offset(0, -16), 40, Garten.warm, 0.3);
    c
      // Stromabnehmer und Draht.
      ..drawPath(Path()..moveTo(-3, -31)..lineTo(4, -36)..lineTo(-2, -41), strich(const Color(0xFF2B2E48), 0.9))
      ..drawRRect(RRect.fromLTRBR(-27, -32, 27, -29, const Radius.circular(1.4)), Paint()..color = const Color(0xFFDDE8F6))
      ..drawRRect(RRect.fromLTRBR(-29, -30, 29, -3, const Radius.circular(3)), Paint()..color = const Color(0xFFF2C64A))
      ..drawRect(const Rect.fromLTRB(-29, -13, 29, -4.4), Paint()..color = const Color(0xFFC8433C))
      ..drawRect(const Rect.fromLTRB(-29, -13.6, 29, -12.6), Paint()..color = const Color(0xFFF7EFD9));
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTRB(-26.0 + 10.4 * i, -27, -17.4 + 10.4 * i, -15.4);
      c
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)), Paint()..color = const Color(0xFFFFE6A8))
        ..drawRect(Rect.fromLTRB(r.left + 1.4, r.bottom - 4, r.right - 1.4, r.bottom), Paint()..color = const Color(0xFFB9785A));
    }
    drin?.call(c);
    for (var i = 0; i < 4; i++) {
      c.drawRRect(RRect.fromLTRBR(-26.0 + 10.4 * i, -27, -17.4 + 10.4 * i, -15.4, const Radius.circular(1)), strich(const Color(0xFF9A3430), 0.7));
    }
    final auf = 7.4 * tuer;
    c
      ..drawRect(const Rect.fromLTRB(17, -27, 26, -4), Paint()..color = const Color(0xFFFFE6A8))
      ..drawRect(Rect.fromLTRB(17 - auf, -27, 26 - auf, -4), Paint()..color = const Color(0xFFC8433C))
      ..drawRRect(RRect.fromLTRBR(18.2 - auf, -25.6, 24.8 - auf, -14, const Radius.circular(0.8)), Paint()..color = const Color(0xFFFFE6A8))
      ..drawCircle(const Offset(28, -8.6), 1.4, Paint()..color = const Color(0xFFFFF6CF));
    schein(c, const Offset(31, -8.6), 12, const Color(0xFFFFF6CF), 0.6);
    for (final x in const [-20.0, -12.0, 9.0, 17.0]) {
      c.drawCircle(Offset(x, -2), 2.6, Paint()..color = const Color(0xFF2B2E48));
      for (var k = 0; k < 3; k++) {
        final w = weg / 2.6 + k * math.pi / 3;
        c.drawLine(Offset(x - 2 * math.cos(w), -2 - 2 * math.sin(w)), Offset(x + 2 * math.cos(w), -2 + 2 * math.sin(w)), strich(const Color(0xFF8E98B0), 0.4));
      }
    }
    c.restore();
  }

  void _maleBahn(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.16 : 0.96), t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), m = b.breit / 2, faehrt = Curves.easeInOutSine.transform(math.min(1, p / 0.8)), weg = 230.0 * faehrt, steigt = sanft(p, 0.84, 1), ort = m - (weit ? 6 : 2);
    verlauf(c, Rect.fromLTRB(-70, -b.hoch - 2, b.breit + 70, 2), const [Color(0xFF7FA0CC), Color(0xFFBDD0E6), Color(0xFFF7DDC4)], const [0, 0.6, 1]);
    // Erst Häuser, dann immer weniger, dann nur noch Schnee und Hecken.
    c.save();
    c.translate(-weg * 0.5, 0);
    for (var i = 0; i < 9; i++) {
      final x = -34.0 + i * 24, h = (30 - 2.4 * i) * (0.8 + 0.4 * wuerfel(i));
      if (h < 9) continue;
      c
        ..drawRect(Rect.fromLTRB(x, -h, x + 21, 1), Paint()..color = mische(const Color(0xFFB08A94), const Color(0xFF8FA0C0), wuerfel(i + 3)))
        ..drawPath(Path()..moveTo(x - 1.4, -h)..lineTo(x + 10.5, -h - 9)..lineTo(x + 22.4, -h)..close(), Paint()..color = const Color(0xFFEAF1FA));
      for (var k = 0; k < 4; k++) {
        final o = Offset(x + 3.4 + (k % 2) * 9, -h + 4 + (k ~/ 2) * 9);
        if (o.dy > -7) continue;
        c.drawRect(Rect.fromLTWH(o.dx, o.dy, 4.6, 5.4), Paint()..color = wuerfel(i * 5 + k) > 0.45 ? const Color(0xFFFFE3A0) : const Color(0xFF5E6A8E));
      }
    }
    c.restore();
    c.drawPath(huegel(-70, b.breit + 70, 7, 4, 16, weg * 0.02), Paint()..color = const Color(0xFFDCE8F5));
    Winter.boden(c, b, weg);
    // Die Haltestelle am Ende: Schild, Bank, Hecke mit Schneehaube.
    final hx = ort + 40 + 230 - weg;
    if (hx < b.breit + 60) {
      c
        ..drawRect(Rect.fromLTRB(hx + 12, -14, hx + 160, 1), Paint()..color = const Color(0xFF4F7A5E))
        ..drawRRect(RRect.fromLTRBR(hx + 11, -17, hx + 160, -13, const Radius.circular(1.8)), Paint()..color = const Color(0xFFF2F7FF))
        ..drawLine(Offset(hx, 1), Offset(hx, -25), strich(const Color(0xFF5E6A8E), 1))
        ..drawCircle(Offset(hx, -28), 4.4, Paint()..color = const Color(0xFFF2C64A))
        ..drawCircle(Offset(hx, -28), 4.4, strich(const Color(0xFF2F7A4A), 1))
        ..drawPath(Path()..moveTo(hx - 3.4, -31.6)..quadraticBezierTo(hx, -35, hx + 3.4, -31.6)..close(), Paint()..color = const Color(0xFFF2F7FF));
      schreibe(c, 'H', Offset(hx, -28), gross: 5, farbe: const Color(0xFF2F7A4A));
    }
    // Schienen und Draht.
    c
      ..drawRect(Rect.fromLTRB(-70, 1.6, b.breit + 70, 2.6), Paint()..color = const Color(0xFF7C8AA8))
      ..drawLine(Offset(-70, -41), Offset(b.breit + 70, -41), strich(const Color(0xFF5E6A8E), 0.35));
    for (var i = 0; i < 9; i++) {
      final x = i * 48.0 - weg - 20;
      if (x < -10 || x > b.breit + 10) continue;
      c.drawLine(Offset(x, 0), Offset(x, -44), strich(const Color(0xFF5E6A8E), 0.9));
    }
    final ab = p >= 1 && f > 1.2 ? 26 * math.pow(f - 1.2, 2).toDouble() : 0.0;
    _wagen(c, Offset(ort - ab, 2.6 + 0.2 * math.sin(t * 13) * (faehrt > 0 && faehrt < 1 ? 1 : 0)), t, weg - ab, tuer: steigt * (f > 0.9 ? 1 - sanft(f, 0.9, 1.2) : 1), drin: (c) {
      // Ein einziger Fahrgast, am letzten Fenster.
      if (steigt > 0.02) return;
      c
        ..save()
        ..clipRect(const Rect.fromLTRB(-5.2, -27, 3.4, -15.4))
        ..translate(-1.4, 1.6);
      _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, schatten: false);
      c.restore();
    });
    if (steigt > 0.02) {
      final x = ort + 22 + (weit ? 22 : 1) * steigt;
      c
        ..save()
        ..translate(x, 2 + 4.6 * steigt);
      _du.male(c, weg: x, tempo: steigt < 1 ? 0.7 : 0, licht: 1, zeit: t);
      c.restore();
    }
    schnee(c, b, t, flocken: 40, wind: 2 + 14 * a.tempo * (p < 0.8 ? 1 : 0), tempo: 6);
    c.restore();
  }

  // ------------------------------------------------------------------ Gestern Nacht, mit einer Lupe

  /// Der halbe Zettel, die Mitte in [o], 30 breit. Lesen kann man ihn nicht, nur die Kanten.
  static void _halber(Canvas c, {double glanz = 0}) {
    final r = Rect.fromLTRB(-15, -10, 15, 9);
    c
      ..drawRect(r.shift(const Offset(0.7, 1)), Paint()..color = const Color(0x66000000))
      ..drawRect(r, Paint()..color = const Color(0xFFFFF6DC));
    for (var i = 0; i < 2; i++) {
      Burg.zeile(c, Offset(-11, -4.6 + 6.4 * i), i == 0 ? 21 : 11, const Color(0xFF3F5C3A), saat: i + 3, d: 0.6);
    }
    if (glanz > 0) c.drawLine(const Offset(-15, 9), const Offset(15, 9), strich(const Color(0xFFFFD35C).withValues(alpha: glanz), 0.9));
  }

  void _maleLupe(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_lupe), oy = weit ? -28.0 : -36.0, g = weit ? 1.7 : 1.5;
    // Der Küchentisch bei Nacht, ein Lampenkegel, draußen fällt Schnee.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF3A2C40));
    for (var i = -1; i < 12; i++) {
      c.drawLine(Offset(-2, -b.hoch + 11.0 * i), Offset(b.breit + 2, -b.hoch + 11.0 * i + 1), strich(const Color(0xFF2E2234), 0.8));
    }
    schein(c, Offset(m, oy), 60, Garten.warm, 0.62);
    // Dein Mantel hängt über der Tischkante, die Tasche steht offen.
    final mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
    if (weit) {
      c
        ..drawPath(Path()..moveTo(-2, 14)..lineTo(-2, -34)..quadraticBezierTo(m - 62, -40, m - 52, -22)..quadraticBezierTo(m - 46, -4, m - 52, 14)..close(), Paint()..color = mantel)
        ..drawPath(Path()..moveTo(m - 72, -18)..lineTo(m - 57, -20)..lineTo(m - 56, -6)..lineTo(m - 71, -4)..close(), Paint()..color = mische(mantel, Colors.black, 0.18))
        ..drawLine(Offset(m - 72, -18), Offset(m - 57, -20), strich(mische(mantel, Colors.black, 0.5), 1.2));
    }
    c
      ..save()
      ..translate(m, oy)
      ..rotate(-0.05)
      ..scale(g);
    _halber(c);
    c.restore();
    // Die Lupe fährt an der unteren Kante entlang. Unter dem Glas ist alles doppelt so groß.
    final l = Offset(m + (-13 + 26 * p) * g, oy + (7 + math.sin(t * 1.3) * 0.4) * g + (weit ? 1 - 2 * p : 0)), rr = weit ? 13.0 : 11.0;
    c
      ..drawCircle(l + const Offset(1, 1.6), rr + 1.4, Paint()..color = const Color(0x55000000))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: l, radius: rr)))
      ..drawRect(Rect.fromCircle(center: l, radius: rr), Paint()..color = const Color(0xFF6A5046))
      ..translate(l.dx, l.dy)
      ..scale(2)
      ..translate(-l.dx, -l.dy)
      ..translate(m, oy)
      ..rotate(-0.05)
      ..scale(g);
    _halber(c, glanz: 0.6 * p);
    // Papierfasern, die man nur so sieht.
    for (var i = 0; i < 30; i++) {
      final o = Offset(-14 + 28 * wuerfel(i + 2), -8 + 16 * wuerfel(i + 40));
      c.drawLine(o, o + Offset(0.7, 0.3 * math.sin(i * 2.0)), strich(const Color(0x33806040), 0.12));
    }
    c
      ..restore()
      ..drawCircle(l, rr, Paint()..color = const Color(0x1AFFFFFF))
      ..drawArc(Rect.fromCircle(center: l, radius: rr * 0.78), -2.6, 0.9, false, strich(const Color(0x88FFFFFF), 1))
      ..drawCircle(l, rr, strich(const Color(0xFFD7AE5C), 1.7));
    final stiel = l + Offset(rr * 0.74, rr * 0.74), hand = l + Offset(rr * 0.74 + 11, rr * 0.74 + 11), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
    c
      ..drawLine(stiel, hand, strich(const Color(0xFF5E3A24), 2.8))
      ..drawLine(hand + const Offset(5, 5), hand + const Offset(36, 34), strich(mische(mantel, const Color(0xFFF1EADC), 0.75), 11))
      ..drawOval(Rect.fromCenter(center: hand + const Offset(3, 3), width: 12, height: 10), Paint()..color = haut)
      ..drawLine(hand + const Offset(-1, 2.6), hand + const Offset(-4, -1), strich(haut, 2.8));
    c.restore();
  }

  // ------------------------------------------------------------------ Sparsam

  void _maleKante(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_kante), f = a.fertigHer(_kante), oy = weit ? -20.0 : -28.0, hb = weit ? 46.0 : 27.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF3A2C40));
    for (var i = -1; i < 12; i++) {
      c.drawLine(Offset(-2, -b.hoch + 11.0 * i), Offset(b.breit + 2, -b.hoch + 11.0 * i + 1), strich(const Color(0xFF2E2234), 0.8));
    }
    schein(c, Offset(m, oy - 8), 66, Garten.warm, 0.6);
    // Sehr nah: links eine Kante, die gerissen ist, unten eine, die es nicht ist.
    final blatt = Path()..moveTo(m - hb, oy - 26);
    for (var i = 1; i <= 9; i++) {
      blatt.lineTo(m - hb + (i.isOdd ? 1.5 : -0.6) + 1.4 * wuerfel(i), oy - 26 + 26 * i / 9);
    }
    blatt
      ..lineTo(m + hb, oy)
      ..lineTo(m + hb + 1, oy - 26)
      ..close();
    c
      ..drawPath(blatt.shift(const Offset(1, 1.6)), Paint()..color = const Color(0x66000000))
      ..drawPath(blatt, Paint()..color = const Color(0xFFFFF6DC));
    Burg.zeile(c, Offset(m - hb + 9, oy - 11), hb * 0.9, const Color(0xFF3F5C3A), saat: 4, d: 1.3);
    // Die Kante leuchtet hinter deinem Finger auf, wie mit dem Lineal gezogen.
    final x = m - hb + 3 + (2 * hb - 8) * p;
    c.drawLine(Offset(m - hb + 1.6, oy), Offset(x, oy), strich(const Color(0xFFFFD35C), 0.9));
    if (f > 0) {
      final w = sanft(f, 0.1, 0.8), glanz = m - hb + 2 * hb * ((f * 0.5) % 1);
      schein(c, Offset(glanz, oy), 9, const Color(0xFFFFF3C4), 0.8 * w);
      // Ein Lineal legt sich an. Es passt genau.
      final ly = oy + 1 + 16 * (1 - w);
      c.drawRect(Rect.fromLTRB(m - hb - 6, ly, m + hb + 8, ly + 6), Paint()..color = const Color(0xFFE2B45C).withValues(alpha: w));
      for (var i = 0; i < 40; i++) {
        final lx = m - hb - 5 + i * (2 * hb + 12) / 40;
        c.drawLine(Offset(lx, ly), Offset(lx, ly + (i % 5 == 0 ? 2.6 : 1.5)), strich(Garten.tinte.withValues(alpha: 0.8 * w), 0.3));
      }
    }
    // Damals: ein Gedanke, ein Wort, falsch.
    final worte = saetze[2].trim().split(RegExp(r'[:.]')).where((s) => s.trim().isNotEmpty).toList(), wort = worte.last.trim(), go = Offset(m + (weit ? 20 : -10), weit ? oy - 27 : oy - 33);
    Burg.gedanke(c, go, 32, 11, Offset(m + (weit ? 44 : 22), oy + 8), sanft(a.her(_kante), 0.3, 0.7));
    schreibe(c, wort, go, gross: 4.6, farbe: Garten.tinte, stil: Burg.hand, alpha: sanft(a.her(_kante), 0.5, 0.8));
    if (f > 0.7) {
      final w = sanft(f, 0.7, 1.1);
      c.drawLine(go + const Offset(-12, 1.4), go + Offset(-12 + 24 * w, 1.4 - 2.8 * w), strich(Garten.rot, 1));
    }
    if (f < 0.5) {
      final weg = f > 0 ? sanft(f, 0, 0.5) : 0.0, haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), h = Offset(x, oy + 0.4 + 0.3 * math.sin(t * 3)) + Offset(20 * weg, 26 * weg);
      c
        ..drawLine(h + const Offset(13, 15), h + const Offset(42, 48), strich(mantel, 13))
        ..drawOval(Rect.fromCenter(center: h + const Offset(9.6, 10.4), width: 13.6, height: 12.6), Paint()..color = haut)
        ..drawLine(h + const Offset(6, 7), h + const Offset(0.6, 1), strich(haut, 3.8));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Vollkommen gerade

  void _maleTor(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_tor), b = Villa.naeher(c, b0, weit ? 1.04 : 0.98), m = b.breit / 2, t = a.zeit, offen = sanft(p, 0, 0.14);
    verlauf(c, Rect.fromLTRB(-70, -b.hoch - 2, b.breit + 70, 2), const [Color(0xFF7FA0CC), Color(0xFFBDD0E6), Color(0xFFF7E2CC)], const [0, 0.6, 1]);
    c.drawPath(huegel(-10, b.breit + 10, 11, 4, 16, 2), Paint()..color = const Color(0xFFDCE8F5));
    // Lauben mit dicken Mützen aus Schnee.
    for (var i = -3; i <= 3; i++) {
      if (i == 0) continue;
      final x = m + i * 26.0 - 7, f = const [Color(0xFF5E9AA8), Color(0xFFC98A9A), Color(0xFFE2B45C)][(i + 3) % 3];
      c
        ..drawRect(Rect.fromLTRB(x, -12, x + 14, 0), Paint()..color = f)
        ..drawPath(Path()..moveTo(x - 2.4, -11)..quadraticBezierTo(x + 1, -20, x + 7, -21)..quadraticBezierTo(x + 13, -20, x + 16.4, -11)..close(), Paint()..color = const Color(0xFFF4F8FF))
        ..drawRect(Rect.fromLTRB(x + 4, -8.6, x + 9, -4), Paint()..color = const Color(0xFF5E6A8E));
    }
    // Nur ganz hinten raucht ein Schornstein.
    for (var i = 0; i < 4; i++) {
      final z = (t * 0.25 + i / 4) % 1;
      c.drawCircle(Offset(m + 1 + 4 * z + math.sin(z * 5), -17 - 14 * z), 1.2 + 2.4 * z, Paint()..color = Colors.white.withValues(alpha: 0.6 * (1 - z)));
    }
    c
      ..drawRect(Rect.fromLTRB(m - 6, -11, m + 7, 0), Paint()..color = const Color(0xFF8A6A50))
      ..drawPath(Path()..moveTo(m - 8, -10)..quadraticBezierTo(m - 4, -18, m + 0.6, -18.4)..quadraticBezierTo(m + 5, -18, m + 9, -10)..close(), Paint()..color = const Color(0xFFF4F8FF))
      ..drawRect(Rect.fromLTRB(m - 3, -7.6, m + 2, -3.4), Paint()..color = Garten.warm);
    schein(c, Offset(m, -5), 10, Garten.warm, 0.5);
    verlauf(c, Rect.fromLTRB(-4, 0, b.breit + 4, b.tief + 2), const [Color(0xFFE6EFFA), Color(0xFFBCCDE8), Color(0xFF3E4E74)], const [0, 0.5, 1]);
    // Der Weg, wie mit dem Lineal: zwei schnurgerade Kanten bis zum Horizont.
    final tief = b.tief + 2, ho = weit ? 17.0 : 15.0;
    c
      ..drawPath(Path()..moveTo(m - 1.6, 0)..lineTo(m + 1.6, 0)..lineTo(m + ho, tief)..lineTo(m - ho, tief)..close(), Paint()..color = const Color(0xFF9A9088))
      ..drawPath(Path()..moveTo(m - 1.6, 0)..lineTo(m - ho, tief)..lineTo(m - ho - 5, tief)..lineTo(m - 2.4, 0)..close(), Paint()..color = const Color(0xFF9FB3D6))
      ..drawPath(Path()..moveTo(m + 1.6, 0)..lineTo(m + ho, tief)..lineTo(m + ho + 5, tief)..lineTo(m + 2.4, 0)..close(), Paint()..color = const Color(0xFFCBD9EE));
    for (var i = 0; i < 9; i++) {
      final z = math.pow((i + 1) / 9, 2.2).toDouble(), y = tief * z, w = 1.6 + (ho - 1.6) * z;
      c.drawLine(Offset(m - w, y), Offset(m + w, y), strich(const Color(0xFF7E766E), 0.2 + 0.5 * z));
    }
    // Links und rechts stehen Zwerge bis zum Bart im Schnee, in gleichen Abständen.
    for (final (i, z) in const [0.16, 0.36, 0.66].indexed) {
      for (final s in const [-1.0, 1.0]) {
        final w = 1.6 + (ho - 1.6) * z, o = Offset(m + s * (w + 4 + 9 * z), tief * z + 0.8);
        Garten.zwerg(c, o, g: 0.35 + 0.8 * z, jacke: Garten.bunt[(i * 2 + (s > 0 ? 1 : 0)) % 5], schnee: 1, schaut: -s, glanz: 0.3 * math.max(0, math.sin(t * 1.3 + i + s)));
        c.drawOval(Rect.fromCenter(center: o + Offset(0, 0.4), width: 14 * (0.35 + 0.8 * z), height: 5 * (0.35 + 0.8 * z)), Paint()..color = const Color(0xFFE6EFFA));
      }
    }
    // Du gehst hinunter und wirst kleiner. Neben dir misst ein Zollstock mit, nur in deinem Kopf.
    final z = 0.62 - 0.56 * sanft(p, 0.14, 1), y = tief * z, g = 0.3 + 1.15 * z;
    c
      ..save()
      ..translate(m, y)
      ..scale(g);
    _vonHinten(c, t, a.tempo, p);
    c.restore();
    // Das Tor steht ganz vorn und geht auf.
    final tx = weit ? 27.0 : 24.0, unten = weit ? 13.0 : 15.0;
    for (final s in const [-1.0, 1.0]) {
      final px = m + s * tx, breite = tx * (1 - 0.86 * offen);
      for (var i = 0; i <= 5; i++) {
        final x = px - s * breite * i / 5, hoch = 24.0 + 5 * i / 5, yy = unten + 2.4 * offen * i / 5;
        c.drawLine(Offset(x, yy), Offset(x, yy - hoch), strich(const Color(0xFF2F6A4A), 1.1));
        c.drawCircle(Offset(x, yy - hoch - 0.6), 0.9, Paint()..color = const Color(0xFFF4F8FF));
      }
      c
        ..drawLine(Offset(px, unten - 5), Offset(px - s * breite, unten - 5 + 2.4 * offen), strich(const Color(0xFF2F6A4A), 1.2))
        ..drawLine(Offset(px, unten - 20), Offset(px - s * breite, unten - 20 + 2.4 * offen), strich(const Color(0xFF2F6A4A), 1.2))
        ..drawRect(Rect.fromLTRB(px - 1.8, -20, px + 1.8, unten + 1), Paint()..color = const Color(0xFF3E7A5A))
        ..drawPath(Path()..moveTo(px - 3, -19.4)..quadraticBezierTo(px, -26, px + 3, -19.4)..close(), Paint()..color = const Color(0xFFF4F8FF));
      final von = s < 0 ? -6.0 : px + 2, bis = s < 0 ? px - 2 : b.breit + 6;
      if (bis > von) {
        c
          ..drawRect(Rect.fromLTRB(von, -7, bis, unten + 2), Paint()..color = const Color(0xFF4F7A5E))
          ..drawRRect(RRect.fromLTRBR(von, -11, bis, -5, const Radius.circular(2)), Paint()..color = const Color(0xFFF4F8FF))
          ..drawRect(Rect.fromLTRB(von, unten, bis, tief), Paint()..color = const Color(0xFFD3DFF2));
      }
    }
    schnee(c, b, t, flocken: 30, wind: 1.4, tempo: 5);
    c.restore();
  }

  /// Du von hinten: Mantel, Schal, Hut. Füße im Nullpunkt, 26 hoch.
  void _vonHinten(Canvas c, double t, double tempo, double p) {
    final mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), tief = mische(mantel, Garten.tinte, 0.35), schritt = math.sin(p * 60) * tempo;
    c
      ..drawOval(const Rect.fromLTRB(-7, -0.8, 7, 1), Paint()..color = const Color(0x44203050))
      ..drawLine(const Offset(-1.8, -9), Offset(-1.8, -0.8 - 1.6 * math.max(0, schritt)), strich(const Color(0xFF23202A), 2.6))
      ..drawLine(const Offset(1.8, -9), Offset(1.8, -0.8 - 1.6 * math.max(0, -schritt)), strich(const Color(0xFF23202A), 2.6))
      ..drawLine(const Offset(-4, -19), Offset(-5.4, -11 + schritt), strich(tief, 2.4))
      ..drawLine(const Offset(4, -19), Offset(5.4, -11 - schritt), strich(tief, 2.4))
      ..drawPath(Path()..moveTo(-3, -21.4)..quadraticBezierTo(-5, -20, -4.4, -14)..lineTo(-5.2, -7)..lineTo(5.2, -7)..lineTo(4.4, -14)..quadraticBezierTo(5, -20, 3, -21.4)..close(), Paint()..color = mantel)
      ..drawRect(const Rect.fromLTRB(-4.5, -14.6, 4.5, -13.4), Paint()..color = tief)
      ..drawRRect(RRect.fromLTRBR(-2.8, -22.4, 2.8, -20.2, const Radius.circular(0.9)), Paint()..color = const Color(0xFFEADFC6))
      ..drawOval(const Rect.fromLTRB(-2.4, -26.2, 2.4, -21.4), Paint()..color = Color(0xFF000000 | int.parse(look.hair.substring(1), radix: 16)))
      ..drawPath(Path()..moveTo(-2.6, -25)..quadraticBezierTo(-2.4, -29, 0, -28.4)..quadraticBezierTo(2.4, -29, 2.6, -25)..close(), Paint()..color = tief)
      ..drawOval(const Rect.fromLTRB(-4.8, -25.8, 4.8, -24.2), Paint()..color = tief);
  }
}
