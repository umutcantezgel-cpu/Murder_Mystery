import 'dart:math' as math;
import 'dart:ui';

import '../iso_math.dart';
import 'palette.dart';

/// Zeichen der Rückblende: der Knall an der Steckdose, der Schlag als
/// Comic-Stern und die Sternchen über einem Benommenen. Kein Blut, keine
/// Schrift; Alter in Sekunden.
abstract final class RegieZeichen {
  static const _gold = Color(0xFFF7C948);
  static const _hell = Color(0xFFFFF6D8);
  static const _rand = Color(0xFF2A1A20);

  /// So lange ist ein Knall oder Schlag zu sehen.
  static const wuchtDauer = 1.1;

  /// Bildverschiebung kurz nach dem Schlag (Bildschirmpixel).
  static Offset beben(double alter) {
    if (alter >= 0.45) return Offset.zero;
    final k = math.pow(1 - alter / 0.45, 2) * 6.0;
    return Offset(math.sin(alter * 71) * k, math.cos(alter * 57) * k * 0.7);
  }

  /// Zackenstern mit [n] Spitzen.
  static Path _zacken(int n, double aussen, double innen, double dreh) {
    final p = Path();
    for (var i = 0; i < n * 2; i++) {
      final a = i * math.pi / n + dreh;
      final r = i.isEven ? aussen * (i % 4 == 0 ? 1 : 0.8) : innen;
      i == 0 ? p.moveTo(math.cos(a) * r, math.sin(a) * r * 0.86) : p.lineTo(math.cos(a) * r, math.sin(a) * r * 0.86);
    }
    return p..close();
  }

  static void schlag(Canvas c, Offset o, double alter) {
    if (alter < 0 || alter > wuchtDauer) return;
    final auf = alter < 0.12 ? alter / 0.12 : 1.0 + 0.12 * math.exp(-(alter - 0.12) * 9);
    final weg = ((alter - 0.55) / (wuchtDauer - 0.55)).clamp(0.0, 1.0);
    final a = 1 - weg;
    c.save();
    c.translate(o.dx, o.dy);
    // Striche, die nach außen fliegen.
    final strich = Paint()
      ..color = withAlpha(_hell, 0.9 * a)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 10; i++) {
      final w = i * math.pi / 5 + 0.2;
      final r = 27 + 24 * (1 - math.exp(-alter * 6)) + (i.isEven ? 4 : 0);
      final d = Offset(math.cos(w), math.sin(w) * 0.86);
      c.drawLine(d * r, d * (r + 9 * a), strich);
    }
    c.scale(auf.toDouble() * (1 + 0.15 * weg));
    c.drawPath(_zacken(9, 27, 14, -0.2), Paint()..color = withAlpha(_rand, a));
    c.drawPath(_zacken(9, 23.5, 12, -0.2), Paint()..color = withAlpha(_gold, a));
    c.drawPath(_zacken(9, 13, 6.5, 0.15), Paint()..color = withAlpha(_hell, a));
    c.restore();
  }

  /// Funken an der Steckdose, bevor es dunkel wird.
  static void funken(Canvas c, Offset o, double alter) {
    if (alter < 0 || alter > wuchtDauer) return;
    final a = (1 - alter / wuchtDauer).clamp(0.0, 1.0);
    c.drawCircle(o, 60 * a + 8, Paint()
      ..blendMode = BlendMode.plus
      ..shader = Gradient.radial(o, 60 * a + 8, [withAlpha(const Color(0xFFBFE4FF), 0.8 * a), withAlpha(const Color(0xFF6BB7FF), 0)]));
    final p = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 16; i++) {
      final w = i * 2.399, v = 38 + (i * 37 % 40);
      final x = math.cos(w) * v * alter, y = math.sin(w) * v * alter * 0.6 - 26 * alter + 90 * alter * alter;
      final s = o + Offset(x, y);
      c.drawLine(s, s.translate(-math.cos(w) * 4 * a, 3 * a), p
        ..color = withAlpha(i.isEven ? _hell : _gold, a)
        ..strokeWidth = 1.8 * a + 0.3);
    }
  }

  /// Sternchen kreisen über dem Kopf bei [kopf].
  static void benommen(Canvas c, Offset kopf, double t, double deckung) {
    for (var i = 0; i < 4; i++) {
      final w = t * 2.6 + i * math.pi / 2;
      final hinten = math.sin(w) < 0;
      final m = kopf + Offset(math.cos(w) * 14, math.sin(w) * 5 - 9);
      final r = hinten ? 2.6 : 3.8;
      final stern = Path();
      for (var k = 0; k < 10; k++) {
        final a = k * math.pi / 5 - math.pi / 2 + t;
        final rr = k.isEven ? r : r * 0.45;
        final q = m + Offset(math.cos(a) * rr, math.sin(a) * rr);
        k == 0 ? stern.moveTo(q.dx, q.dy) : stern.lineTo(q.dx, q.dy);
      }
      stern.close();
      c.drawPath(stern, Paint()..color = withAlpha(_rand, 0.7 * deckung)..style = PaintingStyle.stroke..strokeWidth = 1.6..strokeJoin = StrokeJoin.round);
      c.drawPath(stern, Paint()..color = withAlpha(hinten ? _gold : _hell, deckung));
    }
  }

  /// Zeichnet eine Figur in ihrer Haltung: [liegt] kippt sie auf den Rücken
  /// (Kopf nach hinten links), [geduckt] lässt sie in die Knie gehen; 0 bis 1.
  static void inHaltung(Canvas c, Offset o, double geduckt, double liegt, void Function() malen) {
    if (geduckt < 0.01 && liegt < 0.01) return malen();
    c.save();
    if (liegt >= 0.01) {
      final m = _mitte * liegt;
      c.translate(o.dx - m.dx, o.dy - m.dy);
      c.rotate(-1.107 * liegt);
      c.translate(-o.dx, -o.dy);
    } else {
      c.clipRect(Rect.fromLTRB(o.dx - 60, o.dy - 110, o.dx + 60, o.dy + 3));
      c.translate(0, 13 * geduckt);
    }
    malen();
    c.restore();
  }

  static const _mitte = Offset(-23, -11.5);

  /// Kopf einer liegenden Figur mit den Füßen bei [o] (nach dem Kippen).
  static Offset kopfLiegend(Offset o) => o + const Offset(-22, -11);

  /// Weltpunkt eines Schlags auf Brusthöhe.
  static Offset ort(Offset kachel) => Iso.toScreen(kachel.dx, kachel.dy, 1.05);
}
