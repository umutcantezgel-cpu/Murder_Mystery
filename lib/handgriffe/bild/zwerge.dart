import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart';
import 'stift.dart';

const _haut = Color(0xFFE9B896), _bart = Color(0xFFF4F0E6), _rot = Color(0xFFC4392F), _leder = Color(0xFF3B2A20), _blech = Color(0xFF5E8C6A), _tinte = Color(0xFF2B3550);

/// Zwölf eingezogene Gartenzwerge, ihr Regal im Geräteschuppen und ihre Schilder.
/// Jeder Zwerg steht mit den Füßen auf null und ist etwa zwanzig Einheiten hoch.
abstract final class Zwergenbild {
  /// Was ein Zwerg angestellt haben kann.
  static final arten = <String, void Function(_Zwerg)>{
    'winkt': (z) => z
      ..unten()
      ..rumpf()
      ..arm(-1, const Offset(-4.4, -5.6), const Offset(-1.8, -5.2))
      ..kopf(mund: _Mund.lacht)
      ..muetze()
      ..arm(1, const Offset(5.6, -9), const Offset(5.4, -12.6), offen: true),
    'zunge': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(mund: _Mund.zunge, augen: _Augen.frech)
      ..muetze()
      ..arm(-1, const Offset(-5.8, -8.4), const Offset(-3.7, -11.4), offen: true)
      ..arm(1, const Offset(5.8, -8.4), const Offset(3.7, -11.4), offen: true),
    'dritter': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(augen: _Augen.unschuldig, mund: _Mund.pfeift)
      ..muetze()
      ..arm(-1, const Offset(-4.6, -5.4), const Offset(-1, -5))
      ..arm(1, const Offset(4.6, -5.4), const Offset(1, -5)),
    'angelt': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(mund: _Mund.lacht)
      ..muetze()
      ..arm(-1, const Offset(-4.4, -5.6), const Offset(-1.4, -5.4))
      ..angel()
      ..arm(1, const Offset(4.2, -5.4), const Offset(2.4, -5.6)),
    'schlaeft': (z) => z
      ..unten()
      ..rumpf()
      ..geneigt(-0.3, () {
        z
          ..kopf(augen: _Augen.zu)
          ..muetze(schlaff: true);
      })
      ..arm(-1, const Offset(-4.8, -5.6), const Offset(-3.6, -8.4))
      ..arm(1, const Offset(4.4, -5.2), const Offset(0.6, -5)),
    'trompetet': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(backen: true, mund: _Mund.keiner)
      ..muetze()
      ..trompete()
      ..arm(-1, const Offset(-4.4, -5.8), const Offset(1.8, -8.2))
      ..arm(1, const Offset(5.2, -6.2), const Offset(4.2, -8.6)),
    'farbe': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(mund: _Mund.lacht)
      ..muetze(farbe: const Color(0xFF3E63B4))
      ..arm(-1, const Offset(-5, -6), const Offset(-2.8, -4.4))
      ..arm(1, const Offset(5, -6), const Offset(2.8, -4.4)),
    'bart': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(langerBart: true)
      ..muetze()
      ..arm(-1, const Offset(-4.8, -5.2), const Offset(-2.4, -3.4))
      ..arm(1, const Offset(4.8, -5.2), const Offset(2.4, -3.4)),
    'pilz': (z) {
      z
        ..sockel()
        ..pilz()
        ..c.save()
        ..c.translate(0, -5.4)
        ..c.scale(0.82);
      z
        ..beine()
        ..rumpf()
        ..kopf(mund: _Mund.lacht)
        ..muetze()
        ..arm(-1, const Offset(-4.6, -5.6), const Offset(-3.6, -3.2))
        ..arm(1, const Offset(4.6, -5.6), const Offset(3.6, -3.2))
        ..c.restore();
    },
    'giesst': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(augen: _Augen.seite)
      ..muetze()
      ..arm(-1, const Offset(-4.4, -5.4), const Offset(-1.6, -5))
      ..giesskanne()
      ..arm(1, const Offset(4.8, -7), const Offset(4.3, -5.8)),
    'liest': (z) => z
      ..unten()
      ..rumpf()
      ..kopf(augen: _Augen.runter)
      ..muetze()
      ..arm(-1, const Offset(-5.2, -4.6), const Offset(-4.8, -6))
      ..arm(1, const Offset(5.2, -4.6), const Offset(4.8, -6))
      ..zeitung(),
    'ruecken': (z) => z
      ..unten()
      ..rumpf(hinten: true)
      ..hinterkopf()
      ..muetze()
      ..arm(-1, const Offset(-4.6, -5), const Offset(-0.8, -4.2))
      ..arm(1, const Offset(4.6, -5), const Offset(0.8, -4.2)),
  };

