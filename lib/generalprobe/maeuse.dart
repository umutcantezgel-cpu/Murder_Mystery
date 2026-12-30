import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Woran man eine Stammmaus erkennt.
enum Mausding { strickzeug, opernglas, bleistift, zwilling, fingerhut, muetze, brille, haube, zylinder, matrose, kopftuch, katze }

/// Fell, Bauch und Schatten.
const _felle = [
  (Color(0xFF9C97A3), Color(0xFFD8D3DC), Color(0xFF5E5867)),
  (Color(0xFFB08A66), Color(0xFFE9D3B8), Color(0xFF6D4D33)),
  (Color(0xFFEDE6DC), Color(0xFFFFFFFF), Color(0xFFA79B8B)),
  (Color(0xFF6E6670), Color(0xFFB7AEB8), Color(0xFF3B343E)),
  (Color(0xFFD0A56B), Color(0xFFF6E3C1), Color(0xFF85602F)),
];
const _rosa = Color(0xFFF0A8A6), _tinte = Color(0xFF241A22);

/// Eine Maus von vorn, bis zum Bauch. [fuss] ist die Mitte unten, [g] ihre Höhe samt Ohren.
/// [klatscht] geht von null (Pfoten auseinander) bis eins (zusammen); ohne Angabe hält sie die Pfoten still.
void maleMaus(Canvas c, Offset fuss, double g, {int fell = 0, Mausding? hat, double? klatscht, bool schlaeft = false}) {
  if (hat == Mausding.zwilling) {
    maleMaus(c, fuss + Offset(-g * 0.2, 0), g * 0.86, fell: 4, klatscht: klatscht, schlaeft: schlaeft);
    maleMaus(c, fuss + Offset(g * 0.2, 0), g * 0.86, fell: 4, klatscht: klatscht, schlaeft: schlaeft);
    return;
  }
  final katze = hat == Mausding.katze;
  final (ton, bauch, tief) = katze ? (const Color(0xFFE08A3C), const Color(0xFFFBE3C4), const Color(0xFF9A5317)) : _felle[(hat == null ? fell : hat.index + 1) % _felle.length];
  Paint f(Color x) => Paint()..color = x;
  Paint z(Color x, double b) => Paint()
    ..color = x
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b;
  c
    ..save()
    ..translate(fuss.dx, fuss.dy)
    ..scale(g);
  if (schlaeft) c.rotate(0.06);
  // Rumpf.
  c
    ..save()
    ..clipRect(const Rect.fromLTRB(-1, -2, 1, 0));
  final rumpf = Path()
    ..moveTo(-0.27, 0)
    ..cubicTo(-0.29, -0.28, -0.17, -0.44, 0, -0.44)
    ..cubicTo(0.17, -0.44, 0.29, -0.28, 0.27, 0)
    ..close();
  c
    ..drawPath(rumpf, z(tief, 0.03))
    ..drawPath(rumpf, Paint()..shader = ui.Gradient.linear(const Offset(-0.25, -0.4), const Offset(0.25, 0), [Color.lerp(ton, Colors.white, 0.12)!, ton, tief], const [0, 0.5, 1]))
    ..drawOval(const Rect.fromLTRB(-0.15, -0.33, 0.15, 0.08), f(bauch));
  if (hat != null) _kleid(c, hat, f, z);
  // Ohren, bei der Katze spitz und darüber die angeklebten.
  if (katze) {
    for (final s in const [-1.0, 1.0]) {
      final ohr = Path()..addPolygon([Offset(s * 0.27, -0.66), Offset(s * 0.24, -0.93), Offset(s * 0.07, -0.8)], true);
      c
        ..drawPath(ohr, z(tief, 0.03))
        ..drawPath(ohr, f(ton));
    }
  }
  void ohren(Color aussen, Color innen, {double dazu = 0}) {
    for (final s in const [-1.0, 1.0]) {
      final m = Offset(s * 0.235, -0.79 - dazu);
      c
        ..drawCircle(m, 0.155, z(tief, 0.028))
        ..drawCircle(m, 0.155, f(aussen))
        ..drawCircle(m + Offset(s * 0.006, 0.012), 0.1, f(innen));
    }
  }

  if (!katze) ohren(ton, _rosa);
  // Kopf.
  final kopf = katze ? const Rect.fromLTRB(-0.29, -0.85, 0.29, -0.37) : const Rect.fromLTRB(-0.25, -0.84, 0.25, -0.36);
  c
    ..drawOval(kopf, z(tief, 0.028))
    ..drawOval(kopf, Paint()..shader = ui.Gradient.radial(const Offset(-0.08, -0.7), 0.42, [Color.lerp(ton, Colors.white, 0.2)!, ton, Color.lerp(ton, tief, 0.55)!], const [0, 0.55, 1]));
  if (katze) {
    for (final (a, b) in const [(Offset(-0.06, -0.83), Offset(-0.05, -0.74)), (Offset(0, -0.85), Offset(0, -0.74)), (Offset(0.06, -0.83), Offset(0.05, -0.74)), (Offset(-0.27, -0.58), Offset(-0.19, -0.57)), (Offset(0.27, -0.58), Offset(0.19, -0.57))]) {
      c.drawLine(a, b, z(tief, 0.024));
    }
    // Zwei Mäuseohren aus Pappe, mit Klebeband.
    ohren(const Color(0xFFC9C3CE), const Color(0xFFF3C3C1), dazu: 0.08);
    for (final s in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(s * 0.2, -0.74)
        ..rotate(s * 0.7)
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: 0.15, height: 0.05), f(const Color(0xCCFFF3C4)))
        ..restore();
    }
  }
  // Schnauze, Nase, Schnurrhaare.
  c.drawOval(const Rect.fromLTRB(-0.125, -0.585, 0.125, -0.375), f(bauch));
  for (final s in const [-1.0, 1.0]) {
    for (final h in const [-0.03, 0.015]) {
      c.drawLine(Offset(s * 0.1, -0.49 + h * 0.4), Offset(s * 0.31, -0.5 + h * 2), z(tief.withValues(alpha: 0.6), 0.008));
    }
  }
  c
    ..drawPath(Path()..moveTo(-0.05, -0.455)..quadraticBezierTo(-0.025, -0.42, 0, -0.455)..quadraticBezierTo(0.025, -0.42, 0.05, -0.455), z(_tinte, 0.015))
    ..drawOval(const Rect.fromLTRB(-0.042, -0.56, 0.042, -0.5), f(katze ? const Color(0xFFD9746C) : const Color(0xFFE0706C)))
    ..drawCircle(const Offset(-0.012, -0.542), 0.01, f(const Color(0xAAFFFFFF)));
  // Augen.
  for (final s in const [-1.0, 1.0]) {
    final m = Offset(s * 0.105, -0.635);
    if (schlaeft || hat == Mausding.strickzeug) {
      c.drawArc(Rect.fromCircle(center: m, radius: 0.04), 0.2, math.pi - 0.4, false, z(_tinte, 0.018));
    } else if (katze) {
      c
        ..drawOval(Rect.fromCenter(center: m, width: 0.1, height: 0.085), f(const Color(0xFFE9E06A)))
        ..drawOval(Rect.fromCenter(center: m, width: 0.028, height: 0.08), f(_tinte));
    } else {
      c
        ..drawOval(Rect.fromCenter(center: m, width: 0.075, height: 0.088), f(_tinte))
        ..drawCircle(m + const Offset(-0.012, -0.018), 0.014, f(Colors.white));
    }
  }
  if (hat != null) _hut(c, hat, f, z);
  c.restore();
  // Pfoten.
  if (!schlaeft) {
    final t = klatscht ?? 0, weit = klatscht == null ? 0.13 : 0.15 - 0.105 * t, hoch = klatscht == null ? -0.2 : -0.27;
    for (final s in const [-1.0, 1.0]) {
      final p = Offset(s * weit, hoch);
      c
        ..drawLine(Offset(s * 0.21, -0.12), p, z(tief, 0.085))
        ..drawLine(Offset(s * 0.21, -0.12), p, z(ton, 0.062))
        ..drawCircle(p, 0.052, z(tief, 0.02))
        ..drawCircle(p, 0.052, f(const Color(0xFFF4BDB8)));
    }
  }
  _davor(c, hat, f, z);
  c.restore();
}

