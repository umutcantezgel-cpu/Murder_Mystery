import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Ein Kanal bei Nacht, vom eigenen Steg aus: drüben stehen Häuser mit hellen Fenstern und jemand mit einem Sprachrohr,
/// am Pfahl zeigt ein Wimpel den Wind, und vor einem liegt das eigene Sprachrohr.
abstract final class Kanalufer {
  static const messing = Color(0xFFD2A24A);

  /// Himmel, Häuser und Steg: alles, was stillsteht. [ufer] ist die Kante drüben, [steg] die eigene.
  static void still(Canvas c, Size g, double ufer, double steg, double m) {
    final z = math.Random(1764), b = g.width;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, ufer), const [Color(0xFF0B1020), Color(0xFF1D2A44), Color(0xFF3A3F58)], const [0, 0.6, 1]));
    for (var i = 0; i < 70; i++) {
      c.drawCircle(Offset(z.nextDouble() * b, z.nextDouble() * ufer * 0.6), (0.05 + z.nextDouble() * 0.11) * m, Paint()..color = Color.fromRGBO(226, 232, 255, 0.25 + z.nextDouble() * 0.5));
    }
    // Der Mond hängt hinter den Wolken, der Wind schiebt sie.
    final mond = Offset(b * 0.8, ufer * 0.34);
    c
      ..drawCircle(mond, 9 * m, Paint()..color = const Color(0x22DCE6FF)..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * m))
      ..drawCircle(mond, 2.6 * m, Paint()..color = const Color(0xFFF3EFDC))
      ..drawCircle(mond + Offset(0.9, -0.5) * m, 2.3 * m, Paint()..color = const Color(0x33B9B7A6));
    for (var i = 0; i < 9; i++) {
      final o = Offset(z.nextDouble() * b, ufer * (0.12 + z.nextDouble() * 0.4));
      c.drawOval(Rect.fromCenter(center: o, width: (14 + z.nextDouble() * 18) * m, height: (1.6 + z.nextDouble() * 1.6) * m), Paint()..color = const Color(0x3A2A3350)..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.6 * m));
    }
    // Die Häuser gegenüber, jedes mit eigener Farbe, Höhe und Meinung.
    var x = -3 * m;
    const farben = [Color(0xFF5A3A36), Color(0xFF6A4B33), Color(0xFF4A4050), Color(0xFF6B4148), Color(0xFF4F4A3C), Color(0xFF3F4654)];
    for (var i = 0; x < b; i++) {
      final w = (9 + z.nextDouble() * 6) * m, h = (12 + z.nextDouble() * 8) * m, r = Rect.fromLTWH(x, ufer - h, w, h), f = farben[i % farben.length];
      c
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [ton(f, -0.34), ton(f, -0.05)]))
        ..drawRect(Rect.fromLTWH(x - 0.4 * m, r.top - 0.7 * m, w + 0.8 * m, 0.9 * m), Paint()..color = ton(f, -0.5));
      if (i % 3 == 1) {
        c.drawPath(vieleck([Offset(x - 0.4 * m, r.top - 0.6 * m), Offset(x + w / 2, r.top - 3.4 * m), Offset(x + w + 0.4 * m, r.top - 0.6 * m)]), Paint()..color = ton(f, -0.55));
      } else {
        // Ein Schornstein, wie es ihn nur hier gibt: oben breiter als unten.
        final s = Offset(x + w * 0.7, r.top - 0.6 * m);
        c.drawPath(vieleck([s + Offset(-0.5, 0) * m, s + Offset(-0.5, -2) * m, s + Offset(-1.2, -3.4) * m, s + Offset(1.2, -3.4) * m, s + Offset(0.5, -2) * m, s + Offset(0.5, 0) * m]), Paint()..color = ton(f, -0.45));
      }
      final n = math.max(2, (w / (3.4 * m)).floor());
      for (var y = r.top + 2 * m; y < ufer - 4.4 * m; y += 4.1 * m) {
        for (var k = 0; k < n; k++) {
          final fx = x + (k + 0.5) * w / n, hell = z.nextDouble() < 0.46, o = Offset(fx, y + 1.3 * m), bogen = Path()
            ..moveTo(o.dx - 0.75 * m, o.dy + 1.4 * m)
            ..lineTo(o.dx - 0.75 * m, o.dy - 0.6 * m)
            ..quadraticBezierTo(o.dx - 0.6 * m, o.dy - 1.5 * m, o.dx, o.dy - 1.8 * m)
            ..quadraticBezierTo(o.dx + 0.6 * m, o.dy - 1.5 * m, o.dx + 0.75 * m, o.dy - 0.6 * m)
            ..lineTo(o.dx + 0.75 * m, o.dy + 1.4 * m)
            ..close();
          if (hell) c.drawCircle(o, 2.6 * m, Paint()..color = const Color(0x2EFFC062)..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.2 * m));
          c
            ..drawPath(bogen, Paint()..color = hell ? const Color(0xFFFFC76A) : const Color(0xFF161A28))
            ..drawPath(bogen, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22 * m..color = ton(f, 0.18))
            ..drawLine(o + Offset(0, -1.7) * m, o + Offset(0, 1.4) * m, Paint()..strokeWidth = 0.14 * m..color = ton(f, -0.4));
        }
      }
      x += w;
    }
    // Die Kante drüben steht schon halb im Wasser.
    c
      ..drawRect(Rect.fromLTRB(0, ufer - 1.1 * m, b, ufer + 0.6 * m), Paint()..color = const Color(0xFF8A8172))
      ..drawRect(Rect.fromLTRB(0, ufer + 0.5 * m, b, ufer + 1.4 * m), Paint()..color = const Color(0xFF3B3A3A));
    c.drawRect(Rect.fromLTRB(0, ufer + 1.2 * m, b, g.height), Paint()..shader = ui.Gradient.linear(Offset(0, ufer), Offset(0, steg), const [Color(0xFF2B3A4E), Color(0xFF172534), Color(0xFF0C151F)], const [0, 0.4, 1]));
    // Spiegelnde Fenster.
    for (var i = 0; i < 60; i++) {
      final o = Offset(z.nextDouble() * b, ufer + (2 + z.nextDouble() * z.nextDouble() * 18) * m);
      c.drawOval(Rect.fromCenter(center: o, width: (0.8 + z.nextDouble() * 2) * m, height: (0.3 + z.nextDouble() * 1.4) * m), Paint()..blendMode = BlendMode.plus..color = Color.fromRGBO(255, 186, 90, 0.06 + z.nextDouble() * 0.12)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.35 * m));
    }
    // Der eigene Steg.
    c.drawRect(Rect.fromLTRB(0, steg, b, g.height), Paint()..color = const Color(0xFF2A1B12));
    for (var bx = -2.0; bx * m < b; bx += 5.2) {
      final r = Rect.fromLTRB(bx * m, steg, (bx + 5) * m, g.height);
      c
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.topCenter + Offset(0, 14 * m), [ton(const Color(0xFF6A4629), -0.1 - z.nextDouble() * 0.2), const Color(0xFF2B1A10)]))
        ..drawCircle(Offset(r.center.dx, steg + 1.1 * m), 0.24 * m, Paint()..color = const Color(0xFF120A06));
      for (var k = 0; k < 3; k++) {
        final mx = r.left + (0.8 + z.nextDouble() * 3.4) * m;
        c.drawLine(Offset(mx, steg), Offset(mx + (z.nextDouble() - 0.5) * m, g.height), Paint()..strokeWidth = 0.12 * m..color = const Color(0x44100804));
      }
    }
    c.drawRect(Rect.fromLTRB(0, steg - 0.5 * m, b, steg + 0.5 * m), Paint()..color = const Color(0xFF8A6238));
  }

  /// Wellen, und das Licht darauf. Je stärker der Wind, desto unruhiger.
  static void wasser(Canvas c, Size g, double ufer, double steg, double m, double t, double wind) {
    final hell = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round, tief = steg - ufer;
    for (var i = 0; i < 26; i++) {
      final n = i / 25, y = ufer + 2 * m + n * n * (tief - 3 * m), lang = (2.5 + 7 * n) * m, x = ((i * 37.7 + t * (2 + 9 * wind) * (0.4 + n)) % (g.width / m + 20) - 10) * m, hub = (0.18 + 0.7 * n) * m * (0.5 + wind);
      hell
        ..strokeWidth = (0.14 + 0.22 * n) * m
        ..color = Color.fromRGBO(176, 204, 226, 0.12 + 0.2 * n + 0.14 * wind);
      final h = hub * math.sin(t * 2.4 + i);
      c.drawPath(Path()..moveTo(x - lang, y)..quadraticBezierTo(x - lang / 2, y - hub + h, x, y)..quadraticBezierTo(x + lang / 2, y + hub - h, x + lang, y), hell);
      if (wind > 0.5 && i % 3 == 0) c.drawCircle(Offset(x, y - hub * 0.6), 0.3 * m * n, Paint()..color = const Color(0x88E8F2F8));
    }
  }

  /// Der Wind selbst: helle Striche, und an einem Pfahl ein Wimpel.
  static void wind(Canvas c, Size g, Offset pfahl, double hoch, double m, double t, double wind) {
    if (wind > 0.3) {
      final p = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 0.22 * m..color = Color.fromRGBO(220, 232, 244, 0.34 * (wind - 0.3) / 0.7);
      for (var i = 0; i < 9; i++) {
        final y = g.height * (0.2 + 0.05 * i + 0.02 * math.sin(i * 4.0)), x = ((t * 46 + i * 53) % (g.width / m + 44) - 22) * m;
        c.drawPath(Path()..moveTo(x, y)..cubicTo(x + 5 * m, y - 1.2 * m, x + 9 * m, y + 1.2 * m, x + 15 * m, y - 0.3 * m), p);
      }
    }
    final s = Stift(c, 77), oben = pfahl - Offset(0, hoch);
    // Rot und weiß geringelt.
    s.koerper(eckPfad(pfahl - Offset(0, hoch / 2 - 3 * m), 2 * m, hoch + 6 * m, 0.8 * m), const Color(0xFFE9E0CC), h: 0.6 * m, tief: 0.4);
    c
      ..save()
      ..clipRect(Rect.fromCenter(center: pfahl - Offset(0, hoch / 2 - 3 * m), width: 2 * m, height: hoch + 6 * m));
    for (var y = -1.0; y * m < hoch + 8 * m; y += 4.4) {
      final o = oben + Offset(0, y * m);
      c.drawPath(vieleck([o + Offset(-1.1, 1.6) * m, o + Offset(1.1, 0) * m, o + Offset(1.1, 2.1) * m, o + Offset(-1.1, 3.7) * m]), Paint()..color = const Color(0xCCA5322C));
    }
    c.restore();
    s.metall(kreisPfad(oben - Offset(0, 1 * m), 1.3 * m), messing, h: 0.3 * m);
    // Der Wimpel: Er hängt, oder er steht waagerecht.
    final a = ui.lerpDouble(1.42, -0.06, Curves.easeOut.transform(wind.clamp(0.0, 1.0)))!, lang = 9.5 * m, oberkante = <Offset>[], unterkante = <Offset>[], von = oben + Offset(1, 1.2) * m;
    for (var i = 0; i <= 12; i++) {
      final n = i / 12, w = a + 0.26 * n * math.sin(t * (4 + 11 * wind) - n * 5) * (0.3 + wind), o = von + Offset.fromDirection(w, lang * n), q = Offset.fromDirection(w + math.pi / 2, (1.9 * (1 - n) + 0.1) * m);
      oberkante.add(o - q);
      unterkante.add(o + q);
    }
    s.koerper(vieleck([...oberkante, ...unterkante.reversed]), const Color(0xFFD9A93A), h: 0.4 * m, glanz: 0.3);
    s.linie(Path()..addPolygon([for (var i = 0; i <= 12; i++) (oberkante[i] + unterkante[i]) / 2], false), const Color(0xAA9A2A24), 0.5 * m);
  }

  /// Drüben: ein Hauptmann mit einem sehr großen Hut, einem mit der Laterne und einer, der friert.
  /// [ruft] hebt sein Sprachrohr, [lauscht] seine Hand ans Ohr.
  static void leute(Canvas c, Offset o, double m, double t, {required double ruft, required double lauscht}) {
    final s = Stift(c, 78);
    s.hauch(o + Offset(-4.6, -4.6) * m, 8 * m, const Color(0x66FFC468));
    // Der mit der Laterne.
    final l = o + Offset(-4, 0) * m;
    s
      ..koerper(_mantel(l, 1.5 * m, 5 * m), const Color(0xFF3A3242), h: 0.2 * m, kante: 0.2)
      ..koerper(kreisPfad(l + Offset(0, -5.6) * m, 0.8 * m), const Color(0xFFD9AE8C), h: 0.1 * m)
      ..koerper(_dreispitz(l + Offset(0, -6.2) * m, 1.3 * m), const Color(0xFF17131C), h: 0.1 * m)
      ..strich(l + Offset(-0.8, -4) * m, l + Offset(-2.2, -5.6 + 0.2 * math.sin(t * 2)) * m, const Color(0xFF3A3242), 0.7 * m);
    final lampe = l + Offset(-2.3 + 0.2 * math.sin(t * 1.7), -4.4) * m;
    s
      ..kreis(lampe, 0.75 * m, const Color(0xFFFFE6A8))
      ..linie(eckPfad(lampe, 1.3 * m, 1.8 * m, 0.2 * m), const Color(0xFF4A3A22), 0.2 * m);
    // Der friert und tritt von einem Bein aufs andere.
    final k = o + Offset(4.2 + 0.12 * math.sin(t * 9), 0) * m;
    s
      ..koerper(_mantel(k, 1.4 * m, 4.6 * m), const Color(0xFF2F3B40), h: 0.2 * m, kante: 0.2)
      ..koerper(kreisPfad(k + Offset(0, -5.1) * m, 0.76 * m), const Color(0xFFE2B897), h: 0.1 * m)
      ..koerper(_dreispitz(k + Offset(0, -5.7) * m, 1.2 * m), const Color(0xFF17131C), h: 0.1 * m)
      ..linie(Path()..moveTo(k.dx - 0.9 * m, k.dy - 4.2 * m)..quadraticBezierTo(k.dx, k.dy - 3.8 * m, k.dx + 0.9 * m, k.dy - 4.2 * m), const Color(0xFFB0413A), 0.7 * m);
    // Der Hauptmann. Man sieht zuerst den Hut.
    final wippt = ruft * 0.3 * math.sin(t * 13), kopf = o + Offset(lauscht * 0.4, -8 + wippt * 0.4) * m;
    s
      ..koerper(_mantel(o, 2.6 * m, 7.2 * m), const Color(0xFF1D2B4C), h: 0.3 * m, kante: 0.2, glanz: 0.3)
      ..linie(Path()..moveTo(o.dx, o.dy - 6.8 * m)..lineTo(o.dx - 0.2 * m, o.dy - 0.3 * m), messing, 0.26 * m)
      ..koerper(kreisPfad(kopf, 1.1 * m), const Color(0xFFDDB08C), h: 0.1 * m)
      ..linie(Path()..moveTo(kopf.dx - 0.8 * m, kopf.dy + 0.4 * m)..quadraticBezierTo(kopf.dx, kopf.dy + 0.1 * m, kopf.dx + 0.8 * m, kopf.dy + 0.5 * m), const Color(0xFF3A2A20), 0.42 * m)
      ..koerper(_dreispitz(kopf + Offset(0, -0.8) * m, 3 * m), const Color(0xFF14172A), h: 0.2 * m, kante: 0.3)
      ..linie(Path()..moveTo(kopf.dx - 2.8 * m, kopf.dy - 1.2 * m)..quadraticBezierTo(kopf.dx, kopf.dy + 0.1 * m, kopf.dx + 2.8 * m, kopf.dy - 1.2 * m), messing, 0.24 * m)
      // Die Feder.
      ..strang(Path()..moveTo(kopf.dx + 0.6 * m, kopf.dy - 2 * m)..quadraticBezierTo(kopf.dx + (2.6 + 0.3 * math.sin(t * 5)) * m, kopf.dy - 4.6 * m, kopf.dx + (4.2 + 0.4 * math.sin(t * 5)) * m, kopf.dy - 2.8 * m), const Color(0xFFF1EBDD), 0.8 * m, h: 0.1 * m);
    if (lauscht > 0) {
      s
        ..strang(Path()..moveTo(o.dx + 1.7 * m, o.dy - 6 * m)..quadraticBezierTo(o.dx + 3.6 * m, o.dy - 6.4 * m, kopf.dx + 1.5 * m, kopf.dy + 0.2 * m), const Color(0xFF1D2B4C), 0.95 * m, h: 0.1 * m)
        ..kreis(kopf + Offset(1.5, 0) * m, 0.6 * m, const Color(0xFFDDB08C));
    }
    if (ruft > 0) {
      c
        ..save()
        ..translate(kopf.dx, kopf.dy + 0.5 * m)
        ..rotate(0.25 + wippt * 0.12);
      s.metall(vieleck([Offset(-0.3 * m, -0.3 * m), Offset(-0.3 * m, 0.3 * m), Offset(-4.4 * m, 1.7 * m), Offset(-4.4 * m, -1.7 * m)]), messing, h: 0.2 * m);
      s.koerper(ovalPfad(Offset(-4.4 * m, 0), 1 * m, 3.4 * m), const Color(0xFF6A4A18), h: 0, kante: 0.3);
      for (var i = 0; i < 3; i++) {
        final n = (t * 1.6 + i / 3) % 1;
        c.drawArc(Rect.fromCenter(center: Offset(-4.4 * m, 0), width: (4 + 10 * n) * m, height: (5 + 12 * n) * m), math.pi * 0.75, math.pi * 0.5, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3 * m..color = Color.fromRGBO(255, 236, 190, 0.7 * (1 - n) * ruft));
      }
      c.restore();
    }
  }

  static Path _mantel(Offset o, double b, double h) => Path()
    ..moveTo(o.dx - b * 0.5, o.dy - h)
    ..quadraticBezierTo(o.dx - b * 0.95, o.dy - h * 0.6, o.dx - b, o.dy)
    ..lineTo(o.dx + b, o.dy)
    ..quadraticBezierTo(o.dx + b * 0.95, o.dy - h * 0.6, o.dx + b * 0.5, o.dy - h)
    ..close();

  static Path _dreispitz(Offset o, double b) => Path()
    ..moveTo(o.dx - b, o.dy - b * 0.2)
    ..quadraticBezierTo(o.dx - b * 0.5, o.dy - b * 0.7, o.dx, o.dy - b * 0.72)
    ..quadraticBezierTo(o.dx + b * 0.5, o.dy - b * 0.7, o.dx + b, o.dy - b * 0.2)
    ..quadraticBezierTo(o.dx, o.dy + b * 0.42, o.dx - b, o.dy - b * 0.2)
    ..close();

  /// Das eigene Sprachrohr, von hinten: unten das Mundstück, oben der Trichter. [luft] füllt es von unten mit Wärme.
  static void rohr(Canvas c, Offset mund, double hoch, double m, {required double luft, required double ruft, required bool bereit, required double t}) {
    final s = Stift(c, 79), zittert = luft >= 1 ? 0.14 * m * math.sin(t * 40) : 0.0, o = mund + Offset(zittert, ruft > 0 ? 0.8 * m * math.sin(ruft * math.pi) : 0), oben = o - Offset(0, hoch), b = hoch * 0.42;
    s.hauch(o - Offset(0, hoch * 0.5), hoch * 0.8, Color.fromRGBO(255, 190, 90, 0.1 + 0.24 * luft));
    final kegel = Path()
      ..moveTo(o.dx - 0.9 * m, o.dy)
      ..cubicTo(o.dx - 1.2 * m, o.dy - hoch * 0.5, o.dx - b * 0.5, o.dy - hoch * 0.8, oben.dx - b, oben.dy)
      ..quadraticBezierTo(oben.dx, oben.dy + b * 0.36, oben.dx + b, oben.dy)
      ..cubicTo(o.dx + b * 0.5, o.dy - hoch * 0.8, o.dx + 1.2 * m, o.dy - hoch * 0.5, o.dx + 0.9 * m, o.dy)
      ..close();
    // Das Innere sieht man als schmalen Mond über dem Rand.
    s
      ..koerper(ovalPfad(oben, b * 2, b * 0.62), const Color(0xFF4A3010), h: 0.4 * m, kante: 0.3)
      ..metall(kegel, bereit ? messing : ton(messing, -0.3), h: 0.7 * m);
    if (luft > 0) {
      c
        ..save()
        ..clipPath(kegel);
      final y = o.dy - hoch * luft;
      c
        ..drawRect(Rect.fromLTRB(o.dx - b, y, o.dx + b, o.dy + m), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.linear(Offset(0, o.dy), Offset(0, y - 0.1), const [Color(0x00FFB040), Color(0x99FFCB70)]))
        ..restore();
    }
    s
      ..linie(Path()..moveTo(oben.dx - b, oben.dy)..quadraticBezierTo(oben.dx, oben.dy + b * 0.36, oben.dx + b, oben.dy), const Color(0xFFF6DE9E), 0.5 * m)
      ..linie(Path()..moveTo(o.dx - b * 0.5, o.dy - hoch * 0.75)..quadraticBezierTo(o.dx - 1 * m, o.dy - hoch * 0.4, o.dx - 0.4 * m, o.dy - 1 * m), const Color(0x88FFF3CF), 0.5 * m)
      ..metall(ovalPfad(o - Offset(0, hoch * 0.36), 3.2 * m, 1.2 * m), ton(messing, 0.1), h: 0.2 * m)
      ..metall(ovalPfad(o, 3.8 * m, 1.7 * m), ton(messing, -0.1), h: 0.4 * m)
      ..koerper(ovalPfad(o - Offset(0, 0.1 * m), 2.4 * m, 0.9 * m), const Color(0xFF2A1A08), h: 0, kante: 0);
  }

  /// Wo ein Buchstabe ins Wasser fällt.
  static void platsch(Canvas c, Offset o, double m, double alter) {
    if (alter < 0 || alter > 1) return;
    for (final r in const [1.0, 1.9]) {
      c.drawOval(Rect.fromCenter(center: o, width: (1 + 7 * alter) * r * m, height: (0.4 + 2 * alter) * r * m), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.26 * m..color = Color.fromRGBO(208, 230, 244, 0.75 * (1 - alter) / r));
    }
    for (var i = -2; i <= 2; i++) {
      final h = math.sin(math.min(1, alter * 1.8) * math.pi) * (2.6 - i.abs() * 0.7) * m;
      if (h > 0.05 * m) c.drawCircle(o + Offset(i * 1.1 * m * (0.4 + alter), -h), 0.26 * m, Paint()..color = const Color(0xCCDDF0FA));
    }
  }

  /// Ein Zettel mit einem Wort. [aus]: Den hat man schon vergeblich gerufen.
  static void zettel(Canvas c, Rect r, double m, {required bool gewaehlt, required bool aus, required int saat}) {
    final s = Stift(c, 80 + saat), w = gewaehlt ? 0.0 : (saat.isEven ? 0.008 : -0.01);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(w);
    final q = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
    if (gewaehlt) s.hauch(Offset.zero, r.width * 0.6, const Color(0x55FFC25E));
    s.papier(eckPfad(Offset.zero, r.width, r.height, 0.3 * m), aus ? const Color(0xFF9C9281) : (gewaehlt ? const Color(0xFFFFF0C6) : const Color(0xFFEDE1C5)), h: gewaehlt ? 0.9 * m : 0.4 * m, fasern: 24);
    if (gewaehlt) c.drawRRect(RRect.fromRectAndRadius(q.deflate(0.5 * m), Radius.circular(0.3 * m)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3 * m..color = const Color(0xFFB4822C));
    c.restore();
  }
}
