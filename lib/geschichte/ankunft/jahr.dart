import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pinsel.dart';

/// Die Stadt und das Land bei Tag, vom Tauwetter bis zum ersten Schnee. Für die Winternacht gibt es [Winter]. Maße wie
/// überall: Ein Mensch ist 26 hoch.
abstract final class Jahr {
  static const morgen = [Color(0xFF5E7FA8), Color(0xFFB9B4C4), Color(0xFFF3C9A6)], tag = [Color(0xFF5FA3CC), Color(0xFFA5D0E2), Color(0xFFE6F1EA)], hitze = [Color(0xFF4E9ED2), Color(0xFF9AD0E0), Color(0xFFF7ECC4)];
  static const abend = [Color(0xFF2B3160), Color(0xFF8A5C86), Color(0xFFF0A070)], grau = [Color(0xFF7C8C9C), Color(0xFFB2BCC2), Color(0xFFDAD9D2)];

  static void himmel(Canvas c, Buehne b, List<Color> farben) => verlauf(c, Rect.fromLTRB(-60, -b.hoch - 1, b.breit + 60, 2), farben, const [0, 0.55, 1]);

  static void sonne(Canvas c, Offset o, double r, {Color farbe = const Color(0xFFFFF0B0)}) {
    schein(c, o, r * 4.6, farbe, 0.6);
    c.drawCircle(o, r, Paint()..color = mische(farbe, Colors.white, 0.35));
  }

