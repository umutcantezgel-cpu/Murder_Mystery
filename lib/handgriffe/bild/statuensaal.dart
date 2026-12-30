import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../statuen_spiel.dart';
import 'stift.dart';

/// Der Ballsaal bei gelöschten Kerzen, und darin Gestalten in weißer Maske und schwarzem Umhang, eine wie die andere.
abstract final class Statuensaal {
  static const _gold = Color(0xFFC79B45), _wand = Color(0xFF7C6C58), _stoff = Color(0xFF24202C), kreide = Color(0xFFF4EBD8);

  /// So hoch ist eine Gestalt, vom Boden bis zur Spitze der Kapuze.
  static const hoehe = 28.0;

  /// Wand, Spiegel, Spieluhr und Parkett. [boden] ist, wo die Wand aufhört, [stufe] die Kante des Podests, wenn es eines gibt.
  static void raum(Canvas c, Size g, double boden, double m, {double? stufe}) {
    final s = Stift(c, 1764), b = g.width;
    c.drawRect(Rect.fromLTRB(0, 0, b, boden), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, boden), [ton(_wand, -0.5), _wand]));
    c.drawRect(Rect.fromLTRB(0, boden, b, g.height), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, g.height), const [Color(0xFF8A6038), Color(0xFF4A2D18)]));
    // Parkett, das auf einen Punkt hinter der Wand zuläuft.
    final flucht = Offset(b / 2, boden - 26 * m), n = (b / (5 * m)).ceil() + 14;
    for (var i = -n; i <= n; i++) {
      Offset unten(double k) => Offset(b / 2 + k * 9 * m, g.height + 2 * m);
      Offset oben(double k) {
        final u = unten(k), t = (boden - flucht.dy) / (u.dy - flucht.dy);
        return Offset.lerp(flucht, u, t)!;
      }

      c.drawPath(vieleck([oben(i.toDouble()), oben(i + 0.5), unten(i + 0.5), unten(i.toDouble())]), Paint()..color = i.isEven ? const Color(0x20FFD9A0) : const Color(0x24000000));
    }
    for (var i = 1; i < 12; i++) {
      final y = boden + math.pow(i / 11, 1.8) * (g.height - boden);
      s.strich(Offset(0, y), Offset(b, y), const Color(0x44180A02), (0.1 + i * 0.04) * m);
    }
    // Hohe Spiegel mit runden Köpfen, dazwischen Pfeiler mit kalten Leuchtern.
    final oben = math.max(boden - 40 * m, 3 * m), breit = 11.5 * m, schritt = 16 * m, zahl = (b / schritt / 2).ceil() + 1;
    for (var i = -zahl; i <= zahl; i++) {
      final x = b / 2 + i * schritt;
      if (i != 0) {
        final r = Rect.fromLTRB(x - breit / 2, oben, x + breit / 2, boden - 3.2 * m), glas = RRect.fromRectAndCorners(r, topLeft: Radius.circular(breit / 2), topRight: Radius.circular(breit / 2));
        c
          ..drawRRect(glas, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF35384A), Color(0xFF76756F), Color(0xFF282632)], const [0, 0.5, 1]))
          ..save()
          ..clipRRect(glas);
        s
          ..strich(Offset(r.left + 1.4 * m, r.bottom - 3 * m), Offset(r.left + 6 * m, r.top + 5 * m), const Color(0x20FFFFFF), 1.6 * m)
          ..strich(Offset(r.left + 4.4 * m, r.bottom - 2 * m), Offset(r.left + 8.4 * m, r.top + 7 * m), const Color(0x14FFFFFF), 0.7 * m);
        c.restore();
        final rahmen = Path()
          ..fillType = PathFillType.evenOdd
          ..addRRect(glas.inflate(0.9 * m))
          ..addRRect(glas);
        s.metall(rahmen, _gold, h: 0.3 * m, kante: 0.12 * m);
        s.metall(kreisPfad(Offset(x, r.top - 0.9 * m), 0.9 * m), ton(_gold, 0.1), h: 0.2 * m, kante: 0.1 * m);
      }
      final p = x + schritt / 2, l = Offset(p, oben + (boden - oben) * 0.42);
      s
        ..metall(ovalPfad(l, 1.5 * m, 3 * m), _gold, h: 0.2 * m, kante: 0.1 * m)
        ..koerper(eckPfad(l + Offset(0, -2.5 * m), 0.7 * m, 2.6 * m), const Color(0xFFE9E0CB), h: 0)
        ..linie(Path()..moveTo(l.dx, l.dy - 3.8 * m)..lineTo(l.dx + 0.1 * m, l.dy - 4.4 * m), const Color(0xFF2A201A), 0.16 * m);
    }
    s
      ..koerper(Path()..addRect(Rect.fromLTWH(-2, boden - 1.6 * m, b + 4, 1.8 * m)), const Color(0xFFB99A5E), h: 0.3 * m, kante: 0.1 * m)
      ..koerper(Path()..addRect(Rect.fromLTWH(-2, oben - 3.4 * m, b + 4, 1.2 * m)), const Color(0xFFB99A5E), h: 0.3 * m, kante: 0.1 * m);
    _spieluhr(s, Offset(b / 2, boden), m);
    if (stufe != null) {
      // Das Podest, auf dem sonst die Musik sitzt.
      s
        ..koerper(Path()..addRect(Rect.fromLTRB(-2, stufe, b + 2, stufe + 2.6 * m)), const Color(0xFF6E4526), h: 0.4 * m, kante: 0.12 * m)
        ..strich(Offset(0, stufe + 0.35 * m), Offset(b, stufe + 0.35 * m), const Color(0x99D6A24A), 0.22 * m);
      c.drawRect(Rect.fromLTRB(0, stufe + 2.6 * m, b, stufe + 6 * m), Paint()..shader = ui.Gradient.linear(Offset(0, stufe + 2.6 * m), Offset(0, stufe + 6 * m), const [Color(0x66000000), Color(0x00000000)]));
    }
  }

  static void _spieluhr(Stift s, Offset fuss, double m) {
    Offset o(double x, double y) => fuss + Offset(x, y) * m;
    s
      ..koerper(Path()..addRect(Rect.fromPoints(o(-6, -26), o(6, 0))), const Color(0xFF5A3420), h: 0.8 * m, glanz: 0.3, kante: 0.14 * m)
      ..koerper(vieleck([o(-7, -26), o(-4.6, -31), o(4.6, -31), o(7, -26)]), const Color(0xFF6A3E26), h: 0.6 * m, glanz: 0.3, kante: 0.14 * m)
      ..linie(Path()..addRect(Rect.fromPoints(o(-4.8, -11.4), o(4.8, -1.8))), const Color(0xAAC79B45), 0.3 * m)
      ..metall(kreisPfad(o(0, -18.4), 5), _gold, h: 0.3 * m, kante: 0.14 * m)
      ..koerper(kreisPfad(o(0, -18.4), 4.3), const Color(0xFFF1E8D2), h: 0);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      s.strich(o(math.cos(w) * 3.4, -18.4 + math.sin(w) * 3.4), o(math.cos(w) * 3.9, -18.4 + math.sin(w) * 3.9), const Color(0xFF3A2A1C), 0.24 * m);
    }
    s
      ..strich(o(0, -18.4), o(-0.8, -16.4), const Color(0xFF2A1C14), 0.36 * m)
      ..strich(o(0, -18.4), o(-2.6, -20.2), const Color(0xFF2A1C14), 0.26 * m)
      ..kreis(o(0, -18.4), 0.4 * m, _gold);
    // Oben auf der Uhr ist ein Platz frei. Dort saß der Löwe.
    s.metall(ovalPfad(o(0, -31.2), 8, 1.4), _gold, h: 0.2 * m, kante: 0.1 * m);
    for (final x in const [-3.0, 0.0, 3.0]) {
      s
        ..metall(vieleck([o(x - 0.3, -8.6), o(x - 1.3, -3), o(x + 1.3, -3), o(x + 0.3, -8.6)]), const Color(0xFFE2BC62), h: 0)
        ..metall(kreisPfad(o(x, -9.2), 0.7 * m), const Color(0xFFE2BC62), h: 0);
    }
  }

  static double _weich(double x) => Curves.easeInOut.transform(x.clamp(0.0, 1.0));

  /// Eine Gestalt, die Füße bei null, [hoehe] hoch. [regt] sind die Sekunden, die ihre [art] schon läuft. [hebt] geht von null (Maske auf) bis
  /// eins (Maske in der Hand, [kopf] ist zu sehen). [nr] gibt jedem Umhang seine eigenen Falten.
  static void gestalt(Canvas c, int nr, double t, {Regung art = Regung.still, double? regt, double hebt = 0, void Function(Canvas c)? kopf, bool gewaehlt = false}) {
    final s = Stift(c, 300 + nr), zug = math.sin(t * 0.9 + nr * 1.7) * 0.14, u = regt ?? 0, an = regt == null ? 0.0 : (_weich(u / 0.25) * _weich((art.dauer - u) / 0.25)), z = math.Random(nr * 31 + 5);
    Regung? ist(Regung r) => regt != null && art == r ? r : null;
    var kippt = 0.0, huepft = 0.0, kopfAb = 0.0, kopfDreh = 0.0, blick = 0.0, fuss = 0.0, hand = 0.0, bauch = 0.0, staub = -1.0;
    if (ist(Regung.wippt) != null) fuss = an * math.pow(math.sin(u / StatuenSpiel.schlagzeit * math.pi).abs(), 0.7) * 1.9;
    if (ist(Regung.niest) != null) {
      final holt = _weich(u / 0.9), ruck = _weich((u - 1) / 0.09) * (1 - _weich((u - 1.25) / 0.4));
      kopfAb = -0.9 * holt * (1 - _weich((u - 1) / 0.08)) + 3 * ruck;
      kopfDreh = (-0.16 * holt + 0.03 * math.sin(u * 40) * holt) * (1 - _weich((u - 1) / 0.08)) + 0.16 * ruck;
      if (u > 1.02) staub = (u - 1.02) / 0.68;
    }
    if (ist(Regung.kichert) != null) {
      huepft = an * math.sin(u * 27).abs() * 0.75;
      kopfDreh = an * math.sin(u * 13) * 0.1;
    }
    if (ist(Regung.knistert) != null) bauch = an * (0.7 + 0.5 * math.sin(u * 11));
    if (ist(Regung.kratzt) != null) hand = an;
    if (ist(Regung.nickt) != null) {
      final sinkt = _weich(u / 1.7), auf = _weich((u - 1.95) / 0.14);
      kopfAb = 3.2 * sinkt * (1 - auf) - 0.6 * auf * (1 - _weich((u - 2.15) / 0.3));
      kopfDreh = 0.24 * sinkt * (1 - auf);
    }
    if (ist(Regung.schwankt) != null) kippt = an * math.sin(u * 2.6) * 0.12;
    if (ist(Regung.schielt) != null) blick = an * 1.75 * (nr.isEven ? 1 : -1);
    c.drawOval(Rect.fromCenter(center: const Offset(0.8, 0.2), width: 15, height: 2.6), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8));
    c
      ..save()
      ..rotate(kippt);
    // Zwei Schuhe mit silbernen Schnallen.
    for (final k in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(k * 1.5, 0)
        ..rotate(k > 0 ? -fuss * 0.34 : 0);
      final schuh = Path()
        ..moveTo(-0.5, -3.4)
        ..lineTo(1.5, -3.4)
        ..quadraticBezierTo(1.7, -2, 3.2, -1.7)
        ..quadraticBezierTo(4.6, -1.3, 4.5, 0.3)
        ..lineTo(-0.7, 0.3)
        ..close();
      s.koerper(k > 0 ? schuh : schuh.transform(Matrix4.diagonal3Values(-1, 1, 1).storage), const Color(0xFF2B2530), h: 0.15, glanz: 0.5);
      s.metall(eckPfad(Offset(k * 2.1, -1.6), 1.2, 0.9, 0.2), const Color(0xFFD2D4DA), h: 0);
      c.restore();
    }
    c.translate(0, -huepft);
    // Der Umhang.
    final saum = zug * 2, bl = 5.6 + bauch * 1.5, umhang = Path()
      ..moveTo(-2, -21)
      ..cubicTo(-4.6, -20.2, -5.2 - bauch * 0.6, -17.6, -bl, -11.5)
      ..quadraticBezierTo(-6.4, -6, -6.7 + saum, -2.9 - fuss * 0.1)
      ..quadraticBezierTo(-4.6 + saum, -1.7, -2.6 + saum, -2.8)
      ..quadraticBezierTo(0 + saum, -1.5, 2.4 + saum, -2.8 - fuss * 0.5)
      ..quadraticBezierTo(4.6 + saum, -1.7 - fuss * 0.5, 6.7 + saum, -2.9)
      ..quadraticBezierTo(6.4, -5, bl, -11.5)
      ..cubicTo(5.2 + bauch * 0.6, -17.6, 4.6, -20.2, 2, -21)
      ..close();
    s.koerper(umhang, _stoff, h: 0.4, glanz: 0.1, tief: 0.4, kante: 0.14);
    c
      ..save()
      ..clipPath(umhang);
    for (var i = 0; i < 6; i++) {
      final x = -5 + i * 2 + z.nextDouble() * 0.9;
      c.drawPath(
        Path()
          ..moveTo(x * 0.36, -19.6)
          ..cubicTo(x * 0.8, -14, x * 0.9 + bauch * (x > 0 ? 0.8 : -0.8), -8, x * 1.22 + saum, 0),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5 + z.nextDouble() * 0.5..color = i.isEven ? const Color(0x2EBBB0D0) : const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.2),
      );
    }
    c.restore();
    // Der Schlitz in der Mitte, und oben eine silberne Schließe.
    s
      ..linie(Path()..moveTo(0, -20)..quadraticBezierTo(0.5 + bauch * 0.6, -10, 0.2 + saum, -0.6), const Color(0xAA0B090E), 0.26)
      ..metall(kreisPfad(const Offset(0, -19.6), 0.62), const Color(0xFFB9BBC2), h: 0.1, kante: 0.06);
    if (bauch > 0.2) {
      for (var i = 0; i < 5; i++) {
        final w = -2.6 + i * 1.3 + math.sin(u * 19 + i) * 0.2, o = Offset(math.sin(w) * 8.4, -12 - math.cos(w) * 6.2), r = Offset(math.sin(w), -math.cos(w));
        c.drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + r.dx * 0.7 + 0.35, o.dy + r.dy * 0.7)..lineTo(o.dx + r.dx * 1.2 - 0.3, o.dy + r.dy * 1.2)..lineTo(o.dx + r.dx * 1.9, o.dy + r.dy * 1.9), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 233, 184, 0.8 * an));
      }
    }
    final offen = _weich((hebt - 0.35) / 0.4);
    c
      ..save()
      ..translate(0, -20.6 + kopfAb)
      ..rotate(kopfDreh);
    _kopf(c, s, blick, offen, hebt, kopf);
    c.restore();
    if (hand > 0) {
      final o = Offset.lerp(const Offset(2.4, -12), Offset(0.9 + math.sin(u * 22) * 0.4, -22.6), _weich(hand))!;
      _arm(s, const Offset(3.4, -13), o);
    }
    if (hebt > 0) {
      // Die Maske wandert vom Gesicht nach unten an die Seite.
      final w = _weich(hebt), o = Offset.lerp(const Offset(0, -23.4), const Offset(5, -12.4), w)!;
      if (hebt > 0.02) {
        _arm(s, const Offset(3.6, -14), o + const Offset(-0.4, 2));
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..rotate(w * 0.3)
          ..scale(1 - w * 0.12);
        _maske(c, s, 0);
        c.restore();
      }
    }
    c.restore();
    if (staub >= 0 && staub < 1) {
      for (var i = 0; i < 16; i++) {
        final w = -0.5 + z.nextDouble() * 1.4, l = (2 + z.nextDouble() * 6) * Curves.easeOut.transform(staub);
        c.drawCircle(Offset(1 + math.cos(w) * l, -20.4 + math.sin(w) * l), 0.25 + z.nextDouble() * 0.5, Paint()..color = Color.fromRGBO(250, 246, 236, 0.75 * (1 - staub)));
      }
    }
    if (gewaehlt) {
      c.drawOval(
        Rect.fromCenter(center: const Offset(0, 0.3), width: 17, height: 4.4),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = Color.fromRGBO(255, 224, 150, 0.75 + 0.25 * math.sin(t * 6)),
      );
    }
  }

  static void _arm(Stift s, Offset von, Offset hand) {
    final d = hand - von, l = math.max(0.1, d.distance), q = Offset(-d.dy, d.dx) / l;
    s.koerper(vieleck([von + q * 1.3, hand + q * 0.8, hand - q * 0.8, von - q * 1.3]), ton(_stoff, 0.08), h: 0.2, glanz: 0.1);
    s
      ..koerper(ovalPfad(hand, 1.9, 1.7), const Color(0xFFF2ECE0), h: 0.15)
      ..koerper(ovalPfad(hand + d / l * 1.1, 0.7, 1.3), const Color(0xFFF2ECE0), h: 0.1);
  }

  /// Kapuze und Maske. Der Hals sitzt bei null.
  static void _kopf(Canvas c, Stift s, double blick, double offen, double hebt, void Function(Canvas c)? kopf) {
    final haube = Path()
      ..moveTo(-3.1, 1)
      ..cubicTo(-5, -2.6, -4.4, -7.2, 0, -7.4)
      ..cubicTo(4.4, -7.2, 5, -2.6, 3.1, 1)
      ..quadraticBezierTo(0, 2.6, -3.1, 1)
      ..close();
    if (offen < 1) {
      s
        ..koerper(haube, _stoff, h: 0.25, glanz: 0.12, tief: 0.35)
        ..linie(Path()..moveTo(-3, -4.6)..quadraticBezierTo(-1.6, -7, 0.8, -6.9), const Color(0x44BBB0D0), 0.24);
      if (hebt <= 0.02) {
        c
          ..save()
          ..translate(blick, -2.8);
        _maske(c, s, blick);
        c.restore();
      } else {
        c.drawOval(const Rect.fromLTRB(-2.7, -6, 2.7, 0.6), Paint()..color = const Color(0xFF08070A));
      }
    }
    if (offen > 0) {
      // Die Kapuze liegt jetzt im Nacken.
      s.koerper(Path()..moveTo(-4.4, 0.4)..quadraticBezierTo(0, -3.6, 4.4, 0.4)..quadraticBezierTo(0, 3, -4.4, 0.4)..close(), ton(_stoff, 0.05), h: 0.2, glanz: 0.12);
      if (offen < 1) c.saveLayer(const Rect.fromLTRB(-14, -18, 14, 6), Paint()..color = Color.fromRGBO(0, 0, 0, offen));
      kopf?.call(c);
      if (offen < 1) c.restore();
    }
  }

  static void _maske(Canvas c, Stift s, double blick) {
    final b = 2.7 - blick.abs() * 0.34, p = Path()
      ..moveTo(0, -3.3)
      ..cubicTo(b, -3.3, b * 1.16, -0.6, b * 0.86, 1.3)
      ..quadraticBezierTo(b * 0.45, 3.2, 0, 3.3)
      ..quadraticBezierTo(-b * 0.45, 3.2, -b * 0.86, 1.3)
      ..cubicTo(-b * 1.16, -0.6, -b, -3.3, 0, -3.3)
      ..close();
    s.koerper(p, const Color(0xFFF8F4EC), h: 0.15, glanz: 0.3, tief: 0.16, kante: 0.1);
    for (final k in const [-1.0, 1.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(k * b * 0.42 + blick * 0.14, -0.6), width: b * 0.5, height: 0.8), Paint()..color = const Color(0xFF120E14));
      c.drawArc(Rect.fromCenter(center: Offset(k * b * 0.42 + blick * 0.14, -0.9), width: b * 0.66, height: 1.5), math.pi * 1.15, math.pi * 0.7, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.12..color = const Color(0x668A7F70));
    }
    s
      ..linie(Path()..moveTo(blick * 0.3, -0.5)..quadraticBezierTo(0.5 + blick * 0.5, 0.7, 0.1 + blick * 0.4, 0.95), const Color(0x99A89C8A), 0.16)
      ..linie(Path()..moveTo(-0.6 + blick * 0.2, 1.9)..quadraticBezierTo(blick * 0.2, 2.1, 0.6 + blick * 0.2, 1.9), const Color(0xCC8A7F70), 0.16);
  }

  /// Die Dunkelheit rings um das Licht. In einem Oval um [licht] ist es hell, daneben dämmert es, dahinter ist es fast schwarz.
  static void dunkel(Canvas c, Size g, Offset licht, double rx, double ry, double staerke) {
    if (staerke <= 0) return;
    const weit = 6.0;
    c
      ..save()
      ..translate(licht.dx, licht.dy)
      ..scale(rx, ry);
    final r = Rect.fromLTRB(-licht.dx / rx, -licht.dy / ry, (g.width - licht.dx) / rx, (g.height - licht.dy) / ry);
    Color n(double a) => Color.fromRGBO(9, 7, 16, a * staerke);
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(Offset.zero, weit, [n(0), n(0.06), n(0.42), n(0.74), n(0.9), n(0.94)], const [0, 0.9 / weit, 1.7 / weit, 2.6 / weit, 3.8 / weit, 1]))
      ..drawCircle(Offset.zero, 1.5, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(Offset.zero, 1.5, [Color.fromRGBO(255, 190, 96, 0.2 * staerke), Color.fromRGBO(255, 170, 70, 0.1 * staerke), const Color(0x00FFAA46)], const [0, 0.6, 1]))
      ..restore();
  }
}
