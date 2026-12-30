import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../laufweg_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo der Boden liegt, wo die beiden Streifen hängen und wo die Türschilder sind.
class Laufplan {
  Laufplan(Rect frei, this.g, this.s) : hoch = g.height > g.width * 0.9 {
    final b = s.breit, h = s.hoch;
    if (hoch) {
      final oben = frei.top + 0.6;
      m = math.min(g.width / 57, (g.height * 0.8 - oben) / 77);
      gehoert = Rect.fromLTWH(g.width / 2 - 27.4 * m, oben, 54.8 * m, 8.6 * m);
      eigen = gehoert.shift(Offset(0, 9.4 * m));
      final y = eigen.bottom + 1.4 * m, platz = g.height * 0.8 - y - (schild + wand) * 2 * m;
      feld = math.min((g.width - 2.4 - 2 * wand * m) / b, platz / h);
      boden = Rect.fromLTWH((g.width - feld * b) / 2, y + (schild + wand) * m + math.max(0, (platz - feld * h) * 0.3), feld * b, feld * h);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final rechts = g.width - 10.4, links = g.width * 0.47, um = (schild + wand) * m, platz = g.height - 2.4 - 2 * um;
      feld = math.min((rechts - links - 2 * wand * m) / b, platz / h);
      boden = Rect.fromLTWH(rechts - wand * m - feld * b, 1.2 + um + (platz - feld * h) / 2, feld * b, feld * h);
      final x = boden.left - wand * m - 2.4, y = math.max(11.4, frei.top + 0.8);
      gehoert = Rect.fromLTWH(1.8, y, math.min(x - 1.8, 56 * m), (g.height > 60 ? 10.4 : 8.4) * m);
      eigen = gehoert.shift(Offset(0, gehoert.height + 1 * m));
    }
    k = feld / 10;
  }

  final Size g;
  final LaufwegSpiel s;
  final bool hoch;

  /// [m]: Maßstab der Schrift und der Streifen, [feld]: Kante eines Bodenfelds, [k]: davon ein Zehntel.
  late final double m, feld, k;
  late final Rect boden, gehoert, eigen;

  static const teil = 0.42, wand = 1.9, schild = 3.6;

  Offset mitte(Feld f) => boden.topLeft + Offset((f.$1 + 0.5) * feld, (f.$2 + 0.5) * feld);
  Rect flaeche(Feld f) => boden.topLeft + Offset(f.$1 * feld, f.$2 * feld) & Size.square(feld);

  Feld? treffer(Offset p) {
    final f = (((p.dx - boden.left) / feld).floor(), ((p.dy - boden.top) / feld).floor());
    return s.imHaus(f) ? f : null;
  }

  bool oben(Lauftuer t) => t.feld.$2 == 0;

  /// Das Schild einer Tür hängt draußen an der Wand, so breit wie sein Name.
  Rect tuerschild(Lauftuer t) {
    final b = math.max(9.0, t.name.length * 1.36 + 3) * m, x = mitte(t.feld).dx.clamp(1 + b / 2, g.width - 1 - b / 2);
    return Rect.fromLTWH(x - b / 2, oben(t) ? boden.top - (wand + schild) * m : boden.bottom + wand * m, b, schild * m);
  }

  /// Zur Tür gehört auch ihr Schild.
  Lauftuer? tuerBei(Offset p) {
    for (final t in s.tueren) {
      if (tuerschild(t).inflate(0.8).contains(p) || flaeche(t.feld).contains(p)) return t;
    }
    return null;
  }

  Rect knopf(Rect streifen) => Rect.fromCircle(center: Offset(streifen.left + streifen.height * 0.52, streifen.center.dy), radius: streifen.height * 0.4);

  /// Wo der Schritt [i] eines Streifens klebt. Die Pause ist breiter als ein Schritt, rechts bleibt Platz für die Zahl. Beide Streifen haben
  /// denselben Maßstab, damit man sie vergleichen kann: [laengste] zählt.
  Rect schritt(Rect streifen, String klang, int i, int laengste) {
    final n = math.max(laengste + 0.7, 8.0), a = streifen.left + streifen.height * 1.08, b = streifen.right - 8.4 * m;
    final w = math.min((b - a) / n, streifen.height * 0.62), pause = klang.indexOf('|');
    final x = a + i * w + (pause >= 0 && i > pause ? 0.7 * w : (i == pause ? 0.35 * w : 0));
    return Rect.fromCenter(center: Offset(x + w / 2, streifen.center.dy), width: w * 0.88, height: w * 0.88);
  }
}

