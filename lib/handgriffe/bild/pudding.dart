import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Der Pudding von Mrs Hobbs, in einer Schüssel aus Kristall im Speiseschrank.
/// Er wackelt. Je länger man ihn in Ruhe lässt, desto stiller wird er, und desto
/// weiter rutscht die Kirsche zum Rand. Hundert Einheiten breit, siebzig hoch.
abstract final class Puddingbild {
  /// Worauf der Blick ruht, wenn hochkant nicht alles zu sehen ist.
  static const mitte = Offset(50, 40);
  static const _brett = 54.0, _fuss = Offset(50, 46.4), _loeffel = Offset(69.5, 51.5);

  static ui.Picture? _raum, _pudding, _kirsche, _schatten, _hand, _kristall;

  static ui.Picture _einmal(void Function(Canvas c) male) {
    final r = ui.PictureRecorder();
    male(Canvas(r));
    return r.endRecording();
  }

  /// [wo] 0 bis 1: wie ruhig es geworden ist. [weg]: Mrs Hobbs hat etwas gehört.
  /// [fall] 0 bis 1: Die Kirsche rollt herunter.
  static void male(Canvas c, double uhr, {required double wo, required double weg, required double fall}) {
    c.drawPicture(_raum ??= _einmal(_male));
    // Ihr Schatten an der Wand, mit dem Kochlöffel. Er ist immer ein wenig da.
    final da = (0.16 + 0.1 * math.sin(uhr * 0.7) * (1 - wo) + weg * 0.62).clamp(0.0, 0.8);
    c
      ..saveLayer(const Rect.fromLTWH(-30, -60, 100, 116), Paint()..color = Color.fromRGBO(0, 0, 0, da))
      ..translate(28 - weg * 3, 54)
      ..rotate(math.sin(uhr * 0.9) * 0.012 - weg * 0.05)
      ..scale(1 + weg * 0.16)
      ..drawPicture(_schatten ??= _einmal(_maleSchatten))
      ..restore();
    // Je ruhiger es ist, desto weniger zittert er. Fällt die Kirsche, federt er nach.
    final nach = fall <= 0 ? 0.0 : math.exp(-fall * 5) * 0.09;
    final weit = 0.05 * (1 - 0.82 * wo) + weg * 0.11 + nach, takt = 5.2 + weg * 6;
    final neigt = math.sin(uhr * takt) * weit, drueckt = math.sin(uhr * takt * 1.7 + 1) * weit * 0.35;
    c
      ..save()
      ..translate(_fuss.dx, _fuss.dy)
      ..scale(1 + drueckt, 1 - drueckt)
      ..skew(neigt, 0)
      ..drawPicture(_pudding ??= _einmal(_malePudding));
    if (fall <= 0) _setzeKirsche(c, _oben(wo * 0.82), wo * 0.9 + neigt * 2);
    c.restore();
    _glas(c);
    // Der Löffel. Er zuckt, wenn man selber zuckt.
    final faengt = fall > 0.62 ? math.sin((fall - 0.62) * 22) * math.exp(-(fall - 0.62) * 9) * 1.6 : 0.0;
    final zuckt = Offset(weg * 1.6 + math.sin(uhr * 1.3) * 0.25, faengt + math.sin(uhr * 1.7) * 0.2);
    c
      ..save()
      ..translate(_loeffel.dx + zuckt.dx, _loeffel.dy + zuckt.dy)
      ..drawPicture(_hand ??= _einmal(_maleHand))
      ..restore();
    if (fall > 0) _setzeKirsche(c, fall > 0.62 ? _loeffel + zuckt + const Offset(0, -1.1) : _bahn(fall / 0.62), 0.8 + math.min(fall, 0.62) * 9);
    // Kerzenlicht von rechts oben.
    final flackert = 0.13 + 0.02 * math.sin(uhr * 7.3) + 0.015 * math.sin(uhr * 11.9);
    c.drawRect(
      const Rect.fromLTWH(-60, -80, 220, 260),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(const Offset(66, 12), 62, [const Color(0xFFFFB35A).withValues(alpha: flackert), const Color(0x00FFB35A)]),
    );
  }

  /// Wo die Kirsche auf der Kuppe liegt, vom Fuß des Puddings aus.
  static Offset _oben(double w) => Offset(8.8 * math.sin(w), -17.6 - 4.6 * math.cos(w) - 1.5);

