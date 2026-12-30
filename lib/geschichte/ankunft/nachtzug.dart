import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import 'leute.dart';
import 'pinsel.dart';

/// Der Nachtexpress von innen und von außen: Speisewagen, Gang, Schnee bis an die Fenster, und alle, die mitfahren.
/// Einheit und Boden wie in `pinsel.dart`.
abstract final class Nachtzug {
  static const rand = 70.0;
  static const gold = Color(0xFFD7AE5C), licht = Color(0xFFFFD28A), samt = Color(0xFF8E2F38), holz = Color(0xFF7A3E2C), lack = Color(0xFF1F3157), weiss = Color(0xFFF7F1E2), tinte = Color(0xFF241D28);
  static const _tief = Color(0xFF3E1F1A), _flocke = Color(0xFFDCE4F0);

  // ------------------------------------------------------------------ Die Leute

  static final graefin = Mensch('#5B1F3A', '#efd3c0', '#d9d4c7', kopf: 'bun', kleid: true, hoch: 1.07);
  static final braendli = Mensch('#7A6A55', '#e6c3a5', '#b88a4a', kopf: 'bowler', breit: 0.9, hoch: 0.9);
  static final ruby = Mensch('#1F6B52', '#9a6544', '#1a1210', kopf: 'cloche', kleid: true, breit: 0.94);
  static final greta = Mensch('#3D4B5C', '#f0d2bd', '#8a4b2a', kopf: 'beret', kleid: true, breit: 0.95);
  static final huber = Mensch('#1F2A4D', '#e3b896', '#8a8a8a', kopf: 'cap', breit: 1.16);
  static final lukas = Mensch('#8B4A2F', '#f0cdb0', '#4a2f1e', kopf: 'cap', breit: 0.92, hoch: 1.09);
  static final szabo = Mensch('#B5892E', '#e2b48e', '#2e2420', kopf: 'bun', kleid: true);
  static final morel = Mensch('#E5DFCF', '#d9a983', '#6a625c', breit: 0.96);

  /// Wer im Hotel in Paris auf deinem Balkon frühstückt. Im Morgenrock.
  static final gast = Mensch('#C9707A', '#f2d3bd', '#7a5a3a', breit: 1.1);

  /// Lukas' dicke Brille, für `amKopf`.
  static void brille(Canvas c) => c
    ..drawCircle(const Offset(1.7, -0.35), 1.05, Paint()..color = const Color(0x88EAF2F6))
    ..drawCircle(const Offset(1.7, -0.35), 1.05, strich(const Color(0xFF2B2430), 0.42))
    ..drawLine(const Offset(0.7, -0.5), const Offset(-1.4, -0.7), strich(const Color(0xFF2B2430), 0.36));

  /// Hubers Laterne, der Griff im Nullpunkt.
  static void laterne(Canvas c, {double an = 1}) {
    schein(c, const Offset(0, 3.6), 13, licht, 0.6 * an);
    c
      ..drawArc(const Rect.fromLTRB(-1.6, -0.4, 1.6, 2.6), math.pi, math.pi, false, strich(const Color(0xFF3A3640), 0.5))
      ..drawRect(const Rect.fromLTRB(-1.9, 1.4, 1.9, 2.4), Paint()..color = const Color(0xFF3A3640))
      ..drawRect(const Rect.fromLTRB(-1.5, 2.4, 1.5, 5.6), Paint()..color = mische(const Color(0xFF6A6458), const Color(0xFFFFE9B0), an))
      ..drawRect(const Rect.fromLTRB(-2, 5.6, 2, 6.8), Paint()..color = const Color(0xFF3A3640));
  }

