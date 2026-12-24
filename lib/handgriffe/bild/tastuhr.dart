import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../tasten_spiel.dart';
import 'stift.dart';

/// Wo die Uhr in der Hand liegt und wo die Uhr im Kopf schwebt.
class Tastplan {
  Tastplan(Rect frei, Size g) {
    hoch = frei.height > frei.width;
    if (hoch) {
      m = math.min(frei.width / 50, frei.height / 77);
      final o = Offset(frei.center.dx, frei.top + math.max(0, (frei.height - 77 * m) / 2));
      uhr = o + Offset(0, 22 * m);
      r = 19.5 * m;
      kopf = o + Offset(3 * m, 59.5 * m);
      kr = 11 * m;
    } else {
      m = math.min(frei.width / 106, (g.height - frei.top) / 66);
      uhr = Offset(frei.center.dx - 19 * m, frei.top + 23.5 * m);
      r = 21.5 * m;
      kopf = Offset(frei.center.dx + 29 * m, frei.top + 20 * m);
      kr = 13 * m;
    }
  }

  late final bool hoch;
  late final double m, r, kr;
  late final Offset uhr, kopf;
}

/// Eine Uhr ohne Glas, im Dunkeln mit dem Daumen gesehen.
abstract final class Tastbild {
  static const _gold = Color(0xFFD9AE66), _warm = Color(0xFFFFD79A), _kreide = Color(0xFFD3E2F2);

  /// Die Uhr bei Licht, ohne Zeiger, [r] groß um den Ursprung.
  static void werk(Canvas c, double r) {
    final s = Stift(c, 611), m = r / 20;
    c
      ..save()
      ..scale(m);
    s
      ..metall(kreisPfad(Offset.zero, 21.6), _gold, h: 1.6)
      ..koerper(kreisPfad(Offset.zero, 20), const Color(0xFFB98A44), h: 0.3)
      ..koerper(kreisPfad(Offset.zero, 19.2), const Color(0xFFF4ECDA), h: 0, glanz: 0.18, tief: 0.12);
    s.koernung(kreisPfad(Offset.zero, 19), 260, const Color(0x33FFFFFF), const Color(0x22A07840), r: 0.1);
    s
      ..linie(kreisPfad(Offset.zero, 18.4), const Color(0xAA8A6A3A), 0.16)
      ..linie(kreisPfad(Offset.zero, 14), const Color(0x558A6A3A), 0.14);
    for (var i = 0; i < 60; i++) {
      final w = i * math.pi / 30, d = Offset(math.sin(w), -math.cos(w));
      s.strich(d * 18.4, d * (i % 5 == 0 ? 17.5 : 17.9), const Color(0xAA5A4426), i % 5 == 0 ? 0.3 : 0.14);
    }
    for (final (w, n) in const [(0.0, 2), (0.5, 1), (1.0, 1), (1.5, 1)]) {
      for (var i = 0; i < n; i++) {
        final a = w * math.pi + (n == 2 ? (i == 0 ? -0.09 : 0.09) : 0);
        s.metall(kreisPfad(Offset(math.sin(a), -math.cos(a)) * 16.6, 1), _gold, h: 0.7);
      }
    }
    c.restore();
  }

  static Path _zeiger(double laenge, double breit) => Path()
    ..moveTo(-breit * 0.35, breit * 1.4)
    ..lineTo(-breit * 0.4, -laenge * 0.2)
    ..quadraticBezierTo(-breit, -laenge * 0.62, 0, -laenge)
    ..quadraticBezierTo(breit, -laenge * 0.62, breit * 0.4, -laenge * 0.2)
    ..lineTo(breit * 0.35, breit * 1.4)
    ..close();

  static void _zeigerBeiLicht(Canvas c, double r, int minuten) {
    final s = Stift(c, 612), m = r / 20;
    c
      ..save()
      ..scale(m);
    s
      ..metall(gedreht(_zeiger(10.6, 1.7), Tastuhr.kurz(minuten), Offset.zero), const Color(0xFF3E5A86), h: 0.6)
      ..metall(gedreht(_zeiger(14.8, 1.2), Tastuhr.lang(minuten), Offset.zero), const Color(0xFF3E5A86), h: 0.8)
      ..metall(kreisPfad(Offset.zero, 1.5), _gold, h: 0.8);
    c.restore();
  }

