import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../tastenplan_spiel.dart';
import 'geraet.dart' show maleText;
import 'stift.dart';

/// Das Blatt auf dem Klavierdeckel: der Grundriss mit Berg und Tal, darunter genauso breit die Tasten, am Rand die Regeln.
class Tastenblatt {
  Tastenblatt(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      blatt = Rect.fromLTRB(1.3, frei.top + 0.3, g.width - 1.3, g.height * 0.795);
      final h = blatt.height, l = blatt.left + 2.2, r = blatt.right - 2.2;
      rand = Rect.fromLTWH(l, blatt.top + 1.2, r - l, 8);
      final oben = rand.bottom + h * 0.075, tiefe = h * 0.42;
      haus = Rect.fromLTWH(l, oben, r - l, tiefe);
      tastatur = Rect.fromLTRB(l, haus.bottom + h * 0.085, r, blatt.bottom - 2.4);
    } else {
      final o = math.max(10.6, frei.top);
      blatt = Rect.fromLTRB(1.8, o, g.width - 10.8, g.height * 0.815);
      final h = blatt.height, l = blatt.left + math.min(24, blatt.width * 0.225), r = blatt.right - 1.8;
      rand = Rect.fromLTRB(blatt.left + 1.8, blatt.top + 1.6, l - 1.8, blatt.bottom - 2);
      haus = Rect.fromLTRB(l, blatt.top + h * 0.115, r, blatt.top + h * 0.6);
      tastatur = Rect.fromLTRB(l, blatt.top + h * 0.7, r, blatt.bottom - 1.4);
    }
    final gang = haus.height * 0.17, zimmer = (haus.height - gang) / 2;
    flur = Rect.fromLTWH(haus.left, haus.top + zimmer, haus.width, gang);
    for (final r in s.raeume) {
      raeume.add(Rect.fromLTRB(haus.left + haus.width * r.von, r.berg ? haus.top : flur.bottom, haus.left + haus.width * r.bis, r.berg ? flur.top : haus.bottom));
    }
    final b = tastatur.width / weisse;
    for (final t in plantasten) {
      final x = tastatur.left + tastatur.width * t.platz;
      tasten.add(t.schwarz ? Rect.fromLTWH(x - b * 0.31, tastatur.top, b * 0.62, tastatur.height * 0.6) : Rect.fromLTWH(x - b / 2, tastatur.top, b, tastatur.height));
    }
  }

  static const teil = 0.62;

  final Size g;
  final TastenplanSpiel s;
  final bool hoch;
  late final Rect blatt, rand, haus, flur, tastatur;
  final raeume = <Rect>[], tasten = <Rect>[];

  Planraum? raumBei(Offset p) => s.raeume.where((r) => raeume[r.nr].contains(p)).firstOrNull;

  /// Oben gelten die schwarzen Tasten auch noch ein Stück daneben, damit ein Finger sie trifft.
  Plantaste? tasteBei(Offset p) {
    if (!tastatur.inflate(0.6).contains(p)) return null;
    final b = tastatur.width / weisse;
    if (p.dy < tastatur.top + tastatur.height * 0.62) {
      final nah = plantasten.where((t) => t.schwarz).reduce((x, y) => (tasten[x.nr].center.dx - p.dx).abs() <= (tasten[y.nr].center.dx - p.dx).abs() ? x : y);
      if ((tasten[nah.nr].center.dx - p.dx).abs() < b * 0.42) return nah;
    }
    return plantasten[((p.dx - tastatur.left) / b).floor().clamp(0, weisse - 1)];
  }

  /// Wohin man bei einer Taste zeigt: bei weißen unten, dort sind sie breit.
  Offset griff(Plantaste t) => Offset(tasten[t.nr].center.dx, t.schwarz ? tastatur.top + tastatur.height * 0.36 : tastatur.bottom - tastatur.height * 0.2);

  /// Wo der Hut ist.
  Offset get hut {
    // Hochkant steht er vor den Möbeln, quer daneben. So bleibt der Name frei.
    final x = haus.left + haus.width * s.ort, k = raeume.first.height, weit = flur.height * 0.5 + k * (hoch ? 0.7 : 0.5);
    final seite = hoch ? 0.0 : (s.tief - 0.4).clamp(0.0, 0.6) / 0.6 * 0.33 * (s.drin ?? s.raeume.first).breit * haus.width;
    return Offset(x + seite, flur.center.dy + (s.aufBerg ? -1 : 1) * weit * s.tief);
  }

  /// Wo das Klavier steht.
  Offset get klavier {
    final r = s.raeume.where((r) => r.bild == 'klavier').firstOrNull;
    return r == null ? haus.center : _moebelort(r);
  }

  Offset _moebelort(Planraum r) {
    final k = raeume[r.nr];
    return Offset(k.center.dx, r.berg ? k.top + k.height * 0.31 : k.bottom - k.height * 0.31);
  }
}

