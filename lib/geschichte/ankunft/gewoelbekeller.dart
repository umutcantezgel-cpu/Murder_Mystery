import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/schriften.dart';
import 'leute.dart';
import 'pinsel.dart';

/// Der Keller unter dem Schloss in der Nacht nach dem Schlag: Gewölbe, Theke, Tafeln, Kamin, Bogentür, und alle, die noch
/// da sind. Einheit und Boden wie in `pinsel.dart`.
abstract final class Keller {
  static const rand = 70.0;
  static const stein = Color(0xFF6A4248), nische = Color(0xFF8A5550), dunkel = Color(0xFF3E242E), fuge = Color(0xFF4A2C38), gold = Color(0xFFD7AE5C), warm = Color(0xFFFFC870), creme = Color(0xFFF7EFDE), tinte = Color(0xFF2A1A28), holz = Color(0xFF7A4A34), holzHell = Color(0xFFA0683F);
  static const bunt = [Color(0xFFFF6FA8), Color(0xFF5CC8F0), Color(0xFFFFD35C), Color(0xFF7BE0A0)];

  // ------------------------------------------------------------------ Die Leute

  static final schneider = Mensch('#2E473B', '#e6be9e', '#9a9a96', breit: 1.1, hoch: 0.98);
  static final ahmet = Mensch('#2A2A30', '#d9aa83', '#1b1212');
  static final fatma = Leute.fatma;
  static final olli = Mensch('#1F3A52', '#f1d3bc', '#7a5639', breit: 1.14);
  static final can = Leute.can;
  static final leyla = Mensch('#178582', '#e6be9e', '#2b1d14', kopf: 'bun', kleid: true, breit: 0.9, hoch: 0.95);
  static final emine = Mensch('#5E6E3A', '#d9a983', '#2b1d14', kopf: 'kopftuch', tuch: '#d8c6a5', kleid: true, breit: 0.96);
  static final tim = Mensch('#992222', '#e6be9e', '#493222', breit: 1.06);
  static final johanna = Mensch('#6A3587', '#f1d3bc', '#c9a76a', breit: 0.92);
  static final murat = Mensch('#664229', '#e6be9e', '#4a3222', breit: 1.08, hoch: 1.02);
  static final zeynep = Mensch('#3EB489', '#c69270', '#2a1c14', kopf: 'cap', breit: 0.92, hoch: 0.97);
  static final baran = Mensch('#3C3C44', '#a87655', '#1a1512', breit: 0.94, hoch: 1.06);
  static final meryem = Mensch('#2B4C7E', '#d9a983', '#2a1c14');
  static final serkan = Mensch('#3A6088', '#c69270', '#1a1412', kopf: 'cap', breit: 1.14, hoch: 1.02);
  static final aylin = Mensch('#5E8CB8', '#e6be9e', '#4a3222', breit: 0.92);
  static final kaan = Mensch('#7C879A', '#e6be9e', '#caa96a');
  static final dilara = Mensch('#7A2E5C', '#d9a983', '#1a1412', kleid: true, breit: 0.92, hoch: 1.04);
  static final enes = Mensch('#E5E0D6', '#daa983', '#4a3222', breit: 0.94);
  static final selin = Mensch('#D8A7B1', '#e6be9e', '#7a5638', breit: 0.88, hoch: 0.9);
  static final hakan = Mensch('#5A4334', '#e6be9e', '#8a6a45', breit: 1.04);
  static final tugba = Mensch('#D2691E', '#d9a983', '#1a1412', kopf: 'kopftuch', tuch: '#c9a227', breit: 0.96);

  /// Die Gäste, die im Hintergrund stehen dürfen.
  static final alle = [selin, olli, can, leyla, tim, emine, kaan, zeynep, enes, ahmet, johanna, murat, aylin, dilara, hakan, tugba, baran, meryem];

  // ------------------------------------------------------------------ Der Raum

