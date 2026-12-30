import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'leute.dart';
import 'pinsel.dart';

/// Der Fernsehsender auf dem Berg, Januar 1961: Studio, Kulisse, Regie, Flure, und alle, die in jener Nacht im Haus sind.
/// Einheit und Boden wie in `pinsel.dart`.
abstract final class Sender {
  static const rand = 70.0;
  static const stahl = Color(0xFF39454F), nacht = Color(0xFF121A22), glas = Color(0xFFA5D3E9), gelb = Color(0xFFF3BE1A), warm = Color(0xFFFFE2A0), rot = Color(0xFFE2453C), creme = Color(0xFFF7F3E6), tinte = Color(0xFF1B232C), pappe = Color(0xFFB98A54);

  // ------------------------------------------------------------------ Die Leute

  static final thea = Mensch('#D8D1C2', '#f0cfb6', '#7b4a2b', kopf: 'bun', kleid: true);
  static final bruno = Mensch('#8A6536', '#e2b893', '#5a4630', kopf: 'cap', hoch: 1.08);
  static final vera = Mensch('#9B1C3C', '#f3d8c6', '#d9b46a', kleid: true, breit: 0.92);
  static final voss = Mensch('#4A5360', '#e9c5a9', '#6f6a66');
  static final marlies = Mensch('#8EC3DC', '#f2d2bd', '#c9853f', kleid: true, breit: 0.92, hoch: 0.92);
  static final enzo = Mensch('#2F6DA3', '#cf9a6c', '#1f1a17', breit: 0.92);
  static final poldi = Mensch('#3E7352', '#eac3a6', '#dcdcdc', kopf: 'beret', hoch: 0.92);
  static final hedda = Mensch('#D09A2C', '#e8c0a0', '#2a201b', hoch: 1.07);
  static final karl = Mensch('#2F4A6B', '#e0b999', '#6b5a48', breit: 1.14);
  static final knopp = Mensch('#4B5344', '#e2bb9c', '#8d8a86', kopf: 'cap', breit: 1.12);
  static final falk = Mensch('#5B6470', '#ead0bd', '#d9d6d0', kopf: 'cloche', kleid: true, hoch: 0.9);

  /// Lord Ashcombe, wie ihn das Land kennt: Hausjacke, graue Schläfen.
  static final lord = Mensch('#4A2F4E', '#ecd2bf', '#a9a29a', breit: 1.04);

  // ------------------------------------------------------------------ Das Studio

