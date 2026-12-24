import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import 'stift.dart';

/// Wo an einer alten Telefonvermittlung was sitzt.
class Schrankplan {
  Schrankplan(Rect frei, int leitungen, int ziele, {required bool kurbel}) {
    final hochkant = frei.height > frei.width * 0.9;
    if (hochkant) {
      m = math.min(frei.width / 53, frei.height / 86);
      brett = Rect.fromCenter(center: Offset(frei.center.dx, frei.top + 32 * m), width: math.min(frei.width, 56 * m), height: 62 * m);
      oben = _reihe(leitungen, brett.top + 15 * m, brett.left + 2 * m, brett.right - 2 * m);
      final reihen = ziele > 3 ? 2 : 1, je = (ziele / reihen).ceil();
      unten = [
        for (var r = 0; r < reihen; r++) ..._reihe(math.min(je, ziele - r * je), brett.top + (reihen == 1 ? 45 : 37.5 + r * 14) * m, brett.left + 3 * m, brett.right - 3 * m),
      ];
      achse = Offset(frei.center.dx + 15 * m, brett.bottom + 13 * m);
    } else {
      m = math.min(frei.width / 104, frei.height / 45);
      final rechts = kurbel ? 24 * m : 0.0, w = math.min(frei.width - rechts, 86 * m);
      brett = Rect.fromLTWH(frei.center.dx - (w + rechts) / 2, frei.top, w, 40 * m);
      oben = _reihe(leitungen, brett.top + 12.5 * m, brett.left + 4 * m, brett.right - 4 * m);
      unten = _reihe(ziele, brett.top + 29.5 * m, brett.left + 8 * m, brett.right - 8 * m);
      achse = Offset(brett.right + 12 * m, brett.top + 22 * m);
    }
  }

  static List<Offset> _reihe(int n, double y, double l, double r) => [for (var i = 0; i < n; i++) Offset(l + (r - l) * (i + 0.5) / n, y)];

  late final double m;
  late final Rect brett;

  /// Die Buchsen der Leitungen und der Anschlüsse, und die Achse der Kurbel.
  late final List<Offset> oben, unten;
  late final Offset achse;

  double get arm => 8.2 * m;

  /// Die nächste Buchse aus [reihe] bei [p].
  int? bei(List<Offset> reihe, Offset p, double luft) {
    int? wer;
    var nah = luft;
    for (final (i, o) in reihe.indexed) {
      // Lampe und Schild gehören dazu.
      final d = Offset((p - o).dx, (p - o).dy * 0.62).distance;
      if (d < nah) (nah, wer) = (d, i);
    }
    return wer;
  }
}

/// Eine Vermittlung aus Nussbaum und Messing, die seit sechzig Jahren in derselben Wand steckt.
abstract final class Klappenschrank {
  static const _holz = Color(0xFF6A4226), _messing = Color(0xFFC29A48);

  /// Jede Leitung hat eine eigene Schnur.
  static const schnuere = [Color(0xFFB9552F), Color(0xFF3F7F78), Color(0xFFD2A03A), Color(0xFF6B5C97), Color(0xFF7C8F45), Color(0xFFC9BBA0)];

