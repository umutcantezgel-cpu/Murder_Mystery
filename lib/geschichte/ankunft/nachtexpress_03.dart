import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, Samstagnachmittag: ein Zug wie ein Kissen, Zahnstocher für elf Jahre, eine Heizung, die seufzt, und eine Tasse.
class AnkunftDasKissen extends Ankunftsbild {
  AnkunftDasKissen(super.look);

  static const _kissen = 0, _vorrat = 1, _heizung = 2, _tasse = 3;

  @override
  List<String> get atmo => const ['atmo_schnee', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n3_kissen, Icons.bed_outlined, mal: 3, ab: 1, pause: 0.8, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.9))),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n3_zaehlen, Icons.checklist_rounded, mal: 3, ab: 0.6, pause: 1.1, klang: (n) {
      const was = ['hand_koerner', 'hand_topfdeckel', 'hand_spaene'];
      Klang.instanz.spiele(was[n - 1], varianten: 2, laut: 0.7);
    })),
    Augenblick(zeile: 2, nach: 1.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_n3_hin, Icons.directions_walk_rounded, dauer: 4, ab: 0.6, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.35);
      if (n == 25) Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.6);
    })),
    Augenblick(zeile: 3, nach: 1.8, tat: Tat.halten((l) => l.ankunft_n3_dampf, Icons.emoji_food_beverage_outlined, dauer: 3.4, ab: 0.8)),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _kissen:
        _maleKissen(c, b, a);
      case _vorrat:
        _maleVorrat(c, b, a);
      case _heizung:
        _maleHeizung(c, b, a);
      default:
        _maleTasse(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Von außen

  void _maleKissen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 0.95 : 0.62), m = b.breit / 2, t = a.zeit, druck = a.mal > 0 ? stoss(a.seit, 0.5) : 0.0, federt = a.mal > 0 ? math.sin(a.seit * 9) * math.exp(-a.seit * 2.4) : 0.0;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 2), const [Color(0xFFAEBDD2), Color(0xFFE4EAF1)]);
    for (final (hoch, f, saat) in const [(34.0, Color(0xFFC5D0DF), 1.0), (22.0, Color(0xFFD6DFEA), 3.0)]) {
      c.drawPath(huegel(-4, b.breit + 6, hoch, 12, 31, saat), Paint()..color = f);
    }
    for (var i = 0; i < 9; i++) {
      final x = b.breit * (i + 0.5 * wuerfel(i)) / 8, h = 13 + 8 * wuerfel(i + 4), y = -17 - 3 * wuerfel(i + 9);
      c
        ..drawPath(Path()..moveTo(x, y - h)..lineTo(x + h * 0.3, y)..lineTo(x - h * 0.3, y)..close(), Paint()..color = const Color(0xFF8FA3B8))
        ..drawPath(Path()..moveTo(x, y - h)..lineTo(x + h * 0.15, y - h * 0.5)..lineTo(x - h * 0.13, y - h * 0.56)..close(), Paint()..color = Colors.white);
    }
    // Der Zug steckt bis zu den Fenstern im Schnee.
    for (final dx in const [-168.0, -56.0, 56.0]) {
      Nachtzug.wagen(c, Offset(m + dx, 0), hell: 0.75, schnee: 1);
    }
    // Und obendrauf ein Kissen: Bei jedem Druck gibt es nach und federt zurück.
    final p = Path()..moveTo(-8, 4), dick = 7.0 + 1.6 * a.mal - 4 * druck + 1.4 * federt;
    p.lineTo(-8, -36);
    for (var x = -8.0; x <= b.breit + 8; x += 3) {
      final u = ((x - m + 168) % 112) / 112, rund = math.sin(u.clamp(0.0, 1.0) * math.pi);
      p.lineTo(x, -40.4 - dick * (0.35 + 0.65 * math.pow(rund, 0.5)) - 0.6 * math.sin(x * 0.3));
    }
    p.lineTo(b.breit + 8, -37.6);
    for (var x = b.breit + 8; x >= -8; x -= 4) {
      p.lineTo(x, -37.4 + 1.5 * math.sin(x * 0.42) * math.sin(x * 0.13));
    }
    c.drawPath(p..close(), Paint()..color = const Color(0xFFF6F9FC));
    final v = Path()..moveTo(-8, b.tief + 1);
    for (var x = -8.0; x <= b.breit + 8; x += 3) {
      v.lineTo(x, -18.4 - 1.5 * math.sin(x * 0.11) - 0.8 * math.sin(x * 0.37) - 1.4 * a.mal * 0.5 + 0.8 * federt);
    }
    c.drawPath(v..lineTo(b.breit + 8, b.tief + 1)..close(), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFDFEFF), Color(0xFFC6D3E3), Color(0xFF7488A6)]).createShader(Rect.fromLTRB(0, -20, b.breit, b.tief)));
    // Knöpfe und Nähte, wie es sich gehört.
    for (final dx in const [-112.0, 0.0, 112.0]) {
      for (final k in const [-32.0, 0.0, 32.0]) {
        final o = Offset(m + dx + k, -10.5 + 0.8 * federt);
        c
          ..drawArc(Rect.fromCenter(center: o, width: 12, height: 5), 0.3, 2.5, false, strich(const Color(0x66A3B5CC), 0.6))
          ..drawCircle(o, 0.9, Paint()..color = const Color(0xFFB4C4D8));
      }
    }
    if (a.mal > 0 && a.seit < 1.4) {
      for (var i = 0; i < 26; i++) {
        final w = wuerfel(i + a.mal * 9), x = m + (w - 0.5) * 76, h = a.seit / 1.4;
        c.drawCircle(Offset(x + (w - 0.5) * 26 * h, -44 - 17 * h * (0.4 + wuerfel(i + 3)) + 12 * h * h), 0.5 + 0.8 * wuerfel(i + 7), Paint()..color = Colors.white.withValues(alpha: 1 - h));
      }
    }
    schnee(c, b, t, flocken: 90, wind: 3, tempo: 7);
    c.restore();
  }

  // ------------------------------------------------------------------ Kohle, Suppe, Zahnstocher

  void _maleVorrat(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 0.94), m = b.breit / 2 + (weit ? 0 : 2.4), t = a.zeit;
    // Der Gepäckwagen: Bretter, ein Regal, eine Laterne.
    c.drawRect(Rect.fromLTRB(-70, -b.hoch - 1, b.breit + 70, 1), Paint()..color = const Color(0xFF6E5442));
    for (var x = m % 7 - 77; x < b.breit + 70; x += 7) {
      c.drawLine(Offset(x, -b.hoch - 1), Offset(x, 1), strich(const Color(0xFF553F32), 0.4));
    }
    c.drawRect(Rect.fromLTRB(-70, -50, b.breit + 70, -47.6), Paint()..color = const Color(0xFF4A3529));
    Nachtzug.boden(c, b);
    if (b.breit > 90) {
      for (final (x, w, h, f) in const [(-50.0, 16.0, 11.0, Color(0xFF7A4B2C)), (-46.0, 11.0, 8.0, Color(0xFF3F5E55)), (44.0, 18.0, 13.0, Color(0xFF5B3A4E))]) {
        final u = x == -46 ? -11.0 : 0.0;
        c
          ..drawRRect(RRect.fromLTRBR(m + x, u - h, m + x + w, u, const Radius.circular(1)), Paint()..color = f)
          ..drawRect(Rect.fromLTRB(m + x + 2.4, u - h, m + x + 3.6, u), Paint()..color = mische(f, Colors.black, 0.35))
          ..drawRect(Rect.fromLTRB(m + x + w - 3.6, u - h, m + x + w - 2.4, u), Paint()..color = mische(f, Colors.black, 0.35));
      }
    }
    c
      ..save()
      ..translate(m - 24, -47.6)
      ..rotate(0.03 * math.sin(t * 1.3))
      ..drawLine(Offset.zero, const Offset(0, 7), strich(const Color(0xFF2B2A30), 0.4))
      ..translate(0, 7);
    Nachtzug.laterne(c);
    c.restore();
    double auf(int n) => a.mal > n ? 1 : a.mal == n ? sanft(a.seit, 0, 0.45) : 0;
    void zahl(String z, Offset o, double w) {
      if (w <= 0) return;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 4.4 + 2.6 * z.length, height: 7.4), const Radius.circular(1.2)), Paint()..color = Nachtzug.weiss.withValues(alpha: w));
      schreibe(c, z, o, gross: 5 * (0.7 + 0.3 * w), farbe: Nachtzug.samt, alpha: w, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    }

    // Kohle für zwei Tage.
    final k = auf(1), kx = m - 13.0;
    if (k > 0) {
      c.drawPath(Path()..moveTo(kx - 6, 1.4)..lineTo(kx - 5, -5)..lineTo(kx + 5, -5)..lineTo(kx + 6, 1.4)..close(), Paint()..color = const Color(0xFF4A4C58));
      for (var i = 0; i < 9; i++) {
        c.drawCircle(Offset(kx - 4.4 + 2.1 * (i % 5) + (i > 4 ? 1 : 0), -5.4 - (i > 4 ? 1.8 : 0) - 16 * (1 - k) * wuerfel(i + 2)), 1.5, Paint()..color = i.isEven ? const Color(0xFF1C1A20) : const Color(0xFF302D36));
      }
      zahl('2', Offset(kx, -14.6), k);
    }
    // Suppe für einen.
    final s = auf(2), sx = m + 3.0;
    if (s > 0) {
      c
        ..drawRRect(RRect.fromLTRBR(sx - 5.4, -8 + 1.4, sx + 5.4, 1.4, const Radius.circular(1.6)), Paint()..color = const Color(0xFFB97A42))
        ..drawRect(Rect.fromLTRB(sx - 6, -8, sx + 6, -6.4), Paint()..color = const Color(0xFFD69A5C))
        ..drawArc(Rect.fromLTRB(sx - 1.6, -11.2 - 6 * (1 - s), sx + 1.6, -7 - 6 * (1 - s)), math.pi, math.pi, false, strich(const Color(0xFF7A4A28), 0.8));
      zahl('1', Offset(sx, -16.6), s);
    }
    // Zahnstocher für elf Jahre: ein Turm bis unter die Decke, und er schwankt.
    final z = auf(3), zx = m + 20.0;
    if (z > 0) {
      for (var i = 0; i < 11; i++) {
        final da = sanft(a.mal > 3 ? 9 : a.seit, 0.05 * i, 0.05 * i + 0.25), y = 1.4 - 3.6 * i, schwankt = 0.0022 * i * i * math.sin(t * 2.2) * 10 * (i / 10);
        if (da <= 0) continue;
        c
          ..save()
          ..translate(zx + schwankt + (wuerfel(i) - 0.5) * 1.6, y - 14 * (1 - da))
          ..drawRect(const Rect.fromLTRB(-5.6, -3.4, 5.6, 0), Paint()..color = i.isEven ? const Color(0xFFD9B45A) : const Color(0xFFC05A4A))
          ..drawRect(const Rect.fromLTRB(-3.4, -2.8, 3.4, -0.7), Paint()..color = Nachtzug.weiss);
        for (var q = -2; q <= 2; q++) {
          c.drawLine(Offset(q * 1.2, -2.4), Offset(q * 1.2 + 0.4, -1), strich(const Color(0xFF9A6A3A), 0.3));
        }
        c.restore();
      }
      zahl('11', Offset(zx, -43.4), z);
    }
    // Huber zählt noch einmal nach.
    Nachtzug.huber.male(c, Offset(m - 27, 1), zeit: t, licht: 0.95, nickt: 0.1 - 0.4 * z, hand: Offset(5 + 0.6 * stoss(a.seit, 0.4), -16.6 - 1.4 * z), andere: const Offset(3.6, -14), inDerAnderen: (c) => c
      ..drawRect(const Rect.fromLTRB(-0.6, -3.6, 3.6, 1.4), Paint()..color = const Color(0xFF5A3426))
      ..drawRect(const Rect.fromLTRB(0, -3, 3.2, 0.9), Paint()..color = Nachtzug.weiss));
    c.restore();
  }

  // ------------------------------------------------------------------ Die Heizung

  void _maleHeizung(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.02), m = b.breit / 2 + (weit ? 6 : 8), t = a.zeit, p = a.anteil(_heizung), seufzt = stoss(((p - 0.6) / 0.4) * 1.2, 1.2), da = sanft(p, 0.35, 0.6);
    Nachtzug.kueche(c, b, m, t);
    // Der Herd holt Luft. Der Kellner sagt, das sei die Heizung.
    final voll = 1 + 0.012 * math.sin(t * 1.4) + 0.035 * sanft(p, 0.35, 0.6) * (1 - sanft(p, 0.62, 0.85));
    c
      ..save()
      ..translate(m, 0)
      ..scale(voll, voll)
      ..translate(-m, 0);
    Nachtzug.herd(c, m, b.hoch);
    c.restore();
    for (var i = 0; i < 5; i++) {
      final u = (t * 0.5 + i / 5) % 1, s = i.isEven ? 1.0 : -1.0;
      schein(c, Offset(m + s * (13 + 9 * u), -21 - 9 * u), 1.6 + 4.4 * u, Colors.white, 0.8 * (1 - u) * seufzt);
    }
    if (seufzt > 0.05) {
      for (final s in const [-1.0, 1.0]) {
        final w = Path()..moveTo(m + s * 15, -19);
        for (var k = 1; k <= 14; k++) {
          w.lineTo(m + s * (15 + k * 0.7), -19 - k * 0.4 + 1.0 * math.sin(k * 0.9 + t * 5));
        }
        c.drawPath(w, strich(const Color(0xFF8A7F6A).withValues(alpha: 0.8 * seufzt), 0.6));
      }
    }
    // Morel stellt sich davor. Er ist genau halb so breit wie der Herd.
    Nachtzug.morel.male(c, Offset(m + 2 - 1.6 * da, 1.6), zeit: t, links: true, licht: 0.98, nickt: 0.05 - 0.2 * seufzt, hand: Offset.lerp(const Offset(3, -13), const Offset(8.4, -17.4), da), andere: Offset.lerp(const Offset(1, -12.6), const Offset(-7.6, -16.6), da));
    // Acht Aussagen im Buch, eine davon ist gleich dran.
    c
      ..save()
      ..translate(m - 40 + 19 * p, 2.8);
    _du.male(c, weg: 19 * p, tempo: 0.7 * a.tempo, licht: 0.95, zeit: t, nickt: 0.14 * (1 - p), hand: const Offset(4.6, -15.6), andere: const Offset(3.8, -15), inDerHand: (c) => c
      ..drawPath(Path()..moveTo(-2.6, -1.6)..lineTo(0.2, -0.8)..lineTo(3, -1.8)..lineTo(3, 1.2)..lineTo(0.2, 2.2)..lineTo(-2.6, 1.4)..close(), Paint()..color = Nachtzug.weiss)
      ..drawLine(const Offset(0.2, -0.8), const Offset(0.2, 2.2), strich(const Color(0xFFB9A98A), 0.3))
      ..drawPath(Path()..moveTo(-2.6, 1.4)..lineTo(0.2, 2.2)..lineTo(3, 1.2), strich(Nachtzug.samt, 0.5)));
    c.restore();
    c.restore();
  }

  // ------------------------------------------------------------------ Der Nachttee

  void _maleTasse(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.2 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_tasse);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF1A1826));
    schein(c, Offset(m, -14), 62, const Color(0xFF7A4A34), 0.85);
    // Ein silbernes Tablett auf einem Klapptisch.
    c
      ..drawRect(Rect.fromLTRB(-2, 5, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF4A2A20))
      ..drawRect(Rect.fromLTRB(-2, 5, b.breit + 2, 6), Paint()..color = const Color(0xFF8A5438))
      ..drawOval(Rect.fromCenter(center: Offset(m, 5), width: 46, height: 7.6), Paint()..color = const Color(0xFF8F98A4))
      ..drawOval(Rect.fromCenter(center: Offset(m, 4.4), width: 43, height: 6.4), Paint()..color = const Color(0xFFCBD3DB));
    Haus.tasse(c, Offset(m - 1.4, 4), const Color(0xFFF7F1E2), g: 3.1);
    c.drawOval(Rect.fromCenter(center: Offset(m + 16, 3), width: 6, height: 2.4), Paint()..color = Colors.white);
    // Der Dampf weiß auch nicht mehr als du: Er wird zu einem Fragezeichen.
    const frage = <Offset>[Offset(0, -12), Offset(0, -17), Offset(0.4, -20.6), Offset(5.4, -24), Offset(9, -28.6), Offset(7, -36), Offset(0, -38.4), Offset(-7, -35.4), Offset(-8.6, -29)];
    final rauch = glatt([
      for (var i = 0; i < frage.length; i++)
        Offset.lerp(Offset(3.4 * math.sin(i / 8 * 6 + t * 1.3), -12 - 3.25 * i), frage[i], sanft(p, 0.15, 0.95))! + Offset(m - 1 + 0.5 * math.sin(t * 2 + i), 0),
    ]);
    const f = Color(0xFFF2EBDD);
    c
      ..drawPath(rauch, strich(f.withValues(alpha: 0.14), 7))
      ..drawPath(rauch, strich(f.withValues(alpha: 0.3), 3.6))
      ..drawPath(rauch, strich(f.withValues(alpha: 0.75), 1.4));
    c.restore();
  }
}
