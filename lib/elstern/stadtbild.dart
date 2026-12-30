import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

import 'netz.dart';

/// Eine Stadt, wie man sie vom Zug aus sieht: Himmel nach Uhrzeit, ihre Wahrzeichen, davor der Viadukt.
///
/// Was zu sehen ist, steht in `staedte_*.txt` als letzte Angabe im Kopf jeder Stadt. Das erste Wort ist das Wahrzeichen
/// und steht groß im Bild, die anderen stehen kleiner daneben oder bestimmen Häuser, Wasser und Berge.
class Stadtbild extends CustomPainter {
  Stadtbild({required this.stadt, required this.bild, required int zeit, this.zug = true}) : zeit = zeit ~/ 20 * 20;
  final String stadt;
  final List<String> bild;
  final int zeit;

  /// Fährt vorn gerade ein Zug über den Viadukt?
  final bool zug;

  static const feld = Size(1000, 560);
  static const _boden = 408.0;

  static const _wasser = {'fluss', 'meer', 'kanal', 'see'};
  static const _haeuser = {'giebel', 'giebel_glatt', 'giebel_holz', 'dach_kante', 'speicher'};
  static const _gelaende = {'huegel', 'berge', 'park', 'regen', 'palmen', 'pinien'};

  @override
  void paint(Canvas c, Size s) {
    // Füllt die Fläche: Ist sie breiter als das Feld, fällt oben Himmel weg, ist sie schmaler, fallen die Ränder weg.
    final m = math.max(s.width / feld.width, s.height / feld.height);
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..translate((s.width - feld.width * m) / 2, s.height - feld.height * m)
      ..scale(m);
    final t = _Tag(Uhr.licht(zeit), Uhr.glut(zeit)), w = RngRandom(Rng(Rng.hashString('bild $stadt')));
    _himmel(c, t, w);
    _ferne(c, t, w);
    final wahr = [for (final b in bild) if (!_wasser.contains(b) && !_haeuser.contains(b) && !_gelaende.contains(b)) b];
    final haus = bild.firstWhere(_haeuser.contains, orElse: () => 'dach_kante');
    _reihe(c, t, w, haus, hinten: true);
    final z = _Bau(c, _Tag(t.licht, t.glut, strahler: true), w);
    if (t.licht < 0.6 && wahr.isNotEmpty) {
      final schein = Rect.fromCenter(center: const Offset(620, _boden - 70), width: 520, height: 460);
      c.drawOval(schein, Paint()..shader = ui.Gradient.radial(schein.center, 250, [const Color(0xFFFFC069).withValues(alpha: 0.3 * (1 - t.licht)), const Color(0x00FFC069)]));
    }
    // Das Wahrzeichen im Goldenen Schnitt, die übrigen links und ganz rechts.
    const plaetze = [(620.0, 1.0), (250.0, 0.7), (865.0, 0.62), (410.0, 0.52)];
    for (final (i, b) in wahr.indexed.toList().reversed) {
      final (x, g) = plaetze[i % plaetze.length];
      c
        ..save()
        ..translate(x, _boden)
        ..scale(g);
      z.male(b);
      c.restore();
    }
    _reihe(c, t, w, haus, hinten: false);
    _vorn(c, t, w);
    if (bild.contains('palmen')) {
      for (final x in [96.0, 160.0, 905.0]) {
        _palme(c, t, x, _boden + 14, 0.8 + w.nextDouble() * 0.4);
      }
    }
    if (bild.contains('pinien')) {
      for (final x in [84.0, 190.0, 930.0]) {
        _pinie(c, t, x, _boden + 12, 0.8 + w.nextDouble() * 0.3);
      }
    }
    _viadukt(c, t);
    if (bild.contains('regen')) _regen(c, t, w);
    c.restore();
  }

