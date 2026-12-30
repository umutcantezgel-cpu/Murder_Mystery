import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import 'motel.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, zwanzig nach vier: zwei Leute in einem Wagen, die nicht fragen, ein halbes Schild und eine neunte Tasse.
class AnkunftBeifahrer extends Ankunftsbild {
  AnkunftBeifahrer(super.look);

  static const _schild = 1, _schweigen = 2;

  static const _frank = LookDef(coat: '#B89C6A', hair: '#6a5138', skin: '#e6bd9b', hat: 'none', outfit: 'suit');

  @override
  List<String> get atmo => const ['atmo_auge', 'atmo_neon', 'atmo_auge'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, klang: () => Klang.instanz.einmal('szene_wagentuer', laut: 0.8, nach: const Duration(milliseconds: 1700)), tat: Tat.ziehen((l) => l.ankunft_bp7_reichen, Icons.coffee_outlined, dauer: 1.8, weg: 0.5, ab: 3, klang: (n) {
      if (n == 20) Klang.instanz.spiele('ding_tasse', varianten: 2, laut: 0.5);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, klang: () => Klang.instanz.einmal('szene_schildbrummt', laut: 0.7), tat: Tat.tippen((l) => l.ankunft_bp7_wischen, Icons.water_drop_outlined, mal: 3, ab: 1, pause: 1, klang: (_) => Klang.instanz.spiele('hand_streichen', varianten: 2, laut: 0.5))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, klang: () => Klang.instanz.einmal('szene_zweischweigen', laut: 0.9), tat: Tat.halten((l) => l.ankunft_bp7_schweigen, Icons.more_horiz_rounded, dauer: 6, ab: 0.8, klang: (n) {
      if (n % 6 == 5) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.25);
    })),
  ];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    if (a.i == _schild) {
      _maleSchild(c, b, a);
    } else {
      _maleWagen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Durch die Windschutzscheibe

  void _maleWagen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? (a.i == _schweigen ? 0.98 : 1.15) : 0.78), m = b.breit / 2, t = a.zeit, still = a.i == _schweigen, p = still ? 1.0 : a.anteil(0), sitzt = still ? 1.0 : sanft(a.her(0), 1.4, 2.1);
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, 0), const [Color(0xFF070D22), Color(0xFF16224A), Color(0xFF2A3A6A)]);
    for (var i = 0; i < 90; i++) {
      c.drawCircle(Offset(wuerfel(i) * b.breit, -b.hoch + wuerfel(i + 90) * b.hoch * 0.9), 0.16 + 0.4 * wuerfel(i + 300) * wuerfel(i + 301), Paint()..color = Colors.white.withValues(alpha: 0.75));
    }
    c.drawRect(Rect.fromLTRB(-2, -6, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF2E3854));
    Motel.palme(c, Offset(m - (weit ? 58 : 36), -4), 1.1, 0.04, t);
    // Ein Streifenwagen außer Dienst: Dach, Scheibe, zwei Sitze.
    const lack = Color(0xFF6E5A48), dunkel = Color(0xFF3E3028);
    c
      ..drawPath(Path()..moveTo(m - 31, -14)..lineTo(m - 25, -42)..quadraticBezierTo(m - 24, -46, m - 19, -46)..lineTo(m + 19, -46)..quadraticBezierTo(m + 24, -46, m + 25, -42)..lineTo(m + 31, -14)..close(), Paint()..color = lack)
      ..save()
      ..clipPath(Path()..moveTo(m - 28, -14)..lineTo(m - 22.6, -41)..quadraticBezierTo(m - 22, -43, m - 19, -43)..lineTo(m + 19, -43)..quadraticBezierTo(m + 22, -43, m + 22.6, -41)..lineTo(m + 28, -14)..close())
      ..drawRect(Rect.fromLTRB(m - 30, -46, m + 30, -12), Paint()..color = const Color(0xFF1B2030));
    for (final x in [m - 12.4, m + 12.4]) {
      c
        ..drawRRect(RRect.fromLTRBR(x - 9.4, -36, x + 9.4, -8, const Radius.circular(3)), Paint()..color = const Color(0xFF7A3E34))
        ..drawRRect(RRect.fromLTRBR(x - 5, -41, x + 5, -35, const Radius.circular(2)), Paint()..color = const Color(0xFF8A4A3E));
      for (var i = -2; i <= 2; i++) {
        c.drawLine(Offset(x + 3.4 * i, -34), Offset(x + 3.4 * i, -10), strich(const Color(0xFF5E2C26), 0.4));
      }
    }
    // Das Kissen auf dem leeren Sitz. Dann setzt du dich darauf.
    if (sitzt < 1) {
      c
        ..save()
        ..translate(m - 12.4, -20 + 5 * sitzt)
        ..rotate(-0.06)
        ..drawPath(Path()..moveTo(-8.6, -6)..quadraticBezierTo(0, -4.4, 8.6, -6)..quadraticBezierTo(7, 0, 8.6, 6)..quadraticBezierTo(0, 4.4, -8.6, 6)..quadraticBezierTo(-7, 0, -8.6, -6)..close(), Paint()..color = const Color(0xFF2F7A56));
      schreibe(c, zweizeilig(zitat(0).replaceAll('.', '')), Offset.zero, gross: 3, farbe: Motel.gelb, stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05));
      c.restore();
    }
    final blinzelt = (t % 4.6) < 0.14 ? 1.0 : 0.0, blinzelt2 = ((t + 1.7) % 5.3) < 0.14 ? 1.0 : 0.0, trinkt = still ? stoss(a.fertigHer(_schweigen) - 0.3, 1.8) : 0.0;
    if (sitzt > 0) Nachtzug.gesicht(c, Offset(m - 12.4, -24 + 24 * (1 - sitzt)), look, t, g: 0.52, zu: math.max(blinzelt, trinkt * 0.7));
    Nachtzug.gesicht(c, Offset(m + 12.4, -25), _frank, t, g: 0.55, zu: math.max(0.32, math.max(blinzelt2, trinkt * 0.7)));
    // Das Lenkrad, das Armaturenbrett und die Tassen darauf.
    c
      ..drawOval(Rect.fromCenter(center: Offset(m + 12.4, -13), width: 17, height: 12), strich(const Color(0xFF14121A), 1.5))
      ..drawLine(Offset(m + 4.6, -13), Offset(m + 20.2, -13), strich(const Color(0xFF14121A), 1.2));
    final tx = still ? m + 5.4 : m - 4 + 9.4 * p, ty = -16.6 - 3 * math.sin(p * math.pi) * (still ? 0 : 1);
    Motel.tasse(c, Offset(tx, ty - 5 * trinkt), g: 1.2, dampf: 0.8, t: t, links: true);
    if (sitzt > 0.9) Motel.tasse(c, Offset(m - 19, -16 - 5 * trinkt), g: 1.2, dampf: 0.8, t: t + 2, links: true);
    c
      ..drawPath(Path()..moveTo(m - 24, -44)..lineTo(m - 17, -44)..lineTo(m - 25, -12)..lineTo(m - 32, -12)..close(), Paint()..color = const Color(0x14FFFFFF))
      ..restore()
      ..drawRect(Rect.fromLTRB(m - 5, -43.4, m + 5, -40), Paint()..color = const Color(0xFF14121A));
    // Motorhaube, Lampen, Stoßstange.
    c
      ..drawPath(Path()..moveTo(m - 31, -14)..lineTo(m + 31, -14)..quadraticBezierTo(m + 38, -8, m + 38, 2)..lineTo(m - 38, 2)..quadraticBezierTo(m - 38, -8, m - 31, -14)..close(), Paint()..color = lack)
      ..drawPath(Path()..moveTo(m - 14, -13.6)..quadraticBezierTo(m - 18, -6, m - 18, 1)..moveTo(m + 14, -13.6)..quadraticBezierTo(m + 18, -6, m + 18, 1), strich(dunkel, 0.6))
      ..drawRRect(RRect.fromLTRBR(m - 39, 1, m + 39, 13, const Radius.circular(2)), Paint()..color = const Color(0xFF5E4C3E))
      ..drawRRect(RRect.fromLTRBR(m - 19, 3, m + 19, 9, const Radius.circular(1)), Paint()..color = const Color(0xFF1B1A20));
    for (var i = -6; i <= 6; i++) {
      c.drawLine(Offset(m + 2.8 * i, 3.4), Offset(m + 2.8 * i, 8.6), strich(const Color(0xFF9AA6B2), 0.6));
    }
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawCircle(Offset(m + 28.6 * s, 6), 4.4, Paint()..color = const Color(0xFF9AA6B2))
        ..drawCircle(Offset(m + 28.6 * s, 6), 3.4, Paint()..color = const Color(0xFFE6E0C8));
    }
    c.drawRRect(RRect.fromLTRBR(m - 41, 11.4, m + 41, 15, const Radius.circular(1.4)), Paint()..color = const Color(0xFFB9C4CE));
    // Acht haben heute Nacht geredet. Über Frank bleibt es dunkel.
    if (still) {
      const farben = [Color(0xFFE0218A), Color(0xFF8A52F0), Color(0xFF6D8B3A), Color(0xFFA8E6CF), Color(0xFFF9C74F), Color(0xFF00C2D1), Color(0xFFFF7043), Color(0xFFC23A4E)];
      final n = 8.6 * a.anteil(_schweigen), schritt = weit ? 8.4 : 6.8;
      for (var i = 0; i < 9; i++) {
        final an = (n - i).clamp(0.0, 1.0), letzter = i == 8, o = Offset(m + (i - 4) * schritt, (weit ? -51.6 : -56) - (i.isOdd ? 1.4 : 0));
        if (an <= 0) continue;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(Curves.easeOutBack.transform(an))
          ..drawPath(Path()..addRRect(RRect.fromLTRBR(-3, -2.4, 3, 2, const Radius.circular(1.4)))..addPath(Path()..moveTo(-1.2, 1.6)..lineTo(-1.6, 4)..lineTo(0.8, 1.6)..close(), Offset.zero), Paint()..color = letzter ? const Color(0xFF39435F) : farben[i]);
        for (var k = 0; k < 3; k++) {
          letzter
              ? c.drawCircle(Offset(-1.5 + 1.5 * k, -0.2), 0.45, Paint()..color = Motel.creme.withValues(alpha: 0.4 + 0.6 * math.max(0, math.sin(t * 2.4 - k * 0.8))))
              : c.drawLine(Offset(-1.8, -1.2 + 1 * k), Offset(k == 2 ? 0.6 : 1.8, -1.2 + 1 * k), strich(Colors.white.withValues(alpha: 0.85), 0.4));
        }
        c.restore();
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ „Blue Pa.“

  void _maleSchild(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.86), m = b.breit / 2, t = a.zeit, n = a.mal, halb = weit ? 62.0 : 33.0;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, 0), const [Color(0xFF070D22), Color(0xFF16224A), Color(0xFF33416C)]);
    for (var i = 0; i < 70; i++) {
      c.drawCircle(Offset(wuerfel(i) * b.breit, -b.hoch + wuerfel(i + 90) * b.hoch * 0.8), 0.2 + 0.3 * wuerfel(i + 300), Paint()..color = Colors.white.withValues(alpha: 0.7));
    }
    // Der Parkplatz, Pfützen, dahinter das Schild.
    c.drawRect(Rect.fromLTRB(-2, -15, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF2B3450));
    for (var i = 0; i < 6; i++) {
      final x = m + (i - 2.5) * 13;
      c.drawLine(Offset(x, -13), Offset(m + (x - m) * 2, 2), strich(Motel.creme.withValues(alpha: 0.4), 0.6));
    }
    c.drawOval(Rect.fromLTRB(m - 12, -9, m + 16, -4), Paint()..color = const Color(0xFF46608E));
    schein(c, Offset(m + 2, -6.6), 9, Motel.neon, 0.35);
    Motel.palme(c, Offset(m + (weit ? 34 : 20), -13), 0.8, 0.03, t);
    Motel.schild(c, Offset(m - (weit ? 24 : 17), -13), t, g: 0.78);
    // Tropfen auf der Scheibe. Mit jedem Wischen sind es weniger.
    for (var i = 0; i < 90; i++) {
      final o = Offset(m - halb + wuerfel(i + 11) * halb * 2, -52 + 44 * wuerfel(i + 77)), rest = i % 3 >= n || (i % 3 == n - 1 && a.seit < 0.35);
      if (!rest) continue;
      final g = 0.5 + 0.9 * wuerfel(i + 5);
      c
        ..drawOval(Rect.fromCenter(center: o, width: g * 1.5, height: g * 2), Paint()..color = const Color(0x66BFD8EA))
        ..drawCircle(o + Offset(-g * 0.25, -g * 0.4), g * 0.28, Paint()..color = const Color(0xCCFFFFFF));
    }
    final hub = n > 0 ? stoss(a.seit, 0.8) : 0.0;
    for (final x in [m - halb * 0.42, m + halb * 0.36]) {
      c
        ..save()
        ..translate(x, -8)
        ..rotate(-1.35 + 1.9 * hub)
        ..drawLine(Offset.zero, const Offset(0, -34), strich(const Color(0xFF14121A), 0.9))
        ..drawLine(const Offset(0, -10), const Offset(0, -35), strich(const Color(0xFF14121A), 1.7))
        ..restore();
    }
    // Der Rahmen der Scheibe, das Armaturenbrett, zwei Hinterköpfe.
    c
      ..drawPath(Path()..fillType = PathFillType.evenOdd..addRect(Rect.fromLTRB(-4, -b.hoch - 4, b.breit + 4, b.tief + 4))..addRRect(RRect.fromLTRBR(m - halb, -53, m + halb, -7, const Radius.circular(6))), Paint()..color = const Color(0xFF17141C))
      ..drawPath(Path()..moveTo(-4, -8)..quadraticBezierTo(m, -13, b.breit + 4, -8)..lineTo(b.breit + 4, b.tief + 4)..lineTo(-4, b.tief + 4)..close(), Paint()..color = const Color(0xFF241F28))
      ..drawRRect(RRect.fromLTRBR(m - 7, -52, m + 7, -47.6, const Radius.circular(1)), Paint()..color = const Color(0xFF241F28));
    Color f(String s) => Color(0xFF000000 | int.parse(s.substring(1), radix: 16));
    for (final (x, haar, mantel, hut) in [(m - halb * 0.5, _frank.hair, _frank.coat, false), (m + halb * 0.5, look.hair, look.coat, true)]) {
      final dunkel = mische(f(mantel), const Color(0xFF0E0B14), 0.55), nick = 0.3 * math.sin(t * 1.1 + x);
      c
        ..drawPath(Path()..moveTo(x - 15, 26)..quadraticBezierTo(x - 14, 7, x - 4, 5)..lineTo(x + 4, 5)..quadraticBezierTo(x + 14, 7, x + 15, 26)..close(), Paint()..color = dunkel)
        ..drawOval(Rect.fromCenter(center: Offset(x, -1 + nick), width: 11.4, height: 14), Paint()..color = mische(f(haar), const Color(0xFF0E0B14), 0.45));
      if (hut) {
        final h = mische(f(mantel), const Color(0xFF0B0A12), 0.72);
        c
          ..drawPath(Path()..moveTo(x - 6.4, -3.6 + nick)..quadraticBezierTo(x - 6, -12.6 + nick, x, -12.4 + nick)..quadraticBezierTo(x + 6, -12.6 + nick, x + 6.4, -3.6 + nick)..close(), Paint()..color = h)
          ..drawOval(Rect.fromCenter(center: Offset(x, -3.4 + nick), width: 20, height: 3.6), Paint()..color = h);
      }
    }
    c.restore();
  }
}
