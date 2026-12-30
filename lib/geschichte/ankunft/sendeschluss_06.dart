import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'sendeschluss.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, zehn nach elf: ein Rechteck aus Klebeband, zwölf Meter Maßband, geliehene Dinge und eine sehr einfache Frage.
class AnkunftZwoelfMeter extends Ankunftsbild {
  AnkunftZwoelfMeter(super.look);

  static const _meter = 1, _leihen = 2, _frage = 3;

  @override
  List<String> get atmo => const ['atmo_studio'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, tat: Tat.ziehen((l) => l.ankunft_s6_band, Icons.crop_landscape_rounded, dauer: 2, weg: 0.55, ab: 1, klang: (n) {
      if (n == 1) Klang.instanz.einmal('szene_bandecke', laut: 0.8);
    })),
    Augenblick(zeile: 1, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_s6_messen, Icons.straighten_rounded, dauer: 4.8, ab: 1.4, klang: (n) {
      if (n % 3 == 2 && n < 20) Klang.instanz.spiele('rasten', varianten: 3, laut: 0.35);
      if (n == 20) Klang.instanz.einmal('szene_massbandheim', laut: 0.8, nach: const Duration(milliseconds: 300));
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s6_leihen, Icons.swap_horiz_rounded, mal: 2, ab: 2, pause: 1.3, klang: (n) => n == 1 ? Klang.instanz.spiele('regung_seide', varianten: 2, laut: 0.6) : Klang.instanz.einmal('szene_dreinoten', laut: 0.9))),
    Augenblick(zeile: 3, nach: 2.4, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_s6_hut, Icons.sentiment_dissatisfied_rounded, richtung: AxisDirection.down, dauer: 1.2, weg: 0.35, ab: 2, klang: (n) {
      if (n == 12) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.6);
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _meter:
        _maleMeter(c, b, a);
      case _leihen:
        _maleLeihen(c, b, a);
      case _frage:
        _maleFrage(c, b, a);
      default:
        _maleRechteck(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Hier darfst du sein

  void _maleRechteck(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.25 : 1), m = b.breit / 2, t = a.zeit, p = a.anteil(0);
    Sender.studio(c, b, t, an: 0.7, ziele: [m]);
    // Ein Band auf dem Boden, das sich an einer Ecke gelöst hat. Du streichst es wieder fest.
    final e = [Offset(m - 12, 0.8), Offset(m + 13, 0.8), Offset(m + 16, 7.4), Offset(m - 15, 7.4)];
    final f = strich(Sender.creme, 1.1);
    c
      ..drawLine(e[0], e[1], f)
      ..drawLine(e[1], e[2], f)
      ..drawLine(e[3], e[0], f);
    final wo = Offset.lerp(e[3], e[2], p)!;
    c.drawLine(e[3], wo, f);
    if (p < 0.99) {
      c.drawPath(Path()..moveTo(wo.dx, wo.dy)..quadraticBezierTo(wo.dx + 3, wo.dy - 1, wo.dx + 5, wo.dy - 5 - 0.4 * math.sin(t * 5))..quadraticBezierTo(wo.dx + 9, wo.dy - 9, wo.dx + 8 + 0.5 * math.sin(t * 4), wo.dy - 11), f);
    }
    schreibe(c, l.ankunft_s6_boden, Offset(m + 0.6, 4.8), gross: 2.1, farbe: Sender.creme, alpha: 0.75, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    c
      ..save()
      ..translate(m - 1, 2.2);
    AnkunftSendeschluss.klappstuhl(c, 1);
    _du.sitze(c, licht: 0.95, zeit: t, sitz: 10.2, nickt: 0.24 * (1 - sanft(a.fertigHer(0), 0, 0.6)), beugt: 0.05, hand: const Offset(5.2, -13.2), andere: const Offset(4.4, -13));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Zwischen beiden liegen zwölf Meter

  void _maleMeter(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_meter), b = Villa.naeher(c, b0, weit ? 1.05 : 0.8), m = b.breit / 2 + (weit ? 0.0 : 46.0 * (1 - 2 * sanft(p, 0.1, 0.95))), t = a.zeit, l0 = m - 50, r0 = m + 50;
    Sender.studio(c, b, t, an: 0.8, ziele: [l0, r0]);
    // Links der Sessel mit der Stola, rechts ein Mikrofon, vor dem niemand steht.
    Sender.ohrensessel(c, l0, y: 1.4, darin: null);
    c
      ..drawPath(Path()..moveTo(l0 - 9.4, -25)..quadraticBezierTo(l0 - 3, -29.6, l0 + 0.4, -24)..quadraticBezierTo(l0 + 1.4, -17, l0 - 1.6, -9)..lineTo(l0 - 5.4, -9.4)..quadraticBezierTo(l0 - 3, -17, l0 - 5.4, -22)..close(), Paint()..color = const Color(0xFFE8DCC4))
      ..drawPath(Path()..moveTo(l0 - 9, -24.4)..quadraticBezierTo(l0 - 4, -27, l0 - 1.4, -22.6), strich(const Color(0xFFC9BA9A), 0.4));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(l0 - 5.2 + 0.9 * i, -9.3), Offset(l0 - 5.4 + 0.9 * i + 0.2 * math.sin(t * 1.5 + i), -6.4), strich(const Color(0xFFE8DCC4), 0.4));
    }
    c
      ..drawOval(Rect.fromLTRB(r0 - 6, 0.6, r0 + 6, 3), Paint()..color = const Color(0xFF14181D))
      ..drawLine(Offset(r0, 1.6), Offset(r0, -22), strich(const Color(0xFF93A5B0), 0.9))
      ..drawRRect(RRect.fromLTRBR(r0 - 2.2, -28.4, r0 + 2.2, -21.4, const Radius.circular(2.2)), Paint()..color = const Color(0xFFC9CED6));
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(r0 - 1.8, -27 + 1.4 * i), Offset(r0 + 1.8, -27 + 1.4 * i), strich(const Color(0xFF6E7A86), 0.4));
    }
    for (var i = 0; i < 3; i++) {
      final h = (t * 0.35 + i / 3) % 1;
      for (final s in const [-1.0, 1.0]) {
        c.drawArc(Rect.fromCircle(center: Offset(r0, -25), radius: 4 + 10 * h), s > 0 ? -0.6 : math.pi - 0.6, 1.2, false, strich(Sender.glas.withValues(alpha: 0.6 * (1 - h)), 0.5));
      }
    }
    // Das Maßband läuft. Zwölf Meter sind sehr weit für jemanden, der an beiden Enden gewesen sein soll.
    final von = l0 + 11, bis = r0 - 7, x = von + (bis - von) * p, y = 5.6;
    c.drawLine(Offset(von, y), Offset(x, y), strich(Sender.gelb, 1.7));
    for (var i = 0; i <= 24; i++) {
      final q = von + (bis - von) * i / 24;
      if (q > x) break;
      c.drawLine(Offset(q, y - 0.8), Offset(q, y + (i.isEven ? 0.6 : 0)), strich(Sender.tinte, 0.35));
    }
    c
      ..drawCircle(Offset(x + 2.4, y - 0.6), 3, Paint()..color = const Color(0xFF55656F))
      ..drawCircle(Offset(x + 2.4, y - 0.6), 1.4, Paint()..color = Sender.creme);
    c
      ..save()
      ..translate(x - 4, 3.4);
    _du.male(c, weg: (bis - von) * p, tempo: 0.6 * a.tempo, licht: 0.95, zeit: t, beugt: 0.36, nickt: 0.1, hand: const Offset(4.4, -7), andere: const Offset(1, -12));
    c.restore();
    final zahl = (12 * p).round();
    if (zahl > 0) schreibe(c, '$zahl m', Offset(x - 2, -33), gross: 6.4, farbe: Sender.gelb, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    c.restore();
  }

  // ------------------------------------------------------------------ Was man verleihen kann

  void _maleLeihen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, u1 = n >= 1 ? (n == 1 ? sanft(a.seit, 0, 1) : 1.0) : 0.0, u2 = n >= 2 ? sanft(a.seit, 0, 1.2) : 0.0;
    Sender.studio(c, b, t, an: 0.6, ziele: [m - 17, m + 17]);
    // Zwei Schneiderpuppen: Die eine leiht, die andere bekommt.
    for (final s in const [-1.0, 1.0]) {
      final x = m + s * 17;
      c
        ..drawOval(Rect.fromLTRB(x - 6, 0.4, x + 6, 2.6), Paint()..color = const Color(0x66000000))
        ..drawLine(Offset(x, 1.6), Offset(x, -9), strich(const Color(0xFF6E442A), 1.1))
        ..drawPath(Path()..moveTo(x - 4.6, 1.8)..quadraticBezierTo(x, -1.6, x + 4.6, 1.8), strich(const Color(0xFF6E442A), 1.1))
        ..drawPath(Path()..moveTo(x - 4.2, -8.4)..quadraticBezierTo(x - 5.4, -11.4, x - 3, -14.4)..quadraticBezierTo(x - 6.6, -18.4, x - 4.6, -21.6)..quadraticBezierTo(x - 1.6, -23, x - 1.3, -25)..lineTo(x + 1.3, -25)..quadraticBezierTo(x + 1.6, -23, x + 4.6, -21.6)..quadraticBezierTo(x + 6.6, -18.4, x + 3, -14.4)..quadraticBezierTo(x + 5.4, -11.4, x + 4.2, -8.4)..close(), Paint()..color = const Color(0xFFD9CDB4))
        ..drawLine(Offset(x, -24), Offset(x, -8.6), strich(const Color(0xFFB9A98A), 0.4))
        ..drawOval(Rect.fromLTRB(x - 1.7, -26.8, x + 1.7, -24.8), Paint()..color = const Color(0xFF6E442A));
    }
    // Die Stola fliegt hinüber.
    final sx = m - 17 + 34 * u1, sy = -9 * math.sin(u1 * math.pi), w = 0.5 * math.sin(u1 * math.pi);
    c
      ..save()
      ..translate(sx, -21 + sy)
      ..rotate(w)
      ..drawPath(Path()..moveTo(-6, 0.4)..quadraticBezierTo(0, -5, 6, 0.4)..lineTo(6.6, 7)..lineTo(3.4, 7.4)..quadraticBezierTo(3.4, 1.6, 0, 0.6)..quadraticBezierTo(-3.4, 1.6, -3.4, 7.4)..lineTo(-6.6, 7)..close(), Paint()..color = const Color(0xFF9B1C3C));
    for (var i = 0; i < 4; i++) {
      c
        ..drawLine(Offset(-6.4 + 0.9 * i, 7.2), Offset(-6.6 + 0.9 * i, 9.4), strich(const Color(0xFF9B1C3C), 0.4))
        ..drawLine(Offset(3.6 + 0.9 * i, 7.2), Offset(3.6 + 0.9 * i, 9.4), strich(const Color(0xFF9B1C3C), 0.4));
    }
    c.restore();
    // Und die Stimme? Drei Noten machen sich auf den Weg. Auf halber Strecke wissen sie nicht weiter.
    for (var i = 0; i < 3; i++) {
      final weg = u2 * 0.62 - 0.07 * i, o = Offset(m - 17 + 34 * math.max(0, weg) + (n < 2 ? 2.2 * i - 2 : 1.6 * i), -33 - 5 * math.sin(math.max(0, weg) * math.pi) - 1.4 * math.sin(t * 2 + i));
      Villa.note(c, o, 1, g: 1.3, winkel: 0.15 * math.sin(t * 2 + i));
    }
    if (u2 >= 1) schreibe(c, '?', Offset(m + 9, -40 - 0.6 * math.sin(t * 2)), gross: 8, farbe: Sender.gelb, alpha: sanft(a.seit, 1.2, 1.6));
    c.restore();
  }

  // ------------------------------------------------------------------ Ein wenig peinlich

  void _maleFrage(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 2 : 1.6), m = b.breit / 2 - (weit ? 2 : 0), t = a.zeit, p = a.anteil(_frage), da = a.her(_frage), filz = mische(Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), Colors.black, 0.45);
    Sender.studio(c, b, t, an: 0.7, ziele: [m]);
    c
      ..save()
      ..translate(m, 11);
    AnkunftSendeschluss.klappstuhl(c, 1);
    // Der Hut rutscht bis über die Nase. Darunter wird es rot.
    _du.sitze(
      c,
      licht: 1,
      zeit: t,
      sitz: 10.2,
      nickt: -0.12 * sanft(da, 0.6, 1.4) * (1 - p) + 0.24 * p,
      hand: Offset.lerp(const Offset(4.6, -14.4), const Offset(3.4, -23.2), p)!,
      andere: Offset.lerp(const Offset(4, -13.6), const Offset(-0.6, -23.6), p)!,
      hutDafuer: (c) {
        final y = 3.1 * p;
        c
          ..drawCircle(const Offset(1.5, 1.1), 1.5, Paint()..color = const Color(0xFFE0604A).withValues(alpha: 0.65 * math.max(p, sanft(da, 1, 2) * 0.6)))
          ..drawPath(Path()..moveTo(-3.3, -1.6 + y)..quadraticBezierTo(-3.4, -5.8 + y, -0.8, -5.4 + y)..quadraticBezierTo(0.4, -4.8 + y, 1.4, -5.4 + y)..quadraticBezierTo(3.4, -5.4 + y, 3.4, -1.6 + y)..close(), Paint()..color = filz)
          ..drawRect(Rect.fromLTRB(-3.3, -2.6 + y, 3.4, -1.5 + y), Paint()..color = mische(filz, Colors.black, 0.5))
          ..drawOval(Rect.fromLTRB(-5.4, -2.1 + y, 5.8, -0.6 + y), Paint()..color = mische(filz, Colors.black, 0.15));
      },
    );
    c.restore();
    // Die Frage hängt über dir und wartet.
    final o = Offset(m + 1.4, -21 - 1 * math.sin(t * 1.6));
    schein(c, o, 12, Sender.gelb, 0.35 * sanft(da, 0.4, 1.2));
    schreibe(c, '?', o, gross: 9 * Curves.easeOutBack.transform(((da - 0.4) / 0.5).clamp(0, 1)) + 0.01, farbe: Sender.gelb, winkel: 0.1 * math.sin(t));
    c.restore();
  }
}