  static const _jacken = [Color(0xFF4C7A46), Color(0xFF3F6488), Color(0xFF8A6A34), Color(0xFF6F4F7E), Color(0xFF2F7A78), Color(0xFF7D5A41)];

  static void zwerg(Canvas c, String art, int nummer, int i) {
    final z = _Zwerg(c, Stift(c, 40 + i), _jacken[i % _jacken.length], nummer);
    (arten[art] ?? arten['dritter']!)(z);
  }

  /// Wer rechts etwas in der Hand hat, steht ein wenig weiter links.
  static double ruecke(String art) => switch (art) { 'trompetet' || 'angelt' => -1.4, 'giesst' => -2.2, _ => 0 };

  /// Wo die Schnur um den Hals liegt. Darum pendelt das Schild.
  static double hals(String art) => art == 'pilz' ? -11.6 : -8.2;

  /// Das Schild um den Hals, ganz ruhig.
  static void umgehaengt(Canvas c, String art, int i) {
    final tief = switch (art) { 'pilz' => -8.4, 'bart' => -5.8, 'liest' => -5.4, _ => -4.6 }, hals = Zwergenbild.hals(art), s = Stift(c, 90 + i);
    for (final x in const [-1.0, 1.0]) {
      s.strang(Path()..moveTo(x * 2.6, hals)..quadraticBezierTo(x * 2.6, (hals + tief) / 2, x * 2.1, tief - 1.2), const Color(0xFFB79A62), 0.26, h: 0.12);
    }
    final p = eckPfad(Offset(0, tief), 6.2, 3.2, 0.3);
    s
      ..papier(p, const Color(0xFFF1E6C8), h: 0.4, fasern: 14)
      ..schrift(Rect.fromCenter(center: Offset(0, tief + 0.1), width: 4.8, height: 2.1), 2, _tinte.withValues(alpha: 0.85), breite: 0.16);
  }

