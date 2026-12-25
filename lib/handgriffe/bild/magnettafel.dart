import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import 'fundstuecke.dart';
import 'geraet.dart' show maleHolz;
import 'mime.dart';
import 'stift.dart';

/// Wo was ist. Hochkant stehen die Zeiten untereinander, quer nebeneinander. Rechts steht, wem die Tafel gehört, unten ist der Boden.
class Tafelplan {
  Tafelplan(Rect frei, this.g, this.zahl, this.lose) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6, b = math.min(schmal ? 14.0 : 24.0, g.width * 0.3);
      kante = frei.top + frei.height * (schmal ? 0.665 : 0.69);
      tafel = Rect.fromLTRB(1.4, frei.top - 0.6, g.width - b, kante - 2.6);
      boden = Rect.fromLTRB(1, kante + 2, g.width - 1, math.min(g.height * 0.815, frei.bottom + 2));
      final h = (tafel.height - 1.6) / zahl;
      zettel = Size(math.min(tafel.width - 10.6, 34), math.min(h - 0.7, 8.6));
      breite = math.min(schmal ? 24 : 30, g.width * 0.5);
      steht = Offset(g.width - math.max(b * 0.62, breite * 0.33), kante - 0.5);
    } else {
      final b = math.max(22.0, g.width * 0.19);
      final flach = g.height < 60;
      kante = g.height * (flach ? 0.62 : 0.575);
      tafel = Rect.fromLTRB(2, frei.top - (flach ? 3.2 : 1.2), g.width - b, kante - 2.6);
      boden = Rect.fromLTRB(g.width * 0.445, kante + 1.6, g.width - 13, g.height - 1.6);
      zettel = Size((tafel.width - 1.6) / zahl - 0.7, math.min(tafel.height - 5.4, 18.5));
      breite = math.min(27, b * 1.16);
      steht = Offset(g.width - b * 0.5, kante - 0.5);
    }
  }

  /// Quer bekommen Meldungen diesen Teil der Breite.
  static double teil(Size g) => 0.44;

  final Size g;
  final int zahl, lose;
  late final bool hoch;
  late final Rect tafel, boden;

  /// Wo die Wand aufhört.
  late final double kante;
  late final Size zettel;

  /// So breit ist, wer da steht, und da steht die Mitte.
  late final double breite;
  late final Offset steht;

  Rect platz(int i) {
    if (hoch) {
      final h = (tafel.height - 1.6) / zahl;
      return Rect.fromCenter(center: Offset(tafel.right - 1 - zettel.width / 2, tafel.top + 0.8 + (i + 0.5) * h), width: zettel.width, height: zettel.height);
    }
    final b = (tafel.width - 1.6) / zahl;
    return Rect.fromCenter(center: Offset(tafel.left + 0.8 + (i + 0.5) * b, tafel.top + 4.2 + zettel.height / 2), width: zettel.width, height: zettel.height);
  }

  /// Wo unten der [n]te liegt, und wie schief.
  (Offset, double) liegt(int n) {
    final schief = const [-0.09, 0.07, 0.05, -0.06, 0.1, -0.12, 0.04, 0.12, -0.03][n % 9];
    if (hoch) {
      final sp = boden.width > 70 ? 3 : 2, z = math.max(2, (lose / sp).ceil()), r = n ~/ sp, letzte = r == (lose - 1) ~/ sp && lose % sp != 0;
      final x = letzte && n < lose ? (n % sp + 0.5 + (sp - lose % sp) / 2) / sp : (n % sp + 0.5) / sp;
      return (Offset(boden.left + x * boden.width, boden.top + (r % z + 0.5) * boden.height / z), schief);
    }
    final m = math.max(5, lose);
    return (Offset(boden.left + (n % m + 0.5) * boden.width / m, boden.center.dy + (n ~/ m) * 3 + (n.isEven ? -0.8 : 0.8)), schief);
  }

  /// So groß liegt ein Zettel unten, damit alle nebeneinander passen.
  double get unten => hoch ? math.min(1, (boden.width / (boden.width > 70 ? 3 : 2) - 0.8) / zettel.width) : math.min(1, math.min((boden.height - 1) / zettel.height, (boden.width / math.max(5, lose) - 0.6) / zettel.width));
}

double _s(double t, double hz, [double p = 0]) => math.sin((t * hz + p) * 2 * math.pi);

/// Zählt mit den Augen und dem Fineliner nach.
Haltung zaehltNach(Mime m, double t) => ruhe(m, t)
  ..lid = 0
  ..kopfweg = Offset(-1.6 + 0.4 * _s(t, 0.4), 1.6 * _s(t, 0.55))
  ..kopf = -0.05
  ..a = Offset(26, 58 + 4 * _s(t, 0.55))
  ..ha = Hand.zeigt.mit(w: -0.5)
  ..ea = const Offset(0.9, 0.5)
  ..mund = 0.12 * _s(t, 1.8).abs()
  ..miene = 'ruhig';

