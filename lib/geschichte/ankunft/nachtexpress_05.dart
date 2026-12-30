import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, Samstag elf Uhr nachts: Der Zug tut nur so, als ob er schläft. Ein Dackel niest, und ein Tropfen Wachs wandert
/// ins letzte saubere Taschentuch.
class AnkunftDasTaschentuch extends Ankunftsbild {
  AnkunftDasTaschentuch(super.look);

  static const _still = 0, _riegel = 1, _niest = 2, _wachs = 3;

  @override
  List<String> get atmo => const ['atmo_zug'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.2, tat: Tat.halten((l) => l.ankunft_n5_lauschen, Icons.hearing_rounded, dauer: 4.4, ab: 0.8, klang: (n) {
      if (n == 6 || n == 26) Klang.instanz.spiele('schalter', varianten: 2, laut: 0.35);
      if (n == 17) Klang.instanz.spiele('diele', varianten: 4, laut: 0.3);
    })),
    Augenblick(zeile: 1, nach: 1.6, tat: Tat.tippen((l) => l.ankunft_n5_klopfen, Icons.door_sliding_outlined, mal: 2, ab: 2.6, pause: 0.9, klang: (n) {
      Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.6);
      if (n == 2) Klang.instanz.spiele('riegel', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 600));
    })),
    Augenblick(zeile: 2, nach: 2, tat: Tat.tippen((l) => l.ankunft_n5_gesundheit, Icons.pets_rounded, mal: 2, ab: 2, pause: 1.6, klang: (_) => Klang.instanz.einmal('szene_niesen', laut: 0.6))),
    Augenblick(zeile: 3, nach: 2.2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_n5_kratzen, Icons.content_cut_rounded, dauer: 1.8, weg: 0.5, ab: 0.8, klang: (n) {
      if (n % 7 == 3) Klang.instanz.spiele('hand_kratzen', varianten: 2, laut: 0.5);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    if (a.i == _wachs) {
      _maleWachs(c, b, a);
    } else {
      _maleGang(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  void _maleGang(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.3 : 1.05), t = a.zeit, lauscht = a.anteil(_still), hin = a.i >= _riegel ? sanft(a.her(_riegel), 0, 2.4) : 0.0;
    // Erst schaut man den Gang hinunter, dann wandert der Blick zu einer Tür.
    final m = b.breit / 2 + 12 - 12 * hin, zu = a.i == _riegel && a.fertigHer(_riegel) > 0 || a.i > _riegel;
    double spalt(int i) {
      // Wer so tut, als ob er schläft, macht noch einmal kurz Licht.
      if (i == 0) return zu ? 0.0 : 0.75;
      final h = (t * 0.36 + wuerfel(i + 6)) % 1;
      return h < 0.3 && wuerfel(i + 2) > 0.25 && a.i == _still ? 0.75 * math.min(1, math.sin(h / 0.3 * math.pi) * 3) : 0;
    }

    Nachtzug.gang(c, b, m, nummer: 8, an: 0.25, spalt: spalt);
    // Ein Riegel fährt vor.
    if (hin > 0) {
      final vor = a.i > _riegel ? 1.0 : sanft(a.fertigHer(_riegel), 0.4, 0.7);
      c
        ..drawRRect(RRect.fromLTRBR(m + 2.4, -23.2, m + 8.6, -21, const Radius.circular(0.4)), Paint()..color = const Color(0xFF6A5230))
        ..drawRRect(RRect.fromLTRBR(m + 1.8 + 3 * vor, -22.7, m + 6.2 + 3.4 * vor, -21.5, const Radius.circular(0.5)), Paint()..color = const Color(0xFFF0CC7A))
        ..drawCircle(Offset(m + 4 + 3 * vor, -22.1), 0.9, Paint()..color = const Color(0xFFF0CC7A));
      if (a.i == _riegel && vor > 0 && vor < 1) {
        for (var i = 0; i < 4; i++) {
          c.drawLine(Offset(m + 10.5, -22 + (i - 1.5) * 0.9), Offset(m + 13.4, -22 + (i - 1.5) * 2.6), strich(Nachtzug.weiss, 0.5));
        }
      }
    }
    final wx = m - 17 + 4 * lauscht * (1 - hin), klopft = a.i == _riegel && a.mal > 0 ? stoss(a.seit, 0.3) : 0.0;
    // Der Dackel sitzt vor der Tür und denkt.
    if (a.i == _niest) {
      final da = a.her(_niest), n = a.mal > 0 ? stoss(a.seit, 0.55) : stoss(da - 1, 0.55), o = Offset(m + 11 - 5 * sanft(da, 0, 0.9), 2.6);
      Nachtzug.hund(c, o, t, links: true, sitzt: da > 0.8, niest: n, g: 1.05);
      if (n > 0.05) {
        for (var i = 0; i < 9; i++) {
          final w = wuerfel(i);
          c.drawCircle(o + Offset(-7 - 9 * w * n, -5.6 + 5 * (wuerfel(i + 9) - 0.3)), 0.25 + 0.3 * w, Paint()..color = Colors.white.withValues(alpha: n));
        }
      }
      // Er weiß etwas. In der Blase steht eine Schrift, die nur ein Dackel lesen kann.
      final weiss = sanft(a.fertigHer(_niest), 0, 0.7);
      if (weiss > 0) {
        c.saveLayer(null, Paint()..color = Colors.white.withValues(alpha: weiss));
        for (final (dx, dy, r) in const [(1.4, -12.6, 0.6), (3.0, -15.0, 1.0)]) {
          c.drawCircle(o + Offset(dx, dy), r, Paint()..color = Nachtzug.weiss);
        }
        final wolke = Rect.fromCenter(center: o + const Offset(7.6, -21.6), width: 17, height: 8.4);
        c.drawRRect(RRect.fromRectAndRadius(wolke, const Radius.circular(4)), Paint()..color = Nachtzug.weiss);
        for (var i = 0; i < 4; i++) {
          final p = Offset(wolke.left + 3 + i * 3.7, wolke.center.dy + 0.8 + (i.isEven ? 0.8 : -0.8));
          c.drawOval(Rect.fromCenter(center: p, width: 1.6, height: 1.3), Paint()..color = const Color(0xFF6E4326));
          for (var k = -1; k <= 1; k++) {
            c.drawCircle(p + Offset(k * 0.8, -1.3 + 0.3 * k.abs()), 0.38, Paint()..color = const Color(0xFF6E4326));
          }
        }
        c.restore();
      }
    }
    c
      ..save()
      ..translate(wx + (a.i == _riegel ? 5 * hin : 5), 2.2);
    _du.male(c, weg: 4 * lauscht + 9 * hin, tempo: a.i == _riegel ? 0.6 * stoss(a.her(_riegel), 2.4) : 0.4 * a.tempo, licht: 0.8, zeit: t, beugt: 0.1 * lauscht * (1 - hin) + (a.i == _niest ? 0.12 : 0), nickt: a.i == _niest ? 0.3 : 0.05, hand: a.i == _riegel && hin > 0.95 ? Offset(7 + 1.2 * klopft, -21) : Offset(5, -17 - 4 * stoss(lauscht, 1)), inDerHand: a.i == _riegel ? null : _kerze(t));
    c.restore();
    Villa.dunkel(c, b, Offset(wx + 8, -17), 52, 0.62);
    c.restore();
  }

  static void Function(Canvas c) _kerze(double t) => (c) {
    schein(c, const Offset(0, -4), 12, Nachtzug.licht, 0.6);
    Villa.kerze(c, const Offset(0, 0.6), t, lang: 3.4, g: 0.8);
  };

  // ------------------------------------------------------------------ Ein Tropfen

  void _maleWachs(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.2 : 1), m = b.breit / 2, p = a.anteil(_wachs), fertig = sanft(a.fertigHer(_wachs), 0.2, 1.3), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haut = Color(0xFF000000 | int.parse(look.skin.substring(1), radix: 16));
    // Der Läufer aus der Nähe, von oben.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFF7A2A36));
    for (var y = -b.hoch - b.hoch % 9; y < b.tief + 9; y += 9) {
      for (var x = m % 14 - 14; x < b.breit + 14; x += 14) {
        final o = Offset(x + (y / 9).round() % 2 * 7, y);
        c.drawPath(Path()..moveTo(o.dx, o.dy - 3)..lineTo(o.dx + 4.6, o.dy)..lineTo(o.dx, o.dy + 3)..lineTo(o.dx - 4.6, o.dy)..close(), strich(const Color(0xFF9A4450), 0.6));
      }
    }
    for (final x in const [-66.0, 66.0]) {
      c.drawRect(Rect.fromLTRB(m + x - 1, -b.hoch - 1, m + x + 1, b.tief + 1), Paint()..color = Nachtzug.gold.withValues(alpha: 0.5));
    }
    schein(c, Offset(m - 4, -20), 50, Nachtzug.licht, 0.4);
    // Drei Tropfen. Einer davon kommt mit.
    void tropfen(Offset o, double g, [double alpha = 1]) => c
      ..drawOval(Rect.fromCenter(center: o + Offset(0.6 * g, 0.9 * g), width: 7.4 * g, height: 5.8 * g), Paint()..color = const Color(0xFF3A1018).withValues(alpha: 0.5 * alpha))
      ..drawOval(Rect.fromCenter(center: o, width: 7 * g, height: 5.4 * g), Paint()..color = const Color(0xFFF0E8DA).withValues(alpha: alpha))
      ..drawOval(Rect.fromCenter(center: o + Offset(-0.8 * g, -0.7 * g), width: 3.6 * g, height: 2.2 * g), Paint()..color = Colors.white.withValues(alpha: 0.9 * alpha));
    tropfen(Offset(m - 26, -36), 0.7);
    tropfen(Offset(m + 24, -41), 0.5);
    final von = Offset(m - 11, -25), nach = Offset(m + 15, -15), wo = Offset.lerp(von, nach, sanft(p, 0.45, 1))! + Offset(0, -6 * stoss(p - 0.45, 0.55));
    // Das letzte saubere Taschentuch, mit Kante und Knick.
    c
      ..save()
      ..translate(nach.dx, nach.dy + 1)
      ..rotate(0.12);
        c
      ..drawRRect(RRect.fromLTRBR(-12, -10, 13, 12, const Radius.circular(1)), Paint()..color = const Color(0x443A1018))
      ..drawRRect(RRect.fromLTRBR(-12.6, -11, 12.6, 11, const Radius.circular(1)), Paint()..color = const Color(0xFFF4F6F8))
      ..drawRRect(RRect.fromLTRBR(-11, -9.4, 11, 9.4, const Radius.circular(0.6)), strich(const Color(0xFF9FB3CC), 0.5))
      ..drawLine(const Offset(0, -11), const Offset(0, 11), strich(const Color(0xFFDCE3EA), 0.4))
      ..drawLine(const Offset(-12.6, 0), const Offset(12.6, 0), strich(const Color(0xFFDCE3EA), 0.4));
    c.restore();
    tropfen(wo, 1, 1 - sanft(fertig, 0.5, 0.7));
    if (fertig > 0) {
      // Vier Zipfel klappen darüber.
      c
        ..save()
        ..translate(nach.dx, nach.dy + 1)
        ..rotate(0.12);
      for (var i = 0; i < 4; i++) {
        final k = sanft(fertig, 0.15 * i, 0.15 * i + 0.5);
        c
          ..save()
          ..rotate(i * math.pi / 2)
          ..drawPath(Path()..moveTo(-11.6, -11)..lineTo(11.6, -11)..lineTo(0, -11 + 13 * k)..close(), Paint()..color = i.isEven ? const Color(0xFFE6ECF1) : const Color(0xFFF6F8FA))
          ..drawLine(Offset(-11.6, -11), Offset(0, -11 + 13 * k), strich(const Color(0xFFC3CFDA), 0.4))
          ..drawLine(Offset(11.6, -11), Offset(0, -11 + 13 * k), strich(const Color(0xFFC3CFDA), 0.4))
          ..restore();
      }
      c.drawCircle(Offset.zero, 0.8 * fertig, Paint()..color = const Color(0xFFC3CFDA));
      c.restore();
    }
    // Die Hand mit dem Messerchen: Erst schabt sie, dann schiebt sie den Tropfen hinüber.
    final weg = sanft(fertig, 0, 0.5), schabt = p < 0.45 ? 1.3 * math.sin(p * 60) : 0.0, h = wo + Offset(-5 + schabt - 16 * weg, 2 + 26 * weg);
    c
      ..save()
      ..translate(h.dx, h.dy)
      ..rotate(-0.35)
      ..drawLine(const Offset(-14, 9), const Offset(-40, 40), strich(mische(mantel, Colors.black, 0.1), 13))
      ..drawLine(const Offset(-12.6, 7.6), const Offset(-15, 10.4), strich(Nachtzug.weiss, 10))
      ..drawPath(Path()..moveTo(3.4, -1)..lineTo(-6, 1.6)..lineTo(-6, 3.4)..lineTo(2, 1.4)..close(), Paint()..color = const Color(0xFFD5DCE2))
      ..drawLine(const Offset(-6, 2.6), const Offset(-13, 6), strich(const Color(0xFF7A3E2C), 2.4))
      ..drawOval(const Rect.fromLTRB(-16, 1.4, -6.4, 9.8), Paint()..color = haut);
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(-8.4 - 1.7 * i, 2 + 0.7 * i), Offset(-6.8 - 1.8 * i, 5.4 + 0.8 * i), strich(mische(haut, const Color(0xFF7A3A30), 0.12 + 0.04 * i), 1.9));
    }
    c
      ..restore()
      ..restore();
  }
}
