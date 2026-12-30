import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'leute.dart';
import 'pinsel.dart';

/// Der Verein Abendfrieden: die Wiese bei Nacht, das Gewächshaus, das Vereinsheim, der Garten am Sonntag und im Schnee,
/// Zwerge, Tomaten und alle neun. Einheit und Boden wie in `pinsel.dart`.
abstract final class Garten {
  static const rand = 70.0;
  static const tinte = Color(0xFF231E2E), papier = Color(0xFFFFF8E2), warm = Color(0xFFFFD27A), laub = Color(0xFF3F8A4A), nachtlaub = Color(0xFF1F3F40), holz = Color(0xFF8A5F40), rot = Color(0xFFD9403C), creme = Color(0xFFF7EFD9), blau = Color(0xFF4FD3EE);
  static const bunt = [Color(0xFFFF8A5C), Color(0xFFFFD35C), Color(0xFF7AD9B0), Color(0xFFF58FB4), Color(0xFF8FB8F5)];

  // ------------------------------------------------------------------ Die Leute

  static final halm = Mensch('#6D7A4E', '#ecc9a8', '#c4bfb2', kopf: 'cap', breit: 0.94, hoch: 1.14);
  static final hannes = Mensch('#E2A21F', '#eec7a8', '#8a4f2a', breit: 1.18);
  static final jutta = Mensch('#2F8C93', '#f1cdb4', '#b9562e', kopf: 'bun', breit: 0.92, hoch: 0.92);
  static final ruediger = Mensch('#5B6B3A', '#dfb08e', '#8d8a80', kopf: 'fedora', breit: 1.16, hoch: 0.98);
  static final gisela = Mensch('#C23B66', '#f3d8c6', '#e6e2da', kopf: 'cloche', kleid: true, breit: 0.94);
  static final hilde = Mensch('#8E6BA8', '#f2d2bd', '#d9d6d0', kopf: 'bun', kleid: true, breit: 0.94, hoch: 0.86);
  static final tarek = Mensch('#D98E2B', '#c08a5e', '#1f1a17', breit: 0.94, hoch: 1.08);
  static final walter = Leute.walter;
  static final swantje = Mensch('#3F6FB0', '#f0cdb6', '#d8b56a', kleid: true, breit: 0.92, hoch: 1.05);
  /// Wer nur ein Umriss sein soll.
  static final umriss = Mensch('#1B1C38', '#2A2844', '#15152C', breit: 0.96);
  static final alle = [hannes, hilde, walter, swantje, tarek, gisela, ruediger, jutta];

  /// Alles, was in einem Satz in Anführungszeichen steht, der Reihe nach.
  static List<String> zitate(String satz) => [for (final z in RegExp('[„“](.+?),?[“”]').allMatches(satz)) z.group(1)!];

  /// Dein Strohhut, als `hutDafuer`.
  static void strohhut(Canvas c) => c
    ..drawPath(Path()..moveTo(-2.9, -1.4)..cubicTo(-2.9, -5.6, 2.4, -5.8, 2.4, -1.5)..close(), Paint()..color = const Color(0xFFEBCB74))
    ..drawRect(const Rect.fromLTRB(-2.85, -2.6, 2.35, -1.5), Paint()..color = const Color(0xFFC9403C))
    ..drawPath(Path()..moveTo(-5.4, -0.7)..quadraticBezierTo(-0.4, -2.8, 5.4, -0.5)..quadraticBezierTo(0, -0.7, -5.4, -0.7)..close(), Paint()..color = const Color(0xFFF6DC90));

  /// Die neuen Gummistiefel, wenn du stehst.
  static void stiefel(Canvas c, {double licht = 1}) {
    for (final (x, f) in const [(-1.5, Color(0xFF2F7A4A)), (0.6, Color(0xFF3F9A5C))]) {
      final g = mische(f, const Color(0xFF0B0A12), 0.44 * (1 - licht));
      c
        ..drawPath(Path()..moveTo(x - 1.7, -7.4)..lineTo(x + 1.7, -7.4)..lineTo(x + 1.6, -2.6)..quadraticBezierTo(x + 4.2, -2.2, x + 4.2, 0.3)..lineTo(x - 1.9, 0.3)..close(), Paint()..color = g)
        ..drawRect(Rect.fromLTRB(x - 1.9, -7.8, x + 1.9, -6.8), Paint()..color = mische(g, Colors.white, 0.25))
        ..drawRect(Rect.fromLTRB(x - 2, 0, x + 4.3, 0.9), Paint()..color = const Color(0xFF2B2430));
    }
  }

