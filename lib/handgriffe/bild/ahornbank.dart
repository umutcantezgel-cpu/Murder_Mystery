import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'stift.dart';

/// Ein Hof am Abend, von hinten auf eine Bank unter einem Ahorn gesehen. Links sitzt
/// jemand, der nicht reden will, rechts sitzt man selbst. Im Fenster dahinter hält ein
/// Auktionator den Hammer hoch. Hundert Einheiten sind die Breite im Querformat.
abstract final class Ahornbank {
  /// Mitte dessen, was man sehen soll.
  static const mitte = Offset(50, 50);

  static const _lehneOben = 61.0, _sitz = 73.0, _boden = 84.0;
  static const _haus = Rect.fromLTRB(-40, 5, 150, 57);
  static const _fenster = [Rect.fromLTWH(4, 19, 13, 27), Rect.fromLTWH(35, 17, 32, 29), Rect.fromLTWH(86, 19, 13, 27)];
  static const _laterne = Offset(80, 30);

  static ui.Picture? _hinten, _vorn;

  /// Alles, was sich nicht rührt: Himmel, Haus, Hof, Baum.
  static ui.Picture get hinten => _hinten ??= _nimm(_maleHinten);

  /// Lehne und Laub, die vor den beiden liegen.
  static ui.Picture get vorn => _vorn ??= _nimm(_maleVorn);

  static ui.Picture _nimm(void Function(Canvas) male) {
    final r = ui.PictureRecorder();
    male(Canvas(r));
    return r.endRecording();
  }