  void _himmel(Canvas c, _Tag t, math.Random w) {
    final oben = Color.lerp(const Color(0xFF0A1230), const Color(0xFF7DB4D2), t.licht)!, unten = Color.lerp(const Color(0xFF2E3568), const Color(0xFFF3E6C6), t.licht)!;
    c.drawRect(
      Offset.zero & feld,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, _boden), [
          Color.lerp(oben, const Color(0xFF6A3E78), t.glut * 0.45)!,
          Color.lerp(Color.lerp(oben, unten, 0.45), const Color(0xFFD9694F), t.glut * 0.55)!,
          Color.lerp(unten, const Color(0xFFFFB964), t.glut * 0.8)!,
        ], const [0, 0.58, 1]),
    );
    if (t.licht < 0.6) {
      final stern = Paint();
      for (var i = 0; i < 70; i++) {
        final p = Offset(w.nextDouble() * 1000, w.nextDouble() * w.nextDouble() * 330);
        c.drawCircle(p, 0.7 + w.nextDouble() * 1.2, stern..color = Color.fromRGBO(255, 244, 214, (0.35 + w.nextDouble() * 0.6) * (1 - t.licht / 0.6)));
      }
    }
    final h = Uhr.amTag(zeit) / 60, tags = h > 5.5 && h < 20.5;
    final lauf = tags ? (h - 5.5) / 15 : ((h < 12 ? h + 24 : h) - 20.5) / 9;
    final p = Offset(90 + 820 * lauf, 300 - math.sin(lauf * math.pi) * 225);
    final schein = tags ? const Color(0xFFFFE9A8) : const Color(0xFFF4F1DC);
    c
      ..drawCircle(p, 130, Paint()..shader = ui.Gradient.radial(p, 130, [schein.withValues(alpha: tags ? 0.55 : 0.28), schein.withValues(alpha: 0)]))
      ..drawCircle(p, 27, Paint()..color = schein);
    if (!tags) c.drawCircle(p.translate(-10, -5), 22, Paint()..color = Color.lerp(schein, const Color(0xFFD9D6C2), 0.9)!);
    for (var i = 0; i < 5; i++) {
      final x = w.nextDouble() * 1000, y = 60 + w.nextDouble() * 170, b = 90 + w.nextDouble() * 120;
      final wolke = Path();
      for (var k = 0; k < 5; k++) {
        wolke.addOval(Rect.fromCenter(center: Offset(x + (k - 2) * b * 0.2, y - (k.isOdd ? 7 : 0)), width: b * 0.42, height: 17 + (k == 2 ? 15 : 5)));
      }
      c.drawPath(wolke, Paint()..color = Color.lerp(const Color(0x33596290), Color.lerp(const Color(0x99FFFFFF), const Color(0xAAFFC8A0), t.glut), t.licht)!);
    }
  }

  void _ferne(Canvas c, _Tag t, math.Random w) {
    final dunst = Color.lerp(const Color(0xFF232B55), const Color(0xFFB9CDCB), t.licht)!;
    if (bild.contains('berge')) {
      final fuss = _boden - 20.0;
      for (final (tiefe, hoch) in const [(0.0, 215.0), (0.35, 150.0)]) {
        final farbe = Color.lerp(Color.lerp(const Color(0xFF39457A), const Color(0xFF7F9FB4), t.licht), dunst, 0.45 - tiefe)!;
        var x = -60.0;
        while (x < 1060) {
          final b = 170 + w.nextDouble() * 150, h = hoch * (0.62 + w.nextDouble() * 0.5), spitze = Offset(x + b * (0.4 + w.nextDouble() * 0.2), fuss - h);
          c
            ..drawPath(Path()..addPolygon([Offset(x - 30, fuss), spitze, Offset(x + b + 40, fuss)], true), Paint()..color = farbe)
            ..drawPath(Path()..addPolygon([spitze, Offset(x + b + 40, fuss), Offset(spitze.dx + 12, fuss)], true), Paint()..color = const Color(0x22000022));
          if (tiefe == 0) {
            c.drawPath(
              Path()..addPolygon([spitze, spitze + Offset(-h * 0.17, h * 0.26), spitze + Offset(-h * 0.05, h * 0.2), spitze + Offset(h * 0.04, h * 0.3), spitze + Offset(h * 0.12, h * 0.2), spitze + Offset(h * 0.2, h * 0.27)], true),
              Paint()..color = Color.lerp(const Color(0xFFAFB9DC), const Color(0xFFFDFBF4), t.licht)!,
            );
          }
          x += b * 0.62;
        }
      }
    } else {
      final hoch = bild.contains('huegel') ? 120.0 : 46.0, p = Path()..moveTo(-10, _boden);
      for (var x = -10.0; x <= 1010; x += 170) {
        p.quadraticBezierTo(x + 85, _boden - hoch * (0.8 + w.nextDouble() * 0.9), x + 170, _boden - hoch * (0.35 + w.nextDouble() * 0.4));
      }
      c.drawPath(p..lineTo(1010, _boden)..close(), Paint()..color = Color.lerp(dunst, Color.lerp(const Color(0xFF26345A), const Color(0xFF8FAE93), t.licht), 0.5)!);
    }
  }

  static const _putz = [Color(0xFFE2B673), Color(0xFFD98F62), Color(0xFFEBD6A6), Color(0xFFC9785A), Color(0xFFB7C1A0), Color(0xFFE6C9B2), Color(0xFF9FB4BF)];
  static const _bunt = [Color(0xFFC2452F), Color(0xFFE0A63A), Color(0xFF3F7C6B), Color(0xFF2F5F8A), Color(0xFFEBD9B4), Color(0xFFB45A3C), Color(0xFF7D3B34)];

  /// Eine Zeile Häuser. Hinten blass und eng, vorn mit Fenstern.
  void _reihe(Canvas c, _Tag t, math.Random w, String art, {required bool hinten}) {
    final satz = art == 'giebel' || art == 'giebel_holz' ? _bunt : (art == 'speicher' ? const [Color(0xFF9B4A34), Color(0xFF8A3E2C), Color(0xFFB05A3E)] : _putz);
    var x = -20.0;
    while (x < 1010) {
      final b = (hinten ? 34 : 44) + w.nextDouble() * (hinten ? 26 : 34), h = hinten ? 60 + w.nextDouble() * 62 : 34 + w.nextDouble() * 46;
      final farbe = t.wand(satz[w.nextInt(satz.length)], tiefe: hinten ? 0.5 : 0.0), fuss = hinten ? _boden : _boden + 16;
      // Vorn bleibt Platz für das Wahrzeichen.
      if (!hinten && ((x > 505 && x < 735) || (x > 190 && x < 300))) {
        x += b;
        continue;
      }
      final r = Rect.fromLTWH(x, fuss - h, b + 1, h), dach = t.wand(const Color(0xFF7B3F2E), tiefe: hinten ? 0.55 : 0.1);
      c.drawRect(r, Paint()..color = farbe);
      switch (art) {
        case 'giebel':
          final g = Path()..moveTo(r.left, r.top + 1);
          for (var k = 0; k < 3; k++) {
            g
              ..lineTo(r.left + b * k / 7, r.top - 8.0 * k)
              ..lineTo(r.left + b * k / 7, r.top - 8.0 * (k + 1));
          }
          g.lineTo(r.right - b * 2 / 7, r.top - 24);
          for (var k = 2; k >= 0; k--) {
            g
              ..lineTo(r.right - b * k / 7, r.top - 8.0 * (k + 1))
              ..lineTo(r.right - b * k / 7, r.top - 8.0 * k);
          }
          c.drawPath(g..close(), Paint()..color = farbe);
        case 'giebel_holz' || 'speicher':
          c.drawPath(Path()..addPolygon([r.topLeft.translate(0, 1), Offset(r.center.dx, r.top - b * 0.55), r.topRight.translate(0, 1)], true), Paint()..color = farbe);
        case 'giebel_glatt':
          c.drawPath(Path()..addPolygon([r.topLeft.translate(-3, 1), r.topLeft.translate(7, -15), r.topRight.translate(-7, -15), r.topRight.translate(3, 1)], true), Paint()..color = dach);
          c.drawRect(Rect.fromLTWH(r.left + b * 0.66, r.top - 24, 6, 14), Paint()..color = dach);
        default:
          c.drawRect(Rect.fromLTWH(r.left - 2, r.top - 4, b + 4, 5), Paint()..color = dach);
      }
      if (!hinten) t.fenster(c, r.deflate(6), w, spalten: math.max(2, b ~/ 17), zeilen: math.max(1, h ~/ 22));
      x += b;
    }
  }

  void _vorn(Canvas c, _Tag t, math.Random w) {
    final nass = bild.any(_wasser.contains), r = Rect.fromLTRB(-10, _boden + 14, 1010, 560);
    if (!nass) {
      c.drawRect(r, Paint()..color = Color.lerp(const Color(0xFF1B2A35), const Color(0xFF7E9A62), t.licht)!);
      for (var i = 0; i < 17; i++) {
        final p = Offset(i * 62 + w.nextDouble() * 30, _boden + 18 + w.nextDouble() * 12), g = 13 + w.nextDouble() * 11;
        c
          ..drawRect(Rect.fromCenter(center: p, width: 3, height: 16), Paint()..color = t.wand(const Color(0xFF4A3322)))
          ..drawOval(Rect.fromCenter(center: p.translate(0, -g), width: g * 1.7, height: g * 1.9), Paint()..color = t.wand(const Color(0xFF55804A)));
      }
      return;
    }
    final tief = Color.lerp(const Color(0xFF0D1C38), const Color(0xFF3F8496), t.licht)!, hell = Color.lerp(const Color(0xFF2C4070), const Color(0xFFA9D3CE), t.licht)!;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, [Color.lerp(hell, const Color(0xFFFFB070), t.glut * 0.6)!, tief]));
    c.drawRect(Rect.fromLTWH(-10, _boden + 12, 1020, 5), Paint()..color = t.wand(const Color(0xFF6B6258)));
    for (var i = 0; i < 46; i++) {
      final y = _boden + 24 + w.nextDouble() * 70, b = 14 + w.nextDouble() * 46;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w.nextDouble() * 1000, y, b, 2), const Radius.circular(1)), Paint()..color = (t.licht < 0.4 ? const Color(0xFFFFD27A) : const Color(0xFFFFFFFF)).withValues(alpha: 0.12 + w.nextDouble() * 0.22));
    }
    if (bild.contains('meer') || bild.contains('see')) {
      for (final x in [330.0, 800.0]) {
        final y = _boden + 36, segel = t.wand(const Color(0xFFF6EFDD));
        c
          ..drawPath(Path()..addPolygon([Offset(x, y), Offset(x, y - 34), Offset(x + 20, y - 4)], true), Paint()..color = segel)
          ..drawPath(Path()..addPolygon([Offset(x - 3, y - 2), Offset(x - 3, y - 26), Offset(x - 14, y - 2)], true), Paint()..color = segel)
          ..drawPath(Path()..addPolygon([Offset(x - 18, y + 1), Offset(x + 22, y + 1), Offset(x + 14, y + 9), Offset(x - 10, y + 9)], true), Paint()..color = t.wand(const Color(0xFF7A3B2A)));
      }
    }
  }

  void _palme(Canvas c, _Tag t, double x, double y, double g) {
    c
      ..save()
      ..translate(x, y)
      ..scale(g);
    c.drawPath(Path()..moveTo(-4, 0)..quadraticBezierTo(4, -50, 1, -104)..lineTo(7, -104)..quadraticBezierTo(11, -50, 5, 0)..close(), Paint()..color = t.wand(const Color(0xFF6B4A2E)));
    final wedel = Paint()..color = t.wand(const Color(0xFF3F7A48));
    for (final (dx, dy) in const [(-52.0, -6.0), (-40.0, -34.0), (-8.0, -48.0), (32.0, -40.0), (54.0, -10.0), (46.0, 18.0), (-44.0, 18.0)]) {
      c.drawPath(Path()..moveTo(4, -104)..quadraticBezierTo(4 + dx * 0.5, -104 + dy - 20, 4 + dx, -104 + dy + 6)..quadraticBezierTo(4 + dx * 0.5, -104 + dy, 4, -98)..close(), wedel);
    }
    c.restore();
  }

  void _pinie(Canvas c, _Tag t, double x, double y, double g) {
    c
      ..save()
      ..translate(x, y)
      ..scale(g)
      ..drawPath(Path()..moveTo(-4, 0)..lineTo(-2, -86)..lineTo(3, -86)..lineTo(5, 0)..close(), Paint()..color = t.wand(const Color(0xFF6B4630)))
      ..drawOval(const Rect.fromLTRB(-46, -116, 48, -78), Paint()..color = t.wand(const Color(0xFF2F5F3C)))
      ..drawOval(const Rect.fromLTRB(-30, -126, 26, -92), Paint()..color = t.wand(const Color(0xFF3F7348)))
      ..restore();
  }

  /// Der Viadukt ganz vorn und der Nachtzug darauf. Immer dunkel, wie eine Kulisse vor der Kulisse.
  void _viadukt(Canvas c, _Tag t) {
    final stein = Color.lerp(const Color(0xFF070B1A), const Color(0xFF2A2740), t.licht)!, p = Path()..fillType = PathFillType.evenOdd..addRect(const Rect.fromLTRB(-10, 496, 1010, 570));
    for (var x = -30.0; x < 1010; x += 86) {
      p.addPath(Path()..moveTo(x, 570)..lineTo(x, 540)..arcToPoint(Offset(x + 66, 540), radius: const Radius.circular(33))..lineTo(x + 66, 570)..close(), Offset.zero);
    }
    c
      ..drawPath(p, Paint()..color = stein)
      ..drawRect(const Rect.fromLTRB(-10, 491, 1010, 497), Paint()..color = Color.lerp(stein, const Color(0xFFFFFFFF), 0.12)!);
    if (!zug) return;
    final wagen = Paint()..color = Color.lerp(const Color(0xFF101A3A), const Color(0xFF1E3768), t.licht)!, gold = Paint()..color = const Color(0xFFD9A441), licht = Paint()..color = const Color(0xFFFFD98A), rad = Paint()..color = const Color(0xFF05070F);
    for (var i = 0; i < 4; i++) {
      final x = -34.0 + i * 172;
      c
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 446, 164, 39), const Radius.circular(5)), wagen)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 3, 440, 158, 9), const Radius.circular(5)), Paint()..color = const Color(0xFF0B1024))
        ..drawRect(Rect.fromLTWH(x + 4, 473, 156, 2), gold);
      for (var k = 0; k < 7; k++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 12 + k * 21, 454, 14, 14), const Radius.circular(2)), licht);
      }
      for (final r in const [20.0, 38.0, 124.0, 142.0]) {
        c.drawCircle(Offset(x + r, 487), 6.5, rad);
      }
    }
    // Die Lokomotive
    final eisen = Paint()..color = const Color(0xFF0B0E1C);
    c
      ..drawRect(const Rect.fromLTWH(656, 440, 44, 45), eisen)
      ..drawRect(const Rect.fromLTWH(650, 435, 54, 7), eisen)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(696, 453, 110, 28), const Radius.circular(12)), eisen)
      ..drawPath(Path()..addPolygon(const [Offset(776, 454), Offset(772, 430), Offset(796, 430), Offset(792, 454)], true), eisen)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(734, 442, 18, 14), const Radius.circular(7)), gold)
      ..drawRect(const Rect.fromLTWH(666, 449, 18, 14), licht)
      ..drawPath(Path()..addPolygon(const [Offset(806, 474), Offset(822, 490), Offset(790, 490)], true), eisen);
    for (final x in const [716.0, 746.0, 776.0]) {
      c
        ..drawCircle(Offset(x, 484), 11, rad)
        ..drawCircle(Offset(x, 484), 8, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFFB4322A));
    }
    c
      ..drawCircle(const Offset(808, 462), 4.5, licht)
      ..drawPath(Path()..addPolygon(const [Offset(809, 460), Offset(1000, 438), Offset(1000, 500), Offset(809, 465)], true), Paint()..shader = ui.Gradient.linear(const Offset(809, 462), const Offset(985, 462), [const Color(0xFFFFE9A8).withValues(alpha: 0.42 * (1 - t.licht * 0.8)), const Color(0x00FFE9A8)]));
    final dampf = Paint()..color = Color.lerp(const Color(0x553F4A78), const Color(0xAAFFFFFF), 0.25 + t.licht * 0.6)!;
    for (final (x, y, r) in const [(782.0, 418.0, 11.0), (764.0, 404.0, 16.0), (736.0, 392.0, 21.0), (700.0, 382.0, 25.0), (656.0, 377.0, 26.0), (610.0, 376.0, 22.0)]) {
      c.drawCircle(Offset(x, y), r, dampf);
    }
  }

  void _regen(Canvas c, _Tag t, math.Random w) {
    final p = Paint()..strokeWidth = 1.4..color = const Color(0xFFD8E6F2).withValues(alpha: 0.32);
    for (var i = 0; i < 150; i++) {
      final a = Offset(w.nextDouble() * 1060, w.nextDouble() * 560);
      c.drawLine(a, a + const Offset(-6, 20), p);
    }
  }

  @override
  bool shouldRepaint(Stadtbild alt) => alt.stadt != stadt || alt.zeit != zeit || alt.zug != zug;
}

