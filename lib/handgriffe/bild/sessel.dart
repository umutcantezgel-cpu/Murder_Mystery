import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Heddas Zimmer bei Nacht: der Sessel am Fenster, draußen Schnee und das rote
/// Licht am Mast. Sie sieht hinaus. Je länger man still ist, desto weiter dreht
/// sie den Kopf herein, bis sie einen ansieht. Hundert Einheiten breit, siebzig hoch.
abstract final class Sesselbild {
  static const feld = Rect.fromLTWH(0, 0, 100, 70);

  /// Worauf der Blick ruht, wenn hochkant nicht alles zu sehen ist.
  static const mitte = Offset(47, 38);
  static const _boden = 60.0;
  static const _fenster = Rect.fromLTWH(53, 7, 33, 36);
  static const _kopf = Offset(43, 27.4);

  static ui.Picture? _stehend;

  /// Alles, was sich nie bewegt.
  static ui.Picture get stehend => _stehend ??= () {
    final r = ui.PictureRecorder();
    _raum(Canvas(r));
    return r.endRecording();
  }();

  static void _raum(Canvas c) {
    final s = Stift(c, 41);
    c
      ..drawRect(const Rect.fromLTWH(-80, -60, 260, 120), Paint()..color = const Color(0xFF2C2838))
      ..drawRect(const Rect.fromLTWH(-80, _boden, 260, 90), Paint()..color = const Color(0xFF241A1C));
    // Tapete mit schmalen Streifen.
    for (var x = -80.0; x < 180; x += 4) {
      c.drawRect(Rect.fromLTWH(x, -60, 1.6, 120), Paint()..color = const Color(0x0DFFFFFF));
    }
    // Dielen und Fußleiste.
    for (var x = -80.0; x < 180; x += 7) {
      s.strich(Offset(x, _boden), Offset(50 + (x - 50) * 2.4, 150), const Color(0x44000000), 0.3);
    }
    s
      ..koerper(Path()..addRect(const Rect.fromLTWH(-80, _boden - 2.4, 260, 2.6)), const Color(0xFF3A3040), h: 0.4, kante: 0.1)
      // Teppich unter dem Sessel.
      ..koerper(ovalPfad(const Offset(42, 65), 62, 11), const Color(0xFF5A2B3A), h: 0, glanz: 0.05, kante: 0.3)
      ..linie(ovalPfad(const Offset(42, 65), 56, 9), const Color(0x55E9C46A), 0.35);
    // Links das Regal: Hier standen einmal hundert Kontobücher. Zwei sind noch
    // da, sonst sind es Tonbänder in Schachteln und viel Platz.
    s.koerper(Path()..addRect(const Rect.fromLTWH(-4, 6, 25, 52)), const Color(0xFF33231D), h: 0.8);
    const pappe = [Color(0xFF8C7A5C), Color(0xFF5E6B78), Color(0xFF7A5148), Color(0xFFA08F72), Color(0xFF4C5A4E)];
    for (var y = 0; y < 4; y++) {
      final unten = 18.0 + y * 12.6;
      c.drawRect(Rect.fromLTWH(-3, unten - 10.6, 23, 10.6), Paint()..color = const Color(0xFF150F10));
      if (y == 1) {
        for (var i = 0; i < 2; i++) {
          s.koerper(Path()..addRect(Rect.fromLTWH(11.4 + i * 1.9, unten - 8.8, 1.7, 8.8)), ton(const Color(0xFF4F3A55), i * 0.08), h: 0, kante: 0.12);
          c.drawRect(Rect.fromLTWH(11.8 + i * 1.9, unten - 6.6, 0.9, 1.2), Paint()..color = const Color(0xCCE8DCC0));
        }
      } else {
        // Jedes Brett ist anders weit gefüllt.
        final ende = const [18.6, 0.0, 12.0, 16.4][y];
        var x = -2.4, i = y;
        while (x < ende) {
          final breite = s.z.zwischen(1.9, 2.9), hoch = s.z.zwischen(6.4, 8.6);
          s.koerper(Path()..addRect(Rect.fromLTWH(x, unten - hoch, breite, hoch)), ton(pappe[i++ % pappe.length], s.z.zwischen(-0.16, 0.04)), h: 0, kante: 0.12);
          c.drawRect(Rect.fromLTWH(x + 0.4, unten - hoch * 0.8, breite - 0.8, 1.5), Paint()..color = const Color(0x88EFE6D2));
          x += breite + 0.18;
        }
      }
      s.strich(Offset(-3.4, unten + 0.5), Offset(20.4, unten + 0.5), const Color(0xFF4A3329), 1.1);
    }
    // Fensterrahmen; das Glas malt [draussen].
    s
      ..koerper(Path()..addRect(_fenster.inflate(1.8)), const Color(0xFFCFC6B8), h: 0.6, glanz: 0.05, tief: 0.4)
      ..koerper(Path()..addRect(Rect.fromLTWH(_fenster.left - 3.4, _fenster.bottom + 1.4, _fenster.width + 6.8, 1.9)), const Color(0xFFDDD4C6), h: 0.8, tief: 0.35);
  }