typedef _F = Paint Function(Color);
typedef _Z = Paint Function(Color, double);

/// Was unter dem Kinn sitzt.
void _kleid(Canvas c, Mausding hat, _F f, _Z z) {
  switch (hat) {
    case Mausding.opernglas || Mausding.muetze:
      _jacke(c, hat == Mausding.muetze ? const Color(0xFF55606B) : const Color(0xFF8E2F2F), f);
    case Mausding.zylinder || Mausding.brille:
      final fliege = Path()..addPolygon(const [Offset(0, -0.35), Offset(-0.1, -0.4), Offset(-0.1, -0.29), Offset(0, -0.34), Offset(0.1, -0.29), Offset(0.1, -0.4)], true);
      c
        ..drawPath(fliege, f(hat == Mausding.brille ? const Color(0xFF2F6F73) : const Color(0xFFB3262E)))
        ..drawCircle(const Offset(0, -0.345), 0.026, f(const Color(0xFF241A22)));
    case Mausding.matrose:
      c
        ..drawPath(Path()..addPolygon(const [Offset(-0.24, -0.4), Offset(0.24, -0.4), Offset(0.12, -0.24), Offset(0, -0.32), Offset(-0.12, -0.24)], true), f(const Color(0xFF2C4F86)))
        ..drawPath(Path()..addPolygon(const [Offset(-0.03, -0.32), Offset(0.03, -0.32), Offset(0.045, -0.17), Offset(0, -0.13), Offset(-0.045, -0.17)], true), f(const Color(0xFFC6352F)));
    case Mausding.fingerhut:
      for (var i = 0; i < 9; i++) {
        final w = math.pi * (0.1 + 0.8 * i / 8), p = Offset(-math.cos(w) * 0.2, -0.42 + math.sin(w) * 0.12);
        c
          ..drawCircle(p, 0.027, f(const Color(0xFFD9CDBB)))
          ..drawCircle(p + const Offset(-0.006, -0.007), 0.017, f(const Color(0xFFFFFDF6)));
      }
    case Mausding.haube:
      c
        ..drawPath(Path()..addPolygon(const [Offset(-0.14, -0.38), Offset(0.14, -0.38), Offset(0.17, 0.02), Offset(-0.17, 0.02)], true), f(const Color(0xFFFDFBF6)))
        ..drawPath(_herz(const Offset(0, -0.075), 0.055), f(const Color(0xFFD2323B)));
    case Mausding.kopftuch:
      c.drawPath(Path()..addPolygon(const [Offset(-0.2, -0.42), Offset(0.2, -0.42), Offset(0, -0.2)], true), f(const Color(0xFF7D4E9C)));
    case _:
      break;
  }
}