Haltung schlaegtDieHaendeZusammen(Mime m, double t) => ruhe(m, t)
  ..lid = 0
  ..a = const Offset(34, 48)
  ..b = const Offset(66, 48)
  ..ha = Hand.offen.mit(w: 0.35, d: -1, spreiz: 0.5)
  ..hb = Hand.offen.mit(w: -0.35, spreiz: 0.5)
  ..ea = const Offset(0.8, 0.7)
  ..eb = const Offset(0.8, 0.7)
  ..kopf = 0.04 * _s(t, 3)
  ..mund = 0.8
  ..miene = 'hoch';

/// Tanzt, mit geschlossenen Augen und beiden Armen. [schlag]: wo im Takt, von null bis eins. Auf eins trifft die Hüfte die Wand.
Haltung tanzt(Mime m, double t, double schlag) {
  final s = math.sin(schlag * math.pi * 2), l = math.sin(t / 0.62 * math.pi);
  return ruhe(m, t)
    ..lid = 1
    ..weg = Offset(-7 * math.pow(math.max(0, math.cos(schlag * math.pi * 2)), 3).toDouble() + 2 * l, -3 * s.abs())
    ..kopf = 0.16 * l
    ..kopfweg = Offset(2.4 * l, 1.4 * s.abs())
    ..a = Offset(22 + 6 * l, 40 - 12 * l)
    ..b = Offset(78 + 6 * l, 40 + 12 * l)
    ..ha = Hand.offen.mit(w: -0.3 + 0.3 * l, spreiz: 0.7)
    ..hb = Hand.offen.mit(w: 0.3 + 0.3 * l, spreiz: 0.7, d: -1)
    ..ea = const Offset(0.95, 0.4)
    ..eb = const Offset(0.95, 0.4)
    ..mund = 0.5 + 0.3 * s
    ..wischA = 0.5
    ..wischB = 0.5
    ..miene = 'froh';
}

abstract final class Tafelmaler {
  static const _kreide = Color(0xFFEDEBDD);

