import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pinsel.dart';

/// Die verschneite Stadt bei Nacht, für alle Kapitel, die draußen anfangen. Maße wie überall: Ein Mensch ist 26 hoch.
abstract final class Winter {
  static const weiss = Color(0xFFDCE6F4), blau = Color(0xFF1A2340), warm = Color(0xFFFFD489);

  /// Schneehimmel. [abend] 0 (tiefe Nacht) bis 1 (Dämmerung).
  static void himmel(Canvas c, Buehne b, {double abend = 0}) => verlauf(
    c,
    Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2),
    [mische(const Color(0xFF0C1226), const Color(0xFF26304E), abend), mische(const Color(0xFF232E52), const Color(0xFF6E6A8E), abend), mische(const Color(0xFF3B4870), const Color(0xFFC79A92), abend)],
    const [0, 0.6, 1],
  );

  /// Eine Zeile Giebelhäuser. [weg] verschiebt sie nach links, [hoch] ist die mittlere Traufhöhe, [saat] macht jede Zeile
  /// anders, [nah] 0 bis 1 gibt Türen und Fensterkreuze dazu.
  static void zeile(Canvas c, Buehne b, double weg, {double hoch = 34, Color wand = const Color(0xFF2A3458), double licht = 0.6, int saat = 0, double nah = 0, double boden = 0}) {
    const w = 23.0;
    for (var i = ((weg - 70) / w).floor(); i * w - weg < b.breit + 60; i++) {
      final z = i * 7 + saat * 131, x = i * w - weg, h = hoch * (0.8 + 0.4 * wuerfel(z)), giebel = 8 + 5 * wuerfel(z + 1), f = mische(wand, i.isEven ? const Color(0xFF4A3F62) : const Color(0xFF2B4A62), 0.35 * wuerfel(z + 2));
      c
        ..drawRect(Rect.fromLTRB(x, boden - h, x + w + 0.2, boden + 1), Paint()..color = f)
        ..drawPath(Path()..moveTo(x, boden - h)..lineTo(x + w / 2, boden - h - giebel)..lineTo(x + w, boden - h)..close(), Paint()..color = f)
        ..drawPath(
          Path()
            ..moveTo(x - 1.2, boden - h + 1)
            ..lineTo(x + w / 2, boden - h - giebel - 1.6)
            ..lineTo(x + w + 1.2, boden - h + 1)
            ..lineTo(x + w - 0.6, boden - h + 1.4)
            ..lineTo(x + w / 2, boden - h - giebel + 1.8)
            ..lineTo(x + 0.6, boden - h + 1.4)
            ..close(),
          Paint()..color = mische(weiss, wand, 0.35 * (1 - nah)),
        );
      if (wuerfel(z + 5) > 0.5) {
        final k = Rect.fromLTWH(x + w * 0.68, boden - h - giebel * 0.62, 2.4, 5);
        c
          ..drawRect(k, Paint()..color = f)
          ..drawRect(Rect.fromLTRB(k.left - 0.5, k.top - 1.2, k.right + 0.5, k.top + 0.2), Paint()..color = mische(weiss, wand, 0.35 * (1 - nah)));
      }
      final unten = nah > 0 ? 15.0 : 4.0;
      for (var y = boden - h + 4; y < boden - unten; y += 8.4) {
        for (var k = 0; k < 3; k++) {
          final an = wuerfel(z * 3 + k * 17 + y.toInt()) < licht, r = Rect.fromLTWH(x + 3.2 + k * 6.4, y, 3.8, 5);
          c.drawRect(r, Paint()..color = an ? mische(warm, const Color(0xFFE88F4A), wuerfel(z + k + y)) : mische(f, Colors.black, 0.35));
          if (nah > 0) {
            c
              ..drawRect(Rect.fromLTRB(r.center.dx - 0.2, r.top, r.center.dx + 0.2, r.bottom), Paint()..color = mische(f, Colors.black, 0.4))
              ..drawRect(Rect.fromLTRB(r.left, r.top + 1.8, r.right, r.top + 2.2), Paint()..color = mische(f, Colors.black, 0.4))
              ..drawRect(Rect.fromLTRB(r.left - 0.5, r.bottom, r.right + 0.5, r.bottom + 0.8), Paint()..color = weiss.withValues(alpha: 0.85));
          }
        }
      }
      if (nah > 0) _erdgeschoss(c, x, w, boden, z, f, licht);
    }
  }

  static void _erdgeschoss(Canvas c, double x, double w, double boden, int z, Color f, double licht) {
    final an = wuerfel(z + 8) < licht, tuer = Paint()..color = const [Color(0xFF6A3B34), Color(0xFF355A4C), Color(0xFF3A4A78)][(wuerfel(z + 9) * 3).floor()];
    c
      ..drawRRect(RRect.fromLTRBAndCorners(x + 2.4, boden - 12.6, x + 8.4, boden, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), tuer)
      ..drawCircle(Offset(x + 7.2, boden - 5.4), 0.35, Paint()..color = const Color(0xFFD7AE5C))
      ..drawRect(Rect.fromLTRB(x + 11, boden - 11.4, x + 20.6, boden - 3), Paint()..color = an ? const Color(0xFFFFCE7E) : mische(f, Colors.black, 0.35))
      ..drawRect(Rect.fromLTRB(x + 11, boden - 11.4, x + 20.6, boden - 3), strich(mische(f, Colors.black, 0.45), 0.7))
      ..drawLine(Offset(x + 15.8, boden - 11.4), Offset(x + 15.8, boden - 3), strich(mische(f, Colors.black, 0.45), 0.5))
      ..drawRect(Rect.fromLTRB(x + 10.4, boden - 3, x + 21.2, boden - 1.8), Paint()..color = weiss);
    // Eine Markise mit Schneemütze.
    c
      ..drawPath(Path()..moveTo(x + 10.6, boden - 13)..lineTo(x + 21, boden - 13)..lineTo(x + 22, boden - 10.4)..lineTo(x + 9.6, boden - 10.4)..close(), Paint()..color = const [Color(0xFF9A3B3F), Color(0xFF3F6A86), Color(0xFF7A6A3A)][(wuerfel(z + 12) * 3).floor()])
      ..drawPath(Path()..moveTo(x + 10.2, boden - 12.6)..quadraticBezierTo(x + 15.8, boden - 15, x + 21.4, boden - 12.6)..close(), Paint()..color = weiss);
  }

  /// Schnee auf der Straße, mit Wehen. Liegt über den Füßen der Häuser.
  static void boden(Canvas c, Buehne b, double weg, {double ab = 0}) {
    verlauf(c, Rect.fromLTRB(-60, ab, b.breit + 60, b.tief + 1), const [Color(0xFFB9C8E2), Color(0xFF7E90B8), Color(0xFF232C48)], const [0, 0.35, 1]);
    final p = Path()..moveTo(-60, ab + 1);
    for (var x = -60.0; x <= b.breit + 60; x += 3) {
      final w = x + weg;
      p.lineTo(x, ab - 0.5 - 0.7 * (math.sin(w * 0.11) * 0.6 + math.sin(w * 0.27 + 1) * 0.4));
    }
    p
      ..lineTo(b.breit + 60, ab + 1.4)
      ..close();
    c.drawPath(p, Paint()..color = weiss);
    for (var i = ((weg - 60) / 17).floor(); i * 17 - weg < b.breit + 60; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(i * 17 - weg + 8 * wuerfel(i), ab + 5 + 10 * wuerfel(i + 4)), width: 12 + 9 * wuerfel(i + 7), height: 1.1), Paint()..color = const Color(0x38FFFFFF));
    }
  }

  /// Eine Straßenlaterne mit Schneehaube, Fuß in [o].
  static void laterne(Canvas c, Offset o, {double an = 1, double zeit = 0}) {
    final p = strich(const Color(0xFF141A2C), 1.1), licht = o + const Offset(0, -36);
    if (an > 0) {
      schein(c, licht, 26, const Color(0xFFFFD489), 0.42 * an);
      c.drawPath(
        Path()
          ..moveTo(licht.dx - 2, licht.dy + 2)
          ..lineTo(licht.dx + 2, licht.dy + 2)
          ..lineTo(licht.dx + 17, o.dy + 2)
          ..lineTo(licht.dx - 17, o.dy + 2)
          ..close(),
        Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFFFFE2A0).withValues(alpha: 0.3 * an), const Color(0xFFFFE2A0).withValues(alpha: 0.05 * an)]).createShader(Rect.fromLTRB(licht.dx - 17, licht.dy, licht.dx + 17, o.dy)),
      );
    }
    c
      ..drawLine(o, o + const Offset(0, -33), p)
      ..drawRect(Rect.fromLTRB(o.dx - 1.4, o.dy - 4, o.dx + 1.4, o.dy + 0.4), Paint()..color = const Color(0xFF141A2C))
      ..drawPath(Path()..moveTo(licht.dx - 1.6, licht.dy + 2.8)..lineTo(licht.dx + 1.6, licht.dy + 2.8)..lineTo(licht.dx + 2.6, licht.dy - 2.2)..lineTo(licht.dx - 2.6, licht.dy - 2.2)..close(), Paint()..color = mische(const Color(0xFF4A4A5A), const Color(0xFFFFEBB0), an))
      ..drawPath(Path()..moveTo(licht.dx - 3.6, licht.dy - 2)..quadraticBezierTo(licht.dx, licht.dy - 6.8, licht.dx + 3.6, licht.dy - 2)..close(), Paint()..color = weiss)
      ..drawRect(Rect.fromLTRB(licht.dx - 3.2, licht.dy - 2.6, licht.dx + 3.2, licht.dy - 1.8), Paint()..color = const Color(0xFF141A2C));
  }

  /// Eine Tanne, Fuß in [o], [h] hoch.
  static void tanne(Canvas c, Offset o, double h, {Color farbe = const Color(0xFF1D3A44), double schnee = 1}) {
    c.drawRect(Rect.fromLTRB(o.dx - h * 0.03, o.dy - h * 0.12, o.dx + h * 0.03, o.dy), Paint()..color = const Color(0xFF2B2226));
    for (var i = 0; i < 3; i++) {
      final u = o.dy - h * (0.08 + i * 0.27), oben = o.dy - h * (0.5 + i * 0.25), w = h * (0.27 - i * 0.065);
      c.drawPath(Path()..moveTo(o.dx - w, u)..quadraticBezierTo(o.dx, u - h * 0.04, o.dx + w, u)..lineTo(o.dx, oben)..close(), Paint()..color = mische(farbe, Colors.black, 0.12 * (2 - i)));
      if (schnee > 0) c.drawPath(Path()..moveTo(o.dx - w * 0.62, u - (u - oben) * 0.3)..lineTo(o.dx, oben)..lineTo(o.dx + w * 0.3, u - (u - oben) * 0.66)..quadraticBezierTo(o.dx - w * 0.1, u - (u - oben) * 0.5, o.dx - w * 0.62, u - (u - oben) * 0.3)..close(), Paint()..color = weiss.withValues(alpha: 0.85 * schnee));
    }
  }

  /// Fußspuren, die [ab] beginnen und bei [bis] enden (Meter des Wegs, wie [weg]).
  static void spuren(Canvas c, Buehne b, double weg, double ab, double bis, double y) {
    final p = Paint()..color = const Color(0x5C4A5C88);
    for (var i = (math.max(ab, weg - 20) / 3.7).ceil(); i * 3.7 < bis; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(i * 3.7 - weg, y + (i.isEven ? 0.5 : -0.5)), width: 2.2, height: 0.7), p);
    }
  }
}
