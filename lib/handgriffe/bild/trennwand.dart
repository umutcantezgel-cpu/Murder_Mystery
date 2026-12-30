import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../game/scene/figur_rig.dart' show Taetigkeit;
import '../../game/scene/figure_painter.dart' show FigureLook;
import 'blitz.dart' show Blitzmaler;
import 'geraet.dart' show maleHolz, messing;
import 'stift.dart';

/// Ein Haus wie aufgeschnitten: links ein Kontor mit Rechenmaschine, rechts ein Salon mit Ofen, dazwischen eine Wand mit einer Tür.
/// Auf jeder Seite steht jemand und weiß nicht, dass auf der anderen auch jemand steht. Je länger man still ist, desto näher
/// kommen beide der Tür, und am Ende geht sie auf. Hundert Einheiten breit, siebzig hoch.
abstract final class Trennwandbild {
  static const mitte = Offset(50, 37);
  static const _boden = 60.0, _decke = 12.0, _links = 48.4, _rechts = 51.6, _sturz = 24.0;
  static const _lampe = Offset(20.5, 34), _ofen = Offset(88, 49);

  static ui.Picture? _haus, _wand;

  static ui.Picture _einmal(void Function(Stift s) male, int saat) {
    final r = ui.PictureRecorder();
    male(Stift(Canvas(r), saat));
    return r.endRecording();
  }

  /// [wo] 0 bis 1: wie nah beide der Tür schon sind. [weg]: Jemand hat etwas gehört. [auf] 0 bis 1: Die Tür geht auf.
  static void male(Canvas c, double uhr, FigureLook links, FigureLook rechts, {required double wo, required double weg, required double auf}) {
    c.drawPicture(_haus ??= _einmal(_maleHaus, 19));
    _schnee(c, uhr);
    // Zwei Lichter, ein grünes und ein warmes. Geht die Tür auf, laufen sie ineinander.
    final flackert = 1 + 0.05 * math.sin(uhr * 6.1) + 0.04 * math.sin(uhr * 9.7);
    _schein(c, _lampe + const Offset(0, 4), 40, const Color(0xFFFFE3A0), 0.3, const Rect.fromLTRB(-80, _decke, _links, _boden));
    _schein(c, _ofen, 46 * flackert, const Color(0xFFFF9A4A), 0.42, const Rect.fromLTRB(_rechts, _decke, 180, _boden));
    final weit = Curves.easeInOutCubic.transform((auf * 1.9).clamp(0.0, 1.0));
    if (weit > 0) {
      _schein(c, const Offset(50, 46), 40, const Color(0xFFFFC988), 0.34 * weit, const Rect.fromLTRB(-20, _decke, 120, _boden));
    }

    // Beide gehen in kleinen Schritten, nie zugleich mit dem ganzen Mut.
    final schritt = wo * (1 - weg * 0.16), naeher = Curves.easeOut.transform(((auf - 0.5) / 0.4).clamp(0.0, 1.0)) * 1.6;
    final a = ui.lerpDouble(33.5, 43, schritt)! + naeher, b = ui.lerpDouble(68, 57.4, schritt)! - naeher;
    final geht = weg > 0 ? weg : (math.sin(wo * math.pi * 5).abs() * (wo > 0.02 && wo < 0.98 ? 1 : 0));
    void wer(FigureLook look, double x, {required bool nachRechts, required double versatz}) {
      // Erst mit dem Rücken zur Wand, dann mit dem Gesicht.
      final gewandt = wo > 0.12 || auf > 0;
      final blick = (gewandt == nachRechts) ? -math.pi / 4 : 3 * math.pi / 4;
      final tut = weg > 0.2
          ? Taetigkeit.umsehen
          : auf > 0.62
          ? Taetigkeit.geben
          : auf > 0
          ? Taetigkeit.keine
          : wo > 0.75
          ? Taetigkeit.lauschen
          : gewandt
          ? Taetigkeit.keine
          : nachRechts
          ? Taetigkeit.notiz
          : Taetigkeit.tasse;
      c
        ..save()
        ..translate(x, _boden + 1.6)
        ..scale(0.55);
      Blitzmaler.figuren.standing(c, Offset.zero, look, facing: blick, walk: uhr * 7 + versatz, moveAmt: geht * 0.5, ruhe: uhr + versatz + 1, taetigkeit: tut, taetigkeitsGrad: 1, taetigkeitsZeit: uhr + versatz);
      c.restore();
    }

    if (weit < 1) c.drawPicture(_wand ??= _einmal(_maleWand, 23));
    if (weit > 0) _offen(c, weit);
    wer(links, a, nachRechts: true, versatz: 0);
    wer(rechts, b, nachRechts: false, versatz: 2.3);
    // Was sie einander hinhalten: links ein Stück Nougat, rechts ein Stück Schokolade.
    final gibt = ((auf - 0.66) / 0.2).clamp(0.0, 1.0);
    if (gibt > 0) {
      final o = Offset(ui.lerpDouble(a, b, 0.42)!, _boden - 17.6), p = Offset(ui.lerpDouble(a, b, 0.58)!, _boden - 17.6);
      final s = Stift(c, 3);
      s
        ..koerper(eckPfad(o, 1.9 * gibt, 1.4 * gibt, 0.2), const Color(0xFFC89A62), h: 0.2, glanz: 0.3)
        ..koerper(eckPfad(p, 1.9 * gibt, 1.4 * gibt, 0.2), const Color(0xFF4A2816), h: 0.2, glanz: 0.5);
    }
  }

