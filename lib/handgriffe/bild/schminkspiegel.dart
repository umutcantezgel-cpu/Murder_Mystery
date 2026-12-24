import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../gluehbirnen_spiel.dart' show GluehbirnenSpiel, Spiegelseite;
import '../rahmen.dart' show HandgriffRahmen;
import 'stift.dart';

/// Eine Birne, wie sie gerade zu sehen ist: [hell] 0 bis 1, [raus] 0 bis 1 aus dem Gewinde, [weg] 0 bis 1 aus dem Bild.
typedef Birnenlicht = ({Offset ort, double hell, double dreh, double raus, bool da, double weg});

/// Wo am Bildschirm was hängt, in Bildpunkten.
class Spiegelmass {
  Spiegelmass(Size s, EdgeInsets polster) {
    final frei = Rect.fromLTRB(12, polster.top + HandgriffRahmen.oben, s.width - 12, math.max(s.height - polster.bottom - HandgriffRahmen.unten * 0.62, polster.top + HandgriffRahmen.oben + 160));
    // Unter dem Spiegel bleibt Platz für die beiden Tassen.
    tasse = math.min(frei.height * 0.13, 84);
    final hoch = frei.height - tasse * 1.25, breit = math.min(frei.width, hoch * 1.18);
    rahmen = Rect.fromLTWH(frei.center.dx - breit / 2, frei.top, breit, math.min(hoch, breit * 1.36));
    band = rahmen.shortestSide * 0.13;
    glas = rahmen.deflate(band);
    birnenradius = band * 0.31;
    tisch = rahmen.bottom + tasse * 0.62;
    bueste = math.min(glas.height * 1.04, glas.width * 1.36);
    gesicht = Offset(glas.center.dx, glas.bottom - bueste * 0.62);
  }

  late final Rect rahmen, glas;

  /// Breite des Rahmens, Radius einer Birne, Höhe einer Tasse, Oberkante des Tischs, Größe der Büste.
  late final double band, birnenradius, tasse, tisch, bueste;
  late final Offset gesicht;

  Offset birne(Spiegelseite s, int i) {
    final t = (i + 0.5) / GluehbirnenSpiel.jeSeite;
    return switch (s) {
      Spiegelseite.oben => Offset(glas.left + glas.width * t, rahmen.top + band / 2),
      Spiegelseite.unten => Offset(glas.left + glas.width * t, rahmen.bottom - band / 2),
      Spiegelseite.links => Offset(rahmen.left + band / 2, glas.top + glas.height * t),
      Spiegelseite.rechts => Offset(rahmen.right - band / 2, glas.top + glas.height * t),
    };
  }
}

/// Die Maske im Sender: ein Spiegel mit vierundzwanzig Birnen, davor zwei Tassen Kaffee.
abstract final class Schminkspiegel {
  static const _nacht = Color(0xFF07060D);

