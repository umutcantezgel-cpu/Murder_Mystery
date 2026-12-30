import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Der Ballsaal, gesehen durch die Augenlöcher einer Maske. Eine goldene Sonne kommt durch den Spiegel, dreht sich durch
/// den Saal, kommt näher, verbeugt sich, winkt und geht wieder. Hundert Einheiten breit, siebzig hoch.
abstract final class Sonnentanzbild {
  static const mitte = Offset(50, 34);
  static const _boden = 36.0, _tuer = Rect.fromLTWH(60, 10, 11, 26);
  static const _gold = Color(0xFFE0AE43), _wand = Color(0xFF6E6450);

  static ui.Picture? _stehend;

  static ui.Picture get _raum => _stehend ??= () {
    final r = ui.PictureRecorder();
    _male(Canvas(r));
    return r.endRecording();
  }();

  static void _rahmen(Stift s, Rect r, {double b = 0.9}) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndCorners(r.inflate(b), topLeft: Radius.circular(r.width / 2 + b), topRight: Radius.circular(r.width / 2 + b)))
      ..addRRect(RRect.fromRectAndCorners(r, topLeft: Radius.circular(r.width / 2), topRight: Radius.circular(r.width / 2)));
    s.metall(p, const Color(0xFFC79B45), h: 0.3, kante: 0.1);
  }

  static void _male(Canvas c) {
    final s = Stift(c, 1650), z = s.z;
    const wand = Rect.fromLTRB(-60, -60, 160, _boden), boden = Rect.fromLTRB(-60, _boden, 160, 140);
    c
      ..drawRect(wand, Paint()..shader = ui.Gradient.linear(const Offset(0, -20), const Offset(0, _boden), [ton(_wand, -0.6), _wand]))
      ..drawRect(boden, Paint()..shader = ui.Gradient.linear(const Offset(0, _boden), const Offset(0, 84), const [Color(0xFF7A5230), Color(0xFF4A2E1A)]));
    // Parkett, das in der Mitte zusammenläuft.
    for (var i = -26; i <= 26; i++) {
      final x = 50 + i * 4.2;
      c.drawPath(vieleck([Offset(x, _boden), Offset(x + 2.1, _boden), Offset(50 + (i + 0.5) * 17, 120), Offset(50 + i * 17.0, 120)]), Paint()..color = i.isEven ? const Color(0x1EFFD9A0) : const Color(0x22000000));
    }
    for (var i = 0; i < 14; i++) {
      final y = _boden + math.pow(i / 13, 1.9) * 80;
      s.strich(Offset(-60, y), Offset(160, y), const Color(0x55180A02), 0.1 + i * 0.05);
    }
    // Sieben Spiegel, und in jedem hängt noch einmal der ganze Saal.
    for (var i = -2; i < 7; i++) {
      final r = Rect.fromLTWH(4 + i * 14.0, 10, 11, 26);
      final glas = RRect.fromRectAndCorners(r, topLeft: Radius.circular(r.width / 2), topRight: Radius.circular(r.width / 2));
      c
        ..drawRRect(glas, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF3B3A44), Color(0xFF7B6F5E), Color(0xFF2C2530)], const [0, 0.55, 1]))
        ..save()
        ..clipRRect(glas);
      for (var k = 0; k < 14; k++) {
        final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top + 3, r.top + 17));
        s
          ..hauch(o, z.zwischen(0.8, 1.9), const Color(0x66FFCE7A))
          ..kreis(o, 0.16, const Color(0xFFFFF0C0));
      }
      s
        ..hauch(Offset(r.center.dx, r.bottom), 7, const Color(0x44FFB95A))
        ..strich(Offset(r.left + 1.6, r.bottom - 3), Offset(r.left + 5, r.top + 4), const Color(0x22FFFFFF), 1.2);
      c.restore();
      _rahmen(s, r);
      // Zwischen den Spiegeln brennt je ein Leuchter.
      final l = Offset(r.right + 1.5, 23);
      s
        ..hauch(l + const Offset(0, -2.4), 7, const Color(0x44FFC46A))
        ..metall(ovalPfad(l, 1.6, 3), const Color(0xFFC79B45), h: 0.2)
        ..koerper(eckPfad(l + const Offset(0, -2.2), 0.6, 2.2), const Color(0xFFF6EFDC), h: 0)
        ..kreis(l + const Offset(0, -3.9), 0.34, const Color(0xFFFFF3C4));
    }
    s
      ..koerper(Path()..addRect(const Rect.fromLTWH(-60, _boden - 1.3, 220, 1.5)), const Color(0xFFB99A5E), h: 0.3, kante: 0.1)
      ..koerper(Path()..addRect(const Rect.fromLTWH(-60, 5.6, 220, 1.1)), const Color(0xFFB99A5E), h: 0.3, kante: 0.1);
    // Der Kronleuchter, von dem man nur die untere Hälfte sieht.
    for (var i = -4; i <= 4; i++) {
      final o = Offset(50 + i * 4.6, 3.6 - (i * i) * 0.24);
      s
        ..strang(Path()..moveTo(50, -8)..quadraticBezierTo(50 + i * 3.4, 6.4, o.dx, o.dy), const Color(0xFFB98B3A), 0.44)
        ..hauch(o + const Offset(0, -2.2), 4.4, const Color(0x55FFD486))
        ..koerper(eckPfad(o + const Offset(0, -1.2), 0.7, 2), const Color(0xFFF6EFDC), h: 0)
        ..kreis(o + const Offset(0, -2.7), 0.36, const Color(0xFFFFF5CF))
        ..glas(vieleck([o + const Offset(0, 0.4), o + const Offset(0.5, 1.4), o + const Offset(0, 2.5), o + const Offset(-0.5, 1.4)]), const Color(0xFFCFE2EE), h: 0);
    }
    s
      ..hauch(const Offset(50, 48), 40, const Color(0x2AFFC880))
      // Links die große Spieluhr.
      ..koerper(Path()..addRect(const Rect.fromLTWH(-3, 17, 14, 22)), const Color(0xFF5A3420), h: 0.8, glanz: 0.3)
      ..linie(Path()..addRect(const Rect.fromLTWH(-1.6, 18.6, 11.2, 19)), const Color(0xAAC79B45), 0.3)
      ..metall(ovalPfad(const Offset(4, 16.6), 16, 3), const Color(0xFFC79B45), h: 0.3);
    for (final x in const [-1.0, 4.0, 9.0]) {
      s
        ..metall(Path()..moveTo(x - 0.4, 12)..quadraticBezierTo(x - 0.5, 14, x - 1.6, 16.2)..lineTo(x + 1.6, 16.2)..quadraticBezierTo(x + 0.5, 14, x + 0.4, 12)..close(), const Color(0xFFE2BC62), h: 0)
        ..metall(kreisPfad(Offset(x, 11.4), 0.8), const Color(0xFFE2BC62), h: 0);
    }
  }

  /// Wo die Sonne steht und wie groß sie ist, je nachdem, wie lange man schon still ist (null bis sechs).
  static const _weg = [(66.0, 38.0, 0.62), (60.0, 42.0, 0.72), (28.0, 46.0, 0.86), (70.0, 50.0, 1.0), (42.0, 62.0, 1.28), (50.0, 76.0, 1.66), (50.0, 76.0, 1.66)];

  static (Offset, double) _lage(double a) {
    final i = a.floor().clamp(0, _weg.length - 2), t = Curves.easeInOut.transform((a - i).clamp(0.0, 1.0)), v = _weg[i], n = _weg[i + 1];
    return (Offset(ui.lerpDouble(v.$1, n.$1, t)!, ui.lerpDouble(v.$2, n.$2, t)! - math.sin(t * math.pi) * 1.4), ui.lerpDouble(v.$3, n.$3, t)!);
  }

  /// [wo] geht von null bis eins, [weg] ist der Schreck, [gibt] der Abgang.
  static void male(Canvas c, double uhr, {required double wo, required double weg, required double gibt, required Rect sicht}) {
    c.drawPicture(_raum);
    final a = wo * 6, geht = gibt > 0;
    // Die Spiegeltür: Erst ist sie ein Spiegel wie die anderen.
    final auf = geht ? (gibt < 0.35 ? (gibt / 0.2).clamp(0.0, 1.0) : 1 - ((gibt - 0.82) / 0.12).clamp(0.0, 1.0)) : (a / 0.7).clamp(0.0, 1.0) * (1 - ((a - 1.6) / 0.5).clamp(0.0, 1.0));
    if (auf > 0) _oeffne(c, auf);
    if (a > 0.35) {
      final (von, gv) = _lage(math.min(a, 5.2));
      final g = Curves.easeInOut.transform(((gibt - 0.12) / 0.7).clamp(0.0, 1.0));
      final o = geht ? Offset.lerp(von, const Offset(65.5, 37), g)! + Offset(math.sin(g * math.pi) * 5, 0) : von, gross = geht ? ui.lerpDouble(gv, 0.58, g)! : gv;
      // Sie dreht sich linksherum. Steht sie vor einem oder erschrickt sie, dann sieht sie her.
      final ruhe = math.max(weg, geht ? 0.0 : ((a - 4.2) / 0.6).clamp(0.0, 1.0));
      final dreht = geht ? math.pi * Curves.easeInOut.transform((gibt / 0.25).clamp(0.0, 1.0)) : -uhr * 1.5 * (1 - ruhe);
      final winkel = ruhe > 0 && !geht ? _mische(-uhr * 1.5 % (2 * math.pi), ruhe) : dreht;
      final beugt = geht ? 0.0 : math.sin(((a - 4.7) / 0.5).clamp(0.0, 1.0) * math.pi), winkt = geht ? 0.0 : ((a - 4.95) / 0.15).clamp(0.0, 1.0) * (1 - weg);
      if (!(geht && gibt > 0.9)) _sonne(c, o, gross * 0.92, winkel, uhr, beugt: beugt, winkt: winkt, weg: weg, blass: geht ? ((gibt - 0.78) / 0.12).clamp(0.0, 1.0) : ((0.7 - a) / 0.35).clamp(0.0, 1.0));
    }
    _davor(c, uhr);
    if (weg > 0) c.drawRect(sicht, Paint()..color = Color.fromRGBO(10, 4, 0, 0.3 * weg));
    _maske(c, sicht, uhr);
  }

  static double _mische(double w, double t) => (w > math.pi ? w - 2 * math.pi : w) * (1 - t);

  static void _oeffne(Canvas c, double auf) {
    final s = Stift(c, 1651), r = _tuer, spalt = RRect.fromRectAndCorners(r, topLeft: Radius.circular(r.width / 2), topRight: Radius.circular(r.width / 2));
    c
      ..save()
      ..clipRRect(spalt)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF1A1014), Color(0xFF6B4520)]));
    s.hauch(Offset(r.center.dx, r.bottom - 6), 9, Color.fromRGBO(255, 200, 100, 0.5 * auf));
    // Der Flügel schwingt nach links und wird dabei schmal.
    final b = r.width * (1 - auf * 0.86);
    c
      ..drawRect(Rect.fromLTWH(r.left, r.top, b, r.height), Paint()..shader = ui.Gradient.linear(r.topLeft, Offset(r.left + b, r.bottom), const [Color(0xFF55525C), Color(0xFF8B7D68), Color(0xFF38303A)], const [0, 0.55, 1]))
      ..drawRect(Rect.fromLTWH(r.left + b - 0.5, r.top, 0.5, r.height), Paint()..color = const Color(0xFFC79B45))
      ..restore();
    // Licht fällt auf das Parkett.
    c.drawPath(vieleck([Offset(r.left + b, r.bottom), Offset(r.right, r.bottom), Offset(r.right + 7, r.bottom + 17), Offset(r.left - 3, r.bottom + 17)]), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.linear(Offset(0, r.bottom), Offset(0, r.bottom + 17), [Color.fromRGBO(255, 196, 96, 0.3 * auf), const Color(0x00FFC460)]));
  }

  static void _sonne(Canvas c, Offset o, double g, double winkel, double uhr, {required double beugt, required double winkt, required double weg, required double blass}) {
    final s = Stift(c, 1652), vorn = math.cos(winkel), seite = math.sin(winkel), schritt = math.sin(uhr * 4.2);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g);
    if (blass > 0) c.saveLayer(const Rect.fromLTRB(-30, -50, 30, 8), Paint()..color = Color.fromRGBO(0, 0, 0, 1 - blass));
    s.hauch(const Offset(0, -26), 30, Color.fromRGBO(255, 200, 96, 0.24 - 0.12 * weg));
    c.drawOval(Rect.fromCenter(center: const Offset(0, 0.4), width: 27, height: 5), Paint()..color = const Color(0x99140802)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4));
    // Das Spiegelbild im Wachs.
    c.drawOval(Rect.fromCenter(center: const Offset(0, 5), width: 15, height: 11), Paint()..blendMode = BlendMode.plus..color = const Color(0x22FFC870)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    // Beim Verbeugen kippt alles nach vorn und wird kürzer.
    c.scale(1, 1 - beugt * 0.13);
    // Zwei schwarze Schuhe mit Schnallen.
    for (final x in const [-1.0, 1.0]) {
      final hebt = math.max(0.0, x * schritt) * (1 - weg) * (beugt > 0 || winkt > 0 ? 0 : 1);
      s
        ..koerper(ovalPfad(Offset(x * 3 + seite * 2, -0.4 - hebt), 4.6, 2), const Color(0xFF1C1719), h: 0.2, glanz: 0.4)
        ..metall(eckPfad(Offset(x * 3 + seite * 2, -0.9 - hebt), 1.4, 1, 0.2), const Color(0xFFD9DEE2), h: 0);
    }
    // Der Mantel. Der Saum schwingt der Drehung nach.
    final weit = 13.5 + 1.6 * math.sin(uhr * 2.1), dreh = seite * 2.4;
    final mantel = Path()
      ..moveTo(-4.6, -29.4)
      ..cubicTo(-8.4, -27.4, -8.6, -17, -weit + dreh, -1.6)
      ..quadraticBezierTo(-weit * 0.5 + dreh, 0.6, dreh * 0.8, -0.8)
      ..quadraticBezierTo(weit * 0.5 + dreh, 0.8, weit + dreh, -1.8)
      ..cubicTo(8.6, -17, 8.4, -27.4, 4.6, -29.4)
      ..close();
    s.koerper(mantel, const Color(0xFFB97F26), h: 0.8, glanz: 0.42, tief: 0.5, kante: 0.24);
    c
      ..save()
      ..clipPath(mantel);
    for (var i = -7; i <= 7; i++) {
      // Falten wandern mit der Drehung um den Körper.
      final t = ((i / 7 + winkel / math.pi) % 2) - 1, x = math.sin(t * math.pi / 2);
      s
        ..linie(Path()..moveTo(x * 4.6, -30)..quadraticBezierTo(x * 7, -16, x * weit + dreh, 0), const Color(0x66482A06), 0.9)
        ..linie(Path()..moveTo(x * 4.6 + 0.7, -30)..quadraticBezierTo(x * 7 + 0.8, -16, x * weit + dreh + 1.1, 0), const Color(0x55FFE7A0), 0.5);
      // Kleine gestickte Sonnen auf dem Saum.
      final p = Offset(x * (weit - 1.6) + dreh, -3.4 + x.abs() * -0.4);
      if (i.isEven) {
        for (var k = 0; k < 6; k++) {
          s.strich(p + Offset.fromDirection(k * math.pi / 3, 0.5), p + Offset.fromDirection(k * math.pi / 3, 1.1), const Color(0xAAFFE9A8), 0.18);
        }
        s.kreis(p, 0.42, const Color(0xCCFFE9A8));
      }
    }
    s
      ..linie(Path()..moveTo(-weit + dreh - 1, -2.2)..quadraticBezierTo(dreh, 0.6, weit + dreh + 1, -2.4), const Color(0xCCFFE08A), 0.6)
      ..hauch(const Offset(-5, -20), 7, const Color(0x44FFF0C0));
    c.restore();
    if (vorn > 0) {
      // Vorn hält eine Spange den Mantel zusammen.
      s
        ..linie(Path()..moveTo(seite * 4, -27)..quadraticBezierTo(seite * 5 + 0.6, -14, dreh, -1), const Color(0x99402204), 0.5)
        ..metall(kreisPfad(Offset(seite * 4, -26.4), 1.2), _gold, h: 0.2);
    }
    // Eine Hand im weißen Handschuh: komm, steh auf.
    if (winkt > 0) {
      final f = 0.5 + 0.5 * math.sin(uhr * 4), h = Offset.lerp(const Offset(8, -14), const Offset(12.4, -21), winkt)!;
      s
        ..strang(Path()..moveTo(5.6, -24)..quadraticBezierTo(10.6, -13 - winkt * 2, h.dx, h.dy), const Color(0xFFB97F26), 3)
        ..koerper(kreisPfad(h + const Offset(0.4, -1), 1.7), const Color(0xFFF5F0E6), h: 0.3)
        ..strang(Path()..moveTo(h.dx + 0.5, h.dy - 1.6)..quadraticBezierTo(h.dx + 0.9, h.dy - 4.6, h.dx - 0.4 - 1.7 * f, h.dy - 5 + 1.6 * f), const Color(0xFFF5F0E6), 1)
        ..strang(Path()..moveTo(h.dx - 0.8, h.dy - 1)..lineTo(h.dx - 1.9, h.dy - 1.6), const Color(0xFFE9E2D4), 0.9);
    }
    // Das Gesicht: rund, golden, mit sechzehn Strahlen und einem Lächeln, das sich nicht bewegt.
    final k = Offset(seite * 1.2, -34.6 + beugt * 2.2), breit = 0.34 + 0.66 * vorn.abs();
    c
      ..save()
      ..translate(k.dx, k.dy)
      ..scale(breit, 1);
    s.metall(vieleck([for (var i = 0; i < 32; i++) Offset.fromDirection(i * math.pi / 16, i.isOdd ? 6.6 : (i % 4 == 0 ? 11.2 : 9.2))]), ton(_gold, vorn > 0 ? -0.04 : -0.34), h: 0.8, kante: 0.16);
    if (vorn > 0) {
      s
        ..metall(kreisPfad(Offset.zero, 6.7), _gold, h: 0.3)
        ..hauch(const Offset(-2.4, -3), 3, const Color(0x88FFFFFF));
      for (final x in const [-1.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(x * 1.1, -1)
            ..quadraticBezierTo(x * 2.5, -2.3, x * 4.1, -1.2)
            ..quadraticBezierTo(x * 2.5, -0.4, x * 1.1, -1)
            ..close(),
          Paint()..color = const Color(0xFF140C06),
        );
        // Dahinter ist jemand.
        if (weg > 0.1 || g > 1.2) s.kreis(Offset(x * 2.5, -1.2), 0.24, Color.fromRGBO(255, 240, 210, 0.75 * math.max(weg, 0.5)));
        s
          ..linie(Path()..moveTo(x * 0.9, -2.9)..quadraticBezierTo(x * 2.5, -4.2, x * 4.2, -2.9), ton(_gold, -0.5), 0.36)
          ..hauch(Offset(x * 3.6, 1.4), 1.7, const Color(0x55D9584C));
      }
      s
        ..linie(Path()..moveTo(0.3, -1.6)..quadraticBezierTo(-1.3, 1, 0.6, 1.5), ton(_gold, -0.42), 0.34)
        ..linie(Path()..addArc(Rect.fromCenter(center: const Offset(0, 2), width: 5.6, height: 3.6), 0.3, 2.5), ton(_gold, -0.55), 0.46);
    } else {
      s
        ..koerper(kreisPfad(Offset.zero, 6.4), const Color(0xFF9C6A1E), h: 0.2)
        ..linie(Path()..moveTo(0, -5)..lineTo(0.4, 5), const Color(0x55402204), 0.6);
    }
    c.restore();
    // Goldstaub, der noch in der Luft hängt.
    for (var i = 0; i < 18; i++) {
      final t = (uhr * 0.35 + i * 0.137) % 1, w = i * 2.4 + uhr * 0.4;
      s.kreis(Offset(math.cos(w) * (9 + i % 5 * 2.4), -30 + t * 28), 0.2 * (1 - t) + 0.05, Color.fromRGBO(255, 226, 150, 0.85 * (1 - t)));
    }
    if (blass > 0) c.restore();
    c.restore();
  }

  /// Was man von sich selbst sieht: zwei goldene Löwen als Armlehnen und schwarze Knie, die ganz still sind.
  static void _davor(Canvas c, double uhr) {
    final s = Stift(c, 1653), atmet = 0.2 * math.sin(uhr * 1.2);
    for (final x in const [-1.0, 1.0]) {
      final m = 50 + x * 9.5;
      s.koerper(
        Path()
          ..moveTo(50, 74 + atmet)
          ..cubicTo(50 + x * 2, 65 + atmet, m - x * 4, 62.6 + atmet, m, 62.8 + atmet)
          ..cubicTo(m + x * 7, 63 + atmet, m + x * 11, 68, m + x * 13, 90)
          ..lineTo(50, 90)
          ..close(),
        const Color(0xFF17131B),
        h: 0.8,
        glanz: 0.16,
      );
      s.linie(Path()..moveTo(m - x * 2, 65 + atmet)..quadraticBezierTo(m, 72, m - x * 3, 84), const Color(0x33FFFFFF), 0.4);
      final l = Offset(50 + x * 27, 66);
      s
        ..strang(Path()..moveTo(l.dx + x * 1.4, 92)..quadraticBezierTo(l.dx + x * 2.4, 74, l.dx, 67), const Color(0xFFB98A34), 5.4, h: 0.8)
        ..metall(s.klecks(l, 4.6, 4.3, ecken: 13, unruhe: 0.12), const Color(0xFFC1913A), h: 0.5)
        ..metall(kreisPfad(l + const Offset(0, 0.5), 2.9), const Color(0xFFE0B557), h: 0.1);
      for (final y in const [-1.0, 1.0]) {
        s.kreis(l + Offset(y * 1.1, 0), 0.34, const Color(0xFF2A1808));
      }
      s.linie(Path()..moveTo(l.dx - 0.8, l.dy + 1.8)..quadraticBezierTo(l.dx, l.dy + 1.2, l.dx + 0.8, l.dy + 1.8), const Color(0xFF6A4310), 0.3);
    }
  }

  /// Das Papier rund um die Augen. Mehr sieht man heute Abend nicht.
  static void _maske(Canvas c, Rect sicht, double uhr) {
    final hoch = sicht.height > sicht.width, b = sicht.width * (hoch ? 0.36 : 0.32), h = sicht.height * (hoch ? 0.3 : 0.45), ab = sicht.width * (hoch ? 0.16 : 0.18), m = sicht.center + Offset(0, sicht.height * (hoch ? -0.02 : -0.01));
    // Zwei Wege, denn gespiegelt laufen sie gegeneinander und würden sich in der Mitte aufheben.
    final augen = [
      for (final x in const [-1.0, 1.0])
        Path()
          ..moveTo(m.dx + x * (ab - b), m.dy + h * 0.12)
          ..cubicTo(m.dx + x * (ab - b * 0.9), m.dy - h * 0.86, m.dx + x * (ab + b * 0.4), m.dy - h * 1.12, m.dx + x * (ab + b), m.dy - h * 0.1)
          ..cubicTo(m.dx + x * (ab + b * 0.9), m.dy + h * 0.86, m.dx + x * (ab - b * 0.6), m.dy + h * 1.1, m.dx + x * (ab - b), m.dy + h * 0.12)
          ..close(),
    ];
    c.saveLayer(sicht.inflate(2), Paint());
    c.drawRect(sicht.inflate(2), Paint()..shader = ui.Gradient.radial(m, sicht.longestSide * 0.62, const [Color(0xFF4A3B2E), Color(0xFF231A15), Color(0xFF0C0807)], const [0.3, 0.7, 1]));
    for (final a in augen) {
      c.drawPath(a, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = const Color(0x66D8B98A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    }
    for (final a in augen) {
      c
        ..drawPath(a, Paint()..blendMode = BlendMode.dstOut..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9))
        ..drawPath(a, Paint()..blendMode = BlendMode.dstOut);
    }
    c.restore();
  }
}
