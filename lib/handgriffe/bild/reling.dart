import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Das Deck der „Esperanza“ von unten gesehen: Ein Mann ohne Jacke steht an der
/// Reling und liest eine Karte. Je länger man still ist, desto weiter hebt er
/// den Kopf, und am Ende eine Lampe. Hundert Einheiten breit, siebzig hoch.
abstract final class Relingbild {
  static const mitte = Offset(48, 35);
  static const _kopf = Offset(47, 24.4);

  static ui.Picture? _wand;

  /// Alles hinter ihm, was sich nie bewegt: weiße Aufbauten, Bullauge, Lampe.
  static ui.Picture get wand => _wand ??= () {
    final r = ui.PictureRecorder(), c = Canvas(r), s = Stift(c, 17);
    s.koerper(Path()..addRect(const Rect.fromLTWH(60, -80, 160, 170)), const Color(0xFFAEB7C6), h: 1, glanz: 0.04, tief: 0.3, kante: 0.3);
    for (var y = -72.0; y < 70; y += 13) {
      s.strich(Offset(60, y), Offset(220, y), const Color(0x33202A3C), 0.3);
      for (var x = 62.0; x < 180; x += 4) {
        c.drawCircle(Offset(x, y + 0.9), 0.24, Paint()..color = const Color(0x44202A3C));
      }
    }
    // Rost läuft unter dem Bullauge herunter.
    s
      ..koerper(kreisPfad(const Offset(79, 24), 8.4), const Color(0xFFB08A3C), h: 0.6, glanz: 0.3, tief: 0.35, kante: 0.3)
      ..kreis(const Offset(79, 24), 6.6, const Color(0xFFFFD78E))
      ..kreis(const Offset(77.6, 22.4), 4.6, const Color(0x55FFF6DC));
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4 + 0.2;
      s.kreis(const Offset(79, 24) + Offset(math.cos(w), math.sin(w)) * 7.5, 0.5, const Color(0xFF6E5220));
    }
    for (final (x, l) in const [(75.0, 9.0), (77.4, 15.0), (82.0, 7.0)]) {
      c.drawRect(Rect.fromLTWH(x, 32.4, 0.9, l), Paint()..shader = ui.Gradient.linear(Offset(x, 32), Offset(x, 32 + l), const [Color(0x998A4632), Color(0x008A4632)]));
    }
    // Die Deckslampe an ihrem Arm.
    s
      ..strich(const Offset(60, 3), const Offset(50, 3), const Color(0xFF3B4250), 1.2)
      ..koerper(
        Path()
          ..moveTo(46, 7)
          ..quadraticBezierTo(50, 0.4, 54, 7)
          ..close(),
        const Color(0xFF4A5568),
        h: 0.4,
      )
      ..koerper(ovalPfad(const Offset(50, 7.4), 6, 2.6), const Color(0xFFFFE9B8), h: 0);
    return r.endRecording();
  }();

  /// Der Hafen, der hinter ihm wegfährt, und der Schnee.
  static void draussen(Canvas c, double uhr) {
    const ganz = Rect.fromLTWH(-120, -90, 340, 260);
    c.drawRect(ganz, Paint()..shader = ui.Gradient.linear(const Offset(0, -40), const Offset(0, 48), const [Color(0xFF070C1A), Color(0xFF1C2844), Color(0xFF33415F)], const [0, 0.7, 1]));
    final weg = uhr * 0.5;
    for (var i = 0; i < 34; i++) {
      final b = 5.0 + (i * 37 % 9), h = 3.0 + (i * 53 % 11), x = (i * 8.6 - weg) % 292 - 110;
      c.drawRect(Rect.fromLTWH(x, 48 - h, b, h), Paint()..color = i.isEven ? const Color(0xFF111A2E) : const Color(0xFF18233A));
      for (var k = 0; k < 3; k++) {
        if ((i * 7 + k * 5) % 4 != 0) c.drawRect(Rect.fromLTWH(x + 1 + k * (b - 2) / 3, 48 - h * (0.3 + 0.2 * k), 0.6, 0.8), Paint()..color = const Color(0xCCFFD28A));
      }
    }
    c.drawRect(const Rect.fromLTWH(-120, 48, 340, 130), Paint()..shader = ui.Gradient.linear(const Offset(0, 48), const Offset(0, 90), const [Color(0xFF26344F), Color(0xFF0B1322)]));
    for (var i = 0; i < 34; i++) {
      final x = (i * 23.7 - uhr * (1 + i % 3)) % 260 - 100, y = 49.5 + (i * 17 % 30);
      c.drawLine(Offset(x, y), Offset(x + 3 + i % 6, y), Paint()..strokeWidth = 0.26..color = (i % 4 == 0 ? const Color(0xFFFFCF8A) : const Color(0xFF9DB2D6)).withValues(alpha: 0.35));
    }
  }

  static void schnee(Canvas c, double uhr) {
    for (var i = 0; i < 110; i++) {
      final tempo = 4 + (i * 29 % 100) / 22, x = ((i * 61.3) % 200 - uhr * 2.2 + math.sin(uhr * 0.5 + i) * 1.6) % 200 - 50, y = ((i * 17.9) % 130 + uhr * tempo) % 130 - 40;
      c.drawCircle(Offset(x, y), 0.22 + (i % 4) * 0.13, Paint()..color = Colors.white.withValues(alpha: 0.45 + (i % 3) * 0.15));
    }
  }

  /// Arne an der Reling. [wo] 0: Er liest, 1: Er sieht herunter. [weg]: Er hat
  /// etwas gehört und hält die Karte fest. [gibt] 0 bis 1: Er hebt die Lampe,
  /// [hell] sagt, ob sie gerade leuchtet.
  static void arne(Canvas c, double uhr, {required double wo, double weg = 0, double gibt = 0, double hell = 0}) {
    final s = Stift(c, 5), atem = math.sin(uhr * 1.2) * 0.2, blick = Curves.easeInOut.transform(wo.clamp(0.0, 1.0)) * (1 - weg * 0.7);
    const pulli = Color(0xFF27405E), haut = Color(0xFFE8B98F), haar = Color(0xFF5B3A22);
    c
      ..save()
      ..translate(0, -atem);
    // Schultern im dicken Pullover mit Rollkragen. Ohne Jacke: Die hat jetzt ein anderer.
    s.koerper(
      Path()
        ..moveTo(28, 74)
        ..quadraticBezierTo(27, 46, 34, 40)
        ..quadraticBezierTo(47, 34.6, 60, 40)
        ..quadraticBezierTo(67, 46, 66, 74)
        ..close(),
      pulli,
      h: 0.8,
      kante: 0.2,
    );
    for (var i = 0; i < 9; i++) {
      final y = 44.0 + i * 3.4;
      s.linie(
        Path()
          ..moveTo(31, y + 1.4)
          ..quadraticBezierTo(47, y - 1, 63, y + 1.4),
        const Color(0x26FFFFFF),
        0.3,
      );
    }
    s.koerper(eckPfad(const Offset(47, 36.6), 13, 5.6, 2.4), ton(pulli, 0.08), h: 0.4);
    // Schnee auf den Schultern: Er steht schon eine Weile da.
    for (final (x, y, b) in const [(36.0, 39.4, 8.0), (57.6, 39.4, 8.4), (32.4, 42.0, 4.0)]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: b, height: 1.7), Paint()..color = const Color(0xE6F2F6FC));
    }
    _gesicht(c, s, uhr, blick, weg, haut, haar);
    c.restore();
    _reling(c, s);
    // Arme und Hände auf der Reling, dazwischen die Karte.
    final wisch = math.sin(((wo - 0.42) / 0.36).clamp(0.0, 1.0) * math.pi) * (1 - weg), hoch = Curves.easeInOut.transform((gibt * 5).clamp(0.0, 1.0));
    final karte = Offset(44.6, 49.6 - wo * 0.8 - weg * 5);
    final links = Offset(39.6, 50.6 - weg * 5), rechtsUnten = Offset(50, 50.8 - weg * 4.4), auge = _kopf + const Offset(3.6, 3.4), oben = const Offset(69, 17);
    final rechts = Offset.lerp(Offset.lerp(rechtsUnten, auge, wisch)!, oben, hoch)!;
    s
      ..strang(
        Path()
          ..moveTo(31.6, 46)
          ..quadraticBezierTo(29.4, 55, links.dx - 2, links.dy + 1),
        pulli,
        6.2,
      )
      ..strang(
        Path()
          ..moveTo(62.4, 46)
          ..quadraticBezierTo(ui.lerpDouble(65 - wisch * 2, 72, hoch)!, ui.lerpDouble(55 - wisch * 8, 38, hoch)!, rechts.dx + 1.4 * (1 - hoch), rechts.dy + 2),
        pulli,
        6.2,
      );
    // Man sieht nur die Seite mit der Anschrift.
    final k = Offset(karte.dx, karte.dy);
    c
      ..save()
      ..translate(k.dx, k.dy)
      ..rotate(-0.05 + math.sin(uhr * 1.7) * 0.012);
    s.koerper(eckPfad(Offset.zero, 13, 8.6, 0.4), const Color(0xFFF7EFD9), h: 0.6, glanz: 0.12);
    s.strich(const Offset(0.2, -3.2), const Offset(0.2, 3.2), const Color(0x558A7A5C), 0.16);
    for (var i = 0; i < 3; i++) {
      s.strich(Offset(1.4, -0.4 + i * 1.3), Offset(5.4 - i * 0.7, -0.5 + i * 1.3), const Color(0xAA2F3E5A), 0.26);
    }
    s
      ..koerper(eckPfad(const Offset(4.6, -2.5), 2.2, 2.4, 0.1), const Color(0xFFC0392B), h: 0, kante: 0.1)
      ..linie(kreisPfad(const Offset(3.2, -2.3), 1.3), const Color(0x88303A4E), 0.18);
    c.restore();
    for (final (o, d) in [(links, 0.2), (rechts, -0.2 - hoch * 1.1)]) {
      s.koerper(gedreht(ovalPfad(Offset.zero, 5, 4), d, o), haut, h: 0.5, tief: 0.24);
      for (var i = 0; i < 3; i++) {
        s.strich(o + Offset(-1.2 + i * 1.1, -1.6), o + Offset(-1.4 + i * 1.1, 0.4), const Color(0x44733F24), 0.22);
      }
    }
    if (hoch > 0) _lampe(c, s, rechts.translate(0.6, -5.2), hoch, hell);
  }

  static void _lampe(Canvas c, Stift s, Offset o, double da, double hell) {
    if (hell > 0) {
      c.drawCircle(o, 46, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 46, [const Color(0xFFFFF1C8).withValues(alpha: 0.95 * hell), const Color(0xFFFFC872).withValues(alpha: 0.3 * hell), const Color(0x00FFC872)], const [0, 0.22, 1]));
    }
    s
      ..strich(o.translate(0, 5), o.translate(0, 2.4), const Color(0xFF2A303C), 1.6)
      ..koerper(eckPfad(o, 7.4, 6.6, 1.4), const Color(0xFF3B4454), h: 0.5, glanz: 0.25)
      ..kreis(o, 2.6, Color.lerp(const Color(0xFF7E8798), const Color(0xFFFFFBEA), hell)!);
    if (hell > 0.05) {
      for (var i = 0; i < 8; i++) {
        final w = i * math.pi / 4, d = Offset(math.cos(w), math.sin(w)), q = Offset(-d.dy, d.dx) * 0.34;
        c.drawPath(Path()..addPolygon([o + q, o + d * (i.isEven ? 17 : 8), o - q], true), Paint()..color = const Color(0xFFFFF6DC).withValues(alpha: 0.7 * hell));
      }
    }
  }

  static void _reling(Canvas c, Stift s) {
    // Unter dem Deck beginnt die Bordwand, blau mit einem weißen Streifen.
    c
      ..drawRect(const Rect.fromLTWH(-120, 73, 340, 100), Paint()..shader = ui.Gradient.linear(const Offset(0, 73), const Offset(0, 120), const [Color(0xFF2C3D62), Color(0xFF141D33)]))
      ..drawRect(const Rect.fromLTWH(-120, 73, 340, 2.2), Paint()..color = const Color(0xFFC9D1DE));
    for (var x = -118.0; x < 220; x += 5) {
      c.drawCircle(Offset(x, 80), 0.3, Paint()..color = const Color(0x55A9B8D6));
    }
    for (final y in const [61.0, 70.0]) {
      s.strang(Path()..moveTo(-100, y)..lineTo(200, y), const Color(0xFFD5DBE6), 1.1);
    }
    for (var x = -96.0; x < 200; x += 24) {
      s.strang(Path()..moveTo(x, 54)..lineTo(x, 74), const Color(0xFFD5DBE6), 1.6);
    }
    s.koerper(Path()..addRect(const Rect.fromLTWH(-100, 53, 300, 3.2)), const Color(0xFF8A5C36), h: 0.8, glanz: 0.2);
    // Schnee liegt auf dem Handlauf, nur nicht dort, wo er lehnt.
    for (final (a, b) in const [(-100.0, 31.0), (62.0, 200.0)]) {
      final p = Path()..moveTo(a, 53.4);
      for (var x = a; x < b; x += 6) {
        p.quadraticBezierTo(x + 3, 51.2 - (x * 7 % 5) * 0.2, math.min(b, x + 6), 52.4);
      }
      p
        ..lineTo(b, 53.6)
        ..close();
      c.drawPath(p, Paint()..color = const Color(0xFFF2F6FC));
    }
  }

  static void _gesicht(Canvas c, Stift s, double uhr, double blick, double weg, Color haut, Color haar) {
    // Wer liest, neigt den Kopf: Alles darin rutscht nach unten und wird kürzer.
    final neig = 1 - blick, o = _kopf.translate(-1.2 * neig + weg * 0.6 * math.sin(uhr * 9), 2.6 * neig), t = 2.6 * neig;
    s
      ..koerper(eckPfad(const Offset(47, 33), 7, 7, 2), ton(haut, -0.16), h: 0)
      ..koerper(ovalPfad(o, 14.6, 17.4 - neig * 0.8), haut, h: 0.6, tief: 0.24);
    for (final d in const [-1.0, 1.0]) {
      s.koerper(ovalPfad(o.translate(d * 7.4, 1.2 - neig), 2, 3.6), ton(haut, -0.05), h: 0, kante: 0.1);
    }
    // Haare, vom Wind nach einer Seite, mit Schnee darin.
    final haarlinie = -3.4 + t * 0.9;
    s.koerper(
      Path()
        ..moveTo(o.dx - 7.6, o.dy + 0.4)
        ..quadraticBezierTo(o.dx - 9.4, o.dy - 9.6, o.dx - 1.6, o.dy - 10.8)
        ..quadraticBezierTo(o.dx + 8.6, o.dy - 11.4, o.dx + 7.8, o.dy + 0.2)
        ..quadraticBezierTo(o.dx + 7, o.dy + haarlinie, o.dx + 3.4, o.dy + haarlinie - 0.8)
        ..quadraticBezierTo(o.dx + 0.6, o.dy + haarlinie + 1.4, o.dx - 2.6, o.dy + haarlinie - 0.6)
        ..quadraticBezierTo(o.dx - 6.4, o.dy + haarlinie - 0.4, o.dx - 7.6, o.dy + 0.4)
        ..close(),
      haar,
      h: 0.3,
      glanz: 0.12,
    );
    for (final (x, y) in const [(-4.6, -8.2), (-3.2, -9.2), (-1.4, -9.9), (0.6, -9.4), (2.4, -10.0), (3.8, -8.9), (5.2, -7.6), (0.4, -7.2), (-6.2, -5.4), (-2.6, -7.1), (6.4, -5.0)]) {
      s.kreis(o.translate(x, y), 0.2 + ((x * 7).abs() % 3) * 0.1, const Color(0xE6F6F9FF));
    }
    // Bartschatten.
    c
      ..save()
      ..clipPath(ovalPfad(o, 14.4, 17.2 - neig * 0.8))
      ..drawOval(Rect.fromCenter(center: o.translate(0, 8 + t * 0.4), width: 13, height: 9), Paint()..color = const Color(0x2E3A2616))
      ..restore();
    final y = o.dy + 0.2 + t * 0.7, zu = (neig * 1.25).clamp(0.0, 1.0), blinzelt = math.sin(uhr * 0.8) > 0.98 ? 1.0 : zu;
    for (final d in const [-1.0, 1.0]) {
      final a = Offset(o.dx + d * 3.1, y);
      // Gesenkte Lider beim Lesen, sonst braune Augen.
      if (blinzelt > 0.6) {
        s.linie(
          Path()
            ..moveTo(a.dx - 1.3, a.dy)
            ..quadraticBezierTo(a.dx, a.dy + 0.8, a.dx + 1.3, a.dy),
          const Color(0xFF5A3A28),
          0.4,
        );
      } else {
        c.drawOval(Rect.fromCenter(center: a, width: 2.7, height: 1.9 * (1 - blinzelt * 0.6)), Paint()..color = const Color(0xFFFBF6EC));
        s
          ..kreis(a.translate(0, 0.1 + zu * 0.4), 0.72, const Color(0xFF4A3020))
          ..kreis(a.translate(0.25, -0.15), 0.2, Colors.white);
      }
      final braue = -2.5 + t * 0.12;
      s.strich(Offset(a.dx - 1.6, a.dy + braue + (d > 0 ? -0.5 * blick : 0.1)), Offset(a.dx + 1.6, a.dy + braue + (d < 0 ? -0.5 * blick : 0.1)), haar, 0.7);
      // Eine Träne braucht keine Erklärung, sie glänzt nur.
      if (blick > 0.35) s.kreis(a.translate(d * 0.9, 1.5 + (uhr * 0.4 + d) % 1.6), 0.26, const Color(0xCCEAF4FF));
    }
    final n = Offset(o.dx, y + 2.6);
    s
      ..linie(
        Path()
          ..moveTo(n.dx - 0.2, n.dy - 2.4)
          ..quadraticBezierTo(n.dx + 1.5, n.dy + 0.2, n.dx - 0.8, n.dy + 0.5),
        const Color(0x88733F24),
        0.36,
      )
      ..linie(
        Path()
          ..moveTo(o.dx - 2.5, y + 5.4)
          ..quadraticBezierTo(o.dx, y + 5.4 + blick * 1.5 * (1 - weg), o.dx + 2.5, y + 5.4 - blick * 0.1),
        const Color(0xFF8E4A3C),
        0.5,
      );
  }

  /// Das Licht der Deckslampe über allem.
  static void licht(Canvas c, double wo) {
    const o = Offset(50, 8);
    c
      ..drawCircle(o, 60, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 60, [Color.fromRGBO(255, 214, 140, 0.3 + 0.08 * wo), const Color(0x00FFD08A)]))
      ..drawRect(const Rect.fromLTWH(-120, -90, 340, 260), Paint()..shader = ui.Gradient.radial(const Offset(47, 32), 92, const [Color(0x00000000), Color(0x59040309), Color(0xD9040309)], const [0.36, 0.66, 1]));
  }
}