  /// Alles, was sich nicht bewegt, in vollem Licht.
  static void zimmer(Canvas c, Spiegelmass m) {
    final s = Stift(c, 61), b = m.band, wand = m.rahmen.inflate(1400);
    c.drawRect(wand, Paint()..color = const Color(0xFF6E5A50));
    for (var x = m.rahmen.center.dx - 1400; x < m.rahmen.center.dx + 1400; x += b * 0.9) {
      c.drawRect(Rect.fromLTWH(x, wand.top, b * 0.42, wand.height), Paint()..color = const Color(0x14FFE7CE));
    }
    _bilder(s, m);
    // Der Rahmen: weiß lackiert, an den Kanten schon ein wenig abgegriffen.
    final aussen = RRect.fromRectAndRadius(m.rahmen, Radius.circular(b * 0.3));
    c
      ..drawRRect(aussen.shift(Offset(b * 0.08, b * 0.2)), Paint()..color = const Color(0x99000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, b * 0.3))
      ..drawRRect(aussen, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF6EEDD), Color(0xFFE2D5BC), Color(0xFFC9B999)]).createShader(m.rahmen))
      ..drawRRect(aussen.deflate(b * 0.05), Paint()..style = PaintingStyle.stroke..strokeWidth = b * 0.035..color = const Color(0x55806A4A));
    for (final seite in Spiegelseite.values) {
      for (var i = 0; i < GluehbirnenSpiel.jeSeite; i++) {
        _fassung(c, m.birne(seite, i), m.birnenradius);
      }
    }
    _glas(c, s, m);
    _tisch(c, s, m);
  }

  /// Die leere Fassung: ein Ring aus Messing, darin das Gewinde.
  static void _fassung(Canvas c, Offset o, double r) {
    c
      ..drawCircle(o + Offset(r * 0.08, r * 0.16), r * 1.05, Paint()..color = const Color(0x66302010)..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.2))
      ..drawCircle(o, r * 0.98, Paint()..shader = ui.Gradient.linear(o - Offset(r, r), o + Offset(r, r), const [Color(0xFFE9CE8E), Color(0xFF9A7434), Color(0xFF5E431C)], const [0, 0.5, 1]))
      ..drawCircle(o, r * 0.72, Paint()..color = const Color(0xFF1B130C));
    for (var k = 0; k < 3; k++) {
      c.drawArc(Rect.fromCircle(center: o, radius: r * (0.66 - k * 0.15)), 0.4 + k * 0.7, 3.6, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.055..color = Color.fromRGBO(196, 160, 92, 0.6 - k * 0.14));
    }
    c.drawCircle(o, r * 0.13, Paint()..color = const Color(0xFFB08A48));
  }

  /// Was der Spiegel zeigt, wenn niemand davor sitzt: die Garderobe und die Tür zum Flur.
  static void _glas(Canvas c, Stift s, Spiegelmass m) {
    final g = m.glas, w = g.width, h = g.height;
    c
      ..save()
      ..clipRect(g)
      ..drawRect(g, Paint()..shader = ui.Gradient.linear(g.topLeft, g.bottomRight, const [Color(0xFF7C6A62), Color(0xFF5B4B47), Color(0xFF453A3B)], const [0, 0.55, 1]));
    // Die Tür zum Flur, einen Spalt offen.
    final tuer = Rect.fromLTWH(g.left + w * 0.05, g.top + h * 0.1, w * 0.24, h);
    c
      ..drawRect(tuer.inflate(w * 0.018), Paint()..color = const Color(0xFF3E302B))
      ..drawRect(tuer, Paint()..color = const Color(0xFF85695A));
    for (final f in [Rect.fromLTWH(tuer.left + w * 0.045, tuer.top + h * 0.05, w * 0.13, h * 0.24), Rect.fromLTWH(tuer.left + w * 0.045, tuer.top + h * 0.36, w * 0.13, h * 0.3)]) {
      c.drawRect(f, Paint()..style = PaintingStyle.stroke..strokeWidth = w * 0.009..color = const Color(0x66301F18));
    }
    c.drawCircle(Offset(tuer.left + w * 0.028, tuer.top + h * 0.38), w * 0.012, Paint()..color = const Color(0xFFD9B565));
    // Die Kleiderstange mit den Kostümen.
    final y = g.top + h * 0.13;
    c.drawLine(Offset(g.left + w * 0.62, y), Offset(g.right, y), Paint()..strokeWidth = w * 0.014..color = const Color(0xFFB9A98C));
    for (final (i, f) in const [Color(0xFF6B2F3C), Color(0xFF2F4A5C), Color(0xFF8B7A4A), Color(0xFF46543E), Color(0xFF5B4569)].indexed) {
      final x = g.left + w * (0.665 + i * 0.078);
      final p = Path()
        ..moveTo(x, y + h * 0.012)
        ..quadraticBezierTo(x - w * 0.05, y + h * 0.03, x - w * 0.042, y + h * 0.12)
        ..lineTo(x - w * 0.05, y + h * (0.56 + 0.04 * (i % 3)))
        ..lineTo(x + w * 0.046, y + h * (0.57 + 0.04 * (i % 3)))
        ..lineTo(x + w * 0.042, y + h * 0.12)
        ..quadraticBezierTo(x + w * 0.05, y + h * 0.03, x, y + h * 0.012)
        ..close();
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(x - w * 0.05, 0), Offset(x + w * 0.05, 0), [ton(f, 0.14), f, ton(f, -0.35)], const [0, 0.45, 1]));
      for (final d in const [-0.02, 0.012]) {
        c.drawLine(Offset(x + w * d, y + h * 0.16), Offset(x + w * d * 1.5, y + h * 0.54), Paint()..strokeWidth = w * 0.005..color = const Color(0x55000000));
      }
    }
    // Alles dahinter ist unscharf, scharf ist nur, wer davor sitzt.
    c
      ..drawRect(g, Paint()..color = const Color(0x55191318))
      ..drawRect(g, Paint()..style = PaintingStyle.stroke..strokeWidth = m.band * 0.16..color = const Color(0x66201510)..maskFilter = MaskFilter.blur(BlurStyle.normal, m.band * 0.08))
      ..restore()
      ..drawRect(g, Paint()..style = PaintingStyle.stroke..strokeWidth = m.band * 0.06..color = const Color(0xFF8D7550));
  }

  /// Autogrammkarten an der Wand daneben. Hochkant ist dafür kein Platz.
  static void _bilder(Stift s, Spiegelmass m) {
    final b = m.band, r = m.rahmen;
    for (final (x, y, w, dreh, f) in [
      (r.left - b * 2.3, r.top + b * 1.4, 1.5, -0.06, const Color(0xFF8C8378)),
      (r.left - b * 4.4, r.top + b * 2.6, 1.7, 0.05, const Color(0xFF7A7F84)),
      (r.left - b * 2.5, r.top + b * 4.1, 1.4, 0.07, const Color(0xFF94897A)),
      (r.right + b * 2.2, r.top + b * 1.7, 1.6, 0.05, const Color(0xFF82786E)),
      (r.right + b * 4.3, r.top + b * 1.5, 1.4, -0.08, const Color(0xFF8E8A84)),
      (r.right + b * 2.9, r.top + b * 4.2, 1.7, -0.04, const Color(0xFF7D7468)),
    ]) {
      s.c
        ..save()
        ..translate(x, y)
        ..rotate(dreh)
        ..scale(b);
      s.papier(eckPfad(Offset.zero, w, w * 1.32, 0.03), const Color(0xFFF1E8D6), h: 0.06, fasern: 12);
      final bild = Rect.fromCenter(center: const Offset(0, -0.08), width: w * 0.84, height: w * 1.02);
      s.c
        ..drawRect(bild, Paint()..shader = ui.Gradient.linear(bild.topLeft, bild.bottomRight, [ton(f, 0.25), ton(f, -0.35)]))
        ..clipRect(bild);
      // Ein Kopf im Halbprofil, mehr nicht.
      s
        ..kreis(Offset(0, bild.top + w * 0.42), w * 0.2, ton(f, 0.45))
        ..kreis(Offset(-w * 0.05, bild.top + w * 0.34), w * 0.21, ton(f, -0.6).withValues(alpha: 0.75))
        ..kreis(Offset(0, bild.bottom + w * 0.16), w * 0.42, ton(f, -0.5));
      s.c.restore();
      s
        ..c.save()
        ..c.translate(x, y)
        ..kreis(Offset(0, -b * w * 0.6), b * 0.08, const Color(0xFFB0483E))
        ..c.restore();
    }
  }

  static void _tisch(Canvas c, Stift s, Spiegelmass m) {
    final t = m.tasse, y = m.tisch, r = m.rahmen, platte = Rect.fromLTRB(r.center.dx - 1500, y, r.center.dx + 1500, y + 900);
    c
      ..drawRect(platte.translate(0, -t * 0.1), Paint()..color = const Color(0x66000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, t * 0.08))
      ..drawRect(platte, Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + t * 3), const [Color(0xFFB98C5C), Color(0xFF8A6038), Color(0xFF5A3D22)], const [0, 0.35, 1]))
      ..drawRect(Rect.fromLTWH(platte.left, y, platte.width, t * 0.05), Paint()..color = const Color(0x66FFF1D6));
    for (var i = 0; i < 26; i++) {
      final yy = y + t * s.z.zwischen(0.12, 2.6), x = r.center.dx + s.z.zwischen(-r.width * 1.6, r.width * 1.2);
      c.drawLine(Offset(x, yy), Offset(x + s.z.zwischen(t, t * 6), yy + s.z.zwischen(-1, 1)), Paint()..strokeWidth = t * 0.014..color = const Color(0x33402411));
    }
    _puder(c, s, Offset(r.left + r.width * 0.12, y + t * 0.3), t);
    _wasserglas(c, Offset(r.right - r.width * 0.09, y + t * 0.3), t);
    // Ihre ist heil, deine hat einen Sprung.
    _tasse(c, s, Offset(r.left + r.width * 0.37, y + t * 0.52), t, sprung: false);
    _tasse(c, s, Offset(r.left + r.width * 0.66, y + t * 0.6), t, sprung: true);
  }

  static void _tasse(Canvas c, Stift s, Offset fuss, double t, {required bool sprung}) {
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..scale(t / 10);
    const weiss = Color(0xFFF3ECDD);
    s
      ..schatten(ovalPfad(const Offset(0, 0.1), 13, 2.6), h: 0.7, staerke: 0.55)
      ..koerper(ovalPfad(Offset.zero, 13, 2.7), weiss, h: 0, glanz: 0.3)
      ..linie(ovalPfad(const Offset(0, -0.05), 11.6, 2.2), const Color(0xFF3F6B73), 0.18);
    final henkel = sprung ? 1.0 : -1.0;
    c.drawPath(Path()..moveTo(henkel * 3.3, -5)..cubicTo(henkel * 6.4, -5.6, henkel * 6.2, -1.6, henkel * 2.7, -1.9), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..strokeCap = StrokeCap.round..color = ton(weiss, -0.12));
    final rumpf = Path()
      ..moveTo(-3.7, -6.4)
      ..cubicTo(-3.6, -2.6, -2.8, -0.5, -1.8, -0.1)
      ..lineTo(1.8, -0.1)
      ..cubicTo(2.8, -0.5, 3.6, -2.6, 3.7, -6.4)
      ..close();
    s
      ..koerper(rumpf, weiss, h: 0, glanz: 0.35, tief: 0.3)
      ..linie(Path()..moveTo(-3.55, -4.9)..quadraticBezierTo(0, -4.1, 3.55, -4.9), const Color(0xFF3F6B73), 0.24)
      ..koerper(ovalPfad(const Offset(0, -6.4), 7.4, 1.7), ton(weiss, 0.2), h: 0)
      ..koerper(ovalPfad(const Offset(0, -6.25), 6.5, 1.25), const Color(0xFF3A2114), h: 0, glanz: 0.3);
    if (sprung) {
      final p = Path()..moveTo(-1.6, -5.65)..lineTo(-1.1, -4.4)..lineTo(-1.7, -3.4)..lineTo(-1.0, -2.2)..lineTo(-1.3, -1.5);
      s
        ..linie(p, const Color(0xCC4A3626), 0.16)
        ..linie(Path()..moveTo(-1.1, -4.4)..lineTo(-0.4, -3.9), const Color(0xAA4A3626), 0.12);
    }
    // Der Dampf steht kaum sichtbar darüber.
    for (final x in const [-1.4, 0.6, 1.8]) {
      s.linie(Path()..moveTo(x, -7.6)..cubicTo(x - 1.1, -9.4, x + 1.3, -10.8, x - 0.2, -13), const Color(0x26FFFFFF), 0.7);
    }
    c.restore();
  }

  static void _puder(Canvas c, Stift s, Offset fuss, double t) {
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..scale(t / 10);
    s
      ..schatten(ovalPfad(const Offset(0, -0.1), 8, 2), h: 0.6)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-3.8, -3.4, 3.8, 0.3), const Radius.circular(0.9))), const Color(0xFFD79AA0), h: 0, glanz: 0.35)
      ..koerper(ovalPfad(const Offset(0, -3.4), 7.6, 1.8), const Color(0xFFF1E4DA), h: 0)
      ..koerper(ovalPfad(const Offset(0.4, -4.3), 5.4, 2.6), const Color(0xFFF6D9D6), h: 0.2, glanz: 0.4)
      ..koernung(ovalPfad(const Offset(0.4, -4.3), 5, 2.2), 40, const Color(0x66FFFFFF), const Color(0x33B07A78));
    c.restore();
  }

  static void _wasserglas(Canvas c, Offset fuss, double t) {
    c
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..scale(t / 10);
    final p = Path()..moveTo(-2.1, -7.4)..lineTo(-1.7, 0)..quadraticBezierTo(0, 0.6, 1.7, 0)..lineTo(2.1, -7.4)..close();
    c
      ..drawOval(const Rect.fromLTRB(-2.2, -0.6, 3.4, 0.9), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.4))
      ..drawPath(p, Paint()..color = const Color(0x44DDECEC))
      ..drawPath(Path()..moveTo(-1.95, -4.6)..lineTo(-1.7, 0)..quadraticBezierTo(0, 0.6, 1.7, 0)..lineTo(1.95, -4.6)..close(), Paint()..color = const Color(0x44A8CDD2))
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..color = const Color(0xAAF2FAFA))
      ..drawOval(const Rect.fromLTRB(-2.1, -7.8, 2.1, -7), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..color = const Color(0xCCF2FAFA))
      // Lippenstift am Rand.
      ..drawArc(const Rect.fromLTRB(-1.5, -7.6, 0.8, -6.5), 0.5, 2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..color = const Color(0xAAB4506A))
      ..restore();
  }

  /// Die Dunkelheit, aus der jede Birne ein Stück wegnimmt, der Glanz im Glas und die Birnen selbst.
  static void licht(Canvas c, Size s, Spiegelmass m, List<Birnenlicht> birnen) {
    final alles = Offset.zero & s, summe = birnen.fold(0.0, (a, b) => a + b.hell) / birnen.length;
    // Schräg über das Glas läuft ein matter Schein.
    c
      ..save()
      ..clipRect(m.glas)
      ..drawPath(
        Path()..addPolygon([
          Offset(m.glas.left + m.glas.width * 0.62, m.glas.top),
          Offset(m.glas.left + m.glas.width * 0.86, m.glas.top),
          Offset(m.glas.left + m.glas.width * 0.36, m.glas.bottom),
          Offset(m.glas.left + m.glas.width * 0.12, m.glas.bottom),
        ], true),
        Paint()..color = Color.fromRGBO(255, 250, 240, 0.02 + 0.045 * summe),
      )
      ..restore();
    final weit = m.glas.shortestSide * 1.3;
    c
      ..saveLayer(alles, Paint())
      ..drawRect(alles, Paint()..color = _nacht.withValues(alpha: 0.9));
    for (final b in birnen) {
      if (b.hell <= 0) continue;
      c.drawCircle(
        b.ort,
        weit,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..shader = ui.Gradient.radial(b.ort, weit, [Color.fromRGBO(0, 0, 0, 0.5 * b.hell), Color.fromRGBO(0, 0, 0, 0.26 * b.hell), Color.fromRGBO(0, 0, 0, 0.07 * b.hell), const Color(0x00000000)], const [0, 0.32, 0.62, 1]),
      );
    }
    // Aus dem Flur fällt ein Streifen Licht herein. Man sieht ihn erst, wenn es sonst keines mehr gibt.
    final flur = Path()
      ..addPolygon([
        Offset(m.glas.left + m.glas.width * 0.24, m.glas.top + m.glas.height * 0.1),
        Offset(m.glas.left + m.glas.width * 0.3, m.glas.top + m.glas.height * 0.1),
        Offset(m.glas.left + m.glas.width * 0.44, m.glas.bottom),
        Offset(m.glas.left + m.glas.width * 0.24, m.glas.bottom),
      ], true);
    c
      ..drawPath(flur, Paint()..blendMode = BlendMode.dstOut..color = Color.fromRGBO(0, 0, 0, 0.42 * (1 - summe))..maskFilter = MaskFilter.blur(BlurStyle.normal, m.band * 0.35))
      ..restore();
    for (final b in birnen) {
      if (b.hell > 0) {
        final r = m.birnenradius * 4.4;
        c.drawCircle(b.ort, r, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(b.ort, r, [Color.fromRGBO(255, 206, 128, 0.42 * b.hell), Color.fromRGBO(255, 176, 88, 0.12 * b.hell), const Color(0x00FFB058)], const [0, 0.42, 1]));
      }
      if (b.da) _birne(c, b, m.birnenradius);
    }
  }

  static void _birne(Canvas c, Birnenlicht b, double r) {
    // Sie kommt einem beim Herausdrehen entgegen, und am Ende nimmt man sie weg.
    final gross = r * (1 + 0.22 * b.raus), o = b.ort + Offset(0, b.weg < 1 && b.raus >= 1 ? r * 2.4 * b.weg * b.weg : 0), deckt = b.raus >= 1 ? 1 - b.weg : 1.0;
    c.saveLayer(Rect.fromCircle(center: o, radius: gross * 2), Paint()..color = Color.fromRGBO(0, 0, 0, deckt));
    c.drawCircle(o + Offset(r * 0.3 * b.raus, r * (0.12 + 0.5 * b.raus)), gross, Paint()..color = const Color(0x77000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.22));
    final matt = misch(const Color(0xFF6D6660), const Color(0xFFFFE9B8), b.hell), rand = misch(const Color(0xFF35302E), const Color(0xFFFFB95A), b.hell);
    c.drawCircle(o, gross, Paint()..shader = ui.Gradient.radial(o - Offset(gross * 0.2, gross * 0.25), gross * 1.25, [misch(const Color(0xFFA9A19A), const Color(0xFFFFFFF6), b.hell), matt, rand], const [0, 0.5, 1]));
    // Der Glühfaden dreht sich mit, daran sieht man, dass sich etwas tut.
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(b.dreh);
    final faden = Path()..moveTo(-gross * 0.46, gross * 0.1);
    for (var k = 1; k <= 6; k++) {
      faden.lineTo(gross * (-0.46 + 0.92 * k / 6), k.isEven ? gross * 0.1 : -gross * 0.16);
    }
    c
      ..drawPath(faden, Paint()..style = PaintingStyle.stroke..strokeWidth = gross * 0.09..strokeJoin = StrokeJoin.round..color = misch(const Color(0xFF2B2523), const Color(0xFFE07A1C), b.hell))
      ..restore()
      ..drawOval(Rect.fromCenter(center: o - Offset(gross * 0.36, gross * 0.44), width: gross * 0.5, height: gross * 0.3), Paint()..color = const Color(0xAAFFFFFF))
      ..drawCircle(o, gross, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.06..color = const Color(0x66402A10))
      ..restore();
  }
}