  /// Das Schild in der Hand, um die Mitte von [r].
  static void schild(Canvas c, Rect r, String text, int samen) {
    final s = Stift(c, 300 + samen), h = r.height;
    // Die Schnur liegt lose dahinter.
    s.strang(
      Path()
        ..moveTo(r.left + h * 0.3, r.top + h * 0.2)
        ..cubicTo(r.left + r.width * 0.2, r.top - h * 0.34, r.left + r.width * 0.42, r.top + h * 0.2, r.center.dx, r.top - h * 0.12)
        ..cubicTo(r.left + r.width * 0.62, r.top - h * 0.4, r.left + r.width * 0.84, r.top - h * 0.02, r.right - h * 0.3, r.top + h * 0.2),
      const Color(0xFFB79A62),
      h * 0.035,
      h: h * 0.03,
    );
    s.papier(eckPfad(r.center, r.width, r.height, h * 0.08), const Color(0xFFF3E8CB), h: h * 0.05, fasern: 120);
    s.linie(eckPfad(r.center, r.width - h * 0.14, r.height - h * 0.14, h * 0.05), _tinte.withValues(alpha: 0.35), h * 0.012);
    for (final x in [r.left + h * 0.3, r.right - h * 0.3]) {
      s
        ..metall(kreisPfad(Offset(x, r.top + h * 0.2), h * 0.075), const Color(0xFFB9A36A), h: 0)
        ..kreis(Offset(x, r.top + h * 0.2), h * 0.035, const Color(0xFF33261A));
    }
    TextPainter satz(double gross) => TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: gross, height: 1.05, fontWeight: FontWeight.w700, color: _tinte)),
      textDirection: ui.TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: r.width - h * 0.9);
    var gross = h * 0.34, t = satz(gross);
    while ((t.height > h * 0.76 || t.didExceedMaxLines) && gross > h * 0.1) {
      t.dispose();
      t = satz(gross *= 0.94);
    }
    t.paint(c, r.center - Offset(t.width / 2, t.height / 2 - h * 0.04));
    t.dispose();
  }

  /// Der Geräteschuppen: Bretterwand, ein Regal, ein weiches Tuch am Nagel.
  static void schuppen(Canvas c, Size g, Rect regal, int reihen, Rect brett) {
    final s = Stift(c, 17), z = MaterialZufall(17), alles = Offset.zero & g;
    c.drawRect(alles, Paint()..color = const Color(0xFF6B5138));
    const breit = 9.0;
    for (var x = -breit * 0.4, i = 0; x < g.width; x += breit, i++) {
      final f = misch(const Color(0xFF7A5D40), const Color(0xFF5F4730), z.naechste()), r = Rect.fromLTWH(x, -1, breit - 0.25, g.height + 2);
      c.drawRect(r, Paint()..shader = LinearGradient(colors: [ton(f, 0.08), f, ton(f, -0.16)]).createShader(r));
      for (var k = 0; k < 7; k++) {
        final u = x + z.zwischen(0.8, breit - 1), p = Path()..moveTo(u, -1);
        for (var y = 0.0; y < g.height + 14; y += 14) {
          p.quadraticBezierTo(u + z.zwischen(-0.7, 0.7), y + 7, u + z.zwischen(-0.3, 0.3), y + 14);
        }
        s.linie(p, Color.fromRGBO(30, 18, 8, z.zwischen(0.07, 0.2)), 0.16);
      }
      if (i.isOdd) {
        final o = Offset(x + breit * 0.5, z.zwischen(4, g.height - 4));
        s
          ..linie(ovalPfad(o, 1.6, 2.6), const Color(0x552A190C), 0.3)
          ..kreis(o, 0.5, const Color(0x882A190C));
      }
    }
    // Sonne durch die Ritzen: Draußen ist August.
    for (var i = 0; i < 4; i++) {
      final x = g.width * (0.08 + 0.27 * i);
      c.drawPath(vieleck([Offset(x, 0), Offset(x + 3.5, 0), Offset(x + 15, g.height), Offset(x + 8, g.height)]), Paint()..blendMode = BlendMode.plus..color = const Color(0x12FFDFA0));
    }
    c.drawRect(alles, Paint()..shader = const RadialGradient(center: Alignment(-0.2, -0.3), radius: 1.1, colors: [Color(0x00000000), Color(0x8C140B05)]).createShader(alles));
    // Das Regal: Rückwand, Wangen, Böden.
    final aussen = regal.inflate(1.2);
    s.koerper(eckPfad(aussen.center, aussen.width, aussen.height, 0.6), const Color(0xFF4A3524), h: 1.6, tief: 0.3);
    final h = regal.height / reihen;
    for (var i = 0; i < reihen; i++) {
      final fach = Rect.fromLTWH(regal.left, regal.top + i * h, regal.width, h - 0.9);
      c
        ..drawRect(fach, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2E2016), Color(0xFF5B432D), Color(0xFF745638)], stops: [0, 0.5, 1]).createShader(fach))
        ..drawRect(Rect.fromLTWH(fach.left, fach.top, fach.width, 1.6), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
      final brettchen = Rect.fromLTWH(regal.left - 0.4, fach.bottom - 1.1, regal.width + 0.8, 2);
      s.koerper(Path()..addRect(brettchen), const Color(0xFF9A7449), h: 0.5, glanz: 0.22);
      for (var k = 0; k < 3; k++) {
        s.linie(Path()..moveTo(brettchen.left, brettchen.top + 0.4 + k * 0.5)..quadraticBezierTo(brettchen.center.dx, brettchen.top + 0.3 + k * 0.5 + z.zwischen(-0.3, 0.3), brettchen.right, brettchen.top + 0.4 + k * 0.5), const Color(0x33402810), 0.12);
      }
    }
    // Das Tuch, mit dem hier jemand jede Woche wischt.
    final n = Offset(math.min(aussen.right + 3.4, g.width - 3.6), aussen.right + 7 < g.width ? regal.top + 4 : regal.bottom - h * 0.02);
    s
      ..koerper(
        Path()
          ..moveTo(n.dx, n.dy)
          ..cubicTo(n.dx - 2.6, n.dy + 2, n.dx - 2.8, n.dy + 6, n.dx - 2.4, n.dy + 9.4)
          ..lineTo(n.dx - 0.8, n.dy + 8.6)
          ..lineTo(n.dx + 0.6, n.dy + 10)
          ..lineTo(n.dx + 2.3, n.dy + 8.8)
          ..cubicTo(n.dx + 2.8, n.dy + 5, n.dx + 2.2, n.dy + 2, n.dx, n.dy),
        const Color(0xFFE9E2D0),
        h: 0.7,
      )
      ..linie(Path()..moveTo(n.dx, n.dy + 0.6)..quadraticBezierTo(n.dx - 1, n.dy + 4, n.dx - 0.9, n.dy + 8.2), const Color(0x44706850), 0.24)
      ..linie(Path()..moveTo(n.dx + 0.2, n.dy + 0.6)..quadraticBezierTo(n.dx + 1, n.dy + 4, n.dx + 0.7, n.dy + 9), const Color(0x44706850), 0.24)
      ..metall(kreisPfad(n, 0.55), const Color(0xFF9AA0A6), h: 0.2);
  }
}

