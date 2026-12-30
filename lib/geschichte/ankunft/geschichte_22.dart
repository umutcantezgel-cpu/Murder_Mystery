import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'haus.dart';
import 'jahr.dart';
import 'leute.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Oktober, alles fällt: das Laub, die halbe Zeitung, ein Stück Dach. Dann ein Anruf mit langen Pausen, ein Auktionator,
/// der das Fragen übt, und ein Bild unter einem Tuch.
class AnkunftOktober extends Ankunftsbild {
  AnkunftOktober(super.look);

  static const _faellt = 0, _anruf = 1, _fragt = 2, _tuch = 3;

  @override
  List<String> get atmo => const ['atmo_herbsthof', 'atmo_buero', 'atmo_museumtag', 'atmo_museum'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(
      zeile: _faellt,
      nach: 2.6,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g22_fallen, Icons.south_rounded, mal: 3, pause: 1.2, ab: 1, klang: (n) {
        if (n == 1) Klang.instanz.spiele('boden_laub', varianten: 4, laut: 0.8);
        if (n == 2) Klang.instanz.spiele('eigen_zeitung', varianten: 2, laut: 0.8);
        if (n == 3) {
          Klang.instanz.spiele('schritt_kies', varianten: 5, laut: 0.7);
          Klang.instanz.spiele('ding_kiste', varianten: 2, laut: 0.9, nach: const Duration(milliseconds: 620));
        }
      }),
    ),
    Augenblick(
      zeile: _anruf,
      nach: 3,
      schnitt: true,
      tat: Tat.halten((l) => l.ankunft_g22_warten, Icons.hourglass_bottom_rounded, dauer: 7, ab: 1.8, klang: (z) {
        if (z.isEven) Klang.instanz.spiele('sache_tick', varianten: 2, laut: 0.5, spuerbar: false);
        if (z == 9) Klang.instanz.spiele('eigen_raeusper', varianten: 2, laut: 0.35, spuerbar: false);
      }),
    ),
    Augenblick(
      zeile: _fragt,
      nach: 2.4,
      schnitt: true,
      tat: Tat.tippen((l) => l.ankunft_g22_nicken, Icons.check_rounded, mal: 3, pause: 1.4, ab: 1.4, klang: (n) {
        if (n == 1) Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.5, nach: const Duration(milliseconds: 500));
        if (n > 1) Klang.instanz.spiele('tisch_stock', varianten: 3, laut: n == 2 ? 0.4 : 0.9, nach: const Duration(milliseconds: 700));
      }),
    ),
    Augenblick(
      zeile: _tuch,
      nach: 3.6,
      tat: Tat.halten((l) => l.ankunft_g22_tuch, Icons.visibility_rounded, dauer: 5, ab: 1.4, klang: (z) {
        if (z % 4 == 1) Klang.instanz.spiele('regung_seide', varianten: 2, laut: 0.5, spuerbar: false);
        if (z == 13) Klang.instanz.spiele('eigen_kicher', varianten: 2, laut: 0.4, spuerbar: false);
      }),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);
  static final _konstantin = Mensch('#5A2338', '#E8C3A2', '#2A2024', hoch: 1.05, breit: 0.98);
  static const _papier = Color(0xFFFBF4E2), _gold = Color(0xFFD9A94A), _samt = Color(0xFF7A2536);
  static const _laub = [Color(0xFFD98A2E), Color(0xFFC95A2E), Color(0xFFE0B23A), Color(0xFFA8482E)];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62), schmal = s.width < s.height;
    switch (a.i) {
      case _faellt:
        _oktober(c, b, a, schmal);
      case _anruf:
        _telefon(c, b, a, schmal);
      case _fragt:
        _pult(c, b, a, schmal);
      default:
        _bild(c, b, a, schmal);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  List<String> _zitate(int zeile) => [for (final m in RegExp('[„“](.+?)[“”]').allMatches(saetze[zeile])) m.group(1)!.replaceFirst(RegExp(r'[,.]$'), '')];

  static void _blatt(Canvas c, Offset o, double w, Color f, [double g = 1]) => c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(w)
    ..scale(g)
    ..drawPath(Path()..moveTo(-1.2, 0)..quadraticBezierTo(0, -0.9, 1.2, 0)..quadraticBezierTo(0, 0.9, -1.2, 0)..close(), Paint()..color = f)
    ..restore();

  // ------------------------------------------------------------------ Im Oktober lassen alle etwas fallen

  void _oktober(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, n = a.mal, m = b.breit * 0.5;
    double seit(int k) => n < k ? 0 : (n == k ? a.seit : 9);
    Jahr.himmel(c, b, const [Color(0xFF8CA3B6), Color(0xFFC9CBC6), Color(0xFFEBD9B8)]);
    Jahr.wolke(c, Offset(m - 30 + t * 0.4, -b.hoch * 0.86), 1.1);
    Jahr.wolke(c, Offset(m + 34 + t * 0.3, -b.hoch * 0.74), 0.8);
    Jahr.zeile(c, b, 24, hoch: 30, saat: 5, fern: 0.5, dunst: const Color(0xFFD6CFC0));
    // Das Stadtmuseum: vier Säulen, ein Giebel, und ein Dach, das lange durchgehalten hat.
    final mx = schmal ? m + 15 : m + 36, breit = schmal ? 40.0 : 56.0, l0 = mx - breit / 2, r0 = mx + breit / 2, kracht = seit(3);
    const stein = Color(0xFFD9CBB0), schatten = Color(0xFFB8A88C);
    c
      ..drawRect(Rect.fromLTRB(l0, -34, r0, 0), Paint()..color = stein)
      ..drawRect(Rect.fromLTRB(l0 + 2, -30, r0 - 2, -2), Paint()..color = schatten)
      ..drawRect(Rect.fromLTRB(mx - 5, -18, mx + 5, -2), Paint()..color = const Color(0xFF5A3A30))
      ..drawRect(Rect.fromLTRB(mx - 0.3, -18, mx + 0.3, -2), Paint()..color = const Color(0xFF3C2720));
    final schief = kracht > 0 ? math.sin(kracht * 30) * 0.3 * math.exp(-kracht * 5) : 0.0;
    // Dach und Giebel.
    c
      ..save()
      ..translate(0, schief);
    final dach = Path()..moveTo(l0 - 2, -36)..lineTo(l0 + 6, -47)..lineTo(r0 - 6, -47)..lineTo(r0 + 2, -36)..close();
    c.drawPath(dach, Paint()..color = const Color(0xFF9A5A44));
    c
      ..save()
      ..clipPath(dach);
    for (var y = 0; y < 5; y++) {
      for (var x = 0; x < 24; x++) {
        c.drawArc(Rect.fromLTWH(l0 - 3 + x * 2.6 + (y.isOdd ? 1.3 : 0), -48.0 + y * 2.4, 2.6, 3), 0, math.pi, false, strich(const Color(0xFF7A4234), 0.4));
      }
    }
    // Das Loch, sobald es eines ist.
    final hx = mx - breit * 0.3;
    if (kracht > 0) {
      final g = sanft(kracht, 0, 0.12);
      c.drawPath(Path()..moveTo(hx - 5 * g, -40)..lineTo(hx - 3.4 * g, -43.6)..lineTo(hx + 0.6 * g, -42.6)..lineTo(hx + 4 * g, -44.4)..lineTo(hx + 5.6 * g, -40.6)..lineTo(hx + 2.4 * g, -38)..lineTo(hx - 2 * g, -38.8)..close(), Paint()..color = const Color(0xFF2A1A1E));
    }
    c.restore();
    c
      ..drawPath(Path()..moveTo(mx - breit * 0.26, -36)..lineTo(mx, -46.6)..lineTo(mx + breit * 0.26, -36)..close(), Paint()..color = stein)
      ..drawPath(Path()..moveTo(mx - breit * 0.2, -37)..lineTo(mx, -44.8)..lineTo(mx + breit * 0.2, -37)..close(), Paint()..color = schatten)
      ..drawCircle(Offset(mx, -39.6), 1.8, Paint()..color = stein)
      ..drawRect(Rect.fromLTRB(l0 - 2.4, -36, r0 + 2.4, -33), Paint()..color = const Color(0xFFE6DAC2));
    schreibe(c, l.ankunft_g22_museum, Offset(mx, -34.5), gross: 2.1, farbe: const Color(0xFF6A5638), breite: breit - 6);
    c.restore();
    for (var i = 0; i < 6; i++) {
      final x = l0 + 4 + i * (breit - 8) / 5;
      if ((x - mx).abs() < 5) continue;
      c
        ..drawRect(Rect.fromLTRB(x - 1.7, -31, x + 1.7, -2), Paint()..color = const Color(0xFFEFE5CF))
        ..drawRect(Rect.fromLTRB(x + 0.6, -31, x + 1.7, -2), Paint()..color = const Color(0xFFD0C2A6))
        ..drawRect(Rect.fromLTRB(x - 2.5, -33, x + 2.5, -31), Paint()..color = const Color(0xFFE6DAC2))
        ..drawRect(Rect.fromLTRB(x - 2.5, -3, x + 2.5, -1.6), Paint()..color = const Color(0xFFE6DAC2));
    }
    c
      ..drawRect(Rect.fromLTRB(l0 - 2, -2, r0 + 2, -0.6), Paint()..color = const Color(0xFFCBBB9C))
      ..drawRect(Rect.fromLTRB(l0 - 4, -0.8, r0 + 4, 0.8), Paint()..color = const Color(0xFFBBAA8A));
    // Der Boden.
    verlauf(c, Rect.fromLTRB(-1, 0.6, b.breit + 1, b.tief + 1), const [Color(0xFFB9A88C), Color(0xFF7E6E60), Color(0xFF17131A)], const [0, 0.42, 1]);
    // Der Baum wirft alles auf einmal ab.
    final bx = schmal ? m - 21 : m - 46, faellt = seit(1);
    Jahr.baum(c, Offset(bx, 1), 42, laub: n < 1 ? _laub[0] : null, t: t, saat: 4);
    if (n >= 1) {
      for (var i = 0; i < 130; i++) {
        final w = wuerfel(i) * math.pi * 2, r = 13 * math.sqrt(wuerfel(i + 200)), von = Offset(bx + math.cos(w) * r * 1.1, -31 + math.sin(w) * r * 0.9), spaet = 0.35 * wuerfel(i + 400), z = math.max(0.0, faellt - spaet), ende = 1.6 + 6 * wuerfel(i + 500);
        final y = math.min(ende, von.dy + 7 * z + 26 * z * z), liegt = y >= ende, x = von.dx + (liegt ? 0 : 1.4 * math.sin(t * 6 + i)) + 5 * (wuerfel(i + 600) - 0.5) * math.min(1, z);
        _blatt(c, Offset(x, y), liegt ? wuerfel(i) * 0.8 - 0.4 : t * 5 + i, _laub[i % 4], 1.1);
      }
    } else {
      for (var i = 0; i < 4; i++) {
        final v = (t * 0.22 + i / 4) % 1;
        _blatt(c, Offset(bx - 8 + i * 6 + 3 * math.sin(v * 8 + i), -22 + 24 * v), t * 3 + i, _laub[i], 1.1);
      }
    }
    // Walter liest im Gehen. Die Hälfte davon liest gleich das Pflaster.
    final wx = schmal ? m - 7 : m - 14, zeitung = seit(2);
    Leute.walter.male(c, Offset(wx, 3), zeit: t, nickt: n >= 2 ? 0.26 * (1 - sanft(zeitung, 1.4, 2)) + 0.12 : 0.14, hand: const Offset(6.4, -18), andere: const Offset(5, -16.6), inDerHand: (c) {
      c
        ..drawPath(Path()..moveTo(-2.4, -5)..lineTo(3.4, -5.6)..lineTo(3.4, 3)..lineTo(-2.4, 3.4)..close(), Paint()..color = _papier)
        ..drawRect(const Rect.fromLTRB(-1.6, -4.4, 2.6, -3.2), Paint()..color = const Color(0xFF4A4650));
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(-1.6, -2 + i * 1.2), Offset(2.6, -2.2 + i * 1.2), strich(const Color(0xFF9A948A), 0.3));
      }
    });
    if (n >= 2) {
      for (var i = 0; i < 5; i++) {
        final z = math.max(0.0, zeitung - i * 0.13), ende = 2.4 + i * 0.9, y = math.min(ende, -16 + 9 * z + 5 * z * z), liegt = y >= ende, x = wx + 9 + i * 2.6 + (liegt ? 1.2 * math.sin(i * 3.0) : 2.6 * math.sin(z * 5 + i)), w = liegt ? 0.1 * math.sin(i * 5.0) : 0.7 * math.sin(z * 5 + i);
        c
          ..save()
          ..translate(x, y)
          ..rotate(w)
          ..scale(1, liegt ? 0.35 : 0.9)
          ..drawRect(const Rect.fromLTRB(-3, -3.6, 3, 3.6), Paint()..color = i.isEven ? _papier : const Color(0xFFEDE3CC))
          ..drawRect(const Rect.fromLTRB(-2.2, -2.8, 2.2, -1.6), Paint()..color = const Color(0xFF5A5660));
        for (var k = 0; k < 3; k++) {
          c.drawLine(Offset(-2.2, -0.4 + k * 1.2), Offset(2.2, -0.4 + k * 1.2), strich(const Color(0xFF9A948A), 0.3));
        }
        c.restore();
      }
    }
    // Ziegel. Erst einer, dann die, die sich an ihm festgehalten haben.
    if (n >= 3) {
      for (var i = 0; i < 16; i++) {
        final z = math.max(0.0, kracht - 0.05 * i), x0 = hx - 4 + 8 * wuerfel(i), ende = 1.4 + 3 * wuerfel(i + 9), y = math.min(ende, -39 + 10 * z + 70 * z * z), liegt = y >= ende, x = x0 - 5 * wuerfel(i + 30) * math.min(1, z * 1.4) - 1.5;
        c
          ..save()
          ..translate(x, y)
          ..rotate(liegt ? wuerfel(i + 3) - 0.5 : z * 7 + i)
          ..drawRect(const Rect.fromLTRB(-1.4, -0.7, 1.4, 0.7), Paint()..color = i.isEven ? const Color(0xFF9A5A44) : const Color(0xFF7A4234))
          ..restore();
      }
      if (kracht > 0.6 && kracht < 3) {
        final v = (kracht - 0.6) / 2.4;
        for (var i = 0; i < 8; i++) {
          c.drawCircle(Offset(hx - 6 + (i - 3.5) * (1.8 + 3 * v), 0.5 - 7 * v * wuerfel(i + 70)), 2 + 4 * v, Paint()..color = const Color(0xFFE6DAC2).withValues(alpha: 0.5 * (1 - v)));
        }
      }
    }
  }

  // ------------------------------------------------------------------ Dann kommt lange nichts

  static void _hoerer(Canvas c) => c
    ..drawLine(const Offset(-0.9, -0.2), const Offset(0.7, 2.9), strich(const Color(0xFF17131A), 0.8))
    ..drawCircle(const Offset(-0.8, -0.2), 0.85, Paint()..color = const Color(0xFF17131A))
    ..drawCircle(const Offset(1, 3), 0.8, Paint()..color = const Color(0xFF17131A));

  void _telefon(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.1 : 1.3, () {
    final t = a.zeit, u = a.weit, m = b.breit * 0.5 - 4, her = a.her(_anruf), f = a.fertigHer(_anruf), z = _zitate(_anruf);
    Haus.buero(c, b, m, hell: 0.92);
    Haus.fenster(c, Rect.fromLTWH(m - (schmal ? 23 : 36), -45, 17, 24), (c, r) {
      c.drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF9FB1BE), Color(0xFFEBD9B8)]).createShader(r));
      Haus.daecher(c, r);
      for (var i = 0; i < 9; i++) {
        final v = (t * 0.16 + wuerfel(i)) % 1;
        _blatt(c, Offset(r.left + r.width * ((wuerfel(i + 20) + v * 0.5) % 1), r.top + r.height * v), t * 3 + i, _laub[i % 4]);
      }
    });
    // Zwei Uhr. Und dann noch ein bisschen zwei Uhr.
    final uo = Offset(m + (schmal ? 5 : 16), -42), sek = t * math.pi / 30 * 2;
    c
      ..drawCircle(uo, 5.6, Paint()..color = _papier)
      ..drawCircle(uo, 5.6, strich(const Color(0xFF6D4636), 0.9));
    for (var i = 0; i < 12; i++) {
      final q = Offset(math.sin(i * math.pi / 6), -math.cos(i * math.pi / 6));
      c.drawLine(uo + q * 4.7, uo + q * (i % 3 == 0 ? 3.7 : 4.2), strich(const Color(0xFF6D4636), 0.35));
    }
    c
      ..drawLine(uo, uo + Offset(math.sin(math.pi / 3), -math.cos(math.pi / 3)) * 2.6, strich(const Color(0xFF2A2024), 0.8))
      ..drawLine(uo, uo + Offset(math.sin(0.02 + 0.1 * u), -math.cos(0.02 + 0.1 * u)) * 4, strich(const Color(0xFF2A2024), 0.5))
      ..drawLine(uo, uo + Offset(math.sin((sek * 2).floor() / 2), -math.cos((sek * 2).floor() / 2)) * 4.2, strich(const Color(0xFFC0503C), 0.25));
    Haus.stuhl(c, m - 8);
    Haus.tisch(c, m + 6, m + 34);
    final to = Offset(m + 22, -11.4);
    c
      ..drawPath(Path()..moveTo(to.dx - 4, to.dy)..lineTo(to.dx - 2.4, to.dy - 3)..lineTo(to.dx + 2.4, to.dy - 3)..lineTo(to.dx + 4, to.dy)..close(), Paint()..color = const Color(0xFF17131A))
      ..drawCircle(to + const Offset(0, -1.5), 1.1, Paint()..color = const Color(0xFFD9CFBA));
    // Auf dem Tisch wächst, was man beim Warten so kritzelt.
    c.drawRect(Rect.fromLTRB(m + 10, -12, m + 17, -11.4), Paint()..color = _papier);
    c
      ..save()
      ..translate(m - 8, 0.6);
    _du.sitze(c, licht: 1, zeit: t, nickt: 0.04 + 0.05 * math.sin(u * 9) + 0.12 * sanft(f, 0, 0.4), beugt: 0.18 * sanft(u, 0.75, 1), wippt: sanft(u, 0.15, 0.3) * (1 - sanft(u, 0.8, 0.9)), hand: const Offset(1.4, -23.4), andere: Offset(6.4 + 0.7 * math.sin(t * 3) * a.tempo, -12.6), amKopf: _hoerer);
    c.restore();
    // Die Stimme am anderen Ende: erst gut gelaunt, dann nichts, dann sehr leise.
    final spitze = Offset(m - 4.6, -25.4);
    if (z.isNotEmpty) blase(c, spitze, z.first, sanft(her, 0.4, 0.7) * (1 - sanft(u, 0.06, 0.12)), gross: 3);
    if (u > 0.12 && u < 0.92) {
      final punkte = 1 + ((u - 0.12) / 0.8 * 9).floor();
      blase(c, spitze, ' .' * punkte, sanft(u, 0.12, 0.16) * (1 - sanft(u, 0.88, 0.92)), gross: 3.4);
    }
    if (z.length > 1 && f >= 0) blase(c, spitze, z[1].replaceFirst('? ', '?\n'), sanft(f, 0, 0.4), gross: 2.3);
  });

  // ------------------------------------------------------------------ Es fehlt ihm nur noch die Übung

  void _pult(Canvas c, Buehne b, Ankunftsstand a, bool schmal) => heran(c, b.breit * 0.5, schmal ? 1.0 : 1.16, () {
    final t = a.zeit, n = a.mal, s = n == 0 ? 9.0 : a.seit, m = b.breit * 0.5, tut = sanft(s, 0.45, 0.75);
    // Ein Saal in Grün, lauter leere Stühle und ein Eimer.
    c.drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 1), Paint()..color = const Color(0xFF3E5E54));
    for (var i = -6; i < b.breit / 14 + 6; i++) {
      c.drawRect(Rect.fromLTRB(i * 14.0, -b.hoch - 1, i * 14 + 7, 1), Paint()..color = const Color(0x12FFFFFF));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -11, b.breit + 60, 1), Paint()..color = const Color(0xFF2E463F))
      ..drawRect(Rect.fromLTRB(-60, -11.8, b.breit + 60, -10.8), Paint()..color = _gold);
    Haus.dielen(c, b);
    for (final (i, x) in const [-46.0, -26.0, 36.0].indexed) {
      final r = Rect.fromCenter(center: Offset(m + x, -34 - 2.0 * i), width: 13, height: i == 1 ? 9 : 16);
      c
        ..drawRect(r.inflate(1.5), Paint()..color = _gold)
        ..drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const [Color(0xFF7FA3B8), Color(0xFFD9A08A), Color(0xFF5E7A68)][i], const [Color(0xFFE0D2A8), Color(0xFF7A4A5A), Color(0xFFC9B46A)][i]]).createShader(r));
    }
    // Es tropft in den Eimer, pünktlich.
    final ex = m + (schmal ? -8 : 4), v = (t * 0.7) % 1;
    c
      ..drawPath(Path()..moveTo(ex - 3.4, -3.4)..lineTo(ex + 3.4, -3.4)..lineTo(ex + 2.6, 2.6)..lineTo(ex - 2.6, 2.6)..close(), Paint()..color = const Color(0xFF8FA0A8))
      ..drawOval(Rect.fromLTRB(ex - 3.4, -4.2, ex + 3.4, -2.6), Paint()..color = const Color(0xFF6F8EA4))
      ..drawLine(Offset(ex, -b.hoch + (b.hoch - 4) * v * v), Offset(ex, -b.hoch + (b.hoch - 4) * v * v + 1.4), strich(const Color(0xFFBFE0EC), 0.6));
    // Das Pult steht auf einem Podest, damit man auch von oben fragen kann.
    final px = m + (schmal ? 12 : 22);
    c.drawRect(Rect.fromLTRB(px - 14, -2.4, px + 16, 3), Paint()..color = const Color(0xFF6A3F30));
    final hebt = n == 0 ? 0.0 : (n == 1 ? tut : 1.0), schlag = n >= 2 ? stoss(s - 0.7, 0.3) : 0.0, bitte = n == 0 || s > 1.5;
    final hand = Offset.lerp(const Offset(5, -13.4), Offset(6.4, -21 + 7 * schlag), n >= 2 ? 1 : hebt)!;
    _konstantin.male(c, Offset(px + 5, -2.4), zeit: t, links: true, nickt: bitte ? 0.1 : -0.04, beugt: n == 3 ? 0.12 * tut : 0.03, hand: hand, andere: bitte ? const Offset(4, -16) : const Offset(4, -13), inDerHand: (c) => c
      ..drawLine(const Offset(0, 0.6), const Offset(2.6, -3.4), strich(const Color(0xFF9A6540), 0.8))
      ..save()
      ..translate(2.8, -3.8)
      ..rotate(-0.58)
      ..drawRRect(RRect.fromLTRBR(-1.4, -2.2, 1.4, 2.2, const Radius.circular(0.5)), Paint()..color = const Color(0xFF7A4A34))
      ..drawRect(const Rect.fromLTRB(-1.4, -0.5, 1.4, 0.5), Paint()..color = _gold)
      ..restore());
    c
      ..drawPath(Path()..moveTo(px - 8, -15.4)..lineTo(px + 2, -14)..lineTo(px + 1.4, -2.4)..lineTo(px - 6.6, -2.4)..close(), Paint()..color = const Color(0xFF8A5A40))
      ..drawPath(Path()..moveTo(px - 9, -16.6)..lineTo(px + 2.6, -15)..lineTo(px + 2.6, -13.6)..lineTo(px - 9, -15.2)..close(), Paint()..color = const Color(0xFFA8704E))
      ..drawCircle(Offset(px - 2.6, -9), 2, Paint()..color = _gold);
    if (schlag > 0) {
      for (var i = 0; i < 3; i++) {
        final w = math.pi + 0.5 + i * 0.5;
        c.drawLine(Offset(px - 5, -17) + Offset(math.cos(w), math.sin(w)) * 3, Offset(px - 5, -17) + Offset(math.cos(w), math.sin(w)) * 6, strich(_papier, 0.6));
      }
    }
    // Unten sitzt Nachtwächter Nachtweih und nickt. Er hat noch nie so oft ja gesagt.
    final nx = m - (schmal ? 19 : 22);
    Haus.stuhl(c, nx, boden: 2.6);
    if (!schmal) Haus.stuhl(c, nx - 17, boden: 2.6);
    Leute.nachtweih.sitze(c, Offset(nx, 2.8), zeit: t, nickt: n > 0 ? 0.3 * stoss(s, 0.45) : 0, hand: const Offset(5, -13), andere: const Offset(4.2, -12.8));
    blase(c, Offset(px - 1.4, -30), l.ankunft_g22_darf, n == 3 && s < 9 && s > 1.4 ? 0 : (n == 0 ? sanft(a.her(_fragt), 0.5, 0.8) : (s < 0.45 ? 1 - sanft(s, 0.3, 0.45) : sanft(s, 1.4, 1.6))), gross: 3.4, links: true);
    if (n > 0 && s < 1.3) {
      final auf = sanft(s, 0.05, 0.2) * (1 - sanft(s, 1.1, 1.3)), o = Offset(nx + 3, -23) + const Offset(5, -8) * auf;
      blase(c, Offset(nx + 3, -23), '      ', auf, gross: 4);
      c.drawPath(Path()..moveTo(o.dx - 1.6 * auf, o.dy)..lineTo(o.dx - 0.4 * auf, o.dy + 1.4 * auf)..lineTo(o.dx + 2 * auf, o.dy - 1.6 * auf), strich(const Color(0xFF3F7A56), 0.9 * auf));
    }
  });

  // ------------------------------------------------------------------ Es ist nicht ganz da

  void _bild(Canvas c, Buehne b, Ankunftsstand a, bool schmal) {
    final t = a.zeit, u = a.weit, f = a.fertigHer(_tuch), m = b.breit * 0.5, z = _zitate(_tuch);
    c.drawRect(Rect.fromLTRB(-1, -b.hoch - 1, b.breit + 1, 1), Paint()..color = const Color(0xFF6A3340));
    for (var i = 0; i < b.breit / 9 + 1; i++) {
      c.drawRect(Rect.fromLTRB(i * 9.0, -b.hoch - 1, i * 9 + 4.5, 1), Paint()..color = const Color(0x14FFD0A0));
    }
    c
      ..drawRect(Rect.fromLTRB(-1, -9, b.breit + 1, 1), Paint()..color = const Color(0xFF4A2430))
      ..drawRect(Rect.fromLTRB(-1, -9.8, b.breit + 1, -8.8), Paint()..color = _gold);
    Haus.dielen(c, b);
    final halb = schmal ? 27.0 : 44.0, r = Rect.fromLTRB(m - halb, schmal ? -51 : -54, m + halb, schmal ? -23 : -14);
    // Ein Licht von oben, eigens für das Bild.
    schein(c, Offset(m, r.top), halb * 1.2, const Color(0xFFFFE6B0), 0.4);
    c
      ..drawRect(r.inflate(2.6).translate(0.8, 1.2), Paint()..color = const Color(0x40000000))
      ..drawRect(r.inflate(2.6), Paint()..color = const Color(0xFFA87A2E))
      ..drawRect(r.inflate(1.8), Paint()..color = _gold)
      ..save()
      ..clipRect(r);
    // Ein Garten im Mai, ein langer Tisch, und Leute, die nicht mehr können.
    verlauf(c, Rect.fromLTRB(r.left, r.top, r.right, r.center.dy + 4), const [Color(0xFFA9CFDC), Color(0xFFE9E6C0)]);
    for (var i = 0; i < 9; i++) {
      c.drawCircle(Offset(r.left + i * r.width / 8, r.center.dy - 1 + 2 * math.sin(i * 2.0)), r.height * 0.24, Paint()..color = i.isEven ? const Color(0xFF7FA653) : const Color(0xFF6A9448));
    }
    c.drawRect(Rect.fromLTRB(r.left, r.center.dy + 3, r.right, r.bottom), Paint()..color = const Color(0xFF8DB05E));
    final tisch = r.bottom - r.height * 0.24;
    for (var i = 0; i < 9; i++) {
      _lacht(c, Offset(r.left + r.width * (0.09 + 0.1025 * i), tisch - r.height * (0.2 + 0.05 * math.sin(i * 2.3))), r.height * 0.092, i, t);
    }
    c
      ..drawRect(Rect.fromLTRB(r.left, tisch, r.right, r.bottom), Paint()..color = const Color(0xFFF4EEE0))
      ..drawRect(Rect.fromLTRB(r.left, tisch, r.right, tisch + 0.8), Paint()..color = const Color(0xFFFFFFFF));
    // Die Torte steht in der Mitte. Die sieht man immer zuerst.
    c
      ..drawRect(Rect.fromCenter(center: Offset(m, tisch - 0.4), width: 9, height: 3), Paint()..color = const Color(0xFFF6D9DE))
      ..drawRect(Rect.fromCenter(center: Offset(m, tisch - 2.8), width: 6, height: 1.9), Paint()..color = const Color(0xFFFBF0E4))
      ..drawCircle(Offset(m, tisch - 4.3), 0.8, Paint()..color = const Color(0xFFC0503C));
    c.restore();
    // Das Tuch hebt sich in der Mitte. Links und rechts bleibt es hängen, mehr darf man noch nicht.
    final offen = Curves.easeInOut.transform(u.clamp(0.0, 1.0)) * halb * 0.56, zupft = 0.4 * math.sin(t * 9) * a.tempo;
    void bahn(double aussen, double innen, double zu) {
      final p = Path()..moveTo(aussen, r.top - 3.6)..lineTo(zu, r.top - 3.6)..quadraticBezierTo(zu + (innen - zu) * 0.35, r.center.dy - 4, innen + zupft, r.bottom + 3.4);
      final n = 5;
      for (var i = 0; i < n; i++) {
        final x0 = innen + (aussen - innen) * i / n, x1 = innen + (aussen - innen) * (i + 1) / n;
        p.quadraticBezierTo((x0 + x1) / 2, r.bottom + 5.4 + math.sin(t * 2 + i) * 0.3, x1, r.bottom + 3.4);
      }
      c
        ..drawPath(p..close(), Paint()..color = _samt)
        ..save()
        ..clipPath(p);
      for (var i = 0; i < 6; i++) {
        final x = innen + (aussen - innen) * (i + 0.5) / 6, xo = zu + (aussen - zu) * (i + 0.5) / 6;
        c.drawPath(Path()..moveTo(xo, r.top - 4)..quadraticBezierTo(xo + (x - xo) * 0.4, r.center.dy, x, r.bottom + 6), strich(i.isEven ? const Color(0x40200810) : const Color(0x26FFB0A0), 1.6));
      }
      c.restore();
    }

    bahn(r.left - 3.4, m - offen, m);
    bahn(r.right + 3.4, m + offen, m);
    c.drawRect(Rect.fromLTRB(r.left - 5, r.top - 5, r.right + 5, r.top - 3), Paint()..color = const Color(0xFFA87A2E));
    // Er zieht, und er fragt sich dabei, ob er hätte fragen sollen.
    final kx = m + (schmal ? 22 : 40);
    _konstantin.male(c, Offset(kx, 3), zeit: t, links: true, nickt: f > 0 ? 0.2 : -0.1, hand: Offset(4.4 + 2.2 * u, -22 + 3 * u), andere: f > 0.3 ? const Offset(2.6, -22) : const Offset(3, -13));
    c
      ..drawPath(Path()..moveTo(kx - 5.2 - 2.2 * u, -23 + 3 * u)..quadraticBezierTo((kx + m + offen) / 2, r.bottom - 1 - 3 * a.tempo, m + offen + 1, r.bottom - 1), strich(_gold, 0.5))
      ..save()
      ..translate(m - (schmal ? 19 : 34), 3.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.16, hand: u > 0.7 ? const Offset(3.4, -22) : null, beugt: 0.06 * u);
    c.restore();
    if (z.isNotEmpty) blase(c, Offset(kx - 3, -27.4), z.first, sanft(a.her(_tuch), 0.4, 0.7) * (1 - sanft(u, 0.05, 0.12)), gross: schmal ? 2.2 : 3, links: true);
    if (z.length > 1) blase(c, Offset(kx - (schmal ? 3 : 0), schmal ? -14 : -29), z[1].replaceFirst(', ', ',\n'), sanft(f, 0.5, 0.8), gross: schmal ? 2.6 : 3, links: schmal, drunter: schmal);
  }

  /// Jemand, der Tränen lacht, von vorn. Mitte des Kopfes in [o], Radius [g].
  static void _lacht(Canvas c, Offset o, double g, int i, double t) {
    final q = o + Offset(0, 0.12 * g * math.sin(t * 7 + i * 1.7)), haut = const [Color(0xFFF0CBAA), Color(0xFFD9A983), Color(0xFFEBC7A8), Color(0xFFC9946E)][i % 4], haar = const [Color(0xFF5E3C23), Color(0xFFE9E4DC), Color(0xFF2B1D14), Color(0xFFC97A3A), Color(0xFF8A8790)][i % 5], kleid = const [Color(0xFF3E6F8F), Color(0xFFC0503C), Color(0xFFE0B23A), Color(0xFF6A5A7D), Color(0xFFF1E6D2)][(i * 2) % 5];
    c
      ..drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(q.dx - 1.5 * g, q.dy + 0.9 * g, q.dx + 1.5 * g, q.dy + 5 * g), topLeft: Radius.circular(g), topRight: Radius.circular(g)), Paint()..color = kleid)
      ..drawCircle(q + Offset(0, -0.22 * g), 1.12 * g, Paint()..color = haar)
      ..drawCircle(q, g, Paint()..color = haut)
      ..drawArc(Rect.fromCircle(center: q + Offset(-0.4 * g, -0.1 * g), radius: 0.22 * g), math.pi, math.pi, false, strich(const Color(0xFF3A2024), 0.13 * g))
      ..drawArc(Rect.fromCircle(center: q + Offset(0.4 * g, -0.1 * g), radius: 0.22 * g), math.pi, math.pi, false, strich(const Color(0xFF3A2024), 0.13 * g))
      ..drawPath(Path()..addArc(Rect.fromCenter(center: q + Offset(0, 0.26 * g), width: 0.95 * g, height: 0.95 * g), 0, math.pi)..close(), Paint()..color = const Color(0xFF7A2430));
    if (i == 3) c.drawOval(Rect.fromCenter(center: q + Offset(0.5 * g, -1.1 * g), width: 3.2 * g, height: 0.7 * g), Paint()..color = const Color(0xFFE6C67E));
  }
}