  static void wolke(Canvas c, Offset o, double g, {Color farbe = const Color(0xE6FFFFFF)}) {
    final p = Paint()..color = farbe;
    for (final (x, y, r) in const [(-6.0, 0.0, 3.0), (-2.4, -2.0, 4.0), (2.4, -1.2, 3.4), (6.0, 0.4, 2.4)]) {
      c.drawCircle(o + Offset(x, y) * g, r * g, p);
    }
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - 8.6 * g, o.dy - 0.4 * g, o.dx + 8 * g, o.dy + 3 * g), Radius.circular(1.6 * g)), p);
  }

  static const _wand = [Color(0xFFE6CFA4), Color(0xFFD9A98C), Color(0xFFB9C9B0), Color(0xFFE3B9A0), Color(0xFFC3C9D2), Color(0xFFEADFC4)], _dach = [Color(0xFF9A4F3E), Color(0xFF7E4A44), Color(0xFFA8604A)];
  static const _tuer = [Color(0xFF7A3B34), Color(0xFF3B6A58), Color(0xFF3F5686)];

  /// Eine Zeile Giebelhäuser bei Tag. [fern] 0 bis 1 lässt sie im Dunst verschwinden, [licht] zündet Fenster an, [schnee]
  /// lässt weiße Reste auf den Dächern.
  static void zeile(Canvas c, Buehne b, double weg, {double hoch = 34, int saat = 0, double fern = 0, Color dunst = const Color(0xFFBFD6DE), double licht = 0, double schnee = 0, bool nah = false, double boden = 0, double dunkel = 0}) {
    const w = 25.0;
    Color ton(Color f) => mische(mische(f, const Color(0xFF2B3050), dunkel), dunst, fern);
    for (var i = ((weg - 70) / w).floor(); i * w - weg < b.breit + 60; i++) {
      final z = i * 7 + saat * 131, x = i * w - weg, h = hoch * (0.82 + 0.36 * wuerfel(z)), giebel = 8 + 5 * wuerfel(z + 1), f = ton(_wand[(wuerfel(z + 2) * 6).floor()]), dach = ton(_dach[(wuerfel(z + 3) * 3).floor()]), rahmen = ton(const Color(0xFFF7F0DF)), scheibe = ton(const Color(0xFF6F8EA4));
      c
        ..drawRect(Rect.fromLTRB(x, boden - h, x + w + 0.2, boden + 1), Paint()..color = f)
        ..drawPath(Path()..moveTo(x, boden - h)..lineTo(x + w / 2, boden - h - giebel)..lineTo(x + w, boden - h)..close(), Paint()..color = f)
        ..drawPath(Path()..moveTo(x - 1.4, boden - h + 1.2)..lineTo(x + w / 2, boden - h - giebel - 1.8)..lineTo(x + w + 1.4, boden - h + 1.2)..lineTo(x + w - 0.8, boden - h + 1.8)..lineTo(x + w / 2, boden - h - giebel + 1.6)..lineTo(x + 0.8, boden - h + 1.8)..close(), Paint()..color = dach);
      if (schnee > 0) {
        c.drawPath(Path()..moveTo(x + w * (0.5 - 0.42 * schnee), boden - h - giebel * (1 - 0.84 * schnee) - 1.6)..lineTo(x + w / 2, boden - h - giebel - 2.6)..lineTo(x + w * (0.5 + 0.3 * schnee), boden - h - giebel * (1 - 0.6 * schnee) - 1.6)..lineTo(x + w / 2, boden - h - giebel + 0.4)..close(), Paint()..color = ton(const Color(0xFFF1F5FA)));
      }
      if (fern < 0.7) {
        for (var y = boden - h + 4; y < boden - (nah ? 16 : 5); y += 8.6) {
          for (var k = 0; k < 3; k++) {
            final r = Rect.fromLTWH(x + 3.6 + k * 6.8, y, 4.2, 5.4), an = wuerfel(z * 3 + k * 17 + y.toInt()) < licht;
            c.drawRect(r, Paint()..color = an ? const Color(0xFFFFD98A) : scheibe);
            if (nah) {
              c
                ..drawRect(r, strich(rahmen, 0.6))
                ..drawRect(Rect.fromLTRB(r.center.dx - 0.2, r.top, r.center.dx + 0.2, r.bottom), Paint()..color = rahmen)
                ..drawRect(Rect.fromLTRB(r.left - 0.8, r.bottom + 0.2, r.right + 0.8, r.bottom + 1), Paint()..color = rahmen);
            }
          }
        }
      }
      if (nah) {
        c
          ..drawRect(Rect.fromLTRB(x, boden - 2.4, x + w, boden + 1), Paint()..color = mische(f, Colors.black, 0.25))
          ..drawRRect(RRect.fromLTRBAndCorners(x + 2.6, boden - 14, x + 9, boden, topLeft: const Radius.circular(3.2), topRight: const Radius.circular(3.2)), Paint()..color = ton(_tuer[(wuerfel(z + 9) * 3).floor()]))
          ..drawCircle(Offset(x + 7.8, boden - 6), 0.4, Paint()..color = const Color(0xFFD7AE5C))
          ..drawRect(Rect.fromLTRB(x + 12, boden - 12, x + 22, boden - 4), Paint()..color = scheibe)
          ..drawRect(Rect.fromLTRB(x + 12, boden - 12, x + 22, boden - 4), strich(rahmen, 0.8))
          ..drawLine(Offset(x + 17, boden - 12), Offset(x + 17, boden - 4), strich(rahmen, 0.5));
      }
    }
  }

  /// Kopfsteinpflaster mit Bordstein. [nass] legt den Himmel in die Pfützen.
  static void pflaster(Canvas c, Buehne b, double weg, {double nass = 0, Color farbe = const Color(0xFFA39A92), Color himmel = const Color(0xFFBFD6DE)}) {
    verlauf(c, Rect.fromLTRB(-60, 0, b.breit + 60, b.tief + 1), [farbe, mische(farbe, const Color(0xFF3A3640), 0.5), const Color(0xFF17151B)], const [0, 0.4, 1]);
    c.drawRect(Rect.fromLTRB(-60, -0.6, b.breit + 60, 0.9), Paint()..color = mische(farbe, Colors.white, 0.3));
    for (var y = 0; y < 3; y++) {
      final z = 4.6 + y * 1.6, oben = 2.0 + y * 3.6;
      for (var i = ((weg - 60) / z).floor(); i * z - weg < b.breit + 60; i++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * z - weg + (y.isOdd ? z / 2 : 0), oben, z * 0.84, 2.6 + y * 0.4), const Radius.circular(0.8)), Paint()..color = mische(farbe, i.isEven ? Colors.black : Colors.white, 0.05 + 0.06 * wuerfel(i + y * 50)));
      }
    }
    if (nass <= 0) return;
    for (var i = ((weg - 60) / 31).floor(); i * 31 - weg < b.breit + 60; i++) {
      final o = Offset(i * 31 - weg + 12 * wuerfel(i), 4 + 6 * wuerfel(i + 4)), w = (12 + 10 * wuerfel(i + 7)) * nass;
      c
        ..drawOval(Rect.fromCenter(center: o, width: w, height: w * 0.17), Paint()..color = himmel.withValues(alpha: 0.8))
        ..drawOval(Rect.fromCenter(center: o + Offset(w * 0.1, -w * 0.02), width: w * 0.5, height: w * 0.05), Paint()..color = Colors.white.withValues(alpha: 0.4));
    }
  }

  /// Gras bis nach vorn, mit Halmen, die im Wind stehen.
  static void wiese(Canvas c, Buehne b, double weg, double t, {Color farbe = const Color(0xFF7FA653), double ab = 0}) {
    verlauf(c, Rect.fromLTRB(-60, ab, b.breit + 60, b.tief + 1), [farbe, mische(farbe, const Color(0xFF1E2A1A), 0.6), const Color(0xFF12160F)], const [0, 0.45, 1]);
    for (var i = ((weg - 60) / 2.3).floor(); i * 2.3 - weg < b.breit + 60; i++) {
      final x = i * 2.3 - weg + wuerfel(i), h = 1.4 + 2 * wuerfel(i + 9), y = ab + 0.6 + 5 * wuerfel(i + 40);
      c.drawLine(Offset(x, y), Offset(x + 0.6 * math.sin(t * 1.4 + i * 0.7) + 0.3, y - h), strich(mische(farbe, i % 3 == 0 ? Colors.white : const Color(0xFF2F4A20), 0.25), 0.4));
    }
  }

  /// Ein Laubbaum, Fuß in [o], [h] hoch. Ohne [laub] ist er kahl. [blueten] tupft ihn voll.
  static void baum(Canvas c, Offset o, double h, {Color? laub, Color? blueten, double t = 0, int saat = 0}) {
    const rinde = Color(0xFF5E4636);
    c.drawPath(Path()..moveTo(o.dx - h * 0.045, o.dy)..lineTo(o.dx - h * 0.02, o.dy - h * 0.5)..lineTo(o.dx + h * 0.02, o.dy - h * 0.5)..lineTo(o.dx + h * 0.045, o.dy)..close(), Paint()..color = rinde);
    for (final (x, y) in const [(-0.24, 0.72), (0.22, 0.76), (-0.12, 0.9), (0.1, 0.94), (-0.3, 0.6), (0.3, 0.62)]) {
      c.drawLine(Offset(o.dx, o.dy - h * (y - 0.28)), Offset(o.dx + x * h, o.dy - y * h), strich(rinde, h * 0.018));
    }
    if (laub != null) {
      for (final (x, y, r) in const [(-0.2, 0.62, 0.19), (0.2, 0.64, 0.2), (-0.1, 0.8, 0.2), (0.12, 0.84, 0.18), (0.0, 0.66, 0.24)]) {
        final w = 0.006 * h * math.sin(t * 1.1 + x * 9);
        c.drawCircle(Offset(o.dx + x * h + w, o.dy - y * h), r * h, Paint()..color = mische(laub, x > 0 ? Colors.black : Colors.white, 0.1));
      }
    }
    if (blueten != null) {
      for (var i = 0; i < 34; i++) {
        final w = i * 2.4, r = math.sqrt(wuerfel(i + saat)) * 0.32;
        c.drawCircle(Offset(o.dx + math.cos(w) * r * h, o.dy - 0.72 * h + math.sin(w) * r * 0.8 * h), h * 0.022, Paint()..color = i % 3 == 0 ? mische(blueten, Colors.white, 0.5) : blueten);
      }
    }
  }

  /// Wasser von [ab] nach unten, mit Wellen, die nach vorn größer werden.
  static void wasser(Canvas c, Buehne b, double ab, double t, {Color oben = const Color(0xFF8FB9C4), Color unten = const Color(0xFF2B5A72), double weg = 0}) {
    verlauf(c, Rect.fromLTRB(-60, ab, b.breit + 60, b.tief + 1), [oben, unten, mische(unten, Colors.black, 0.6)], const [0, 0.45, 1]);
    for (var y = 0; y < 7; y++) {
      final tiefe = y / 6, h = ab + 1 + tiefe * tiefe * (b.tief - ab), l = 5 + 14 * tiefe;
      for (var i = -2; i * l * 2.4 < b.breit + 120; i++) {
        final x = i * l * 2.4 - 40 + (y.isOdd ? l : 0) + 3 * math.sin(t * 0.7 + y) - weg * (0.3 + 0.7 * tiefe) % (l * 2.4);
        c.drawPath(Path()..moveTo(x, h)..quadraticBezierTo(x + l / 2, h - 0.6 - tiefe, x + l, h), strich(Colors.white.withValues(alpha: 0.26 + 0.12 * math.sin(t * 1.6 + i + y)), 0.3 + 0.4 * tiefe));
      }
    }
  }

  /// Blätter oder Blüten, die der Wind quer durchs Bild trägt.
  static void treiben(Canvas c, Buehne b, double t, List<Color> farben, {int zahl = 26, double wind = 9, double tempo = 5, double g = 1}) {
    for (var i = 0; i < zahl; i++) {
      final h = b.hoch + 8, y = (wuerfel(i) * h + t * tempo * (0.6 + 0.8 * wuerfel(i + 3))) % h - b.hoch - 4, x = (wuerfel(i + 60) * (b.breit + 30) + t * wind * (0.5 + wuerfel(i + 5)) + 3 * math.sin(t * 1.3 + i)) % (b.breit + 30) - 15;
      c
        ..save()
        ..translate(x, y)
        ..rotate(t * (1 + wuerfel(i + 7)) + i)
        ..drawPath(Path()..moveTo(-1.3 * g, 0)..quadraticBezierTo(0, -1 * g, 1.3 * g, 0)..quadraticBezierTo(0, 1 * g, -1.3 * g, 0)..close(), Paint()..color = farben[i % farben.length])
        ..restore();
    }
  }
}
