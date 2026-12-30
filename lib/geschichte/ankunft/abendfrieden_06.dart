import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import 'burg.dart';
import 'garten.dart';
import 'haus.dart';
import 'nachtzug.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Abendfrieden, halb vier: acht Kaffeemaschinen im Schlaf, eine Seite, die fehlt, Marlies’ Blick, und zwei Töne, die nichts
/// voneinander wissen.
class AnkunftZweiToene extends Ankunftsbild {
  AnkunftZweiToene(super.look);

  static const _seite = 1, _ausrede = 2, _blick = 3, _toene = 4;

  @override
  List<String> get atmo => const ['atmo_gartennacht', 'atmo_buero', 'atmo_buero', 'atmo_buero', 'atmo_gartennacht'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.4, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af6_horchen, Icons.hearing_rounded, mal: 4, ab: 0.8, pause: 0.6, klang: (n) {
      Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.35, tonhoehe: const [0.7, 0.9, 1.1, 0.8][n - 1]);
      Klang.instanz.spiele('hand_zisch', varianten: 1, laut: 0.3, tonhoehe: 1.1, nach: const Duration(milliseconds: 260));
    })),
    Augenblick(zeile: 1, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af6_blaettern, Icons.auto_stories_outlined, mal: 4, ab: 0.8, pause: 0.5, klang: (n) => Klang.instanz.spiele(n == 4 ? 'tisch_knoechel' : 'hand_blatt', varianten: n == 4 ? 1 : 3, laut: 0.5))),
    Augenblick(zeile: 2, nach: 1.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af6_pfeifen, Icons.music_note_rounded, mal: 3, ab: 0.7, pause: 0.5, klang: (n) => Klang.instanz.spiele('eigen_pfiff', varianten: 1, laut: 0.35, tonhoehe: const [1.0, 1.12, 0.94][n - 1]))),
    Augenblick(zeile: 3, nach: 2, schnitt: true, tat: Tat.halten((l) => l.ankunft_af6_standhalten, Icons.visibility_outlined, dauer: 4, ab: 0.7, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('ticken', varianten: 1, laut: 0.3 + 0.015 * n);
      if (n == 19) Klang.instanz.spiele('eigen_seufzt', varianten: 1, laut: 0.45);
    })),
    Augenblick(zeile: 4, nach: 2.8, tat: Tat.ziehen((l) => l.ankunft_af6_nebeneinander, Icons.compare_arrows_rounded, dauer: 2.6, weg: 0.65, ab: 1.4, klang: (n) {
      if (n == 7) Klang.instanz.spiele('morse_kurz', varianten: 1, laut: 0.35);
      if (n == 14) Klang.instanz.spiele('ding_poch', varianten: 1, laut: 0.6);
      if (n == 1) Klang.instanz.spiele('spule', varianten: 1, laut: 0.35);
    })),
  ];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _seite:
        _maleSeite(c, b, a);
      case _ausrede:
        _maleAusrede(c, b, a);
      case _blick:
        _maleBlick(c, b, a);
      case _toene:
        _maleToene(c, b, a);
      default:
        _maleMaschinen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Acht verschiedene Kaffeemaschinen

  /// Eine von acht Maschinen, die Mitte unten in [o]: Filter, Kanne, Siebträger, Mühle.
  static void _maschine(Canvas c, Offset o, int art, double t, double g) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..translate(0.25 * math.sin(t * 34 + art), 0);
    final f = const [Color(0xFFE85D75), Color(0xFF5CC8B0), Color(0xFFFFC34A), Color(0xFF7ABBE8), Color(0xFFB98AE0), Color(0xFFFF8A5C), Color(0xFF8FB04A), Color(0xFFC9A27A)][art % 8], tief = mische(f, Colors.black, 0.25);
    switch (art % 4) {
      case 0:
        // Filtermaschine mit Kanne.
        c
          ..drawRRect(RRect.fromLTRBR(-4, -10, 4, -7, const Radius.circular(0.8)), Paint()..color = f)
          ..drawRect(const Rect.fromLTRB(-4, -8, -1.6, 0), Paint()..color = tief)
          ..drawRect(const Rect.fromLTRB(-4, -1, 4, 0), Paint()..color = f)
          ..drawPath(Path()..moveTo(-0.8, -5.4)..lineTo(3, -5.4)..lineTo(3.6, -1)..lineTo(-1.2, -1)..close(), Paint()..color = const Color(0x99EAF4F8))
          ..drawRect(Rect.fromLTRB(-1, -1 - 2.6 * (0.6 + 0.4 * math.sin(t)), 3.4, -1), Paint()..color = const Color(0xFF5E3A24));
      case 1:
        // Espressokanne vom Herd.
        c
          ..drawPath(Path()..moveTo(-2.6, 0)..lineTo(2.6, 0)..lineTo(1.6, -4.4)..lineTo(-1.6, -4.4)..close(), Paint()..color = tief)
          ..drawPath(Path()..moveTo(-1.6, -4.4)..lineTo(1.6, -4.4)..lineTo(2.8, -9)..lineTo(-2.4, -9)..close(), Paint()..color = f)
          ..drawPath(Path()..moveTo(-2.4, -9)..lineTo(0.2, -10.6)..lineTo(2.8, -9)..close(), Paint()..color = tief)
          ..drawPath(Path()..moveTo(2.4, -8.4)..lineTo(4.4, -7.8)..lineTo(3.8, -4), strich(Garten.tinte, 0.9));
      case 2:
        // Siebträger mit Hebel.
        c
          ..drawRRect(RRect.fromLTRBR(-4.4, -9, 4.4, -5, const Radius.circular(1)), Paint()..color = f)
          ..drawRect(const Rect.fromLTRB(-4, -5, -2, 0), Paint()..color = tief)
          ..drawRect(const Rect.fromLTRB(-4.4, -1, 4.4, 0), Paint()..color = tief)
          ..drawLine(const Offset(0.6, -5), const Offset(0.6, -2.6), strich(const Color(0xFF5E3A24), 0.6))
          ..drawRRect(RRect.fromLTRBR(-0.8, -2.8, 2, -1, const Radius.circular(0.3)), Paint()..color = Garten.creme)
          ..drawLine(const Offset(2.6, -9), Offset(4.6, -13 + math.sin(t * 2)), strich(Garten.tinte, 0.7));
      default:
        // Mühle mit Kurbel.
        c
          ..drawRect(const Rect.fromLTRB(-3, -5.4, 3, 0), Paint()..color = f)
          ..drawRect(const Rect.fromLTRB(-2, -2.6, 2, -0.8), Paint()..color = tief)
          ..drawPath(Path()..moveTo(-2.6, -5.4)..quadraticBezierTo(0, -10, 2.6, -5.4)..close(), Paint()..color = tief)
          ..drawLine(const Offset(0, -7.6), Offset(4 * math.cos(t * 6), -9.4), strich(Garten.tinte, 0.7))
          ..drawCircle(Offset(4 * math.cos(t * 6), -9.8), 0.8, Paint()..color = Garten.rot);
    }
    for (var i = 0; i < 2; i++) {
      final z = (t * 0.7 + i * 0.5 + art * 0.17) % 1;
      c.drawPath(Path()..moveTo(-1 + 2.0 * i, -11.4 - 5 * z)..quadraticBezierTo(0.4 + 2.0 * i, -13 - 5 * z, -0.8 + 2.0 * i, -14.6 - 5 * z), strich(Garten.creme.withValues(alpha: 0.7 * math.sin(z * math.pi)), 0.7));
    }
    c.restore();
  }

  void _maleMaschinen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.12 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Garten.heim(c, b, m, t, an: 0.32, regnet: 0);
    // Acht Schläfer, jeder klingt anders.
    final d = weit ? 15.4 : 15.0, zeilen = weit ? 1 : 2;
    for (var i = 0; i < 8; i++) {
      final zeile = weit ? 0 : i ~/ 4, k = weit ? i : i % 4, x = m + (k - (weit ? 3.5 : 1.5)) * d - 2, y = weit ? 4.0 + (i.isOdd ? 1.6 : 0) : -7.0 + 17.0 * zeile, an = n > i ~/ 2 ? (n == i ~/ 2 + 1 ? Curves.easeOutBack.transform(sanft(da, 0.12 * (i % 2), 0.4 + 0.12 * (i % 2))) : 1.0) : 0.0, atmet = math.sin(t * (1.2 + 0.1 * i) + i);
      Haus.stuhl(c, x - 0.6, boden: y);
      Garten.alle[i].sitze(c, Offset(x, y), zeit: t + i, licht: 0.72, nickt: 0.34 + 0.05 * atmet, beugt: 0.06 + 0.02 * atmet, augenZu: true, hand: const Offset(5, -12.8), andere: const Offset(4.4, -12.6));
      if (an > 0) {
        _maschine(c, Offset(x + 1, y - (weit ? 31 : 27) + 0.4 * atmet), i, t, an * (weit ? 0.95 : 0.8));
      } else {
        final z = (t * 0.3 + i * 0.27) % 1, o = Offset(x + 2 + 3 * z, y - 27 - 6 * z), g = 0.8 + 0.7 * z;
        c.drawPath(Path()..moveTo(o.dx - g, o.dy - g)..lineTo(o.dx + g, o.dy - g)..lineTo(o.dx - g, o.dy + g)..lineTo(o.dx + g, o.dy + g), strich(Garten.creme.withValues(alpha: 0.7 * math.sin(z * math.pi)), 0.45));
      }
    }
    if (zeilen == 1) schein(c, Offset(m, -14), 60, Garten.warm, 0.12);
    c.restore();
  }

  // ------------------------------------------------------------------ Seite neun, danach kommt elf

  static const _maschinenschrift = TextStyle(fontFamily: MSchriftFamilie.papierMaschine, height: 1);
  static const _marlies = LookDef(coat: '#8EC3DC', hat: 'none', hair: '#e9e4dc', skin: '#f2d2bd');

  void _maleSeite(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, oy = weit ? -28.0 : -35.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF7A4F38));
    for (var i = -1; i < 12; i++) {
      c.drawLine(Offset(-2, -b.hoch + 11.0 * i), Offset(b.breit + 2, -b.hoch + 11.0 * i + 1), strich(const Color(0xFF64402D), 0.8));
    }
    schein(c, Offset(m - 26, oy - 12), 74, Garten.warm, 0.5);
    c
      ..save()
      ..translate(m, oy)
      ..rotate(0.02);
    final hb = weit ? 17.0 : 15.0;
    // Der Bericht, geklammert. Man blättert nach oben weg.
    const zahlen = [7, 8, 9, 11];
    void blatt(int k) {
      final r = Rect.fromLTRB(-hb, -21, hb, 24);
      c
        ..drawRect(r.shift(const Offset(0.8, 1.2)), Paint()..color = const Color(0x44000000))
        ..drawRect(r, Paint()..color = Garten.papier);
      for (var i = 0; i < 7; i++) {
        Burg.zeile(c, Offset(-hb + 4, -14 + 4.6 * i), (hb * 2 - 8) * (0.66 + 0.3 * wuerfel(i + k * 9)), const Color(0xFF6A6480), saat: i + k * 11, d: 0.6);
      }
      c.drawLine(Offset(-hb + 4, 18), Offset(hb - 4, 18), strich(const Color(0x446A6480), 0.4));
      schreibe(c, '${zahlen[k]}', const Offset(0, 21), gross: 4.4, farbe: Garten.tinte, stil: _maschinenschrift);
    }

    final jetzt = math.min(n, 3);
    blatt(jetzt);
    if (n > 0 && n <= 3 && da < 0.6) {
      final z = sanft(da, 0, 0.6), h = math.cos(z * math.pi * 0.62);
      c
        ..save()
        ..translate(0, -21)
        ..scale(1, math.max(0.02, h))
        ..translate(0, 21);
      blatt(n - 1);
      c.restore();
    }
    c
      ..drawRRect(RRect.fromLTRBR(-5, -24, 5, -19.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFF8E98B0))
      ..drawRRect(RRect.fromLTRBR(-3, -26, 3, -23, const Radius.circular(1)), strich(const Color(0xFFB9C4D8), 0.8));
    // Beim vierten Mal liegt der Finger auf der Zahl.
    if (n >= 3) {
      final w = n >= 4 ? sanft(da, 0, 0.3) : 0.0, tipp = n >= 4 ? stoss(da - 0.25, 0.3) : 0.0;
      c.drawCircle(const Offset(0, 20.8), 4.6, strich(Garten.rot.withValues(alpha: 0.9 * w), 0.8));
      if (w > 0) {
        final h = Offset(5.4 + 16 * (1 - w), 24.4 + 14 * (1 - w) - 1.6 * tipp);
        const haut = Color(0xFFF2D2BD);
        c
          ..drawLine(h + const Offset(12, 13), h + const Offset(40, 40), strich(const Color(0xFF8EC3DC), 12))
          ..drawOval(Rect.fromCenter(center: h + const Offset(8.8, 8.6), width: 12, height: 11.4), Paint()..color = haut)
          ..drawLine(h + const Offset(5.4, 5.6), h, strich(haut, 3.4))
          ..drawLine(h + const Offset(-0.4, -0.5), h + const Offset(0.8, 0.8), strich(const Color(0xFFE88AA0), 1.5));
      }
    }
    c.restore();
    // Und zwischen neun und elf fällt die Lücke auf: ein leerer Umriss daneben.
    if (n >= 4) {
      final w = sanft(da, 0.6, 1), o = Offset(m - (weit ? 42 : 0), weit ? oy : oy - 33), g = weit ? 1.0 : 0.0;
      if (g > 0) {
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(-0.08 + 0.02 * math.sin(t * 1.4));
        for (var i = 0; i < 10; i++) {
          final x = -14 + 28 * (i + 0.2) / 10;
          c
            ..drawLine(Offset(x, -19), Offset(x + 1.8, -19), strich(Garten.creme.withValues(alpha: 0.8 * w), 0.7))
            ..drawLine(Offset(x, 19), Offset(x + 1.8, 19), strich(Garten.creme.withValues(alpha: 0.8 * w), 0.7))
            ..drawLine(Offset(-14, -19 + 3.8 * i), Offset(-14, -17 + 3.8 * i), strich(Garten.creme.withValues(alpha: 0.8 * w), 0.7))
            ..drawLine(Offset(14, -19 + 3.8 * i), Offset(14, -17 + 3.8 * i), strich(Garten.creme.withValues(alpha: 0.8 * w), 0.7));
        }
        schreibe(c, '10', Offset.zero, gross: 10, farbe: Garten.creme, alpha: 0.8 * w, stil: _maschinenschrift);
        c.restore();
      }
      final z = Garten.zitate(saetze[1]);
      blase(c, Offset(m + (weit ? 27 : 13), weit ? -26 : oy + 27), zweizeilig(z.last), sanft(da, 0.4, 0.7), gross: weit ? 3.6 : 3.4, links: !weit, drunter: !weit);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Es war nicht wichtig

  void _maleAusrede(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.3 : 1), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, y = weit ? -22.0 : -34.0, g = weit ? 1.05 : 1.2, wohin = n == 0 ? 0.0 : const [1.0, -1.0, 0.2][(n - 1) % 3] * sanft(da, 0, 0.25) + (n > 1 ? const [0.0, 1.0, -1.0][n - 1] * (1 - sanft(da, 0, 0.25)) : 0);
    Haus.buero(c, b, m, hell: 0.4);
    Haus.lampe(c, b, m + (weit ? 34 : 18), weit ? -40 : -58);
    c
      ..save()
      ..translate(m, y)
      ..rotate(0.05 * wohin);
    Nachtzug.gesicht(c, Offset.zero, look, t, g: g, rot: 0.25 + 0.12 * n, zu: (t % 2.3) < 0.12 ? 1 : 0, mund: n > 0 ? 0.8 * stoss(da, 0.45) : 0);
    // Die Augen schauen überallhin, nur nicht nach vorn.
    if ((t % 2.3) >= 0.12) {
      for (final s in const [-3.8, 3.8]) {
        c
          ..drawOval(Rect.fromCenter(center: Offset(s, 1.5) * g, width: 3.1 * g, height: 2.1 * g), Paint()..color = Colors.white)
          ..drawCircle(Offset(s + 0.95 * wohin, 1.5 - 0.35 * n.sign) * g, 0.85 * g, Paint()..color = Garten.tinte);
      }
    }
    // Ein Schweißtropfen verrät alles.
    final z = (t * 0.35) % 1;
    c.drawPath(
      Path()
        ..moveTo(8.4 * g, (-6 + 10 * z) * g)
        ..quadraticBezierTo(9.6 * g, (-3.6 + 10 * z) * g, 8.4 * g, (-3.2 + 10 * z) * g)
        ..quadraticBezierTo(7.2 * g, (-3.6 + 10 * z) * g, 8.4 * g, (-6 + 10 * z) * g),
      Paint()..color = const Color(0xFFBFE6F7).withValues(alpha: (n > 0 ? 0.95 : 0.0) * math.sin(z * math.pi)),
    );
    c.restore();
    for (var i = 0; i < n; i++) {
      final z = i == n - 1 ? da : da + 0.6 * (n - 1 - i);
      if (z < 1.8) Villa.note(c, Offset(m + (8 + 9 * z) * (i.isEven ? 1 : -1), y + 4 - 13 * z), math.sin((z / 1.8).clamp(0.0, 1.0) * math.pi), g: 1.3, paar: i == 1);
    }
    if (n == 0) blase(c, Offset(m + 9, y - 8), weit ? zitat(2) : zweizeilig(zitat(2)), sanft(a.her(_ausrede), 0.2, 0.5), gross: 3.4);
    c.restore();
  }

  // ------------------------------------------------------------------ Wie nur Marlies es kann

  void _maleBlick(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, p = a.anteil(_blick), f = a.fertigHer(_blick), b = Villa.naeher(c, b0, (weit ? 1.22 : 1) * (1 + 0.24 * p)), m = b.breit / 2, t = a.zeit, y = weit ? -22.0 : -32.0, g = weit ? 1.05 : 1.12;
    Haus.buero(c, b, m, hell: 0.45);
    // Je länger es dauert, desto stiller wird das Zimmer.
    Villa.dunkel(c, b, Offset(m, y), 40 - 10 * p, 0.55 * p);
    c.drawCircle(Offset(m, y - 16.6 * g), 4.6 * g, Paint()..color = const Color(0xFFE9E4DC));
    final zwinkert = f > 0.9 && f < 1.15 ? 1.0 : 0.0;
    Nachtzug.gesicht(c, Offset(m, y), _marlies, t, g: g, zu: 0.18 + 0.12 * p);
    c
      ..save()
      ..translate(m, y)
      ..scale(g)
      // Glatt gekämmt, in der Mitte gescheitelt.
      ..drawPath(Path()..moveTo(-10.6, -1)..cubicTo(-12, -12, -6, -17, 0, -17)..cubicTo(6, -17, 12, -12, 10.6, -1)..quadraticBezierTo(9, -8.4, 0, -11)..quadraticBezierTo(-9, -8.4, -10.6, -1)..close(), Paint()..color = const Color(0xFFEDE8E0))
      ..drawPath(Path()..moveTo(0, -17)..quadraticBezierTo(0.8, -14, 0, -11), strich(const Color(0xFFCFC8BC), 0.5));
    // Die Brille rutscht mit jeder Sekunde ein Stück tiefer. Darüber: der Blick.
    final by = 2.2 + 2.4 * p, gold = strich(const Color(0xFFD7AE5C), 0.7);
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawPath(Path()..moveTo(s * 1.4, by)..quadraticBezierTo(s * 1.6, by + 3.6, s * 4, by + 3.6)..quadraticBezierTo(s * 6.6, by + 3.6, s * 6.6, by)..close(), Paint()..color = const Color(0x44DCEBF2))
        ..drawPath(Path()..moveTo(s * 1.4, by)..quadraticBezierTo(s * 1.6, by + 3.6, s * 4, by + 3.6)..quadraticBezierTo(s * 6.6, by + 3.6, s * 6.6, by)..close(), gold)
        ..drawLine(Offset(s * 6.6, by), Offset(s * 9.6, by - 1.4), gold)
        // Eine Braue geht hoch.
        ..drawPath(Path()..moveTo(s * 1.8, -1.7 - (s > 0 ? 2.6 * p : -0.5 * p))..quadraticBezierTo(s * 4, -3.4 - (s > 0 ? 3.4 * p : -0.4 * p), s * 6.2, -1.8 - (s > 0 ? 1.8 * p : 0)), strich(const Color(0xFFCFC8BC), 1));
    }
    c.drawLine(Offset(-1.4, by), Offset(1.4, by), gold);
    if (zwinkert > 0) c.drawArc(Rect.fromCenter(center: const Offset(3.8, 1.4), width: 3.4, height: 2), 0.2, 2.7, false, strich(Garten.tinte, 0.6));
    c.restore();
    // Am unteren Rand schrumpfst du zusammen.
    final dy = weit ? 16.0 : 13.0, klein = 1 - 0.3 * p, x = m + (weit ? 40 : 18);
    c
      ..save()
      ..translate(x, dy)
      ..scale(-1.15 * (2 - klein) + 0.15, 1.3 * klein);
    _du(c, t, p);
    c.restore();
    c.restore();
  }

  /// Du von hinten, nur Kopf und Schultern.
  void _du(Canvas c, double t, double p) {
    final mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16)), haar = Color(0xFF000000 | int.parse(look.hair.substring(1), radix: 16));
    c
      ..drawPath(Path()..moveTo(-15, 8)..quadraticBezierTo(-14, -9, -4, -11)..lineTo(4, -11)..quadraticBezierTo(14, -9, 15, 8)..close(), Paint()..color = mische(mantel, Garten.tinte, 0.3))
      ..drawOval(Rect.fromLTRB(-7, -25 + 3 * p, 7, -9 + 2 * p), Paint()..color = mische(haar, Garten.tinte, 0.2));
  }

  // ------------------------------------------------------------------ Vier nach zehn, sieben nach zehn

  void _maleToene(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(_toene), f = a.fertigHer(_toene), l = weit ? m - 58 : m - 28, r = weit ? m + 58 : m + 28, y1 = weit ? -40.0 : -50.0, y2 = weit ? -14.0 : -20.0;
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFF2B2A48));
    for (var i = -1; i < 12; i++) {
      c.drawLine(Offset(-2, -b.hoch + 11.0 * i), Offset(b.breit + 2, -b.hoch + 11.0 * i + 1), strich(const Color(0xFF25243F), 0.8));
    }
    schein(c, Offset(m, -28), 80, Garten.warm, 0.24);
    // Eine Minute ist überall gleich breit: 22:00 bis 22:10.
    double x(double minute) => l + (r - l) * minute / 10;
    final kopf = l + (r - l) * p;
    // Oben der Papierstreifen: eine ruhige Linie, um vier nach zehn ein Zacken.
    c
      ..drawRect(Rect.fromLTRB(l - 30, y1 - 9, r + 30, y1 + 9), Paint()..color = Garten.papier)
      ..drawRect(Rect.fromLTRB(l - 30, y1 - 9, r + 30, y1 - 8), Paint()..color = const Color(0xFFE2D6B4));
    for (var i = -3; i <= 13; i++) {
      c.drawLine(Offset(x(i.toDouble()), y1 - 8), Offset(x(i.toDouble()), y1 + 9), strich(const Color(0x33B4533C), 0.3));
      c.drawCircle(Offset(x(i + 0.5), y1 + 7.6), 0.6, Paint()..color = const Color(0xFF2B2A48));
    }
    final linie = Path()..moveTo(l - 30, y1 + 2);
    for (var i = 0; i <= 200; i++) {
      final mi = 10.0 * i / 200, px = x(mi);
      if (px > kopf) break;
      final zack = (mi - 4).abs() < 0.16 ? 8 * (1 - (mi - 4).abs() / 0.16) : 0.0;
      linie.lineTo(px, y1 + 2 - zack + 0.3 * math.sin(i * 1.9));
    }
    c.drawPath(linie, strich(const Color(0xFFC43A4A), 0.6));
    // Unten das Tonband: Wellen, um sieben nach zehn ein dumpfer Schlag.
    c
      ..drawRect(Rect.fromLTRB(l - 30, y2 - 8, r + 30, y2 + 8), Paint()..color = const Color(0xFF6E4A3A))
      ..drawRect(Rect.fromLTRB(l - 30, y2 - 8, r + 30, y2 - 7), Paint()..color = const Color(0xFF8E6450));
    for (var i = 0; i <= 90; i++) {
      final mi = 10.0 * i / 90, px = x(mi);
      if (px > kopf) break;
      final schlag = math.exp(-math.pow((mi - 7) * 2.6, 2).toDouble()), h = 0.5 + 0.8 * wuerfel(i) + 5.6 * schlag;
      c.drawLine(Offset(px, y2 - h), Offset(px, y2 + h), strich(mische(const Color(0xFFD9B9A0), const Color(0xFFFFD35C), schlag), 0.6));
    }
    // Der Lesekopf läuft mit deiner Hand.
    if (p > 0.01 && p < 0.99) c.drawLine(Offset(kopf, y1 - 12), Offset(kopf, y2 + 11), strich(const Color(0xFF7DE6F7), 0.7));
    final eins = sanft(p, 0.4, 0.5), zwei = sanft(p, 0.7, 0.8);
    void uhr(Offset o, String text, double an) {
      if (an <= 0) return;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 15 * an, height: 6 * an), const Radius.circular(1.4)), Paint()..color = Garten.creme);
      if (an > 0.5) schreibe(c, text, o, gross: 3.9 * an, farbe: Garten.tinte, stil: _maschinenschrift);
    }

    uhr(Offset(x(4), y1 - 13), '22:04', eins);
    uhr(Offset(x(7), y2 + 12.4), '22:07', zwei);
    // Jeder fragt beim anderen nach. Dort ist nichts.
    void nichts(Offset von, Offset hin, double an) {
      if (an <= 0) return;
      for (var i = 0; i < 6; i++) {
        final w = (i + 0.3) / 6;
        if (w > an) break;
        final o = Offset.lerp(von, hin, w)!, q = Offset.lerp(von, hin, w + 0.09)!;
        c.drawLine(o, q, strich(Garten.creme.withValues(alpha: 0.8), 0.5));
      }
      final w = sanft(an, 0.8, 1);
      c.drawCircle(hin, 4.6 * w, strich(Garten.creme, 0.7));
      if (w > 0.5) schreibe(c, '?', hin + const Offset(0, 0.4), gross: 5.4, farbe: Garten.creme, stil: Burg.hand, winkel: 0.1 * math.sin(t * 2));
    }

    nichts(Offset(x(4), y1 + 9), Offset(x(4), y2), math.max(sanft(p, 0.5, 0.75), 0));
    nichts(Offset(x(7), y2 - 8), Offset(x(7), y1 + 2), f > 0 ? sanft(f, 0, 0.7) : 0);
    c.restore();
  }
}