enum _Augen { offen, zu, frech, unschuldig, seite, runter }

enum _Mund { keiner, lacht, zunge, pfeift }

class _Zwerg {
  _Zwerg(this.c, this.s, this.jacke, this.nummer);

  final Canvas c;
  final Stift s;
  final Color jacke;
  final int nummer;

  void unten() {
    sockel();
    beine();
  }

  /// Ein runder Fuß aus Gips, darauf mit weißer Farbe die Nummer der Parzelle.
  void sockel() {
    const f = Color(0xFF7E8C5A);
    s
      ..koerper(Path()..moveTo(-5, -2.2)..lineTo(5, -2.2)..lineTo(5.4, -0.3)..quadraticBezierTo(0, 0.9, -5.4, -0.3)..close(), f, h: 0.7, glanz: 0.2)
      ..koerper(ovalPfad(const Offset(0, -2.3), 10.2, 1.9), ton(f, 0.14), h: 0, glanz: 0.12);
    if (nummer <= 0) return;
    s.koerper(eckPfad(const Offset(0, -0.75), 3.9, 1.9, 0.6), const Color(0xFFF5F1E4), h: 0.1, glanz: 0.05, tief: 0.05);
    final t = TextPainter(
      text: TextSpan(text: '$nummer', style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 1.8, height: 1, fontWeight: FontWeight.w800, color: Color(0xFF2C2A26))),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    t.paint(c, Offset(-t.width / 2, -0.75 - t.height / 2));
    t.dispose();
  }

  void beine() {
    for (final x in const [-1.0, 1.0]) {
      s
        ..koerper(eckPfad(Offset(x * 1.5, -3.7), 2.5, 2.2, 0.6), const Color(0xFF55698A), h: 0.2)
        ..koerper(Path()..addRRect(RRect.fromLTRBAndCorners(x < 0 ? -3.5 : 0.25, -3.5, x < 0 ? -0.25 : 3.5, -1.9, topLeft: const Radius.circular(0.9), topRight: const Radius.circular(0.9), bottomLeft: const Radius.circular(0.5), bottomRight: const Radius.circular(0.5))), _leder, h: 0.3, glanz: 0.34);
    }
  }

