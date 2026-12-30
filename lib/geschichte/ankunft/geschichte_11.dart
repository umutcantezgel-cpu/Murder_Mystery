import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import '../haelfte_bild.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Auf Sendung: neunundneunzig Leute, die nicht husten, acht Blätter, eine Scheibe und eine Lampe, die noch aus ist.
class AnkunftAufSendung extends Ankunftsbild {
  AnkunftAufSendung(super.look);

  static const _stille = 0, _blaetter = 1, _gang = 2, _lampe = 3;

  @override
  List<String> get atmo => const ['atmo_hundert', 'atmo_hundert', 'atmo_regie', 'atmo_rotlicht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 2,
      schnitt: true,
      klang: () => Klang.instanz.einmal('szene_hustenreiz_1', laut: 0.7, nach: const Duration(milliseconds: 1450)),
      tat: Tat.tippen((l) => l.ankunft_g11_bonbon, Icons.sentiment_satisfied_alt_rounded, mal: 3, pause: 1, ab: 2.2, klang: (n) {
        Klang.instanz
          ..spiele('eigen_bonbon', varianten: 2, laut: 0.5)
          ..einmal('szene_bonbonmhm_$n', laut: 0.7, nach: const Duration(milliseconds: 300));
        if (n < 3) Klang.instanz.einmal('szene_hustenreiz_${n + 1}', laut: 0.7, nach: const Duration(milliseconds: 1500));
      }),
    ),
    Augenblick(
      zeile: 1,
      nach: 3,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g11_legen, Icons.join_full_outlined, mal: 4, pause: 0.7, ab: 1, klang: (n) => Klang.instanz.einmal('szene_haelftenton_$n', laut: 0.8)),
    ),
    Augenblick(
      zeile: 2,
      nach: 1.6,
      tat: Tat.halten((l) => l.ankunft_g11_gehen, Icons.directions_walk_rounded, dauer: 7.5, ab: 0.8, klang: (_) => Klang.instanz.spiele('schritt_teppich', varianten: 5, laut: 0.4, spuerbar: false)),
    ),
    Augenblick(
      zeile: 3,
      nach: 1.4,
      tat: Tat.halten((l) => l.ankunft_g11_atem, Icons.air_rounded, dauer: 6, ab: 1.6, klang: (z) {
        if (z == 1) Klang.instanz.einmal('szene_atemuhr', laut: 0.8);
        if (z == 20) Klang.instanz.einmal('szene_atemlos', laut: 0.7);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static const _titel = TextStyle(fontFamily: MSchriftFamilie.titel, height: 1.05);
  static const _nacht = Color(0xFF12101A), _holz = Color(0xFF8A5C42), _rot = Color(0xFFB2333C);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _stille:
        _neunundneunzig(c, b, a, schmal);
      case _blaetter:
        _achtBlaetter(c, b, a, schmal);
      default:
        _bisZurScheibe(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Keiner hustet

  static const _haut = [Color(0xFFF1CDB0), Color(0xFFD9A983), Color(0xFFB98260), Color(0xFFEFD6C0), Color(0xFF8D5B3E)],
      _haar = [Color(0xFF2B1D14), Color(0xFF8A6A45), Color(0xFFCFC6BA), Color(0xFF5E3C23), Color(0xFF9A4A2C)],
      _stoff = [Color(0xFF4E6A8E), Color(0xFFA85A3E), Color(0xFF5E7A5A), Color(0xFF7A5A86), Color(0xFFB0863E), Color(0xFF3F6A66), Color(0xFFB96A7C)],
      _moebel = [Color(0xFFB98A5C), Color(0xFF7E3A44), Color(0xFF8C98A2), Color(0xFF3F6A52), Color(0xFFE6DCC6), Color(0xFF5E4636), Color(0xFFC79A3C)];

  void _neunundneunzig(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, n = a.mal, spalten = schmal ? 10 : 20, reihen = 100 ~/ spalten, breite = schmal ? 5.7 : 6.7, hoehe = schmal ? 5.7 : 8.6, l0 = m - breite * (spalten - 1) / 2 - 1;
    verlauf(c, Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 1), const [Color(0xFF241A26), Color(0xFF4A3036)]);
    // Oben an der Wand: getäfeltes Holz, Fenster in die Nacht, dazwischen die Uhr.
    final wand = -4 - (reihen - 1) * hoehe - 8.0;
    for (var x = m % 9 - 9; x < b.breit + 9; x += 9) {
      c.drawLine(Offset(x, -b.hoch), Offset(x, wand + 8), strich(const Color(0x40120E16), 0.5));
    }
    final uhr = Offset(m, wand - (schmal ? 8 : 5.4)), ur = 5.6;
    for (final x in schmal ? const [-21.0, 21.0] : const [-62.0, -40.0, -20.0, 20.0, 40.0, 62.0]) {
      final r = Rect.fromCenter(center: Offset(m + x, uhr.dy), width: schmal ? 11 : 12, height: schmal ? 13 : 10);
      c
        ..drawRect(r.inflate(0.8), Paint()..color = _holz)
        ..drawRect(r, Paint()..color = const Color(0xFF1C2646));
      for (var i = 0; i < 9; i++) {
        c.drawCircle(Offset(r.left + r.width * wuerfel(i + x), r.top + r.height * ((wuerfel(i + x + 30) + t * 0.07) % 1)), 0.28, Paint()..color = Colors.white.withValues(alpha: 0.8));
      }
      c.drawLine(r.topCenter, r.bottomCenter, strich(_holz, 0.5));
    }
    _uhr(c, uhr, ur, t);
    final girlande = Path()..moveTo(-2, uhr.dy - ur - 3);
    for (var x = 0.0; x < b.breit + 20; x += 20) {
      girlande.quadraticBezierTo(x + 10, uhr.dy - ur + 2.6, x + 20, uhr.dy - ur - 3);
    }
    c.drawPath(girlande, strich(const Color(0xFF2F5A4A), 1));
    for (var i = 0; i < b.breit / 5; i++) {
      final q = (i * 5 % 20) / 20;
      c.drawCircle(Offset(i * 5.0, uhr.dy - ur - 3 + 5.6 * 2 * q * (1 - q) + 0.8), 0.6, Paint()..color = const [Color(0xFFFFD35C), Color(0xFFE2756C), Color(0xFF8EC3DC)][i % 3].withValues(alpha: 0.65 + 0.35 * math.sin(t * 2 + i)));
    }
    verlauf(c, Rect.fromLTRB(-1, 0, b.breit + 1, b.tief + 1), const [Color(0xFF6A4636), Color(0xFF33221E), Color(0xFF17100F)], const [0, 0.35, 1]);
    // Wer gleich husten muss, hintereinander drei. Und ein leerer Klappstuhl, das ist deiner.
    final not = schmal ? const [34, 57, 45] : const [26, 53, 32], leer = schmal ? 4 : 9;
    for (var r = reihen - 1; r >= 0; r--) {
      final dunkel = 0.06 + 0.5 * r / reihen;
      for (var s = 0; s < spalten; s++) {
        final i = r * spalten + s, o = Offset(l0 + s * breite + (r.isEven ? 0 : breite * 0.4), -3.6 - r * hoehe), art = i == leer ? 2 : (wuerfel(i * 3 + 1) * 5).floor();
        _stuhl(c, o, art, mische(i == leer ? const Color(0xFF3F8A5A) : _moebel[(wuerfel(i * 7 + 2) * 7).floor()], _nacht, dunkel));
        if (i == leer) continue;
        final k = not.indexOf(i), dran = k == n && (n > 0 ? a.seit > 0.9 : a.her(_stille) > 1.4);
        if (dran) continue;
        final versorgt = k >= 0 && k < n && (k < n - 1 || a.seit > 0.34);
        _kopf(c, o, i, dunkel * (versorgt ? 0.2 : 1), t, froh: versorgt);
      }
    }
    // Einem steigt es gerade bis in die Augen. Den sieht man.
    if (n < 3) {
      final i = not[n], r = i ~/ spalten, s = i % spalten, o = Offset(l0 + s * breite + (r.isEven ? 0 : breite * 0.4), -3.6 - r * hoehe), auf = n > 0 ? sanft(a.seit, 0.9, 1.2) : sanft(a.her(_stille), 1.4, 1.7), drang = 0.6 + 0.4 * math.sin(t * 5);
      if (auf > 0) {
        schein(c, o + const Offset(0, -4), 15, const Color(0xFFFFF0C0), 0.6 * auf);
        c
          ..save()
          ..translate(o.dx + drang * 0.4 * math.sin(t * 38), o.dy)
          ..scale(1 + 0.75 * auf);
        _kopf(c, Offset.zero, i, 0, t, rot: drang * auf, dran: true);
        c.restore();
        for (var q = 0; q < 3; q++) {
          final w = -math.pi / 2 + (q - 1) * 0.7;
          c.drawLine(o + Offset(math.cos(w) * 6, -7 + math.sin(w) * 6), o + Offset(math.cos(w) * (7.4 + 0.8 * drang), -7 + math.sin(w) * (7.4 + 0.8 * drang)), strich(const Color(0xFFFFF0C0).withValues(alpha: auf), 0.6));
        }
      }
    }
    // Das Bonbon fliegt.
    if (n > 0 && a.seit < 0.36) {
      final i = not[n - 1], r = i ~/ spalten, s = i % spalten, ziel = Offset(l0 + s * breite + (r.isEven ? 0 : breite * 0.4), -7 - r * hoehe), w = a.seit / 0.36, p = Offset.lerp(Offset(m, 12), ziel, w)! - Offset(0, 14 * w * (1 - w) * 4 * 0.5);
      c
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(w * 9);
      _bonbon(c, 1.6 - 0.6 * w);
      c.restore();
    }
    if (n > 0 && a.seit > 0.4 && a.seit < 1.5) {
      final i = not[n - 1], r = i ~/ spalten, s = i % spalten;
      blase(c, Offset(l0 + s * breite + (r.isEven ? 0 : breite * 0.4) + 1.4, -10.6 - r * hoehe), l.ankunft_g11_mmh, sanft(a.seit, 0.4, 0.55) * (1 - sanft(a.seit, 1.3, 1.5)), gross: 3);
    }
  }

  static void _bonbon(Canvas c, double g) {
    final p = Paint()..color = const Color(0xFF6FB98A);
    c
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 3.4 * g, height: 2.4 * g), p)
      ..drawPath(Path()..moveTo(-1.5 * g, 0)..lineTo(-3.2 * g, -1.2 * g)..lineTo(-3.2 * g, 1.2 * g)..close(), p)
      ..drawPath(Path()..moveTo(1.5 * g, 0)..lineTo(3.2 * g, -1.2 * g)..lineTo(3.2 * g, 1.2 * g)..close(), p)
      ..drawLine(Offset(-0.5 * g, -1 * g), Offset(0.5 * g, 1 * g), strich(Colors.white, 0.4 * g));
  }

  /// Fünf Arten Lehne, von vorn.
  static void _stuhl(Canvas c, Offset o, int art, Color f) {
    final p = Paint()..color = f;
    c
      ..save()
      ..translate(o.dx, o.dy);
    switch (art) {
      case 0: // Sprossen
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTRB(-2.5 + i * 1.5, -5, -2 + i * 1.5, 3.6), p);
        }
        c.drawRRect(RRect.fromLTRBR(-2.8, -6, 2.8, -4.6, const Radius.circular(0.6)), p);
      case 1: // Polster
        c.drawRRect(RRect.fromLTRBAndCorners(-2.7, -5.8, 2.7, 3.6, topLeft: const Radius.circular(2.4), topRight: const Radius.circular(2.4)), p);
      case 2: // Klappstuhl
        c
          ..drawLine(const Offset(-2.4, -5.4), const Offset(-2.4, 3.6), strich(f, 0.5))
          ..drawLine(const Offset(2.4, -5.4), const Offset(2.4, 3.6), strich(f, 0.5))
          ..drawRRect(RRect.fromLTRBR(-2.6, -5.6, 2.6, -2.6, const Radius.circular(0.4)), p)
          ..drawRRect(RRect.fromLTRBR(-2.6, 0.4, 2.6, 2, const Radius.circular(0.4)), p);
      case 3: // Ohrensessel
        c
          ..drawRRect(RRect.fromLTRBAndCorners(-3, -6.8, 3, 3.6, topLeft: const Radius.circular(1.4), topRight: const Radius.circular(1.4)), p)
          ..drawCircle(const Offset(-2.6, -5.4), 1, p)
          ..drawCircle(const Offset(2.6, -5.4), 1, p);
      default: // Bugholz
        c
          ..drawArc(const Rect.fromLTRB(-2.5, -6.2, 2.5, 1.4), math.pi, math.pi, false, strich(f, 0.7))
          ..drawLine(const Offset(-2.5, -2.4), const Offset(-2.5, 3.6), strich(f, 0.7))
          ..drawLine(const Offset(2.5, -2.4), const Offset(2.5, 3.6), strich(f, 0.7));
    }
    c.restore();
  }

  static void _kopf(Canvas c, Offset o, int i, double dunkel, double t, {double rot = 0, bool froh = false, bool dran = false}) {
    final haut = mische(mische(_haut[(wuerfel(i + 40) * 5).floor()], const Color(0xFFD8483C), 0.6 * rot), _nacht, dunkel * 0.7), haar = mische(_haar[(wuerfel(i + 80) * 5).floor()], _nacht, dunkel * 0.6), klein = wuerfel(i + 3) < 0.1 ? 0.8 : 1.0;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(klein)
      ..drawRRect(RRect.fromLTRBAndCorners(-2.1, -2.4, 2.1, 3, topLeft: const Radius.circular(1.5), topRight: const Radius.circular(1.5)), Paint()..color = mische(_stoff[(wuerfel(i + 7) * 7).floor()], _nacht, dunkel * 0.75));
    if (wuerfel(i + 5) > 0.6) c.drawRect(const Rect.fromLTRB(-1.4, -2.7, 1.4, -1.8), Paint()..color = mische(_stoff[(wuerfel(i + 19) * 7).floor()], _nacht, dunkel * 0.6));
    if (wuerfel(i + 60) > 0.62) c.drawRRect(RRect.fromLTRBR(-2, -5.6, 2, -1.8, const Radius.circular(1.6)), Paint()..color = haar);
    c
      ..drawCircle(const Offset(0, -4), 1.75, Paint()..color = haut)
      ..drawArc(const Rect.fromLTRB(-1.9, -6.1, 1.9, -2.3), math.pi, math.pi, true, Paint()..color = haar);
    if (wuerfel(i + 60) > 0.86) c.drawCircle(const Offset(0, -6.3), 0.9, Paint()..color = haar);
    // Dicke Backen: Da will etwas heraus.
    if (rot > 0) {
      for (final x in const [-1.5, 1.5]) {
        c.drawCircle(Offset(x, -3.2), 0.7 + 0.35 * rot, Paint()..color = haut);
      }
    }
    final auge = Paint()..color = const Color(0xFF1A141C).withValues(alpha: 1 - dunkel * 0.6), zu = !dran && (t * 0.31 + wuerfel(i + 9)) % 1 < 0.03;
    for (final x in const [-0.7, 0.7]) {
      if (froh) {
        c.drawArc(Rect.fromCenter(center: Offset(x, -3.7), width: 0.9, height: 0.9), math.pi, math.pi, false, strich(auge.color, 0.24));
      } else if (dran) {
        c
          ..drawCircle(Offset(x, -3.9), 0.52, Paint()..color = Colors.white)
          ..drawCircle(Offset(x, -3.8), 0.26, auge);
      } else if (!zu) {
        c.drawCircle(Offset(x, -3.8), 0.26, auge);
      }
    }
    // Der Mund ist zu. Bei allen.
    c
      ..drawLine(Offset(-0.45, dran ? -2.9 : -3), Offset(0.45, dran ? -2.9 : -3), strich(auge.color, 0.2))
      ..restore();
  }

  /// Eine Minute vor elf, und der Sekundenzeiger läuft.
  static void _uhr(Canvas c, Offset o, double r, double t) {
    c
      ..drawCircle(o, r, Paint()..color = const Color(0xFFD7AE5C))
      ..drawCircle(o, r * 0.88, Paint()..color = const Color(0xFFF7F0DF));
    Offset zu(double teil, double weit) => o + Offset(math.sin(teil * 2 * math.pi), -math.cos(teil * 2 * math.pi)) * r * weit;
    for (var i = 0; i < 12; i++) {
      c.drawLine(zu(i / 12, 0.68), zu(i / 12, 0.8), strich(const Color(0xFF2A2024), r * (i % 3 == 0 ? 0.07 : 0.035)));
    }
    c
      ..drawLine(o, zu(10.98 / 12, 0.42), strich(const Color(0xFF2A2024), r * 0.1))
      ..drawLine(o, zu(59.1 / 60, 0.66), strich(const Color(0xFF2A2024), r * 0.07))
      ..drawLine(zu((t.floor() % 60) / 60, -0.14), zu((t.floor() % 60) / 60, 0.7), strich(_rot, r * 0.035))
      ..drawCircle(o, r * 0.07, Paint()..color = _rot);
  }

  // ------------------------------------------------------------------ Acht Blätter, reihum

  void _achtBlaetter(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = Offset(b.breit * 0.5, schmal ? -33.0 : -28.0), rx = schmal ? 18.0 : 45.0, ry = schmal ? 27.0 : 16.5, n = a.mal, f = a.fertigHer(_blaetter);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF3B2A2C));
    for (var i = -2; i < 30; i++) {
      c.drawLine(Offset(-1, -b.hoch + i * 5.0), Offset(b.breit + 1, -b.hoch + i * 5.0), strich(const Color(0xFF2E2023), 0.5));
    }
    // Der runde Teppich in der Mitte, und Licht darauf.
    c
      ..drawOval(Rect.fromCenter(center: m, width: rx * 2 + 30, height: ry * 2 + 30), Paint()..color = const Color(0xFF6E3A44))
      ..drawOval(Rect.fromCenter(center: m, width: rx * 2 + 26, height: ry * 2 + 26), strich(const Color(0xFFD7AE5C), 0.7))
      ..drawOval(Rect.fromCenter(center: m, width: rx * 2 - 16, height: ry * 2 - 10), strich(const Color(0x66D7AE5C), 0.5));
    schein(c, m, schmal ? 44 : 60, const Color(0xFFFFE0A0), 0.36);
    // Der Faden, der alle verbindet, kommt zuletzt.
    final faden = f < 0 ? 0.0 : sanft(f, 0.5, 2.2);
    for (var i = 0; i < 8; i++) {
      final w = -math.pi / 2 + (i + 0.5) * math.pi / 4, r = Offset(math.cos(w), math.sin(w)), o = m + Offset(r.dx * rx, r.dy * ry), aussen = o + Offset(r.dx * (schmal ? 9 : 12), r.dy * 12.6 + (r.dy > 0 ? 0 : 0));
      // Oben sitzt, wer vorliest. Von oben sieht man Schultern und Scheitel.
      final k = i * 11 + 2, atmet = 0.3 * math.sin(t * 1.3 + i);
      c
        ..save()
        ..translate(aussen.dx, aussen.dy)
        ..rotate(w - math.pi / 2)
        ..drawOval(Rect.fromCenter(center: const Offset(0, 0.6), width: 12.4 + atmet, height: 5.6), Paint()..color = _stoff[(wuerfel(k) * 7).floor()])
        ..drawLine(const Offset(-4.8, -0.4), const Offset(-3, -5), strich(_stoff[(wuerfel(k) * 7).floor()], 2))
        ..drawLine(const Offset(4.8, -0.4), const Offset(3, -5), strich(_stoff[(wuerfel(k) * 7).floor()], 2))
        ..drawCircle(const Offset(-2.8, -5.6), 1, Paint()..color = _haut[i % 4])
        ..drawCircle(const Offset(2.8, -5.6), 1, Paint()..color = _haut[i % 4])
        ..drawCircle(Offset(0, -0.4 - 0.4 * faden), 2.9, Paint()..color = _haar[(wuerfel(k + 3) * 5).floor()])
        ..restore();
    }
    for (var i = 0; i < 8; i++) {
      final w = -math.pi / 2 + (i + 0.5) * math.pi / 4, r = Offset(math.cos(w), math.sin(w)), o = m + Offset(r.dx * rx, r.dy * ry) - r * 1.6, dran = i % 4, da = dran < n ? (dran == n - 1 ? sanft(a.seit, 0, 0.42) : 1.0) : 0.0, wo = 0.1 * math.sin(i * 2.4);
      final halb = Offset.lerp(m + Offset(r.dx * rx * 0.16, r.dy * ry * 0.2), o, da)!;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(wo);
      _haelfte(c, i, links: true);
      c.restore();
      c
        ..save()
        ..translate(halb.dx, halb.dy)
        ..rotate(wo + (1 - da) * (0.7 + i * 0.9));
      _haelfte(c, i, links: false);
      c.restore();
      if (dran == n - 1 && a.seit > 0.36) schein(c, o, 11, const Color(0xFFFFF0B8), 0.7 * (1 - sanft(a.seit, 0.36, 1.1)));
    }
    if (faden > 0) {
      final p = Path();
      for (var i = 0; i <= (faden * 64).floor(); i++) {
        final w = -math.pi / 2 + math.pi / 8 + i * math.pi / 32, q = Offset(m.dx + math.cos(w) * (rx - 0.6) + 0.7 * math.sin(i * 1.3), m.dy + math.sin(w) * (ry - 0.6) + 0.7 * math.cos(i * 1.1));
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      c.drawPath(p, strich(HaelfteMaler.rot, 0.7));
    }
  }

  /// Ein halbes Blatt, gerissen in der Mitte. Beide Hälften passen nur zueinander.
  static void _haelfte(Canvas c, int nummer, {required bool links}) {
    const b = 5.6, h = 5.8;
    double riss(int k) => 0.75 * (wuerfel(nummer * 13 + k) - 0.5) * 2;
    final p = Path(), s = links ? -1.0 : 1.0;
    p.moveTo(s * b, -h);
    for (var k = 0; k <= 8; k++) {
      p.lineTo(riss(k) + s * 0.12, -h + k * h / 4);
    }
    p
      ..lineTo(s * b, h)
      ..close();
    c
      ..drawPath(p.shift(const Offset(0.5, 0.7)), Paint()..color = const Color(0x4D000000))
      ..drawPath(p, Paint()..color = const Color(0xFFF7EFDC));
    final tinte = strich(const [Color(0xFF3A3F6E), Color(0xFF5A3A2C), Color(0xFF2F5A4A), Color(0xFF6A2F44)][nummer % 4], 0.42);
    for (var z = 0; z < 5; z++) {
      final y = -h + 1.9 + z * 2.05, k = ((y + h) / (h / 4)).round(), ende = b - 0.9 - (links ? 0 : 2.4 * wuerfel(nummer * 5 + z));
      final q = Path()..moveTo(links ? -ende : riss(k) + 0.3, y);
      final von = links ? -ende : riss(k) + 0.3, bis = links ? riss(k) - 0.3 : ende;
      for (var x = von; x < bis; x += 0.4) {
        q.lineTo(x, y + 0.22 * math.sin(x * 5 + z));
      }
      c.drawPath(q, tinte);
    }
  }

  // ------------------------------------------------------------------ Studio, Regie, Scheibe

  static const _scheibe = 104.0;

  void _bisZurScheibe(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.anteil(_gang), atem = a.i == _lampe ? a.weit : 0.0, nah = a.i == _lampe ? sanft(a.her(_lampe), 0, 1.6) : 0.0, g = (schmal ? 1.08 : 1.26) + (schmal ? 0.22 : 0.12) * nah + (schmal ? 0.1 : 0.05) * atem;
    // Zum Schluss steht die Scheibe in der Mitte.
    final du = 82 * u, m = b.breit * 0.5, blick = du + (schmal ? 6 : 10) + (_scheibe - (schmal ? 12 : 9) - du - (schmal ? 6 : 10)) * math.max(nah, sanft(u, 0.75, 1) * 0.6);
    c
      ..save()
      ..translate(m, 1 + 5 * nah)
      ..scale(g)
      ..translate(-blick, 0);
    final l0 = blick - m / g - 4, r0 = blick + m / g + 4, oben = -b.hoch / g - 6;
    // Das Studio: Stoff an den Wänden, ein Flügel, ein Mikrofon ohne jemanden davor.
    c.drawRect(Rect.fromLTRB(l0, oben, 46, 1), Paint()..color = const Color(0xFF5C3540));
    for (var x = -60.0; x < 46; x += 7) {
      c.drawRect(Rect.fromLTRB(x, oben, x + 3.4, 0), Paint()..color = const Color(0x24FFD9A0));
    }
    c.drawRect(Rect.fromLTRB(l0, -3, 46, 1), Paint()..color = const Color(0xFF3A2228));
    if (l0 < 30) {
      schein(c, const Offset(4, -40), 40, const Color(0xFFFFE0A0), 0.35);
      _fluegel(c, const Offset(16, 0.6));
      c
        ..drawLine(const Offset(-14, 0.6), const Offset(-14, -20), strich(const Color(0xFF17131A), 0.7))
        ..drawLine(const Offset(-17, 0.6), const Offset(-11, 0.6), strich(const Color(0xFF17131A), 0.9))
        ..drawRRect(RRect.fromLTRBR(-15.6, -25, -12.4, -19.4, const Radius.circular(1.5)), Paint()..color = const Color(0xFFB9C1C9));
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(-15.4, -24 + i * 1.2), Offset(-12.6, -24 + i * 1.2), strich(const Color(0xFF4A5260), 0.3));
      }
    }
    // Die Regie: dunkler, und überall leuchtet etwas Kleines.
    c.drawRect(Rect.fromLTRB(46, oben, r0 + 2, 1), Paint()..color = const Color(0xFF2F3444));
    for (var i = 0; i < 90; i++) {
      final x = 50 + (i % 18) * 5.4, y = -6 - (i ~/ 18) * 11.0;
      if (x > _scheibe - 20) continue;
      c.drawCircle(Offset(x, y), 0.4, Paint()..color = const Color(0x66161A24));
    }
    c.drawRect(Rect.fromLTRB(46, -3, r0 + 2, 1), Paint()..color = const Color(0xFF1E222E));
    // Türrahmen zwischen beiden.
    c
      ..drawRect(Rect.fromLTRB(43.6, oben, 47.4, 1), Paint()..color = _holz)
      ..drawRect(const Rect.fromLTRB(42.6, -37, 48.4, -33.6), Paint()..color = const Color(0xFFF1E6D2));
    schreibe(c, l.ankunft_g11_regie, const Offset(45.5, -35.3), gross: 1.9, farbe: const Color(0xFF2A2024), stil: _titel, breite: 6);
    if (r0 > 50 && l0 < 100) {
      // Das Regal mit Bändern, darunter das Pult, an dem Hedda sitzt und horcht.
      for (var i = 0; i < 12; i++) {
        c.drawRect(Rect.fromLTRB(53 + i * 2, -46.0 - 1.4 * wuerfel(i), 54.7 + i * 2, -38), Paint()..color = const [Color(0xFF7A3B48), Color(0xFF3F5E78), Color(0xFF8A7A4C), Color(0xFF4E6A5A)][(wuerfel(i * 3) * 4).floor()]);
      }
      c.drawRect(const Rect.fromLTRB(52, -38, 78, -37), Paint()..color = _holz);
      _pult(c, 62, t);
      Leute.milo.sitze(c, const Offset(52.4, 0.8), zeit: t, licht: 0.85, sitz: 5, nickt: 0.2, hand: Offset(5.4, -13.6 + 0.3 * math.sin(t * 7)), inDerAnderen: (c) => c.drawRect(const Rect.fromLTRB(-1, -1.4, 3.4, 1.2), Paint()..color = const Color(0xFFF7F0DF)));
      c
        ..drawRect(const Rect.fromLTRB(49.6, -4.2, 55.4, -2), Paint()..color = const Color(0xFFD7AE5C))
        ..drawRect(const Rect.fromLTRB(49.8, -2, 55.2, 0.8), Paint()..color = const Color(0xFF3F6B8A));
    }
    // Die Scheibe. Dahinter ein kleines Licht und jemand, der nicht herübersieht.
    final glas = Rect.fromLTRB(_scheibe - 21, -33, _scheibe + 9, -9);
    if (r0 > glas.left - 4) {
      c
        ..drawRect(glas.inflate(2), Paint()..color = _holz)
        ..drawRect(glas.inflate(0.8), Paint()..color = const Color(0xFF4E3226))
        ..save()
        ..clipRect(glas);
      verlauf(c, glas, const [Color(0xFF1B2238), Color(0xFF2C2A40)]);
      final her = a.i == _lampe ? a.her(_lampe) : -1.0, licht = 0.16 + 0.75 * stoss(her - 0.5, 1.1);
      schein(c, Offset(_scheibe - 12, -20), 16, const Color(0xFFFFD489), 0.12 + 0.3 * stoss(her - 0.5, 1.1));
      Leute.marcy.sitze(c, Offset(_scheibe - 1, 1.6), zeit: t, links: true, sitz: 8, licht: licht, nickt: 0.12, hand: const Offset(7, -17.4), andere: const Offset(6.4, -16.6), amKopf: (c) {
        c
          ..drawArc(const Rect.fromLTRB(-3.2, -3.4, 3, 3), math.pi * 1.1, math.pi * 0.8, false, strich(const Color(0xFF17131A), 0.8))
          ..drawOval(const Rect.fromLTRB(-1.6, -0.8, 1, 2.2), Paint()..color = const Color(0xFF17131A));
      });
      c
        ..drawRect(Rect.fromLTRB(glas.left, -12.4, glas.right, -9), Paint()..color = const Color(0xFF3A2C34))
        ..drawLine(Offset(_scheibe - 11.4, -12), Offset(_scheibe - 11.4, -18), strich(const Color(0xFF8C98A2), 0.6))
        ..drawLine(Offset(_scheibe - 11.4, -18), Offset(_scheibe - 9, -20), strich(const Color(0xFF8C98A2), 0.6))
        ..drawRRect(RRect.fromLTRBR(_scheibe - 10.4, -22.6, _scheibe - 7.6, -18.6, const Radius.circular(1.3)), Paint()..color = const Color(0xFF6E7A86))
        // Spiegelung.
        ..drawPath(Path()..moveTo(glas.left + 3, glas.top)..lineTo(glas.left + 9, glas.top)..lineTo(glas.left - 3, glas.bottom)..lineTo(glas.left - 9, glas.bottom)..close(), Paint()..color = const Color(0x14FFFFFF))
        ..drawPath(Path()..moveTo(glas.left + 26, glas.top)..lineTo(glas.left + 28.4, glas.top)..lineTo(glas.left + 16.4, glas.bottom)..lineTo(glas.left + 14, glas.bottom)..close(), Paint()..color = const Color(0x14FFFFFF))
        ..restore();
      _rotlicht(c, Offset(glas.center.dx, -39.4), t);
      _uhr(c, schmal ? Offset(glas.center.dx - 9, -50) : Offset(glas.right + 8.6, -27), 4.6, t);
    }
    c.drawRect(Rect.fromLTRB(l0, 0, r0 + 2, b.tief + 20), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: const [Color(0xFF5A4048), Color(0xFF241A22), Color(0xFF130E14)], stops: const [0, 0.35, 1]).createShader(Rect.fromLTRB(l0, 0, r0, b.tief + 1)));
    // Vor der Scheibe bleibst du stehen, und dann hält einer mehr den Atem an.
    c
      ..save()
      ..translate(du - (schmal ? 2 : 0), 3);
    _du.male(c, weg: du, tempo: a.i == _gang ? a.tempo : 0, licht: 0.92, zeit: atem > 0.02 && atem < 1 ? 0 : t, nickt: a.i == _lampe ? -0.12 - 0.05 * atem : 0.02);
    c
      ..restore()
      ..restore();
    if (atem > 0) {
      // Es wird still und dunkel um die Lampe.
      final o = Offset(m + (_scheibe - 6 - blick) * g, -39.4 * g + 6);
      c.drawRect(
        Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1),
        Paint()..shader = RadialGradient(colors: [const Color(0x000C0A10), const Color(0xFF0C0A10).withValues(alpha: 0.62 * atem)], stops: const [0.1, 0.9]).createShader(Rect.fromCircle(center: o, radius: 60 + 4 * math.sin(t * 5.2))),
      );
    }
  }

  /// Die Lampe, die noch aus ist.
  void _rotlicht(Canvas c, Offset o, double t) {
    c
      ..drawRRect(RRect.fromLTRBR(o.dx - 10.4, o.dy - 3.4, o.dx + 10.4, o.dy + 3.4, const Radius.circular(1)), Paint()..color = const Color(0xFF17131A))
      ..drawRRect(RRect.fromLTRBR(o.dx - 9.6, o.dy - 2.6, o.dx + 9.6, o.dy + 2.6, const Radius.circular(0.7)), Paint()..color = const Color(0xFF4A1C22))
      ..drawPath(Path()..moveTo(o.dx - 7.6, o.dy - 2.6)..lineTo(o.dx - 5, o.dy - 2.6)..lineTo(o.dx - 7.4, o.dy + 2.6)..lineTo(o.dx - 9.6, o.dy + 2.6)..close(), Paint()..color = const Color(0x1FFFFFFF));
    schreibe(c, l.ankunft_g11_sendung.toUpperCase(), o, gross: 3.6, farbe: const Color(0xFF9A5A58), stil: _titel, breite: 19);
  }

  static void _fluegel(Canvas c, Offset o) {
    const schwarz = Color(0xFF1C1820);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(Path()..moveTo(-9, -13)..lineTo(-9, -17)..lineTo(-4, -17.4)..lineTo(16, -17.4)..quadraticBezierTo(17, -13, 14, -12)..lineTo(-6, -12)..close(), Paint()..color = schwarz)
      ..drawPath(Path()..moveTo(-3, -17.4)..lineTo(16, -32)..lineTo(17, -31)..lineTo(16, -17.4)..close(), Paint()..color = const Color(0xFF2B2530))
      ..drawLine(const Offset(9, -17.4), const Offset(12, -28), strich(const Color(0xFFD7AE5C), 0.5))
      ..drawRect(const Rect.fromLTRB(-10.4, -14.6, -6, -13.4), Paint()..color = const Color(0xFFF7F0DF));
    for (final x in const [-7.0, 2.0, 13.0]) {
      c.drawLine(Offset(x, -12), Offset(x, 0), strich(schwarz, 1.4));
    }
    c.restore();
  }

  /// Das Regiepult von der Seite, mit kleinen Lampen und einem Zeiger, der noch nichts zu tun hat.
  static void _pult(Canvas c, double x, double t) {
    c
      ..drawPath(Path()..moveTo(x, -12)..lineTo(x + 15, -17)..lineTo(x + 18, -17)..lineTo(x + 18, 0.8)..lineTo(x + 3, 0.8)..lineTo(x + 3, -10.6)..lineTo(x, -10.6)..close(), Paint()..color = const Color(0xFF6E7884))
      ..drawPath(Path()..moveTo(x + 3, -10.6)..lineTo(x + 18, -14)..lineTo(x + 18, 0.8)..lineTo(x + 3, 0.8)..close(), Paint()..color = const Color(0xFF4A525E))
      ..drawRect(Rect.fromLTRB(x + 14, -26, x + 18, -17), Paint()..color = const Color(0xFF6E7884));
    for (var i = 0; i < 6; i++) {
      final o = Offset(x + 1.6 + i * 2.2, -12.9 - i * 0.74), an = math.sin(t * 2.4 + i * 1.7) > 0;
      c.drawCircle(o, 0.55, Paint()..color = an ? const [Color(0xFF8CE08A), Color(0xFFFFD35C), Color(0xFF8EC3DC)][i % 3] : const Color(0xFF2B3038));
    }
    for (var i = 0; i < 2; i++) {
      final o = Offset(x + 16, -23.6 + i * 4.2);
      c
        ..drawCircle(o, 1.5, Paint()..color = const Color(0xFFFFE9B8))
        ..drawLine(o + const Offset(0, 0.8), o + Offset(-0.9 + 0.2 * math.sin(t * 9 + i), -0.7), strich(_rot, 0.3));
    }
  }
}
