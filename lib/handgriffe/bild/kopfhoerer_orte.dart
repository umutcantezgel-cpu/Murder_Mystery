import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../kopfhoerer_spiel.dart' show Hoerort;
import 'stift.dart';
import 'stromgeraete.dart' show maleZimmer, maleZimmerecken;

/// Ein Ort, an dem ein Mikrofon hängt. Der Nullpunkt liegt in der Mitte auf dem Boden, das Bild ist rund zehn Einheiten hoch und mindestens zehn breit.
class Hoerbild {
  const Hoerbild(this.fest, this.lebt);
  final void Function(Stift s, Rect r) fest;
  final void Function(Hoerlage b) lebt;
}

/// Was ein Ort gerade tut: die Uhr [t] und wie weit jeder Schlag ist.
class Hoerlage {
  Hoerlage(this.c, this.r, this.ort, this.t) : s = Stift(c, 4);

  final Canvas c;
  final Stift s;
  final Rect r;
  final Hoerort ort;
  final double t;

  /// Null bis eins, solange der Schlag [i] dauert, sonst kleiner als null.
  double x(int i) => ort.stand(i, t);

  /// Ein Ausschlag, der mit dem Schlag [i] kommt und wieder geht.
  double hub(int i) => x(i) < 0 ? 0 : math.sin(math.pi * x(i));

  /// Der stärkste von allen.
  double get alle => [for (var i = 0; i < ort.schlaege.length; i++) hub(i)].reduce(math.max);

  /// Kleine Bögen neben etwas, das gerade klingt.
  void klingt(Offset o, double w, double k, [Color f = const Color(0xFFFFE9B0)]) {
    if (k <= 0.02) return;
    for (final d in const [-1.0, 1.0]) {
      for (var i = 0; i < 2; i++) {
        c.drawArc(
          Rect.fromCircle(center: o + Offset(d * (w - 0.7 + 0.7 * i), 0), radius: 0.9),
          d < 0 ? math.pi - 0.7 : -0.7,
          1.4,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.2
            ..strokeCap = StrokeCap.round
            ..color = f.withValues(alpha: (k * (1 - 0.4 * i)).clamp(0.0, 1.0)),
        );
      }
    }
  }
}

Path _eck(double l, double o, double r, double u, [double rund = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, r, u), Radius.circular(rund)));

const _messing = Color(0xFFC79A3F), _creme = Color(0xFFEDE4CC), _holz = Color(0xFF7A4E30);

void _lampe(Stift s, Offset o, double r) => s.c.drawCircle(
  o,
  r,
  Paint()
    ..blendMode = BlendMode.plus
    ..shader = const RadialGradient(colors: [Color(0x8CFFD890), Color(0x00FFD890)]).createShader(Rect.fromCircle(center: o, radius: r)),
);

/// Ein Mikrofon am Stab, mit rundem Korb.
void _mikro(Stift s, Offset fuss, double hoch, [double g = 1]) {
  final k = fuss - Offset(0, hoch);
  s
    ..strich(fuss, k, const Color(0xFF2B2B2E), 0.22 * g)
    ..koerper(ovalPfad(fuss, 1.5 * g, 0.4 * g), const Color(0xFF2B2B2E), h: 0.1, kante: 0.05)
    ..metall(eckPfad(k, 0.9 * g, 1.3 * g, 0.42 * g), const Color(0xFFB9BDC0), h: 0.15, kante: 0.07);
  for (final d in const [-0.3, 0.0, 0.3]) {
    s.strich(k + Offset(-0.38 * g, d * g), k + Offset(0.38 * g, d * g), const Color(0x80202226), 0.08 * g);
  }
}

const _haare = [Color(0xFF4A3426), Color(0xFFD9D3C6), Color(0xFF2A2220), Color(0xFFA06A3A), Color(0xFFC9A46A), Color(0xFF6E6258), Color(0xFF8A3E28)];
const _jacken = [Color(0xFF3E5C6E), Color(0xFF7A3E46), Color(0xFF54683E), Color(0xFF8A6A3A), Color(0xFF4E4468), Color(0xFF2F4A44)];