  static void _maleHinten(Canvas c) {
    final s = Stift(c, 2210), z = s.z;
    // Himmel.
    c.drawRect(const Rect.fromLTRB(-60, -80, 170, 60), Paint()..shader = ui.Gradient.linear(const Offset(0, -50), const Offset(0, 30), const [Color(0xFF0B0E22), Color(0xFF1B1E3C), Color(0xFF3A2C48)], const [0, 0.6, 1]));
    for (var i = 0; i < 90; i++) {
      c.drawCircle(Offset(z.zwischen(-50, 160), z.zwischen(-70, 2)), z.zwischen(0.08, 0.26), Paint()..color = Color.fromRGBO(240, 236, 214, z.zwischen(0.25, 0.9)));
    }
    // Durch das Loch im Dach fällt Licht nach oben.
    c.drawPath(
      Path()
        ..moveTo(47, 0)
        ..lineTo(57, 0)
        ..lineTo(72, -60)
        ..lineTo(38, -60)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(52, 2), const Offset(54, -48), const [Color(0x55FFD88A), Color(0x00FFD88A)])
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
    );
    // Dach mit einem Loch darin.
    final dach = Path()
      ..moveTo(-44, 6)
      ..lineTo(-34, -7)
      ..lineTo(46, -7)
      ..lineTo(48.5, -3.5)
      ..lineTo(47, -1)
      ..lineTo(50, 1.6)
      ..lineTo(54, 0.4)
      ..lineTo(57, 1.8)
      ..lineTo(56, -2)
      ..lineTo(58.5, -4)
      ..lineTo(58, -7)
      ..lineTo(144, -7)
      ..lineTo(154, 6)
      ..close();
    c.drawPath(dach, Paint()..shader = ui.Gradient.linear(const Offset(0, -8), const Offset(0, 6), const [Color(0xFF3B2F3C), Color(0xFF241E2C)]));
    c.save();
    c.clipPath(dach);
    for (var y = -5.6, r = 0; y < 6; y += 1.9, r++) {
      for (var x = -44.0 + (r.isOdd ? 1.6 : 0); x < 156; x += 3.2) {
        c.drawArc(Rect.fromLTWH(x, y - 1.6, 3.2, 3), 0, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.16..color = const Color(0x55000008));
      }
    }
    c.restore();
    for (final (o, w) in const [(Offset(45.4, -7.6), -0.5), (Offset(60, -7.4), 0.35)]) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(w);
      s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-1.5, -0.6, 3, 1.4), const Radius.circular(0.4))), const Color(0xFF6B3B34), h: 0.2, kante: 0.08);
      c.restore();
    }
    // Hauswand.
    c.drawRect(_haus, Paint()..shader = ui.Gradient.linear(_haus.topLeft, _haus.bottomLeft, const [Color(0xFF4A3B48), Color(0xFF382E3D)]));
    for (var y = _haus.top + 2, r = 0; y < _haus.bottom - 6; y += 1.7, r++) {
      for (var x = _haus.left + (r.isOdd ? 2.0 : 0); x < _haus.right; x += 4) {
        if (z.naechste() < 0.55) c.drawRect(Rect.fromLTWH(x, y, 3.7, 1.4), Paint()..color = Color.fromRGBO(z.naechste() < 0.5 ? 20 : 120, 80, 84, z.zwischen(0.04, 0.12)));
      }
    }
    c.drawRect(const Rect.fromLTRB(-40, 5, 150, 8), Paint()..color = const Color(0xFF5A4954));
    c.drawRect(const Rect.fromLTRB(-40, 8, 150, 8.7), Paint()..color = const Color(0x66000000));
    c.drawRect(const Rect.fromLTRB(-40, 51.6, 150, 57), Paint()..color = const Color(0xFF2B2430));
    for (final (i, f) in _fenster.indexed) {
      _fensterMalen(s, f, hell: i == 1 ? 1 : 0.0);
    }
    // Hof: Kies, darauf der Schein aus dem Fenster und von der Laterne.
    c.drawRect(const Rect.fromLTRB(-60, 57, 170, 150), Paint()..shader = ui.Gradient.linear(const Offset(0, 57), const Offset(0, 110), const [Color(0xFF2C2731), Color(0xFF1B1821)]));
    for (var i = 0; i < 700; i++) {
      final y = 57 + 50 * math.pow(z.naechste(), 1.2);
      c.drawOval(Rect.fromCenter(center: Offset(z.zwischen(-30, 130), y.toDouble()), width: z.zwischen(0.4, 1.2), height: z.zwischen(0.2, 0.5)), Paint()..color = Color.fromRGBO(170, 150, 150, z.zwischen(0.05, 0.2)));
    }
    c.drawPath(
      Path()
        ..moveTo(36, 57)
        ..lineTo(66, 57)
        ..lineTo(84, 100)
        ..lineTo(18, 100)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, 57), const Offset(0, 100), const [Color(0x66FFCF7A), Color(0x00FFCF7A)])
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
    );
    c.save();
    c.translate(82, 82);
    c.scale(1, 0.4);
    c.drawCircle(Offset.zero, 32, Paint()..shader = ui.Gradient.radial(Offset.zero, 32, const [Color(0x77FFD28A), Color(0x00FFD28A)]));
    c.restore();
    _laterneMalen(s);
    _ahorn(s);
    _streue(s, const Rect.fromLTRB(-20, 59, 125, 76), 150, 0.55);
  }

  static void _fensterMalen(Stift s, Rect f, {required double hell}) {
    final c = s.c;
    final bogen = Path()
      ..moveTo(f.left, f.bottom)
      ..lineTo(f.left, f.top + 5)
      ..quadraticBezierTo(f.center.dx, f.top - 4, f.right, f.top + 5)
      ..lineTo(f.right, f.bottom)
      ..close();
    c.drawPath(bogen, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = const Color(0xFF6A5862));
    if (hell > 0) {
      c.drawPath(bogen, Paint()..color = const Color(0x55FFC86A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      c.drawPath(bogen, Paint()..shader = ui.Gradient.radial(f.center.translate(0, -4), f.width * 0.75, const [Color(0xFFFFE9AE), Color(0xFFF6C566), Color(0xFFCF8A3C)], const [0, 0.55, 1]));
      c.save();
      c.clipPath(bogen);
      _saal(s, f);
      c.restore();
    } else {
      c.drawPath(bogen, Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomRight, const [Color(0xFF2B3454), Color(0xFF151A30)]));
      c.drawLine(f.topLeft + const Offset(2, 9), f.topLeft + const Offset(7, 4), Paint()..strokeWidth = 0.7..color = const Color(0x33CFE0FF));
    }
    final kreuz = Paint()..strokeWidth = 0.9..color = const Color(0xFF3A2F3A);
    final n = hell > 0 ? 3 : 2;
    for (var i = 1; i < n; i++) {
      final x = f.left + f.width * i / n;
      c.drawLine(Offset(x, f.top - 1), Offset(x, f.bottom), kreuz);
    }
    c.drawLine(Offset(f.left, f.top + 7.5), Offset(f.right, f.top + 7.5), kreuz);
    c.drawRect(Rect.fromLTRB(f.left - 2.4, f.bottom, f.right + 2.4, f.bottom + 1.8), Paint()..color = const Color(0xFF75626B));
  }

  /// Schattenrisse im Saal: links die Köpfe der Leute, rechts das Pult. Der Mann mit dem Hammer bewegt sich, er kommt später.
  static void _saal(Stift s, Rect f) {
    final c = s.c, p = Paint()..color = const Color(0xDD4A2A1E);
    for (final (x, r, hut) in const [(3.0, 1.7, false), (7.2, 1.55, true), (11.0, 1.75, false), (14.6, 1.5, false), (18.6, 1.7, true)]) {
      final o = Offset(f.left + x, f.bottom - 5.4);
      c.drawCircle(o, r, p);
      c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(o.dx - 2.5, o.dy + 1.5, o.dx + 2.5, f.bottom + 1), topLeft: const Radius.circular(2), topRight: const Radius.circular(2)), p);
      if (hut) c.drawOval(Rect.fromCenter(center: o.translate(0, -1.1), width: 4.6, height: 1.2), p);
    }
    c.drawPath(
      Path()
        ..moveTo(f.right - 8.4, f.bottom + 1)
        ..lineTo(f.right - 7.8, f.bottom - 7)
        ..lineTo(f.right - 1.6, f.bottom - 7)
        ..lineTo(f.right - 1, f.bottom + 1)
        ..close(),
      p,
    );
  }

  /// Der Auktionator mit dem Hammer in der Luft. [hoch] 1: ganz oben, 0: kurz davor, zuzuschlagen.
  static void hammer(Canvas c, double hoch) {
    final f = _fenster[1], p = Paint()..color = const Color(0xDD4A2A1E);
    c.save();
    c.clipRect(f.inflate(0.2));
    final o = Offset(f.right - 5, f.bottom - 13.4);
    c.drawCircle(o, 1.7, p);
    c.drawPath(
      Path()
        ..moveTo(o.dx - 2.9, f.bottom - 6)
        ..quadraticBezierTo(o.dx - 2.8, o.dy + 2, o.dx, o.dy + 1.8)
        ..quadraticBezierTo(o.dx + 2.8, o.dy + 2, o.dx + 2.9, f.bottom - 6)
        ..close(),
      p,
    );
    c.translate(o.dx - 2, o.dy + 3.2);
    c.rotate(ui.lerpDouble(-0.9, 0.25, hoch)!);
    c.drawLine(Offset.zero, const Offset(-1.6, -5.2), Paint()..strokeWidth = 1.5..strokeCap = StrokeCap.round..color = p.color);
    c.drawLine(const Offset(-1.6, -5.2), const Offset(-3.4, -8), Paint()..strokeWidth = 0.6..color = p.color);
    c.translate(-3.5, -8.2);
    c.rotate(0.45);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-1.9, -0.9, 3.8, 1.8), const Radius.circular(0.4)), p);
    c.restore();
    // Die Sprossen liegen davor.
    final kreuz = Paint()..strokeWidth = 0.9..color = const Color(0xFF3A2F3A);
    c.drawLine(Offset(f.left + f.width * 2 / 3, f.top - 1), Offset(f.left + f.width * 2 / 3, f.bottom), kreuz);
    c.drawLine(Offset(f.left, f.top + 7.5), Offset(f.right, f.top + 7.5), kreuz);
  }

  static void _laterneMalen(Stift s) {
    final c = s.c;
    c.drawCircle(_laterne, 26, Paint()..shader = ui.Gradient.radial(_laterne, 26, const [Color(0x77FFD690), Color(0x22FFC070), Color(0x00FFC070)], const [0, 0.4, 1]));
    s.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(_laterne.dx - 0.8, 33, _laterne.dx + 0.8, 76), const Radius.circular(0.6))), const Color(0xFF3D3B45), h: 0);
    s.metall(Path()..addOval(Rect.fromCenter(center: Offset(_laterne.dx, 76), width: 5, height: 1.8)), const Color(0xFF3D3B45), h: 0.2);
    final glas = Path()
      ..moveTo(_laterne.dx - 2.1, 33)
      ..lineTo(_laterne.dx - 3.1, 26.6)
      ..lineTo(_laterne.dx + 3.1, 26.6)
      ..lineTo(_laterne.dx + 2.1, 33)
      ..close();
    c.drawPath(glas, Paint()..shader = ui.Gradient.radial(_laterne, 4.2, const [Color(0xFFFFFBE2), Color(0xFFFFD27A), Color(0xFFE79B43)], const [0, 0.5, 1]));
    c.drawPath(glas, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = const Color(0xFF2E2C35));
    s.metall(
      Path()
        ..moveTo(_laterne.dx - 3.9, 26.8)
        ..lineTo(_laterne.dx - 1.2, 23.6)
        ..lineTo(_laterne.dx + 1.2, 23.6)
        ..lineTo(_laterne.dx + 3.9, 26.8)
        ..close(),
      const Color(0xFF3D3B45),
      h: 0,
    );
    c.drawCircle(Offset(_laterne.dx, 23), 0.7, Paint()..color = const Color(0xFF55525E));
  }

  static void _ahorn(Stift s) {
    final c = s.c, z = s.z;
    final stamm = Path()
      ..moveTo(6, 82)
      ..quadraticBezierTo(13, 70, 12, 44)
      ..quadraticBezierTo(11, 20, 2, -14)
      ..lineTo(16, -18)
      ..quadraticBezierTo(19, 2, 21.5, 16)
      ..quadraticBezierTo(30, 2, 46, -8)
      ..lineTo(48, -5)
      ..quadraticBezierTo(33, 8, 24.4, 28)
      ..quadraticBezierTo(23, 60, 31, 83)
      ..quadraticBezierTo(24, 80, 20, 84)
      ..quadraticBezierTo(14, 79, 6, 82)
      ..close();
    c.drawPath(stamm, Paint()..shader = ui.Gradient.linear(const Offset(8, 0), const Offset(28, 0), const [Color(0xFF241A1C), Color(0xFF3C2C2A), Color(0xFF6A4A38)], const [0, 0.55, 1]));
    c.save();
    c.clipPath(stamm);
    for (var i = 0; i < 60; i++) {
      final x = z.zwischen(6, 30), y = z.zwischen(-14, 80), l = z.zwischen(4, 11);
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + z.zwischen(-1, 1), y + l / 2, x + z.zwischen(-0.8, 0.8), y + l), Paint()..style = PaintingStyle.stroke..strokeWidth = z.zwischen(0.15, 0.4)..color = z.naechste() < 0.6 ? const Color(0x55140C0C) : const Color(0x44A87850));
    }
    c.restore();
    // Krone: dunkle Wolken, darauf Blätter. Zum Licht hin glühen sie.
    const farben = [Color(0xFF8E3A22), Color(0xFFB9552A), Color(0xFFD07C2E), Color(0xFFE0A03C), Color(0xFF6E2C20)];
    for (final (x, y, r) in const [(-6.0, -8.0, 22.0), (18.0, -20.0, 24.0), (44.0, -20.0, 20.0), (66.0, -26.0, 17.0), (-16.0, 10.0, 13.0), (30.0, -8.0, 12.0)]) {
      c.drawCircle(Offset(x, y), r, Paint()..color = const Color(0xCC33191A)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
    for (final (x, y, r) in const [(-6.0, -8.0, 22.0), (18.0, -20.0, 24.0), (44.0, -20.0, 20.0), (66.0, -26.0, 17.0), (-16.0, 10.0, 13.0), (30.0, -8.0, 12.0)]) {
      for (var i = 0; i < r * 11; i++) {
        final w = z.zwischen(0, math.pi * 2), d = r * 1.05 * math.sqrt(z.naechste());
        final o = Offset(x + math.cos(w) * d, y + math.sin(w) * d * 0.9);
        final licht = (1 - (o - _laterne).distance / 95).clamp(0.0, 1.0);
        blatt(c, o, z.zwischen(1.2, 2.2), z.zwischen(0, math.pi * 2), ton(farben[(z.naechste() * farben.length).floor().clamp(0, 4)], -0.55 + licht * 0.75));
      }
    }
  }

  static const _farben = [Color(0xFFD79A33), Color(0xFFC2632A), Color(0xFFE0BC55), Color(0xFFA8452B), Color(0xFF9A7A34), Color(0xFF7C5A2E)];

  /// Blätter am Boden, weiter hinten kleiner und dunkler.
  static void _streue(Stift s, Rect f, int n, double nah) {
    final z = s.z;
    for (var i = 0; i < n; i++) {
      final t = z.naechste(), o = Offset(z.zwischen(f.left, f.right), f.top + t * f.height);
      final licht = (1 - (o - const Offset(80, 82)).distance / 60).clamp(0.0, 1.0);
      s.c.save();
      s.c.translate(o.dx, o.dy);
      s.c.scale(1, 0.55);
      blatt(s.c, const Offset(0.2, 0.4), nah * (0.9 + t * 0.7), i * 2.4, const Color(0x55000000));
      blatt(s.c, Offset.zero, nah * (0.9 + t * 0.7), i * 2.4, ton(_farben[i % _farben.length], -0.55 + licht * 0.5));
      s.c.restore();
    }
  }

  static final _ahornblatt = () {
    const rechts = <Offset>[Offset(0, -1), Offset(0.13, -0.68), Offset(0.3, -0.76), Offset(0.23, -0.32), Offset(0.5, -0.58), Offset(0.57, -0.44), Offset(0.92, -0.5), Offset(0.8, -0.26), Offset(0.96, -0.1), Offset(0.48, 0.2), Offset(0.52, 0.4), Offset(0.06, 0.32)];
    return Path()..addPolygon([...rechts, for (final o in rechts.reversed) Offset(-o.dx, o.dy)], true);
  }();

  /// Ein Ahornblatt, [l] ist der Radius. [kipp] dreht es im Fallen aus dem Bild heraus.
  static void blatt(Canvas c, Offset o, double l, double winkel, Color f, {double kipp = 1}) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(winkel);
    c.scale(l * (kipp.abs() < 0.12 ? 0.12 : kipp), l);
    c.drawPath(_ahornblatt, Paint()..color = f);
    c.drawLine(const Offset(0, 0.15), const Offset(0.1, 1.15), Paint()..strokeWidth = 0.09..color = ton(f, -0.35));
    c.restore();
  }

  // --- Bank ---------------------------------------------------------------------------

  static void _maleVorn(Canvas c) {
    final s = Stift(c, 77);
    // Schatten auf dem Boden.
    c.drawOval(Rect.fromCenter(center: const Offset(50, _boden + 0.4), width: 66, height: 6), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    const holz = Color(0xFF6E4A34);
    // Sitzfläche von hinten: nur die Kante.
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(21, _sitz, 79, _sitz + 1.9), const Radius.circular(0.5))), ton(holz, -0.35), h: 0.4);
    for (final x in const [24.0, 76.0]) {
      final bein = Path()
        ..moveTo(x - 1.1, _lehneOben - 1)
        ..lineTo(x + 1.1, _lehneOben - 1)
        ..lineTo(x + 1.2, _sitz)
        ..lineTo(x + 2, _boden)
        ..lineTo(x + 0.2, _boden)
        ..lineTo(x - 0.4, _sitz + 2)
        ..lineTo(x - 1.6, _boden)
        ..lineTo(x - 3.2, _boden)
        ..lineTo(x - 1.2, _sitz)
        ..close();
      s.metall(bein, const Color(0xFF2F2D36), h: 0.3);
    }
    for (final (i, y) in const [_lehneOben, _lehneOben + 3.6, _lehneOben + 7.2].indexed) {
      final latte = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(20.4, y, 79.6, y + 2.7), const Radius.circular(0.7)));
      s.koerper(latte, ton(holz, -0.05 * i), h: 0.5, kante: 0.18);
      c.save();
      c.clipPath(latte);
      for (var k = 0; k < 9; k++) {
        final yy = y + s.z.zwischen(0.2, 2.5), x = s.z.zwischen(18, 70);
        c.drawPath(Path()..moveTo(x, yy)..quadraticBezierTo(x + 8, yy + s.z.zwischen(-0.4, 0.4), x + s.z.zwischen(12, 22), yy), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.13..color = const Color(0x552A160C));
      }
      // Rechts liegt das Licht der Laterne darauf.
      c.drawRect(Rect.fromLTRB(20, y, 80, y + 0.7), Paint()..shader = ui.Gradient.linear(const Offset(20, 0), const Offset(80, 0), const [Color(0x11FFD28A), Color(0x88FFD28A)]));
      c.restore();
      for (final x in const [24.0, 76.0]) {
        s.kreis(Offset(x, y + 1.35), 0.42, const Color(0xFF9A8F88));
      }
    }
    _streue(s, const Rect.fromLTRB(-25, 86, 130, 116), 260, 1);
    // Der Laubhaufen, in dem einer wohnt.
    c.drawOval(Rect.fromCenter(center: const Offset(93, 89.4), width: 25, height: 4), Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
    for (var i = 0; i < 190; i++) {
      final z = s.z, t = z.zwischen(-1, 1), h = z.naechste();
      blatt(c, Offset(93 + t * 12, 89 - (1 - t * t) * 9 * h), z.zwischen(0.9, 1.5), z.zwischen(0, 6.28), ton(_farben[i % _farben.length], -0.5 + h * 0.4 - t * 0.12));
    }
  }

  // --- Die beiden -----------------------------------------------------------------------

  /// Der Träger von hinten. [wo] 0: ganz am Rand, 1: fast in der Mitte. [dreht] 1: Er sieht zu dir.
  /// [duckt] zieht die Schultern hoch, [redet] öffnet den Mund.
  static void traeger(Canvas c, {required double wo, double dreht = 0, double duckt = 0, double atmet = 0, double redet = 0}) {
    final s = Stift(c, 5), x = ui.lerpDouble(31, 42.5, wo)! - duckt * 1.2;
    const kittel = Color(0xFF6B7076), haut = Color(0xFFD9AC86), haar = Color(0xFFC9C4BA);
    final hoch = duckt * 2.2 - atmet * 0.35, oben = 47.2 - hoch * 0.5;
    // Rücken und Schultern.
    final ruecken = Path()
      ..moveTo(x - 9.6, 74)
      ..quadraticBezierTo(x - 11.4, 58 - hoch, x - 7.4, oben + 3.2 - hoch * 0.5)
      ..quadraticBezierTo(x - 3.5, oben + 0.2, x, oben)
      ..quadraticBezierTo(x + 3.5, oben + 0.2, x + 7.4, oben + 3.2 - hoch * 0.5)
      ..quadraticBezierTo(x + 11.4, 58 - hoch, x + 9.6, 74)
      ..close();
    c.drawPath(ruecken, Paint()..shader = ui.Gradient.linear(Offset(x - 11, 50), Offset(x + 11, 54), [ton(kittel, -0.55), ton(kittel, -0.3), ton(kittel, 0.12)], const [0, 0.6, 1]));
    c.drawPath(Path()..moveTo(x, oben + 1)..quadraticBezierTo(x + 0.4, 60, x, 74), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.28..color = const Color(0x77202028));
    c.drawPath(Path()..moveTo(x + 7.6, 55)..quadraticBezierTo(x + 8.4, 62, x + 7.4, 72), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0x66202028));
    // Licht der Laterne auf der rechten Schulter.
    c.drawPath(Path()..moveTo(x + 3, oben + 0.7)..quadraticBezierTo(x + 8.4, oben + 2.4 - hoch * 0.5, x + 10.3, 60), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..strokeCap = StrokeCap.round..color = const Color(0x99FFD79A));
    // Kopf.
    final kopf = Offset(x + dreht * 0.9, oben - 4.6 + duckt * 1.6);
    c.drawPath(
      Path()
        ..moveTo(x - 2.6, oben + 1.4)
        ..lineTo(x - 2.3, kopf.dy + 2)
        ..lineTo(x + 2.6, kopf.dy + 2)
        ..lineTo(x + 2.8, oben + 1.4)
        ..close(),
      Paint()..color = ton(haut, -0.35),
    );
    if (dreht > 0.05) {
      // Nase und Kinn kommen auf der Seite zum Vorschein, auf der du sitzt.
      final d = Curves.easeOut.transform(dreht.clamp(0.0, 1.0));
      final gesicht = Path()
        ..moveTo(kopf.dx + 2, kopf.dy - 3.6)
        ..quadraticBezierTo(kopf.dx + 3.2 + d * 1.6, kopf.dy - 2.4, kopf.dx + 3.4 + d * 1.5, kopf.dy - 1)
        ..quadraticBezierTo(kopf.dx + 4.2 + d * 2.6, kopf.dy + 0.4, kopf.dx + 3.4 + d * 2.0, kopf.dy + 1)
        ..lineTo(kopf.dx + 3.4 + d * 1.6, kopf.dy + 1.7)
        ..lineTo(kopf.dx + 3.3 + d * (1.5 - redet * 0.5), kopf.dy + 2.1 + redet * 0.4)
        ..lineTo(kopf.dx + 3.3 + d * 1.4, kopf.dy + 2.5 + redet * 1.1)
        ..quadraticBezierTo(kopf.dx + 3.2 + d * 1.6, kopf.dy + 4.2 + redet * 0.8, kopf.dx + 1.6, kopf.dy + 4.6 + redet * 0.6)
        ..lineTo(kopf.dx, kopf.dy)
        ..close();
      c.drawPath(gesicht, Paint()..shader = ui.Gradient.linear(kopf, kopf.translate(6, 0), [ton(haut, -0.25), ton(haut, 0.12)]));
      if (d > 0.5) {
        final a = ((d - 0.5) * 2).clamp(0.0, 1.0);
        // Schnurrbart, Auge, Braue.
        c.drawOval(Rect.fromCenter(center: Offset(kopf.dx + 3.4 + d * 1.1, kopf.dy + 1.65), width: 2.6, height: 0.9), Paint()..color = haar.withValues(alpha: a));
        c.drawCircle(Offset(kopf.dx + 3.1 + d * 1.1, kopf.dy - 0.7), 0.36, Paint()..color = const Color(0xFF2A1C16).withValues(alpha: a));
        c.drawLine(Offset(kopf.dx + 2.6 + d, kopf.dy - 1.8), Offset(kopf.dx + 3.5 + d * 1.2, kopf.dy - 1.6), Paint()..strokeWidth = 0.45..strokeCap = StrokeCap.round..color = haar.withValues(alpha: a));
      }
    }
    c.drawOval(Rect.fromCenter(center: kopf, width: 8.4, height: 9.2), Paint()..shader = ui.Gradient.linear(kopf.translate(-4, 0), kopf.translate(4, 0), [ton(haut, -0.45), ton(haut, -0.05)]));
    // Haarkranz im Nacken und Ohren.
    c.drawPath(
      Path()
        ..moveTo(kopf.dx - 4.1, kopf.dy - 1.2)
        ..quadraticBezierTo(kopf.dx - 3.9, kopf.dy + 3.4, kopf.dx, kopf.dy + 3.5)
        ..quadraticBezierTo(kopf.dx + 3.9 - dreht * 2, kopf.dy + 3.4, kopf.dx + 4.1 - dreht * 2, kopf.dy - 1.2)
        ..close(),
      Paint()..shader = ui.Gradient.linear(kopf.translate(-4, 0), kopf.translate(4, 0), [ton(haar, -0.5), ton(haar, 0.05)]),
    );
    for (final v in const [-1, 1]) {
      final o = Offset(kopf.dx + v * 4.3 - dreht * (v > 0 ? 2.6 : -0.7), kopf.dy + 0.2);
      if (v < 0 && dreht > 0.6) continue;
      c.drawOval(Rect.fromCenter(center: o, width: 1.5, height: 2.4), Paint()..color = ton(haut, v < 0 ? -0.4 : 0.02));
      c.drawOval(Rect.fromCenter(center: o.translate(v * 0.1, 0), width: 0.7, height: 1.3), Paint()..color = ton(haut, v < 0 ? -0.55 : -0.25));
    }
    // Mütze, zum Schirm hin breiter, wenn er sich umdreht.
    final muetze = Path()
      ..moveTo(kopf.dx - 4.7, kopf.dy - 1.4)
      ..quadraticBezierTo(kopf.dx - 5.4, kopf.dy - 6.8, kopf.dx, kopf.dy - 7)
      ..quadraticBezierTo(kopf.dx + 5.4 + dreht * 0.6, kopf.dy - 6.8, kopf.dx + 4.7, kopf.dy - 1.4)
      ..quadraticBezierTo(kopf.dx, kopf.dy - 0.4, kopf.dx - 4.7, kopf.dy - 1.4)
      ..close();
    s.koerper(muetze, const Color(0xFF4C5158), h: 0, kante: 0.16);
    if (dreht > 0.05) {
      c.drawPath(
        Path()
          ..moveTo(kopf.dx + 3.6, kopf.dy - 2.6)
          ..quadraticBezierTo(kopf.dx + 5.4 + dreht * 3, kopf.dy - 2.8, kopf.dx + 5 + dreht * 3.6, kopf.dy - 1.5)
          ..quadraticBezierTo(kopf.dx + 5, kopf.dy - 1.4, kopf.dx + 3.8, kopf.dy - 1.3)
          ..close(),
        Paint()..color = const Color(0xFF30343A),
      );
    }
    c.drawPath(Path()..moveTo(kopf.dx + 1.6, kopf.dy - 6.6)..quadraticBezierTo(kopf.dx + 4.8, kopf.dy - 5.6, kopf.dx + 4.6, kopf.dy - 2.2), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = const Color(0x88FFD79A));
  }

  /// Man selbst, von hinten: Mantel, Kragen, Hut.
  static void du(Canvas c, {double atmet = 0}) {
    final s = Stift(c, 6);
    const x = 63.0, mantel = Color(0xFFB8A48A);
    final oben = 49.6 + atmet * 0.3;
    c.drawPath(
      Path()
        ..moveTo(x - 8, 74)
        ..quadraticBezierTo(x - 9.4, 60, x - 6.2, oben + 3)
        ..quadraticBezierTo(x - 3, oben, x, oben)
        ..quadraticBezierTo(x + 3, oben, x + 6.2, oben + 3)
        ..quadraticBezierTo(x + 9.4, 60, x + 8, 74)
        ..close(),
      Paint()..shader = ui.Gradient.linear(const Offset(x - 9, 52), const Offset(x + 9, 55), [ton(mantel, -0.62), ton(mantel, -0.4), ton(mantel, 0.05)], const [0, 0.55, 1]),
    );
    c.drawLine(Offset(x, oben + 4), const Offset(x, 75), Paint()..strokeWidth = 0.28..color = const Color(0x77302418));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(x - 7.8, 66.2, x + 7.8, 68.6), const Radius.circular(0.4)), Paint()..color = const Color(0x55301F12));
    final kopf = Offset(x, oben - 4);
    c.drawOval(Rect.fromCenter(center: kopf.translate(0, 0.8), width: 7.4, height: 8), Paint()..shader = ui.Gradient.linear(kopf.translate(-4, 0), kopf.translate(4, 0), const [Color(0xFF21150F), Color(0xFF5B3E2A)]));
    // Kragen, hochgeschlagen.
    s.koerper(
      Path()
        ..moveTo(x - 4.6, oben + 2.4)
        ..quadraticBezierTo(x - 4.4, oben - 1.8, x - 3.2, oben - 2.6)
        ..quadraticBezierTo(x, oben - 1.4, x + 3.2, oben - 2.6)
        ..quadraticBezierTo(x + 4.4, oben - 1.8, x + 4.6, oben + 2.4)
        ..quadraticBezierTo(x, oben + 3.6, x - 4.6, oben + 2.4)
        ..close(),
      ton(mantel, -0.28),
      h: 0.2,
      kante: 0.16,
    );
    // Hut.
    const hut = Color(0xFF6B4A30);
    s.koerper(Path()..addOval(Rect.fromCenter(center: kopf.translate(0, -2), width: 15, height: 3.6)), ton(hut, -0.25), h: 0.3, kante: 0.16);
    s.koerper(
      Path()
        ..moveTo(kopf.dx - 4.7, kopf.dy - 2.2)
        ..quadraticBezierTo(kopf.dx - 4.8, kopf.dy - 7.6, kopf.dx - 2, kopf.dy - 7.8)
        ..quadraticBezierTo(kopf.dx, kopf.dy - 7, kopf.dx + 2, kopf.dy - 7.8)
        ..quadraticBezierTo(kopf.dx + 4.8, kopf.dy - 7.6, kopf.dx + 4.7, kopf.dy - 2.2)
        ..quadraticBezierTo(kopf.dx, kopf.dy - 1.2, kopf.dx - 4.7, kopf.dy - 2.2)
        ..close(),
      ton(hut, -0.12),
      h: 0,
      kante: 0.16,
    );
    c.drawPath(Path()..moveTo(kopf.dx - 4.7, kopf.dy - 3)..quadraticBezierTo(kopf.dx, kopf.dy - 2, kopf.dx + 4.7, kopf.dy - 3), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0xFF2E1E14));
    c.drawPath(Path()..moveTo(kopf.dx + 2.6, kopf.dy - 7.4)..quadraticBezierTo(kopf.dx + 4.6, kopf.dy - 6.6, kopf.dx + 4.6, kopf.dy - 3.8), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = const Color(0x99FFD79A));
  }

  /// Die Röhre. [da] 0: Er hält sie noch auf den Knien, 1: Sie steht zwischen euch.
  static void roehre(Canvas c, double da) {
    if (da <= 0) return;
    final s = Stift(c, 9), t = Curves.easeOut.transform(da.clamp(0.0, 1.0));
    c.save();
    c.translate(ui.lerpDouble(46, 52, t)!, ui.lerpDouble(78, 73, t)!);
    c.rotate(ui.lerpDouble(0.5, 0.1, t)!);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.9, -25, 1.9, 0), const Radius.circular(0.5))), const Color(0xFF9A7B52), h: 0.3, tief: 0.4);
    c.drawOval(const Rect.fromLTRB(-1.9, -25.8, 1.9, -24.2), Paint()..color = const Color(0xFF4A3520));
    c.drawOval(const Rect.fromLTRB(-1.2, -25.5, 1.2, -24.5), Paint()..color = const Color(0xFFD9CDB2));
    c.drawRect(const Rect.fromLTRB(-1.9, -20, 1.9, -16.8), Paint()..color = const Color(0xFFE9DFC6));
    c.drawLine(const Offset(-1.1, -18.4), const Offset(1.1, -18.4), Paint()..strokeWidth = 0.5..color = const Color(0xFF3A2C22));
    c.restore();
  }

  /// Der Igel, [t] 0 bis 1: Er kommt heraus, sieht herüber und geht wieder hinein.
  static void igel(Canvas c, double t) {
    if (t <= 0 || t >= 1) return;
    final raus = math.sin(math.min(1, t * 1.5 < 0.75 ? t * 2 : (1 - t) * 2 + 0.0).clamp(0.0, 1.0) * math.pi / 2);
    final o = Offset(ui.lerpDouble(91, 77, raus)!, 87.4), s = Stift(c, 12);
    c.save();
    c.clipRect(const Rect.fromLTRB(-20, 70, 86.5, 120));
    c.translate(o.dx, o.dy + math.sin(t * 60).abs() * -0.2);
    if (t > 0.62) c.scale(-1, 1);
    c.drawOval(const Rect.fromLTRB(-3.6, 1, 4.4, 2.2), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
    final stacheln = Path()..moveTo(-2.2, 1.6);
    for (var i = 0; i <= 14; i++) {
      final w = math.pi + i / 14 * math.pi, r = i.isOdd ? 3.1 : 3.9;
      stacheln.lineTo(0.8 + math.cos(w) * r, 1 + math.sin(w) * r);
    }
    stacheln
      ..lineTo(4.4, 1.6)
      ..close();
    s.koerper(stacheln, const Color(0xFF6A5038), h: 0, kante: 0.12);
    s.koerper(
      Path()
        ..moveTo(-1.6, -1.2)
        ..quadraticBezierTo(-3.6, -0.6, -5, 0.8)
        ..quadraticBezierTo(-3.6, 1.8, -1.2, 1.6)
        ..close(),
      const Color(0xFFBE9A72),
      h: 0,
      kante: 0.1,
    );
    c.drawCircle(const Offset(-4.9, 0.7), 0.42, Paint()..color = const Color(0xFF1D1310));
    c.drawCircle(const Offset(-3, 0), 0.32, Paint()..color = const Color(0xFF1D1310));
    c.drawCircle(const Offset(-3.1, -0.1), 0.1, Paint()..color = const Color(0xFFFFFFFF));
    c.restore();
  }

  /// Fallende Blätter. [wirbel] 1: Sie steigen kurz auf, statt zu fallen.
  static void laubfall(Canvas c, double uhr, {double wirbel = 0}) {
    for (var i = 0; i < 16; i++) {
      final a = (i * 0.618) % 1, tempo = 0.045 + 0.02 * ((i * 7) % 5) / 5, t = (uhr * tempo + a) % 1;
      final x = -8 + 112 * ((i * 0.377) % 1) + math.sin(uhr * (0.6 + a * 0.5) + i) * 5 + t * 7;
      final y = -16 + t * 116 - wirbel * 16 * math.sin(math.pi * wirbel) * (0.4 + a);
      final licht = (1 - (Offset(x, y) - _laterne).distance / 70).clamp(0.0, 1.0);
      blatt(c, Offset(x, y), 1.2 + a * 0.7, uhr * (0.7 + a) + i, ton(const [Color(0xFFD07C2E), Color(0xFFE0A03C), Color(0xFFB9552A)][i % 3], -0.4 + 0.6 * licht), kipp: math.cos(uhr * (1.1 + a) + i * 2));
    }
  }
}