  /// Erst die Flanke hinunter, dann vom Rand der Schüssel in den Löffel.
  static Offset _bahn(double t) {
    final start = _fuss + _oben(0.82), kante = _fuss + const Offset(13.2, -4.4), ziel = _loeffel + const Offset(0, -1.1);
    if (t < 0.55) {
      final u = t / 0.55, v = u * u;
      return Offset(ui.lerpDouble(start.dx, kante.dx, math.sqrt(v) * 0.6 + v * 0.4)!, ui.lerpDouble(start.dy, kante.dy, v)!);
    }
    final u = (t - 0.55) / 0.45;
    return Offset(ui.lerpDouble(kante.dx, ziel.dx, u)!, ui.lerpDouble(kante.dy, ziel.dy, u)! - 7 * u * (1 - u) * 4 * 0.6);
  }

  static void _setzeKirsche(Canvas c, Offset o, double dreh) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(dreh)
      ..drawPicture(_kirsche ??= _einmal((c) {
        final s = Stift(c, 5);
        s.strang(Path()..moveTo(0.1, -1.4)..quadraticBezierTo(0.5, -3.6, 2.2, -4.8), const Color(0xFF6B7A35), 0.32);
        s.koerper(kreisPfad(Offset.zero, 1.85), const Color(0xFF8E1F3A), h: 0.3, glanz: 0.7);
        s.kreis(const Offset(-0.65, -0.7), 0.42, const Color(0xCCFFE3E6));
      }))
      ..restore();
  }

  static void _male(Canvas c) {
    final s = Stift(c, 73);
    const wand = Color(0xFF3A2A22), holz = Color(0xFF6A4526);
    c.drawRect(const Rect.fromLTWH(-60, -80, 220, 260), Paint()..color = wand);
    for (var x = -60.0; x < 160; x += 9.5) {
      s
        ..strich(Offset(x, -80), Offset(x, 180), const Color(0x66000000), 0.5)
        ..strich(Offset(x + 0.5, -80), Offset(x + 0.5, 180), const Color(0x14FFE2B8), 0.3);
    }
    // Die Bretter darüber und darunter sind voll.
    for (final (y, was) in const [(-34.0, 0), (6.0, 1), (100.0, 2)]) {
      var x = -56.0;
      while (x < 150) {
        final b = s.z.zwischen(7, 10.5), h = s.z.zwischen(9, 15), senf = s.z.zwischen(0, 1) < 0.35;
        // Direkt über dem Pudding bleibt Platz für das Licht.
        if (was == 1 && x > 40 && x < 58) {
          x += b;
          continue;
        }
        if (senf) {
          s.koerper(eckPfad(Offset(x + b / 2, y - h * 0.36), b, h * 0.72, 1.4), const Color(0xFFB9A27C), h: 0.8, glanz: 0.2);
          s.papier(eckPfad(Offset(x + b / 2, y - h * 0.34), b * 0.66, h * 0.3, 0.2), const Color(0xFFEBDDBA), h: 0.08, fasern: 10);
          s.koerper(ovalPfad(Offset(x + b / 2, y - h * 0.73), b * 0.62, 1.8), const Color(0xFFA0713E), h: 0.4);
        } else {
          s.koerper(eckPfad(Offset(x + b / 2, y - h * 0.42), b * 0.94, h * 0.84, 1.6), const Color(0xFF4B1E38), h: 0.8, glanz: 0.45);
          s.strich(Offset(x + b * 0.2, y - h * 0.72), Offset(x + b * 0.2, y - h * 0.16), const Color(0x55FFFFFF), 0.5);
          s.papier(eckPfad(Offset(x + b / 2, y - h * 0.4), b * 0.62, h * 0.28, 0.2), const Color(0xFFEBDDBA), h: 0.08, fasern: 10);
          s.koerper(vieleck([Offset(x + 0.2, y - h * 0.78), Offset(x + b * 0.18, y - h - 0.6), Offset(x + b * 0.82, y - h - 0.6), Offset(x + b - 0.2, y - h * 0.78)]), (x * 7).round().isEven ? const Color(0xFF9C4A4A) : const Color(0xFF4F6A7E), h: 0.4);
        }
        x += b + s.z.zwischen(0.6, 2.2);
      }
    }
    for (final y in const [-34.0, 6.0, 100.0]) {
      s.koerper(Path()..addRect(Rect.fromLTWH(-60, y, 220, 3)), holz, h: 1.6, glanz: 0.12);
    }
    // Das Brett mit dem Pudding, mit einem Deckchen.
    s.koerper(Path()..addRect(const Rect.fromLTWH(-60, _brett - 3, 220, 11)), ton(holz, 0.1), h: 2.4, glanz: 0.14);
    for (var i = 0; i < 9; i++) {
      final y = _brett - 2 + i * 0.62;
      s.linie(Path()..moveTo(-60, y)..cubicTo(10, y + s.z.zwischen(-0.5, 0.5), 80, y + s.z.zwischen(-0.5, 0.5), 160, y), const Color(0x22200E04), 0.24);
    }
    s.strich(const Offset(-60, _brett + 3.8), const Offset(160, _brett + 3.8), const Color(0x77180A02), 0.4);
    s.papier(ovalPfad(const Offset(50, _brett), 42, 5.4), const Color(0xFFF1EBDD), h: 0.2, fasern: 10);
    for (var i = 0; i < 26; i++) {
      final w = i / 26 * 2 * math.pi;
      s.kreis(Offset(50 + 20 * math.cos(w), _brett + 2.3 * math.sin(w)), 0.32, const Color(0x552A1A10));
    }
    // Ganz links ein Stück Käse, ganz rechts die Kerze.
    s.koerper(vieleck(const [Offset(5, 53.6), Offset(21, 53.6), Offset(21, 46.4), Offset(7, 49.4)]), const Color(0xFFE2B84E), h: 0.7, glanz: 0.15);
    for (final (o, r) in const [(Offset(12, 51), 0.9), (Offset(17, 49.6), 1.2), (Offset(16.6, 52.2), 0.6)]) {
      s.kreis(o, r, const Color(0xFFB88A2C));
    }
    s
      ..metall(ovalPfad(const Offset(89, 53.2), 13, 2.6), const Color(0xFFB98B38), h: 0.4)
      ..koerper(eckPfad(const Offset(89, 45.4), 4, 15, 0.8), const Color(0xFFF1E6C8), h: 0.5, glanz: 0.1)
      ..hauch(const Offset(89, 33.6), 9, const Color(0x66FFB24A))
      ..c.drawPath(Path()..moveTo(89, 29)..quadraticBezierTo(91.4, 33.4, 89, 37.4)..quadraticBezierTo(86.6, 33.4, 89, 29)..close(), Paint()..color = const Color(0xFFFFE2A0));
  }

  static void _malePudding(Canvas c) {
    final s = Stift(c, 19);
    const f = Color(0xFFE9CF94);
    final form = Path()
      ..moveTo(-14.2, 0)
      ..cubicTo(-13.8, -6, -12.4, -11, -11, -15.6)
      ..cubicTo(-9.6, -20.6, -5.4, -22.4, 0, -22.4)
      ..cubicTo(5.4, -22.4, 9.6, -20.6, 11, -15.6)
      ..cubicTo(12.4, -11, 13.8, -6, 14.2, 0)
      ..quadraticBezierTo(0, 3.4, -14.2, 0)
      ..close();
    s.koerper(form, f, h: 1, glanz: 0.34, tief: 0.3);
    c
      ..save()
      ..clipPath(form);
    // Die Rillen der Form.
    for (var i = -3; i <= 3; i++) {
      final u = i * 4.2, o = i * 2.7;
      s.linie(Path()..moveTo(u, 3)..cubicTo(u * 0.96, -7, u * 0.86, -14, o, -20), const Color(0x559C6A2A), 0.7);
      s.linie(Path()..moveTo(u + 0.9, 3)..cubicTo(u * 0.96 + 0.9, -7, u * 0.86 + 0.8, -14, o + 0.6, -20), const Color(0x66FFF6DC), 0.6);
    }
    // Karamell läuft über die Kuppe.
    final weich = Path()
      ..moveTo(-13, -26)
      ..lineTo(-12.6, -14)
      ..cubicTo(-11.6, -9.4, -9.4, -9.2, -8.8, -13)
      ..cubicTo(-8.4, -15.8, -6.4, -15.8, -5.6, -12.6)
      ..cubicTo(-5, -6.6, -2.6, -6.6, -2.2, -11.6)
      ..cubicTo(-1.8, -15.4, 0.4, -15.4, 1, -12.4)
      ..cubicTo(1.6, -9.6, 3.8, -9.8, 4.2, -13)
      ..cubicTo(4.6, -16, 6.2, -15.8, 6.8, -12)
      ..cubicTo(7.4, -5.4, 10, -5.4, 10.6, -11.6)
      ..cubicTo(11, -14.4, 12.6, -14.2, 13, -16)
      ..lineTo(13, -26)
      ..close();
    s.koerper(weich, const Color(0xFF9A5418), h: 0.4, glanz: 0.6, tief: 0.25);
    c.restore();
    s
      ..linie(Path()..moveTo(-7.4, -18.6)..quadraticBezierTo(-4.4, -21, -0.6, -21.2), const Color(0xBBFFF0D0), 0.9)
      ..hauch(const Offset(-9.4, -6), 2.2, const Color(0x55FFFFFF));
  }

  /// Die Schüssel steht vor dem Pudding, man sieht ihn hindurch.
  static void _glas(Canvas c) => c.drawPicture(_kristall ??= _einmal((c) {
    final s = Stift(c, 31);
    s.glas(eckPfad(const Offset(50, 51), 3, 5, 1), const Color(0xFFCFE0EA), h: 0.2);
    s.glas(ovalPfad(const Offset(50, 53.6), 15, 2.6), const Color(0xFFCFE0EA), h: 0.3);
    final schale = Path()
      ..moveTo(31.6, 44.6)
      ..quadraticBezierTo(50, 48.6, 68.4, 44.6)
      ..cubicTo(66, 48.6, 58, 50, 50, 50)
      ..cubicTo(42, 50, 34, 48.6, 31.6, 44.6)
      ..close();
    s.glas(schale, const Color(0xFFD6E6F0), h: 0.4, dichte: 0.34);
    for (var i = 0; i < 9; i++) {
      final x = 36.0 + i * 3.5;
      s.linie(Path()..moveTo(x, 46.4)..lineTo(x + 1.75, 49)..lineTo(x + 3.5, 46.4), const Color(0x77FFFFFF), 0.16);
    }
    s.linie(Path()..moveTo(31.6, 44.6)..quadraticBezierTo(50, 48.6, 68.4, 44.6), const Color(0xCCFFFFFF), 0.26);
  }));

  /// Der Löffel liegt schon in deiner Hand. Dafür kannst du nichts.
  static void _maleHand(Canvas c) {
    final s = Stift(c, 47);
    s.metall(vieleck(const [Offset(-0.1, 1.6), Offset(0.9, 1.4), Offset(5.6, 25), Offset(4.2, 25.4)]), const Color(0xFFC9CDD2), h: 0.5);
    s.metall(ovalPfad(Offset.zero, 8, 4.4), const Color(0xFFD3D7DB), h: 0.6);
    s.linie(ovalPfad(const Offset(0, 0.2), 6.6, 3.2), const Color(0x66000000), 0.3);
    // Ärmel, Faust und Daumen.
    const haut = Color(0xFFDDAE8A);
    s.koerper(vieleck(const [Offset(1.2, 33), Offset(11.4, 30.4), Offset(24, 68), Offset(8, 72)]), const Color(0xFF2E3548), h: 1.2);
    s.koerper(vieleck(const [Offset(0.8, 32), Offset(11.4, 29.2), Offset(12.6, 32.6), Offset(1.8, 35.4)]), const Color(0xFFEDE6D6), h: 0.5);
    s.koerper(s.klecks(const Offset(5.6, 25.6), 5.4, 6.2, ecken: 12, unruhe: 0.05), haut, h: 0.9, glanz: 0.1);
    for (var i = 0; i < 4; i++) {
      s.koerper(gedreht(ovalPfad(Offset.zero, 6.4, 3), -0.24, Offset(2.8 + i * 0.4, 21.6 + i * 2.7)), haut, h: 0.5, glanz: 0.12, kante: 0.1);
    }
    s.koerper(gedreht(ovalPfad(Offset.zero, 3.4, 8), 0.5, const Offset(7.6, 20.6)), haut, h: 0.6, glanz: 0.14);
  }

  /// Mrs Hobbs von der Seite: Haube, Schürze, Kochlöffel.
  static void _maleSchatten(Canvas c) {
    final p = Paint()
      ..color = const Color(0xFF0A0504)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1);
    c
      ..drawPath(
        Path()
          ..moveTo(-15, 0)
          ..cubicTo(-15.6, -18, -13, -30, -5, -33)
          ..lineTo(4, -33)
          ..cubicTo(12, -30, 14, -16, 14.6, 0)
          ..close(),
        p,
      )
      ..drawOval(const Rect.fromLTWH(-6.6, -45, 12.4, 14), p)
      ..drawPath(
        Path()
          ..moveTo(-8.4, -41)
          ..cubicTo(-10.6, -50.4, -2, -54, 1, -51.6)
          ..cubicTo(6, -53, 9, -47, 6.6, -42)
          ..close(),
        p,
      )
      // Die Nase zeigt zum Pudding.
      ..drawPath(vieleck(const [Offset(5, -40.6), Offset(7.8, -38), Offset(5, -37)]), p)
      ..drawPath(vieleck(const [Offset(8, -27), Offset(17, -37), Offset(19.4, -34.6), Offset(11, -22)]), p)
      ..drawPath(vieleck(const [Offset(17, -34.4), Offset(20.6, -52), Offset(21.8, -51.8), Offset(18.8, -34)]), p)
      ..drawOval(const Rect.fromLTWH(18.4, -59.6, 5.2, 8.6), p);
  }
}
