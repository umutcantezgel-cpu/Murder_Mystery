import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/schriften.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'garten.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Abendfrieden, Viertel nach elf: zwei ordentliche Wörter, darunter eine sehr unordentliche Stunde, Leute im Topf, Lügen
/// mit Schleife und ein leerer Stuhl.
class AnkunftGemueseUndUnkraut extends Ankunftsbild {
  AnkunftGemueseUndUnkraut(super.look);

  static const _bericht = 0, _war = 1, _liste = 2, _schleife = 3, _stuehle = 4;

  @override
  List<String> get atmo => const ['atmo_buero', 'atmo_buero', 'atmo_nachsturm', 'atmo_nachsturm', 'atmo_nachsturm'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.2, tat: Tat.tippen((l) => l.ankunft_af3_tippen, Icons.touch_app_outlined, mal: 2, ab: 1, pause: 0.6, klang: (n) => Klang.instanz.spiele('tisch_knoechel', varianten: 1, laut: 0.5, tonhoehe: 0.96 + 0.08 * n))),
    Augenblick(zeile: 1, nach: 1.8, schnitt: true, tat: Tat.wischen((l) => l.ankunft_af3_wischen, Icons.water_drop_outlined, mal: 3, ab: 0.5, klang: (n) {
      if (n % 5 == 1) Klang.instanz.spiele('hand_streichen', varianten: 3, laut: 0.4);
      if (n == 12) Klang.instanz.spiele('donner', varianten: 1, laut: 0.4);
    })),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af3_fragen, Icons.checklist_rounded, mal: 3, ab: 1.4, pause: 1, klang: (n) {
      Klang.instanz.spiele('stift', varianten: 3, laut: 0.45);
      Klang.instanz.spiele('eigen_raeusper', varianten: 1, laut: 0.3, tonhoehe: const [0.86, 1.2, 1.0][n - 1], nach: const Duration(milliseconds: 250));
    })),
    Augenblick(zeile: 3, nach: 2.2, schnitt: true, tat: Tat.tippen((l) => l.ankunft_af3_nicken, Icons.redeem_rounded, mal: 3, ab: 0.8, pause: 0.6, klang: (n) => Klang.instanz.spiele('hand_band', varianten: 1, laut: 0.5, tonhoehe: 0.94 + 0.08 * n))),
    Augenblick(zeile: 4, nach: 2.6, tat: Tat.tippen((l) => l.ankunft_af3_zaehlen, Icons.chair_alt_outlined, mal: 5, ab: 0.8, pause: 0.4, klang: (n) => Klang.instanz.spiele(n == 5 ? 'regung_stuhl' : 'buntstift', varianten: n == 5 ? 1 : 2, laut: 0.5))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _liste:
        _maleListe(c, b, a);
      case _schleife:
        _maleSchleifen(c, b, a);
      case _stuehle:
        _maleStuehle(c, b, a);
      default:
        _maleBericht(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ Zwei Wörter, und was darunter liegt

  static const _maschine = TextStyle(fontFamily: MSchriftFamilie.papierMaschine, height: 1);

  void _maleBericht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, n = a.i == _bericht ? a.mal : 2, da = a.i == _bericht ? a.seit : 9.0, p = a.anteil(_war), oy = weit ? -27.0 : -35.0, hb = weit ? 34.0 : 25.0;
    // Der Schreibtisch von oben, Winterlicht. Mit dem Wischen kommt der Sommerregen.
    c.drawRect(Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), Paint()..color = mische(const Color(0xFF7A4F38), const Color(0xFF33304A), p));
    for (var i = -1; i < 12; i++) {
      c.drawLine(Offset(-2, -b.hoch + 11.0 * i), Offset(b.breit + 2, -b.hoch + 11.0 * i + 1), strich(mische(const Color(0xFF64402D), const Color(0xFF28253C), p), 0.8));
    }
    schein(c, Offset(m - (weit ? 40 : 16), oy - 10), 70, Garten.warm, 0.5 - 0.25 * p);
    if (weit) {
      // Eine Tasse und Marlies’ Untersetzer aus Häkelspitze.
      final o = Offset(m - 58, oy + 4);
      for (var i = 0; i < 12; i++) {
        c.drawCircle(o + Offset(math.cos(i * math.pi / 6), math.sin(i * math.pi / 6)) * 9.4, 2, Paint()..color = const Color(0xFFF1E6D2));
      }
      c
        ..drawCircle(o, 9.6, Paint()..color = const Color(0xFFF1E6D2))
        ..drawCircle(o, 6.6, Paint()..color = const Color(0xFF8EC3DC))
        ..drawCircle(o, 5.4, Paint()..color = const Color(0xFF5E3A24))
        ..drawArc(Rect.fromCircle(center: o + const Offset(7.6, 0), radius: 2.6), -1.4, 2.8, false, strich(const Color(0xFF8EC3DC), 1.4));
    }
    final druck = a.i == _bericht && n > 0 ? stoss(da, 0.3) : 0.0;
    c
      ..save()
      ..translate(m, oy + 0.6 * druck)
      ..rotate(-0.025);
    final r = Rect.fromLTRB(-hb, -23, hb, 25);
    c
      ..drawRect(r.shift(const Offset(1, 1.4)), Paint()..color = const Color(0x55000000))
      ..drawRect(r, Paint()..color = mische(Garten.papier, const Color(0xFFDDE2E4), 0.5 * p));
    // Eine Uhrzeit, ein Satz. Sonst nichts auf dem Blatt.
    final weg = sanft(p, 0.1, 0.8);
    schreibe(c, '23:15', Offset(-hb + 8, -16), gross: 3.4, farbe: const Color(0xFF6A6480), stil: _maschine, alpha: 1 - 0.5 * weg);
    c.drawLine(Offset(-hb + 4, -12), Offset(hb - 4, -12), strich(const Color(0x33231E2E), 0.4));
    final satz = Garten.zitate(saetze[0]).first;
    // Die Tinte läuft weg und zieht Schlieren.
    if (weg > 0) {
      for (var i = 0; i < 16; i++) {
        final x = -hb + 7 + (2 * hb - 14) * i / 15, h = 14 * weg * (0.3 + 0.7 * wuerfel(i + 4));
        c.drawLine(Offset(x, -2), Offset(x + 0.8 * math.sin(i * 2.0), -2 + h), strich(const Color(0xFF3A3458).withValues(alpha: 0.34 * weg), 1.6));
      }
    }
    schreibe(c, satz, Offset(1.4 * weg * math.sin(t * 2), -3 + 3 * weg), gross: (weit ? 6.4 : 4.7) * math.min(1.0, 17 / satz.length), farbe: Garten.tinte, stil: _maschine, alpha: 1 - 0.86 * weg, breite: 200);
    // Darunter: die Stunde, wie sie war. Kringel, Pfeile, Regen, ein Kaffeering, ein Frosch.
    if (p > 0) {
      double auf(double von) => sanft(p, von, von + 0.28);
      const blau = Color(0xFF3F5FA8);
      final an = auf(0.12);
      c.drawCircle(Offset(-hb + 11, 14), 6.4, strich(const Color(0xFF8A5A38).withValues(alpha: 0.7 * an), 1));
      for (var i = 0; i < 6; i++) {
        final w = auf(0.1 + 0.1 * i), y = -7 + 5.4 * i, x = -hb + 5 + 9 * wuerfel(i + 3);
        c
          ..save()
          ..translate(x, y)
          ..rotate(0.16 * (wuerfel(i + 11) - 0.5));
        Burg.zeile(c, Offset.zero, (hb * 1.2 + 6 * wuerfel(i + 2)) * w, blau, saat: i, d: 0.7);
        if (i.isOdd && w > 0.6) c.drawLine(const Offset(-1, -0.6), Offset(hb * 1.1 * w, 0.8), strich(Garten.rot, 0.7));
        c.restore();
      }
      final w = auf(0.5);
      if (w > 0) {
        c
          ..drawPath(Path()..moveTo(hb - 20, -6)..quadraticBezierTo(hb - 4, -4, hb - 8, 8 * w), strich(Garten.rot.withValues(alpha: w), 0.9))
          ..drawPath(Path()..moveTo(hb - 10.4, 5 * w)..lineTo(hb - 8, 9 * w)..lineTo(hb - 5.4, 5.4 * w), strich(Garten.rot.withValues(alpha: w), 0.9));
        schreibe(c, '???', Offset(hb - 10, -9), gross: 5.4, farbe: Garten.rot, alpha: w, stil: Burg.hand, winkel: 0.2);
      }
      final f = auf(0.66);
      if (f > 0) {
        final o = Offset(hb - 10, 18);
        c
          ..drawOval(Rect.fromCenter(center: o, width: 9 * f, height: 5.4 * f), strich(const Color(0xFF3E8A5A), 0.7))
          ..drawCircle(o + Offset(-2.4 * f, -3.2 * f), 1.4 * f, strich(const Color(0xFF3E8A5A), 0.7))
          ..drawCircle(o + Offset(2.4 * f, -3.2 * f), 1.4 * f, strich(const Color(0xFF3E8A5A), 0.7))
          ..drawArc(Rect.fromCenter(center: o, width: 5 * f, height: 2.4 * f), 0.2, 2.7, false, strich(const Color(0xFF3E8A5A), 0.6));
      }
      for (var i = 0; i < 12; i++) {
        final z = sanft(p, wuerfel(i) * 0.7, wuerfel(i) * 0.7 + 0.1);
        if (z > 0) c.drawOval(Rect.fromCenter(center: Offset(-hb + 2 * hb * wuerfel(i + 20), -20 + 42 * wuerfel(i + 31)), width: 3.6 * z, height: 3 * z), Paint()..color = const Color(0x445A86B8));
      }
    }
    c.restore();
    if (a.i == _bericht) {
      // Der Finger kommt von rechts unten.
      final tipp = n > 0 ? stoss(da, 0.3) : 0.0, hin = Offset(m + (weit ? 9 : 5) - (n >= 2 ? (weit ? 0 : 2) : (weit ? 20 : 14)), oy + 3.4 + 3 * (1 - tipp) + (n == 0 ? 3 + math.sin(t * 2) : 0));
      const haut = Color(0xFFF2D2BD);
      c
        ..drawLine(hin + const Offset(13, 17), hin + const Offset(40, 52), strich(const Color(0xFF8EC3DC), 13))
        ..drawOval(Rect.fromCenter(center: hin + const Offset(9.6, 12), width: 13, height: 13), Paint()..color = haut)
        ..drawLine(hin + const Offset(6, 8), hin + const Offset(0.4, 1), strich(haut, 3.8))
        ..drawLine(hin + const Offset(0.2, 0.2), hin + const Offset(1.4, 1.6), strich(const Color(0xFFE88AA0), 1.7))
        ..drawLine(hin + const Offset(12, 6.6), hin + const Offset(8.4, 7.4), strich(const Color(0xFFDDB49C), 0.6));
      if (tipp > 0) {
        for (var i = 0; i < 4; i++) {
          final w = -math.pi + 0.5 + i * 0.7;
          c.drawLine(hin + Offset(math.cos(w), math.sin(w)) * 2.4, hin + Offset(math.cos(w), math.sin(w)) * (2.4 + 3 * tipp), strich(Garten.tinte, 0.5));
        }
      }
      if (n >= 2) blase(c, Offset(m + (weit ? 36 : 1), oy + (weit ? -6 : 29)), zweizeilig(Garten.zitate(saetze[0]).last), sanft(da, 0.4, 0.7), gross: weit ? 3.6 : 2.8, drunter: !weit, links: !weit);
    } else {
      Garten.regen(c, b, t, wie: 0.9 * p, ringe: false);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Wie Pflanzen, die jemand zu eng gesetzt hat

  /// Ein Terrakottatopf, unten in [o], darin steckt, wer dahinter steht. Zwei Blätter schauen heraus.
  static void _topf(Canvas c, Offset o, double t, int i) {
    for (final s in const [-1.0, 1.0]) {
      final w = 0.1 * math.sin(t * 1.3 + i + s);
      c
        ..save()
        ..translate(o.dx + s * 3.6, o.dy - 9.6)
        ..rotate(s * (0.7 + w))
        ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(-2, -3, 0, -6.4)..quadraticBezierTo(2, -3, 0, 0)..close(), Paint()..color = i.isEven ? Garten.laub : const Color(0xFF6CA653))
        ..drawLine(Offset.zero, const Offset(0, -5), strich(const Color(0xFF2F6A3E), 0.3))
        ..restore();
    }
    c
      ..drawPath(Path()..moveTo(o.dx - 5, o.dy - 9)..lineTo(o.dx + 5, o.dy - 9)..lineTo(o.dx + 3.9, o.dy)..lineTo(o.dx - 3.9, o.dy)..close(), Paint()..color = const Color(0xFFC46A48))
      ..drawPath(Path()..moveTo(o.dx + 1.6, o.dy - 9)..lineTo(o.dx + 5, o.dy - 9)..lineTo(o.dx + 3.9, o.dy)..lineTo(o.dx + 1.4, o.dy)..close(), Paint()..color = const Color(0xFFAA5638))
      ..drawRRect(RRect.fromLTRBR(o.dx - 5.7, o.dy - 11, o.dx + 5.7, o.dy - 8.2, const Radius.circular(0.7)), Paint()..color = const Color(0xFFD9805A));
  }

  void _maleListe(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Garten.heim(c, b, weit ? m - 23 : m, t);
    Garten.lampe(c, b, m + (weit ? 14 : 4), weit ? -46 : -58);
    final leute = weit ? [Garten.walter, Garten.jutta, Garten.hilde, Garten.ruediger, Garten.swantje, Garten.tarek, Garten.gisela] : [Garten.walter, Garten.hilde, Garten.swantje, Garten.tarek], wer = weit ? const [0, 2, 5] : const [0, 1, 3];
    final d = weit ? 11.6 : 11.0, l = weit ? m - 16 : m - 12;
    for (final (i, mensch) in leute.indexed) {
      final spricht = n > 0 && wer[n - 1] == i, x = l + d * i, y = 4.6 + (i.isOdd ? -1.6 : 0);
      mensch.male(c, Offset(x, y - 2.4 + (spricht ? -0.8 * stoss(da, 0.4) : 0)), zeit: t + i, links: true, licht: spricht ? 1 : 0.8, nickt: spricht ? -0.04 : 0.1 + 0.04 * math.sin(t * 1.1 + i * 2), beugt: 0.03 * math.sin(t * 0.8 + i), schatten: false, hand: const Offset(2.6, -13.4), andere: const Offset(2, -13.6));
      _topf(c, Offset(x + 0.3, y + 1.6), t, i);
    }
    final quotes = Garten.zitate(saetze[2]);
    if (n > 0 && quotes.length >= n) {
      final x = l + d * wer[n - 1];
      blase(c, Offset(x - 1, -26), weit ? quotes[n - 1] : zweizeilig(quotes[n - 1]), sanft(da, 0.05, 0.3), gross: weit ? 3.5 : 3.0, links: !weit || n > 1);
    }
    // Du mit der Liste.
    final dx = weit ? l - 22 : l - 13.4;
    c
      ..save()
      ..translate(dx, 5.4);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.12 - 0.14 * (n > 0 ? stoss(da, 0.9) : 0), hand: Offset(5.6 + 0.8 * (n > 0 ? math.sin(da * 30) * (1 - sanft(da, 0, 0.5)) : 0), -15.4), andere: const Offset(6.4, -13), inDerAnderen: (c) {
      c
        ..save()
        ..rotate(-0.2)
        ..drawRRect(RRect.fromLTRBR(-2.4, -5.4, 3.8, 3, const Radius.circular(0.4)), Paint()..color = const Color(0xFF8A5F40))
        ..drawRect(const Rect.fromLTRB(-1.8, -4.8, 3.2, 2.4), Paint()..color = Garten.papier);
      for (var i = 0; i < 3; i++) {
        c.drawLine(Offset(-1.2, -3.4 + 2.0 * i), Offset(1.4, -3.4 + 2.0 * i), strich(const Color(0xFF6A6480), 0.35));
        if (n > i) c.drawPath(Path()..moveTo(1.9, -3.6 + 2.0 * i)..lineTo(2.3, -3 + 2.0 * i)..lineTo(3, -4.2 + 2.0 * i), strich(Garten.laub, 0.4));
      }
      c.restore();
    }, hutDafuer: Garten.strohhut);
    Garten.stiefel(c, licht: 0.95);
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ So höfliche noch nie

  /// Eine Schleife, die Mitte in [o].
  static void _band(Canvas c, Offset o, double auf, Color f, {double g = 1}) {
    if (auf <= 0) return;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g * auf);
    final dunkel = mische(f, Colors.black, 0.2);
    for (final s in const [-1.0, 1.0]) {
      c
        ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(s * 3, 3, s * 4.4, 7)..lineTo(s * 2.4, 6)..quadraticBezierTo(s * 1.4, 3, 0, 0.6)..close(), Paint()..color = dunkel)
        ..drawPath(Path()..moveTo(0, 0)..cubicTo(s * 3, -5.4, s * 8.4, -5, s * 7, 0)..cubicTo(s * 7.6, 4, s * 3, 3, 0, 0)..close(), Paint()..color = f)
        ..drawPath(Path()..moveTo(s * 1.4, -0.4)..quadraticBezierTo(s * 4, -2.6, s * 5.4, -0.8), strich(dunkel, 0.5));
    }
    c
      ..drawRRect(RRect.fromLTRBR(-1.5, -1.6, 1.5, 1.6, const Radius.circular(0.8)), Paint()..color = dunkel)
      ..restore();
  }

  void _maleSchleifen(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.1 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, quotes = Garten.zitate(saetze[2]);
    Garten.heim(c, b, weit ? m - 23 : m, t, an: 0.5);
    schein(c, Offset(m, -24), 56, Garten.warm, 0.36);
    // Drei Lügen treten vor. Mit Schleife machen sie einen Knicks.
    for (var i = 0; i < 3 && i < quotes.length; i++) {
      final da2 = n > i ? (n == i + 1 ? da : 9.0) : -1.0, knicks = da2 >= 0 ? stoss(da2 - 0.25, 0.7) : 0.0, x = weit ? m + (i - 1) * 38 + (i - 1) * 4 : m + 3 + (i - 1) * 4.0, y = weit ? -17.0 + 2 * knicks : -53.0 + 17.0 * i + 1.6 * knicks;
      final text = zweizeilig(quotes[i]), breit = weit ? 38.0 : 40.0, hoch = weit ? 15.0 : 12.6;
      c
        ..save()
        ..translate(x, y + 0.7 * math.sin(t * 1.4 + i * 2))
        ..rotate(0.03 * (i - 1) + 0.05 * knicks);
      final r = Rect.fromCenter(center: Offset.zero, width: breit, height: hoch * (1 - 0.1 * knicks)), f = const [Color(0xFFF58FB4), Color(0xFF7ABBE8), Color(0xFFFFC34A)][i];
      c
        ..drawRRect(RRect.fromRectAndRadius(r.shift(const Offset(0.8, 1.2)), const Radius.circular(4)), Paint()..color = const Color(0x44000000))
        ..drawPath(Path()..moveTo(-6, r.bottom - 1)..lineTo(-9, r.bottom + 5)..lineTo(0, r.bottom - 1)..close(), Paint()..color = Garten.creme)
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), Paint()..color = Garten.creme);
      schreibe(c, text, Offset(-3, weit ? 1.2 : 0.6), gross: weit ? 3.5 : 3.3, farbe: Garten.tinte, breite: breit - 3);
      final auf = da2 < 0 ? 0.0 : Curves.easeOutBack.transform(sanft(da2, 0, 0.3));
      if (auf > 0) {
        c
          ..save()
          ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)))
          ..drawRect(Rect.fromLTRB(r.right - 7, r.top, r.right - 5, r.bottom), Paint()..color = f.withValues(alpha: 0.7))
          ..restore();
        _band(c, Offset(r.right - 6, r.top + 0.6), auf, f, g: weit ? 0.95 : 0.8);
      }
      c.restore();
    }
    // Du nickst jedes Mal zurück.
    c
      ..save()
      ..translate(weit ? m - 60 : m - 19, 6.6);
    _du.male(c, weg: 0, tempo: 0, licht: 0.95, zeit: t, nickt: 0.02 + 0.26 * (n > 0 ? stoss(da - 0.2, 0.6) : 0), beugt: 0.1 * (n > 0 ? stoss(da - 0.2, 0.6) : 0), hand: const Offset(3, -12.6), andere: const Offset(2, -12.8), hutDafuer: Garten.strohhut);
    Garten.stiefel(c, licht: 0.95);
    c
      ..restore()
      ..restore();
  }

  // ------------------------------------------------------------------ Einer ist leer

  /// Ein Gartenstuhl von hinten, der Boden in [o]. Wer darauf sitzt, trägt einen gelben Regenumhang mit Kapuze.
  static void _stuhl(Canvas c, Offset o, double t, int i, {required bool leer, double licht = 1}) {
    Color f(Color x) => mische(x, const Color(0xFF191430), 0.5 * (1 - licht));
    if (!leer) {
      final w = 0.5 * math.sin(t * 0.9 + i * 1.7);
      c
        // Stiefel unter dem Stuhl, breite Schultern, zwei Ärmel, die Kapuze.
        ..drawRRect(RRect.fromLTRBR(o.dx - 4, o.dy - 4, o.dx - 1, o.dy + 1, const Radius.circular(0.9)), Paint()..color = f(const Color(0xFF2F7A4A)))
        ..drawRRect(RRect.fromLTRBR(o.dx + 1, o.dy - 4, o.dx + 4, o.dy + 1, const Radius.circular(0.9)), Paint()..color = f(const Color(0xFF2F7A4A)))
        ..drawPath(Path()..moveTo(o.dx - 7, o.dy - 3)..lineTo(o.dx - 7.2, o.dy - 13)..quadraticBezierTo(o.dx - 7 + w, o.dy - 18.4, o.dx - 2 + w, o.dy - 18.8)..lineTo(o.dx + 2 + w, o.dy - 18.8)..quadraticBezierTo(o.dx + 7 + w, o.dy - 18.4, o.dx + 7.2, o.dy - 13)..lineTo(o.dx + 7, o.dy - 3)..close(), Paint()..color = f(const Color(0xFFF0C23E)))
        ..drawLine(Offset(o.dx - 4.6, o.dy - 15), Offset(o.dx - 4.8, o.dy - 4), strich(f(const Color(0xFFC4962A)), 0.45))
        ..drawLine(Offset(o.dx + 4.6, o.dy - 15), Offset(o.dx + 4.8, o.dy - 4), strich(f(const Color(0xFFC4962A)), 0.45))
        ..drawOval(Rect.fromCenter(center: Offset(o.dx + 1.4 * w, o.dy - 21.6), width: 7, height: 7.6), Paint()..color = f(const Color(0xFFFAD766)))
        ..drawArc(Rect.fromCenter(center: Offset(o.dx + 1.4 * w, o.dy - 19.4), width: 7, height: 3.4), 0.2, 2.7, false, strich(f(const Color(0xFFC4962A)), 0.5))
        ..drawLine(Offset(o.dx + w, o.dy - 16), Offset(o.dx, o.dy - 5), strich(f(const Color(0xFFC4962A)), 0.5));
    }
    final holz = strich(f(const Color(0xFF6E4A34)), 1.3);
    c
      ..drawLine(Offset(o.dx - 5.4, o.dy - 14), Offset(o.dx - 5.4, o.dy), holz)
      ..drawLine(Offset(o.dx + 5.4, o.dy - 14), Offset(o.dx + 5.4, o.dy), holz)
      ..drawLine(Offset(o.dx - 5.4, o.dy - 13), Offset(o.dx + 5.4, o.dy - 13), holz)
      ..drawLine(Offset(o.dx - 5.4, o.dy - 9.6), Offset(o.dx + 5.4, o.dy - 9.6), holz)
      ..drawRect(Rect.fromLTRB(o.dx - 5.8, o.dy - 6.4, o.dx + 5.8, o.dy - 4.8), Paint()..color = f(const Color(0xFF8A5F40)));
  }

  void _maleStuehle(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.96), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit;
    Garten.heim(c, b, weit ? m - 23 : m, t, an: 0.7);
    // Neun Stühle, von hinten, alle in Vereinsumhängen. Man sieht nur, wo niemand sitzt.
    final wo = <Offset>[
      for (var i = 0; i < 9; i++) weit ? Offset(m + (i - 4) * 14.6, i.isEven ? 4.6 : 0.6) : Offset(m + (i % 3 - 1) * 17.0 + (i ~/ 3 == 1 ? 3 : 0), const [-13.0, -1.0, 11.0][i ~/ 3]),
    ];
    const leer = 6;
    final gezaehlt = n >= 5 ? 9 : n * 2;
    var zahl = 0;
    for (final (i, o) in wo.indexed) {
      if (i == leer) schein(c, o + const Offset(0, -10), 13, Garten.warm, 0.5 * (n >= 5 ? sanft(da, 0.1, 0.5) : 0));
      _stuhl(c, o, t, i, leer: i == leer, licht: 0.85);
      if (i < gezaehlt) {
        final auf = i >= gezaehlt - (n >= 5 ? 1 : 2) ? sanft(da, 0.1 * (i % 2), 0.2 + 0.1 * (i % 2)) : 1.0, p = o + Offset(0, i == leer ? -19 : -31);
        if (i != leer) zahl++;
        c.drawCircle(p, 2.9 * auf, Paint()..color = i == leer ? Garten.rot : Garten.creme);
        if (auf > 0.5) schreibe(c, i == leer ? '?' : '$zahl', p, gross: 3.6 * auf, farbe: i == leer ? Colors.white : Garten.tinte);
      }
    }
    c.restore();
  }
}