  static void schrank(Canvas c, Size g, Schrankplan p, List<String> leitungen, List<String> ziele, {required bool kurbel}) {
    final s = Stift(c, 61), z = MaterialZufall(61), m = p.m, alles = Offset.zero & g;
    c.drawRect(alles, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1E2A2C), Color(0xFF2C3B3A), Color(0xFF151C1D)]).createShader(alles));
    final r = p.brett, rahmen = r.inflate(1.6 * m);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(rahmen, Radius.circular(1.6 * m))), ton(_holz, -0.18), h: 1.4 * m)
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.8 * m))), _holz, h: 0, glanz: 0.1);
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(r, Radius.circular(0.8 * m)));
    for (var i = 0; i < 90; i++) {
      final x = z.zwischen(r.left, r.right), y = z.zwischen(r.top - 10 * m, r.bottom);
      s.linie(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + z.zwischen(-0.8, 0.8) * m, y + 10 * m, x + z.zwischen(-0.4, 0.4) * m, y + z.zwischen(12, 26) * m),
        i.isEven ? const Color(0x24000000) : const Color(0x16FFD9A8),
        z.zwischen(0.1, 0.35) * m,
      );
    }
    c.restore();
    // Zwischen beiden Reihen läuft eine Leiste.
    final mitte = (p.oben.first.dy + p.unten.first.dy) / 2 - 0.4 * m;
    s.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left + 2.5 * m, mitte - 0.35 * m, r.right - 2.5 * m, mitte + 0.35 * m), Radius.circular(0.3 * m))), _messing, h: 0.25 * m);
    for (final e in [r.topLeft + Offset(2, 2) * m, r.topRight + Offset(-2, 2) * m, r.bottomLeft + Offset(2, -2) * m, r.bottomRight + Offset(-2, -2) * m]) {
      s
        ..koerper(Path()..addOval(Rect.fromCircle(center: e, radius: 0.75 * m)), _messing, h: 0.2 * m)
        ..strich(e - Offset(0.45, 0.2) * m, e + Offset(0.45, 0.2) * m, const Color(0x99402A10), 0.18 * m);
    }
    final breitOben = (r.width - 4 * m) / leitungen.length, breitUnten = p.unten.length > 1 ? (p.unten[1].dx - p.unten[0].dx).abs() : r.width * 0.5;
    for (final (i, o) in p.oben.indexed) {
      _buchse(s, o, m);
      _schild(c, s, o - Offset(0, 9.7 * m), math.min(breitOben - 1.4 * m, 13 * m), m, leitungen[i], const Color(0xFFF0E6CE));
    }
    for (final (i, o) in p.unten.indexed) {
      _buchse(s, o, m * 1.18);
      _schild(c, s, o + Offset(0, 7.2 * m), math.min(breitUnten - 1.4 * m, 17 * m), m, ziele[i], const Color(0xFFDCE4DC));
    }
    if (kurbel) {
      final a = p.achse, f = Rect.fromCenter(center: a, width: 19 * m, height: 20 * m);
      s
        ..koerper(Path()..addRRect(RRect.fromRectAndRadius(f, Radius.circular(1.4 * m))), ton(_holz, -0.1), h: 1 * m)
        ..metall(Path()..addOval(Rect.fromCircle(center: a, radius: 3.4 * m)), _messing, h: 0.4 * m);
    }
    c.drawRect(alles, Paint()..shader = RadialGradient(center: Alignment(0, (r.center.dy / g.height) * 2 - 1.1), radius: 1.0, colors: const [Color(0x00000000), Color(0x8F04060A)], stops: const [0.5, 1]).createShader(alles));
  }

  static void _buchse(Stift s, Offset o, double m) {
    s
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: 2.3 * m)), _messing, h: 0.35 * m)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: 1.5 * m)), ton(_messing, -0.3), h: 0)
      ..kreis(o, 1.05 * m, const Color(0xFF120C08));
  }

  static void _schild(Canvas c, Stift s, Offset o, double breit, double m, String t, Color f) {
    if (t.isEmpty) return;
    final r = Rect.fromCenter(center: o, width: breit, height: 2.9 * m);
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.4 * m))), f, h: 0.15 * m, fasern: 14);
    final p = TextPainter(text: TextSpan(text: t, style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1, fontWeight: FontWeight.w700, color: Color(0xFF2B2119))), textDirection: ui.TextDirection.ltr)..layout();
    final k = math.min(1.75 * m / p.height, (breit - 1 * m) / p.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  /// Das Lämpchen über einer Leitung. [hell] 0 bis 1.
  static void lampe(Canvas c, Offset buchse, double m, double hell) {
    final o = buchse - Offset(0, 5.2 * m), r = 1.55 * m;
    c
      ..drawCircle(o, r * 1.35, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE0BE74), Color(0xFF7A5A22)]).createShader(Rect.fromCircle(center: o, radius: r * 1.35)))
      ..drawCircle(o, r, Paint()..shader = RadialGradient(center: const Alignment(-0.3, -0.4), colors: [Color.lerp(const Color(0xFF7B5A3A), const Color(0xFFFFF7DC), hell)!, Color.lerp(const Color(0xFF3A2718), const Color(0xFFFF9E2C), hell)!]).createShader(Rect.fromCircle(center: o, radius: r)))
      ..drawCircle(o - Offset(0.45, 0.5) * m, 0.35 * m, Paint()..color = const Color(0x99FFFFFF));
    if (hell > 0.02) {
      c.drawCircle(o, 6.5 * m, Paint()..blendMode = BlendMode.plus..shader = RadialGradient(colors: [Color.fromRGBO(255, 170, 70, 0.6 * hell), const Color(0x00FFAA46)]).createShader(Rect.fromCircle(center: o, radius: 6.5 * m)));
    }
  }

  /// Eine Schnur mit Stoffmantel von [a] nach [b]; sie hängt durch. Stecker sitzen an beiden Enden.
  static void schnur(Canvas c, Offset a, Offset b, double m, Color f, {double hoch = 0, double schwung = 0}) {
    final s = Stift(c, 5), d = (b - a).distance, tief = math.max(3.2 * m, 12 * m - d * 0.2) + schwung * m;
    final weg = Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(a.dx + (b.dx - a.dx) * 0.12, a.dy + tief * 0.8, b.dx - (b.dx - a.dx) * 0.1, b.dy + tief, b.dx, b.dy + 2.6 * m);
    c.drawPath(weg.shift(Offset(0.5, 0.9 + hoch) * m), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3 * m..strokeCap = StrokeCap.round..color = const Color(0x59000000));
    s
      ..linie(weg, ton(f, -0.45), 1.35 * m)
      ..linie(weg, f, 0.95 * m)
      ..linie(weg.shift(Offset(-0.12, -0.2) * m), ton(f, 0.4).withValues(alpha: 0.7), 0.24 * m);
    stecker(c, a, m, f);
    stecker(c, b, m, f, hoch: hoch);
  }

  static void stecker(Canvas c, Offset o, double m, Color f, {double hoch = 0}) {
    final s = Stift(c, 6);
    if (hoch > 0) {
      s
        ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 0.45 * m, o.dy - 3.4 * m, o.dx + 0.45 * m, o.dy), Radius.circular(0.4 * m))), const Color(0xFFD8B563), h: 0.3 * m)
        ..kreis(o - Offset(0, 3.3 * m), 0.62 * m, const Color(0xFFE8CB82));
    }
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 1.15 * m, o.dy - 1.1 * m, o.dx + 1.15 * m, o.dy + 3.1 * m), Radius.circular(0.9 * m))), const Color(0xFF231C1A), h: 0.35 * m, glanz: 0.34)
      ..koerper(Path()..addRect(Rect.fromLTRB(o.dx - 1.15 * m, o.dy + 1.4 * m, o.dx + 1.15 * m, o.dy + 2.1 * m)), f, h: 0, kante: 0);
  }

  /// Die Kurbel, [w] im Bogenmaß.
  static void kurbel(Canvas c, Offset a, double arm, double m, double w, {bool dran = false, double t = 0}) {
    final s = Stift(c, 8), o = a + Offset.fromDirection(w - math.pi / 2, arm);
    if (dran) {
      final k = 0.5 + 0.5 * math.sin(t * 4);
      c.drawArc(Rect.fromCircle(center: a, radius: arm + 2.4 * m), w - math.pi / 2 + 0.5, 1.5, false, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 0.6 * m..color = Color.fromRGBO(255, 226, 170, 0.35 + 0.5 * k));
      final e = w - math.pi / 2 + 2.0, spitze = a + Offset.fromDirection(e, arm + 2.4 * m);
      c.drawPath(
        Path()..addPolygon([spitze + Offset.fromDirection(e + math.pi / 2, 1.5 * m), spitze + Offset.fromDirection(e, 1.2 * m), spitze - Offset.fromDirection(e, 1.2 * m)], true),
        Paint()..color = Color.fromRGBO(255, 226, 170, 0.35 + 0.5 * k),
      );
    }
    s
      ..strang(Path()..moveTo(a.dx, a.dy)..lineTo(o.dx, o.dy), const Color(0xFF9AA0A6), 1.5 * m, h: 0.6 * m)
      ..metall(Path()..addOval(Rect.fromCircle(center: a, radius: 1.7 * m)), const Color(0xFFB9BEC4), h: 0.3 * m)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: 2.5 * m)), const Color(0xFF2A211D), h: 0.8 * m, glanz: 0.4);
  }
}