  static void _schein(Canvas c, Offset o, double r, Color f, double deckt, Rect wo) => c.drawRect(
    wo,
    Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, r, [f.withValues(alpha: deckt), f.withValues(alpha: deckt * 0.35), f.withValues(alpha: 0)], const [0, 0.45, 1]),
  );

  static void _schnee(Canvas c, double uhr) {
    final p = Paint()..color = const Color(0xCCEAF1FF);
    for (var i = 0; i < 60; i++) {
      final v = 2.2 + (i * 31 % 17) / 9, y = (i * 23.7 + uhr * v) % 78 - 78;
      c.drawCircle(Offset((i * 41.3) % 220 - 60 + math.sin(uhr * 0.6 + i) * 1.4, y - 0.4), 0.22 + (i % 4) * 0.09, p);
    }
  }

  static void _maleHaus(Stift s) {
    final c = s.c;
    // Der Himmel über dem Dach, dann das Dach mit einer dicken Decke Schnee.
    c.drawRect(const Rect.fromLTRB(-80, -120, 180, 4), Paint()..shader = ui.Gradient.linear(const Offset(0, -90), const Offset(0, 4), const [Color(0xFF0A1024), Color(0xFF26335A)]));
    for (var i = 0; i < 46; i++) {
      s.kreis(Offset(s.z.zwischen(-60, 160), s.z.zwischen(-110, -12)), s.z.zwischen(0.1, 0.3), const Color(0xAAFFF3D6));
    }
    final schnee = Path()..moveTo(-80, 6);
    for (var x = -80.0; x < 180; x += 13) {
      schnee.quadraticBezierTo(x + 6.5, -3.4 - s.z.zwischen(0, 1.6), x + 13, -1.2);
    }
    schnee
      ..lineTo(180, 6)
      ..close();
    s.koerper(schnee, const Color(0xFFD9E4F4), h: 0.8, glanz: 0.2, tief: 0.2);
    // Die Decke mit ihren Balken, der Boden, darunter der Keller mit den warmen Rohren.
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-80, 4, 180, _decke)), const Color(0xFF4A3020), h: 0.8);
    for (var x = -76.0; x < 180; x += 11) {
      maleHolz(s, eckPfad(Offset(x, 8), 4.4, 5, 0.3), const Color(0xFF6A4428), h: 0.4);
    }
    // Links grün mit Regalen voller Bücher, rechts rot mit goldenen Streifen.
    c
      ..drawRect(const Rect.fromLTRB(-80, _decke, _links + 1, _boden), Paint()..color = const Color(0xFF2C4438))
      ..drawRect(const Rect.fromLTRB(_rechts - 1, _decke, 180, _boden), Paint()..color = const Color(0xFF5A2028));
    for (var x = 54.0; x < 180; x += 5.2) {
      s
        ..strich(Offset(x, _decke), Offset(x, _boden - 14), const Color(0x22F0C878), 1.5)
        ..strich(Offset(x + 2.2, _decke), Offset(x + 2.2, _boden - 14), const Color(0x44F0C878), 0.16);
    }
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-80, _boden - 12, _links, _boden)), const Color(0xFF4B3222), h: 0.4);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(_rechts, _boden - 13, 180, _boden)), const Color(0xFF5E3626), h: 0.4);
    for (var x = -78.0; x < 180; x += 9) {
      if (x > 40 && x < 54) continue;
      s.linie(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 1.4, _boden - 10.4, 6.2, 8), const Radius.circular(0.4))), const Color(0x55180C06), 0.3);
    }
    _regal(s, const Rect.fromLTRB(-26, 17, 10, 47));
    // Der Ofen und das Sofa im Salon, am Rand auch noch ein Farn.
    _salon(s);
    _kontor(s);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(-80, _boden, 180, _boden + 4)), const Color(0xFF7A5030), h: 0.8);
    c.drawRect(const Rect.fromLTRB(-80, _boden + 4, 180, 170), Paint()..shader = ui.Gradient.linear(const Offset(0, 64), const Offset(0, 120), const [Color(0xFF231A18), Color(0xFF0C0808)]));
    for (final (y, d) in const [(71.0, 3.4), (78.0, 2.4)]) {
      s.koerper(Path()..addRect(Rect.fromLTRB(-80, y - d / 2, 180, y + d / 2)), const Color(0xFF9A5C34), h: 0.8, glanz: 0.5, tief: 0.4);
      for (var x = -70.0; x < 180; x += 27) {
        s.koerper(eckPfad(Offset(x + y % 7, y), 2, d + 1.6, 0.4), const Color(0xFF6E4024), h: 0.4, glanz: 0.4);
      }
    }
    for (var y = 88.0; y < 150; y += 6) {
      for (var x = -80.0 + (y % 12 == 4 ? 5 : 0); x < 180; x += 10) {
        s.linie(Path()..addRect(Rect.fromLTWH(x, y, 10, 6)), const Color(0x33604A40), 0.3);
      }
    }
  }

  static void _regal(Stift s, Rect r) {
    maleHolz(s, Path()..addRect(r), const Color(0xFF3A2416), h: 1);
    for (var y = r.top + 9; y <= r.bottom + 0.1; y += 9.7) {
      var x = r.left + 1.4;
      while (x < r.right - 3) {
        final b = s.z.zwischen(1.6, 2.8), h = s.z.zwischen(6.2, 7.8);
        s
          ..koerper(eckPfad(Offset(x + b / 2, y - h / 2), b, h, 0.2), const [Color(0xFF7A2E2A), Color(0xFF3D5A78), Color(0xFF8A6A3A), Color(0xFF3F6146)][s.z.zwischen(0, 3.99).floor()], h: 0.2, glanz: 0.14)
          ..koerper(eckPfad(Offset(x + b / 2, y - h * 0.62), b * 0.7, 1.3, 0.1), const Color(0xFFEADBB4), h: 0.05, glanz: 0.05);
        x += b + 0.15;
      }
      maleHolz(s, Path()..addRect(Rect.fromLTRB(r.left, y, r.right, y + 0.9)), const Color(0xFF6A4428), h: 0.4);
    }
  }

  static void _kontor(Stift s) {
    // Ein Kalender, auf dem nur Zahlen stehen, und darunter der Tisch mit der Rechenmaschine.
    s
      ..papier(eckPfad(const Offset(37, 24), 8, 10, 0.2), const Color(0xFFEFE3C6), h: 0.3)
      ..schrift(const Rect.fromLTWH(34, 23, 6, 5), 4, const Color(0xAA3A2A20))
      ..koerper(eckPfad(const Offset(37, 20.4), 8, 2.6, 0.2), const Color(0xFF8E2A2A), h: 0.1);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(12.6, 45, 15, _boden)), const Color(0xFF5E3A20), h: 0.6);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(26, 45, 28.4, _boden)), const Color(0xFF5E3A20), h: 0.6);
    maleHolz(s, eckPfad(const Offset(20.5, 44.4), 20, 2.2, 0.3), const Color(0xFF7C4E2C), h: 0.8);
    s
      ..koerper(
        Path()
          ..moveTo(21.8, 43.4)
          ..lineTo(22.6, 37.6)
          ..lineTo(28.4, 37.6)
          ..lineTo(29.6, 43.4)
          ..close(),
        const Color(0xFF24282C),
        h: 0.5,
        glanz: 0.4,
      )
      ..koerper(eckPfad(const Offset(25.5, 36.6), 6.6, 1.8, 0.8), const Color(0xFF3A4046), h: 0.3, glanz: 0.5)
      ..papier(eckPfad(const Offset(25.6, 33.6), 3.2, 4.8, 0.2), const Color(0xFFF4EBD4), h: 0.2)
      ..schrift(const Rect.fromLTWH(24.4, 32, 2.4, 3.4), 4, const Color(0xAA2A2420))
      ..metall(kreisPfad(const Offset(30.4, 40), 0.9), messing)
      ..strich(const Offset(29.2, 41), const Offset(30.4, 40), messing, 0.5);
    for (var y = 0; y < 3; y++) {
      for (var x = 0; x < 4; x++) {
        s.kreis(Offset(23.4 + x * 1.5 - y * 0.12, 39.3 + y * 1.4), 0.42, const Color(0xFFE8DCC0));
      }
    }
    // Die Lampe mit dem grünen Schirm.
    s
      ..strich(const Offset(16.4, 43.4), const Offset(16.4, 35.4), messing, 0.8)
      ..metall(ovalPfad(const Offset(16.4, 43.2), 5, 1.2), messing)
      ..koerper(
        Path()
          ..moveTo(12.4, 36)
          ..quadraticBezierTo(16.4, 29.6, 20.4, 36)
          ..close(),
        const Color(0xFF2F8A5C),
        h: 0.4,
        glanz: 0.6,
      )
      ..strich(const Offset(12.8, 36.2), const Offset(20, 36.2), const Color(0xFFFFF0B8), 0.6);
  }

  static void _salon(Stift s) {
    // Ein Spiegel, in dem nichts zu sehen ist, dann das Sofa und der Ofen mit seiner roten Tür.
    s
      ..metall(ovalPfad(const Offset(63.6, 25.6), 10.6, 14.4), messing, h: 0.6)
      ..koerper(ovalPfad(const Offset(63.6, 25.6), 8.6, 12.2), const Color(0xFF6A5560), h: 0, glanz: 0.5, tief: 0.1);
    const samt = Color(0xFF3E5E78);
    s
      ..koerper(
        Path()
          ..moveTo(71, 57)
          ..lineTo(71, 44)
          ..quadraticBezierTo(76, 38.6, 80, 42.4)
          ..quadraticBezierTo(84, 38.6, 84.6, 45)
          ..lineTo(84.6, 57)
          ..close(),
        samt,
        h: 0.8,
      )
      ..koerper(eckPfad(const Offset(77.8, 53.4), 15.6, 5, 1.6), const Color(0xFF4A6C88), h: 0.6, glanz: 0.2);
    for (var x = 74.0; x < 84; x += 3.4) {
      s.kreis(Offset(x, 46), 0.4, const Color(0xFF26405A));
    }
    for (final x in const [71.6, 84.0]) {
      maleHolz(s, eckPfad(Offset(x, 58.4), 1.4, 3.2, 0.3), const Color(0xFF3A2214), h: 0.3);
    }
    s.koerper(Path()..addRect(const Rect.fromLTRB(88.4, _decke, 91.6, 34)), const Color(0xFF26282C), h: 0.8, glanz: 0.4);
    s
      ..koerper(eckPfad(const Offset(90, 46.6), 11, 26, 1.4), const Color(0xFF2E3338), h: 1, glanz: 0.34)
      ..koerper(eckPfad(const Offset(90, 33.6), 13, 2.4, 0.8), const Color(0xFF3A4046), h: 0.6, glanz: 0.5)
      ..metall(eckPfad(const Offset(90, 49), 7.4, 8.4, 0.8), messing, h: 0.3)
      ..koerper(eckPfad(const Offset(90, 49), 6, 7, 0.5), const Color(0xFFE8622A), h: 0, glanz: 0.7);
    for (var x = 87.8; x < 93; x += 1.5) {
      s.strich(Offset(x, 45.8), Offset(x, 52.2), const Color(0xFF241A18), 0.5);
    }
    // Ein Tischchen mit einem Teller, auf dem nichts mehr liegt.
    s
      ..strich(const Offset(108, 48), const Offset(108, _boden), const Color(0xFF4A2C1A), 1)
      ..koerper(ovalPfad(const Offset(108, 47.6), 11, 2), const Color(0xFF7C4E2C), h: 0.5, glanz: 0.3)
      ..koerper(ovalPfad(const Offset(108, 46.8), 5.4, 1), const Color(0xFFF1EADB), h: 0.2, glanz: 0.4);
  }

  /// Die Wand, durchgesägt, mit der geschlossenen Tür darin, von der Kante gesehen.
  static void _maleWand(Stift s) {
    _mauer(s, _decke, _sturz);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(_links - 0.6, _sturz, _rechts + 0.6, _sturz + 1.6)), const Color(0xFF8A5C34), h: 0.5);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(49.3, _sturz + 1.6, 50.7, _boden)), const Color(0xFFA06C3C), h: 0.8);
    s
      ..metall(ovalPfad(const Offset(48.3, 43.6), 1.7, 1), messing)
      ..metall(ovalPfad(const Offset(51.7, 43.6), 1.7, 1), messing);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(_links - 0.6, _boden - 0.7, _rechts + 0.6, _boden)), const Color(0xFF6A4428), h: 0.2);
  }

  static void _mauer(Stift s, double von, double bis) {
    s.koerper(Path()..addRect(Rect.fromLTRB(_links, von, _rechts, bis)), const Color(0xFF9A5A44), h: 0.8, glanz: 0.1);
    for (var y = von + 2; y < bis; y += 2) {
      s.strich(Offset(_links, y), Offset(_rechts, y), const Color(0xAAD8C0A8), 0.2);
      final x = (y ~/ 2).isEven ? 49.4 : 50.6;
      s.strich(Offset(x, y - 2), Offset(x, y), const Color(0xAAD8C0A8), 0.2);
    }
  }

  /// Die Tür schwingt nach hinten in den Salon. Man sieht immer mehr von ihrer Fläche.
  static void _offen(Canvas c, double weit) {
    final s = Stift(c, 29), b = 13.0 * math.sin(weit * 1.25);
    final blatt = Path()
      ..moveTo(50.6, _sturz + 1.6)
      ..lineTo(50.6 + b, _sturz + 1.6 + b * 0.16)
      ..lineTo(50.6 + b, _boden - b * 0.1)
      ..lineTo(50.6, _boden)
      ..close();
    _mauer(s, _decke, _sturz);
    maleHolz(s, blatt, const Color(0xFF9A683A), h: 0.6);
    for (final (o, u) in const [(0.08, 0.42), (0.5, 0.94)]) {
      double y(double t, double x) => ui.lerpDouble(_sturz + 1.6 + x * 0.16, _boden - x * 0.1, t)!;
      final x1 = b * 0.18, x2 = b * 0.82;
      s.linie(
        Path()
          ..moveTo(50.6 + x1, y(o, x1))
          ..lineTo(50.6 + x2, y(o, x2))
          ..lineTo(50.6 + x2, y(u, x2))
          ..lineTo(50.6 + x1, y(u, x1))
          ..close(),
        const Color(0x88402410),
        0.4,
      );
    }
    s.metall(kreisPfad(Offset(50.6 + b * 0.9, 43.6), 0.7), messing);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(_links - 0.6, _sturz, _rechts + 0.6, _sturz + 1.6)), const Color(0xFF8A5C34), h: 0.5);
    maleHolz(s, Path()..addRect(const Rect.fromLTRB(_links - 0.6, _boden - 0.7, _rechts + 0.6, _boden)), const Color(0xFF6A4428), h: 0.2);
  }
}
