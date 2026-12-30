import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'pinsel.dart';
import 'stand.dart';

/// Abendfrieden: eine dünne Mappe zwischen den Jahren, eine getrocknete Blüte, und auf einmal ist August. Durch die
/// Unterführung ins Grüne, ein Preisschild am Gummistiefel und ein Mann, der dich nachmisst.
class AnkunftAbendfrieden extends Ankunftsbild {
  AnkunftAbendfrieden(super.look);

  static const _buero = 0, _mappe = 1, _weg = 2, _hut = 3, _tor = 4;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_gartenfrueh', 'atmo_garten'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 0.4, klang: () => Klang.instanz.spiele('ding_buch', laut: 0.6, nach: const Duration(milliseconds: 3300))),
    Augenblick(
      zeile: 1,
      nach: 3.2,
      tat: Tat.tippen((l) => l.ankunft_af_mappe, Icons.folder_open_rounded, mal: 1, ab: 0.7, klang: (_) {
        Klang.instanz.spiele('hand_blatt', laut: 0.7);
        Klang.instanz.einmal('szene_bienentief', laut: 0.6, nach: const Duration(milliseconds: 1300));
      }),
    ),
    Augenblick(
      zeile: 2,
      nach: 0.8,
      tat: Tat.halten((l) => l.auftakt_losgehen, Icons.directions_walk_rounded, dauer: 11, klang: (n) {
        Klang.instanz.spiele('schritt_kies', varianten: 5, laut: 0.5, spuerbar: false);
        if (n == 5) Klang.instanz.spiele('els_faehrt_weg', laut: 0.6);
      }),
    ),
    Augenblick(
      zeile: 3,
      nach: 1.4,
      tat: Tat.tippen((l) => l.ankunft_af_preis, Icons.sell_outlined, mal: 1, ab: 2.6, klang: (_) => Klang.instanz.spiele('faden_reisst', varianten: 3, laut: 0.7)),
    ),
    Augenblick(
      zeile: 4,
      nach: 3.4,
      tat: Tat.tippen((l) => l.ankunft_af_still, Icons.accessibility_new_rounded, mal: 1, ab: 4.4, klang: (_) => Klang.instanz.einmal('szene_zollstock', laut: 0.9, nach: const Duration(milliseconds: 250))),
    ),
  ];

  late final _du = Fussgaenger(look, karton: false);
  late final _sommer = Fussgaenger(look, karton: false, schal: false);
  static final _marlies = Fussgaenger(const LookDef(coat: '#8FB3D9', skin: '#efd0b4', hair: '#c9a86a', hat: 'bun', outfit: 'dress'), karton: false, schal: false);
  static final _halm = Fussgaenger(const LookDef(coat: '#6d7a4e', skin: '#ecc9a8', hair: '#c4bfb2', hat: 'cap'), karton: false, schal: false);

  static const _stroh = Color(0xFFEBCB74), _gras = Color(0xFF6FA844), _laub = Color(0xFF3F8A4A);
  static final _hecke = aufnahme(_maleHecke);
  static final _damm = aufnahme(_maleDamm);
  static final _garten = aufnahme(_maleGarten);
  static final _fern = aufnahme(_maleFern);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    if (a.i == _buero) return _maleBuero(c, s, a);
    if (a.i == _mappe) return _maleMappe(c, s, a);
    _maleSommer(c, s, a);
  }

  // ------------------------------------------------------------------ Zwischen den Jahren

  void _maleBuero(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 70), schmal = s.width < s.height, t = a.zeit, her = a.her(_buero), m = b.breit * (schmal ? 0.5 : 0.48);
    c.drawRect(Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), Paint()..color = const Color(0xFF3B3348));
    for (var x = m % 9 - 9; x < b.breit; x += 9) {
      c.drawRect(Rect.fromLTRB(x, -b.hoch - 1, x + 4.5, 0), Paint()..color = const Color(0xFF41394F));
    }
    c.drawRect(Rect.fromLTRB(0, -13, b.breit, 1), Paint()..color = const Color(0xFF4F352E));
    for (var x = m % 11 - 11; x < b.breit; x += 11) {
      c.drawRect(Rect.fromLTRB(x + 1, -11, x + 10, -1.6), strich(const Color(0xFF3A2621), 0.5));
    }
    verlauf(c, Rect.fromLTRB(0, 0, b.breit, b.tief + 1), const [Color(0xFF6A4634), Color(0xFF3C2720), Color(0xFF1B1210)], const [0, 0.35, 1]);
    // Fenster: Schnee fällt auf die stille Straße.
    final f = Rect.fromLTRB(m - 17, -52, m + 13, -19);
    c
      ..drawRect(f.inflate(1.6), Paint()..color = const Color(0xFFEDE3CC))
      ..save()
      ..clipRect(f);
    verlauf(c, f, const [Color(0xFF1B2544), Color(0xFF40507E)]);
    for (var i = 0; i < 6; i++) {
      final x = f.left - 2 + i * 6.0, h = 8 + 8 * wuerfel(i + 3);
      c
        ..drawRect(Rect.fromLTRB(x, f.bottom - h, x + 5.6, f.bottom), Paint()..color = const Color(0xFF232C4C))
        ..drawPath(Path()..moveTo(x - 0.6, f.bottom - h)..lineTo(x + 2.8, f.bottom - h - 3.4)..lineTo(x + 6.2, f.bottom - h)..close(), Paint()..color = const Color(0xFFC7D4EA));
      if (i.isEven) c.drawRect(Rect.fromLTRB(x + 2, f.bottom - h + 2.4, x + 3.8, f.bottom - h + 5), Paint()..color = const Color(0xFFFFD98A));
    }
    for (var i = 0; i < 46; i++) {
      final y = f.top + (wuerfel(i) * 40 + t * (2.6 + 2 * wuerfel(i + 9))) % 36, x = f.left + (wuerfel(i + 70) * 34 + math.sin(t * 0.8 + i) * 1.4) % 32;
      c.drawCircle(Offset(x, y), 0.25 + 0.3 * wuerfel(i + 5), Paint()..color = const Color(0xE6FFFFFF));
    }
    c
      ..drawPath(Path()..moveTo(f.left, f.bottom)..quadraticBezierTo(m - 6, f.bottom - 4, f.right, f.bottom - 1)..lineTo(f.right, f.bottom)..close(), Paint()..color = const Color(0xFFEAF1FA))
      ..restore()
      ..drawRect(Rect.fromLTRB(m - 2.5, -52, m - 1.5, -19), Paint()..color = const Color(0xFFEDE3CC))
      ..drawRect(Rect.fromLTRB(m - 17, -37, m + 13, -36), Paint()..color = const Color(0xFFEDE3CC))
      ..drawRect(Rect.fromLTRB(m - 20, -18, m + 16, -16.4), Paint()..color = const Color(0xFFEDE3CC));
    // Ein Rest Weihnachten: der kleine Baum mit drei Kugeln.
    final bx = m + (schmal ? 25 : 40);
    schein(c, Offset(bx, -14), 15, const Color(0xFFFFD98A), 0.3);
    for (final (y, w) in const [(-3.4, 6.4), (-9.0, 5.0), (-14.0, 3.6)]) {
      c.drawPath(Path()..moveTo(bx - w, y)..lineTo(bx, y - 8.4)..lineTo(bx + w, y)..close(), Paint()..color = const Color(0xFF2F6A4A));
    }
    c.drawRect(Rect.fromLTRB(bx - 2.6, -3.6, bx + 2.6, 0.8), Paint()..color = const Color(0xFFA8483C));
    for (final (i, (dx, y)) in const [(-3.0, -5.4), (2.6, -8.0), (-0.8, -13.4), (3.4, -4.8)].indexed) {
      c.drawCircle(Offset(bx + dx, y), 0.9, Paint()..color = [const Color(0xFFE85D75), const Color(0xFFFFD35C)][i % 2]);
    }
    for (var i = 0; i < 5; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(bx - 6 + 3 * i, 1.6 + (i % 2)), width: 1.2, height: 0.4), Paint()..color = const Color(0xFF2F6A4A));
    }
    // Lampe über dem Tisch.
    final lampe = Offset(m + 1, -44);
    c
      ..drawLine(Offset(lampe.dx, -b.hoch - 1), lampe, strich(const Color(0xFF17131A), 0.4))
      ..drawPath(Path()..moveTo(lampe.dx - 3, lampe.dy + 5)..lineTo(lampe.dx + 3, lampe.dy + 5)..lineTo(lampe.dx + 26, 2)..lineTo(lampe.dx - 26, 2)..close(), Paint()..shader = ui.Gradient.linear(lampe, Offset(lampe.dx, 2), const [Color(0x66FFE2A0), Color(0x0AFFE2A0)]))
      ..drawPath(Path()..moveTo(lampe.dx - 6.4, lampe.dy + 5)..quadraticBezierTo(lampe.dx, lampe.dy - 5, lampe.dx + 6.4, lampe.dy + 5)..close(), Paint()..color = const Color(0xFF2F6A5A));

    // Du sitzt nicht, du stehst am Tisch und wartest, dass etwas passiert.
    c
      ..save()
      ..translate(m - (schmal ? 17 : 20), 1.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.8, zeit: t, nickt: her > 3.2 ? 0.2 : 0.02, hand: const Offset(4.8, -13.4));
    c.restore();
    // Tisch: sieben dicke Mappen, und gleich eine dünne.
    c
      ..drawRect(Rect.fromLTRB(m - 15, -11.4, m + 17, -9.8), Paint()..color = const Color(0xFF9A6540))
      ..drawRect(Rect.fromLTRB(m - 13, -9.8, m - 4, 1.6), Paint()..color = const Color(0xFF7A4B2C))
      ..drawRect(Rect.fromLTRB(m + 6, -9.8, m + 15, 1.6), Paint()..color = const Color(0xFF7A4B2C));
    const dick = [Color(0xFF6B1F2A), Color(0xFF2E4A6B), Color(0xFFB4643A), Color(0xFFD6437F), Color(0xFF4A5A8C), Color(0xFF6A3A5A), Color(0xFF3C5A66)];
    for (var i = 0; i < 7; i++) {
      final y = -11.4 - i * 2.5, x = m + 5.6 + 0.7 * math.sin(i * 2.4);
      c
        ..drawRRect(RRect.fromLTRBR(x - 1, y - 2.3, x + 10, y, const Radius.circular(0.4)), Paint()..color = dick[i])
        ..drawRect(Rect.fromLTRB(x - 0.6, y - 1.7, x + 9.6, y - 0.7), Paint()..color = const Color(0xFFEFE6D0))
        ..drawRect(Rect.fromLTRB(x + 3, y - 2.3, x + 6, y), Paint()..color = const Color(0xFFF6EFDC));
    }
    // Marlies bringt sie herein.
    final kommt = sanft(her, 0.3, 2.6), legt = sanft(her, 2.7, 3.4), von = b.breit + 12, bis = m + 24.0, x = von + (bis - von) * kommt;
    c
      ..save()
      ..translate(x, 2)
      ..scale(-1, 1);
    _marlies.male(c, weg: (von - bis) * kommt, tempo: kommt > 0 && kommt < 1 ? 0.8 : 0, licht: 0.85, zeit: t, nickt: 0.14 * legt, beugt: 0.16 * stoss(her - 2.7, 1.2), hand: Offset(5 + 4 * stoss(her - 2.7, 1.2), -14.6), andere: Offset(4.4 + 4 * stoss(her - 2.7, 1.2), -13.6), inDerHand: legt < 0.6 ? (c) => c.drawRRect(RRect.fromLTRBR(-2.4, -4.4, 4.6, 1, const Radius.circular(0.4)), Paint()..color = const Color(0xFF8FB04A)) : null);
    c.restore();
    if (legt >= 0.6) {
      c
        ..drawRRect(RRect.fromLTRBR(m - 10, -12.2, m + 2, -11.3, const Radius.circular(0.3)), Paint()..color = const Color(0xFF8FB04A))
        ..drawRect(Rect.fromLTRB(m - 9.6, -11.9, m + 1.6, -11.6), Paint()..color = const Color(0xFFF6EFDC));
      final glanz = sanft(her, 3.4, 4.4);
      schein(c, Offset(m - 4, -13), 12, const Color(0xFFD9F08A), 0.4 * glanz * (0.8 + 0.2 * math.sin(t * 2)));
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Die Mappe

  void _maleMappe(Canvas c, Size s, Ankunftsstand a) {
    final schmal = s.width < s.height, k = (schmal ? s.width * 1.02 : s.height * 0.98) / 100, t = a.zeit, auf = a.mal > 0 ? sanft(a.seit, 0, 0.8) : 0.0, sommer = a.mal > 0 ? sanft(a.seit, 0.9, 3.0) : 0.0;
    // Der Tisch im Winterlicht, dann fällt der Sommer darauf.
    verlauf(c, Offset.zero & s, [mische(const Color(0xFF5A4038), const Color(0xFFC98F52), sommer), mische(const Color(0xFF2A1C1C), const Color(0xFF7A5230), sommer)]);
    for (var i = 0; i < 8; i++) {
      final y = s.height * (i + 0.3) / 8;
      c.drawLine(Offset(0, y), Offset(s.width, y + k), strich(const Color(0x33140A06), k * 0.5));
    }
    if (sommer > 0) {
      schein(c, Offset(s.width * 0.1, 0), s.longestSide * 0.9, const Color(0xFFFFE89A), 0.7 * sommer);
      // Schatten von Blättern wandern über das Holz.
      for (var i = 0; i < 9; i++) {
        final o = Offset(s.width * wuerfel(i), s.height * wuerfel(i + 20) * 0.9) + Offset(math.sin(t * 0.7 + i) * k * 3, math.cos(t * 0.6 + i) * k * 2), g = k * (10 + 8 * wuerfel(i + 40));
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(wuerfel(i + 3) * 6 + 0.06 * math.sin(t + i))
          ..drawPath(Path()..moveTo(-g, 0)..quadraticBezierTo(0, -g * 0.7, g, 0)..quadraticBezierTo(0, g * 0.7, -g, 0)..close(), Paint()..color = const Color(0xFF3A4A1C).withValues(alpha: 0.16 * sommer))
          ..restore();
      }
    }
    final kommt = Curves.easeOut.transform((a.her(_mappe) / 0.6).clamp(0.0, 1.0));
    c
      ..save()
      ..translate(s.width / 2 + (schmal ? 0 : k * 27 * auf), s.height * (schmal ? 0.33 : 0.4) + s.height * 0.5 * (1 - kommt))
      ..rotate(-0.04)
      ..scale(k);
    const deckel = Color(0xFF8FB04A), r = Rect.fromLTRB(-27, -37, 27, 37);
    c
      ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(1.8, 2.8)), const Radius.circular(1.4)), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.4)), Paint()..color = mische(deckel, Colors.black, 0.2))
      ..drawRect(const Rect.fromLTRB(-25.4, -35.4, 25.4, 35.6), Paint()..color = const Color(0xFFFBF4E0));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(-20, 18.0 + i * 3.4), Offset(i == 4 ? 4 : 20, 18.0 + i * 3.4), strich(const Color(0x55706858), 0.5));
    }
    _bluete(c, const Offset(0, -9), sommer, t);
    // Der Deckel klappt nach links auf.
    final w = math.cos(auf * math.pi);
    c
      ..save()
      ..translate(-27, 0)
      ..scale(w.abs() < 0.02 ? 0.02 : w, 1)
      ..drawRRect(RRect.fromLTRBR(0, -37, 54, 37, const Radius.circular(1.4)), Paint()..color = w > 0 ? deckel : const Color(0xFFE9DEC2));
    if (w > 0) {
      c
        ..drawRect(const Rect.fromLTRB(0, -37, 3.4, 37), Paint()..color = mische(deckel, Colors.black, 0.18))
        ..drawRRect(RRect.fromLTRBR(13, -20, 44, -4, const Radius.circular(0.8)), Paint()..color = const Color(0xFFFBF4E0))
        ..drawRRect(RRect.fromLTRBR(14, -19, 43, -5, const Radius.circular(0.5)), strich(const Color(0xFF6B5A3A), 0.4));
      schreibe(c, l.ankunft_af_schild, const Offset(28.5, -12), gross: 4.6, farbe: const Color(0xFF2B2430), stil: const TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1), breite: 28);
      // Zugebunden mit einer Schleife, die aufgeht.
      if (auf < 0.02) {
        c
          ..drawLine(const Offset(54, 6), const Offset(47, 6), strich(const Color(0xFFC9303A), 0.9))
          ..drawPath(Path()..moveTo(50, 6)..quadraticBezierTo(44, 0, 45, 6)..quadraticBezierTo(44, 12, 50, 6)..quadraticBezierTo(57, 0, 56, 6)..quadraticBezierTo(57, 12, 50, 6), strich(const Color(0xFFC9303A), 0.9));
      }
    }
    c
      ..restore()
      ..restore();
    // Blütenstaub in der Sonne, und eine Biene, die die Blüte für echt hält.
    if (sommer > 0) {
      for (var i = 0; i < 24; i++) {
        final x = s.width * ((wuerfel(i) + t * 0.012 * (1 + wuerfel(i + 7))) % 1), y = s.height * ((wuerfel(i + 50) + 0.03 * math.sin(t * 0.7 + i)) % 1);
        c.drawCircle(Offset(x, y), k * (0.25 + 0.4 * wuerfel(i + 2)), Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: 0.7 * sommer));
      }
      final z = a.seit * 0.9;
      _biene(c, Offset(s.width / 2 + (schmal ? 0 : k * 27) + math.cos(z) * k * (10 + 70 * (1 - sommer)), s.height * (schmal ? 0.24 : 0.3) + math.sin(z * 1.7) * k * 9), k * 1.5, t, math.sin(z) > 0);
    }
    vignette(c, Offset.zero & s);
  }

  static void _biene(Canvas c, Offset o, double g, double t, bool links) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g);
    final f = math.sin(t * 60).abs();
    c
      ..drawOval(Rect.fromLTRB(-1.2, -1.4 - 2.2 * f, 0.8, -0.6), Paint()..color = const Color(0xB3FFFFFF))
      ..drawOval(const Rect.fromLTRB(-2, -1.1, 1.6, 1.1), Paint()..color = const Color(0xFFFFC22E))
      ..drawRect(const Rect.fromLTRB(-1, -1, -0.4, 1), Paint()..color = const Color(0xFF2B2018))
      ..drawRect(const Rect.fromLTRB(0.1, -1.05, 0.7, 1.05), Paint()..color = const Color(0xFF2B2018))
      ..drawCircle(const Offset(1.7, 0), 0.7, Paint()..color = const Color(0xFF2B2018))
      ..restore();
  }

  /// Getrocknet ist sie braun und flach. In der Sonne fällt ihr ein, wie sie war.
  static void _bluete(Canvas c, Offset o, double wach, double t) {
    final blatt = mische(const Color(0xFFB98A4E), const Color(0xFFFFA62E), wach), ader = mische(const Color(0xFF8A6236), const Color(0xFFE27A12), wach), gruen = mische(const Color(0xFF7A7448), const Color(0xFF5E9A3C), wach), g = 1 + 0.12 * wach;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(0.03 * math.sin(t * 1.3) * wach)
      ..drawPath(Path()..moveTo(0, 2)..quadraticBezierTo(-3, 12, 2, 23), strich(gruen, 1.7))
      ..scale(g);
    for (var i = 0; i < 5; i++) {
      c
        ..save()
        ..rotate(i * math.pi * 2 / 5 - 0.1)
        ..drawPath(Path()..moveTo(-2.6, 0)..cubicTo(-8, -6, -5.6, -14, 0, -18)..cubicTo(5.6, -14, 8, -6, 2.6, 0)..close(), Paint()..color = i.isEven ? blatt : mische(blatt, ader, 0.25))
        ..drawPath(Path()..moveTo(0, 0)..lineTo(0, -14)..moveTo(0, -4)..lineTo(-3.4, -9)..moveTo(0, -4)..lineTo(3.4, -9), strich(ader, 0.4))
        ..restore();
    }
    c
      ..drawCircle(Offset.zero, 2.6, Paint()..color = mische(const Color(0xFF9A7040), const Color(0xFFFFD84A), wach))
      ..restore();
    // Zwei Streifen Klebeband.
    for (final (x, y, w) in const [(-1.0, 20.0, 0.2), (9.0, -13.0, -0.6)]) {
      c
        ..save()
        ..translate(o.dx + x, o.dy + y)
        ..rotate(w)
        ..drawRect(const Rect.fromLTRB(-6, -1.6, 6, 1.6), Paint()..color = const Color(0x8CF6E6A8))
        ..restore();
    }
  }

  // ------------------------------------------------------------------ Ein Samstag im August

  /// Vom Bahndamm (0 bis 110) durch die Unterführung ins Grüne, das Tor steht am Ende.
  static const _strecke = 206.0;

  void _maleSommer(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 70), schmal = s.width < s.height, t = a.zeit, w = a.anteil(_weg), weg = _strecke * w, x0 = b.breit * (schmal ? 0.24 : 0.3);
    final torX = _strecke + (schmal ? 40 : 46);
    // An den Stiefeln rückt das Bild ganz nah heran.
    final nah = a.i == _hut ? sanft(a.her(_hut), 1.2, 2.4) * (1 - (a.mal > 0 ? sanft(a.seit, 0.7, 1.5) : 0)) : 0.0;
    verlauf(c, Rect.fromLTRB(0, -b.hoch - 1, b.breit, 1), const [Color(0xFF4FB3E8), Color(0xFFA8DDF2), Color(0xFFFDF3C8)], const [0, 0.65, 1]);
    final sonne = Offset(b.breit * 0.82, -b.hoch * 0.82);
    schein(c, sonne, 34, const Color(0xFFFFF6C0), 0.9);
    c.drawCircle(sonne, 5.6, Paint()..color = const Color(0xFFFFFBE4));
    for (var i = 0; i < 3; i++) {
      final x = (i * 71.0 + t * 0.8 - weg * 0.06) % (b.breit + 60) - 30, y = -b.hoch * (0.62 + 0.13 * i);
      for (final (dx, dy, r) in const [(0.0, 0.0, 4.0), (5.4, -1.8, 5.4), (11.4, 0.0, 4.2)]) {
        c.drawCircle(Offset(x + dx, y + dy), r, Paint()..color = const Color(0xF2FFFFFF));
      }
      c.drawRect(Rect.fromLTRB(x - 1, y + 0.4, x + 13, y + 4), Paint()..color = const Color(0xF2FFFFFF));
    }
    final z = 1 + 1.9 * nah;
    c
      ..save()
      ..translate(x0 + (b.breit * 0.5 - x0) * nah, -b.hoch * 0.36 * nah)
      ..scale(z)
      ..translate(-x0, 5 * nah)
      ..save()
      ..translate(-((weg * 0.3) % 80), 0)
      ..drawPicture(_fern)
      ..restore();
    final hier = x0 - weg;
    c
      ..drawRect(Rect.fromLTRB(-40, 0, b.breit + 40, b.tief + 20), Paint()..color = _gras)
      ..drawRect(Rect.fromLTRB(-40, 2, b.breit + 40, 9), Paint()..color = const Color(0xFFDDBE88))
      ..drawRect(Rect.fromLTRB(-40, 9, b.breit + 40, 10), Paint()..color = const Color(0xFFC39F68));
    c.drawRect(Rect.fromLTRB(-40, 14, b.breit + 40, b.tief + 20), Paint()..color = const Color(0xFF558A38));
    if (hier + 130 > -4) {
      c
        ..save()
        ..translate(hier + 34, 0)
        ..drawPicture(_damm)
        ..restore();
      _zug(c, Offset(hier + 34, -38), t, w);
    }
    for (var i = 0; i < 6; i++) {
      final x = hier + 128 + i * 44.0;
      if (x > b.breit + 4 || x < -48 || i * 44 + 128 > torX - 48 && i * 44 + 128 < torX + 12) continue;
      c
        ..save()
        ..translate(x, 0)
        ..drawPicture(i.isEven ? _garten : _hecke)
        ..restore();
    }
    if (hier + torX < b.breit + 50) _dasTor(c, Offset(hier + torX, 0), t);
    // Kiesel und Gänseblümchen am Weg.
    for (var i = 0; i < 30; i++) {
      final x = ((i * 9.7 - weg) % 291) - 10;
      if (x > b.breit + 6) continue;
      c.drawCircle(Offset(x, 11 + 2 * wuerfel(i)), 0.6, Paint()..color = i % 3 == 0 ? const Color(0xFFFFE27A) : const Color(0xFFFFFFFF));
      c.drawOval(Rect.fromCenter(center: Offset(x + 4, 4 + 4 * wuerfel(i + 4)), width: 1.5, height: 0.7), Paint()..color = const Color(0xFFC39F68));
    }
    if (a.i == _tor) _herrHalm(c, Offset(hier + torX - 12, 3.6), a, t, x0 - (hier + torX - 12));
    _dich(c, Offset(x0, 4.4), a, weg, t, nah);
    if (hier + 60 > 0 && hier + 34 < b.breit) _dammVorn(c, Offset(hier + 34, 0), w);
    if (a.i == _tor && a.mal > 0) _zollstock(c, Offset(x0 + 6.4, 4), a.seit);
    // Schmetterlinge.
    if (w > 0.6) {
      for (var i = 0; i < 3; i++) {
        final o = Offset(b.breit * (0.3 + 0.25 * i) + 9 * math.sin(t * 0.7 + i * 2), -14 - 6 * i + 5 * math.sin(t * 1.3 + i)), f = 0.3 + 0.7 * math.sin(t * 14 + i).abs();
        for (final d in const [-1.0, 1.0]) {
          c.drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + d * 2.4 * f, o.dy - 1.8)..lineTo(o.dx + d * 1.9 * f, o.dy + 1.3)..close(), Paint()..color = const [Color(0xFFFFFFFF), Color(0xFFFFB13C), Color(0xFF8FC7F2)][i]);
        }
      }
    }
    c.restore();
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  static void _maleFern(Canvas c) {
    c.drawPath(huegel(-20, 420, 9, 5, 40 / math.pi, 1), Paint()..color = const Color(0xFFA9CF8C));
    c.drawPath(huegel(-20, 420, 4, 4, 40 / math.pi / 2, 3), Paint()..color = const Color(0xFF86BA66));
    for (var i = 0; i < 11; i++) {
      final x = i * 40.0 - 10;
      c
        ..drawRect(Rect.fromLTRB(x + 7.4, -9, x + 8.6, 0), Paint()..color = const Color(0xFF7A6A4A))
        ..drawOval(Rect.fromLTRB(x + 3.6, -22, x + 12.4, -7), Paint()..color = const Color(0xFF6CA653))
        ..drawOval(Rect.fromLTRB(x + 23, -14, x + 33, -2), Paint()..color = const Color(0xFF78B05C));
    }
  }

  /// Der Bahndamm mit dem dunklen Bogen, der ins Grüne führt. Der Bogen liegt zwischen 24 und 56.
  static void _maleDamm(Canvas c) {
    c
      ..drawPath(Path()..moveTo(-60, 0)..lineTo(-22, -34)..lineTo(102, -34)..lineTo(140, 0)..close(), Paint()..color = const Color(0xFF7FAE58))
      ..drawPath(Path()..moveTo(-22, -34)..lineTo(102, -34)..lineTo(106, -30)..lineTo(-27, -30)..close(), Paint()..color = const Color(0xFF9FC96F));
    for (var i = 0; i < 40; i++) {
      final x = -40 + i * 4.4, y = -4 - 24 * wuerfel(i);
      if (x > 14 && x < 66 || x < -22 && y < -20) continue;
      c.drawCircle(Offset(x, y), 0.7, Paint()..color = i.isEven ? const Color(0xFFFFE27A) : const Color(0xFFE88AB0));
    }
    c
      ..drawRect(const Rect.fromLTRB(-30, -37, 110, -34), Paint()..color = const Color(0xFF8A7F78))
      ..drawRect(const Rect.fromLTRB(-30, -38, 110, -37), Paint()..color = const Color(0xFF4A4448))
      ..drawRect(const Rect.fromLTRB(18, -35, 62, 3), Paint()..color = const Color(0xFFA2584A));
    for (var y = -34.0; y < 2; y += 2.6) {
      for (var x = 18.0; x < 62; x += 5) {
        if (wuerfel(x + y * 3) > 0.6) c.drawRect(Rect.fromLTWH(x, y, 4.4, 2), Paint()..color = const Color(0xFFB66A58));
      }
    }
    c.drawPath(Path()..moveTo(24, 10)..lineTo(24, -16)..arcToPoint(const Offset(56, -16), radius: const Radius.circular(16))..lineTo(56, 10)..close(), Paint()..shader = ui.Gradient.linear(const Offset(24, 0), const Offset(56, 0), const [Color(0xFF2A1E2C), Color(0xFF3E3040), Color(0xFFBFE08A)], const [0, 0.55, 1]));
    c.drawPath(Path()..moveTo(23, 3)..lineTo(23, -16)..arcToPoint(const Offset(57, -16), radius: const Radius.circular(17))..lineTo(57, 3), strich(const Color(0xFFD9C9B0), 1.8));
  }

  /// Der vordere Rand des Bogens verdeckt dich, solange du drin bist, und ein Tropfen fällt.
  static void _dammVorn(Canvas c, Offset o, double w) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(20, -16, 24.6, 10), Paint()..color = const Color(0xFFA2584A))
      ..drawRect(const Rect.fromLTRB(20, -17, 25.4, -15.4), Paint()..color = const Color(0xFFD9C9B0))
      ..restore();
  }

  /// Ein kurzer roter Zug fährt oben vorbei, wenn du auf den Bogen zugehst.
  static void _zug(Canvas c, Offset o, double t, double w) {
    final z = (w - 0.02) / 0.3;
    if (z <= 0 || z >= 1) return;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(o.dx - 60, o.dy - 30, o.dx + 140, o.dy + 1))
      ..translate(o.dx - 120 + z * 290, o.dy);
    for (var i = 0; i < 3; i++) {
      final x = i * 32.0;
      c
        ..drawRRect(RRect.fromLTRBR(x, -15, x + 30.6, -2, const Radius.circular(1.6)), Paint()..color = const Color(0xFFC8433C))
        ..drawRect(Rect.fromLTRB(x, -6.4, x + 30.6, -5.2), Paint()..color = const Color(0xFFF7F1E4))
        ..drawRRect(RRect.fromLTRBR(x + 1, -16.2, x + 29.6, -14.4, const Radius.circular(0.8)), Paint()..color = const Color(0xFFD9D2C6));
      for (var k = 0; k < 5; k++) {
        c.drawRRect(RRect.fromLTRBR(x + 2.4 + k * 5.4, -12.6, x + 6.4 + k * 5.4, -8, const Radius.circular(0.6)), Paint()..color = const Color(0xFFBFE6F2));
      }
      for (final d in const [5.0, 10.0, 21.0, 26.0]) {
        c.drawCircle(Offset(x + d, -1.4), 1.6, Paint()..color = const Color(0xFF2B2430));
      }
    }
    c.restore();
  }

  static void _maleHecke(Canvas c) {
    c.drawRect(const Rect.fromLTRB(-1, -15, 45, 2), Paint()..color = _laub);
    for (var i = 0; i < 26; i++) {
      final x = 44 * wuerfel(i), y = -15 + 15 * wuerfel(i + 30);
      c.drawCircle(Offset(x, y), 1.6 + 1.6 * wuerfel(i + 9), Paint()..color = i.isEven ? const Color(0xFF4F9A55) : const Color(0xFF357A42));
    }
    for (var i = 0; i < 12; i++) {
      c.drawCircle(Offset(i * 4.0, -15 + 0.8 * math.sin(i * 2.0)), 2.6, Paint()..color = const Color(0xFF4F9A55));
    }
    // Sonnenblumen schauen drüber.
    for (final (x, h) in const [(7.0, 27.0), (13.0, 23.0), (31.0, 29.0)]) {
      c.drawLine(Offset(x, -14), Offset(x, -h), strich(const Color(0xFF4A7A34), 0.8));
      for (var i = 0; i < 10; i++) {
        final v = Offset(math.cos(i * 0.628), math.sin(i * 0.628));
        c.drawOval(Rect.fromCircle(center: Offset(x, -h) + v * 2.9, radius: 1.3), Paint()..color = const Color(0xFFFFC22E));
      }
      c.drawCircle(Offset(x, -h), 2.1, Paint()..color = const Color(0xFF6A4020));
    }
  }

  static void _maleGarten(Canvas c) {
    // Laube hinter dem Zaun, Wäscheleine, Bohnen, zwei Zwerge.
    c
      ..drawRect(const Rect.fromLTRB(4, -20, 25, 0), Paint()..color = const Color(0xFF5E9AA8))
      ..drawPath(Path()..moveTo(1, -19)..lineTo(14.5, -29)..lineTo(28, -19)..close(), Paint()..color = const Color(0xFFB4533C))
      ..drawRect(const Rect.fromLTRB(16, -14, 22, 0), Paint()..color = const Color(0xFFF1E6D2))
      ..drawRect(const Rect.fromLTRB(7, -15, 13, -9), Paint()..color = const Color(0xFFFDF6DC))
      ..drawPath(Path()..moveTo(7, -15)..lineTo(10, -15)..lineTo(7, -10)..close(), Paint()..color = const Color(0xFFE88A9A))
      ..drawRect(const Rect.fromLTRB(6, -9, 14, -7), Paint()..color = const Color(0xFF8A5A38));
    for (var i = 0; i < 4; i++) {
      c.drawCircle(Offset(7.4 + i * 1.8, -9.6), 1.1, Paint()..color = i.isEven ? const Color(0xFFE2453C) : const Color(0xFFFFD35C));
    }
    for (final x in const [30.0, 35.0, 40.0]) {
      c
        ..drawLine(Offset(x, 0), Offset(x + 1.6, -20), strich(const Color(0xFF9A7040), 0.5))
        ..drawLine(Offset(x + 3.2, 0), Offset(x + 1.6, -20), strich(const Color(0xFF9A7040), 0.5));
      for (var i = 0; i < 7; i++) {
        c.drawCircle(Offset(x + 1.6 + (i.isEven ? 1 : -1) * (1.5 - i * 0.16), -2.4 - i * 2.5), 1.3, Paint()..color = i % 3 == 0 ? const Color(0xFF6FB050) : _laub);
      }
    }
    for (var x = 0.0; x < 44; x += 2.9) {
      c.drawPath(Path()..moveTo(x, 2)..lineTo(x, -8)..lineTo(x + 1.1, -9.4)..lineTo(x + 2.2, -8)..lineTo(x + 2.2, 2)..close(), Paint()..color = const Color(0xFFFBF6E8));
    }
    c
      ..drawRect(const Rect.fromLTRB(0, -6.4, 44, -5.6), Paint()..color = const Color(0xFFE2D9C2))
      ..drawRect(const Rect.fromLTRB(0, -1.6, 44, -0.8), Paint()..color = const Color(0xFFE2D9C2));
    for (final (x, f) in const [(19.0, Color(0xFF3F7AB0)), (37.0, Color(0xFF7A9A3C))]) {
      _zwerg(c, Offset(x, 2.4), f);
    }
  }

  static void _zwerg(Canvas c, Offset o, Color f) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawOval(const Rect.fromLTRB(-2.4, -5.4, 2.4, 0.4), Paint()..color = f)
      ..drawCircle(const Offset(0, -5.8), 1.6, Paint()..color = const Color(0xFFF2C9A8))
      ..drawPath(Path()..moveTo(-1.7, -5.6)..quadraticBezierTo(0, -1.6, 1.7, -5.6)..close(), Paint()..color = const Color(0xFFFFFFFF))
      ..drawPath(Path()..moveTo(-2, -6.4)..quadraticBezierTo(-0.4, -8, 0.4, -11.4)..quadraticBezierTo(1.4, -8, 2, -6.4)..close(), Paint()..color = const Color(0xFFD9403C))
      ..restore();
  }

  void _dasTor(Canvas c, Offset o, double t) {
    c
      ..save()
      ..translate(o.dx, o.dy);
    // Hecke links und rechts, sehr gerade geschnitten.
    for (final (von, bis) in const [(-70.0, -17.0), (17.0, 90.0)]) {
      c
        ..drawRect(Rect.fromLTRB(von, -17, bis, 2), Paint()..color = _laub)
        ..drawRect(Rect.fromLTRB(von, -17, bis, -15), Paint()..color = const Color(0xFF5BA860));
      for (var i = 0; i < 24; i++) {
        c.drawCircle(Offset(von + 2 + (bis - von - 4) * wuerfel(i + von), -13.4 + 13 * wuerfel(i + 40)), 1, Paint()..color = const Color(0xFF357A42));
      }
    }
    // Hinter dem Tor geht der Weg weiter.
    c
      ..drawPath(Path()..moveTo(-12, 2)..lineTo(-3, -9)..lineTo(4, -9)..lineTo(12, 2)..close(), Paint()..color = const Color(0xFFEAD3A2))
      ..drawRect(const Rect.fromLTRB(-6, -17, 7, -9), Paint()..color = const Color(0xFF7DB860))
      ..drawPath(Path()..moveTo(-3, -13)..lineTo(1.6, -18)..lineTo(6.2, -13)..close(), Paint()..color = const Color(0xFFB4533C))
      ..drawRect(const Rect.fromLTRB(-2, -13, 5.2, -8.4), Paint()..color = const Color(0xFFF1E6D2));
    for (final x in const [-16.0, 14.0]) {
      c
        ..drawRect(Rect.fromLTRB(x, -34, x + 2.4, 3), Paint()..color = const Color(0xFF2F6A4A))
        ..drawCircle(Offset(x + 1.2, -35), 1.7, Paint()..color = const Color(0xFFD7AE5C));
    }
    // Der Bogen mit dem Namen.
    c
      ..drawPath(Path()..moveTo(-15, -33)..quadraticBezierTo(0.2, -45, 15.4, -33), strich(const Color(0xFF2F6A4A), 1.6))
      ..drawRRect(RRect.fromLTRBR(-15.4, -35.4, 15.8, -28.6, const Radius.circular(1)), Paint()..color = const Color(0xFFFBF6E8))
      ..drawRRect(RRect.fromLTRBR(-14.8, -34.8, 15.2, -29.2, const Radius.circular(0.7)), strich(const Color(0xFF2F6A4A), 0.4));
    schreibe(c, l.ankunft_af_schild, const Offset(0.2, -32), gross: 4, farbe: const Color(0xFF2F6A4A), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1), breite: 80);
    // Rosen am Bogen, Torflügel offen.
    for (var i = 0; i < 9; i++) {
      final x = -14.0 + i * 3.6, y = -33 - 5.8 * (1 - math.pow((x - 0.2) / 15, 2).toDouble());
      c
        ..drawCircle(Offset(x, y), 1.5, Paint()..color = _laub)
        ..drawCircle(Offset(x + 0.6, y - 0.7), 1, Paint()..color = i.isEven ? const Color(0xFFE85D75) : const Color(0xFFF7B0C0));
    }
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(13.4 - i * 1.5, -15 + i * 0.6, 0.7, 17 + i * 0.4), Paint()..color = const Color(0xFF3E8A62));
    }
    c.drawRect(const Rect.fromLTRB(8.6, -11, 14, -10), Paint()..color = const Color(0xFF3E8A62));
    _zwerg(c, const Offset(-19.6, 3.4), const Color(0xFF3F7AB0));
    c.restore();
  }

  // ------------------------------------------------------------------ Leute

  void _dich(Canvas c, Offset o, Ankunftsstand a, double weg, double t, double nah) {
    // Strohhut, Klappstuhl, Gummistiefel: eins nach dem anderen fällt dir zu.
    double da(double ab) => a.i > _hut ? 1 : a.i < _hut ? 0 : Curves.bounceOut.transform(((a.her(_hut) - ab) / 0.5).clamp(0.0, 1.0));
    final hut = da(0.1), stuhl = da(0.45), stiefel = da(0.8), still = a.i == _tor && a.mal > 0 ? sanft(a.seit, 0, 0.2) : 0.0, ab = a.i == _hut && a.mal > 0 ? a.seit : -1.0, reisst = stoss(ab, 0.6);
    c
      ..save()
      ..translate(o.dx, o.dy);
    // Im Dunkel der Unterführung sieht man dich nur als Umriss.
    final drin = a.i == _weg ? sanft(weg, 52, 62) * (1 - sanft(weg, 78, 92)) : 0.0;
    _sommer.male(
      c,
      weg: weg,
      tempo: a.i == _weg ? a.tempo : 0,
      licht: 1 - 0.8 * drin,
      zeit: t,
      nickt: a.i == _tor && still == 0 ? -0.14 : still > 0 ? -0.05 : 0.5 * nah * 0.3,
      beugt: 0.22 * reisst,
      hand: reisst > 0.05 ? Offset(3.4, -11 + 2 * reisst) : still > 0 ? const Offset(0.4, -9.8) : null,
      andere: stuhl > 0.5 ? const Offset(-1.6, -13.6) : null,
      inDerAnderen: stuhl > 0.5 ? (c) => c
        // Unter dem Arm, zusammengeklappt.
        ..save()
        ..rotate(-0.22)
        ..drawRRect(RRect.fromLTRBR(-11, -0.4, 8, 1.2, const Radius.circular(0.7)), Paint()..color = const Color(0xFFC79A62))
        ..drawRRect(RRect.fromLTRBR(-10, 1, 9, 2.6, const Radius.circular(0.7)), Paint()..color = const Color(0xFFB98A54))
        ..drawRRect(RRect.fromLTRBR(-9, -0.9, 0, 3, const Radius.circular(0.7)), Paint()..color = const Color(0xFFE2553C))
        ..drawRect(const Rect.fromLTRB(-7, -0.9, -5, 3), Paint()..color = const Color(0xFFFBF6E8))
        ..drawRect(const Rect.fromLTRB(-3.4, -0.9, -1.6, 3), Paint()..color = const Color(0xFFFBF6E8))
        ..restore() : null,
      hutDafuer: hut > 0 ? (c) {
        c
          ..save()
          ..translate(0, -26 * (1 - hut))
          ..drawPath(Path()..moveTo(-2.9, -1.4)..cubicTo(-2.9, -5.6, 2.4, -5.8, 2.4, -1.5)..close(), Paint()..color = _stroh)
          ..drawRect(const Rect.fromLTRB(-2.85, -2.6, 2.35, -1.5), Paint()..color = const Color(0xFFC9403C))
          ..drawPath(Path()..moveTo(-5.4, -0.7)..quadraticBezierTo(-0.4, -2.8, 5.4, -0.5)..quadraticBezierTo(0, -0.7, -5.4, -0.7)..close(), Paint()..color = const Color(0xFFF6DC90))
          ..restore();
      } : null,
    );
    if (stiefel > 0) {
      c
        ..save()
        ..translate(0, -30 * (1 - stiefel));
      for (final (x, f) in const [(-1.5, Color(0xFF2F7A4A)), (0.6, Color(0xFF3F9A5C))]) {
        c
          ..drawPath(Path()..moveTo(x - 1.7, -7.4)..lineTo(x + 1.7, -7.4)..lineTo(x + 1.6, -2.6)..quadraticBezierTo(x + 4.2, -2.2, x + 4.2, 0.3)..lineTo(x - 1.9, 0.3)..close(), Paint()..color = f)
          ..drawRect(Rect.fromLTRB(x - 1.9, -7.8, x + 1.9, -6.8), Paint()..color = mische(f, Colors.white, 0.25))
          ..drawRect(Rect.fromLTRB(x - 2, 0, x + 4.3, 0.9), Paint()..color = const Color(0xFF2B2430))
          ..drawLine(Offset(x + 0.9, -6.2), Offset(x + 0.8, -3), strich(const Color(0x66FFFFFF), 0.35));
      }
      // Das Preisschild. Erst baumelt es, dann fliegt es.
      if (ab < 1.6 && a.i == _hut) {
        final fliegt = math.max(0.0, ab - 0.12), wo = Offset(2.4 + fliegt * 9, -6.6 - 26 * fliegt + 30 * fliegt * fliegt);
        if (ab < 0.12) c.drawLine(const Offset(2.2, -7), Offset(2.6 + 0.3 * math.sin(t * 3), -5.6), strich(const Color(0xFFFFFFFF), 0.2));
        c
          ..save()
          ..translate(wo.dx + 0.3 * (ab < 0.12 ? math.sin(t * 3) : 0), wo.dy + 1)
          ..rotate(0.12 * math.sin(t * 3) + fliegt * 8)
          ..drawPath(Path()..moveTo(-1.1, 0)..lineTo(0, -0.9)..lineTo(1.1, 0)..lineTo(1.1, 3.4)..lineTo(-1.1, 3.4)..close(), Paint()..color = const Color(0xFFFFF3C4))
          ..drawCircle(const Offset(0, -0.1), 0.24, Paint()..color = const Color(0xFF6B5A3A));
        schreibe(c, l.ankunft_af_betrag, const Offset(0, 1.9), gross: 0.95, farbe: const Color(0xFFC9303A), stil: const TextStyle(fontFamily: MSchriftFamilie.titel, height: 1));
        c.restore();
      }
      c.restore();
    }
    c.restore();
  }

  /// Lang, dünn und gerade. [zuDir] ist der Abstand zu dir.
  void _herrHalm(Canvas c, Offset o, Ankunftsstand a, double t, double zuDir) {
    final h = a.her(_tor), uhr = sanft(h, 0.8, 1.3) * (1 - sanft(h, 2.4, 2.8)), holt = a.mal > 0 ? 1.0 : sanft(h, 3.4, 3.9), misst = a.mal > 0 ? a.seit : -1.0, geht = misst < 0 ? 0.0 : sanft(misst, 0.1, 1.0), nickt = misst > 2.4 ? 0.16 * math.sin((misst - 2.4) * 9).abs() * (1 - sanft(misst, 3, 3.3)) : 0.0;
    final weit = (zuDir + 15) * geht;
    c
      ..save()
      ..translate(o.dx + weit, o.dy)
      ..scale(-0.94, 1.3);
    _halm.male(
      c,
      weg: weit.abs(),
      tempo: geht > 0 && geht < 1 ? 0.6 : 0,
      licht: 1,
      zeit: t,
      nickt: 0.34 * uhr + nickt + (h > 2.8 && misst < 0 ? 0.1 * stoss(h - 2.8, 0.7) : 0),
      hand: uhr > 0.03 ? Offset(1 + 2.8 * uhr, -11 - 7 * uhr) : holt > 0 ? Offset(4.6, -12 - 3.4 * holt) : null,
      inDerHand: uhr > 0.03 ? (c) => c
        ..drawCircle(const Offset(0.6, -0.8), 1.1, Paint()..color = const Color(0xFFD7AE5C))
        ..drawCircle(const Offset(0.6, -0.8), 0.76, Paint()..color = const Color(0xFFFFFBF0))
        ..drawLine(const Offset(0.6, -0.8), const Offset(0.6, -1.4), strich(const Color(0xFF23202A), 0.18))
        ..drawLine(const Offset(0.6, -0.8), const Offset(1, -0.6), strich(const Color(0xFF23202A), 0.18)) : holt > 0.3 && misst < 0.25 ? (c) {
        // Noch zusammengeklappt.
        for (var i = 0; i < 4; i++) {
          c.drawRect(Rect.fromLTWH(-0.9 + i * 0.5, -3, 0.42, 5.4), Paint()..color = i.isEven ? const Color(0xFFFFD35C) : const Color(0xFFF2BE3C));
        }
      } : null,
      amKopf: (c) => c
        // Schmaler Schnurrbart, sehr ordentlich.
        ..drawLine(const Offset(1.5, 1.0), const Offset(2.9, 1.2), strich(const Color(0xFFC4BFB2), 0.45)),
    );
    c.restore();
  }

  /// Der Zollstock klappt sich neben dir auf, Glied um Glied, bis über den Hut.
  static void _zollstock(Canvas c, Offset o, double seit) {
    const glied = 6.4;
    final auf = ((seit - 0.25) / 1.5).clamp(0.0, 1.0) * 5;
    if (seit < 0.25) return;
    var p = o, w = 0.0;
    for (var i = 0; i < 5; i++) {
      final teil = (auf - i).clamp(0.0, 1.0);
      if (teil <= 0) break;
      w = (i.isEven ? 1 : -1) * (1 - Curves.easeOut.transform(teil)) * 2.6;
      final q = p + Offset(math.sin(w), -math.cos(w)) * glied;
      c.drawLine(p, q, strich(i.isEven ? const Color(0xFFFFD35C) : const Color(0xFFF2BE3C), 1.3));
      for (var k = 1; k < 6; k++) {
        final m = Offset.lerp(p, q, k / 6)!, d = q - p, quer = Offset(-d.dy, d.dx) / d.distance;
        c.drawLine(m, m + quer * (k == 3 ? 0.6 : 0.35), strich(const Color(0xFF3A2A18), 0.18));
      }
      c.drawCircle(q, 0.4, Paint()..color = const Color(0xFF8A7A5A));
      p = q;
    }
    // Und ein strenger Strich über dem Kopf.
    final z = sanft(seit, 1.9, 2.3);
    if (z > 0) c.drawLine(Offset(o.dx, o.dy - 28.4), Offset(o.dx - 13 * z, o.dy - 28.4), strich(const Color(0xFFC9303A), 0.5));
  }
}
