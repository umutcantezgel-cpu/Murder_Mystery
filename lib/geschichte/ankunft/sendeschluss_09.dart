import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'sender.dart';
import 'stand.dart';
import 'villa.dart';

/// Sendeschluss, sechs Wochen später: Es tropft, jemand nimmt Urlaub in einer Straße, und dort liegt alles nebeneinander.
class AnkunftBrueckenstrasse extends Ankunftsbild {
  AnkunftBrueckenstrasse(super.look);

  static const _urlaub = 1, _strasse = 2, _klingel = 3;

  @override
  List<String> get atmo => const ['atmo_tauwetter', 'atmo_buero', 'atmo_brueckenstrasse'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 1.6, klang: () => Klang.instanz.einmal('szene_tautropft', laut: 0.9), tat: Tat.treffen((l) => l.ankunft_s9_tropfen, Icons.water_drop_outlined, mal: 3, takt: 1.5, klang: (_) => Klang.instanz.spiele('hand_platsch', varianten: 2, laut: 0.35))),
    Augenblick(zeile: 1, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s9_antworten, Icons.beach_access_rounded, mal: 1, ab: 4.4, klang: (_) {
      Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.5);
      Klang.instanz.einmal('szene_urlaubsstempel', laut: 0.9, nach: const Duration(milliseconds: 300));
    })),
    Augenblick(zeile: 2, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_s9_gehen, Icons.directions_walk_rounded, dauer: 7, ab: 0.6, klang: (n) {
      if (n % 6 == 3) Klang.instanz.spiele('gang_leder', varianten: 4, laut: 0.35);
      if (n == 10) Klang.instanz.einmal('szene_ausschnittbuero', laut: 0.8);
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_s9_klingeln, Icons.notifications_none_rounded, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.einmal('szene_gefaengnisglocke', laut: 0.9))),
  ];

  late final _du = Fussgaenger(look, karton: false);
  static final _chef = Mensch('#5A4A3E', '#e8bfa2', '#8d8a86', breit: 1.2);

  static const _wasser = Color(0xFFBFE2EE);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _urlaub:
        _maleUrlaub(c, b, a);
      case _strasse:
        _maleStrasse(c, b, a);
      case _klingel:
        _maleTor(c, b, a);
      default:
        _maleTropfen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Seit heute Morgen tropft es

  void _maleTropfen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.5 : 1.15), m = b.breit / 2, t = a.zeit, n = a.mal;
    Jahr.himmel(c, b, Jahr.morgen);
    Jahr.sonne(c, Offset(m + (weit ? 34 : 18), -b.hoch + 14), 4);
    Jahr.zeile(c, b, 0, hoch: 22, saat: 4, fern: 0.55, schnee: 0.6);
    Jahr.pflaster(c, b, 0, nass: 0.8);
    // Die Dachrinne, daran Zapfen, die sich nicht mehr halten können.
    final y = -b.hoch + (weit ? 8 : 15);
    c
      ..drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, y - 2.6), Paint()..color = const Color(0xFF8A4A3C))
      ..drawPath(Path()..moveTo(-2, y - 6)..quadraticBezierTo(b.breit * 0.3, y - 1.4, b.breit * 0.55, y - 4.4)..quadraticBezierTo(b.breit * 0.8, y - 1, b.breit + 2, y - 5)..lineTo(b.breit + 2, -b.hoch - 2)..lineTo(-2, -b.hoch - 2)..close(), Paint()..color = Colors.white)
      ..drawRRect(RRect.fromLTRBR(-3, y - 3, b.breit + 3, y, const Radius.circular(1.4)), Paint()..color = const Color(0xFF6F8A86))
      ..drawRect(Rect.fromLTRB(-3, y - 3, b.breit + 3, y - 2.2), Paint()..color = const Color(0xFFA9C0BB));
    for (var i = 0; i * 5.4 < b.breit; i++) {
      final x = 2 + i * 5.4 + 2 * wuerfel(i), h = 2.4 + 5 * wuerfel(i + 30);
      c.drawPath(Path()..moveTo(x - 0.9, y - 0.2)..lineTo(x + 0.9, y - 0.2)..lineTo(x, y + h)..close(), Paint()..color = const Color(0xCCE4F4FA));
      final f = (t * 0.5 + wuerfel(i + 60)) % 1;
      if ((x - m - 4).abs() > 6 && f > 0.6) c.drawOval(Rect.fromCenter(center: Offset(x, y + h + (2 - y - h) * math.pow((f - 0.6) / 0.4, 2)), width: 0.8, height: 1.4), Paint()..color = _wasser);
    }
    // Ein Tropfen gehört dir. Er fällt im Takt, und im richtigen Augenblick ist die Hand da.
    final faellt = (a.fertigHer(0) >= 0) ? 0.5 : (a.pendel + 1) / 2, x = m + 4, hy = -17.0;
    final ty = y + 7 + (hy - y - 7) * faellt * 2;
    if (!(a.fertigHer(0) >= 0) && faellt <= 0.56) {
      c.drawPath(Path()..moveTo(x, ty - 2.6)..quadraticBezierTo(x + 1.7, ty, x, ty + 1.3)..quadraticBezierTo(x - 1.7, ty, x, ty - 2.6)..close(), Paint()..color = _wasser);
    }
    c.drawPath(Path()..moveTo(x - 1.5, y - 0.2)..lineTo(x + 1.5, y - 0.2)..lineTo(x, y + 7)..close(), Paint()..color = const Color(0xFFE4F4FA));
    final auf = n > 0 && a.seit < 0.6 ? a.seit / 0.6 : 1.0;
    c
      ..save()
      ..translate(m - 3, 2);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.2, hand: Offset(7.6, -17.4 + 0.8 * (1 - auf)), andere: const Offset(2, -11.6));
    c.restore();
    if (auf < 1) {
      for (var i = 0; i < 6; i++) {
        final w = -math.pi * (0.1 + 0.8 * i / 5), r = 1 + 6 * auf;
        c.drawCircle(Offset(x + r * math.cos(w), hy + r * math.sin(w) + 6 * auf * auf), 0.55 * (1 - auf), Paint()..color = _wasser);
      }
    }
    for (var i = 0; i < 3; i++) {
      final v = i < n;
      c.drawPath(Path()..moveTo(m - 4 + 4.0 * i, -36)..quadraticBezierTo(m - 2.2 + 4.0 * i, -32.6, m - 4 + 4.0 * i, -31.4)..quadraticBezierTo(m - 5.8 + 4.0 * i, -32.6, m - 4 + 4.0 * i, -36)..close(), Paint()..color = v ? const Color(0xFF3F8FB4) : const Color(0x33FFFFFF));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der erste Urlaub seit neun Jahren

  void _maleUrlaub(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.02), m = b.breit / 2 + (weit ? 4 : 2), t = a.zeit, f = a.fertigHer(_urlaub), lacht = sanft(f, 1.1, 1.5);
    Haus.buero(c, b, m);
    // An der Wand hängt, wohin andere fahren: Palmen, Berge, Meer.
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(m - 34 + 13.0 * i, -44 + 1.4 * (i % 2), 10, 13);
      c.drawRect(r.inflate(0.6), Paint()..color = Sender.creme);
      verlauf(c, r, [const [Color(0xFF7FD0E0), Color(0xFFF7E3A0)], const [Color(0xFF9CC7E8), Color(0xFFE6F1F4)], const [Color(0xFFF2A65A), Color(0xFF2F7F9E)]][i]);
      if (i == 0) {
        c.drawLine(Offset(r.left + 5, r.bottom), Offset(r.left + 6, r.top + 5), strich(const Color(0xFF7A4A2A), 0.7));
        for (var k = 0; k < 5; k++) {
          c.drawArc(Rect.fromCircle(center: Offset(r.left + 6 + 1.8 * math.cos(k * 1.26), r.top + 5.4), radius: 2.4), -math.pi + 0.5 * k, 1.2, false, strich(const Color(0xFF3E7352), 0.7));
        }
      } else if (i == 1) {
        c.drawPath(Path()..moveTo(r.left, r.bottom)..lineTo(r.left + 4, r.top + 4)..lineTo(r.left + 6.4, r.top + 8)..lineTo(r.left + 8, r.top + 6)..lineTo(r.right, r.bottom)..close(), Paint()..color = const Color(0xFF5E7488));
      } else {
        c.drawCircle(Offset(r.left + 5, r.top + 6), 1.8, Paint()..color = const Color(0xFFFFF0B0));
      }
    }
    // Der Vorgesetzte hinter seinem Tisch. Er lacht mit dem ganzen Bauch.
    final huepft = lacht * 0.7 * (0.5 + 0.5 * math.sin(t * 15));
    _chef.male(c, Offset(m + 21, 0.6 - huepft), links: true, zeit: t, beugt: -0.14 * lacht, nickt: -0.16 * lacht, augenZu: lacht > 0.4, hand: Offset.lerp(const Offset(6, -14), const Offset(3.4, -11.4), lacht), andere: Offset.lerp(const Offset(5, -13.6), const Offset(2.4, -10.6), lacht), amKopf: (c) {
      c.drawPath(Path()..moveTo(1.2, 1.1)..quadraticBezierTo(2.6, 0.3, 3.6, 1.1), strich(const Color(0xFF6A6460), 0.9));
      if (lacht > 0.2) c.drawOval(Rect.fromCenter(center: const Offset(2.7, 2.2), width: 1.5, height: 0.6 + 1.1 * lacht), Paint()..color = const Color(0xFF5A2020));
    });
    Haus.tisch(c, m + 8, m + 38);
    // Der Antrag mit einem Stempel, der neun Jahre gewartet hat.
    c
      ..drawPath(Path()..moveTo(m + 13, -12.2)..lineTo(m + 22, -12.2)..lineTo(m + 20.6, -14)..lineTo(m + 12.4, -14)..close(), Paint()..color = Sender.creme)
      ..drawRRect(RRect.fromLTRBR(m + 30, -16.4, m + 33.4, -12.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF7A2E3A));
    c
      ..save()
      ..translate(m - (weit ? 18 : 14), 1.6);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.02, hand: const Offset(4, -11.6), andere: const Offset(2, -11.4));
    c.restore();
    if (f >= 0) blase(c, Offset(m - (weit ? 16 : 12), -28), weit ? zitat(1) : zweizeilig(zitat(1)), sanft(f, 0, 0.3), gross: 3.6);
    for (var i = 0; i < 4; i++) {
      final h = (t * 0.7 + i / 4) % 1, q = lacht * math.sin(h * math.pi);
      if (q > 0.05) c.drawArc(Rect.fromCircle(center: Offset(m + 18, -24), radius: 7 + 9 * h), -math.pi * 0.95 + 0.05 * i, 0.9, false, strich(Sender.gelb.withValues(alpha: 0.7 * q), 0.6));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Alles in einer Straße

  void _maleStrasse(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.9), t = a.zeit, p = a.anteil(_strasse), x = 14 + 118 * p, k = x - b.breit * (weit ? 0.36 : 0.38);
    Jahr.himmel(c, b, Jahr.grau);
    Jahr.zeile(c, b, k * 0.3, hoch: 30, saat: 7, fern: 0.6, schnee: 0.4);
    c.translate(-k, 0);
    // Links das Untersuchungsgefängnis: sehr viel Wand für sehr kleine Fenster.
    const g = Color(0xFF8A7466);
    c.drawRect(Rect.fromLTRB(k - 4, -52, 52, 1), Paint()..color = g);
    for (var j = 0; j < 14; j++) {
      c.drawLine(Offset(k - 4, -48.0 + 3.6 * j), Offset(52, -48.0 + 3.6 * j), strich(const Color(0x22301F18), 0.4));
    }
    c
      ..drawRect(Rect.fromLTRB(k - 4, -54, 54, -51), Paint()..color = const Color(0xFF6A574C))
      ..drawPath(glatt([for (var i = 0; i <= 20; i++) Offset(k - 4 + (58 - k) * i / 20, -54.4 - 0.9 * wuerfel(i))])..lineTo(54, -53)..lineTo(k - 4, -53)..close(), Paint()..color = Colors.white);
    for (var i = -8; i < 6; i++) {
      for (var j = 0; j < 2; j++) {
        final r = Rect.fromLTWH(4 + 9.4 * i, -44 + 13.0 * j, 5, 5.6);
        if (r.right < k - 4 || (j == 1 && i == 4)) continue;
        c
          ..drawRect(r.inflate(0.7), Paint()..color = const Color(0xFF6A574C))
          ..drawRect(r, Paint()..color = const Color(0xFF2B3440));
        for (var q = 0; q < 4; q++) {
          c.drawLine(Offset(r.left + 1 + q, r.top), Offset(r.left + 1 + q, r.bottom), strich(const Color(0xFFB9C0C6), 0.4));
        }
      }
    }
    c
      ..drawRRect(RRect.fromLTRBAndCorners(24, -20, 42, 1, topLeft: const Radius.circular(9), topRight: const Radius.circular(9)), Paint()..color = const Color(0xFF6A574C))
      ..drawRRect(RRect.fromLTRBAndCorners(26, -18, 40, 1, topLeft: const Radius.circular(7), topRight: const Radius.circular(7)), Paint()..color = const Color(0xFF2F4A44))
      ..drawLine(const Offset(33, -18), const Offset(33, 1), strich(const Color(0xFF1D2F2B), 0.5));
    // Eine kleine Lücke, dahinter das Ausschnittbüro und die Detektei.
    _laden(c, 66, 104, const Color(0xFFE3C9A0), l.ankunft_s9_falk, false, t);
    _laden(c, 106, 146, const Color(0xFFB9C9B0), l.ankunft_s9_detektei, true, t);
    for (final x in const [104.0, 146.0]) {
      c.drawRect(Rect.fromLTRB(x, -58, x + 2, 1), Paint()..color = const Color(0xFF6A5A50));
    }
    c
      ..save()
      ..translate(148, 0);
    Jahr.baum(c, const Offset(12, 1), 34, t: t, saat: 3);
    c
      ..restore()
      ..save()
      ..translate(k, 0);
    Jahr.pflaster(c, b, k, nass: 0.8);
    c.restore();
    for (var i = 0; i < 16; i++) {
      final tx = 4.0 + 9.3 * i, f = (t * 0.6 + wuerfel(i + 3)) % 1;
      if (f > 0.5) c.drawOval(Rect.fromCenter(center: Offset(tx, -52 + 216 * (f - 0.5) * (f - 0.5)), width: 0.6, height: 1.3), Paint()..color = _wasser);
    }
    c
      ..save()
      ..translate(x, 6);
    final schaut = p < 0.35 ? -0.08 : (p > 0.75 ? -0.14 : 0.0);
    _du.male(c, weg: 118 * p, tempo: 0.6 * a.tempo, licht: 1, zeit: t, nickt: schaut, hand: null, andere: null);
    c
      ..restore()
      ..restore();
  }

  static void _laden(Canvas c, double l0, double r0, Color wand, String schild, bool zu, double t) {
    final m = (l0 + r0) / 2;
    c
      ..drawRect(Rect.fromLTRB(l0, -46, r0, 1), Paint()..color = wand)
      ..drawPath(Path()..moveTo(l0 - 1.4, -45)..lineTo(m, -60)..lineTo(r0 + 1.4, -45)..close(), Paint()..color = const Color(0xFF9A4F3E))
      ..drawPath(Path()..moveTo(l0 + 8, -52.6)..quadraticBezierTo(m - 4, -55, m, -61)..lineTo(m + 9, -55.4)..quadraticBezierTo(m + 2, -54, m - 4, -50)..close(), Paint()..color = Colors.white);
    for (final x in [l0 + 5, r0 - 11]) {
      final r = Rect.fromLTWH(x, -40, 6, 9);
      c
        ..drawRect(r.inflate(0.8), Paint()..color = const Color(0xFFF7F0DF))
        ..drawRect(r, Paint()..color = zu ? const Color(0xFF5A3A40) : const Color(0xFFFFE2A0))
        ..drawLine(Offset(x + 3, -40), Offset(x + 3, -31), strich(zu ? const Color(0xFF3E262C) : const Color(0xFFF7F0DF), 0.5));
    }
    c.drawRect(Rect.fromLTRB(l0 + 2, -27, r0 - 2, -21), Paint()..color = zu ? const Color(0xFF2F4A44) : const Color(0xFF7A2E3A));
    schreibe(c, schild, Offset(m, -24), gross: 2.9, farbe: Sender.creme, breite: r0 - l0 - 6, stil: const TextStyle(fontFamily: MSchriftFamilie.titel));
    final f = Rect.fromLTRB(l0 + 3, -18, r0 - 14, -4);
    c
      ..drawRect(f.inflate(0.9), Paint()..color = const Color(0xFFF7F0DF))
      ..drawRect(f, Paint()..color = zu ? const Color(0xFF6A3038) : const Color(0xFFFFE9B8));
    if (zu) {
      for (var i = 1; i < 10; i++) {
        c.drawLine(Offset(f.left + f.width * i / 10, f.top), Offset(f.left + f.width * i / 10, f.bottom), strich(const Color(0xFF4A1F28), 0.6));
      }
    } else {
      // Zeitungsausschnitte an Klammern, und eine kleine alte Dame, die gerade schneidet.
      for (var i = 0; i < 5; i++) {
        final r = Rect.fromLTWH(f.left + 1.2 + 4.1 * i, f.top + 1.4 + 0.8 * (i % 2), 3, 4.4);
        c
          ..drawRect(r, Paint()..color = Colors.white)
          ..drawRect(Rect.fromLTRB(r.left + 0.4, r.top + 0.5, r.right - 0.4, r.top + 1.2), Paint()..color = const Color(0xFF3A3F52))
          ..drawRect(Rect.fromLTRB(r.left + 0.4, r.top + 1.8, r.right - 0.4, r.top + 3.6), Paint()..color = const Color(0xFFB9BCC4));
      }
      c
        ..save()
        ..clipRect(f);
      Sender.falk.male(c, Offset(f.right - 6, 7), zeit: t, links: true, nickt: 0.14, hand: Offset(5 + 0.4 * math.sin(t * 6), -14), andere: const Offset(4.6, -12.6));
      c.restore();
    }
    c
      ..drawRect(Rect.fromLTRB(r0 - 11, -18, r0 - 3, 1), Paint()..color = zu ? const Color(0xFF24403A) : const Color(0xFF5E2430))
      ..drawRect(Rect.fromLTRB(r0 - 9.6, -16.6, r0 - 4.4, -9), Paint()..color = zu ? const Color(0xFF39524C) : const Color(0xFFFFE9B8))
      ..drawCircle(Offset(r0 - 4.4, -7.6), 0.6, Paint()..color = const Color(0xFFD7AE5C));
  }

  // ------------------------------------------------------------------ Du hast es versprochen

  void _maleTor(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.55 : 1.15), m = b.breit / 2 + (weit ? 8 : 6), t = a.zeit, f = a.fertigHer(_klingel), auf = sanft(f, 0.9, 1.3);
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 1, b.breit + 2, 1), Paint()..color = const Color(0xFF8A7466));
    for (var y = 0; y < 20; y++) {
      for (var x = -9.0 + (y.isEven ? 0 : 5); x < b.breit + 4; x += 10) {
        c.drawRect(Rect.fromLTWH(x, -4.4 * y - 4, 9.4, 3.8), Paint()..color = mische(const Color(0xFF9A8474), const Color(0xFF80695C), wuerfel(x.round() * 3 + y * 17)));
      }
    }
    Jahr.pflaster(c, b, 0, nass: 0.7);
    c
      ..drawRRect(RRect.fromLTRBAndCorners(m - 15, -46, m + 15, 1, topLeft: const Radius.circular(15), topRight: const Radius.circular(15)), Paint()..color = const Color(0xFF5E4C42))
      ..drawRRect(RRect.fromLTRBAndCorners(m - 12, -43, m + 12, 1, topLeft: const Radius.circular(12), topRight: const Radius.circular(12)), Paint()..color = const Color(0xFF2F4A44));
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(m - 7.2 + 4.8 * i, -42), Offset(m - 7.2 + 4.8 * i, 1), strich(const Color(0xFF233A35), 0.5));
    }
    // Das Fensterchen im Tor geht auf, und zwei Augen schauen heraus.
    final r = Rect.fromLTRB(m - 5, -28, m + 5, -21.6);
    c
      ..drawRect(r.inflate(1), Paint()..color = const Color(0xFF14181D))
      ..drawRect(r, Paint()..color = const Color(0xFFFFE2A0));
    c
      ..save()
      ..clipRect(r)
      ..drawOval(Rect.fromLTRB(m - 5, -30, m + 5, -17), Paint()..color = const Color(0xFFE2BB9C));
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawCircle(Offset(m + 2 * s, -24.6), 0.6, Paint()..color = const Color(0xFF2B2430))
        ..drawLine(Offset(m + 1 * s, -26.4), Offset(m + 3 * s, -26.6 + 0.3 * math.sin(t)), strich(const Color(0xFF6A6460), 0.7));
    }
    c.restore();
    c
      ..save()
      ..clipRect(r.inflate(0.2))
      ..drawRect(r.shift(Offset(11 * auf, 0)).inflate(0.2), Paint()..color = const Color(0xFF3C5A52))
      ..restore();
    // Die Glocke mit dem Zug daneben.
    final zug = f >= 0 ? stoss(f, 0.4) : 0.0, gx = m - 20;
    c
      ..drawLine(Offset(gx, -36), Offset(gx, -20 + 2.4 * zug), strich(const Color(0xFF14181D), 0.6))
      ..drawCircle(Offset(gx, -19 + 2.4 * zug), 1.2, Paint()..color = const Color(0xFFD7AE5C))
      ..save()
      ..translate(gx, -38)
      ..rotate(0.4 * math.sin(f * 24) * (f >= 0 ? math.exp(-f * 1.6) : 0))
      ..drawPath(Path()..moveTo(-3, 3)..quadraticBezierTo(-2.4, -2.6, 0, -2.8)..quadraticBezierTo(2.4, -2.6, 3, 3)..close(), Paint()..color = const Color(0xFFD7AE5C))
      ..drawCircle(const Offset(0, 3.4), 0.8, Paint()..color = const Color(0xFF8A6A2E))
      ..restore();
    c
      ..save()
      ..translate(gx - 8, 2.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.05, hand: Offset.lerp(const Offset(3, -12), Offset(7.6, -20.4 + 2.4 * zug), math.max(sanft(a.her(_klingel), 0.6, 1.2) * (f < 0.6 ? 1 : 0), zug)), andere: const Offset(2, -11.6));
    c
      ..restore()
      ..restore();
  }
}