/// Wie die Tageszeit alles färbt.
class _Tag {
  const _Tag(this.licht, this.glut, {this.strahler = false});
  final double licht, glut;

  /// Wahrzeichen werden nachts von unten angeleuchtet.
  final bool strahler;

  /// Eine Wandfarbe bei diesem Licht. [tiefe]: wie weit sie im Dunst verschwindet.
  Color wand(Color f, {double tiefe = 0}) {
    final nacht = strahler ? Color.lerp(Color.lerp(f, const Color(0xFF1A2148), 0.4), const Color(0xFFFFC069), 0.2)! : Color.lerp(f, const Color(0xFF1A2148), 0.74)!, tag = Color.lerp(f, const Color(0xFFFFA060), glut * 0.28)!;
    return Color.lerp(Color.lerp(nacht, tag, licht), Color.lerp(const Color(0xFF2A3262), const Color(0xFFCBD8D2), licht), tiefe)!;
  }

  void fenster(Canvas c, Rect r, math.Random w, {required int spalten, required int zeilen, double anteil = 0.55}) {
    final b = r.width / spalten, h = r.height / zeilen;
    for (var x = 0; x < spalten; x++) {
      for (var y = 0; y < zeilen; y++) {
        final an = licht < 0.5 && w.nextDouble() < anteil;
        c.drawRect(
          Rect.fromCenter(center: Offset(r.left + (x + 0.5) * b, r.top + (y + 0.5) * h), width: math.min(8, b * 0.5), height: math.min(11, h * 0.62)),
          Paint()..color = an ? const Color(0xFFFFD27A) : Color.lerp(const Color(0xFF111735), const Color(0xFF6A7F8C), licht)!.withValues(alpha: 0.8),
        );
      }
    }
  }
}

