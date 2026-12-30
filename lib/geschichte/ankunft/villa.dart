import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'leute.dart';
import 'pinsel.dart';

/// Herrenhaus Ravensmoor von innen, für die Anfänge der Kapitel 2 bis 9. Maße wie überall: Ein Mensch ist 26 hoch, der
/// Boden liegt bei null. [hell] reicht von 0 (Nacht, eine Lampe) bis 1 (Morgen nach dem Gewitter).
abstract final class Villa {
  static const rand = 70.0;
  static const messing = Color(0xFFD7AE5C), licht = Color(0xFFFFD98C), papier = Color(0xFFF3EAD3), tinte = Color(0xFF2B2430);
  static const _eiche = Color(0xFF6E4630), _tief = Color(0xFF15121A);

  // ------------------------------------------------------------------ Die Leute im Haus

  static final constance = Mensch('#24161F', '#f0d2bd', '#e3c06a', kopf: 'bun', kleid: true, breit: 0.94);
  static final constanceNachts = Mensch('#9A6A86', '#f0d2bd', '#e3c06a', kleid: true, breit: 0.94);
  static final julian = Mensch('#7A2E3A', '#e6bfa3', '#2e1d12', breit: 0.94);
  static final pell = Mensch('#24242F', '#d9b08c', '#9c9c9c', breit: 0.94, hoch: 1.08);
  static final marsh = Mensch('#4C5B65', '#e9c6a8', '#7a3b1f', kopf: 'bun', kleid: true);
  static final silas = Mensch('#4B5A2E', '#c99a74', '#d8d8d0', kopf: 'cap', breit: 1.14, hoch: 0.98);
  static final silasOhneKappe = Mensch('#4B5A2E', '#c99a74', '#d8d8d0', breit: 1.14, hoch: 0.98);
  static final hobbs = Mensch('#A0673A', '#e6c0a0', '#8a8a8a', kopf: 'bun', kleid: true, breit: 1.16, hoch: 0.94);
  static final tilly = Mensch('#9BB0C4', '#f2d6c0', '#b5651d', kopf: 'bun', kleid: true, breit: 0.88, hoch: 0.88);
  static final crane = Mensch('#8A7A3B', '#e0c0a0', '#5a4a3a', kopf: 'top');
  static final edmund = Mensch('#5A2A32', '#e0bfa4', '#c4c4c4', breit: 1.1);
  static final pim = Mensch('#2F3B52', '#eac3a6', '#b07a45', kopf: 'cap', breit: 0.9);

  static Color _ton(Color nacht, Color tag, double hell) => mische(nacht, tag, hell);

  /// Wie [buehne], nur [g]-mal so weit weg oder so nah, der Boden bleibt stehen. Danach ist die Seite wieder ab null.
  static Buehne naeher(Canvas c, Buehne b, double g) {
    c.scale(g);
    return (e: b.e * g, y0: b.y0, breit: b.breit / g, hoch: b.hoch / g, tief: b.tief / g);
  }

  // ------------------------------------------------------------------ Räume

