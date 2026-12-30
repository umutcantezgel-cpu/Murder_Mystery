import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../auftakt/fussgaenger.dart';
import 'burg.dart';
import 'pinsel.dart';
import 'stand.dart';
import 'villa.dart';

/// Gewölbe, sieben Uhr: ein Streifen Licht mit einem Ziel, zwanzig Schuhe ohne Besitzer, ein Kabel hinunter ins Tal und die
/// wichtigste Frage des Morgens.
class AnkunftInOrdnung extends Ankunftsbild {
  AnkunftInOrdnung(super.look);

  static const _wach = 1, _kabel = 2, _kartoffeln = 3;

  @override
  List<String> get atmo => const ['atmo_morgen', 'atmo_morgen', 'atmo_schneemorgen', 'atmo_morgen'];

  @override
  late final List<Augenblick> ablauf = [
    Augenblick(zeile: 0, nach: 2.4, tat: Tat.ziehen((l) => l.ankunft_gw9_licht, Icons.wb_twilight_rounded, dauer: 3.2, weg: 0.8, ab: 0.8, klang: (n) {
      if (n == 2) Klang.instanz.spiele('tuer_quietsch', varianten: 2, laut: 0.35);
      if (n == 20) Klang.instanz.spiele('regung_glas', varianten: 1, laut: 0.6, tonhoehe: 1.2);
    })),
    Augenblick(zeile: 1, nach: 2.6, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw9_wecken, Icons.alarm_rounded, mal: 4, ab: 1, pause: 0.9, klang: (n) {
      Klang.instanz.spiele('eigen_knie', varianten: 1, laut: 0.6, tonhoehe: 0.86 + 0.08 * n);
      if (n >= 3) Klang.instanz.spiele('gang_leder', varianten: 4, laut: 0.5, nach: const Duration(milliseconds: 500));
    })),
    Augenblick(zeile: 2, nach: 2.6, schnitt: true, tat: Tat.halten((l) => l.ankunft_gw9_kabel, Icons.phone_in_talk_outlined, dauer: 5.4, ab: 1.2, klang: (n) {
      if (n < 17 && n % 4 == 1) Klang.instanz.spiele('morse_kurz', varianten: 1, laut: 0.25, tonhoehe: 1 + 0.02 * n);
      if (n == 19) Klang.instanz.einmal('szene_anrufbeantworter', laut: 0.8);
    })),
    Augenblick(zeile: 3, nach: 2.8, schnitt: true, tat: Tat.tippen((l) => l.ankunft_gw9_melden, Icons.back_hand_outlined, mal: 2, ab: 2, pause: 1.2, klang: (n) => Klang.instanz.spiele(n == 1 ? 'regung_stoff' : 'pass_kartoffel', varianten: 1, laut: 0.7))),
  ];

  late final _du = Fussgaenger(look, karton: false, schal: false);

  @override
  void male(Canvas c, Size s, Ankunftsstand a) {
    c.save();
    final b = buehne(c, s, sicht: 62);
    switch (a.i) {
      case _wach:
        _maleWach(c, b, a);
      case _kabel:
        _maleKabel(c, b, a);
      case _kartoffeln:
        _maleKartoffeln(c, b, a);
      default:
        _maleLicht(c, b, a);
    }
    vignette(c, Rect.fromLTRB(0, -b.hoch, b.breit, b.tief));
    c.restore();
  }

  // ------------------------------------------------------------------ So schmal wie ein Lineal

  void _maleLicht(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, 1), m = b.breit / 2, t = a.zeit, p = a.anteil(0), f = a.fertigHer(0), ky = weit ? -32.0 : -40.0;
    Burg.raum(c, b, m, t, an: 0.4 + 0.14 * p, kerzen: 0);
    // Der Tisch von schräg oben, alles, was von der Nacht übrig ist.
    final tisch = Path()..moveTo(-4, ky)..lineTo(b.breit + 4, ky)..lineTo(b.breit + 4, b.tief + 2)..lineTo(-4, b.tief + 2)..close();
    c
      ..drawPath(tisch, Paint()..color = const Color(0xFF6A4834))
      ..drawRect(Rect.fromLTRB(-4, ky - 1.2, b.breit + 4, ky + 0.8), Paint()..color = const Color(0xFF8A6246));
    for (var i = 1; i < 6; i++) {
      c.drawLine(Offset(-4, ky + 9.0 * i), Offset(b.breit + 4, ky + 9.0 * i), strich(const Color(0xFF52362A), 0.8));
    }
    for (final (i, x) in const [-0.62, -0.2, 0.24, 0.78].indexed) {
      final o = Offset(m + x * (weit ? 70 : 28), ky + (i.isEven ? 25 : 6));
      c
        ..drawOval(Rect.fromCenter(center: o, width: 13, height: 6), Paint()..color = const Color(0xFFB9C2D2))
        ..drawOval(Rect.fromCenter(center: o - const Offset(0, 0.5), width: 12, height: 5.2), Paint()..color = const Color(0xFFD9E0EA))
        ..drawOval(Rect.fromCenter(center: o - const Offset(0, 0.4), width: 7.4, height: 2.8), strich(const Color(0xFFB4BECF), 0.4));
      for (var k = 0; k < 4; k++) {
        c.drawCircle(o + Offset(-2.4 + 5 * wuerfel(i * 5 + k), -1 + 1.6 * wuerfel(i + k * 7)), 0.4, Paint()..color = const Color(0xFF8A5A3A));
      }
    }
    Burg.krone(c, Offset(m - (weit ? 30 : 11), ky + 33), g: 1.4, winkel: 0.5);
    // Das Glas mit dem Honig, ganz am Ende.
    final hx = m + (weit ? 44 : 17), hy = ky + 21, von = Offset(-6, ky + 11), ziel = Offset(hx, hy - 2), r = ziel - von, l = r.distance * p;
    if (p > 0.005) {
      final ein = r / r.distance, quer = Offset(-ein.dy, ein.dx) * 2.1, ende = von + ein * l;
      c.drawPath(Path()..moveTo((von + quer * 0.8).dx, (von + quer * 0.8).dy)..lineTo((ende + quer).dx, (ende + quer).dy)..lineTo((ende - quer).dx, (ende - quer).dy)..lineTo((von - quer * 0.8).dx, (von - quer * 0.8).dy)..close(), Paint()..color = const Color(0xD9FFE6A8));
      // Man könnte damit messen.
      for (var i = 1; i * 4.0 < l; i++) {
        final o = von + ein * (i * 4.0);
        c.drawLine(o + quer, o + quer - quer * (i % 5 == 0 ? 1.1 : 0.6), strich(const Color(0xFFB08A48), 0.35));
      }
    }
    final glueht = sanft(p, 0.9, 1);
    schein(c, Offset(hx, hy - 5), 24, const Color(0xFFFFC247), 0.75 * glueht);
    c
      ..drawOval(Rect.fromCenter(center: Offset(hx + 1, hy + 0.6), width: 13, height: 3), Paint()..color = const Color(0x55000000))
      ..drawRRect(RRect.fromLTRBR(hx - 5.4, hy - 11, hx + 5.4, hy, const Radius.circular(2)), Paint()..color = mische(const Color(0xFF9A6420), const Color(0xFFFFB52E), 0.35 + 0.65 * glueht))
      ..drawRRect(RRect.fromLTRBR(hx - 4.4, hy - 10, hx - 2.8, hy - 2, const Radius.circular(0.8)), Paint()..color = Colors.white.withValues(alpha: 0.25 + 0.45 * glueht))
      ..drawRect(Rect.fromLTRB(hx - 5.8, hy - 13.4, hx + 5.8, hy - 10.4), Paint()..color = const Color(0xFFB8443C))
      ..drawRRect(RRect.fromLTRBR(hx - 2, hy - 8, hx + 4.2, hy - 3, const Radius.circular(0.6)), Paint()..color = const Color(0xFFFFF3D0));
    // Eine kleine Biene auf dem Etikett.
    c
      ..drawOval(Rect.fromCenter(center: Offset(hx + 1.1, hy - 5.3), width: 3, height: 1.9), Paint()..color = const Color(0xFFE2A21E))
      ..drawLine(Offset(hx + 0.8, hy - 6.2), Offset(hx + 0.8, hy - 4.4), strich(Burg.tinte, 0.4))
      ..drawLine(Offset(hx + 1.7, hy - 6.1), Offset(hx + 1.7, hy - 4.5), strich(Burg.tinte, 0.4))
      ..drawOval(Rect.fromCenter(center: Offset(hx + 0.8, hy - 6.8), width: 1.3, height: 1.4), Paint()..color = const Color(0xCCDDEBFA));
    if (f > 0) {
      for (var i = 0; i < 8; i++) {
        final w = sanft(f, 0, 0.7), g = i * math.pi / 4 + 0.2, o = Offset(hx, hy - 6);
        c.drawLine(o + Offset(math.cos(g) * 9, math.sin(g) * 9), o + Offset(math.cos(g), math.sin(g)) * (9 + 4 * w), strich(const Color(0xFFFFE6A8).withValues(alpha: 1 - 0.5 * w), 0.7));
      }
    }
    // Staub im Licht.
    for (var i = 0; i < 14; i++) {
      final w = wuerfel(i + 3);
      if (w * r.distance > l) continue;
      final o = von + r * w + Offset(math.sin(t * 0.7 + i) * 2, -2 - 5 * wuerfel(i + 60) + math.cos(t * 0.5 + i));
      c.drawCircle(o, 0.35, Paint()..color = const Color(0xFFFFF3C8).withValues(alpha: 0.7));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ „Wo ist mein Schuh?“ – „Das ist meiner.“

  void _maleWach(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.14 : 0.92), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.seit, rede = [for (final x in RegExp('[„“](.+?),?[“”]').allMatches(saetze[1])) x.group(1)!];
    Burg.raum(c, b, m, t, an: 0.66 + 0.07 * n, kerzen: 0);
    schein(c, Offset(m - (weit ? 60 : 30), -20), 60, const Color(0xFFFFE6A8), 0.36);
    final leute = [Burg.tomasz, Burg.zofia, Burg.dino, Burg.elif], d = weit ? 23.0 : 13.6, y = weit ? 3.2 : 4.4;
    for (final (i, wer) in leute.indexed) {
      final x = m + (i - 1.5) * d, auf = n > i ? (n == i + 1 ? sanft(da, 0, 0.45) : 1.0) : 0.0;
      if (auf < 0.5) {
        // Noch ein Haufen Decke mit Haaren.
        c
          ..save()
          ..translate(x, y)
          ..scale(1, 1 + 0.03 * math.sin(t * 1.5 + i) + 0.5 * auf)
          ..drawPath(Path()..moveTo(-9, 0)..quadraticBezierTo(-10, -6, -3, -7)..quadraticBezierTo(5, -8, 9, -4)..quadraticBezierTo(10, -1, 9, 0)..close(), Paint()..color = Burg.decken[i])
          ..drawLine(const Offset(-6, -4.4), const Offset(8, -2.6), strich(const Color(0x40FFFFFF), 0.8))
          ..drawLine(const Offset(-7, -1.8), const Offset(8.6, -0.8), strich(const Color(0x40FFFFFF), 0.8))
          ..drawOval(Rect.fromCenter(center: const Offset(-8.4, -3), width: 5, height: 4.6), Paint()..color = const Color(0xFFEBC8AC))
          ..drawPath(Path()..addArc(Rect.fromCenter(center: const Offset(-8.8, -3.4), width: 5.4, height: 5), math.pi * 0.7, math.pi)..close(), Paint()..color = [const Color(0xFF8A6A45), const Color(0xFFE6CF96), const Color(0xFF4A3222), const Color(0xFF3A2618)][i])
          ..restore();
        final z = (t * 0.26 + i * 0.3) % 1, o = Offset(x - 6 + 3 * z, y - 9 - 8 * z), g = 0.7 + 0.8 * z;
        c.drawPath(Path()..moveTo(o.dx - g, o.dy - g)..lineTo(o.dx + g, o.dy - g)..lineTo(o.dx - g, o.dy + g)..lineTo(o.dx + g, o.dy + g), strich(Burg.creme.withValues(alpha: 0.7 * math.sin(z * math.pi)), 0.42));
      } else {
        // Knack.
        final sucht = i == 2 && n >= 3, haelt = i == 3 && n >= 4;
        wer.male(c, Offset(x, y - 1), zeit: t + i, links: i == 3 || (i == 1 && n >= 3), licht: 0.96, beugt: 0.34 * (1 - sanft(auf, 0.5, 1)) + (sucht ? 0.14 : 0), nickt: sucht ? 0.16 + 0.1 * math.sin(t * 3) : 0.04, augenZu: i < 2 && (t + i) % 3 < 1.2, hand: haelt ? const Offset(7.4, -22) : sucht ? const Offset(6, -14) : Offset(i == 0 ? 4.4 : 3, i == 0 ? -22 : -12.4), andere: i == 1 ? const Offset(-3, -28) : const Offset(1.6, -11.6), inDerHand: haelt ? (c) => Burg.stiefel(c, const Offset(-0.6, 4.4), g: 0.52, farbe: const Color(0xFF8A3A46)) : null);
        final knack = n == i + 1 ? da : 9.0;
        if (knack < 0.8) {
          for (final s in const [-2.4, 2.4]) {
            for (var k = 0; k < 5; k++) {
              final g = -math.pi * (0.1 + 0.8 * k / 4), o = Offset(x + s, y - 5.4), r = 2 + 3.4 * sanft(knack, 0, 0.5);
              c.drawLine(o + Offset(math.cos(g), math.sin(g)) * r, o + Offset(math.cos(g), math.sin(g)) * (r + 1.6), strich(const Color(0xFFFFE6A8).withValues(alpha: 1 - sanft(knack, 0.4, 0.8)), 0.5));
            }
          }
        }
      }
    }
    if (n >= 3 && rede.isNotEmpty) blase(c, Offset(m + 0.5 * d + 1, weit ? -28 : -34), weit ? rede[0] : zweizeilig(rede[0]), n == 3 ? sanft(da, 0.5, 0.75) : 1, gross: weit ? 3.8 : 3.3, links: true);
    if (n >= 4 && rede.length > 1) blase(c, Offset(m + 1.5 * d - 2, weit ? -26 : -24.6), weit ? rede[1] : zweizeilig(rede[1]), sanft(da, 0.6, 0.85), gross: weit ? 3.8 : 3, links: !weit);
    // Schuhe überall, nur nie zwei gleiche nebeneinander.
    for (var i = 0; i < (weit ? 7 : 4); i++) {
      final x = m + (i - (weit ? 3 : 1.5)) * (weit ? 17.0 : 13.0) + 3 * wuerfel(i), g = 0.62;
      Burg.stiefel(c, Offset(x, y + 5 + 2.6 * wuerfel(i + 4)), g: g, links: wuerfel(i + 9) > 0.5, farbe: const [Color(0xFF7A4A34), Color(0xFF3A4668), Color(0xFF55603A), Color(0xFF6A5A7A), Color(0xFFB07A3A), Color(0xFF7A4A34), Color(0xFF3A4668)][i]);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Um acht wird im Tal ein Anrufbeantworter abgehört

  void _maleKabel(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = b0, m = b.breit / 2, t = a.zeit, p = a.anteil(_kabel), da = a.her(_kabel), fahrt = sanft(p, 0.02, 0.86);
    // Die Fahrt geht nach rechts und nach unten: Burg, Masten, Wald, eine Stube im Tal.
    const weg = 230.0, tal = 64.0;
    final kx = weg * fahrt, ky = tal * fahrt;
    verlauf(c, Rect.fromLTRB(-2, -b.hoch - 2, b.breit + 2, b.tief + 2), const [Color(0xFF6E8FC8), Color(0xFFB9C8E8), Color(0xFFFFE0B8), Color(0xFFF4E8E0)], const [0, 0.34, 0.62, 1]);
    c.drawCircle(Offset(m + (weit ? 34 : 14) - kx * 0.06, -14 + ky * 0.1), 5.4, Paint()..color = const Color(0xFFFFF6DC));
    schein(c, Offset(m + (weit ? 34 : 14) - kx * 0.06, -14 + ky * 0.1), 34, const Color(0xFFFFF0C0), 0.7);
    c
      ..save()
      ..translate(-kx * 0.2, 0)
      ..drawPath(huegel(-20, b.breit + 80, 17, 9, 17, 2), Paint()..color = const Color(0xFF9FB2D8))
      ..drawRect(Rect.fromLTRB(-20, 1.6, b.breit + 80, b.tief + 4), Paint()..color = const Color(0xFF9FB2D8))
      ..restore()
      ..save()
      ..translate(-kx, -ky);
    double hang(double x) => 1 + tal * sanft((x - m) / weg, 0.02, 0.98);
    final boden = Path()..moveTo(-80, tal + 80)..lineTo(-80, 1);
    for (var x = -80.0; x <= weg + b.breit + 60; x += 5) {
      boden.lineTo(x, hang(x) + 0.7 * math.sin(x * 0.13));
    }
    boden
      ..lineTo(weg + b.breit + 60, tal + 80)
      ..close();
    c.drawPath(boden, Paint()..color = const Color(0xFFF0F5FF));
    for (var i = 0; i < 26; i++) {
      final x = -30 + 12.4 * i + 6 * wuerfel(i), h = 9 + 7 * wuerfel(i + 5), y = hang(x) + 2 + 3 * wuerfel(i + 8);
      if ((x - (m - 4)).abs() < 34 || (x - (m + weg)).abs() < 40) continue;
      for (var k = 0; k < 3; k++) {
        c.drawPath(Path()..moveTo(x - h * (0.36 - 0.08 * k), y - h * 0.26 * k)..lineTo(x, y - h * (0.5 + 0.26 * k))..lineTo(x + h * (0.36 - 0.08 * k), y - h * 0.26 * k)..close(), Paint()..color = k.isEven ? const Color(0xFF4E6E8C) : const Color(0xFFDCE8F8));
      }
    }
    // Die Burg.
    final bx = m - (weit ? 8 : 6);
    const wand = Color(0xFF7886AA), tief = Color(0xFF5F6C92);
    for (final (l, oben, r) in const [(-20.0, -15.0, 20.0), (-24.0, -22.0, -13.0), (8.0, -34.0, 20.0)]) {
      c.drawRect(Rect.fromLTRB(bx + l, oben, bx + r, 3), Paint()..color = l == 8 ? tief : wand);
      for (var x = l; x < r - 1; x += 4) {
        c
          ..drawRect(Rect.fromLTRB(bx + x, oben - 2.4, bx + x + 2.4, oben + 0.4), Paint()..color = l == 8 ? tief : wand)
          ..drawRect(Rect.fromLTRB(bx + x - 0.2, oben - 3, bx + x + 2.6, oben - 2), Paint()..color = Colors.white);
      }
    }
    c
      ..drawRRect(RRect.fromLTRBAndCorners(bx - 4, -9, bx + 3, 3, topLeft: const Radius.circular(3.5), topRight: const Radius.circular(3.5)), Paint()..color = const Color(0xFF33406A))
      ..drawRRect(RRect.fromLTRBAndCorners(bx + 12.4, -28, bx + 15.6, -22, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6)), Paint()..color = Burg.warm);
    // Masten und Draht, darauf ein Lichtpunkt: eine Stimme, die schon seit vier Uhr dort unten wartet.
    final masten = [for (var i = 0; i <= 6; i++) () {
      final x = bx + 20 + i * (weg - 22) / 6;
      return Offset(x, hang(x) - 17);
    }()];
    for (var i = 0; i < masten.length; i++) {
      final o = masten[i];
      c
        ..drawLine(o - const Offset(0, 2), Offset(o.dx, hang(o.dx) + 1), strich(const Color(0xFF5A4438), 1))
        ..drawLine(o - const Offset(3, 0), o + const Offset(3, 0), strich(const Color(0xFF5A4438), 0.8))
        ..drawLine(o - const Offset(3, 0.7), o + const Offset(3, -0.7), strich(Colors.white, 0.5));
      if (i == 0) {
        c.drawPath(Path()..moveTo(bx + 14, -24)..quadraticBezierTo(bx + 17, -19, o.dx, o.dy), strich(const Color(0xFF3A3040), 0.35));
      } else {
        final v = masten[i - 1];
        c.drawPath(Path()..moveTo(v.dx, v.dy)..quadraticBezierTo((v.dx + o.dx) / 2, (v.dy + o.dy) / 2 + 5, o.dx, o.dy), strich(const Color(0xFF3A3040), 0.35));
      }
      if (i == 3) {
        // Drei Spatzen, die nichts wissen.
        for (var k = 0; k < 3; k++) {
          final q = o + Offset(-9 + 2.6 * k, -1 + 0.6 * k);
          c
            ..drawOval(Rect.fromCenter(center: q, width: 2, height: 1.5), Paint()..color = const Color(0xFF6A5040))
            ..drawCircle(q + const Offset(0.8, -0.8), 0.6, Paint()..color = const Color(0xFF6A5040));
        }
      }
    }
    if (p > 0.02 && p < 0.92) {
      final w = sanft(p, 0.02, 0.88) * (masten.length - 1), i = w.floor().clamp(0, masten.length - 2), q = w - i, o = Offset.lerp(masten[i], masten[i + 1], q)! + Offset(0, 10 * q * (1 - q));
      schein(c, o, 6, const Color(0xFFFF7A5A), 0.9);
      c.drawCircle(o, 0.8, Paint()..color = const Color(0xFFFFF3E0));
    }
    // Die Stube: aufgeschnitten wie ein Puppenhaus. Darin ein Apparat, der blinkt.
    final sx = m + weg, sy = tal + 3.0;
    c
      ..drawRect(Rect.fromLTRB(sx - 24, sy - 30, sx + 24, sy), Paint()..color = const Color(0xFFE9C79A))
      ..drawPath(Path()..moveTo(sx - 28, sy - 29)..lineTo(sx, sy - 45)..lineTo(sx + 28, sy - 29)..close(), Paint()..color = const Color(0xFFA8483A))
      ..drawPath(Path()..moveTo(sx - 28.6, sy - 29)..lineTo(sx, sy - 46.6)..lineTo(sx + 28.6, sy - 29), strich(Colors.white, 2.2))
      ..drawRect(Rect.fromLTRB(sx - 21, sy - 27, sx + 21, sy - 1), Paint()..color = const Color(0xFF6A8A7A));
    for (var i = 0; i < 10; i++) {
      c.drawLine(Offset(sx - 19 + 4.2 * i, sy - 27), Offset(sx - 19 + 4.2 * i, sy - 1), strich(const Color(0xFF7A9A8A), 0.6));
    }
    // Uhr: fünf nach sieben. Darunter der Tisch mit Deckchen.
    final u = Offset(sx - 12, sy - 20);
    c
      ..drawCircle(u, 4, Paint()..color = Burg.creme)
      ..drawCircle(u, 4, strich(Burg.balken, 0.7))
      ..drawLine(u, u + const Offset(-1.3, 1.6), strich(Burg.tinte, 0.6))
      ..drawLine(u, u + const Offset(1.4, -2.6), strich(Burg.tinte, 0.45))
      ..drawRect(Rect.fromLTRB(sx - 9, sy - 11, sx + 17, sy - 9.4), Paint()..color = Burg.holzHell)
      ..drawRect(Rect.fromLTRB(sx - 7, sy - 9.4, sx - 5.4, sy - 1), Paint()..color = Burg.holz)
      ..drawRect(Rect.fromLTRB(sx + 13.4, sy - 9.4, sx + 15, sy - 1), Paint()..color = Burg.holz)
      ..drawPath(Path()..moveTo(sx - 5, sy - 11)..lineTo(sx + 13, sy - 11)..lineTo(sx + 9, sy - 7)..lineTo(sx + 4, sy - 9)..lineTo(sx - 1, sy - 7)..close(), Paint()..color = const Color(0xFFF7F1E4))
      ..drawRRect(RRect.fromLTRBR(sx - 2.4, sy - 16.4, sx + 10.4, sy - 11, const Radius.circular(1)), Paint()..color = const Color(0xFF3A3440))
      ..drawRRect(RRect.fromLTRBR(sx - 1, sy - 15.4, sx + 5, sy - 12.4, const Radius.circular(0.4)), Paint()..color = const Color(0xFF8E98B0))
      ..drawCircle(Offset(sx + 0.8, sy - 13.9), 0.9, Paint()..color = Burg.tinte)
      ..drawCircle(Offset(sx + 3.2, sy - 13.9), 0.9, Paint()..color = Burg.tinte);
    final blinkt = p > 0.86 && (t * 1.6) % 1 < 0.55;
    if (blinkt) schein(c, Offset(sx + 7.6, sy - 13.8), 9, const Color(0xFFFF3A2A), 0.9);
    c
      ..drawCircle(Offset(sx + 7.6, sy - 13.8), 1.2, Paint()..color = blinkt ? const Color(0xFFFF6A5A) : const Color(0xFF6A2020))
      ..restore();
    // Bevor es losgeht: deine Hand auf der Tasche, zwei Kanten Papier.
    final tasche = 1 - sanft(p, 0.02, 0.12);
    if (tasche > 0) {
      final o = Offset(m + (weit ? 30 : 12), (weit ? -34 : -44) - 6 * (1 - tasche)), auf = sanft(da, 0.3, 0.8) * tasche;
      Burg.gedanke(c, o, 30 * 1.0, 23, Offset(m + (weit ? 14 : 8), -12), auf);
      if (auf > 0.5) {
        final mantel = Color(0xFF000000 | int.parse(look.coat.substring(1), radix: 16));
        for (final (i, dy) in const [(0, -7.6), (1, -5.4)]) {
          c
            ..save()
            ..translate(o.dx + (i == 0 ? -1.4 : 1.2), o.dy + dy * auf + 3)
            ..rotate(i == 0 ? -0.09 : 0.07);
          Burg.zettel(c, Offset.zero, 11, 9, drauf: (c) => Burg.zeile(c, const Offset(-4, -2.4), 7.6, const Color(0xFF38405E), saat: i, d: 0.45));
          c.restore();
        }
        c
          ..drawRRect(RRect.fromLTRBR(o.dx - 9, o.dy - 1, o.dx + 9, o.dy + 8.6, const Radius.circular(1.4)), Paint()..color = mantel)
          ..drawRRect(RRect.fromLTRBR(o.dx - 9, o.dy - 1, o.dx + 9, o.dy + 2, const Radius.circular(1)), Paint()..color = mische(mantel, Colors.black, 0.25));
      }
    }
    c.restore();
  }

  // ------------------------------------------------------------------ „So. Wer macht jetzt die Kartoffeln?“

  void _maleKartoffeln(Canvas c, Buehne b0, Ankunftsstand a) {
    c.save();
    final weit = b0.breit > 100, b = Villa.naeher(c, b0, weit ? 1.18 : 0.94), m = b.breit / 2, t = a.zeit, n = a.mal, da = a.her(_kartoffeln), seit = a.seit, sx = m + (weit ? 20 : 10), wach = sanft(da, 0.6, 0.8);
    Burg.raum(c, b, m, t, an: 0.82, kerzen: 0);
    if (weit) Burg.kamin(c, m + 56, t, glut: 0.12);
    schein(c, Offset(m - (weit ? 70 : 30), -24), 70, const Color(0xFFFFE6A8), 0.4);
    // Im Sessel. Der Beutel ist längst aufgetaut und rutscht.
    final rutscht = sanft(da, 0.9, 1.3);
    Burg.sessel(c, Offset(sx, 3), links: true);
    Burg.wartBlank.sitze(c, Offset(sx, 3), zeit: t, links: true, sitz: 7.4, augenZu: wach < 0.5, nickt: 0.26 * (1 - wach) - 0.04 * wach, hand: n >= 1 ? Offset.lerp(const Offset(6.4, -13.8), const Offset(8.6, -18.6), sanft(seit, 0.1, 0.4))! : const Offset(6.4, -13.8), andere: const Offset(5.6, -13.4));
    Burg.sessel(c, Offset(sx, 3), links: true, davor: true);
    final e = Offset.lerp(Offset(sx + 0.4, -26.6), Offset(sx - 7.4, 2.4), Curves.easeIn.transform(rutscht))!;
    Burg.erbsen(c, e + Offset(-3 * math.sin(rutscht * math.pi), 0), g: 1.05, winkel: -2.2 * rutscht);
    final sagt = [for (final x in RegExp('[„“](.+?),?[“”]').allMatches(saetze[3])) x.group(1)!];
    if (sagt.isNotEmpty) {
      final text = sagt.first, frage = text.contains('. ') ? text.substring(text.indexOf('. ') + 2) : text;
      blase(c, Offset(sx - 3, -25), weit ? frage : zweizeilig(frage), sanft(da, 1.5, 1.8), gross: weit ? 3.9 : 3.4, links: true);
    }
    // Erst zeigt keiner auf irgendwen. Dann hebst du die Hand. Dann zeigen alle auf dich.
    final dx = m - (weit ? 13 : 13), hoch = n >= 1 ? sanft(n == 1 ? seit : 1, 0, 0.3) : 0.0, alle = n >= 2 ? sanft(seit, 0, 0.25) : 0.0;
    final leute = [Burg.annika, Burg.kamil, Burg.derya, Burg.emre, Burg.selin, Burg.henrik], orte = weit ? const [-62.0, -51.0, -40.0, -30.0, 6.0, 38.0] : const [-27.0, -21.0, 24.0];
    for (final (i, x) in orte.indexed) {
      final links = m + x > dx, wer = leute[i];
      wer.male(c, Offset(m + x, 0.6 + (i.isOdd ? 1.4 : 0)), zeit: t + i, links: alle > 0.5 ? links : (i.isEven ? links : !links), licht: 0.92, nickt: alle > 0.5 ? 0.03 : 0.2 * math.sin(i * 2.0) - 0.06, hand: Offset.lerp(const Offset(3, -12.4), Offset(9, -19.4 + 0.4 * math.sin(t * 5 + i)), alle), andere: const Offset(1.6, -11.6), inDerHand: alle > 0.5 ? (c) => c.drawLine(Offset.zero, const Offset(2, -0.1), strich(const Color(0xFFEBC8AC), 0.7)) : null);
    }
    c
      ..save()
      ..translate(dx, 4.4);
    _du.male(c, weg: 0, tempo: 0, licht: 1, zeit: t, nickt: -0.04 * hoch + 0.1 * alle, hand: Offset.lerp(Offset.lerp(const Offset(3, -12.6), const Offset(4.4, -29.4), hoch), const Offset(5.4, -15), alle), andere: Offset.lerp(const Offset(1.4, -11.8), const Offset(4.6, -14.4), alle));
    c.restore();
    // Und schon hast du sie.
    if (alle > 0) {
      const erd = [Color(0xFFC99A5A), Color(0xFFB98848), Color(0xFFD6AC6C)];
      for (var i = 0; i < 9; i++) {
        final w = sanft(seit, 0.1 + 0.05 * i, 0.5 + 0.05 * i), von = Offset(sx - 6, -14), nach = Offset(dx + 4 + 3.2 * (i % 3) - 0.8 * (i ~/ 3) + 1, -11.6 - 2.3 * (i ~/ 3)), o = Offset.lerp(von, nach, w)! + Offset(0, -13 * math.sin(w * math.pi));
        if (w <= 0) continue;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(w * 5 + i)
          ..drawOval(Rect.fromCenter(center: Offset.zero, width: 3.7, height: 2.8), Paint()..color = erd[i % 3])
          ..drawCircle(const Offset(0.7, -0.4), 0.22, Paint()..color = const Color(0xFF7A5228))
          ..drawCircle(const Offset(-0.8, 0.3), 0.22, Paint()..color = const Color(0xFF7A5228))
          ..restore();
      }
    }
    c.restore();
  }

}