/// Die Wahrzeichen. Null, null steht in der Mitte unten am Boden, und alles ist höchstens dreihundert hoch.
class _Bau {
  _Bau(this.c, this.t, this.w);
  final Canvas c;
  final _Tag t;
  final math.Random w;

  static const _sand = Color(0xFFE3C48E), _stein = Color(0xFFB9AE9C), _dach = Color(0xFF9A4A34), _gruen = Color(0xFF5E9C86), _gold = Color(0xFFE2B13C), _weiss = Color(0xFFF3EDDD), _ziegel = Color(0xFFA9553B), _eisen = Color(0xFF4A5566);

  Paint _p(Color f) => Paint()..color = t.wand(f);
  void _kasten(double x, double unten, double b, double h, Color f) => c.drawRect(Rect.fromLTWH(x - b / 2, unten - h, b, h), _p(f));
  void _eck(List<Offset> p, Color f) => c.drawPath(Path()..addPolygon(p, true), _p(f));
  void _spitze(double x, double unten, double b, double h, Color f) => _eck([Offset(x - b / 2, unten), Offset(x, unten - h), Offset(x + b / 2, unten)], f);
  void _halb(double x, double unten, double b, double h, Color f) => c.drawPath(Path()..moveTo(x - b / 2, unten)..cubicTo(x - b / 2, unten - h * 1.3, x + b / 2, unten - h * 1.3, x + b / 2, unten)..close(), _p(f));
  void _licht(double x, double y, double b, double h, {int s = 1, int z = 1}) => t.fenster(c, Rect.fromLTWH(x - b / 2, y - h, b, h), w, spalten: s, zeilen: z, anteil: 0.8);

  /// Schatten auf der rechten Seite, damit Türme rund wirken.
  void _schatten(double x, double unten, double b, double h) => c.drawRect(Rect.fromLTWH(x + b * 0.12, unten - h, b * 0.38, h), Paint()..color = const Color(0x22000020));
  void _bogen(double x, double unten, double b, double h) => c.drawPath(
    Path()..moveTo(x - b / 2, unten)..lineTo(x - b / 2, unten - h + b / 2)..arcToPoint(Offset(x + b / 2, unten - h + b / 2), radius: Radius.circular(b / 2))..lineTo(x + b / 2, unten)..close(),
    Paint()..color = t.licht < 0.5 ? const Color(0xFFE9B458) : const Color(0x88443A3A),
  );
  void _uhr(double x, double y, double r) {
    c
      ..drawCircle(Offset(x, y), r, Paint()..color = t.licht < 0.5 ? const Color(0xFFFFE6A6) : t.wand(_weiss))
      ..drawCircle(Offset(x, y), r, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.16..color = t.wand(_gold))
      ..drawLine(Offset(x, y), Offset(x, y - r * 0.7), Paint()..strokeWidth = r * 0.13..color = const Color(0xFF1A1420))
      ..drawLine(Offset(x, y), Offset(x + r * 0.45, y + r * 0.2), Paint()..strokeWidth = r * 0.16..color = const Color(0xFF1A1420));
  }

  void _turm(double x, double b, double h, Color wand, {int fenster = 3}) {
    _kasten(x, 0, b, h, wand);
    _schatten(x, 0, b, h);
    _licht(x, -h * 0.12, b * 0.5, h * 0.7, z: fenster);
  }

  void _baluster(double x, double unten, double b, double h, Color f, int n) {
    for (var i = 0; i < n; i++) {
      _kasten(x - b / 2 + b * (i + 0.5) / n, unten, b / n * 0.42, h, f);
    }
  }

  /// Eine Brücke über die ganze Breite des Platzes, auf Bögen.
  void _bruecke(double b, double h, int boegen, Color f) {
    final p = Path()..fillType = PathFillType.evenOdd..addRect(Rect.fromLTWH(-b / 2, -h, b, h + 24));
    final weite = b / boegen;
    for (var i = 0; i < boegen; i++) {
      final x = -b / 2 + weite * i + weite * 0.1, r = weite * 0.4;
      p.addPath(Path()..moveTo(x, 26)..lineTo(x, -h * 0.2)..arcToPoint(Offset(x + r * 2, -h * 0.2), radius: Radius.elliptical(r, math.min(r, h * 0.62)))..lineTo(x + r * 2, 26)..close(), Offset.zero);
    }
    c.drawPath(p, _p(f));
    c.drawRect(Rect.fromLTWH(-b / 2, -h - 4, b, 5), _p(Color.lerp(f, _weiss, 0.3)!));
  }

