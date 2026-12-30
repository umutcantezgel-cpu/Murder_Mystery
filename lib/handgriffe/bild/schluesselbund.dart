import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../schluesselbund_spiel.dart';
import 'geraet.dart' show maleSchraube, maleText;
import 'stift.dart';

/// Oben oder rechts die Schlösser, darunter oder links der Bund.
class Bundplan {
  Bundplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    final n = s.schluessel.length, m = s.schloesser.length, reihen = hoch && (m <= 2 || g.height < g.width * 1.3) || m == 1 ? 1 : 2;
    final Rect feld;
    if (hoch) {
      final unten = g.height * 0.795, mitte = frei.top + (unten - frei.top) * (reihen == 1 ? 0.4 : 0.47);
      feld = Rect.fromLTRB(0.8, frei.top - 0.6, g.width - 0.8, mitte);
      bund = Rect.fromLTRB(1, mitte + 0.6, g.width - 1, unten);
    } else {
      feld = Rect.fromLTRB(g.width * 0.45, math.max(9.4, frei.top - 1.6), g.width - 10.4, g.height - 1.4);
      bund = Rect.fromLTRB(1, math.max(10.6, frei.top - 0.6), g.width * 0.44, g.height * 0.815);
    }
    final h = feld.height / reihen;
    var k = 0;
    for (var z = 0; z < reihen; z++) {
      final viele = reihen == 1 ? m : (z == 0 ? m ~/ 2 : m - m ~/ 2), w = feld.width / viele;
      for (var i = 0; i < viele; i++, k++) {
        zellen.add(Rect.fromLTWH(feld.left + i * w, feld.top + z * h, w, h).deflate(0.35));
      }
    }
    // Bart und Ringe haben dasselbe Maß, sonst könnte man sie nicht vergleichen.
    final laengster = [for (final x in s.schloesser) x.bart.length, 3].reduce(math.max);
    final platz = zellen.fold(99.0, (a, r) => math.min(a, math.min(r.width / 2 - 0.6, (r.height - schildhoehe) / 2 - 0.3)));
    stufe = math.min((platz - stiel - 1) / laengster, bund.width / n * (hoch ? 0.25 : 0.27)).clamp(0.6, 2.2);
    for (final r in zellen) {
      // Quer liegt unten der Schatten für die Meldungen, dort steht der Name darüber.
      loecher.add(Offset(r.center.dx, r.top + (r.height + (hoch ? -schildhoehe : schildhoehe)) / 2));
      schilder.add(Rect.fromCenter(center: Offset(r.center.dx, hoch ? r.bottom - schildhoehe / 2 - 0.1 : r.top + schildhoehe / 2 + 0.1), width: math.min(r.width - 1.4, 17), height: 2.7));
    }
    // Die Schlüssel hängen am unteren Bogen des Rings, die äußeren etwas höher.
    laenge = (bund.height - 8.6) / 25;
    for (var i = 0; i < n; i++) {
      final v = n == 1 ? 0.0 : i / (n - 1) * 2 - 1;
      final rechts = stiel + stufe * math.max(2, s.schluessel[i].bart.length);
      haken.add(Offset(bund.left + 3.4 + (bund.width - 5.4 - math.max(2.4, rechts)) * (v + 1) / 2, bund.top + 6.6 - 3.4 * v * v));
      neigung.add(-0.05 * v);
    }
  }

  static const teil = 0.42, schildhoehe = 3.4, stiel = 0.75;

  final Size g;
  final SchluesselbundSpiel s;
  final bool hoch;
  late final Rect bund;

  /// So breit ist ein Zahn des Barts, und so lang ist eine Einheit der Schlüssellänge.
  late final double stufe, laenge;

  /// Je Schloss: das Feld, die Mitte des Schlüssellochs, das Namensschild.
  final zellen = <Rect>[], schilder = <Rect>[], loecher = <Offset>[];

  /// Je Schlüssel: wo er am Ring hängt und wie schief.
  final haken = <Offset>[], neigung = <double>[];

  double lang(Bundschluessel k) => math.max(9, k.lang * laenge);
  double radius(Schloss x) => x.stiel == Schluesselstiel.flach ? 4.4 : stiel + x.bart.length * stufe + 1;

  /// Ein Schlüssel am Ring: Man trifft ihn auf ganzer Länge.
  double abstand(Bundschluessel k, Offset p) {
    final o = haken[k.nr], w = neigung[k.nr], v = p - o, q = Offset(v.dx * math.cos(w) + v.dy * math.sin(w), -v.dx * math.sin(w) + v.dy * math.cos(w)), l = lang(k);
    if (q.dy < -2.4 || q.dy > l + 1.6) return 99;
    return (q.dx - (q.dy > l - 4 ? stufe : 0)).abs();
  }
}

