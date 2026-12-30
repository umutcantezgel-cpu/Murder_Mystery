import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'winter.dart';

/// Ein Teller mehr: eine himmelblaue Karte, dreimal „ganz recht“, ein Paar Handschuhe, das man vergessen haben will, und
/// ein Treppenhaus, das nach Lorbeer riecht.
class AnkunftEinTeller extends Ankunftsbild {
  AnkunftEinTeller(super.look);

  static const _heben = 0, _stellen = 1, _recht = 2, _gehen = 3;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_buero', 'atmo_altstadt_schnee', 'atmo_haus'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: 0,
      nach: 2.6,
      tat: Tat.tippen((l) => l.ankunft_g8_heben, Icons.coffee_outlined, mal: 1, ab: 1.4, klang: (_) => Klang.instanz.spiele('karte', varianten: 3, laut: 0.7, nach: const Duration(milliseconds: 250))),
    ),
    Augenblick(
      nach: 1.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g8_stellen, Icons.coffee_outlined, mal: 1, ab: 0.2, klang: (_) => Klang.instanz.spiele('ding_tasse', laut: 0.7, nach: const Duration(milliseconds: 520))),
    ),
    Augenblick(
      zeile: 1,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g8_recht, Icons.chat_bubble_outline_rounded, mal: 3, pause: 1, ab: 1, klang: (n) {
        Klang.instanz.spiele('stift', varianten: 4, laut: 0.3 + 0.2 * n);
        if (n < 3) return;
        Klang.instanz
          ..spiele('scheppern', laut: 0.6, nach: const Duration(milliseconds: 160))
          ..spiele('vogel_taube', laut: 0.7, nach: const Duration(milliseconds: 260));
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 1.6,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g8_gehen, Icons.directions_walk_rounded, dauer: 8, ab: 0.6, klang: (_) => Klang.instanz.spiele('schritt_schnee', varianten: 5, laut: 0.55, spuerbar: false)),
    ),
    Augenblick(
      zeile: 3,
      nach: 2.8,
      tat: Tat.halten((l) => l.ankunft_g8_hinauf, Icons.stairs_outlined, dauer: 5.5, ab: 0.6, klang: (n) {
        if (n % 2 == 0) Klang.instanz.spiele('schritt_holz', varianten: 5, laut: 0.45, spuerbar: false);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _duDrin = Fussgaenger(look, karton: false, schal: false);
  static const _rosa = Color(0xFFD6437F), _himmel = Color(0xFFA9D6EA);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 64), schmal = s.width < s.height;
    switch (a.i) {
      case _heben || _stellen || _recht:
        _amTisch(c, b, a, schmal);
      case _gehen:
        _durchDieStadt(c, b, a, schmal);
      default:
        _hinauf(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Dreimal ganz recht

  void _amTisch(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, m = b.breit * 0.5, g = schmal ? 1.12 : 1.4;
    // Beim Anheben klebt die Karte an der Tasse, dann liest man sie, dann steht die Tasse wieder darauf.
    final hoch = a.i == _heben ? (a.mal > 0 ? sanft(a.seit, 0, 0.35) : 0.0) : a.i == _stellen ? (a.mal > 0 ? 1 - sanft(a.seit, 0.3, 0.6) : 1.0) : 0.0;
    final liest = a.i == _heben ? (a.mal > 0 ? sanft(a.seit, 0.35, 0.8) : 0.0) : a.i == _stellen ? (a.mal > 0 ? 1 - sanft(a.seit, 0, 0.32) : 1.0) : 0.0;
    final nickt = a.i == _stellen && a.mal > 0 ? 0.16 * stoss(a.seit - 0.6, 0.35) + 0.16 * stoss(a.seit - 1, 0.35) : 0.0;
    final laut = a.i == _recht ? a.mal : 0, knall = laut == 3 ? a.seit : -1.0, bebt = knall >= 0 ? math.exp(-knall * 3) : 0.0;
    heran(c, m, g, () {
      c
        ..save()
        ..translate(bebt * 0.8 * math.sin(t * 60), bebt * 0.5 * math.cos(t * 47));
      Haus.buero(c, b, m, hell: 0.5);
      final fx = m + (schmal ? 13 : 16), f = Rect.fromLTRB(fx - 8, -43, fx + 8, -24);
      Haus.fenster(c, f, (c, r) => Haus.daecher(c, r, nacht: 1, weiss: true, zeit: t));
      // Auf dem Fensterbrett schläft eine Taube. Bis eben.
      _taube(c, Offset(fx - 3, -25.4), knall, t);
      Haus.kalender(c, Offset(m - (schmal ? 15 : 24), -34), '22', hell: 0.85);
      final lx = m - (schmal ? 1 : 3), pendelt = knall >= 0 ? 0.2 * math.exp(-knall * 0.9) * math.sin(knall * 5) : 0.0;
      c
        ..save()
        ..translate(lx, -b.hoch)
        ..rotate(pendelt)
        ..translate(-lx, b.hoch);
      Haus.lampe(c, b, lx, -b.hoch * 0.72 / g, an: 0.85);
      c.restore();
      _gummibaum(c, Offset(m + (schmal ? 20 : 32), 0.6), knall);
      Haus.stuhl(c, m - 13);
      final x = m - 13.4, tasse = Offset(m - 4.4, -11.6 - 7 * hoch);
      final sagt = a.i == _recht && a.seit < 0.8 ? 1.0 : 0.0;
      c
        ..save()
        ..translate(x, 0.6);
      _duDrin.sitze(
        c,
        licht: 1,
        zeit: t,
        nickt: a.i == _recht ? 0.04 - 0.1 * laut / 3 * sagt : 0.1 * (1 - hoch) + nickt,
        beugt: laut == 3 ? -0.1 * (1 - sanft(knall, 1, 1.6)) : 0.03,
        hand: a.i == _recht ? (laut == 3 && knall < 1.4 ? const Offset(4.4, -22) : const Offset(6.4, -16.4)) : Offset(tasse.dx - x - 1.4, tasse.dy - 0.6 - 4.5 - 1.6),
        andere: const Offset(6, -16.4),
      );
      c.restore();
      Haus.tischchen(c, m - 8, m + 14);
      // Papier, Stifte, Karte und Tasse. Beim dritten Mal hüpft alles.
      final huepft = knall >= 0 ? 3.4 * stoss(knall - 0.05, 0.4) : 0.0;
      c
        ..drawRect(Rect.fromLTRB(m + 3, -12.4 - huepft * 0.5, m + 9.6, -11.6 - huepft * 0.5), Paint()..color = const Color(0xFFE8DCC2))
        ..drawRect(Rect.fromLTRB(m + 3.6, -13 - huepft * 0.8, m + 9, -12.4 - huepft * 0.8), Paint()..color = const Color(0xFF33475F))
        ..drawRRect(RRect.fromLTRBR(m + 10.8, -14.6 - huepft, m + 12.8, -11.6 - huepft, const Radius.circular(0.4)), Paint()..color = const Color(0xFF4F7A6A));
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(m + 11.2 + i * 0.5, -14.4 - huepft), Offset(m + 10.6 + i * 1.1, -17.4 - huepft * (1 + 0.4 * i)), strich(const [Color(0xFFC79A3C), Color(0xFFB5533C), Color(0xFF3F6B8A)][i], 0.45));
      }
      if (liest < 0.02) c.drawRect(Rect.fromLTRB(tasse.dx - 2.8, tasse.dy - 0.35 - huepft * 0.4, tasse.dx + 3, tasse.dy - huepft * 0.4), Paint()..color = _himmel);
      Haus.tasse(c, tasse - Offset(0, 0.35 + huepft * 0.6), _rosa, g: 1.2, dampf: 0.7, zeit: t);
      if (a.i == _recht && laut > 0) {
        final spitze = Offset(m - 10.4, -23);
        blase(c, spitze, laut == 3 ? l.ankunft_g8_laut : l.ankunft_g8_leise, sanft(a.seit, 0, 0.18) * (1 - sanft(a.seit, 1.9, 2.1)), gross: const [0.0, 2.1, 2.9, 4.6][laut] * (laut == 3 && schmal ? 0.82 : 1));
      }
      c.restore();
    });
    if (liest > 0) {
      c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, b.tief + 1), Paint()..color = const Color(0xFF120E16).withValues(alpha: 0.5 * liest));
      _karte(c, Offset.lerp(Offset(m - 6, -22), Offset(m, -30), liest)!, 0.1 + 0.9 * liest * (schmal ? 1.05 : 1.15), t);
    }
  }

  /// Himmelblau, in der Schrift von Marlies, mit einem Rand von der Tasse.
  void _karte(Canvas c, Offset o, double g, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.05 + 0.012 * math.sin(t * 1.5))
      ..scale(g)
      ..drawRect(const Rect.fromLTRB(-23, -13, 25, 16), Paint()..color = const Color(0x40000000))
      ..drawRect(const Rect.fromLTRB(-24, -14.5, 24, 14.5), Paint()..color = _himmel)
      ..drawRect(const Rect.fromLTRB(-24, -14.5, 24, -13.7), Paint()..color = const Color(0xFFC9E8F4))
      ..drawCircle(const Offset(13.4, 5.6), 6.4, strich(const Color(0x4D7A4A2A), 0.9))
      ..drawArc(Rect.fromCircle(center: const Offset(13.8, 5.2), radius: 6.6), 0.4, 2.4, false, strich(const Color(0x667A4A2A), 0.5));
    schreibe(c, zitat(0), const Offset(-1, -1), gross: 6, farbe: const Color(0xFF22406E), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1.15), breite: 42);
    c.restore();
  }

  static void _taube(Canvas c, Offset o, double knall, double t) {
    final weg = knall < 0.2 ? 0.0 : sanft(knall, 0.2, 1.3), p = o + Offset(26 * weg, -20 * weg - 4 * math.sin(weg * math.pi));
    if (weg >= 1) return;
    const f = Color(0xFF8E9AB2);
    c
      ..save()
      ..translate(p.dx, p.dy)
      ..scale(1.05);
    if (weg == 0) {
      final atmet = 0.1 * math.sin(t * 2);
      c
        ..drawOval(Rect.fromLTRB(-2.4, -2.8 - atmet, 2, 0), Paint()..color = f)
        ..drawCircle(Offset(1.6, knall >= 0 ? -3.8 : -2.6), 1, Paint()..color = const Color(0xFF6E7C98))
        ..drawPath(Path()..moveTo(-2, -1.6)..lineTo(-4.2, -0.4)..lineTo(-1.6, -0.4)..close(), Paint()..color = const Color(0xFF6E7C98));
    } else {
      final schlag = math.sin(knall * 34);
      c
        ..drawOval(const Rect.fromLTRB(-2.4, -2.4, 2, -0.2), Paint()..color = f)
        ..drawCircle(const Offset(2.2, -2.2), 1, Paint()..color = const Color(0xFF6E7C98))
        ..drawPath(Path()..moveTo(-1.2, -1.8)..lineTo(-2.4, -1.8 - 4.4 * schlag)..lineTo(1, -1.6)..close(), Paint()..color = const Color(0xFFAEB8CC));
    }
    c.restore();
  }

  /// Der Gummibaum, den alle Kommissar nennen. Er verliert vor Schreck ein Blatt.
  static void _gummibaum(Canvas c, Offset o, double knall) {
    c.drawLine(o + const Offset(0, -7), o + const Offset(0.6, -26), strich(const Color(0xFF6A4A34), 0.8));
    void blatt(Offset p, double w, double g) {
      c
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(w)
        ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(g * 0.5, -g * 0.34, g, 0)..quadraticBezierTo(g * 0.5, g * 0.34, 0, 0)..close(), Paint()..color = const Color(0xFF2F6A4C))
        ..drawLine(Offset.zero, Offset(g * 0.9, 0), strich(const Color(0xFF4E8A66), 0.25))
        ..restore();
    }

    final zittert = knall >= 0 ? 0.12 * math.exp(-knall * 2) * math.sin(knall * 30) : 0.0;
    for (var i = 0; i < 9; i++) {
      if (i == 4 && knall > 0.5) continue;
      blatt(o + Offset(0.06 * i, -10 - i * 1.9), (i.isEven ? -0.5 : math.pi + 0.5) + zittert + 0.06 * i * (i.isEven ? -1 : 1), 8.4 - i * 0.3);
    }
    if (knall > 0.5) {
      final w = sanft(knall, 0.5, 1.9);
      blatt(o + Offset(-5 + 2.4 * math.sin(w * 7), -18 + 18.6 * w), 0.3 + math.sin(w * 7) * 0.5 * (1 - w), 7.2);
    }
    c
      ..drawPath(Path()..moveTo(o.dx - 4.4, o.dy - 7.4)..lineTo(o.dx + 4.4, o.dy - 7.4)..lineTo(o.dx + 3.2, o.dy)..lineTo(o.dx - 3.2, o.dy)..close(), Paint()..color = const Color(0xFFB5633C))
      ..drawRect(Rect.fromLTRB(o.dx - 5, o.dy - 8.6, o.dx + 5, o.dy - 6.8), Paint()..color = const Color(0xFFC9764A));
  }

  // ------------------------------------------------------------------ Nur schnell die Handschuhe holen

  void _durchDieStadt(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, weg = 150 * a.weit, m = b.breit * (schmal ? 0.42 : 0.4);
    Winter.himmel(c, b);
    // Zwanzig vor sechs, sagt der Kirchturm.
    final kx = m + 26 - weg * 0.22;
    c
      ..drawRect(Rect.fromLTRB(kx - 7, -62, kx + 7, 1), Paint()..color = const Color(0xFF2B3763))
      ..drawPath(Path()..moveTo(kx - 8.4, -62)..lineTo(kx, -84)..lineTo(kx + 8.4, -62)..close(), Paint()..color = const Color(0xFF8D9BC4))
      ..drawCircle(Offset(kx, -56), 4.6, Paint()..color = const Color(0xFFFFE9B8))
      ..drawLine(Offset(kx, -56), Offset(kx - 0.5, -53.6), strich(const Color(0xFF2A2024), 0.7))
      ..drawLine(Offset(kx, -56), Offset(kx - 3, -54.2), strich(const Color(0xFF2A2024), 0.5));
    Winter.zeile(c, b, weg * 0.4 + 120, hoch: 40, wand: const Color(0xFF29345A), licht: 0.5, saat: 11);
    c.drawRect(Rect.fromLTRB(-60, -40, b.breit + 60, 1), Paint()..color = const Color(0x4D3B4870));
    schnee(c, b, t, flocken: 60, wind: -5, tempo: 7);
    // Hinter jedem großen Fenster steht ein Baum, und alle sitzen schon.
    for (var i = -1; i < 7; i++) {
      final x = i * 44.0 - weg;
      if (x < -50 || x > b.breit + 10) continue;
      _haus(c, x, i, t);
    }
    Winter.boden(c, b, weg);
    for (var i = 0; i < 6; i++) {
      final x = 20 + i * 44 * 1.5 - weg;
      if (x > -30 && x < b.breit + 30) Winter.laterne(c, Offset(x, 0.8), zeit: t);
    }
    Winter.spuren(c, b, weg, -10, weg + m, 3);
    // Bloße Hände. Man haucht hinein, und dann denkt man an die Handschuhe.
    final g = a.tempo, haucht = g < 0.4 ? 1 - g / 0.4 : 0.0;
    c
      ..save()
      ..translate(m, 2.4);
    _du.male(
      c,
      weg: weg,
      tempo: 0.15 + 0.85 * g,
      licht: 0.72,
      zeit: t,
      nickt: 0.14 + 0.06 * haucht,
      hand: Offset(4.4 - haucht * 0.4, -15 - 4.6 * haucht + 0.3 * math.sin(t * 12)),
      andere: Offset(4.8 - haucht * 0.4, -14.6 - 4.6 * haucht + 0.3 * math.cos(t * 12)),
    );
    c.restore();
    for (var i = 0; i < 2; i++) {
      final w = (t * 0.55 + i * 0.5) % 1;
      c.drawCircle(Offset(m + 5 + 5 * w, -18.6 - 3 * w), 0.8 + 1.8 * w, Paint()..color = Colors.white.withValues(alpha: 0.34 * (1 - w)));
    }
    _gedanke(c, Offset(m + 3, -26), Offset(math.min(m + 22, b.breit - 15), schmal ? -46 : -43), sanft(a.weit, 0.32, 0.4), t, a.weit);
    schnee(c, b, t + 40, flocken: 36, wind: -9, tempo: 12);
  }

  /// Ein Haus am Heiligabend: unten ein großes Fenster mit Baum und Leuten, oben zwei kleine.
  static void _haus(Canvas c, double x, int i, double t) {
    final f = const [Color(0xFF4A3F62), Color(0xFF38506E), Color(0xFF5A4152), Color(0xFF3A5A5E)][i % 4];
    c
      ..drawRect(Rect.fromLTRB(x - 0.2, -35, x + 44, 1), Paint()..color = f)
      ..drawPath(Path()..moveTo(x, -36)..lineTo(x + 20.5, -51)..lineTo(x + 41, -36)..close(), Paint()..color = f)
      ..drawPath(Path()..moveTo(x - 2, -34.6)..lineTo(x + 20.5, -53)..lineTo(x + 43, -34.6)..lineTo(x + 40.4, -34.4)..lineTo(x + 20.5, -49.4)..lineTo(x + 0.6, -34.4)..close(), Paint()..color = Winter.weiss);
    for (final dx in const [8.0, 27.0]) {
      c
        ..drawRect(Rect.fromLTRB(x + dx, -33, x + dx + 6, -25.6), Paint()..color = mische(Winter.warm, f, wuerfel(i * 3 + dx) > 0.5 ? 0.75 : 0.05))
        ..drawRect(Rect.fromLTRB(x + dx + 2.8, -33, x + dx + 3.2, -25.6), Paint()..color = f)
        ..drawRect(Rect.fromLTRB(x + dx - 0.8, -25.6, x + dx + 6.8, -24.6), Paint()..color = Winter.weiss);
    }
    final r = Rect.fromLTRB(x + 4, -20, x + 27, -5);
    c
      ..drawRect(r.inflate(1), Paint()..color = const Color(0xFFE6D8B8))
      ..drawRect(r, Paint()..color = const Color(0xFFFFCF80))
      ..save()
      ..clipRect(r);
    // Der Baum mit Kerzen, davor die Köpfe der Leute am Tisch.
    final bx = r.left + 5;
    c.drawPath(Path()..moveTo(bx - 4.6, -5)..lineTo(bx, -18.6)..lineTo(bx + 4.6, -5)..close(), Paint()..color = const Color(0xFF3A6A4C));
    for (var k = 0; k < 7; k++) {
      final h = 1 - k / 7, y = -6.6 - k * 1.6, an = 0.7 + 0.3 * math.sin(t * 5 + k * 2 + i);
      c.drawCircle(Offset(bx + (k.isEven ? 1 : -1) * 3 * h * (0.4 + 0.5 * wuerfel(k + i)), y), 0.55, Paint()..color = const Color(0xFFFFF2B8).withValues(alpha: an));
    }
    const dunkel = Color(0xFF6A3A34);
    for (var k = 0; k < 2 + i % 2; k++) {
      final o = Offset(r.left + 12 + k * 4.4, -7.6 + 0.3 * math.sin(t * 2 + k * 2 + i));
      c
        ..drawCircle(o + const Offset(0, -2.6), 1.4, Paint()..color = dunkel)
        ..drawRRect(RRect.fromLTRBR(o.dx - 1.8, o.dy - 1.4, o.dx + 1.8, o.dy + 4, const Radius.circular(1.4)), Paint()..color = dunkel);
    }
    c
      ..drawRect(Rect.fromLTRB(r.left + 10, -6.4, r.right, -5), Paint()..color = const Color(0xFFF7EFDF))
      ..restore()
      ..drawRect(Rect.fromLTRB(r.center.dx - 0.4, r.top, r.center.dx + 0.4, r.bottom), Paint()..color = const Color(0xFFE6D8B8))
      ..drawRect(Rect.fromLTRB(r.left - 2, -4.4, r.right + 2, -3), Paint()..color = Winter.weiss)
      // Tür mit Kranz.
      ..drawRRect(RRect.fromLTRBAndCorners(x + 31, -16, x + 38, 0, topLeft: const Radius.circular(3.4), topRight: const Radius.circular(3.4)), Paint()..color = const Color(0xFF6A3B34))
      ..drawCircle(Offset(x + 34.5, -10.4), 1.7, strich(const Color(0xFF3F8A5E), 0.9))
      ..drawCircle(Offset(x + 34.5, -8.7), 0.5, Paint()..color = const Color(0xFFC0392B));
  }

  /// Woran man denkt: zwei Handschuhe auf einem Schreibtisch, gut sichtbar. Der eine winkt.
  static void _gedanke(Canvas c, Offset von, Offset o, double auf, double t, double weit) {
    if (auf <= 0) return;
    final w = Curves.easeOutBack.transform(auf), weiss = Paint()..color = const Color(0xFFF4EFE2);
    for (final (k, r) in const [(0.2, 0.8), (0.45, 1.3)]) {
      c.drawCircle(Offset.lerp(von, o + const Offset(-8, 7), k * 1.2)!, r * auf, weiss);
    }
    c
      ..save()
      ..translate(o.dx, o.dy + 0.5 * math.sin(t * 1.3))
      ..scale(w);
    for (final (x, y, r) in const [(-9.0, 1.0, 5.4), (-4.0, -4.4, 6.2), (4.0, -5.0, 6.4), (9.4, 0.4, 5.4), (4.0, 4.4, 6.0), (-4.0, 4.8, 5.8), (0.0, 0.0, 8.0)]) {
      c.drawCircle(Offset(x, y), r, weiss);
    }
    c.drawRect(const Rect.fromLTRB(-10, 4.4, 10, 5.8), Paint()..color = const Color(0xFF9A6540));
    for (final s in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(s * 3.6, 4.4)
        ..scale(s, 1)
        ..rotate(s > 0 && weit > 0.6 ? 0.2 * math.sin(t * 7) : 0.06)
        ..drawRRect(RRect.fromLTRBR(-2, -8.6, 2, -1.6, const Radius.circular(1.9)), Paint()..color = const Color(0xFF7A3B48))
        ..drawOval(const Rect.fromLTRB(1, -5.8, 3.4, -2.2), Paint()..color = const Color(0xFF7A3B48))
        ..drawRRect(RRect.fromLTRBR(-2.2, -2, 2.2, 0, const Radius.circular(0.6)), Paint()..color = const Color(0xFFEADFC6))
        ..restore();
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Es riecht nach Lorbeer

  static const _stufen = 13;

  void _hinauf(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, i = _gehen + 1, f = a.fertigHer(i), oben = _stufen * 5.0;
    // Bis zum Absatz sind es dreizehn Stufen, dann noch ein paar Schritte bis zur Matte.
    final x = -9 + (oben + 21) * a.weit, y = -3.0 * (x / 5).clamp(0, _stufen);
    // Das Bild steigt mit und rückt am Ende die Tür in die Mitte.
    final am = sanft(a.weit, 0.7, 1), z = schmal ? 1.0 : 1.2, blick = Offset(x + (schmal ? 3 : 8) + 5 * am, y - 12);
    heran(c, b.breit * 0.5, z, () {
      c.translate(b.breit * 0.5 - blick.dx, (schmal ? -8 : -10) - blick.dy);
      final sicht = Rect.fromLTRB(blick.dx - b.breit, blick.dy - b.hoch, blick.dx + b.breit, blick.dy + b.tief + 30);
      c.drawRect(sicht, Paint()..color = const Color(0xFF8A7A6E));
      // Kacheln laufen schräg mit hinauf.
      final band = Path()
        ..moveTo(sicht.left, 2)
        ..lineTo(sicht.left, -18)
        ..lineTo(0, -18)
        ..lineTo(oben, -3.0 * _stufen - 18)
        ..lineTo(sicht.right, -3.0 * _stufen - 18)
        ..lineTo(sicht.right, 2)
        ..close();
      c
        ..drawPath(band, Paint()..color = const Color(0xFF3F6A62))
        ..drawPath(Path()..moveTo(sicht.left, -18)..lineTo(0, -18)..lineTo(oben, -3.0 * _stufen - 18)..lineTo(sicht.right, -3.0 * _stufen - 18), strich(const Color(0xFF274A44), 1.2));
      // Das Treppenfenster mit Schnee, und unten Vale mit seiner Schleife.
      Haus.fenster(c, Rect.fromLTRB(oben * 0.4 - 7, -3.0 * _stufen - 24, oben * 0.4 + 7, -3.0 * _stufen - 2), (c, r) => Haus.daecher(c, r, nacht: 1, weiss: true, zeit: t));
      Haus.bueste(c, const Offset(-24, 0), hell: 0.6);
      final stein = Paint()..color = const Color(0xFFA6977E), kante = Paint()..color = const Color(0xFF7A6C58), p = Path()..moveTo(sicht.left, sicht.bottom)..lineTo(sicht.left, 0)..lineTo(0, 0);
      for (var k = 0; k < _stufen; k++) {
        p
          ..lineTo(k * 5.0, -3.0 * (k + 1))
          ..lineTo((k + 1) * 5.0, -3.0 * (k + 1));
      }
      p
        ..lineTo(sicht.right, -3.0 * _stufen)
        ..lineTo(sicht.right, sicht.bottom)
        ..close();
      c.drawPath(p, stein);
      verlauf(c, Rect.fromLTRB(sicht.left, 1, sicht.right, sicht.bottom), const [Color(0x00201A1E), Color(0xB3201A1E)]);
      for (var k = 0; k < _stufen; k++) {
        c.drawRect(Rect.fromLTRB(k * 5 - 0.5, -3.0 * (k + 1) - 0.1, (k + 1) * 5, -3.0 * (k + 1) + 0.7), kante);
      }
      c.drawRect(Rect.fromLTRB(oben, -3.0 * _stufen - 0.1, sicht.right, -3.0 * _stufen + 0.8), kante);
      Haus.gelaender(c, 0, _stufen);
      // Die Tür der Detektei. Dahinter ist jemand.
      final tx = oben + 24, ty = -3.0 * _stufen, da = sanft(a.weit, 0.55, 0.9);
      c.drawPath(Path()..moveTo(tx - 8, ty)..lineTo(tx + 8, ty)..lineTo(tx + 12, ty + 5)..lineTo(tx - 22, ty + 5)..close(), Paint()..color = const Color(0xFFFFD489).withValues(alpha: 0.3 * da));
      Haus.tuer(c, Offset(tx, ty), licht: 0.35 + 0.65 * da, schild: l.ankunft_g8_schild);
      final schatten = f >= 0 ? (f - 0.7) / 1.7 : -1.0;
      if (schatten > 0 && schatten < 1) {
        c
          ..save()
          ..clipRect(Rect.fromLTRB(tx - 5.6, ty - 31.4, tx + 5.6, ty - 14.4))
          ..drawOval(Rect.fromCenter(center: Offset(tx + 10 - 20 * schatten, ty - 20 - 0.6 * math.sin(f * 11)), width: 5, height: 6), Paint()..color = const Color(0x66583018))
          ..drawRRect(RRect.fromLTRBR(tx + 6 - 20 * schatten, ty - 17.4, tx + 14 - 20 * schatten, ty - 10, const Radius.circular(3)), Paint()..color = const Color(0x66583018))
          ..restore();
      }
      c.drawRRect(RRect.fromLTRBR(tx - 7, ty - 0.6, tx + 7, ty + 0.5, const Radius.circular(0.4)), Paint()..color = const Color(0xFF8A5A3A));
      // Der Duft kommt einem entgegen, mit ein paar Blättern darin.
      for (var k = 0; k < 3; k++) {
        final d = Path();
        for (var q = 0; q <= 24; q++) {
          final u = q / 24, px = tx - 8 - u * (40 + 10 * k), py = ty - 12 - 7 * k + u * u * 16 + 2 * math.sin(u * 9 - t * 1.7 + k);
          q == 0 ? d.moveTo(px, py) : d.lineTo(px, py);
        }
        c.drawPath(d, strich(const Color(0xFFCFE0A8).withValues(alpha: 0.2 + 0.05 * k), 1.1));
      }
      for (var k = 0; k < 6; k++) {
        final u = (t * 0.13 + k / 6) % 1, px = tx - 8 - u * (46 + 6 * (k % 3)), py = ty - 11 - 6.0 * (k % 3) + u * u * 16 + 2 * math.sin(u * 9 - t * 1.7 + k % 3), w = t * 1.4 + k * 2;
        c
          ..save()
          ..translate(px, py)
          ..rotate(w)
          ..drawPath(Path()..moveTo(-1.7, 0)..quadraticBezierTo(0, -1.1, 1.7, 0)..quadraticBezierTo(0, 1.1, -1.7, 0)..close(), Paint()..color = const Color(0xFF8DB35E).withValues(alpha: math.sin(u * math.pi)))
          ..restore();
      }
      final riecht = f >= 0 ? stoss(f - 0.2, 1.2) : 0.0;
      c
        ..save()
        ..translate(x, y + 0.4);
      _du.male(c, weg: x * 1.3, tempo: a.tempo * 0.9, licht: 0.7 + 0.3 * da, zeit: t, nickt: -0.06 - 0.12 * riecht, hand: a.weit < 0.95 && x > 0 && x < oben ? const Offset(6.6, -13.6) : null);
      c.restore();
    });
  }
}
