import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../einschenken_spiel.dart';
import 'stift.dart';

/// Worin eingeschenkt wird: ein Becher, ein geschwungenes Teeglas, ein kleines Gläschen mit geraden Wänden.
enum Gefaess { becher, teeglas, glaeschen }

/// Wo Tassen und Kanne stehen.
class Thekenplan {
  Thekenplan(Rect frei, int tassen, Gefaess art) {
    final hoch = frei.height > frei.width * 0.9;
    m = hoch ? math.min(frei.width / 52, frei.height / 84) : math.min(frei.width / 90, frei.height / 52);
    platte = frei.top + (hoch ? 64 : 45) * m;
    final weit = (hoch ? (51 / tassen).clamp(12.8, 19.0) : math.min(76 / tassen, 20.0)) * m;
    // Rechts bleibt Platz für die Kanne. Passt nicht alles auf den Schirm, fährt der Blick mit.
    breite = math.max(frei.width, tassen * weit + 13 * m);
    final erste = frei.left + math.max(0.6 * m, (breite - tassen * weit - 13 * m) / 2) + weit / 2;
    final b = math.min(switch (art) { Gefaess.becher => 13.0, Gefaess.teeglas => 9.0, Gefaess.glaeschen => 7.4 } * m, weit - 1.8 * m);
    final h = b * switch (art) { Gefaess.becher => 1.08, Gefaess.teeglas => 1.5, Gefaess.glaeschen => 1.4 };
    this.tassen = [for (var i = 0; i < tassen; i++) Rect.fromLTWH(erste + i * weit - b / 2, platte - h, b, h)];
    tuelle = platte - math.max(h, 12 * m) - 8 * m;
    links = frei.left;
    rechts = frei.left + breite - 2 * m;
    _sicht = frei.width;
    uhr = hoch ? Offset(frei.center.dx, frei.top + 13 * m) : Offset(frei.right - 10 * m, frei.top + 9 * m);
  }

  /// [breite] ist die ganze Theke, auch das Stück, das nicht auf den Schirm passt.
  late final double m, platte, tuelle, links, rechts, breite, _sicht;
  late final List<Rect> tassen;
  late final Offset uhr;

  /// Wie weit der Blick nach rechts gefahren ist, wenn die Tülle bei [x] ist.
  double blick(double x) => (x - links - _sicht * 0.36).clamp(0, breite - _sicht);
  double get ueber => breite - _sicht;

  /// Welche Tasse unter [x] steht.
  int? unter(double x) {
    for (final (i, r) in tassen.indexed) {
      if ((x - r.center.dx).abs() < r.width * 0.44) return i;
    }
    return null;
  }

  int? bei(Offset p, double luft) {
    for (final (i, r) in tassen.indexed) {
      if (r.inflate(luft).contains(p)) return i;
    }
    return null;
  }
}

/// Eine Theke, eine Kanne und Tassen, die man im Schnitt sieht, damit man weiß, wann man aufhören muss.
abstract final class Theke {
  static const kaffee = Color(0xFF4A2A18), tee = Color(0xFFA5562A), kalterTee = Color(0xFF4F2413), kakao = Color(0xFF7E4B2C);
  static const farben = {
    'creme': Color(0xFFF1E6CC),
    'blau': Color(0xFF55829A),
    'gruen': Color(0xFF6E9279),
    'messing': Color(0xFFC29A48),
    'silber': Color(0xFFB9BEC4),
  };

