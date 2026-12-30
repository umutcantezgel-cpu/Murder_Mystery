import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'gewoelbekeller.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Schlosskeller, fünf Uhr: ein Gähnen, das umgeht, einer, der mit offenen Augen schläft, und ein Bleistift hinter der Tür.
class AnkunftZehnSchritte extends Ankunftsbild {
  AnkunftZehnSchritte(super.look);

  static const _schlaf = 1, _tuer = 2;

  @override
  List<String> get atmo => const ['atmo_hundertschlafen', 'atmo_hundertschlafen', 'atmo_keller'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.4, tat: Tat.halten((l) => l.ankunft_sk7_gaehnen, Icons.bedtime_outlined, dauer: 4.4, ab: 0.8, klang: (n) {
      if (n == 1 || n == 8 || n == 14) Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.4, tonhoehe: 0.9 + 0.02 * n);
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, klang: () => Klang.instanz.einmal('szene_schnarchen', laut: 0.4), tat: Tat.tippen((l) => l.ankunft_sk7_winken, Icons.waving_hand_outlined, mal: 3, ab: 1.6, pause: 0.7, klang: (n) => n == 3 ? Klang.instanz.einmal('szene_tassespuelt', laut: 0.7) : Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.3))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_sk7_lauschen, Icons.hearing_rounded, dauer: 5, ab: 0.8, klang: (n) {
      if (n > 1 && n < 13 && n.isOdd) Klang.instanz.spiele('stift', varianten: 2, laut: 0.45, spuerbar: false);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _schlaf:
        _maleSchlaf(c, b, a);
      case _tuer:
        _maleTuer(c, b, a);
      default:
        _maleGaehnen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Niemand hat mehr die Kraft, etwas darzustellen

  void _maleGaehnen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.22 : 0.98), m = b.breit / 2, t = a.zeit, p = a.anteil(0);
    Keller.raum(c, b, m, t, an: 0.7, kette: false);
    schein(c, Offset(m - 20, -26), 40, Keller.warm, 0.35);
    // Du fängst an. Dann geht es die Bank entlang.
    double gaehnt(int i) => stoss(p * 1.35 - 0.02 - 0.2 * i, 0.34);
    void maul(Canvas c, double g) {
      if (g > 0.05) c.drawOval(Rect.fromCenter(center: const Offset(2.3, 1.8), width: 1.3 * g, height: 2.4 * g), Paint()..color = const Color(0xFF5A2A24));
    }

    final d = weit ? 13.0 : 10.0, l = m - (weit ? 10 : 9);
    Keller.bank(c, l - 5, l + d * 3 + 6, y: 1.8);
    final leute = [Keller.leyla, Keller.murat, Keller.johanna, Keller.tim];
    for (final (i, wer) in leute.indexed) {
      final g = gaehnt(i + 1), muede = sanft(p, 0.2 * (i + 1) + 0.2, 0.2 * (i + 1) + 0.5);
      wer.sitze(c, Offset(l + d * i, 1.8), zeit: t + i, links: i.isOdd && i < 3, nickt: -0.22 * g + 0.2 * muede, beugt: 0.06 * muede, augenZu: g > 0.2 || (muede > 0.9 && i != 1), hand: Offset.lerp(const Offset(5.2, -13.4), const Offset(4.4, -22), g * 0.9)!, amKopf: (c) => maul(c, g));
    }
    final g = gaehnt(0);
    c
      ..save()
      ..translate(m - (weit ? 30 : 23), 3);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.24 * g, beugt: -0.07 * g, augenZu: g > 0.2, hand: Offset.lerp(const Offset(2, -12), const Offset(5, -29), g), andere: Offset.lerp(const Offset(1.4, -11.8), const Offset(-5, -28), g), amKopf: (c) => maul(c, g * 1.2));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Er schläft mit offenen Augen, sagt Serkan