  /// Was hinter der Scheibe ist: der Hang, die Stadt, der Mast und der Schnee.
  static void draussen(Canvas c, double uhr) {
    c
      ..save()
      ..clipRect(_fenster)
      ..drawRect(_fenster, Paint()..shader = ui.Gradient.linear(_fenster.topCenter, _fenster.bottomCenter, const [Color(0xFF101A33), Color(0xFF33456B)]));
    final hang = Path()
      ..moveTo(_fenster.left, 33)
      ..quadraticBezierTo(62, 31, 70, 23.5)
      ..quadraticBezierTo(78, 20, 87, 29)
      ..lineTo(87, 44)
      ..lineTo(_fenster.left, 44)
      ..close();
    c.drawPath(hang, Paint()..color = const Color(0xFFB9C7DF));
    for (var i = 0; i < 26; i++) {
      final z = (i * 37 % 100) / 100, x = _fenster.left + 1 + z * 31, y = 35.5 + (i * 53 % 100) / 100 * 6;
      c.drawCircle(Offset(x, y), 0.24, Paint()..color = Color.lerp(const Color(0x99FFD98A), const Color(0xFFFFE9B0), (i % 5) / 5)!);
    }
    const fuss = Offset(74, 22.2), spitze = Offset(74, 10.5);
    final eisen = Paint()..color = const Color(0xFF1B2233)..strokeWidth = 0.35;
    c
      ..drawLine(fuss.translate(-1.5, 0), spitze, eisen)
      ..drawLine(fuss.translate(1.5, 0), spitze, eisen);
    for (var i = 1; i < 6; i++) {
      final t = i / 6, b = 1.5 * (1 - t), y = ui.lerpDouble(fuss.dy, spitze.dy, t)!;
      c.drawLine(Offset(74 - b, y), Offset(74 + b, y - 1.2), eisen);
    }
    // Das rote Licht: an, aus, geduldig.
    final an = 0.25 + 0.75 * math.pow(math.max(0, math.sin(uhr * 1.6)), 0.6).toDouble();
    c
      ..drawCircle(spitze, 3.4, Paint()..shader = ui.Gradient.radial(spitze, 3.4, [const Color(0xFFFF4A3A).withValues(alpha: 0.55 * an), const Color(0x00FF4A3A)]))
      ..drawCircle(spitze, 0.5, Paint()..color = Color.lerp(const Color(0xFF6A1C1A), const Color(0xFFFF7A66), an)!);
    for (var i = 0; i < 70; i++) {
      final tempo = 1.7 + (i * 29 % 100) / 60, x = _fenster.left + ((i * 61 % 100) / 100 * 36 + math.sin(uhr * 0.5 + i) * 1.1) % 34, y = _fenster.top + ((i * 17 % 100) / 100 * 40 + uhr * tempo) % 38;
      c.drawCircle(Offset(x, y), 0.16 + (i % 4) * 0.07, Paint()..color = Colors.white.withValues(alpha: 0.5 + (i % 3) * 0.15));
    }
    c.restore();
    final s = Stift(c, 3), m = _fenster.center;
    s
      ..strich(Offset(m.dx, _fenster.top), Offset(m.dx, _fenster.bottom), const Color(0xFFC6BDAF), 1)
      ..strich(Offset(_fenster.left, 22), Offset(_fenster.right, 22), const Color(0xFFC6BDAF), 0.8);
    // Schnee auf dem Sims, von außen.
    c.drawPath(
      Path()
        ..moveTo(_fenster.left, _fenster.bottom)
        ..quadraticBezierTo(60, _fenster.bottom - 2.2, 68, _fenster.bottom - 1)
        ..quadraticBezierTo(78, _fenster.bottom - 2.6, _fenster.right, _fenster.bottom)
        ..close(),
      Paint()..color = const Color(0xFFDDE6F4),
    );
    for (final links in [true, false]) {
      final x = links ? _fenster.left - 4.6 : _fenster.right + 4.6, f = links ? 1.0 : -1.0;
      s.koerper(
        Path()
          ..moveTo(x - f * 1.6, 3.6)
          ..lineTo(x + f * 5.4, 3.6)
          ..quadraticBezierTo(x + f * 4.6, 24, x + f * 2, 47)
          ..lineTo(x - f * 2.2, 47)
          ..close(),
        const Color(0xFF4C3E63),
        h: 0.7,
      );
      for (var i = 0; i < 3; i++) {
        s.linie(
          Path()
            ..moveTo(x + f * (0.4 + i * 1.6), 4)
            ..quadraticBezierTo(x + f * (0.2 + i * 1.3), 26, x + f * (-0.8 + i * 1), 46.6),
          const Color(0x44140C20),
          0.35,
        );
      }
    }
  }