  void rumpf({bool hinten = false}) {
    s.koerper(Path()..moveTo(-2.7, -9.4)..cubicTo(-4.7, -8.4, -4.9, -5, -3.8, -4)..quadraticBezierTo(0, -3.2, 3.8, -4)..cubicTo(4.9, -5, 4.7, -8.4, 2.7, -9.4)..close(), jacke, h: 0.5, glanz: 0.24, tief: 0.32);
    s.linie(Path()..moveTo(-4.25, -5.3)..quadraticBezierTo(0, -4.4, 4.25, -5.3), _leder, 0.85, rund: false);
    if (hinten) {
      for (final x in const [-1.0, 1.0]) {
        s.linie(Path()..moveTo(x * 2.2, -9)..quadraticBezierTo(x * 1, -7, x * 1.4, -5.2), ton(jacke, -0.4), 0.5);
      }
    } else {
      s
        ..metall(eckPfad(const Offset(0, -4.85), 1.5, 1.2, 0.2), const Color(0xFFD9AE4A), h: 0.1)
        ..kreis(const Offset(0, -6.2), 0.24, const Color(0xFFE6C66E))
        ..kreis(const Offset(0, -7.4), 0.24, const Color(0xFFE6C66E));
    }
    // Glasur.
    s.linie(Path()..moveTo(-3.6, -7.9)..quadraticBezierTo(-4, -6.8, -3.8, -5.9), const Color(0x8CFFFFFF), 0.4);
  }

  /// Ein Ärmel von der Schulter über den Ellbogen [e] zur Hand [h].
  void arm(double seite, Offset e, Offset h, {bool offen = false}) {
    final p = Path()..moveTo(seite * 3.2, -8.3)..quadraticBezierTo(e.dx, e.dy, h.dx, h.dy);
    s
      ..strang(p, ton(jacke, 0.05), 1.9, h: 0.3)
      ..koerper(kreisPfad(h, 0.95), _haut, h: 0.2, glanz: 0.3);
    if (!offen) return;
    final weg = h - e, w = math.atan2(weg.dy, weg.dx);
    for (final d in const [-0.8, -0.3, 0.2, 0.7]) {
      s.strich(h, h + Offset.fromDirection(w + d, 1.75), ton(_haut, -0.12), 0.62);
      s.strich(h, h + Offset.fromDirection(w + d, 1.65), _haut, 0.46);
    }
  }

  void geneigt(double w, VoidCallback male) {
    c
      ..save()
      ..translate(0, -8.6)
      ..rotate(w)
      ..translate(0, 8.6);
    male();
    c.restore();
  }

