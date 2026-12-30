import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'leute.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Nachtexpress, Sonntag zehn nach zwölf: alle in Mänteln über den Schlafanzügen, eine Uhr, ein paar Brötchen und ein ehrliches
/// Gähnen.
class AnkunftSchlafanzuege extends Ankunftsbild {
  AnkunftSchlafanzuege(super.look);

  static const _alle = 0, _uhr = 1, _brot = 2, _herd = 3;

  @override
  List<String> get atmo => const ['atmo_salon', 'atmo_schneezug', 'atmo_salon', 'atmo_schneezug'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.8, tat: Tat.halten((l) => l.ankunft_n6_herein, Icons.group_rounded, dauer: 5.4, ab: 0.6, klang: (n) {
      if (n % 4 == 1) Klang.instanz.spiele('gang_schlappen', varianten: 4, laut: 0.4);
    })),
    Augenblick(zeile: 1, nach: 2, tat: Tat.ziehen((l) => l.ankunft_n6_zeigen, Icons.schedule_rounded, richtung: AxisDirection.up, dauer: 1.2, weg: 0.35, ab: 1.4, klang: (n) {
      if (n == 18) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.8);
    })),
    Augenblick(zeile: 2, nach: 2.4, tat: Tat.tippen((l) => l.ankunft_n6_nicken, Icons.bakery_dining_rounded, mal: 3, ab: 3.4, pause: 0.8, klang: (n) {
      Klang.instanz.spiele('regung_geschirr', varianten: 2, laut: 0.6);
      if (n == 3) Klang.instanz.spiele('eigen_seufzt', varianten: 2, laut: 0.7, nach: const Duration(milliseconds: 500));
    })),
    Augenblick(zeile: 3, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_n6_gaehnen, Icons.pets_rounded, dauer: 3, ab: 1.6)),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  // Wer kommt, mit Nachtmütze. Wo jemand in der Nacht wirklich war, sagt das Bild nicht: Alle stehen im Speisewagen.
  static final _reihe = <(Mensch, double, Color?)>[
    (Nachtzug.huber, 9, const Color(0xFF9FB6D8)),
    (Nachtzug.graefin, 17, null),
    (Nachtzug.lukas, 25.4, const Color(0xFFE0A04A)),
    (Nachtzug.greta, 33, null),
    (Nachtzug.braendli, 40, const Color(0xFFCBD8B0)),
    (Nachtzug.szabo, 47.6, null),
    (Nachtzug.ruby, 55.4, null),
  ];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    if (a.i == _herd) {
      _maleHerd(c, b, a);
    } else {
      _maleRunde(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _zipfel(Canvas c, Color f, double t) => c
    ..drawPath(Path()..moveTo(-3.5, -1)..quadraticBezierTo(-3, -5.4, 0.6, -5)..quadraticBezierTo(3, -4.6, 3.4, -1.4)..close(), Paint()..color = f)
    ..drawPath(Path()..moveTo(-3.2, -2.6)..quadraticBezierTo(-3.6, -6.4, 0, -5.2)..quadraticBezierTo(-6, -7.4, -7 + 0.3 * math.sin(t * 2), -1.4)..close(), Paint()..color = mische(f, Colors.black, 0.12))
    ..drawCircle(Offset(-7 + 0.3 * math.sin(t * 2), -0.8), 1.1, Paint()..color = Nachtzug.weiss)
    ..drawRRect(RRect.fromLTRBR(-3.9, -2.2, 3.8, -0.8, const Radius.circular(0.7)), Paint()..color = Nachtzug.weiss);

  /// Was unter dem Mantel herausschaut: gestreifte Hosenbeine und Pantoffeln.
  static void _streifen(Canvas c, Offset o, Color f, {double breit = 1, bool rock = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(-breit, 1);
    if (rock) {
      c.drawPath(Path()..moveTo(-4.6, -6.8)..lineTo(3.6, -6.8)..lineTo(4.2, -1.6)..quadraticBezierTo(0, -0.6, -5, -1.6)..close(), Paint()..color = f);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(Offset(-3.4 + 1.7 * i, -2.2), 0.4, Paint()..color = Colors.white);
      }
    } else {
      for (final x in const [-2.7, 0.5]) {
        c.drawRect(Rect.fromLTRB(x, -7.6, x + 2.4, -1.2), Paint()..color = f);
        for (var i = 0; i < 2; i++) {
          c.drawLine(Offset(x + 0.6 + 1.1 * i, -7.6), Offset(x + 0.6 + 1.1 * i, -1.2), strich(Colors.white, 0.4));
        }
      }
    }
    for (final x in const [-3.0, 0.4]) {
      c
        ..drawOval(Rect.fromLTRB(x, -1.6, x + 4, 0.3), Paint()..color = mische(f, Nachtzug.samt, 0.6))
        ..drawCircle(Offset(x + 3.2, -1.4), 0.6, Paint()..color = Colors.white);
    }
    c.restore();
  }

  void _maleRunde(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, zurBrot = a.i >= _brot ? sanft(a.her(_brot), 0, 1.3) : 0.0;
    final b = Villa.naeher(c, b0, (weit ? 1.05 : 0.66) * (1 + (weit ? 0.3 : 0.5) * zurBrot)), m = b.breit / 2 - (weit ? 10 : 22) * (1 - zurBrot) + 6 * zurBrot, t = a.zeit, p = a.anteil(_alle);
    Nachtzug.speisewagen(c, b, m - 16, (c, r) => Nachtzug.winter(c, r, t, wand: 0.9), an: 0.75);
    // Die Uhr über der Tür: zehn nach zwölf. Der Zeiger springt weiter.
    final u = Offset(m + 0, -39), hin = a.i > _uhr ? 1.0 : a.anteil(_uhr) * (a.i == _uhr ? 1 : 0);
    schein(c, u, 16, Nachtzug.licht, 0.6 * hin);
    c
      ..drawCircle(u, 6.4, Paint()..color = Nachtzug.gold)
      ..drawCircle(u, 5.4, Paint()..color = Nachtzug.weiss);
    for (var i = 0; i < 12; i++) {
      final k = i * math.pi / 6;
      c.drawLine(u + Offset(math.sin(k), -math.cos(k)) * 4.9, u + Offset(math.sin(k), -math.cos(k)) * (i % 3 == 0 ? 3.7 : 4.3), strich(Nachtzug.tinte, 0.4));
    }
    final min = 60.0 + (a.fertigHer(_uhr) > 0 || a.i > _uhr ? 0.17 : 0);
    c
      ..drawLine(u, u + Offset(math.sin(5 / 60), -math.cos(5 / 60)) * 2.7, strich(Nachtzug.tinte, 0.8))
      ..drawLine(u, u + Offset(math.sin(min / 57.3), -math.cos(min / 57.3)) * 4.2, strich(Nachtzug.tinte, 0.55))
      ..drawCircle(u, 0.5, Paint()..color = Nachtzug.samt);
    // Du stehst vorn, alle anderen schlurfen herein.
    final zeigt = hin * (1 - 0.8 * zurBrot);
    for (final (i, (wer, x, muetze)) in _reihe.indexed) {
      final an = sanft(p, 0.1 * i, 0.1 * i + 0.34);
      if (an <= 0) continue;
      final o = Offset(m + x * (weit ? 1.12 : 1) + 46 * (1 - an) + 10 * zurBrot, 1.2 + 1.4 * (i % 2)), geht = 46.0 * an;
      final rock = wer == Nachtzug.graefin || wer == Nachtzug.greta || wer == Nachtzug.szabo || wer == Nachtzug.ruby;
      wer.male(
        c,
        o,
        zeit: t,
        links: true,
        weg: geht,
        tempo: an < 1 ? 0.45 * a.tempo : 0,
        licht: 0.95,
        nickt: 0.18 - 0.34 * zeigt + (muetze != null ? 0.06 * math.sin(t * 0.8 + i) : 0),
        augenZu: zeigt < 0.3 && math.sin(t * 0.7 + i * 2) > 0.55,
        hand: i.isEven ? const Offset(3, -16.4) : const Offset(2.6, -13),
        andere: const Offset(2, -12.4),
        amKopf: wer == Nachtzug.lukas ? Nachtzug.brille : null,
        hutDafuer: muetze == null ? null : (c) => _zipfel(c, muetze, t + i),
      );
      _streifen(c, o, const [Color(0xFF6E8FC0), Color(0xFFE9C9D6), Color(0xFFD98A4A), Color(0xFFBFD3E6), Color(0xFF8FB07A), Color(0xFFF0DEB4), Color(0xFFBCE0D0)][i], breit: wer.breit, rock: rock);
    }
    final n = a.i >= _brot ? math.min(a.mal, 3) : 0, nickt = a.i == _brot && a.mal > 0 ? stoss(a.seit, 0.6) : 0.0;
    c
      ..save()
      ..translate(m - 9 - 5 * zurBrot, 2.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.14 * zeigt + 0.34 * nickt, hand: Offset.lerp(const Offset(4, -14), const Offset(6.2, -27.4), zeigt), andere: const Offset(2.4, -12.6));
    c.restore();
    // Morel hebt die Hand, wie in der Schule. Und denkt an die Brötchen.
    if (a.i >= _brot) {
      final da = a.her(_brot), hebt = sanft(da, 0.9, 1.5) * (1 - 0.7 * sanft(a.fertigHer(_brot), 0.3, 1)), o = Offset(m + 9, 3.4), satt = sanft(a.fertigHer(_brot), 0.3, 1);
      Nachtzug.morel.male(c, o, zeit: t, links: true, licht: 1, nickt: 0.05 + 0.3 * satt, beugt: 0.08 * satt, hand: Offset.lerp(const Offset(3, -13), const Offset(2.4, -31), hebt), andere: Offset.lerp(const Offset(2.4, -12.8), const Offset(3.4, -13.4), satt), hutDafuer: (c) => _zipfel(c, const Color(0xFFE88F96), t));
      _streifen(c, o, const Color(0xFFD0667A));
      if (da > 1.4) blase(c, o + Offset(-1.6, weit ? -29 : -31), weit ? zitat(2) : zweizeilig(zitat(2)), sanft(da, 1.4, 1.9) * (1 - sanft(a.fertigHer(_brot), 0.2, 0.6)), links: true);
      // Drei Brötchen, die er noch einmal essen muss. Jedes Nicken ist eines.
      final korb = o + const Offset(9, -13.4), da2 = sanft(da, 1.8, 2.3);
      if (da2 > 0) {
        c
          ..save()
          ..translate(korb.dx, korb.dy)
          ..scale(da2);
        for (var i = 0; i < 3; i++) {
          final weg = n > i ? (n == i + 1 ? sanft(a.seit, 0.1, 0.6) : 1.0) : 0.0, q = Offset.lerp(Offset(-3.4 + 3.4 * i, -2 - (i == 1 ? 1 : 0)), const Offset(-8, -8.6), weg)!;
          if (weg >= 1) continue;
          c
            ..drawOval(Rect.fromCenter(center: q, width: 5 * (1 - 0.6 * weg), height: 3.6 * (1 - 0.6 * weg)), Paint()..color = const Color(0xFFD9994A))
            ..drawLine(q + Offset(-1.2 * (1 - weg), -0.6), q + Offset(1.2 * (1 - weg), -0.9), strich(const Color(0xFFF3D290), 0.6 * (1 - 0.6 * weg)));
        }
        c
          ..drawPath(Path()..moveTo(-6.4, -1.6)..lineTo(6.4, -1.6)..lineTo(4.8, 3)..lineTo(-4.8, 3)..close(), Paint()..color = const Color(0xFF9A6A3A))
          ..drawLine(const Offset(-6, 0), const Offset(6, 0), strich(const Color(0xFFC39358), 0.6))
          ..drawLine(const Offset(-5.4, 1.6), const Offset(5.4, 1.6), strich(const Color(0xFFC39358), 0.6))
          ..restore();
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Im Herd

  void _maleHerd(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final b = Villa.naeher(c, b0, b0.breit > 100 ? 1.5 : 1.15), m = b.breit / 2, t = a.zeit, p = a.anteil(_herd), da = a.her(_herd), danach = a.fertigHer(_herd), g = danach > 0 ? 1 - sanft(danach, 0.3, 1) : math.max(p, 0.5 * stoss(da - 0.4, 1.2));
    Nachtzug.kueche(c, b, m, t);
    Nachtzug.herd(c, m, b.hoch, drin: (c) {
      schein(c, Offset(m, -7), 20, const Color(0xFFE8803A), 0.65 + 0.08 * math.sin(t * 2.3));
      c.drawOval(Rect.fromLTRB(m - 12, -8.4, m + 12, -3), Paint()..color = const Color(0xFF8E2F38));
      Nachtzug.hund(c, Offset(m - 2.4, -6), t * (danach > 0 ? 1 : 0.3), gaehnt: g, g: 1.25);
    });
    // Gähnen steckt an. Man sieht es an den Topfdeckeln.
    if (g > 0.2) {
      for (var i = 0; i < 3; i++) {
        final h = (t * 0.7 + i / 3) % 1;
        c.drawArc(Rect.fromCircle(center: Offset(m + 6, -15), radius: 3 + 13 * h), -0.9, 1.1, false, strich(const Color(0xFFFFE2B0).withValues(alpha: 0.6 * g * (1 - h)), 0.6));
      }
    }
    c.restore();
  }
}
