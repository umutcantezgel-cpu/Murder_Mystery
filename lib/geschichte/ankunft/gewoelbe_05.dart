import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, zwei Uhr: ein Pullover, in dem Jonas steckt, ein Gedanke, der von Gesicht zu Gesicht wandert, und ein „Oh“.
class AnkunftEtwasGruenes extends Ankunftsbild {
  AnkunftEtwasGruenes(super.look);

  static const _wandert = 1, _oh = 2, _zu = 3;

  @override
  List<String> get atmo => const ['atmo_burgnacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, tat: Tat.ziehen((l) => l.ankunft_gw5_leuchten, Icons.flashlight_on_outlined, richtung: AxisDirection.up, dauer: 2.4, weg: 0.55, ab: 1, klang: (n) {
      if (n == 1) Klang.instanz.spiele('lampen_an', varianten: 1, laut: 0.5);
      if (n == 18) Klang.instanz.spiele('regung_stoff', varianten: 1, laut: 0.5);
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw5_weiter, Icons.trending_flat_rounded, mal: 5, ab: 1, pause: 0.8, klang: (n) => Klang.instanz.spiele('gang_socke', varianten: 2, laut: 0.4 + 0.06 * n, tonhoehe: 1.1 - 0.05 * n))),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.ziehen((l) => l.ankunft_gw5_hinunter, Icons.arrow_downward_rounded, richtung: AxisDirection.down, dauer: 1.8, weg: 0.5, ab: 0.8, klang: (n) {
      if (n == 10) Klang.instanz.spiele('regung_stoff', varianten: 1, laut: 0.4);
      if (n == 20) Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.5, nach: const Duration(milliseconds: 250));
    })),
    Augenblick(zeile: 3, nach: 2.6, schnitt: true, klang: () => Klang.instanz.spiele('tuer_eisen', varianten: 2, laut: 0.8, nach: const Duration(milliseconds: 900)), tat: Tat.tippen((l) => l.ankunft_gw5_hinsehen, Icons.visibility_outlined, mal: 3, ab: 2, pause: 0.6, klang: (n) => Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.35 + 0.05 * n))),
  ];

  static const _jonas = LookDef(coat: '#7E8F3A', hat: 'none', hair: '#7a5638', skin: '#efc9a6');
  late final _du = Fussgaenger(look, karton: false, schal: false);

  /// Was keiner ausspricht: die letzten fünf Sätze der Zeile.
  late final _gedanken = () {
    final s = saetze[1].split(RegExp(r'(?<=[.!?]) ')), v = s.length > 5 ? s.sublist(s.length - 5) : s;
    return v;
  }();

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _wandert:
        _maleWandert(c, b, a);
      case _oh:
        _maleOh(c, b, a);
      case _zu:
        _maleZu(c, b, a);
      default:
        _maleBogen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Ein grüner Pullover, und darin steckt Jonas

  void _maleBogen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.26 : 1.04), m = b.breit / 2, t = a.zeit, p = a.anteil(0), tx = m + (weit ? 12 : 8), dx = tx - (weit ? 34 : 24);
    Burg.raum(c, b, tx - 21, t, an: 0.1 + 0.36 * p, kerzen: 0.25);
    Burg.turmbogen(c, tx, t);
    c.drawRect(Rect.fromLTRB(tx - 9.4, -36, tx + 9.4, 1), Paint()..color = const Color(0xFF0E1428).withValues(alpha: 0.62 * (1 - p)));
    // Erst ist da nur der Pullover. Alles andere kommt mit der Lampe.
    c
      ..save()
      ..translate(0, 0.6);
    if (p < 0.98) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(tx - 8, -21.4, tx + 8, -7.2));
      Burg.jonas.male(c, Offset(tx - 1, 0), zeit: t, links: true, licht: 0.9, nickt: 0.1, hand: const Offset(2.4, -11.4), andere: const Offset(1.4, -11.4), schatten: false);
      c.restore();
    }
    if (p > 0.02) {
      final oben = -7.0 - 24 * p;
      c
        ..save()
        ..clipRect(Rect.fromLTRB(tx - 12, oben, tx + 12, 6));
      Burg.jonas.male(c, Offset(tx - 1, 0), zeit: t, links: true, licht: 0.7 + 0.3 * p, nickt: 0.08 - 0.1 * sanft(p, 0.8, 1), hand: const Offset(2.4, -11.4), andere: const Offset(1.4, -11.4));
      c.restore();
    }
    // Maschen, damit man sieht, dass es Wolle ist.
    for (var i = 0; i < 4; i++) {
      c.drawLine(Offset(tx - 3.4, -19 + 2.6 * i), Offset(tx + 1.6, -19 + 2.6 * i), strich(const Color(0x33FFFFFF), 0.4));
    }
    c.restore();
    // Kälte aus dem Turm.
    for (var i = 0; i < 6; i++) {
      final z = (t * 0.22 + i / 6) % 1;
      c.drawCircle(Offset(tx - 6 - 26 * z, -2 - 3 * wuerfel(i) + 1.4 * math.sin(t + i)), 0.5 + 0.3 * wuerfel(i + 5), Paint()..color = Burg.kalt.withValues(alpha: 0.6 * math.sin(z * math.pi)));
    }
    // Deine Lampe wandert an ihm hoch.
    final hand = Offset(dx + 8.4, -13 - 5 * p), ziel = Offset(tx - 1, -4 - 20 * p);
    if (p > 0.01) {
      final r = ziel - hand, q = Offset(-r.dy, r.dx) / r.distance;
      c.drawPath(Path()..moveTo(hand.dx, hand.dy)..lineTo(ziel.dx + q.dx * 8, ziel.dy + q.dy * 8)..lineTo(ziel.dx - q.dx * 8, ziel.dy - q.dy * 8)..close(), Paint()..shader = Burg.streifen(hand, ziel + r * 0.2, const Color(0xFFFFF3C8), 0.5));
      schein(c, ziel, 13, const Color(0xFFFFF3C8), 0.34);
    }
    c
      ..save()
      ..translate(dx, 4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.7 + 0.2 * p, zeit: t, nickt: 0.03 - 0.06 * p, hand: Offset(8.2, -16.6 - 5 * p), andere: const Offset(1.4, -11.8), inDerHand: (c) {
      c
        ..save()
        ..rotate(-0.2 - 0.4 * p)
        ..drawRRect(RRect.fromLTRBR(-1.4, -0.7, 2, 0.7, const Radius.circular(0.4)), Paint()..color = const Color(0xFF2A2F48))
        ..drawRect(const Rect.fromLTRB(2, -1, 3, 1), Paint()..color = const Color(0xFFFFF3C8))
        ..restore();
    });
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Von Gesicht zu Gesicht

  void _maleWandert(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.2 : 0.98), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Burg.raum(c, b, m, t, an: 0.46, kerzen: 0.8);
    schein(c, Offset(m, -12), 60, const Color(0xFFFF9A40), 0.26);
    final leute = [Burg.kamil, Burg.selin, Burg.emre, Burg.zofia, Burg.amar], d = weit ? 19.0 : 11.6;
    double ort(int i) => m + (i - 2) * d;
    for (final (i, wer) in leute.indexed) {
      final hat = n > i, frisch = n == i + 1, w = frisch ? sanft(da, 0.2, 0.5) : (hat ? 1.0 : 0.0);
      wer.male(c, Offset(ort(i), i.isEven ? 3 : 1.6), zeit: t + i, links: i > 2 || (hat && i < 2 && !frisch), licht: 0.9 + 0.1 * w, nickt: 0.04 - 0.14 * (frisch ? stoss(da, 0.7) : 0), hand: Offset.lerp(const Offset(3, -12.4), const Offset(3.4, -22), i == 1 || i == 4 ? w : 0.3 * w), andere: const Offset(1.6, -11.6));
      // Was hängen bleibt: ein grüner Schimmer über jedem Kopf.
      if (w > 0) {
        c
          ..drawCircle(Offset(ort(i), -30.6 + 0.4 * math.sin(t * 2 + i)), 1.9 * w, Paint()..color = const Color(0xFF7E8F3A))
          ..drawCircle(Offset(ort(i) - 0.6, -31.2 + 0.4 * math.sin(t * 2 + i)), 0.6 * w, Paint()..color = const Color(0xFFB9CB6A));
      }
    }
    // Der Gedanke springt.
    if (n > 0 && n <= _gedanken.length) {
      final von = n == 1 ? Offset(m - 2.9 * d, -28) : Offset(ort(n - 2), -30.6), nach = Offset(ort(n - 1), -30.6), w = sanft(da, 0, 0.3), o = Offset.lerp(von, nach, w)! + Offset(0, -9 * math.sin(w * math.pi));
      if (w < 1) {
        c.drawCircle(o, 2.1, Paint()..color = const Color(0xFF9DB04A));
      }
      final text = weit || _gedanken[n - 1].length < 17 ? _gedanken[n - 1] : zweizeilig(_gedanken[n - 1]), links = n > 3;
      blase(c, Offset(ort(n - 1), -33), text, sanft(da, 0.28, 0.5), gross: weit ? 4 : 3.7, links: links);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ „Oh“

  void _maleOh(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1.16), m = b.breit / 2, t = a.zeit, p = a.anteil(_oh), f = a.fertigHer(_oh), y = weit ? -21.0 : -21.0;
    Burg.raum(c, b, m + 21, t, an: 0.4, kerzen: 0.6);
    schein(c, Offset(m - 26, -10), 46, const Color(0xFFFF9A40), 0.3);
    // Der Kopf neigt sich: alles im Gesicht rutscht ein Stück nach unten.
    c
      ..save()
      ..translate(0, 1.6 * p);
    Nachtzug.gesicht(c, Offset(m, y), _jonas, t, g: 1.02, zu: math.max((t % 3.4) < 0.13 ? 1 : 0, 0.62 * p), mund: f > 0.3 ? 1 : 0);
    c.restore();
    // Der grobe Strick über dem Mantel der Figur: Bündchen am Hals, Zöpfe, ein loser Faden.
    const gruen = Color(0xFF7E8F3A), tief = Color(0xFF5F6D28), hell = Color(0xFF9DB04A);
    final hy = y + 13.6 + 1.2 * p, k = Path()..moveTo(m - 7, hy)..quadraticBezierTo(m, hy + 5, m + 7, hy)..quadraticBezierTo(m + 17, hy + 2, m + 19, hy + 14)..lineTo(m + 24, hy + 60)..lineTo(m - 24, hy + 60)..lineTo(m - 19, hy + 14)..quadraticBezierTo(m - 17, hy + 2, m - 7, hy)..close();
    c
      ..drawPath(k, Paint()..color = gruen)
      ..save()
      ..clipPath(k);
    for (final z in const [-11.0, 0.0, 11.0]) {
      for (var i = 0; i < 12; i++) {
        final yy = hy + 5.0 + i * 4.4;
        c
          ..drawPath(Path()..moveTo(m + z - 2.4, yy)..quadraticBezierTo(m + z + 2.6, yy + 1, m + z + 2.4, yy + 4.4), strich(tief, 1))
          ..drawPath(Path()..moveTo(m + z + 2.4, yy)..quadraticBezierTo(m + z - 2.6, yy + 1, m + z - 2.4, yy + 4.4), strich(hell, 1));
      }
      c
        ..drawLine(Offset(m + z - 4, hy), Offset(m + z - 4, hy + 60), strich(tief, 0.5))
        ..drawLine(Offset(m + z + 4, hy), Offset(m + z + 4, hy + 60), strich(tief, 0.5));
    }
    c
      ..restore()
      ..drawPath(Path()..moveTo(m - 7, hy)..quadraticBezierTo(m, hy + 5, m + 7, hy), strich(hell, 2.4));
    for (var i = 0; i < 7; i++) {
      final w = i / 6, o = Offset(m - 6.4 + 12.8 * w, hy + 10 * w * (1 - w));
      c.drawLine(o + const Offset(0, -0.9), o + const Offset(0, 1), strich(tief, 0.4));
    }
    // Er zupft mit zwei Fingern daran.
    final zupft = sanft(p, 0.45, 1), o = Offset(m + 7 + 7 * (1 - zupft), hy + 13 + 16 * (1 - zupft));
    c
      ..drawLine(o + const Offset(3, 4), Offset(m + 23, hy + 27), strich(gruen, 7.4))
      ..drawLine(o + const Offset(3, 4), Offset(m + 23, hy + 27), strich(const Color(0x33000000), 0.6))
      ..drawOval(Rect.fromCenter(center: o + const Offset(1, 1), width: 7, height: 6), Paint()..color = const Color(0xFFEFC9A6))
      ..drawLine(o, o + const Offset(-3.4, -1.4), strich(const Color(0xFFEFC9A6), 1.9))
      ..drawLine(o + const Offset(0, 1.6), o + const Offset(-3, 0.6), strich(const Color(0xFFE2B790), 1.8));
    if (f >= 0) blase(c, Offset(m + 9, y + 3), zitat(2), sanft(f, 0.2, 0.5), gross: weit ? 6.4 : 6, links: false);
    c.restore();
  }

  // ------------------------------------------------------------------ Und hinter ihm geht die Tür zu

  void _maleZu(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.94), m = b.breit / 2, t = a.zeit, n = a.mal, her = a.her(_zu), zu = sanft(her, 0.75, 1), ruettelt = her > 1 ? 0.5 * math.sin(her * 60) * (1 - sanft(her, 1, 1.4)) : 0.0, tx = m;
    c.translate(ruettelt, 0);
    Burg.raum(c, b, tx - 21, t, an: 0.46, kerzen: 0.8, zug: 0.8 * (1 - zu));
    Burg.turmbogen(c, tx, t, spalt: 1 - zu);
    Burg.jonas.male(c, Offset(tx, 2.4), zeit: t, links: her > 1.2 && her < 1.7, nickt: 0.06 + 0.1 * (her > 1.7 ? 1 : 0), beugt: her > 1 && her < 1.3 ? -0.08 : 0.02, hand: const Offset(2.4, -11.6), andere: const Offset(1.4, -11.4));
    // Drei Grüppchen, eins nach dem anderen dreht sich um.
    final gruppen = weit ? const [(-52.0, -42.0), (52.0, 42.0), (-30.0, 30.0)] : const [(-25.0, -16.6), (25.0, 16.6), (-10.4, 10.4)];
    final leute = [Burg.tomasz, Burg.elif, Burg.henrik, Burg.annika, Burg.berfin, Burg.azad];
    for (final (g, (x1, x2)) in gruppen.indexed) {
      final sieht = n > g ? sanft(n == g + 1 ? a.seit : 1, 0, 0.25) : 0.0, vorn = g == 2;
      for (final (k, x) in [x1, x2].indexed) {
        final wer = leute[g * 2 + k], hin = x > 0, zuJonas = hin;
        wer.male(c, Offset(tx + x, vorn ? (weit ? 7.0 : 11.0) : 3.6), zeit: t + g + k, links: sieht > 0.5 ? zuJonas : !zuJonas, licht: vorn ? 0.72 : 0.9, nickt: 0.16 * (1 - sieht), hand: const Offset(3, -12.4), andere: const Offset(1.6, -11.6));
        if (sieht > 0) {
          final von = Offset(tx + x * 0.94, (vorn ? (weit ? 7 : 11) : 3.6) - 23.6), nach = Offset(tx, -22);
          c.drawLine(Offset.lerp(von, nach, 0.14)!, Offset.lerp(von, nach, 0.14 + 0.3 * sieht)!, strich(const Color(0xFFB9CB6A).withValues(alpha: 0.7), 0.4));
        }
      }
    }
    c.restore();
  }
}