  void kopf({_Augen augen = _Augen.offen, _Mund mund = _Mund.lacht, bool backen = false, bool langerBart = false}) {
    s.koerper(kreisPfad(const Offset(0, -10.4), 2.9), _haut, h: 0.4, glanz: 0.2);
    for (final x in const [-1.0, 1.0]) {
      s.koerper(ovalPfad(Offset(x * 3, -10.3), 1, 1.5), _haut, h: 0.1);
      if (backen) s.koerper(kreisPfad(Offset(x * 1.7, -9.3), 1.35), const Color(0xFFEDA98A), h: 0.1, glanz: 0.4);
      s.hauch(Offset(x * 1.7, -9.6), 1.1, const Color(0x80E0745A));
    }
    final unten = langerBart ? -2.4 : -5.9;
    if (!backen || langerBart) {
      s.koerper(
        Path()
          ..moveTo(-3, -10.2)
          ..cubicTo(-3.8, -7.6, langerBart ? -3.4 : -1.9, unten - 1, langerBart ? -0.6 : 0, unten)
          ..cubicTo(langerBart ? 3 : 1.9, unten - 1, 3.8, -7.6, 3, -10.2)
          ..quadraticBezierTo(1.7, -8.8, 0, -8.9)
          ..quadraticBezierTo(-1.7, -8.8, -3, -10.2),
        _bart,
        h: 0.3,
        glanz: 0.1,
        tief: 0.16,
      );
      for (var i = -2; i <= 2; i++) {
        s.linie(Path()..moveTo(i * 0.95, -8.1)..quadraticBezierTo(i * 1.15, (unten - 8) / 2, i * 0.4, unten - 0.9), const Color(0x558A8472), 0.16);
      }
      if (langerBart) s.linie(Path()..moveTo(-0.6, unten)..cubicTo(1.6, -1.6, 3.4, -2.2, 2.7, -3.3)..cubicTo(2.2, -3.9, 1.4, -3.4, 1.8, -2.9), _bart, 0.9);
    }
    // Schnurrbart.
    if (!backen) {
      for (final x in const [-1.0, 1.0]) {
        s.koerper(Path()..moveTo(0, -9.2)..quadraticBezierTo(x * 1.6, -9.6, x * 2.5, -8.3)..quadraticBezierTo(x * 1, -8, 0, -8.7)..close(), ton(_bart, 0.3), h: 0.12, glanz: 0, tief: 0.1);
      }
    }
    switch (mund) {
      case _Mund.lacht:
        s.linie(Path()..moveTo(-0.9, -8)..quadraticBezierTo(0, -7.3, 0.9, -8), const Color(0xFF9A4A40), 0.34);
      case _Mund.zunge:
        s
          ..koerper(ovalPfad(const Offset(0, -7.7), 2.3, 1.5), const Color(0xFF6E2C2A), h: 0)
          ..koerper(Path()..moveTo(-0.75, -7.7)..lineTo(-0.75, -5.9)..quadraticBezierTo(0, -4.8, 0.75, -5.9)..lineTo(0.75, -7.7)..close(), const Color(0xFFE88A93), h: 0.2, glanz: 0.35)
          ..strich(const Offset(0, -7.4), const Offset(0, -5.9), const Color(0xFFC9606C), 0.18);
      case _Mund.pfeift:
        s.koerper(kreisPfad(const Offset(0.2, -7.8), 0.5), const Color(0xFF7A3430), h: 0);
      case _Mund.keiner:
    }
    for (final x in const [-1.0, 1.0]) {
      final o = Offset(x * 1.15, -10.7);
      if (augen == _Augen.zu) {
        s.linie(Path()..moveTo(o.dx - 0.55, o.dy)..quadraticBezierTo(o.dx, o.dy + 0.55, o.dx + 0.55, o.dy), const Color(0xFF3A2A22), 0.24);
        continue;
      }
      final blick = switch (augen) { _Augen.unschuldig => const Offset(0.16, -0.28), _Augen.seite => const Offset(0.3, 0), _Augen.runter => const Offset(0, 0.28), _ => Offset.zero };
      s
        ..kreis(o, 0.66, const Color(0xFFFDFBF6))
        ..kreis(o + blick, 0.4, const Color(0xFF2E3D55))
        ..kreis(o + blick + const Offset(-0.12, -0.14), 0.13, const Color(0xFFFFFFFF));
      if (augen == _Augen.frech && x > 0) {
        s
          ..kreis(o, 0.72, _haut)
          ..linie(Path()..moveTo(o.dx - 0.6, o.dy + 0.1)..quadraticBezierTo(o.dx, o.dy - 0.5, o.dx + 0.6, o.dy + 0.1), const Color(0xFF3A2A22), 0.24);
      }
      s.linie(Path()..moveTo(o.dx - 0.7, o.dy - 0.9 - (augen == _Augen.unschuldig ? 0.25 : 0) + (x < 0 ? 0.12 : -0.1))..quadraticBezierTo(o.dx, o.dy - 1.4, o.dx + 0.7, o.dy - 0.9 + (x < 0 ? -0.1 : 0.12)), const Color(0xFFE8E2D4), 0.4);
    }
    s.koerper(kreisPfad(const Offset(0, -9.7), 0.85), const Color(0xFFE48F72), h: 0.18, glanz: 0.45);
  }

