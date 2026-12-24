import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../regler_spiel.dart';
import 'stift.dart';

/// Wo am Mischpult was sitzt. Der Regler, um den es geht, ist immer der ganz rechte.
class Pultplan {
  Pultplan(Rect frei, int regler) {
    if (frei.height > frei.width * 0.9) {
      m = math.min(frei.width / 52, frei.height / 86);
      final x = frei.center.dx;
      zeigerfeld = Rect.fromLTWH(x - 25.5 * m, frei.top + 1 * m, 31 * m, 23 * m);
      uhr = Offset(x + 16.5 * m, frei.top + 12.5 * m);
      feld = Rect.fromLTWH(x - 25.5 * m, frei.top + 27 * m, 51 * m, 56 * m);
    } else {
      m = math.min(frei.width / 102, frei.height / 45);
      final x = frei.center.dx - 49 * m;
      zeigerfeld = Rect.fromLTWH(x, frei.top, 34 * m, 24 * m);
      uhr = Offset(x + 17 * m, frei.top + 34.5 * m);
      feld = Rect.fromLTWH(x + 38 * m, frei.top, 60 * m, 44 * m);
    }
    final weit = (feld.width - 6 * m) / regler;
    schlitze = [for (var i = 0; i < regler; i++) feld.left + 3 * m + weit * (i + 0.5)];
    oben = feld.top + 7 * m;
    unten = feld.bottom - 12.2 * m;
  }

  late final double m, oben, unten;
  late final Rect zeigerfeld, feld;
  late final Offset uhr;
  late final List<double> schlitze;

  double get weg => unten - oben;
  Offset griff(double stand) => Offset(schlitze.last, unten - stand * weg);

  /// Um diesen Punkt dreht sich die Nadel.
  Offset get drehpunkt => Offset(zeigerfeld.center.dx, zeigerfeld.bottom - 2.6 * m);
  double get nadel => zeigerfeld.height - 8 * m;

  /// Der Winkel für einen Ausschlag von 0 bis 1.1.
  static double winkel(double a) => -math.pi / 2 + (a / 1.1 - 0.5) * 1.75;
}

/// Das Regiepult: schwarzes Blech, weiße Griffe und ein Zeigerinstrument, das von innen leuchtet.
abstract final class Mischpult {
  static const _blech = Color(0xFF2C2F31), _messing = Color(0xFFC29A48), _tinte = Color(0xFF2B2119);
  static const _gruen = Color(0xFF5E8C45), _orange = Color(0xFFD9682B);