  /// Der Sessel mit Hedda. [wo] 0: Sie sieht hinaus, 1: Sie sieht einen an.
  /// [weg]: Sie hat gerade genug gehört und dreht sich zurück. [gibt] 0 bis 1:
  /// Sie hält einem etwas hin.
  static void hedda(Canvas c, double uhr, {required double wo, double weg = 0, double gibt = 0}) {
    final s = Stift(c, 9), atem = math.sin(uhr * 1.1) * 0.16;
    const stoff = Color(0xFF6E3444), jacke = Color(0xFF7C6A9A), haut = Color(0xFFE6BFA2), haar = Color(0xFFD9D5CE);
    // Rückenlehne mit Ohren.
    s
      ..koerper(
        Path()
          ..moveTo(28.5, 60)
          ..quadraticBezierTo(25.5, 34, 30, 21)
          ..quadraticBezierTo(41, 14.5, 53, 20)
          ..quadraticBezierTo(57, 34, 55, 60)
          ..close(),
        stoff,
        h: 1,
      )
      ..linie(
        Path()
          ..moveTo(31, 56)
          ..quadraticBezierTo(29, 34, 32.4, 23.4)
          ..quadraticBezierTo(42, 18, 51, 22.4)
          ..quadraticBezierTo(54, 34, 52.6, 56),
        const Color(0x55F0C9B0),
        0.3,
      );
    // Oberkörper in der Strickjacke.
    c
      ..save()
      ..translate(0, -atem);
    s
      ..koerper(
        Path()
          ..moveTo(33.4, 55)
          ..quadraticBezierTo(32.4, 40, 37, 36.4)
          ..quadraticBezierTo(43, 33.6, 49, 36.4)
          ..quadraticBezierTo(53.4, 41, 52, 55)
          ..close(),
        jacke,
        h: 0.6,
      )
      ..koerper(
        Path()
          ..moveTo(40.2, 35)
          ..lineTo(43, 41)
          ..lineTo(46, 35)
          ..close(),
        const Color(0xFFF1EADC),
        h: 0,
      );
    for (var i = 0; i < 3; i++) {
      s.kreis(Offset(43, 43 + i * 3.4), 0.42, const Color(0xFFE9D9B0));
    }
    _gesicht(c, s, uhr, wo, weg, haut, haar);
    c.restore();
    // Armlehnen, Decke, Hände.
    for (final x in const [30.0, 54.0]) {
      s.koerper(eckPfad(Offset(x, 53), 6.6, 15, 2.6), ton(stoff, 0.05), h: 0.8);
    }
    s
      ..koerper(
        Path()
          ..moveTo(32.6, 51)
          ..quadraticBezierTo(42, 47.8, 52, 51)
          ..quadraticBezierTo(54.4, 58, 52.6, 66)
          ..quadraticBezierTo(42, 69, 32, 66)
          ..quadraticBezierTo(30.6, 58, 32.6, 51)
          ..close(),
        const Color(0xFF8E7BB0),
        h: 0.7,
      )
      ..linie(
        Path()
          ..moveTo(33, 55)
          ..quadraticBezierTo(42, 52.4, 52.4, 55),
        const Color(0x55FFFFFF),
        0.4,
      );
    // Erst liegen die Hände übereinander, dann gehen sie auf, zuletzt hält die eine den Streifen her.
    final auf = Curves.easeInOut.transform(((wo - 0.5) * 2).clamp(0.0, 1.0)) * (1 - weg), hoch = Curves.easeInOut.transform(gibt);
    final a = Offset(40.6 - auf * 2.4, 50.6), b = Offset(44 + auf * 2.6 - hoch * 1, 50.4 - hoch * 5);
    s
      ..strang(
        Path()
          ..moveTo(35, 43)
          ..quadraticBezierTo(33.8, 49, a.dx - 1, a.dy),
        jacke,
        4.2,
      )
      ..strang(
        Path()
          ..moveTo(50.6, 43)
          ..quadraticBezierTo(52 - hoch, 49 - hoch * 2, b.dx + 1, b.dy),
        jacke,
        4.2,
      );
    if (hoch > 0) {
      final p = gedreht(eckPfad(Offset.zero, 1.7, 9), -0.12 + math.sin(uhr * 1.3) * 0.02, b.translate(-1.4, -3.4));
      s.koerper(p, const Color(0xFFF7EFD9), h: 0.7, glanz: 0.1);
      for (var i = 0; i < 4; i++) {
        s.strich(b.translate(-2 + i * 0.14, -6.4 + i * 1.6), b.translate(-0.9 + i * 0.14, -6.5 + i * 1.6), const Color(0x99402C5A), 0.22);
      }
    }
    s
      ..koerper(ovalPfad(a, 3.2, 2.3), haut, h: 0.4)
      ..koerper(ovalPfad(b, 3.2, 2.3), haut, h: 0.4);
  }

