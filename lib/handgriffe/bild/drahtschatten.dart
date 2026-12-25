import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart' show MSchriftFamilie;
import '../drahtmotive.dart';
import 'geraet.dart' show maleHolz;
import 'stift.dart';

/// Wo was ist: an der Zeltwand der Lichtkreis mit dem Schatten, links davor die Lampe mit dem Draht, auf dem Tisch die Knäuel und das Blatt.
class Drahtplan {
  Drahtplan(Rect frei, this.g, this.zahl) {
    hoch = frei.height > frei.width * 0.9;
    if (hoch) {
      final schmal = g.height > g.width * 1.6;
      kreis = schmal ? math.min(g.width * 0.36, 21) : 22;
      licht = Offset(g.width * 0.56, frei.top + kreis + 1);
      kante = licht.dy + kreis + (schmal ? 5.5 : 4);
      draht = Offset(g.width * (schmal ? 0.16 : 0.2), kante - 15);
      blatt = Rect.fromLTRB(g.width * 0.1, kante + 12, g.width * 0.9, math.min(g.height * 0.8, kante + 13 + zahl * 3.6));
      gross = Rect.fromLTRB(2.4, frei.top + 0.6, g.width - 2.4, g.height * (schmal ? 0.7 : 0.72));
      stempel = Offset(g.width * 0.82, gross.bottom + (g.height * 0.8 - gross.bottom) * 0.55);
    } else {
      kreis = math.min((g.height * 0.79 - frei.top) / 2, 22);
      licht = Offset(g.width * 0.36, frei.top + kreis - 1.2);
      kante = g.height * 0.8;
      draht = Offset(g.width * 0.11, kante - 14.5);
      blatt = Rect.fromLTRB(g.width * 0.6, frei.top - 1, g.width - 3, math.min(kante - 11, frei.top + 3 + zahl * 3.6));
      gross = Rect.fromLTRB(g.width * 0.2, frei.top - 2.4, g.width - 15, g.height * 0.82);
      stempel = Offset(g.width - 7.5, g.height * 0.6);
    }
  }

  /// Quer bekommen Meldungen diesen Teil der Breite.
  static double teil(Size g) => 0.46;

  final Size g;
  final int zahl;
  late final bool hoch;

  /// Die Mitte vom Lichtkreis und sein Radius. So groß ist der Schatten je Einheit des Motivs.
  late final Offset licht;
  late final double kreis;
  double get mass => kreis * 0.088;

  /// Wo die Tischkante ist und wo der Draht vor der Lampe hängt.
  late final double kante;
  late final Offset draht;

  /// Das Blatt, solange man dreht, und wenn man ordnet.
  late final Rect blatt, gross;
  late final Offset stempel;

  /// Wo das [n]te Knäuel auf dem Tisch steht, und wie groß.
  Offset knaeuel(int n) {
    if (hoch) return Offset(g.width * (0.04 + 0.92 * (n + 0.5) / zahl), kante + 3.4 + (n.isOdd ? 2.4 : 0));
    final l = g.width * 0.57, r = g.width - 14;
    return Offset(l + (r - l) * (n + 0.5) / zahl, kante - 1 + (n.isOdd ? 1.4 : 0));
  }

  double get klein => math.min(0.5, (hoch ? g.width * 0.92 : g.width * 0.43 - 14) / zahl / 25);

  static const kopf = 5.4;

  /// Die Zeile auf dem [n]ten Platz des Blatts [r].
  Rect zeile(Rect r, int n) {
    final k = math.min(kopf, r.height * 0.14), h = (r.height - k - 1) / zahl;
    return Rect.fromLTWH(r.left, r.top + k + n * h, r.width, h);
  }
}

