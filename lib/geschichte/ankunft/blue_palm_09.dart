import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'blue_palm.dart';
import 'motel.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Blue Palm, sieben Uhr: ein gebügelter Himmel, ein Pelikan als Empfangschef, eine Brücke, die herunterkommt, und drei halbe
/// Sätze.
class AnkunftBisNeun extends Ankunftsbild {
  AnkunftBisNeun(super.look);

  static const _bruecke = 1, _buch = 2;

  @override
  List<String> get atmo => const ['atmo_nachsturm'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2, tat: Tat.tippen((l) => l.ankunft_bp9_gruessen, Icons.waving_hand_outlined, mal: 2, ab: 1.4, pause: 1, klang: (n) => n == 1 ? Klang.instanz.spiele('regung_stoff', varianten: 2, laut: 0.4) : Klang.instanz.einmal('szene_pelikan', laut: 0.8))),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.halten((l) => l.ankunft_bp9_zusehen, Icons.visibility_outlined, dauer: 4.8, ab: 0.8, klang: (n) {
      if (n == 1) Klang.instanz.spiele('ankunft_bruecke', varianten: 1, laut: 0.6);
      if (n % 6 == 4) Klang.instanz.spiele('butler_kette', varianten: 1, laut: 0.35);
    })),
    Augenblick(zeile: 2, nach: 2.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_bp9_nachlesen, Icons.menu_book_rounded, mal: 3, ab: 1.2, pause: 0.9, klang: (n) {
      Klang.instanz.spiele('hand_blatt', varianten: 3, laut: 0.45);
      if (n == 3) Klang.instanz.spiele('stift', varianten: 2, laut: 0.6, nach: const Duration(milliseconds: 600));
    })),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  static const _himmel = [Color(0xFF5FC4DE), Color(0xFFA9E2E4), Color(0xFFFFE6C4)];

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _bruecke:
        _maleBruecke(c, b, a);
      case _buch:
        _maleBuch(c, b, a);
      default:
        _maleMorgen(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Als gehörte ihm das alles

  void _maleMorgen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.92), m = b.breit / 2 + (weit ? 8 : 6), p = weit ? 1.5 : 2.0, t = a.zeit, n = a.mal, gruss = n > 0 ? stoss(a.seit, 1) : 0.0;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, 1), _himmel);
    // Frisch gebügelt: zwei Kanten sind noch zu sehen.
    for (final (i, x) in [m - 34.0, m + 4, m + 42].indexed) {
      c
        ..drawLine(Offset(x, -b.hoch - 2), Offset(x - 2, -10), strich(const Color(0x55FFFFFF), 0.9))
        ..drawLine(Offset(x + 0.8, -b.hoch - 2), Offset(x - 1.2, -10), strich(const Color(0x225A9AB0), 0.5));
      if (i == 1) c.drawLine(Offset(-2, -44), Offset(b.breit + 2, -45), strich(const Color(0x44FFFFFF), 0.8));
    }
    schein(c, Offset(m - 40, -20), 40, const Color(0xFFFFF4D0), 0.8);
    c.drawRect(Rect.fromLTRB(-2, -8, b.breit + 2, 1), Paint()..color = const Color(0xFF3FAEC0));
    // Der Empfang: rosa Wand, türkises Dach, eine Leuchtreklame, die Pause hat.
    Motel.palme(c, Offset(m - (weit ? 48 : 30), 1), 1.15, 0.05, t, stamm: const Color(0xFF9A6E52), blatt: const Color(0xFF1F8F78));
    if (weit) Motel.schild(c, Offset(m + 52, 1), t, g: 0.9, tag: true);
    c
      ..drawRect(Rect.fromLTRB(m - 14, -26, m + 34, 1), Paint()..color = const Color(0xFFFFC2B0))
      ..drawRect(Rect.fromLTRB(m - 14, -4, m + 34, 1), Paint()..color = const Color(0xFFE79C90))
      ..drawRect(Rect.fromLTRB(m - 17, -30, m + 37, -25.6), Paint()..color = Motel.tuerkis)
      ..drawRect(Rect.fromLTRB(m - 17, -30, m + 37, -29), Paint()..color = const Color(0xFF6FD0C6))
      ..drawRect(Rect.fromLTRB(m + 16, -20, m + 30, -7), Paint()..color = Motel.creme)
      ..drawRect(Rect.fromLTRB(m + 17, -19, m + 29, -8), Paint()..color = const Color(0xFF9BE3E0))
      ..drawPath(Path()..moveTo(m + 17, -19)..lineTo(m + 26, -19)..lineTo(m + 17, -11)..close(), Paint()..color = const Color(0x55FFFFFF))
      ..drawRect(Rect.fromLTRB(m - 2, -20, m + 9, 1), Paint()..color = Motel.tuerkis)
      ..drawCircle(Offset(m + 7, -9), 0.7, Paint()..color = Motel.gelb)
      // Eine Liege und eine halbe Palme, die der Sturm hiergelassen hat.
      ..drawRect(Rect.fromLTRB(-2, 0.6, b.breit + 2, b.tief + 2), Paint()..color = const Color(0xFFE3C99A));
    for (var i = 0; i < 9; i++) {
      final x = b.breit * wuerfel(i + 3), y = 4 + 12 * wuerfel(i + 13);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 5, y - 2.4, x + 10, y + 0.6)..quadraticBezierTo(x + 5, y + 0.4, x, y)..close(), Paint()..color = const Color(0xFF3F8C74).withValues(alpha: 0.8));
    }
    // Der Pelikan. Beim ersten Gruß sieht er weg, beim zweiten nickt er. Knapp.
    c
      ..save()
      ..translate(m + 9, -30 - 7.8 * p - (n == 2 ? 1.2 * stoss(a.seit - 0.3, 0.5) : 0))
      ..scale(n == 1 && a.seit < 3 ? p : -p, p);
    AnkunftBluePalm.pelikan(c, const Offset(0, 0), n == 2 ? a.seit * 5 : t);
    c.restore();
    c
      ..save()
      ..translate(m - (weit ? 31 : 21), 4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.18 + 0.14 * gruss, hand: Offset.lerp(const Offset(2.4, -12), const Offset(3.6, -23.4), gruss), andere: const Offset(1.4, -11.8));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Die Brücke ist unten

  void _maleBruecke(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.05 : 0.8), m = b.breit / 2 + (weit ? 16 : 10), t = a.zeit, p = a.anteil(_bruecke);
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, 1), _himmel);
    schein(c, Offset(m + 34, -26), 44, const Color(0xFFFFF4D0), 0.9);
    // Wasser bis zum Festland.
    verlauf(c, Rect.fromLTRB(-2, -7, b.breit + 2, b.tief + 2), const [Color(0xFF55BCCC), Color(0xFF2A8AA0)]);
    c.drawPath(Path()..moveTo(m + 18, -7)..quadraticBezierTo(m + 40, -11, b.breit + 4, -10)..lineTo(b.breit + 4, -6)..lineTo(m + 18, -6.6)..close(), Paint()..color = const Color(0xFF5E9A84));
    for (var i = 0; i < 30; i++) {
      final x = (wuerfel(i) * b.breit + t * 0.8) % b.breit, y = -5 + (b.tief + 4) * wuerfel(i + 40), w = 2 + 5 * wuerfel(i + 9);
      c.drawLine(Offset(x, y), Offset(x + w, y), strich(Colors.white.withValues(alpha: 0.3 + 0.25 * math.sin(t * 2 + i)), 0.4));
    }
    // Zwei Klappen, zwei Pfeiler, und dann passt es wieder zusammen.
    const eisen = Color(0xFF8A4A4E), hell = Color(0xFFB9666A);
    final w = 1.05 * (1 - sanft(p, 0, 0.94)), halb = weit ? 24.0 : 17.0;
    for (final s in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(m + s * halb, -6)
        ..scale(s, 1)
        ..drawRect(const Rect.fromLTRB(-2, 0, 6, 12), Paint()..color = const Color(0xFFB9B2A8))
        ..drawRect(const Rect.fromLTRB(-2, 0, 6, 1.4), Paint()..color = const Color(0xFFD9D2C6))
        ..drawRect(const Rect.fromLTRB(1, -3, 90, 0), Paint()..color = eisen)
        ..drawRect(const Rect.fromLTRB(1, -3, 90, -2), Paint()..color = hell)
        ..drawRect(const Rect.fromLTRB(2, -13, 5, -2), Paint()..color = Motel.creme)
        ..drawPath(Path()..moveTo(1, -13)..lineTo(3.5, -16)..lineTo(6, -13)..close(), Paint()..color = Motel.tuerkis);
      for (var x = 12.0; x < 90; x += 10) {
        c
          ..drawRect(Rect.fromLTRB(x, 0, x + 1.6, 12), Paint()..color = const Color(0xFFB9B2A8))
          ..drawLine(Offset(x - 5, -3), Offset(x - 5, -5.6), strich(eisen, 0.5));
      }
      c
        ..drawLine(const Offset(7, -5.6), const Offset(90, -5.6), strich(eisen, 0.5))
        ..translate(1, -1.5)
        ..rotate(w)
        ..drawRect(Rect.fromLTRB(-halb - 0.8, -1.5, 0, 1.5), Paint()..color = eisen)
        ..drawRect(Rect.fromLTRB(-halb - 0.8, -1.5, 0, -0.6), Paint()..color = hell);
      for (var x = -halb; x < -1; x += 4) {
        c
          ..drawLine(Offset(x, -1.5), Offset(x, -4), strich(eisen, 0.4))
          ..drawLine(Offset(x, 1.5), Offset(x + 4, 3.6), strich(eisen, 0.4));
      }
      c
        ..drawLine(Offset(-halb, -4), const Offset(-1, -4), strich(eisen, 0.4))
        ..restore();
    }
    // Vorn das Ufer. Frank ist noch hier. Du auch.
    c.drawPath(Path()..moveTo(-4, 6)..quadraticBezierTo(m * 0.6, 3, m + (weit ? 0 : 6), 12)..quadraticBezierTo(m + 24, 20, m + 30, b.tief + 4)..lineTo(-4, b.tief + 4)..close(), Paint()..color = const Color(0xFFE3C99A));
    Motel.palme(c, Offset(m - (weit ? 72 : 34), 7), 1.3, 0.05, t, stamm: const Color(0xFF9A6E52), blatt: const Color(0xFF1F8F78));
    final fx = m - (weit ? 34 : 17);
    Motel.frank.male(c, Offset(fx, 9.6), zeit: t, nickt: 0.08, hand: const Offset(4.6, -15.4), andere: const Offset(1.4, -11.6), inDerHand: (c) => Motel.tasse(c, const Offset(0.6, 1.6), g: 0.7, dampf: 0.7, t: t));
    c
      ..save()
      ..translate(fx - (weit ? 15 : 10.4), 10.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: 0.02, hand: const Offset(2, -11.8), andere: const Offset(1.2, -11.6));
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Drei Namen ohne zweite Hälfte

  void _maleBuch(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.15 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFFF2DCB4), Color(0xFFE3C08E)]);
    // Der Schatten einer Palme liegt über dem Tisch.
    c
      ..save()
      ..translate(m + (weit ? 48 : 26), 16)
      ..rotate(-0.5);
    Motel.palme(c, Offset.zero, 1.9, 0.03, t, stamm: const Color(0x337A5A3A), blatt: const Color(0x2E7A5A3A));
    c
      ..restore()
      ..save()
      ..translate(m, -20)
      ..rotate(-0.04);
    final seite = weit ? 27.0 : 24.0;
    c
      ..drawRRect(RRect.fromLTRBR(-seite - 1, -21, seite + 3, 23, const Radius.circular(1.4)), Paint()..color = const Color(0x44301828))
      ..drawRRect(RRect.fromLTRBR(-seite - 2, -22, seite + 2, 21.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF2B2430))
      ..drawRect(Rect.fromLTRB(-seite, -20, seite, 20), Paint()..color = const Color(0xFFFBF3DC));
    for (var i = 0; i < 9; i++) {
      c
        ..drawCircle(Offset(-seite + 4 + (seite * 2 - 8) * i / 8, -20.6), 0.9, Paint()..color = const Color(0xFFE3C99A))
        ..drawLine(Offset(-seite + 4 + (seite * 2 - 8) * i / 8, -23), Offset(-seite + 4 + (seite * 2 - 8) * i / 8, -20.2), strich(const Color(0xFF9AA6B2), 0.7));
    }
    // Drei Namen in deiner Schrift, die niemand sonst lesen kann. Dahinter ist es jedes Mal leer.
    for (var i = 0; i < 3; i++) {
      final y = -11.0 + 11 * i, an = i < n ? (i == n - 1 ? sanft(a.seit, 0, 0.5) : 1.0) : 0.0, lang = const [13.0, 11.0, 9.0][i];
      if (an > 0) c.drawRect(Rect.fromLTRB(-seite + 3, y - 4, -seite + 3 + (lang + 5) * an, y + 3), Paint()..color = Motel.gelb.withValues(alpha: 0.55));
      c
        ..drawPath(glatt([for (var k = 0; k <= 16; k++) Offset(-seite + 5 + lang * k / 16, y + 1.7 * math.sin(k * 1.9 + i * 2) * (k == 0 ? 1.8 : 0.75))]), strich(const Color(0xFF2F4A7A), 0.7))
        ..drawLine(Offset(-seite + 3, y + 4.4), Offset(seite - 3, y + 4.4), strich(const Color(0x33301828), 0.3));
      for (var k = 0; k < 9; k++) {
        final x = -seite + 9 + lang + 3.0 * k;
        if (x > seite - 9) break;
        c.drawCircle(Offset(x, y + 2), 0.42, Paint()..color = const Color(0xFF2F4A7A).withValues(alpha: 0.5 + 0.4 * an * math.sin(t * 3 - k * 0.6)));
      }
    }
    // Hinter dem letzten steht ein Haken. Er sieht nicht überzeugt aus.
    final haken = n >= 3 ? 1 + 0.25 * stoss(a.seit, 0.6) : 1.0;
    c
      ..save()
      ..translate(seite - 5.6, 11)
      ..scale(haken)
      ..drawPath(Path()..moveTo(-2.4, 0)..quadraticBezierTo(-1, 1.4, -0.4, 2.6)..quadraticBezierTo(1, -2, 3.6, -3.6), strich(const Color(0xFFC8323A), 0.9))
      ..restore();
    c
      ..restore()
      ..restore();
  }
}
