import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, zehn vor eins: ein tropfender Nachtportier, eine offene Tür im Sturm, ein Lied, das aufhört, und ein Kaffee mit
/// Haut.
class AnkunftZimmerSieben extends Ankunftsbild {
  AnkunftZimmerSieben(super.look);

  static const _tuer = 1, _lied = 2, _tasse = 3;

  @override
  List<String> get atmo => const ['atmo_neon', 'atmo_hurrikan', 'atmo_hurrikan', 'atmo_neon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, klang: () => Klang.instanz.einmal('szene_milotropft', laut: 0.8), tat: Tat.tippen((l) => l.ankunft_bp2_serviette, Icons.dry_cleaning_outlined, mal: 3, ab: 1.4, pause: 0.8, klang: (_) => Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.6))),
    Augenblick(zeile: 1, nach: 1.4, schnitt: true, klang: () {
      Klang.instanz.einmal('szene_rauschzimmer', laut: 0.8);
      Klang.instanz.spiele('donner', varianten: 2, laut: 0.4, nach: const Duration(milliseconds: 900));
    }, tat: Tat.halten((l) => l.ankunft_bp2_zuhoeren, Icons.hearing_rounded, dauer: 5, ab: 1)),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, klang: () => Klang.instanz.einmal('szene_liedweg', laut: 0.9), tat: Tat.halten((l) => l.ankunft_bp2_lauschen, Icons.air_rounded, dauer: 3.4, ab: 2.4, klang: (n) {
      if (n == 6 || n == 18) Klang.instanz.spiele('ding_fenster', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp2_haut, Icons.coffee_rounded, mal: 3, ab: 1.8, pause: 0.9, klang: (n) => n == 3 ? Klang.instanz.einmal('szene_kaffeehaut', laut: 0.9) : Klang.instanz.spiele('butler_loeffel', varianten: 1, laut: 0.4))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _tuer:
        _maleTuer(c, b, a);
      case _lied:
        _maleLied(c, b, a);
      case _tasse:
        _maleTasse(c, b, a);
      default:
        _maleToby(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Das Wasser läuft ihm aus den Ärmeln

  void _maleToby(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.35 : 1.05), m = b.breit / 2 + (weit ? 6 : 4), t = a.zeit, n = a.mal;
    Motel.diner(c, b, m, t);
    // Die Tür steht offen, dahinter ist Hurrikan.
    final r = Rect.fromLTRB(m + 3, -34, m + 21, 0.4);
    c
      ..drawRect(r.inflate(1.6).intersect(Rect.fromLTRB(m - 9, -50, m + 40, 0.4)), Paint()..color = Motel.tuerkis)
      ..save()
      ..clipRect(r);
    verlauf(c, r, const [Color(0xFF0F1830), Color(0xFF33425F)]);
    Motel.palme(c, Offset(m + 16, 2), 0.72, 0.85, t);
    c.restore();
    Motel.regen(c, r, t, zahl: 34);
    // Es hat hereingeregnet, und er hört nicht auf zu tropfen.
    final pf = 6 + 5 * sanft(t, 0, 14);
    c.drawOval(Rect.fromLTRB(m + 8 - pf, 1.4, m + 8 + pf, 4.4), Paint()..color = const Color(0x88A8D8E4));
    Motel.toby.male(c, Offset(m + 8, 2.2), zeit: t, links: true, nickt: 0.12, beugt: 0.05, hand: const Offset(6.2, -15.4), andere: const Offset(5.4, -11.6), inDerHand: (c) {
      // Das war einmal ein Fax.
      final w = 0.3 * math.sin(t * 2);
      c.drawPath(Path()..moveTo(-1, -2.4)..lineTo(4.4, -2)..quadraticBezierTo(5.6, 1 + w, 4.6, 4.6 + w)..quadraticBezierTo(3, 3.6, 1.4, 5 + w)..quadraticBezierTo(0, 2, -1, -2.4)..close(), Paint()..color = const Color(0xFFDDE4E6));
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(0.2, -0.8 + 1.4 * i), Offset(3.6, -0.5 + 1.5 * i), strich(const Color(0x885A6A78), 0.35));
      }
    });
    for (var i = 0; i < 9; i++) {
      final f = (t * 1.1 + wuerfel(i)) % 1, x = m + 8 - const [6.0, 5.2, 5.8, 1.0, -2.0, -3.4, 2.6, 4.4, 6.2][i], y0 = const [-14.0, -10.8, -13.0, -8.0, -9.0, -7.0, -7.4, -11.0, -14.6][i];
      c.drawOval(Rect.fromCenter(center: Offset(x, y0 + (2.6 - y0) * f * f), width: 0.6, height: 1.3), Paint()..color = const Color(0xFFBFE2EE));
    }
    // Du reichst ihm Servietten. Eine Serviette ist kein Handtuch, aber es ist ein Anfang.
    final sx = m - (weit ? 30 : 21);
    Motel.theke(c, sx - 60, sx - 7);
    c.drawRRect(RRect.fromLTRBR(sx - 13, -19.4, sx - 9, -15.4, const Radius.circular(0.6)), Paint()..color = Motel.chrom);
    Motel.tasse(c, Offset(sx - 18, -15.4), g: 0.9);
    final gibt = n > 0 ? stoss(a.seit, 0.7) : 0.0;
    c
      ..save()
      ..translate(sx, 2);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, beugt: 0.1 * gibt, nickt: 0.04, hand: Offset(4 + 5 * gibt, -14 - 3 * gibt), andere: const Offset(2, -12));
    c.restore();
    for (var i = 0; i < n; i++) {
      final f = i == n - 1 ? sanft(a.seit, 0.1, 0.5) : 1.0, ziel = [Offset(m + 6.6, -20.6), Offset(m + 9.4, -14), Offset(m + 5.6, -10.6)][i], von = Offset(sx + 9, -17), o = Offset.lerp(von, ziel, f)! + Offset(0, -5 * math.sin(f * math.pi)), nass = i == n - 1 ? sanft(a.seit, 0.5, 1.4) : 1.0;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.3 * i - 0.2 + 3 * (1 - f))
        ..drawPath(Path()..moveTo(-2, -1.7)..lineTo(2, -1.7)..lineTo(2, 1.7 + 0.8 * nass)..quadraticBezierTo(0, 1.4, -2, 1.9 + 0.5 * nass)..close(), Paint()..color = mische(Colors.white, const Color(0xFF8FC4D0), 0.6 * nass))
        ..restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Er hat nicht Montag gesagt

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_tuer), b = Villa.naeher(c, b0, (weit ? 1.05 : 0.85) + 0.5 * p), m = b.breit / 2, t = a.zeit;
    final blitz = math.pow(math.max(0, math.sin(a.her(_tuer) * 1.1 + 0.3)), 60).toDouble();
    Motel.deck(c, b, m, t);
    if (blitz > 0.02) c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, 0), Paint()..color = const Color(0xFFCFE0F4).withValues(alpha: 0.35 * blitz));
    Motel.tuer(c, m - 38, '5');
    Motel.tuer(c, m - 19, '6');
    Motel.tuer(c, m + 19, '8');
    Motel.tuer(c, m + 38, '9');
    // Die Tür von Zimmer sieben schlägt. Dahinter rauscht ein Fernseher, sonst nichts.
    final flimmert = 0.55 + 0.45 * wuerfel((t * 14).floor()), auf = 0.86 + 0.1 * math.sin(t * 2.6) * math.sin(t * 1.3);
    Motel.tuer(c, m, '7', auf: auf, drin: (c, r) {
      verlauf(c, r, [const Color(0xFF16233C), mische(const Color(0xFF24395C), const Color(0xFFA9C8E8), 0.55 * flimmert)]);
      for (var i = 0; i < 26; i++) {
        final k = i + (t * 14).floor() * 7;
        c.drawRect(Rect.fromLTWH(r.left + r.width * wuerfel(k), r.top + r.height * wuerfel(k + 3), 1.6, 0.3), Paint()..color = Colors.white.withValues(alpha: 0.2 * flimmert));
      }
    });
    c.drawPath(Path()..moveTo(m - 5.6, 0.4)..lineTo(m + 5.6, 0.4)..lineTo(m + 13, 11)..lineTo(m - 11, 11)..close(), Paint()..color = const Color(0xFFA9C8E8).withValues(alpha: 0.16 + 0.22 * flimmert));
    schein(c, Offset(m, -9), 22, const Color(0xFFA9C8E8), 0.3 * flimmert);
    if (weit) Motel.pool(c, Rect.fromLTRB(m - 62, 12, m + 62, 24), t, hell: 0.35, wild: 1);
    Motel.palme(c, Offset(m - (weit ? 56 : 30), 6), 1.25, 0.9, t);
    Motel.regen(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), t, zahl: 110);
    c.restore();
  }

  // ------------------------------------------------------------------ Viv hört auf zu singen

  void _maleLied(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1), m = b.breit / 2 - (weit ? 6 : 6), t = a.zeit, da = a.her(_lied), still = sanft(da, 1.5, 1.8), p = a.anteil(_lied);
    Motel.lounge(c, b, m, t, an: 1 - 0.35 * still, zieht: 0.2 + 1.6 * p);
    // Der Fensterladen klappert, sobald niemand mehr singt.
    final f = Rect.fromLTRB(m + 21, -36, m + 37, -15);
    Motel.fenster(c, f, t, sturm: 0.6 + 0.4 * p);
    final klapp = 0.12 + (0.3 + 0.5 * p) * still * math.sin(t * 9).abs();
    c.drawPath(Path()..moveTo(f.right + 1.4, f.top - 1)..lineTo(f.right + 1.4 - 9 * klapp, f.top + 1)..lineTo(f.right + 1.4 - 9 * klapp, f.bottom - 1)..lineTo(f.right + 1.4, f.bottom + 1)..close(), Paint()..color = const Color(0xFF8A5A48));
    c.drawPath(Path()..moveTo(m - 17, 2)..lineTo(m + 9, 2)..lineTo(m + 13, 5)..lineTo(m - 21, 5)..close(), Paint()..color = const Color(0xFF7A4A3C));
    // Der Lichtkegel, und die Lampe schwingt im Durchzug.
    final w = 0.05 * math.sin(t * 1.6) * (0.3 + p);
    c
      ..drawPath(Path()..moveTo(m - 6 + 40 * w, -b.hoch)..lineTo(m - 3 + 40 * w, -b.hoch)..lineTo(m + 9, 3)..lineTo(m - 18, 3)..close(), Paint()..color = const Color(0xFFFFE6F2).withValues(alpha: 0.16 - 0.07 * still))
      ..drawOval(Rect.fromLTRB(m - 18, 1.6, m + 9, 4.6), Paint()..color = const Color(0xFFFFE6F2).withValues(alpha: 0.3 - 0.14 * still));
    final singt = 1 - still;
    Motel.viv.male(c, Offset(m - 6 + 0.5 * math.sin(t * 1.8) * singt, 3), zeit: t, nickt: -0.1 * singt + 0.14 * still, hand: Offset(5.4, -17 + 0.5 * math.sin(t * 2) * singt), andere: Offset.lerp(Offset(5 + 2 * math.sin(t * 1.4), -20), const Offset(1.6, -12), still), amKopf: (c) => c.drawOval(Rect.fromCenter(center: const Offset(2.7, 1.6), width: 1.2, height: 0.3 + 1.5 * singt * (0.6 + 0.4 * math.sin(t * 5))), Paint()..color = const Color(0xFF7A1C3A)));
    Motel.mikro(c, m + 1, y: 3);
    for (var i = 0; i < 4; i++) {
      final h = (da * 0.45 + i / 4) % 1, sichtbar = singt * math.sin(h * math.pi);
      if (sichtbar > 0.03) Villa.note(c, Offset(m + 4 + 11 * h, -26 - 7 * h + 1.5 * math.sin(h * 8)), sichtbar, g: 1.1);
    }
    // Die letzte Note fällt einfach herunter.
    final faellt = da - 1.7;
    if (faellt > 0) {
      final y = math.min(2.6, -27 + 15 * faellt * faellt);
      Villa.note(c, Offset(m + 9, y), 1 - sanft(da, 5, 7), g: 1.2, winkel: y > 2 ? 1.5 : 0.8 * faellt);
    }
    for (var i = 0; i < 7; i++) {
      final h = (t * 0.6 + wuerfel(i)) % 1, y = -34 + 28 * wuerfel(i + 5), x = b.breit * (1.1 - 1.3 * h), wie = p * math.sin(h * math.pi) * 0.4;
      if (wie > 0.02) c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 6, y - 2, x + 12, y)..quadraticBezierTo(x + 16, y + 1.4, x + 20, y - 0.6), strich(Colors.white.withValues(alpha: wie), 0.5));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der Kaffee hat eine Haut

  void _maleTasse(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.95), m = b.breit / 2, n = a.mal, da = a.her(_tasse), f = a.fertigHer(_tasse), tippt = n > 0 ? stoss(a.seit, 0.6) : 0.0;
    // Von oben: die Theke, eine Untertasse, eine Tasse, die niemand angerührt hat.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFFD9C7BC));
    for (var i = 0; i < 60; i++) {
      c.drawCircle(Offset(b.breit * wuerfel(i), -b.hoch + (b.hoch + b.tief) * wuerfel(i + 70)), 0.4 + 0.5 * wuerfel(i + 9), Paint()..color = [Motel.tuerkis, Motel.rosa, Motel.gelb][i % 3].withValues(alpha: 0.4));
    }
    final o = Offset(m, -22);
    c
      ..drawCircle(o + const Offset(1.4, 2), 21, Paint()..color = const Color(0x44301828))
      ..drawCircle(o, 21, Paint()..color = Motel.creme)
      ..drawCircle(o, 19, strich(Motel.tuerkis, 0.9))
      ..drawCircle(o + const Offset(1, 1.6), 14, Paint()..color = const Color(0x44301828))
      ..drawPath(Path()..addOval(Rect.fromCircle(center: o + const Offset(16.4, 0), radius: 4.6)), strich(Motel.creme, 2.4))
      ..drawPath(Path()..addOval(Rect.fromCircle(center: o + const Offset(16.4, 0), radius: 4.6)), strich(const Color(0x33301828), 0.4))
      ..drawCircle(o, 14, Paint()..color = Colors.white)
      ..drawCircle(o, 14, strich(const Color(0xFFD8CBBE), 0.5))
      ..drawCircle(o, 12, Paint()..color = const Color(0xFF4A2A1C))
      ..drawCircle(o, 11.6, Paint()..color = const Color(0xFF6A4431));
    // Die Haut legt sich in Falten, wo der Löffel sie anstupst.
    final stupst = o + [const Offset(-3, 2), const Offset(4, -2.4), const Offset(-1, 4.6), const Offset(-3, 2)][n], falten = n + (n > 0 ? -1 + sanft(a.seit, 0.1, 0.6) : 0.0);
    c
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: 11.6)));
    for (var i = 0; i < 3; i++) {
      final wie = (falten - i).clamp(0.0, 1.0), q = o + [const Offset(-3, 2), const Offset(4, -2.4), const Offset(-1, 4.6)][i];
      if (wie <= 0) continue;
      for (var k = 0; k < 4; k++) {
        c.drawArc(Rect.fromCenter(center: q, width: (4 + 4.0 * k) * wie, height: (3 + 3.0 * k) * wie), 0.4 + i, 2.6 + 0.4 * k, false, strich(const Color(0xFF8A6248).withValues(alpha: 0.9 - 0.15 * k), 0.6));
      }
    }
    c
      ..drawPath(Path()..addArc(Rect.fromCircle(center: o, radius: 9.4), 3.6, 1.1), strich(const Color(0x66FFE6D0), 0.9))
      ..restore();
    // Der Löffel kommt von rechts unten.
    final l0 = Offset.lerp(o + const Offset(17, 16), stupst, tippt)!;
    if (f < 0.6) {
      c
        ..drawLine(l0 + const Offset(1.6, 1.8), l0 + const Offset(27, 30), strich(const Color(0xFF9AA6B2), 1.7))
        ..drawLine(l0 + const Offset(1.2, 1.4), l0 + const Offset(27, 29.6), strich(Colors.white.withValues(alpha: 0.7), 0.4))
        ..save()
        ..translate(l0.dx, l0.dy)
        ..rotate(0.8)
        ..drawOval(const Rect.fromLTRB(-3.6, -2.2, 3.2, 2.2), Paint()..color = const Color(0xFFB9C4CE))
        ..drawOval(const Rect.fromLTRB(-2.6, -1.4, 2, 1), Paint()..color = const Color(0xFFDDE4EA))
        ..restore();
    }
    // Dann stehst du auf, und dein Schatten geht über die Theke.
    final steht = sanft(f, 0.5, 1.8), mantel = const Color(0xFF301828).withValues(alpha: 0.42 * math.min(1, da));
    c
      ..save()
      ..translate(m - 44 + 14 * steht, b.tief + 30 - 44 * steht)
      ..scale(2.4)
      ..drawPath(Path()..moveTo(-9, 20)..quadraticBezierTo(-10, -4, -3, -6)..lineTo(3, -6)..quadraticBezierTo(10, -4, 9, 20)..close(), Paint()..color = mantel)
      ..drawOval(const Rect.fromLTRB(-4.6, -16, 4.6, -5.6), Paint()..color = mantel)
      ..drawOval(const Rect.fromLTRB(-8.4, -14.4, 8.4, -11.4), Paint()..color = mantel)
      ..restore()
      ..restore();
  }
}