  /// Dessert: braun, so lang wie ein Weißbrot, Ohren wie zwei Servietten. Steht mit den Pfoten in [o], schaut nach rechts.
  /// [niest] und [gaehnt] 0 bis 1.
  static void hund(Canvas c, Offset o, double t, {bool links = false, double niest = 0, double gaehnt = 0, bool sitzt = true, double g = 1}) {
    const fell = Color(0xFF9A6238), tief = Color(0xFF6E4326), hell = Color(0xFFD8AE80);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g);
    final wedelt = math.sin(t * 11) * (1 - niest);
    if (sitzt) {
      c
        ..drawPath(Path()..moveTo(-3.4, -1.2)..quadraticBezierTo(-6, -2, -6.2 + 0.7 * wedelt, -4.4), strich(tief, 1.1))
        ..drawPath(Path()..moveTo(-4, 0)..quadraticBezierTo(-4.6, -3.6, -1.6, -5.2)..quadraticBezierTo(0.8, -7, 2, -6.2)..quadraticBezierTo(2.6, -3, 2.2, 0)..close(), Paint()..color = fell)
        ..drawRRect(RRect.fromLTRBR(1.1, -3.6, 2.5, 0, const Radius.circular(0.6)), Paint()..color = fell)
        ..drawOval(const Rect.fromLTRB(-3.6, -1.4, 0.4, 0.1), Paint()..color = tief)
        ..drawPath(Path()..moveTo(1.6, -6)..quadraticBezierTo(2.9, -3.8, 2, -2.4)..quadraticBezierTo(0.9, -4, 1.6, -6)..close(), Paint()..color = hell);
    } else {
      c
        ..drawPath(Path()..moveTo(-4.4, -3.4)..quadraticBezierTo(-6.4, -4, -6.4 + 0.8 * wedelt, -6), strich(tief, 1))
        ..drawRRect(RRect.fromLTRBR(-5, -4.6, 3.4, -1.4, const Radius.circular(1.6)), Paint()..color = fell);
      for (final x in const [-4.2, -2.8, 1.4, 2.6]) {
        c.drawRRect(RRect.fromLTRBR(x, -2, x + 1, 0, const Radius.circular(0.4)), Paint()..color = x == -2.8 || x == 1.4 ? tief : fell);
      }
    }
    // Der Kopf holt aus, dann fliegt er nach vorn, und die Ohren kommen nach.
    c
      ..translate(2.4, -7.6)
      ..rotate(-0.35 * gaehnt + 0.55 * niest)
      ..drawOval(const Rect.fromLTRB(-2.1, -2.1, 2, 1.7), Paint()..color = fell)
      ..drawPath(Path()..moveTo(0.8, -1)..lineTo(4.2, -0.2 - 0.9 * gaehnt)..quadraticBezierTo(4.8, 0.5 - 0.9 * gaehnt, 4, 0.8 - 0.7 * gaehnt)..lineTo(0.6, 0.9)..close(), Paint()..color = fell);
    if (gaehnt > 0.05) {
      c
        ..drawPath(Path()..moveTo(1, 0.7)..lineTo(4, 0.7 - 0.7 * gaehnt)..lineTo(3.4, 0.9 + 1.9 * gaehnt)..lineTo(1, 1.5)..close(), Paint()..color = const Color(0xFF6A2430))
        ..drawPath(Path()..moveTo(0.6, 1.1)..lineTo(3.6, 0.8 + 2.1 * gaehnt)..lineTo(3.2, 1.6 + 2 * gaehnt)..lineTo(0.4, 1.9)..close(), Paint()..color = fell)
        ..drawOval(Rect.fromCenter(center: Offset(2.8, 0.9 + 1.3 * gaehnt), width: 1.9, height: 0.8 * gaehnt), Paint()..color = const Color(0xFFE88F96));
    }
    c
      ..drawCircle(Offset(4.3, 0 - 0.9 * gaehnt), 0.62, Paint()..color = tinte)
      ..drawPath(Path()..moveTo(-1.5, -1.8)..lineTo(0.7, -1.9)..lineTo(0.5 - 1.8 * niest, 2.6 - 2.4 * niest)..lineTo(-1.1 - 2 * niest, 3.2 - 2.4 * niest)..close(), Paint()..color = tief);
    if (niest > 0.2 || gaehnt > 0.4) {
      c.drawArc(const Rect.fromLTRB(0.8, -1.2, 1.9, -0.3), 0.2, 2.7, false, strich(tinte, 0.3));
    } else {
      c.drawCircle(const Offset(1.4, -0.7), 0.36, Paint()..color = tinte);
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Draußen vor der Scheibe

  /// Winternacht oder -tag hinter dem Glas. [tag] 0 bis 1; [wand] 0 bis 1: so hoch steht der Schnee davor; [weg] lässt die
  /// Landschaft vorbeiziehen.
  static void winter(Canvas c, Rect r, double t, {double tag = 0, double wand = 0, double weg = 0, double faellt = 1}) {
    verlauf(c, r, [mische(const Color(0xFF141C32), const Color(0xFFB9C7DA), tag), mische(const Color(0xFF38456A), const Color(0xFFEEF1F4), tag)]);
    final h = r.bottom - r.height * 0.3;
    for (final (tiefe, hoch, saat, f) in [(0.25, 0.34, 1.0, mische(const Color(0xFF2A3554), const Color(0xFFA3B2C8), tag)), (1.0, 0.14, 4.0, mische(const Color(0xFF7484A8), const Color(0xFFE6ECF3), tag))]) {
      final p = Path()..moveTo(r.left, r.bottom);
      for (var x = r.left; x <= r.right + 1; x += 2) {
        final u = (x + weg * tiefe) / 13 + saat;
        p.lineTo(x, h - r.height * hoch * (0.4 + 0.35 * math.sin(u) + 0.25 * math.sin(u * 2.3)));
      }
      c.drawPath(p..lineTo(r.right, r.bottom)..close(), Paint()..color = f);
    }
    if (weg > 0) {
      for (var i = 0; i < 3; i++) {
        final x = r.right + 6 - (weg * 1.4 + i * 27 + r.left * 1.7) % (r.width + 40);
        c.drawPath(Path()..moveTo(x, h - r.height * 0.36)..lineTo(x + 3, h + r.height * 0.16)..lineTo(x - 3, h + r.height * 0.16)..close(), Paint()..color = mische(const Color(0xFF1B2540), const Color(0xFF5E7488), tag));
      }
    }
    final klein = <Offset>[];
    for (var i = 0; i < 16; i++) {
      klein.add(Offset(r.left + (wuerfel(i + r.left) * r.width - weg * 2 + 1.6 * math.sin(t + i)) % r.width, r.top + (wuerfel(i + 40) * r.height + t * (4 + 4 * wuerfel(i + 9))) % r.height));
    }
    c.drawPoints(ui.PointMode.points, klein, strich(_flocke.withValues(alpha: 0.85 * faellt), 0.7));
    if (wand > 0.01) {
      final y = r.bottom - r.height * wand, p = Path()..moveTo(r.left, r.bottom);
      for (var x = r.left; x <= r.right + 1; x += 2) {
        p.lineTo(x, y + 0.9 * math.sin(x * 0.5) + 0.5 * math.sin(x * 1.3));
      }
      c.drawPath(p..lineTo(r.right, r.bottom)..close(), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, r.bottom), [mische(const Color(0xFF9FB0CE), Colors.white, tag), mische(const Color(0xFF4F608A), const Color(0xFFC2CFDF), tag)]));
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(r.left + r.width * wuerfel(i + 3), y + 2 + (r.bottom - y) * 0.8 * wuerfel(i + 13)), 0.35, Paint()..color = Colors.white.withValues(alpha: 0.6));
      }
    }
  }

  // ------------------------------------------------------------------ Speisewagen

  /// Der Speisewagen: Fenster alle 32 um [m] herum, dazwischen Wandlampen. [an] ist das elektrische Licht.
  static void speisewagen(Canvas c, Buehne b, double m, void Function(Canvas c, Rect r) draussen, {double an = 1}) {
    c
      ..drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, -50), Paint()..color = const Color(0xFFE8D9B8));
    for (var x = m % 16 - 16 - rand; x < b.breit + rand; x += 16) {
      c.drawPath(Path()..moveTo(x, -b.hoch - 1)..quadraticBezierTo(x + 2, -56, x + 8, -51)..quadraticBezierTo(x + 14, -56, x + 16, -b.hoch - 1), strich(const Color(0xFFD0BC90), 0.5));
    }
    c
      ..drawRect(Rect.fromLTRB(-rand, -51, b.breit + rand, -49), Paint()..color = gold)
      ..drawRect(Rect.fromLTRB(-rand, -14, b.breit + rand, 0), Paint()..color = _tief)
      ..drawRect(Rect.fromLTRB(-rand, -14.8, b.breit + rand, -13.8), Paint()..color = gold)
      ..drawRect(Rect.fromLTRB(-rand, -1.6, b.breit + rand, 0.4), Paint()..color = const Color(0xFF2A1512));
    final von = ((-rand - m) / 32).floor(), bis = ((b.breit + rand - m) / 32).ceil();
    for (var i = von; i <= bis; i++) {
      final x = m + i * 32.0, r = Rect.fromLTRB(x - 10.5, -43, x + 10.5, -18.4);
      c.drawRRect(RRect.fromRectAndRadius(r.inflate(1.6), const Radius.circular(2.6)), Paint()..color = gold);
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(1.6)));
      draussen(c, r);
      c.restore();
      // Rote Vorhänge mit Raffhaltern.
      for (final s in const [-1.0, 1.0]) {
        final k = x + s * 11.4;
        c
          ..drawPath(Path()..moveTo(k, -44.6)..lineTo(k - s * 7, -44.6)..quadraticBezierTo(k - s * 5.4, -33, k - s * 0.4, -27.6)..quadraticBezierTo(k - s * 2.6, -22, k - s * 2, -17)..lineTo(k + s * 1, -17)..lineTo(k + s * 1, -44.6)..close(), Paint()..color = samt)
          ..drawLine(Offset(k + s * 0.8, -27.4), Offset(k - s * 1.8, -28), strich(gold, 0.8));
      }
      // Einlegearbeit unter dem Fenster.
      c
        ..drawRRect(RRect.fromLTRBR(x - 11, -11.6, x + 11, -4, const Radius.circular(1)), strich(const Color(0xFF7A4A34), 0.5))
        ..drawPath(Path()..moveTo(x - 6, -7.8)..quadraticBezierTo(x, -11.6, x + 6, -7.8)..quadraticBezierTo(x, -4, x - 6, -7.8)..close(), strich(const Color(0xFF9A6A40), 0.5));
      // Die Wandlampe zwischen zwei Fenstern.
      final l = Offset(x + 16, -34);
      schein(c, l, 17, licht, 0.55 * an);
      c
        ..drawLine(l + const Offset(0, 5), l + const Offset(0, 1), strich(gold, 0.8))
        ..drawPath(Path()..moveTo(l.dx - 3, l.dy + 1.4)..lineTo(l.dx + 3, l.dy + 1.4)..lineTo(l.dx + 1.8, l.dy - 3)..lineTo(l.dx - 1.8, l.dy - 3)..close(), Paint()..color = mische(const Color(0xFF7A6448), const Color(0xFFFFE9B8), an));
    }
    boden(c, b);
  }

  static void boden(Canvas c, Buehne b) {
    verlauf(c, Rect.fromLTRB(-rand, 0.4, b.breit + rand, b.tief + 1), const [Color(0xFF6A2430), Color(0xFF3A1820), Color(0xFF140C12)], const [0, 0.42, 1]);
    c.drawRect(Rect.fromLTRB(-rand, 2, b.breit + rand, 2.7), Paint()..color = gold.withValues(alpha: 0.4));
  }

  /// Ein gedeckter Tisch von [l] bis [r], Platte bei -11,6; am Ende ein Lämpchen, wenn [lampe] gesetzt ist.
  static void tisch(Canvas c, double l, double r, {double? lampe, double an = 1}) {
    c
      ..drawRect(Rect.fromLTRB((l + r) / 2 - 1, -8, (l + r) / 2 + 1, 1.2), Paint()..color = _tief)
      ..drawRect(Rect.fromLTRB((l + r) / 2 - 4, 0.4, (l + r) / 2 + 4, 1.4), Paint()..color = _tief)
      ..drawRect(Rect.fromLTRB(l, -12.4, r, -11), Paint()..color = weiss)
      ..drawPath(Path()..moveTo(l, -11)..lineTo(r, -11)..lineTo(r, -5)..lineTo(r - 3, -6.8)..lineTo(l + 3, -6.8)..lineTo(l, -5)..close(), Paint()..color = const Color(0xFFDCD1B8));
    if (lampe != null) lampchen(c, Offset(lampe, -12.4), an: an);
  }

  static void lampchen(Canvas c, Offset o, {double an = 1}) {
    schein(c, o + const Offset(0, -7), 15, licht, 0.7 * an);
    c
      ..drawRect(Rect.fromLTRB(o.dx - 1.6, o.dy - 0.8, o.dx + 1.6, o.dy), Paint()..color = gold)
      ..drawLine(o, o + const Offset(0, -6), strich(gold, 0.7))
      ..drawPath(Path()..moveTo(o.dx - 3.4, o.dy - 5.4)..lineTo(o.dx + 3.4, o.dy - 5.4)..lineTo(o.dx + 1.9, o.dy - 9.4)..lineTo(o.dx - 1.9, o.dy - 9.4)..close(), Paint()..color = mische(const Color(0xFF6A2A2E), const Color(0xFFF0705A), an));
  }

  /// Ein Polsterstuhl, auf dem man bei [x] sitzt.
  static void stuhl(Canvas c, double x, {bool links = false, double boden = 0.8}) => c
    ..save()
    ..translate(x, boden)
    ..scale(links ? -1 : 1, 1)
    ..drawRRect(RRect.fromLTRBR(-6.8, -20, -4.2, -3, const Radius.circular(1.2)), Paint()..color = _tief)
    ..drawRRect(RRect.fromLTRBR(-6, -18.8, -4, -7, const Radius.circular(0.9)), Paint()..color = samt)
    ..drawRRect(RRect.fromLTRBR(-6, -7.4, 6, -4.6, const Radius.circular(1.2)), Paint()..color = samt)
    ..drawRect(const Rect.fromLTRB(-6, -4.6, -4.8, 0), Paint()..color = _tief)
    ..drawRect(const Rect.fromLTRB(4.6, -4.6, 5.8, 0), Paint()..color = _tief)
    ..restore();

  // ------------------------------------------------------------------ Bordküche

  /// Die Bordküche: weiße Kacheln, Kupfer an der Wand.
  static void kueche(Canvas c, Buehne b, double m, double t) {
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = const Color(0xFFD9D2C0));
    for (var x = m % 6 - 78; x < b.breit + rand; x += 6) {
      c.drawLine(Offset(x, -b.hoch - 1), Offset(x, 0), strich(const Color(0xFFBDB49E), 0.3));
    }
    for (var y = 0.0; y > -b.hoch - 6; y -= 6) {
      c.drawLine(Offset(-rand, y), Offset(b.breit + rand, y), strich(const Color(0xFFBDB49E), 0.3));
    }
    boden(c, b);
    c.drawLine(Offset(-rand, -36), Offset(b.breit + rand, -36), strich(const Color(0xFF6A5A48), 0.8));
    for (final (dx, r) in const [(-30.0, 4.2), (-20.0, 3.2), (-11.6, 2.6), (24.0, 4.0), (33.0, 3.0)]) {
      final o = Offset(m + dx, -30 + 0.1 * math.sin(t + dx));
      c
        ..drawLine(Offset(o.dx, -36), o, strich(const Color(0xFF8A4A2A), 0.8))
        ..drawCircle(o + Offset(0, r), r, Paint()..color = const Color(0xFFC46E3C))
        ..drawArc(Rect.fromCircle(center: o + Offset(0, r), radius: r * 0.72), 3.4, 1.1, false, strich(const Color(0xFFF0B488), 0.6));
    }
  }

  /// Der Herd aus Gusseisen um [m] herum. Mit [drin] steht die Klappe offen, und man sieht hinein.
  static void herd(Canvas c, double m, double hoch, {void Function(Canvas c)? drin}) {
    c
      ..drawRect(Rect.fromLTRB(m + 9, -hoch - 1, m + 13, -24), Paint()..color = const Color(0xFF2B2A32))
      ..drawRRect(RRect.fromLTRBR(m - 17, -25, m + 17, 0.6, const Radius.circular(1.4)), Paint()..color = const Color(0xFF33323C))
      ..drawRRect(RRect.fromLTRBR(m - 18.4, -26.4, m + 18.4, -23.8, const Radius.circular(0.8)), Paint()..color = const Color(0xFF4A4955))
      ..drawRect(Rect.fromLTRB(m - 17, -4, m + 17, -3.4), Paint()..color = gold);
    final loch = RRect.fromLTRBR(m - 13, -21, m + 13, -5, const Radius.circular(2));
    c.drawRRect(loch.inflate(0.9), Paint()..color = gold);
    if (drin == null) {
      c
        ..drawRRect(loch, Paint()..color = const Color(0xFF45444F))
        ..drawRRect(loch.deflate(1.6), strich(const Color(0xFF5E5D6A), 0.5))
        ..drawLine(Offset(m - 6, -18), Offset(m + 6, -18), strich(gold, 0.9));
      return;
    }
    c
      ..drawRRect(loch, Paint()..color = const Color(0xFF241A1C))
      ..save()
      ..clipRRect(loch);
    drin(c);
    c
      ..restore()
      ..drawPath(Path()..moveTo(m - 13, -5)..lineTo(m + 13, -5)..lineTo(m + 15.4, 1.6)..lineTo(m - 15.4, 1.6)..close(), Paint()..color = const Color(0xFF45444F))
      ..drawLine(Offset(m - 6, 0.2), Offset(m + 6, 0.2), strich(gold, 0.9));
  }

  // ------------------------------------------------------------------ Schlafwagen

  /// Der Gang im Schlafwagen: Abteiltüren alle 25 um [m] herum, [nummer] steht an der mittleren. [spalt] sagt, wie hell es
  /// unter Tür i ist.
  static void gang(Canvas c, Buehne b, double m, {int nummer = 5, double an = 1, double Function(int i)? spalt}) {
    c
      ..drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, -48), Paint()..color = const Color(0xFFE8D9B8))
      ..drawRect(Rect.fromLTRB(-rand, -49, b.breit + rand, -47), Paint()..color = gold)
      ..drawRect(Rect.fromLTRB(-rand, -1.6, b.breit + rand, 0.4), Paint()..color = const Color(0xFF2A1512));
    final von = ((-rand - m) / 25).floor(), bis = ((b.breit + rand - m) / 25).ceil();
    for (var i = von; i <= bis; i++) {
      final x = m + i * 25.0, r = Rect.fromLTRB(x - 7, -37, x + 7, -0.6);
      c
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(1.2), const Radius.circular(1.2)), Paint()..color = _tief)
        ..drawRect(r, Paint()..color = const Color(0xFF8E4C34))
        ..drawRRect(RRect.fromLTRBR(x - 5, -34.6, x + 5, -20, const Radius.circular(1)), strich(const Color(0xFFB9784C), 0.5))
        ..drawRRect(RRect.fromLTRBR(x - 5, -17, x + 5, -3.4, const Radius.circular(1)), strich(const Color(0xFFB9784C), 0.5))
        ..drawPath(Path()..moveTo(x - 3, -10)..quadraticBezierTo(x, -14, x + 3, -10)..quadraticBezierTo(x, -6, x - 3, -10)..close(), strich(const Color(0xFFB9784C), 0.4))
        ..drawRRect(RRect.fromLTRBR(x + 4.6, -19.4, x + 6.2, -17.6, const Radius.circular(0.4)), Paint()..color = gold)
        ..drawOval(Rect.fromCenter(center: Offset(x, -29.4), width: 4.6, height: 4.6), Paint()..color = gold);
      final n = nummer + i;
      if (n > 0 && n < 11) schreibe(c, '$n', Offset(x, -29.4), gross: 3, farbe: tinte);
      final s = spalt?.call(i) ?? 0;
      if (s > 0.01) {
        c
          ..drawRect(Rect.fromLTRB(r.left, -1.2, r.right, 0), Paint()..color = licht.withValues(alpha: s))
          ..drawPath(Path()..moveTo(r.left, 0.4)..lineTo(r.right, 0.4)..lineTo(r.right + 4, 6)..lineTo(r.left - 4, 6)..close(), Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 6), [licht.withValues(alpha: 0.4 * s), licht.withValues(alpha: 0)]));
      }
      final l = Offset(x + 12.5, -33);
      schein(c, l, 14, licht, 0.5 * an);
      c
        ..drawLine(l + const Offset(0, 4), l + const Offset(0, 0), strich(gold, 0.7))
        ..drawPath(Path()..moveTo(l.dx - 2, l.dy)..quadraticBezierTo(l.dx, l.dy - 5.4, l.dx + 2, l.dy)..close(), Paint()..color = mische(const Color(0xFF7A6448), const Color(0xFFFFE9B8), an));
    }
    boden(c, b);
  }

  // ------------------------------------------------------------------ Von außen

  /// Ein blauer Wagen von der Seite, hinten links in [o], 112 lang. [hell] sind die Fenster.
  static void wagen(Canvas c, Offset o, {double hell = 1, double schnee = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawPath(Path()..moveTo(1, -36)..quadraticBezierTo(4, -40.4, 16, -40.8)..lineTo(96, -40.8)..quadraticBezierTo(108, -40.4, 111, -36)..close(), Paint()..color = const Color(0xFF2A3346))
      ..drawRect(const Rect.fromLTRB(1, -36, 111, -3), Paint()..color = lack)
      ..drawRect(const Rect.fromLTRB(1, -36, 111, -32.6), Paint()..color = const Color(0xFF16233F))
      ..drawRect(const Rect.fromLTRB(1, -32.8, 111, -32.3), Paint()..color = gold)
      ..drawRect(const Rect.fromLTRB(1, -14.6, 111, -14), Paint()..color = gold)
      ..drawRect(const Rect.fromLTRB(-1.2, -34, 1.2, -4), Paint()..color = const Color(0xFF0D111B));
    for (var i = 0; i < 8; i++) {
      final x = 6.0 + i * 12.9, r = Rect.fromLTWH(x, -30, 9, 13);
      c
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(0.8), const Radius.circular(1.2)), Paint()..color = gold)
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), Paint()..color = mische(const Color(0xFF2A3554), wuerfel(i + 2) > 0.3 ? const Color(0xFFF6CF86) : const Color(0xFF8A6A50), hell))
        ..drawPath(Path()..moveTo(x, -30)..lineTo(x + 3, -30)..quadraticBezierTo(x + 2.4, -24, x, -21)..close(), Paint()..color = mische(const Color(0xFF3A2030), samt, hell))
        ..drawPath(Path()..moveTo(x + 9, -30)..lineTo(x + 6, -30)..quadraticBezierTo(x + 6.6, -24, x + 9, -21)..close(), Paint()..color = mische(const Color(0xFF3A2030), samt, hell));
    }
    for (final x in const [14.0, 24.0, 86.0, 96.0]) {
      c.drawCircle(Offset(x, -1.6), 3.4, strich(const Color(0xFF2B3346), 1));
    }
    if (schnee > 0) {
      c.drawPath(Path()..moveTo(0, -36)..quadraticBezierTo(2, -41 - 5 * schnee, 16, -41 - 6.4 * schnee)..quadraticBezierTo(56, -42 - 8 * schnee, 96, -41 - 6.4 * schnee)..quadraticBezierTo(110, -41 - 5 * schnee, 112, -36)..quadraticBezierTo(96, -38.6, 84, -37.4)..quadraticBezierTo(56, -39.6, 30, -37.4)..quadraticBezierTo(14, -39, 0, -36)..close(), Paint()..color = const Color(0xFFEFF4FA));
    }
    c.restore();
  }

  // ------------------------------------------------------------------ Kleine Dinge

  /// Eine Sanduhr, die Mitte in [o]. [durch] 0 bis 1 ist schon unten; [winkel] dreht sie.
  static void sanduhr(Canvas c, Offset o, double durch, double t, {double winkel = 0, double g = 1, bool laeuft = true}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g);
    final glas = Path()
      ..moveTo(-3, -5.4)
      ..cubicTo(-3, -2, -0.5, -1.4, -0.4, 0)
      ..cubicTo(-0.5, 1.4, -3, 2, -3, 5.4)
      ..lineTo(3, 5.4)
      ..cubicTo(3, 2, 0.5, 1.4, 0.4, 0)
      ..cubicTo(0.5, -1.4, 3, -2, 3, -5.4)
      ..close();
    c
      ..drawPath(glas, Paint()..color = const Color(0x55DCEBF2))
      ..save()
      ..clipPath(glas);
    final sand = Paint()..color = const Color(0xFFE8B45A);
    c
      ..drawRect(Rect.fromLTRB(-4, -4.6 + 4.4 * durch, 4, 0), sand)
      ..drawPath(Path()..moveTo(-3.4, 5.6)..lineTo(-3.4, 5.4 - 1.6 * durch)..quadraticBezierTo(0, 5.2 - 4.4 * durch, 3.4, 5.4 - 1.6 * durch)..lineTo(3.4, 5.6)..close(), sand);
    if (laeuft && durch < 0.99) c.drawRect(const Rect.fromLTRB(-0.16, 0, 0.16, 5.2), sand);
    c
      ..restore()
      ..drawPath(glas, strich(const Color(0xCCEAF4F8), 0.35))
      ..drawRRect(RRect.fromLTRBR(-4, -6.6, 4, -5.2, const Radius.circular(0.5)), Paint()..color = const Color(0xFF9A5A34))
      ..drawRRect(RRect.fromLTRBR(-4, 5.2, 4, 6.6, const Radius.circular(0.5)), Paint()..color = const Color(0xFF9A5A34))
      ..drawLine(const Offset(-3.6, -5.4), const Offset(-3.6, 5.4), strich(const Color(0xFF7A4428), 0.5))
      ..drawLine(const Offset(3.6, -5.4), const Offset(3.6, 5.4), strich(const Color(0xFF7A4428), 0.5))
      ..restore();
  }

  /// Dein Gesicht von vorn, die Mitte in [o], etwa 22 hoch. [zu] schließt die Augen, [rot] ist die Nase, [stirn] malt auf die
  /// Stirn (18 breit, Mitte im Nullpunkt).
  static void gesicht(Canvas c, Offset o, LookDef look, double t, {double zu = 0, double rot = 0, double g = 1, double mund = 0, void Function(Canvas c)? stirn}) {
    Color f(String s) => Color(0xFF000000 | int.parse(s.substring(1), radix: 16));
    final haut = f(look.skin), haar = f(look.hair), mantel = f(look.coat), schatten = mische(haut, const Color(0xFF7A3A30), 0.22);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawPath(Path()..moveTo(-18, 60)..lineTo(-17, 26)..quadraticBezierTo(-16, 15, -6, 13)..lineTo(6, 13)..quadraticBezierTo(16, 15, 17, 26)..lineTo(18, 60)..close(), Paint()..color = mantel)
      ..drawPath(Path()..moveTo(-6, 13)..lineTo(0, 20)..lineTo(6, 13)..lineTo(4, 11.6)..lineTo(-4, 11.6)..close(), Paint()..color = const Color(0xFFF1EADC))
      ..drawRect(const Rect.fromLTRB(-3.4, 7, 3.4, 14), Paint()..color = schatten)
      ..drawOval(const Rect.fromLTRB(-11.4, -12.6, 11.4, 8), Paint()..color = haar)
      ..drawOval(const Rect.fromLTRB(-11, -1.6, -7.6, 4), Paint()..color = haut)
      ..drawOval(const Rect.fromLTRB(7.6, -1.6, 11, 4), Paint()..color = haut)
      ..drawPath(Path()..moveTo(-9, -5)..cubicTo(-9.4, 4, -6, 11.4, 0, 11.6)..cubicTo(6, 11.4, 9.4, 4, 9, -5)..cubicTo(8.6, -11, -8.6, -11, -9, -5)..close(), Paint()..color = haut)
      // Zerzaust: ein Schopf, der in alle Richtungen will.
      ..drawPath(Path()..moveTo(-10, -4)..quadraticBezierTo(-11.4, -13, -4, -14.4)..lineTo(-3, -16.6)..lineTo(-1, -14.6)..lineTo(1.6, -17)..lineTo(2.6, -14.4)..quadraticBezierTo(11, -13, 10, -4)..quadraticBezierTo(8, -9.6, 0, -9.4)..quadraticBezierTo(-8, -9.6, -10, -4)..close(), Paint()..color = haar);
    for (final s in const [-1.0, 1.0]) {
      final x = s * 3.8;
      c
        ..drawLine(Offset(x - 1.8, -1.5 - 0.35 * s), Offset(x + 1.8, -1.5 + 0.35 * s), strich(haar, 0.8))
        ..drawOval(Rect.fromCenter(center: Offset(x, 1.4), width: 3.4, height: 2.6 * (1 - zu) + 0.01), Paint()..color = Colors.white);
      if (zu < 0.8) {
        c
          ..save()
          ..clipRect(Rect.fromCenter(center: Offset(x, 1.4), width: 3.4, height: 2.6 * (1 - zu)))
          ..drawCircle(Offset(x + 0.3 * math.sin(t * 0.7), 1.6), 0.95, Paint()..color = tinte)
          ..restore();
      }
      c
        ..drawArc(Rect.fromCenter(center: Offset(x, 1.4 + 0.6 * zu), width: 3.8, height: 2.8 * (1 - zu) + 0.4), math.pi, math.pi, false, strich(tinte, 0.45))
        ..drawArc(Rect.fromCenter(center: Offset(x, 2.6), width: 3.4, height: 1.8), 0.3, 2.5, false, strich(schatten, 0.4))
        ..drawCircle(Offset(s * 5.6, 5), 1.7, Paint()..color = const Color(0xFFE07A6A).withValues(alpha: 0.25));
    }
    c
      ..drawPath(Path()..moveTo(-0.5, 1.6)..quadraticBezierTo(-1.6, 4.4, -1.4, 4.8)..quadraticBezierTo(0, 6, 1.4, 4.8), strich(schatten, 0.5))
      ..drawCircle(const Offset(0, 4.5), 1.5, Paint()..color = const Color(0xFFD9404A).withValues(alpha: 0.75 * rot));
    if (mund > 0.05) {
      c.drawOval(Rect.fromCenter(center: const Offset(0, 8), width: 3.2, height: 2.6 * mund), Paint()..color = const Color(0xFF6A2430));
    } else {
      c.drawPath(Path()..moveTo(-2.2, 7.8)..quadraticBezierTo(0, 8.4, 2.2, 7.4), strich(const Color(0xFF9A4A40), 0.55));
    }
    if (stirn != null) {
      c
        ..save()
        ..translate(0, -5.4);
      stirn(c);
      c.restore();
    }
    c.restore();
  }
}