Path _herz(Offset m, double r) => Path()
  ..moveTo(m.dx, m.dy + r)
  ..cubicTo(m.dx - r * 1.7, m.dy - r * 0.2, m.dx - r * 0.8, m.dy - r * 1.4, m.dx, m.dy - r * 0.45)
  ..cubicTo(m.dx + r * 0.8, m.dy - r * 1.4, m.dx + r * 1.7, m.dy - r * 0.2, m.dx, m.dy + r)
  ..close();

void _jacke(Canvas c, Color farbe, _F f) {
  final jacke = Path()
    ..moveTo(-0.27, 0)
    ..cubicTo(-0.29, -0.28, -0.17, -0.42, -0.06, -0.42)
    ..lineTo(0, -0.28)
    ..lineTo(0.06, -0.42)
    ..cubicTo(0.17, -0.42, 0.29, -0.28, 0.27, 0)
    ..close();
  c.drawPath(jacke, f(farbe));
  for (var i = 0; i < 3; i++) {
    for (final s in const [-1.0, 1.0]) {
      c.drawCircle(Offset(s * 0.065, -0.2 + i * 0.085), 0.018, f(const Color(0xFFE3B346)));
    }
  }
}

/// Was auf dem Kopf oder im Gesicht sitzt.
void _hut(Canvas c, Mausding hat, _F f, _Z z) {
  switch (hat) {
    case Mausding.zylinder:
      final hoch = Path()..addPolygon(const [Offset(-0.145, -1.13), Offset(0.145, -1.13), Offset(0.125, -0.82), Offset(-0.125, -0.82)], true);
      c
        ..drawPath(hoch, f(const Color(0xFF2B2530)))
        ..drawRect(const Rect.fromLTRB(-0.129, -0.89, 0.129, -0.83), f(const Color(0xFF7A2859)))
        ..drawOval(const Rect.fromLTRB(-0.24, -0.85, 0.24, -0.775), f(const Color(0xFF37303D)))
        // Die Grille hebt den Deckel ein wenig.
        ..drawOval(const Rect.fromLTRB(-0.155, -1.19, 0.155, -1.1), f(const Color(0xFF453D4C)))
        ..drawLine(const Offset(0.05, -1.17), const Offset(0.13, -1.29), z(const Color(0xFF5E8C3A), 0.014))
        ..drawLine(const Offset(0.03, -1.17), const Offset(0.02, -1.31), z(const Color(0xFF5E8C3A), 0.014));
    case Mausding.fingerhut:
      final hut = Path()
        ..moveTo(-0.13, -0.8)
        ..lineTo(-0.1, -1.04)
        ..quadraticBezierTo(0, -1.11, 0.1, -1.04)
        ..lineTo(0.13, -0.8)
        ..close();
      c
        ..drawPath(hut, Paint()..shader = ui.Gradient.linear(const Offset(-0.13, 0), const Offset(0.13, 0), const [Color(0xFF8E939B), Color(0xFFF2F4F6), Color(0xFF7D828B)], const [0, 0.38, 1]))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.15, -0.835, 0.15, -0.785), const Radius.circular(0.02)), f(const Color(0xFFB9BEC6)));
      for (var r = 0; r < 3; r++) {
        for (var i = -2; i <= 2; i++) {
          c.drawCircle(Offset(i * 0.042 + (r.isOdd ? 0.02 : 0), -0.99 + r * 0.055), 0.009, f(const Color(0x885A6069)));
        }
      }
      c.drawPath(Path()..moveTo(0.1, -0.84)..quadraticBezierTo(0.27, -1.0, 0.21, -1.18)..quadraticBezierTo(0.1, -1.05, 0.1, -0.84), f(const Color(0xFFD25C86)));
    case Mausding.muetze:
      c
        ..drawPath(Path()..moveTo(-0.22, -0.76)..cubicTo(-0.24, -1.0, 0.24, -1.0, 0.22, -0.76)..close(), f(const Color(0xFF4B6A8F)))
        ..drawPath(Path()..moveTo(-0.24, -0.76)..quadraticBezierTo(0, -0.84, 0.24, -0.76)..quadraticBezierTo(0.02, -0.7, -0.24, -0.76), f(const Color(0xFF2E4562)))
        ..drawCircle(const Offset(0, -0.945), 0.022, f(const Color(0xFF2E4562)));
    case Mausding.matrose:
      c
        ..drawOval(const Rect.fromLTRB(-0.22, -1.0, 0.22, -0.8), f(const Color(0xFFFBFAF6)))
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.19, -0.875, 0.19, -0.785), const Radius.circular(0.03)), f(const Color(0xFF22406F)))
        ..drawPath(Path()..moveTo(0.17, -0.82)..lineTo(0.3, -0.7)..lineTo(0.22, -0.68)..lineTo(0.15, -0.79), f(const Color(0xFF22406F)))
        ..drawCircle(const Offset(0, -1.005), 0.035, f(const Color(0xFFC6352F)));
    case Mausding.haube:
      c
        ..drawPath(Path()..moveTo(-0.17, -0.79)..lineTo(-0.2, -0.97)..quadraticBezierTo(0, -1.05, 0.2, -0.97)..lineTo(0.17, -0.79)..quadraticBezierTo(0, -0.85, -0.17, -0.79), f(const Color(0xFFFDFBF6)))
        ..drawPath(_herz(const Offset(0, -0.925), 0.06), f(const Color(0xFFD2323B)));
    case Mausding.kopftuch:
      final tuch = Path()
        ..moveTo(-0.27, -0.5)
        ..cubicTo(-0.34, -0.98, 0.34, -0.98, 0.27, -0.5)
        ..cubicTo(0.24, -0.72, 0.12, -0.78, 0, -0.78)
        ..cubicTo(-0.12, -0.78, -0.24, -0.72, -0.27, -0.5)
        ..close();
      c.drawPath(tuch, f(const Color(0xFF7D4E9C)));
      for (final p in const [Offset(-0.18, -0.78), Offset(-0.05, -0.83), Offset(0.09, -0.825), Offset(0.2, -0.75)]) {
        c.drawCircle(p, 0.017, f(const Color(0xFFF6E3C1)));
      }
    case Mausding.brille:
      for (final s in const [-1.0, 1.0]) {
        c
          ..drawCircle(Offset(s * 0.105, -0.635), 0.078, f(const Color(0x44CFE9F2)))
          ..drawCircle(Offset(s * 0.105, -0.635), 0.078, z(const Color(0xFFC79431), 0.017));
      }
      c.drawArc(const Rect.fromLTRB(-0.035, -0.665, 0.035, -0.615), math.pi, math.pi, false, z(const Color(0xFFC79431), 0.017));
      for (final (a, b) in const [(Offset(-0.05, -0.83), Offset(-0.1, -0.93)), (Offset(0, -0.84), Offset(0.01, -0.96)), (Offset(0.05, -0.83), Offset(0.11, -0.92))]) {
        c.drawLine(a, b, z(const Color(0xFFF4EFE6), 0.028));
      }
    case Mausding.bleistift:
      c
        ..save()
        ..translate(0.27, -0.7)
        ..rotate(-0.55)
        ..drawRect(const Rect.fromLTRB(-0.16, -0.02, 0.12, 0.02), f(const Color(0xFFE9B437)))
        ..drawRect(const Rect.fromLTRB(-0.19, -0.02, -0.16, 0.02), f(const Color(0xFFD9746C)))
        ..drawPath(Path()..addPolygon(const [Offset(0.12, -0.02), Offset(0.19, 0), Offset(0.12, 0.02)], true), f(const Color(0xFFF0D9B4)))
        ..drawCircle(const Offset(0.18, 0), 0.008, f(_tinte))
        ..restore();
    case Mausding.opernglas:
      for (final s in const [-1.0, 1.0]) {
        final r = Rect.fromCenter(center: Offset(s * 0.088, -0.63), width: 0.15, height: 0.14);
        c
          ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.03)), f(const Color(0xFFC79431)))
          ..drawCircle(r.center, 0.057, f(const Color(0xFF2B2530)))
          ..drawCircle(r.center + const Offset(-0.015, -0.018), 0.02, f(const Color(0x99CFE9F2)));
      }
      c.drawLine(const Offset(0.16, -0.6), const Offset(0.27, -0.36), z(const Color(0xFFC79431), 0.022));
    case _:
      break;
  }
}