  /// Das dunkle Studio: Vorhang, Gitter unter der Decke, Scheinwerfer, Kabel. [an] sagt, wie hell die Scheinwerfer sind.
  static void studio(Canvas c, Buehne b, double t, {double an = 1, List<double> ziele = const []}) {
    verlauf(c, Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), const [Color(0xFF0F161D), Color(0xFF22303B)]);
    for (var x = -rand; x < b.breit + rand; x += 7) {
      c.drawPath(Path()..moveTo(x, -48)..quadraticBezierTo(x + 3.4, -24, x, 0)..lineTo(x + 3, 0)..quadraticBezierTo(x + 5.6, -24, x + 3, -48)..close(), Paint()..color = const Color(0xFF1B2731));
    }
    c
      ..drawRect(Rect.fromLTRB(-rand, -49.4, b.breit + rand, -48), Paint()..color = stahl)
      ..drawRect(Rect.fromLTRB(-rand, -56, b.breit + rand, -55.2), Paint()..color = stahl);
    for (var x = -rand; x < b.breit + rand; x += 12) {
      c.drawLine(Offset(x, -55.6), Offset(x + 6, -48.6), strich(stahl, 0.4));
    }
    for (final (i, z) in ziele.indexed) {
      final o = Offset(z + (i.isEven ? -9 : 9), -46);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(math.atan2(-(z - o.dx), 40))
        ..drawLine(const Offset(0, -3), const Offset(0, 0), strich(stahl, 0.9))
        ..drawRRect(RRect.fromLTRBR(-2.4, -1, 2.4, 4, const Radius.circular(0.8)), Paint()..color = const Color(0xFF55656F))
        ..drawRect(const Rect.fromLTRB(-2.9, 3.6, 2.9, 4.8), Paint()..color = mische(stahl, warm, an))
        ..restore();
      if (an > 0.02) {
        c.drawPath(
          Path()
            ..moveTo(o.dx - 2, o.dy + 4)
            ..lineTo(o.dx + 2, o.dy + 4)
            ..lineTo(z + 19, 1)
            ..lineTo(z - 19, 1)
            ..close(),
          Paint()..shader = ui.Gradient.linear(Offset(0, o.dy), const Offset(0, 1), [warm.withValues(alpha: 0.2 * an), warm.withValues(alpha: 0.05 * an)]),
        );
      }
    }
    boden(c, b);
  }

  static void boden(Canvas c, Buehne b, {Color oben = const Color(0xFF3A4852), Color unten = const Color(0xFF141C24)}) {
    verlauf(c, Rect.fromLTRB(-rand, 0, b.breit + rand, b.tief + 1), [oben, unten, const Color(0xFF0A1117)], const [0, 0.55, 1]);
  }

  /// Der Salon von Schloss Dover, 62 breit um [x]: Tapete, Pappkamin, gemaltes Fenster. Hinten sieht man die Latten.
  static void salon(Canvas c, double x, double t, {double an = 1}) {
    c
      ..drawLine(Offset(x + 33, 0.6), Offset(x + 29, -34), strich(pappe, 1.2))
      ..drawLine(Offset(x - 33, 0.6), Offset(x - 29, -34), strich(pappe, 1.2))
      ..drawRect(Rect.fromLTRB(x - 30.8, -42.8, x + 30.8, 0.8), Paint()..color = pappe)
      ..drawRect(Rect.fromLTRB(x - 30, -42, x + 30, 0), Paint()..color = mische(const Color(0xFF26343A), const Color(0xFF7E9A80), 0.35 + 0.65 * an));
    for (var i = 0; i < 10; i++) {
      c.drawRect(Rect.fromLTRB(x - 30 + 6.0 * i, -42, x - 27.4 + 6.0 * i, -12), Paint()..color = const Color(0x22FFFFFF));
    }
    c
      ..drawRect(Rect.fromLTRB(x - 30, -12, x + 30, 0), Paint()..color = mische(const Color(0xFF241A16), const Color(0xFF7A5238), 0.35 + 0.65 * an))
      ..drawRect(Rect.fromLTRB(x - 30, -12.8, x + 30, -12), Paint()..color = const Color(0xFF9C7048));
    // Das Fenster ist gemalt, die Klippen auch.
    final f = Rect.fromLTRB(x - 24, -38, x - 10, -17);
    c.drawRect(f.inflate(1.2), Paint()..color = creme);
    verlauf(c, f, const [Color(0xFF2E4A6B), Color(0xFFB9CBD0)]);
    c
      ..drawPath(Path()..moveTo(f.right, -30)..lineTo(f.right - 5, -28)..lineTo(f.right - 8, -20)..lineTo(f.right - 9, -17)..lineTo(f.right, -17)..close(), Paint()..color = creme)
      ..drawLine(Offset(f.center.dx, f.top), Offset(f.center.dx, f.bottom), strich(creme, 0.7))
      ..drawLine(Offset(f.left, f.center.dy), Offset(f.right, f.center.dy), strich(creme, 0.7));
    kamin(c, x + 15, t, an: an);
  }

  /// Der Kamin aus Pappe mit einem Feuer aus Seidenpapier, von unten beleuchtet.
  static void kamin(Canvas c, double x, double t, {double an = 1}) {
    c
      ..drawRect(Rect.fromLTRB(x - 9.4, -20, x + 9.4, 0.4), Paint()..color = mische(const Color(0xFF4A4640), const Color(0xFFD9CDB4), 0.3 + 0.7 * an))
      ..drawRect(Rect.fromLTRB(x - 11, -22, x + 11, -19.6), Paint()..color = mische(const Color(0xFF55504A), creme, 0.3 + 0.7 * an))
      ..drawRRect(RRect.fromLTRBAndCorners(x - 5.8, -14.6, x + 5.8, 0.4, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), Paint()..color = const Color(0xFF1C1512));
    for (var i = 0; i < 5; i++) {
      final fx = x - 4 + 2.0 * i, h = 5.4 + 2.6 * math.sin(t * 5 + i * 2) + (i == 2 ? 3 : 0);
      c.drawPath(Path()..moveTo(fx - 1.5, 0)..quadraticBezierTo(fx - 1.4, -h * 0.6, fx + 0.6 * math.sin(t * 6 + i), -h)..quadraticBezierTo(fx + 1.4, -h * 0.6, fx + 1.5, 0)..close(), Paint()..color = i.isEven ? const Color(0xFFF59B3A) : const Color(0xFFFFD06A));
    }
    schein(c, Offset(x, -4), 13, const Color(0xFFFF9A40), 0.5 * an);
    // Ein Riss in der Pappe, mit Klebeband geflickt.
    c
      ..drawLine(Offset(x + 7.4, -17), Offset(x + 8.4, -9), strich(const Color(0xFF8A7F6A), 0.35))
      ..drawRect(Rect.fromLTRB(x + 6.4, -14.6, x + 9.4, -13), Paint()..color = const Color(0x99F7F3E6));
  }

  /// Der Ohrensessel, der Boden liegt bei [y]. Schaut nach rechts.
  static void ohrensessel(Canvas c, double x, {bool links = false, double y = 1.6, double licht = 1, void Function(Canvas c)? darin}) {
    final f = mische(const Color(0xFF2A1A18), const Color(0xFF8E4438), licht), tief = mische(const Color(0xFF1C1210), const Color(0xFF6A3028), licht);
    c
      ..save()
      ..translate(x, y)
      ..scale(links ? -1 : 1, 1)
      ..drawOval(const Rect.fromLTRB(-10, -1, 10, 1.2), Paint()..color = const Color(0x66000000))
      ..drawRect(const Rect.fromLTRB(-7.6, -3, -6, 0), Paint()..color = const Color(0xFF3A241A))
      ..drawRect(const Rect.fromLTRB(5.4, -3, 7, 0), Paint()..color = const Color(0xFF3A241A))
      ..drawPath(Path()..moveTo(-8.4, -3)..lineTo(-10, -24)..quadraticBezierTo(-9.4, -28, -5, -27)..lineTo(-3.4, -8)..lineTo(-3.4, -3)..close(), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(-8.4, -9, 7.6, -2.6, const Radius.circular(1.6)), Paint()..color = tief);
    darin?.call(c);
    c
      ..drawPath(Path()..moveTo(-9.6, -25)..quadraticBezierTo(-6, -28.4, -2.4, -25.4)..quadraticBezierTo(-0.6, -21, -4.4, -17)..lineTo(-8.6, -16)..close(), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(-7.6, -13.4, 7.4, -9.4, const Radius.circular(2)), Paint()..color = f)
      ..drawRRect(RRect.fromLTRBR(4.4, -12.4, 7.8, -2.4, const Radius.circular(1.2)), Paint()..color = f)
      ..drawPath(Path()..moveTo(-7.4, -10)..lineTo(4.6, -10)..lineTo(4.6, -2.8)..lineTo(-7.4, -2.8)..close(), Paint()..color = f)
      ..drawLine(const Offset(-7, -9.6), const Offset(4.6, -9.6), strich(tief, 0.5))
      ..restore();
  }

  /// Eine Studiokamera auf dem Fahrstativ, die Mitte in [x], schaut nach rechts.
  static void kamera(Canvas c, double x, double t, {bool rotlicht = true, bool links = false, double g = 1}) {
    c
      ..save()
      ..translate(x, 2.4)
      ..scale(links ? -g : g, g)
      ..drawOval(const Rect.fromLTRB(-9, -1, 9, 1.2), Paint()..color = const Color(0x66000000))
      ..drawPath(Path()..moveTo(-6, -1)..lineTo(-1.4, -12)..lineTo(1.4, -12)..lineTo(6, -1)..close(), Paint()..color = const Color(0xFF39454F))
      ..drawCircle(const Offset(-6, -0.8), 1.2, Paint()..color = const Color(0xFF0E1419))
      ..drawCircle(const Offset(6, -0.8), 1.2, Paint()..color = const Color(0xFF0E1419))
      ..drawRRect(RRect.fromLTRBR(-8.4, -22, 6.6, -12, const Radius.circular(1.4)), Paint()..color = const Color(0xFF7C8E99))
      ..drawRRect(RRect.fromLTRBR(-8.4, -22, 6.6, -19.6, const Radius.circular(1.2)), Paint()..color = const Color(0xFF93A5B0))
      ..drawRect(const Rect.fromLTRB(6.6, -20, 8, -14), Paint()..color = const Color(0xFF4A5862))
      ..drawRRect(RRect.fromLTRBR(8, -19, 12.4, -15.2, const Radius.circular(0.6)), Paint()..color = const Color(0xFF2B343C))
      ..drawRect(const Rect.fromLTRB(11.6, -18.4, 12.6, -15.8), Paint()..color = glas)
      ..drawRRect(RRect.fromLTRBR(-12, -20, -8.4, -14.6, const Radius.circular(0.8)), Paint()..color = const Color(0xFF2B343C))
      ..drawLine(const Offset(-8, -12), const Offset(-13, -9), strich(const Color(0xFF39454F), 0.9))
      ..drawCircle(const Offset(-2, -23), 1.1, Paint()..color = rotlicht ? rot : const Color(0xFF5A2A28));
    if (rotlicht) schein(c, const Offset(-2, -23), 7, rot, 0.6 + 0.1 * math.sin(t * 3));
    c.restore();
  }

  /// Das rote Schild über der Tür: Es wird gesendet.
  static void rotlicht(Canvas c, Offset o, double an, double t) {
    schein(c, o, 15, rot, 0.6 * an);
    c
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 12, height: 5), const Radius.circular(1)), Paint()..color = const Color(0xFF2B343C))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 10.8, height: 3.8), const Radius.circular(0.7)), Paint()..color = mische(const Color(0xFF4A2422), rot, an))
      ..drawCircle(o, 1, Paint()..color = creme.withValues(alpha: 0.4 + 0.6 * an));
  }

  // ------------------------------------------------------------------ Das Haus

  /// Ein Flur im Sender: unten Ölfarbe, oben Putz, Kugellampen an der Decke. [m] ist die Mitte zwischen zwei Lampen.
  static void flur(Canvas c, Buehne b, double m, {double an = 1}) {
    c
      ..drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = mische(const Color(0xFF1E2A33), const Color(0xFFCFDCDC), an))
      ..drawRect(Rect.fromLTRB(-rand, -22, b.breit + rand, 1), Paint()..color = mische(const Color(0xFF16262C), const Color(0xFF6FA0A2), an))
      ..drawRect(Rect.fromLTRB(-rand, -22.6, b.breit + rand, -21.6), Paint()..color = mische(const Color(0xFF223138), const Color(0xFF3F6A70), an))
      ..drawRect(Rect.fromLTRB(-rand, -1.6, b.breit + rand, 0.4), Paint()..color = const Color(0xFF24343C));
    for (var x = m % 40 - 60; x < b.breit + rand; x += 40) {
      schein(c, Offset(x + 20, -47), 24, warm, 0.5 * an);
      c
        ..drawLine(Offset(x + 20, -b.hoch - 1), Offset(x + 20, -50), strich(stahl, 0.6))
        ..drawCircle(Offset(x + 20, -47), 3.6, Paint()..color = mische(const Color(0xFF55626A), const Color(0xFFFFF6DC), an));
    }
    boden(c, b, oben: mische(const Color(0xFF1C262C), const Color(0xFF8E9A92), an), unten: mische(const Color(0xFF10171C), const Color(0xFF3F4C4E), an));
    for (var x = m % 9 - 9 - rand; x < b.breit + rand; x += 9) {
      c.drawLine(Offset(x, 0.4), Offset(x - 5, b.tief), strich(const Color(0x18000000), 0.4));
    }
  }

  /// Eine Tür im Flur, 15 breit, die Mitte unten in [x]. [auf] öffnet sie nach innen, dahinter liegt [dahinter].
  static void tuer(Canvas c, double x, {double auf = 0, String? schild, double an = 1, double spalt = 0, Color farbe = const Color(0xFFD9C79A), void Function(Canvas c, Rect r)? dahinter}) {
    final r = Rect.fromLTRB(x - 7.4, -33, x + 7.4, 0);
    c.drawRect(r.inflate(1.4).intersect(Rect.fromLTRB(x - 20, -40, x + 20, 0.4)), Paint()..color = mische(const Color(0xFF2A3A42), const Color(0xFF3F6A70), an));
    if (auf > 0) {
      c.drawRect(r, Paint()..color = const Color(0xFF10171C));
      if (dahinter != null) {
        c
          ..save()
          ..clipRect(r);
        dahinter(c, r);
        c.restore();
      }
    }
    final w = 14.8 * (1 - 0.82 * auf), f = mische(const Color(0xFF3A3A34), farbe, an);
    c
      ..drawPath(Path()..moveTo(r.left, r.top)..lineTo(r.left + w, r.top + 1.6 * auf)..lineTo(r.left + w, 0 + 1.2 * auf)..lineTo(r.left, 0)..close(), Paint()..color = mische(f, Colors.black, 0.25 * auf))
      ..drawRRect(RRect.fromLTRBR(r.left + w * 0.18, -28, r.left + w * 0.82, -17, const Radius.circular(0.6)), Paint()..color = mische(const Color(0xFF26363E), const Color(0xFFBFDCE4), an))
      ..drawCircle(Offset(r.left + w * 0.88, -14.6), 0.8, Paint()..color = const Color(0xFFC9CED6));
    if (schild != null && auf < 0.4) {
      c.drawRect(Rect.fromCenter(center: Offset(x, -13), width: 9.6, height: 3.4), Paint()..color = creme.withValues(alpha: 0.9));
      schreibe(c, schild, Offset(x, -13), gross: 2.1, farbe: tinte);
    }
    if (spalt > 0) {
      c
        ..drawRect(Rect.fromLTRB(r.left, -0.8, r.right, 0.2), Paint()..color = warm.withValues(alpha: spalt))
        ..drawPath(Path()..moveTo(r.left, 0.4)..lineTo(r.right, 0.4)..lineTo(r.right + 5, 7)..lineTo(r.left - 5, 7)..close(), Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 7), [warm.withValues(alpha: 0.4 * spalt), warm.withValues(alpha: 0)]));
    }
  }

  // ------------------------------------------------------------------ Bildschirme

  /// Ein Fernseher von vorn um [r]. Das Bild darin ist schwarzweiß, wie es sich gehört.
  static void fernseher(Canvas c, Rect r, void Function(Canvas c) bild, {double t = 0, bool gehaeuse = true}) {
    if (gehaeuse) {
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left - 4, r.top - 4, r.right + 13, r.bottom + 5), const Radius.circular(3)), Paint()..color = const Color(0xFF6E442A))
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left - 2.4, r.top - 2.4, r.right + 11.4, r.bottom + 3.4), const Radius.circular(2)), Paint()..color = const Color(0xFFD9CDB4));
      for (var i = 0; i < 2; i++) {
        c
          ..drawCircle(Offset(r.right + 6.4, r.top + 5 + 7.0 * i), 2.4, Paint()..color = const Color(0xFF3A2A20))
          ..drawLine(Offset(r.right + 6.4, r.top + 5 + 7.0 * i), Offset(r.right + 7.6, r.top + 3.4 + 7.0 * i), strich(gelb, 0.5));
      }
      for (var y = r.top + 18; y < r.bottom; y += 1.8) {
        c.drawLine(Offset(r.right + 3.4, y), Offset(r.right + 9.6, y), strich(const Color(0xFF8A7A5E), 0.7));
      }
    }
    final rr = RRect.fromRectAndRadius(r, Radius.elliptical(r.width * 0.12, r.height * 0.14));
    c
      ..drawRRect(rr.inflate(0.8), Paint()..color = const Color(0xFF10171C))
      ..save()
      ..clipRRect(rr)
      ..saveLayer(
        r,
        Paint()
          ..colorFilter = const ColorFilter.matrix([
            0.30, 0.55, 0.12, 0, 6, //
            0.31, 0.57, 0.13, 0, 12, //
            0.33, 0.60, 0.14, 0, 18, //
            0, 0, 0, 1, 0,
          ]),
      );
    bild(c);
    c.restore();
    for (var y = r.top; y < r.bottom; y += 1.5) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), strich(const Color(0x16000000), 0.5));
    }
    final band = r.top + (t * 9) % (r.height + 16) - 8;
    c
      ..drawRect(Rect.fromLTRB(r.left, band, r.right, band + 6), Paint()..color = const Color(0x10FFFFFF))
      ..drawPath(Path()..moveTo(r.left + 2, r.top + 2)..lineTo(r.left + r.width * 0.42, r.top)..lineTo(r.left + r.width * 0.2, r.bottom)..lineTo(r.left, r.bottom)..close(), Paint()..color = const Color(0x12FFFFFF))
      ..restore();
  }

  /// Das Testbild: Kreis, Balken, Karos.
  static void testbild(Canvas c, Rect r) {
    const grau = [Color(0xFFF2F2F2), Color(0xFFC6C6C6), Color(0xFF9A9A9A), Color(0xFF6E6E6E), Color(0xFF444444), Color(0xFF1C1C1C)];
    c.drawRect(r, Paint()..color = const Color(0xFF8A8A8A));
    for (var i = 1; i < 10; i++) {
      c
        ..drawLine(Offset(r.left + r.width * i / 10, r.top), Offset(r.left + r.width * i / 10, r.bottom), strich(const Color(0xFFDADADA), 0.35))
        ..drawLine(Offset(r.left, r.top + r.height * i / 10), Offset(r.right, r.top + r.height * i / 10), strich(const Color(0xFFDADADA), 0.35));
    }
    final rad = r.height * 0.42;
    c
      ..drawCircle(r.center, rad, Paint()..color = const Color(0xFFBDBDBD))
      ..save()
      ..clipPath(Path()..addOval(Rect.fromCircle(center: r.center, radius: rad)));
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(r.center.dx - rad + rad / 3 * i, r.center.dy - rad * 0.35, rad / 3 + 0.1, rad * 0.7), Paint()..color = grau[i]);
    }
    for (var i = 0; i < 16; i++) {
      c.drawRect(Rect.fromLTWH(r.center.dx - rad + rad / 8 * i, r.center.dy + rad * 0.45, rad / 16, rad * 0.4), Paint()..color = const Color(0xFF202020));
    }
    c
      ..restore()
      ..drawCircle(r.center, rad, strich(const Color(0xFFF2F2F2), 0.7));
  }

  /// Die Bildwand der Regie um [m]: zwei Reihen Schirme und das Pult davor. [bild] malt Schirm i.
  static void regie(Canvas c, Buehne b, double m, double t, void Function(Canvas c, int i, Rect r) bild) {
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = const Color(0xFF1A242D));
    boden(c, b, oben: const Color(0xFF2B3740));
    c.drawRRect(RRect.fromLTRBR(m - 37, -47, m + 37, -12, const Radius.circular(1.6)), Paint()..color = const Color(0xFF2B3740));
    schein(c, Offset(m, -30), 42, glas, 0.3);
    for (var i = 0; i < 6; i++) {
      final r = Rect.fromLTWH(m - 34 + 23.4 * (i % 3), -45 + 16.4 * (i ~/ 3), 20.6, 14.4);
      fernseher(c, r, (c) => bild(c, i, r), t: t + i, gehaeuse: false);
    }
  }

  static void pult(Canvas c, double m, double t) {
    c
      ..drawPath(Path()..moveTo(m - 34, -10.4)..lineTo(m + 34, -10.4)..lineTo(m + 37, -6)..lineTo(m + 37, 2.4)..lineTo(m - 37, 2.4)..lineTo(m - 37, -6)..close(), Paint()..color = const Color(0xFF55656F))
      ..drawPath(Path()..moveTo(m - 34, -10.4)..lineTo(m + 34, -10.4)..lineTo(m + 37, -6)..lineTo(m - 37, -6)..close(), Paint()..color = const Color(0xFF7C8E99));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(m - 31 + 2.5 * i, i.isEven ? -8.8 : -7.4), 0.6, Paint()..color = [rot, gelb, const Color(0xFF7FD6CF), creme][i % 4].withValues(alpha: math.sin(t * 2 + i * 1.7) > -0.2 ? 1 : 0.35));
    }
  }
}