  void male(String was) {
    switch (was) {
      case 'spitzturm':
        _turm(0, 44, 150, _stein, fenster: 4);
        _spitze(0, -150, 52, 110, _dach);
        c.drawRect(const Rect.fromLTWH(-1, -276, 2, 18), _p(_gold));
        _kasten(-58, 0, 74, 78, _stein);
        _eck(const [Offset(-98, -78), Offset(-80, -112), Offset(-32, -112), Offset(-22, -78)], _dach);
        _licht(-60, -14, 60, 50, s: 4);
      case 'glockenturm':
        _turm(0, 46, 178, _sand, fenster: 4);
        _kasten(0, -178, 56, 6, _stein);
        _kasten(0, -184, 38, 40, _sand);
        _bogen(0, -188, 18, 30);
        _halb(0, -224, 38, 24, _dach);
        _spitze(0, -246, 5, 26, _gold);
        _kasten(64, 0, 84, 70, _sand);
        _halb(64, -70, 60, 34, _dach);
        _licht(64, -12, 70, 46, s: 4);
      case 'campanile':
        _turm(0, 48, 196, _ziegel, fenster: 5);
        _kasten(0, -196, 58, 8, _weiss);
        _kasten(0, -204, 46, 34, _weiss);
        for (final x in const [-13.0, 0.0, 13.0]) {
          _bogen(x, -206, 9, 26);
        }
        _spitze(0, -238, 46, 58, _gruen);
        _spitze(0, -292, 6, 16, _gold);
      case 'uhrturm':
        _turm(0, 48, 176, _sand, fenster: 5);
        _kasten(0, -176, 58, 52, _sand);
        _uhr(0, -202, 21);
        _eck(const [Offset(-32, -228), Offset(-20, -256), Offset(20, -256), Offset(32, -228)], _eisen);
        _spitze(0, -256, 36, 46, _eisen);
        _kasten(-92, 0, 134, 62, _sand);
        for (var i = 0; i < 7; i++) {
          _spitze(-152 + i * 20, -62, 9, 18, _sand);
        }
        _licht(-92, -8, 124, 46, s: 9, z: 2);
      case 'kronturm':
        _kasten(-70, 0, 170, 82, _ziegel);
        for (var i = 0; i < 6; i++) {
          _bogen(-142 + i * 24, 0, 15, 34);
        }
        _licht(-70, -42, 150, 28, s: 9);
        _turm(46, 58, 198, _ziegel, fenster: 5);
        _kasten(46, -198, 48, 26, _gruen);
        _spitze(46, -224, 40, 30, _gruen);
        for (final x in const [32.0, 46.0, 60.0]) {
          c.drawCircle(Offset(x, x == 46 ? -266 : -258), 5.5, _p(_gold));
        }
      case 'drehturm':
        _kasten(0, 0, 176, 62, _ziegel);
        for (final x in const [-60.0, -20.0, 60.0]) {
          _spitze(x, -62, 34, 34, _gruen);
        }
        _licht(0, -8, 160, 44, s: 11, z: 2);
        _kasten(18, -62, 40, 44, _ziegel);
        // Vier Drachenschwänze, umeinander gedreht.
        for (var i = 0; i < 9; i++) {
          final b = 32 - i * 3.0, y = -106 - i * 17.0;
          _eck([Offset(18 - b / 2, y), Offset(18 + b / 2, y - 9), Offset(18 + b / 2 - 2, y - 20), Offset(18 - b / 2 + 2, y - 11)], i.isEven ? _gruen : const Color(0xFF417A67));
        }
        _spitze(18, -258, 5, 26, _gold);
      case 'schlossturm':
        _kasten(0, 0, 210, 78, const Color(0xFFC1573E));
        _eck(const [Offset(-108, -78), Offset(-96, -98), Offset(96, -98), Offset(108, -78)], _gruen);
        _licht(0, -8, 194, 62, s: 12, z: 2);
        _turm(0, 42, 150, const Color(0xFFC1573E));
        _uhr(0, -132, 13);
        _halb(0, -150, 40, 26, _gruen);
        _kasten(0, -170, 14, 20, _gruen);
        _spitze(0, -190, 12, 52, _gruen);
      case 'doppelspitze':
        _kasten(30, 0, 150, 86, _stein);
        _eck(const [Offset(-46, -86), Offset(-46, -120), Offset(92, -120), Offset(106, -86)], _eisen);
        for (final x in const [-38.0, 14.0]) {
          _turm(x, 42, 168, _stein, fenster: 5);
          _spitze(x, -168, 44, 124, _eisen);
          for (final k in const [-19.0, 19.0]) {
            _spitze(x + k, -150, 7, 34, _stein);
          }
        }
        _bogen(-12, 0, 22, 54);
        for (var i = 0; i < 4; i++) {
          _spitze(48 + i * 16, 0, 7, 104, _stein);
        }
      case 'doppelkuppel':
        _kasten(0, 0, 120, 86, _ziegel);
        _eck(const [Offset(-62, -86), Offset(0, -132), Offset(62, -86)], _dach);
        for (final x in const [-34.0, 34.0]) {
          _turm(x, 40, 182, _ziegel, fenster: 5);
          _uhr(x, -160, 11);
          _halb(x, -182, 42, 34, _gruen);
          _spitze(x, -212, 6, 20, _gold);
        }
      case 'doppelturm':
        _kasten(0, 0, 90, 80, _stein);
        for (final x in const [-28.0, 28.0]) {
          _turm(x, 36, 150, _stein, fenster: 4);
          _kasten(x, -150, 26, 24, _stein);
          _halb(x, -174, 28, 26, _eisen);
          _spitze(x, -196, 5, 22, _gold);
        }
        _turm(110, 34, 118, _weiss, fenster: 2);
        _uhr(110, -92, 16);
        _spitze(110, -118, 36, 96, _gruen);
      case 'leuchtturm':
        _eck(const [Offset(-22, 0), Offset(-14, -176), Offset(14, -176), Offset(22, 0)], _weiss);
        for (final y in const [-34.0, -92.0, -150.0]) {
          _kasten(0, y + 26, 40 + y * 0.075, 22, const Color(0xFFC2452F));
        }
        _kasten(0, -176, 40, 5, _eisen);
        c.drawRect(const Rect.fromLTWH(-11, -202, 22, 22), Paint()..color = const Color(0xFFFFE6A0));
        _halb(0, -202, 28, 16, _eisen);
        if (t.licht < 0.7) {
          final schein = Paint()..color = const Color(0xFFFFE6A0).withValues(alpha: 0.2 * (1 - t.licht));
          c
            ..drawPath(Path()..addPolygon(const [Offset(0, -191), Offset(-420, -250), Offset(-420, -176)], true), schein)
            ..drawPath(Path()..addPolygon(const [Offset(0, -191), Offset(420, -232), Offset(420, -158)], true), schein);
        }
      case 'eisenturm':
        final p = Path()..fillType = PathFillType.evenOdd;
        p
          ..moveTo(-78, 0)
          ..quadraticBezierTo(-22, -84, -9, -292)
          ..lineTo(9, -292)
          ..quadraticBezierTo(22, -84, 78, 0)
          ..lineTo(50, 0)
          ..quadraticBezierTo(0, -92, -50, 0)
          ..close();
        c.drawPath(p, _p(const Color(0xFF7A5A44)));
        for (final (y, b) in const [(-74.0, 86.0), (-140.0, 46.0), (-276.0, 26.0)]) {
          _kasten(0, y, b, 8, const Color(0xFF5E4334));
        }
        final gitter = Paint()..strokeWidth = 1.3..color = t.licht < 0.5 ? const Color(0x88FFD27A) : const Color(0x55FFF2D8);
        for (var i = 0; i < 12; i++) {
          final y = -88 - i * 16.0, b = 33 - i * 2.2;
          c
            ..drawLine(Offset(-b, y), Offset(b * 0.94, y - 16), gitter)
            ..drawLine(Offset(b, y), Offset(-b * 0.94, y - 16), gitter);
        }
        _spitze(0, -290, 5, 22, const Color(0xFF5E4334));
      case 'rundturm_weiss':
        c.drawRRect(RRect.fromRectAndCorners(const Rect.fromLTWH(-48, -146, 96, 146), topLeft: const Radius.circular(3), topRight: const Radius.circular(3)), _p(_weiss));
        _schatten(0, 0, 96, 146);
        _licht(0, -20, 60, 110, s: 3, z: 4);
        for (var i = 0; i < 7; i++) {
          _kasten(-45 + i * 15, -146, 9, 11, _weiss);
        }
        _kasten(0, -146, 38, 34, _weiss);
        for (var i = 0; i < 3; i++) {
          _kasten(-14 + i * 14, -180, 8, 9, _weiss);
        }
      case 'tuermchen':
        for (final (x, h) in const [(-60.0, 176.0), (-24.0, 222.0), (18.0, 244.0), (56.0, 190.0)]) {
          c.drawPath(Path()..moveTo(x - 20, 0)..cubicTo(x - 19, -h * 0.6, x - 9, -h * 0.9, x, -h)..cubicTo(x + 9, -h * 0.9, x + 19, -h * 0.6, x + 20, 0)..close(), _p(const Color(0xFFC79A6A)));
          for (var i = 0; i < 6; i++) {
            c.drawOval(Rect.fromCenter(center: Offset(x, -h * (0.24 + i * 0.1)), width: 13 - i * 1.6, height: 8), Paint()..color = t.licht < 0.5 ? const Color(0xFFE9B458) : const Color(0x77503828));
          }
          c.drawCircle(Offset(x, -h - 3), 5, _p(_gold));
        }
        _kasten(0, 0, 176, 56, const Color(0xFFC79A6A));
        for (final x in const [-50.0, 0.0, 50.0]) {
          _bogen(x, 0, 26, 46);
        }
        // Der Kran gehört dazu, seit es die Kirche gibt.
        c
          ..drawRect(const Rect.fromLTWH(92, -232, 5, 232), _p(_eisen))
          ..drawRect(const Rect.fromLTWH(8, -236, 130, 5), _p(_eisen));
      case 'stadtmauer':
        _kasten(0, 0, 300, 46, _stein);
        for (var i = 0; i < 19; i++) {
          _kasten(-144 + i * 16, -46, 9, 8, _stein);
        }
        for (final (x, h, b) in const [(-118.0, 86.0, 46.0), (-34.0, 124.0, 54.0), (52.0, 96.0, 44.0), (126.0, 74.0, 40.0)]) {
          _turm(x, b, h, _stein, fenster: 2);
          _spitze(x, -h, b + 12, b * 1.25, const Color(0xFFB5452F));
        }
      case 'kuppel':
        _kasten(0, 0, 176, 74, _weiss);
        _baluster(0, 0, 172, 58, _stein, 9);
        _kasten(0, -74, 92, 34, _weiss);
        _licht(0, -78, 84, 24, s: 7);
        _halb(0, -108, 94, 68, _gruen);
        _kasten(0, -170, 14, 18, _weiss);
        _spitze(0, -188, 8, 26, _gold);
      case 'domkuppel':
        _kasten(20, 0, 200, 76, _weiss);
        _eck(const [Offset(-84, -76), Offset(-76, -98), Offset(116, -98), Offset(124, -76)], _dach);
        _kasten(0, -76, 112, 34, _weiss);
        _halb(0, -110, 124, 106, const Color(0xFFB5502F));
        final rippe = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = t.wand(_weiss);
        for (final k in const [-0.62, -0.22, 0.22, 0.62]) {
          c.drawPath(Path()..moveTo(62 * k, -110)..quadraticBezierTo(60 * k, -188, 4 * k, -208), rippe);
        }
        _kasten(0, -204, 16, 22, _weiss);
        _spitze(0, -226, 14, 22, _gold);
        _turm(-92, 32, 172, _weiss, fenster: 5);
        _kasten(-92, -172, 38, 5, _dach);
        _licht(20, -12, 180, 52, s: 10, z: 2);
      case 'kuppel_rot':
        _kasten(0, 0, 170, 74, _sand);
        for (final x in const [-58.0, 0.0, 58.0]) {
          _bogen(x, 0, 24, 48);
          _halb(x, -74, 52, 34, const Color(0xFFC03A2B));
        }
        _turm(98, 34, 118, _sand, fenster: 3);
        _halb(98, -118, 34, 24, const Color(0xFFC03A2B));
      case 'zwiebelkuppel':
        _kasten(0, 0, 200, 70, _weiss);
        for (final (x, unten, b, h) in const [(-74.0, -70.0, 46.0, 30.0), (74.0, -70.0, 46.0, 30.0), (0.0, -112.0, 88.0, 58.0)]) {
          _kasten(x, unten + (x == 0 ? 44 : 0), b, x == 0 ? 46 : 2, _weiss);
          _halb(x, unten, b, h, _gold);
          _spitze(x, unten - h * 0.9, b * 0.2, h * 0.5, _gold);
        }
        _turm(116, 40, 128, _weiss, fenster: 3);
        _halb(116, -128, 42, 30, _gold);
        for (final x in const [-68.0, -23.0, 23.0, 68.0]) {
          _bogen(x, 0, 22, 44);
        }
      case 'kuppel_minarett':
        _kasten(0, 0, 210, 62, _stein);
        for (final x in const [-72.0, 72.0]) {
          _halb(x, -62, 68, 34, _eisen);
        }
        _kasten(0, -62, 116, 30, _stein);
        _licht(0, -64, 106, 22, s: 9);
        _halb(0, -92, 122, 64, _eisen);
        _spitze(0, -150, 5, 24, _gold);
        for (final x in const [-138.0, -112.0, 112.0, 138.0]) {
          _kasten(x, 0, 10, x.abs() > 120 ? 190 : 170, _weiss);
          _kasten(x, x.abs() > 120 ? -140 : -122, 18, 6, _stein);
          _spitze(x, x.abs() > 120 ? -190 : -170, 12, 42, _eisen);
        }
        for (final x in const [-60.0, -20.0, 20.0, 60.0]) {
          _bogen(x, 0, 22, 40);
        }
      case 'rundbau':
        for (var i = 0; i < 3; i++) {
          final y = -i * 40.0, b = 236 - i * 4.0;
          _kasten(0, y, b, 40, i.isEven ? _sand : const Color(0xFFD8B47C));
          for (var k = 0; k < 9; k++) {
            _bogen(-b / 2 + b * (k + 0.5) / 9, y - 3, 15, 30);
          }
        }
        _eck(const [Offset(-114, -120), Offset(-114, -158), Offset(10, -158), Offset(58, -120)], _sand);
        _licht(-54, -126, 100, 22, s: 6);
      case 'torbogen' || 'triumphbogen':
        final p = Path()..fillType = PathFillType.evenOdd..addRect(const Rect.fromLTWH(-70, -148, 140, 148));
        for (final (x, b, h) in const [(0.0, 46.0, 98.0), (-50.0, 18.0, 56.0), (50.0, 18.0, 56.0)]) {
          p.addPath(Path()..moveTo(x - b / 2, 0)..lineTo(x - b / 2, -h + b / 2)..arcToPoint(Offset(x + b / 2, -h + b / 2), radius: Radius.circular(b / 2))..lineTo(x + b / 2, 0)..close(), Offset.zero);
        }
        c.drawPath(p, _p(_sand));
        _kasten(0, -112, 150, 7, _weiss);
        _kasten(0, -148, 154, 7, _weiss);
        _baluster(0, -4, 130, 100, _weiss, 4);
      case 'tor':
        for (var i = 0; i < 6; i++) {
          _kasten(-80 + i * 32, 0, 15, 112, _sand);
        }
        _kasten(0, -112, 190, 16, _sand);
        _kasten(0, -128, 150, 18, _weiss);
        for (var i = 0; i < 4; i++) {
          final x = -21 + i * 13.0;
          c.drawPath(Path()..addPolygon([Offset(x, -146), Offset(x + 2, -166), Offset(x + 9, -176), Offset(x + 13, -170), Offset(x + 9, -164), Offset(x + 10, -146)], true), _p(_gruen));
        }
        _kasten(-26, -146, 14, 34, _gruen);
      case 'burgfels':
        _eck(const [Offset(-190, 6), Offset(-128, -70), Offset(-96, -118), Offset(-20, -132), Offset(66, -126), Offset(104, -80), Offset(170, 6)], const Color(0xFF5B5A56));
        _eck(const [Offset(-20, -132), Offset(66, -126), Offset(104, -80), Offset(170, 6), Offset(20, 6)], const Color(0xFF4A4A48));
        _kasten(-8, -124, 146, 40, _stein);
        for (var i = 0; i < 9; i++) {
          _kasten(-74 + i * 16.5, -164, 9, 8, _stein);
        }
        _turm2(-52, -124, 40, 74, _stein);
        _turm2(34, -124, 52, 62, _stein);
        _licht(-8, -132, 130, 24, s: 9);
      case 'burg':
        _eck(const [Offset(-170, 6), Offset(-110, -66), Offset(110, -66), Offset(170, 6)], const Color(0xFF5E7A56));
        _kasten(0, -60, 230, 48, _sand);
        _eck(const [Offset(-118, -108), Offset(-108, -126), Offset(108, -126), Offset(118, -108)], _dach);
        _licht(0, -68, 214, 34, s: 15, z: 2);
        for (final (x, h) in const [(-34.0, 118.0), (-10.0, 104.0), (30.0, 134.0)]) {
          _kasten(x, -108, 19, h * 0.42, _stein);
          _spitze(x, -108 - h * 0.42, 22, h * 0.58, _eisen);
        }
      case 'windmuehle':
        _eck(const [Offset(-34, 0), Offset(-20, -108), Offset(20, -108), Offset(34, 0)], const Color(0xFF7A5238));
        _kasten(0, -40, 84, 5, _eisen);
        _halb(0, -106, 46, 28, _dach);
        _licht(0, -54, 20, 40, z: 2);
        final fluegel = Paint()..strokeWidth = 4..color = t.wand(_weiss);
        for (var i = 0; i < 4; i++) {
          final a = 0.5 + i * math.pi / 2, r = Offset(math.cos(a), math.sin(a)), q = Offset(-r.dy, r.dx);
          c.drawLine(const Offset(0, -116), const Offset(0, -116) + r * 92, fluegel);
          c.drawPath(Path()..addPolygon([const Offset(0, -116) + r * 24, const Offset(0, -116) + r * 90, const Offset(0, -116) + r * 90 + q * 17, const Offset(0, -116) + r * 24 + q * 17], true), Paint()..color = t.wand(_weiss).withValues(alpha: 0.72));
        }
      case 'kran':
        _kasten(-52, 0, 44, 116, _ziegel);
        _kasten(52, 0, 44, 116, _ziegel);
        _licht(-52, -20, 30, 80, s: 2, z: 3);
        _licht(52, -20, 30, 80, s: 2, z: 3);
        _spitze(-52, -116, 50, 30, _dach);
        _spitze(52, -116, 50, 30, _dach);
        _eck(const [Offset(-36, -44), Offset(-36, -184), Offset(0, -226), Offset(36, -184), Offset(36, -44)], const Color(0xFF4C3324));
        _eck(const [Offset(-36, -120), Offset(-74, -176), Offset(-60, -200), Offset(-30, -186), Offset(-30, -120)], const Color(0xFF3C281C));
        c.drawRect(const Rect.fromLTWH(-68, -178, 2, 96), _p(_eisen));
      case 'speicher':
        break;
      case 'kirche_holz':
        for (final (unten, b, h) in const [(0.0, 128.0, 56.0), (-56.0, 92.0, 46.0), (-102.0, 58.0, 40.0), (-142.0, 28.0, 30.0)]) {
          _kasten(0, unten, b * 0.66, h * 0.6, const Color(0xFF5B3A26));
          _eck([Offset(-b / 2, unten - h * 0.42), Offset(-b * 0.2, unten - h), Offset(b * 0.2, unten - h), Offset(b / 2, unten - h * 0.42)], const Color(0xFF3E281C));
        }
        _spitze(0, -168, 22, 66, const Color(0xFF3E281C));
        _bogen(0, 0, 16, 28);
      case 'steinriesen':
        _kasten(0, 0, 250, 92, const Color(0xFFC59A80));
        c.drawPath(Path()..moveTo(-62, 0)..lineTo(-62, -52)..arcToPoint(const Offset(62, -52), radius: const Radius.circular(62))..lineTo(62, 0)..close(), Paint()..color = t.licht < 0.5 ? const Color(0xFFE9B458) : const Color(0xFF6E7F86));
        _turm(142, 46, 214, const Color(0xFFC59A80), fenster: 4);
        _uhr(142, -186, 15);
        _halb(142, -214, 48, 26, _gruen);
        for (final x in const [-104.0, -76.0, 76.0, 104.0]) {
          _kasten(x, 0, 20, 62, const Color(0xFF9A715C));
          c
            ..drawCircle(Offset(x, -72), 10, _p(const Color(0xFF9A715C)))
            ..drawCircle(Offset(x, -38), 9, Paint()..color = t.licht < 0.6 ? const Color(0xFFFFEAB0) : const Color(0xFFF6EFDD));
        }
      case 'tuchhallen':
        _kasten(0, 0, 230, 62, _sand);
        for (var i = 0; i < 9; i++) {
          _bogen(-102 + i * 25.5, 0, 17, 40);
          _spitze(-102 + i * 25.5, -62, 18, 22, _sand);
        }
        _eck(const [Offset(-104, -66), Offset(-88, -96), Offset(88, -96), Offset(104, -66)], _dach);
      case 'riesenrad':
        final rad = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = t.wand(_eisen);
        const m = Offset(0, -152);
        c
          ..drawCircle(m, 126, rad)
          ..drawCircle(m, 112, rad..strokeWidth = 2)
          ..drawPath(Path()..moveTo(-66, 0)..lineTo(0, -152)..lineTo(66, 0), rad..strokeWidth = 6);
        for (var i = 0; i < 15; i++) {
          final a = i * math.pi * 2 / 15, p = m + Offset(math.cos(a), math.sin(a)) * 126;
          c
            ..drawLine(m, p, rad..strokeWidth = 1.2)
            ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p.translate(0, 9), width: 27, height: 18), const Radius.circular(3)), _p(const Color(0xFFC2392B)))
            ..drawRect(Rect.fromCenter(center: p.translate(0, 8), width: 19, height: 7), Paint()..color = t.licht < 0.6 ? const Color(0xFFFFD98A) : const Color(0xFFDDE8EA));
        }
      case 'tempel':
        _eck(const [Offset(-230, 8), Offset(-150, -74), Offset(-110, -104), Offset(124, -104), Offset(160, -70), Offset(240, 8)], const Color(0xFFA08E6C));
        _eck(const [Offset(20, -104), Offset(124, -104), Offset(160, -70), Offset(240, 8), Offset(60, 8)], const Color(0xFF8B7A5C));
        _kasten(0, -100, 196, 9, _weiss);
        _baluster(0, -109, 186, 62, _weiss, 9);
        _kasten(0, -171, 196, 11, _weiss);
        _spitze(0, -182, 200, 34, _weiss);
      case 'gondel':
        c.drawPath(Path()..moveTo(-96, 14)..quadraticBezierTo(-70, 40, 0, 40)..quadraticBezierTo(66, 40, 86, 6)..quadraticBezierTo(62, 26, 0, 27)..quadraticBezierTo(-60, 26, -96, 14)..close(), Paint()..color = const Color(0xFF12131D));
        _kasten(30, 26, 8, 44, const Color(0xFF26314F));
        c
          ..drawCircle(const Offset(30, -24), 7, _p(const Color(0xFFE8C2A4)))
          ..drawRect(const Rect.fromLTWH(18, -32, 24, 4), _p(_sand))
          ..drawLine(const Offset(14, -6), const Offset(74, 52), Paint()..strokeWidth = 3..color = t.wand(const Color(0xFF7A5238)));
      case 'bogenbruecke':
        final bogen = Paint()..style = PaintingStyle.stroke..strokeWidth = 7..color = t.wand(_eisen);
        c
          ..drawRect(const Rect.fromLTWH(-210, -128, 420, 8), _p(_eisen))
          ..drawRect(const Rect.fromLTWH(-190, -22, 380, 7), _p(_eisen))
          ..drawPath(Path()..moveTo(-176, 10)..quadraticBezierTo(0, -238, 176, 10), bogen)
          ..drawPath(Path()..moveTo(-150, 10)..quadraticBezierTo(0, -198, 150, 10), bogen..strokeWidth = 4);
        for (var i = 0; i < 13; i++) {
          final x = -156 + i * 26.0, y = 10.0 - (1 - math.pow(x / 176, 2)) * 124;
          c.drawLine(Offset(x, -124), Offset(x, math.max(-120.0, y.toDouble())), bogen..strokeWidth = 2.4);
        }
      case 'bruecke_tuerme':
        _kasten(0, 4, 330, 12, _eisen);
        for (final x in const [-62.0, 62.0]) {
          _turm(x, 38, 150, _sand, fenster: 4);
          _spitze(x, -150, 26, 46, _eisen);
          for (final k in const [-17.0, 17.0]) {
            _spitze(x + k, -144, 9, 34, _eisen);
          }
        }
        _kasten(0, -104, 92, 10, const Color(0xFF4F7F9C));
        final seil = Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = t.wand(const Color(0xFF4F7F9C));
        c
          ..drawPath(Path()..moveTo(-82, -104)..quadraticBezierTo(-120, -14, -166, -12), seil)
          ..drawPath(Path()..moveTo(82, -104)..quadraticBezierTo(120, -14, 166, -12), seil);
      case 'bruecke_bogen':
        final eisen = Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = t.wand(const Color(0xFF4E6E66));
        c.drawRect(const Rect.fromLTWH(-240, -16, 480, 9), _p(const Color(0xFF4E6E66)));
        for (final x in const [-160.0, 0.0, 160.0]) {
          c.drawPath(Path()..moveTo(x - 76, -14)..quadraticBezierTo(x, -112, x + 76, -14), eisen..strokeWidth = 6);
          for (var i = 1; i < 8; i++) {
            final dx = -76 + i * 19.0;
            c.drawLine(Offset(x + dx, -14), Offset(x + dx, -14 - (1 - math.pow(dx / 76, 2)) * 49), eisen..strokeWidth = 2.2);
          }
        }
      case 'bruecke_figuren':
        _bruecke(420, 52, 6, _sand);
        for (var i = 0; i < 11; i++) {
          final x = -190 + i * 38.0;
          _kasten(x, -54, 11, 8, _stein);
          _eck([Offset(x - 5, -62), Offset(x - 3, -82), Offset(x + 3, -82), Offset(x + 6, -62)], _eisen);
          c.drawCircle(Offset(x, -86), 4, _p(_eisen));
        }
        _turm(-232, 42, 118, const Color(0xFF6B6258), fenster: 3);
        _spitze(-232, -118, 48, 66, _eisen);
      case 'kettenbruecke':
        _kasten(0, 2, 460, 9, _eisen);
        final kette = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = t.wand(_eisen);
        c
          ..drawPath(Path()..moveTo(-112, -104)..quadraticBezierTo(0, 34, 112, -104), kette)
          ..drawPath(Path()..moveTo(-112, -104)..quadraticBezierTo(-170, -14, -228, -8), kette)
          ..drawPath(Path()..moveTo(112, -104)..quadraticBezierTo(170, -14, 228, -8), kette);
        for (var i = 1; i < 14; i++) {
          final x = -112 + i * 16.0, f = 1 - math.pow(x / 112, 2);
          c.drawLine(Offset(x, -6), Offset(x, -104 + f * 69), kette..strokeWidth = 1.6);
        }
        for (final x in const [-112.0, 112.0]) {
          _kasten(x, 20, 44, 132, _sand);
          _bogen(x, -4, 19, 62);
          _kasten(x, -112, 52, 8, _weiss);
          if (t.licht < 0.6) c.drawCircle(Offset(x, -126), 5, Paint()..color = const Color(0xFFFFE6A0));
        }
      case 'bruecke_haeuser':
        _bruecke(360, 40, 3, _sand);
        var x = -172.0;
        while (x < 160) {
          final b = 24 + w.nextDouble() * 18, h = 30 + w.nextDouble() * 22;
          _kasten(x + b / 2, -42, b, h, const [Color(0xFFE2B673), Color(0xFFD98F62), Color(0xFFEBD6A6), Color(0xFFC9785A)][w.nextInt(4)]);
          _kasten(x + b / 2, -42 - h, b + 4, 5, _dach);
          _licht(x + b / 2, -48, b * 0.7, h * 0.6, s: 2, z: 1);
          x += b;
        }
      case 'tram':
        _eck(const [Offset(-190, 22), Offset(190, -46), Offset(190, 40), Offset(-190, 40)], const Color(0xFF8A7A66));
        c
          ..save()
          ..translate(0, -8)
          ..rotate(-0.177);
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-62, -76, 124, 62), const Radius.circular(7)), _p(const Color(0xFFF0BB2E)));
        c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-66, -84, 132, 12), const Radius.circular(6)), _p(_weiss));
        for (var i = 0; i < 5; i++) {
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-55 + i * 22.5, -66, 18, 24), const Radius.circular(3)), Paint()..color = t.licht < 0.6 ? const Color(0xFFFFE6A0) : const Color(0xFFCFE2E6));
        }
        c
          ..drawRect(const Rect.fromLTWH(-62, -36, 124, 4), _p(_weiss))
          ..drawCircle(const Offset(-34, -12), 9, Paint()..color = const Color(0xFF15131C))
          ..drawCircle(const Offset(34, -12), 9, Paint()..color = const Color(0xFF15131C))
          ..drawLine(const Offset(0, -84), const Offset(26, -118), Paint()..strokeWidth = 3..color = t.wand(_eisen))
          ..restore();
      default:
        assert(false, 'Kein Wahrzeichen: $was');
    }
  }

  void _turm2(double x, double unten, double b, double h, Color f) {
    _kasten(x, unten, b, h, f);
    for (var i = 0; i < 3; i++) {
      _kasten(x - b / 2 + b * (i + 0.5) / 3, unten - h, b * 0.2, 7, f);
    }
    _licht(x, unten - 10, b * 0.5, h * 0.7, s: 2, z: 2);
  }
}