/// Was die Maus vor sich hält.
void _davor(Canvas c, Mausding? hat, _F f, _Z z) {
  if (hat != Mausding.strickzeug) return;
  final schal = Path()
    ..moveTo(-0.12, -0.24)
    ..lineTo(0.12, -0.24)
    ..lineTo(0.14, 0)
    ..lineTo(-0.1, 0)
    ..close();
  c.drawPath(schal, f(const Color(0xFFC6352F)));
  for (var i = 0; i < 3; i++) {
    c.drawLine(Offset(-0.115 + i * 0.006, -0.2 + i * 0.07), Offset(0.125 + i * 0.006, -0.2 + i * 0.07), z(const Color(0xFFF6E3C1), 0.022));
  }
  c
    ..drawLine(const Offset(-0.2, -0.33), const Offset(0.1, -0.22), z(const Color(0xFFD9CDBB), 0.018))
    ..drawLine(const Offset(0.2, -0.33), const Offset(-0.1, -0.22), z(const Color(0xFFD9CDBB), 0.018))
    ..drawCircle(const Offset(-0.2, -0.33), 0.022, f(const Color(0xFFE3B346)))
    ..drawCircle(const Offset(0.2, -0.33), 0.022, f(const Color(0xFFE3B346)));
}

/// Ein Sitz aus rotem Samt, von vorn. [fuss] ist die Mitte unten, [b] die Breite.
void maleSitz(Canvas c, Offset fuss, double b, {double licht = 1}) {
  final r = Rect.fromLTRB(fuss.dx - b * 0.47, fuss.dy - b * 0.86, fuss.dx + b * 0.47, fuss.dy), dunkel = (1 - licht) * 0.55;
  Color t(Color x) => Color.lerp(x, Colors.black, dunkel)!;
  c
    ..drawRRect(RRect.fromRectAndCorners(r, topLeft: Radius.circular(b * 0.26), topRight: Radius.circular(b * 0.26)), Paint()..color = t(const Color(0xFFB98427)))
    ..drawRRect(RRect.fromRectAndCorners(r.deflate(b * 0.035), topLeft: Radius.circular(b * 0.23), topRight: Radius.circular(b * 0.23)), Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [t(const Color(0xFFB4344C)), t(const Color(0xFF6E1730))]))
    ..drawCircle(r.center + Offset(0, -b * 0.08), b * 0.026, Paint()..color = t(const Color(0xFF4A0E20)));
}
