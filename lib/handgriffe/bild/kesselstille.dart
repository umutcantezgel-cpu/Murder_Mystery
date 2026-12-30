import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../game/scene/figur_rig.dart' show Taetigkeit;
import '../../game/scene/figure_painter.dart' show FigureLook;
import 'blitz.dart' show Blitzmaler;
import 'geraet.dart' show maleHolz, messing;
import 'maschinen.dart' show maleKellerwand;
import 'stift.dart';

/// Ein Kessel, der gerade erst angezündet ist, und alle stehen darum herum und wollen ihm helfen. Vorn steckt eine Schaufel in der Kohle.
/// Solange sie niemand anfasst, wird es hinter den Schlitzen heller und der Zeiger steigt. Dann macht es in den Rohren zum ersten Mal wieder „Klonk“.
/// Der Achte jubelt nicht, der hört zu. Hundert Einheiten breit, siebzig hoch.
abstract final class Kesselstillebild {
  static const mitte = Offset(50, 35);
  static const _boden = 52.0, _eisen = Color(0xFF3F4448);
  static const _tuer = Rect.fromLTRB(39.5, 27, 60.5, 41), _uhr = Offset(50, 14), _kohle = Offset(50, 60);

  static ui.Picture? _grund, _vorn;

  static ui.Picture _einmal(void Function(Stift s) male, int saat) {
    final r = ui.PictureRecorder();
    male(Stift(Canvas(r), saat));
    return r.endRecording();
  }

  /// Wo die Leute stehen: quer links und rechts, hochkant davor, mit dem Rücken zu uns.
  static const _quer = [(27.0, 57.5), (73.5, 57.0), (18.5, 60.5), (82.0, 60.0), (9.5, 57.0), (91.0, 57.5), (0.5, 61.0), (99.5, 61.0)];
  static const _hoch = [(33.5, 74.0), (66.0, 74.5), (41.0, 82.0), (58.5, 82.5), (28.5, 85.0), (71.5, 85.5), (50.0, 90.0), (36.0, 93.0)];

  /// [wo] 0 bis 1: wie warm er schon ist. [weg]: Jemand konnte es nicht lassen. [da] 0 bis 1: Es klopft, und dann noch einmal.
  static void male(Canvas c, double uhr, List<FigureLook> leute, {required bool hoch, required double wo, required double weg, required double da}) {
    final warm = (0.12 + 0.62 * wo + 0.26 * Curves.easeOut.transform((da * 2).clamp(0.0, 1.0))) * (1 - 0.7 * weg), flackert = 1 + 0.06 * math.sin(uhr * 7.3) + 0.05 * math.sin(uhr * 11.9);
    c.drawPicture(_grund ??= _einmal(_maleGrund, 31));
    final s = Stift(c, 37);
    // Es glüht durch die vier Schlitze.
    for (var i = 0; i < 4; i++) {
      final y = _tuer.top + 3.4 + i * 2.4;
      s.linie(Path()..moveTo(43.6, y)..lineTo(54, y), Color.fromRGBO(255, 132, 46, (0.2 + 0.8 * warm) * flackert.clamp(0.0, 1.0)), 0.85);
    }
    _schein(c, _tuer.center, 34, const Color(0xFFFF8A3C), 0.52 * warm * flackert);
    _maleUhr(s, uhr, warm, da);
    _maleRohre(s, uhr, warm, da);
    final plaetze = hoch ? _hoch : _quer, reihe = [for (var i = 0; i < math.min(leute.length, plaetze.length); i++) i]..sort((a, b) => plaetze[a].$2.compareTo(plaetze[b].$2));
    if (!hoch) _maleSchaufel(c, s, weg);
    for (final i in reihe) {
      final (x, y) = plaetze[i];
      final links = x < 50, p = i * 1.7;
      final facing = hoch ? -3 * math.pi / 4 + (links ? 0.42 : -0.42) : (links ? -math.pi / 4 : 3 * math.pi / 4);
      final tut = weg > 0.2 ? Taetigkeit.umsehen : da > 0.16 + i * 0.035 ? (i == 7 ? Taetigkeit.lauschen : Taetigkeit.hurra) : wo > 0.5 && i.isOdd ? Taetigkeit.lauschen : i % 3 == 0 ? Taetigkeit.verschraenkt : Taetigkeit.keine;
      c
        ..save()
        ..translate(x, y)
        ..scale(hoch ? 0.52 : 0.47);
      Blitzmaler.figuren.standing(c, Offset.zero, leute[i], facing: facing, walk: 0, moveAmt: 0, ruhe: uhr + p + 1, taetigkeit: tut, taetigkeitsGrad: 1, taetigkeitsZeit: uhr + p);
      c.restore();
      if (hoch && i == 1) _maleSchaufel(c, s, weg);
    }
    if (hoch && leute.length < 2) _maleSchaufel(c, s, weg);
    // Das Licht vom Feuer liegt auf allem, was davor steht.
    _schein(c, Offset(50, _boden - 6), 62, const Color(0xFFFF7A30), 0.16 * warm * flackert);
    c.drawPicture(_vorn ??= _einmal(_maleRand, 41));
    if (weg > 0) c.drawRect(const Rect.fromLTRB(-90, -90, 190, 190), Paint()..color = Color.fromRGBO(20, 26, 48, 0.24 * weg));
  }

