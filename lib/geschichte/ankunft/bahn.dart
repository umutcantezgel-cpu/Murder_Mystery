import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'jahr.dart';
import 'pinsel.dart';

/// Bahnsteig, Wagen und Abteil bei Tag. Der Boden liegt auf 0, der Bahnsteig auf derselben Höhe.
abstract final class Bahn {
  static const gruen = Color(0xFF3F6E5C), creme = Color(0xFFE9DCC0), _eisen = Color(0xFF3A3640);

  /// Ein Wagen von außen, links bei [x], [lang] breit. [tuer] schiebt die mittlere Tür auf, [alt] nimmt die Farben von
  /// früher. [drin] malt, wer am Fenster [i] sitzt.
  static void wagen(Canvas c, double x, {double lang = 92, double tuer = 0, Color farbe = gruen, void Function(Canvas c, int i, Rect r)? drin, double licht = 1}) {
    final m = x + lang / 2, dach = mische(farbe, Colors.black, 0.45);
    c
      ..drawRect(Rect.fromLTRB(x + 4, -4, x + lang - 4, 1), Paint()..color = const Color(0xFF24212A))
      ..drawPath(Path()..moveTo(x + 1, -42)..quadraticBezierTo(x + 3, -47, x + 12, -47)..lineTo(x + lang - 12, -47)..quadraticBezierTo(x + lang - 3, -47, x + lang - 1, -42)..close(), Paint()..color = dach)
      ..drawRRect(RRect.fromLTRBR(x, -42.4, x + lang, -2.6, const Radius.circular(1.6)), Paint()..color = farbe)
      ..drawRect(Rect.fromLTRB(x, -37.6, x + lang, -17), Paint()..color = creme)
      ..drawRect(Rect.fromLTRB(x, -5.2, x + lang, -4), Paint()..color = mische(farbe, Colors.black, 0.3));
    var i = 0;
    for (final dx in const [-38.0, -20.6, 20.6, 38.0]) {
      if (dx.abs() + 7 > lang / 2) continue;
      final r = Rect.fromLTRB(m + dx - 6.4, -35.4, m + dx + 6.4, -20.6);
      verlauf(c, r, [mische(const Color(0xFF4A5A70), const Color(0xFFFFE9B8), licht * 0.75), mische(const Color(0xFF3A4458), const Color(0xFFF2CF8C), licht * 0.75)]);
      c
        ..save()
        ..clipRect(r);
      drin?.call(c, i, r);
      c
        ..restore()
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)), strich(_eisen, 0.8))
        ..drawLine(Offset(r.left, r.top + 4), Offset(r.right, r.top + 4), strich(_eisen, 0.5));
      i++;
    }
    // Die Tür: zwei Flügel, dahinter Licht und eine Stufe.
    final t = Rect.fromLTRB(m - 8, -36.4, m + 8, -2.6);
    c.drawRect(t, Paint()..color = mische(const Color(0xFF3A4458), const Color(0xFFFFE9B8), licht));
    c
      ..drawRect(Rect.fromLTRB(m - 8, -8, m + 8, -2.6), Paint()..color = const Color(0xFF6A5148))
      ..drawRect(Rect.fromLTRB(m - 10, -3.6, m + 10, -1.6), Paint()..color = const Color(0xFF8C98A2));
    for (final s in const [-1.0, 1.0]) {
      final l = m + (s < 0 ? -8 : 0) + s * 7.2 * tuer, r = Rect.fromLTRB(l, -36.4, l + 8, -3);
      c
        ..drawRect(r, Paint()..color = mische(farbe, Colors.white, 0.14))
        ..drawRect(r, strich(_eisen, 0.5))
        ..drawRRect(RRect.fromLTRBR(l + 1.6, -33.6, l + 6.4, -20, const Radius.circular(1)), Paint()..color = const Color(0xFFBFD6DE))
        ..drawCircle(Offset(s < 0 ? l + 6.8 : l + 1.2, -16), 0.6, Paint()..color = const Color(0xFFD7AE5C));
    }
  }

  /// Bahnsteig mit weißer Linie, Dach auf Säulen und einer Bank alle paar Meter.
  static void bahnsteig(Canvas c, Buehne b, double weg, {Color stein = const Color(0xFFB0A89C)}) {
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), [stein, mische(stein, const Color(0xFF3A3640), 0.5), const Color(0xFF17151B)], const [0, 0.42, 1]);
    c
      ..drawRect(Rect.fromLTRB(-60, -0.4, b.breit + 60, 0.9), Paint()..color = mische(stein, Colors.white, 0.4))
      ..drawRect(Rect.fromLTRB(-60, 2.4, b.breit + 60, 3.4), Paint()..color = const Color(0xCCF7F0DF));
    for (var i = ((weg - 60) / 11).floor(); i * 11 - weg < b.breit + 60; i++) {
      c.drawLine(Offset(i * 11 - weg, 3.4), Offset(i * 11 - weg - 5, b.tief), strich(const Color(0x1F000000), 0.4));
    }
  }

  /// Das Bahnsteigdach darüber, vor dem Zug zu malen.
  static void bahndach(Canvas c, Buehne b, double weg, {double hoch = 56}) {
    for (var i = ((weg - 60) / 52).floor(); i * 52 - weg < b.breit + 60; i++) {
      final x = i * 52 - weg;
      c
        ..drawRect(Rect.fromLTRB(x - 1, -hoch, x + 1, 1.6), Paint()..color = const Color(0xFF3F5A54))
        ..drawRect(Rect.fromLTRB(x - 2, -2, x + 2, 1.6), Paint()..color = const Color(0xFF2F443F))
        ..drawPath(Path()..moveTo(x - 9, -hoch)..quadraticBezierTo(x - 1, -hoch + 1, x - 1, -hoch + 9)..lineTo(x + 1, -hoch + 9)..quadraticBezierTo(x + 1, -hoch + 1, x + 9, -hoch)..close(), Paint()..color = const Color(0xFF3F5A54));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -hoch - 3.4, b.breit + 60, -hoch), Paint()..color = const Color(0xFF3F5A54))
      ..drawRect(Rect.fromLTRB(-60, -b.hoch - 2, b.breit + 60, -hoch - 3), Paint()..color = const Color(0xFF5A6E6A));
    for (var i = ((weg - 60) / 4).floor(); i * 4 - weg < b.breit + 60; i++) {
      c.drawPath(Path()..moveTo(i * 4 - weg, -hoch)..lineTo(i * 4 - weg + 2, -hoch + 2)..lineTo(i * 4 - weg + 4, -hoch)..close(), Paint()..color = const Color(0xFF3F5A54));
    }
  }

  /// Ein Wagen von innen, mit Fenstern im Abstand von 41 um [m] herum. [aussicht] malt, was dahinter vorbeizieht.
  static void abteil(Canvas c, Buehne b, double m, double t, void Function(Canvas c, Rect r) aussicht, {Color holz = const Color(0xFF7C4A36), Color wand = const Color(0xFFD9C7A0)}) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, -13));
    for (var i = -2; i <= 2; i++) {
      final r = Rect.fromLTRB(m + i * 41 - 17, -41, m + i * 41 + 17, -20);
      p.addRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)));
      if (r.right < -20 || r.left > b.breit + 20) continue;
      c
        ..save()
        ..clipRect(r);
      aussicht(c, r);
      c.restore();
    }
    c.drawPath(p, Paint()..color = wand);
    for (var i = -2; i <= 2; i++) {
      final r = Rect.fromLTRB(m + i * 41 - 17, -41, m + i * 41 + 17, -20);
      if (r.right < -20 || r.left > b.breit + 20) continue;
      c
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), strich(const Color(0xFFF7F0DF), 1.6))
        ..drawLine(Offset(r.left, r.top + 5), Offset(r.right, r.top + 5), strich(const Color(0xFFF7F0DF), 0.7));
    }
    c
      ..drawRect(Rect.fromLTRB(-60, -13, b.breit + 60, 0), Paint()..color = holz)
      ..drawRect(Rect.fromLTRB(-60, -13.6, b.breit + 60, -12.6), Paint()..color = mische(holz, Colors.white, 0.2))
      ..drawRect(Rect.fromLTRB(-60, -47, b.breit + 60, -46.2), Paint()..color = const Color(0xFF9C7A3C))
      ..drawRect(Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, -57), Paint()..color = const Color(0xFFF0E6CC));
    for (var i = -12; i < b.breit / 5 + 12; i++) {
      c.drawLine(Offset(i * 5.0, -46.6), Offset(i * 5.0 + 5, -49), strich(const Color(0x809C7A3C), 0.3));
    }
    for (var i = -2; i <= 2; i++) {
      c
        ..save()
        ..translate(m + i * 41 + 20.5, -46)
        ..rotate(0.07 * math.sin(t * 2.1 + i) + 0.03 * math.sin(t * 7 + i))
        ..drawLine(Offset.zero, const Offset(0, 5), strich(const Color(0xFF4A3026), 0.6))
        ..drawOval(const Rect.fromLTRB(-1.3, 5, 1.3, 8), strich(const Color(0xFF4A3026), 0.7))
        ..restore();
    }
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), const [Color(0xFF7A6054), Color(0xFF3A2A28), Color(0xFF1B1210)], const [0, 0.35, 1]);
  }

  static void bank(Canvas c, double x, {bool links = false, Color farbe = const Color(0xFF3B6E62)}) => c
    ..save()
    ..translate(x, 0)
    ..scale(links ? 1 : -1, 1)
    ..drawRRect(RRect.fromLTRBR(-2.4, -21, 1.4, -4, const Radius.circular(1.2)), Paint()..color = mische(farbe, Colors.black, 0.2))
    ..drawRRect(RRect.fromLTRBR(-2.4, -7.2, 13.6, -4.2, const Radius.circular(1.2)), Paint()..color = farbe)
    ..drawRect(const Rect.fromLTRB(-1.4, -4.2, 0.4, 0.6), Paint()..color = const Color(0xFF3A2A28))
    ..drawRect(const Rect.fromLTRB(9.4, -4.2, 11, 0.6), Paint()..color = const Color(0xFF3A2A28))
    ..restore();

  /// Was am Fenster vorbeizieht: ferne Hügel, Wiesen, Bäume, Kühe oder Heuballen. [schnell] in Einheiten je Sekunde.
  static void land(Canvas c, Rect r, double weg, {List<Color> himmel = Jahr.tag, Color gras = const Color(0xFF86AE58), Color laub = const Color(0xFF5F8C46), bool heu = false, bool kuehe = true, bool berge = false, Color? blueten}) {
    verlauf(c, r, himmel);
    for (var i = (weg * 0.03 / 40 - 1).floor(); i * 40 - weg * 0.03 < r.right + 20; i++) {
      final x = i * 40 - weg * 0.03 + 20 * wuerfel(i);
      if (x > r.left - 14) Jahr.wolke(c, Offset(x, r.top + 5 + 5 * wuerfel(i + 3)), 0.7 + 0.4 * wuerfel(i + 6));
    }
    void welle(double tempo, double y, double h, Color f, {bool spitz = false}) {
      final p = Path()..moveTo(r.left - 1, r.bottom + 1);
      for (var x = r.left - 1; x <= r.right + 3; x += 2) {
        final z = (x + weg * tempo) * (spitz ? 0.13 : 0.075);
        p.lineTo(x, r.bottom - y - h * (spitz ? (math.asin(math.sin(z)) + 0.5 * math.asin(math.sin(z * 2.3 + 1))) * 0.7 : math.sin(z) + 0.4 * math.sin(z * 2.2 + 1)));
      }
      c.drawPath(
        p
          ..lineTo(r.right + 3, r.bottom + 1)
          ..close(),
        Paint()..color = f,
      );
    }

    if (berge) welle(0.05, 9, 3.4, mische(himmel.last, const Color(0xFF6A84A0), 0.55), spitz: true);
    welle(0.12, 6.4, 1.8, mische(laub, himmel.last, 0.5));
    welle(0.3, 3.6, 1.2, gras);
    for (var i = ((r.left + weg * 0.5) / 13 - 1).floor(); i * 13 - weg * 0.5 < r.right + 8; i++) {
      final x = i * 13 - weg * 0.5 + 6 * wuerfel(i), y = r.bottom - 1 - 1.4 * wuerfel(i + 2), was = wuerfel(i + 5);
      if (was < 0.45) {
        Jahr.baum(c, Offset(x, y), 8 + 5 * wuerfel(i + 8), laub: laub, blueten: blueten, saat: i);
      } else if (was < 0.75) {
        if (heu) {
          c
            ..drawCircle(Offset(x, y - 1.7), 1.9, Paint()..color = const Color(0xFFD9B45A))
            ..drawCircle(Offset(x, y - 1.7), 1.1, strich(const Color(0xFFB08A38), 0.3));
        } else if (kuehe) {
          _kuh(c, Offset(x, y));
        }
      }
    }
    // Ganz vorn die Masten, einer nach dem anderen.
    for (var i = ((r.left + weg) / 64 - 1).floor(); i * 64 - weg < r.right + 4; i++) {
      final x = i * 64 - weg;
      c
        ..drawLine(Offset(x, r.top), Offset(x, r.bottom), strich(const Color(0xFF5E4636), 0.9))
        ..drawLine(Offset(x - 3, r.top + 3), Offset(x + 3, r.top + 3), strich(const Color(0xFF5E4636), 0.6));
    }
  }

  static void _kuh(Canvas c, Offset o) {
    final w = Paint()..color = const Color(0xFFF7F0DF), s = Paint()..color = const Color(0xFF3A2A28);
    for (final x in const [-1.8, -1.1, 1.1, 1.8]) {
      c.drawLine(o + Offset(x, -1.4), o + Offset(x, 0), strich(const Color(0xFFF7F0DF), 0.4));
    }
    c
      ..drawRRect(RRect.fromLTRBR(o.dx - 2.4, o.dy - 3.2, o.dx + 2.2, o.dy - 1, const Radius.circular(0.8)), w)
      ..drawCircle(o + const Offset(-0.8, -2.4), 0.7, s)
      ..drawCircle(o + const Offset(1, -1.8), 0.5, s)
      ..drawRRect(RRect.fromLTRBR(o.dx + 1.8, o.dy - 3, o.dx + 3.6, o.dy - 1.8, const Radius.circular(0.5)), w);
  }
}
