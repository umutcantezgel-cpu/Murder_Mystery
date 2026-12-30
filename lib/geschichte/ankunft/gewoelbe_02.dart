import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, fünf nach halb zwölf: ein Zettel wird durchgestrichen, alle schauen auf die Uhr und keiner war es, und ein
/// Burgwart spielt zum ersten Mal in seinem Leben Theater.
class AnkunftGleichSpukts extends Ankunftsbild {
  AnkunftGleichSpukts(super.look);

  static const _strich = 0, _uhr = 1, _buehne = 2, _euch = 3;

  @override
  List<String> get atmo => const ['atmo_fest', 'atmo_burgnacht', 'atmo_burgnacht', 'atmo_fest'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 2.4,
      tat: Tat.wischen((l) => l.ankunft_gw2_streichen, Icons.format_strikethrough_rounded, mal: 2, ab: 0.8, hin: const Rect.fromLTRB(0.34, 0.16, 0.66, 0.36), klang: (n) {
        if (n == 2 || n == 11) Klang.instanz.spiele('buntstift', varianten: 2, laut: 0.7);
        if (n == 20) Klang.instanz.spiele('eigen_kicher', varianten: 1, laut: 0.6, nach: const Duration(milliseconds: 500));
      }),
    ),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw2_uhr, Icons.schedule_rounded, mal: 3, ab: 1, pause: 1.1, klang: (n) {
      Klang.instanz.spiele('ticken', varianten: 2, laut: 0.7);
      Klang.instanz.spiele(n == 3 ? 'eigen_pfiff' : 'regung_stoff', varianten: 1, laut: 0.4, nach: const Duration(milliseconds: 850));
    })),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw2_soufflieren, Icons.record_voice_over_outlined, mal: 2, ab: 1.4, pause: 1.6, klang: (n) => n == 1 ? Klang.instanz.spiele('licht', varianten: 1, laut: 0.6) : Klang.instanz.einmal('szene_grossgaehnt', laut: 0.9))),
    Augenblick(zeile: 3, nach: 2.2, schnitt: true, klang: () => Klang.instanz.spiele('tuer_eisen', varianten: 2, laut: 0.6), tat: Tat.tippen((l) => l.ankunft_gw2_anstossen, Icons.local_drink_outlined, mal: 3, ab: 1, pause: 0.6, klang: (n) => Klang.instanz.spiele(n == 3 ? 'bunt_jubel' : 'regung_glas', varianten: n == 3 ? 1 : 2, laut: 0.6))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  late final _sagt = [for (final x in RegExp('[„“](.+?)[“”]').allMatches(saetze[2])) x.group(1)!];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _uhr:
        _maleUhr(c, b, a);
      case _buehne:
        _maleBuehne(c, b, a);
      case _euch:
        _maleEuch(c, b, a);
      default:
        _maleZettel(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Dreitausendachthundert Euro, durchgestrichen

  void _maleZettel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.08 : 0.94), m = b.breit / 2, t = a.zeit, p = a.anteil(_strich), f = sanft(a.fertigHer(_strich), 0.2, 0.9);
    Burg.raum(c, b, m, t);
    for (final (i, wer) in Burg.alle.take(weit ? 8 : 4).indexed) {
      final seite = i.isEven ? -1.0 : 1.0, x = m + seite * ((weit ? 27 : 20) + 9.0 * (i ~/ 2)), huepft = (math.sin(t * 5 + i * 1.9).abs() * 1.3) * f;
      wer.male(c, Offset(x, 0.4 - huepft), zeit: t + i, links: seite > 0, licht: 0.86, nickt: 0.06 * math.sin(t * 5 + i) * f, hand: Offset(5 + 1.4 * math.sin(t * 13 + i) * f, -13 - 8 * f), andere: Offset(4 - 1.4 * math.sin(t * 13 + i) * f, -13 - 7.6 * f));
    }
    // Die beiden, um die es geht: Erst schauen sie auf den Zettel, dann geben sie sich die Hand.
    final schuettelt = 0.9 * math.sin(t * 9) * f * (1 - sanft(a.fertigHer(_strich), 2, 2.6));
    Burg.adnan.male(c, Offset(m - 8.6, 2.6), zeit: t, nickt: -0.12 * (1 - f) + 0.04, hand: Offset.lerp(const Offset(3.4, -12.6), Offset(8.2, -16 + schuettelt), f), andere: const Offset(1.4, -11.4));
    Burg.wart.male(c, Offset(m + 8.6, 2.6), zeit: t, links: true, nickt: -0.12 * (1 - f) + 0.04, hand: Offset.lerp(const Offset(3.4, -12.6), Offset(7.8, -16.6 + schuettelt), f), andere: const Offset(1.4, -11.4));
    // Der Zettel über ihnen, größer als er ist.
    final zy = weit ? -39.0 : -45.0, g = weit ? 1.0 : 1.06;
    schein(c, Offset(m, zy), 30, Burg.warm, 0.4);
    c
      ..save()
      ..translate(m, zy)
      ..scale(g);
    Burg.zettel(c, Offset.zero, 34, 17, winkel: -0.03 + 0.012 * math.sin(t * 1.2), drauf: (c) {
      c.drawRRect(RRect.fromLTRBR(-5, -9.6, 5, -7.2, const Radius.circular(0.4)), Paint()..color = const Color(0xAAFFE3A8));
      schreibe(c, '3.800 €', const Offset(0, 0.6), gross: 8.4, farbe: Burg.tinte, stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand));
      // Zwei rote Striche, so lang wie der Weg deiner Hand.
      for (final (i, (von, bis)) in const [(Offset(-14, 4.4), Offset(14, -3.6)), (Offset(14, 4.8), Offset(-14, -3))].indexed) {
        final w = ((p - 0.5 * i) * 2).clamp(0.0, 1.0);
        if (w <= 0.01) continue;
        final pts = [for (var k = 0; k <= 12; k++) if (k / 12 <= w + 0.01) Offset.lerp(von, bis, k / 12)! + Offset(0, 0.6 * math.sin(k * 1.7 + i))];
        if (pts.length > 1) c.drawPath(glatt(pts), strich(const Color(0xFFD63A4A), 1.5));
        if (w < 1) {
          final o = pts.last;
          c
            ..save()
            ..translate(o.dx, o.dy)
            ..rotate(-0.8)
            ..drawPath(Path()..moveTo(0, 0)..lineTo(2.6, -1)..lineTo(2.6, 1)..close(), Paint()..color = const Color(0xFFF3DDB0))
            ..drawRect(const Rect.fromLTRB(2.6, -1, 12, 1), Paint()..color = const Color(0xFFD63A4A))
            ..restore();
        }
      }
    });
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Niemand redet davon. Alle schauen auf die Uhr

  void _maleUhr(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.94), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Burg.raum(c, b, m + 21, t, an: 0.92);
    // Alle zugleich hin, alle zugleich wieder weg.
    final hin = n == 0 ? 0.0 : sanft(da, 0, 0.14) * (1 - sanft(da, 0.8, 0.95)), uy = weit ? -38.0 : -44.0, r = weit ? 8.6 : 10.0;
    if (hin > 0) schein(c, Offset(m, uy), 26, Burg.warm, 0.6 * hin);
    c
      ..drawCircle(Offset(m, uy), r + 1.6, Paint()..color = Burg.balken)
      ..drawCircle(Offset(m, uy), r, Paint()..color = Burg.creme);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, d = Offset(math.sin(w), -math.cos(w));
      c.drawLine(Offset(m, uy) + d * (r - (i % 3 == 0 ? 2 : 1.2)), Offset(m, uy) + d * (r - 0.6), strich(Burg.tinte, i % 3 == 0 ? 0.7 : 0.4));
    }
    final minute = 35.0 + (n == 0 ? 0 : (n - 1) + Curves.elasticOut.transform((da / 0.7).clamp(0.0, 1.0))), wm = minute * math.pi / 30, wh = (11 + minute / 60) * math.pi / 6;
    c
      ..drawLine(Offset(m, uy), Offset(m, uy) + Offset(math.sin(wh), -math.cos(wh)) * r * 0.5, strich(Burg.tinte, 1.1))
      ..drawLine(Offset(m, uy), Offset(m, uy) + Offset(math.sin(wm), -math.cos(wm)) * r * 0.78, strich(Burg.tinte, 0.7))
      ..drawCircle(Offset(m, uy), 0.9, Paint()..color = const Color(0xFFD63A4A));
    final leute = [Burg.tomasz, Burg.paulina, Burg.jonas, Burg.elif, null, Burg.merle, Burg.diyar, Burg.zofia, Burg.dino], d = weit ? 12.6 : 9.4, k = weit ? 0 : 1;
    for (var i = k; i < leute.length - k; i++) {
      final wer = leute[i], x = m + (i - 4) * d, links = i > 4, vorn = i.isOdd, y = vorn ? 3.6 : 0.6;
      // Dazwischen haben alle etwas sehr Wichtiges am Boden, an der Decke oder an den Fingernägeln entdeckt.
      final weg = 1 - hin, nickt = -0.42 * hin + weg * const [0.26, -0.3, 0.1, 0.28, 0.0, 0.3, -0.26, 0.12, 0.3][i], h = i % 3 == 2 ? Offset(5.4, -15.4 - 0.4 * math.sin(t * 2)) : const Offset(3, -12.4);
      if (wer == null) {
        c
          ..save()
          ..translate(x, 5);
        _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: nickt, hand: h, andere: const Offset(1.4, -11.8));
        c.restore();
      } else {
        wer.male(c, Offset(x, y), zeit: t + i, links: hin > 0.5 ? links : (i % 3 == 0 ? !links : links), nickt: nickt, hand: h, andere: const Offset(1.6, -11.6), licht: vorn ? 1 : 0.88);
      }
      // Einer pfeift.
      if (i == 6 && n > 0 && da > 0.95) {
        for (var z = 0; z < 2; z++) {
          final w = ((da - 0.95) * 0.8 + z * 0.5) % 1, o = Offset(x - 5 - 5 * w, -24 - 6 * w + math.sin(w * 8));
          c
            ..drawOval(Rect.fromCenter(center: o, width: 1.8, height: 1.3), Paint()..color = Burg.creme.withValues(alpha: math.sin(w * math.pi)))
            ..drawLine(o + const Offset(0.8, 0), o + const Offset(0.8, -4), strich(Burg.creme.withValues(alpha: math.sin(w * math.pi)), 0.4));
        }
      }
    }
    // Wohin alle schauen.
    if (hin > 0.2) {
      for (final s in const [-1.0, 1.0]) {
        for (var i = 0; i < 3; i++) {
          final von = Offset(m + s * (12 + 11.0 * i), -26.5), w = sanft(hin, 0.2, 1);
          c.drawLine(Offset.lerp(von, Offset(m, uy), 0.16)!, Offset.lerp(von, Offset(m, uy), 0.16 + 0.34 * w)!, strich(Burg.warm.withValues(alpha: 0.75 * hin), 0.4));
        }
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ „Ich geh jetzt ins Bett“

  void _maleBuehne(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, kx = m + (weit ? 22 : 17), licht = n > 0 ? 1.0 - 0.25 * stoss(da, 0.3) : 0.0;
    Burg.raum(c, b, kx - 21, t, an: 0.9 - 0.42 * licht);
    Burg.kellerhals(c, kx, t);
    // Der Scheinwerfer geht an, wenn er dran ist.
    final sx = kx - (weit ? 23 : 19);
    if (licht > 0) {
      c
        ..drawPath(Path()..moveTo(sx - 3 + 14, -b.hoch)..lineTo(sx + 3 + 14, -b.hoch)..lineTo(sx + 11, 3)..lineTo(sx - 11, 3)..close(), Paint()..shader = Burg.streifen(Offset(sx + 14, -b.hoch), Offset(sx, 6), const Color(0xFFFFF3C8), 0.55 * licht))
        ..drawOval(Rect.fromCenter(center: Offset(sx, 2.6), width: 26, height: 4.4), Paint()..color = const Color(0xFFFFF3C8).withValues(alpha: 0.4 * licht));
    }
    final zieht = sanft(a.her(_buehne), 0.4, 1), gross = n >= 2 ? sanft(da, 0, 0.35) : 0.0, laut = n == 1 ? stoss(da, 0.8) : 0.0;
    Burg.wart.male(c, Offset(sx, 2.6), zeit: t, links: true, licht: 1, nickt: 0.16 * zieht * (n == 0 ? 1 : 0.3) - 0.16 * laut - 0.1 * gross, beugt: -0.05 * gross, hand: Offset.lerp(Offset.lerp(const Offset(3, -12), const Offset(4.2, -27), zieht * (n == 0 ? 1 : 0)), Offset(8.4, -21 + 0.7 * math.sin(da * 7)), gross), andere: Offset.lerp(const Offset(2, -12), const Offset(-1.6, -17.4), gross));
    if (n > 0 && _sagt.isNotEmpty) {
      final eins = n == 1, wann = eins ? sanft(da, 0.15, 0.4) : 1 - sanft(da, 0, 0.12);
      if (wann > 0) blase(c, Offset(sx - 2, -27.4), _sagt.first, wann, gross: weit ? 6.2 : 6, links: weit);
      if (!eins && _sagt.length > 1) blase(c, Offset(sx - 2, -27.4), weit ? _sagt[1] : zweizeilig(_sagt[1]), sanft(da, 0.3, 0.6), gross: weit ? 3.8 : 3.4, links: weit);
    }
    // Du hältst ihm hinter der Hand den Text hin.
    final ich = m - (weit ? 34 : 21), fluester = n > 0 ? 1 - sanft(da, 0.4, 0.7) : 0.0;
    c
      ..save()
      ..translate(ich, 4.6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.94, zeit: t, beugt: 0.06 + 0.06 * fluester, nickt: 0.02, hand: Offset.lerp(const Offset(3, -13), const Offset(4.6, -23.4), fluester), andere: const Offset(2.6, -15), inDerAnderen: (c) => c
      ..drawRect(const Rect.fromLTRB(-0.4, -3, 3.4, 1), Paint()..color = Burg.creme)
      ..drawLine(const Offset(0.4, -2), const Offset(2.6, -2), strich(Burg.tinte, 0.25))
      ..drawLine(const Offset(0.4, -1), const Offset(2, -1), strich(Burg.tinte, 0.25)));
    c.restore();
    // Der Rest sitzt da wie im ersten Rang und verkneift sich das Lachen.
    if (weit) {
      final leute = [Burg.annika, Burg.kamil, Burg.derya];
      Burg.bank(c, m - 74, m - 43, y: 2.4);
      for (final (i, wer) in leute.indexed) {
        wer.sitze(c, Offset(m - 69 + 10.0 * i, 2.4), zeit: t + i, licht: 0.8, nickt: 0.05 + 0.05 * math.sin(t * 9 + i) * (n > 0 ? 1 : 0), hand: Offset.lerp(const Offset(5, -13.4), const Offset(4, -21), n > 0 && i.isEven ? 1 : 0)!);
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Das Gewölbe gehört euch

  static void _becher(Canvas c, Color f) => c
    ..drawPath(Path()..moveTo(-1.5, -3)..lineTo(1.5, -3)..lineTo(1.1, 1.4)..lineTo(-1.1, 1.4)..close(), Paint()..color = f)
    ..drawLine(const Offset(0.4, -2), const Offset(1.4, -5), strich(const Color(0xFFF7F1E4), 0.45))
    ..drawLine(const Offset(-1.5, -3), const Offset(1.5, -3), strich(const Color(0xCCFFFFFF), 0.4));

  void _maleEuch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.94), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, stoesst = n > 0 ? stoss(da, 0.55) : 0.0, froh = n >= 3 ? 1.0 : 0.0;
    Burg.raum(c, b, m, t);
    if (weit) {
      final kx = m - 58;
      Burg.kellerhals(c, kx, t, offen: 1 - sanft(a.her(_euch), 0.2, 0.7));
    }
    final hinten = [Burg.kamil, Burg.elif, Burg.dino, Burg.derya, Burg.azad, Burg.selin], anzahl = weit ? 6 : 4;
    for (final (i, wer) in hinten.take(anzahl).indexed) {
      final x = m + (i - (anzahl - 1) / 2) * (weit ? 13 : 12);
      wer.male(c, Offset(x, -0.6 - froh * 1.2 * math.sin(t * 7 + i).abs()), zeit: t + i, links: x > m, licht: 0.84, hand: Offset(5.4, -20 - 2 * stoesst), inDerHand: (c) => _becher(c, Burg.bunt[(i + 2) % 5]));
    }
    // Vier in der Mitte, ein Kreis aus Bechern.
    final vorn = [Burg.adnan, null, Burg.rojda, Burg.jonas];
    for (final (i, wer) in vorn.indexed) {
      final x = m + (i - 1.5) * (weit ? 12.6 : 11.6), links = i > 1, ziel = Offset((m - x).abs().clamp(5.4, 9) * 1.0, -21 - 1.6 * stoesst), h = Offset.lerp(const Offset(5.4, -15.4), ziel, 0.35 + 0.65 * stoesst)!;
      final huepft = froh * 1.4 * math.sin(t * 7 + i * 2).abs();
      if (wer == null) {
        c
          ..save()
          ..translate(x, 4.2 - huepft);
        _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.05 * stoesst, hand: h, andere: const Offset(1.4, -11.8), inDerHand: (c) => _becher(c, Burg.bunt[0]));
        c.restore();
      } else {
        wer.male(c, Offset(x, (i.isEven ? 3 : 4) - huepft), zeit: t + i, links: links, nickt: -0.05 * stoesst, hand: h, andere: const Offset(1.6, -11.6), inDerHand: (c) => _becher(c, Burg.bunt[i]));
      }
    }
    if (n > 0 && da < 1.4) {
      final o = Offset(m, -21), w = sanft(da, 0.15, 1.2);
      for (var i = 0; i < 12; i++) {
        final r = 3 + 16 * w * (0.6 + 0.4 * wuerfel(i + n * 13)), g = -math.pi * (0.08 + 0.84 * wuerfel(i + n * 7));
        final z = o + Offset(math.cos(g) * r, math.sin(g) * r + 8 * w * w);
        if (n < 3) {
          c.drawCircle(z, 0.55 * (1 - w) + 0.1, Paint()..color = Burg.creme.withValues(alpha: 1 - w));
        } else {
          c
            ..save()
            ..translate(z.dx, z.dy)
            ..rotate(da * 6 + i)
            ..drawRect(const Rect.fromLTRB(-0.9, -0.5, 0.9, 0.5), Paint()..color = Burg.bunt[i % 5].withValues(alpha: 1 - 0.8 * w))
            ..restore();
        }
      }
    }
    c.restore();
  }
}
