import 'dart:math' as math;
import 'dart:ui';

import '../iso_math.dart';
import 'becken.dart';
import 'palette.dart';

/// Juttas heimliches Schwimmbecken im Schrebergarten: himmelblau, mit einem Delfin aus Mosaik auf dem Grund und
/// kleinen Lampen am Rand. Je nach Kapitel liegt eine Plane darüber, ganz oder halb, oder es ist zugefroren.
enum Delfinbecken {
  offen('delfin'),
  halb('delfin_halb'),
  eis('delfin_eis'),

  /// Unter der Plane ist nichts zu sehen, und betreten kann man sie nicht ([typZu]).
  plane('delfin_plane');

  const Delfinbecken(this.gestalt);

  /// Name im Feld `gestalt` der Kacheln.
  final String gestalt;

  /// Art der Kacheln unter der ganzen Plane.
  static const typZu = 'becken_zu';

  static Delfinbecken? aus(String? gestalt) => values.where((d) => d.gestalt == gestalt).firstOrNull;

  bool get nass => this == offen || this == halb;

  static const _plane = Color(0xFF2F6FB0), _stein = Color(0xFF9A958B), _white = Color(0xFFFFFFFF), _lampe = Color(0xFFFFE9B0);

  /// Auf der Bodenebene heißt „tiefer“: im Bild nach unten, also (+d, +d).
  static double _ab(double z) => -z * Iso.unitZ / (2 * Iso.halfH);

  static Paint _f(Color f) => Paint()..color = f;
  static Paint _s(Color f, double b) => Paint()
    ..color = f
    ..strokeWidth = b
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void boden(Canvas c, Rect r) {
    if (this == plane) return _planeUeber(c, r.inflate(0.1), 7);
    _rand(c, r);
    c.save();
    c.clipRect(r);
    _wasser(c, r);
    c.restore();
    for (final o in lampen(r)) {
      c.drawCircle(o, 0.34, Paint()..shader = Gradient.radial(o, 0.34, [withAlpha(_lampe, 0.6), withAlpha(_lampe, 0)]));
      c.drawCircle(o.translate(0.02, 0.02), 0.075, _f(const Color(0x66000000)));
      c.drawCircle(o, 0.065, _f(const Color(0xFFB08A46)));
      c.drawCircle(o.translate(-0.012, -0.012), 0.042, _f(const Color(0xFFFFF6DC)));
    }
    // Die halbe Plane hängt noch fest: zusammengeschoben am südlichen Rand.
    if (this == halb) _planeUeber(c, Rect.fromLTRB(r.left - 0.12, r.bottom - 1.05, r.right + 0.12, r.bottom + 0.14), 3, gerafft: true);
  }

  void _rand(Canvas c, Rect r) {
    final rand = r.inflate(0.17);
    c.drawRRect(RRect.fromRectAndRadius(rand.shift(const Offset(0.03, 0.03)), const Radius.circular(0.09)), _f(const Color(0x55000000)));
    c.drawRRect(RRect.fromRectAndRadius(rand, const Radius.circular(0.09)), _f(eisig ? const Color(0xFFE6EAEE) : const Color(0xFFDDD6C6)));
    final fuge = _s(const Color(0x44706A5C), 0.014);
    for (var x = r.left; x <= r.right + 0.01; x += 0.4) {
      c.drawLine(Offset(x, rand.top), Offset(x, r.top), fuge);
      c.drawLine(Offset(x, r.bottom), Offset(x, rand.bottom), fuge);
    }
    for (var y = r.top; y <= r.bottom + 0.01; y += 0.4) {
      c.drawLine(Offset(rand.left, y), Offset(r.left, y), fuge);
      c.drawLine(Offset(r.right, y), Offset(rand.right, y), fuge);
    }
    // Eine Reihe Mosaik unter der Kante, blau und weiß im Wechsel.
    var i = 0;
    for (var x = r.left + 0.05; x < r.right; x += 0.1, i++) {
      c.drawRect(Rect.fromCenter(center: Offset(x, r.top - 0.035), width: 0.08, height: 0.05), _f(i.isEven ? const Color(0xFF3E86C4) : const Color(0xFFF2F6F8)));
    }
    for (var y = r.top + 0.05; y < r.bottom; y += 0.1, i++) {
      c.drawRect(Rect.fromCenter(center: Offset(r.left - 0.035, y), width: 0.05, height: 0.08), _f(i.isEven ? const Color(0xFF3E86C4) : const Color(0xFFF2F6F8)));
    }
  }