  /// Wand, Bögen, Lichterkette, Boden. Ein Bogen hat seine Mitte in [x]. [an] sagt, wie hell es ist, [kette] ob die
  /// Lichterkette brennt.
  static void raum(Canvas c, Buehne b, double x, double t, {double an = 1, bool kette = true, bool kalt = false}) {
    Color hell(Color f) => mische(mische(f, const Color(0xFF120C1C), 0.72 * (1 - an)), const Color(0xFFDCE4EE), kalt ? 0.16 : 0);
    const bogen = 46.0;
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, 1), Paint()..color = hell(stein));
    final von = ((-rand - x) / bogen).floor() - 1, bis = ((b.breit + rand - x) / bogen).ceil();
    for (var i = von; i <= bis; i++) {
      final l = x - bogen / 2 + i * bogen, p = Path()..moveTo(l + 3, 1)..lineTo(l + 3, -26)..cubicTo(l + 4, -48, l + bogen - 4, -48, l + bogen - 3, -26)..lineTo(l + bogen - 3, 1)..close();
      c
        ..drawPath(p, Paint()..color = hell(nische))
        ..drawPath(p, strich(hell(fuge), 1.4))
        ..drawRect(Rect.fromLTRB(l - 3, -28, l + 3, -25.4), Paint()..color = hell(const Color(0xFFA87066)))
        ..drawRect(Rect.fromLTRB(l - 3, -2, l + 3, 1), Paint()..color = hell(fuge));
      for (var k = 0; k < 7; k++) {
        final w = wuerfel((i + 20) * 9 + k), y = -32 + 28 * wuerfel(i + 20 + k * 5);
        c.drawRRect(RRect.fromLTRBR(l + 6 + (bogen - 16) * w, y, l + 10 + (bogen - 16) * w, y + 1.8, const Radius.circular(0.5)), Paint()..color = hell(const Color(0xFF9A625A)));
      }
      c.drawPath(Path()..moveTo(l, -44)..quadraticBezierTo(l + bogen / 2, -37, l + bogen, -44), strich(hell(fuge), 0.4));
      for (var k = 0; k < 7; k++) {
        final w = (k + 0.5) / 7, o = Offset(l + bogen * w, -44 + 14 * w * (1 - w)), f = bunt[(k + i + 40) % 4];
        if (kette) schein(c, o, 4.4, f, 0.4);
        c.drawCircle(o, 0.8, Paint()..color = kette ? mische(f, Colors.white, 0.5) : hell(fuge));
      }
    }
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 2), [hell(const Color(0xFF7A4A44)), hell(dunkel), const Color(0xFF1A1018)], const [0, 0.4, 1]);
    for (var i = -7; i <= 7; i++) {
      c.drawLine(Offset(x + i * 15, 1), Offset(x + i * 29, b.tief), strich(const Color(0x33200F18), 0.5));
    }
  }

  /// Eine nackte Lampe unter der Decke, wie Tim sie wieder angemacht hat.
  static void lampe(Canvas c, Offset o, double t, {double an = 1, double weit = 26}) {
    schein(c, o + const Offset(0, 3), weit, const Color(0xFFFFF6E0), 0.75 * an);
    c
      ..drawLine(o - const Offset(0, 30), o, strich(const Color(0xFF2A1A28), 0.5))
      ..drawRect(Rect.fromLTRB(o.dx - 1, o.dy - 1.4, o.dx + 1, o.dy + 0.6), Paint()..color = const Color(0xFF2A1A28))
      ..drawCircle(o + const Offset(0, 2.4), 2, Paint()..color = mische(const Color(0xFF8A7A70), const Color(0xFFFFFBEC), an));
  }

  /// Die Theke von [l] bis [r], der Boden liegt bei [y].
  static void theke(Canvas c, double l, double r, {double y = 1.6}) {
    c
      ..drawRect(Rect.fromLTRB(l, y - 13, r, y), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(l - 1, y - 14.6, r + 1, y - 12.6), Paint()..color = const Color(0xFFC08A54))
      ..drawRect(Rect.fromLTRB(l - 1, y - 12.6, r + 1, y - 12), Paint()..color = const Color(0x55200F18));
    for (var x = l + 2; x < r - 3; x += 8) {
      final e = math.min(x + 6, r - 1);
      c.drawRect(Rect.fromLTRB(x, y - 10.4, e, y - 2), strich(const Color(0xFF55301F), 0.5));
    }
    c.drawRect(Rect.fromLTRB(l, y - 1, r, y), Paint()..color = const Color(0xFF3A2018));
  }

  /// Ein langer Tisch mit weißem Tuch. Beine und Tuch, oben bei `y - 11`.
  static void tafel(Canvas c, double l, double r, {double y = 1.6}) {
    c
      ..drawOval(Rect.fromLTRB(l - 1, y - 1, r + 1, y + 1.4), Paint()..color = const Color(0x55000000))
      ..drawRect(Rect.fromLTRB(l + 1, y - 10, l + 2.6, y), Paint()..color = const Color(0xFF55301F))
      ..drawRect(Rect.fromLTRB(r - 2.6, y - 10, r - 1, y), Paint()..color = const Color(0xFF55301F))
      ..drawRect(Rect.fromLTRB(l - 0.6, y - 11.6, r + 0.6, y - 10), Paint()..color = const Color(0xFFFFF9EC))
      ..drawRect(Rect.fromLTRB(l - 0.6, y - 10, r + 0.6, y - 5.4), Paint()..color = const Color(0xFFF1E6D2));
    for (var x = l + 2; x < r; x += 3.6) {
      c.drawLine(Offset(x, y - 9.6), Offset(x + 0.4, y - 5.8), strich(const Color(0x33805A40), 0.4));
    }
  }

  static void bank(Canvas c, double l, double r, {double y = 1.8, double hoch = 6.4}) {
    c
      ..drawRect(Rect.fromLTRB(l + 1.4, y - hoch, l + 3, y), Paint()..color = const Color(0xFF55301F))
      ..drawRect(Rect.fromLTRB(r - 3, y - hoch, r - 1.4, y), Paint()..color = const Color(0xFF55301F))
      ..drawRect(Rect.fromLTRB(l, y - hoch - 0.4, r, y - hoch + 1.2), Paint()..color = holzHell);
  }

  static void stuhl(Canvas c, double x, {bool links = false, double y = 1.8}) {
    c
      ..save()
      ..translate(x, y)
      ..scale(links ? -1 : 1, 1)
      ..drawRect(const Rect.fromLTRB(-3, -14, -2, 0), Paint()..color = const Color(0xFF55301F))
      ..drawRect(const Rect.fromLTRB(2.4, -6, 3.4, 0), Paint()..color = const Color(0xFF55301F))
      ..drawRect(const Rect.fromLTRB(-3.2, -7, 3.8, -5.8), Paint()..color = holzHell)
      ..drawRect(const Rect.fromLTRB(-3.2, -14, -1.8, -9), Paint()..color = holzHell)
      ..restore();
  }

  /// Eine Obstkiste, auf der Herr Schneider sitzt.
  static void kiste(Canvas c, double x, {double y = 1.8, double b = 5, double h = 6.4}) {
    c.drawRect(Rect.fromLTRB(x - b, y - h, x + b, y), Paint()..color = const Color(0xFF8A5A34));
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTRB(x - b, y - h + i * h / 3, x + b, y - h + i * h / 3 + h / 3 - 0.5), Paint()..color = const Color(0xFFB98348));
    }
    c
      ..drawRect(Rect.fromLTRB(x - b, y - h, x - b + 1.2, y), Paint()..color = const Color(0xFF7A4B2C))
      ..drawRect(Rect.fromLTRB(x + b - 1.2, y - h, x + b, y), Paint()..color = const Color(0xFF7A4B2C));
  }

  /// Der große Kamin, unten in [x]. [glut] sagt, wie viel Feuer noch da ist.
  static void kamin(Canvas c, double x, double t, {double glut = 1, double y = 1}) {
    c
      ..drawRect(Rect.fromLTRB(x - 15, y - 25, x + 15, y), Paint()..color = const Color(0xFFB0857A))
      ..drawRect(Rect.fromLTRB(x - 17.4, y - 28, x + 17.4, y - 24.6), Paint()..color = const Color(0xFFCBA092))
      ..drawPath(Path()..moveTo(x - 13, y - 28)..lineTo(x - 9, y - 52)..lineTo(x + 9, y - 52)..lineTo(x + 13, y - 28)..close(), Paint()..color = const Color(0xFF9A7068))
      ..drawPath(Path()..moveTo(x - 10.6, y)..lineTo(x - 10.6, y - 14)..quadraticBezierTo(x, y - 22, x + 10.6, y - 14)..lineTo(x + 10.6, y)..close(), Paint()..color = const Color(0xFF1C1014));
    for (final (i, o) in const [Offset(-12.8, -20), Offset(12.6, -9), Offset(-12.8, -8), Offset(12.8, -19)].indexed) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x + o.dx, y + o.dy), width: 3.4, height: 1.6 + 0.4 * (i % 2)), const Radius.circular(0.4)), Paint()..color = const Color(0xFFC29A8C));
    }
    schein(c, Offset(x, y - 5), 24, const Color(0xFFFF9A40), 0.55 * glut);
    c
      ..drawLine(Offset(x - 7, y - 1.2), Offset(x + 6, y - 2.6), strich(const Color(0xFF55301F), 2.2))
      ..drawLine(Offset(x + 7, y - 1.2), Offset(x - 5, y - 2.8), strich(const Color(0xFF6A3E26), 2.2));
    for (var i = 0; i < 7; i++) {
      final fx = x - 6 + 2.0 * i, h = (5.6 + 3 * math.sin(t * 5 + i * 2.1) + (i == 3 ? 4 : 0)) * glut;
      if (h < 0.4) continue;
      c.drawPath(Path()..moveTo(fx - 1.7, y - 2)..quadraticBezierTo(fx - 1.6, y - 2 - h * 0.6, fx + 0.7 * math.sin(t * 6 + i), y - 2 - h)..quadraticBezierTo(fx + 1.6, y - 2 - h * 0.6, fx + 1.7, y - 2)..close(), Paint()..color = i.isEven ? const Color(0xFFF59B2E) : const Color(0xFFFFD35C));
    }
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(x - 6 + 3.0 * i, y - 0.8), 0.7, Paint()..color = Color.lerp(const Color(0xFF7A2A1A), const Color(0xFFFF8A3C), 0.5 + 0.5 * math.sin(t * 2 + i * 1.7))!);
    }
  }

  /// Die alte Bogentür mit dem geschnitzten Vogel, unten in [x]. [spalt] macht sie auf, [licht] kommt von drinnen.
  static void bogentuer(Canvas c, double x, double t, {double spalt = 0, double licht = 0, double y = 1}) {
    final rahmen = Path()..moveTo(x - 12, y)..lineTo(x - 12, y - 24)..quadraticBezierTo(x - 12, y - 38, x, y - 38)..quadraticBezierTo(x + 12, y - 38, x + 12, y - 24)..lineTo(x + 12, y)..close();
    final loch = Path()..moveTo(x - 9.6, y)..lineTo(x - 9.6, y - 24)..quadraticBezierTo(x - 9.6, y - 35, x, y - 35)..quadraticBezierTo(x + 9.6, y - 35, x + 9.6, y - 24)..lineTo(x + 9.6, y)..close();
    if (licht > 0) schein(c, Offset(x, y - 6), 30, warm, 0.45 * licht);
    c
      ..drawPath(rahmen, Paint()..color = const Color(0xFFB0857A))
      ..drawPath(loch, Paint()..color = mische(const Color(0xFF1A1018), const Color(0xFFFFD890), licht))
      ..save()
      ..clipPath(loch);
    final w = 19.2 * (1 - 0.8 * spalt), l = x - 9.6;
    c.drawRect(Rect.fromLTRB(l, y - 36, l + w, y), Paint()..color = const Color(0xFF6E4028));
    for (var i = 1; i < 5; i++) {
      c.drawLine(Offset(l + w * i / 5, y - 36), Offset(l + w * i / 5, y), strich(const Color(0xFF4A2818), 0.6));
    }
    for (final h in const [-7.0, -26.0]) {
      c.drawRect(Rect.fromLTRB(l, y + h, l + w * 0.86, y + h + 1.6), Paint()..color = const Color(0xFF2A2430));
    }
    c.restore();
    if (spalt < 0.3) vogel(c, Offset(x - 1.6 * spalt * 3, y - 21), 0.9);
    c
      ..drawCircle(Offset(l + w - 2, y - 14), 1.1, Paint()..color = gold)
      ..drawCircle(Offset(l + w - 2, y - 14), 0.5, Paint()..color = const Color(0xFF8A6A2E));
    if (licht > 0 && spalt < 0.1) {
      c
        ..drawLine(Offset(x - 9, y - 0.4), Offset(x + 9, y - 0.4), strich(const Color(0xFFFFE3A8), 0.9))
        ..drawPath(Path()..moveTo(x - 9, y)..lineTo(x + 9, y)..lineTo(x + 13, y + 8)..lineTo(x - 13, y + 8)..close(), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + 8), [warm.withValues(alpha: 0.5 * licht), warm.withValues(alpha: 0)]));
    }
  }

  /// Der geschnitzte Vogel auf der Tür, die Mitte in [o].
  static void vogel(Canvas c, Offset o, double g) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-5, 1)..quadraticBezierTo(-3, -4, 1, -3.4)..quadraticBezierTo(2, -6.4, 4.4, -5.4)..lineTo(6.4, -4.4)..lineTo(4.6, -3.8)..quadraticBezierTo(4.4, 1.8, -0.4, 3)..lineTo(-6.4, 4.4)..close(), Paint()..color = const Color(0xFFC08A54))
      ..drawPath(Path()..moveTo(-3.4, 1)..quadraticBezierTo(-0.6, -2, 2, -0.6)..quadraticBezierTo(0.4, 2, -3.4, 1)..close(), Paint()..color = const Color(0xFF9A6438))
      ..drawCircle(const Offset(3.6, -4.4), 0.45, Paint()..color = tinte)
      ..restore();
  }

  // ------------------------------------------------------------------ Dinge

  static void teller(Canvas c, Offset o, {double g = 1}) {
    c
      ..drawOval(Rect.fromCenter(center: o + Offset(0, 0.4 * g), width: 9 * g, height: 2.4 * g), Paint()..color = const Color(0xFFBFC9CE))
      ..drawOval(Rect.fromCenter(center: o, width: 9 * g, height: 2.2 * g), Paint()..color = const Color(0xFFF7FBFC))
      ..drawOval(Rect.fromCenter(center: o, width: 6 * g, height: 1.3 * g), strich(const Color(0xFFD5DEE2), 0.3));
  }

  /// Ein Teeglas auf seiner Untertasse, unten in [o].
  static void tee(Canvas c, Offset o, double t, {double g = 1, bool dampf = true}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawOval(const Rect.fromLTRB(-2.4, -0.7, 2.4, 0.5), Paint()..color = const Color(0xFFF7FBFC))
      ..drawPath(Path()..moveTo(-1.3, -4.4)..quadraticBezierTo(-0.5, -2.8, -1.1, -1.4)..quadraticBezierTo(-1, -0.4, 0, -0.4)..quadraticBezierTo(1, -0.4, 1.1, -1.4)..quadraticBezierTo(0.5, -2.8, 1.3, -4.4)..close(), Paint()..color = const Color(0xFFC8501E))
      ..drawLine(const Offset(-1.35, -4.6), const Offset(1.35, -4.6), strich(const Color(0xCCFFFFFF), 0.35));
    if (dampf) {
      for (var i = 0; i < 2; i++) {
        final z = (t * 0.4 + i * 0.5) % 1;
        c.drawPath(Path()..moveTo(-0.4 + i * 0.8, -5 - z * 4)..quadraticBezierTo(0.8 - i, -6.4 - z * 4, -0.2 + i * 0.8, -8 - z * 4), strich(Colors.white.withValues(alpha: 0.5 * math.sin(z * math.pi)), 0.4));
      }
    }
    c.restore();
  }

  /// Der Suppentopf mit Kelle, unten in [o].
  static void topf(Canvas c, Offset o, double t, {double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawLine(const Offset(3, -8), const Offset(7.4, -15), strich(const Color(0xFFB9C4CC), 0.8))
      ..drawRRect(RRect.fromLTRBAndCorners(-6, -9, 6, 0, bottomLeft: const Radius.circular(2), bottomRight: const Radius.circular(2)), Paint()..color = const Color(0xFF8E9AA6))
      ..drawOval(const Rect.fromLTRB(-6, -10.2, 6, -7.8), Paint()..color = const Color(0xFFD98A34))
      ..drawOval(const Rect.fromLTRB(-6, -10.2, 6, -7.8), strich(const Color(0xFFC9D3DC), 0.6))
      ..drawRect(const Rect.fromLTRB(-7.6, -7, -6, -5.4), Paint()..color = const Color(0xFF6E7A86))
      ..drawRect(const Rect.fromLTRB(6, -7, 7.6, -5.4), Paint()..color = const Color(0xFF6E7A86));
    for (var i = 0; i < 3; i++) {
      final z = (t * 0.3 + i / 3) % 1;
      c.drawPath(Path()..moveTo(-3 + 3.0 * i, -11 - z * 8)..quadraticBezierTo(-1 + 3.0 * i, -13 - z * 8, -3 + 3.0 * i, -16 - z * 8), strich(Colors.white.withValues(alpha: 0.45 * math.sin(z * math.pi)), 0.6));
    }
    c.restore();
  }

  /// Das runde Brot, das statt der Schatulle da lag. Die Mitte in [o].
  static void brot(Canvas c, Offset o, {double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-6, 2)..quadraticBezierTo(-6.6, -3.6, 0, -3.8)..quadraticBezierTo(6.6, -3.6, 6, 2)..quadraticBezierTo(0, 3, -6, 2)..close(), Paint()..color = const Color(0xFFC98A48))
      ..drawPath(Path()..moveTo(-5.4, 0.6)..quadraticBezierTo(-4, -3, 0, -3)..quadraticBezierTo(-3, -1.6, -5.4, 0.6)..close(), Paint()..color = const Color(0xFFE0AE6A));
    for (var i = -1; i <= 1; i++) {
      c.drawLine(Offset(i * 2.6 - 0.8, -2.4), Offset(i * 2.6 + 0.8, 0.2), strich(const Color(0xFFF3DDB0), 0.7));
    }
    c.restore();
  }

  /// Ein Geschirrtuch voller Eiswürfel, die Mitte in [o].
  static void eis(Canvas c, Offset o, {double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-2.6, 0.6)..quadraticBezierTo(-2.8, -2, 0, -2)..quadraticBezierTo(2.8, -2, 2.6, 0.6)..quadraticBezierTo(0, 2.4, -2.6, 0.6)..close(), Paint()..color = const Color(0xFFF1F6F8))
      ..drawLine(const Offset(-2.4, -0.4), const Offset(2.4, -0.4), strich(const Color(0xFF5C9AC8), 0.5))
      ..drawLine(const Offset(-2, 0.7), const Offset(2, 0.7), strich(const Color(0xFF5C9AC8), 0.4))
      ..restore();
  }

  /// Ein Berg aus Jacken, unten in [x].
  static void jacken(Canvas c, double x, double breit, {double y = 2}) {
    const farben = [Color(0xFF3A6088), Color(0xFF992222), Color(0xFF5E6E3A), Color(0xFF6A3587), Color(0xFFD2691E), Color(0xFF178582), Color(0xFF664229), Color(0xFF5C677D)];
    for (var i = 0; i < 14; i++) {
      final w = (i % 7) / 6 - 0.5, oben = i ~/ 7, o = Offset(x + w * breit * (1 - 0.3 * oben), y - 1.4 - 3 * oben - 1.6 * math.cos(w * 3));
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate((wuerfel(i + 5) - 0.5) * 0.5)
        ..drawRRect(RRect.fromLTRBR(-breit * 0.13, -2.4, breit * 0.13, 2.4, const Radius.circular(1.8)), Paint()..color = farben[(i * 3) % 8])
        ..drawLine(Offset(-breit * 0.1, 0.4), Offset(breit * 0.09, 0.9), strich(const Color(0x33000000), 0.5))
        ..restore();
    }
  }

  /// Das Schloss von außen am Morgen, unten Mitte in [o]. Der Schnee auf den Dächern läuft herunter wie Zuckerguss,
  /// [guss] sagt, wie weit.
  static void schloss(Canvas c, Offset o, {double g = 1, double guss = 1, double rosa = 1}) {
    final wand = mische(const Color(0xFF4A4870), const Color(0xFFF3D2B4), rosa), tief = mische(const Color(0xFF3A385C), const Color(0xFFD9AC98), rosa), fenster = mische(warm, const Color(0xFF8A5A6E), rosa), zucker = mische(const Color(0xFFB9BEE0), const Color(0xFFFF9EC0), rosa);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    // Türme und Haupthaus: links, oben, rechts, Farbe.
    for (final (l, oben, r, turm, f) in [(-14.0, -23.0, 14.0, false, wand), (-24.0, -18.0, -12.0, false, tief), (12.0, -18.0, 26.0, false, tief), (-30.0, -27.0, -21.0, true, wand), (-6.0, -36.0, 4.0, true, tief), (21.0, -31.0, 31.0, true, wand)]) {
      c.drawRect(Rect.fromLTRB(l, oben, r, 0), Paint()..color = f);
      final m = (l + r) / 2, b = (r - l) / 2 + 1, spitz = turm ? 13.0 : 7.0;
      final dach = turm ? (Path()..moveTo(m - b, oben + 0.4)..quadraticBezierTo(m - b * 0.3, oben - spitz * 0.4, m, oben - spitz)..quadraticBezierTo(m + b * 0.3, oben - spitz * 0.4, m + b, oben + 0.4)..close()) : (Path()..moveTo(l - 1, oben + 0.4)..lineTo(l + 3, oben - spitz)..lineTo(r - 3, oben - spitz)..lineTo(r + 1, oben + 0.4)..close());
      c.drawPath(dach, Paint()..color = zucker);
      // Tropfen am Rand.
      final n = math.max(3, ((r - l) / 2.4).round());
      for (var i = 0; i < n; i++) {
        final x = l - 0.6 + (r - l + 1.2) * (i + 0.5) / n, h = (1 + 4.4 * wuerfel(i + (l * 3).round() + 200)) * guss;
        c.drawLine(Offset(x, oben), Offset(x, oben + h), strich(zucker, (r - l + 1.2) / n + 0.3));
      }
      if (turm) {
        c
          ..drawLine(Offset(m, oben - spitz), Offset(m, oben - spitz - 4), strich(tinte, 0.4))
          ..drawPath(Path()..moveTo(m, oben - spitz - 4)..lineTo(m + 4, oben - spitz - 3)..lineTo(m, oben - spitz - 2)..close(), Paint()..color = const Color(0xFFD6437F))
          ..drawRRect(RRect.fromLTRBAndCorners(m - 1.2, oben + 7, m + 1.2, oben + 11, topLeft: const Radius.circular(1.2), topRight: const Radius.circular(1.2)), Paint()..color = fenster);
      }
    }
    for (var i = 0; i < 4; i++) {
      c.drawRRect(RRect.fromLTRBAndCorners(-10.6 + 6 * i, -13, -8.0 + 6 * i, -8, topLeft: const Radius.circular(1.3), topRight: const Radius.circular(1.3)), Paint()..color = fenster);
    }
    c
      ..drawRRect(RRect.fromLTRBAndCorners(-3.4, -7, 3.4, 0, topLeft: const Radius.circular(3.4), topRight: const Radius.circular(3.4)), Paint()..color = mische(tinte, const Color(0xFF7A4A34), rosa))
      ..restore();
  }

  /// Ein Handy, 9 breit und 17 hoch, die Mitte im Nullpunkt. Was darauf zu sehen ist, malt [darin].
  static void handy(Canvas c, {double g = 1, void Function(Canvas c)? darin}) {
    c
      ..save()
      ..scale(g)
      ..drawRRect(RRect.fromLTRBR(-4.9, -8.9, 4.9, 8.9, const Radius.circular(1.4)), Paint()..color = const Color(0xFF17141C))
      ..save()
      ..clipRRect(RRect.fromLTRBR(-4.3, -8.2, 4.3, 8.2, const Radius.circular(0.9)))
      ..drawRect(const Rect.fromLTRB(-4.4, -8.3, 4.4, 8.3), Paint()..color = const Color(0xFFEFF4F8));
    darin?.call(c);
    c
      ..restore()
      ..restore();
  }

  static const hand = TextStyle(fontFamily: MSchriftFamilie.papierHand, height: 1);
}
