import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import 'gewoelbekeller.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, sechs Uhr: ein Streuwagen über allen Schläfern, ein Bericht, der stimmt, neun Briefkästen und ein gerader Rand.
class AnkunftEtwasFehlt extends Ankunftsbild {
  AnkunftEtwasFehlt(super.look);

  static const _bericht = 1, _kasten = 2, _rand = 3;

  @override
  List<String> get atmo => const ['atmo_hundertschlafen', 'atmo_keller'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.6, tat: Tat.halten((l) => l.ankunft_sk8_zuhoeren, Icons.hearing_rounded, dauer: 5, ab: 0.6, klang: (n) {
      if (n % 3 == 1) Klang.instanz.spiele('schritt_kies', varianten: 4, laut: 0.25 + 0.03 * math.min(n, 20 - n), spuerbar: false);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sk8_bericht, Icons.description_outlined, richtung: AxisDirection.up, dauer: 2, weg: 0.45, ab: 0.6, klang: (n) {
      if (n == 4) Klang.instanz.spiele('zettel', varianten: 3, laut: 0.6);
    })),
    Augenblick(zeile: 2, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sk8_anlegen, Icons.join_full_rounded, richtung: AxisDirection.up, dauer: 2.4, weg: 0.45, ab: 1, klang: (n) {
      if (n == 19) Klang.instanz.spiele('geruecht_heil', varianten: 1, laut: 0.45);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_sk8_rand, Icons.straighten_rounded, dauer: 3, weg: 0.7, ab: 0.8, klang: (n) {
      if (n % 5 == 2) Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.25, tonhoehe: 1 + 0.02 * n);
    })),
  ];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _bericht:
        _maleBericht(c, b, a);
      case _kasten:
        _maleKasten(c, b, a);
      case _rand:
        _maleRand(c, b, a);
      default:
        _maleStreuwagen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Endlich

  void _maleStreuwagen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.02 : 0.82), m = b.breit / 2, t = a.zeit, p = a.anteil(0), decke = -27.0;
    Keller.raum(c, b, m, t, an: 0.42, kette: false);
    // Oben die Straße, dazwischen die Erde.
    verlauf(c, Rect.fromLTRB(-4, -b.hoch - 4, b.breit + 4, decke - 8), const [Color(0xFF1A2248), Color(0xFF4A5488), Color(0xFF9A86A8)]);
    c
      ..drawRect(Rect.fromLTRB(-4, decke - 9, b.breit + 4, decke + 1), Paint()..color = const Color(0xFF3E2C38))
      ..drawRect(Rect.fromLTRB(-4, decke - 10, b.breit + 4, decke - 8), Paint()..color = const Color(0xFFD9E2F0))
      ..drawRect(Rect.fromLTRB(-4, decke, b.breit + 4, decke + 1.6), Paint()..color = Keller.fuge);
    for (var i = 0; i < 30; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(b.breit * wuerfel(i), decke - 6 + 5 * wuerfel(i + 30)), width: 3.4, height: 1.8), Paint()..color = const Color(0xFF574152));
    }
    for (var i = 0; i < 40; i++) {
      final z = (t * 0.12 + wuerfel(i + 60)) % 1;
      c.drawCircle(Offset(b.breit * wuerfel(i) + 3 * math.sin(t + i), -b.hoch + (b.hoch + decke - 10) * z), 0.4, Paint()..color = Colors.white.withValues(alpha: 0.8));
    }
    final schacht = [m - (weit ? 34.0 : 14), m + (weit ? 26 : 13)], wx = -30 + (b.breit + 60) * p;
    for (final x in schacht) {
      c.drawPath(Path()..moveTo(x - 3.4, decke - 9)..lineTo(x + 3.4, decke - 9)..lineTo(x + 6, decke + 6)..lineTo(x - 6, decke + 6)..close(), Paint()..color = const Color(0xFF8E88A8));
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTWH(x - 3 + 1.4 * i, decke - 9.6, 0.5, 2), Paint()..color = Keller.tinte);
      }
      c.drawPath(Path()..moveTo(x - 6, decke + 6)..lineTo(x + 6, decke + 6)..lineTo(x + 13, 2)..lineTo(x - 13, 2)..close(), Paint()..color = const Color(0x2EBFC8F0));
      // Ein paar Körner fallen durchs Gitter.
      final seit = (wx - x) / 26;
      for (var i = 0; i < 12; i++) {
        final z = seit - 0.1 * i;
        if (z <= 0 || z >= 1.2) continue;
        c.drawCircle(Offset(x - 4 + 8 * wuerfel(i) * (0.6 + z), decke - 8 + 34 * z * z), 0.4, Paint()..color = const Color(0xFFF3E2C0));
      }
    }
    // Der Streuwagen.
    c
      ..save()
      ..translate(wx, decke - 10 + 0.25 * math.sin(t * 22));
    schein(c, const Offset(14, -4), 13, const Color(0xFFFFF0B8), 0.7);
    schein(c, const Offset(4, -13), 9, const Color(0xFFFF9A2E), 0.5 + 0.4 * math.sin(t * 7));
    c
      ..drawRRect(RRect.fromLTRBR(-14, -9.6, 2, -2.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFFF08A24))
      ..drawPath(Path()..moveTo(-13, -9.6)..quadraticBezierTo(-6, -13.4, 1, -9.6)..close(), Paint()..color = const Color(0xFFE8DCC4))
      ..drawRRect(RRect.fromLTRBR(2.6, -12, 11, -2.4, const Radius.circular(1.2)), Paint()..color = const Color(0xFFF6A03C))
      ..drawRRect(RRect.fromLTRBR(5.4, -10.8, 10.2, -6.8, const Radius.circular(0.8)), Paint()..color = const Color(0xFFBFE0EC))
      ..drawRect(const Rect.fromLTRB(-14, -3, 11.6, -1.6), Paint()..color = Keller.tinte)
      ..drawCircle(const Offset(4, -12.6), 0.9, Paint()..color = const Color(0xFFFFC23C));
    for (final x in const [-10.0, -5.0, 7.0]) {
      c
        ..drawCircle(Offset(x, -1.6), 1.9, Paint()..color = const Color(0xFF14121A))
        ..drawCircle(Offset(x, -1.6), 0.8, Paint()..color = const Color(0xFF9AA6B2));
    }
    for (var i = 0; i < 16; i++) {
      final z = (t * 1.8 + i / 16) % 1;
      c.drawCircle(Offset(-14 - 9 * z, -4 + 4 * z * z + 1.6 * (wuerfel(i) - 0.5)), 0.35, Paint()..color = const Color(0xFFFFF3D8).withValues(alpha: 1 - z));
    }
    c.restore();
    // Unten wird geschlafen.
    Keller.jacken(c, m - (weit ? 6 : 0), weit ? 52 : 38, y: 6);
    const haare = [Color(0xFF2B1D14), Color(0xFFC9A76A), Color(0xFF493222), Color(0xFF1A1412), Color(0xFF7A5638)];
    for (var i = 0; i < 5; i++) {
      final x = m - (weit ? 6 : 0) + (i - 2) * (weit ? 10 : 7.4), wer = i == 3 && a.fertigHer(0) > 0.1, y = 0.8 + (i - 2).abs() * 0.7 + 0.35 * math.sin(t * 1.5 + i * 1.3) - (wer ? 1.2 : 0);
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 5, height: 4.4), Paint()..color = const Color(0xFFE6BE9E))
        ..drawPath(Path()..addArc(Rect.fromCenter(center: Offset(x, y - 0.3), width: 5.4, height: 4.8), math.pi * 0.95, math.pi * 1.1)..close(), Paint()..color = haare[i])
        ..drawArc(Rect.fromCenter(center: Offset(x + 0.8, y + 0.4), width: 1.2, height: 0.7), 0.2, 2.7, false, strich(Keller.tinte, 0.25));
    }
    blase(c, Offset(m - (weit ? 6 : 0) + (weit ? 10 : 7.4), -3), zitat(0), sanft(a.fertigHer(0), 0.2, 0.5), gross: 3.6, links: !weit);
    c.restore();
  }

  // ------------------------------------------------------------------ Du könntest ihn abgeben

  void _maleBericht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_bericht), f = a.fertigHer(_bericht), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), tief = mische(mantel, const Color(0xFF0B0A12), 0.35), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
    Keller.raum(c, b, m, t, an: 0.5, kette: false);
    c
      ..drawPath(Path()..moveTo(m - 40, b.tief + 4)..lineTo(m - 30, -b.hoch - 4)..lineTo(m + 34, -b.hoch - 4)..lineTo(m + 42, b.tief + 4)..close(), Paint()..color = mantel)
      ..drawLine(Offset(m - 20, -b.hoch - 4), Offset(m - 23, b.tief + 4), strich(tief, 1));
    for (var i = 0; i < 4; i++) {
      c
        ..drawCircle(Offset(m - 26, -44 + 16.0 * i), 1.7, Paint()..color = tief)
        ..drawCircle(Offset(m - 26, -44 + 16.0 * i), 0.7, Paint()..color = mantel);
    }
    // Der Bericht kommt aus der Tasche. Ein Stück. Und bleibt dann, wo er ist.
    final y = 3 - 23 * Curves.easeOut.transform(p) + (f > 0 ? 15 * sanft(f, 0.9, 2) : 0);
    c
      ..save()
      ..translate(m + 6, y)
      ..rotate(0.05)
      ..drawRect(const Rect.fromLTRB(-13.4, -14.4, 14.6, 25), Paint()..color = const Color(0x33000000))
      ..drawRect(const Rect.fromLTRB(-14, -15, 14, 25), Paint()..color = const Color(0xFFFBF6E8))
      ..drawRect(const Rect.fromLTRB(-10, -11, 4, -9), Paint()..color = Keller.tinte);
    for (var i = 0; i < 9; i++) {
      c.drawRect(Rect.fromLTRB(-10, -6 + 3.0 * i, 10 - 8 * wuerfel(i + 3), -5.2 + 3.0 * i), Paint()..color = const Color(0x772A1A28));
    }
    c
      ..drawPath(Path()..moveTo(6, -10)..lineTo(8, -8)..lineTo(11.6, -12.6), strich(const Color(0xFF2F9C64), 1.1))
      ..restore();
    if (f < 1.4) {
      final o = Offset(m + 17, y - 4);
      c
        ..drawLine(o + const Offset(4, 5), o + Offset(30, 34), strich(tief, 11))
        ..drawOval(Rect.fromCenter(center: o + const Offset(2.6, 2.4), width: 9.4, height: 8), Paint()..color = haut)
        ..drawLine(o + const Offset(0, 1), o + const Offset(-4.4, -0.6), strich(haut, 2.6));
    }
    // Die Tasche davor.
    c
      ..drawRRect(RRect.fromLTRBR(m - 13, 0, m + 25, 34, const Radius.circular(2)), Paint()..color = tief)
      ..drawRRect(RRect.fromLTRBR(m - 14, -1, m + 26, 5.4, const Radius.circular(1.4)), Paint()..color = mische(mantel, Colors.white, 0.08))
      ..drawRRect(RRect.fromLTRBR(m - 13.2, -0.2, m + 25.2, 4.6, const Radius.circular(1.2)), strich(tief, 0.35))
      ..restore();
  }

  // ------------------------------------------------------------------ Auch der hat gestimmt

  void _maleKasten(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.98), m = b.breit / 2, t = a.zeit, p = Curves.easeInOut.transform(a.anteil(_kasten)), f = a.fertigHer(_kasten);
    // Eine Erinnerung: das Treppenhaus zu Hause, etwas heller als in echt.
    c.drawRect(Rect.fromLTRB(-4, -b.hoch - 4, b.breit + 4, b.tief + 4), Paint()..color = const Color(0xFFE3CDA0));
    c.drawRect(Rect.fromLTRB(-4, -6, b.breit + 4, b.tief + 4), Paint()..color = const Color(0xFFB98A5A));
    final kx = m - (weit ? 34 : 0), ky = weit ? -26.0 : -45.0, g = weit ? 1.0 : 0.72;
    for (var i = 0; i < 9; i++) {
      final o = Offset(kx + (i % 3 - 1) * 15.6 * g, ky + (i ~/ 3 - 1) * 11.4 * g);
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o + Offset(0.6, 0.8), width: 14 * g, height: 10 * g), const Radius.circular(0.8)), Paint()..color = const Color(0x33301828))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 14 * g, height: 10 * g), const Radius.circular(0.8)), Paint()..color = const Color(0xFF5E8A74))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o - Offset(0, 2.6 * g), width: 9 * g, height: 1.2 * g), const Radius.circular(0.4)), Paint()..color = const Color(0xFF2B4038))
        ..drawRect(Rect.fromCenter(center: o + Offset(0, 1.6 * g), width: 6 * g, height: 2 * g), Paint()..color = const Color(0xFFF6EBD2))
        ..drawCircle(o + Offset(5 * g, 2 * g), 0.6 * g, Paint()..color = Keller.gold);
    }
    // Der Zettel: oben die Hälfte, die alle gelesen haben. Unten kommt die andere dazu.
    final zx = m + (weit ? 28 : 0), zy = weit ? -22.0 : -13.0, zacken = [for (var i = 0; i <= 12; i++) Offset(-16 + 32 * i / 12, i == 0 || i == 12 ? 0 : 1.1 * (wuerfel(i + 40) - 0.5) * 2)];
    void haelfte(bool oben, double dy, double w) {
      c
        ..save()
        ..translate(zx, zy + dy)
        ..rotate(w);
      final weg = Path()..moveTo(-16, oben ? -15 : 15);
      for (final o in zacken) {
        weg.lineTo(o.dx, o.dy);
      }
      weg
        ..lineTo(16, oben ? -15 : 15)
        ..close();
      c
        ..drawPath(weg.shift(const Offset(0.7, 1)), Paint()..color = const Color(0x44301828))
        ..drawPath(weg, Paint()..color = const Color(0xFFFFFBF0));
      for (var i = 0; i < 4; i++) {
        final y = oben ? -11.4 + 2.9 * i : 3 + 2.9 * i, l = 22 - 9 * wuerfel(i + (oben ? 0 : 7));
        c.drawPath(glatt([for (var k = 0; k <= 14; k++) Offset(-11 + l * k / 14, y + 0.55 * math.sin(k * 2.1 + i))]), strich(const Color(0xFF2F4A7A), 0.45));
      }
      if (oben) c.drawCircle(const Offset(0, -13), 0.9, Paint()..color = const Color(0xFFD6437F));
      c.restore();
    }

    haelfte(true, 0, 0);
    haelfte(false, 26 * (1 - p), 0.22 * (1 - p));
    if (f > 0 && f < 1) {
      for (var i = 0; i < 9; i++) {
        final w = i * math.pi * 2 / 9, o = Offset(zx, zy);
        c.drawLine(o + Offset(math.cos(w), math.sin(w) * 0.9) * (18 + 5 * f), o + Offset(math.cos(w), math.sin(w) * 0.9) * (21 + 8 * f), strich(const Color(0xFFFFFBF0).withValues(alpha: 1 - f), 0.8));
      }
    }
    schein(c, Offset(m, -30), 70, Colors.white, 0.18 + 0.04 * math.sin(t));
    c.restore();
  }

  // ------------------------------------------------------------------ Das hat jemand sorgfältig gemacht

  void _maleRand(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.96), m = b.breit / 2, t = a.zeit, p = a.anteil(_rand), y = weit ? -19.0 : -26.0, haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
    Keller.raum(c, b, m, t, an: 0.36, kette: false);
    schein(c, Offset(m, y), 50, const Color(0xFFDCE8FF), 0.45);
    // Fatma hält es mit beiden Händen fest.
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawLine(Offset(m + s * 21, y + 14), Offset(m + s * 40, y + 44), strich(const Color(0xFF6B1D2F), 13))
        ..drawOval(Rect.fromCenter(center: Offset(m + s * 18.4, y + 10), width: 9, height: 13), Paint()..color = const Color(0xFFE6BE9E));
    }
    c
      ..save()
      ..translate(m, y + 0.3 * math.sin(t * 1.2))
      ..rotate(math.pi / 2);
    Keller.handy(c, g: 3.1);
    c
      ..restore()
      ..save()
      ..translate(m, y + 0.3 * math.sin(t * 1.2))
      ..clipRRect(RRect.fromLTRBR(-25, -13, 25, 13, const Radius.circular(2.6)))
      ..drawRect(const Rect.fromLTRB(-26, -14, 26, 14), Paint()..color = const Color(0xFF9A6E52));
    // Ein Blatt, mit dem Handy fotografiert. Unten hört es auf, schnurgerade.
    c
      ..drawRect(const Rect.fromLTRB(-19.4, -14, 20.4, 6.8), Paint()..color = const Color(0x44200F18))
      ..drawRect(const Rect.fromLTRB(-20, -14, 20, 6), Paint()..color = const Color(0xFFFBF6E8));
    for (var i = 0; i < 5; i++) {
      c.drawPath(glatt([for (var k = 0; k <= 22; k++) Offset(-16 + (29 - 7 * wuerfel(i)) * k / 22, -11 + 3.2 * i + 0.6 * math.sin(k * 2.3 + i * 1.4))]), strich(const Color(0xFF3A4A6E), 0.5));
    }
    if (p > 0) {
      c
        ..drawLine(const Offset(-20, 6), Offset(-20 + 40 * p, 6), strich(const Color(0xFFFFC23C), 1.1))
        ..drawLine(const Offset(-20, 6), Offset(-20 + 40 * p, 6), strich(Colors.white, 0.35));
    }
    c.restore();
    for (final s in const [-1.0, 1.0]) {
      c.drawLine(Offset(m + s * 23, y + 5), Offset(m + s * 17.4, y + 9.6), strich(const Color(0xFFEFCDB2), 4));
    }
    // Dein Finger fährt den Rand entlang.
    final o = Offset(m - 20 + 40 * p, y + 6.6);
    c
      ..drawLine(o + const Offset(8, 17), o + const Offset(20, 46), strich(mantel, 11))
      ..drawOval(Rect.fromCenter(center: o + const Offset(6, 11), width: 11, height: 11), Paint()..color = haut)
      ..drawLine(o + const Offset(0.4, 1), o + const Offset(4, 8), strich(haut, 3.3))
      ..drawOval(Rect.fromCenter(center: o + const Offset(0.5, 1.1), width: 2, height: 2), Paint()..color = mische(haut, Colors.white, 0.45))
      ..restore();
  }
}
