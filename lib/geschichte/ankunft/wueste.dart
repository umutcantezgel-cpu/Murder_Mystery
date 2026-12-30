import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'leute.dart';
import 'pinsel.dart';

/// Das Lager im Tal des Mondes, April 1927: Himmel zu jeder Stunde, Zelte, die lange Tafel, das Laternenseil, das Grab,
/// Herr Doktor und alle acht. Einheit und Boden wie in `pinsel.dart`.
abstract final class Wueste {
  static const rand = 70.0;
  static const tinte = Color(0xFF2A1E1C), papier = Color(0xFFFFF4D8), warm = Color(0xFFFFC873), rot = Color(0xFFC93A2E), blau = Color(0xFF2E5FA3), creme = Color(0xFFFBEFD3), holz = Color(0xFF8A5A36), gold = Color(0xFFE9BE5A), rosa = Color(0xFFF58FB4), vanille = Color(0xFFFFE9A8);
  static const zeltfarben = [Color(0xFFF3E3C0), Color(0xFFE8C9A0), Color(0xFFDDB890)];

  // ------------------------------------------------------------------ Die Leute

  static final idris = Mensch('#D9CDB0', '#9a6a45', '#2a221d', kopf: 'cap', kleid: true, hoch: 1.1);
  static final clara = Mensch('#D9A441', '#f0cbb0', '#5a3322', kopf: 'bun', kleid: true, breit: 0.9);
  static final claraKittel = Mensch('#F1EDE0', '#f0cbb0', '#5a3322', kopf: 'bun', kleid: true, breit: 0.96);
  static final konrad = Mensch('#5C6B73', '#eac0a0', '#7a4a2a', breit: 1.18, hoch: 0.94);
  static final adelheid = Mensch('#A3324A', '#f3d3c0', '#b9b2a8', kopf: 'cloche', kleid: true, breit: 1.18);
  static final nadia = Mensch('#3F7F6A', '#c68f66', '#1e1715', kopf: 'bun', kleid: true, breit: 0.92, hoch: 0.9);
  static final pip = Mensch('#C96F3B', '#f4c7a6', '#d9a35c', breit: 0.88, hoch: 1.02);
  static final yusuf = Mensch('#6B4FA0', '#b07a52', '#16110f', breit: 0.94, hoch: 1.08);
  static final harriet = Mensch('#4C8DAE', '#f1cbb4', '#a8482a', kopf: 'beret', breit: 0.92);
  static final hassan = Mensch('#8A7A5C', '#8a5a38', '#c9c4ba', kopf: 'kopftuch', tuch: '#EFE6D0', kleid: true, hoch: 1.04);

  /// Der Schal mit den sieben Quasten, als `amKopf` für Idris: Er liegt um den Hals und hängt nach hinten.
  static void quasten(Canvas c, double t) {
    c
      ..drawPath(Path()..moveTo(-2.4, 3)..quadraticBezierTo(0.4, 4.6, 3, 2.8)..lineTo(2.6, 5)..quadraticBezierTo(0, 6.4, -2.8, 5)..close(), Paint()..color = blau)
      ..drawPath(Path()..moveTo(-2.6, 4)..lineTo(-0.2, 5)..lineTo(-1.2 + 0.3 * math.sin(t * 2), 13)..lineTo(-4.2 + 0.3 * math.sin(t * 2), 12.4)..close(), Paint()..color = const Color(0xFF3A6FB8));
    for (var i = 0; i < 4; i++) {
      final x = -4 + i * 0.95 + 0.3 * math.sin(t * 2);
      c.drawLine(Offset(x, 12.6), Offset(x - 0.1 + 0.25 * math.sin(t * 2.6 + i), 14.4), strich(blau, 0.5));
    }
  }

  /// Deine Nase nach sechs Tagen Sonne, als `amKopf`. [an] bis 1.
  static void nase(Canvas c, {double an = 1}) => c
    ..drawPath(Path()..moveTo(2, -0.9)..lineTo(3.1, 0.5)..quadraticBezierTo(2.8, 1, 2, 0.8)..close(), Paint()..color = const Color(0xFFE0523F).withValues(alpha: 0.85 * an))
    ..drawOval(const Rect.fromLTRB(0.3, 0.2, 1.7, 1.2), Paint()..color = const Color(0xFFE0523F).withValues(alpha: 0.4 * an));

  // ------------------------------------------------------------------ Himmel und Sand