  void hinterkopf() {
    s.koerper(kreisPfad(const Offset(0, -10.2), 2.95), _bart, h: 0.4, glanz: 0.1, tief: 0.16);
    for (final x in const [-1.0, 1.0]) {
      s.koerper(ovalPfad(Offset(x * 3, -10.4), 0.9, 1.4), _haut, h: 0.1);
    }
    for (var i = -3; i <= 3; i++) {
      s.linie(Path()..moveTo(i * 0.6, -12)..quadraticBezierTo(i * 0.95, -10, i * 0.8, -7.6), const Color(0x558A8472), 0.16);
    }
  }

  void muetze({Color farbe = _rot, bool schlaff = false}) {
    final p = Path()..moveTo(-3.5, -11.6);
    if (schlaff) {
      p
        ..quadraticBezierTo(-2.6, -15.4, 0.6, -16.4)
        ..cubicTo(3.6, -17, 5.4, -14.4, 5.2, -11.4)
        ..quadraticBezierTo(4.4, -13.8, 3.2, -13.6)
        ..lineTo(3.5, -11.6);
    } else {
      p
        ..quadraticBezierTo(-2.3, -16, 0.9, -18.4)
        ..quadraticBezierTo(1.7, -15.4, 3.5, -11.6);
    }
    p.quadraticBezierTo(0, -13.1, -3.5, -11.6);
    s
      ..koerper(p, farbe, h: 0.4, glanz: 0.3, tief: 0.3)
      ..linie(Path()..moveTo(-3.5, -11.6)..quadraticBezierTo(0, -13.1, 3.5, -11.6), ton(farbe, -0.28), 0.8)
      ..linie(Path()..moveTo(-2, -13.6)..quadraticBezierTo(-1.4, -15.2, -0.4, -16.2), const Color(0x99FFFFFF), 0.42);
    if (schlaff) s.koerper(kreisPfad(const Offset(5.2, -11), 0.8), ton(farbe, 0.3), h: 0.2);
  }

  void angel() {
    s
      ..strang(Path()..moveTo(1.6, -3.6)..quadraticBezierTo(3.6, -10, 6.4, -15.6), const Color(0xFF9A7240), 0.42, h: 0.3)
      ..linie(Path()..moveTo(6.4, -15.6)..lineTo(6.6, -7.4), const Color(0xCCEDEFF2), 0.14)
      ..koerper(Path()..moveTo(6.6, -7.6)..quadraticBezierTo(8, -5.6, 6.7, -3.6)..quadraticBezierTo(5.2, -5.4, 6.6, -7.6), const Color(0xFF8FB0C4), h: 0.2, glanz: 0.5)
      ..koerper(vieleck(const [Offset(6.7, -3.9), Offset(5.6, -2.7), Offset(7.8, -2.7)]), const Color(0xFF7698AE), h: 0.1)
      ..kreis(const Offset(6.4, -6.5), 0.2, const Color(0xFF22303A));
  }