  bool get eisig => this == eis;

  void _wasser(Canvas c, Rect r) {
    final dw = _ab(Becken.spiegel), dg = _ab(Becken.grund), w = r.shift(Offset(dw, dw)), g = r.shift(Offset(dg, dg));
    c.drawRect(r, _f(const Color(0xFF3A86B4)));
    c.drawPath(Path()..addPolygon([r.topLeft, r.topRight, w.topRight, w.topLeft], true), _f(const Color(0xFFBFE4F2)));
    c.drawPath(Path()..addPolygon([r.topLeft, r.bottomLeft, w.bottomLeft, w.topLeft], true), _f(const Color(0xFF93C9E2)));
    c.clipRect(w);
    c.drawRect(w, Paint()..shader = Gradient.linear(w.topLeft, w.bottomRight, const [Color(0xFF8ADAF4), Color(0xFF4DB8E4), Color(0xFF2E94CC)], const [0, 0.5, 1]));
    final fuge = _s(const Color(0x330E5A86), 0.012);
    for (var x = g.left - 1; x < g.right + 1; x += 0.2) {
      c.drawLine(Offset(x, w.top), Offset(x, w.bottom), fuge);
    }
    for (var y = g.top - 1; y < g.bottom + 1; y += 0.2) {
      c.drawLine(Offset(w.left, y), Offset(w.right, y), fuge);
    }
    c.drawPath(Path()..addPolygon([w.topLeft, w.topRight, g.topRight, g.topLeft], true), _f(const Color(0x8CB4ECFA)));
    c.drawPath(Path()..addPolygon([w.topLeft, w.bottomLeft, g.bottomLeft, g.topLeft], true), _f(const Color(0x803E9CCB)));
    // Der Delfin springt im Bild nach rechts oben, dem Tor entgegen.
    c.save();
    c.translate((g.left + w.right) / 2 + 0.03, (g.top + w.bottom) / 2 - 0.1);
    c.rotate(-math.pi / 2);
    delfin(c);
    c.restore();
    c.drawRect(w, _f(const Color(0x1A5CC8EC)));
    if (eisig) _eis(c, w);
  }