  /// Was man hinter geschlossenen Augen sieht: nichts, aber farbig.
  static void dunkel(Canvas c, Size g, double t) {
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF08070C));
    const farben = [Color(0x2A5A3A78), Color(0x24305A78), Color(0x20784A3A), Color(0x1E3A6A58), Color(0x226A3A5A)];
    for (final (i, f) in farben.indexed) {
      final o = Offset(g.width * (0.5 + 0.42 * math.sin(t * 0.11 + i * 1.7)), g.height * (0.5 + 0.4 * math.cos(t * 0.09 + i * 2.3))), r = g.longestSide * (0.22 + 0.05 * math.sin(t * 0.2 + i));
      c.drawCircle(o, r, Paint()..shader = ui.Gradient.radial(o, r, [f, f.withAlpha(0)]));
    }
  }

  static void uhr(Canvas c, Tastplan p, TastenSpiel spiel, ui.Image licht, double t) {
    final r = p.r, h = spiel.hell, zitter = math.sin(t * 60) * 0.02 * r * spiel.zittern;
    c
      ..save()
      ..translate(p.uhr.dx + zitter, p.uhr.dy);
    if (h > 0) {
      c.drawCircle(Offset.zero, r * 2, Paint()..shader = ui.Gradient.radial(Offset.zero, r * 2, [_warm.withValues(alpha: 0.35 * h), _warm.withValues(alpha: 0)]));
    }
    // Der Sekundenschlag geht wie ein Ring durch die Hand.
    final k = spiel.tick;
    if (k < 0.7) c.drawCircle(Offset.zero, r * (0.15 + 1.3 * k), Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.02..color = _warm.withValues(alpha: 0.1 * (1 - k / 0.7)));
    c.rotate(spiel.uhr.dreh);
    if (h > 0) {
      final b = r * 1.2, voll = Rect.fromCircle(center: Offset.zero, radius: b);
      c
        ..saveLayer(voll, Paint()..color = Color.fromRGBO(0, 0, 0, h))
        ..drawImageRect(licht, Rect.fromLTWH(0, 0, licht.width.toDouble(), licht.height.toDouble()), voll, Paint()..filterQuality = FilterQuality.medium);
      _zeigerBeiLicht(c, r, spiel.uhr.minuten);
      c.restore();
    }
    if (h < 1) _gefuehlt(c, r, spiel, 1 - h);
    c.restore();
  }

  static void _gefuehlt(Canvas c, double r, TastenSpiel spiel, double a) {
    double auf(Taststueck s) => a * (spiel.gezeigt.contains(s.was) ? 1.0 : math.pow(s.spur, 0.7).toDouble());
    // Dass da etwas Rundes liegt, weiß die Hand auch so.
    c.drawCircle(Offset.zero, r, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.045..color = Color.fromRGBO(154, 122, 82, 0.16 * a));
    for (final s in spiel.stuecke) {
      final k = auf(s), o = Offset(s.ort.x, s.ort.y) * r;
      if (k <= 0.01 || s.was == 'kurz' || s.was == 'lang') continue;
      if (s.was == 'rand') {
        c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), math.atan2(s.ort.y, s.ort.x) - math.pi / 40, math.pi / 20, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.045..color = const Color(0xFF9A7A52).withValues(alpha: 0.5 * k));
        continue;
      }
      final b = r * 0.055;
      c
        ..drawCircle(o, b * 3, Paint()..shader = ui.Gradient.radial(o, b * 3, [_warm.withValues(alpha: 0.4 * k), _warm.withValues(alpha: 0)]))
        ..drawCircle(o, b, Paint()..shader = ui.Gradient.radial(o - Offset(b * 0.35, b * 0.4), b * 1.5, [const Color(0xFFFFF4D8).withValues(alpha: k), _gold.withValues(alpha: k), const Color(0xFF6A4A2A).withValues(alpha: k)], const [0, 0.5, 1]));
    }
    // Ein Zeiger ist ein Strich, der dort hell ist, wo der Daumen war.
    for (final was in const ['kurz', 'lang']) {
      final teile = [for (final s in spiel.stuecke) if (s.was == was) s], kraft = [for (final s in teile) auf(s)];
      if (kraft.every((k) => k <= 0.01)) continue;
      final von = Offset(teile.first.ort.x, teile.first.ort.y) * r, bis = Offset(teile.last.ort.x, teile.last.ort.y) * r, b = r * (was == 'kurz' ? 0.13 : 0.07), licht = Offset(-b * 0.16, -b * 0.2);
      void strich(Color f, double breit, double staerke, [Offset um = Offset.zero]) => c.drawLine(
        von + um,
        bis + um,
        Paint()
          ..strokeWidth = breit
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(von + um, bis + um, [for (final k in kraft) f.withValues(alpha: staerke * k)], [for (var i = 0; i < kraft.length; i++) i / (kraft.length - 1)]),
      );
      strich(_warm, b * 2.2, 0.12);
      strich(const Color(0xFFC49A58), b, 1);
      strich(const Color(0xFFFFF0CC), b * 0.36, 0.75, licht);
    }
  }

  /// Der Daumen selbst: ein warmer Fleck mit seinen Rillen.
  static void daumen(Canvas c, Offset o, double r, {bool fest = false}) {
    c.drawCircle(o, r * 2.4, Paint()..shader = ui.Gradient.radial(o, r * 2.4, [Color.fromRGBO(255, 190, 140, fest ? 0.26 : 0.12), const Color(0x00FFBE8C)]));
    for (var i = 1; i < 5; i++) {
      c.drawArc(Rect.fromCenter(center: o + Offset(0, r * 0.12 * i), width: r * 0.42 * i, height: r * 0.56 * i), math.pi * 0.94, math.pi * 1.12, false, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.07..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 210, 170, fest ? 0.4 : 0.22));
    }
  }

  /// Die Uhr im Kopf, mit Kreide gedacht.
  static void kopf(Canvas c, Tastplan p, TastenSpiel spiel, double t, {required bool wink}) {
    final r = p.kr, h = spiel.hell, f = Color.lerp(_kreide, _warm, h)!, zitter = math.sin(t * 50) * 0.05 * r * spiel.zittern;
    Paint stift(double breit, double a) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = breit * r
      ..strokeCap = StrokeCap.round
      ..color = f.withValues(alpha: a);
    // Eine Gedankenblase: drei kleine Kreise von der Hand zum Kopf, dann eine Wolke.
    final von = p.uhr + (p.hoch ? Offset(-p.r * 0.92, p.r * 0.72) : Offset(p.r * 0.86, -p.r * 0.74)), nach = p.kopf + (p.hoch ? Offset(-r * 1.62, -r * 0.62) : Offset(-r * 1.6, -r * 0.8));
    for (var i = 0; i < 3; i++) {
      c.drawCircle(Offset.lerp(von, nach, i / 2)! + Offset(0, 0.03 * r * math.sin(t * 1.4 + i)), r * (0.06 + 0.045 * i), stift(0.028, 0.4));
    }
    // Erst alle Ränder, dann alle Flächen darüber: So bleibt nur der Umriss.
    final ballen = [
      for (final (i, (x, y, b)) in const [(-0.95, -0.35, 0.62), (-0.45, -0.85, 0.62), (0.3, -0.95, 0.66), (0.95, -0.5, 0.64), (1.08, 0.2, 0.52), (0.68, 0.82, 0.6), (-0.05, 1.0, 0.56), (-0.72, 0.8, 0.58), (-1.08, 0.25, 0.54)].indexed)
        (p.kopf + Offset(x, y) * r * 0.92, r * (b + 0.02 * math.sin(t * 0.8 + i * 2.1))),
    ];
    const nacht = Color(0xFF10141E);
    for (final (o, b) in ballen) {
      c.drawCircle(o, b, Paint()..color = Color.lerp(nacht, f, 0.36)!);
    }
    for (final (o, b) in [...ballen, (p.kopf, r)]) {
      c.drawCircle(o, b - r * 0.03, Paint()..color = nacht);
    }
    c
      ..save()
      ..translate(p.kopf.dx + zitter, p.kopf.dy)
      ..drawCircle(Offset.zero, r, stift(0.035, 0.8))
      ..drawArc(Rect.fromCircle(center: const Offset(0.6, 0.3) * (r / 40), radius: r * 1.015), 0.4, 4.6, false, stift(0.018, 0.4));
    for (var i = 0; i < 12; i++) {
      if (i % 3 == 0) continue;
      final w = i * math.pi / 6, d = Offset(math.sin(w), -math.cos(w)) * r;
      c.drawLine(d * 0.95, d * 0.86, stift(0.03, 0.6));
    }
    for (final (i, z) in const ['12', '3', '6', '9'].indexed) {
      final w = i * math.pi / 2;
      final tp = TextPainter(text: TextSpan(text: z, style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: r * 0.26, height: 1, color: f.withValues(alpha: 0.9))), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, Offset(math.sin(w), -math.cos(w)) * r * 0.79 - Offset(tp.width / 2, tp.height / 2));
      tp.dispose();
    }
    final kurz = Tastuhr.kurz(spiel.gestellt), lang = Tastuhr.lang(spiel.gestellt), a = spiel.beruehrt || h > 0 ? 0.95 : 0.55;
    final dk = Offset(math.sin(kurz), -math.cos(kurz)) * r, dl = Offset(math.sin(lang), -math.cos(lang)) * r;
    c
      ..drawLine(-dk * 0.08, dk * 0.42, stift(0.12, a))
      ..drawLine(-dl * 0.1, dl * 0.62, stift(0.06, a))
      ..drawCircle(Offset.zero, r * 0.07, Paint()..color = f.withValues(alpha: a));
    if (wink) {
      final k = 0.5 + 0.5 * math.sin(t * 3.4);
      c
        ..drawCircle(dl * 0.62, r * (0.16 + 0.05 * k), stift(0.03, 0.3 + 0.5 * k))
        ..drawArc(Rect.fromCircle(center: Offset.zero, radius: r * 0.62), lang - math.pi / 2 + 0.34, 0.5 + 0.3 * k, false, stift(0.03, 0.3 + 0.5 * k));
    }
    c.restore();
  }
}