  static void _schein(Canvas c, Offset o, double r, Color f, double deckt) => c.drawCircle(
    o,
    r,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, r, [f.withValues(alpha: deckt.clamp(0.0, 1.0)), f.withValues(alpha: (deckt * 0.35).clamp(0.0, 1.0)), f.withValues(alpha: 0)], const [0, 0.45, 1]),
  );

  static void _maleGrund(Stift s) {
    final c = s.c, z = s.z;
    maleKellerwand(c, const Rect.fromLTRB(-90, -90, 190, _boden), 43, farbe: const Color(0xFF6E4A3C));
    c.drawRect(const Rect.fromLTRB(-90, _boden, 190, 190), Paint()..shader = ui.Gradient.linear(const Offset(0, _boden), const Offset(0, 120), const [Color(0xFF55443A), Color(0xFF1E1614)]));
    for (var i = 0; i < 90; i++) {
      final o = Offset(z.zwischen(-60, 160), z.zwischen(_boden + 1, 110));
      s.koerper(s.klecks(o, z.zwischen(0.3, 0.8), z.zwischen(0.2, 0.6), ecken: 6, eckig: true), const Color(0xFF1D1A1C), h: 0.2, glanz: 0.4);
    }
    // Der Kessel: ein Bauch aus Eisen mit zwei genieteten Gürteln.
    final k = Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(25, -34, 75, _boden + 1.4), topLeft: const Radius.circular(20), topRight: const Radius.circular(20)));
    s.schatten(k, h: 3, staerke: 0.7);
    c.drawPath(k, Paint()..shader = ui.Gradient.linear(const Offset(25, 0), const Offset(75, 0), [ton(_eisen, -0.36), ton(_eisen, 0.2), _eisen, ton(_eisen, -0.58)], const [0, 0.27, 0.6, 1]));
    c
      ..save()
      ..clipPath(k);
    for (var i = 0; i < 60; i++) {
      s.hauch(Offset(z.zwischen(25, 75), z.zwischen(-30, _boden)), z.zwischen(1.5, 5), i.isEven ? const Color(0x14C88A5A) : const Color(0x1E000000));
    }
    for (final y in const [-12.0, 22.6, 46.0]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(25, y - 1.3, 75, y + 1.3)), ton(_eisen, 0.06), h: 0.5, glanz: 0.2);
      for (var x = 27.0; x < 75; x += 3.4) {
        s.metall(kreisPfad(Offset(x, y), 0.58), ton(_eisen, 0.24), h: 0.24);
      }
    }
    c.restore();
    // Die Klappe mit Schlitzen und Griff, daneben das Zugrad.
    s
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(_tuer.inflate(1.8), const Radius.circular(1.6))), ton(_eisen, 0.12), h: 0.7)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(_tuer, const Radius.circular(0.8))), ton(_eisen, 0.02), h: 0.4, glanz: 0.2);
    for (var i = 0; i < 4; i++) {
      final y = _tuer.top + 3.4 + i * 2.4;
      s.linie(Path()..moveTo(43.4, y)..lineTo(54.2, y), const Color(0xFF100806), 1.3);
    }
    s
      ..metall(eckPfad(const Offset(57.8, 34), 1.5, 6.6, 0.7), messing, h: 0.8)
      ..metall(eckPfad(const Offset(39, 30), 1.6, 2.8, 0.5), messing, h: 0.4)
      ..metall(eckPfad(const Offset(39, 38), 1.6, 2.8, 0.5), messing, h: 0.4);
    const rad = Offset(68, 33);
    s
      ..koerper(kreisPfad(rad, 3.6), const Color(0xFF1A1416), h: 0)
      ..linie(kreisPfad(rad, 3.6), ton(_eisen, 0.3), 0.6);
    for (var i = 0; i < 4; i++) {
      s.metall(gedreht(Path()..moveTo(0.7, -1)..lineTo(3.2, -1.8)..lineTo(3.2, 1.5)..lineTo(0.7, 1)..close(), i * math.pi / 2 + 0.6, rad), ton(_eisen, 0.2), h: 0.3);
    }
    s.metall(kreisPfad(rad, 1.1), messing, h: 0.4);
    maleHolz(s, eckPfad(const Offset(-6, 46), 26, 2.2, 0.4), const Color(0xFF6E4526), h: 0.7);
    for (final x in const [-16.0, 4.0]) {
      maleHolz(s, eckPfad(Offset(x, 49.6), 2, 6, 0.3), const Color(0xFF5A381F), h: 0.4);
    }
    // Der Kohlenhaufen in der Mitte.
    s.hauch(_kohle + const Offset(0, 4), 13, const Color(0x99000000));
    for (var r = 0; r < 4; r++) {
      final n = 7 - r;
      for (var i = 0; i < n; i++) {
        final q = Offset(_kohle.dx + (i - (n - 1) / 2) * 2.7 + z.zwischen(-0.5, 0.5), _kohle.dy + 3.4 - r * 2 + z.zwischen(-0.5, 0.5)), g = z.zwischen(1.4, 2.1);
        s
          ..koerper(s.klecks(q, g, g * 0.84, ecken: 7, unruhe: 0.2, eckig: true), ton(const Color(0xFF29272B), z.zwischen(-0.2, 0.14)), h: 0.4, glanz: 0.5, tief: 0.4, kante: 0.1)
          ..strich(q + Offset(-g * 0.4, -g * 0.3), q + Offset(g * 0.1, -g * 0.5), const Color(0x44FFFFFF), 0.2);
      }
    }
  }

  /// Die Schaufel steckt in der Kohle. Manchmal zuckt sie.
  static void _maleSchaufel(Canvas c, Stift s, double weg) {
    c
      ..save()
      ..translate(_kohle.dx + 1 + 2 * weg, _kohle.dy - 1.4 - 7 * weg)
      ..rotate(0.3 - 0.5 * weg);
    s
      ..koerper(eckPfad(const Offset(0, -9), 1.3, 17, 0.6), const Color(0xFF8A5A32), h: 0.7, glanz: 0.34)
      ..koerper(eckPfad(const Offset(0, -17.6), 4.6, 1.5, 0.7), const Color(0xFF6E4526), h: 0.7, glanz: 0.3)
      ..metall(vieleck(const [Offset(-3.1, -2), Offset(3.1, -2), Offset(3.4, 3.4), Offset(1.8, 5), Offset(-1.8, 5), Offset(-3.4, 3.4)]), const Color(0xFF80868B), h: 0.9);
    if (weg > 0.1) {
      for (final (x, y) in const [(-1.4, 0.4), (1.2, 0.8), (0.0, 2.6)]) {
        s.koerper(s.klecks(Offset(x, y), 1.5, 1.3, ecken: 7, eckig: true), const Color(0xFF29272B), h: 0.3, glanz: 0.5);
      }
    }
    c.restore();
  }

  static void _maleUhr(Stift s, double uhr, double warm, double da) {
    const o = _uhr, r = 6.4, von = math.pi * 0.8, weit = math.pi * 1.4;
    s
      ..metall(eckPfad(o + const Offset(0, r + 0.8), 2.4, 3.2, 0.3), messing, h: 0.5)
      ..metall(kreisPfad(o, r), messing, h: 0.8)
      ..koerper(kreisPfad(o, r * 0.84), const Color(0xFFF2EBD8), h: 0, glanz: 0.1, tief: 0.12);
    s.c
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.62), von + weit * 0.6, weit * 0.26, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.14..color = const Color(0xFF5E9A62))
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.62), von + weit * 0.88, weit * 0.12, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.14..color = const Color(0xFFB8402E));
    for (var i = 0; i <= 14; i++) {
      final d = Offset.fromDirection(von + weit * i / 14);
      s.strich(o + d * r * (i.isEven ? 0.6 : 0.67), o + d * r * 0.76, const Color(0xFF2A2420), 0.2);
    }
    final w = von + weit * (0.02 + 0.7 * warm) + 0.02 * math.sin(uhr * 6) + 0.12 * math.sin(da * 40) * math.exp(-da * 6) * (da > 0 ? 1 : 0), d = Offset.fromDirection(w);
    s
      ..strich(o - d * r * 0.16, o + d * r * 0.66, const Color(0xFF8E2018), 0.5)
      ..metall(kreisPfad(o, r * 0.11), messing, h: 0.24)
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: r * 0.74), math.pi * 1.1, 1), const Color(0x99FFFFFF), 0.4);
  }

  /// Zwei Rohre laufen vom Kessel ins Haus. Wo die Wärme schon ist, sind sie kupfern, dahinter noch grau.
  static void _maleRohre(Stift s, double uhr, double warm, double da) {
    for (final k in const [-1.0, 1.0]) {
      final bis = 24 + 150 * (warm * 0.5 + da * 0.7), w = Path()
        ..moveTo(50 + k * 24, 6)
        ..lineTo(50 + k * 34, 6)
        ..quadraticBezierTo(50 + k * 38, 6, 50 + k * 38, 2)
        ..lineTo(50 + k * 38, -2)
        ..quadraticBezierTo(50 + k * 38, -6, 50 + k * 42, -6)
        ..lineTo(50 + k * 150, -6);
      s.c.drawPath(w.shift(const Offset(0.8, 2)), Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0x66100604)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2));
      final f = [const Color(0xFFB9703F), const Color(0xFF727A80)];
      for (final (b, dy, t) in const [(4.0, 0.0, -0.42), (3.3, -0.2, -0.1), (2.0, -0.5, 0.1), (0.7, -0.9, 0.5)]) {
        s.c.drawPath(
          w.shift(Offset(0, dy)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = b
            ..shader = ui.Gradient.linear(Offset(50 + k * 24, 0), Offset(50 + k * 150, 0), [ton(f[0], t), ton(f[0], t), ton(f[1], t), ton(f[1], t)], [0, (bis / 180 - 0.08).clamp(0.0, 0.98), (bis / 180 + 0.08).clamp(0.01, 0.99), 1]),
        );
      }
      for (final x in const [29.0, 46.0, 66.0, 86.0]) {
        final y = x < 34 ? 6.0 : -6.0;
        s.metall(eckPfad(Offset(50 + k * x, y), 1.6, 5.4, 0.3), const Color(0xFF8A7A6A), h: 0.3);
      }
      // Klonk. Einmal hier, dann weiter fort, dann überall.
      if (da > 0) {
        for (final (n, x) in const [(0.0, 31.0), (0.22, 45.0), (0.4, 58.0), (0.52, 72.0)]) {
          final u = ((da - n) / 0.24).clamp(0.0, 1.0);
          if (u <= 0 || u >= 1) continue;
          final o = Offset(50 + k * x, x < 34 ? 6 : -6);
          for (var i = 0; i < 3; i++) {
            s
              ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 3 + i * 1.6 + u * 2), -2.3, 1.4), Color.fromRGBO(255, 232, 180, (1 - u) * (1 - i * 0.25)), 0.4)
              ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 3 + i * 1.6 + u * 2), 0.84, 1.4), Color.fromRGBO(255, 232, 180, (1 - u) * (1 - i * 0.25)), 0.4);
          }
        }
      }
    }
  }

  static void _maleRand(Stift s) {
    s.c.drawRect(const Rect.fromLTRB(-90, -90, 190, 190), Paint()..shader = ui.Gradient.radial(const Offset(50, 36), 78, const [Color(0x00000000), Color(0x22080610), Color(0x99080610)], const [0.3, 0.62, 1]));
  }
}