  void _maleSchlaf(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.9), m = b.breit / 2, t = a.zeit, n = a.mal, winkt = n > 0 ? 1 - sanft(a.seit, 0.7, 1) : 0.0, kx = m + (weit ? 38 : 19);
    Keller.raum(c, b, kx, t, an: 0.56, kette: false);
    Keller.kamin(c, kx, t, glut: 0.42);
    // Elf Leute, ein Berg aus Jacken. Man sieht vor allem Haare.
    final breit = weit ? 46.0 : 34.0, by = weit ? 5.0 : 6.0;
    Keller.jacken(c, kx - 4, breit, y: by);
    const haare = [Color(0xFF2B1D14), Color(0xFFC9A76A), Color(0xFF493222), Color(0xFFD8C6A5), Color(0xFF1A1412), Color(0xFF7A5638), Color(0xFFC9A227)];
    for (var i = 0; i < 7; i++) {
      final x = kx - 4 + (i - 3) * breit / 6.6, hebt = 0.35 * math.sin(t * 1.5 + i * 1.3), y = by - 5.6 + (i - 3).abs() * 0.75 + hebt;
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, y), width: 5, height: 4.4), Paint()..color = const Color(0xFFE6BE9E))
        ..drawPath(Path()..addArc(Rect.fromCenter(center: Offset(x, y - 0.3), width: 5.4, height: 4.8), math.pi * 0.95, math.pi * 1.1)..close(), Paint()..color = haare[i])
        ..drawArc(Rect.fromCenter(center: Offset(x + 0.8, y + 0.4), width: 1.2, height: 0.7), 0.2, 2.7, false, strich(Keller.tinte, 0.25));
    }
    for (var i = 0; i < 3; i++) {
      final z = (t * 0.22 + i / 3) % 1, o = Offset(kx - 12 + 9.0 * i + 2 * math.sin(z * 6), by - 10 - 14 * z), g = 1 + 1.4 * z;
      c.drawPath(Path()..moveTo(o.dx - g, o.dy - g)..lineTo(o.dx + g, o.dy - g)..lineTo(o.dx - g, o.dy + g)..lineTo(o.dx + g, o.dy + g), strich(Keller.creme.withValues(alpha: 0.7 * math.sin(z * math.pi)), 0.5));
    }
    // Damir spült, ganz leise, eins nach dem anderen.
    if (weit) {
      Keller.enes.male(c, Offset(m - 60, 0.4), zeit: t, licht: 0.85, nickt: 0.14, hand: Offset(6 + 0.8 * math.sin(t * 3), -16.4 + 0.8 * math.cos(t * 3)), andere: const Offset(5.6, -17.4), inDerAnderen: (c) => Keller.tee(c, const Offset(0.4, 1.6), t, g: 0.9, dampf: false));
      Keller.theke(c, m - 76, m - 44, y: 2);
      for (var i = 0; i < 4; i++) {
        Keller.tee(c, Offset(m - 53 + 2.6 * i, -12.5), t, g: 0.8, dampf: false);
      }
    }
    // Herr Schneider auf der Kiste: Die Augen sind offen, sonst nichts.
    final sx = m - (weit ? 14 : 10);
    Keller.kiste(c, sx, y: 3);
    Keller.schneider.sitze(c, Offset(sx, 3), zeit: 0.4, licht: 0.9, links: true, nickt: 0.06 + 0.02 * math.sin(t * 1.4), hand: const Offset(5, -12.6), andere: const Offset(4.2, -12.4), amKopf: (c) => c
      ..drawCircle(const Offset(1.7, -0.3), 0.8, Paint()..color = Colors.white)
      ..drawCircle(const Offset(1.8, -0.2), 0.35, Paint()..color = Keller.tinte));
    c
      ..save()
      ..translate(sx - (weit ? 15 : 13), 4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.9, zeit: t, beugt: 0.12, hand: Offset.lerp(const Offset(3, -12.6), Offset(9 + 1.8 * math.sin(a.seit * 11), -23.6), winkt), andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Dann hört man ihn nicht mehr

  void _maleTuer(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.24 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_tuer), tx = m + (weit ? 16 : 9), still = sanft(p, 0.78, 0.84);
    Keller.raum(c, b, tx, t, an: 0.3, kette: false);
    Keller.bogentuer(c, tx, t, licht: 1);
    // Was man hört, sieht aus wie das, was entsteht: ein Strich, noch einer, dann keiner.
    final laenge = math.min(p, 0.78) / 0.78;
    if (laenge > 0) {
      final pts = <Offset>[];
      for (var i = 0; i <= 90 * laenge; i++) {
        final w = i / 90;
        pts.add(Offset(tx - 9 - 30 * w, -32 + 11 * w + 3.4 * math.sin(i * 0.9) * (0.5 + 0.5 * math.sin(i * 0.17).abs())));
      }
      if (pts.length > 1) {
        c.drawPath(glatt(pts), strich(const Color(0xFFFFE3A8).withValues(alpha: 0.9 - 0.65 * still), 0.7));
        if (still <= 0 && p > 0) {
          c
            ..save()
            ..translate(pts.last.dx, pts.last.dy)
            ..rotate(-0.7)
            ..drawPath(Path()..moveTo(0, 0)..lineTo(2, -0.8)..lineTo(2, 0.8)..close(), Paint()..color = const Color(0xFFF3DDB0))
            ..drawRect(const Rect.fromLTRB(2, -0.8, 9, 0.8), Paint()..color = const Color(0xFFE2B13C))
            ..drawRect(const Rect.fromLTRB(9, -0.8, 10.4, 0.8), Paint()..color = const Color(0xFFD9737C))
            ..restore();
        }
      }
    }
    if (still > 0) {
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(tx - 36 - 3.0 * i, -22), 0.7, Paint()..color = const Color(0xFFFFE3A8).withValues(alpha: still * (0.4 + 0.5 * math.sin(t * 3 - i).abs())));
      }
    }
    c
      ..save()
      ..translate(tx - (weit ? 21 : 18), 3.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.85, zeit: t, beugt: 0.1 + 0.06 * p, nickt: 0.04, hand: Offset.lerp(const Offset(2, -12), const Offset(3.2, -25), sanft(p, 0, 0.15)), andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }
}