class Laufmaler {
  Laufmaler(this.p, {required double dichte, this.haar = const Color(0xFF6B4A30), this.haut = const Color(0xFFE8C4A8), this.kleid = const Color(0xFF7E7ABB)}) {
    final s = p.s, px = p.k * dichte;
    for (final a in LaufwegSpiel.boeden.split('')) {
      kacheln[a] = rastere(Size.square(10 * px), (c) {
        c.scale(px);
        kachel(Stift(c, a.codeUnitAt(0)), a, 0);
      });
    }
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
      c
        ..save()
        ..translate(p.boden.left, p.boden.top)
        ..scale(p.k);
      _waende(c);
      for (var y = 0; y < s.hoch; y++) {
        for (var x = 0; x < s.breit; x++) {
          final a = s.art((x, y)), t = s.tuer((x, y));
          c
            ..save()
            ..translate(x * 10, y * 10)
            ..clipRect(const Rect.fromLTWH(0, 0, 10, 10));
          final st = Stift(c, 31 * y + x + 5);
          kachel(st, LaufwegSpiel.boeden.contains(a) ? a : _darunter((x, y)), x + y);
          if (t != null) _matte(st, oben: y == 0);
          c.restore();
        }
      }
      _fugen(c);
      _licht(c);
      for (var y = 0; y < s.hoch; y++) {
        for (var x = 0; x < s.breit; x++) {
          c
            ..save()
            ..translate(x * 10 + 5, y * 10 + 5);
          _moebel(Stift(c, 17 * y + x + 3), s.art((x, y)));
          c.restore();
        }
      }
      c.restore();
      for (final t in s.tueren) {
        _schild(c, t);
      }
    });
    schuhbild = rastere(Size(11 * px * 1.2, 16 * px * 1.2), (c) {
      c
        ..scale(px * 1.2)
        ..translate(5.5, 8);
      p.s.palazzo ? _schnallenschuh(Stift(c, 4)) : _schuh(Stift(c, 4));
    });
  }

  final Laufplan p;
  final Color haar, haut, kleid;
  late final ui.Image grund, schuhbild;
  final kacheln = <String, ui.Image>{};

  void dispose() {
    grund.dispose();
    schuhbild.dispose();
    for (final b in kacheln.values) {
      b.dispose();
    }
  }

  static const _wand = Color(0xFF2F4A55), _papier = Color(0xFFEFE4C8), _tinte = Color(0xFF3A3028), _messing = Color(0xFFC9A24E), _kreide = Color(0xFFF7F1E2);

  static Paint _z(Color f, double b) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b;

  /// Unter Möbeln und Türen geht der Boden der Nachbarn weiter.
  String _darunter(Feld f) {
    final zahl = <String, int>{};
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final n = (f.$1 + dx, f.$2 + dy);
      if (p.s.imHaus(n) && 'pts.'.contains(p.s.art(n))) zahl[p.s.art(n)] = (zahl[p.s.art(n)] ?? 0) + 1;
    }
    var best = '.', wie = 0;
    zahl.forEach((a, n) {
      if (n > wie) (best, wie) = (a, n);
    });
    return best;
  }

  void _raum(Canvas c) {
    final r = Offset.zero & p.g;
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(p.boden.center, p.g.longestSide * 0.7, const [Color(0xFF3A3833), Color(0xFF1B1A1A)]));
    final st = Stift(c, 77);
    for (var i = 0; i < 90; i++) {
      st.kreis(Offset(st.z.zwischen(0, p.g.width), st.z.zwischen(0, p.g.height)), st.z.zwischen(0.06, 0.2), const Color(0x12FFFFFF));
    }
  }

  void _waende(Canvas c) {
    final st = Stift(c, 12), w = Laufplan.wand * p.m / p.k, innen = Rect.fromLTWH(0, 0, p.s.breit * 10.0, p.s.hoch * 10.0), a = innen.inflate(w);
    c.drawRect(a.shift(const Offset(1, 1.6)), Paint()
      ..color = const Color(0x8C000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6));
    st.koerper(Path()..addRect(a), p.s.palazzo ? const Color(0xFF9C5A4E) : _wand, h: 0.6);
    // Oben auf der Wand läuft eine Holzleiste.
    c
      ..drawRect(a.deflate(w * 0.34), _z(const Color(0xFFB08A55), w * 0.3))
      ..drawRect(a.deflate(w * 0.2), _z(const Color(0x59FFF2D0), 0.16))
      ..drawRect(innen.inflate(0.3), _z(const Color(0x99000000), 0.6));
    for (final t in p.s.tueren) {
      final x = t.feld.$1 * 10.0, y = p.oben(t) ? -w : innen.bottom, r = Rect.fromLTWH(x + 1, y - 0.1, 8, w + 0.2);
      c
        ..drawRect(r, Paint()..color = const Color(0xFF5E5A50))
        ..drawRect(Rect.fromLTWH(x + 1, p.oben(t) ? -0.7 : innen.bottom, 8, 0.7), Paint()..color = _messing);
      for (final d in [x + 0.3, x + 9.0]) {
        st.koerper(Path()..addRect(Rect.fromLTWH(d, y - 0.3, 0.7, w + 0.6)), const Color(0xFFD9C39A), h: 0.2);
      }
    }
  }

  /// Ein Bodenfeld, zehn mal zehn, wie man es von oben sieht.
  static void kachel(Stift st, String a, int n) {
    final c = st.c;
    const r = Rect.fromLTWH(0, 0, 10, 10);
    switch (a) {
      case 'p':
        // Würfelparkett: vier Quadrate, die Stäbe liegen abwechselnd längs und quer.
        for (var i = 0; i < 4; i++) {
          final x = (i % 2) * 5.0, y = (i ~/ 2) * 5.0, quer = (i % 2 + i ~/ 2).isEven;
          for (var j = 0; j < 4; j++) {
            final s = quer ? Rect.fromLTWH(x, y + j * 1.25, 5, 1.25) : Rect.fromLTWH(x + j * 1.25, y, 1.25, 5), f = misch(const Color(0xFFB27B43), const Color(0xFFD9A565), st.z.naechste());
            c.drawRect(s, Paint()..color = f);
            for (var q = 0; q < 2; q++) {
              final v = st.z.zwischen(0.25, 1);
              c.drawLine(s.topLeft + (quer ? Offset(0.2, v) : Offset(v, 0.2)), s.topLeft + (quer ? Offset(4.8, v + 0.05) : Offset(v + 0.05, 4.8)), _z(const Color(0x2E5A3414), 0.1));
            }
            c.drawRect(s, _z(const Color(0x7A5A3414), 0.12));
          }
        }
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(10, 10), const [Color(0x40FFF4D8), Color(0x00FFF4D8), Color(0x1F3A2008)], const [0, 0.5, 1]));
      case 't':
        c.drawRect(r, Paint()..color = const Color(0xFF2F6673));
        for (final (d, f, b) in const [(4.3, Color(0xFFE2C27A), 0.5), (3.1, Color(0xFF8FC1B4), 0.4), (1.5, Color(0xFFE2C27A), 0.7)]) {
          c.drawPath(vieleck([Offset(5, 5 - d), Offset(5 + d, 5), Offset(5, 5 + d), Offset(5 - d, 5)]), _z(f, b));
        }
        for (final e in const [Offset.zero, Offset(10, 0), Offset(0, 10), Offset(10, 10)]) {
          c.drawCircle(e, 1.3, Paint()..color = const Color(0xFFC98B4A));
        }
        st.koernung(Path()..addRect(r), 150, const Color(0x38FFFFFF), const Color(0x40000000), r: 0.12);
      case 's':
        for (var i = 0; i < 4; i++) {
          final q = Rect.fromLTWH((i % 2) * 5.0, (i ~/ 2) * 5.0, 5, 5).deflate(0.12), hell = (i % 2 + i ~/ 2).isEven;
          c
            ..drawRect(q.inflate(0.12), Paint()..color = const Color(0xFF6D675C))
            ..drawRect(q, Paint()..color = misch(hell ? const Color(0xFFE6DECB) : const Color(0xFF4A565E), const Color(0xFF9A958A), st.z.naechste() * 0.14))
            ..drawLine(q.topLeft + const Offset(0.2, 0.2), q.topRight + const Offset(-0.2, 0.2), _z(const Color(0x66FFFFFF), 0.16));
        }
      case 'd':
        // Drei breite Dielen, und die mittlere ist lose.
        c.drawRect(r, Paint()..color = const Color(0xFF2A1A0E));
        for (var i = 0; i < 3; i++) {
          final q = Rect.fromLTWH(0, i * 3.34, 10, 3.2), lose = i == 1;
          c
            ..save()
            ..translate(5, q.center.dy)
            ..rotate(lose ? 0.06 : 0)
            ..translate(-5, -q.center.dy);
          final d = Path()..addRect(lose ? q.deflate(0.3) : q);
          st.koerper(d, lose ? const Color(0xFFA98258) : const Color(0xFF8C6740), h: lose ? 0.5 : 0);
          for (var j = 0; j < 3; j++) {
            final y = q.top + st.z.zwischen(0.6, 2.7);
            c.drawLine(Offset(0.5, y), Offset(9.5, y + st.z.zwischen(-0.2, 0.2)), _z(const Color(0x40402A14), 0.14));
          }
          for (final x in const [0.9, 9.1]) {
            st.kreis(Offset(x, q.center.dy), lose ? 0.42 : 0.26, const Color(0xFF2C241C));
          }
          c.restore();
        }
      case 'w':
        kachel(st, '.', n);
        final f = st.klecks(const Offset(5, 5.1), 4.3, 3.9, unruhe: 0.16);
        c
          ..drawPath(f, Paint()..shader = ui.Gradient.linear(const Offset(2, 1), const Offset(8, 9), const [Color(0xFF9CCBE0), Color(0xFF3F7C9C)]))
          ..drawPath(f, _z(const Color(0xB3D9F0F8), 0.22))
          ..drawPath(Path()..moveTo(2.6, 4)..quadraticBezierTo(4, 2.3, 6.4, 2.5), _z(const Color(0xCCFFFFFF), 0.4));
      case 'g':
        c.drawRect(r, Paint()..color = const Color(0xFF14171A));
        for (var i = 0; i < 5; i++) {
          final x = 0.8 + i * 2.1;
          st.metall(Path()..addRect(Rect.fromLTWH(x - 0.32, 0, 0.7, 10)), const Color(0xFF8E979C), h: 0.2);
        }
        for (final y in const [0.4, 4.7, 9.0]) {
          st.metall(Path()..addRect(Rect.fromLTWH(0, y, 10, 0.7)), const Color(0xFF9BA4A8), h: 0.3);
        }
      case 'k':
        // Eine Steinstufe, die auf der einen Seite hochkommt, wenn man auf die andere tritt.
        c.drawRect(r, Paint()..color = const Color(0xFF1A1C1E));
        final platte = vieleck(const [Offset(0.3, 1.5), Offset(9.7, 0.6), Offset(9.7, 7.9), Offset(0.3, 9.2)]);
        st
          ..koerper(platte, const Color(0xFFA89F8E), h: 0.9)
          ..koernung(platte, 120, const Color(0x40FFFFFF), const Color(0x40201810), r: 0.14);
        c
          ..drawPath(Path()..moveTo(6.6, 0.9)..lineTo(6.1, 3.2)..lineTo(6.9, 5)..lineTo(6.2, 8.3), _z(const Color(0xB3281E16), 0.26))
          ..drawPath(Path()..moveTo(0.6, 1.8)..lineTo(9.4, 0.95), _z(const Color(0x80FFFFFF), 0.2));
      case 'u':
        // Eine Steinstufe, über der das Hochwasser steht.
        kachel(st, 's', n);
        c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(3, 10), const [Color(0xC42E7F86), Color(0xD61D5562)]));
        for (final (x, y, l) in const [(1.0, 2.2, 3.4), (5.2, 4.4, 3.6), (2.2, 6.8, 3.0), (6.4, 8.6, 2.2)]) {
          c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + l / 4, y - 0.7, x + l / 2, y)..quadraticBezierTo(x + l * 0.75, y + 0.7, x + l, y), _z(const Color(0xA6D9F4F2), 0.26));
        }
      case _:
        // Linoleum, auf dem man nichts hört.
        c.drawRect(r, Paint()..color = n.isEven ? const Color(0xFF7F9088) : const Color(0xFF87988F));
        st.koernung(Path()..addRect(r), 46, const Color(0x40FFFFFF), const Color(0x33203028), r: 0.18);
        if (st.z.naechste() < 0.35) c.drawArc(Rect.fromCircle(center: Offset(st.z.zwischen(2, 8), st.z.zwischen(3, 9)), radius: 2.4), 3.6, 1.1, false, _z(const Color(0x2E203028), 0.3));
    }
  }

  void _matte(Stift st, {required bool oben}) {
    final r = Rect.fromLTWH(0.9, oben ? 0.8 : 1.6, 8.2, 7.6), b = Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5)));
    st.koerper(b, const Color(0xFFA9854E), h: 0.5);
    st.koernung(b, 220, const Color(0x59FFE9B8), const Color(0x66402A10), r: 0.13);
    st.c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.8), const Radius.circular(0.3)), _z(const Color(0xB34A3216), 0.5));
  }

  /// Jedes Feld ist ein Schritt. Wo der Boden wechselt, liegt eine Messingschiene.
  void _fugen(Canvas c) {
    final s = p.s;
    String b(Feld f) => LaufwegSpiel.boeden.contains(s.art(f)) ? s.art(f) : _darunter(f);
    for (var y = 0; y < s.hoch; y++) {
      for (var x = 0; x < s.breit; x++) {
        for (final (n, a, e) in [((x + 1, y), Offset(x * 10 + 10, y * 10), Offset(x * 10 + 10, y * 10 + 10)), ((x, y + 1), Offset(x * 10, y * 10 + 10), Offset(x * 10 + 10, y * 10 + 10))]) {
          if (!s.imHaus(n)) continue;
          final gleich = b((x, y)) == b(n) || 'dwgku'.contains(b((x, y))) || 'dwgku'.contains(b(n));
          c.drawLine(a, e, _z(gleich ? const Color(0x66261A10) : const Color(0x99261A10), gleich ? 0.26 : 1));
          if (!gleich) c.drawLine(a, e, _z(_messing, 0.6));
        }
      }
    }
  }

  void _licht(Canvas c) {
    final m = Offset(p.s.ziel.$1 * 10 + 5, p.s.ziel.$2 * 10 + 5), r = Rect.fromLTWH(0, 0, p.s.breit * 10.0, p.s.hoch * 10.0);
    c
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(m, 58, const [Color(0x38FFE9B0), Color(0x00FFE9B0), Color(0x4D0A1018)], const [0, 0.45, 1]))
      ..drawRect(Rect.fromLTWH(0, 0, r.width, 2.6), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 2.6), const [Color(0x73000000), Color(0x00000000)]))
      ..drawRect(Rect.fromLTWH(0, 0, 2, r.height), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(2, 0), const [Color(0x59000000), Color(0x00000000)]));
  }

  void _moebel(Stift st, String a) {
    final c = st.c;
    void schatten(Path w) => c.drawPath(w.shift(const Offset(0.7, 1.1)), Paint()
      ..color = const Color(0x73000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    switch (a) {
      case 'S':
        // Ein Ohrensessel von oben, über dem eine karierte Decke liegt.
        final lehne = Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(-4.7, -4.6, 4.7, 3.9), topLeft: const Radius.circular(2.6), topRight: const Radius.circular(2.6), bottomLeft: const Radius.circular(1), bottomRight: const Radius.circular(1)));
        schatten(lehne);
        st
          ..koerper(lehne, const Color(0xFF7E4E5E), h: 0.6)
          ..koerper(eckPfad(const Offset(0, 0.9), 5.8, 6, 0.9), const Color(0xFF97606F), h: 0.5);
        final d = Path()..moveTo(-4.1, -4.1)..quadraticBezierTo(0, -5.2, 4.3, -4)..lineTo(4, 2.6)..quadraticBezierTo(2, 3.6, 0.4, 2.7)..quadraticBezierTo(-2, 3.9, -4.3, 2.4)..close();
        st.koerper(d, const Color(0xFFCDBB8E), h: 0.5);
        c
          ..save()
          ..clipPath(d);
        for (var i = -4; i < 5; i++) {
          c
            ..drawLine(Offset(i * 1.5, -6), Offset(i * 1.5 + 0.3, 5), _z(i.isEven ? const Color(0x99506C5A) : const Color(0x66A0643C), i.isEven ? 0.6 : 0.2))
            ..drawLine(Offset(-6, i * 1.5), Offset(6, i * 1.5 + 0.2), _z(i.isEven ? const Color(0x99506C5A) : const Color(0x66A0643C), i.isEven ? 0.6 : 0.2));
        }
        c
          ..drawPath(Path()..moveTo(-3, -1.8)..quadraticBezierTo(0, -0.6, 3.1, -1.7), _z(const Color(0x4D2A2010), 0.5))
          ..restore();
        for (var i = 0; i < 9; i++) {
          final x = -3.8 + i * 0.95;
          c.drawLine(Offset(x, 2.8 + 0.4 * math.sin(i * 1.9)), Offset(x + 0.1, 3.8 + 0.4 * math.sin(i * 1.9)), _z(const Color(0xFFCDBB8E), 0.24));
        }
      case 'F':
        schatten(kreisPfad(Offset.zero, 3.4));
        st.koerper(kreisPfad(Offset.zero, 2.4), const Color(0xFFB4693F), h: 0.4);
        for (var i = 0; i < 11; i++) {
          final w = i * 2 * math.pi / 11 + 0.2, l = i.isEven ? 4.9 : 3.9, v = Offset(math.cos(w), math.sin(w)), q = Offset(-v.dy, v.dx), f = i.isEven ? const Color(0xFF5E9A5C) : const Color(0xFF7DB26C);
          for (var j = 1; j < 7; j++) {
            final m = v * (l * j / 7), b = 1.15 * (1 - j / 8);
            c
              ..drawLine(m, m + v * 0.7 + q * b, _z(f, 0.44))
              ..drawLine(m, m + v * 0.7 - q * b, _z(ton(f, -0.18), 0.44));
          }
          c.drawLine(Offset.zero, v * l, _z(ton(f, -0.3), 0.2));
        }
      case 'K':
        final k = eckPfad(Offset.zero, 8, 7.4, 0.3);
        schatten(k);
        st.koerper(k, const Color(0xFFA97E4A), h: 0.6);
        for (var i = 0; i < 4; i++) {
          c.drawLine(Offset(-3.9, -1.9 + i * 1.85 - 0.9), Offset(3.9, -1.9 + i * 1.85 - 0.9), _z(const Color(0x8C4A3014), 0.2));
        }
        st
          ..koerper(eckPfad(const Offset(-3, 0), 1.3, 7.4), const Color(0xFFC39A62), h: 0.2)
          ..koerper(eckPfad(const Offset(3, 0), 1.3, 7.4), const Color(0xFFC39A62), h: 0.2);
      case 'T':
        schatten(kreisPfad(Offset.zero, 4.1));
        st
          ..koerper(kreisPfad(Offset.zero, 4.1), const Color(0xFF8A5A34), h: 0.6)
          ..koerper(kreisPfad(const Offset(-0.6, 0.3), 2.5), const Color(0xFFF1ECDD), h: 0.2)
          ..koerper(kreisPfad(const Offset(0.7, -0.7), 1.4), const Color(0xFFFBF8EE), h: 0.4)
          ..kreis(const Offset(0.7, -0.7), 1.05, const Color(0xFF6A4326));
        c.drawArc(Rect.fromCircle(center: const Offset(2.3, -1.3), radius: 0.6), -2, 4, false, _z(const Color(0xFFFBF8EE), 0.36));
      case 'L':
        c.drawCircle(Offset.zero, 9, Paint()..shader = ui.Gradient.radial(Offset.zero, 9, const [Color(0x80FFE3A0), Color(0x00FFE3A0)]));
        schatten(kreisPfad(Offset.zero, 3.3));
        st
          ..koerper(kreisPfad(Offset.zero, 3.4), const Color(0xFFE7B65C), h: 0.5)
          ..kreis(Offset.zero, 1.7, const Color(0xFFFFF2C8));
        for (var i = 0; i < 12; i++) {
          final w = i * math.pi / 6;
          c.drawLine(Offset.fromDirection(w, 1.8), Offset.fromDirection(w, 3.3), _z(const Color(0x66865A1C), 0.2));
        }
      case 'C':
        // Eine Studiokamera von oben, sie schaut zum Sessel.
        c.drawPath(Path()..moveTo(-1, 3)..cubicTo(-5, 5, -1, 6, -6, 5.6), _z(const Color(0xCC16181A), 0.6));
        for (var i = 0; i < 3; i++) {
          final w = math.pi / 2 + i * 2 * math.pi / 3, e = Offset.fromDirection(w, 4.2);
          c.drawLine(Offset.zero, e, _z(const Color(0xFF3A4044), 1.1));
          st.koerper(kreisPfad(e, 0.9), const Color(0xFF22262A), h: 0.4);
        }
        c
          ..save()
          ..rotate(0.75);
        schatten(eckPfad(const Offset(0, 0.4), 4.4, 6.6, 0.5));
        st
          ..koerper(eckPfad(const Offset(0, 0.6), 4.4, 6.4, 0.5), const Color(0xFF6E8088), h: 0.6)
          ..koerper(eckPfad(const Offset(0, -3.4), 2.2, 2.2, 0.3), const Color(0xFF2A3034), h: 0.4)
          ..koerper(eckPfad(const Offset(0, -4.6), 3, 0.7, 0.2), const Color(0xFF3A4247), h: 0.2)
          ..koerper(eckPfad(const Offset(0, 3.2), 3, 1.3, 0.3), const Color(0xFF1B1F22), h: 0.2)
          ..kreis(const Offset(1.3, -1.6), 0.4, const Color(0xFFE8574A));
        c.restore();
      case 'P':
        // Jemand sitzt auf einem Hocker und schaut zu, einen Brief auf dem Schoß.
        final leib = Path()..addOval(const Rect.fromLTRB(-3.7, -2.6, 3.7, 2.4));
        schatten(ovalPfad(const Offset(0, 0.6), 7.6, 6.6));
        st
          ..koerper(ovalPfad(const Offset(0, 2.2), 6, 4.6), ton(kleid, -0.14), h: 0.4)
          ..koerper(leib, kleid, h: 0.5);
        for (final x in const [-1.0, 1.0]) {
          st.koerper(Path()..addPath(gedreht(eckPfad(Offset.zero, 1.5, 4, 0.7), x * -0.6, Offset(x * 2.3, 1.7)), Offset.zero), haut, h: 0.3);
        }
        st.papier(gedreht(eckPfad(Offset.zero, 3, 2.3), 0.1, const Offset(0, 3.5)), const Color(0xFFF7F0DC), h: 0.3);
        for (var i = 0; i < 3; i++) {
          c.drawLine(Offset(-1, 3 + i * 0.5), Offset(1 - i * 0.3, 3.1 + i * 0.5), _z(const Color(0x8C3A3A6A), 0.14));
        }
        st
          ..koerper(ovalPfad(const Offset(0, 0.1), 3.2, 3.4), haut, h: 0.4)
          ..koerper(Path()..addOval(const Rect.fromLTRB(-2.2, -3, 2.2, 0.9)), haar, h: 0.3)
          ..koerper(kreisPfad(const Offset(0, -2), 1.25), ton(haar, 0.1), h: 0.3);
        for (var i = -2; i < 3; i++) {
          c.drawArc(Rect.fromLTRB(-1.9 + i * 0.1, -2.8, 1.9 + i * 0.1, 2.4), -math.pi / 2 + i * 0.36 - 0.1, 0.2, false, _z(ton(haar, -0.3), 0.2));
        }
      case _:
        break;
    }
  }

  void _schild(Canvas c, Lauftuer t) {
    final r = p.tuerschild(t), st = Stift(c, t.nr), b = Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.16 * p.m), Radius.circular(0.7 * p.m)));
    st.koerper(b, const Color(0xFFF1E6C6), h: 0.35);
    c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.5 * p.m), Radius.circular(0.4 * p.m)), _z(const Color(0xFFB08A3E), 0.16 * p.m));
    maleText(c, t.name, r.center, math.min(2.2 * p.m, (r.width - 1.6 * p.m) / math.max(3, t.name.length * 0.56)), _tinte, dick: FontWeight.w700, zeilen: 1);
  }

  /// Ein Halbschuh von oben, die Spitze nach oben.
  static void _schuh(Stift st) {
    final c = st.c;
    const leder = Color(0xFF9A5B30);
    final sohle = Path()..moveTo(0, -7.4)..cubicTo(3.6, -7.4, 4.1, -3.4, 3.5, -0.4)..cubicTo(3.1, 1.4, 3.1, 3, 3.2, 4.6)..cubicTo(3.2, 7.4, -3.2, 7.4, -3.2, 4.6)..cubicTo(-3.1, 3, -3.1, 1.4, -3.5, -0.4)..cubicTo(-4.1, -3.4, -3.6, -7.4, 0, -7.4)..close();
    st
      ..koerper(sohle, const Color(0xFF2E2018), h: 0.5)
      ..koerper(sohle.transform((Matrix4.identity()..scaleByDouble(0.88, 0.92, 1, 1)).storage), leder, h: 0.4, glanz: 0.3);
    // Der Einstieg, die Zunge und die Schnürsenkel.
    c
      ..drawPath(Path()..addOval(const Rect.fromLTRB(-2, 0.6, 2, 5.9)), Paint()..color = const Color(0xFF1C120B))
      ..drawPath(Path()..addOval(const Rect.fromLTRB(-1.6, 2.4, 1.6, 5.7)), Paint()..color = const Color(0xFFCBB187));
    st.koerper(eckPfad(const Offset(0, -0.8), 2.4, 4, 0.8), const Color(0xFFB4713E), h: 0.2);
    for (var i = 0; i < 4; i++) {
      final y = -2.3 + i * 0.95;
      c
        ..drawLine(Offset(-1.5, y), Offset(1.5, y + 0.4), _z(const Color(0xFFF2E6CC), 0.3))
        ..drawLine(Offset(1.5, y), Offset(-1.5, y + 0.4), _z(const Color(0xFFF2E6CC), 0.3));
    }
    c
      ..drawPath(Path()..moveTo(-2.8, -3.9)..quadraticBezierTo(0, -2.8, 2.8, -3.9), _z(const Color(0x8C3A1E0C), 0.24))
      ..drawPath(Path()..moveTo(-1.6, -5.9)..quadraticBezierTo(-2.4, -5, -2.3, -4.2), _z(const Color(0xB3FFE6C4), 0.4));
  }

  /// Ein Stiefelschuh von früher: schwarzes Leder, silberne Schnalle, Eisen am Absatz.
  static void _schnallenschuh(Stift st) {
    final c = st.c;
    const leder = Color(0xFF3A2C2A);
    final sohle = Path()..moveTo(0, -7.6)..cubicTo(3.2, -7.6, 3.8, -3.6, 3.4, -0.4)..cubicTo(3, 1.4, 3, 3, 3.1, 4.8)..cubicTo(3.1, 7.4, -3.1, 7.4, -3.1, 4.8)..cubicTo(-3, 3, -3, 1.4, -3.4, -0.4)..cubicTo(-3.8, -3.6, -3.2, -7.6, 0, -7.6)..close();
    st
      ..koerper(sohle, const Color(0xFF14100E), h: 0.5)
      ..koerper(sohle.transform((Matrix4.identity()..scaleByDouble(0.88, 0.92, 1, 1)).storage), leder, h: 0.4, glanz: 0.5);
    c
      ..drawPath(Path()..addOval(const Rect.fromLTRB(-2.1, 0.8, 2.1, 6)), Paint()..color = const Color(0xFF0C0908))
      ..drawPath(Path()..addOval(const Rect.fromLTRB(-1.6, 2.4, 1.6, 5.7)), Paint()..color = const Color(0xFF8C4A42))
      ..drawArc(const Rect.fromLTRB(-2.7, 2.2, 2.7, 7), 0.5, 2.14, false, _z(const Color(0xFFB9C0C4), 0.6));
    st
      ..koerper(eckPfad(const Offset(0, -1.2), 5.4, 1.7, 0.5), ton(leder, 0.1), h: 0.2)
      ..metall((Path()..fillType = PathFillType.evenOdd..addPath(eckPfad(const Offset(0, -1.2), 3.2, 2.6, 0.5), Offset.zero)..addPath(eckPfad(const Offset(0, -1.2), 2, 1.4, 0.3), Offset.zero)), const Color(0xFFD5DADC), h: 0.4);
    c.drawPath(Path()..moveTo(-1.5, -6.1)..quadraticBezierTo(-2.3, -5.2, -2.2, -4.2), _z(const Color(0x99FFFFFF), 0.4));
  }

  /// Der Schuh in der Hand. [hoch] ist, wie weit er über dem Boden schwebt, von 0 bis 1.
  void schuh(Canvas c, Offset o, double w, double hoch, {double g = 1}) {
    final q = Rect.fromCenter(center: Offset.zero, width: 11, height: 16);
    void bild(Paint a) => c.drawImageRect(schuhbild, Rect.fromLTWH(0, 0, schuhbild.width.toDouble(), schuhbild.height.toDouble()), q, a..filterQuality = FilterQuality.medium);
    for (final licht in const [false, true]) {
      c
        ..save()
        ..translate(o.dx + (licht ? 0 : (0.5 + 1.4 * hoch) * p.k), o.dy + (licht ? -3.4 * hoch : 0.8 + 1.2 * hoch) * p.k)
        ..rotate(w)
        ..scale(p.k * 0.62 * g * (1 + 0.16 * hoch));
      bild(licht ? Paint() : (Paint()..colorFilter = ColorFilter.mode(Color.fromRGBO(0, 0, 0, 0.42 - 0.2 * hoch), BlendMode.srcIn)));
      c.restore();
    }
  }

  /// Ein Abdruck aus Kreide, rechts vom Weg, damit Hin und Zurück nebeneinander liegen.
  void abdruck(Canvas c, Feld f, double w, int nr, {required bool heim, double da = 1, bool blass = false}) {
    final o = p.mitte(f);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(p.k)
      ..rotate(w)
      ..translate(2.3, 0)
      ..scale(0.44 * (1.5 - 0.5 * da));
    final a = Paint()..color = (heim ? const Color(0xFFBFE6F2) : _kreide).withValues(alpha: (blass ? 0.45 : 0.95) * da);
    c
      ..drawPath(Path()..addOval(const Rect.fromLTRB(-2.5, -7, 2.5, 1.2)), a)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-2, 2.4, 2, 6.4), const Radius.circular(1.5)), a);
    c.restore();
  }

  /// Der Kreidekreis, an dem man stehen bleibt.
  void ziel(Canvas c, double t, {required bool da}) {
    final o = p.mitte(p.s.ziel), k = p.k, r = (da ? 4.1 : 3.8 + 0.3 * math.sin(t * 3)) * k;
    c.drawCircle(o, r, _z(const Color(0x66000000), 0.9 * k));
    for (var i = 0; i < 12; i++) {
      c.drawArc(Rect.fromCircle(center: o, radius: r), i * math.pi / 6 + (da ? 0 : t * 0.4), 0.36, false, _z(_kreide.withValues(alpha: 0.95), 0.6 * k));
    }
  }

  void leuchten(Canvas c, Rect r, double t, {Color farbe = const Color(0xFFFFE08A)}) {
    final a = 0.6 + 0.4 * math.sin(t * 5), f = RRect.fromRectAndRadius(r.inflate(0.3), Radius.circular(0.9 * p.m));
    c
      ..drawRRect(f, Paint()..color = farbe.withValues(alpha: 0.2 * a))
      ..drawRRect(f, _z(farbe.withValues(alpha: a), 0.55 * p.m));
  }

  /// Ein Papierstreifen mit Schritten. [bis]: So viele sind schon da, [laeuft]: Der gerade klingt.
  void streifen(Canvas c, Rect r, String klang, {required bool telefon, required String zahl, required int laengste, double laeuft = -1, bool gut = false, bool leer = false, double puls = 0}) {
    final m = p.m, st = Stift(c, telefon ? 6 : 7), b = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(0.8 * m)));
    c
      ..drawPath(b.shift(Offset(0.3 * m, 0.6 * m)), Paint()..color = const Color(0x66000000))
      ..drawPath(b, Paint()..color = telefon ? _papier : const Color(0xFFDCE3DC))
      ..drawPath(b, _z(gut ? const Color(0xFF3E8A62) : const Color(0x66715C3A), (gut ? 0.5 : 0.18) * m));
    final kn = p.knopf(r), o = kn.center, rad = kn.width / 2;
    if (!leer) {
      st.koerper(kreisPfad(o, rad), telefon ? const Color(0xFF2F4A55) : const Color(0xFF7A5636), h: 0.4);
      if (telefon) {
        p.s.palazzo ? _ohr(c, o, rad * 0.66, laeuft >= 0) : _hoerer(c, o, rad * 0.62, laeuft >= 0);
      } else {
        zeichenSpielen(c, o + Offset(rad * 0.06, 0), rad * 0.42, Paint()..color = _papier);
      }
    } else {
      schuh(c, o, 0.5, 0, g: rad / (p.k * 6.4));
    }
    final pause = klang.indexOf('|');
    for (var i = 0; i < klang.length; i++) {
      final q = p.schritt(r, klang, i, laengste), jetzt = laeuft >= 0 && laeuft.floor() == i, neu = i == klang.length - 1 ? puls : 0.0;
      if (i == pause) {
        // Hier blieb jemand stehen.
        c
          ..drawCircle(q.center, q.width * 0.42, _z(_tinte.withValues(alpha: 0.75), 0.24 * m))
          ..drawRect(Rect.fromLTWH(q.center.dx - q.width * 0.17, q.center.dy - q.width * 0.19, q.width * 0.11, q.width * 0.38), Paint()..color = _tinte)
          ..drawRect(Rect.fromLTWH(q.center.dx + q.width * 0.06, q.center.dy - q.width * 0.19, q.width * 0.11, q.width * 0.38), Paint()..color = _tinte);
        continue;
      }
      final a = klang[i], e = q.inflate((jetzt ? 0.12 : 0.1 * neu) * q.width);
      if (a == '.') {
        c.drawRRect(RRect.fromRectAndRadius(e.deflate(e.width * 0.12), Radius.circular(0.4 * m)), _z(_tinte.withValues(alpha: 0.28), 0.16 * m));
        continue;
      }
      final bild = kacheln[a]!;
      c
        ..drawRect(e.shift(Offset(0.12 * m, 0.24 * m)), Paint()..color = const Color(0x59000000))
        ..drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), e, Paint()..filterQuality = FilterQuality.medium)
        ..drawRect(e, _z(jetzt ? const Color(0xFFFFFFFF) : const Color(0x8C2A1C10), (jetzt ? 0.4 : 0.14) * m));
      final h = Path()..addRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: e.center, width: e.width * 0.42, height: e.width * 0.5), topLeft: Radius.circular(e.width * 0.05), topRight: Radius.circular(e.width * 0.05), bottomLeft: Radius.circular(e.width * 0.2), bottomRight: Radius.circular(e.width * 0.2)));
      c
        ..drawPath(h, Paint()..color = const Color(0xE6241812))
        ..drawPath(h, _z(const Color(0x99FFFFFF), 0.12 * m));
    }
    if (zahl.isNotEmpty) maleText(c, zahl, Offset(r.right - (1.2 + zahl.length * 0.62) * m, r.center.dy), 2.7 * m, gut ? const Color(0xFF2E7450) : _tinte, schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w800, zeilen: 1);
  }

  /// Ein Ohr, und Wellen, solange es etwas hört.
  static void _ohr(Canvas c, Offset o, double r, bool klingt) {
    c
      ..save()
      ..translate(o.dx - (klingt ? r * 0.18 : 0), o.dy)
      ..scale(r / 5);
    final a = Path()..moveTo(-1.4, 4.4)..cubicTo(-3.4, 2.4, -3.8, -4.6, 0.4, -4.6)..cubicTo(4.2, -4.6, 3.9, -0.4, 2.2, 1)..cubicTo(1, 2, 1.4, 4.8, -0.4, 4.9)..cubicTo(-0.9, 4.9, -1.2, 4.7, -1.4, 4.4)..close();
    c
      ..drawPath(a, Paint()..color = const Color(0xFFF1D2B6))
      ..drawPath(Path()..moveTo(-1.2, -1)..cubicTo(-1.4, -3.4, 2.3, -3.4, 2.1, -1.2)..cubicTo(2, 0, 0.4, 0.2, 0.4, 1.6), _z(const Color(0xFFA9745A), 0.7));
    if (klingt) {
      for (var i = 0; i < 2; i++) {
        c.drawArc(Rect.fromCircle(center: const Offset(3, 0), radius: 2.6 + i * 1.7), -0.8, 1.6, false, _z(const Color(0xFFF1E6C6), 0.7));
      }
    }
    c.restore();
  }

  /// Ein Telefonhörer, und Wellen, solange er etwas hören lässt.
  static void _hoerer(Canvas c, Offset o, double r, bool klingt) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.75)
      ..scale(r);
    final a = Paint()..color = _papier;
    c
      ..drawPath(Path()..moveTo(-1, 0.05)..quadraticBezierTo(0, -0.95, 1, 0.05)..lineTo(0.72, 0.22)..quadraticBezierTo(0, -0.42, -0.72, 0.22)..close(), a)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.12, -0.05, -0.42, 0.6), const Radius.circular(0.2)), a)
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(0.42, -0.05, 1.12, 0.6), const Radius.circular(0.2)), a);
    if (klingt) {
      for (final d in const [0.35, 0.65]) {
        c.drawArc(Rect.fromCircle(center: const Offset(-0.77, 0.6), radius: d), 0.4, 2.3, false, _z(const Color(0xFFFFE08A), 0.13));
      }
    }
    c.restore();
  }
}