  /// Der Kopf als Kugel: Alles darauf wandert mit der Drehung.
  static void _gesicht(Canvas c, Stift s, double uhr, double wo, double weg, Color haut, Color haar) {
    // Hinaus sieht sie nach rechts zum Fenster, herein ein wenig nach links zu dir.
    final dreh = ui.lerpDouble(1.18, -0.16, Curves.easeInOut.transform((wo * (1 - 0.55 * weg)).clamp(0.0, 1.0)))! + math.sin(uhr * 0.4) * 0.025;
    const r = 5.6;
    double x(double w) => _kopf.dx + math.sin(dreh + w) * r;
    bool vorn(double w) => math.cos(dreh + w) > 0.08;
    double schmal(double w) => math.cos(dreh + w).clamp(0.0, 1.0);
    // Der Dutt sitzt hinten und oben.
    s.koerper(kreisPfad(Offset(_kopf.dx - math.sin(dreh) * 4.6, _kopf.dy - 6.2), 2.7), haar, h: 0.4, tief: 0.16);
    s
      ..koerper(eckPfad(_kopf.translate(0, 6.6), 4, 5, 1.4), ton(haut, -0.12), h: 0)
      ..koerper(ovalPfad(_kopf, r * 2, r * 2.22), haut, h: 0.5, tief: 0.2);
    // Haar: eine Kappe, vorn frei, wo das Gesicht ist.
    c
      ..save()
      ..clipPath(ovalPfad(_kopf, r * 2.12, r * 2.36));
    final gesicht = Path()..addOval(Rect.fromCenter(center: Offset(x(0) + math.sin(dreh) * 0.4, _kopf.dy + 1.9), width: r * (0.9 + 1.0 * schmal(0)), height: r * 2.1));
    s.koerper((Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(ovalPfad(_kopf, r * 2.16, r * 2.4), Offset.zero)
        ..addPath(gesicht, Offset.zero)), haar, h: 0, tief: 0.14, kante: 0.1);
    c.restore();
    // Brille, Augen, Nase, Mund.
    final zu = math.sin(uhr * 0.7) > 0.985 ? 1.0 : 0.0;
    for (final w in const [-0.46, 0.46]) {
      if (!vorn(w)) continue;
      final o = Offset(x(w), _kopf.dy + 0.5), b = 2.9 * schmal(w);
      s.linie(ovalPfad(o, b, 2.7), const Color(0xFF6A5130), 0.32);
      c.drawOval(Rect.fromCenter(center: o, width: b, height: 2.7), Paint()..color = const Color(0x22CFE6FF));
      zu > 0 ? s.strich(o.translate(-b * 0.25, 0.1), o.translate(b * 0.25, 0.1), const Color(0xFF5A4438), 0.24) : s.kreis(o.translate(math.sin(dreh) * 0.25, 0.1), 0.42, const Color(0xFF31425A));
      s.strich(o.translate(-b * 0.36, -2), o.translate(b * 0.36, -2.1), const Color(0xAAC9C2B8), 0.34);
    }
    if (vorn(0)) {
      s.strich(Offset(x(-0.16), _kopf.dy + 0.2), Offset(x(0.16), _kopf.dy + 0.2), const Color(0xFF6A5130), 0.28);
      final n = Offset(x(0) + math.sin(dreh) * 0.15, _kopf.dy + 2.2);
      s.koerper(ovalPfad(n, 1.2, 1.5), ton(haut, 0.05), h: 0, tief: 0.2);
      final froh = Curves.easeIn.transform(wo) * (1 - weg), m = Offset(x(0), _kopf.dy + 4.3), bm = 1.5 * schmal(0) + 0.3;
      s.linie(
        Path()
          ..moveTo(m.dx - bm, m.dy)
          ..quadraticBezierTo(m.dx, m.dy + 0.2 + froh * 0.7, m.dx + bm, m.dy - froh * 0.1),
        const Color(0xFF8E4A44),
        0.34,
      );
    }
    // Falten: Hundert Jahre, fein gezeichnet.
    for (final (w, dy) in const [(-0.95, 1.4), (-0.85, 2.2), (0.95, 1.4), (0.85, 2.2)]) {
      if (vorn(w)) s.strich(Offset(x(w) - 0.4, _kopf.dy + dy), Offset(x(w) + 0.3, _kopf.dy + dy + 0.2), const Color(0x55835040), 0.16);
    }
  }

  /// Die Stehlampe rechts hinter dem Sessel und ihr Licht über allem.
  static void licht(Canvas c, double hell) {
    final s = Stift(c, 15);
    s
      ..strich(const Offset(25, 62), const Offset(25, 20), const Color(0xFF6B5630), 0.8)
      ..koerper(ovalPfad(const Offset(25, 62.4), 6, 1.6), const Color(0xFF5B4826), h: 0.4)
      ..koerper(
        Path()
          ..moveTo(21.4, 12)
          ..lineTo(28.6, 12)
          ..lineTo(31.4, 20.6)
          ..lineTo(18.6, 20.6)
          ..close(),
        const Color(0xFFF3C878),
        h: 0.4,
        glanz: 0.35,
      );
    const o = Offset(25, 20);
    c
      ..drawCircle(o, 52, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 52, [Color.fromRGBO(255, 190, 100, 0.2 + 0.16 * hell), const Color(0x00FFB95E)]))
      ..drawRect(const Rect.fromLTWH(-80, -60, 260, 210), Paint()..shader = ui.Gradient.radial(const Offset(42, 34), 92, const [Color(0x00000000), Color(0x55040309), Color(0xD9040309)], const [0.3, 0.62, 1]));
  }
}
