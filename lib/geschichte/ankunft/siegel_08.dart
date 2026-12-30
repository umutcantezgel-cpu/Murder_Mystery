import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';
import 'wueste.dart';

/// Das rote Siegel, Samstagabend: ein Dienstbuch, ein Satz mit zwei Strichen darunter, vier Lampen, vier Blätter und
/// eine Tür, die mitten in der Zeile zufällt.
class AnkunftDieNetteDame extends Ankunftsbild {
  AnkunftDieNetteDame(super.look);

  static const _striche = 1, _lampen = 2, _tuer = 3;

  @override
  List<String> get atmo => const ['atmo_wueste', 'atmo_wueste', 'atmo_sternnacht', 'atmo_sternnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg8_aufschlagen, Icons.menu_book_rounded, mal: 1, ab: 1.6, klang: (_) => Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.55))),
    Augenblick(zeile: 1, nach: 2.4, tat: Tat.wischen((l) => l.ankunft_sg8_unterstreichen, Icons.format_underlined_rounded, mal: 2, hin: const Rect.fromLTRB(0.3, 0.3, 0.7, 0.5), klang: (n) {
      if (n == 1 || n == 11) Klang.instanz.spiele('stift', varianten: 1, laut: 0.5);
    })),
    Augenblick(zeile: 2, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sg8_anzuenden, Icons.lightbulb_outline_rounded, mal: 4, ab: 0.8, pause: 0.7, klang: (n) => Klang.instanz.spiele('streichholz', varianten: 1, laut: 0.4, tonhoehe: 0.94 + 0.04 * n))),
    Augenblick(zeile: 3, nach: 2.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_sg8_weiterlesen, Icons.arrow_downward_rounded, dauer: 4, ab: 0.8, klang: (n) {
      if (n % 4 == 1 && n < 18) Klang.instanz.spiele('stift', varianten: 1, laut: 0.25, tonhoehe: 1.1);
      if (n == 20) Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.7, tonhoehe: 0.8);
    })),
  ];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _lampen:
        _maleLampen(c, b, a);
      case _tuer:
        _maleTuer(c, b, a);
      default:
        _maleBuch(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _brett(Canvas c, Buehne b, {double nacht = 0}) {
    Color f(Color x) => mische(x, const Color(0xFF1E1A44), nacht);
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), [f(const Color(0xFFB9794A)), f(const Color(0xFF7E4C32))]);
    for (var i = 0; i < 13; i++) {
      final y = -b.hoch + 7.6 * i;
      c.drawLine(Offset(-2, y), Offset(b.breit + 2, y + 0.6), strich(f(const Color(0xFF6A3E26)).withValues(alpha: 0.5), 0.7));
      for (var k = 0; k < 4; k++) {
        final x = b.breit * wuerfel(i * 7 + k), yy = y + 2 + 4 * wuerfel(i + k * 3);
        c.drawLine(Offset(x, yy), Offset(x + 12 + 16 * wuerfel(k + i), yy + 0.3), strich(f(const Color(0xFF6A3E26)).withValues(alpha: 0.3), 0.5));
      }
    }
  }

  // ------------------------------------------------------------------ Der Fall ist gelöst

  void _maleBuch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, oy = weit ? -26.0 : -34.0, auf = a.i == _striche ? 1.0 : (a.mal > 0 ? Curves.easeInOutCubic.transform(sanft(a.seit, 0, 0.7)) : 0.0), p = a.anteil(_striche), f = a.fertigHer(_striche), g = weit ? 1.0 : 0.9;
    _brett(c, b);
    // Abendlicht fällt schräg über den Tisch.
    c.drawPath(Path()..moveTo(m + 20, -b.hoch - 2)..lineTo(b.breit + 10, -b.hoch - 2)..lineTo(m + 10, b.tief)..lineTo(m - 60, b.tief)..close(), Paint()..color = const Color(0x2EFFC27A));
    // Das Geschirr ist gespült: ein Stapel Blechtassen, kopfüber, und ein Tropfen.
    final tx = m - (weit ? 58 : 21), ty = weit ? -34.0 : -62.0;
    for (final (dx, dy) in const [(0.0, 0.0), (13.0, 3.0), (5.0, 13.0)]) {
      final o = Offset(tx + dx, ty + dy);
      c
        ..drawCircle(o + const Offset(0.8, 1.6), 6, Paint()..color = const Color(0x44301008))
        ..drawCircle(o, 6, Paint()..color = const Color(0xFFDDE6EC))
        ..drawCircle(o, 4.6, Paint()..color = const Color(0xFFB9C8D2))
        ..drawArc(Rect.fromCircle(center: o, radius: 5.3), -2.4, 1.2, false, strich(Colors.white, 0.7))
        ..drawArc(Rect.fromCenter(center: o + const Offset(6.6, 0), width: 4, height: 5), -1.4, 2.8, false, strich(const Color(0xFFDDE6EC), 1.1));
    }
    final q = (t * 0.4) % 1;
    c.drawOval(Rect.fromCenter(center: Offset(tx + 19, ty + 11), width: 5 * q, height: 2 * q), strich(const Color(0xFFDDE6EC).withValues(alpha: 1 - q), 0.4));
    // Das Dienstbuch, erst zu, dann offen.
    final w = 30.0 * g, h = 21.0 * g, mitte = Offset(weit ? m + 6 : m, oy);
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..rotate(-0.03);
    if (auf > 0) {
      c
        ..drawRRect(RRect.fromLTRBR(-w * auf - 1, -h - 0.6, w + 1.4, h + 1.8, const Radius.circular(1.4)), Paint()..color = const Color(0x55301008))
        ..drawRRect(RRect.fromLTRBR(-1, -h - 1, w + 1, h + 1, const Radius.circular(1.2)), Paint()..color = const Color(0xFF5E2A2C))
        ..drawRect(Rect.fromLTRB(0, -h, w, h), Paint()..color = const Color(0xFFFFF6DE));
    }
    final kipp = math.cos(auf * math.pi);
    c
      ..save()
      ..scale(kipp.abs() < 0.03 ? 0.03 : kipp.abs(), 1);
    if (kipp >= 0) {
      c
        ..drawRRect(RRect.fromLTRBR(-1 + 1.4, -h + 1.2, w + 2.4, h + 3, const Radius.circular(1.4)), Paint()..color = const Color(0x44301008))
        ..drawRRect(RRect.fromLTRBR(-1, -h - 1, w + 1, h + 1, const Radius.circular(1.4)), Paint()..color = const Color(0xFF8A3A3C))
        ..drawRect(Rect.fromLTRB(-1, -h - 1, 2.6, h + 1), Paint()..color = const Color(0xFF6A2A2E))
        ..drawRRect(RRect.fromLTRBR(7 * g, -13 * g, w - 4 * g, -5 * g, const Radius.circular(0.6)), Paint()..color = const Color(0xFFFFF6DE))
        ..drawRect(Rect.fromLTRB(w - 5, -h - 1, w - 3.4, h + 1), Paint()..color = const Color(0xFF3A2430));
      schreibe(c, 'Brandt', Offset(w / 2 + 1.6 * g, -9 * g), gross: 5 * g, farbe: Wueste.tinte, stil: Burg.hand);
    } else {
      c
        ..drawRRect(RRect.fromLTRBR(-w - 1, -h - 1, 1, h + 1, const Radius.circular(1.2)), Paint()..color = const Color(0xFF5E2A2C))
        ..drawRect(Rect.fromLTRB(-w, -h, 0, h), Paint()..color = const Color(0xFFFBEFD2))
        ..drawRect(Rect.fromLTRB(-3, -h, 0, h), Paint()..color = const Color(0x22301008));
      for (var i = 0; i < 7; i++) {
        Burg.zeile(c, Offset(-w + 4, -h + 6 + i * 5.2 * g), (i == 6 ? 9 : 20 - 2 * wuerfel(i)) * g, const Color(0xFF8A7A8E), saat: i, d: 0.5);
      }
    }
    c.restore();
    if (auf > 0.5) {
      // Der eine Satz, ganz allein auf der rechten Seite.
      final satz = saetze[0].split(': ').last.trim(), stil = Burg.hand, worte = satz.split(' '), halb = (worte.length / 2).ceil(), z1 = worte.take(halb).join(' '), z2 = worte.skip(halb).join(' '), da = sanft(auf, 0.6, 1);
      schreibe(c, z1, Offset(w / 2, -5 * g), gross: 6.4 * g, farbe: const Color(0xFF2B3A78), stil: stil, alpha: da);
      schreibe(c, z2, Offset(w / 2, 3 * g), gross: 6.4 * g, farbe: const Color(0xFF2B3A78), stil: stil, alpha: da);
      if (a.i == _striche) {
        for (var i = 0; i < 2; i++) {
          final z = sanft(p, i * 0.5, i * 0.5 + 0.5);
          if (z <= 0) continue;
          final pf = Path()..moveTo(4 * g, (8 + i * 2.6) * g);
          for (var k = 1; k <= 12; k++) {
            if (k / 12 > z + 0.04) break;
            pf.lineTo((4 + (w / g - 8) * k / 12) * g, (8 + i * 2.6 + 0.35 * math.sin(k * 1.9 + i)) * g);
          }
          c.drawPath(pf, strich(const Color(0xFF2B3A78), 0.9));
        }
        if (f < 0) {
          final i = p < 0.5 ? 0 : 1, z = sanft(p, i * 0.5, i * 0.5 + 0.5), o = Offset((4 + (w / g - 8) * z) * g, (8 + i * 2.6) * g);
          c
            ..drawLine(o, o + const Offset(9, -13), strich(const Color(0xFFE9BE5A), 2.4))
            ..drawLine(o, o + const Offset(1.6, -2.4), strich(const Color(0xFF3A2430), 1));
        } else {
          // Wahrer wird er davon nicht.
          final z = Curves.easeOutBack.transform(sanft(f, 0.5, 1));
          if (z > 0.02) schreibe(c, '?', Offset(w - 4.4 * g, 3 * g - 0.4 * math.sin(t * 2)), gross: 9 * g * z, farbe: Wueste.rot, stil: stil);
        }
      }
    }
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Vier Lampen, vier Blätter

  /// Ein Blatt mit glatter Kante unten, die Mitte im Nullpunkt, 18 breit und 24 hoch. Lesen kann man es nicht.
  static void _blatt(Canvas c, int i, {double wie = 1}) {
    const farben = [Color(0xFFFFF6DE), Color(0xFFF3E2A8), Color(0xFFF7F0E0), Color(0xFFFFFAEA)], tinten = [Color(0xFF5A5248), Color(0xFF3B3E6A), Color(0xFF4A3A34), Color(0xFF3F5C3A)];
    c
      ..drawRect(const Rect.fromLTRB(-8.4, -11, 10, 13.2), Paint()..color = const Color(0x44201008))
      ..drawRect(const Rect.fromLTRB(-9, -12, 9, 12), Paint()..color = farben[i]);
    switch (i) {
      case 0:
        c.drawRect(const Rect.fromLTRB(-6.6, -9.6, 1, -8.2), Paint()..color = tinten[0]);
      case 1:
        c
          ..drawRect(const Rect.fromLTRB(-9, -12, 9, -8.4), Paint()..color = const Color(0xFF3B5FA0))
          ..drawCircle(const Offset(6, -10.2), 1, Paint()..color = const Color(0xFFF3E2A8));
      case 2:
        c.drawCircle(const Offset(0, -9), 1.7, Paint()..color = Wueste.rot);
      default:
    }
    for (var k = 0; k < 6; k++) {
      final z = (wie * 6 - k).clamp(0.0, 1.0);
      if (z > 0) Burg.zeile(c, Offset(-6.6, -5.4 + k * 3.2), (13.2 - 2.4 * wuerfel(k + i * 5)) * z, tinten[i], saat: k + i, d: 0.55);
    }
  }

  void _maleLampen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    _brett(c, b, nacht: 0.62);
    // Von oben gesehen: die Tafel, vier Lampen, unter jeder ein Blatt.
    for (var i = 0; i < 4; i++) {
      final o = weit ? Offset(m - 57 + i * 38.0, -24 + (i.isOdd ? 3 : 0)) : Offset(m + (i.isEven ? -14 : 14), -53 + (i ~/ 2) * 33.0 + (i.isOdd ? 3 : 0)), an = n > i ? (n == i + 1 ? sanft(da, 0, 0.5) : 1.0) : 0.0, flackert = an * (0.94 + 0.06 * math.sin(t * 9 + i * 3)), g = weit ? 1.0 : 0.86;
      schein(c, o, 27 * g, const Color(0xFFFFC46A), 0.85 * flackert);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(g)
        ..rotate(const [-0.06, 0.05, -0.03, 0.08][i]);
      _blatt(c, i);
      c.drawRect(const Rect.fromLTRB(-9, -12, 9, 12), Paint()..color = const Color(0xFF17143A).withValues(alpha: 0.62 * (1 - an)));
      c.restore();
      // Die Lampe steht auf der oberen Ecke und beschwert es.
      final lo = o + Offset(6.6 * g, -13 * g);
      schein(c, lo, 11, const Color(0xFFFFF0C0), 0.9 * flackert);
      c
        ..drawCircle(lo + const Offset(0.8, 1.4), 4.8 * g, Paint()..color = const Color(0x55201008))
        ..drawCircle(lo, 4.8 * g, Paint()..color = const Color(0xFF9A5238))
        ..drawCircle(lo, 3.6 * g, Paint()..color = mische(const Color(0xFF4A4E68), const Color(0xFFFFE9A8), an))
        ..drawCircle(lo, 1.5 * g * (1 + 0.1 * math.sin(t * 13 + i)), Paint()..color = const Color(0xFFFF9A3C).withValues(alpha: an))
        ..drawCircle(lo, 4.8 * g, strich(const Color(0xFF7A3A28), 0.6));
      // Wo gerade ein Streichholz hinwandert.
      if (n == i + 1 && da < 0.5) schein(c, lo, 9, const Color(0xFFFFFBE0), stoss(da, 0.5));
    }
    // Ein Nachtfalter kommt nachsehen.
    if (n > 0) {
      final o = Offset(m + 24 * math.sin(t * 0.7), (weit ? -30 : -46) + 9 * math.sin(t * 1.3)), fl = math.sin(t * 22).abs();
      for (final s in const [-1.0, 1.0]) {
        c.drawPath(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + s * 3.4 * (0.4 + 0.6 * fl), o.dy - 3, o.dx + s * 2.8 * (0.4 + 0.6 * fl), o.dy + 1.4)..close(), Paint()..color = const Color(0xFFE6D6B8));
      }
      c.drawLine(o + const Offset(0, -1), o + const Offset(0, 1.6), strich(const Color(0xFF8A7458), 0.7));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Mitten im Satz

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_tuer), f = a.fertigHer(_tuer), bebt = f >= 0 && f < 0.4 ? 1.2 * math.sin(f * 60) * (1 - f / 0.4) : 0.0;
    c.translate(bebt, 0);
    c.drawRect(Rect.fromLTRB(-4, -b.hoch - 2, b.breit + 4, b.tief + 2), Paint()..color = const Color(0xFF1A1638));
    // Ein einziges großes Blatt. Die Schrift läuft darüber hinweg auf ein helles Zimmer zu.
    final tx = weit ? m + 26 : m + 1, ty = weit ? 0.0 : -30.0, tb = weit ? 30.0 : 0.0, zu = f >= 0 ? Curves.easeInQuart.transform(sanft(f, 0, 0.16)) : 0.0;
    if (weit) {
      final r = Rect.fromLTRB(tx, -b.hoch - 2, tx + tb, 3);
      schein(c, Offset(tx + 15, -26), 60, const Color(0xFFFFC46A), 0.5 * (1 - zu));
      verlauf(c, r, const [Color(0xFFFFE9B0), Color(0xFFFFC772)]);
      c
        ..save()
        ..clipRect(Rect.fromLTRB(-4, -b.hoch - 2, tx + tb, 6));
      _zeilen(c, Offset(m - 74, -42), 74 + 26 + 26, p, 4, 9.6, zu);
      c.restore();
      _fluegel(c, Rect.fromLTRB(tx, -b.hoch - 2, tx + tb, 3), zu, t);
    } else {
      final r = Rect.fromLTRB(3, ty, b.breit - 3, 4);
      schein(c, Offset(m, ty + 16), 50, const Color(0xFFFFC46A), 0.5 * (1 - zu));
      verlauf(c, r, const [Color(0xFFFFE9B0), Color(0xFFFFC772)]);
      _zeilen(c, Offset(5, -63), b.breit - 10, p, 6, 8.4, zu, tief: true);
      _klappe(c, r, zu);
    }
    if (f >= 0) {
      // Staub vom Aufprall.
      for (var i = 0; i < 16; i++) {
        final q = sanft(f, 0.12, 1.3), o = weit ? Offset(tx - 2 - 16 * q * wuerfel(i), -40 + 44 * wuerfel(i + 9)) : Offset(4 + (b.breit - 8) * wuerfel(i), ty - 1 - 9 * q * wuerfel(i + 9));
        if (q > 0 && q < 1) c.drawCircle(o, 0.7 + 1.4 * q * wuerfel(i + 3), Paint()..color = const Color(0xFFFFF0D0).withValues(alpha: 0.5 * (1 - q)));
      }
    }
    c.restore();
  }

  /// Vier Schriften, die nebeneinander herlaufen. [p] ist, wie weit sie sind.
  static void _zeilen(Canvas c, Offset o, double breit, double p, int n, double abstand, double zu, {bool tief = false}) {
    const tinten = [Color(0xFFF1E6CC), Color(0xFF9FC0FF), Color(0xFFFFB9A6), Color(0xFFA8E0A8)];
    for (var i = 0; i < n; i++) {
      final z = tief ? (p * n * 1.0 - i).clamp(0.0, 1.0) : p;
      if (z <= 0) continue;
      final y = o.dy + i * abstand, w = breit * z, pf = Path()..moveTo(o.dx, y);
      for (var x = 0.0; x <= w; x += 1.1) {
        pf.lineTo(o.dx + x, y + 1.5 * math.sin(x * 1.7 + i * 2) * (0.4 + 0.6 * math.sin(x * 0.31 + i * 1.3).abs()));
      }
      final f = tinten[i % 4];
      c.drawPath(pf, strich(f, 0.95));
      if (z < 1) schein(c, Offset(o.dx + w, y), 5, f, 0.9);
    }
  }

  /// Die Tür am PC: schlägt von rechts zu und deckt alles ab, was noch gekommen wäre.
  static void _fluegel(Canvas c, Rect r, double zu, double t) {
    if (zu <= 0) return;
    final l = r.right - r.width * zu;
    c
      ..drawRect(Rect.fromLTRB(l, r.top, r.right + 80, r.bottom + 30), Paint()..color = const Color(0xFF1A1638))
      ..drawRect(Rect.fromLTRB(l, r.top, r.right, r.bottom), Paint()..color = const Color(0xFF7A3A2C));
    if (zu > 0.6) {
      for (final (o, u) in const [(0.1, 0.46), (0.54, 0.94)]) {
        c.drawRRect(RRect.fromLTRBR(l + 4, r.top + r.height * o, r.right - 4, r.top + r.height * u, const Radius.circular(0.8)), strich(const Color(0xFF9A5240), 1));
      }
      c.drawCircle(Offset(l + 3.4, r.top + r.height * 0.52), 1.5, Paint()..color = Wueste.gold);
    }
    c.drawRect(Rect.fromLTRB(l - 0.8, r.top, l, r.bottom), Paint()..color = const Color(0xFF0E0A20));
  }

  /// Am Handy fällt sie von unten herauf zu.
  static void _klappe(Canvas c, Rect r, double zu) {
    if (zu <= 0) return;
    final o = r.bottom - r.height * zu;
    c
      ..drawRect(Rect.fromLTRB(-4, o, r.right + 10, r.bottom + 40), Paint()..color = const Color(0xFF1A1638))
      ..drawRect(Rect.fromLTRB(r.left, o, r.right, r.bottom), Paint()..color = const Color(0xFF7A3A2C));
    if (zu > 0.6) {
      for (final (l, re) in const [(0.06, 0.47), (0.53, 0.94)]) {
        c.drawRRect(RRect.fromLTRBR(r.left + r.width * l, o + 4, r.left + r.width * re, r.bottom - 4, const Radius.circular(0.8)), strich(const Color(0xFF9A5240), 1));
      }
      c.drawCircle(Offset(r.center.dx, o + 3.4), 1.5, Paint()..color = Wueste.gold);
    }
    c.drawRect(Rect.fromLTRB(r.left, o - 0.8, r.right, o), Paint()..color = const Color(0xFF0E0A20));
  }
}