  /// Eine geschlossene Decke mit Rissen und einem kreisrunden Loch in der Mitte.
  void _eis(Canvas c, Rect w) {
    final loch = Rect.fromCircle(center: w.center.translate(-0.05, -0.1), radius: 0.4);
    c.save();
    c.clipPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(w)
      ..addOval(loch));
    c.drawRect(w, Paint()..shader = Gradient.linear(w.topLeft, w.bottomRight, const [Color(0xD9EAF5FA), Color(0xB8CFE6F0), Color(0xCCDDEEF5)], const [0, 0.55, 1]));
    final zufall = math.Random(5);
    for (var i = 0; i < 7; i++) {
      var p = Offset(w.left + zufall.nextDouble() * w.width, w.top + zufall.nextDouble() * w.height), d = zufall.nextDouble() * math.pi * 2;
      final riss = Path()..moveTo(p.dx, p.dy);
      for (var k = 0; k < 5; k++) {
        d += (zufall.nextDouble() - 0.5) * 1.1;
        p += Offset(math.cos(d), math.sin(d)) * (0.12 + zufall.nextDouble() * 0.16);
        riss.lineTo(p.dx, p.dy);
      }
      c.drawPath(riss, _s(const Color(0x99FFFFFF), 0.016));
    }
    for (var i = 0; i < 5; i++) {
      final o = Offset(w.left + zufall.nextDouble() * w.width, w.top + zufall.nextDouble() * w.height);
      c.drawOval(Rect.fromCenter(center: o, width: 0.5 + zufall.nextDouble() * 0.5, height: 0.24), _f(const Color(0x59FFFFFF)));
    }
    c.restore();
    c.drawOval(loch, _s(const Color(0xFFF6FBFD), 0.06));
    c.drawOval(loch.deflate(0.03), _s(const Color(0x551C5E86), 0.03));
  }

  /// Der Delfin, 2,3 Kacheln lang, Schnauze rechts: aus kleinen Steinen gelegt, und er lächelt.
  static void delfin(Canvas c) {
    final umriss = Path()
      ..moveTo(1.06, 0.06)
      ..cubicTo(0.96, -0.04, 0.88, -0.07, 0.8, -0.1)
      ..cubicTo(0.62, -0.4, 0.26, -0.5, -0.04, -0.44)
      ..cubicTo(-0.1, -0.62, -0.22, -0.74, -0.4, -0.74)
      ..cubicTo(-0.32, -0.6, -0.32, -0.48, -0.32, -0.36)
      ..cubicTo(-0.56, -0.26, -0.76, -0.06, -0.86, 0.14)
      ..cubicTo(-1.0, 0.06, -1.18, 0.1, -1.26, 0.26)
      ..cubicTo(-1.1, 0.24, -1.0, 0.27, -0.9, 0.32)
      ..cubicTo(-0.96, 0.42, -0.95, 0.54, -0.86, 0.64)
      ..cubicTo(-0.75, 0.52, -0.7, 0.38, -0.7, 0.24)
      ..cubicTo(-0.5, 0.1, -0.2, 0.12, 0.1, 0.13)
      ..cubicTo(0.08, 0.3, -0.02, 0.42, -0.16, 0.48)
      ..cubicTo(0.1, 0.5, 0.32, 0.34, 0.38, 0.13)
      ..cubicTo(0.62, 0.13, 0.86, 0.2, 1.06, 0.06)
      ..close();
    final bauch = Path()
      ..moveTo(1.1, 0.04)
      ..cubicTo(0.7, 0.06, 0.4, -0.08, 0.1, -0.05)
      ..cubicTo(-0.2, -0.02, -0.5, 0.04, -0.75, 0.24)
      ..lineTo(-0.6, 0.6)
      ..lineTo(1.1, 0.6)
      ..close();
    c.drawPath(umriss.shift(const Offset(0.03, 0.04)), _f(const Color(0x33103C5C)));
    c.drawPath(umriss, _f(const Color(0xFF1F5C90)));
    const n = 0.074;
    var i = 0;
    for (var x = -1.3; x < 1.1; x += n) {
      for (var y = -0.78; y < 0.68; y += n) {
        final m = Offset(x + n / 2, y + n / 2);
        if (!umriss.contains(m)) continue;
        final hell = ((i++ * 7919) % 13) / 13 - 0.5;
        final f = bauch.contains(m) ? const Color(0xFFF6FAFA) : (m.dy < -0.26 ? const Color(0xFF1D5A9C) : const Color(0xFF2B78BC));
        c.drawRect(Rect.fromCenter(center: m, width: n - 0.014, height: n - 0.014), _f(shade(f, hell * 0.16)));
      }
    }
    c.drawPath(umriss, _s(const Color(0xFF1B4F7E), 0.028));
    c.drawPath(Path()..moveTo(1.0, 0.055)..quadraticBezierTo(0.8, 0.11, 0.66, -0.02), _s(const Color(0xFF16385A), 0.032));
    c.drawCircle(const Offset(0.62, -0.13), 0.052, _f(const Color(0xFF14283C)));
    c.drawCircle(const Offset(0.635, -0.148), 0.018, _f(_white));
    // Drei Tropfen vor der Schnauze.
    for (final (o, g) in const [(Offset(1.22, -0.16), 0.045), (Offset(1.34, -0.02), 0.034), (Offset(1.1, -0.3), 0.032)]) {
      c.drawCircle(o, g, _f(const Color(0xFFE9F3F6)));
    }
  }

  void _planeUeber(Canvas c, Rect r, int samen, {bool gerafft = false}) {
    final zufall = math.Random(samen), kante = Path();
    // Ringsum ein unruhiger Saum.
    final ecken = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft];
    for (var e = 0; e < 4; e++) {
      final a = ecken[e], b = ecken[(e + 1) % 4], n = math.max(3, ((b - a).distance / 0.42).round()), q = Offset(-(b - a).dy, (b - a).dx) / (b - a).distance;
      for (var i = 0; i < n; i++) {
        final p = Offset.lerp(a, b, i / n)! + q * (i == 0 ? 0 : (i.isOdd ? 0.055 : -0.02)) * (gerafft && e == 0 ? -3.2 : 1);
        e == 0 && i == 0 ? kante.moveTo(p.dx, p.dy) : kante.lineTo(p.dx, p.dy);
      }
    }
    kante.close();
    c.drawPath(kante.shift(const Offset(0.09, 0.09)), _f(const Color(0x55000000)));
    c.drawPath(kante, Paint()..shader = Gradient.linear(r.topLeft, r.bottomRight, [shade(_plane, 0.3), shade(_plane, 0.02), shade(_plane, -0.22)], const [0, 0.5, 1]));
    c.save();
    c.clipPath(kante);
    // In der Mitte wölbt sie sich ein wenig.
    if (!gerafft) c.drawOval(Rect.fromCenter(center: r.center.translate(-0.12, -0.12), width: r.width * 0.8, height: r.height * 0.8), Paint()..shader = Gradient.radial(r.center.translate(-0.3, -0.4), r.height * 0.45, [const Color(0x40FFFFFF), const Color(0x00FFFFFF)]));
    for (var i = 0; i < (gerafft ? 5 : 9); i++) {
      final quer = gerafft || i.isEven, t = zufall.nextDouble();
      final a = quer ? Offset(r.left, r.top + t * r.height) : Offset(r.left + t * r.width, r.top), b = quer ? Offset(r.right, r.top + (t + (zufall.nextDouble() - 0.5) * (gerafft ? 0.3 : 0.2)) * r.height) : Offset(r.left + (t + (zufall.nextDouble() - 0.5) * 0.4) * r.width, r.bottom);
      final m = Offset.lerp(a, b, 0.5)!.translate((zufall.nextDouble() - 0.5) * 0.2, (zufall.nextDouble() - 0.5) * 0.2);
      Path falte(double d) => Path()
        ..moveTo(a.dx + d, a.dy + d)
        ..quadraticBezierTo(m.dx + d, m.dy + d, b.dx + d, b.dy + d);
      c.drawPath(falte(0.03), _s(const Color(0x3A0B1E38), 0.05));
      c.drawPath(falte(0), _s(const Color(0x55CFE6FF), 0.028));
    }
    // Ösen am Saum.
    final innen = r.deflate(0.1);
    for (var y = innen.top; y <= innen.bottom + 0.01; y += innen.height / (gerafft ? 1 : 6)) {
      for (final x in [innen.left, innen.right]) {
        c.drawCircle(Offset(x, y), 0.03, _f(const Color(0xFFD9DEE2)));
        c.drawCircle(Offset(x, y), 0.013, _f(const Color(0xFF26374C)));
      }
    }
    c.restore();
    // Mit Steinen beschwert.
    for (final (u, v) in gerafft ? const [(0.02, 0.98), (0.5, 1.0), (0.98, 0.96)] : const [(0.0, 0.0), (0.52, 0.0), (1.0, 0.02), (0.0, 0.34), (1.0, 0.3), (0.0, 0.68), (1.0, 0.64), (0.0, 1.0), (0.48, 1.0), (1.0, 1.0)]) {
      final o = Offset(r.left + u * r.width, r.top + v * r.height), g = 0.1 + zufall.nextDouble() * 0.04;
      c.drawOval(Rect.fromCenter(center: o.translate(0.05, 0.05), width: g * 2.1, height: g * 1.8), _f(const Color(0x55000000)));
      c.drawOval(Rect.fromCenter(center: o, width: g * 2, height: g * 1.7), _f(shade(_stein, zufall.nextDouble() * 0.2 - 0.1)));
      c.drawOval(Rect.fromCenter(center: o.translate(-0.03, -0.03), width: g, height: g * 0.7), _f(const Color(0x40FFFFFF)));
    }
  }

  /// Die kleinen Lampen auf dem Rand, in Kacheln.
  List<Offset> lampen(Rect r) => [
        for (final y in [r.top + 0.1, r.center.dy, if (this != halb) r.bottom - 0.1])
          for (final x in [r.left - 0.09, r.right + 0.09]) Offset(x, y),
      ];

  /// Höfe um die Lampen, über der fertigen Welt.
  void glanz(Canvas c, Rect r, double t, double kraft) {
    for (final (i, o) in lampen(r).indexed) {
      final p = Iso.toScreen(o.dx, o.dy, 0.03), k = kraft * (0.42 + 0.06 * math.sin(t * 1.3 + i * 1.7));
      c.drawCircle(
          p,
          15,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = Gradient.radial(p, 15, [withAlpha(_lampe, k), withAlpha(_lampe, k * 0.3), withAlpha(_lampe, 0)], const [0, 0.35, 1]));
    }
  }
}
