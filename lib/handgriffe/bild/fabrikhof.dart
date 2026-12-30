import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../faehrte_spiel.dart';
import 'faehrte.dart';
import 'stift.dart';

/// Der Hof einer kleinen Schokoladenfabrik von oben, in einer Winternacht: links das Tor mit dem Uhrwerk, in der Mitte ein
/// Schneemann mit Zylinder, ringsum Ziegel und verschneite Dächer.
abstract final class Fabrikhof {
  static const mann = Offset(30, 25.5), _baum = Offset(45, 20.6);
  static const _ziegel = Color(0xFF9C5B48), _messing = Color(0xFFD9A93C), _tanne = Color(0xFF2F5A44);

  static void male(Canvas c, Stift s, Rect h) {
    const g = FaehrteSpiel.feld;
    // Ein Kranz aus zertretenem Schnee, halb wieder zugeschneit: Da ist jemand sehr oft um den Schneemann gegangen.
    for (var i = 0; i < 130; i++) {
      final w = s.z.zwischen(0, math.pi * 2), o = mann + Offset(math.cos(w), math.sin(w) * 0.92) * s.z.zwischen(6.4, 7.8);
      c.drawPath(gedreht(ovalPfad(Offset.zero, 0.9, 1.9), w + math.pi / 2 + s.z.zwischen(-0.3, 0.3), o), Paint()
        ..color = i.isEven ? const Color(0x2A6E84AE) : const Color(0x55F6FAFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.35));
    }
    _mauer(c, s, Rect.fromLTRB(0, 0, g.width, h.top - 1));
    _mauer(c, s, Rect.fromLTRB(0, h.bottom + 0.8, g.width, g.height));
    _mauer(c, s, Rect.fromLTRB(0, h.top - 1, h.left - 0.8, h.bottom + 0.8));
    _mauer(c, s, Rect.fromLTRB(h.right + 0.8, h.top - 1, g.width, h.bottom + 0.8));
    // Oben die Halle mit ihren Oberlichtern, unten eine Reihe kleiner Häuser, jedes mit eigenem Dach.
    Hofmaler.dach(c, s, Path()..addRect(Rect.fromLTRB(-0.4, -0.4, g.width + 0.4, h.top - 3)));
    for (final x in const [24.0, 34.5, 75.0]) {
      s.koerper(eckPfad(Offset(x, 5.4), 7, 4.4, 0.3), const Color(0xFF4A5670), h: 0.8);
      for (var i = 0; i < 3; i++) {
        s.koerper(eckPfad(Offset(x - 2.2 + i * 2.2, 5.4), 1.8, 3.4, 0.1), const Color(0xFFB4C6DE), h: 0.1, glanz: 0.5);
      }
    }
    // Der Schornstein vom großen Kessel. Auf ihm bleibt kein Schnee liegen.
    s
      ..koerper(kreisPfad(const Offset(46.4, 5), 3.1), _ziegel, h: 1.6)
      ..koerper(kreisPfad(const Offset(46.4, 5), 2.2), const Color(0xFF6A3C30), h: 0.3)
      ..kreis(const Offset(46.4, 5), 1.5, const Color(0xFF1C1416));
    var von = -0.4;
    for (final bis in const [18.0, 31.6, 46.0, 60.0, 80.4]) {
      Hofmaler.dach(c, s, Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(von + 0.2, h.bottom + 2.8, bis - 0.2, g.height + 0.4), const Radius.circular(0.3))));
      von = bis;
    }
    for (final MapEntry(:key, value: o) in FaehrteSpiel.fabriktueren.entries) {
      if (key == 'fabriktor') continue;
      final oben = o.dy < 20, y = oben ? o.dy + 1.2 : o.dy - 1.2, breit = key == 'lager' ? 7.4 : (key == 'probier' ? 5.6 : 4.2);
      s.koerper(eckPfad(Offset(o.dx, y), breit + 1.4, 1.2, 0.2), const Color(0xFFA9ABB6), h: 0.35);
      Hofmaler.tuerblatt(c, s, o, breit, 1.5, klinke: Offset(breit * 0.34, 0));
      // Fenster links und rechts, mit Schnee auf der Bank.
      for (final d in const [-1.0, 1.0]) {
        final f = Offset(o.dx + d * (breit / 2 + 3), oben ? h.top - 1.3 : h.bottom + 1.1);
        if (f.dx < 4 || f.dx > g.width - 4) continue;
        s.koerper(eckPfad(f, 3.2, 1, 0.12), const Color(0xFFE8C98C), h: 0.3);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: f + Offset(0, oben ? 0.5 : -0.5), width: 3.4, height: 0.5), const Radius.circular(0.25)), Paint()..color = Hofmaler.weiss);
      }
    }
    _tor(c, s);
    _tannenbaum(c, s);
    _schneemann(c, s);
    _schlitten(c, s, h);
  }

  static void _mauer(Canvas c, Stift s, Rect r) {
    s.koerper(Path()..addRect(r), _ziegel, h: 0.8, glanz: 0.1, tief: 0.16);
    c
      ..save()
      ..clipRect(r);
    for (var y = r.top, j = 0; y < r.bottom; y += 0.95, j++) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), Paint()..strokeWidth = 0.1..color = const Color(0x55E8D2BE));
      for (var x = r.left + (j.isOdd ? 0.95 : 0); x < r.right; x += 1.9) {
        c.drawLine(Offset(x, y), Offset(x, y + 0.95), Paint()..strokeWidth = 0.1..color = const Color(0x44E8D2BE));
      }
    }
    c.restore();
  }

  static void _tor(Canvas c, Stift s) {
    // Zwei Pfeiler mit Schneehauben, dazwischen das Gitter, und in der Mitte das Uhrwerk.
    const o = Offset(3.2, 29);
    c.drawRect(Rect.fromCenter(center: o, width: 5.2, height: 13), Paint()..color = const Color(0xFFC8D2E4));
    for (var i = 0; i < 11; i++) {
      s.koerper(eckPfad(Offset(o.dx + 0.8, 23.4 + i * 1.12), 2, 0.36, 0.1), const Color(0xFF2B2D38), h: 0.4);
    }
    s
      ..koerper(eckPfad(Offset(o.dx + 0.8, 29), 0.6, 12.4, 0.2), const Color(0xFF3A3C48), h: 0.5)
      ..metall(vieleck([for (var i = 0; i < 24; i++) Offset(o.dx + 0.8, 29) + Offset.fromDirection(i * math.pi / 12, i.isEven ? 2.3 : 1.85)]), _messing, h: 0.6)
      ..metall(kreisPfad(Offset(o.dx + 0.8, 29), 1), const Color(0xFFB9853A), h: 0.3)
      ..kreis(Offset(o.dx + 0.8, 29), 0.35, const Color(0xFF3A2A18));
    for (final y in const [21.6, 36.4]) {
      s
        ..koerper(eckPfad(Offset(o.dx, y), 5, 3.4, 0.3), const Color(0xFF8A4E3E), h: 1)
        ..koerper(s.klecks(Offset(o.dx - 0.1, y - 0.1), 2.2, 1.5, unruhe: 0.08), Hofmaler.weiss, h: 0.5, glanz: 0.1, tief: 0.12);
    }
  }

  static void _tannenbaum(Canvas c, Stift s) {
    for (final (r, f) in [(5.4, ton(_tanne, -0.1)), (4.1, _tanne), (2.9, ton(_tanne, 0.08)), (1.7, ton(_tanne, 0.16))]) {
      final w = s.z.zwischen(0, 1);
      s.koerper(vieleck([for (var i = 0; i < 26; i++) _baum + Offset.fromDirection(w + i * math.pi / 13, r * (i.isEven ? 1 : 0.76))]), f, h: 0.8, glanz: 0.14);
      for (var i = 0; i < 13; i += 2) {
        final o = _baum + Offset.fromDirection(w + i * math.pi / 6.5, r * 0.84);
        c.drawPath(s.klecks(o, 0.7, 0.5, unruhe: 0.2), Paint()..color = Hofmaler.weiss);
      }
    }
    // Pralinen in Goldpapier statt Kugeln, und oben ein Stern.
    for (var i = 0; i < 16; i++) {
      final o = _baum + Offset.fromDirection(i * 2.4, 1.6 + 3.2 * math.sqrt(i / 16));
      s.metall(kreisPfad(o, 0.46), i % 3 == 0 ? const Color(0xFFC0313B) : _messing, h: 0.25);
    }
    s.metall(vieleck([for (var i = 0; i < 10; i++) _baum + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? 1.5 : 0.62)]), const Color(0xFFF2CE6E), h: 0.5);
  }

  static void _schneemann(Canvas c, Stift s) {
    // Von oben sieht man vor allem Bauch und Hut.
    s
      ..schatten(kreisPfad(mann, 4.6), h: 1.8, staerke: 0.9)
      ..koerper(s.klecks(mann, 4.7, 4.4, unruhe: 0.05), const Color(0xFFEEF3FB), h: 1.4, glanz: 0.12, tief: 0.2);
    for (final (w, l) in const [(2.75, 4.2), (0.35, 4.4)]) {
      final a = mann + Offset.fromDirection(w, 3.6), b = a + Offset.fromDirection(w, l);
      s
        ..strich(a, b, const Color(0xFF5A3E2A), 0.42)
        ..strich(b, b + Offset.fromDirection(w - 0.6, 1.2), const Color(0xFF5A3E2A), 0.28)
        ..strich(b, b + Offset.fromDirection(w + 0.6, 1.2), const Color(0xFF5A3E2A), 0.28);
    }
    s.koerper(s.klecks(mann + const Offset(0, -0.5), 3.1, 2.9, unruhe: 0.04), const Color(0xFFF6F9FE), h: 1, glanz: 0.12, tief: 0.16);
    // Die Nase aus Marzipan schaut unter der Krempe hervor.
    s
      ..koerper(vieleck([mann + const Offset(-0.55, 1.6), mann + const Offset(0.55, 1.6), mann + const Offset(0.15, 4)]), const Color(0xFFF0C48E), h: 0.5)
      ..koerper(ovalPfad(mann + const Offset(0, -0.8), 5.4, 5), const Color(0xFF23232C), h: 0.8, glanz: 0.24)
      ..koerper(ovalPfad(mann + const Offset(-0.1, -1), 3.5, 3.3), const Color(0xFF2C2C38), h: 1.2, glanz: 0.3);
    c
      ..drawPath(s.klecks(mann + const Offset(-0.3, -1.3), 1.35, 1.15, unruhe: 0.14), Paint()..color = Hofmaler.weiss)
      ..drawArc(Rect.fromCenter(center: mann + const Offset(-0.1, -0.95), width: 3.7, height: 3.5), 0.2, 2.6, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.4
        ..color = const Color(0xFFA83040));
  }

  static void _schlitten(Canvas c, Stift s, Rect h) {
    // Der Lieferschlitten, ein Schneehaufen mit einer Schaufel und eine Bank.
    c
      ..save()
      ..translate(67, 32)
      ..rotate(0.18);
    for (final x in const [-2.6, 2.6]) {
      s.strang(Path()..moveTo(x, 6)..lineTo(x, -4.6)..quadraticBezierTo(x, -7, x * 0.7, -7.2), const Color(0xFF5A3A26), 0.7, h: 0.5);
    }
    s.koerper(eckPfad(const Offset(0, 0.6), 6.4, 9.4, 0.5), const Color(0xFFA83A38), h: 1.1);
    s.linie(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(0, 0.6), width: 5.2, height: 8.2), const Radius.circular(0.4))), const Color(0xCCE2B34A), 0.3);
    c.drawPath(s.klecks(const Offset(-0.1, 0.4), 2.7, 3.9, unruhe: 0.06), Paint()..color = Hofmaler.weiss);
    c.restore();
    final o = Offset(h.right - 4.6, h.top + 5);
    s
      ..koerper(s.klecks(o, 4, 3.4, unruhe: 0.1), const Color(0xFFF2F6FC), h: 1.6, glanz: 0.1, tief: 0.2)
      ..strang(Path()..moveTo(o.dx - 6.4, o.dy + 4.6)..lineTo(o.dx - 1.6, o.dy + 1), const Color(0xFF8A6238), 0.5, h: 0.5)
      ..metall(gedreht(eckPfad(Offset.zero, 2.2, 1.9, 0.3), -0.64, o + const Offset(-1, 0.6)), const Color(0xFF8E949C), h: 0.4);
  }

  /// Was hinter der Mauer liegt: die Dächer der Stadt, alle weiß, und hier und da noch ein Fenster.
  static void daecher(Canvas c, Hofplan p) {
    final g = p.g, s = Stift(c, 2261), b = p.rahmen;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF1E2740));
    for (var y = -4.0, j = 0; y < g.height + 8; y += 13, j++) {
      for (var x = -6.0 - (j.isOdd ? 6 : 0); x < g.width + 8;) {
        final w = s.z.zwischen(9, 15), r = Rect.fromLTWH(x, y, w - 1.4, 10.6);
        x += w;
        if (b.inflate(1).overlaps(r) && b.contains(r.center)) continue;
        s
          ..koerper(Path()..addRect(r), const Color(0xFF6A7AA2), h: 1, glanz: 0.1, tief: 0.2)
          ..koerper(Path()..addRect(Rect.fromLTRB(r.left, r.center.dy, r.right, r.bottom)), const Color(0xFF53638C), h: 0)
          ..strich(Offset(r.left, r.center.dy), Offset(r.right, r.center.dy), const Color(0x88C8D4EE), 0.4)
          ..koerper(eckPfad(Offset(r.left + w * s.z.zwischen(0.2, 0.7), r.center.dy - 2.4), 1.8, 1.8, 0.1), const Color(0xFF3C3444), h: 0.8);
        if (s.z.naechste() < 0.3) {
          final f = Offset(r.left + w * s.z.zwischen(0.25, 0.7), r.bottom - 2.2);
          s
            ..hauch(f, 3, const Color(0x66FFC878))
            ..koerper(eckPfad(f, 1.6, 1.8, 0.1), const Color(0xFFFFD992), h: 0);
        }
      }
    }
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(b.center, g.longestSide * 0.66, const [Color(0x30060A18), Color(0xC4060A18)], const [0.3, 1]));
    s.schatten(Path()..addRRect(RRect.fromRectAndRadius(b, Radius.circular(1.6 * p.f))), h: 1.8, staerke: 0.9);
  }

  /// Zwei Zimmer sind noch hell: das Pförtnerhaus und der Probiersaal.
  static void fensterlicht(Canvas c, double t) {
    final an = 1 + 0.05 * math.sin(t * 3.1) + 0.03 * math.sin(t * 7.7);
    for (final (o, w, h) in const [(Offset(16.2, 43.2), 9.0, 5.4), (Offset(55.2, 15.2), 9.0, 5.4), (Offset(66.8, 15.2), 9.0, 5.4)]) {
      c.drawOval(Rect.fromCenter(center: o, width: w * an, height: h * an), Paint()
        ..blendMode = BlendMode.plus
        ..color = const Color(0x55FFB45C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    }
  }

  /// Hinter einer Tür geht das Licht an und fällt in den Schnee.
  static void tuerlicht(Canvas c, Offset o, double an) {
    if (an < 0.02) return;
    final d = o.dy < 20 ? 1.0 : -1.0;
    c.drawPath(vieleck([o + Offset(-2.1, d * 0.8), o + Offset(2.1, d * 0.8), o + Offset(5.4, d * 10.4), o + Offset(-5.4, d * 10.4)]), Paint()
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8)
      ..shader = ui.Gradient.linear(o, o + Offset(0, d * 10.4), [Color.fromRGBO(255, 190, 100, 0.6 * an), const Color(0x00FFBE64)]));
  }
}
