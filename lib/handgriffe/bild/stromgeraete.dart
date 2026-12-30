import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../hausstrom_spiel.dart' show Stromgeraet;
import 'stift.dart';

/// Ein Zimmer mit etwas darin, das Strom braucht. Der Nullpunkt liegt in der Mitte auf dem Boden, das Zimmer ist rund zehn Einheiten hoch.
class Geraetezimmer {
  const Geraetezimmer(this.fest, this.lebt);

  /// Was sich nie bewegt, bei Licht. Im Dunkeln wird dasselbe Bild blau.
  final void Function(Stift s, Rect r) fest;

  /// Was läuft, leuchtet oder stehen bleibt.
  final void Function(Strombild b) lebt;
}

/// Bei Nacht ist alles blau und fast schwarz.
const nachtblau = Color(0xFF26304E);

/// Alles, was ein Gerät gerade über sich wissen muss.
class Strombild {
  Strombild(this.c, this.r, this.an, this.t, this.aus) : s = Stift(c, 4);

  final Canvas c;
  final Stift s;
  final Rect r;

  /// Wie hell es ist, die Uhr der Szene, und wie viele Sekunden es schon aus ist.
  final double an, t, aus;

  /// Die Farbe [f] im Licht oder im Dunkeln.
  Color n(Color f) => Color.lerp(Color.from(alpha: f.a, red: f.r * nachtblau.r, green: f.g * nachtblau.g, blue: f.b * nachtblau.b), f, an)!;

  void schein(Offset o, double r, Color f, [double k = 1]) {
    final a = f.a * an * k;
    if (a < 0.01) return;
    c.drawCircle(
      o,
      r,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = RadialGradient(colors: [f.withValues(alpha: a), f.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: o, radius: r)),
    );
  }

  void eck(double l, double o, double re, double u, Color f, [double rund = 0]) => c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, re, u), Radius.circular(rund)), Paint()..color = n(f));

  /// Kleine Wellen links und rechts von etwas, das brummt.
  void brummt(Offset o, double w, [Color f = const Color(0xFFFFE9B0)]) {
    if (an < 0.2) return;
    for (final d in const [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        final v = (t * 1.6 + i * 0.5) % 1;
        c.drawArc(
          Rect.fromCircle(center: o + Offset(d * (w - 0.6 + v * 1.1), 0), radius: 0.9),
          d < 0 ? math.pi - 0.7 : -0.7,
          1.4,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.16
            ..strokeCap = StrokeCap.round
            ..color = f.withValues(alpha: 0.6 * an * math.sin(math.pi * v)),
        );
      }
    }
  }
}

Path _eck(double l, double o, double r, double u, [double rund = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, r, u), Radius.circular(rund)));

const _messing = Color(0xFFC79A3F), _creme = Color(0xFFEDE4CC);

enum _Wand { glatt, streifen, kachel, stein, tupfen }

void _zimmer(Stift s, Rect r, Color wand, Color boden, [_Wand m = _Wand.glatt]) {
  final c = s.c, w = Rect.fromLTRB(r.left, r.top, r.right, 0), tief = ton(wand, -0.26).withValues(alpha: 0.5), licht = ton(wand, 0.28).withValues(alpha: 0.5);
  c.drawRect(w, Paint()..shader = ui.Gradient.linear(w.topLeft, w.bottomRight, [ton(wand, 0.12), wand, ton(wand, -0.22)], const [0, 0.5, 1]));
  switch (m) {
    case _Wand.glatt:
      break;
    case _Wand.streifen:
      for (var x = (r.left / 1.5).floor() * 1.5; x < r.right; x += 1.5) {
        c.drawRect(Rect.fromLTRB(math.max(x, r.left), r.top, math.min(x + 0.7, r.right), 0), Paint()..color = licht);
      }
    case _Wand.kachel:
      for (var y = -1.4; y > r.top; y -= 1.4) {
        s.strich(Offset(r.left, y), Offset(r.right, y), tief, 0.08);
      }
      for (var x = (r.left / 1.4).ceil() * 1.4; x < r.right; x += 1.4) {
        s.strich(Offset(x, r.top), Offset(x, 0), tief, 0.08);
      }
    case _Wand.stein:
      var k = 0;
      for (var y = 0.0; y > r.top; y -= 1.4) {
        s.strich(Offset(r.left, y), Offset(r.right, y), tief, 0.12);
        for (var x = (r.left / 2.6).ceil() * 2.6 + (k++).isEven.toDouble; x < r.right; x += 2.6) {
          s.strich(Offset(x, y), Offset(x, math.max(y - 1.4, r.top)), tief, 0.12);
        }
      }
    case _Wand.tupfen:
      for (var y = -0.9, z = 0; y > r.top; y -= 1.3, z++) {
        for (var x = (r.left / 1.8).ceil() * 1.8 + (z.isEven ? 0 : 0.9); x < r.right; x += 1.8) {
          s.kreis(Offset(x, y), 0.17, licht);
        }
      }
  }
  final b = Rect.fromLTRB(r.left, 0, r.right, r.bottom);
  c
    ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, [ton(boden, -0.2), boden]))
    ..drawRect(Rect.fromLTRB(r.left, -0.42, r.right, 0.04), Paint()..color = ton(wand, -0.45));
}

extension on bool {
  double get toDouble => this ? 1.3 : 0;
}

void _ecken(Stift s, Rect r) => s.c
  ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, const [Color(0x59000000), Color(0x00000000), Color(0x00000000), Color(0x59000000)], const [0, 0.15, 0.85, 1]))
  ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0x66000000), Color(0x00000000)], const [0, 0.2]));

void _bild(Stift s, Offset o, double b, double h, Color f) {
  s
    ..koerper(_eck(o.dx - b / 2, o.dy - h / 2, o.dx + b / 2, o.dy + h / 2, 0.1), _messing, h: 0.2, kante: 0.08)
    ..koerper(_eck(o.dx - b / 2 + 0.28, o.dy - h / 2 + 0.28, o.dx + b / 2 - 0.28, o.dy + h / 2 - 0.28), f, h: 0, kante: 0);
}

/// Wand und Boden eines Zimmers, auch für andere Bilder. [muster]: `glatt`, `streifen`, `kachel`, `stein` oder `tupfen`.
void maleZimmer(Stift s, Rect r, Color wand, Color boden, {String muster = 'glatt'}) => _zimmer(s, r, wand, boden, _Wand.values.byName(muster));

/// Die dunklen Ecken, zum Schluss über alles.
void maleZimmerecken(Stift s, Rect r) => _ecken(s, r);