  /// Eine Farbe je nach Stunde: 0 Nacht, 1 Dämmerung, 2 Tag, 3 gelber Himmel vor dem Sturm.
  static Color stunde(double h, Color nacht, Color frueh, Color tag, Color gelb) => h < 1 ? mische(nacht, frueh, h) : (h < 2 ? mische(frueh, tag, h - 1) : mische(tag, gelb, (h - 2).clamp(0.0, 1.0)));

  static Color felsfarbe(double h) => stunde(h, const Color(0xFF2B2E5C), const Color(0xFFA8637A), const Color(0xFFD9985E), const Color(0xFFB98440));

  /// Himmel, Fels und Dünen, bis zum Boden. [weg] schiebt alles hinten vorbei. [mond] bis 1 zeigt ihn, [mondhoch] ist
  /// seine Höhe über dem Boden.
  static void weite(Canvas c, Buehne b, double weg, double t, {double h = 0, double mond = 0, double mondhoch = 36, double? mondx, bool fels = true}) {
    verlauf(c, Rect.fromLTRB(-rand, -b.hoch - 2, b.breit + rand, 1), [
      stunde(h, const Color(0xFF0D1236), const Color(0xFF5E6FB0), const Color(0xFF57B3CF), const Color(0xFFB98A3E)),
      stunde(h, const Color(0xFF232C63), const Color(0xFFE79A8C), const Color(0xFFA9DCD6), const Color(0xFFE2B452)),
      stunde(h, const Color(0xFF524C86), const Color(0xFFFFD59A), const Color(0xFFFBE8B8), const Color(0xFFF6DC94)),
    ], const [0, 0.6, 1]);
    final sterne = (1 - h * 1.3).clamp(0.0, 1.0);
    if (sterne > 0) {
      for (var i = 0; i < 90; i++) {
        final o = Offset(wuerfel(i) * b.breit, -b.hoch * (0.24 + 0.76 * wuerfel(i + 200))), f = 0.55 + 0.45 * math.sin(t * (0.8 + 2 * wuerfel(i + 5)) + i);
        c.drawCircle(o, 0.2 + 0.42 * wuerfel(i + 77), Paint()..color = Color.fromRGBO(255, 248, 225, sterne * f));
      }
    }
    if (mond > 0) {
      final o = Offset(mondx ?? b.breit * 0.78, -mondhoch);
      schein(c, o, 24, const Color(0xFFFFF0C8), 0.6 * mond);
      c
        ..drawCircle(o, 5.6, Paint()..color = const Color(0xFFFFF3D2).withValues(alpha: mond))
        ..drawCircle(o + const Offset(-1.6, -1.2), 1.1, Paint()..color = const Color(0x33C9A873))
        ..drawCircle(o + const Offset(1.8, 1.4), 1.5, Paint()..color = const Color(0x33C9A873));
    }
    if (fels) {
      final f = felsfarbe(h), p = Path()..moveTo(-rand, 1);
      for (var i = -1; i < 9; i++) {
        final x = i * 34.0 - (weg * 0.12) % 34, k = i + (weg * 0.12 / 34).floor(), y = -9 - 9 * wuerfel(k + 60);
        p
          ..lineTo(x, y + 2)
          ..lineTo(x + 5, y - 3)
          ..lineTo(x + 19, y - 3.6)
          ..lineTo(x + 24, y + 1)
          ..lineTo(x + 30, y + 2.4);
      }
      c.drawPath(p..lineTo(b.breit + rand, 1)..close(), Paint()..color = f);
    }
    c
      ..drawPath(huegel(-rand, b.breit + rand, 5, 3, 17, weg * 0.02 + 1), Paint()..color = stunde(h, const Color(0xFF3A3C72), const Color(0xFFD08A78), const Color(0xFFEBBE7C), const Color(0xFFD6A44E)))
      ..drawPath(huegel(-rand, b.breit + rand, 2, 2.2, 11, weg * 0.045 + 4), Paint()..color = stunde(h, const Color(0xFF474A80), const Color(0xFFE0A285), const Color(0xFFF1CB8C), const Color(0xFFE2B45C)));
  }