  void trompete() {
    const f = Color(0xFFE0B23F);
    s
      ..strang(Path()..moveTo(0.2, -8.3)..lineTo(5.2, -9.6), f, 0.7, h: 0.25)
      ..linie(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(1.8, -9.4, 4.4, -7.4), const Radius.circular(0.8))), ton(f, -0.2), 0.42)
      ..metall(Path()..moveTo(4.9, -9.9)..quadraticBezierTo(6.4, -10.4, 7, -12)..lineTo(8, -8.4)..quadraticBezierTo(6.5, -9.2, 5.1, -9.1)..close(), f, h: 0.3)
      ..koerper(gedreht(ovalPfad(Offset.zero, 1, 3.8), -0.26, const Offset(7.5, -10.2)), ton(f, -0.45), h: 0, glanz: 0);
    for (final x in const [2.5, 3.1, 3.7]) {
      s.kreis(Offset(x, -9.9), 0.26, ton(f, 0.4));
    }
  }

  void pilz() {
    s
      ..koerper(Path()..moveTo(-1.5, -2.2)..quadraticBezierTo(-1.2, -4, -1.8, -5.6)..lineTo(1.8, -5.6)..quadraticBezierTo(1.2, -4, 1.5, -2.2)..close(), const Color(0xFFEFE6D0), h: 0.4)
      ..koerper(Path()..moveTo(-5.8, -4.6)..cubicTo(-5.6, -8.8, 5.6, -8.8, 5.8, -4.6)..quadraticBezierTo(0, -3.4, -5.8, -4.6), const Color(0xFFD98A2E), h: 0.6, glanz: 0.35);
    for (final (x, y, r) in const [(-4.0, -5.3, 0.55), (-2.4, -4.7, 0.4), (3.9, -5.5, 0.6), (2.2, -4.7, 0.42), (0.1, -4.6, 0.5)]) {
      s.kreis(Offset(x, y), r, const Color(0xFFFFF6E2));
    }
  }

  void giesskanne() {
    s
      ..linie(Path()..addArc(const Rect.fromLTRB(3, -7, 6.6, -3.4), math.pi, math.pi), ton(_blech, -0.3), 0.5)
      ..koerper(Path()..moveTo(6.2, -3.6)..lineTo(8.4, -6.4)..lineTo(8.9, -6)..lineTo(6.8, -2.7)..close(), _blech, h: 0.2)
      ..koerper(gedreht(ovalPfad(Offset.zero, 0.7, 1.9), 0.75, const Offset(8.7, -6.3)), ton(_blech, 0.2), h: 0.1)
      ..koerper(Path()..moveTo(2.9, -5)..lineTo(6.7, -5)..lineTo(6.9, -2)..lineTo(2.7, -2)..close(), _blech, h: 0.4, glanz: 0.35)
      ..linie(Path()..moveTo(2.9, -4.2)..lineTo(6.75, -4.2), ton(_blech, -0.25), 0.22);
    for (final (x, y) in const [(9.4, -5.2), (9.0, -4.4), (9.7, -4.0)]) {
      s.kreis(Offset(x, y), 0.22, const Color(0xFFBFE0EE));
    }
  }

  void zeitung() {
    for (final x in const [-1.0, 1.0]) {
      final p = vieleck([const Offset(0, -9), Offset(x * 5.2, -9.5), Offset(x * 5.2, -3.4), const Offset(0, -2.9)]);
      s
        ..papier(p, x < 0 ? const Color(0xFFEFE9DA) : const Color(0xFFE4DCC9), h: 0.4, fasern: 10)
        ..schrift(x < 0 ? const Rect.fromLTRB(-4.7, -7.2, -0.6, -3.8) : const Rect.fromLTRB(0.6, -5.6, 4.7, -3.8), x < 0 ? 5 : 3, const Color(0xCC3A362E), gedruckt: true);
    }
    s
      ..strich(const Offset(-4.6, -8.3), const Offset(-0.7, -8), const Color(0xFF2E2B26), 0.8)
      ..koerper(ovalPfad(const Offset(2.6, -7.3), 2.2, 1.5), const Color(0xFF86B04E), h: 0.05)
      ..strich(const Offset(3.5, -7.8), const Offset(4.4, -8.6), const Color(0xFF5F8436), 0.2)
      ..strich(const Offset(3.5, -7.4), const Offset(4.6, -7.6), const Color(0xFF5F8436), 0.2);
    for (final x in const [-1.0, 1.0]) {
      s.koerper(ovalPfad(Offset(x * 5, -6), 1.2, 1.7), _haut, h: 0.2, glanz: 0.3);
    }
  }
}