/// Ein Tischchen mit zwei Beinen.
void _tischchen(Stift s, double l, double r, double y, Color f) {
  for (final x in [l + 0.7, r - 0.7]) {
    s.koerper(_eck(x - 0.22, y, x + 0.22, 0.3), ton(f, -0.2), h: 0.1, kante: 0.05);
  }
  s
    ..koerper(_eck(l + 0.4, y + 0.3, r - 0.4, y + 1), ton(f, -0.12), h: 0.1, kante: 0.05)
    ..koerper(_eck(l, y - 0.08, r, y + 0.42, 0.12), f, h: 0.25, kante: 0.07);
}

/// Eine Note, gezeichnet, denn in den Schriften fehlt sie.
void _note(Canvas c, Offset o, double g, Color f) {
  final p = Paint()..color = f;
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(-0.12)
    ..drawOval(Rect.fromCenter(center: Offset.zero, width: 1.1 * g, height: 0.8 * g), p)
    ..drawRect(Rect.fromLTRB(0.38 * g, -2.2 * g, 0.55 * g, 0), p)
    ..drawPath(Path()..moveTo(0.38 * g, -2.2 * g)..quadraticBezierTo(1.4 * g, -1.7 * g, 1.1 * g, -0.8 * g)..quadraticBezierTo(1.1 * g, -1.4 * g, 0.38 * g, -1.5 * g)..close(), p)
    ..restore();
}

