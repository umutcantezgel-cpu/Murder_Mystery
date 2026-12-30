import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';
import 'leute.dart';
import 'pinsel.dart';

/// Das Gewölbe unter der Burg in der Geburtstagsnacht: Bruchstein, Kerzen in Nischen, Wimpel, der Kamin mit seinem Balken,
/// der Turmbogen mit der Wendeltreppe, der Hof im Schnee, und alle zwanzig. Einheit und Boden wie in `pinsel.dart`.
abstract final class Burg {
  static const rand = 70.0;
  static const stein = Color(0xFF47506E), nische = Color(0xFF646E8E), dunkel = Color(0xFF262B44), fuge = Color(0xFF333A56), hellstein = Color(0xFF8B94B0), warm = Color(0xFFFFC66B), kalt = Color(0xFF9CC4EC), creme = Color(0xFFF7EFDE), tinte = Color(0xFF1C1A2A), holz = Color(0xFF6E4A34), holzHell = Color(0xFFA97A50), balken = Color(0xFF4A3024), gold = Color(0xFFE2B13C), schnee = Color(0xFFDDE9F8);
  static const bunt = [Color(0xFFE85D75), Color(0xFFFFD35C), Color(0xFF5CC8B0), Color(0xFFF7F1E4), Color(0xFF8C7BE0)];

  // ------------------------------------------------------------------ Die Leute

  static final wart = Mensch('#4E5A3C', '#e2b594', '#a9a49a', kopf: 'cap', breit: 1.06, hoch: 0.96);

  /// Der Burgwart ohne Mütze, wenn etwas anderes auf seinem Kopf liegt.
  static final wartBlank = Mensch('#4E5A3C', '#e2b594', '#a9a49a', breit: 1.06, hoch: 0.96);
  static final adnan = Mensch('#24242C', '#d9a983', '#5e636c', kopf: 'cap');
  static final rojda = Mensch('#5A5F66', '#d9a983', '#231712', breit: 0.92, hoch: 0.96);
  static final merle = Leute.merle;
  static final jonas = Mensch('#7E8F3A', '#efc9a6', '#7a5638', hoch: 1.03);
  static final paulina = Mensch('#2547A8', '#f1d3bc', '#5e3c23', kopf: 'bun', breit: 0.92);
  static final diyar = Mensch('#8E1B2B', '#cf9a6c', '#1b1212', breit: 1.12, hoch: 1.02);
  static final emre = Mensch('#8A5530', '#e6be9e', '#3a2618', breit: 0.94);
  static final lejla = Mensch('#1F6F78', '#e6be9e', '#2b1d14', kopf: 'bun', breit: 0.9, hoch: 0.94);
  static final tomasz = Mensch('#4C86C6', '#f1d3bc', '#8a6a45', breit: 1.18, hoch: 0.98);
  static final annika = Mensch('#D1A31A', '#f1d3bc', '#efe3c2', breit: 0.9, hoch: 0.9);
  static final berfin = Mensch('#6A45A8', '#d9a983', '#17131a', breit: 0.92, hoch: 1.02);
  static final dino = Mensch('#8C9AA8', '#e6be9e', '#4a3222', hoch: 1.06);
  static final selin = Mensch('#1E3560', '#d9a983', '#2a1c14', breit: 0.92);
  static final kamil = Mensch('#A07C5A', '#e6be9e', '#5e3c23', breit: 1.18, hoch: 1.02);
  static final derya = Mensch('#7B1E4B', '#d9a983', '#4a2c1e', breit: 0.94);
  static final amar = Mensch('#463C38', '#cf9a6c', '#6a6460');
  static final henrik = Mensch('#C0582B', '#f1d3bc', '#c9a76a', hoch: 1.08);
  static final elif = Mensch('#A9B8E0', '#e6be9e', '#3a2618', kleid: true, breit: 0.88, hoch: 0.9);
  static final azad = Mensch('#E03A3E', '#cf9a6c', '#1b1212', breit: 0.94);
  static final zofia = Mensch('#F08A2E', '#f1d3bc', '#e6cf96', breit: 0.92);

  /// Die Gäste, die im Hintergrund stehen dürfen.
  static final alle = [tomasz, elif, henrik, zofia, dino, annika, azad, berfin, kamil, derya, emre, selin, amar, rojda];

  // ------------------------------------------------------------------ Der Raum

