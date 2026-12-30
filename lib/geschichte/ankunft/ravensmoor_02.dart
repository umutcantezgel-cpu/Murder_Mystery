import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Ravensmoor, zehn nach elf: die Treppe hinunter, eine Tür nach der anderen, und ein Haus, das auf einmal viel zu groß ist.
class AnkunftZehnNachElf extends Ankunftsbild {
  AnkunftZehnNachElf(super.look);

  static const _runter = 0, _tueren = 1, _zimmer = 2, _kamin = 3, _satz = 4;

  @override
  List<String> get atmo => const ['atmo_regen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 1.2,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_ra2_runter, Icons.stairs_outlined, dauer: 5.4, klang: (n) {
        // Neun Stufen: Bei der siebten und der vierten knarrt es.
        if (n == 4 || n == 11) {
          Klang.instanz.spiele('diele', varianten: 2, laut: 0.8);
        } else if (n.isEven) {
          Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.4);
        }
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 1.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_ra2_umsehen, Icons.visibility_outlined, mal: 3, pause: 1.1, klang: (_) => Klang.instanz.spiele('tuer', varianten: 3, laut: 0.55)),
    ),
    Augenblick(zeile: 2, nach: 0.9, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_ra2_tuer, Icons.door_front_door_outlined, dauer: 2.2, ab: 1.6, klang: (n) {
      if (n == 1) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.6);
    })),
    Augenblick(zeile: 3, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_ra2_naeher, Icons.directions_walk_rounded, dauer: 3.2, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.35);
    })),
    Augenblick(zeile: 4, nach: 1.6, schnitt: true, klang: () => Klang.instanz.einmal('szene_treppensitz', laut: 0.9, nach: const Duration(milliseconds: 6400)), tat: Tat.halten((l) => l.ankunft_ra2_nichts, Icons.do_not_disturb_on_outlined, dauer: 3, ab: 7, klang: (n) {
      if (n % 6 == 1) Klang.instanz.spiele('ticken', varianten: 2, laut: 0.35);
    })),
    Augenblick(zeile: 5, nach: 2.6, klang: () => Klang.instanz.einmal('szene_hauswaechst', laut: 0.9)),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _runter:
        _maleTreppe(c, b, a);
      case _tueren:
        _maleTueren(c, b, a);
      case _zimmer:
        _maleZimmer(c, b, a);
      case _kamin:
        _maleKamin(c, b, a);
      case _satz:
        _maleSatz(c, b, a);
      default:
        _maleGross(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  void _pellMitLampe(Canvas c, Offset o, double t, {bool links = true, double zittern = 0.3}) {
    Villa.pell.male(c, o, zeit: t, links: links, licht: 0.95, nickt: 0.08, hand: Offset(5.6 + zittern * math.sin(t * 23), -17 + zittern * math.cos(t * 19)), inDerHand: (c) => Villa.lampe(c, an: 0.92 + 0.08 * math.sin(t * 17)));
  }

  // ------------------------------------------------------------------ Die Treppe

  void _maleTreppe(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, p = 9 * (1 - a.anteil(_runter)), voll = p.floorToDouble(), fuss = m + 4, t = a.zeit;
    final x = p > 0.5 ? fuss - (p - 0.5) * 5 : fuss + (0.5 - p) * 5, y = -3 * (voll + sanft(p - voll, 0.3, 0.9)), pell = fuss + 18;
    c
      ..save()
      ..translate(m - (x + pell) / 2 - 1, 0);
    Villa.raum(c, b, m);
    for (final (i, dx) in const [-34.0, -20.0, -6.0].indexed) {
      Villa.ahne(c, Offset(fuss + dx, dx * 0.6 - 36), i);
    }
    Villa.standuhr(c, Offset(pell + 13, 0), 11 + 10 / 60, pendel: math.sin(t * 2.6));
    Villa.treppe(c, fuss, 16, links: true);
    // Unter der siebten und der vierten Stufe stöhnt das Holz.
    for (final k in const [7, 4]) {
      final wie = (1 - (p - k + 0.2).abs() / 0.6).clamp(0.0, 1.0);
      for (var i = 0; i < 3; i++) {
        final o = Offset(fuss - (k - 0.5) * 5 + (i - 1) * 3, -3.0 * k + 3.6);
        c.drawPath(Path()..moveTo(o.dx - 1, o.dy)..quadraticBezierTo(o.dx, o.dy + 1.2, o.dx + 1, o.dy + 2.6), strich(Villa.papier.withValues(alpha: 0.7 * wie), 0.4));
      }
    }
    final schreck = [7, 4].map((k) => (1 - (p - k + 0.2).abs() / 0.5).clamp(0.0, 1.0)).reduce(math.max);
    c
      ..save()
      ..translate(x, y + 0.2);
    _du.male(c, weg: (9 - p) * 5.6, tempo: a.tempo * (1 - schreck * 0.8), licht: 0.35 + 0.5 * (1 - p / 9), zeit: t, beugt: -0.1 * schreck, andere: Offset(-1 - 2 * schreck, -14 - 2 * schreck));
    c.restore();
    Villa.gelaender(c, fuss, 16, links: true);
    _pellMitLampe(c, Offset(pell, 0.6), t);
    Villa.dunkel(c, b, Offset(pell - 6, -17), 78, 0.86);
    c.restore();
  }

  // ------------------------------------------------------------------ Aus allen Türen

  void _maleTueren(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit;
    Villa.raum(c, b, m);
    Villa.teppichlaeufer(c, m - 60, m + 60, const Color(0xFF8A2F3A));
    for (final dx in const [-52.0, 52.0]) {
      Villa.ahne(c, Offset(m + dx, -34), dx < 0 ? 0 : 1, g: 1.3);
    }
    for (final (i, dx) in const [-20.0, 0.0, 20.0].indexed) {
      final auf = i < a.mal - 1 ? 1.0 : i == a.mal - 1 ? sanft(a.seit, 0, 0.55) : 0.0, raus = i < a.mal - 1 ? 1.0 : i == a.mal - 1 ? sanft(a.seit, 0.5, 1.2) : 0.0, x = m + dx;
      void wer(Canvas c) {
        final o = Offset(x + (i == 0 ? 2.4 : i == 2 ? -2.4 : 0) * raus, -0.6 + 1.8 * raus), l = 0.4 + 0.5 * raus;
        switch (i) {
          case 0:
            Villa.constanceNachts.male(c, o, zeit: t, licht: l, hand: Offset(4.4, -15 + 0.2 * math.sin(t * 2)), inDerHand: (c) => Villa.kerze(c, const Offset(0, 1.2), t, lang: 3.4));
          case 1:
            Villa.julian.male(c, o, zeit: t, licht: l, links: true, hand: const Offset(5, -15), inDerHand: (c) => c
              ..save()
              ..rotate(0.3)
              ..drawRRect(RRect.fromLTRBR(-0.4, -4.4, 2.8, 0.4, const Radius.circular(0.4)), Paint()..color = const Color(0xFFF7F1E0))
              ..drawPath(Path()..moveTo(1.2, -3.2)..lineTo(2, -2)..lineTo(1.2, -0.8)..lineTo(0.4, -2)..close(), Paint()..color = const Color(0xFFB2333C))
              ..restore());
          default:
            Villa.marsh.male(c, o, zeit: t, licht: l, links: true, hand: const Offset(4.2, -13.4), inDerHand: (c) => c.drawCircle(const Offset(0.7, -0.5), 0.42, Paint()..color = const Color(0xFF2E3F7A)));
        }
      }

      Villa.tuer(c, Offset(x, 0), auf: auf, breit: 13.4, rechts: i == 2, drin: (c, r) {
        c.drawRect(r, Paint()..color = mische(const Color(0xFF100D13), const Color(0xFF8A5A34), auf));
        schein(c, r.center + const Offset(0, -4), 15, Villa.licht, 0.45 * auf);
        if (auf < 1) wer(c);
      });
      if (auf >= 1) wer(c);
    }
    Villa.dunkel(c, b, Offset(m, -14), 92, 0.6);
  }

  // ------------------------------------------------------------------ Das Arbeitszimmer

  void _maleZimmer(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, auf = a.anteil(_zimmer);
    Villa.raum(c, b, m);
    Villa.ahne(c, Offset(m - 27, -36), 2, g: 1.1);
    Villa.ahne(c, Offset(m + 27, -36), 0, g: 1.1);
    Villa.standuhr(c, Offset(m + 52, 0), 11.2, pendel: math.sin(t * 2.6));
    Villa.tuer(c, Offset(m, 0), auf: auf, breit: 18, drin: (c, r) {
      schein(c, Offset(m - 2, -4), 17, const Color(0xFFFF8A3A), 0.34 + 0.05 * math.sin(t * 5));
      c.drawPath(Path()..moveTo(m - 5, 0)..lineTo(m - 5, -9)..quadraticBezierTo(m - 1, -12.6, m + 3, -9)..lineTo(m + 3, 0)..close(), Paint()..color = const Color(0xFF26191A));
      schein(c, Offset(m - 1, -1.6), 6, const Color(0xFFFF9A3C), 0.7);
    });
    final da = a.her(_zimmer), schaut = sanft(da, 0.8, 2);
    Villa.julian.male(c, Offset(m - 27, 0.4), zeit: t, licht: 0.62, nickt: 0.05);
    Villa.constanceNachts.male(c, Offset(m - 18.6, 1), zeit: t, licht: 0.7, hand: Offset(3.6, -13 - 3.4 * schaut));
    Villa.marsh.male(c, Offset(m + 15.4, 0.6), zeit: t, licht: 0.8, links: true);
    _pellMitLampe(c, Offset(m + 25, 1), t);
    c
      ..save()
      ..translate(m - 9.6 + 2 * auf, 1.8);
    _du.male(c, weg: 2 * auf, tempo: 0, licht: 0.8, zeit: t, hand: Offset(5 + 3 * math.sin(auf * math.pi), -16.6), beugt: 0.05 + 0.05 * auf);
    c.restore();
    Villa.dunkel(c, b, Offset(m + 12, -15), 74, 0.8);
  }

  static void _lordEdmund(Canvas c, Offset fuesse) {
    c
      ..drawOval(Rect.fromLTRB(fuesse.dx - 29, fuesse.dy + 0.6, fuesse.dx + 2, fuesse.dy + 3.4), Paint()..color = const Color(0x59000000))
      ..save()
      ..translate(fuesse.dx, fuesse.dy)
      ..rotate(-math.pi / 2);
    Villa.edmund.male(c, Offset.zero, zeit: 0, licht: 0.72, augenZu: true, schatten: false, hand: const Offset(2.6, -12.6), andere: const Offset(-1.6, -10.6), amKopf: Villa.brille);
    c.restore();
  }

  static const _braun = Color(0xFF7A5238);

  void _maleKamin(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, nah = a.anteil(_kamin), x = m + 40 - 24 * nah;
    Villa.raum(c, b, m, ton: _braun);
    _buecher(c, m - 62, 24);
    _buecher(c, m + 40, 24);
    Villa.kamin(c, Offset(m - 12, 0), 0.75, t);
    Villa.ahne(c, Offset(m - 12, -41), 0, g: 1.25);
    Villa.teppichlaeufer(c, m - 34, m + 10, const Color(0xFF3E5A7A));
    _lordEdmund(c, Offset(m + 2, 2.2));
    c
      ..save()
      ..translate(x, 2);
    _du.male(c, weg: -24 * nah, tempo: a.tempo, licht: 0.9, zeit: t);
    c.restore();
    c
      ..save()
      ..translate(x, 2)
      ..scale(-1, 1);
    c.restore();
    Villa.dunkel(c, b, Offset(m - 12, -6), 58 + 14 * nah, 0.88 - 0.24 * nah);
  }

  static void _buecher(Canvas c, double x, double breit) {
    c.drawRect(Rect.fromLTRB(x, -48, x + breit, 0), Paint()..color = const Color(0xFF241813));
    const farben = [Color(0xFF5A2A2E), Color(0xFF2F4438), Color(0xFF6A5230), Color(0xFF2C3650), Color(0xFF4A3A34)];
    for (var r = 0; r < 4; r++) {
      final y = -4.0 - r * 11;
      var bx = x + 1.6;
      for (var i = 0; bx < x + breit - 2.6; i++) {
        final w = 1.2 + 1.3 * wuerfel(i + r * 17 + x), h = 6 + 2.6 * wuerfel(i * 3 + r + x);
        c.drawRect(Rect.fromLTWH(bx, y - h, w - 0.2, h), Paint()..color = farben[(i * 7 + r * 3) % 5]);
        bx += w;
      }
      c.drawRect(Rect.fromLTRB(x + 0.6, y, x + breit - 0.6, y + 1), Paint()..color = const Color(0xFF4A3228));
    }
  }

  // ------------------------------------------------------------------ Ein sehr kurzer Satz

  void _maleSatz(Canvas c, Buehne b, Ankunftsstand a) {
    final m = b.breit / 2, t = a.zeit, da = a.her(_satz), setzt = sanft(da, 6.4, 7.6);
    c
      ..save()
      ..clipRect(Rect.fromLTRB(-1, -b.hoch - 1, m + 3, b.tief + 1));
    Villa.raum(c, b, m, ton: _braun);
    _buecher(c, m - 74, 24);
    Villa.kamin(c, Offset(m - 26, 0), 0.6, t);
    Villa.marsh.sitze(c, Offset(m - 13, 0.4), zeit: t, links: true, sitz: 3, licht: 0.78, nickt: 0.22 * (1 - setzt * 0.6), beugt: 0.12, hand: const Offset(5.4, -13));
    _lordEdmund(c, Offset(m - 1.4, 3));
    c.restore();
    c
      ..save()
      ..clipRect(Rect.fromLTRB(m + 3, -b.hoch - 1, b.breit + 1, b.tief + 1));
    Villa.raum(c, b, m);
    Villa.ahne(c, Offset(m + 17, -38), 1, g: 1.1);
    Villa.treppe(c, m + 19, 16);
    if (setzt < 0.5) {
      Villa.constanceNachts.male(c, Offset(m + 16.6 + 4 * setzt, 0.6 + setzt * 2), zeit: t, licht: 0.8, links: true, nickt: 0.1 + 0.3 * setzt);
    } else {
      Villa.constanceNachts.sitze(c, Offset(m + 23, 0.6 - (1 - setzt) * 3), zeit: t, licht: 0.8, links: true, sitz: 4.4, nickt: 0.2, hand: const Offset(5.6, -13), andere: const Offset(5, -12.8));
    }
    Villa.gelaender(c, m + 25, 14);
    c.restore();
    c
      ..drawRect(Rect.fromLTRB(m + 1.6, -b.hoch - 1, m + 4.6, 3), Paint()..color = const Color(0xFF2A1B18))
      ..drawRect(Rect.fromLTRB(m + 1.6, -b.hoch - 1, m + 2.4, 3), Paint()..color = const Color(0xFF5A3C2E));
    _pellMitLampe(c, Offset(m + 9.6, 1.4), t, zittern: 0.3 * (1 - 0.7 * a.tempo));
    Villa.dunkel(c, b, Offset(m, -14), 70, 0.78 + 0.1 * a.anteil(_satz));
  }

  // ------------------------------------------------------------------ Viel größer als vorher

  void _maleGross(Canvas c, Buehne b, Ankunftsstand a) {
    final t = a.zeit, g = 1 - 0.7 * sanft(a.her(5), 0, 6.5);
    c.save();
    final w = Villa.naeher(c, b, g), m = w.breit / 2;
    verlauf(c, Rect.fromLTRB(-1, -w.hoch - 1, w.breit + 1, 1), const [Color(0xFF0E0D16), Color(0xFF1B2A2A), Color(0xFF2B3F3A)]);
    c.drawRect(Rect.fromLTRB(-1, -17, w.breit + 1, 1), Paint()..color = const Color(0xFF3A2720));
    c.drawRect(Rect.fromLTRB(-1, -18.4, w.breit + 1, -16.8), Paint()..color = const Color(0xFF5A3E30));
    Villa.boden(c, w);
    // Säulen und Fenster, viel zu hoch; draußen steht der Mond über dem Wasser.
    for (final dx in const [-260.0, -196.0, -132.0, -68.0, 68.0, 132.0, 196.0, 260.0]) {
      final x = m + dx, f = RRect.fromLTRBAndCorners(x - 11, -128, x + 11, -46, topLeft: const Radius.circular(11), topRight: const Radius.circular(11));
      c
        ..drawRRect(f, Paint()..color = const Color(0xFF32405E))
        ..drawRRect(f, strich(const Color(0xFF15161E), 1.6))
        ..drawLine(Offset(x, -128), Offset(x, -46), strich(const Color(0xFF15161E), 1.2))
        ..drawLine(Offset(x - 11, -88), Offset(x + 11, -88), strich(const Color(0xFF15161E), 1.2))
        // Der Schatten des Fensters liegt schräg auf dem Boden.
        ..drawPath(Path()..moveTo(x - 11, 1)..lineTo(x + 11, 1)..lineTo(x + 30, 26)..lineTo(x + 4, 26)..close(), Paint()..color = const Color(0x1A9FB4E8));
      final s = x + (dx < 0 ? 32 : -32);
      c
        ..drawRect(Rect.fromLTRB(s - 4, -190, s + 4, 1), Paint()..color = const Color(0xFF23302F))
        ..drawRect(Rect.fromLTRB(s - 6, -6, s + 6, 1), Paint()..color = const Color(0xFF1B2525))
        ..drawRect(Rect.fromLTRB(s - 6.4, -152, s + 6.4, -146), Paint()..color = const Color(0xFF2E3E3C));
    }
    // Der Kronleuchter ist aus.
    c.drawLine(Offset(m, -w.hoch - 1), Offset(m, -122), strich(const Color(0xFF0B0A10), 0.8));
    for (final (x, y) in const [(-16.0, 0.0), (-8.0, 2.4), (0.0, 3.2), (8.0, 2.4), (16.0, 0.0)]) {
      c
        ..drawPath(Path()..moveTo(m, -122)..quadraticBezierTo(m + x, -106 + y, m + x, -112 + y), strich(const Color(0xFF6A5430), 1))
        ..drawRect(Rect.fromLTRB(m + x - 0.8, -118 + y, m + x + 0.8, -112 + y), Paint()..color = const Color(0xFFA79E8C));
    }
    Villa.treppe(c, m + 22, 24);
    Villa.constanceNachts.sitze(c, Offset(m + 26, 0.6), zeit: t, licht: 0.7, links: true, sitz: 4.4, nickt: 0.24);
    Villa.gelaender(c, m + 28, 23);
    Villa.tuer(c, Offset(m - 34, 0), breit: 18);
    _pellMitLampe(c, Offset(m + 12, 1), t, zittern: 0.15);
    Villa.julian.male(c, Offset(m - 20, 0.4), zeit: t, licht: 0.5, nickt: 0.16);
    Villa.marsh.male(c, Offset(m - 11, 0.6), zeit: t, licht: 0.6, nickt: 0.1);
    c
      ..save()
      ..translate(m, 1.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.8, zeit: t, nickt: -0.1 * sanft(a.her(5), 1, 3));
    c.restore();
    Villa.dunkel(c, w, Offset(m + 4, -14), 74, 0.62);
    c.restore();
  }
}