final hoerbilder = <Hoerort, Hoerbild>{
  // Achtzig Leute von hinten, und vorn ein Lautsprecher, auf den alle schauen.
  Hoerort.foyer: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF8C4A3C), const Color(0xFF5A3A2A), muster: 'streifen');
      s.koerper(_eck(-2.7, -9.4, 2.7, -3, 0.3), const Color(0xFF5E3A26), h: 0.3);
      for (final d in const [-1.0, 1.0]) {
        s.koerper(_eck(d < 0 ? -2.4 : 0.1, -9, d < 0 ? -0.1 : 2.4, -3), const Color(0xFF7D5236), h: 0, kante: 0.07);
        s.glas(_eck(d < 0 ? -2 : 0.5, -8.5, d < 0 ? -0.5 : 2, -5.6, 0.1), const Color(0xFFFFD890), h: 0, dichte: 0.5);
        for (final x in [4.6 * d, 8.2 * d]) {
          if (x.abs() > r.right - 0.6) continue;
          s
            ..koerper(_eck(x - 0.6, -8.4, x + 0.6, -7.1, 0.3), const Color(0xFFFFE6B0), h: 0.1, kante: 0.05)
            ..strich(Offset(x, -7.1), Offset(x, -6.5), _messing, 0.25);
          _lampe(s, Offset(x, -7.7), 2.6);
        }
      }
      maleZimmerecken(s, r);
    },
    (b) {
      final h = b.hub(0), g = b.hub(1), n = ((b.r.width - 0.6) / 2.1).floor();
      for (var z = 0; z < 3; z++) {
        final m = n - (z.isOdd ? 1 : 0), y = -3.1 + 1.55 * z, k = 0.86 + 0.14 * z;
        for (var i = 0; i < m; i++) {
          final x = (i - (m - 1) / 2) * 2.1, q = (i * 5 + z * 3) % 7, hustet = z == 1 && i == m ~/ 3, bonbon = z == 2 && i == (m * 2) ~/ 3;
          final o = Offset(x + 0.08 * math.sin(b.t * 0.8 + q), y + (hustet ? -0.7 * h : 0) + 0.05 * math.sin(b.t + i * 2.0));
          b.s
            ..kreis(o + const Offset(0.12, 1.5), 1.12 * k, const Color(0x40000000))
            ..koerper(_eck(o.dx - 1.05 * k, o.dy + 0.7, o.dx + 1.05 * k, o.dy + 3.4, 0.9), _jacken[(q + z) % 6], h: 0, kante: 0.06)
            ..kreis(o + Offset(0, 0.05 * k), 0.84 * k, const Color(0xFFD9AE90))
            ..koerper(ovalPfad(o - Offset(0, 0.14 * k), 1.72 * k, 1.66 * k), _haare[q], h: 0, kante: 0.05);
          if (hustet) b.klingt(o, 1.7, h);
          if (bonbon && g > 0) {
            final p = o + Offset(1.1, 0.8 - 0.3 * g);
            b.s
              ..koerper(vieleck([p + const Offset(-0.9, -0.4), p + const Offset(-0.3, 0), p + const Offset(-0.9, 0.4)]), const Color(0xFFE8B83A), h: 0, kante: 0.05)
              ..koerper(vieleck([p + const Offset(0.9, -0.4), p + const Offset(0.3, 0), p + const Offset(0.9, 0.4)]), const Color(0xFFE8B83A), h: 0, kante: 0.05)
              ..koerper(kreisPfad(p, 0.42), const Color(0xFFF6D35A), h: 0, kante: 0.05);
            b.klingt(p, 1.6, g * (0.6 + 0.4 * math.sin(b.t * 30)));
          }
        }
      }
    },
  ),
  // Ein langer Tisch, neun Stühle. Einer wackelt.
  Hoerort.studio: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF6E7F78), const Color(0xFF4A3B32), muster: 'tupfen');
      final w = math.min(r.right - 0.8, 8.8);
      for (final x in [-w * 0.55, w * 0.55]) {
        s
          ..strich(Offset(x, r.top), Offset(x, -8.3), const Color(0xFF26201C), 0.14)
          ..koerper(vieleck([Offset(x - 0.5, -8.4), Offset(x + 0.5, -8.4), Offset(x + 1.3, -7.3), Offset(x - 1.3, -7.3)]), const Color(0xFF2F6A5C), h: 0.1, kante: 0.06);
        _lampe(s, Offset(x, -6.9), 3.2);
      }
      for (var i = 0; i < 4; i++) {
        _stuhl(s, (i - 1.5) * w * 0.48, -4.9, 0.86);
      }
      s
        ..koerper(_eck(-w, -3.9, w, -2.7, 0.3), const Color(0xFF8A5A38), h: 0.4, kante: 0.1)
        ..koerper(_eck(-w + 0.3, -2.7, w - 0.3, -2, 0.1), const Color(0xFF6B432A), h: 0, kante: 0.05);
      for (var i = 0; i < 3; i++) {
        _mikro(s, Offset((i - 1) * w * 0.62, -3.5), 1.9, 0.8);
      }
      for (var i = 0; i < 5; i++) {
        if (i != 1) _stuhl(s, (i - 2) * w * 0.42, -2.2, 1);
      }
      maleZimmerecken(s, r);
    },
    (b) {
      final w = math.min(b.r.right - 0.8, 8.8), x = -w * 0.42, k = b.alle, d = math.sin(b.t * 26) * 0.17 * k;
      b.c
        ..save()
        ..translate(x + (d > 0 ? 0.9 : -0.9), 0.7)
        ..rotate(d)
        ..translate(-(d > 0 ? 0.9 : -0.9), -0.7);
      _stuhl(b.s, 0, -2.2, 1, const Color(0xFFB9763E));
      b.c.restore();
      b.klingt(Offset(x, -1.3), 2.1, k);
    },
  ),
  // Ein großes Rad im Schnee, und jemand, der dem Seil gut zuredet.
  Hoerort.bergstation: Hoerbild(
    (s, r) {
      final c = s.c;
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, Offset(0, 0), const [Color(0xFF2E4A78), Color(0xFF8AA6C8), Color(0xFFE8D2C0)], const [0, 0.6, 1]));
      for (final (x, h, b) in const [(-7.0, 6.4, 5.6), (1.0, 7.8, 6.4), (8.0, 6.0, 5.0)]) {
        final p = vieleck([Offset(x - b, 0), Offset(x - 0.7, -h), Offset(x + 0.4, -h + 0.5), Offset(x + b, 0)]);
        s
          ..koerper(p, const Color(0xFF6B7F9C), h: 0, kante: 0)
          ..koerper(vieleck([Offset(x - b * 0.34, -h * 0.66), Offset(x - 0.7, -h), Offset(x + 0.4, -h + 0.5), Offset(x + b * 0.3, -h * 0.68), Offset(x + 0.6, -h * 0.76), Offset(x - 0.5, -h * 0.6)]), const Color(0xFFF2F6FA), h: 0, kante: 0);
      }
      s.koerper(Path()..addRect(Rect.fromLTRB(r.left, -0.9, r.right, r.bottom)), const Color(0xFFF0F4F8), h: 0, kante: 0);
      // Der Pfeiler, der das Rad trägt.
      s
        ..koerper(vieleck([const Offset(-2.3, 0.2), const Offset(-1.4, -5.4), const Offset(-0.6, -5.4), const Offset(0.3, 0.2)]), const Color(0xFF55606A), h: 0.3)
        ..strich(const Offset(-1.9, -1.6), const Offset(-0.3, -3.4), const Color(0xFF3A434B), 0.24)
        ..strich(const Offset(-0.1, -1.6), const Offset(-1.6, -3.4), const Color(0xFF3A434B), 0.24);
    },
    (b) {
      final c = b.c, s = b.s, m = const Offset(-1, -5.6), w = b.t * 1.5 * math.pi, k = b.hub(0);
      for (final y in const [-2.7, 2.7]) {
        final p = Offset(m.dx, m.dy + y), d = y < 0 ? 1.0 : -1.0;
        s
          ..strich(Offset(b.r.left, p.dy + 0.5 * d), p, const Color(0xFF22282E), 0.3)
          ..strich(p, Offset(b.r.right, p.dy + 0.9 * d), const Color(0xFF22282E), 0.3);
        // Am Seil sieht man, wie es läuft.
        for (var x = b.r.left + (d * b.t * 4) % 1.8; x < b.r.right; x += 1.8) {
          final q = p.dy + (x < m.dx ? 0.5 * d * (m.dx - x) / (m.dx - b.r.left) : 0.9 * d * (x - m.dx) / (b.r.right - m.dx));
          s.strich(Offset(x, q - 0.09), Offset(x + 0.5, q + 0.09), const Color(0xFF9AA6B0), 0.12);
        }
      }
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(w);
      s
        ..linie(kreisPfad(Offset.zero, 2.6), const Color(0xFF9A5B22), 0.8)
        ..linie(kreisPfad(Offset.zero, 2.6), const Color(0xFFE2A03A), 0.5);
      for (var i = 0; i < 6; i++) {
        s.strich(Offset.zero, Offset.fromDirection(i * math.pi / 3, 2.4), const Color(0xFFD08F30), 0.34);
      }
      s.koerper(kreisPfad(Offset.zero, 0.7), const Color(0xFF4A5258), h: 0, kante: 0.08);
      c.restore();
      // Er hält den Hebel und spricht mit dem Seil.
      final e = Offset(math.min(b.r.right - 2.2, 4.8), 0);
      s
        ..strich(e + const Offset(-2, 0.2), e + const Offset(-1.5, -3), const Color(0xFF3A3A3E), 0.3)
        ..kreis(e + const Offset(-1.5, -3.1), 0.36, const Color(0xFFD9682B))
        ..koerper(_eck(e.dx - 1.2, -3.7, e.dx + 1.2, 0.3, 0.8), const Color(0xFF2F5C7A), h: 0.2, kante: 0.07)
        ..strich(e + const Offset(-0.6, -2.8), e + const Offset(-1.5, -2.9), const Color(0xFF274C66), 0.75)
        ..kreis(e + const Offset(0, -4.6), 0.98, const Color(0xFFD9A583))
        ..koerper(_eck(e.dx - 1.06, -5.9, e.dx + 1.06, -4.8, 0.5), const Color(0xFFC24B3A), h: 0, kante: 0.06)
        ..kreis(e + const Offset(0, -6), 0.36, _creme)
        ..kreis(e + const Offset(-0.5, -4.6), 0.11, const Color(0xFF2A1E18))
        ..koerper(ovalPfad(e + Offset(-0.62, -4.08), 0.5, 0.14 + 0.42 * k * (0.6 + 0.4 * math.sin(b.t * 17))), const Color(0xFF5A2A22), h: 0, kante: 0);
      if (k > 0) {
        final p = e + Offset(-2.6, -6.4 - 0.7 * b.x(0));
        c.drawPath(
          Path()
            ..moveTo(p.dx, p.dy + 0.9)
            ..cubicTo(p.dx - 1.9, p.dy - 0.2, p.dx - 0.8, p.dy - 1.5, p.dx, p.dy - 0.5)
            ..cubicTo(p.dx + 0.8, p.dy - 1.5, p.dx + 1.9, p.dy - 0.2, p.dx, p.dy + 0.9),
          Paint()..color = const Color(0xFFE8705A).withValues(alpha: k),
        );
      }
    },
  ),
  // Fünf Apparate auf einem Brett. Immer der, der gerade tutet, hüpft.
  Hoerort.telefon: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF4F6B78), const Color(0xFF3E332C));
      final a = math.min(r.width / 5.15, 3.3);
      s.koerper(_eck(-2.55 * a, -3.2, 2.55 * a, -2.3, 0.15), _holz, h: 0.4, kante: 0.08);
      for (var i = 0; i < 5; i++) {
        final x = (i - 2) * a;
        s
          ..koerper(_eck(x - a * 0.4, -9, x + a * 0.4, -7, 0.2), const Color(0xFF26343C), h: 0.2, kante: 0.06)
          ..koerper(kreisPfad(Offset(x, -8), a * 0.24), const Color(0xFF59351E), h: 0, kante: 0.08);
        s.linie(
          Path()
            ..moveTo(x, -7)
            ..cubicTo(x - 0.6, -6.2, x + 0.6, -5.8, x, -5),
          const Color(0xFF1E262B),
          0.16,
        );
        s.linie(
          Path()
            ..moveTo(x, -2.3)
            ..cubicTo(x + 0.4, -1.2, x - 0.5, -0.4, x + 0.3, 0.8),
          const Color(0xFF1E262B),
          0.16,
        );
      }
      maleZimmerecken(s, r);
    },
    (b) {
      final a = math.min(b.r.width / 5.15, 3.3), k = a / 2.2;
      const farben = [Color(0xFF2B2B2E), Color(0xFFB8432F), Color(0xFFE2D3AE), Color(0xFF3F7A5A), Color(0xFF8A9AA6)];
      for (var i = 0; i < 5; i++) {
        final x = (i - 2) * a, an = b.x(i) >= 0, h = an ? 0.5 + 0.5 * math.sin(b.t * 44).abs() : 0.0, o = Offset(x, -3.2);
        if (an) {
          b.s.kreis(Offset(x, -8), a * 0.22, const Color(0xFFFFD45A));
          _lampe(b.s, Offset(x, -8), a * 0.9);
        }
        b.s
          ..koerper(vieleck([o + Offset(-0.95 * k, 0), o + Offset(-0.62 * k, -1.25 * k), o + Offset(0.62 * k, -1.25 * k), o + Offset(0.95 * k, 0)]), farben[i], h: 0.15, kante: 0.06)
          ..kreis(o + Offset(0, -0.58 * k), 0.42 * k, const Color(0xFFF4EFE2))
          ..kreis(o + Offset(0, -0.58 * k), 0.17 * k, farben[i]);
        b.c
          ..save()
          ..translate(x + 0.1 * h * math.sin(b.t * 60), o.dy - 1.45 * k - 0.35 * h)
          ..rotate(0.1 * h * math.sin(b.t * 38));
        b.s.linie(
          Path()
            ..moveTo(-0.9 * k, 0.16 * k)
            ..quadraticBezierTo(0, -0.5 * k, 0.9 * k, 0.16 * k),
          ton(farben[i], i == 0 ? 0.22 : -0.12),
          0.46 * k,
        );
        b.c.restore();
        if (an) b.klingt(Offset(x, o.dy - 1 * k), a * 0.72, 1);
      }
    },
  ),
  // Hinter Glas: ein Mensch, ein Mikrofon, viel zu viel Luft.
  Hoerort.kabine: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF4A3A34), const Color(0xFF2E241F));
      final w = math.min(r.right - 0.8, 7.4);
      s
        ..koerper(_eck(-w, -9.6, w, -0.6, 0.4), const Color(0xFF6B4630), h: 0.4, kante: 0.1)
        ..koerper(_eck(-w + 0.6, -9, w - 0.6, -1.2, 0.2), const Color(0xFFC98F4E), h: 0, kante: 0.08);
      final f = Rect.fromLTRB(-w + 0.6, -9, w - 0.6, -1.2);
      s.c.drawRect(f, Paint()..shader = ui.Gradient.radial(const Offset(-1.6, -7), 8, const [Color(0xFFFFE0A0), Color(0xFFC9863E), Color(0xFF5E3820)], const [0, 0.5, 1]));
      for (var x = f.left + 0.9; x < f.right; x += 1.5) {
        for (var y = f.top + 0.8; y < f.bottom; y += 1.4) {
          s.kreis(Offset(x, y), 0.14, const Color(0x30301808));
        }
      }
    },
    (b) {
      final w = math.min(b.r.right - 0.8, 7.4), f = Rect.fromLTRB(-w + 0.6, -9, w - 0.6, -1.2), c = b.c, s = b.s, ein = b.x(0), aus = b.x(1);
      final luft = ein >= 0 ? math.sin(math.pi / 2 * ein) : (aus >= 0 ? 1 - aus : (b.t % b.ort.takt > 1 && b.t % b.ort.takt < 1.5 ? 1.0 : 0.0));
      const p = Color(0xFF2B1A14);
      c
        ..save()
        ..clipRect(f);
      final y = -0.75 * luft, o = Offset(0.9, -5.6 + y);
      // Die Schultern gehen viel zu hoch mit.
      s
        ..koerper(
          Path()
            ..moveTo(-2.6 - 0.2 * luft, 0)
            ..cubicTo(-2.5, -2.6 + y, -1.9, -3.7 + y, 0.1, -3.9 + y)
            ..lineTo(1.7, -3.9 + y)
            ..cubicTo(3.6, -3.7 + y, 4.2, -2.6 + y, 4.4 + 0.2 * luft, 0)
            ..close(),
          p,
          h: 0,
          kante: 0,
        )
        ..koerper(_eck(0.3, -4.6 + y, 1.5, -3.4 + y), p, h: 0, kante: 0)
        ..koerper(ovalPfad(o, 2.5, 2.9), p, h: 0, kante: 0)
        // Eine Frisur, die einmal modern war, und ein Kopfhörer darüber.
        ..koerper(ovalPfad(o + const Offset(0.35, -0.5), 3.1, 2.7), p, h: 0, kante: 0)
        ..linie(Path()..addArc(Rect.fromCenter(center: o + const Offset(0.2, -0.3), width: 3.5, height: 3.5), math.pi * 1.08, math.pi * 0.84), const Color(0xFF8A5A34), 0.32)
        ..koerper(_eck(o.dx + 0.1, o.dy - 0.7, o.dx + 1.1, o.dy + 0.9, 0.4), const Color(0xFF6E4630), h: 0, kante: 0.06);
      _mikro(s, const Offset(-2.6, -1), 4.2, 1.25);
      if (aus >= 0) {
        for (var i = 0; i < 3; i++) {
          final q = (aus * 1.2 - i * 0.12).clamp(0.0, 1.0);
          s.hauch(o + Offset(-1.6 - 2.6 * q, 0.7 + 0.35 * math.sin(i * 2.0 + b.t)), 0.4 + 0.8 * q, Color.fromRGBO(255, 246, 226, 0.5 * (1 - q) * (q > 0 ? 1 : 0)));
        }
      }
      c.restore();
      c.drawPath(vieleck([Offset(f.left + 0.6, f.bottom), Offset(f.left + 3.6, f.top), Offset(f.left + 5, f.top), Offset(f.left + 2, f.bottom)]), Paint()..color = const Color(0x1FFFFFFF));
      b.klingt(o + const Offset(-0.4, 0.4), 2.4, 0.8 * b.alle);
    },
  ),
  // Ein Topf, dessen Deckel nicht stillhalten kann.
  Hoerort.kueche: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFFD8CFA8), const Color(0xFF8A6A4A), muster: 'kachel');
      final w = math.min(r.right - 0.6, 6.6);
      s
        ..koerper(_eck(-w, -4.3, w, 0.4, 0.3), const Color(0xFFE9E4D6), h: 0.4, kante: 0.1)
        ..koerper(_eck(-w, -4.6, w, -3.9, 0.2), const Color(0xFF3B3E42), h: 0.1, kante: 0.06)
        ..koerper(_eck(-w + 0.8, -2.9, w - 0.8, -0.4, 0.3), const Color(0xFF2B2B2E), h: 0, kante: 0.1);
      for (var i = 0; i < 4; i++) {
        s.koerper(kreisPfad(Offset((i - 1.5) * w * 0.4, -3.4), 0.28), const Color(0xFFB8432F), h: 0.05, kante: 0.05);
      }
      for (final x in [-w * 0.72, w * 0.74]) {
        s
          ..strich(Offset(x, -9), Offset(x, -6.6), const Color(0xFF8A8F94), 0.2)
          ..koerper(ovalPfad(Offset(x, -6.3), 1.3, 1.1), const Color(0xFFA9AEB2), h: 0.1, kante: 0.06);
      }
      s.strich(Offset(-w, -9), Offset(w, -9), const Color(0xFF6B5A44), 0.3);
      maleZimmerecken(s, r);
    },
    (b) {
      final k = b.alle, s = b.s;
      for (var i = 0; i < 3; i++) {
        final v = (b.t * 0.5 + i / 3) % 1;
        s.hauch(Offset(-0.8 + 0.8 * i + 0.4 * math.sin(b.t * 2 + i), -8.2 - 1.6 * v), 0.7 + 0.8 * v, Color.fromRGBO(255, 255, 255, 0.5 * math.sin(math.pi * v)));
      }
      for (var i = 0; i < 5; i++) {
        final x = -1.4 + 0.7 * i;
        s.koerper(vieleck([Offset(x - 0.25, -4.5), Offset(x + 0.1 * math.sin(b.t * 9 + i), -5.1), Offset(x + 0.25, -4.5)]), const Color(0xFF5AA8E8), h: 0, kante: 0);
      }
      s
        ..koerper(_eck(-2.5, -7.9, 2.5, -4.9, 0.5), const Color(0xFFC2513C), h: 0.3, kante: 0.1)
        ..koerper(_eck(-3.3, -7.3, -2.4, -6.7, 0.2), const Color(0xFF8A3426), h: 0, kante: 0.05)
        ..koerper(_eck(2.4, -7.3, 3.3, -6.7, 0.2), const Color(0xFF8A3426), h: 0, kante: 0.05);
      b.c
        ..save()
        ..translate(0, -7.95 - 0.7 * k)
        ..rotate(0.16 * k * math.sin(b.t * 21));
      s
        ..koerper(
          Path()
            ..moveTo(-2.7, 0)
            ..quadraticBezierTo(0, -1.5, 2.7, 0)
            ..close(),
          const Color(0xFFD9695A),
          h: 0.1,
          kante: 0.08,
        )
        ..koerper(kreisPfad(const Offset(0, -0.95), 0.36), const Color(0xFF2B2B2E), h: 0, kante: 0.05);
      b.c.restore();
      b.klingt(const Offset(0, -8.4), 3.5, k, const Color(0xFFFFFFFF));
    },
  ),
  // Lauter Uhren, und eine hat einen Vogel.
  Hoerort.uhren: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF5E6B4A), const Color(0xFF5A4030), muster: 'streifen');
      final w = r.right - 0.6;
      for (final (x, y, g) in [(-w * 0.72, -6.2, 1.5), (w * 0.72, -5.6, 1.6), if (w > 7) (-w * 0.36, -3.4, 1.1), if (w > 7) (w * 0.36, -7.8, 1.1)]) {
        s
          ..koerper(kreisPfad(Offset(x, y), g), _holz, h: 0.3, kante: 0.1)
          ..koerper(kreisPfad(Offset(x, y), g * 0.78), _creme, h: 0, kante: 0.05);
        for (var i = 0; i < 12; i++) {
          final d = Offset.fromDirection(i * math.pi / 6);
          s.strich(Offset(x, y) + d * g * 0.6, Offset(x, y) + d * g * 0.7, const Color(0xFF3A2C20), 0.08);
        }
      }
      // Die Kuckucksuhr in der Mitte.
      s
        ..koerper(_eck(-1.9, -7.4, 1.9, -3.2, 0.2), const Color(0xFF6B4228), h: 0.4, kante: 0.1)
        ..koerper(vieleck(const [Offset(-2.7, -7), Offset(0, -9.6), Offset(2.7, -7), Offset(2.3, -6.6), Offset(0, -8.7), Offset(-2.3, -6.6)]), const Color(0xFF8A5A36), h: 0.2, kante: 0.08)
        ..koerper(kreisPfad(const Offset(0, -4.6), 1.1), _creme, h: 0, kante: 0.08)
        ..strich(const Offset(0, -4.6), const Offset(0.1, -5.3), const Color(0xFF3A2C20), 0.16)
        ..strich(const Offset(0, -4.6), const Offset(0.55, -4.3), const Color(0xFF3A2C20), 0.16)
        ..koerper(_eck(-0.75, -7.5, 0.75, -6, 0.3), const Color(0xFF24160E), h: 0, kante: 0.05);
      maleZimmerecken(s, r);
    },
    (b) {
      final s = b.s, w = b.r.right - 0.6, tick = math.sin(b.t * math.pi * 2), k = b.hub(0) > 0 ? math.sqrt(b.hub(0)) : 0.0;
      for (final (o, l, f) in [(const Offset(0, -3.2), 2.2, 1.0), (Offset(-w * 0.72, -4.7), 1.6, -1.0), (Offset(w * 0.72, -4), 2.0, 1.0)]) {
        final e = o + Offset.fromDirection(math.pi / 2 + 0.3 * tick * f, l);
        s
          ..strich(o, e, _messing, 0.13)
          ..koerper(kreisPfad(e, 0.42), _messing, h: 0.1, kante: 0.06);
      }
      if (k <= 0) {
        s.koerper(_eck(-0.7, -7.45, 0.7, -6.05, 0.25), const Color(0xFF8A5A36), h: 0, kante: 0.06);
        return;
      }
      final o = Offset(0, -6.6 + 0.12 * math.sin(b.t * 20));
      s
        ..koerper(ovalPfad(o + Offset(-0.1, 0.1), 1.2 + 0.5 * k, 1 + 0.4 * k), const Color(0xFF4A8AB0), h: 0.2, kante: 0.05)
        ..koerper(kreisPfad(o + Offset(-0.5 * k, -0.6 * k), 0.55), const Color(0xFF5E9CC2), h: 0, kante: 0.05)
        ..kreis(o + Offset(-0.62 * k, -0.68 * k), 0.1, const Color(0xFF14100C));
      final m = 0.25 * (0.5 + 0.5 * math.sin(b.t * 14)), n = o + Offset(-1 * k, -0.55 * k);
      s
        ..koerper(vieleck([n + Offset(0, -0.2), n + Offset(-0.8, -0.1 - m), n]), const Color(0xFFE8A83A), h: 0, kante: 0)
        ..koerper(vieleck([n + Offset(0, 0.2), n + Offset(-0.7, 0.1 + m), n]), const Color(0xFFD08F2A), h: 0, kante: 0);
      b.klingt(o, 2.4, k);
    },
  ),
  // Eine Gans im Stroh, mit einer klaren Meinung.
  Hoerort.gans: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF8A6644), const Color(0xFFC9A45A));
      for (var x = (r.left / 1.9).ceil() * 1.9; x < r.right; x += 1.9) {
        s.strich(Offset(x, r.top), Offset(x, 0), const Color(0x66402818), 0.16);
      }
      s
        ..koerper(_eck(2.2, -8.8, 4.9, -6.2, 0.1), const Color(0xFF5E3E26), h: 0.2, kante: 0.08)
        ..koerper(_eck(2.5, -8.5, 4.6, -6.5), const Color(0xFFBFE0EE), h: 0, kante: 0)
        ..strich(const Offset(3.55, -8.5), const Offset(3.55, -6.5), const Color(0xFF5E3E26), 0.2);
      final n = (r.width * 7).round();
      for (var i = 0; i < n; i++) {
        final x = s.z.zwischen(r.left, r.right), y = s.z.zwischen(-0.6, r.bottom), d = s.z.zwischen(-0.5, 0.5);
        s.strich(Offset(x, y), Offset(x + 1.2 * math.cos(d), y + 1.2 * math.sin(d)), i.isEven ? const Color(0xFFE8CB7A) : const Color(0xFFA9823E), 0.12);
      }
      maleZimmerecken(s, r);
    },
    (b) {
      final k = b.alle, s = b.s, ruhe = 0.1 * math.sin(b.t * 1.6), kopf = Offset(-2.6 - 0.9 * k, -7 + ruhe + 0.5 * k);
      const weiss = Color(0xFFF6F3EA), or = Color(0xFFE88A2E);
      for (final x in const [-0.2, 1.1]) {
        s
          ..strich(Offset(x, -1.4), Offset(x, 0.2), or, 0.34)
          ..koerper(vieleck([Offset(x - 0.9, 0.45), Offset(x, 0), Offset(x + 0.4, 0.45)]), or, h: 0, kante: 0.04);
      }
      s
        ..koerper(vieleck([const Offset(2.4, -4.2), Offset(4.6, -5.2 + ruhe), const Offset(3.4, -2.8)]), ton(weiss, -0.08), h: 0, kante: 0.05)
        ..koerper(ovalPfad(const Offset(0.6, -2.8), 5.6, 3.8), weiss, h: 0.3, kante: 0.08)
        ..linie(
          Path()
            ..moveTo(-1.2, -3)
            ..cubicTo(-3.2, -4.4, -0.9 - 0.4 * k, -5.8, kopf.dx, kopf.dy),
          ton(weiss, -0.12),
          1.36,
        )
        ..linie(
          Path()
            ..moveTo(-1.2, -3)
            ..cubicTo(-3.2, -4.4, -0.9 - 0.4 * k, -5.8, kopf.dx, kopf.dy),
          weiss,
          1.2,
        )
        ..koerper(ovalPfad(kopf, 1.7, 1.4), weiss, h: 0, kante: 0)
        ..kreis(kopf + const Offset(-0.25, -0.2), 0.16, const Color(0xFF1E1712));
      // Der Flügel hebt sich mit.
      b.c
        ..save()
        ..translate(-0.6, -3.6)
        ..rotate(-0.55 * k);
      s.koerper(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(1, -1.2, 3.4, -0.8, 4, 0.6)
          ..cubicTo(3, 1.6, 0.8, 1.7, 0, 0),
        ton(weiss, -0.05),
        h: 0.12,
        kante: 0.07,
      );
      b.c.restore();
      final n = kopf + const Offset(-0.72, 0.05), m = 0.1 + 0.55 * k;
      s
        ..koerper(vieleck([n + const Offset(0, -0.4), n + Offset(-1.5, -m), n + const Offset(0, 0.06)]), or, h: 0, kante: 0.04)
        ..koerper(vieleck([n + const Offset(0, 0), n + Offset(-1.3, m), n + const Offset(0, 0.4)]), ton(or, -0.15), h: 0, kante: 0.04);
      b.klingt(n + const Offset(-0.6, 0), 1.8, k);
    },
  ),
  // Eine Dachrinne tropft in einen Eimer.
  Hoerort.regen: Hoerbild(
    (s, r) {
      s.c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF3B4A5E), Color(0xFF6E8092), Color(0xFF4A5560)], const [0, 0.6, 1]));
      s
        ..koerper(Path()..addRect(Rect.fromLTRB(r.left, r.top + 1.4, -1.2, 0.3)), const Color(0xFFC9B48E), h: 0.3, kante: 0.08)
        ..koerper(_eck(math.max(r.left + 0.8, -6), -6.4, -2.6, -3, 0.1), const Color(0xFF6B4A30), h: 0.1, kante: 0.08)
        ..koerper(_eck(math.max(r.left + 0.8, -6) + 0.35, -6.05, -2.95, -3.35), const Color(0xFFFFD890), h: 0, kante: 0)
        ..koerper(Path()..addRect(Rect.fromLTRB(r.left, 0, r.right, r.bottom)), const Color(0xFF55606A), h: 0, kante: 0)
        ..koerper(vieleck([Offset(r.left, r.top), Offset(0.4, r.top), Offset(0.4, r.top + 1.2), Offset(r.left, r.top + 1.9)]), const Color(0xFF7A4236), h: 0.3, kante: 0.08)
        ..metall(_eck(r.left, r.top + 1.3, 1.5, r.top + 2.2, 0.4), const Color(0xFF8A9AA2), h: 0.2)
        ..metall(_eck(1, r.top + 1.6, 1.9, r.top + 2.8, 0.3), const Color(0xFF8A9AA2), h: 0.1);
      _lampe(s, const Offset(-4.4, -4.6), 3);
    },
    (b) {
      final s = b.s, o = b.r.top + 2.9, k = b.alle;
      for (var i = 0; i < 14; i++) {
        final x = b.r.left + (i * 3.7) % b.r.width, v = (b.t * 1.7 + i * 0.37) % 1, y = b.r.top + v * (b.r.height - 0.6);
        if (x < -1 && y < 0) continue;
        s.strich(Offset(x, y), Offset(x - 0.12, y + 0.9), const Color(0x59D8ECFA), 0.08);
      }
      // Der Tropfen ist unten, wenn es klingt.
      for (var i = 0; i < 4; i++) {
        final v = 1 - ((b.ort.schlaege[i].ab - b.t) % b.ort.takt) / 0.5;
        if (v > 0) s.koerper(ovalPfad(Offset(1.45, o + (-2.6 - o) * v * v), 0.36, 0.6), const Color(0xFFBFE4F6), h: 0, kante: 0.04);
      }
      s
        ..metall(vieleck(const [Offset(-0.3, -2.8), Offset(3.2, -2.8), Offset(2.8, 0.4), Offset(0.1, 0.4)]), const Color(0xFF7F8F98), h: 0.3)
        ..koerper(ovalPfad(const Offset(1.45, -2.8), 3.5, 0.8), const Color(0xFF9AD0E8), h: 0, kante: 0.12)
        ..linie(ovalPfad(const Offset(1.45, -2.8), 0.6 + 2.2 * (1 - k), 0.14 + 0.5 * (1 - k)), Color.fromRGBO(255, 255, 255, k), 0.12);
      if (k > 0) {
        for (final d in const [-1.0, 0.0, 1.0]) {
          s.kreis(Offset(1.45 + d * (0.5 + 0.8 * (1 - k)), -3 - 1.2 * k + 0.3 * d.abs()), 0.17, Color.fromRGBO(216, 240, 252, k));
        }
      }
      b.klingt(const Offset(1.45, -2.8), 2.9, k);
    },
  ),
  // Ein Hammer, ein Amboss, dreimal hintereinander.
  Hoerort.schmiede: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF4A4440), const Color(0xFF3A302A), muster: 'stein');
      final x = math.max(r.left + 2.6, -7.0);
      s
        ..koerper(_eck(x - 2.2, -6.6, x + 2.2, 0.2, 1.6), const Color(0xFF6B5A50), h: 0.3, kante: 0.1)
        ..koerper(_eck(x - 1.5, -4.6, x + 1.5, -1, 1.2), const Color(0xFF2A1812), h: 0, kante: 0.1)
        ..hauch(Offset(x, -1.8), 1.9, const Color(0xFFFF9A3A))
        ..koerper(_eck(0.2, -1.6, 3.2, 0.4, 0.2), const Color(0xFF6B4A30), h: 0.3, kante: 0.08)
        ..metall(vieleck(const [Offset(-1.6, -3.5), Offset(4.2, -3.5), Offset(4.2, -2.7), Offset(2.7, -2.3), Offset(2.7, -1.5), Offset(0.7, -1.5), Offset(0.7, -2.3), Offset(-0.4, -2.8)]), const Color(0xFF6E777E), h: 0.3);
      maleZimmerecken(s, r);
    },
    (b) {
      final s = b.s, x = math.max(b.r.left + 2.6, -7.0), k = b.alle;
      // Der Hammer ist unten, wenn es klingt, und holt vorher aus.
      var hoch = 0.35 + 0.05 * math.sin(b.t * 2);
      for (final e in b.ort.schlaege) {
        final v = (e.ab - b.t) % b.ort.takt, n = (b.t - e.ab) % b.ort.takt;
        if (v < 0.5) hoch = v < 0.12 ? v / 0.12 : 1 - 0.65 * ((v - 0.12) / 0.38);
        if (n < 0.3) hoch = 0.35 * n / 0.3;
      }
      _lampe(s, Offset(x, -2), 3.4 + 0.3 * math.sin(b.t * 7));
      s.koerper(_eck(0.6, -3.95, 3, -3.5, 0.1), Color.lerp(const Color(0xFFE8602A), const Color(0xFFFFD88A), k)!, h: 0, kante: 0.05);
      b.c
        ..save()
        ..translate(6, -3.4)
        ..rotate(0.95 * hoch);
      s
        ..koerper(_eck(-5, -0.55, 1.8, 0.05, 0.2), const Color(0xFFA9743E), h: 0.2, kante: 0.06)
        ..metall(_eck(-5.3, -1.3, -3.5, 0.75, 0.2), const Color(0xFF7F878C), h: 0.2)
        ..koerper(_eck(-0.4, -0.95, 1.3, 0.4, 0.5), const Color(0xFFC98F6A), h: 0, kante: 0.06);
      b.c.restore();
      if (k > 0) {
        for (var i = 0; i < 9; i++) {
          final d = Offset.fromDirection(-math.pi * (0.08 + 0.84 * i / 8), 0.7 + 2.6 * (1 - k) + 0.4 * (i % 3));
          s.kreis(const Offset(1.7, -3.9) + d, 0.14, Color.fromRGBO(255, 214, 120, k));
        }
      }
      b.klingt(const Offset(1.4, -3.2), 3.6, k);
    },
  ),
  // Eine Nähmaschine, die in einem Zug bis zum Saum will.
  Hoerort.naehstube: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFFB88A7A), const Color(0xFF6B4A36), muster: 'tupfen');
      final w = math.min(r.right - 0.6, 7.2);
      s
        ..koerper(_eck(-w + 0.6, -2.6, -w + 1.3, 0.5), const Color(0xFF3A2A22), h: 0.1, kante: 0.05)
        ..koerper(_eck(w - 1.3, -2.6, w - 0.6, 0.5), const Color(0xFF3A2A22), h: 0.1, kante: 0.05)
        ..koerper(_eck(-w, -3.3, w, -2.5, 0.2), const Color(0xFF9A6A42), h: 0.4, kante: 0.08);
      for (final (i, f) in const [Color(0xFFD9574A), Color(0xFF4A8AB0), Color(0xFFE2B03A), Color(0xFF5E9A5A)].indexed) {
        final x = -w * 0.62 + i * w * 0.41;
        s
          ..koerper(_eck(x - 0.4, -9.2, x + 0.4, -7.9, 0.15), f, h: 0.1, kante: 0.05)
          ..koerper(_eck(x - 0.55, -9.4, x + 0.55, -9.1, 0.1), _creme, h: 0, kante: 0.04)
          ..koerper(_eck(x - 0.55, -8, x + 0.55, -7.7, 0.1), _creme, h: 0, kante: 0.04);
      }
      s.koerper(_eck(-w * 0.8, -7.7, w * 0.8, -7.4), _holz, h: 0.2, kante: 0.05);
      // Die Maschine: schwarz, mit goldenen Ranken.
      s
        ..koerper(_eck(-3.4, -3.9, 3.2, -3.2, 0.2), const Color(0xFF1E1C1E), h: 0.2, kante: 0.08)
        ..koerper(
          Path()
            ..moveTo(3, -3.8)
            ..lineTo(3, -6.4)
            ..cubicTo(3, -7.2, 2.2, -7.1, 1.4, -7)
            ..lineTo(-2.4, -6.9)
            ..cubicTo(-3.3, -6.8, -3.3, -5.2, -2.6, -5)
            ..lineTo(-1.9, -5)
            ..cubicTo(-1.4, -5.8, 1.1, -6, 1.3, -5)
            ..lineTo(1.5, -3.8)
            ..close(),
          const Color(0xFF242124),
          h: 0.3,
          kante: 0.1,
        )
        ..linie(
          Path()
            ..moveTo(-1.8, -6.3)
            ..cubicTo(-0.8, -6.9, 0, -5.9, 1, -6.5)
            ..cubicTo(1.8, -6.9, 2.4, -6, 2.3, -4.8),
          const Color(0xFFD9AE4A),
          0.14,
        );
      maleZimmerecken(s, r);
    },
    (b) {
      final s = b.s, an = b.ort.schlaege.indexed.any((e) => b.x(e.$1) >= 0), y = an ? 0.5 + 0.5 * math.sin(b.t * 62) : 0.7, w = b.r.right;
      b.c
        ..save()
        ..translate(3.5, -5.7)
        ..rotate(an ? b.t * 24 : 0.4);
      s
        ..koerper(kreisPfad(Offset.zero, 1.15), const Color(0xFF3A3638), h: 0.1, kante: 0.1)
        ..linie(kreisPfad(Offset.zero, 0.85), const Color(0xFFD9AE4A), 0.12)
        ..strich(const Offset(-0.8, 0), const Offset(0.8, 0), const Color(0xFF8A8486), 0.2)
        ..strich(const Offset(0, -0.8), const Offset(0, 0.8), const Color(0xFF8A8486), 0.2);
      b.c.restore();
      s
        ..strich(Offset(-2.3, -5), Offset(-2.3, -4.6 + 0.6 * y), const Color(0xFFD8DCDE), 0.34)
        ..strich(Offset(-2.3, -4.6 + 0.6 * y), Offset(-2.3, -3.95 + 0.35 * y), const Color(0xFFF2F4F5), 0.12);
      // Der Stoff wandert, solange sie läuft.
      final weg = b.t * 3 % 1.4, tuch = Path()..moveTo(-w, -3.3);
      for (var x = -w; x <= 0.4; x += 0.5) {
        tuch.lineTo(x, -3.75 - (x < -3.6 ? 0.22 * math.sin(x * 2 + (an ? b.t * 9 : 0)) : 0));
      }
      tuch
        ..lineTo(0.4, -3.3)
        ..close();
      s.koerper(tuch, const Color(0xFF4A8AB0), h: 0.1, kante: 0.05);
      for (var x = -w - 1.4 + (an ? weg : 0); x < 0.2; x += 1.4) {
        if (x > -w) s.kreis(Offset(x, -3.5), 0.13, const Color(0xFFF4EFE2));
      }
      if (an) b.klingt(const Offset(-2.3, -4.3), 1.9, 0.7 + 0.3 * math.sin(b.t * 40), const Color(0xFFFFF6E0));
    },
  ),
  // Jemand schläft, und die Decke weiß, wie laut.
  Hoerort.schlafzimmer: Hoerbild(
    (s, r) {
      maleZimmer(s, r, const Color(0xFF44527A), const Color(0xFF3A3244), muster: 'streifen');
      s
        ..koerper(_eck(1.4, -9.2, 4.4, -5.6, 0.1), const Color(0xFFD8D2C2), h: 0.2, kante: 0.08)
        ..koerper(_eck(1.8, -8.8, 4, -6), const Color(0xFF1E2A4A), h: 0, kante: 0)
        ..kreis(const Offset(3.2, -7.7), 0.6, const Color(0xFFFFF2C0))
        ..kreis(const Offset(2.95, -7.85), 0.5, const Color(0xFF1E2A4A))
        ..strich(const Offset(2.9, -8.8), const Offset(2.9, -6), const Color(0xFFD8D2C2), 0.14);
      final w = math.min(r.right - 0.5, 7.4);
      s
        ..koerper(_eck(-w, -5.6, -w + 0.8, 0.5, 0.3), _holz, h: 0.2, kante: 0.08)
        ..koerper(_eck(w - 0.8, -3.8, w, 0.5, 0.3), _holz, h: 0.2, kante: 0.08)
        ..koerper(_eck(-w + 0.5, -1.7, w - 0.5, -0.3, 0.1), const Color(0xFF8A5E3A), h: 0.2, kante: 0.06)
        ..koerper(_eck(-w + 0.8, -2.6, w - 0.8, -1.5, 0.4), const Color(0xFFE6E0D2), h: 0, kante: 0.05)
        ..koerper(_eck(-w + 0.9, -3.9, -w + 4.4, -2.1, 0.8), const Color(0xFFF4EFE4), h: 0.1, kante: 0.06);
      maleZimmerecken(s, r);
    },
    (b) {
      final s = b.s, w = math.min(b.r.right - 0.5, 7.4), ein = b.x(0), aus = b.x(1), i = ein >= 0 ? ein : (aus >= 0 ? 1 - aus : (b.t % b.ort.takt > 1.3 && b.t % b.ort.takt < 1.65 ? 1.0 : 0.0));
      final h = 1.5 * math.sin(math.pi / 2 * i), o = Offset(-w + 2.9, -4.1);
      s
        ..kreis(o, 1.25, const Color(0xFFE0AE8E))
        ..koerper(
          Path()
            ..moveTo(o.dx - 1.3, o.dy - 0.3)
            ..cubicTo(o.dx - 1.2, o.dy - 1.9, o.dx + 0.9, o.dy - 2, o.dx + 1.1, o.dy - 0.6)
            ..close(),
          const Color(0xFFC24B3A),
          h: 0,
          kante: 0.06,
        )
        ..linie(
          Path()
            ..moveTo(o.dx - 0.9, o.dy - 1.3)
            ..quadraticBezierTo(o.dx - 2.2, o.dy - 1.8, o.dx - 2, o.dy + 0.1 - 0.4 * i),
          const Color(0xFFC24B3A),
          0.8,
        )
        ..kreis(Offset(o.dx - 2, o.dy + 0.4 - 0.4 * i), 0.42, _creme)
        ..strich(o + const Offset(0.1, -0.15), o + const Offset(0.65, -0.1), const Color(0xFF5A3426), 0.14)
        // Der Mund geht mit, der Schnurrbart flattert.
        ..koerper(ovalPfad(o + const Offset(0.75, 0.75), 0.5, 0.16 + 0.55 * i), const Color(0xFF5A2A22), h: 0, kante: 0)
        ..linie(
          Path()
            ..moveTo(o.dx + 0.1, o.dy + 0.5)
            ..quadraticBezierTo(o.dx + 0.7, o.dy + 0.1, o.dx + 1.4, o.dy + 0.5 - (aus >= 0 ? 0.25 * math.sin(b.t * 50) : 0)),
          const Color(0xFF7A5A3E),
          0.34,
        )
        ..koerper(
          Path()
            ..moveTo(-w + 3.6, -1.3)
            ..lineTo(-w + 3.8, -2.9)
            ..cubicTo(-w + 5, -3.6 - h, w - 4, -3.9 - h, w - 2.2, -3.2 - 0.3 * h)
            ..cubicTo(w - 1.2, -4.2, w - 0.9, -3, w - 0.8, -1.3)
            ..close(),
          const Color(0xFF5E8A9E),
          h: 0.2,
          kante: 0.08,
        )
        ..linie(
          Path()
            ..moveTo(-w + 4, -2.2)
            ..cubicTo(-w + 5.4, -2.7 - 0.7 * h, w - 4, -3 - 0.7 * h, w - 1.2, -2.4),
          const Color(0xFFE8D9B0),
          0.3,
        );
      b.klingt(o + const Offset(0.6, 0.6), 2.2, b.alle);
    },
  ),
};

void _stuhl(Stift s, double x, double y, double k, [Color f = const Color(0xFF9A6236)]) {
  for (final d in const [-0.72, 0.72]) {
    s.strich(Offset(x + d * k, y), Offset(x + d * 1.15 * k, y + 2.9 * k), ton(f, -0.35), 0.24 * k);
  }
  s
    ..koerper(_eck(x - 0.95 * k, y - 0.9 * k, x + 0.95 * k, y + 0.7 * k, 0.35 * k), f, h: 0.12, kante: 0.07)
    ..koerper(_eck(x - 1.05 * k, y + 1.1 * k, x + 1.05 * k, y + 1.7 * k, 0.2 * k), ton(f, -0.15), h: 0.05, kante: 0.05);
}
