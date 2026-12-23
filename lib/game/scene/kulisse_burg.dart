import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../iso_math.dart';
import 'iso_pen.dart';
import 'palette.dart';

/// Bruchstein der Burg, passend zu den Außenmauern der Karte.
Color burgstein(ScenePalette pal) => mix(mix(pal.wand, const Color(0xFF8D8378), 0.55), const Color(0xFF7C7F86), 0.4);

/// Runder Mauerturm mit Zinnenkranz und Kegeldach. Er steht hinter der Karte
/// und verdeckt dort nur Landschaft. [r] ist der Radius in Kacheln, [hoch] die
/// Höhe bis zum Wehrgang, [dach] die des Kegeldachs. In [helle] sammeln sich die
/// Mitten der erleuchteten Scharten.
void maleRundturm(IsoPen pen, ScenePalette pal, Rng rng, {double r = 1.2, double hoch = 3.3, bool schnee = true, double? dach, List<Offset>? helle}) {
  final c = pen.c;
  const u = 0.5, v = 0.5;
  final stein = burgstein(pal);
  const weiss = Color(0xFFDDE6F2);
  final rw = r * IsoPen.rx, rh = r * IsoPen.ry;
  Offset an(double w, double z, [double k = 1]) => pen.p(u, v, z) + Offset(rw * k * math.cos(w), rh * k * math.sin(w));

  pen.cylinder(u, v, r * 1.12, 0, 0.3, shade(stein, -0.12), rTop: r);
  pen.cylinder(u, v, r, 0.2, hoch, stein);
  _steinlagen(c, pen, stein, rng, r, 0.3, hoch - 0.1);
  if (schnee) {
    // Schnee sammelt sich am Sockel.
    for (var i = 0; i < 9; i++) {
      final m = an(0.15 + i / 8 * 2.85, 0.02, 1.1);
      c.drawOval(Rect.fromCenter(center: m, width: 24 + rng.nextDouble() * 18, height: 8 + rng.nextDouble() * 5), Paint()..color = withAlpha(weiss, 0.8));
    }
  }
  // Schießscharten; hinter zweien brennt Licht.
  for (final (w, z, hell) in [(2.2, hoch * 0.3, false), (1.05, hoch * 0.44, true), (1.95, hoch * 0.64, true), (0.6, hoch * 0.76, false)]) {
    final m = an(w, z);
    final b = 4.4 * math.sin(w).clamp(0.35, 1.0);
    final loch = RRect.fromRectAndCorners(Rect.fromCenter(center: m, width: b * 1.5, height: 21), topLeft: Radius.circular(b), topRight: Radius.circular(b));
    c.drawRRect(loch.inflate(2), Paint()..color = shade(stein, 0.16));
    c.drawRRect(loch, Paint()..color = hell ? const Color(0xFFFFC46B) : const Color(0xFF14161D));
    if (hell) {
      helle?.add(m);
      c.drawCircle(m, 20, Paint()..shader = Gradient.radial(m, 20, const [Color(0x55FFB65A), Color(0x00FFB65A)]));
      c.drawLine(m.translate(0, -9), m.translate(0, 10), Paint()..color = const Color(0x99403020)..strokeWidth = 1);
    }
    if (schnee) c.drawOval(Rect.fromCenter(center: m.translate(0, 12), width: b * 2 + 5, height: 3), Paint()..color = weiss);
  }
  // Auskragung mit Konsolen, darüber die Brustwehr.
  for (var i = 0; i <= 12; i++) {
    final w = 0.12 + i / 12 * (math.pi - 0.24);
    final a = an(w, hoch - 0.2), b = an(w, hoch - 0.02, 1.12);
    c.drawLine(a, b, Paint()..color = shade(stein, -0.5)..strokeWidth = 5..strokeCap = StrokeCap.round);
  }
  pen.cylinder(u, v, r * 1.14, hoch - 0.05, hoch + 0.2, shade(stein, 0.05), top: shade(stein, -0.4));
  void zinne(double w) {
    final hinten = math.sin(w) < 0;
    const breit = 0.17;
    final f = shade(stein, hinten ? -0.35 : 0.1 - 0.32 * math.max(0, math.cos(w)));
    final z0 = hoch + 0.18, z1 = hoch + 0.52;
    final aussen = [for (var k = -2; k <= 2; k++) w + breit * k / 2];
    final flaeche = Path()..addPolygon([for (final q in aussen) an(q, z0, 1.14), for (final q in aussen.reversed) an(q, z1, 1.14)], true);
    final oben = Path()..addPolygon([for (final q in aussen) an(q, z1, 1.14), for (final q in aussen.reversed) an(q, z1, 0.94)], true);
    c.drawPath(flaeche, Paint()..color = f);
    if (!hinten) c.drawPath(flaeche, Paint()..color = withAlpha(shade(stein, -0.6), 0.5)..style = PaintingStyle.stroke..strokeWidth = 0.7);
    c.drawPath(oben, Paint()..color = schnee ? weiss : shade(stein, 0.25));
    if (schnee && !hinten) c.drawPath(Path()..addPolygon([for (final q in aussen) an(q, z1, 1.14)], false), Paint()..color = weiss..style = PaintingStyle.stroke..strokeWidth = 2.6..strokeCap = StrokeCap.round);
  }

  const n = 12;
  for (var i = 0; i < n; i++) {
    final w = (i + 0.5) / n * 2 * math.pi;
    if (math.sin(w) < 0) zinne(w);
  }
  _kegeldach(c, pen, r * 0.98, hoch + 0.12, hoch + 0.12 + (dach ?? 0.18 + r * 1.35), schnee, rng);
  for (var i = 0; i < n; i++) {
    final w = (i + 0.5) / n * 2 * math.pi;
    if (math.sin(w) >= 0) zinne(w);
  }
}