  /// Bruchsteinwand mit zwei Reihen Gewölberippen, Nischen mit Kerzen, Wimpel, Steinboden. Eine Nische hat ihre Mitte in
  /// [x]. [an] sagt, wie hell es ist, [kerzen] ob die Kerzen brennen, [wimpel] ob noch Geburtstag ist.
  static void raum(Canvas c, Buehne b, double x, double t, {double an = 1, double kerzen = 1, bool wimpel = true, double zug = 0}) {
    Color hell(Color f) => mische(f, const Color(0xFF0E1020), 0.7 * (1 - an));
    const feld = 42.0;
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, 1), Paint()..color = hell(stein));
    final von = ((-rand - x) / feld).floor() - 1, bis = ((b.breit + rand - x) / feld).ceil() + 1;
    // Die Steine: jede Reihe um einen halben versetzt, jeder ein wenig anders.
    for (var reihe = 0; reihe < 12; reihe++) {
      final y = -4.6 - reihe * 5.2;
      if (y < -b.hoch - 6) break;
      for (var i = von * 4; i <= bis * 4; i++) {
        final w = wuerfel(i * 13 + reihe * 71 + 5);
        if (w < 0.52) continue;
        final l = x + i * 10.5 + (reihe.isOdd ? 5.2 : 0) + 1;
        c.drawRRect(RRect.fromLTRBR(l, y, l + 8.4, y + 3.6, const Radius.circular(1)), Paint()..color = hell(mische(stein, w > 0.78 ? hellstein : dunkel, 0.2)));
      }
    }
    for (var i = von; i <= bis; i++) {
      final m = x + i * feld;
      // Die Nische, spitz zulaufend, mit Fensterbank und Kerze.
      final p = Path()
        ..moveTo(m - 7, -13)
        ..lineTo(m - 7, -24)
        ..quadraticBezierTo(m - 6, -31, m, -34)
        ..quadraticBezierTo(m + 6, -31, m + 7, -24)
        ..lineTo(m + 7, -13)
        ..close();
      c
        ..drawPath(p, Paint()..color = hell(dunkel))
        ..drawPath(p, strich(hell(hellstein), 1.5))
        ..drawRect(Rect.fromLTRB(m - 8.6, -13.6, m + 8.6, -11.8), Paint()..color = hell(hellstein));
      kerze(c, Offset(m - 2.6, -13.6), t + i, hoch: 4.4, an: kerzen, zug: zug);
      kerze(c, Offset(m + 1.8, -13.6), t + i * 3 + 1, hoch: 2.8, an: kerzen, zug: zug);
      // Rippe und Säule zwischen zwei Nischen.
      final s = m + feld / 2;
      c
        ..drawRect(Rect.fromLTRB(s - 3, -30, s + 3, 1), Paint()..color = hell(nische))
        ..drawRect(Rect.fromLTRB(s + 1.4, -30, s + 3, 1), Paint()..color = hell(fuge))
        ..drawRect(Rect.fromLTRB(s - 4.2, -32, s + 4.2, -29), Paint()..color = hell(hellstein))
        ..drawRect(Rect.fromLTRB(s - 4, -2.4, s + 4, 1), Paint()..color = hell(hellstein))
        ..drawPath(
          Path()
            ..moveTo(s, -32)
            ..quadraticBezierTo(s + 4, -52, s + feld / 2, -56)
            ..moveTo(s, -32)
            ..quadraticBezierTo(s - 4, -52, s - feld / 2, -56),
          strich(hell(nische), 3),
        )
        ..drawPath(
          Path()
            ..moveTo(s + 1.4, -32)
            ..quadraticBezierTo(s + 5.4, -51, s + feld / 2, -54.6),
          strich(hell(fuge), 0.7),
        );
    }
    if (wimpel) {
      for (var i = von; i <= bis; i++) {
        final l = x + feld / 2 + i * feld;
        c.drawPath(
          Path()
            ..moveTo(l, -40)
            ..quadraticBezierTo(l + feld / 2, -33, l + feld, -40),
          strich(hell(creme), 0.35),
        );
        for (var k = 0; k < 6; k++) {
          final w = (k + 0.5) / 6, o = Offset(l + feld * w, -40 + 14 * w * (1 - w)), weht = 0.3 * math.sin(t * 1.4 + k + i) + 1.6 * zug * math.sin(t * 5 + k);
          c.drawPath(
            Path()
              ..moveTo(o.dx - 1.7, o.dy)
              ..lineTo(o.dx + 1.7, o.dy)
              ..lineTo(o.dx + weht, o.dy + 4)
              ..close(),
            Paint()..color = hell(bunt[(k + i + 50) % 5]),
          );
        }
      }
    }
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 2), [hell(const Color(0xFF565E7C)), hell(dunkel), const Color(0xFF11121E)], const [0, 0.4, 1]);
    for (var i = -7; i <= 7; i++) {
      c.drawLine(Offset(x + i * 14, 1), Offset(x + i * 28, b.tief), strich(const Color(0x40101426), 0.5));
    }
    for (final y in const [4.0, 9.5, 17.0]) {
      c.drawLine(Offset(-rand, y), Offset(b.breit + rand, y), strich(const Color(0x30101426), 0.5));
    }
  }

  /// Eine Kerze, unten in [o]. [zug] lässt die Flamme liegen.
  static void kerze(Canvas c, Offset o, double t, {double hoch = 5, double an = 1, double zug = 0, Color wachs = creme}) {
    c.drawRRect(RRect.fromLTRBR(o.dx - 1, o.dy - hoch, o.dx + 1, o.dy, const Radius.circular(0.4)), Paint()..color = wachs);
    c.drawLine(o - Offset(0, hoch), o - Offset(0, hoch + 0.8), strich(tinte, 0.3));
    if (an <= 0.02) return;
    final f = o - Offset(0, hoch + 0.6), h = (3 + 0.4 * math.sin(t * 9) + 0.3 * math.sin(t * 13.7)) * an, q = 0.3 * math.sin(t * 4) + 2.2 * zug * (1 + 0.3 * math.sin(t * 11));
    schein(c, f - const Offset(0, 1), 9, warm, 0.5 * an);
    c
      ..drawPath(
        Path()
          ..moveTo(f.dx - 0.9, f.dy - 0.6)
          ..quadraticBezierTo(f.dx - 1.1 + q * 0.4, f.dy - h * 0.6, f.dx + q, f.dy - h)
          ..quadraticBezierTo(f.dx + 1.1 + q * 0.4, f.dy - h * 0.6, f.dx + 0.9, f.dy - 0.6)
          ..close(),
        Paint()..color = const Color(0xFFFFB347),
      )
      ..drawCircle(f - Offset(-q * 0.1, 0.9), 0.55, Paint()..color = const Color(0xFFFFF3C4));
  }

  /// Der Kamin mit dem Eichenbalken, unten in [x]. [glut] sagt, wie viel Feuer da ist.
  static void kamin(Canvas c, double x, double t, {double glut = 1, double y = 1}) {
    c
      ..drawRect(Rect.fromLTRB(x - 16, y - 26, x + 16, y), Paint()..color = hellstein)
      ..drawPath(
        Path()
          ..moveTo(x - 14, y - 29)
          ..lineTo(x - 11, y - 62)
          ..lineTo(x + 11, y - 62)
          ..lineTo(x + 14, y - 29)
          ..close(),
        Paint()..color = const Color(0xFF767F9C),
      );
    for (var i = 0; i < 9; i++) {
      final links = i.isEven, yy = y - 3 - 2.8 * i;
      c.drawRRect(RRect.fromLTRBR(links ? x - 15.6 : x + 11.4 + 0.6 * wuerfel(i), yy, links ? x - 11.6 - 0.6 * wuerfel(i + 9) : x + 15.6, yy + 2.2, const Radius.circular(0.6)), Paint()..color = mische(hellstein, i % 3 == 0 ? creme : stein, 0.32));
    }
    c
      ..drawPath(
        Path()
          ..moveTo(x - 11, y)
          ..lineTo(x - 11, y - 17)
          ..quadraticBezierTo(x, y - 23, x + 11, y - 17)
          ..lineTo(x + 11, y)
          ..close(),
        Paint()..color = const Color(0xFF14101A),
      )
      ..drawRRect(RRect.fromLTRBR(x - 19, y - 30, x + 19, y - 25, const Radius.circular(0.8)), Paint()..color = balken)
      ..drawLine(Offset(x - 17, y - 28.4), Offset(x + 15, y - 28), strich(const Color(0xFF6E4A34), 0.6))
      ..drawLine(Offset(x - 12, y - 26.6), Offset(x + 17, y - 26.8), strich(const Color(0xFF36231A), 0.5));
    schein(c, Offset(x, y - 5), 26, const Color(0xFFFF9A40), 0.6 * math.max(glut, 0.2));
    c
      ..drawLine(Offset(x - 7, y - 1.2), Offset(x + 6, y - 2.8), strich(const Color(0xFF55301F), 2.4))
      ..drawLine(Offset(x + 7, y - 1.2), Offset(x - 5, y - 3), strich(const Color(0xFF6A3E26), 2.4));
    for (var i = 0; i < 7; i++) {
      final fx = x - 6 + 2.0 * i, h = (6 + 3.2 * math.sin(t * 5 + i * 2.1) + (i == 3 ? 4 : 0)) * glut;
      if (h < 0.4) continue;
      c.drawPath(
        Path()
          ..moveTo(fx - 1.8, y - 2)
          ..quadraticBezierTo(fx - 1.7, y - 2 - h * 0.6, fx + 0.7 * math.sin(t * 6 + i), y - 2 - h)
          ..quadraticBezierTo(fx + 1.7, y - 2 - h * 0.6, fx + 1.8, y - 2)
          ..close(),
        Paint()..color = i.isEven ? const Color(0xFFF59B2E) : const Color(0xFFFFD35C),
      );
    }
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(x - 6 + 3.0 * i, y - 0.8), 0.8, Paint()..color = Color.lerp(const Color(0xFF7A2A1A), const Color(0xFFFF8A3C), 0.5 + 0.5 * math.sin(t * 1.6 + i * 1.7))!);
    }
  }

  /// Der Turmbogen mit der Wendeltreppe dahinter, unten in [x]. [spalt] ist, wie weit die Tür noch offen steht.
  static void turmbogen(Canvas c, double x, double t, {double spalt = 1, double y = 1}) {
    final rahmen = Path()
      ..moveTo(x - 12.4, y)
      ..lineTo(x - 12.4, y - 26)
      ..quadraticBezierTo(x - 11, y - 36, x, y - 40)
      ..quadraticBezierTo(x + 11, y - 36, x + 12.4, y - 26)
      ..lineTo(x + 12.4, y)
      ..close();
    final loch = Path()
      ..moveTo(x - 9.4, y)
      ..lineTo(x - 9.4, y - 25)
      ..quadraticBezierTo(x - 8.6, y - 33, x, y - 36.4)
      ..quadraticBezierTo(x + 8.6, y - 33, x + 9.4, y - 25)
      ..lineTo(x + 9.4, y)
      ..close();
    c
      ..drawPath(rahmen, Paint()..color = hellstein)
      ..save()
      ..clipPath(loch);
    verlauf(c, Rect.fromLTRB(x - 10, y - 38, x + 10, y + 1), const [Color(0xFF5E82B4), Color(0xFF24304E)]);
    for (var i = 0; i < 6; i++) {
      final yy = y - 3 - 5.0 * i, l = x - 9.6 + 2.2 * i;
      c
        ..drawRect(Rect.fromLTRB(l, yy, x + 10, yy + 5.2), Paint()..color = mische(const Color(0xFF3A4668), kalt, 0.1 * i))
        ..drawRect(Rect.fromLTRB(l, yy, x + 10, yy + 0.8), Paint()..color = mische(const Color(0xFF6A7CA6), kalt, 0.1 * i));
    }
    c.drawRect(Rect.fromLTRB(x + 7.4, y - 38, x + 10, y), Paint()..color = const Color(0xFF20283F));
    // Die Tür hängt rechts und geht nach links zu.
    final w = 18.8 * (1 - 0.84 * spalt.clamp(0.0, 1.0)), r = x + 9.4;
    c.drawRect(Rect.fromLTRB(r - w, y - 38, r, y), Paint()..color = holz);
    for (var i = 1; i < 5; i++) {
      c.drawLine(Offset(r - w * i / 5, y - 38), Offset(r - w * i / 5, y), strich(balken, 0.6));
    }
    for (final h in const [-7.0, -27.0]) {
      c.drawRect(Rect.fromLTRB(r - w * 0.88, y + h, r, y + h + 1.6), Paint()..color = const Color(0xFF22222E));
    }
    c
      ..drawCircle(Offset(r - w + 1.8, y - 15), 1.2, strich(const Color(0xFF22222E), 0.6))
      ..restore()
      ..drawPath(loch, strich(fuge, 0.8));
  }

  /// Der Kellerhals: sieben Stufen nach oben, dahinter der Hof. [offen] sagt, wie weit die Tür oben aufsteht, [tag] macht
  /// aus der Nacht einen Morgen.
  static void kellerhals(Canvas c, double x, double t, {double offen = 1, double tag = 0, double y = 1}) {
    final rahmen = Path()
      ..moveTo(x - 14, y)
      ..lineTo(x - 14, y - 26)
      ..quadraticBezierTo(x - 14, y - 41, x, y - 41)
      ..quadraticBezierTo(x + 14, y - 41, x + 14, y - 26)
      ..lineTo(x + 14, y)
      ..close();
    final loch = Path()
      ..moveTo(x - 11, y)
      ..lineTo(x - 11, y - 26)
      ..quadraticBezierTo(x - 11, y - 38, x, y - 38)
      ..quadraticBezierTo(x + 11, y - 38, x + 11, y - 26)
      ..lineTo(x + 11, y)
      ..close();
    c
      ..drawPath(rahmen, Paint()..color = hellstein)
      ..save()
      ..clipPath(loch)
      ..drawRect(Rect.fromLTRB(x - 12, y - 40, x + 12, y), Paint()..color = const Color(0xFF1A1E32));
    for (var i = 0; i < 6; i++) {
      final b = 11 - 0.9 * i, yy = y - 3.2 * (i + 1);
      c
        ..drawRect(Rect.fromLTRB(x - b, yy, x + b, yy + 3.2), Paint()..color = mische(const Color(0xFF3E4766), kalt, 0.05 * i))
        ..drawRect(Rect.fromLTRB(x - b, yy, x + b, yy + 0.8), Paint()..color = mische(const Color(0xFF6E799C), schnee, 0.12 * i));
    }
    final oben = Rect.fromLTRB(x - 5.6, y - 36, x + 5.6, y - 19.2);
    verlauf(c, oben, [mische(const Color(0xFF1C2A52), const Color(0xFF9CC8EE), tag), mische(const Color(0xFF4A6AA4), const Color(0xFFFFE2B0), tag)]);
    if (tag < 0.5) {
      for (var i = 0; i < 9; i++) {
        final z = (t * (0.24 + 0.1 * wuerfel(i)) + wuerfel(i + 7)) % 1;
        c.drawCircle(Offset(x - 5 + 10 * wuerfel(i + 20) + math.sin(t + i), y - 36 + 17 * z), 0.35, Paint()..color = Colors.white);
      }
    }
    // Die Tür oben, sie geht nach links zu.
    final w = 11.2 * (1 - offen.clamp(0.0, 1.0));
    if (w > 0.2) {
      c.drawRect(Rect.fromLTRB(oben.right - w, oben.top, oben.right, oben.bottom), Paint()..color = const Color(0xFF5A3C2C));
      for (var i = 1; i < 4; i++) {
        c.drawLine(Offset(oben.right - w * i / 4, oben.top), Offset(oben.right - w * i / 4, oben.bottom), strich(balken, 0.5));
      }
    }
    c
      ..restore()
      ..drawPath(loch, strich(fuge, 0.8));
  }

  // ------------------------------------------------------------------ Möbel

  /// Die Festtafel aus dicken Bohlen, oben bei `y - 11`.
  static void tafel(Canvas c, double l, double r, {double y = 1.6}) {
    c
      ..drawOval(Rect.fromLTRB(l - 1, y - 1, r + 1, y + 1.4), Paint()..color = const Color(0x55000000))
      ..drawPath(
        Path()
          ..moveTo(l + 3, y - 9)
          ..lineTo(l + 6.4, y - 9)
          ..lineTo(l + 4.2, y)
          ..lineTo(l + 1, y)
          ..close(),
        Paint()..color = balken,
      )
      ..drawPath(
        Path()
          ..moveTo(r - 3, y - 9)
          ..lineTo(r - 6.4, y - 9)
          ..lineTo(r - 4.2, y)
          ..lineTo(r - 1, y)
          ..close(),
        Paint()..color = balken,
      )
      ..drawRect(Rect.fromLTRB(l, y - 11.6, r, y - 8.8), Paint()..color = holzHell)
      ..drawRect(Rect.fromLTRB(l, y - 9.4, r, y - 8.6), Paint()..color = holz);
    for (var i = 0; i < 6; i++) {
      final x = l + 3 + (r - l - 12) * wuerfel(i + l.abs());
      c.drawLine(Offset(x, y - 10.8 + 0.35 * (i % 3)), Offset(x + 6, y - 10.8 + 0.35 * (i % 3)), strich(const Color(0x55604030), 0.3));
    }
  }

  static void bank(Canvas c, double l, double r, {double y = 1.8, double hoch = 6.4}) {
    c
      ..drawRect(Rect.fromLTRB(l + 1.4, y - hoch, l + 3, y), Paint()..color = balken)
      ..drawRect(Rect.fromLTRB(r - 3, y - hoch, r - 1.4, y), Paint()..color = balken)
      ..drawRect(Rect.fromLTRB(l, y - hoch - 0.4, r, y - hoch + 1.2), Paint()..color = holzHell);
  }

  /// Der einzige Sessel, schaut nach rechts. [davor] malt nur die Lehne, die vor dem liegt, der darin sitzt.
  static void sessel(Canvas c, Offset o, {bool links = false, bool davor = false}) {
    const f = Color(0xFF8A3A46), tief = Color(0xFF6A2834), hell = Color(0xFFA85560);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -1 : 1, 1);
    if (!davor) {
      c
        ..drawOval(const Rect.fromLTRB(-9, -1, 10, 1.2), Paint()..color = const Color(0x55000000))
        ..drawPath(
          Path()
            ..moveTo(-8, -1)
            ..lineTo(-9.6, -22)
            ..quadraticBezierTo(-8.6, -25.6, -5, -25)
            ..quadraticBezierTo(-2.4, -24, -2.6, -20)
            ..lineTo(-1, -6)
            ..lineTo(-1, -1)
            ..close(),
          Paint()..color = f,
        )
        ..drawPath(
          Path()
            ..moveTo(-7, -4)
            ..lineTo(-8.2, -21),
          strich(tief, 0.6),
        )
        ..drawRRect(RRect.fromLTRBR(-6, -7.6, 8.4, -2, const Radius.circular(1.6)), Paint()..color = hell)
        ..drawRect(const Rect.fromLTRB(-7, -3, 8, -1), Paint()..color = tief)
        ..drawRect(const Rect.fromLTRB(-7, -1, -5.4, 0.6), Paint()..color = balken)
        ..drawRect(const Rect.fromLTRB(6.2, -1, 7.8, 0.6), Paint()..color = balken);
    } else {
      c
        ..drawRRect(RRect.fromLTRBR(-5.6, -11.6, 7, -8.6, const Radius.circular(1.5)), Paint()..color = hell)
        ..drawRect(const Rect.fromLTRB(-4.6, -9, 5.6, -1.4), Paint()..color = f)
        ..drawRect(const Rect.fromLTRB(-4.6, -9, 5.6, -8.4), Paint()..color = tief);
    }
    c.restore();
  }

  static void kiste(Canvas c, double x, {double y = 1.8, double b = 5, double h = 6.4}) {
    c.drawRect(Rect.fromLTRB(x - b, y - h, x + b, y), Paint()..color = const Color(0xFF7A5234));
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTRB(x - b, y - h + i * h / 3, x + b, y - h + i * h / 3 + h / 3 - 0.5), Paint()..color = holzHell);
    }
    c
      ..drawRect(Rect.fromLTRB(x - b, y - h, x - b + 1.2, y), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(x + b - 1.2, y - h, x + b, y), Paint()..color = holz);
  }

  // ------------------------------------------------------------------ Dinge

  /// Der Beutel Tiefkühlerbsen, die Mitte in [o].
  static void erbsen(Canvas c, Offset o, {double g = 1, double winkel = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g)
      ..drawPath(
        Path()
          ..moveTo(-3.8, 1.2)
          ..quadraticBezierTo(-4.2, -1.6, -2.6, -1.9)
          ..quadraticBezierTo(0, -2.6, 2.6, -1.9)
          ..quadraticBezierTo(4.2, -1.6, 3.8, 1.2)
          ..quadraticBezierTo(0, 2.2, -3.8, 1.2)
          ..close(),
        Paint()..color = const Color(0xFF5BB85D),
      )
      ..drawPath(
        Path()
          ..moveTo(-3.6, -0.7)
          ..quadraticBezierTo(0, 0.2, 3.6, -0.7),
        strich(const Color(0xFFF7F1E4), 0.9),
      );
    for (final p in const [Offset(-1.8, 0.7), Offset(0, 1), Offset(1.8, 0.7)]) {
      c.drawCircle(p, 0.5, Paint()..color = const Color(0xFFBFE8A8));
    }
    c.restore();
  }

  /// Die Papierkrone, unten in [o].
  static void krone(Canvas c, Offset o, {double g = 1, double winkel = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g)
      ..drawPath(
        Path()
          ..moveTo(-3, 0)
          ..lineTo(-3.4, -3.4)
          ..lineTo(-1.6, -1.8)
          ..lineTo(0, -4)
          ..lineTo(1.6, -1.8)
          ..lineTo(3.4, -3.4)
          ..lineTo(3, 0)
          ..close(),
        Paint()..color = gold,
      )
      ..drawRect(const Rect.fromLTRB(-3, -0.8, 3, 0), Paint()..color = const Color(0xFFC08E22));
    for (final (x, f) in const [(-3.4, 0), (0.0, 1), (3.4, 2)]) {
      c.drawCircle(Offset(x, x == 0 ? -4 : -3.4), 0.55, Paint()..color = bunt[f]);
    }
    c.restore();
  }

  /// Ein Stiefel von der Seite, die Spitze nach rechts, unten in [o].
  static void stiefel(Canvas c, Offset o, {double g = 1, Color farbe = const Color(0xFF7A4A34), bool links = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g)
      ..drawPath(
        Path()
          ..moveTo(-2.6, -9)
          ..lineTo(1.6, -9)
          ..lineTo(1.9, -4.8)
          ..quadraticBezierTo(5.6, -4.6, 5.8, -1.4)
          ..lineTo(5.8, -0.9)
          ..lineTo(-2.8, -0.9)
          ..close(),
        Paint()..color = farbe,
      )
      ..drawRRect(RRect.fromLTRBR(-3, -1.2, 6, 0, const Radius.circular(0.4)), Paint()..color = tinte)
      ..drawRRect(RRect.fromLTRBR(-3, -9.8, 2, -8, const Radius.circular(0.7)), Paint()..color = mische(farbe, creme, 0.55));
    for (var i = 0; i < 3; i++) {
      c.drawLine(Offset(0.4, -7 + 1.4 * i), Offset(2 + 0.5 * i, -6.6 + 1.4 * i), strich(creme, 0.35));
    }
    c.restore();
  }

  /// Eine Decke um jemanden, der sitzt: Karos über Schultern und Knien. Der Boden liegt in [o].
  static void umhang(Canvas c, Offset o, Color f, {bool links = false, double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy + 5)
      ..scale(links ? -g : g, g);
    final p = Path()
      ..moveTo(-1.6, -21.4)
      ..cubicTo(-4.6, -19, -5.4, -14, -5, -8)
      ..lineTo(7, -8)
      ..quadraticBezierTo(8, -12.4, 3.6, -14)
      ..quadraticBezierTo(2.6, -18, 1.6, -21.2)
      ..close();
    c
      ..drawPath(p, Paint()..color = f)
      ..save()
      ..clipPath(p);
    for (var i = 0; i < 5; i++) {
      c
        ..drawLine(Offset(-6, -19.0 + 3.6 * i), Offset(8, -18.4 + 3.6 * i), strich(const Color(0x40FFFFFF), 0.8))
        ..drawLine(Offset(-4.4 + 3.0 * i, -22), Offset(-5 + 3.2 * i, -4), strich(const Color(0x30000000), 0.8));
    }
    c
      ..restore()
      ..restore();
  }

  static const decken = [Color(0xFFB8443C), Color(0xFF3F7A5A), Color(0xFFC9962F), Color(0xFF38567E), Color(0xFF7A4A86), Color(0xFF2D8A8A)];

  /// Der Kuchen mit den Kerzen, unten in [o].
  static void torte(Canvas c, Offset o, double t, {double g = 1, double an = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawOval(const Rect.fromLTRB(-9, -1.2, 9, 1.2), Paint()..color = const Color(0xFFDDE6EE))
      ..drawRRect(RRect.fromLTRBR(-7, -7, 7, 0, const Radius.circular(0.8)), Paint()..color = const Color(0xFFC98A5A))
      ..drawRect(const Rect.fromLTRB(-7, -4, 7, -3), Paint()..color = const Color(0xFFF7E3C8));
    final guss = Path()
      ..moveTo(-7.3, -7)
      ..lineTo(7.3, -7)
      ..lineTo(7.3, -5.4);
    for (var i = 0; i < 6; i++) {
      final x = 7.3 - 2.43 * i;
      guss.quadraticBezierTo(x - 0.6, -3.4 - 1.2 * wuerfel(i + 3), x - 1.4, -4.8);
      guss.lineTo(x - 2.43, -5.4);
    }
    c.drawPath(guss..close(), Paint()..color = const Color(0xFFF7F1E4));
    for (var i = 0; i < 5; i++) {
      kerze(c, Offset(-5 + 2.5 * i, -7), t + i * 1.3, hoch: 2.6, an: an, wachs: bunt[i]);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Der Hof

  /// Der Burghof bei Nacht: Himmel, Mauer mit Zinnen, der Bergfried, Schnee. [tag] hellt ihn auf.
  static void hof(Canvas c, Buehne b, double x, double t, {double tag = 0}) {
    verlauf(c, Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, 1), [mische(const Color(0xFF0E1838), const Color(0xFF7AA4DA), tag), mische(const Color(0xFF263A6E), const Color(0xFFC9D8EE), tag), mische(const Color(0xFF4A6296), const Color(0xFFFFE0B8), tag)]);
    for (var i = 0; i < 46; i++) {
      final o = Offset(-10 + (b.breit + 20) * wuerfel(i + 60), -b.hoch + (b.hoch - 26) * wuerfel(i + 160));
      c.drawCircle(o, 0.25 + 0.3 * wuerfel(i), Paint()..color = Colors.white.withValues(alpha: (1 - tag) * (0.4 + 0.5 * math.sin(t * 1.3 + i * 2).abs())));
    }
    final wand = mische(const Color(0xFF27315A), const Color(0xFF8E9ABC), tag), wandTief = mische(const Color(0xFF1B2344), const Color(0xFF7886AA), tag), weiss = mische(const Color(0xFFB9CBE8), Colors.white, tag);
    // Der Turm.
    final tx = x + 34;
    c
      ..drawRect(Rect.fromLTRB(tx - 11, -58, tx + 11, 1), Paint()..color = wandTief)
      ..drawRect(Rect.fromLTRB(tx + 5, -58, tx + 11, 1), Paint()..color = mische(wandTief, tinte, 0.25))
      ..drawRRect(RRect.fromLTRBAndCorners(tx - 2.6, -40, tx + 1, -33, topLeft: const Radius.circular(2), topRight: const Radius.circular(2)), Paint()..color = mische(warm, wandTief, 0.3 + 0.7 * tag));
    for (var i = 0; i < 4; i++) {
      c
        ..drawRect(Rect.fromLTRB(tx - 12.6 + 7 * i, -64, tx - 8.6 + 7 * i, -57), Paint()..color = wandTief)
        ..drawRect(Rect.fromLTRB(tx - 13 + 7 * i, -65, tx - 8.2 + 7 * i, -63.6), Paint()..color = weiss);
    }
    // Die Mauer.
    c.drawRect(Rect.fromLTRB(-rand, -20, b.breit + rand, 1), Paint()..color = wand);
    for (var i = ((-rand - x) / 9).floor(); i <= ((b.breit + rand - x) / 9).ceil(); i++) {
      final l = x + i * 9;
      c
        ..drawRect(Rect.fromLTRB(l, -25, l + 5, -19.6), Paint()..color = wand)
        ..drawRRect(RRect.fromLTRBR(l - 0.4, -26, l + 5.4, -24.2, const Radius.circular(0.8)), Paint()..color = weiss)
        ..drawRRect(RRect.fromLTRBR(l + 5, -20.6, l + 9, -19.2, const Radius.circular(0.6)), Paint()..color = weiss);
      if (wuerfel(i + 30) > 0.4) {
        final y = -4 - 12 * wuerfel(i + 44);
        c.drawRRect(RRect.fromLTRBR(l + 1, y, l + 6, y + 2.4, const Radius.circular(0.7)), Paint()..color = mische(wand, wandTief, 0.6));
      }
    }
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 2), [mische(const Color(0xFF9DB4DA), const Color(0xFFF4F8FF), tag), mische(const Color(0xFF5E7AAE), const Color(0xFFD8E4F6), tag), mische(const Color(0xFF223052), const Color(0xFFA8BCDC), tag)], const [0, 0.45, 1]);
  }

  // ------------------------------------------------------------------ Schrift

  static const hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1);

  /// Ein Zettel mit leichtem Schatten, die Mitte in [o].
  static void zettel(Canvas c, Offset o, double breit, double hoch, {double winkel = 0, Color farbe = const Color(0xFFFFF8E6), void Function(Canvas c)? drauf}) {
    final r = Rect.fromCenter(center: Offset.zero, width: breit, height: hoch);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..drawRect(r.shift(const Offset(0.7, 0.9)), Paint()..color = const Color(0x55000000))
      ..drawRect(r, Paint()..color = farbe);
    drauf?.call(c);
    c.restore();
  }

  /// Schlängellinien statt Schrift: eine Zeile von [von], [breit] lang.
  static void zeile(Canvas c, Offset von, double breit, Color f, {double d = 0.55, int saat = 0}) {
    final n = math.max(3, (breit / 1.5).round());
    c.drawPath(glatt([for (var i = 0; i <= n; i++) von + Offset(breit * i / n, 0.5 * math.sin(i * 2.1 + saat) * (0.5 + 0.5 * wuerfel(i + saat)))]), strich(f, d));
  }

  /// Eine Denkblase, die Mitte in [o]; die Bläschen führen nach [von].
  static void gedanke(Canvas c, Offset o, double b, double h, Offset von, double auf, {Color farbe = creme}) {
    if (auf <= 0) return;
    final w = Curves.easeOutBack.transform(auf.clamp(0.0, 1.0));
    for (final (z, r) in const [(0.12, 0.7), (0.34, 1.1), (0.58, 1.6)]) {
      final kante = o + Offset(0, h * 0.5);
      c.drawCircle(Offset.lerp(von, kante, z)!, r * w, Paint()..color = farbe);
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(w);
    for (var i = 0; i < 9; i++) {
      final a = 2 * math.pi * i / 9;
      c.drawOval(Rect.fromCenter(center: Offset(math.cos(a) * b * 0.36, math.sin(a) * h * 0.32), width: b * 0.42, height: h * 0.5), Paint()..color = farbe);
    }
    c
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: b * 0.86, height: h * 0.8), Paint()..color = farbe)
      ..restore();
  }

  /// Der Taler, die Mitte in [o]. [dreht] 0 bis 1 dreht ihn um die Hochachse.
  static void taler(Canvas c, Offset o, {double g = 1, double dreht = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g * math.max(0.12, math.cos(dreht * math.pi * 2).abs()), g)
      ..drawCircle(const Offset(0, 0.3), 3.1, Paint()..color = const Color(0xFF7E8AA0))
      ..drawCircle(Offset.zero, 3, Paint()..color = const Color(0xFFD5DEE8))
      ..drawCircle(Offset.zero, 2.4, strich(const Color(0xFF94A2B6), 0.35))
      ..drawPath(
        Path()
          ..moveTo(-1.4, 1.2)
          ..lineTo(-1.4, -0.8)
          ..lineTo(-0.7, -0.1)
          ..lineTo(0, -1.4)
          ..lineTo(0.7, -0.1)
          ..lineTo(1.4, -0.8)
          ..lineTo(1.4, 1.2)
          ..close(),
        Paint()..color = const Color(0xFF94A2B6),
      )
      ..restore();
  }

  static ui.Shader streifen(Offset von, Offset bis, Color f, double a) => ui.Gradient.linear(von, bis, [f.withValues(alpha: a), f.withValues(alpha: 0)]);
}
