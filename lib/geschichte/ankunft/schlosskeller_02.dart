import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, drei Minuten nach zwölf: zu helles Licht, drei Augenblicke auf Fotos, ein schimpfender Verwalter und Musik
/// für niemanden.
class AnkunftZweiMinuten extends Ankunftsbild {
  AnkunftZweiMinuten(super.look);

  static const _fotos = 1, _kiste = 2, _musik = 3;

  @override
  List<String> get atmo => const ['atmo_saalstill'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, klang: () => Klang.instanz.spiele('lampen_an', varianten: 1, laut: 0.6), tat: Tat.tippen((l) => l.ankunft_sk2_blinzeln, Icons.visibility_outlined, mal: 3, ab: 1, pause: 0.6, klang: (_) => Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.25))),
    Augenblick(zeile: 1, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_sk2_erinnern, Icons.photo_camera_outlined, mal: 3, ab: 0.6, pause: 1.3, klang: (n) {
      Klang.instanz.spiele('foto', varianten: 1, laut: 0.4);
      Klang.instanz.spiele(const ['schalter', 'hand_porzellan', 'schritt_holz'][(n - 1).clamp(0, 2)], varianten: 2, laut: 0.6, nach: const Duration(milliseconds: 350));
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_sk2_schimpfen, Icons.hearing_rounded, dauer: 4.6, ab: 0.8, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('eigen_raeusper', varianten: 1, laut: 0.45, tonhoehe: 0.8 + 0.04 * n);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sk2_reinhoeren, Icons.headphones_rounded, dauer: 4, ab: 0.8, klang: (n) {
      if (n == 1) Klang.instanz.spiele('ankunft_party', laut: 0.35);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _fotos:
        _maleFotos(c, b, a);
      case _kiste:
        _maleKiste(c, b, a);
      case _musik:
        _maleMusik(c, b, a);
      default:
        _maleLicht(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Niemand mag darin stehen

  void _maleLicht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.9), m = b.breit / 2, t = a.zeit, n = a.mal;
    Keller.raum(c, b, m, t, kette: false, kalt: true);
    // Der Kreis unter der Lampe bleibt leer. Alle stehen am Rand davon.
    c.drawOval(Rect.fromCenter(center: Offset(m, 5), width: weit ? 62 : 38, height: 11), Paint()..color = const Color(0x88FFF6DC));
    Keller.lampe(c, Offset(m, -38), t, weit: 34);
    final leute = [(Keller.selin, 0, false), (Keller.kaan, 1, false), (Keller.dilara, 2, false), (Keller.leyla, 0, true), (Keller.aylin, 1, true), (Keller.baran, 2, true)];
    for (final (i, (wer, r, links)) in leute.indexed) {
      final x = (weit ? 37.0 : 21) + r * (weit ? 12.0 : 7.5), y = r == 1 ? -0.6 : 1.8;
      wer.male(c, Offset(links ? m + x : m - x, y), zeit: t + i, links: links, nickt: 0.12, hand: i.isEven ? const Offset(3.4, -25) : const Offset(2, -12), andere: const Offset(1.4, -11.8));
    }
    c
      ..save()
      ..translate(m - (weit ? 14 : 10), 7);
    final zu = n > 0 ? stoss(a.seit, 0.5) : 0.0;
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.08, augenZu: zu > 0.3, hand: Offset(3.8, n >= 3 ? -12 : -25), andere: const Offset(1.4, -11.8));
    c.restore();
    // Erst ist alles weiß. Mit jedem Blinzeln kommt der Raum zurück.
    final weiss = (0.86 - 0.29 * (n - 1 + (n > 0 ? sanft(a.seit, 0.1, 0.5) : 1))).clamp(0.0, 0.86);
    if (weiss > 0.01) {
      c.drawRect(Rect.fromLTRB(-4, -b.hoch - 4, b.breit + 4, b.tief + 4), Paint()..color = const Color(0xFFFFFBEE).withValues(alpha: weiss * 0.8));
      schein(c, Offset(m, -30), 60, Colors.white, weiss);
    }
    if (zu > 0.02) {
      final h = (b.hoch + b.tief) / 2 + 6, mitte = (b.tief - b.hoch) / 2;
      for (final s in const [-1.0, 1.0]) {
        final y = mitte + s * h * (1 - zu);
        c.drawPath(Path()..moveTo(-6, mitte + s * (h + 4))..lineTo(b.breit + 6, mitte + s * (h + 4))..lineTo(b.breit + 6, y)..quadraticBezierTo(m, y + s * 9 * (1 - zu), -6, y)..close(), Paint()..color = const Color(0xFF2A1410));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Was in zwei Minuten alles geht

  void _maleFotos(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.92), m = b.breit / 2, n = a.mal;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFF4A2C38), Color(0xFF241420)]);
    schein(c, Offset(m, -24), 60, Keller.warm, 0.3);
    final orte = weit ? [Offset(m - 48, -22), Offset(m, -25), Offset(m + 48, -22)] : [Offset(m - 9, -49), Offset(m + 9, -25), Offset(m - 9, -1)], g = weit ? 1.0 : 0.66;
    for (var i = 0; i < 3; i++) {
      final da = i < n ? (i == n - 1 ? a.seit : 9.0) : -1.0, w = const [-0.05, 0.03, 0.06][i];
      c
        ..save()
        ..translate(orte[i].dx, orte[i].dy)
        ..rotate(w)
        ..scale(g);
      if (da < 0) {
        c.drawRRect(RRect.fromLTRBR(-21, -18, 21, 20, const Radius.circular(1)), strich(const Color(0x55FFE9C8), 0.6));
        c.restore();
        continue;
      }
      c
        ..scale(1 + 0.12 * (1 - sanft(da, 0, 0.3)))
        ..drawRRect(RRect.fromLTRBR(-20, -16.6, 22.4, 21.6, const Radius.circular(1)), Paint()..color = const Color(0x55000000))
        ..drawRRect(RRect.fromLTRBR(-21, -18, 21, 20, const Radius.circular(1)), Paint()..color = const Color(0xFFFFFBF2))
        ..save()
        ..clipRect(const Rect.fromLTRB(-19, -16, 19, 14))
        ..drawRect(const Rect.fromLTRB(-19, -16, 19, 14), Paint()..color = const Color(0xFF8A5550))
        ..drawRect(const Rect.fromLTRB(-19, 9, 19, 14), Paint()..color = const Color(0xFF5A3440))
        ..translate(0, 11.4)
        ..scale(0.86);
      [_tim, _damir, _serkan][i](c, math.min(da, 1.4));
      c.restore();
      final blitz = 1 - sanft(da, 0, 0.45);
      if (blitz > 0.01) c.drawRect(const Rect.fromLTRB(-19, -16, 19, 14), Paint()..color = Colors.white.withValues(alpha: blitz));
      c.restore();
    }
    c.restore();
  }

  static void _tim(Canvas c, double t) {
    c
      ..drawRRect(RRect.fromLTRBR(3, -28, 19, -9, const Radius.circular(1)), Paint()..color = const Color(0xFF39454F))
      ..drawRRect(RRect.fromLTRBR(4.4, -26.6, 17.6, -10.4, const Radius.circular(0.6)), Paint()..color = const Color(0xFF7C8E99));
    for (var i = 0; i < 6; i++) {
      final o = Offset(7 + 4.0 * (i % 3), -22.6 + 7.4 * (i ~/ 3));
      c
        ..drawCircle(o, 1.7, Paint()..color = const Color(0xFFF7F3E6))
        ..drawCircle(o, 0.7, Paint()..color = i == 0 ? const Color(0xFFFFD35C) : const Color(0xFFB2333C));
    }
    schein(c, const Offset(7, -22.6), 9, const Color(0xFFFFE9A0), 0.9);
    Keller.tim.male(c, const Offset(-4, 0), zeit: t, hand: const Offset(9.4, -22), andere: const Offset(6, -17), schatten: false);
  }

  static void _damir(Canvas c, double t) {
    Keller.enes.male(c, const Offset(-8, 0), zeit: t, nickt: 0.2, hand: const Offset(6, -17), andere: const Offset(5, -20), schatten: false);
    // Die Kanne ist noch in der Luft. Der Tee auch.
    c
      ..save()
      ..translate(6, -8)
      ..rotate(0.7)
      ..drawPath(Path()..moveTo(-4, 3)..quadraticBezierTo(-5.4, -3.6, -1.6, -4.4)..lineTo(1.6, -4.4)..quadraticBezierTo(5.4, -3.6, 4, 3)..close(), Paint()..color = const Color(0xFFF7FBFC))
      ..drawLine(const Offset(3.8, -0.6), const Offset(7, -3.6), strich(const Color(0xFFF7FBFC), 1.4))
      ..drawArc(const Rect.fromLTRB(-7.4, -3.4, -2.6, 2), 1.3, 3.6, false, strich(const Color(0xFFF7FBFC), 0.9))
      ..drawCircle(const Offset(0, -5.2), 0.9, Paint()..color = const Color(0xFFD6437F))
      ..drawLine(const Offset(-3.6, 1), const Offset(3.8, 1), strich(const Color(0xFFD6437F), 0.6))
      ..restore();
    for (var i = 0; i < 9; i++) {
      final w = -0.9 + 0.22 * i, r = 7 + 5 * wuerfel(i);
      c.drawOval(Rect.fromCenter(center: Offset(9 + r * math.cos(w), -8 + r * math.sin(w)), width: 1.4, height: 1), Paint()..color = const Color(0xFFC8501E));
    }
  }

  static void _serkan(Canvas c, double t) {
    Keller.bank(c, -17, -4, y: 0);
    Keller.bank(c, 2, 15, y: 0);
    c
      ..drawPath(Path()..moveTo(-20, -4)..quadraticBezierTo(-6, -22, 8, -14), strich(const Color(0x66FFFFFF), 0.7))
      ..drawPath(Path()..moveTo(-20, -9)..quadraticBezierTo(-7, -26, 4, -21), strich(const Color(0x44FFFFFF), 0.6));
    c
      ..save()
      ..translate(3, -6)
      ..scale(0.8)
      ..rotate(0.32);
    Keller.serkan.male(c, Offset.zero, zeit: t, weg: 4.4, tempo: 1, beugt: 0.2, hand: const Offset(8.4, -20), andere: const Offset(-7, -20), schatten: false);
    c.restore();
  }

  // ------------------------------------------------------------------ Wer schimpft, dem geht es besser

  void _maleKiste(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.05), m = b.breit / 2 + (weit ? 6 : 4), t = a.zeit, p = a.anteil(_kiste), laut = a.fertigHer(_kiste) < 0 && p > 0 ? 1.0 : 0.0;
    Keller.raum(c, b, m - 2, t, kette: false, kalt: true);
    Keller.kiste(c, m + 4, y: 2);
    final ruck = laut * 0.05 * math.sin(t * 17);
    Keller.schneider.sitze(c, Offset(m + 4, 2), zeit: t, links: true, nickt: 0.06 + ruck, wippt: laut * (0.5 + 0.5 * math.sin(t * 9)), hand: const Offset(2.2, -25.8), andere: Offset(7.4, -14 - 5 * laut * math.sin(t * 6).abs()), inDerHand: (c) => Keller.eis(c, const Offset(-0.6, -0.8)), amKopf: (c) {
      if (laut > 0) c.drawOval(Rect.fromCenter(center: const Offset(2.3, 1.8), width: 1, height: 0.5 + 0.9 * math.sin(t * 13).abs()), Paint()..color = const Color(0xFF5A2A24));
    });
    // Was er sagt, steht lieber nicht da.
    const zeichen = [Icons.bolt_rounded, Icons.priority_high_rounded, Icons.cyclone_rounded, Icons.star_rounded, Icons.tag_rounded, Icons.question_mark_rounded, Icons.thunderstorm_rounded];
    final n = 13 * p;
    for (var i = 0; i < 13; i++) {
      final an = (n - i).clamp(0.0, 1.0);
      if (an <= 0) continue;
      final spalte = i % 5, zeile = i ~/ 5, o = Offset(m - 9 - spalte * (weit ? 5.6 : 4.8) + zeile * 1.6 + 0.4 * math.sin(t * 5 + i), -29 - zeile * 5.4 + 0.5 * math.cos(t * 4 + i * 2));
      final z = zeichen[(i * 3) % 7], tp = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: String.fromCharCode(z.codePoint), style: TextStyle(fontFamily: z.fontFamily, package: z.fontPackage, fontSize: 48, color: const [Color(0xFFFFD35C), Color(0xFFFF7A5C), Color(0xFFF7EFDE)][i % 3])))..layout();
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.2 * math.sin(i * 2.0))
        ..scale(0.1 * Curves.easeOutBack.transform(an));
      tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
      c.restore();
    }
    c
      ..save()
      ..translate(m - (weit ? 38 : 25), 2.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: -0.05 * laut, nickt: a.fertigHer(_kiste) >= 0 ? 0.12 * stoss(a.fertigHer(_kiste) - 0.3, 0.6) : 0.02, hand: const Offset(2, -12), andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Leise für niemanden

  void _maleMusik(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.2), m = b.breit / 2, t = a.zeit, p = a.anteil(_musik), nah = sanft(p, 0, 0.25), y = weit ? -17.0 : -16.0;
    Keller.raum(c, b, m - 6, t, an: 1 - 0.55 * nah, kette: nah > 0.6);
    if (nah > 0) schein(c, Offset(m, y), 34, Keller.bunt[(t * 2).floor() % 4], 0.3 * nah);
    Nachtzug.gesicht(c, Offset(m, y), look, t, g: 1.02, zu: math.max((t % 4.2) < 0.14 ? 1 : 0, 0.75 * nah * (p < 1 ? 1 : 0.4)));
    // Die Kopfhörer um den Hals. Eine Muschel wandert ans Ohr.
    for (final s in const [-1.0, 1.0]) {
      final o = Offset.lerp(Offset(m + s * 7.6, y + 17), Offset(m + s * 11.4, y + 2.4), s > 0 ? nah : 0)!;
      c.drawPath(Path()..moveTo(m, y + 21)..quadraticBezierTo(m + s * 6, y + 22, o.dx, o.dy), strich(const Color(0xFF14121A), 1.8));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(s * 0.25)
        ..drawRRect(RRect.fromLTRBR(-2.6, -4, 2.6, 4, const Radius.circular(2.4)), Paint()..color = const Color(0xFF2A2A34))
        ..drawRRect(RRect.fromLTRBR(-1.4, -2.6, 1.4, 2.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF7CF03C))
        ..restore();
      if (s > 0 && nah > 0) {
        final haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16)), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
        c
          ..drawLine(o + const Offset(3, 9), o + const Offset(9, 30), strich(mantel.withValues(alpha: nah), 8))
          ..drawOval(Rect.fromCenter(center: o + const Offset(2, 3.4), width: 6, height: 8), Paint()..color = haut.withValues(alpha: nah));
      }
      // Noten, erst winzig, dann nicht mehr.
      for (var i = 0; i < 4; i++) {
        final h = (t * 0.32 + i / 4 + (s > 0 ? 0.12 : 0)) % 1, g = 0.5 + 0.9 * nah * (s > 0 ? 1 : 0.2), q = o + Offset(s * (5 + 13 * h) + 1.4 * math.sin(h * 7 + i), -3 - 17 * h), f = Keller.bunt[i].withValues(alpha: math.sin(h * math.pi) * (0.5 + 0.5 * nah));
        c
          ..save()
          ..translate(q.dx, q.dy)
          ..scale(g)
          ..drawOval(const Rect.fromLTRB(-1.4, -0.9, 1, 0.9), Paint()..color = f)
          ..drawLine(const Offset(0.9, 0), const Offset(0.9, -5), strich(f, 0.5))
          ..drawPath(Path()..moveTo(0.9, -5)..quadraticBezierTo(3.4, -4.4, 2.8, -2.2), strich(f, 0.6))
          ..restore();
      }
    }
    c.restore();
  }

}