Path _eck(double l, double o, double r, double u, [double rund = 0]) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(l, o, r, u), Radius.circular(rund)));

class Bundmaler {
  Bundmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _grund(c);
    });
    for (final x in s.schloesser) {
      final r = p.zellen[x.nr];
      tueren.add(
        rastere(r.size * dichte, (c) {
          c
            ..scale(dichte)
            ..clipRect(Offset.zero & r.size)
            ..translate(-r.left, -r.top);
          _tuer(c, x);
        }),
      );
    }
    for (final k in s.schluessel) {
      final r = _rand(k);
      bilder.add(
        rastere(r.size * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(-r.left, -r.top);
          schluessel(Stift(c, 40 + k.nr), k, p.lang(k), p.stufe);
        }),
      );
    }
  }

  final Bundplan p;
  final SchluesselbundSpiel s;
  final double dichte;
  late final ui.Image grund;
  final tueren = <ui.Image>[], bilder = <ui.Image>[];

  void dispose() {
    grund.dispose();
    for (final b in [...tueren, ...bilder]) {
      b.dispose();
    }
  }

  Rect _rand(Bundschluessel k) => Rect.fromLTRB(-4, -2.2, 2.4 + Bundplan.stiel + p.stufe * math.max(2, k.bart.length), p.lang(k) + 1);

  static void bild(Canvas c, ui.Image i, Rect r, [Paint? f]) => c.drawImageRect(i, Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble()), r, (f ?? Paint())..filterQuality = FilterQuality.medium);

  // ------------------------------------------------------------------- Kulisse

  void _grund(Canvas c) {
    final r = Offset.zero & p.g, s = Stift(c, 12);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.62, const [Color(0xFF3D3128), Color(0xFF1C1613), Color(0xFF100C0B)], const [0, 0.7, 1]));
    // Eine Mauer aus Feldsteinen.
    for (var y = 0.0, z = 0; y < r.height; y += 4.6, z++) {
      for (var x = z.isEven ? -3.0 : 0.0; x < r.width; x += 7.4) {
        final q = Rect.fromLTWH(x + s.z.zwischen(-0.4, 0.4), y, 7, 4.2);
        c.drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(1.2)), Paint()..color = Color.fromRGBO(255, 230, 190, 0.02 + 0.035 * s.z.naechste()));
      }
    }
    for (final z in p.zellen) {
      // Der Rahmen, und dahinter, was man erst sieht, wenn es offen ist.
      s.koerper(Path()..addRect(z.inflate(0.45)), const Color(0xFF57483B), h: 0.4, kante: 0.14);
      c.drawRect(z, Paint()..shader = ui.Gradient.linear(z.topRight, z.bottomLeft, const [Color(0xFFFFE3A0), Color(0xFFE09A48), Color(0xFF5A3420)], const [0, 0.35, 1]));
    }
    // Ein Haken in der Mauer, an dem der Ring hängt.
    final m = Offset(p.bund.center.dx, p.bund.top + 0.4);
    s.metall(_eck(m.dx - 1.6, m.dy - 0.9, m.dx + 1.6, m.dy + 0.9, 0.5), const Color(0xFF5A5E62), h: 0.4);
  }

  /// Der Ring selbst: ein flacher Bogen, hinten dunkel, vorn hell.
  void ring(Canvas c, {required bool vorn}) {
    final b = p.bund, r = Rect.fromLTRB(b.left + 0.6, b.top - 0.6, b.right - 1.2, b.top + 6.8);
    final f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF5F6468), Color(0xFFB9BEC2), Color(0xFF6A6F74)], const [0, 0.86, 1]);
    vorn ? c.drawArc(r, 0.02, math.pi - 0.04, false, f) : c.drawArc(r, math.pi, math.pi, false, f..color = const Color(0xFF808080));
  }

  static void _bretter(Stift s, Rect r, Color f, double breit) {
    for (var x = r.left, i = 0; x < r.right; x += breit, i++) {
      final q = Rect.fromLTRB(x, r.top, math.min(x + breit, r.right), r.bottom), g = ton(f, s.z.zwischen(-0.12, 0.08));
      s.c.drawRect(q, Paint()..shader = ui.Gradient.linear(q.topLeft, q.topRight, [ton(g, 0.12), g, ton(g, -0.24)], const [0, 0.5, 1]));
      for (var k = 0; k < 4; k++) {
        final u = q.left + q.width * s.z.zwischen(0.15, 0.85);
        s.strich(Offset(u, q.top + q.height * s.z.zwischen(0, 0.5)), Offset(u + s.z.zwischen(-0.3, 0.3), q.top + q.height * s.z.zwischen(0.5, 1)), ton(g, -0.3).withValues(alpha: 0.5), 0.09);
      }
      s.strich(q.topRight, q.bottomRight, const Color(0x8C120A06), 0.16);
    }
  }

  static void _nieten(Stift s, Iterable<Offset> o, Color f, [double r = 0.42]) {
    for (final m in o) {
      s.metall(kreisPfad(m, r), f, h: 0.12);
    }
  }

  static void _ort(Stift s, Rect r, Schlossort ort) {
    final c = s.c;
    switch (ort) {
      case Schlossort.tor:
        // Eisenplatten mit Rost, und oben sieht man zwischen den Stäben den Himmel.
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, const [Color(0xFF53433A), Color(0xFF6E5140), Color(0xFF3A2C25)], const [0, 0.5, 1]));
        for (var i = 0; i < 26; i++) {
          s.hauch(Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom)), s.z.zwischen(0.6, 2.6), Color.fromRGBO(168, 88, 40, s.z.zwischen(0.1, 0.3)));
        }
        for (final y in [r.top + 1.4, r.bottom - 1.4]) {
          s.metall(_eck(r.left - 1, y - 0.8, r.right + 1, y + 0.8), const Color(0xFF5E4A3E), h: 0.3);
        }
        for (var x = r.left + 1.6; x < r.right; x += 4.4) {
          s.metall(_eck(x - 0.42, r.top - 1, x + 0.42, r.bottom + 1), const Color(0xFF4E4039), h: 0.25);
        }
      case Schlossort.tuer:
        _bretter(s, r, const Color(0xFF7A5232), 5);
        for (final y in [r.top + 2, r.bottom - 5.6]) {
          s.metall(_eck(r.left - 1, y - 0.8, r.right - 2, y + 0.8, 0.5), const Color(0xFF3F3A38), h: 0.35);
          _nieten(s, [for (var x = r.left + 1.4; x < r.right - 3; x += 3.6) Offset(x, y)], const Color(0xFF6A6460));
        }
      case Schlossort.vitrine:
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF7A2E3E), Color(0xFF52202E)]));
        for (var i = 0; i < 8; i++) {
          s.hauch(Offset(r.left + r.width * (i + 0.5) / 8, r.top + r.height * 0.3), r.width / 9, i.isEven ? const Color(0x2EFFB0B8) : const Color(0x33200810));
        }
        c.drawPath(vieleck([Offset(r.left + r.width * 0.1, r.top), Offset(r.left + r.width * 0.26, r.top), Offset(r.left + r.width * 0.06, r.bottom), Offset(r.left - r.width * 0.1, r.bottom)]), Paint()..color = const Color(0x24FFFFFF));
        for (final q in [Rect.fromLTRB(r.left - 1, r.top - 1, r.right + 1, r.top + 1.5), Rect.fromLTRB(r.left - 1, r.bottom - 4, r.right + 1, r.bottom + 1), Rect.fromLTRB(r.center.dx - 7.6, r.top - 1, r.center.dx + 7.6, r.bottom + 1)]) {
          s.koerper(Path()..addRect(q), const Color(0xFF5E3A22), h: 0.3, kante: 0.14);
        }
        s.linie(_eck(r.center.dx - 7, r.top + 0.5, r.center.dx + 7, r.bottom - 0.5, 0.4), const Color(0x99D9AE58), 0.14);
      case Schlossort.kasten:
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFA2AAAE), Color(0xFF868E93), Color(0xFF666E73)], const [0, 0.5, 1]));
        for (var i = 0; i < 3; i++) {
          s
            ..koerper(_eck(r.left + 1.6, r.top + 2 + i * 1.5, r.left + 6, r.top + 2.6 + i * 1.5, 0.3), const Color(0xFF3A4044), h: 0, kante: 0)
            ..strich(Offset(r.left + 1.8, r.top + 2.75 + i * 1.5), Offset(r.left + 5.8, r.top + 2.75 + i * 1.5), const Color(0x99E6ECEF), 0.1);
        }
        s.linie(_eck(r.left + 0.7, r.top + 0.7, r.right - 0.7, r.bottom - 0.7, 0.6), const Color(0x73343A3E), 0.16);
        for (var i = 0; i < 9; i++) {
          final a = Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom));
          s.strich(a, a + Offset(s.z.zwischen(-2, 2), s.z.zwischen(-0.6, 0.6)), const Color(0x40F4F8FA), 0.08);
        }
        maleSchraube(s, r.topRight + const Offset(-1.6, 1.6), 0.5);
        maleSchraube(s, r.bottomRight + const Offset(-1.6, -1.6), 0.5);
      case Schlossort.truhe:
        c
          ..save()
          ..translate(r.center.dx, r.center.dy)
          ..rotate(math.pi / 2);
        _bretter(s, Rect.fromCenter(center: Offset.zero, width: r.height, height: r.width), const Color(0xFF8A5E34), 4.6);
        c.restore();
        for (final x in [r.left + 2.4, r.right - 2.4]) {
          s.metall(_eck(x - 1.1, r.top - 1, x + 1.1, r.bottom + 1), const Color(0xFF6E5A3A), h: 0.35);
          _nieten(s, [for (var y = r.top + 1.6; y < r.bottom; y += 3) Offset(x, y)], const Color(0xFFB9995A));
        }
      case Schlossort.schrank:
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFF6E9AA6), Color(0xFF4F7C8A)]));
        s.linie(_eck(r.left + 1, r.top + 1, r.right - 1, r.bottom - 1, 0.8), const Color(0xFFE9DFC2), 0.4);
        // Bauernmalerei: in jede Ecke eine Blume.
        for (final (o, w) in [(r.topLeft + const Offset(3.6, 3.6), 0.6), (r.topRight + const Offset(-3.6, 3.6), 2.5), (r.bottomLeft + const Offset(3.6, -5), -0.6), (r.bottomRight + const Offset(-3.6, -5), -2.5)]) {
          s.linie(Path()..moveTo(o.dx, o.dy)..relativeQuadraticBezierTo(2 * math.cos(w), 2.6 * math.sin(w), 4 * math.cos(w), 1.4 * math.sin(w)), const Color(0xFF3F6E4A), 0.3);
          for (var i = 0; i < 6; i++) {
            s.kreis(o + Offset.fromDirection(i * math.pi / 3, 0.95), 0.62, const Color(0xFFD9644A));
          }
          s.kreis(o, 0.6, const Color(0xFFF2CB5A));
        }
      case Schlossort.tagebuch:
        c.drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.7, const [Color(0xFF9A4E3A), Color(0xFF5A2A20)]));
        s
          ..koernung(Path()..addRect(r), 160, const Color(0x26FFD8B0), const Color(0x33200A06), r: 0.12)
          ..linie(_eck(r.left + 1.2, r.top + 1.2, r.right - 1.2, r.bottom - 1.2, 0.6), const Color(0xCCD9AE58), 0.26)
          ..linie(_eck(r.left + 1.9, r.top + 1.9, r.right - 1.9, r.bottom - 1.9, 0.6), const Color(0x80D9AE58), 0.12);
        s.koerper(_eck(r.center.dx - 1.8, r.top - 1, r.center.dx + 1.8, r.bottom + 1), const Color(0xFF7A3A2A), h: 0.3, kante: 0.12);
      case Schlossort.garten:
        c.drawRect(r, Paint()..color = const Color(0xFF2E4A34));
        for (var i = 0; i < 70; i++) {
          s.koerper(gedreht(ovalPfad(Offset.zero, 1.9, 0.95), s.z.zwischen(0, math.pi), Offset(s.z.zwischen(r.left, r.right), s.z.zwischen(r.top, r.bottom))), misch(const Color(0xFF3F6E44), const Color(0xFF7FA45A), s.z.naechste()), h: 0, kante: 0);
        }
        for (var x = r.left + 0.6; x < r.right; x += 4.6) {
          s.koerper(_eck(x, r.top - 1, x + 3.4, r.bottom + 1, 0.3), const Color(0xFF5E8A66), h: 0.35, kante: 0.12);
        }
        for (final y in [r.top + 2.2, r.bottom - 5]) {
          s.koerper(_eck(r.left - 1, y - 0.9, r.right + 1, y + 0.9), const Color(0xFF527C5A), h: 0.3, kante: 0.12);
        }
    }
  }

  void _tuer(Canvas c, Schloss x) {
    final s = Stift(c, 60 + x.nr), r = p.zellen[x.nr], m = p.loecher[x.nr], q = p.radius(x), f = x.stoff.farbe;
    _ort(s, r, x.ort);
    if (x.stiel == Schluesselstiel.flach) {
      s
        ..metall(kreisPfad(m, q), ton(f, 0.2), h: 0.5)
        ..metall(kreisPfad(m, q * 0.62), f, h: 0.1)
        ..koerper(_eck(m.dx - 0.42, m.dy - 1.9, m.dx + 0.42, m.dy + 1.9, 0.3), const Color(0xFF120E0C), h: 0, kante: 0);
      _punkte(s, x.bart, m - Offset(0, q * 0.8), 0.95);
      return _schild(s, x);
    }
    // Das Blech: Wo innen ein Ring sitzt, sieht man außen eine Rille.
    s.metall(kreisPfad(m, q), f, h: 0.55, kante: 0.2);
    _nieten(s, [for (var i = 0; i < 4; i++) m + Offset.fromDirection(math.pi / 4 + i * math.pi / 2, q - 0.62)], ton(f, -0.2), 0.3);
    for (var i = 0; i < x.bart.length; i++) {
      final v = Bundplan.stiel + (i + 0.5) * p.stufe;
      if (x.bart[i] != '0') continue;
      s
        ..linie(kreisPfad(m, v), ton(f, -0.68), p.stufe * 0.62)
        ..linie(kreisPfad(m + const Offset(0.1, 0.12), v + p.stufe * 0.32), ton(f, 0.5).withValues(alpha: 0.7), 0.1);
    }
    final loch = Path()
      ..addOval(Rect.fromCircle(center: m, radius: Bundplan.stiel * 1.35))
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(m.dx - 0.62, m.dy, m.dx + 0.62, m.dy + Bundplan.stiel + x.bart.length * p.stufe), const Radius.circular(0.2)));
    s
      ..linie(loch, ton(f, 0.45), 0.24)
      ..koerper(loch, const Color(0xFF0E0A09), h: 0, kante: 0, glanz: 0);
    if (x.stiel == Schluesselstiel.hohl) s.metall(kreisPfad(m, 0.44), const Color(0xFFD5D9DC), h: 0);
    _schild(s, x);
  }

  static void _punkte(Stift s, String bart, Offset m, double weit) {
    for (var i = 0; i < bart.length; i++) {
      final o = m + Offset((i - (bart.length - 1) / 2) * weit, 0);
      bart[i] == '1' ? s.kreis(o, 0.3, const Color(0xFF1C1815)) : s.linie(kreisPfad(o, 0.27), const Color(0xFF1C1815), 0.13);
    }
  }

  void _schild(Stift s, Schloss x) {
    final r = p.schilder[x.nr], h = math.min(1.75, (r.width - 1) / math.max(4, x.name.length) / 0.56);
    s.papier(_eck(r.left, r.top, r.right, r.bottom, 0.3), const Color(0xFFF1E6C6), h: 0.2, fasern: 16);
    maleText(s.c, x.name, r.center, h, const Color(0xFF2C2118), dick: FontWeight.w700, zeile: 1.1);
  }

  // ----------------------------------------------------------------- Schlüssel

  /// Ein Schlüssel, der hängt: Der Ring geht durch den Nullpunkt, der Bart zeigt nach rechts unten.
  static void schluessel(Stift s, Bundschluessel k, double lang, double stufe) {
    final f = k.stoff.farbe, flach = k.stiel == Schluesselstiel.flach;
    const r = Bundplan.stiel;
    if (flach) {
      final b = Path()..moveTo(-0.95, 2.4);
      b
        ..lineTo(-0.95, lang - 0.9)
        ..lineTo(0, lang)
        ..lineTo(0.7, lang - 0.7);
      for (var y = lang - 1.2, i = 0; y > 4.4; y -= 0.9, i++) {
        b.lineTo((i + k.nr).isEven ? 1.15 : 0.55 + 0.3 * (i % 3) / 2, y);
      }
      b
        ..lineTo(1.2, 3.6)
        ..lineTo(1.2, 2.4)
        ..close();
      s
        ..metall(b, f, h: 0.25)
        ..strich(const Offset(-0.25, 3.4), Offset(-0.25, lang - 1.4), ton(f, -0.4), 0.22);
    } else {
      s.metall(_eck(-r, 2, r, lang, 0.35), f, h: 0.3);
      for (final y in [3.4, 4.3]) {
        s.metall(_eck(-r - 0.4, y - 0.28, r + 0.4, y + 0.28, 0.28), ton(f, 0.12), h: 0.1);
      }
      // Der Bart, von innen nach außen Zahn oder Lücke.
      final n = k.bart.length, o = lang - 3.9, u = lang - 0.7, m = o + 1.35, b = Path()..moveTo(r - 0.1, o);
      b.lineTo(r + n * stufe, o);
      for (var i = n - 1; i >= 0; i--) {
        final y = k.bart[i] == '1' ? u : m;
        b
          ..lineTo(r + (i + 1) * stufe, y)
          ..lineTo(r + i * stufe, y);
      }
      b
        ..lineTo(r - 0.1, u)
        ..close();
      s.metall(b, k.blank ? const Color(0xFFE6EAEC) : ton(f, 0.06), h: 0.25, kante: 0.12);
      if (k.stiel == Schluesselstiel.hohl) {
        s
          ..koerper(ovalPfad(Offset(0, lang - 0.05), 2 * r + 0.1, 0.8), ton(f, 0.25), h: 0, kante: 0.06)
          ..koerper(ovalPfad(Offset(0, lang - 0.05), 0.95, 0.46), const Color(0xFF0E0A09), h: 0, kante: 0);
      }
    }
    _griff(s, k, f);
    if (flach) _punkte(s, k.bart, const Offset(0, 1.75), 0.86);
    if (k.stoff == Schluesselstoff.rost) {
      for (var i = 0; i < 26; i++) {
        final y = s.z.zwischen(3, lang - 0.6);
        s.kreis(Offset(s.z.zwischen(-r, r), y), s.z.zwischen(0.06, 0.2), i.isEven ? const Color(0x99C8743A) : const Color(0x99402418));
      }
    }
  }

  static void _griff(Stift s, Bundschluessel k, Color f) {
    void bogen(Path p, [double dick = 0.95]) => s.strang(p, f, dick, h: 0.25);
    if (k.stiel == Schluesselstiel.flach) {
      s
        ..metall(k.griff == Schluesselgriff.oval ? ovalPfad(const Offset(0, 0.9), 4.6, 4) : _eck(-2, -1.1, 2, 2.9, 1.1), f, h: 0.3)
        ..koerper(kreisPfad(Offset.zero, 0.62), const Color(0xFF17120F), h: 0, kante: 0);
      return;
    }
    switch (k.griff) {
      case Schluesselgriff.ring:
        bogen(ovalPfad(const Offset(0, 0.7), 3.9, 3.7), 1.05);
      case Schluesselgriff.oval:
        bogen(ovalPfad(const Offset(0, 0.7), 5.2, 3.3));
      case Schluesselgriff.raute:
        bogen(vieleck(const [Offset(0, -1.5), Offset(2.2, 0.6), Offset(0, 2.7), Offset(-2.2, 0.6)]));
      case Schluesselgriff.herz:
        bogen(Path()..moveTo(0, 2.6)..cubicTo(-3.6, 0.4, -2.4, -2, -0.1, -0.7)..cubicTo(2.4, -2, 3.6, 0.4, 0, 2.6)..close(), 0.85);
      case Schluesselgriff.klee:
        for (final o in const [Offset(0, -0.3), Offset(-1.55, 1.3), Offset(1.55, 1.3)]) {
          bogen(kreisPfad(o, 1.15), 0.75);
        }
      case Schluesselgriff.brezel:
        bogen(Path()..moveTo(-0.5, 2.6)..cubicTo(1.6, 1.4, 2.8, 0, 1.6, -0.9)..cubicTo(0.6, -1.6, -0.1, -0.4, 0, 0.6)..cubicTo(0.1, -0.4, -0.6, -1.6, -1.6, -0.9)..cubicTo(-2.8, 0, -1.6, 1.4, 0.5, 2.6), 0.75);
      case Schluesselgriff.krone:
        bogen(Path()..moveTo(-1.9, 2.4)..lineTo(-2.3, -0.8)..lineTo(-1, 0.6)..lineTo(0, -1.4)..lineTo(1, 0.6)..lineTo(2.3, -0.8)..lineTo(1.9, 2.4)..close(), 0.75);
      case Schluesselgriff.scheibe:
        s
          ..metall(kreisPfad(const Offset(0, 0.8), 2.1), f, h: 0.3)
          ..koerper(kreisPfad(Offset.zero, 0.6), const Color(0xFF17120F), h: 0, kante: 0);
    }
  }

  /// Der Schlüssel [k] am Ring, der bei [o] um [w] schief hängt.
  void haengt(Canvas c, Bundschluessel k, Offset o, double w, {double glueht = 0}) {
    final r = _rand(k);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    if (glueht > 0) {
      final q = Rect.fromLTRB(-3, -2, 3 + p.stufe * k.bart.length, p.lang(k) + 1);
      c.drawRRect(RRect.fromRectAndRadius(q, const Radius.circular(2)), Paint()..shader = RadialGradient(radius: 0.9, colors: [Color.fromRGBO(255, 214, 130, 0.55 * glueht), const Color(0x00FFD682)]).createShader(q));
    }
    bild(c, bilder[k.nr], r);
    c.restore();
  }

  /// So lang sieht ein Schlüssel aus, der von uns weg zeigt.
  static const kurz = 9.0;

  /// Der Schlüssel in der Hand: Die Spitze liegt bei [spitze], der Griff darunter.
  void inHand(Canvas c, Bundschluessel k, Offset spitze, double w) {
    c
      ..save()
      ..translate(spitze.dx, spitze.dy)
      ..rotate(w)
      ..scale(-1, -1)
      ..translate(0, -kurz)
      ..scale(-1, 1);
    schluessel(Stift(c, 40 + k.nr), k, kurz, p.stufe);
    c.restore();
  }

  // ------------------------------------------------------------------ Schlösser

  /// Tür, Riegel und was darin steckt. [auf] ist, wie weit die Tür schon offen ist.
  void schloss(Canvas c, Schloss x, double t, {bool gefasst = false}) {
    final r = p.zellen[x.nr], m = p.loecher[x.nr], auf = x.offen ? Curves.easeOut.transform((x.seitOffen / 0.8).clamp(0.0, 1.0)) : 0.0, b = 1 - 0.2 * auf;
    c
      ..save()
      ..clipRect(r)
      ..translate(r.left, 0)
      ..scale(b, 1)
      ..translate(-r.left, 0);
    bild(c, tueren[x.nr], r);
    if (auf > 0) {
      c.drawRect(Rect.fromLTRB(r.right - 1, r.top, r.right, r.bottom), Paint()..color = Color.fromRGBO(20, 12, 8, 0.6 * auf));
    }
    // Der Riegel rechts am Blech: Er geht zurück, wenn man richtig dreht.
    final q = p.radius(x), zu = 1 - x.dreh, l = m.dx + q - 0.2, k = x.drin, s = Stift(c, 5);
    s
      ..koerper(_eck(l, m.dy - 1, l + 1.6 + 1.9 * zu, m.dy + 1, 0.3), const Color(0xFFB9BEC2), h: 0, glanz: 0.35, kante: 0.12)
      ..metall(_eck(l + 0.3, m.dy - 1.35, l + 1.3, m.dy + 1.35, 0.2), ton(x.stoff.farbe, -0.1), h: 0);
    if (k != null) _drin(c, s, x, k, m, t, gefasst);
    c.restore();
    if (x.offen && x.seitOffen < 1.2) {
      c.drawRect(r, Paint()..color = Color.fromRGBO(255, 230, 160, 0.4 * (1 - x.seitOffen / 1.2)));
    }
  }

  void _drin(Canvas c, Stift s, Schloss x, Bundschluessel k, Offset m, double t, bool gefasst) {
    final w = x.dreh * 2 * math.pi * x.gang.umdrehung;
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w);
    if (x.stiel != Schluesselstiel.flach) {
      // Der Bart hinter dem Blech, wie mit Röntgenaugen gesehen.
      for (var i = 0; i < k.bart.length; i++) {
        final o = Bundplan.stiel + i * p.stufe, voll = k.bart[i] == '1', klemmt = x.seitKlemmt < 1 && voll && i < x.bart.length && x.bart[i] == '0';
        c.drawRect(Rect.fromLTRB(-0.5, o, 0.5, o + p.stufe), Paint()..color = klemmt ? Color.fromRGBO(255, 120, 70, 0.6 + 0.4 * math.sin(x.seitKlemmt * 26)) : (voll ? const Color(0xE6F4E2B0) : const Color(0x33F4E2B0)));
      }
    }
    if (gefasst) {
      c.drawCircle(
        Offset.zero,
        3.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.35
          ..color = const Color(0xE6FFE09A),
      );
    }
    // Von vorn sieht man fast nur die Kante des Griffs.
    c
      ..drawOval(Rect.fromCenter(center: const Offset(0.5, 0.7), width: 2.4, height: 5), Paint()..color = const Color(0x66000000))
      ..save()
      ..scale(0.46, 1.12)
      ..translate(0, -0.7);
    _griff(s, k, k.stoff.farbe);
    c.restore();
    s.metall(kreisPfad(Offset.zero, Bundplan.stiel * 0.95), ton(k.stoff.farbe, 0.1), h: 0);
    c.restore();
  }

  /// Ein Pfeil rechts herum: So geht es auf.
  void pfeil(Canvas c, Schloss x, double t, double staerke) {
    if (staerke < 0.02) return;
    final m = p.loecher[x.nr], r = math.max(5.2, p.radius(x) - 0.4), von = -math.pi * 0.9 + (t * 1.4) % (math.pi * 2), f = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..strokeCap = StrokeCap.round
      ..color = Color.fromRGBO(255, 226, 150, 0.95 * staerke);
    c.drawArc(Rect.fromCircle(center: m, radius: r), von, 1.6, false, f);
    final w = von + 1.6, e = m + Offset.fromDirection(w, r), d = Offset.fromDirection(w + math.pi / 2);
    c.drawPath(vieleck([e + d * 1.4, e + Offset.fromDirection(w) * 1 - d * 0.2, e - Offset.fromDirection(w) * 1 - d * 0.2]), Paint()..color = f.color);
  }
}