final stromzimmer = <Stromgeraet, Geraetezimmer>{
  Stromgeraet.kuehlschrank: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF9FBFB2), const Color(0xFF8A6A4C), _Wand.kachel);
      // Ein Bord mit zwei Tassen, wo Platz ist.
      final x = r.right - 2.1;
      s.koerper(_eck(x - 1.6, -5.3, x + 1.6, -5, 0.08), const Color(0xFF7A4E2C), h: 0.2, kante: 0.05);
      for (final (d, f) in const [(-0.75, Color(0xFFC2563F)), (0.75, Color(0xFFE8DFC6))]) {
        s
          ..linie(kreisPfad(Offset(x + d + 0.55, -5.8), 0.3), f, 0.14)
          ..koerper(_eck(x + d - 0.5, -6.3, x + d + 0.5, -5.3, 0.16), f, h: 0.15, kante: 0.05);
      }
      _ecken(s, r);
    },
    (b) {
      final o = b.an * 0.05 * math.sin(b.t * 41);
      final s = b.s..c.save();
      s.c.translate(o - 1.1, 0);
      // Eine Blume obendrauf.
      s
        ..strich(const Offset(-0.9, -8.1), const Offset(-1.1, -9), b.n(const Color(0xFF3F7A46)), 0.16)
        ..kreis(const Offset(-1.12, -9.1), 0.36, b.n(const Color(0xFFE8A33A)))
        ..koerper(vieleck(const [Offset(-1.45, -8.2), Offset(-0.35, -8.2), Offset(-0.5, -7.3), Offset(-1.3, -7.3)]), b.n(const Color(0xFFB4693A)), h: 0, kante: 0.05)
        ..koerper(_eck(-2.2, -7.4, 2.2, 0.1, 0.9), b.n(_creme), h: 0, glanz: 0.4, kante: 0.12)
        ..strich(const Offset(-2.1, -5.4), const Offset(2.1, -5.4), b.n(const Color(0xFFA79E84)), 0.14)
        ..metall(_eck(1.2, -5, 1.6, -2.8, 0.2), b.n(const Color(0xFFC9CDD0)), h: 0)
        ..metall(_eck(1.2, -6.8, 1.6, -5.8, 0.2), b.n(const Color(0xFFC9CDD0)), h: 0)
        ..metall(_eck(-1.6, -6.7, -0.2, -6.2, 0.12), b.n(const Color(0xFFC9CDD0)), h: 0);
      // Die Tür schließt nicht ganz: Drinnen brennt Licht.
      s.strich(const Offset(-2.12, -5), const Offset(-2.12, -0.4), Color.fromRGBO(255, 236, 170, 0.95 * b.an), 0.24);
      b.schein(const Offset(-2.5, -2.4), 2.4, const Color(0x59FFE0A0));
      s.c.restore();
      b.brummt(const Offset(-1.1, -4), 3.2);
      // Und wenn er nicht mehr kühlt, taut er.
      final f = (1 - b.an) * (b.aus / 2).clamp(0.0, 1.0);
      if (f > 0.02) {
        b.c.drawOval(Rect.fromCenter(center: const Offset(-1, 0.55), width: 6 * f, height: 0.8 * f), Paint()..color = const Color(0xB38FC4E6));
        final v = (b.aus * 1.3) % 1;
        b.s.kreis(Offset(-0.2, -0.3 + 0.8 * v * v), 0.2, const Color(0xE6A9D6F2));
      }
    },
  ),
  Stromgeraet.fahrstuhl: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF8B5E4A), const Color(0xFF3A302A), _Wand.stein);
      final sch = Rect.fromLTRB(-3.6, r.top, 3.6, r.bottom);
      s.c.drawRect(sch, Paint()..color = const Color(0xFF2A2320));
      for (final x in const [-3.1, 3.1]) {
        s.metall(_eck(x - 0.2, r.top, x + 0.2, r.bottom), const Color(0xFF7E8286), h: 0.1);
      }
      // Über der Tür die Anzeige, wo er gerade sein will.
      _ecken(s, r);
    },
    (b) {
      // Er nimmt jedes Mal Anlauf, kommt ein Stück und rutscht zurück.
      final v = (b.t / 3.4) % 1, hub = v < 0.7 ? Curves.easeInOut.transform(v / 0.7) : 1 - Curves.bounceOut.transform((v - 0.7) / 0.3), y = -1.3 - 1.5 * hub * b.an, s = b.s, top = b.r.top;
      for (final x in const [-0.35, 0.35]) {
        s.strich(Offset(x, top), Offset(x, y - 5.4), b.n(const Color(0xFF9A9288)), 0.12);
      }
      s.c.save();
      s.c.translate(0, y);
      s
        ..koerper(_eck(-2.8, -5.5, 2.8, 0.2, 0.3), b.n(const Color(0xFF7A4E2C)), h: 0, kante: 0.14)
        ..metall(_eck(-1.2, -6, 1.2, -5.4, 0.2), b.n(const Color(0xFF8A8E92)), h: 0);
      s.c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2.1, -4.8, 2.1, -1.4), const Radius.circular(0.3)), Paint()..color = Color.lerp(const Color(0xFF0E0D12), const Color(0xFFFFDE94), b.an)!);
      // Darin steckt jemand mit einer Mütze.
      final kopf = b.an > 0.4 ? const Color(0xFF3A2A20) : const Color(0xFF17151B), kx = 0.3 * math.sin(b.t * 0.9) * b.an;
      s.c.save();
      s.c.clipRect(const Rect.fromLTRB(-2.1, -4.8, 2.1, -1.4));
      s
        ..kreis(Offset(kx, -2.9), 0.95, kopf)
        ..koerper(_eck(kx - 1.9, -2, kx + 1.9, 0, 0.7), kopf, h: 0, kante: 0, glanz: 0, tief: 0)
        ..koerper(vieleck([Offset(kx - 1.05, -3.2), Offset(kx - 0.9, -4.1), Offset(kx + 0.9, -4.1), Offset(kx + 1.7, -3.25)]), kopf, h: 0, kante: 0, glanz: 0, tief: 0);
      final lid = (b.t * 0.6) % 1 < 0.08 ? 0.05 : 1.0;
      for (final x in const [-0.36, 0.42]) {
        s.c.drawOval(Rect.fromCenter(center: Offset(kx + x, -2.95), width: 0.42, height: 0.44 * lid), Paint()..color = const Color(0xFFFFF6E0));
        s.kreis(Offset(kx + x, -2.95), lid > 0.5 ? 0.11 : 0, const Color(0xFF17110C));
      }
      s.c.restore();
      s
        ..linie(_eck(-2.1, -4.8, 2.1, -1.4, 0.3), b.n(_messing), 0.2)
        ..strich(const Offset(0, -1.1), const Offset(0, 0), b.n(const Color(0xFF4A2D1B)), 0.12);
      s.c.restore();
      b.schein(Offset(0, y - 3.1), 4.6, const Color(0x73FFD27A));
      // Das Rad oben dreht mit.
      final w = y * 1.6, m = Offset(0, top + 0.9);
      s
        ..kreis(m, 1.1, b.n(const Color(0xFF6E7276)))
        ..kreis(m, 0.8, b.n(const Color(0xFF3B3E42)));
      for (var i = 0; i < 3; i++) {
        final d = Offset.fromDirection(w + i * math.pi / 3, 0.9);
        s.strich(m - d, m + d, b.n(const Color(0xFF9A9EA2)), 0.16);
      }
    },
  ),
  Stromgeraet.laterne: Geraetezimmer(
    (s, r) {
      s.c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF2A3A63), Color(0xFF6C7FA6)]));
      // Die Mauer des Hofs, der Schnee und eine Bank, auf der niemand sitzt.
      s.koerper(_eck(r.left - 1, -3.2, r.right + 1, 0.4), const Color(0xFF6E5A54), h: 0, kante: 0);
      for (var x = r.left; x < r.right; x += 1.7) {
        s.strich(Offset(x, -3), Offset(x, 0), const Color(0x40251C1A), 0.1);
      }
      s
        ..koerper(_eck(r.left - 1, -3.6, r.right + 1, -3, 0.3), const Color(0xFFEAF0F8), h: 0, kante: 0)
        ..koerper(Stift.weich([Offset(r.left - 3, 0.2), Offset(-2, -0.5), Offset(2, 0.1), Offset(r.right + 3, -0.4), Offset(r.right + 3, r.bottom + 3), Offset(r.left - 3, r.bottom + 3)]), const Color(0xFFE3EAF4), h: 0, kante: 0);
      final x = r.left + 2.4;
      for (final y in const [-1.7, -1.1]) {
        s.koerper(_eck(x - 1.7, y - 0.2, x + 1.7, y + 0.18, 0.1), const Color(0xFF7A5230), h: 0.15, kante: 0.05);
      }
      for (final d in const [-1.3, 1.3]) {
        s.strich(Offset(x + d, -1.1), Offset(x + d, 0.2), const Color(0xFF33302F), 0.22);
      }
      s.koerper(_eck(x - 1.8, -2.15, x + 1.8, -1.85, 0.15), const Color(0xFFF4F8FC), h: 0, kante: 0);
    },
    (b) {
      final s = b.s, dunkel = 1 - b.an;
      // Erst wenn sie aus ist, sieht man die Sterne.
      if (dunkel > 0.05) {
        for (var i = 0; i < 24; i++) {
          final x = b.r.left + (math.sin(i * 12.9898) * 43758.5453 % 1) * b.r.width, y = b.r.top + (math.sin(i * 78.233 + 1) * 24634.6345 % 1) * (b.r.height * 0.56);
          s.kreis(Offset(x, y), 0.09 + 0.05 * math.sin(b.t * 2 + i), Color.fromRGBO(255, 248, 224, 0.95 * dunkel));
        }
      }
      const o = Offset(1.6, -7);
      if (b.an > 0.02) {
        final k = Path()
          ..moveTo(1, -7)
          ..lineTo(2.2, -7)
          ..lineTo(6.4, 0.6)
          ..lineTo(-3.2, 0.6)
          ..close();
        b.c.drawPath(
          k,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.linear(o, const Offset(1.6, 0.6), [Color.fromRGBO(255, 214, 130, 0.5 * b.an), const Color(0x00FFD682)]),
        );
        for (var i = 0; i < 16; i++) {
          final v = (i * 0.27 + b.t * (0.16 + 0.02 * (i % 4))) % 1, w = 0.6 + 4.2 * v, x = 1.6 + w * math.sin(i * 2.4 + v * 2);
          s.kreis(Offset(x, -7 + 7.4 * v), 0.13, Color.fromRGBO(255, 250, 235, 0.95 * b.an * (1 - v * 0.6)));
        }
      }
      s
        ..metall(_eck(1.4, -6.4, 1.8, 0.2), b.n(const Color(0xFF3C4A44)), h: 0)
        ..metall(_eck(1, -0.7, 2.2, 0.3, 0.2), b.n(const Color(0xFF3C4A44)), h: 0);
      b.c.drawPath(vieleck(const [Offset(0.7, -8.2), Offset(2.5, -8.2), Offset(2.1, -6.3), Offset(1.1, -6.3)]), Paint()..color = Color.lerp(const Color(0xFF2B3244), const Color(0xFFFFE6A0), b.an)!);
      s
        ..linie(vieleck(const [Offset(0.7, -8.2), Offset(2.5, -8.2), Offset(2.1, -6.3), Offset(1.1, -6.3)]), b.n(const Color(0xFF2E3A35)), 0.2)
        ..koerper(vieleck(const [Offset(0.3, -8.1), Offset(1.3, -9.1), Offset(1.9, -9.1), Offset(2.9, -8.1)]), b.n(const Color(0xFF3C4A44)), h: 0, kante: 0.06);
      b.schein(const Offset(1.6, -7.2), 4.4, const Color(0xCCFFD98A));
    },
  ),
  Stromgeraet.heizkessel: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF7D726A), const Color(0xFF55504A), _Wand.stein);
      for (final (y, b) in const [(-8.6, 0.34), (-7.6, 0.24)]) {
        s.metall(_eck(r.left, y - b, r.right, y + b), const Color(0xFFB0744A), h: 0.25);
      }
      s
        ..metall(_eck(-1.4, -8.6, -0.7, -6.4), const Color(0xFFB0744A), h: 0.2)
        ..metall(_eck(0.9, -7.6, 1.4, -6.4), const Color(0xFFB0744A), h: 0.2)
        ..koerper(_eck(-3, -6.8, 2.6, 0.2, 1.4), const Color(0xFF4C5A5E), h: 0.35, kante: 0.14)
        ..linie(_eck(-2.6, -6.3, 2.2, -0.3, 1.1), const Color(0x59000000), 0.1);
      for (final o in const [Offset(-2.3, -5.6), Offset(1.9, -5.6), Offset(-2.3, -0.7), Offset(1.9, -0.7)]) {
        s.kreis(o, 0.16, const Color(0xFF9AA4A6));
      }
      s
        ..metall(kreisPfad(const Offset(-0.2, -2.6), 1.65), const Color(0xFF7E888A), h: 0.1)
        ..kreis(const Offset(-0.2, -2.6), 1.3, const Color(0xFF1B1210))
        ..koerper(kreisPfad(const Offset(-0.2, -5.2), 0.72), const Color(0xFFF2EAD2), h: 0.1, kante: 0.12);
      _ecken(s, r);
    },
    (b) {
      final s = b.s;
      b.c
        ..save()
        ..clipPath(kreisPfad(const Offset(-0.2, -2.6), 1.3));
      s.kreis(const Offset(-0.2, -2.6), 1.4, Color.lerp(const Color(0xFF1B1210), const Color(0xFFB8501E), b.an)!);
      for (var i = 0; i < 5; i++) {
        final x = -1.2 + i * 0.5, h = (1.1 + 0.6 * math.sin(b.t * (6 + i) + i * 2)) * b.an;
        if (h < 0.1) continue;
        b.c.drawPath(
          Path()
            ..moveTo(x - 0.42, -1.2)
            ..quadraticBezierTo(x - 0.4, -1.4 - h * 0.7, x + 0.1 * math.sin(b.t * 9 + i), -1.4 - h * 1.25)
            ..quadraticBezierTo(x + 0.42, -1.4 - h * 0.6, x + 0.42, -1.2)
            ..close(),
          Paint()..color = i.isEven ? const Color(0xFFFFB640) : const Color(0xFFFFE08A),
        );
      }
      b.c.restore();
      b.schein(const Offset(-0.2, -2.4), 4.6, const Color(0x99FF9A3C), 0.9 + 0.1 * math.sin(b.t * 8));
      final w = math.pi * (1.1 + 0.62 * b.an + 0.02 * b.an * math.sin(b.t * 13));
      s.strich(const Offset(-0.2, -5.2), const Offset(-0.2, -5.2) + Offset.fromDirection(w, 0.56), const Color(0xFF7A2E1C), 0.14);
      // Davor liegt eine Katze, der das alles gehört.
      final kx = math.min(4.0, b.r.right - 1.6), atem = 0.06 * math.sin(b.t * 1.7), f = b.n(const Color(0xFFD08A45));
      s
        ..koerper(Path()..addOval(Rect.fromLTRB(kx - 1.6, -1.05 - atem, kx + 1.3, 0.35)), f, h: 0, kante: 0.05)
        ..kreis(Offset(kx - 1.05, -0.62), 0.62, f)
        ..koerper(vieleck([Offset(kx - 1.6, -0.95), Offset(kx - 1.5, -1.6), Offset(kx - 1.12, -1.18)]), f, h: 0, kante: 0)
        ..koerper(vieleck([Offset(kx - 0.98, -1.18), Offset(kx - 0.6, -1.6), Offset(kx - 0.52, -0.95)]), f, h: 0, kante: 0)
        ..linie(Path()..addArc(Rect.fromLTRB(kx - 0.9, -0.5, kx + 1.6, 0.45), 0.1, 1.9), ton(f, -0.2), 0.3);
      if (b.an > 0.5) {
        for (final x in const [-1.3, -0.82]) {
          s.linie(Path()..addArc(Rect.fromCenter(center: Offset(kx + x, -0.68), width: 0.3, height: 0.2), 0.2, 2.7), const Color(0xFF3A2414), 0.08);
        }
      } else {
        for (final x in const [-1.3, -0.82]) {
          s
            ..kreis(Offset(kx + x, -0.68), 0.19, const Color(0xFFE9F08A))
            ..kreis(Offset(kx + x, -0.68), 0.07, const Color(0xFF14180E));
        }
      }
    },
  ),
  Stromgeraet.klingel: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFFC7A86A), const Color(0xFF6B4530), _Wand.streifen);
      // Die Haustür mit einer Scheibe aus Milchglas.
      final x = r.right - 3;
      s
        ..koerper(_eck(x - 2.4, -8, x + 2.3, 0.1, 0.1), const Color(0xFF3F5E54), h: 0.25)
        ..linie(_eck(x - 1.8, -2.4, x + 1.7, -0.5, 0.1), const Color(0xFF2A403A), 0.14)
        ..koerper(_eck(x - 1.8, -7.3, x + 1.7, -3, 0.1), const Color(0xFF8FA6B4), h: 0, kante: 0.12)
        ..kreis(Offset(x - 2, -2.8), 0.26, _messing);
      final l = r.left + 1.9;
      s.metall(_eck(l - 1.3, -5.2, l + 1.3, -1, 0.2), const Color(0xFFC79A3F), h: 0.25);
      _ecken(s, r);
    },
    (b) {
      final s = b.s, l = b.r.left + 1.9, x = b.r.right - 3, v = (b.t % 2.6) / 2.6, laeutet = v < 0.4 && b.an > 0.5;
      // Draußen steht der Besuch. Meistens ist es eine Katze.
      final wer = (b.t / 2.6).floor() % 3, f = Color.fromRGBO(34, 44, 58, 0.62);
      b.c
        ..save()
        ..clipRect(Rect.fromLTRB(x - 1.7, -7.2, x + 1.6, -3.1));
      s.c.drawRect(Rect.fromLTRB(x - 1.8, -7.3, x + 1.7, -3), Paint()..color = Color.lerp(const Color(0xFF3B4A66), const Color(0xFFD8E4EA), b.an)!);
      if (wer == 0) {
        s
          ..kreis(Offset(x, -4.2), 0.9, f)
          ..koerper(vieleck([Offset(x - 0.85, -4.5), Offset(x - 0.75, -5.6), Offset(x - 0.1, -5)]), f, h: 0, kante: 0, glanz: 0, tief: 0)
          ..koerper(vieleck([Offset(x + 0.85, -4.5), Offset(x + 0.75, -5.6), Offset(x + 0.1, -5)]), f, h: 0, kante: 0, glanz: 0, tief: 0);
      } else if (wer == 1) {
        s
          ..kreis(Offset(x, -5.2), 0.85, f)
          ..koerper(_eck(x - 1.6, -4.2, x + 1.6, -1, 0.8), f, h: 0, kante: 0, glanz: 0, tief: 0)
          ..koerper(_eck(x - 1.3, -6, x + 1.3, -5.7, 0.1), f, h: 0, kante: 0, glanz: 0, tief: 0)
          ..koerper(_eck(x - 0.8, -6.9, x + 0.8, -5.8, 0.2), f, h: 0, kante: 0, glanz: 0, tief: 0);
      }
      b.c.restore();
      for (var i = 0; i < 8; i++) {
        final o = Offset(l - 0.62 + 1.24 * (i % 2), -4.6 + (i ~/ 2) * 1.05), hier = laeutet && i == (b.t / 2.6).floor() * 3 % 8;
        s
          ..kreis(o, 0.36, b.n(const Color(0xFF6E5120)))
          ..kreis(o, 0.27, Color.lerp(const Color(0xFF5A5648), hier ? const Color(0xFFFFFFFF) : const Color(0xFFFFE9A8), b.an)!);
        if (hier) b.schein(o, 1.4, const Color(0xCCFFE9A8));
      }
      // Die Glocke darüber.
      final m = Offset(l, -7.2), zit = laeutet ? 0.14 * math.sin(b.t * 70) : 0.0;
      s
        ..strich(m + const Offset(0, 0.9), m + Offset(1.1 + zit, 0.7), b.n(const Color(0xFF55504A)), 0.16)
        ..kreis(m + Offset(1.15 + zit, 0.6), 0.24, b.n(const Color(0xFF8A857C)))
        ..metall(Path()..addArc(Rect.fromCircle(center: m, radius: 1.05), math.pi, math.pi), b.n(const Color(0xFFD9B25A)), h: 0)
        ..metall(_eck(m.dx - 1.25, m.dy - 0.08, m.dx + 1.25, m.dy + 0.22, 0.1), b.n(const Color(0xFFD9B25A)), h: 0);
      if (laeutet) b.brummt(m - const Offset(0, 0.4), 2, const Color(0xFFFFF0C0));
    },
  ),
  Stromgeraet.radio: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF7A5A6E), const Color(0xFF6B4530), _Wand.tupfen);
      _bild(s, Offset(r.left + 1.8, -7), 2.2, 1.8, const Color(0xFF5E7F86));
      _tischchen(s, -4, 4, -2.6, const Color(0xFF7A4E2C));
      s
        ..koerper(Path()..addRRect(RRect.fromLTRBAndCorners(-3, -7.2, 3, -2.65, topLeft: const Radius.circular(2), topRight: const Radius.circular(2), bottomLeft: const Radius.circular(0.3), bottomRight: const Radius.circular(0.3))), const Color(0xFF8A5230), h: 0.3, kante: 0.14)
        ..koerper(Path()..addRRect(RRect.fromLTRBAndCorners(-2.5, -6.7, 0.5, -4.5, topLeft: const Radius.circular(1.6), topRight: const Radius.circular(0.3), bottomLeft: const Radius.circular(0.2), bottomRight: const Radius.circular(0.2))), const Color(0xFFC9AC74), h: 0, kante: 0.08);
      for (var x = -2.2; x < 0.4; x += 0.36) {
        s.strich(Offset(x, -6.3), Offset(x, -4.6), const Color(0x665A3A1E), 0.08);
      }
      for (final x in const [-2.0, 2.0]) {
        s.metall(kreisPfad(Offset(x, -3.5), 0.5), const Color(0xFFE0D2B0), h: 0.15);
      }
      _ecken(s, r);
    },
    (b) {
      final s = b.s, f = Color.lerp(const Color(0xFF2A2A30), const Color(0xFFFFE9A6), b.an)!;
      s
        ..koerper(_eck(-1.3, -4, 1.3, -3.1, 0.12), f, h: 0, kante: 0.08)
        ..strich(Offset(0.9 * math.sin(b.t * 0.4), -3.95), Offset(0.9 * math.sin(b.t * 0.4), -3.15), const Color(0xFFB0482A), 0.12)
        ..kreis(const Offset(1.7, -5.6), 0.7, const Color(0xFF17201A))
        ..kreis(const Offset(1.7, -5.6), 0.55, Color.lerp(const Color(0xFF1E2A22), const Color(0xFF6FE08A), b.an)!);
      final w = 0.35 + 0.3 * math.sin(b.t * 5).abs();
      b.c.drawArc(Rect.fromCircle(center: const Offset(1.7, -5.6), radius: 0.56), math.pi / 2 - w, 2 * w, true, Paint()..color = const Color(0xFF17201A));
      b
        ..schein(const Offset(0, -3.6), 2.6, const Color(0x99FFE09A))
        ..schein(const Offset(1.7, -5.6), 1.6, const Color(0x806FE08A));
      for (var i = 0; i < 3; i++) {
        final v = (b.t * 0.34 + i / 3) % 1;
        _note(b.c, Offset(-1 + 2.4 * math.sin(i * 2.2 + v * 3), -7.4 - 2.2 * v), 0.55, Color.fromRGBO(255, 236, 190, b.an * math.sin(math.pi * v)));
      }
    },
  ),
  Stromgeraet.waschmaschine: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFFBFD0D6), const Color(0xFF7A8890), _Wand.kachel);
      // Eine Leine mit dem, was schon fertig ist.
      s.linie(Path()..moveTo(r.left, -8.6)..quadraticBezierTo(0, -7.7, r.right, -8.7), const Color(0xFF6E5A46), 0.1);
      for (final (x, f) in const [(-3.4, Color(0xFFC2563F)), (-2.2, Color(0xFFE8B24A)), (3.1, Color(0xFF4F7FA0))]) {
        if (x > r.left + 0.8 && x < r.right - 0.8) s.koerper(Path()..addPolygon([Offset(x - 0.35, -8.1), Offset(x + 0.35, -8.1), Offset(x + 0.35, -6.8), Offset(x + 1, -6.5), Offset(x + 0.9, -6), Offset(x - 0.35, -6.1)], true), f, h: 0.12, kante: 0.05);
      }
      _ecken(s, r);
    },
    (b) {
      final s = b.s, w = 0.09 * b.an;
      b.c
        ..save()
        ..translate(w * math.sin(b.t * 37), w * math.sin(b.t * 29).abs() * -1);
      s
        ..koerper(_eck(-2.9, -6.2, 2.9, 0.1, 0.4), b.n(const Color(0xFFF1EEE6)), h: 0, kante: 0.12)
        ..strich(const Offset(-2.8, -4.9), const Offset(2.8, -4.9), b.n(const Color(0xFFB5B2A6)), 0.1)
        ..metall(kreisPfad(const Offset(1.9, -5.5), 0.42), b.n(const Color(0xFFC9CDD0)), h: 0)
        ..kreis(const Offset(0.8, -5.5), 0.2, Color.lerp(const Color(0xFF3A2A24), const Color(0xFFFFA23A), b.an)!)
        ..metall(kreisPfad(const Offset(0, -2.4), 2.05), b.n(const Color(0xFFB9BEC2)), h: 0)
        ..kreis(const Offset(0, -2.4), 1.65, b.n(const Color(0xFF5F87A0)));
      final dreh = b.an > 0.3 ? b.t * 5.4 : 0.6;
      for (final (i, f) in const [Color(0xFFD9503A), Color(0xFFF0C04A), Color(0xFFF4EFE2), Color(0xFF4FA06A)].indexed) {
        final a = dreh + i * math.pi / 2, o = const Offset(0, -2.4) + Offset.fromDirection(b.an > 0.3 ? a : math.pi * (0.32 + 0.13 * i), 0.95);
        b.c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(a);
        s.koerper(_eck(-0.55, -0.26, 0.55, 0.26, 0.24), b.n(f), h: 0, kante: 0.04);
        b.c.restore();
      }
      b.c.drawArc(
        Rect.fromCircle(center: const Offset(0, -2.4), radius: 1.35),
        3.5,
        1,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.24
          ..strokeCap = StrokeCap.round
          ..color = const Color(0x99FFFFFF),
      );
      b.c.restore();
      b.brummt(const Offset(0, -3), 4);
    },
  ),
  Stromgeraet.ventilator: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFFD9B98A), const Color(0xFF7A5438), _Wand.glatt);
      // Ein Kalender, dessen Blätter flattern wollen.
      s.koerper(_eck(r.left + 0.7, -8, r.left + 2.7, -5.6, 0.08), const Color(0xFFF4EDDA), h: 0.2, kante: 0.05);
      s.c.drawRect(Rect.fromLTRB(r.left + 0.7, -8, r.left + 2.7, -7.4), Paint()..color = const Color(0xFFB5563A));
      _tischchen(s, -3.6, 3.6, -2, const Color(0xFF8A5A36));
      s
        ..metall(_eck(-1.5, -2.45, 1.5, -2, 0.2), const Color(0xFF4E6E72), h: 0.2)
        ..metall(_eck(-0.24, -4, 0.24, -2.3), const Color(0xFF4E6E72), h: 0.1);
      _ecken(s, r);
    },
    (b) {
      final s = b.s;
      const m = Offset(0, -5.4);
      s.kreis(m, 2.3, b.n(const Color(0xFF3C5558)).withValues(alpha: 0.35));
      final w = b.an > 0.3 ? b.t * 17 : 0.4 + math.min(b.aus, 1.2) * 2;
      for (var i = 0; i < 4; i++) {
        final a = w + i * math.pi / 2, d = Offset.fromDirection(a), q = Offset.fromDirection(a + math.pi / 2);
        b.c.drawPath(
          Path()
            ..moveTo(m.dx, m.dy)
            ..quadraticBezierTo((m + d * 1.2 + q * 1.1).dx, (m + d * 1.2 + q * 1.1).dy, (m + d * 2.05).dx, (m + d * 2.05).dy)
            ..quadraticBezierTo((m + d * 1.3 - q * 0.2).dx, (m + d * 1.3 - q * 0.2).dy, m.dx, m.dy),
          Paint()..color = b.n(const Color(0xFF7FB6B4)).withValues(alpha: b.an > 0.5 ? 0.62 : 1),
        );
      }
      for (final r in const [2.35, 1.6, 0.85]) {
        s.linie(kreisPfad(m, r), b.n(const Color(0xFFD6DBDC)), r > 2 ? 0.2 : 0.07);
      }
      for (var i = 0; i < 12; i++) {
        s.strich(m + Offset.fromDirection(i * math.pi / 6, 0.4), m + Offset.fromDirection(i * math.pi / 6, 2.3), b.n(const Color(0xFFD6DBDC)), 0.06);
      }
      s.metall(kreisPfad(m, 0.48), b.n(_messing), h: 0);
      // Bunte Bänder am Gitter: Sie wehen, oder sie hängen.
      for (final (i, f) in const [Color(0xFFD9503A), Color(0xFFF0C04A), Color(0xFFF4EFE2)].indexed) {
        final o = m + Offset(1.6 + i * 0.35, -1.6 + i * 0.8), p = Path()..moveTo(o.dx, o.dy);
        for (var k = 1; k <= 8; k++) {
          final v = k / 8, weht = Offset(3.4 * v, 0.4 * math.sin(b.t * 14 + k * 0.9 + i)), haengt = Offset(0.05 * k, 2 * v), z = Offset.lerp(haengt, weht, b.an)!;
          p.lineTo(math.min(o.dx + z.dx, b.r.right - 0.2), o.dy + z.dy);
        }
        s.linie(p, b.n(f), 0.22);
      }
    },
  ),
  Stromgeraet.aquarium: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF52666E), const Color(0xFF5E4436), _Wand.streifen);
      _tischchen(s, -4.4, 4.4, -2.4, const Color(0xFF6E4426));
      _ecken(s, r);
    },
    (b) {
      final s = b.s;
      const q = Rect.fromLTRB(-3.9, -7.4, 3.9, -2.5);
      b.c
        ..save()
        ..clipRect(q)
        ..drawRect(q, Paint()..shader = ui.Gradient.linear(q.topCenter, q.bottomCenter, [Color.lerp(const Color(0xFF18283C), const Color(0xFF9BE4E6), b.an)!, Color.lerp(const Color(0xFF101A2A), const Color(0xFF2E8FA8), b.an)!]));
      s.koerper(Stift.weich(const [Offset(-5, -3), Offset(-2, -3.3), Offset(1, -2.9), Offset(5, -3.2), Offset(5, -1), Offset(-5, -1)]), b.n(const Color(0xFFD9C08A)), h: 0, kante: 0);
      for (final x in const [-3.0, -2.5, 2.9]) {
        final p = Path()..moveTo(x, -2.9);
        for (var k = 1; k <= 6; k++) {
          p.lineTo(x + 0.3 * math.sin(b.t * 1.3 * (0.3 + b.an) + k * 0.8 + x), -2.9 - k * 0.5);
        }
        s.linie(p, b.n(const Color(0xFF3F9A5A)), 0.26);
      }
      // Drei Fische. Im Dunkeln stehen sie da und warten.
      for (final (i, f) in const [Color(0xFFF08A3A), Color(0xFFF4D45A), Color(0xFFE86A7A)].indexed) {
        final a = b.t * (0.5 + 0.14 * i) * (b.an > 0.4 ? 1 : 0.06) + i * 2.1, x = 2.6 * math.sin(a), y = -4.4 - i * 0.9 + 0.3 * math.sin(a * 2.3), d = math.cos(a) >= 0 ? 1.0 : -1.0, w = 0.2 * math.sin(b.t * 9 + i);
        b.c
          ..save()
          ..translate(x, y)
          ..scale(d, 1);
        s
          ..koerper(vieleck([const Offset(-0.5, 0), Offset(-1.15, -0.5 + w), Offset(-1.15, 0.5 + w)]), b.n(f), h: 0, kante: 0)
          ..koerper(ovalPfad(Offset.zero, 1.5, 0.86), b.n(f), h: 0, kante: 0.05)
          ..kreis(const Offset(0.42, -0.1), 0.15, const Color(0xFFFFFFFF))
          ..kreis(const Offset(0.46, -0.1), 0.07, const Color(0xFF14100E));
        b.c.restore();
      }
      for (var i = 0; i < 7; i++) {
        final v = (b.t * 0.5 + i / 7) % 1;
        s.linie(kreisPfad(Offset(1.9 + 0.2 * math.sin(v * 9 + i), -3 - 4.3 * v), 0.1 + 0.12 * v), Color.fromRGBO(255, 255, 255, 0.85 * b.an), 0.06);
      }
      b.c.restore();
      s
        ..linie(_eck(q.left, q.top, q.right, q.bottom, 0.1), b.n(const Color(0xFFB9C4C6)), 0.22)
        ..metall(_eck(-4.1, -7.9, 4.1, -7.3, 0.15), b.n(const Color(0xFF3C4448)), h: 0);
      b.schein(const Offset(0, -5.4), 6, const Color(0x5990F0F0));
    },
  ),
  Stromgeraet.eisenbahn: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF8AA0B8), const Color(0xFF7A5438), _Wand.tupfen);
      // Ein Regal mit Schachteln, davor die Platte mit der Landschaft.
      for (final (x, f) in const [(-3.0, Color(0xFFB5563A)), (-1.0, Color(0xFFE0B04A)), (1.2, Color(0xFF4F7F6A)), (3.0, Color(0xFF6A5A8A))]) {
        s.koerper(_eck(x - 0.8, -7.9, x + 0.7, -6.9, 0.06), f, h: 0.15, kante: 0.05);
      }
      s.koerper(_eck(-4.4, -6.9, 4.4, -6.6, 0.08), const Color(0xFF7A4E2C), h: 0.2, kante: 0.05);
      for (final x in const [-4.0, 4.0]) {
        s.koerper(_eck(x - 0.25, -2, x + 0.25, 0.3), const Color(0xFF5E3C22), h: 0.1, kante: 0.05);
      }
      s
        ..koerper(ovalPfad(const Offset(0, -2.7), 10, 3.8), const Color(0xFF6FA05A), h: 0.3, kante: 0.2)
        ..linie(ovalPfad(const Offset(0, -2.8), 7.8, 2.6), const Color(0xFF6E5A46), 0.62)
        ..linie(ovalPfad(const Offset(0, -2.8), 8, 2.72), const Color(0xFFC9CDD0), 0.1)
        ..linie(ovalPfad(const Offset(0, -2.8), 7.4, 2.4), const Color(0xFFC9CDD0), 0.1)
        ..koerper(Stift.weich(const [Offset(-1.6, -2.6), Offset(-0.9, -4.5), Offset(0.2, -4.9), Offset(1.1, -3.9), Offset(1.7, -2.6)]), const Color(0xFF8A9A6A), h: 0.15, kante: 0.05)
        ..koerper(vieleck(const [Offset(-0.5, -4.4), Offset(0.15, -4.95), Offset(0.7, -4.4), Offset(0.1, -4.2)]), const Color(0xFFF4F8FC), h: 0, kante: 0);
      _ecken(s, r);
    },
    (b) {
      final s = b.s, lauf = b.an > 0.3 ? b.t * 0.9 : 1.2, wagen = [for (var i = 0; i < 4; i++) lauf - i * 0.36]..sort((x, y) => math.sin(x).compareTo(math.sin(y)));
      const farben = [Color(0xFF2F4F6A), Color(0xFFB5402E), Color(0xFFE0B04A), Color(0xFF4F8F6A)];
      for (final a in wagen) {
        final i = ((lauf - a) / 0.36).round().clamp(0, 3), o = Offset(3.85 * math.cos(a), -2.8 + 1.28 * math.sin(a)), hinten = math.sin(a) < -0.1 && o.dx.abs() < 1.3;
        if (hinten) continue;
        final g = 0.8 + 0.2 * math.sin(a);
        b.c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(g);
        s.koerper(_eck(-0.62, -1, 0.62, 0.05, 0.16), b.n(farben[i]), h: 0, kante: 0.06);
        if (i == 0) {
          s
            ..koerper(_eck(-0.18, -1.6, 0.2, -0.95, 0.08), b.n(const Color(0xFF33302F)), h: 0, kante: 0.04)
            ..kreis(const Offset(0, -0.45), 0.2, Color.lerp(const Color(0xFF3A3A30), const Color(0xFFFFF0B0), b.an)!);
        } else {
          s
            ..kreis(const Offset(-0.26, -0.55), 0.15, Color.lerp(const Color(0xFF20222A), const Color(0xFFFFE9A8), b.an)!)
            ..kreis(const Offset(0.26, -0.55), 0.15, Color.lerp(const Color(0xFF20222A), const Color(0xFFFFE9A8), b.an)!);
        }
        for (final x in const [-0.36, 0.36]) {
          s.kreis(Offset(x, 0.08), 0.18, const Color(0xFF1C1816));
        }
        b.c.restore();
        if (i == 0) b.schein(o - const Offset(0, 0.4), 1.8, const Color(0x99FFF0B0));
      }
      // Zwei Häuschen mit Licht.
      for (final x in const [-1.9, 2.0]) {
        final o = Offset(x, -2.2);
        s
          ..koerper(_eck(o.dx - 0.5, o.dy - 0.8, o.dx + 0.5, o.dy), b.n(const Color(0xFFF0E6CC)), h: 0, kante: 0.04)
          ..koerper(vieleck([o + const Offset(-0.7, -0.75), o + const Offset(0, -1.4), o + const Offset(0.7, -0.75)]), b.n(const Color(0xFFB4563A)), h: 0, kante: 0.04)
          ..kreis(o + const Offset(0, -0.42), 0.16, Color.lerp(const Color(0xFF20222A), const Color(0xFFFFD75A), b.an)!);
      }
    },
  ),
  Stromgeraet.fernseher: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF6E7F62), const Color(0xFF6B4A38), _Wand.streifen);
      for (final (a, e) in const [(Offset(-2.2, -1.8), Offset(-2.9, 0.3)), (Offset(2.2, -1.8), Offset(2.9, 0.3))]) {
        s.strich(a, e, const Color(0xFF3A2414), 0.3);
      }
      s
        ..strich(const Offset(-0.1, -6.9), const Offset(-1.9, -9.2), const Color(0xFFC9CDD0), 0.12)
        ..strich(const Offset(0.1, -6.9), const Offset(1.7, -9.3), const Color(0xFFC9CDD0), 0.12)
        ..koerper(_eck(-3.8, -7, 3.8, -1.7, 0.5), const Color(0xFF7A4A2A), h: 0.3, kante: 0.14)
        ..koerper(_eck(-3.4, -6.6, 1.9, -2.1, 0.9), const Color(0xFF1C1A1C), h: 0, kante: 0.1);
      for (final y in const [-5.8, -4.5]) {
        s.metall(kreisPfad(Offset(2.85, y), 0.46), const Color(0xFFE0D2B0), h: 0.12);
      }
      for (var y = -3.5; y < -2.1; y += 0.32) {
        s.strich(Offset(2.3, y), Offset(3.4, y), const Color(0xFF3A2414), 0.12);
      }
      _ecken(s, r);
    },
    (b) {
      const q = Rect.fromLTRB(-3.1, -6.3, 1.6, -2.4);
      final rr = RRect.fromRectAndRadius(q, const Radius.circular(0.8)), s = b.s, fl = 0.86 + 0.14 * math.sin(b.t * 23) * math.sin(b.t * 7);
      b.c
        ..save()
        ..clipRRect(rr)
        ..drawRect(q, Paint()..color = Color.lerp(const Color(0xFF14161C), Color.lerp(const Color(0xFF7FA4C4), const Color(0xFFC8E0F0), fl), b.an)!);
      if (b.an > 0.1) {
        // Zwei streiten sich, sehr klein und sehr laut.
        final f = Color.fromRGBO(26, 32, 46, 0.85 * b.an);
        for (final (i, x) in const [-2.0, 0.5].indexed) {
          final h = 0.12 * math.sin(b.t * (7 + i * 2) + i * 2);
          s
            ..kreis(Offset(x, -4.6 + h), 0.6, f)
            ..koerper(_eck(x - 0.95, -3.9 + h, x + 0.95, -2, 0.5), f, h: 0, kante: 0, glanz: 0, tief: 0)
            ..strich(Offset(x + (i == 0 ? 0.7 : -0.7), -3.5 + h), Offset(x + (i == 0 ? 1.5 : -1.5), -4.3 + 5 * h), f, 0.28);
        }
        final y = q.top + ((b.t * 0.7) % 1) * q.height;
        b.c.drawRect(Rect.fromLTRB(q.left, y, q.right, y + 0.5), Paint()..color = Color.fromRGBO(255, 255, 255, 0.2 * b.an));
      } else if (b.aus < 1.6) {
        // Der Punkt in der Mitte, der als Letzter geht.
        s.kreis(q.center, 0.34 * (1 - b.aus / 1.6), const Color(0xFFEAF6FF));
      }
      b.c.restore();
      b.schein(q.center, 6, const Color(0x5990C4F0), fl);
    },
  ),
  Stromgeraet.baum: Geraetezimmer(
    (s, r) {
      _zimmer(s, r, const Color(0xFF8A4E4A), const Color(0xFF6B4A38), _Wand.streifen);
      s
        ..koerper(_eck(-1, -0.9, 1, 0.4, 0.15), const Color(0xFF7A4E2C), h: 0.2)
        ..koerper(_eck(-0.35, -2, 0.35, -0.8), const Color(0xFF5E3C22), h: 0, kante: 0.05);
      for (final (y, w) in const [(-1.4, 3.6), (-3.4, 2.9), (-5.3, 2.1), (-6.9, 1.3)]) {
        s.koerper(Stift.weich([Offset(-w, y), Offset(-w * 0.35, y - 1.7), Offset(0, y - 2.6), Offset(w * 0.35, y - 1.7), Offset(w, y), Offset(w * 0.5, y + 0.3), Offset(0, y), Offset(-w * 0.5, y + 0.3)]), const Color(0xFF3F7A4C), h: 0.2, kante: 0.06);
      }
      // Darunter liegt schon etwas.
      final x = math.min(3.7, r.right - 1.2);
      s
        ..koerper(_eck(x - 1, -1.2, x + 0.9, 0.4, 0.1), const Color(0xFFE0B04A), h: 0.2)
        ..strich(Offset(x - 0.05, -1.2), Offset(x - 0.05, 0.4), const Color(0xFFB5402E), 0.28);
      _ecken(s, r);
    },
    (b) {
      final s = b.s;
      const farben = [Color(0xFFFFD75A), Color(0xFFFF7A5A), Color(0xFF7AD0FF), Color(0xFF9AE88A), Color(0xFFFFA8E0)];
      var i = 0;
      for (final (y, w) in const [(-1.7, 2.9), (-3.6, 2.3), (-5.4, 1.6), (-7, 0.9)]) {
        for (var k = 0; k < 5; k++, i++) {
          final x = w * (k / 2 - 1), o = Offset(x, y - 0.5 * (1 - (k / 2 - 1).abs())), f = farben[i % 5], an = b.an * (0.45 + 0.55 * math.sin(b.t * 2.6 + i * 1.7).abs());
          s.kreis(o, 0.24, Color.lerp(b.n(ton(f, -0.4)), f, an)!);
          b.schein(o, 1.1, f.withValues(alpha: 0.75), an);
        }
      }
      final stern = Path(), m = const Offset(0, -9.3);
      for (var k = 0; k < 10; k++) {
        final p = m + Offset.fromDirection(-math.pi / 2 + k * math.pi / 5, k.isEven ? 0.75 : 0.32);
        k == 0 ? stern.moveTo(p.dx, p.dy) : stern.lineTo(p.dx, p.dy);
      }
      b.c.drawPath(stern..close(), Paint()..color = Color.lerp(const Color(0xFF6A5A34), const Color(0xFFFFE28A), b.an)!);
      b.schein(m, 2.2, const Color(0xB3FFE28A));
    },
  ),
};