  static TextPainter _text(String t, double grad, Color f, {String? schrift, FontWeight dicke = FontWeight.w700, double breit = double.infinity, TextAlign lage = TextAlign.center}) =>
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: schrift ?? MSchriftFamilie.papierHand, fontSize: grad, height: 1.02, fontWeight: dicke, color: f)), textAlign: lage, textDirection: TextDirection.ltr)..layout(maxWidth: breit);

  /// Der Keller: Gewölbe aus Backstein, eine Lichterkette, die Tafel, und davor der Boden.
  static void raum(Canvas c, Tafelplan p, String kopf) {
    final s = Stift(c, 711), z = MaterialZufall(712), g = p.g, wand = Rect.fromLTRB(-1, -1, g.width + 1, p.kante);
    c
      ..save()
      ..clipRect(wand)
      ..drawRect(wand, Paint()..color = const Color(0xFF5A4336));
    const h = 3.2;
    for (var y = -1.0, r = 0; y < p.kante; y += h, r++) {
      for (var x = -4.0 + (r.isEven ? 0 : 3.4); x < g.width; x += 6.8) {
        s.koerper(Path()..addRRect(RRect.fromLTRBR(x + 0.2, y + 0.2, x + 6.6, y + h - 0.2, const Radius.circular(0.3))), ton(const Color(0xFF8A5B45), z.zwischen(-0.32, 0.04)), h: 0.15, tief: 0.3);
      }
    }
    c.drawRect(wand, Paint()..shader = ui.Gradient.radial(Offset(p.tafel.center.dx, p.tafel.center.dy), math.max(g.width, g.height) * 0.8, const [Color(0x00000000), Color(0xAA120A08)]));
    c.restore();
    // Dielen, von schräg oben.
    final b = Rect.fromLTRB(-1, p.kante, g.width + 1, g.height + 1);
    maleHolz(s, Path()..addRect(b), const Color(0xFF6E4A30), h: 0);
    for (var i = -8; i < 18; i++) {
      s.strich(Offset(g.width * i / 10, p.kante), Offset(g.width / 2 + (g.width * i / 10 - g.width / 2) * 1.8, g.height + 1), const Color(0x66200F06), 0.25);
    }
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0x88000000), Color(0x11000000), Color(0x99000000)], const [0, 0.25, 1]));
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, p.kante - 1.6, g.width + 1, p.kante + 0.6)), const Color(0xFF3E2719), h: 0.5);
  }

  /// Die Tafel mit den Zeiten und dem, was die Zettel dort hinterlassen haben.
  static void tafel(Canvas c, Tafelplan p, List<(String um, String spur)> plaetze, String kopf) {
    final s = Stift(c, 720), r = p.tafel;
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(r.inflate(1.1), const Radius.circular(0.8))), const Color(0xFF9A6B3F), h: 1);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF33503F), Color(0xFF223A2E)]));
    // Verwischte Kreide.
    for (var i = 0; i < 9; i++) {
      s.hauch(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom)), s.z.zwischen(4, 9), const Color(0x14FFFFFF));
    }
    for (final (i, (um, spur)) in plaetze.indexed) {
      final o = p.platz(i), t = _text(um, p.hoch ? 2.7 : 2.5, _kreide);
      t
        ..paint(c, p.hoch ? Offset(r.left + (o.left - r.left) / 2 - t.width / 2, o.center.dy - t.height / 2) : Offset(o.center.dx - t.width / 2, r.top + 2.2 - t.height / 2))
        ..dispose();
      if (p.hoch && i > 0) s.strich(Offset(r.left + 1, o.top - 0.35), Offset(r.right - 1, o.top - 0.35), const Color(0x33EDEBDD), 0.12);
      // Wo ein Zettel hing, ist die Tafel sauber.
      c.drawRRect(RRect.fromRectAndRadius(o.deflate(0.2), const Radius.circular(0.4)), Paint()..color = const Color(0x3A0E1C15));
      s.linie(Path()..addRRect(RRect.fromRectAndRadius(o.deflate(0.2), const Radius.circular(0.4))), const Color(0x33EDEBDD), 0.16);
      if (spur.isEmpty) continue;
      final m = math.min(o.width * 0.9 / (p.hoch ? 10 : 12), o.height * 0.096);
      c
        ..save()
        ..translate(o.center.dx, o.center.dy)
        ..scale(p.hoch ? math.min(m, 0.8) : math.min(m, 1.1));
      _spur(c, spur, i);
      c.restore();
    }
  }

  static void _spur(Canvas c, String was, int samen) {
    final s = Stift(c, 730 + samen);
    void k(Path p, [double b = 0.42]) => s.linie(p, const Color(0xDDEDEBDD), b);
    switch (was) {
      case 'sahne':
        for (final (x, y, r) in const [(-3.4, 0.6, 2.1), (-1.4, -0.9, 2.5), (1.2, 0.5, 2.0), (3.6, -0.6, 1.1), (5.2, 0.7, 0.6)]) {
          s.koerper(s.klecks(Offset(x, y), r, r * 0.8, unruhe: 0.2), const Color(0xFFF7EFDC), h: 0.3);
        }
        for (final (x, y, f) in const [(-2.6, 0.0, Color(0xFF7A4A2C)), (-0.4, -1.4, Color(0xFFC98FA6)), (0.9, 0.9, Color(0xFF7A4A2C)), (-4.0, 1.2, Color(0xFF6E9CB0)), (-1.5, 0.6, Color(0xFFD9A93C))]) {
          s.strich(Offset(x, y), Offset(x + 0.8, y - 0.5), f, 0.45);
        }
      case 'leuchter':
        // Mit Kreide gemalt: drei Arme, drei Flammen.
        k(Path()
          ..moveTo(-1.6, 4)
          ..lineTo(1.6, 4)
          ..moveTo(0, 4)
          ..lineTo(0, -1)
          ..moveTo(-3.6, -1)
          ..quadraticBezierTo(-3.4, 1.8, 0, 1.8)
          ..quadraticBezierTo(3.4, 1.8, 3.6, -1));
        for (final x in const [-3.6, 0.0, 3.6]) {
          k(Path()
            ..moveTo(x, -1.1)
            ..lineTo(x, -2.4)
            ..moveTo(x, -4.6)
            ..quadraticBezierTo(x + 1, -3.3, x, -2.8)
            ..quadraticBezierTo(x - 1, -3.3, x, -4.6));
        }
      case 'russ':
        // Vier rußige Finger, abgewischt, und der Daumen daneben. Drumherum verwischte Kreide, sonst sieht man es nicht.
        final weich = Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9)
          ..color = const Color(0x99C9CFC0);
        c.drawRRect(RRect.fromLTRBR(-7, -4, 7, 4, const Radius.circular(1.6)), weich);
        for (final (x, y, w, l) in const [(-5.4, 1.6, -0.75, 1.6), (-2.1, -1.5, -0.1, 4.6), (0.1, -2.2, -0.02, 5.4), (2.3, -1.8, 0.05, 4.8), (4.4, -0.7, 0.14, 3.6)]) {
          c
            ..save()
            ..translate(x, y)
            ..rotate(w)
            ..drawRRect(RRect.fromLTRBR(-0.8, 0, 0.8, l, const Radius.circular(0.8)), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, l), const [Color(0xCC15120F), Color(0x0015120F)]))
            ..drawOval(const Rect.fromLTRB(-0.92, -1.35, 0.92, 1.35), Paint()..color = const Color(0xF20B0A09));
          for (var i = -1; i < 3; i++) {
            c.drawArc(Rect.fromCenter(center: Offset(0, i * 0.5 + 0.1), width: 1.2, height: 1), math.pi * 1.1, math.pi * 0.8, false, Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.13
              ..color = const Color(0x77BDB8AC));
          }
          c.restore();
        }
      case 'akku':
        k(Path()
          ..addRRect(RRect.fromLTRBR(-4.4, -2.4, 3.6, 2.4, const Radius.circular(0.6)))
          ..moveTo(4.4, -0.9)
          ..lineTo(4.4, 0.9));
        s.linie(Path()
          ..moveTo(-3.5, -1.5)
          ..lineTo(-3.5, 1.5), const Color(0xFFE58E6A), 0.9);
        k(Path()
          ..moveTo(1, -1.7)
          ..lineTo(-0.6, 0.2)
          ..lineTo(0.8, 0.1)
          ..lineTo(-0.4, 1.8), 0.34);
      case 'hut':
        k(Path()
          ..moveTo(-4.6, 1.8)
          ..quadraticBezierTo(0, 3.4, 4.6, 1.8)
          ..moveTo(-2.8, 1.8)
          ..quadraticBezierTo(-2.6, -2.8, -0.9, -2.7)
          ..quadraticBezierTo(0, -1.9, 0.9, -2.7)
          ..quadraticBezierTo(2.6, -2.8, 2.8, 1.8)
          ..moveTo(-2.7, 0.6)
          ..quadraticBezierTo(0, 1.6, 2.7, 0.6));
        for (final o in const [Offset(-5, -2.6), Offset(5, -2.4), Offset(5.4, 0)]) {
          k(Path()
            ..moveTo(o.dx - 0.6, o.dy)
            ..lineTo(o.dx + 0.6, o.dy)
            ..moveTo(o.dx, o.dy - 0.6)
            ..lineTo(o.dx, o.dy + 0.6), 0.26);
        }
    }
  }

  /// Ein Zettel mit Magnet. Null ist seine Mitte. Breite haben das Bild links, hohe oben.
  static void zettel(Canvas c, Size g, String text, String bild, int nr) {
    final s = Stift(c, 740 + nr), breit = g.width > g.height * 1.4;
    s.papier(Path()..addRect(Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height)), const [Color(0xFFF6EFDB), Color(0xFFF3E6C8), Color(0xFFEDF0E2)][nr % 3], h: 0.5);
    final feld = breit ? Rect.fromLTWH(-g.width / 2 + 0.6, -g.height / 2 + 0.5, g.height - 0.4, g.height - 1) : Rect.fromLTWH(-g.width / 2 + 0.6, -g.height / 2 + 2, g.width - 1.2, g.height * 0.36);
    if (fundstuecke[bild] case final f?) {
      c
        ..save()
        ..translate(feld.center.dx, feld.center.dy)
        ..scale(math.min(feld.width / f.breite, feld.height / f.hoehe));
      f.male(Stift(c, 760 + nr));
      c.restore();
    }
    final t0 = breit ? Rect.fromLTRB(feld.right + 0.5, -g.height / 2 + 0.3, g.width / 2 - 3, g.height / 2 - 0.3) : Rect.fromLTRB(-g.width / 2 + 0.4, feld.bottom + 0.1, g.width / 2 - 0.4, g.height / 2 - 0.3);
    for (var grad = breit ? 2.9 : 2.3; ; grad -= 0.06) {
      final t = _text(text, grad, const Color(0xFF2F2A25), breit: t0.width);
      if (grad < 1.2 || t.height <= t0.height && t.minIntrinsicWidth <= t0.width) {
        t
          ..paint(c, Offset(t0.center.dx - t.width / 2, t0.center.dy - t.height / 2))
          ..dispose();
        break;
      }
      t.dispose();
    }
    final m = breit ? Offset(g.width / 2 - 1.6, -g.height / 2 + 1.5) : Offset(0, -g.height / 2 + 0.9);
    s.koerper(kreisPfad(m, 1.15), const [Color(0xFFD9A93C), Color(0xFF5C7F8C), Color(0xFFC46A3A), Color(0xFF7D8F55), Color(0xFF8B6B9C)][nr % 5], h: 0.4);
    c.drawCircle(m + const Offset(-0.3, -0.35), 0.34, Paint()..color = const Color(0x99FFFFFF));
  }
}