  // ------------------------------------------------------------------ Bei Nacht

  /// Himmel, Lauben mit Licht, Hecken und die Wiese. [blitz] macht für einen Augenblick alles hell, [nass] legt Pfützen aus.
  static void nacht(Canvas c, Buehne b, double weg, double t, {double blitz = 0, bool lichter = true, double nass = 0, double ab = 0}) {
    Color f(Color n) => mische(n, const Color(0xFFDDE6FF), 0.62 * blitz);
    verlauf(c, Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, ab + 1), [f(const Color(0xFF161A38)), f(const Color(0xFF2E2F5C)), f(const Color(0xFF4A3F6A))], const [0, 0.6, 1]);
    // Dicke Wolken, die sich über den Garten schieben.
    for (var i = 0; i < 5; i++) {
      final x = (i * 47.0 + t * 1.4 - weg * 0.05) % (b.breit + 100) - 50, y = -b.hoch * (0.78 + 0.12 * (i % 3)) + 2;
      for (final (dx, dy, r) in const [(0.0, 0.0, 9.0), (11.0, -3.0, 12.0), (24.0, 0.0, 9.0)]) {
        c.drawOval(Rect.fromCenter(center: Offset(x + dx, y + dy), width: r * 2.4, height: r * 1.3), Paint()..color = f(const Color(0xFF242647)));
      }
    }
    c.drawPath(huegel(-rand, b.breit + rand, 13, 5, 19, weg * 0.01 + 2), Paint()..color = f(const Color(0xFF222A4C)));
    for (var i = ((weg * 0.5 - rand) / 46).floor(); i * 46 - weg * 0.5 < b.breit + rand; i++) {
      final x = i * 46 - weg * 0.5 + 8 * wuerfel(i + 3), h = 9 + 3 * wuerfel(i + 8), an = lichter && wuerfel(i + 21) > 0.35;
      c
        ..drawRect(Rect.fromLTRB(x, -h, x + 15, 1), Paint()..color = f(const Color(0xFF2B2E50)))
        ..drawPath(Path()..moveTo(x - 2, -h)..lineTo(x + 7.5, -h - 6)..lineTo(x + 17, -h)..close(), Paint()..color = f(const Color(0xFF3B2F4E)));
      if (an) {
        schein(c, Offset(x + 5, -h + 4), 9, warm, 0.4);
        c.drawRect(Rect.fromLTRB(x + 3, -h + 2, x + 7, -h + 6), Paint()..color = warm);
      }
      c
        ..drawCircle(Offset(x + 26, -8), 6.4, Paint()..color = f(nachtlaub))
        ..drawCircle(Offset(x + 32, -6), 5, Paint()..color = f(const Color(0xFF19353A)));
    }
    c.drawRect(Rect.fromLTRB(-rand, -4.6, b.breit + rand, 1), Paint()..color = f(const Color(0xFF17323A)));
    verlauf(c, Rect.fromLTRB(-rand, ab, b.breit + rand, b.tief + 2), [f(const Color(0xFF2C5346)), f(const Color(0xFF1A3230)), const Color(0xFF0C1518)], const [0, 0.45, 1]);
    for (var i = ((weg - rand) / 3.1).floor(); i * 3.1 - weg < b.breit + rand; i++) {
      final x = i * 3.1 - weg + 2 * wuerfel(i), y = ab + 0.8 + 6 * wuerfel(i + 40), h = 1.4 + 1.8 * wuerfel(i + 9);
      c.drawLine(Offset(x, y), Offset(x + 0.5 * math.sin(t * 1.6 + i) + 0.4, y - h), strich(f(i % 3 == 0 ? const Color(0xFF4A7A5E) : const Color(0xFF23463C)), 0.4));
    }
    if (nass > 0) {
      for (var i = ((weg - rand) / 31).floor(); i * 31 - weg < b.breit + rand; i++) {
        final o = Offset(i * 31 - weg + 14 * wuerfel(i), ab + 5 + 5 * wuerfel(i + 6)), w = 8 + 6 * wuerfel(i + 2);
        c.drawOval(Rect.fromCenter(center: o, width: w, height: w * 0.16), Paint()..color = f(const Color(0xFF56709A)).withValues(alpha: 0.7 * nass));
      }
    }
  }

  /// Die Lampions vom Sommerfest an ihrer Schnur, von [von] nach [bis] in der Höhe [y].
  static void lampions(Canvas c, double von, double bis, double y, double t, {double an = 1, double wind = 0.3}) {
    final n = ((bis - von) / 13).round();
    for (var i = 0; i < n; i++) {
      final l = von + (bis - von) * i / n, r = von + (bis - von) * (i + 1) / n, m = (l + r) / 2 + wind * 2 * math.sin(t * 1.7 + i), f = bunt[i % 5];
      c
        ..drawPath(Path()..moveTo(l, y)..quadraticBezierTo((l + r) / 2, y + 5, r, y), strich(const Color(0xFF14142A), 0.3))
        ..drawLine(Offset((l + r) / 2, y + 2.4), Offset(m, y + 4), strich(const Color(0xFF14142A), 0.3));
      if (an > 0) schein(c, Offset(m, y + 6.4), 9, f, 0.34 * an);
      c
        ..drawOval(Rect.fromCenter(center: Offset(m, y + 6.4), width: 5.2, height: 5.6), Paint()..color = mische(mische(f, const Color(0xFF1A1A34), 0.6), f, an))
        ..drawOval(Rect.fromCenter(center: Offset(m, y + 6.4), width: 2.2, height: 5.6), Paint()..color = Colors.white.withValues(alpha: 0.1 + 0.18 * an))
        ..drawRect(Rect.fromLTRB(m - 1.2, y + 3.2, m + 1.2, y + 4), Paint()..color = const Color(0xFF14142A));
    }
  }

  /// Regen, der senkrecht fällt. [wie] sagt, wie viel davon noch da ist.
  static void regen(Canvas c, Buehne b, double t, {double wie = 1, double boden = 3, bool ringe = true}) {
    if (wie <= 0.01) return;
    final h = b.hoch + boden + 8, p = Path();
    for (var i = 0; i < 80 * wie; i++) {
      final z = 0.8 + 0.5 * wuerfel(i + 0.5), y = (wuerfel(i) * h + t * 62 * z) % h - b.hoch - 4, x = wuerfel(i + 300) * (b.breit + 4) - 2;
      p
        ..moveTo(x, y)
        ..lineTo(x, y + 3.4 * z);
    }
    c.drawPath(p, strich(const Color(0xFFBFD4F5).withValues(alpha: 0.5 * math.min(1, wie * 1.4)), 0.34));
    if (!ringe) return;
    for (var i = 0; i < 16 * wie; i++) {
      final z = (t * 1.6 + wuerfel(i)) % 1, x = wuerfel(i + 40 + (t * 1.6 + wuerfel(i)).floor() * 7) * b.breit, y = 2.4 + 8 * wuerfel(i + 90);
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 4.4 * z, height: 1.1 * z), strich(const Color(0xFFBFD4F5).withValues(alpha: 0.5 * (1 - z)), 0.3));
    }
  }

  // ------------------------------------------------------------------ Gewächshaus und Vereinsheim

  /// Das Gewächshaus von vorn, die Mitte in [x]: 56 breit, die Tür zwischen 8 und 22. [drin] malt hinter das Glas,
  /// [beschlag] legt Dampf darauf.
  static void gewaechshaus(Canvas c, double x, double t, {double an = 1, double beschlag = 0.4, void Function(Canvas c)? drin}) {
    const rahmen = Color(0xFFCFE0D2);
    final glas = Path()..moveTo(-28, 2)..lineTo(-28, -26)..lineTo(0, -40)..lineTo(28, -26)..lineTo(28, 2)..close();
    c
      ..save()
      ..translate(x, 0);
    schein(c, const Offset(0, -16), 48, warm, 0.36 * an);
    c
      ..save()
      ..clipPath(glas);
    verlauf(c, const Rect.fromLTRB(-30, -42, 30, 3), [mische(const Color(0xFF27424A), const Color(0xFF7FA878), an), mische(const Color(0xFF1C3238), const Color(0xFFE2C67A), an)]);
    drin?.call(c);
    c.drawRect(const Rect.fromLTRB(-30, -42, 30, 3), Paint()..color = const Color(0xFFE6F2E0).withValues(alpha: 0.3 * beschlag));
    // Tropfen laufen an den Scheiben herunter.
    for (var i = 0; i < 13; i++) {
      final px = -26 + 52 * wuerfel(i + 4), y = -30 + ((t * (1.2 + wuerfel(i)) + 30 * wuerfel(i + 9)) % 32);
      c.drawLine(Offset(px, y - 4 * wuerfel(i + 2) - 1), Offset(px, y), strich(const Color(0x66FFFFFF), 0.35));
    }
    c.restore();
    final p = strich(rahmen, 0.9);
    c.drawPath(glas, strich(rahmen, 1.6));
    for (final px in const [-18.0, -8.0, 8.0, 22.0]) {
      c.drawLine(Offset(px, 2), Offset(px, -40 + px.abs() * 0.5), p);
    }
    c
      ..drawLine(const Offset(-28, -26), const Offset(28, -26), p)
      ..drawLine(const Offset(-28, -11), const Offset(8, -11), p)
      ..drawLine(const Offset(22, -11), const Offset(28, -11), p)
      ..drawRect(const Rect.fromLTRB(-29.4, -0.6, 29.4, 2.6), Paint()..color = const Color(0xFF9A6A58))
      ..drawCircle(const Offset(10.4, -11), 0.9, Paint()..color = const Color(0xFFD7AE5C))
      ..restore();
  }

  /// Eine Tomatenpflanze am Stock, unten in [o]. [neigt] lässt sie sich zur Seite beugen, [haengt] lässt alles hängen.
  static void tomate(Canvas c, Offset o, double t, {double hoch = 20, double haengt = 0, double neigt = 0, bool topf = false, int fruechte = 4, double hell = 1}) {
    Color f(Color x) => mische(x, const Color(0xFF16242A), 0.5 * (1 - hell));
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (topf) {
      c
        ..drawPath(Path()..moveTo(-4, -6)..lineTo(4, -6)..lineTo(3, 0)..lineTo(-3, 0)..close(), Paint()..color = f(const Color(0xFFC46A48)))
        ..drawRRect(RRect.fromLTRBR(-4.6, -7.4, 4.6, -5.4, const Radius.circular(0.6)), Paint()..color = f(const Color(0xFFD9805A)))
        ..drawOval(const Rect.fromLTRB(-3.8, -7.9, 3.8, -6.7), Paint()..color = f(const Color(0xFF5A3A2A)))
        ..translate(0, -6.6);
    }
    final stock = f(const Color(0xFFB9905E)), stiel = f(mische(const Color(0xFF4E8A3E), const Color(0xFF8A8A4A), 0.6 * haengt)), blatt = f(mische(laub, const Color(0xFF8A9A4E), 0.65 * haengt));
    c.drawLine(Offset.zero, Offset(0.6, -hoch - 2), strich(stock, 0.6));
    Offset p(double w) => Offset((neigt * 5 + 0.6 * math.sin(t * 1.1 + o.dx)) * w * w + 0.8 * math.sin(w * 9), -hoch * w * (1 - 0.16 * haengt * w));
    c.drawPath(glatt([for (var i = 0; i <= 6; i++) p(i / 6)]), strich(stiel, 0.9));
    for (var i = 1; i <= 6; i++) {
      final w = i / 6.4, von = p(w), s = i.isEven ? 1.0 : -1.0, g = hoch * 0.2 * (1.15 - 0.4 * w), hin = von + Offset(s * g * (1 - 0.42 * haengt), g * (-0.35 + 1.25 * haengt) + 0.3 * math.sin(t * 1.3 + i));
      c.drawPath(Path()..moveTo(von.dx, von.dy)..quadraticBezierTo(von.dx + s * g * 0.6, von.dy - g * 0.45, hin.dx, hin.dy), strich(stiel, 0.5));
      for (final (q, r) in const [(1.0, 0.36), (0.66, 0.28), (0.4, 0.22)]) {
        final m = Offset.lerp(von, hin, q)! + Offset(0, -g * 0.2 * (1 - q));
        c.drawOval(Rect.fromCenter(center: m, width: g * r * 2.2 * (1 - 0.4 * haengt), height: g * r * (1.3 + 1 * haengt)), Paint()..color = i.isEven ? blatt : mische(blatt, const Color(0xFF1E4A34), 0.25));
      }
      if (i <= fruechte) {
        final r = hoch * 0.05 * (1 + 0.4 * wuerfel(i + o.dx)), m = von + Offset(-s * r * 1.2, r * 1.6);
        c
          ..drawCircle(m, r, Paint()..color = f(i % 3 == 0 ? const Color(0xFFF2A03A) : const Color(0xFFE2453C)))
          ..drawCircle(m + Offset(-r * 0.3, -r * 0.3), r * 0.25, Paint()..color = const Color(0x99FFFFFF));
      }
    }
    c.restore();
  }

  /// Ein Korbsessel mit hoher Lehne, der Boden in [o], schaut nach rechts. [davor] malt nur die vordere Armlehne.
  static void korbsessel(Canvas c, Offset o, {bool davor = false}) {
    const korb = Color(0xFFC79A5E), dunkel = Color(0xFF9A7040);
    c
      ..save()
      ..translate(o.dx, o.dy);
    if (!davor) {
      final lehne = Path()..moveTo(-5.4, -5)..quadraticBezierTo(-9.4, -18, -7.6, -28)..quadraticBezierTo(-5.6, -32, -2.8, -29)..quadraticBezierTo(-3.4, -16, -1.4, -5)..close();
      c
        ..drawPath(lehne, Paint()..color = dunkel)
        ..save()
        ..clipPath(lehne);
      for (var i = -2; i < 14; i++) {
        c
          ..drawLine(Offset(-11, -34 + 3.0 * i), Offset(0, -28 + 3.0 * i), strich(korb, 0.8))
          ..drawLine(Offset(-11, -28 + 3.0 * i), Offset(0, -34 + 3.0 * i), strich(korb, 0.8));
      }
      c
        ..restore()
        ..drawPath(lehne, strich(korb, 1.1))
        ..drawRRect(RRect.fromLTRBR(-5.6, -6.6, 7.4, -4.4, const Radius.circular(1)), Paint()..color = korb)
        ..drawLine(const Offset(-4.6, -4.6), const Offset(-5.4, 0.4), strich(dunkel, 1.1))
        ..drawLine(const Offset(6, -4.6), const Offset(6.8, 0.4), strich(dunkel, 1.1));
    } else {
      c
        ..drawPath(Path()..moveTo(-6.4, -13.6)..quadraticBezierTo(0, -15, 5.6, -13)..quadraticBezierTo(7.6, -11.6, 6.4, -6), strich(korb, 1.5))
        ..drawPath(Path()..moveTo(-4, -12)..lineTo(-3, -6)..moveTo(-0.6, -12.6)..lineTo(0, -6)..moveTo(2.8, -12.4)..lineTo(3.2, -6), strich(korb, 0.5));
    }
    c.restore();
  }

  /// Das Vereinsheim: Holzwand, Fenster in die Nacht alle 46 Einheiten (eins bei [x]), Urkunden, Wimpel, Dielen.
  static void heim(Canvas c, Buehne b, double x, double t, {double an = 1, double regnet = 1, double morgen = 0}) {
    Color hell(Color f) => mische(f, const Color(0xFF181226), 0.62 * (1 - an));
    const wand = Color(0xFF8A6A50), fuge = Color(0xFF745741);
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, 1), Paint()..color = hell(wand));
    for (var i = ((-rand - x) / 6).floor(); x + i * 6 < b.breit + rand; i++) {
      c.drawLine(Offset(x + i * 6, -b.hoch - 2), Offset(x + i * 6, 1), strich(hell(fuge), i % 3 == 0 ? 0.9 : 0.5));
    }
    c
      ..drawRect(Rect.fromLTRB(-rand, -13, b.breit + rand, 1), Paint()..color = hell(const Color(0xFF5E7A64)))
      ..drawRect(Rect.fromLTRB(-rand, -14, b.breit + rand, -12.6), Paint()..color = hell(const Color(0xFFD9C9A0)));
    for (var i = ((-rand - x) / 46).floor(); x + i * 46 < b.breit + rand + 20; i++) {
      final m = x + i * 46, r = Rect.fromLTRB(m - 10, -40, m + 10, -20);
      c
        ..drawRect(r.inflate(1.5), Paint()..color = hell(creme))
        ..save()
        ..clipRect(r);
      verlauf(c, r, [mische(const Color(0xFF1B2145), const Color(0xFF7FA8D8), morgen), mische(const Color(0xFF38386A), const Color(0xFFF7D9B0), morgen)]);
      c
        ..drawCircle(Offset(m - 6, -20), 6, Paint()..color = mische(nachtlaub, laub, morgen))
        ..drawCircle(Offset(m + 6, -19), 5, Paint()..color = mische(const Color(0xFF17323A), const Color(0xFF4F9A55), morgen));
      if (regnet > 0) {
        for (var k = 0; k < 16; k++) {
          final y = -42 + ((t * 34 + 22 * wuerfel(k + i * 5)) % 24), px = m - 10 + 20 * wuerfel(k * 3 + i);
          c.drawLine(Offset(px, y), Offset(px, y + 2.2), strich(const Color(0xFFBFD4F5).withValues(alpha: 0.6 * regnet), 0.3));
        }
      }
      c
        ..restore()
        ..drawLine(Offset(m, -40), Offset(m, -20), strich(hell(creme), 0.9))
        ..drawLine(Offset(m - 10, -30), Offset(m + 10, -30), strich(hell(creme), 0.9))
        // Kurze karierte Gardine.
        ..drawPath(Path()..moveTo(m - 11.4, -41)..lineTo(m + 11.4, -41)..lineTo(m + 11.4, -36)..quadraticBezierTo(m + 5, -34.6, m, -36)..quadraticBezierTo(m - 5, -34.6, m - 11.4, -36)..close(), Paint()..color = hell(rot));
      for (var k = -5; k <= 5; k += 2) {
        c.drawLine(Offset(m + k * 2, -41), Offset(m + k * 2, -36), strich(hell(creme), 0.6));
      }
      // Daneben eine Urkunde oder das Bild einer sehr großen Zucchini.
      final u = Rect.fromCenter(center: Offset(m + 23, -29), width: 12, height: 9);
      c
        ..drawRect(u.inflate(0.9), Paint()..color = hell(const Color(0xFFD7AE5C)))
        ..drawRect(u, Paint()..color = hell(papier));
      if (i.isEven) {
        c.drawPath(Path()..moveTo(m + 18.6, -28)..quadraticBezierTo(m + 23, -32.4, m + 27.6, -29.4)..quadraticBezierTo(m + 24, -25.4, m + 18.6, -28)..close(), Paint()..color = hell(const Color(0xFF4F9A55)));
      } else {
        for (var k = 0; k < 3; k++) {
          c.drawLine(Offset(m + 19.4 + k, -31.2 + 2 * k), Offset(m + 26.6 - k, -31.2 + 2 * k), strich(hell(const Color(0xFF8A7A66)), 0.5));
        }
        c.drawCircle(Offset(m + 26, -26.2), 1, Paint()..color = hell(rot));
      }
    }
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 2), [hell(const Color(0xFFA0744E)), hell(const Color(0xFF5E4030)), const Color(0xFF1B1210)], const [0, 0.4, 1]);
    for (final y in const [3.4, 8.0, 14.0, 22.0]) {
      c.drawLine(Offset(-rand, y), Offset(b.breit + rand, y), strich(const Color(0x40201008), 0.5));
    }
  }

  /// Eine Hängelampe mit Emailleschirm und ihr Licht.
  static void lampe(Canvas c, Buehne b, double x, double y, {double an = 1}) => c
    ..drawLine(Offset(x, -b.hoch - 2), Offset(x, y), strich(tinte, 0.4))
    ..drawPath(Path()..moveTo(x - 4, y + 4)..lineTo(x + 4, y + 4)..lineTo(x + 26, 4)..lineTo(x - 26, 4)..close(), Paint()..shader = ui.Gradient.linear(Offset(x, y), Offset(x, 4), [const Color(0xFFFFE2A0).withValues(alpha: 0.4 * an), const Color(0x00FFE2A0)]))
    ..drawPath(Path()..moveTo(x - 7, y + 4)..quadraticBezierTo(x, y - 5, x + 7, y + 4)..close(), Paint()..color = const Color(0xFFE9E2CC))
    ..drawOval(Rect.fromLTRB(x - 6.6, y + 3, x + 6.6, y + 5), Paint()..color = mische(const Color(0xFF8A8272), const Color(0xFFFFF3C4), an));

  /// Die Theke, von [l] bis [r], [hoch] hoch.
  static void theke(Canvas c, double l, double r, {double hoch = 13, double y = 4}) {
    c.drawRect(Rect.fromLTRB(l, y - hoch, r, y), Paint()..color = const Color(0xFF7A4F34));
    for (var x = l + 1; x < r - 4; x += 9) {
      c.drawRRect(RRect.fromLTRBR(x + 0.6, y - hoch + 2.4, math.min(x + 8, r - 1), y - 1.4, const Radius.circular(0.6)), Paint()..color = const Color(0xFF8E6040));
    }
    c
      ..drawRRect(RRect.fromLTRBR(l - 1.6, y - hoch - 1.4, r + 1.6, y - hoch + 0.8, const Radius.circular(0.7)), Paint()..color = const Color(0xFFC08A58))
      ..drawRect(Rect.fromLTRB(l - 1.4, y - hoch - 1.4, r + 1.4, y - hoch - 0.8), Paint()..color = const Color(0xFFE0B07A));
  }

  /// Ein Gartenzwerg von vorn, unten in [o], etwa 15 hoch. [glanz] lässt die Mütze aufleuchten, [schaut] schiebt die Augen.
  static void zwerg(Canvas c, Offset o, {double g = 1, Color jacke = const Color(0xFF3F7AB0), Color muetze = rot, double glanz = 0, double schaut = 0, double zu = 0, double schnee = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawOval(const Rect.fromLTRB(-5, -0.8, 5, 0.8), Paint()..color = const Color(0x44000000))
      ..drawRRect(RRect.fromLTRBR(-3, -2, -0.3, 0, const Radius.circular(0.8)), Paint()..color = const Color(0xFF4A342A))
      ..drawRRect(RRect.fromLTRBR(0.3, -2, 3, 0, const Radius.circular(0.8)), Paint()..color = const Color(0xFF4A342A))
      ..drawPath(Path()..moveTo(-3.6, -1.4)..quadraticBezierTo(-4.8, -6.4, -2.4, -8.2)..lineTo(2.4, -8.2)..quadraticBezierTo(4.8, -6.4, 3.6, -1.4)..close(), Paint()..color = jacke)
      ..drawRect(const Rect.fromLTRB(-3.9, -4.2, 3.9, -3.2), Paint()..color = const Color(0xFF3A2A24))
      ..drawRect(const Rect.fromLTRB(-0.7, -4.4, 0.7, -3), Paint()..color = const Color(0xFFD7AE5C))
      ..drawCircle(const Offset(-3.4, -5), 0.9, Paint()..color = const Color(0xFFF2C9A8))
      ..drawCircle(const Offset(3.4, -5), 0.9, Paint()..color = const Color(0xFFF2C9A8))
      ..drawCircle(const Offset(0, -9.4), 2.6, Paint()..color = const Color(0xFFF2C9A8))
      ..drawPath(Path()..moveTo(-2.7, -9.2)..quadraticBezierTo(-3, -5.6, 0, -4.8)..quadraticBezierTo(3, -5.6, 2.7, -9.2)..quadraticBezierTo(1.4, -8, 0, -8.2)..quadraticBezierTo(-1.4, -8, -2.7, -9.2)..close(), Paint()..color = Colors.white)
      ..drawArc(const Rect.fromLTRB(-0.9, -8.6, 0.9, -7.2), 0.3, 2.5, false, strich(const Color(0xFF9A4A40), 0.3))
      ..drawCircle(const Offset(0, -9), 0.6, Paint()..color = const Color(0xFFE59A84));
    for (final x in const [-1.05, 1.05]) {
      zu > 0.5 ? c.drawLine(Offset(x - 0.4, -10), Offset(x + 0.4, -10), strich(tinte, 0.25)) : c.drawCircle(Offset(x + 0.25 * schaut, -10), 0.32, Paint()..color = tinte);
    }
    final hut = Path()..moveTo(-2.9, -10.6)..quadraticBezierTo(-1.6, -13, 0.4, -16.6)..quadraticBezierTo(2, -13, 2.9, -10.6)..quadraticBezierTo(0, -11.8, -2.9, -10.6)..close();
    c.drawPath(hut, Paint()..color = muetze);
    if (glanz > 0) {
      c.drawLine(const Offset(-0.9, -12.2), const Offset(0.2, -15), strich(Colors.white.withValues(alpha: 0.9 * glanz), 0.5));
      for (var i = 0; i < 4; i++) {
        final w = i * math.pi / 2 + 0.4;
        c.drawLine(Offset(1.4 + math.cos(w) * 0.8, -14 + math.sin(w) * 0.8), Offset(1.4 + math.cos(w) * (0.8 + 2 * glanz), -14 + math.sin(w) * (0.8 + 2 * glanz)), strich(const Color(0xFFFFF3C4).withValues(alpha: glanz), 0.3));
      }
    }
    if (schnee > 0) {
      c
        ..drawPath(Path()..moveTo(-1.5, -13)..quadraticBezierTo(0.2, -18.8, 1.8, -13)..quadraticBezierTo(0, -14, -1.5, -13)..close(), Paint()..color = const Color(0xFFF2F7FF))
        ..drawOval(const Rect.fromLTRB(-4, -8.6, -2, -7.4), Paint()..color = const Color(0xFFF2F7FF))
        ..drawOval(const Rect.fromLTRB(2, -8.6, 4, -7.4), Paint()..color = const Color(0xFFF2F7FF));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Am Sonntag und im Schnee

  /// Ein blauer Sonntagmorgen: Lauben, Zaun, Hecke und Wiese.
  static void tag(Canvas c, Buehne b, double x, double t, {double ab = 0}) {
    verlauf(c, Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, ab + 1), const [Color(0xFF3FA4E4), Color(0xFF8FD2F2), Color(0xFFE2F4EC)], const [0, 0.6, 1]);
    c.drawPath(huegel(-rand, b.breit + rand, 15, 5, 17, 1), Paint()..color = const Color(0xFFA9CF8C));
    for (var i = ((-rand - x) / 58).floor(); x + i * 58 < b.breit + rand; i++) {
      final l = x + i * 58 + 4;
      final wand = const [Color(0xFF5E9AA8), Color(0xFFE2B45C), Color(0xFFC98A9A), Color(0xFF8FA86A)][i % 4];
      c
        ..drawRect(Rect.fromLTRB(l, -17, l + 20, 0), Paint()..color = wand)
        ..drawPath(Path()..moveTo(l - 3, -16.4)..lineTo(l + 10, -26)..lineTo(l + 23, -16.4)..close(), Paint()..color = const Color(0xFFB4533C))
        ..drawRect(Rect.fromLTRB(l + 12, -12, l + 17.4, 0), Paint()..color = creme)
        ..drawRect(Rect.fromLTRB(l + 3, -13, l + 9, -7.4), Paint()..color = const Color(0xFFFDF6DC))
        ..drawCircle(Offset(l + 32, -11), 8, Paint()..color = const Color(0xFF6CA653))
        ..drawCircle(Offset(l + 40, -8), 6, Paint()..color = const Color(0xFF5E9A4A));
      for (var k = 0; k < 5; k++) {
        c.drawCircle(Offset(l + 27 + 12 * wuerfel(k + i), -15 + 9 * wuerfel(k + 9)), 1, Paint()..color = rot);
      }
    }
    for (var i = ((-rand - x) / 3).floor(); x + i * 3 < b.breit + rand; i++) {
      final l = x + i * 3;
      c.drawPath(Path()..moveTo(l, 1)..lineTo(l, -6)..lineTo(l + 1.1, -7.4)..lineTo(l + 2.2, -6)..lineTo(l + 2.2, 1)..close(), Paint()..color = const Color(0xFFFBF6E8));
    }
    c.drawRect(Rect.fromLTRB(-rand, -4.4, b.breit + rand, -3.6), Paint()..color = const Color(0xFFE2D9C2));
    verlauf(c, Rect.fromLTRB(-rand, ab, b.breit + rand, b.tief + 2), const [Color(0xFF86C05A), Color(0xFF4F8A3C), Color(0xFF1C3018)], const [0, 0.45, 1]);
    for (var i = 0; i < 46; i++) {
      final px = -10 + (b.breit + 20) * wuerfel(i), y = ab + 1.4 + 7 * wuerfel(i + 50);
      if (i % 4 == 0) {
        c.drawCircle(Offset(px, y), 0.6, Paint()..color = i % 8 == 0 ? const Color(0xFFFFE27A) : Colors.white);
      } else {
        c.drawLine(Offset(px, y), Offset(px + 0.5 * math.sin(t * 1.4 + i), y - 1.8), strich(const Color(0xFF5E9A3C), 0.4));
      }
    }
  }

  /// Ein Spatz, unten in [o], schaut nach rechts. [spritzt] schüttelt ihn im Wasser.
  static void spatz(Canvas c, Offset o, double t, {bool links = false, double spritzt = 0, double g = 1}) {
    c
      ..save()
      ..translate(o.dx + 0.3 * spritzt * math.sin(t * 40), o.dy)
      ..scale(links ? -g : g, g);
    final f = spritzt * math.sin(t * 30).abs();
    c
      ..drawPath(Path()..moveTo(-1.6, -1.8)..lineTo(-4.4, -2.6)..lineTo(-4, -1.4)..close(), Paint()..color = const Color(0xFF7A5638))
      ..drawOval(const Rect.fromLTRB(-2.4, -3.2, 2, 0), Paint()..color = const Color(0xFFD9C2A0))
      ..drawPath(Path()..moveTo(1, -3)..quadraticBezierTo(-1.6, -4 - 3 * f, -3, -1.6 - 3.4 * f)..quadraticBezierTo(-1, -1, 1, -1.4)..close(), Paint()..color = const Color(0xFF9A6A42))
      ..drawCircle(const Offset(1.7, -3.4), 1.4, Paint()..color = const Color(0xFFB98A5E))
      ..drawArc(const Rect.fromLTRB(0.3, -4.9, 3.1, -2.1), math.pi, math.pi, true, Paint()..color = const Color(0xFF7A5638))
      ..drawPath(Path()..moveTo(2.9, -3.7)..lineTo(4.2, -3.2)..lineTo(2.9, -2.8)..close(), Paint()..color = const Color(0xFF3A342E))
      ..drawCircle(const Offset(2.2, -3.6), 0.28, Paint()..color = tinte)
      ..restore();
  }
}