  static void raum(Canvas c, Size g, Thekenplan p, {required String ort, required List<Tasse> tassen, required Gefaess art, required Color farbe, String uhr = ''}) {
    final s = Stift(c, 91), z = MaterialZufall(91), m = p.m, wand = Rect.fromLTRB(0, 0, g.width, p.platte);
    switch (ort) {
      case 'diner':
        c.drawRect(wand, Paint()..color = const Color(0xFF1F3B3B));
        for (var y = p.platte - 6.2 * m; y > -7 * m; y -= 6.2 * m) {
          for (var x = -2 * m; x < g.width; x += 6.2 * m) {
            final f = misch(const Color(0xFF4F8783), const Color(0xFF3B6C6A), z.naechste());
            s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 0.2 * m, y + 0.2 * m, 5.8 * m, 5.8 * m), Radius.circular(0.4 * m))), f, h: 0, glanz: 0.14, tief: 0.1);
          }
        }
        // Eine Neonröhre, die man nur noch als Schein an den Kacheln sieht.
        c.drawRect(wand, Paint()..blendMode = BlendMode.plus..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x33FF7A4A), Color(0x00FF7A4A)], stops: [0, 0.6]).createShader(wand));
      case 'stube':
        c.drawRect(wand, Paint()..color = const Color(0xFF5B4630));
        for (var x = -1.0 * m; x < g.width; x += 7 * m) {
          final f = misch(const Color(0xFF7D5E3E), const Color(0xFF634829), z.naechste());
          s.koerper(Path()..addRect(Rect.fromLTRB(x + 0.15 * m, -2, x + 6.85 * m, p.platte)), f, h: 0, glanz: 0.08, tief: 0.1, kante: 0.06);
        }
      default:
        c.drawRect(wand, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6E6A52), Color(0xFF8A8466)]).createShader(wand));
        final leiste = p.platte - 17 * m;
        c.drawRect(Rect.fromLTRB(0, leiste, g.width, p.platte), Paint()..color = const Color(0xFF5E7A66));
        s.strich(Offset(0, leiste), Offset(g.width, leiste), const Color(0xFFD8C99A), 0.5 * m);
    }
    if (uhr.isNotEmpty) _uhr(s, p.uhr, 6.4 * m, uhr);
    // Die Platte.
    final platte = Rect.fromLTRB(0, p.platte - 1 * m, g.width, g.height);
    c.drawRect(platte, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: ort == 'diner' ? const [Color(0xFFE7DDC4), Color(0xFFC7B999), Color(0xFF4A3E31)] : const [Color(0xFFA9764A), Color(0xFF7E522F), Color(0xFF2C1A10)], stops: const [0, 0.22, 1]).createShader(platte));
    for (var i = 0; i < 30; i++) {
      final y = p.platte + z.zwischen(0, 20) * m, x = z.zwischen(-10, g.width);
      s.linie(Path()..moveTo(x, y)..lineTo(x + z.zwischen(6, 26) * m, y + z.zwischen(-0.2, 0.2) * m), const Color(0x1A2A1608), z.zwischen(0.1, 0.35) * m);
    }
    s.metall(Path()..addRect(Rect.fromLTRB(-2, p.platte + 6.4 * m, g.width + 2, p.platte + 8 * m)), ort == 'diner' ? const Color(0xFFC8CCCF) : const Color(0xFFB98F43), h: 0.4 * m);

    for (final (i, r) in p.tassen.indexed) {
      c.drawOval(Rect.fromCenter(center: Offset(r.center.dx + 0.5 * m, r.bottom + 0.4 * m), width: r.width * 1.25, height: 2.2 * m), Paint()..color = const Color(0x4D000000));
      switch (art) {
        case Gefaess.becher:
          _becher(s, r, farbe);
        case Gefaess.teeglas:
          _teeglas(s, r);
        case Gefaess.glaeschen:
          _glaeschen(s, r);
      }
      if (tassen[i].name.isNotEmpty) _name(c, s, tassen[i].name, Offset(r.center.dx, p.platte + 3.6 * m), math.min(p.tassen.length > 1 ? p.tassen[1].left - p.tassen[0].left - 1 * m : 40 * m, 24 * m), m);
    }
  }

  /// Der dunkle Rand, der am Schirm klebt und nicht an der Theke.
  static Paint rand(Rect alles, double platte) =>
      Paint()..shader = RadialGradient(center: Alignment(0, platte / alles.height * 2 - 1.5), radius: 1.05, colors: const [Color(0x00000000), Color(0x96040306)], stops: const [0.5, 1]).createShader(alles);

  /// Eine Küchenuhr. [zeit] als `20:10`.
  static void _uhr(Stift s, Offset o, double r, String zeit) {
    final t = zeit.split(':').map(int.parse).toList();
    s
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r)), const Color(0xFF7E2F26), h: r * 0.12, glanz: 0.4, tief: 0.3)
      ..koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r * 0.86)), const Color(0xFFF2E9D2), h: 0, glanz: 0.12, tief: 0.12);
    for (var i = 0; i < 12; i++) {
      final a = Offset.fromDirection(i * math.pi / 6);
      s.strich(o + a * (r * (i % 3 == 0 ? 0.62 : 0.7)), o + a * (r * 0.77), const Color(0xFF2B2119), r * (i % 3 == 0 ? 0.075 : 0.04));
    }
    void zeiger(double teil, double lang, double breit) => s.strich(o - Offset.fromDirection(teil * 2 * math.pi - math.pi / 2, r * 0.12), o + Offset.fromDirection(teil * 2 * math.pi - math.pi / 2, lang), const Color(0xFF1D1714), breit);
    zeiger((t[0] % 12 + t[1] / 60) / 12, r * 0.42, r * 0.09);
    zeiger(t[1] / 60, r * 0.66, r * 0.06);
    s.koerper(Path()..addOval(Rect.fromCircle(center: o, radius: r * 0.07)), const Color(0xFF7E2F26), h: 0);
  }

  static void _name(Canvas c, Stift s, String t, Offset o, double breit, double m) {
    final p = TextPainter(text: TextSpan(text: t, style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1, fontWeight: FontWeight.w700, color: Color(0xFF2B2119))), textDirection: ui.TextDirection.ltr)..layout();
    final k = math.min(2.3 * m / p.height, (breit - 1.4 * m) / p.width);
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: p.width * k + 1.8 * m, height: 3.4 * m), Radius.circular(0.5 * m))), const Color(0xFFF3E8CE), h: 0.2 * m, fasern: 12);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    p.paint(c, Offset(-p.width / 2, -p.height / 2));
    c.restore();
    p.dispose();
  }

  /// Das Innere einer Tasse: dort steigt es.
  static Path innen(Rect r, Gefaess art) {
    final w = r.width, u = art == Gefaess.teeglas ? 0.09 : 0.1;
    return art == Gefaess.teeglas
        ? (Path()
          ..moveTo(r.left + w * 0.04, r.top + w * 0.04)
          ..cubicTo(r.left + w * 0.3, r.top + r.height * 0.4, r.left + w * 0.02, r.bottom - r.height * 0.28, r.left + w * 0.2, r.bottom - w * u)
          ..lineTo(r.right - w * 0.2, r.bottom - w * u)
          ..cubicTo(r.right - w * 0.02, r.bottom - r.height * 0.28, r.right - w * 0.3, r.top + r.height * 0.4, r.right - w * 0.04, r.top + w * 0.04)
          ..close())
        : (Path()
          ..moveTo(r.left + w * u, r.top + w * 0.08)
          ..lineTo(r.left + w * (u + 0.03), r.bottom - w * 0.3)
          ..quadraticBezierTo(r.left + w * 0.16, r.bottom - w * u, r.left + w * 0.34, r.bottom - w * u)
          ..lineTo(r.right - w * 0.34, r.bottom - w * u)
          ..quadraticBezierTo(r.right - w * 0.16, r.bottom - w * u, r.right - w * (u + 0.03), r.bottom - w * 0.3)
          ..lineTo(r.right - w * u, r.top + w * 0.08)
          ..close());
  }

  static double hoehe(Rect r, double stand) => r.bottom - r.width * 0.1 - (r.height - r.width * 0.2) * stand;

  static void _becher(Stift s, Rect r, Color f) {
    final w = r.width, henkel = Path()..addArc(Rect.fromCenter(center: Offset(r.right - w * 0.02, r.top + r.height * 0.48), width: w * 0.46, height: r.height * 0.52), -math.pi / 2, math.pi);
    s
      ..linie(henkel.shift(Offset(w * 0.02, w * 0.03)), const Color(0x59000000), w * 0.13)
      ..linie(henkel, ton(f, -0.18), w * 0.13)
      ..linie(henkel.shift(Offset(-w * 0.015, -w * 0.015)), ton(f, 0.25), w * 0.05)
      ..koerper(
        Path()
          ..moveTo(r.left, r.top)
          ..lineTo(r.left + w * 0.03, r.bottom - w * 0.26)
          ..quadraticBezierTo(r.left + w * 0.06, r.bottom, r.left + w * 0.3, r.bottom)
          ..lineTo(r.right - w * 0.3, r.bottom)
          ..quadraticBezierTo(r.right - w * 0.06, r.bottom, r.right - w * 0.03, r.bottom - w * 0.26)
          ..lineTo(r.right, r.top)
          ..close(),
        f,
        h: w * 0.04,
        glanz: 0.3,
        tief: 0.28,
      )
      // Aufgeschnitten, damit man hineinsieht.
      ..koerper(innen(r, Gefaess.becher), ton(f, -0.42), h: 0, glanz: 0.02, tief: 0.2, kante: 0.05);
  }

  static void _teeglas(Stift s, Rect r) {
    final w = r.width;
    s
      ..koerper(Path()..addOval(Rect.fromCenter(center: Offset(r.center.dx, r.bottom + w * 0.03), width: w * 1.5, height: w * 0.26)), const Color(0xFFD9DCDD), h: w * 0.03, glanz: 0.4)
      ..glas(
        Path()
          ..moveTo(r.left, r.top)
          ..cubicTo(r.left + w * 0.28, r.top + r.height * 0.4, r.left - w * 0.04, r.bottom - r.height * 0.26, r.left + w * 0.16, r.bottom)
          ..lineTo(r.right - w * 0.16, r.bottom)
          ..cubicTo(r.right + w * 0.04, r.bottom - r.height * 0.26, r.right - w * 0.28, r.top + r.height * 0.4, r.right, r.top)
          ..close(),
        const Color(0xFFDCEBEA),
        h: w * 0.03,
      );
  }

  /// Ein Gläschen für eine Probe: gerade Wände, dicker Boden.
  static void _glaeschen(Stift s, Rect r) {
    final w = r.width;
    s
      ..glas(Path()..addRRect(RRect.fromRectAndCorners(r, bottomLeft: Radius.circular(w * 0.16), bottomRight: Radius.circular(w * 0.16))), const Color(0xFFDCEBEA), h: w * 0.04)
      ..glas(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left - w * 0.06, r.top - w * 0.05, r.right + w * 0.06, r.top + w * 0.07), Radius.circular(w * 0.06))), const Color(0xFFE6F1F0), h: w * 0.03);
  }

  /// Was in einer Tasse steht, der Strich, bis zu dem sie voll sein soll, und der Dampf, wenn es stimmt.
  static void inhalt(Canvas c, Rect r, Tasse t, Color f, double zeit, Gefaess art, {double strom = 0, bool kalt = false}) {
    final w = r.width, i = innen(r, art), y = hoehe(r, t.stand);
    c
      ..save()
      ..clipPath(i);
    if (t.stand > 0.004) {
      final welle = strom * w * 0.02;
      final p = Path()..moveTo(r.left, y);
      for (var k = 0; k <= 12; k++) {
        p.lineTo(r.left + w * k / 12, y + math.sin(k * 1.9 + zeit * 14) * welle);
      }
      p
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.left, r.bottom)
        ..close();
      c
        ..drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ton(f, 0.16), f, ton(f, -0.3)]).createShader(Rect.fromLTRB(r.left, y, r.right, r.bottom)))
        ..drawRect(Rect.fromLTRB(r.left, y - w * 0.012, r.right, y + w * 0.03), Paint()..color = ton(f, 0.42).withValues(alpha: 0.85));
    }
    c.restore();
    // Der Strich, so breit wie die erlaubte Ungenauigkeit.
    if (!t.gut) {
      final o = hoehe(r, t.ziel + EinschenkSpiel.genau), u = hoehe(r, t.ziel - EinschenkSpiel.genau), g = t.zuVoll ? const Color(0xFFE0702F) : const Color(0xFFFFE2A0);
      c
        ..save()
        ..clipPath(i)
        ..drawRect(Rect.fromLTRB(r.left, o, r.right, u), Paint()..color = g.withValues(alpha: 0.34));
      for (var x = r.left; x < r.right; x += w * 0.14) {
        c.drawLine(Offset(x, (o + u) / 2), Offset(x + w * 0.08, (o + u) / 2), Paint()..color = g..strokeWidth = w * 0.025);
      }
      c
        ..restore()
        ..drawPath(Path()..addPolygon([Offset(r.left - w * 0.13, (o + u) / 2 - w * 0.06), Offset(r.left - w * 0.02, (o + u) / 2), Offset(r.left - w * 0.13, (o + u) / 2 + w * 0.06)], true), Paint()..color = g);
    } else if (!kalt) {
      for (var k = 0; k < 3; k++) {
        final phase = (zeit * 0.35 + k * 0.33) % 1, x = r.center.dx + (k - 1) * w * 0.2, hoch = r.top - w * (0.1 + phase * 0.9);
        c.drawPath(
          Path()
            ..moveTo(x, hoch + w * 0.34)
            ..cubicTo(x - w * 0.12, hoch + w * 0.2, x + w * 0.12, hoch + w * 0.14, x + math.sin(zeit + k) * w * 0.05, hoch),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = w * 0.05
            ..color = Color.fromRGBO(255, 250, 240, 0.34 * math.sin(phase * math.pi) * math.min(1, t.seit * 2)),
        );
      }
    }
  }

  /// Ein Strahl von der Tülle bis [unten].
  static void strahl(Canvas c, Offset von, double unten, double strom, double m, Color f, double zeit) {
    if (strom < 0.03) return;
    final b = (0.35 + 1.1 * strom) * m, z = math.sin(zeit * 23) * 0.12 * m;
    c
      ..drawPath(
        Path()
          ..moveTo(von.dx + b * 0.5, von.dy)
          ..quadraticBezierTo(von.dx - b * 0.2, von.dy + 1.2 * m, von.dx - 0.5 * m - b * 0.36 + z, unten)
          ..lineTo(von.dx - 0.5 * m + b * 0.36 + z, unten)
          ..quadraticBezierTo(von.dx + b * 0.7, von.dy + 1.2 * m, von.dx + b * 0.5, von.dy)
          ..close(),
        Paint()..color = f,
      )
      ..drawLine(Offset(von.dx + b * 0.05, von.dy + 1.4 * m), Offset(von.dx - 0.5 * m - b * 0.1 + z, unten), Paint()..color = ton(f, 0.5).withValues(alpha: 0.6)..strokeWidth = b * 0.18);
    for (var k = 0; k < 4; k++) {
      final p = (zeit * 3.1 + k * 0.27) % 1;
      c.drawCircle(Offset(von.dx - 0.5 * m + (k - 1.5) * 1.3 * m * p, unten - math.sin(p * math.pi) * 1.8 * m * strom), 0.22 * m, Paint()..color = f);
    }
  }

  static void pfuetze(Canvas c, Offset o, double menge, double m, Color f) {
    final b = math.min(16, 5 + 30 * menge) * m;
    c
      ..drawOval(Rect.fromCenter(center: o, width: b, height: math.min(3.4 * m, b * 0.24)), Paint()..color = f.withValues(alpha: 0.78))
      ..drawOval(Rect.fromCenter(center: o - Offset(b * 0.14, 0.4 * m), width: b * 0.4, height: 0.5 * m), Paint()..color = const Color(0x55FFF6E0));
  }

  static Path _tuelle(double m) => Path()
    ..moveTo(0, 0)
    ..lineTo(2.6 * m, -0.7 * m)
    ..cubicTo(4.6 * m, 1 * m, 5.4 * m, 4.6 * m, 9.6 * m, 6.4 * m)
    ..lineTo(8.4 * m, 12.6 * m)
    ..cubicTo(2.6 * m, 9 * m, 2.6 * m, 2.6 * m, 0, 0)
    ..close();

  static Path _bauch(double m) => Path()
    ..moveTo(10 * m, -1.6 * m)
    ..lineTo(20.4 * m, -1.6 * m)
    ..cubicTo(22 * m, 3.4 * m, 24.6 * m, 8 * m, 24 * m, 13.4 * m)
    ..quadraticBezierTo(23.8 * m, 16 * m, 21 * m, 16 * m)
    ..lineTo(9.6 * m, 16 * m)
    ..quadraticBezierTo(6.8 * m, 16 * m, 6.6 * m, 13.4 * m)
    ..cubicTo(6 * m, 8 * m, 8.4 * m, 3.4 * m, 10 * m, -1.6 * m)
    ..close();

  /// Was in einer Glaskanne schwappt: immer waagerecht, auch wenn sie geneigt ist. [voll] eins bis null.
  static void inKanne(Canvas c, double m, double drehung, double voll, Color f) {
    // Der Spiegel liegt um die Mitte der Kanne; geneigt reicht er bis zur Tülle.
    final mitte = Offset(15.3 * m, (4.2 + 5 * (1 - voll)) * m), grenze = Rect.fromCenter(center: Offset(0, 30 * m), width: 90 * m, height: 60 * m);
    c
      ..save()
      ..clipPath(_bauch(m)..addPath(_tuelle(m), Offset.zero))
      ..translate(mitte.dx, mitte.dy)
      ..rotate(-drehung)
      ..drawRect(grenze, Paint()..color = f.withValues(alpha: 0.93))
      ..drawRect(Rect.fromLTRB(grenze.left, 0, grenze.right, 0.55 * m), Paint()..color = ton(f, 0.4))
      ..restore();
  }

  /// Die Kanne von der Seite. Der Nullpunkt liegt an der Tülle, der Bauch rechts darunter.
  static void kanne(Canvas c, double m, Color f, {required bool glas}) {
    final s = Stift(c, 92);
    final griff = Path()
      ..moveTo(21.4 * m, 1.6 * m)
      ..cubicTo(30 * m, 0.4 * m, 30 * m, 13.6 * m, 21 * m, 13 * m);
    s
      ..linie(griff.shift(Offset(0.4, 0.6) * m), const Color(0x59000000), 2.2 * m)
      ..linie(griff, const Color(0xFF241C1A), 2.1 * m)
      ..linie(griff.shift(Offset(-0.25, -0.3) * m), const Color(0x66FFFFFF), 0.4 * m);
    final tuelle = _tuelle(m), bauch = _bauch(m);
    if (glas) {
      s
        ..glas(tuelle, const Color(0xFFDCEBEA), h: 0.3 * m)
        ..glas(bauch, const Color(0xFFDCEBEA), h: 0.6 * m);
      s
        ..metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(9.2 * m, -2.6 * m, 21.2 * m, -0.6 * m), Radius.circular(0.5 * m))), const Color(0xFFC8CCCF), h: 0.3 * m)
        ..strich(Offset(9.4 * m, 3 * m), Offset(8.2 * m, 12 * m), const Color(0xB3FFFFFF), 0.6 * m);
    } else {
      s
        ..koerper(tuelle, ton(f, -0.06), h: 0.4 * m, glanz: 0.3)
        ..koerper(bauch, f, h: 0.8 * m, glanz: 0.34, tief: 0.34);
      final z = MaterialZufall(93);
      c
        ..save()
        ..clipPath(bauch);
      for (var i = 0; i < 40; i++) {
        c.drawCircle(Offset(z.zwischen(6.5, 24) * m, z.zwischen(-1, 15.6) * m), z.zwischen(0.08, 0.24) * m, Paint()..color = const Color(0x40FFFFFF));
      }
      c.restore();
      s.strich(Offset(9.6 * m, 2.6 * m), Offset(8.2 * m, 11.6 * m), const Color(0x8CFFFFFF), 0.7 * m);
      s.koerper(
        Path()
          ..moveTo(9.4 * m, -1.5 * m)
          ..quadraticBezierTo(15.2 * m, -5.4 * m, 21 * m, -1.5 * m)
          ..close(),
        ton(f, 0.05),
        h: 0.3 * m,
        glanz: 0.3,
      );
    }
    s.koerper(Path()..addOval(Rect.fromCircle(center: Offset(15.2 * m, (glas ? -3.4 : -4.4) * m), radius: 1.2 * m)), const Color(0xFF241C1A), h: 0.3 * m, glanz: 0.4);
  }
}