typedef Tastenworte = ({List<String> regeln, String berg, String tal});

class Planmaler {
  Planmaler(this.b, this.s, this.worte, {required this.dichte}) {
    grund = rastere(b.g * dichte, (c) {
      c.scale(dichte);
      _deckel(c);
      _blatt(c);
    });
  }

  final Tastenblatt b;
  final TastenplanSpiel s;
  final Tastenworte worte;
  final double dichte;
  late final ui.Image grund;

  static const tinte = Color(0xFF26324F), gold = Color(0xFFF2A93B);

  void dispose() => grund.dispose();

  // ---------------------------------------------------------------- Untergrund

  void _deckel(Canvas c) {
    final r = Offset.zero & b.g, s = Stift(c, 71), z = s.z;
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF2B2422), Color(0xFF17120F), Color(0xFF231A17)], const [0, 0.55, 1]));
    // Schwarzer Lack: weiche Spiegelungen von den Fenstern des Tagesraums.
    for (final (x, w) in const [(0.12, 0.1), (0.3, 0.04), (0.74, 0.13)]) {
      final l = r.width * x, d = r.width * w;
      c.drawPath(
        vieleck([Offset(l, 0), Offset(l + d, 0), Offset(l + d - r.height * 0.22, r.height), Offset(l - r.height * 0.22, r.height)]),
        Paint()
          ..color = const Color(0x12FFE6C4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
    }
    for (var i = 0; i < 26; i++) {
      final o = Offset(z.zwischen(0, r.width), z.zwischen(0, r.height));
      s.strich(o, o + Offset.fromDirection(z.zwischen(-0.4, 0.4), z.zwischen(1, 5)), const Color(0x0DFFFFFF), 0.06);
    }
    // Unten, wo es niemand lesen muss: eine Kante aus Messing und Kuchenkrümel.
    final y = r.height * (b.hoch ? 0.905 : 0.94);
    c.drawRect(Rect.fromLTRB(0, y, r.width, y + 0.9), Paint()..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + 0.9), const [Color(0xFFE5C072), Color(0xFFA57A33), Color(0xFF5C3F18)], const [0, 0.5, 1]));
    for (var x = 4.0; x < r.width; x += 9) {
      s.kreis(Offset(x, y + 0.45), 0.24, const Color(0xFF5B421D));
    }
    for (var i = 0; i < 9; i++) {
      final o = Offset(r.width * 0.72 + z.zwischen(-5, 5), y - z.zwischen(1.2, 5));
      s.koerper(s.klecks(o, z.zwischen(0.2, 0.5), z.zwischen(0.16, 0.4), ecken: 7), const Color(0xFFC79255), h: 0.12);
    }
  }

  void _blatt(Canvas c) {
    final r = b.blatt, s = Stift(c, 72), z = s.z, h = b.haus;
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.4))), const Color(0xFFF5EEDC), h: 0.9, fasern: 90);
    // Papier mit Millimetern, wie es sich gehört.
    c
      ..save()
      ..clipRect(r);
    for (var i = 1; r.left + i * 1.2 < r.right; i++) {
      s.strich(Offset(r.left + i * 1.2, r.top), Offset(r.left + i * 1.2, r.bottom), Color(i % 5 == 0 ? 0x2E6E93A8 : 0x166E93A8), 0.07);
    }
    for (var i = 1; r.top + i * 1.2 < r.bottom; i++) {
      s.strich(Offset(r.left, r.top + i * 1.2), Offset(r.right, r.top + i * 1.2), Color(i % 5 == 0 ? 0x2E6E93A8 : 0x166E93A8), 0.07);
    }
    c.restore();
    _berg(s, z, Rect.fromLTRB(h.left, b.hoch ? b.rand.bottom : r.top + 0.6, h.right, h.top));
    _tal(s, z, Rect.fromLTRB(h.left, h.bottom, h.right, b.tastatur.top));
    _haus(c, s);
    _tasten(c, s);
    _rand(c, s);
  }

  /// Höhenlinien und Tannen: Hier geht es hinauf.
  void _berg(Stift s, MaterialZufall z, Rect r) {
    s.c
      ..save()
      ..clipRect(r);
    for (var i = 0; i < 4; i++) {
      final y = r.bottom - r.height * (0.12 + 0.23 * i), p = Path()..moveTo(r.left - 1, y);
      for (var x = r.left; x <= r.right + 3; x += 3) {
        p.lineTo(x, y - r.height * 0.13 * math.sin(x * 0.17 + i * 0.5) - 0.12 * math.sin(x * 0.9 + i));
      }
      s.linie(p, const Color(0x8C9A7148), i == 0 ? 0.2 : 0.13);
    }
    s.c.restore();
    final n = (r.width / 4.6).floor(), mitte = r.width * 0.5;
    for (var i = 0; i < n; i++) {
      final x = r.left + (i + 0.5) * r.width / n + z.zwischen(-0.9, 0.9), k = r.height * z.zwischen(0.36, 0.58), y = r.bottom - r.height * z.zwischen(0.06, 0.32);
      if ((x - r.left - mitte).abs() < worte.berg.length * 0.6 + 1.4) continue;
      s
        ..strich(Offset(x, y), Offset(x, y - k * 0.2), const Color(0xFF5B4630), 0.2)
        ..linie(Path()..addPolygon([Offset(x - k * 0.3, y - k * 0.16), Offset(x, y - k * 0.62), Offset(x + k * 0.3, y - k * 0.16)], true), const Color(0xFF4C6B57), 0.17)
        ..linie(Path()..addPolygon([Offset(x - k * 0.22, y - k * 0.5), Offset(x, y - k), Offset(x + k * 0.22, y - k * 0.5)], false), const Color(0xFF4C6B57), 0.17);
    }
    _wort(s.c, worte.berg, Offset(r.center.dx, r.bottom - r.height * 0.42));
  }

  /// Wege im Schnee und die Dächer der Stadt: Hier geht es hinunter.
  void _tal(Stift s, MaterialZufall z, Rect r) {
    s.c
      ..save()
      ..clipRect(r);
    for (var i = 0; i < 3; i++) {
      final y = r.top + r.height * (0.2 + 0.24 * i), p = Path()..moveTo(r.left - 1, y);
      for (var x = r.left; x <= r.right + 3; x += 3) {
        p.lineTo(x, y + r.height * 0.09 * math.sin(x * 0.13 + 2 + i * 0.6));
      }
      s.linie(p, const Color(0x669A7148), 0.13);
    }
    s.c.restore();
    final n = (r.width / 5.2).floor(), mitte = r.width * 0.5;
    for (var i = 0; i < n; i++) {
      final x = r.left + (i + 0.5) * r.width / n + z.zwischen(-1, 1), k = r.height * z.zwischen(0.26, 0.4), y = r.bottom - r.height * z.zwischen(0.14, 0.24);
      if ((x - r.left - mitte).abs() < worte.tal.length * 0.6 + 1.6) continue;
      s
        ..linie(Path()..addPolygon([Offset(x - k * 0.5, y), Offset(x - k * 0.5, y - k * 0.55), Offset(x, y - k), Offset(x + k * 0.5, y - k * 0.55), Offset(x + k * 0.5, y)], true), const Color(0xFF6B6A76), 0.15)
        ..strich(Offset(x, y - k * 0.4), Offset(x, y - k * 0.14), const Color(0xFFD9973C), 0.24);
    }
    _wort(s.c, worte.tal, Offset(r.center.dx, r.center.dy));
  }

  void _wort(Canvas c, String t, Offset o) {
    final n = t.length * 0.62 + 1.2;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: n * 2 * 0.92, height: 2.1), const Radius.circular(1)), Paint()..color = const Color(0xFFF5EEDC));
    maleText(c, t, o, 1.9, const Color(0xFF7A5636), schrift: MSchriftFamilie.papierHand, zeilen: 1);
  }

  void _haus(Canvas c, Stift s) {
    final h = b.haus;
    c.drawRect(h, Paint()..color = const Color(0x66FFFFFF));
    // Dielen im Flur und der Handlauf.
    for (var y = b.flur.top + 0.9; y < b.flur.bottom - 0.3; y += 0.9) {
      s.strich(Offset(h.left, y), Offset(h.right, y), const Color(0x1F7A5636), 0.1);
    }
    for (final r in this.s.raeume) {
      final k = b.raeume[r.nr];
      s.c
        ..save()
        ..clipRect(k.deflate(0.3));
      _moebel(s, r.bild, b._moebelort(r), math.min(k.height * 0.2, k.width * 0.17), r.berg);
      s.c.restore();
      final n = r.name.length, hoehe = math.min(b.hoch ? 2.2 : 1.95, (k.width - 1) / (n * 0.46));
      maleText(c, r.name, Offset(k.center.dx, r.berg ? k.bottom - k.height * 0.31 : k.top + k.height * 0.31), hoehe, tinte, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeilen: 1);
    }
    // Wände mit Strichen darin, und eine Tür je Zimmer.
    void wand(Offset x, Offset y, double d) {
      s.strich(x, y, tinte, d);
      s.strich(x, y, const Color(0xFF8D97AE), d * 0.42);
    }

    for (final r in this.s.raeume) {
      final k = b.raeume[r.nr], y = r.berg ? k.bottom : k.top;
      if (r.bis < 0.999) wand(Offset(k.right, k.top), Offset(k.right, k.bottom), 0.5);
      wand(Offset(k.left, y), Offset(k.center.dx - 1.5, y), 0.5);
      wand(Offset(k.center.dx + 1.5, y), Offset(k.right, y), 0.5);
      // Die Tür und der Bogen, den sie macht.
      final a = Offset(k.center.dx - 1.5, y), v = r.berg ? -1.0 : 1.0, w = b.hoch ? 0.75 : 0.42;
      s
        ..strich(a, a + Offset.fromDirection(v * w, 2.7), tinte, 0.24)
        ..linie(Path()..addArc(Rect.fromCircle(center: a, radius: 2.7), 0, v * w), const Color(0x8026324F), 0.11);
    }
    final aussen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = tinte;
    c.drawRect(h, aussen);
    c.drawRect(
      h,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.38
        ..color = const Color(0xFF8D97AE),
    );
    // Fenster nach draußen.
    for (final r in this.s.raeume) {
      final k = b.raeume[r.nr], y = r.berg ? h.top : h.bottom;
      for (final x in k.width > 11 ? const [0.28, 0.72] : const [0.5]) {
        final m = Offset(k.left + k.width * x, y);
        c.drawRect(Rect.fromCenter(center: m, width: 2.6, height: 1), Paint()..color = const Color(0xFFF5EEDC));
        s
          ..strich(m - const Offset(1.3, 0.35), m + const Offset(1.3, -0.35), tinte, 0.13)
          ..strich(m - const Offset(1.3, -0.35), m + const Offset(1.3, 0.35), tinte, 0.13)
          ..strich(m - const Offset(1.3, 0), m + const Offset(1.3, 0), const Color(0xFF5E93B5), 0.13);
      }
    }
  }

  /// Möbel von oben, so knapp, wie man sie auf einem Plan zeichnet. [k] ist die halbe Höhe.
  void _moebel(Stift s, String was, Offset o, double k, bool berg) {
    const f = Color(0xFF55617E), b = 0.17;
    Offset q(double x, double y) => o + Offset(x, y) * k;
    Path eck(double x, double y, double w, double h, [double r = 0]) => eckPfad(q(x, y), w * k, h * k, r * k);
    void li(Path p) => s.linie(p, f, b);
    void st(double x1, double y1, double x2, double y2) => s.strich(q(x1, y1), q(x2, y2), f, b);
    switch (was) {
      case 'bett':
        li(eck(0, 0, 3.2, 1.9, 0.12));
        li(eck(-1.1, 0, 0.7, 1.4, 0.2));
        st(-0.5, -0.95, -0.5, 0.95);
        st(-0.5, -0.95, 0.1, 0.95);
      case 'schreibtisch':
        li(eck(0, -0.35, 3, 1.1, 0.06));
        li(eck(0, 0.75, 0.9, 0.7, 0.2));
        li(eck(-0.8, -0.4, 0.7, 0.5));
        s.kreis(q(1, -0.45), 0.24 * k, const Color(0x99E9A93B));
      case 'klavier':
        li(eck(0, -0.35, 3.6, 1.1, 0.06));
        st(-1.6, 0, 1.6, 0);
        for (var x = -1.4; x <= 1.5; x += 0.35) {
          st(x, 0, x, 0.2);
        }
        s.linie(kreisPfad(q(0, 0.85), 0.42 * k), f, b);
      case 'palme':
        for (var i = 0; i < 7; i++) {
          final w = i * math.pi * 2 / 7 + 0.3, e = Offset.fromDirection(w, 1.25), m = Offset.fromDirection(w + 0.35, 0.7);
          s.linie(
            Path()
              ..moveTo(q(0, 0).dx, q(0, 0).dy)
              ..quadraticBezierTo(q(m.dx, m.dy).dx, q(m.dx, m.dy).dy, q(e.dx, e.dy).dx, q(e.dx, e.dy).dy),
            const Color(0xFF4C7A5E),
            b * 1.2,
          );
        }
        s.kreis(q(0, 0), 0.28 * k, const Color(0xFF7A5636));
      case 'kessel':
        s
          ..linie(kreisPfad(q(-1, 0), 0.95 * k), f, b)
          ..linie(kreisPfad(q(-1, 0), 0.32 * k), f, b);
        for (var i = 0; i < 6; i++) {
          final w = i * math.pi / 3;
          s.strich(q(-1, 0) + Offset.fromDirection(w, 0.32 * k), q(-1, 0) + Offset.fromDirection(w, 0.7 * k), f, b);
        }
        // Daneben ein Korb mit Wäsche.
        li(eck(1.2, 0, 1.6, 1.3, 0.25));
        s
          ..linie(s.klecks(q(1.05, -0.1), 0.45 * k, 0.34 * k, ecken: 9), const Color(0xFF5E93B5), b)
          ..linie(s.klecks(q(1.5, 0.2), 0.34 * k, 0.26 * k, ecken: 9), const Color(0xFF5E93B5), b);
      case 'tassen':
        li(eck(0, 0, 3, 1.5, 0.08));
        for (final x in const [-0.9, 0.0, 0.9]) {
          s
            ..linie(kreisPfad(q(x, 0), 0.32 * k), f, b)
            ..linie(Path()..addArc(Rect.fromCircle(center: q(x + 0.38, 0), radius: 0.15 * k), -1.4, 2.8), f, b);
        }
      case 'pforte':
        s.linie(
          Path()
            ..moveTo(q(-1.7, -0.7).dx, q(-1.7, -0.7).dy)
            ..lineTo(q(-1.7, 0.6).dx, q(-1.7, 0.6).dy)
            ..lineTo(q(0.4, 0.6).dx, q(0.4, 0.6).dy)
            ..lineTo(q(0.4, -0.7).dx, q(0.4, -0.7).dy),
          f,
          b * 2,
        );
        s.linie(kreisPfad(q(-0.65, -0.2), 0.4 * k), f, b);
        // Ein Baum mit Kugeln.
        for (final r in const [0.85, 0.5, 0.18]) {
          s.linie(kreisPfad(q(1.6, 0), r * k), const Color(0xFF4C7A5E), b);
        }
        for (var i = 0; i < 5; i++) {
          s.kreis(q(1.6, 0) + Offset.fromDirection(i * 1.26, 0.62 * k), 0.12 * k, const Color(0xFFD9973C));
        }
      case 'bank':
        for (final y in const [-0.3, 0.0, 0.3]) {
          st(-1.3, y, 1.3, y);
        }
        st(-1, -0.4, -1, 0.4);
        st(1, -0.4, 1, 0.4);
        for (final x in const [-1.9, 1.9]) {
          s.kreis(q(x, 0), 0.24 * k, const Color(0xCCE9A93B));
        }
      case 'buecher':
        li(eck(0, -0.3, 3.4, 0.9));
        for (var i = 0; i < 11; i++) {
          final x = -1.55 + i * 0.31;
          st(x, -0.75, x + (i % 4 == 2 ? 0.14 : 0), 0.15);
        }
        li(eck(0.2, 0.85, 1, 0.6, 0.1));
      case 'wanne':
        li(eck(0, 0, 3, 1.6, 0.5));
        li(eck(0.1, 0, 2.4, 1.1, 0.5));
        s.kreis(q(-1.25, 0), 0.12 * k, f);
        for (final (x, y) in const [(0.3, -0.2), (0.6, 0.1), (0.1, 0.2)]) {
          s.linie(kreisPfad(q(x, y), 0.2 * k), const Color(0xFF5E93B5), b * 0.8);
        }
      case 'tisch':
        s.linie(kreisPfad(q(0, 0), 0.8 * k), f, b);
        for (var i = 0; i < 6; i++) {
          s.linie(kreisPfad(q(0, 0) + Offset.fromDirection(i * math.pi / 3, 1.2 * k), 0.26 * k), f, b);
        }
      case 'sessel':
        li(eck(-0.9, 0, 1.3, 1.3, 0.35));
        li(eck(-0.8, 0, 0.8, 0.7, 0.15));
        li(eck(1.1, 0, 1.3, 1.3, 0.35));
        li(eck(1, 0, 0.8, 0.7, 0.15));
      case 'herd':
        li(eck(0, 0, 2.6, 1.5, 0.1));
        for (final (x, y) in const [(-0.6, -0.33), (0.6, -0.33), (-0.6, 0.35), (0.6, 0.35)]) {
          s
            ..linie(kreisPfad(q(x, y), 0.27 * k), f, b)
            ..kreis(q(x, y), 0.08 * k, f);
        }
      case 'treppe':
        li(eck(0, 0, 3.2, 1.4));
        for (var x = -1.3; x <= 1.4; x += 0.36) {
          st(x, -0.7, x, 0.7);
        }
        st(-1.4, 0, 1.2, 0);
        st(1.2, 0, 0.9, -0.2);
        st(1.2, 0, 0.9, 0.2);
      case 'kiste':
        li(eck(-0.6, 0.1, 1.6, 1.4));
        st(-1.4, -0.6, 0.2, 0.8);
        st(-1.4, 0.8, 0.2, -0.6);
        li(eck(1, 0.4, 0.9, 0.8));
        li(eck(0.9, -0.55, 0.7, 0.6));
    }
  }

  void _tasten(Canvas c, Stift s) {
    final r = b.tastatur;
    c.drawRect(r.inflate(0.5), Paint()..color = const Color(0xFF26324F));
    for (final t in plantasten) {
      final k = b.tasten[t.nr].deflate(0.12);
      if (!t.schwarz) {
        final p = RRect.fromRectAndCorners(k, bottomLeft: const Radius.circular(0.5), bottomRight: const Radius.circular(0.5));
        c.drawRRect(p, Paint()..shader = ui.Gradient.linear(k.topCenter, k.bottomCenter, const [Color(0xFFE6DFCD), Color(0xFFFDFAF0), Color(0xFFF3ECDA)], const [0, 0.35, 1]));
        s.strich(Offset(k.left + 0.3, k.bottom - 0.5), Offset(k.right - 0.3, k.bottom - 0.5), const Color(0x3326324F), 0.12);
      } else {
        final p = RRect.fromRectAndCorners(k, bottomLeft: const Radius.circular(0.35), bottomRight: const Radius.circular(0.35));
        c
          ..drawRRect(p.shift(const Offset(0.25, 0.35)), Paint()..color = const Color(0x4026324F))
          ..drawRRect(p, Paint()..shader = ui.Gradient.linear(k.topLeft, k.bottomRight, const [Color(0xFF3A4766), Color(0xFF1D2740), Color(0xFF141B2F)], const [0, 0.5, 1]));
        s.strich(Offset(k.left + 0.35, k.top + 0.5), Offset(k.left + 0.35, k.bottom - 1), const Color(0x40FFFFFF), 0.14);
      }
    }
  }

  void _rand(Canvas c, Stift s) {
    final r = b.rand, n = worte.regeln.length;
    const f = Color(0xFF34436B);
    var y = r.top;
    if (b.hoch) {
      final h = math.min(2.3, r.height / n / 1.12);
      for (final t in worte.regeln) {
        final g = math.min(h, (r.width - 7) / (t.length * 0.44));
        maleText(c, t, Offset(r.left, y), g, f, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, mittig: false, zeilen: 1, zeile: 1.12);
        y += h * 1.12;
      }
      _norden(c, s, Offset(r.right - 2.4, r.top + 3.6), 3);
    } else {
      final frei = r.height - 9;
      var h = 2.05;
      while (h > 1.2 && worte.regeln.fold(0.0, (v, t) => v + ((t.length * 0.47 * h) / r.width).ceil() * h * 1.14 + h * 0.5) > frei) {
        h -= 0.05;
      }
      for (final t in worte.regeln) {
        y += maleText(c, t, Offset(r.left, y), h, f, breite: r.width, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, mittig: false, zeile: 1.14).height + h * 0.5;
      }
      _norden(c, s, Offset(r.left + 3, r.bottom - 3.6), 3.2);
      // Der Maßstab.
      final o = Offset(r.left + 7.5, r.bottom - 2.2);
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTWH(o.dx + i * 2, o.dy, 2, 0.6), Paint()..color = i.isEven ? tinte : const Color(0xFFFDFAF0));
      }
      s.linie(Path()..addRect(Rect.fromLTWH(o.dx, o.dy, 8, 0.6)), tinte, 0.12);
    }
  }

  void _norden(Canvas c, Stift s, Offset m, double k) {
    s
      ..linie(kreisPfad(m, k * 0.62), tinte, 0.14)
      ..linie(vieleck([m + Offset(0, -k), m + Offset(k * 0.3, k * 0.45), m + Offset(0, k * 0.2), m + Offset(-k * 0.3, k * 0.45)]), tinte, 0.18);
    c.drawPath(vieleck([m + Offset(0, -k), m + Offset(k * 0.3, k * 0.45), m + Offset(0, k * 0.2)]), Paint()..color = tinte);
  }

  // ---------------------------------------------------------------- Was lebt

  /// Licht in einem Zimmer, aquarellgelb. [v] null bis eins.
  void licht(Canvas c, Planraum r, double v, {Color farbe = gold}) {
    if (v <= 0.01) return;
    final k = b.raeume[r.nr].deflate(0.35), m = b._moebelort(r);
    c
      ..save()
      ..clipRect(k)
      ..drawRect(
        k,
        Paint()
          ..blendMode = BlendMode.multiply
          ..shader = ui.Gradient.radial(m, k.longestSide * 0.75, [misch(const Color(0xFFFFFFFF), ton(farbe, 0.15), v), misch(const Color(0xFFFFFFFF), ton(farbe, 0.6), v)]),
      )
      ..restore();
  }

  /// Bleistiftstriche durch ein Zimmer: Dieses ist es nicht.
  void nein(Canvas c, Planraum r, double v) {
    if (v <= 0.01) return;
    final k = b.raeume[r.nr].deflate(0.5), p = Paint()
      ..strokeWidth = 0.24
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF4A5670).withValues(alpha: 0.75 * v);
    c
      ..save()
      ..clipRect(k);
    for (var x = k.left - k.height; x < k.right; x += 1.5) {
      c.drawLine(Offset(x, k.bottom), Offset(x + k.height, k.top), p);
    }
    c.restore();
  }

  void taste(Canvas c, Plantaste t, double v, {bool eigen = false}) {
    if (v <= 0.01) return;
    final k = b.tasten[t.nr].deflate(0.12), f = eigen ? const Color(0xFF6FA8D8) : gold, p = RRect.fromRectAndCorners(k, bottomLeft: const Radius.circular(0.5), bottomRight: const Radius.circular(0.5));
    // Die weiße liegt unter den schwarzen Nachbarn.
    c.save();
    if (!t.schwarz) {
      for (final n in plantasten) {
        if (n.schwarz && b.tasten[n.nr].overlaps(k)) c.clipRect(b.tasten[n.nr].deflate(0.1), clipOp: ui.ClipOp.difference);
      }
    }
    c
      ..drawRRect(p, Paint()..color = f.withValues(alpha: 0.92 * v))
      ..drawRRect(
        p.deflate(0.2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = ton(f, 0.55).withValues(alpha: v),
      )
      ..restore();
    // Und sie summt.
    final m = Offset(k.center.dx, k.bottom - (t.schwarz ? 1.4 : 2.2));
    for (var i = 0; i < 2; i++) {
      final w = (1 - v) + i * 0.3;
      if (w > 1) continue;
      c.drawCircle(
        m,
        1 + 5 * w,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.35 * (1 - w) + 0.05
          ..color = ton(f, -0.15).withValues(alpha: 0.7 * (1 - w)),
      );
    }
  }

  /// Der Punkt auf einer Taste, deren Zimmer man kennt.
  void merke(Canvas c, Plantaste t, double v) {
    final k = b.tasten[t.nr];
    c.drawCircle(Offset(k.center.dx, k.bottom - (t.schwarz ? 1.2 : 1.9)), 0.62 * v, Paint()..color = const Color(0xFFD9882A));
  }

  /// Von der Taste hinauf ins Zimmer, gestrichelt, damit man sieht, warum.
  void lot(Canvas c, Planraum r, Plantaste t, double v) {
    if (v <= 0.01) return;
    final k = b.raeume[r.nr], x = b.tasten[t.nr].center.dx, von = b.tastatur.top - 0.6, bis = k.bottom - 0.8, lang = (von - bis) * math.min(1, (1 - v) * 4), p = Paint()
      ..strokeWidth = 0.32
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFC9771D).withValues(alpha: math.min(1, v * 2));
    for (var y = 0.0; y < lang; y += 1.5) {
      c.drawLine(Offset(x, von - y), Offset(x, von - math.min(lang, y + 0.8)), p);
    }
  }

  /// Der Hut von oben: So sieht ein Plan jemanden, der durchs Haus geht. Der Ring darum ist die Zeit, die bleibt.
  void hut(Canvas c, Offset o, double t, {double bleibt = 1, bool wartet = false, bool katze = false}) {
    final s = Stift(c, 75), r = b.hoch ? 1.75 : 1.6;
    c.drawCircle(
      o,
      6.4,
      Paint()
        ..blendMode = BlendMode.multiply
        ..shader = ui.Gradient.radial(o, 6.4, const [Color(0xFFFFC767), Color(0x80FFDFA0), Color(0x00FFFFFF)], const [0, 0.5, 1]),
    );
    if (wartet) {
      c.drawArc(
        Rect.fromCircle(center: o, radius: r + 1.2),
        -math.pi / 2,
        math.pi * 2 * bleibt,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..strokeCap = StrokeCap.round
          ..color = bleibt < 0.35 ? const Color(0xFFD9682A) : const Color(0xFF2F6E8E),
      );
    }
    if (katze) {
      const f = Color(0xFF3B3431);
      final w = 0.25 * math.sin(t * 5);
      s
        ..strang(
          Path()
            ..moveTo(o.dx - r * 0.8, o.dy)
            ..quadraticBezierTo(o.dx - r * 1.6, o.dy + r * (0.6 + w), o.dx - r * 1.9, o.dy - r * (0.5 - w)),
          f,
          0.55,
        )
        ..koerper(ovalPfad(o, r * 1.9, r * 1.15), f, h: 0.4)
        ..koerper(vieleck([o + Offset(r * 0.75, -r * 0.62), o + Offset(r * 1.02, -r * 1.02), o + Offset(r * 1.2, -r * 0.42)]), f, h: 0.1)
        ..koerper(vieleck([o + Offset(r * 0.75, r * 0.62), o + Offset(r * 1.02, r * 1.02), o + Offset(r * 1.2, r * 0.42)]), f, h: 0.1)
        ..koerper(kreisPfad(o + Offset(r, 0), r * 0.55), ton(f, 0.08), h: 0.3);
      return;
    }
    s
      ..koerper(ovalPfad(o, r * 2.1, r * 1.8), const Color(0xFF8A5B34), h: 0.5)
      ..koerper(ovalPfad(o, r * 1.2, r), const Color(0xFF9C6A3F), h: 0.35)
      ..linie(ovalPfad(o, r * 1.24, r * 1.04), const Color(0xFF3C2618), 0.24)
      ..strich(o - Offset(r * 0.36, 0), o + Offset(r * 0.36, 0), const Color(0xFF6A4426), 0.24);
  }

  /// Wellen vom Klavier durchs ganze Haus. [v] läuft von null bis eins.
  void welle(Canvas c, double v) {
    if (v >= 1) return;
    final m = b.klavier;
    c
      ..save()
      ..clipRect(b.haus);
    for (var i = 0; i < 3; i++) {
      final w = v * 1.25 - i * 0.12;
      if (w <= 0 || w >= 1) continue;
      c.drawCircle(
        m,
        w * b.haus.width * 0.95,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6 * (1 - w) + 0.12
          ..color = const Color(0xFFD9882A).withValues(alpha: 0.75 * (1 - w)),
      );
    }
    c.restore();
  }

  /// Eine Note, die über dem Klavier aufsteigt.
  void note(Canvas c, double v) {
    if (v >= 1) return;
    final o = b.klavier + Offset(1.6 * math.sin(v * 7), -1.5 - 5 * v), p = Paint()..color = const Color(0xFFB5641A).withValues(alpha: math.min(1, (1 - v) * 2));
    c
      ..drawOval(Rect.fromCenter(center: o, width: 1.3, height: 0.95), p)
      ..drawRect(Rect.fromLTWH(o.dx + 0.42, o.dy - 2.7, 0.24, 2.7), p)
      ..drawPath(
        Path()
          ..moveTo(o.dx + 0.42, o.dy - 2.7)
          ..quadraticBezierTo(o.dx + 1.7, o.dy - 2.1, o.dx + 1.3, o.dy - 0.9)
          ..quadraticBezierTo(o.dx + 1.3, o.dy - 1.7, o.dx + 0.42, o.dy - 1.9),
        p,
      );
  }
}