  /// Der Sand davor, ab [ab], mit Wellen, die [weg] mitnimmt.
  static void sand(Canvas c, Buehne b, double weg, {double h = 0, double ab = 0}) {
    verlauf(c, Rect.fromLTRB(-rand, ab, b.breit + rand, b.tief + 2), [
      stunde(h, const Color(0xFF5C5E92), const Color(0xFFEBB490), const Color(0xFFF5D699), const Color(0xFFEBC064)),
      stunde(h, const Color(0xFF34376A), const Color(0xFFB9785E), const Color(0xFFD39A58), const Color(0xFFB98234)),
      const Color(0xFF1C1412),
    ], const [0, 0.45, 1]);
    final hell = stunde(h, const Color(0xFF7679AC), const Color(0xFFF9CFA6), const Color(0xFFFFE9B8), const Color(0xFFF9DA8C)), tief = stunde(h, const Color(0xFF424679), const Color(0xFFCF9272), const Color(0xFFDDA968), const Color(0xFFCB9844));
    for (var i = ((weg - rand) / 9).floor(); i * 9 - weg < b.breit + rand; i++) {
      final x = i * 9 - weg + 6 * wuerfel(i + 3), y = ab + 1.4 + 11 * wuerfel(i + 21), w = 6 + 9 * wuerfel(i + 31);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + w / 2, y - 1.2, x + w, y), strich(i.isEven ? hell : tief, 0.4));
    }
  }

  /// Fliegender Sand. [wie] bis 1, [zeit] ist die Zeit des Windes: Steht sie still, hängt alles in der Luft.
  static void sturm(Canvas c, Buehne b, double zeit, double wie, {Color farbe = const Color(0xFFE8BE78)}) {
    if (wie <= 0.01) return;
    final p = Path(), w = b.breit + 40, h = b.hoch + 14;
    for (var i = 0; i < 150 * wie; i++) {
      final z = 0.7 + 0.8 * wuerfel(i + 0.5), x = (wuerfel(i) * w + zeit * 110 * z) % w - 20, y = -b.hoch + h * wuerfel(i + 300) + 2.4 * math.sin(zeit * 3 * z + i), l = (3 + 6 * wuerfel(i + 9)) * z;
      p
        ..moveTo(x, y)
        ..lineTo(x + l, y + 0.6 * math.sin(i.toDouble()));
    }
    c.drawPath(p, strich(farbe.withValues(alpha: 0.75 * math.min(1, wie * 1.5)), 0.42));
    for (var i = 0; i < 7; i++) {
      final z = 0.7 + 0.5 * wuerfel(i + 70), x = (wuerfel(i + 80) * (w + 90) + zeit * 62 * z) % (w + 90) - 60, y = -b.hoch * (0.1 + 0.8 * wuerfel(i + 90));
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 74, height: 15 + 9 * wuerfel(i)), Paint()..color = farbe.withValues(alpha: 0.13 * wie));
    }
  }

  // ------------------------------------------------------------------ Das Lager

  /// Ein Zelt von vorn, die Mitte in [x], 26 breit. [offen] zieht den Eingang auf, [an] macht drinnen Licht, [drin] malt hinein.
  static void zelt(Canvas c, double x, double t, {double h = 0, double an = 0, double offen = 0.4, double y = 1, double g = 1, int farbe = 0, double sandhoch = 0, void Function(Canvas c)? drin}) {
    final tag = zeltfarben[farbe % 3], grund = stunde(h, mische(tag, const Color(0xFF2B2E6A), 0.66), mische(tag, const Color(0xFFC96F6A), 0.24), tag, mische(tag, const Color(0xFFC98E30), 0.3)), hell = mische(grund, warm, 0.5 * an), tief = mische(grund, const Color(0xFF2A1A30), 0.24);
    c
      ..save()
      ..translate(x, y)
      ..scale(g)
      ..drawLine(const Offset(-11, -12), const Offset(-19, 0.4), strich(const Color(0x88F5E6C0), 0.25))
      ..drawLine(const Offset(11, -12), const Offset(19, 0.4), strich(const Color(0x88F5E6C0), 0.25));
    if (an > 0) schein(c, const Offset(0, -8), 24, warm, 0.4 * an);
    c
      ..drawPath(Path()..moveTo(-13, 0)..lineTo(-11.4, -11)..quadraticBezierTo(-4, -16, 0, -23)..quadraticBezierTo(4, -16, 11.4, -11)..lineTo(13, 0)..close(), Paint()..color = hell)
      ..drawPath(Path()..moveTo(-11.4, -11)..quadraticBezierTo(-4, -16, 0, -23)..quadraticBezierTo(4, -16, 11.4, -11)..quadraticBezierTo(8.6, -8.8, 5.7, -11)..quadraticBezierTo(2.8, -8.8, 0, -11)..quadraticBezierTo(-2.8, -8.8, -5.7, -11)..quadraticBezierTo(-8.6, -8.8, -11.4, -11)..close(), Paint()..color = tief);
    for (final sx in const [-8.6, 8.6]) {
      c.drawLine(Offset(sx * 0.86, -9.6), Offset(sx, 0), strich(tief, 0.4));
    }
    if (offen > 0) {
      final w = 5.4 * offen, tuer = Path()..moveTo(0, -11)..quadraticBezierTo(-w * 0.8, -5, -w, 0)..lineTo(w, 0)..quadraticBezierTo(w * 0.8, -5, 0, -11)..close();
      c
        ..drawPath(tuer, Paint()..color = mische(const Color(0xFF2A1E30), const Color(0xFFFFD890), an))
        ..save()
        ..clipPath(tuer);
      drin?.call(c);
      c
        ..restore()
        ..drawPath(Path()..moveTo(0, -11)..quadraticBezierTo(-w * 0.8, -5, -w, 0)..lineTo(-w - 1.6, 0)..close(), Paint()..color = tief)
        ..drawPath(Path()..moveTo(0, -11)..quadraticBezierTo(w * 0.8, -5, w, 0)..lineTo(w + 1.6, 0)..close(), Paint()..color = tief);
    } else {
      c.drawLine(const Offset(0, -11), Offset.zero, strich(tief, 0.5));
    }
    c.drawLine(const Offset(0, -23), const Offset(0, -26.4), strich(const Color(0xFF6B4A2C), 0.6));
    final zieht = 0.5 * math.sin(t * 4 + x);
    c.drawPath(Path()..moveTo(0, -26.4)..quadraticBezierTo(2.6, -27 + zieht, 5.4, -25.4 - zieht)..lineTo(0, -24)..close(), Paint()..color = stunde(h, const Color(0xFF7A3452), rot, rot, rot));
    if (sandhoch > 0) c.drawPath(Path()..moveTo(-17, 1)..quadraticBezierTo(-12, -5 * sandhoch, -5, -1.2 * sandhoch)..quadraticBezierTo(4, 0.6, 12, -2.4 * sandhoch)..quadraticBezierTo(16, -1, 18, 1)..close(), Paint()..color = stunde(h, const Color(0xFF6A6DA2), const Color(0xFFEBB490), const Color(0xFFF5D699), const Color(0xFFEBC064)));
    c.restore();
  }

  /// Das lange Seil mit den Laternen, von [von] nach [bis] in der Höhe [y]. [neigt] sagt für jede, wie weit sie ausschlägt.
  static void laternen(Canvas c, double von, double bis, double y, double t, {double an = 1, double abstand = 16, double g = 1, double Function(int i, int n)? neigt}) {
    final n = ((bis - von) / abstand).round();
    for (var i = 0; i < n; i++) {
      final l = von + (bis - von) * i / n, r = von + (bis - von) * (i + 1) / n, m = Offset((l + r) / 2, y + 2.6);
      c
        ..drawPath(Path()..moveTo(l, y)..quadraticBezierTo((l + r) / 2, y + 5.2, r, y), strich(const Color(0xFF3A2A30), 0.35))
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(neigt?.call(i, n) ?? 0.06 * math.sin(t * 1.6 + i))
        ..scale(g);
      if (an > 0) schein(c, const Offset(0, 5), 11, warm, 0.5 * an);
      laterne(c, an: an);
      c.restore();
    }
  }

  /// Eine Sturmlaterne, der Henkel im Nullpunkt, 8 hoch.
  static void laterne(Canvas c, {double an = 1}) => c
    ..drawArc(const Rect.fromLTRB(-1.7, 0, 1.7, 3.6), math.pi, math.pi, false, strich(const Color(0xFF4A3A34), 0.35))
    ..drawPath(Path()..moveTo(-1.9, 2.8)..lineTo(1.9, 2.8)..lineTo(1.2, 1.4)..lineTo(-1.2, 1.4)..close(), Paint()..color = const Color(0xFF8A4A34))
    ..drawRRect(RRect.fromLTRBR(-1.7, 2.8, 1.7, 6.8, const Radius.circular(0.9)), Paint()..color = mische(const Color(0xFF5A6070), const Color(0xFFFFE9A8), an))
    ..drawPath(Path()..moveTo(-0.7, 6.4)..quadraticBezierTo(-0.7, 4.8, 0, 3.6)..quadraticBezierTo(0.7, 4.8, 0.7, 6.4)..close(), Paint()..color = const Color(0xFFFF9A3C).withValues(alpha: an))
    ..drawRRect(RRect.fromLTRBR(-2.2, 6.6, 2.2, 8, const Radius.circular(0.4)), Paint()..color = const Color(0xFF8A4A34));

  /// Die lange Tafel von der Seite, die Platte in Höhe [y].
  static void tafel(Canvas c, double l, double r, {double y = -11.4, double boden = 2, double h = 0, bool tuch = true}) {
    final licht = 0.55 * (1 - math.min(1, h));
    Color f(Color x) => mische(x, const Color(0xFF2A2C5C), licht);
    for (var i = 0; i <= ((r - l) / 26).round(); i++) {
      final x = l + 3 + (r - l - 6) * i / math.max(1, ((r - l) / 26).round());
      c.drawRect(Rect.fromLTRB(x - 0.9, y + 1, x + 0.9, boden), Paint()..color = f(const Color(0xFF6E4630)));
    }
    c.drawRRect(RRect.fromLTRBR(l, y, r, y + 1.6, const Radius.circular(0.4)), Paint()..color = f(holz));
    if (tuch) {
      final p = Path()..moveTo(l + 2, y - 0.5)..lineTo(r - 2, y - 0.5)..lineTo(r - 2, y + 3.4);
      final n = ((r - l - 4) / 5).round();
      for (var i = n - 1; i >= 0; i--) {
        final a = l + 2 + (r - l - 4) * i / n, e = l + 2 + (r - l - 4) * (i + 1) / n;
        p.quadraticBezierTo((a + e) / 2, y + 5.4, a, y + 3.4);
      }
      c.drawPath(p..close(), Paint()..color = f(creme));
    }
  }

  /// Das Grab im Fels, die Mitte in [x], 44 breit. [offen] die Tür, [an] das Licht der Lampe davor.
  static void grab(Canvas c, double x, double t, {double h = 0, double offen = 1, double y = 1, double an = 0}) {
    final f = felsfarbe(h);
    Color k(Color n) => mische(n, stunde(h, const Color(0xFF1C1F4A), const Color(0xFFB9707A), n, const Color(0xFFB98440)), h < 1 ? 0.62 : 0.2);
    c
      ..save()
      ..translate(x, y)
      ..drawPath(Path()..moveTo(-46, 1)..lineTo(-40, -14)..lineTo(-30, -20)..lineTo(-26, -34)..lineTo(-12, -41)..lineTo(8, -39)..lineTo(24, -43)..lineTo(32, -26)..lineTo(42, -18)..lineTo(50, 1)..close(), Paint()..color = mische(f, Colors.black, 0.1))
      ..drawPath(Path()..moveTo(-34, 1)..lineTo(-28, -16)..lineTo(-20, -30)..lineTo(-2, -35)..lineTo(20, -32)..lineTo(27, -14)..lineTo(36, 1)..close(), Paint()..color = f);
    if (an > 0) schein(c, const Offset(-13, -7), 38, warm, 0.62 * an);
    c
      ..drawPath(Path()..moveTo(-10.4, 0.4)..lineTo(-8.4, -24)..lineTo(8.4, -24)..lineTo(10.4, 0.4)..close(), Paint()..color = mische(k(const Color(0xFFE7BE86)), warm, 0.35 * an))
      ..drawRect(const Rect.fromLTRB(-10.6, -28, 10.6, -24), Paint()..color = mische(k(const Color(0xFFEFCB95)), warm, 0.25 * an))
      ..drawPath(Path()..moveTo(-6.4, 0.4)..lineTo(-5.4, -21)..lineTo(5.4, -21)..lineTo(6.4, 0.4)..close(), Paint()..color = mische(const Color(0xFF17132A), const Color(0xFF5A3420), an * 0.8))
      ..drawCircle(const Offset(0, -26), 1.3, Paint()..color = k(const Color(0xFFC9512F)));
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(Path()..moveTo(s * 1.6, -26)..quadraticBezierTo(s * 5, -27.6, s * 8.6, -26.4)..quadraticBezierTo(s * 5, -25, s * 1.6, -25.6)..close(), Paint()..color = k(const Color(0xFF3E7C8C)));
    }
    if (offen < 1) c.drawPath(Path()..moveTo(-6.4, 0.4)..lineTo(-5.4, -21)..lineTo(-5.4 + 10.8 * (1 - offen), -21)..lineTo(-6.4 + 12.8 * (1 - offen), 0.4)..close(), Paint()..color = k(const Color(0xFF9A6A44)));
    for (var i = 0; i < 7; i++) {
      for (final x in const [-9.1, 8.1]) {
        final y = -21.4 + i * 2.9;
        i % 3 == 0 ? c.drawCircle(Offset(x + 0.5, y), 0.55, strich(k(const Color(0xFF9A6638)), 0.3)) : c.drawLine(Offset(x, y), Offset(x + 1.1, y + (i % 3 - 1.5)), strich(k(const Color(0xFF9A6638)), 0.35));
      }
    }
    c.restore();
  }

  /// Der Brunnen: ein runder Rand aus Stein, zwei Pfosten, eine Winde.
  static void brunnen(Canvas c, double x, {double h = 2, double y = 2}) {
    Color f(Color n) => mische(n, const Color(0xFF2A2C5C), 0.55 * (1 - math.min(1, h)));
    c
      ..save()
      ..translate(x, y)
      ..drawLine(const Offset(-8, -6), const Offset(-8, -26), strich(f(const Color(0xFF7A4E30)), 1.6))
      ..drawLine(const Offset(8, -6), const Offset(8, -26), strich(f(const Color(0xFF7A4E30)), 1.6))
      ..drawPath(Path()..moveTo(-12, -25)..lineTo(0, -32)..lineTo(12, -25)..close(), Paint()..color = f(const Color(0xFFB98A54)))
      ..drawLine(const Offset(-9.4, -21), const Offset(9.4, -21), strich(f(const Color(0xFF9A6A44)), 1.8))
      ..drawLine(const Offset(9.4, -21), const Offset(11.6, -18.4), strich(f(const Color(0xFF5E4638)), 0.7))
      ..drawLine(const Offset(0, -21), const Offset(0, -10), strich(f(const Color(0xFFE8D2A0)), 0.45))
      ..drawPath(Path()..moveTo(-2.4, -10.4)..lineTo(2.4, -10.4)..lineTo(1.8, -5.6)..lineTo(-1.8, -5.6)..close(), Paint()..color = f(const Color(0xFF8A9AA6)))
      ..drawRRect(RRect.fromLTRBR(-11.4, -8, 11.4, 1.4, const Radius.circular(1.6)), Paint()..color = f(const Color(0xFFD9B27C)));
    for (var i = 0; i < 9; i++) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-10.6 + (i % 5) * 4.4 - (i > 4 ? -2.2 : 0), i > 4 ? -3 : -7.2, 3.6, 3.2), const Radius.circular(0.8)), Paint()..color = f(i.isEven ? const Color(0xFFE6C592) : const Color(0xFFC79C66)));
    }
    c
      ..drawRRect(RRect.fromLTRBR(-12.4, -9.4, 12.4, -7, const Radius.circular(1.1)), Paint()..color = f(const Color(0xFFEBCB98)))
      ..restore();
  }

  /// Ein Kamel, die Füße in [o], schaut nach rechts. [geht] bis 1 bewegt die Beine nach [weg], [mault] öffnet das Maul,
  /// [hebt] streckt den Hals, [klein] macht daraus ein Junges. [nurKopf] malt Hals und Kopf, die aus dem Sand schauen.
  static void kamel(Canvas c, Offset o, double t, {double g = 1, bool links = false, double weg = 0, double geht = 0, double mault = 0, double hebt = 0, bool klein = false, bool nurKopf = false, double nacht = 0, bool sattel = false, bool kaut = true}) {
    Color f(Color x) => mische(x, const Color(0xFF23264F), 0.52 * nacht);
    final fell = f(klein ? const Color(0xFFE2B684) : const Color(0xFFCB9458)), tief = f(klein ? const Color(0xFFC79660) : const Color(0xFFA87240)), hell = f(const Color(0xFFEBC894)), ph = weg / 9;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(links ? -g : g, g);
    if (!nurKopf) {
      c.drawOval(const Rect.fromLTRB(-13, -0.8, 13, 1), Paint()..color = const Color(0x44000000));
      void bein(double x, double p, Color farbe) {
        final s = math.sin(ph * 2 * math.pi + p) * geht, heb = math.max(0, math.cos(ph * 2 * math.pi + p)) * geht;
        c
          ..drawPath(Path()..moveTo(x, -13)..lineTo(x + s * 1.4 + 0.5, -7)..lineTo(x + s * 3.2, -0.9 - heb * 1.4), strich(farbe, 1.9))
          ..drawOval(Rect.fromCenter(center: Offset(x + s * 3.2 + 0.5, -0.5 - heb * 1.4), width: 3.2, height: 1.3), Paint()..color = farbe);
      }

      final wippt = 0.4 * geht * math.sin(ph * 4 * math.pi);
      bein(-6, 0, tief);
      bein(6.4, math.pi, tief);
      c
        ..translate(0, wippt)
        ..drawPath(Path()..moveTo(-10, -16)..quadraticBezierTo(-12.6, -13 + math.sin(t * 2), -12, -9 + math.sin(t * 2)), strich(tief, 0.8))
        ..drawPath(Path()..moveTo(-10.4, -15)..cubicTo(-10.4, -20, -5.4, -20, -3.6, -22.4)..quadraticBezierTo(0, -28.4, 3.4, -22)..cubicTo(5, -19.6, 9.4, -20, 9.8, -15.6)..cubicTo(9.6, -11, 6, -10.6, 0, -10.4)..cubicTo(-7, -10.4, -10.4, -10.8, -10.4, -15)..close(), Paint()..color = fell)
        ..translate(0, -wippt);
      bein(-8, math.pi, fell);
      bein(8, 0, fell);
      if (sattel) {
        c
          ..drawPath(Path()..moveTo(-6, -21)..quadraticBezierTo(0, -29.6, 5.6, -21)..lineTo(6.4, -12.4)..quadraticBezierTo(0, -10.6, -6.6, -12.4)..close(), Paint()..color = f(const Color(0xFFC0392F)))
          ..drawPath(Path()..moveTo(-6.6, -13.6)..quadraticBezierTo(0, -11.8, 6.4, -13.6), strich(f(gold), 0.9));
        for (var i = 0; i < 6; i++) {
          c.drawLine(Offset(-6 + i * 2.4, -12.2), Offset(-6 + i * 2.4 + 0.3 * math.sin(t * 3 + i), -10), strich(f(i.isEven ? gold : const Color(0xFF3E7C8C)), 0.6));
        }
      }
    }
    // Hals und Kopf.
    final kinn = Offset(17.6 - 2 * hebt, -25.6 - 4 * hebt), wiegt = 0.5 * math.sin(t * 1.3);
    c
      ..drawPath(nurKopf ? (Path()..moveTo(9.4, 1)..cubicTo(11, -10, 9.4, -20, kinn.dx - 3, kinn.dy + wiegt)..lineTo(kinn.dx + 0.4, kinn.dy + 2 + wiegt)..cubicTo(14, -18, 16, -8, 15.6, 1)..close()) : (Path()..moveTo(7, -18)..cubicTo(13, -13, 12, -22, kinn.dx - 3, kinn.dy + wiegt)..lineTo(kinn.dx + 0.4, kinn.dy + 2.2 + wiegt)..cubicTo(16, -14, 13, -9.4, 7.4, -11.4)..close()), Paint()..color = fell)
      ..save()
      ..translate(kinn.dx, kinn.dy + wiegt)
      ..rotate(-0.14 - 0.4 * hebt)
      ..drawOval(const Rect.fromLTRB(-4, -3.6, -1.6, -1), Paint()..color = tief)
      ..drawPath(Path()..moveTo(-3.6, -1.6)..cubicTo(-3, -4, 1, -3.6, 3.4, -2)..cubicTo(6, -1.6, 7, -0.4, 6.4, 0.7)..lineTo(-0.6, 2)..quadraticBezierTo(-3.8, 1.6, -3.6, -1.6)..close(), Paint()..color = fell);
    final kaeut = kaut ? 0.35 * math.sin(t * 5) : 0.0, auf = 1.6 * mault;
    if (mault > 0.05) c.drawPath(Path()..moveTo(1, 1)..lineTo(6, 0.6)..lineTo(5.4, 1.4 + auf)..lineTo(1.4, 1.6 + auf * 0.6)..close(), Paint()..color = const Color(0xFF7A2E30));
    c
      ..drawPath(Path()..moveTo(-0.4, 1.4)..lineTo(6 + kaeut, 0.9 + auf)..quadraticBezierTo(6.6 + kaeut, 2.4 + auf, 4.4 + kaeut, 2.6 + auf)..quadraticBezierTo(1.4, 3, -0.4, 1.4)..close(), Paint()..color = hell)
      ..drawCircle(const Offset(5.4, -0.7), 0.3, Paint()..color = tinte)
      ..drawOval(const Rect.fromLTRB(-0.4, -2.4, 1.6, -0.8), Paint()..color = Colors.white)
      ..drawCircle(const Offset(0.8, -1.4), 0.55, Paint()..color = tinte)
      // Das Lid hängt: Es hat schon alles gesehen.
      ..drawPath(Path()..moveTo(-0.7, -1.6)..quadraticBezierTo(0.6, -3, 1.9, -1.7)..close(), Paint()..color = tief)
      ..restore()
      ..restore();
  }

  /// Ein Knopf mit vier Löchern, die Mitte in [o]. [augen] macht aus den oberen zwei Löchern Augen, [zu] schließt sie.
  static void knopf(Canvas c, Offset o, double r, Color f, {double augen = 0, double zu = 0, double winkel = 0, Offset blick = Offset.zero}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(winkel)
      ..drawCircle(Offset(r * 0.06, r * 0.13), r, Paint()..color = const Color(0x55000000))
      ..drawCircle(Offset.zero, r, Paint()..color = f)
      ..drawCircle(Offset.zero, r * 0.76, Paint()..color = mische(f, Colors.black, 0.14))
      ..drawArc(Rect.fromCircle(center: Offset.zero, radius: r * 0.88), -2.6, 1.3, false, strich(mische(f, Colors.white, 0.45), r * 0.09));
    for (final (x, y) in const [(-1.0, -1.0), (1.0, -1.0), (-1.0, 1.0), (1.0, 1.0)]) {
      final p = Offset(x * r * 0.27, y * r * 0.25), auge = y < 0 ? augen : 0.0, w = r * (0.13 + 0.09 * auge);
      c.drawOval(Rect.fromCenter(center: p, width: 2 * w, height: math.max(0.05, 2 * w * (1 - zu * (y < 0 ? 1 : 0)))), Paint()..color = mische(mische(f, Colors.black, 0.7), Colors.white, auge));
      if (auge > 0.3 && zu < 0.7) c.drawCircle(p + blick * w * 0.4, w * 0.5, Paint()..color = tinte);
    }
    c.restore();
  }

  /// Der Duft von Vanille: ein Band, das sich durch die Luft kringelt, von [von] nach [bis]. [wie] bis 1 ist so weit.
  static void duft(Canvas c, List<Offset> weg, double wie, double t, {double breit = 2.2}) {
    if (wie <= 0) return;
    final p = Path();
    Offset wo(double q) {
      final s = q * (weg.length - 1), i = math.min(weg.length - 2, s.floor()), w = s - i;
      final p0 = weg[math.max(0, i - 1)], p1 = weg[i], p2 = weg[i + 1], p3 = weg[math.min(weg.length - 1, i + 2)];
      return (p1 * 2 + (p2 - p0) * w + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * (w * w) + (p1 * 3 - p0 - p2 * 3 + p3) * (w * w * w)) * 0.5;
    }

    for (var i = 0; i <= 46; i++) {
      final q = i / 46 * wie, o = wo(q) + Offset(0, 1.6 * math.sin(q * 17 - t * 2.4));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    c
      ..drawPath(p, strich(vanille.withValues(alpha: 0.28), breit * 2.6))
      ..drawPath(p, strich(vanille.withValues(alpha: 0.75), breit))
      ..drawPath(p, strich(const Color(0xCCFFFFFF), breit * 0.3));
    final k = wo(wie) + Offset(0, 1.6 * math.sin(wie * 17 - t * 2.4));
    c.drawArc(Rect.fromCircle(center: k + Offset(0, -breit), radius: breit), 0.6, 4.6, false, strich(vanille.withValues(alpha: 0.9), breit * 0.7));
  }

  /// Ein Koffer, unten in [o], 22 breit. [auf] klappt den Deckel nach hinten.
  static void koffer(Canvas c, Offset o, {double g = 1, double auf = 0, Color farbe = const Color(0xFF7E3440), String? schild}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    if (auf > 0) c.drawPath(Path()..moveTo(-11, -10)..lineTo(-11 - 2 * auf, -10 - 13 * auf)..lineTo(11 - 2 * auf, -10 - 13 * auf)..lineTo(11, -10)..close(), Paint()..color = mische(farbe, Colors.black, 0.3));
    c
      ..drawRRect(RRect.fromLTRBR(-11, -11, 11, 0, const Radius.circular(1.2)), Paint()..color = farbe)
      ..drawRect(const Rect.fromLTRB(-8, -11, -6.4, 0), Paint()..color = mische(farbe, Colors.black, 0.28))
      ..drawRect(const Rect.fromLTRB(6.4, -11, 8, 0), Paint()..color = mische(farbe, Colors.black, 0.28));
    for (final (x, y) in const [(-11.0, -11.0), (11.0, -11.0), (-11.0, 0.0), (11.0, 0.0)]) {
      c.drawCircle(Offset(x * 0.94, y == 0 ? -0.8 : y + 0.8), 1.2, Paint()..color = gold);
    }
    if (auf == 0) c.drawArc(const Rect.fromLTRB(-3, -13.4, 3, -9), math.pi, math.pi, false, strich(mische(farbe, Colors.black, 0.4), 1));
    c.restore();
    if (schild != null) schreibe(c, schild, o + Offset(0, -5.4 * g), gross: 3.3 * g, farbe: const Color(0xFFFFD978));
  }
}