abstract final class Drahtmaler {
  static TextPainter text(String t, double grad, Color f, {double breit = double.infinity, TextAlign lage = TextAlign.left, bool fett = false}) =>
      TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1.05, fontWeight: fett ? FontWeight.w700 : FontWeight.w600, color: f)), textAlign: lage, textDirection: TextDirection.ltr)
        ..layout(maxWidth: breit);

  /// Halbdunkles Zelt: Leinwand mit Nähten und Falten, davor ein Tisch.
  static void raum(Canvas c, Drahtplan p) {
    final s = Stift(c, 811), z = MaterialZufall(812), g = p.g, wand = Rect.fromLTRB(-1, -1, g.width + 1, p.kante);
    c
      ..save()
      ..clipRect(wand)
      ..drawRect(wand, Paint()..color = const Color(0xFF7D6140));
    // Falten im Stoff.
    for (var x = -4.0; x < g.width + 6; x += z.zwischen(5, 10)) {
      final b = z.zwischen(2.4, 5), k = z.zwischen(-3, 3);
      final f = Path()
        ..moveTo(x, -1)
        ..quadraticBezierTo(x + k, p.kante * 0.5, x + k * 0.4, p.kante)
        ..lineTo(x + k * 0.4 + b, p.kante)
        ..quadraticBezierTo(x + k + b, p.kante * 0.5, x + b * 0.6, -1)
        ..close();
      c.drawPath(f, Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + b, 0), [const Color(0x00000000), Color.fromRGBO(30, 16, 6, z.zwischen(0.1, 0.24)), const Color(0x00000000)], const [0, 0.55, 1]));
    }
    // Webart.
    for (var y = 0.0; y < p.kante; y += 0.9) {
      s.strich(Offset(-1, y), Offset(g.width + 1, y + z.zwischen(-0.1, 0.1)), const Color(0x10FFE9C4), 0.14);
    }
    // Eine Naht mit Stichen, quer über die Wand.
    final naht = p.hoch ? g.width * 0.09 : g.width * 0.565;
    s.strich(Offset(naht, -1), Offset(naht + 0.6, p.kante), const Color(0x88402A16), 0.34);
    for (var y = 0.6; y < p.kante; y += 1.9) {
      s.strich(Offset(naht - 0.5, y), Offset(naht + 1.1, y + 0.5), const Color(0xAAC9A978), 0.18);
    }
    c
      ..drawRect(wand, Paint()..shader = ui.Gradient.radial(p.licht, math.max(g.width, g.height) * 0.75, const [Color(0x55150B04), Color(0xD0150B04)], const [0.1, 1]))
      ..restore();
    final b = Rect.fromLTRB(-1, p.kante, g.width + 1, g.height + 1);
    maleHolz(s, Path()..addRect(b), const Color(0xFF6B4A2E), h: 0);
    c.drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0x22000000), Color(0x55000000), Color(0xAA000000)], const [0, 0.4, 1]));
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-1, p.kante - 0.5, g.width + 1, p.kante + 0.7)), const Color(0xFF8A6340), h: 0.5);
  }

  /// Die Petroleumlampe unter dem Draht. Null ist der Fuß in der Mitte.
  static void lampe(Canvas c) {
    final s = Stift(c, 820);
    s
      ..metall(Path()..addOval(const Rect.fromLTRB(-4.2, -1.4, 4.2, 0.6)), const Color(0xFFB08A3E), h: 0.8)
      ..metall(Path()
        ..moveTo(-3.4, -0.6)
        ..quadraticBezierTo(-3.8, -3.8, -1.4, -4.2)
        ..lineTo(1.4, -4.2)
        ..quadraticBezierTo(3.8, -3.8, 3.4, -0.6)
        ..close(), const Color(0xFFC79C45), h: 0.3)
      ..metall(Path()..addRect(const Rect.fromLTRB(-1.7, -5, 1.7, -4.1)), const Color(0xFF9A7632), h: 0.2)
      ..metall(kreisPfad(const Offset(2.9, -4.7), 0.7), const Color(0xFF9A7632), h: 0.2);
  }

  static void zylinder(Canvas c) => Stift(c, 821).glas(Path()
    ..moveTo(-1.3, -5)
    ..quadraticBezierTo(-2.6, -7.2, -1.1, -9)
    ..lineTo(-0.9, -11.4)
    ..lineTo(0.9, -11.4)
    ..lineTo(1.1, -9)
    ..quadraticBezierTo(2.6, -7.2, 1.3, -5)
    ..close(), const Color(0xFFFFE9B8), dichte: 0.14);

  static void flamme(Canvas c, double t, double kraft) {
    final w = 0.14 * math.sin(t * 7) + 0.08 * math.sin(t * 17), h = 2.1 + 0.9 * kraft + 0.15 * math.sin(t * 11);
    Path f(double k) => Path()
      ..moveTo(0, -5)
      ..quadraticBezierTo(-1.1 * k, -5.8, w, -5 - h * k)
      ..quadraticBezierTo(1.1 * k, -5.8, 0, -5);
    c
      ..drawCircle(const Offset(0, -6.4), 7 + 2.5 * kraft, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(const Offset(0, -6.4), 7 + 2.5 * kraft, [Color.fromRGBO(255, 190, 90, 0.35 + 0.2 * kraft), const Color(0x00FFBE5A)]))
      ..drawPath(f(1), Paint()..color = const Color(0xFFFFB43C))
      ..drawPath(f(0.6), Paint()..color = const Color(0xFFFFF2C0));
  }

  /// Der Lichtkreis an der Zeltwand. [kraft]: wie nah man am Bild ist.
  static void licht(Canvas c, Drahtplan p, double t, double kraft) {
    final r = p.kreis * (1.12 + 0.012 * math.sin(t * 7) + 0.008 * math.sin(t * 13));
    c.drawCircle(p.licht, r * 1.25, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(p.licht, r * 1.25, [
        Color.fromRGBO(255, 208, 128, 0.50 + 0.18 * kraft),
        Color.fromRGBO(255, 190, 104, 0.42 + 0.16 * kraft),
        Color.fromRGBO(220, 140, 60, 0.10 + 0.06 * kraft),
        const Color(0x00C87828),
      ], const [0, 0.66, 0.84, 1]));
  }

  static List<Path> _zuege(String motiv, double gier, double nick) => [
    for (final z in Drahtmotive.knaeuel(motiv))
      Path()..addPolygon([for (final a in z) if (Drahtmotive.dreh(a, gier, nick) case final q) Offset(q.x, q.y)], false),
  ];

  static Paint _strich(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = f;

  /// Der Schatten. Null ist die Mitte, eine Einheit ist eine Einheit des Motivs.
  static void schatten(Canvas c, String motiv, double gier, double nick, {double scharf = 0}) {
    final alle = Path();
    for (final z in _zuege(motiv, gier, nick)) {
      alle.addPath(z, Offset.zero);
    }
    c
      ..drawPath(alle, _strich(Color.fromRGBO(36, 18, 6, 0.55 + 0.1 * scharf), 1.25)..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 - 0.2 * scharf))
      ..drawPath(alle, _strich(Color.fromRGBO(26, 12, 4, 0.7 + 0.25 * scharf), 0.62 + 0.06 * scharf));
  }

  /// Das Motiv mit Tinte aufs Papier.
  static void zeichnung(Canvas c, String motiv, {Color farbe = const Color(0xFF33281E), double breite = 0.8}) {
    for (final z in _zuege(motiv, 0, 0)) {
      c.drawPath(z, _strich(farbe, breite));
    }
  }

  /// Das Knäuel selbst. Man sieht es von der Seite, darum erkennt man darin nie etwas.
  static void draht(Canvas c, String motiv, double gier, double nick, {double dick = 0.72}) {
    final teile = <(double, List<Offset>)>[];
    for (final z in Drahtmotive.knaeuel(motiv)) {
      final q = [for (final a in z) Drahtmotive.dreh(Drahtmotive.dreh(a, gier, nick), 0.95, 0.22)];
      for (var i = 0; i + 1 < q.length; i += 7) {
        final e = math.min(i + 8, q.length), o = [for (var k = i; k < e; k++) Offset(q[k].x, q[k].y)];
        teile.add((q[(i + e) ~/ 2].z, o));
      }
    }
    teile.sort((a, b) => b.$1.compareTo(a.$1));
    for (final (tiefe, o) in teile) {
      final p = Path()..addPolygon(o, false), v = ((9 - tiefe) / 18).clamp(0.0, 1.0);
      c
        ..drawPath(p, _strich(const Color(0xFF2A1808), dick * 1.55))
        ..drawPath(p, _strich(Color.lerp(const Color(0xFF6E4C22), const Color(0xFFC99242), v)!, dick))
        ..drawPath(p.shift(Offset(-dick * 0.16, -dick * 0.2)), _strich(Color.lerp(const Color(0x00FFE7B0), const Color(0xCCFFE7B0), v)!, dick * 0.3));
    }
  }

  /// Der Bügel, an dem der Draht über der Lampe hängt. Null ist die Mitte vom Draht.
  static void buegel(Canvas c, double tief) {
    final s = Stift(c, 830);
    s.strang(Path()
      ..moveTo(-6.6, tief)
      ..lineTo(-6.6, -8)
      ..quadraticBezierTo(-6.4, -10.2, -4, -10.2)
      ..lineTo(0.4, -10.2), const Color(0xFF55483A), 0.8);
    s.strich(const Offset(0, -10.2), const Offset(0, -6.4), const Color(0xAAE6D8B8), 0.16);
  }

  /// Das Blatt vom Amt, noch ohne Zeilen.
  static void bogen(Canvas c, Rect r, String kopf, String fuss, double t) {
    Stift(c, 840).papier(Path()..addRect(r), const Color(0xFFF2E8CF), h: 0.7);
    final h = math.min(Drahtplan.kopf, r.height * 0.14), k = text(kopf, h * 0.56, const Color(0xFF3A2E22), fett: true);
    k
      ..paint(c, Offset(r.left + 2, r.top + (h - k.height) / 2 + 0.2))
      ..dispose();
    c.drawLine(Offset(r.left + 1.6, r.top + h - 0.3), Offset(r.right - 1.6, r.top + h - 0.3), Paint()
      ..strokeWidth = 0.22
      ..color = const Color(0xAA7A4A34));
  }

  /// Der Stempel des Amts. Null ist die Unterkante.
  static void stempel(Canvas c) {
    final s = Stift(c, 850);
    s
      ..koerper(Path()..addRRect(RRect.fromLTRBR(-4, -2.2, 4, 0, const Radius.circular(0.5))), const Color(0xFF4A3524), h: 0.7)
      ..metall(Path()..addRect(const Rect.fromLTRB(-3.4, -3, 3.4, -2.1)), const Color(0xFFB08A3E), h: 0.2)
      ..koerper(Path()
        ..moveTo(-1, -3)
        ..quadraticBezierTo(-0.6, -5, -1.9, -7)
        ..quadraticBezierTo(-2.2, -10.4, 0, -10.6)
        ..quadraticBezierTo(2.2, -10.4, 1.9, -7)
        ..quadraticBezierTo(0.6, -5, 1, -3)
        ..close(), const Color(0xFF8A4A2C), h: 0.4);
  }

  /// Was er auf dem Papier lässt.
  static void abdruck(Canvas c, double a) {
    final f = Color.fromRGBO(48, 76, 120, 0.72 * a);
    c
      ..drawCircle(Offset.zero, 4.2, _strich(f, 0.42))
      ..drawCircle(Offset.zero, 3.3, _strich(f, 0.2))
      ..drawPath(Path()
        ..moveTo(-2, 0)
        ..quadraticBezierTo(0, -1.9, 2.2, 0)
        ..quadraticBezierTo(0, 1.4, -2, 0)
        ..moveTo(-0.6, 0.9)
        ..lineTo(-1, 2.2)
        ..moveTo(0.5, 0.8)
        ..quadraticBezierTo(1, 2, 2.1, 1.7), _strich(f, 0.36))
      ..drawCircle(const Offset(0.1, -0.1), 0.6, Paint()..color = f);
  }
}
