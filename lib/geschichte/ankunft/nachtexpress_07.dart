import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, Sonntag früh um fünf: Knüllpapier, ein Spiegelbild, das zuhört, leere Taschen und eine Schlange von Leuten,
/// die etwas gestehen möchten.
class AnkunftDieSchlange extends Ankunftsbild {
  AnkunftDieSchlange(super.look);

  static const _spiegel = 1, _taschen = 2, _schlange = 3;

  @override
  List<String> get atmo => const ['atmo_schneezug', 'atmo_schnee', 'atmo_schnee', 'atmo_salon'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.4, tat: Tat.tippen((l) => l.ankunft_n7_nochmal, Icons.edit_note_rounded, mal: 3, ab: 0.8, pause: 1, klang: (_) {
      Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.7);
      Klang.instanz.spiele('zettel', varianten: 2, laut: 0.4, nach: const Duration(milliseconds: 620));
    })),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_n7_sagen, Icons.record_voice_over_outlined, dauer: 3.4, ab: 2.2)),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_n7_taschen, Icons.checkroom_rounded, richtung: AxisDirection.down, dauer: 1.8, weg: 0.4, ab: 1.6, klang: (n) {
      if (n == 6) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.6);
      if (n == 15) Klang.instanz.spiele('eigen_kleingeld', varianten: 1, laut: 0.6);
      if (n == 20) Klang.instanz.spiele('eigen_bonbon', varianten: 1, laut: 0.6);
    })),
    Augenblick(zeile: 3, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_n7_schauen, Icons.visibility_outlined, mal: 5, ab: 0.8, pause: 0.55, klang: (n) => Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.5, tonhoehe: const [1.0, 0.82, 1.24, 0.92, 1.36][n - 1]))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _spiegel:
        _maleSpiegel(c, b, a);
      case _taschen:
        _maleTaschen(c, b, a);
      default:
        _maleTisch(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _knaeuel(Canvas c, Offset o, double r, int saat) {
    final p = Path();
    for (var i = 0; i < 9; i++) {
      final w = i * 2 * math.pi / 9, q = o + Offset(math.cos(w), math.sin(w)) * r * (0.8 + 0.35 * wuerfel(i + saat));
      if (i == 0) {
        p.moveTo(q.dx, q.dy);
      } else {
        p.lineTo(q.dx, q.dy);
      }
    }
    c
      ..drawPath(p..close(), Paint()..color = Nachtzug.weiss)
      ..drawLine(o + Offset(-r * 0.6, -r * 0.2), o + Offset(r * 0.2, r * 0.3), strich(const Color(0xFFC9BE9F), 0.3))
      ..drawLine(o + Offset(r * 0.2, r * 0.3), o + Offset(r * 0.5, -r * 0.4), strich(const Color(0xFFC9BE9F), 0.3));
  }

  // ------------------------------------------------------------------ Am Tisch, und später die Schlange

  void _maleTisch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final schlange = a.i == _schlange, weit = b0.breit > 100, n = schlange ? a.mal : 0, b = Villa.naeher(c, b0, schlange ? (weit ? 1.1 : 0.72) : (weit ? 1.4 : 1.1)), m = b.breit / 2 - (schlange ? (weit ? 26 : 22) : 0), t = a.zeit, auf = schlange ? sanft(a.her(_schlange), 0.2, 0.8) : 0.0;
    Nachtzug.speisewagen(c, b, m - 9, (c, r) => Nachtzug.winter(c, r, t, wand: 0.9, faellt: 0.5), an: schlange ? 0.7 : 0.25);
    // Wer wartet, wartet höflich: der Reihe nach, im Mantel, mit einem Satz auf der Zunge.
    if (schlange) {
      final reihe = [Nachtzug.morel, Nachtzug.lukas, Nachtzug.braendli, Nachtzug.huber, Nachtzug.graefin];
      for (var i = 4; i >= 0; i--) {
        final x = m + 25 + 8.4 * i, da = n > i ? 1.0 : 0.0, seit = n == i + 1 ? a.seit : (n > i ? 9.0 : -1.0), ruft = da * sanft(seit, 0, 0.25);
        reihe[i].male(c, Offset(x, 1 + 1.4 * (i % 2)), zeit: t, links: true, licht: 0.5 + 0.48 * ruft, nickt: 0.1 - 0.16 * ruft, hand: Offset.lerp(const Offset(2.6, -13), Offset(2.6, -27 - 0.5 * math.sin(t * 3 + i)), ruft), andere: const Offset(2.4, -12.6), amKopf: i == 1 ? Nachtzug.brille : null);
        if (ruft > 0) {
          final o = Offset(x - 1, -35.6 - 3 * (i % 2) - 0.4 * math.sin(t * 2 + i));
          c
            ..drawCircle(o, 2.9 * ruft, Paint()..color = Nachtzug.weiss)
            ..drawPath(Path()..moveTo(o.dx - 1, o.dy + 2.4)..lineTo(o.dx + 0.4, o.dy + 4.6)..lineTo(o.dx + 1.4, o.dy + 2.2)..close(), Paint()..color = Nachtzug.weiss);
          schreibe(c, '!', o, gross: 4.4, farbe: Nachtzug.samt, alpha: ruft, stil: const TextStyle(fontFamily: MSchriftFamilie.erzaehlung, fontWeight: FontWeight.w700));
        }
      }
    }
    // Vier Stunden geübt. Das Ergebnis liegt auf dem Boden.
    for (var i = 0; i < 11 + (schlange ? 3 : 0); i++) {
      _knaeuel(c, Offset(m - 22 + 40 * wuerfel(i * 3 + 1), 2.4 + 5.6 * wuerfel(i + 31)), 1.2 + 0.6 * wuerfel(i), i);
    }
    Nachtzug.stuhl(c, m - 8);
    final wirft = !schlange && a.mal > 0 ? a.seit : 9.0, ausholen = stoss(wirft, 0.9);
    c
      ..save()
      ..translate(m - 8, 0.8);
    _du.sitze(c, licht: 0.75 + 0.2 * auf, zeit: t, sitz: 6.8, beugt: 0.12 * (1 - auf), nickt: 0.3 * (1 - auf) - 0.1 * auf, hand: Offset.lerp(Offset(7 + 0.4 * math.sin(t * 7) * (wirft > 1.2 ? 1 : 0), -13.8), const Offset(1, -25), ausholen)!, andere: const Offset(6, -13.4), inDerHand: ausholen > 0.1 && wirft < 0.5
        ? (c) => _knaeuel(c, Offset.zero, 1.7, 4)
        : (c) => c.drawLine(const Offset(0.4, 1), const Offset(-1.8, -3.4), strich(const Color(0xFFE0A04A), 0.6)));
    c.restore();
    Nachtzug.tisch(c, m - 1, m + 17, lampe: m + 13.6, an: 0.9);
    // Das Blatt, auf dem nicht viel steht.
    c.drawPath(Path()..moveTo(m + 1.4, -12.5)..lineTo(m + 9, -12.5)..lineTo(m + 9.8, -13.2)..lineTo(m + 2.2, -13.2)..close(), Paint()..color = Colors.white);
    for (var i = 0; i < 3 + (schlange ? 3 : a.mal); i++) {
      _knaeuel(c, Offset(m + 10.6 + 1.5 * (i % 3), -13.4 - 1.7 * (i ~/ 3)), 1.1, i + 20);
    }
    // Und noch eines fliegt.
    if (wirft > 0.42 && wirft < 1.3) {
      final u = (wirft - 0.42) / 0.88;
      _knaeuel(c, Offset(m - 7 - 24 * u, -25 - 24 * u + 53 * u * u), 1.7, a.mal);
    }
    if (!schlange) Villa.dunkel(c, b, Offset(m + 8, -18), 56, 0.6);
    c.restore();
  }

  // ------------------------------------------------------------------ Der Einzige, der zuhört

  void _maleSpiegel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.05 : 0.9), m = b.breit / 2, t = a.zeit, p = a.anteil(_spiegel), da = a.her(_spiegel), redet = p > 0 && p < 1 ? math.sin(t * 11).abs() * 0.8 : 0.0;
    c.drawRect(Rect.fromLTRB(-40, -b.hoch - 1, b.breit + 40, b.tief + 1), Paint()..color = Nachtzug.holz);
    final r = Rect.fromLTRB(m - 37, -b.hoch + 3, m + 37, 9);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.inflate(2.6), const Radius.circular(4)), Paint()..color = Nachtzug.gold)
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(2.4)));
    Nachtzug.winter(c, r, t, wand: 0.2);
    // Dein Spiegelbild in der dunklen Scheibe, durchsichtig, mit einer Lampe hinter der Schulter.
    schein(c, Offset(m + 22, -34), 13, Nachtzug.licht, 0.6);
    c.saveLayer(r, Paint()..color = Colors.white.withValues(alpha: 0.72 * sanft(da, 0, 0.8)));
    Nachtzug.gesicht(c, Offset(m, -21), look, t, g: 1.35, rot: 0.6, mund: redet, zu: 0.25 + 0.5 * stoss((t * 0.35) % 1 * 5, 0.5));
    c.restore();
    // Beim Reden beschlägt das Glas, und das Spiegelbild wird unscharf. Danach ist es klarer als vorher.
    final hauch = p * (1 - 0.75 * sanft(a.fertigHer(_spiegel), 0.2, 1.6));
    for (var i = 0; i < 5; i++) {
      schein(c, Offset(m + 9 * math.cos(i * 1.3), -11 + 4 * math.sin(i * 2.1)), 11 + 9 * p, const Color(0xFFDCE4F0), 0.3 * hauch);
    }
    schein(c, Offset(m, -11), 17, Colors.white, 0.45 * hauch);
    c.restore();
    for (final s in const [-1.0, 1.0]) {
      final k = m + s * 41;
      c
        ..drawPath(Path()..moveTo(k, -b.hoch - 1)..lineTo(k - s * 15, -b.hoch - 1)..quadraticBezierTo(k - s * 11, -30, k - s * 1, -17)..quadraticBezierTo(k - s * 6, -5, k - s * 5, 14)..lineTo(k + s * 12, 14)..lineTo(k + s * 12, -b.hoch - 1)..close(), Paint()..color = Nachtzug.samt)
        ..drawLine(Offset(k + s * 6, -16.6), Offset(k - s * 4, -18), strich(Nachtzug.gold, 1.4));
    }
    c
      ..drawRect(Rect.fromLTRB(-40, 11.6, b.breit + 40, b.tief + 1), Paint()..color = const Color(0xFF3E1F1A))
      ..restore();
  }

  // ------------------------------------------------------------------ Dinge, die man anfassen kann

  void _maleTaschen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.2 : 1), m = b.breit / 2, p = a.anteil(_taschen), mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), tief = mische(mantel, Colors.black, 0.35);
    // Von oben auf das Tischtuch. Links und rechts hängen die Manteltaschen ins Bild.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, b.tief + 1), Paint()..color = const Color(0xFFEFE6D2));
    for (var x = m % 9 - 9; x < b.breit + 9; x += 9) {
      c.drawLine(Offset(x, -b.hoch - 1), Offset(x, b.tief + 1), strich(const Color(0xFFE2D6BC), 0.5));
    }
    for (var y = -b.hoch; y < b.tief + 9; y += 9) {
      c.drawLine(Offset(-2, y), Offset(b.breit + 2, y), strich(const Color(0xFFE2D6BC), 0.5));
    }
    schein(c, Offset(m, -20), 60, const Color(0xFFFFF6DC), 0.7);
    // Sechs Fundstücke: Nichts davon hilft. Aber anfassen kann man alles.
    final dinge = <void Function(Canvas c)>[
      (c) => c
        ..drawPath(Path()..moveTo(-6, -4)..lineTo(5, -5)..lineTo(6.4, 4)..lineTo(1, 2.6)..lineTo(-5, 5)..close(), Paint()..color = const Color(0xFFDCE4EC))
        ..drawPath(Path()..moveTo(-6, -4)..lineTo(1, 2.6)..lineTo(5, -5), strich(const Color(0xFFB4C2D0), 0.5)),
      (c) {
        for (var i = 0; i < 5; i++) {
          c.drawLine(Offset(-3.4 + 1.4 * i, -4 + 0.6 * (i % 2)), Offset(-2.4 + 1.2 * i, 4), strich(const Color(0xFFC99A5A), 0.6));
        }
      },
      (c) => c
        ..drawCircle(Offset.zero, 3.2, Paint()..color = const Color(0xFF7A3E2C))
        ..drawCircle(Offset.zero, 2.2, strich(const Color(0xFF9A5A44), 0.5))
        ..drawCircle(const Offset(-0.8, 0), 0.5, Paint()..color = const Color(0xFF3E1F1A))
        ..drawCircle(const Offset(0.8, 0), 0.5, Paint()..color = const Color(0xFF3E1F1A)),
      (c) => c
        ..drawRRect(RRect.fromLTRBR(-3, -2, 3, 2, const Radius.circular(1.8)), Paint()..color = const Color(0xFFE0604A))
        ..drawPath(Path()..moveTo(-3, 0)..lineTo(-5.6, -2)..lineTo(-5.6, 2)..close(), Paint()..color = const Color(0xFFF0A08A))
        ..drawPath(Path()..moveTo(3, 0)..lineTo(5.6, -2)..lineTo(5.6, 2)..close(), Paint()..color = const Color(0xFFF0A08A)),
      (c) => c
        ..drawCircle(const Offset(-2, 0.6), 2.6, Paint()..color = const Color(0xFFC9A24A))
        ..drawCircle(const Offset(2.2, -0.8), 2.1, Paint()..color = const Color(0xFFBFC6CE))
        ..drawCircle(const Offset(-2, 0.6), 1.8, strich(const Color(0xFF9A7830), 0.4))
        ..drawCircle(const Offset(2.2, -0.8), 1.4, strich(const Color(0xFF8D949E), 0.4)),
      (c) => c
        ..drawRect(const Rect.fromLTRB(-5, -3, 5, 3), Paint()..color = const Color(0xFFE8C98A))
        ..drawRect(const Rect.fromLTRB(-5, -3, 5, 3), strich(Nachtzug.samt, 0.5))
        ..drawCircle(const Offset(3, 0), 0.9, Paint()..color = const Color(0xFFEFE6D2))
        ..drawLine(const Offset(-3.6, -0.8), const Offset(1, -0.8), strich(Nachtzug.samt, 0.5))
        ..drawLine(const Offset(-3.6, 0.9), const Offset(-0.4, 0.9), strich(Nachtzug.samt, 0.5)),
    ];
    final eng = b.breit < 100 ? 0.72 : 1.0;
    final ziele = [Offset(-21 * eng, -27), Offset(-7 * eng, -36), const Offset(3, -20), Offset(13 * eng, -34), Offset(-11 * eng, -14), Offset(22 * eng, -21)];
    for (var i = 0; i < 6; i++) {
      final an = sanft(p, 0.13 * i, 0.13 * i + 0.3);
      if (an <= 0) continue;
      final von = Offset(i.isEven ? -34 * eng : 34 * eng, -48), o = Offset.lerp(von, ziele[i], an)! + Offset(0, -5 * math.sin(an * math.pi));
      c
        ..save()
        ..translate(m + o.dx, o.dy)
        ..rotate((wuerfel(i + 5) - 0.5) * 1.2 + 3 * (1 - an))
        ..save()
        ..translate(0.6, 1);
      c
        ..restore()
        ..scale(1.45);
      dinge[i](c);
      c.restore();
    }
    // Das Taschenfutter, nach außen gedreht wie zwei Eselsohren.
    for (final s in const [-1.0, 1.0]) {
      final raus = sanft(p, 0, 0.35), x = m + s * 38 * eng;
      c
        ..drawPath(Path()..moveTo(x - s * 14, -b.hoch - 1)..quadraticBezierTo(x - s * 12, -45, x - s * 5, -44)..lineTo(x + s * 70, -39)..lineTo(x + s * 70, -b.hoch - 1)..close(), Paint()..color = mantel)
        ..drawPath(Path()..moveTo(x - s * 9, -46)..quadraticBezierTo(x - s * 8, -46 + 15 * raus, x, -45.4 + 17 * raus)..quadraticBezierTo(x + s * 8, -44 + 15 * raus, x + s * 9, -44.4)..close(), Paint()..color = const Color(0xFFD9CDB4))
        ..drawLine(Offset(x - s * 10, -46.4), Offset(x + s * 10, -44.6), strich(tief, 1.2));
    }
    c.restore();
  }
}
