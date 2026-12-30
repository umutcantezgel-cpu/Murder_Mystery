import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'nachtexpress.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, die letzte Nacht: Der Zug fährt wieder, eine Ärztin bewacht eine Tür, Koffer gehen zu, und du bist kein
/// bisschen verschnupft.
class AnkunftErFaehrt extends Ankunftsbild {
  AnkunftErFaehrt(super.look);

  static const _tuer = 1, _koffer = 2, _blatt = 3;

  @override
  List<String> get atmo => const ['atmo_zug_faehrt', 'atmo_zug'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.8,
      schnitt: true,
      klang: () => Klang.instanz.spiele('els_faehrt_an', laut: 0.7),
      tat: Tat.tippen((l) => l.ankunft_n8_pfeifen, Icons.train_rounded, mal: 2, ab: 1.6, pause: 1.5, klang: (_) => Klang.instanz.spiele('els_pfiff', laut: 0.7)),
    ),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n8_schleichen, Icons.directions_walk_rounded, mal: 2, ab: 1.8, pause: 1.4, klang: (_) {
      Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.4);
      Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.6, nach: const Duration(milliseconds: 500));
    })),
    Augenblick(zeile: 2, nach: 1.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n8_zuklappen, Icons.luggage_outlined, mal: 3, ab: 1, pause: 0.7, klang: (_) => Klang.instanz.spiele('ding_koffer', laut: 0.8))),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_n8_niesen, Icons.sick_outlined, dauer: 3.2, ab: 3, klang: (n) {
      if (n == 8 || n == 18) Klang.instanz.spiele('eigen_schnief', varianten: 2, laut: 0.7);
      if (n == 20) Klang.instanz.einmal('szene_niesen', laut: 0.9);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _tuer:
        _maleTuer(c, b, a);
      case _koffer:
        _maleKoffer(c, b, a);
      case _blatt:
        _maleBlatt(c, b, a);
      default:
        _maleFahrt(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Er fährt

  void _maleFahrt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 0.92 : 0.66), m = b.breit / 2, t = a.zeit, da = a.her(0), v = sanft(da, 0, 3), weg = 26 * (da < 3 ? da * da / 6 : da - 1.5), pfiff = a.mal > 0 ? stoss(a.seit, 1.5) : 0.0;
    final wiegt = 0.35 * math.sin(weg * 0.42) * v;
    Nachtzug.winter(c, Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 4), t, weg: weg, faellt: 0.4);
    schein(c, Offset(m - 26, -b.hoch + 13), 22, const Color(0xFFDCE4F0), 0.4);
    c.drawCircle(Offset(m - 26, -b.hoch + 13), 4.6, Paint()..color = const Color(0xFFF1F0E6));
    // Telegrafenmasten zählen die Meter.
    for (var i = 0; i < 4; i++) {
      final x = b.breit + 10 - (weg * 1.1 + i * 52) % 208;
      c
        ..drawLine(Offset(x, -4), Offset(x, -45), strich(const Color(0xFF1A2138), 1.1))
        ..drawLine(Offset(x - 3.4, -42), Offset(x + 3.4, -42), strich(const Color(0xFF1A2138), 0.8));
    }
    c.drawRect(Rect.fromLTRB(-2, 3.6, b.breit + 2, 5), Paint()..color = const Color(0xFF39445C));
    // Dampf: aus dem Schlot nach hinten, und beim Pfiff ein ganzer Berg davon.
    final lx = m - (weit ? 40.0 : 74.0), schlot = Offset(lx + 97.6, -41);
    for (var i = 0; i < 16; i++) {
      final h = (t * 0.42 + i / 16) % 1;
      schein(c, schlot + Offset(-86 * h * (0.4 + 0.6 * v), -5 - 13 * h + 3 * math.sin(i * 2.4 + t)), 4 + 13 * h, const Color(0xFFDDE4F2), 0.75 * (1 - h));
    }
    c
      ..save()
      ..translate(0, wiegt);
    for (var i = 2; i >= 1; i--) {
      Nachtzug.wagen(c, Offset(lx - 112.0 * i, 0), schnee: 0.5);
    }
    c
      ..save()
      ..translate(lx, 0);
    AnkunftNachtexpress.lok(c, weg);
    c
      ..restore()
      ..restore();
    if (pfiff > 0) {
      for (var i = 0; i < 7; i++) {
        schein(c, Offset(lx + 70 - 5 * i * (0.4 + a.seit), -39 - 9 * a.seit * (0.5 + wuerfel(i)) - 2 * i * wuerfel(i + 5)), 3 + 6 * a.seit + 2 * wuerfel(i + 2), Colors.white, 0.9 * pfiff);
      }
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCircle(center: Offset(lx + 70, -39), radius: 6 + 6.0 * i + 5 * a.seit), -2.4, 1.6, false, strich(Nachtzug.weiss.withValues(alpha: 0.7 * pfiff), 0.8));
      }
    }
    // Der Schnee stiebt von den Schienen.
    final v0 = Path()..moveTo(-2, b.tief + 1);
    for (var x = -2.0; x <= b.breit + 2; x += 3) {
      v0.lineTo(x, 5.4 - 0.9 * math.sin((x + weg) * 0.13) - 0.5 * math.sin((x + weg) * 0.31));
    }
    c.drawPath(v0..lineTo(b.breit + 2, b.tief + 1)..close(), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFAEBDDC), Color(0xFF52628E), Color(0xFF1C2644)]).createShader(Rect.fromLTRB(0, 4, b.breit, b.tief)));
    for (var i = 0; i < 22; i++) {
      final h = (t * (0.8 + 0.6 * wuerfel(i)) + wuerfel(i + 4)) % 1;
      c.drawCircle(Offset(lx + 100 - 170 * wuerfel(i + 8) - 24 * h, 3 - 7 * math.sin(h * math.pi) * wuerfel(i + 3)), 0.4 + 0.7 * (1 - h), Paint()..color = Colors.white.withValues(alpha: 0.75 * (1 - h) * v));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Niemand kommt vorbei

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 0.94), m = b.breit / 2 + 11, t = a.zeit, n = a.mal, auf = n > 0 ? stoss(a.seit, 1.4) : 0.0, wackelt = 0.12 * math.sin(t * 9);
    c.translate(0, wackelt);
    Nachtzug.gang(c, b, m - 6, nummer: 8, an: 0.55, spalt: (i) => i == 0 ? 0.35 : 0);
    // Hinter der Tür schläft jemand.
    for (var i = 0; i < 2; i++) {
      final h = (t * 0.25 + i / 2) % 1;
      schreibe(c, 'z', Offset(m + 3 + 5 * h, -36 - 9 * h), gross: 2.6 + 2 * h, farbe: Nachtzug.weiss, alpha: 0.8 * math.sin(h * math.pi), winkel: 0.2);
    }
    // Die Ärztin auf ihrem Koffer, das Buch auf dem Schoß, ein Finger in der Luft.
    c
      ..drawOval(Rect.fromLTRB(m - 8, 1.4, m + 9, 3.4), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromLTRBR(m - 5.6, -5.8, m + 6.4, 2.4, const Radius.circular(1)), Paint()..color = const Color(0xFF6A4630))
      ..drawRect(Rect.fromLTRB(m - 3.4, -5.8, m - 2.2, 2.4), Paint()..color = const Color(0xFF452C1E))
      ..drawRect(Rect.fromLTRB(m + 3, -5.8, m + 4.2, 2.4), Paint()..color = const Color(0xFF452C1E));
    Nachtzug.szabo.sitze(
      c,
      Offset(m, 2.4),
      zeit: t,
      links: true,
      sitz: 8.2,
      licht: 0.95,
      nickt: 0.28 - 0.34 * (n > 1 ? auf : 0),
      hand: Offset.lerp(const Offset(6.6, -14.4), const Offset(5.4, -26.4), auf)!,
      andere: const Offset(6, -14),
      inDerHand: auf > 0.25 ? (c) => c.drawLine(const Offset(0.1, -0.4), const Offset(0.2, -2.8), strich(const Color(0xFFE2B48E), 0.8)) : null,
      inDerAnderen: (c) => c
        ..drawPath(Path()..moveTo(-3.6, -2.4)..lineTo(0, -1)..lineTo(3.6, -2.6)..lineTo(3.6, 1.6)..lineTo(0, 3)..lineTo(-3.6, 1.8)..close(), Paint()..color = const Color(0xFF8E2F38))
        ..drawPath(Path()..moveTo(-3.2, -2.6)..lineTo(0, -1.4)..lineTo(3.2, -2.8)..lineTo(3.2, 1)..lineTo(0, 2.4)..lineTo(-3.2, 1.2)..close(), Paint()..color = Nachtzug.weiss),
      amKopf: Villa.brille,
    );
    // Erst versucht es Huber mit der Dienstordnung, dann du auf Zehenspitzen.
    double vor(int k) => n > k ? (n == k + 1 ? sanft(a.seit, 0, 0.4) - 0.9 * sanft(a.seit, 0.7, 1.3) : 0.1) : 0;
    final h = vor(0), d = vor(1);
    Nachtzug.huber.male(c, Offset(m - 33 + 9 * h, 1.4), zeit: t, weg: 9 * h, tempo: n == 1 && a.seit < 1.3 ? 0.5 : 0, licht: 0.9, nickt: 0.04 + 0.2 * (h > 0.05 && h < 0.2 ? 1 : 0), hand: Offset(6.4, -17 - 2 * h), inDerHand: (c) => c
      ..drawRect(const Rect.fromLTRB(-1, -4.6, 4, 1.4), Paint()..color = Nachtzug.weiss)
      ..drawRect(const Rect.fromLTRB(-1, -4.6, 4, 1.4), strich(const Color(0xFFC9BE9F), 0.3)));
    c
      ..save()
      ..translate(m - 22 + 7 * d, 3.4);
    _du.male(c, weg: 7 * d, tempo: n == 2 && a.seit < 1.3 ? 0.5 : 0, licht: 0.95, zeit: t, beugt: 0.18 * d, nickt: 0.05, hand: Offset(5 + d, -14 - 3 * d), andere: Offset(4, -13 - 3 * d));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Was alle mitnehmen

  void _maleKoffer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1), m = b.breit / 2, t = a.zeit, da = a.her(_koffer);
    Nachtzug.speisewagen(c, b, m, (c, r) => Nachtzug.winter(c, r, t, weg: 24 * da, faellt: 0.5), an: 0.6);
    const farben = [Color(0xFF5B1F3A), Color(0xFF6E5A42), Color(0xFF2F5A66)];
    for (var i = 0; i < 3; i++) {
      final zu = a.mal > i ? (a.mal == i + 1 ? Curves.easeIn.transform((a.seit / 0.35).clamp(0, 1)) : 1.0) : 0.0, x = m + (i - 1) * (weit ? 25 : 19.4), hupf = a.mal == i + 1 ? stoss(a.seit - 0.3, 0.2) : 0.0, f = farben[i], y = 2.6 - 1.2 * hupf;
      c.drawOval(Rect.fromLTRB(x - 11, 1.4, x + 11, 4), Paint()..color = const Color(0x66000000));
      // Was jemand weiß, leuchtet, solange der Koffer offen steht.
      if (zu < 1) {
        schein(c, Offset(x, -13), 15, Nachtzug.licht, 0.8 * (1 - zu));
        c.drawPath(Path()..moveTo(x - 8, y - 11)..lineTo(x + 8, y - 11)..lineTo(x + 8, y - 11 - 13 * (1 - zu))..lineTo(x - 8, y - 11 - 13 * (1 - zu))..close(), Paint()..color = mische(f, Colors.black, 0.35));
        for (var k = 0; k < 3; k++) {
          final h = (t * 0.35 + k / 3 + i * 0.21) % 1;
          schreibe(c, '?', Offset(x - 4 + 4.0 * k + math.sin(t + k), y - 14 - 15 * h), gross: 3.4 + 1.6 * h, farbe: const Color(0xFFFFE2A0), alpha: math.sin(h * math.pi) * (1 - zu), winkel: 0.3 * math.sin(k * 2.0 + t));
        }
      }
      c
        ..drawRRect(RRect.fromLTRBR(x - 9, y - 11.4, x + 9, y, const Radius.circular(1.2)), Paint()..color = f)
        ..drawRect(Rect.fromLTRB(x - 6.4, y - 11.4, x - 4.8, y), Paint()..color = mische(f, Colors.black, 0.35))
        ..drawRect(Rect.fromLTRB(x + 4.8, y - 11.4, x + 6.4, y), Paint()..color = mische(f, Colors.black, 0.35))
        ..drawArc(Rect.fromLTRB(x - 2.4, y - 8, x + 2.4, y - 4), 0, math.pi, false, strich(const Color(0xFF2B1712), 0.9));
      // Und etwas klemmt immer in der Ritze.
      switch (i) {
        case 0:
          c.drawPath(Path()..moveTo(x - 3, y - 11.4)..quadraticBezierTo(x - 5, y - 8, x - 3.4, y - 5)..lineTo(x - 0.6, y - 5.6)..quadraticBezierTo(x - 1.6, y - 8, x + 0.6, y - 11.4)..close(), Paint()..color = const Color(0xFFB02A3C));
        case 1:
          c
            ..drawPath(Path()..moveTo(x + 2, y - 11.4)..quadraticBezierTo(x + 3.6, y - 8, x + 2.6 + 0.4 * math.sin(t * 2), y - 5.6), strich(Nachtzug.gold, 0.5))
            ..drawCircle(Offset(x + 2.6 + 0.4 * math.sin(t * 2), y - 4), 1.6, Paint()..color = Nachtzug.gold)
            ..drawCircle(Offset(x + 2.6 + 0.4 * math.sin(t * 2), y - 4), 1.1, Paint()..color = Nachtzug.weiss);
        default:
          c
            ..drawLine(Offset(x + 1, y - 11.4), Offset(x + 5, y - 21), strich(const Color(0xFFBFC6CE), 0.5))
            ..drawCircle(Offset(x + 5, y - 21), 0.7, Paint()..color = const Color(0xFFBFC6CE));
      }
      if (zu >= 1) {
        c
          ..drawRect(Rect.fromLTRB(x - 9, y - 11.8, x + 9, y - 10.6), Paint()..color = mische(f, Colors.white, 0.18))
          ..drawRect(Rect.fromLTRB(x - 6.2, y - 11.6, x - 5, y - 9.6), Paint()..color = Nachtzug.gold)
          ..drawRect(Rect.fromLTRB(x + 5, y - 11.6, x + 6.2, y - 9.6), Paint()..color = Nachtzug.gold);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Kein bisschen verschnupft

  void _maleBlatt(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_blatt), f = a.fertigHer(_blatt), los = f > 0 ? stoss(f, 0.6) : 0.0, danach = sanft(f, 0.1, 0.7);
    Nachtzug.speisewagen(c, b, m + 14, (c, r) => Nachtzug.winter(c, r, t, weg: 24 * t, faellt: 0.5), an: 0.45);
    c.drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, b.tief + 1), Paint()..color = const Color(0x40101420));
    // Je länger man es zurückhält, desto kleiner werden die Augen.
    c
      ..save()
      ..translate(m + 0.3 * math.sin(t * 40) * p * (f > 0 ? 0 : 1), -23 + 7 * los - 2.4 * p * (1 - danach));
    Nachtzug.gesicht(c, Offset.zero, look, t, g: 1.2 + 0.05 * los, rot: 0.3 + 0.7 * p, zu: math.max(0.92 * sanft(p, 0.3, 0.9) * (1 - danach), los > 0.05 ? 1 : 0), mund: los > 0.1 ? 1.4 : 0.8 * sanft(p, 0.5, 1) * (1 - danach));
    c.restore();
    // Der Tisch und das Blatt, das zu früh aufhört. Beim Niesen macht es einen Ausflug.
    c
      ..drawRect(Rect.fromLTRB(-70, 3, b.breit + 70, b.tief + 1), Paint()..color = const Color(0xFFE2D8C2))
      ..drawRect(Rect.fromLTRB(-70, 3, b.breit + 70, 3.8), Paint()..color = Colors.white)
      ..save();
    final fliegt = f > 0 ? math.max(0.0, math.sin(math.min(f / 2, 1) * math.pi)) : 0.0;
    c
      ..translate(m + 9 * fliegt, 1 - 40 * fliegt)
      ..rotate(0.03 + 0.9 * fliegt * math.sin(f * 5));
    final blatt = Path()
      ..moveTo(-12, -12)
      ..lineTo(12, -12)
      ..lineTo(12.4, 4);
    for (var i = 1; i <= 12; i++) {
      blatt.lineTo(12.4 - 25 * i / 12, 4 + (i.isOdd ? 1.7 : -0.6) + 1.2 * wuerfel(i));
    }
    c
      ..drawPath(blatt.shift(const Offset(0.5, 0.8)), Paint()..color = const Color(0x44000000))
      ..drawPath(blatt..close(), Paint()..color = const Color(0xFFFBF5E4));
    for (var z = 0; z < 5; z++) {
      final w = Path()..moveTo(-9.4, -9 + 2.7 * z);
      for (var x = -9.4; x < (z == 4 ? 1 : 9.4 - 2 * wuerfel(z)); x += 0.7) {
        w.lineTo(x, -9 + 2.7 * z + 0.5 * math.sin(x * 4 + z) * (0.5 + 0.5 * wuerfel((x * 3).round())));
      }
      c.drawPath(w, strich(const Color(0xFF3A3550), 0.4));
    }
    c.restore();
    if (f > 0) {
      for (var i = 0; i < 16; i++) {
        final h = (f / 0.9).clamp(0.0, 1.0), w = (i / 15 - 0.5) * 2.6;
        c.drawCircle(Offset(m + 30 * h * math.sin(w), -11 + 20 * h * math.cos(w)), 0.4 + 0.5 * wuerfel(i), Paint()..color = Colors.white.withValues(alpha: 0.9 * (1 - h)));
      }
      final wort = saetze[3].trim().split(' ').last;
      schreibe(c, wort, Offset(m + (weit ? 27 : 0), weit ? -33 : -52), gross: 8.4 * Curves.easeOutBack.transform((f / 0.3).clamp(0, 1)) + 0.01, farbe: const Color(0xFFFFE2A0), winkel: -0.1 + 0.03 * math.sin(t * 24) * los);
    }
    c.restore();
  }
}