  /// Wand, Täfelung und Dielen. [ton] ist die Tapete: Halle grün, Salon beerenrot, Bibliothek braun.
  static void raum(Canvas c, Buehne b, double m, {double hell = 0, Color ton = const Color(0xFF3E6A5E), double taefel = 17}) {
    final oben = _ton(mische(ton, _tief, 0.62), mische(ton, Colors.white, 0.3), hell), muster = mische(oben, hell > 0.5 ? Colors.black : Colors.white, 0.06);
    c.drawRect(Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, 1), Paint()..color = oben);
    // Tapete: Rauten mit einem Punkt darin.
    final p = strich(muster, 0.45), punkt = Paint()..color = muster;
    for (var y = -taefel - 6; y > -b.hoch - 8; y -= 12) {
      for (var x = m % 12 - 12 - rand; x < b.breit + rand; x += 12) {
        c
          ..drawPath(Path()..moveTo(x, y - 6)..lineTo(x + 6, y)..lineTo(x, y + 6)..lineTo(x - 6, y)..close(), p)
          ..drawCircle(Offset(x, y), 0.8, punkt);
      }
    }
    final holz = _ton(const Color(0xFF3A2720), const Color(0xFF9A6545), hell), fuge = mische(holz, Colors.black, 0.28);
    c
      ..drawRect(Rect.fromLTRB(-rand, -taefel, b.breit + rand, 1), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(-rand, -taefel - 1.2, b.breit + rand, -taefel + 0.4), Paint()..color = mische(holz, Colors.white, 0.14));
    for (var x = m % 13 - 13 - rand; x < b.breit + rand; x += 13) {
      c.drawRect(Rect.fromLTRB(x + 1.4, -taefel + 2.6, x + 11.6, -2.6), strich(fuge, 0.5));
    }
    c.drawRect(Rect.fromLTRB(-rand, -1.6, b.breit + rand, 0.4), Paint()..color = fuge);
    boden(c, b, hell: hell);
  }

  static void boden(Canvas c, Buehne b, {double hell = 0, Color? teppich, double von = 0, double bis = 0}) {
    verlauf(c, Rect.fromLTRB(-rand, 0.4, b.breit + rand, b.tief + 1), [_ton(const Color(0xFF33241F), const Color(0xFFA87850), hell), _ton(const Color(0xFF1C1416), const Color(0xFF5E4030), hell), const Color(0xFF120E12)], const [0, 0.4, 1]);
    for (final y in const [2.4, 5.2, 9.0]) {
      c.drawLine(Offset(-rand, y), Offset(b.breit + rand, y), strich(const Color(0x26000000), 0.25));
    }
    if (teppich != null) teppichlaeufer(c, von, bis, teppich, hell: hell);
  }

  /// Ein Läufer auf dem Boden, von der Seite gesehen.
  static void teppichlaeufer(Canvas c, double von, double bis, Color f, {double hell = 0}) {
    final t = _ton(mische(f, _tief, 0.55), f, hell);
    c
      ..drawPath(Path()..moveTo(von, 0.8)..lineTo(bis, 0.8)..lineTo(bis + 3, 5)..lineTo(von - 3, 5)..close(), Paint()..color = t)
      ..drawPath(Path()..moveTo(von + 1.4, 1.6)..lineTo(bis - 1.4, 1.6)..lineTo(bis + 0.8, 4.2)..lineTo(von - 0.8, 4.2)..close(), strich(_ton(const Color(0xFF6B5636), messing, hell), 0.35));
  }

  // ------------------------------------------------------------------ Einrichtung

  /// Ein Bild der Ahnen im Goldrahmen, Mitte in [o]. [wer] wählt das Gesicht.
  static void ahne(Canvas c, Offset o, int wer, {double hell = 0, double g = 1}) {
    final gold = _ton(const Color(0xFF6E5630), messing, hell), grund = _ton(const Color(0xFF1C191E), const Color(0xFF4A3F38), hell), f = _ton(const Color(0xFF57494A), const Color(0xFFC9A78C), hell), rock = _ton(const Color(0xFF2A2028), const Color(0xFF6B2F38), hell);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRect(const Rect.fromLTRB(-5.6, -7.6, 5.6, 7.6), Paint()..color = gold)
      ..drawRect(const Rect.fromLTRB(-4.4, -6.4, 4.4, 6.4), Paint()..color = grund)
      ..drawPath(Path()..moveTo(-4.2, 6.4)..quadraticBezierTo(-3.8, 1.4, 0, 1.2)..quadraticBezierTo(3.8, 1.4, 4.2, 6.4)..close(), Paint()..color = rock)
      ..drawOval(const Rect.fromLTRB(-1.9, -3.6, 1.9, 1.6), Paint()..color = f);
    final haar = Paint()..color = mische(grund, Colors.white, 0.35);
    switch (wer % 3) {
      case 0:
        c.drawPath(Path()..moveTo(-1.9, 0)..quadraticBezierTo(0, 4.6, 1.9, 0)..quadraticBezierTo(0, 1.6, -1.9, 0)..close(), haar);
      case 1:
        c.drawArc(const Rect.fromLTRB(-2.6, -5, 2.6, 0), math.pi, math.pi, true, haar);
      default:
        c.drawRect(const Rect.fromLTRB(-2, -5.2, 2, -2.6), Paint()..color = const Color(0xFF141118));
    }
    c.restore();
  }

  /// Die Standuhr, steht in [o]. [stunde] als Kommazahl; [pendel] -1 bis 1.
  static void standuhr(Canvas c, Offset o, double stunde, {double pendel = 0, double hell = 0}) {
    final h = _ton(const Color(0xFF2E1D1A), const Color(0xFF7E4E34), hell), k = mische(h, Colors.white, 0.12), blatt = _ton(const Color(0xFFA59A80), const Color(0xFFF7EFDA), hell);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawRect(const Rect.fromLTRB(-6.4, -9, 6.4, 0.6), Paint()..color = h)
      ..drawRect(const Rect.fromLTRB(-4.8, -34, 4.8, -9), Paint()..color = h)
      ..drawRect(const Rect.fromLTRB(-6.6, -47, 6.6, -33), Paint()..color = k)
      ..drawPath(Path()..moveTo(-7.4, -46.6)..quadraticBezierTo(0, -54, 7.4, -46.6)..close(), Paint()..color = h)
      ..drawCircle(const Offset(0, -51.4), 1.1, Paint()..color = _ton(const Color(0xFF7A6034), messing, hell))
      ..drawRect(const Rect.fromLTRB(-3.4, -31.4, 3.4, -11), Paint()..color = const Color(0xFF17121A));
    final w = pendel * 0.16, unten = Offset(math.sin(w) * 15, -30 + math.cos(w) * 15);
    c
      ..drawLine(const Offset(0, -31), unten, strich(_ton(const Color(0xFF7A6034), messing, hell), 0.4))
      ..drawCircle(unten, 1.9, Paint()..color = _ton(const Color(0xFFA07C40), messing, hell))
      ..drawCircle(const Offset(0, -40), 5.2, Paint()..color = blatt)
      ..drawCircle(const Offset(0, -40), 5.2, strich(_ton(const Color(0xFF7A6034), messing, hell), 0.6));
    for (var i = 0; i < 12; i++) {
      final r = i * math.pi / 6, d = Offset(math.sin(r), -math.cos(r));
      c.drawLine(const Offset(0, -40) + d * 4.6, const Offset(0, -40) + d * 3.9, strich(tinte, i % 3 == 0 ? 0.5 : 0.25));
    }
    final klein = stunde / 12 * 2 * math.pi, gross = stunde * 2 * math.pi;
    c
      ..drawLine(const Offset(0, -40), const Offset(0, -40) + Offset(math.sin(klein), -math.cos(klein)) * 2.6, strich(tinte, 0.7))
      ..drawLine(const Offset(0, -40), const Offset(0, -40) + Offset(math.sin(gross), -math.cos(gross)) * 4, strich(tinte, 0.45))
      ..restore();
  }

  /// Eine Eichentür mit zwei Füllungen, die Mitte unten in [o]. [auf] 0 bis 1 schwingt sie nach innen, [drin] malt, was man
  /// dahinter sieht (auf die Öffnung geschnitten), sonst ist es dunkel.
  static void tuer(Canvas c, Offset o, {double auf = 0, double hell = 0, bool rechts = false, double breit = 16, double schein = 0, void Function(Canvas c, Rect r)? drin}) {
    final r = Rect.fromLTRB(o.dx - breit / 2, o.dy - 35, o.dx + breit / 2, o.dy), holz = _ton(const Color(0xFF452C24), const Color(0xFF8E5B3E), hell), rahmen = mische(holz, Colors.black, 0.3);
    c
      ..drawRect(r.inflate(1.8), Paint()..color = rahmen)
      ..drawRect(Rect.fromLTRB(r.left - 3, r.top - 3.4, r.right + 3, r.top - 1.4), Paint()..color = mische(holz, Colors.white, 0.1))
      ..drawRect(r, Paint()..color = const Color(0xFF100D13));
    if (auf > 0 && drin != null) {
      c
        ..save()
        ..clipRect(r);
      drin(c, r);
      c.restore();
    }
    // Licht, das unter der Tür durchkommt.
    if (schein > 0.01) {
      c.drawRect(Rect.fromLTRB(r.left + 0.6, r.bottom - 0.8, r.right - 0.6, r.bottom + 0.2), Paint()..color = licht.withValues(alpha: schein));
      c.drawPath(Path()..moveTo(r.left, r.bottom + 0.4)..lineTo(r.right, r.bottom + 0.4)..lineTo(r.right + 5, r.bottom + 6)..lineTo(r.left - 5, r.bottom + 6)..close(), Paint()..shader = ui.Gradient.linear(Offset(0, r.bottom), Offset(0, r.bottom + 6), [licht.withValues(alpha: 0.36 * schein), licht.withValues(alpha: 0)]));
    }
    final w = math.max(0.08, 1 - 0.86 * auf);
    c
      ..save()
      ..translate(rechts ? r.right : r.left, r.top)
      ..scale(rechts ? -w : w, 1)
      ..drawRect(Rect.fromLTWH(0, 0, breit, 35 - (schein > 0.01 ? 0.8 : 0)), Paint()..color = mische(holz, Colors.black, 0.3 * auf));
    for (final (y, h) in const [(2.6, 13.0), (19.0, 13.0)]) {
      c
        ..drawRect(Rect.fromLTWH(2.2, y, breit - 4.4, h), Paint()..color = mische(holz, Colors.black, 0.12 + 0.3 * auf))
        ..drawRect(Rect.fromLTWH(2.2, y, breit - 4.4, h), strich(rahmen, 0.4));
    }
    c
      ..drawCircle(Offset(breit - 1.4, 18), 0.9, Paint()..color = _ton(const Color(0xFF9A7A44), messing, hell))
      ..restore();
  }

  /// Ein hohes Schiebefenster. [auf] 0 bis 1 schiebt die untere Hälfte hoch. [draussen] malt den Blick.
  static void fenster(Canvas c, Rect r, void Function(Canvas c, Rect r) draussen, {double auf = 0, double hell = 1, Color vorhang = const Color(0xFF8A3040)}) {
    final weiss = _ton(const Color(0xFF6E6660), const Color(0xFFF2E9D6), hell), h = r.height / 2;
    c
      ..drawRect(r.inflate(1.6), Paint()..color = weiss)
      ..save()
      ..clipRect(r);
    draussen(c, r);
    c.restore();
    void fluegel(double y, bool vorn) {
      final f = Rect.fromLTWH(r.left, y, r.width, h);
      if (!vorn || auf < 1) c.drawRect(f, Paint()..color = Colors.white.withValues(alpha: 0.05));
      c
        ..drawRect(f.deflate(0.5), strich(weiss, 1))
        ..drawLine(Offset(r.center.dx, y), Offset(r.center.dx, y + h), strich(weiss, 0.6));
    }

    fluegel(r.top, false);
    fluegel(r.top + h * (1 - 0.92 * auf), true);
    c.drawRect(Rect.fromLTRB(r.left - 3, r.bottom + 1, r.right + 3, r.bottom + 2.8), Paint()..color = weiss);
    final v = _ton(mische(vorhang, _tief, 0.5), vorhang, hell);
    for (final s in const [-1.0, 1.0]) {
      final x = s < 0 ? r.left - 4 : r.right + 4;
      c.drawPath(
        Path()
          ..moveTo(x - s * 5, r.top - 4)
          ..lineTo(x + s * 2.4, r.top - 4)
          ..lineTo(x + s * 2.8, r.bottom + 9)
          ..lineTo(x - s * 1.4, r.bottom + 9)
          ..quadraticBezierTo(x + s * 0.6, r.center.dy + 4, x - s * 5, r.top - 4)
          ..close(),
        Paint()..color = v,
      );
    }
    c.drawRect(Rect.fromLTRB(r.left - 8, r.top - 5.6, r.right + 8, r.top - 3.6), Paint()..color = _ton(const Color(0xFF5A4628), messing, hell));
  }

  /// Der Kamin mit seinem Sims, Mitte unten in [o]. [glut] 0 bis 1.
  static void kamin(Canvas c, Offset o, double glut, double zeit, {double hell = 0, double g = 1}) {
    final stein = _ton(const Color(0xFF4A4348), const Color(0xFFCFC4B2), hell), dunkel = mische(stein, Colors.black, 0.25);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRect(const Rect.fromLTRB(-15, -26, 15, 0.6), Paint()..color = stein)
      ..drawRect(const Rect.fromLTRB(-17, -28.4, 17, -25.4), Paint()..color = mische(stein, Colors.white, 0.12))
      ..drawRect(const Rect.fromLTRB(-13.4, -24, -11, 0), Paint()..color = dunkel)
      ..drawRect(const Rect.fromLTRB(11, -24, 13.4, 0), Paint()..color = dunkel)
      ..drawPath(Path()..moveTo(-9.6, 0.6)..lineTo(-9.6, -15)..quadraticBezierTo(0, -21.4, 9.6, -15)..lineTo(9.6, 0.6)..close(), Paint()..color = const Color(0xFF120D10));
    if (glut > 0.02) {
      schein(c, const Offset(0, -3), 11 + 5 * glut, const Color(0xFFFF8A3A), 0.6 * glut);
      for (var i = 0; i < 5; i++) {
        final x = -4.8 + i * 2.4, h = (3 + 5.5 * wuerfel(i)) * glut * (0.8 + 0.2 * math.sin(zeit * (6 + i) + i * 2)), s = math.sin(zeit * 4 + i) * 0.8;
        c.drawPath(Path()..moveTo(x - 1.5, -1.6)..quadraticBezierTo(x - 1.6 + s, -1.6 - h * 0.6, x + s, -1.6 - h)..quadraticBezierTo(x + 1.7 + s, -1.6 - h * 0.5, x + 1.5, -1.6)..close(), Paint()..color = i.isEven ? const Color(0xFFFF9A3C) : const Color(0xFFFFCF6A));
      }
    }
    for (final (x, w) in const [(-4.0, 0.12), (1.4, -0.16)]) {
      c
        ..save()
        ..translate(x, -1.2)
        ..rotate(w)
        ..drawRRect(RRect.fromLTRBR(-3.8, -1, 4.6, 1, const Radius.circular(0.9)), Paint()..color = mische(const Color(0xFF2A1E1A), const Color(0xFFB2502A), glut * 0.6))
        ..restore();
    }
    c.restore();
  }

  /// Die große Treppe: [n] Stufen, je fünf breit und drei hoch, unten in [x]. Nach rechts hinauf, mit [links] nach links.
  static void treppe(Canvas c, double x, int n, {double hell = 0, bool links = false, Color laeufer = const Color(0xFF8A2F3A)}) {
    final holz = _ton(const Color(0xFF4A3129), const Color(0xFFA9724C), hell), kante = mische(holz, Colors.black, 0.35), rot = _ton(mische(laeufer, _tief, 0.45), laeufer, hell);
    c
      ..save()
      ..translate(x, 0)
      ..scale(links ? -1 : 1, 1);
    final p = Path()..moveTo(0, 1);
    for (var i = 0; i < n; i++) {
      p
        ..lineTo(i * 5, -3.0 * (i + 1))
        ..lineTo((i + 1) * 5, -3.0 * (i + 1));
    }
    c.drawPath(p..lineTo(n * 5, 1)..close(), Paint()..color = holz);
    for (var i = 0; i < n; i++) {
      c
        ..drawRect(Rect.fromLTRB(i * 5 - 0.5, -3.0 * (i + 1) - 0.1, (i + 1) * 5, -3.0 * (i + 1) + 0.6), Paint()..color = rot)
        ..drawRect(Rect.fromLTRB(i * 5.0, -3.0 * (i + 1) + 0.6, i * 5 + 0.5, -3.0 * i), Paint()..color = kante);
    }
    c.restore();
  }

  /// Das Geländer davor, wird nach den Leuten gemalt, die auf der Treppe stehen.
  static void gelaender(Canvas c, double x, int n, {double hell = 0, bool links = false}) {
    final holz = _ton(const Color(0xFF3A241E), const Color(0xFF7E4E34), hell);
    c
      ..save()
      ..translate(x, 0)
      ..scale(links ? -1 : 1, 1);
    for (var i = 0; i < n; i++) {
      final o = Offset(i * 5 + 2.5, -3.0 * (i + 1) + 2.6);
      c
        ..drawLine(o, o + const Offset(0, -9.6), strich(holz, 0.7))
        ..drawCircle(o + const Offset(0, -5), 0.9, Paint()..color = holz);
    }
    c
      ..drawLine(const Offset(1, -9.4), Offset(n * 5 + 2.5, -3.0 * n - 10.6), strich(mische(holz, Colors.white, 0.1), 1.3))
      ..drawRect(const Rect.fromLTRB(-1.6, -13, 1.6, 1), Paint()..color = holz)
      ..drawCircle(const Offset(0, -14.2), 1.9, Paint()..color = mische(holz, Colors.white, 0.14))
      ..restore();
  }

  /// Eine Petroleumlampe, der Griff im Nullpunkt.
  static void lampe(Canvas c, {double an = 1}) {
    schein(c, const Offset(0.4, -2.4), 13, licht, 0.55 * an);
    c
      ..drawPath(Path()..moveTo(-1.8, 2.6)..lineTo(2.6, 2.6)..lineTo(2, 0.4)..lineTo(-1.2, 0.4)..close(), Paint()..color = messing)
      ..drawPath(Path()..moveTo(-1.2, 0.4)..cubicTo(-2.4, -2, -1, -3.4, -0.5, -5.6)..lineTo(1.3, -5.6)..cubicTo(1.8, -3.4, 3.2, -2, 2, 0.4)..close(), Paint()..color = mische(const Color(0xFF6A6458), const Color(0xFFFFF0C0), an))
      ..drawOval(const Rect.fromLTRB(-0.2, -3, 1, -0.2), Paint()..color = mische(const Color(0xFF6A6458), const Color(0xFFFFB84A), an));
  }

  /// Eine Kerze mit dem Fuß in [o]. [an] 0 bis 1; ist sie gerade erst aus, raucht sie noch ([rauch] Sekunden).
  static void kerze(Canvas c, Offset o, double zeit, {double an = 1, double lang = 7, double rauch = -1, double g = 1}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g)
      ..drawRect(Rect.fromLTRB(-0.8, -lang, 0.8, 0), Paint()..color = const Color(0xFFF1E6CC));
    final f = Offset(0.25 * math.sin(zeit * 7 + o.dx), -lang - 1.4);
    if (an > 0.02) {
      schein(c, f, 9, licht, 0.6 * an);
      c.drawPath(Path()..moveTo(-0.7, -lang - 0.4)..quadraticBezierTo(-0.9, -lang - 1.6, f.dx, -lang - 3.4 * an)..quadraticBezierTo(0.9, -lang - 1.6, 0.7, -lang - 0.4)..close(), Paint()..color = const Color(0xFFFFC45A));
    } else if (rauch >= 0 && rauch < 4) {
      final p = Path()..moveTo(0, -lang - 0.4);
      for (var h = 1.0; h < 9; h++) {
        p.lineTo(math.sin(h * 0.8 - zeit * 2.4) * 0.16 * h, -lang - 0.4 - h * math.min(1, rauch * 1.2));
      }
      c.drawPath(p, strich(const Color(0xFFD9D4DE).withValues(alpha: 0.5 * (1 - rauch / 4)), 0.5));
    }
    c.restore();
  }

  /// Ein Leuchter mit drei Kerzen, steht in [o]. [an]: wie viele schon brennen.
  static void leuchter(Canvas c, Offset o, double zeit, {double an = 3, double hell = 0}) {
    final m = strich(_ton(const Color(0xFF8A6C3C), messing, hell), 0.9);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..drawLine(Offset.zero, const Offset(0, -7), m)
      ..drawPath(Path()..moveTo(-4.6, -7)..quadraticBezierTo(-4.6, -3.4, 0, -3.4)..quadraticBezierTo(4.6, -3.4, 4.6, -7), m)
      ..drawRect(const Rect.fromLTRB(-2.4, -0.8, 2.4, 0), Paint()..color = m.color)
      ..restore();
    for (final (i, x) in const [-4.6, 0.0, 4.6].indexed) {
      kerze(c, o + Offset(x, -7), zeit, an: (an - i).clamp(0.0, 1.0), lang: 5);
    }
  }

  /// Ein Bücherregal von [l] bis [r], [n] Bretter hoch. Die Buchrücken bleiben immer dieselben.
  static void regal(Canvas c, double l, double r, int n, {double hell = 0}) {
    final holz = eiche(hell), oben = -9.0 * n - 2;
    c
      ..drawRect(Rect.fromLTRB(l, oben, r, 0), Paint()..color = mische(holz, Colors.black, 0.35))
      ..drawRect(Rect.fromLTRB(l - 1, oben - 1.4, r + 1, oben + 0.2), Paint()..color = holz);
    const farben = [Color(0xFF7A2E3A), Color(0xFF2F5A4C), Color(0xFF3A4A6E), Color(0xFF8A6A34), Color(0xFF5A3A52), Color(0xFFB79A62)];
    for (var i = 0; i < n; i++) {
      final y = -9.0 * i - 1.2;
      for (var x = l + 1.2, k = 0; x < r - 2.4; k++) {
        final z = wuerfel(i * 31 + k + l), w = 1.3 + 1.5 * z, h = 5.4 + 2 * wuerfel(i * 17 + k * 3 + l);
        if (z < 0.93) {
          final f = farben[(z * 97).floor() % farben.length];
          c.drawRect(Rect.fromLTRB(x, y - h, x + w - 0.2, y), Paint()..color = _ton(mische(f, _tief, 0.5), f, hell));
          if (z > 0.4) c.drawRect(Rect.fromLTRB(x, y - h + 1.2, x + w - 0.2, y - h + 1.7), Paint()..color = messing.withValues(alpha: 0.3 + 0.4 * hell));
        }
        x += w;
      }
      c.drawRect(Rect.fromLTRB(l, y, r, y + 1.2), Paint()..color = holz);
    }
    for (final x in [l, r - 1.2]) {
      c.drawRect(Rect.fromLTRB(x, oben, x + 1.2, 0), Paint()..color = holz);
    }
  }

  // ------------------------------------------------------------------ Draußen

  /// Das Moor unter Wasser, am Horizont ein Streifen Heide. [hell] 0 Nacht, 1 Morgen. [frei]: Kerben am Pegel über Wasser.
  static void flut(Canvas c, Rect r, double zeit, {double hell = 1, int? frei, double pegel = 0.7}) {
    final h = r.top + r.height * 0.5;
    verlauf(c, Rect.fromLTRB(r.left, r.top, r.right, h + 0.5), [_ton(const Color(0xFF181A2C), const Color(0xFF9CC3DA), hell), _ton(const Color(0xFF3B3650), const Color(0xFFF4E3C4), hell)]);
    if (hell > 0.5) schein(c, Offset(r.left + r.width * 0.7, r.top + r.height * 0.32), r.width * 0.4, const Color(0xFFFFF3C8), 0.7);
    final heide = _ton(const Color(0xFF262635), const Color(0xFF8E7E94), hell), p = Path()..moveTo(r.left, h + 0.6);
    for (var i = 0; i <= 12; i++) {
      p.lineTo(r.left + r.width * i / 12, h - r.height * (0.03 + 0.05 * wuerfel(i + 4)));
    }
    c.drawPath(p..lineTo(r.right, h + 0.6)..close(), Paint()..color = heide);
    verlauf(c, Rect.fromLTRB(r.left, h, r.right, r.bottom), [_ton(const Color(0xFF353A52), const Color(0xFFCFE0E0), hell), _ton(const Color(0xFF1E2236), const Color(0xFF7FA6B4), hell)]);
    for (var i = 0; i < 9; i++) {
      final y = h + (r.bottom - h) * (0.12 + 0.86 * wuerfel(i + 30)), x = r.left + (wuerfel(i) * r.width + zeit * (0.6 + wuerfel(i + 8))) % r.width, w = r.width * (0.05 + 0.07 * wuerfel(i + 50));
      c.drawLine(Offset(x, y), Offset(math.min(r.right, x + w), y), strich(Colors.white.withValues(alpha: 0.2 + 0.35 * hell), 0.35));
    }
    if (frei != null) {
      final x = r.left + r.width * pegel, wasser = h + (r.bottom - h) * 0.42, stufe = r.height * 0.062;
      final oben = wasser - stufe * (frei + 0.6);
      c
        ..drawRect(Rect.fromLTRB(x - r.width * 0.035, oben - stufe * 0.5, x + r.width * 0.035, wasser), Paint()..color = _ton(const Color(0xFF2B211E), const Color(0xFF6B4A32), hell))
        ..drawRect(Rect.fromLTRB(x - r.width * 0.045, oben - stufe * 0.8, x + r.width * 0.045, oben - stufe * 0.4), Paint()..color = _ton(const Color(0xFF3A2D28), const Color(0xFF8A6142), hell));
      for (var i = 0; i < frei; i++) {
        final y = oben + stufe * (i + 0.5);
        c.drawLine(Offset(x - r.width * 0.035, y), Offset(x + r.width * 0.012, y), strich(papier, stufe * 0.28));
      }
      c.drawOval(Rect.fromCenter(center: Offset(x, wasser), width: r.width * 0.13, height: stufe * 0.4), strich(Colors.white.withValues(alpha: 0.5), 0.35));
    }
  }

  /// Silas' Kahn von der Seite, Mitte des Bodens in [o] auf dem Wasser, Bug rechts. Wer drin sitzt, malt [leute] im selben
  /// Maß (Sitzfläche bei -4,6). [schlag] 0 bis 1: ein ganzer Ruderschlag.
  static void kahn(Canvas c, Offset o, double zeit, void Function(Canvas c) leute, {double schlag = 0, Color wasser = const Color(0xFF8FB0BC)}) {
    final w = math.sin(zeit * 1.5) * 0.02;
    c
      ..save()
      ..translate(o.dx, o.dy + 0.4 * math.sin(zeit * 1.9))
      ..rotate(w)
      ..save();
    leute(c);
    c.restore();
    const holz = Color(0xFF6B4A32);
    c
      ..drawPath(
        Path()
          ..moveTo(-25, -7)
          ..quadraticBezierTo(0, -4.4, 27, -8.6)
          ..quadraticBezierTo(22, 1.4, 15, 1.8)
          ..lineTo(-19, 1.8)
          ..quadraticBezierTo(-23.4, 0.6, -25, -7)
          ..close(),
        Paint()..color = holz,
      )
      ..drawPath(Path()..moveTo(-24.4, -4)..quadraticBezierTo(0, -1.4, 24.4, -5), strich(const Color(0xFF4A3222), 0.45))
      ..drawPath(Path()..moveTo(-25, -7)..quadraticBezierTo(0, -4.4, 27, -8.6), strich(const Color(0xFF9A7450), 1));
    // Das Ruder: vorn eintauchen, durchziehen, aus dem Wasser zurück.
    final a = schlag * 2 * math.pi, spitze = Offset(-3 - 11 * math.cos(a), 3.4 - 4.2 * math.max(0, -math.sin(a)));
    c
      ..drawLine(Offset(3 + 2.6 * math.cos(a), -11), spitze, strich(const Color(0xFFB98B5C), 0.8))
      ..drawOval(Rect.fromCenter(center: spitze, width: 4.6, height: 1.9), Paint()..color = const Color(0xFFB98B5C))
      ..restore();
    // Das Wasser schwappt vor dem Rumpf und verläuft an den Seiten.
    final p = Path()..moveTo(o.dx - 32, o.dy + 0.4);
    for (var x = -32.0; x <= 32; x += 2) {
      p.lineTo(o.dx + x, o.dy + 0.4 + 0.45 * math.sin(x * 0.4 + zeit * 2.2));
    }
    p
      ..quadraticBezierTo(o.dx, o.dy + 8, o.dx - 32, o.dy + 0.4)
      ..close();
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(o.dx - 32, 0), Offset(o.dx + 32, 0), [wasser.withValues(alpha: 0), wasser, wasser, wasser.withValues(alpha: 0)], const [0, 0.2, 0.8, 1]));
  }

  static void nebel(Canvas c, Buehne b, double y, double h, double schub, double wie, {Color farbe = const Color(0xFFDDE0E4)}) {
    if (wie <= 0.01) return;
    for (var i = 0; i < 7; i++) {
      final w = 60.0 + 30 * wuerfel(i), x = (wuerfel(i + 20) * (b.breit + 140) + schub * (0.6 + 0.6 * wuerfel(i + 9))) % (b.breit + 140) - 70;
      c
        ..save()
        ..translate(x, y - h * 0.4 * wuerfel(i + 3))
        ..scale(w / h, 1)
        ..drawCircle(Offset.zero, h / 2, Paint()..shader = ui.Gradient.radial(Offset.zero, h / 2, [farbe.withValues(alpha: wie), farbe.withValues(alpha: 0)]))
        ..restore();
    }
  }

  /// Macht alles dunkel, was weiter als [r] vom Licht in [o] weg ist.
  static void dunkel(Canvas c, Buehne b, Offset o, double r, double wie) => c.drawRect(
    Rect.fromLTRB(-rand, -b.hoch - 1, b.breit + rand, b.tief + 1),
    Paint()..shader = ui.Gradient.radial(o, r, [const Color(0x000B0A12), const Color(0xFF0B0A12).withValues(alpha: wie * 0.45), const Color(0xFF0B0A12).withValues(alpha: wie)], const [0.2, 0.6, 1]),
  );

  /// Eine Note, die durch die Luft schwebt.
  static void note(Canvas c, Offset o, double wie, {double g = 1, double winkel = 0, bool paar = false}) {
    if (wie <= 0.02) return;
    final f = const Color(0xFFFFE6A8).withValues(alpha: wie), p = Paint()..color = f;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..scale(g)
      ..drawOval(const Rect.fromLTRB(-1.3, -0.9, 1.3, 0.9), p)
      ..drawLine(const Offset(1.1, -0.2), const Offset(1.1, -6.2), strich(f, 0.42));
    if (paar) {
      c
        ..drawOval(const Rect.fromLTRB(3.3, -1.7, 5.9, 0.1), p)
        ..drawLine(const Offset(5.7, -1), const Offset(5.7, -7), strich(f, 0.42))
        ..drawPath(Path()..moveTo(0.9, -6.4)..lineTo(5.9, -7.2)..lineTo(5.9, -5.8)..lineTo(0.9, -5)..close(), p);
    } else {
      c.drawPath(Path()..moveTo(1.1, -6.2)..quadraticBezierTo(3.4, -4.6, 2.6, -2.6), strich(f, 0.5));
    }
    c.restore();
  }

  /// Eine einzelne Eichenfarbe für Möbel nach Tageszeit.
  static Color eiche(double hell) => _ton(const Color(0xFF3E2A23), _eiche, hell);

  /// Eine Brille auf der Nase, für [Mensch.male] mit `amKopf`.
  static void brille(Canvas c) {
    final p = strich(const Color(0xFFD7AE5C), 0.32);
    c
      ..drawCircle(const Offset(1.9, -0.4), 1, Paint()..color = const Color(0x66E9F1F4))
      ..drawCircle(const Offset(1.9, -0.4), 1, p)
      ..drawLine(const Offset(0.9, -0.5), const Offset(-1.6, -0.8), p);
  }
}