  static void pult(Canvas c, Size g, Pultplan p, List<String> schilder) {
    final s = Stift(c, 71), z = MaterialZufall(71), m = p.m, alles = Offset.zero & g;
    // Das Holz, in dem alles eingelassen ist.
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF5B3A24), Color(0xFF432A1A), Color(0xFF23160E)]).createShader(alles));
    for (var i = 0; i < 80; i++) {
      final y = z.zwischen(0, g.height), x = z.zwischen(-10, g.width);
      s.linie(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 14 * m, y + z.zwischen(-0.8, 0.8) * m, x + z.zwischen(20, 40) * m, y + z.zwischen(-0.5, 0.5) * m),
        i.isEven ? const Color(0x26000000) : const Color(0x14FFD9A8),
        z.zwischen(0.12, 0.4) * m,
      );
    }
    // Das Feld mit den Schlitzen.
    final f = RRect.fromRectAndRadius(p.feld, Radius.circular(1.2 * m));
    s
      ..koerper(Path()..addRRect(f), _blech, h: 0.8 * m, glanz: 0.12)
      ..koernung(Path()..addRRect(f), 420, const Color(0x18FFFFFF), const Color(0x2E000000), r: 0.12 * m);
    for (final e in [p.feld.topLeft + Offset(1.8, 1.8) * m, p.feld.topRight + Offset(-1.8, 1.8) * m, p.feld.bottomLeft + Offset(1.8, -1.8) * m, p.feld.bottomRight + Offset(-1.8, -1.8) * m]) {
      _schraube(s, e, m);
    }
    final weit = p.schlitze.length > 1 ? p.schlitze[1] - p.schlitze[0] : 12 * m;
    for (final (i, x) in p.schlitze.indexed) {
      // Die Skala: links lange, rechts kurze Striche.
      for (var k = 0; k <= 10; k++) {
        final y = p.unten - p.weg * k / 10, lang = k % 5 == 0 ? 2.4 : 1.5;
        s.strich(Offset(x - 1.6 * m - lang * m, y), Offset(x - 1.6 * m, y), const Color(0xA6E8E0CC), 0.2 * m);
      }
      final schlitz = RRect.fromRectAndRadius(Rect.fromLTRB(x - 0.75 * m, p.oben - 1.6 * m, x + 0.75 * m, p.unten + 1.6 * m), Radius.circular(0.75 * m));
      c
        ..drawRRect(schlitz.shift(Offset(0.15, 0.2) * m), Paint()..color = const Color(0x40FFFFFF))
        ..drawRRect(schlitz, Paint()..color = const Color(0xFF070808));
      final schild = Rect.fromCenter(center: Offset(x, p.feld.bottom - 4.6 * m), width: math.min(weit - 1.6 * m, 9 * m), height: 4 * m);
      s.papier(Path()..addRRect(RRect.fromRectAndRadius(schild, Radius.circular(0.4 * m))), i == p.schlitze.length - 1 ? const Color(0xFFF6EBCF) : const Color(0xFFCFC6B2), h: 0.15 * m, fasern: 16);
      if (i < schilder.length) _schrift(c, schilder[i], schild.center, 2.5 * m, schild.width - 1 * m, _tinte);
      if (i < p.schlitze.length - 1) griff(c, Offset(x, p.unten - const [0.06, 0.62, 0.34, 0.5, 0.1][i % 5] * p.weg), m, matt: true);
    }
    _instrument(c, s, z, p);
    _uhr(c, s, p);
    c.drawRect(alles, Paint()..shader = RadialGradient(center: Alignment(0, p.feld.center.dy / g.height * 2 - 1.3), radius: 1.05, colors: const [Color(0x00000000), Color(0x96060306)], stops: const [0.5, 1]).createShader(alles));
  }

  static void _schraube(Stift s, Offset e, double m) => s
    ..koerper(Path()..addOval(Rect.fromCircle(center: e, radius: 0.75 * m)), const Color(0xFF9A9FA3), h: 0.2 * m)
    ..strich(e - Offset(0.4, 0.25) * m, e + Offset(0.4, 0.25) * m, const Color(0x99101214), 0.18 * m);

  static void _schrift(Canvas c, String t, Offset o, double hoch, double breit, Color f) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1, fontWeight: FontWeight.w700, color: f)), textDirection: ui.TextDirection.ltr)..layout();
    final k = math.min(hoch / p.height, breit / p.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  static void _instrument(Canvas c, Stift s, MaterialZufall z, Pultplan p) {
    final m = p.m, r = p.zeigerfeld, d = p.drehpunkt, n = p.nadel;
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.6 * m))), const Color(0xFF17191A), h: 0.9 * m, glanz: 0.3)
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(1.1 * m), Radius.circular(1.1 * m))), _messing, h: 0.2 * m);
    final feld = RRect.fromRectAndRadius(r.deflate(1.7 * m), Radius.circular(0.8 * m));
    c
      ..drawRRect(feld, Paint()..shader = const RadialGradient(center: Alignment(0, 0.9), radius: 1.1, colors: [Color(0xFFFFF3CF), Color(0xFFF1D79A), Color(0xFFC79A55)], stops: [0, 0.6, 1]).createShader(feld.outerRect))
      ..save()
      ..clipRRect(feld);
    double w(double a) => Pultplan.winkel(a);
    void bogen(double a, double b, Color f, double breit, double radius) => c.drawArc(Rect.fromCircle(center: d, radius: radius), w(a), w(b) - w(a), false, Paint()..style = PaintingStyle.stroke..strokeWidth = breit..color = f);
    bogen(0, 1.1, const Color(0x662B2119), 0.18 * m, n * 0.86);
    bogen(ReglerSpiel.gruenAb, ReglerSpiel.gruenBis, _gruen, 1.7 * m, n * 0.92);
    bogen(ReglerSpiel.pfeifAb, 1.1, _orange, 1.7 * m, n * 0.92);
    for (var k = 0; k <= 11; k++) {
      final e = Offset.fromDirection(w(k / 10)), lang = k % 5 == 0;
      s.strich(d + e * n * 0.86, d + e * (n * (lang ? 1.02 : 0.95)), _tinte, (lang ? 0.32 : 0.2) * m);
    }
    c.restore();
  }

  static void _uhr(Canvas c, Stift s, Pultplan p) {
    final m = p.m, o = p.uhr;
    s
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: 9 * m)), const Color(0xFF17191A), h: 0.9 * m, glanz: 0.3)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: 7.9 * m)), const Color(0xFFF2EAD6), h: 0, tief: 0.1);
    for (var i = 0; i < 60; i++) {
      final e = Offset.fromDirection(i * math.pi / 30 - math.pi / 2), gross = i % 5 == 0;
      s.strich(o + e * (gross ? 6.1 : 6.8) * m, o + e * 7.3 * m, _tinte, (gross ? 0.42 : 0.16) * m);
    }
    // Eine Minute vor elf, und die Zeiger wissen es.
    s
      ..strich(o, o + Offset.fromDirection(-math.pi / 2 - math.pi / 6) * 3.9 * m, _tinte, 0.8 * m)
      ..strich(o, o + Offset.fromDirection(-math.pi / 2 - math.pi / 60) * 5.9 * m, _tinte, 0.55 * m);
  }

  static void sekundenzeiger(Canvas c, Pultplan p, double sekunde) {
    final m = p.m, o = p.uhr;
    // Er ruckt von Strich zu Strich und zittert kurz nach.
    final voll = sekunde.floorToDouble(), rest = sekunde - voll, w = (voll + 0.18 * math.exp(-rest * 14) * math.sin(rest * 60)) * math.pi / 30 - math.pi / 2;
    final e = Offset.fromDirection(w);
    c
      ..drawLine(o - e * 1.8 * m + Offset(0.2, 0.3) * m, o + e * 6.9 * m + Offset(0.2, 0.3) * m, Paint()..color = const Color(0x40000000)..strokeWidth = 0.3 * m)
      ..drawLine(o - e * 1.8 * m, o + e * 6.9 * m, Paint()..color = _orange..strokeWidth = 0.32 * m..strokeCap = StrokeCap.round)
      ..drawCircle(o, 0.75 * m, Paint()..color = _orange);
  }

  /// Die Nadel, darunter ein Streifen, der sich füllt, solange sie im Grünen steht.
  static void nadel(Canvas c, Pultplan p, ReglerSpiel spiel) {
    final m = p.m, d = p.drehpunkt, n = p.nadel, w = Pultplan.winkel;
    final feld = RRect.fromRectAndRadius(p.zeigerfeld.deflate(1.7 * m), Radius.circular(0.8 * m));
    c
      ..save()
      ..clipRRect(feld);
    final k = spiel.gehalten / ReglerSpiel.ruhe, a = w(ReglerSpiel.gruenAb), b = w(ReglerSpiel.gruenBis);
    c.drawArc(Rect.fromCircle(center: d, radius: n * 0.74), a, b - a, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1 * m..strokeCap = StrokeCap.round..color = const Color(0x2E2B2119));
    if (k > 0.02) {
      c.drawArc(Rect.fromCircle(center: d, radius: n * 0.74), a, (b - a) * k, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1 * m..strokeCap = StrokeCap.round..color = Color.lerp(_gruen, const Color(0xFF8FC25B), k)!);
    }
    final e = Offset.fromDirection(w(spiel.nadel));
    c
      ..drawLine(d + Offset(0.35, 0.5) * m, d + e * n * 1.0 + Offset(0.35, 0.5) * m, Paint()..color = const Color(0x4D2B1A08)..strokeWidth = 0.4 * m)
      ..drawLine(d, d + e * n * 1.0, Paint()..color = const Color(0xFF1D1512)..strokeWidth = 0.38 * m..strokeCap = StrokeCap.round)
      ..drawCircle(d, 1.7 * m, Paint()..color = const Color(0xFF1D1512))
      ..restore();
    // Glas darüber.
    final r = feld.outerRect;
    c.drawPath(
      Path()
        ..moveTo(r.left, r.top)
        ..lineTo(r.left + r.width * 0.42, r.top)
        ..lineTo(r.left + r.width * 0.16, r.bottom)
        ..lineTo(r.left, r.bottom)
        ..close(),
      Paint()..color = const Color(0x1FFFFFFF),
    );
  }

  /// Ein weißer Griff mit einer Kerbe in der Mitte.
  static void griff(Canvas c, Offset o, double m, {bool matt = false, double druck = 0}) {
    final s = Stift(c, 9), f = matt ? const Color(0xFFB9B4A8) : const Color(0xFFF4EFE2);
    final r = Rect.fromCenter(center: o, width: 6.2 * m, height: 9 * m);
    c.drawRRect(RRect.fromRectAndRadius(r.shift(Offset(0.5, 1.3 - druck * 0.6) * m), Radius.circular(1.2 * m)), Paint()..color = const Color(0x80000000));
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.1 * m))), f, h: 0, tief: 0.3);
    // Oben und unten steigt er an, in der Mitte liegt der Finger.
    c.drawRRect(
      RRect.fromRectAndRadius(r.deflate(0.7 * m), Radius.circular(0.8 * m)),
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(f, 0.5), ton(f, -0.16), ton(f, -0.24), ton(f, 0.2)], stops: const [0, 0.44, 0.56, 1]).createShader(r),
    );
    for (final y in [-2.6, -1.7, 1.7, 2.6]) {
      s.strich(o + Offset(-2 * m, y * m), o + Offset(2 * m, y * m), const Color(0x33000000), 0.22 * m);
    }
    s.strich(o - Offset(2.6 * m, 0), o + Offset(2.6 * m, 0), matt ? const Color(0xFF6B675E) : _orange, 0.5 * m);
  }
}