/// Fugen und einzelne hellere Steine auf der sichtbaren Hälfte des Mantels.
void _steinlagen(Canvas c, IsoPen pen, Color stein, Rng rng, double r, double z0, double z1) {
  final rw = r * IsoPen.rx, rh = r * IsoPen.ry;
  final fuge = Paint()
    ..color = withAlpha(shade(stein, -0.55), 0.42)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8;
  const lage = 0.2;
  var nr = 0;
  for (var z = z0; z < z1; z += lage, nr++) {
    final m = pen.p(0.5, 0.5, z);
    c.drawArc(Rect.fromCenter(center: m, width: rw * 2, height: rh * 2), 0, math.pi, false, fuge);
    for (var w = 0.1 + (nr.isOdd ? 0.12 : 0) + rng.nextDouble() * 0.06; w < math.pi - 0.05; w += 0.2 + rng.nextDouble() * 0.08) {
      final a = m + Offset(rw * math.cos(w), rh * math.sin(w));
      c.drawLine(a, a.translate(0, -lage * Iso.unitZ), fuge);
      if (rng.chance(0.3)) {
        final b = m + Offset(rw * math.cos(w + 0.18), rh * math.sin(w + 0.18));
        final hell = rng.chance(0.5);
        c.drawPath(
          Path()..addPolygon([a, b, b.translate(0, -lage * Iso.unitZ), a.translate(0, -lage * Iso.unitZ)], true),
          Paint()..color = hell ? withAlpha(shade(stein, 0.5), 0.13) : withAlpha(shade(stein, -0.7), 0.16),
        );
      }
    }
  }
}

void _kegeldach(Canvas c, IsoPen pen, double r, double z0, double z1, bool schnee, Rng rng) {
  const schiefer = Color(0xFF3F4A5C), weiss = Color(0xFFDDE6F2);
  final m = pen.p(0.5, 0.5, z0), s = pen.p(0.5, 0.5, z1);
  final rw = r * IsoPen.rx, rh = r * IsoPen.ry;
  final form = Path()
    ..moveTo(s.dx, s.dy)
    ..lineTo(m.dx - rw, m.dy)
    ..arcToPoint(Offset(m.dx + rw, m.dy), radius: Radius.elliptical(rw, rh), clockwise: false)
    ..close();
  Paint quer(List<Color> f) => Paint()..shader = Gradient.linear(Offset(m.dx - rw, 0), Offset(m.dx + rw, 0), f, const [0, 0.35, 1]);
  c.drawPath(form, quer([shade(schiefer, 0.1), shade(schiefer, 0.2), shade(schiefer, -0.45)]));
  c.save();
  c.clipPath(form);
  if (schnee) {
    // Oben liegt der Schnee dicht, zur Traufe rutscht er in Zungen ab.
    final decke = Path()..moveTo(s.dx, s.dy - 4);
    const n = 9;
    for (var i = 0; i <= n; i++) {
      final w = math.pi - i / n * math.pi;
      final k = 0.62 + 0.3 * rng.nextDouble();
      final p = Offset.lerp(s, m + Offset(rw * math.cos(w), rh * math.sin(w)), k)!;
      if (i == 0) {
        decke.lineTo(p.dx - 6, p.dy);
      } else {
        final q = Offset.lerp(s, m + Offset(rw * math.cos(w + math.pi / n / 2), rh * math.sin(w + math.pi / n / 2)), k + 0.14)!;
        decke.quadraticBezierTo(q.dx, q.dy, p.dx, p.dy);
      }
    }
    decke
      ..lineTo(m.dx + rw + 6, s.dy)
      ..close();
    c.drawPath(decke, quer([shade(weiss, -0.04), weiss, const Color(0xFF7D90B4)]));
  }
  for (var i = 1; i < 5; i++) {
    final k = i / 5;
    final o = Offset.lerp(s, m, k)!;
    c.drawArc(Rect.fromCenter(center: o, width: rw * 2 * k, height: rh * 2 * k), 0, math.pi, false, Paint()..color = const Color(0x2A101828)..style = PaintingStyle.stroke..strokeWidth = 1);
  }
  c.restore();
  // Wetterfahne.
  const eisen = Color(0xFF23262E);
  final spitze = s.translate(0, -20);
  c.drawLine(s.translate(0, 2), spitze, Paint()..color = eisen..strokeWidth = 1.6);
  c.drawPath(
    Path()
      ..moveTo(spitze.dx, spitze.dy)
      ..quadraticBezierTo(spitze.dx + 8, spitze.dy - 3, spitze.dx + 15, spitze.dy + 2.5)
      ..quadraticBezierTo(spitze.dx + 8, spitze.dy + 4, spitze.dx, spitze.dy + 8)
      ..close(),
    Paint()..color = const Color(0xFF9C3A3A),
  );
  c.drawCircle(spitze, 1.7, Paint()..color = const Color(0xFFC8A24A));
}
