import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../handgriff.dart';
import '../landkarte_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Eine alte Karte im Rahmen und darunter (quer: daneben) die Schilder mit den Zeichen.
class Kartenplan {
  Kartenplan(Rect frei, this.g, int n) {
    hoch = frei.height > frei.width * 0.9;
    final b = g.width;
    if (hoch) {
      k = math.min(b / 57, g.height / 123.5);
      const seite = 50.0;
      m = seite * k / 64;
      bild = Rect.fromLTWH((b - seite * k) / 2, frei.top + 3.4 * k, seite * k, seite * k);
    } else {
      k = math.min(b / 123.5, g.height / 57);
      const seite = 47.0;
      m = seite * k / 64;
      bild = Rect.fromLTWH(b / 2 - 1.6 * k, (g.height - seite * k) / 2 + 0.4 * k, seite * k, seite * k);
    }
    // Die Schilder: drei nebeneinander, wenn es mehr als sechs sind, vier.
    final je = n > 6 ? 4 : 3, weit = 52 * k, kb = (weit - (je - 1) * k) / je, kh = 10.8 * k, links = hoch ? (b - weit) / 2 : bild.left - 4.6 * k - weit, oben = hoch ? bild.bottom + 5 * k : bild.top + 9.6 * k;
    for (var i = 0; i < n; i++) {
      final r = i ~/ je, inReihe = math.min(je, n - r * je), rein = (weit - inReihe * kb - (inReihe - 1) * k) / 2;
      schilder.add(Rect.fromLTWH(links + rein + (i % je) * (kb + k), oben + r * (kh + 1.2 * k), kb, kh));
    }
  }

  final Size g;
  late final bool hoch;

  /// Einheiten der Szene je gezeichneter Einheit, und je Einheit der Karte.
  late final double k, m;

  /// Was hinter dem Glas zu sehen ist: oben sechs Einheiten Zeitung, darunter die Karte.
  late final Rect bild;
  final schilder = <Rect>[];
  static const zeitung = 6.0;

  Offset zu(Offset karte) => Offset(bild.left + karte.dx * m, bild.top + (karte.dy + zeitung) * m);
  Offset von(Offset szene) => Offset((szene.dx - bild.left) / m, (szene.dy - bild.top) / m - zeitung);

  static double teil(Size g) => 0.42;
}

abstract final class Kartenmaler {
  static const papier = Color(0xFFF2E4C0), tinte = Color(0xFF4A3423), _schiene = Color(0xFF3A2E2A), _pfad = Color(0xFF9A5230), _wasser = Color(0xFF5E9DBB), golden = Color(0xFFFFD98A);
  static const _w = LandkarteSpiel.breit, _h = LandkarteSpiel.hoch;

  // ------------------------------------------------------------- Der Raum

  static void raum(Canvas c, Kartenplan p) {
    final g = p.g, s = Stift(c, 3101), k = p.k, r = p.bild;
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, g.height), const [Color(0xFF3B4B46), Color(0xFF2B3733)]));
    // Kacheln, wie sie in jedem kleinen Bahnhof hängen.
    final kachel = 7.6 * k, oben = p.hoch ? r.bottom + 3.4 * k : g.height * 0.7;
    for (var j = 0; oben + j * kachel * 0.62 < g.height; j++) {
      for (var i = -1; i * kachel < g.width + kachel; i++) {
        s.koerper(eckPfad(Offset((i + (j.isOdd ? 0.5 : 0)) * kachel + kachel / 2, oben + (j + 0.5) * kachel * 0.62), kachel - 0.4 * k, kachel * 0.62 - 0.4 * k, 0.3 * k), ton(const Color(0xFF4A625A), s.z.zwischen(-0.08, 0.06)), h: 0, glanz: 0.12, tief: 0.14, kante: 0.1);
      }
    }
    c.drawRect(Rect.fromLTRB(0, oben - 1.1 * k, g.width, oben), Paint()..color = const Color(0xFF6B4A30));
    // Lampenlicht von oben auf die Karte.
    c.drawRect(Offset.zero & g, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(r.center - Offset(0, r.height * 0.4), r.height * 1.1, const [Color(0x40FFE0A0), Color(0x00FFE0A0)]));
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(r.center, g.longestSide * 0.7, const [Color(0x00000000), Color(0x99060808)], const [0.35, 1]));
    // Der Rahmen.
    final a = r.inflate(2.3 * k);
    s.schatten(Path()..addRect(a), h: 1.4 * k, staerke: 0.6);
    for (final x in [
      [a.topLeft, a.topRight, r.topRight, r.topLeft],
      [a.bottomLeft, a.bottomRight, r.bottomRight, r.bottomLeft],
      [a.topLeft, r.topLeft, r.bottomLeft, a.bottomLeft],
      [a.topRight, r.topRight, r.bottomRight, a.bottomRight],
    ]) {
      maleHolz(s, vieleck(x), const Color(0xFF7A5232), h: 0.2);
    }
    s.linie(Path()..addRect(r.inflate(0.4 * k)), const Color(0xFFC79A3F), 0.32 * k);
  }

  /// Was hinter der Karte klebt: eine alte Zeitung.
  static void zeitungsrand(Canvas c) {
    final s = Stift(c, 3102);
    c.drawRect(const Rect.fromLTWH(0, -Kartenplan.zeitung, _w, 10), Paint()..color = const Color(0xFFCFC7B2));
    for (var x = 1.0; x < _w; x += 10.6) {
      for (var y = -5.6; y < 0.4; y += 0.72) {
        s.strich(Offset(x, y), Offset(x + s.z.zwischen(7.6, 9.4), y), const Color(0x774A4640), 0.22);
      }
      s.strich(Offset(x + 9.95, -6), Offset(x + 9.95, 0), const Color(0x554A4640), 0.1);
    }
  }

  // ------------------------------------------------------------- Die Karte

  /// Die ganze Karte in ihren eigenen Einheiten. [lebendig]: Was sich darauf bewegen wird, fehlt dann.
  static void karte(Canvas c, LandkarteSpiel spiel, {required bool lebendig}) {
    final s = Stift(c, 3103 + spiel.szene.ganz('samen')), z = s.z;
    const blatt = Rect.fromLTWH(0, 0, _w, _h);
    s.schatten(Path()..addRect(blatt), h: 0.7, staerke: 0.7);
    c
      ..save()
      ..clipRect(blatt)
      ..drawRect(blatt, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, _h), const [Color(0xFFBFDDE2), Color(0xFFF4E6BF)], const [0, 0.32]));
    _berge(c, s);
    // Hügel, einer vor dem anderen.
    const gruen = [Color(0xFF9DBB7C), Color(0xFFABC67F), Color(0xFFB9CC82), Color(0xFFC4D088), Color(0xFFCFD690), Color(0xFFD6D898)];
    for (final (i, f) in gruen.indexed) {
      final y = 14.0 + i * 7.6, p = Path()..moveTo(-2, y + z.zwischen(-1.5, 1.5));
      for (var x = -2.0; x < _w + 2; x += 16) {
        p.quadraticBezierTo(x + 8, y + z.zwischen(-3.6, 2.2), x + 16, y + z.zwischen(-1.6, 1.6));
      }
      p
        ..lineTo(_w + 2, _h + 2)
        ..lineTo(-2, _h + 2)
        ..close();
      s
        ..koerper(p, f, h: 0.3, glanz: 0.1, tief: 0.08, kante: 0)
        ..linie(p, ton(f, 0.3).withValues(alpha: 0.6), 0.3);
    }
    _felder(c, s, spiel);
    for (final x in spiel.zeichen) {
      switch (x.art) {
        case 'ente':
          for (final o in x.orte) {
            _see(c, s, o);
          }
        case 'boot' when x.weg.isNotEmpty:
          final w = _zug(x.weg);
          s
            ..linie(w, const Color(0xFFE9DDB0), 3.2)
            ..linie(w, _wasser, 2.5)
            ..linie(w.shift(const Offset(-0.2, -0.3)), ton(_wasser, 0.35), 0.5);
      }
    }
    for (final x in spiel.zeichen) {
      if (x.weg.isEmpty || x.art == 'boot') continue;
      linie(c, x.art, x.weg);
    }
    _baeume(c, s, spiel);
    for (final x in spiel.zeichen) {
      for (final o in x.orte) {
        switch (x.art) {
          case 'huette' || 'kirche':
            figur(c, x.art, o, 1);
          case 'ente' || 'hirsch' when !lebendig:
            figur(c, x.art, o, 1);
        }
      }
    }
    if (spiel.szene.text('ort').split(',') case [final x, final y, final name]) {
      final o = Offset(double.parse(x), double.parse(y));
      s
        ..kreis(o, 1.35, const Color(0x99FBF1D6))
        ..kreis(o, 0.95, const Color(0xCCC9583A))
        ..kreis(o + const Offset(0.35, -0.2), 0.45, const Color(0x99F4E6C4));
      maleText(c, name, o + const Offset(0, 3), 2.5, tinte);
    }
    // Ein doppelter Strich als Rand, nur oben nicht: Dort fehlt ein Stück.
    for (final (d, b) in const [(1.0, 0.42), (1.8, 0.16)]) {
      s.linie(Path()
        ..moveTo(d, -1)
        ..lineTo(d, _h - d)
        ..lineTo(_w - d, _h - d)
        ..lineTo(_w - d, -1), tinte.withValues(alpha: 0.75), b);
    }
    // Falten.
    for (final x in const [21.3, 42.6]) {
      c.drawRect(Rect.fromLTRB(x - 0.7, 0, x + 0.7, _h), Paint()..shader = ui.Gradient.linear(Offset(x - 0.7, 0), Offset(x + 0.7, 0), const [Color(0x00000000), Color(0x223A2A18), Color(0x44FFFFFF), Color(0x00FFFFFF)], const [0, 0.48, 0.52, 1]));
    }
    c.restore();
    s.strich(Offset.zero, const Offset(_w, 0), const Color(0xCCFFF8E6), 0.2);
  }

  static Path _zug(List<Offset> p) {
    final w = Path()..moveTo(p.first.dx, p.first.dy);
    for (final o in p.skip(1)) {
      w.lineTo(o.dx, o.dy);
    }
    return w;
  }

  static void _berge(Canvas c, Stift s) {
    final z = s.z;
    for (final (reihe, f, unten) in const [(0, Color(0xFF9FB4C4), 15.0), (1, Color(0xFF7F97AC), 18.5)]) {
      for (var i = 0; i < 6; i++) {
        final x = i * 12.6 + (reihe == 0 ? 0 : 6.5) + z.zwischen(-2, 2), hoch = unten - z.zwischen(reihe == 0 ? 14 : 9, reihe == 0 ? 21 : 15.5), b = z.zwischen(8, 11.5);
        final spitze = Offset(x, hoch), links = Offset(x - b, unten + 3), rechts = Offset(x + b, unten + 3), knick = Offset(x + b * 0.14, hoch + (unten - hoch) * 0.5), fuss = Offset(x - b * 0.16, unten + 3);
        s
          ..koerper(vieleck([links, spitze, rechts]), f, h: 0.2, glanz: 0.22, tief: 0, kante: 0)
          ..koerper(vieleck([spitze, rechts, fuss, knick]), ton(f, -0.24), h: 0, glanz: 0, tief: 0.1, kante: 0);
        // Schnee mit einem gezackten Rand.
        final h = unten + 3 - hoch, sch = h * 0.36;
        Offset auf(double t, bool l) => Offset.lerp(spitze, l ? links : rechts, t)!;
        s
          ..koerper(vieleck([spitze, auf(0.36, false), Offset(x + b * 0.2, hoch + sch * 0.78), Offset(x + b * 0.08, hoch + sch * 1.1), Offset(x - b * 0.1, hoch + sch * 0.74), Offset(x - b * 0.2, hoch + sch * 1.08), auf(0.3, true)]), const Color(0xFFFDFBF2), h: 0, glanz: 0, tief: 0.06, kante: 0)
          ..koerper(vieleck([spitze, auf(0.36, false), Offset(x + b * 0.2, hoch + sch * 0.78), Offset(x + b * 0.1, hoch + sch * 1.02), Offset(x + b * 0.03, hoch + sch * 0.5)]), const Color(0xFFC9D8E6), h: 0, kante: 0);
      }
    }
  }

  static bool _frei(LandkarteSpiel spiel, Offset o, double linie, double ort) {
    for (final x in spiel.zeichen) {
      for (var i = 0; i < x.weg.length; i += 2) {
        if ((x.weg[i] - o).distance < linie + (x.art == 'boot' ? 0.9 : 0)) return false;
      }
      for (final p in x.orte) {
        final d = o - p;
        if (x.art == 'ente' ? (d.dx / 9.4) * (d.dx / 9.4) + (d.dy / 6.4) * (d.dy / 6.4) < 1 : d.distance < ort) return false;
      }
    }
    if (spiel.szene.text('ort').split(',') case [final x, final y, final name]) {
      final d = o - Offset(double.parse(x), double.parse(y));
      if (d.dx.abs() < name.length * 0.66 + 1.4 && d.dy > -2 && d.dy < 7.6) return false;
    }
    return true;
  }

  static void _felder(Canvas c, Stift s, LandkarteSpiel spiel) {
    final z = s.z;
    for (var i = 0, n = 0; i < 90 && n < 7; i++) {
      final o = Offset(z.zwischen(5, _w - 5), z.zwischen(26, _h - 5));
      if (!_frei(spiel, o, 5.4, 6.5)) continue;
      n++;
      final w = z.zwischen(-0.35, 0.35), f = const [Color(0xFFE2C66A), Color(0xFFCDB45C), Color(0xFFA9BC5E)][z.zwischen(0, 2.99).floor()], b = z.zwischen(6, 8.6), h = z.zwischen(3.2, 4.4);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..skew(-0.35, 0);
      s.koerper(eckPfad(Offset.zero, b, h, 0.4), f, h: 0, glanz: 0.12, tief: 0.08, kante: 0.1);
      for (var y = -h / 2 + 0.5; y < h / 2; y += 0.62) {
        s.strich(Offset(-b / 2 + 0.4, y), Offset(b / 2 - 0.4, y), ton(f, -0.18), 0.14);
      }
      c.restore();
    }
  }

  static void _see(Canvas c, Stift s, Offset o) {
    final p = Path();
    for (var i = 0; i <= 40; i++) {
      final w = i / 40 * 2 * math.pi, r = 1 + 0.09 * math.sin(w * 3 + 1) + 0.05 * math.sin(w * 5);
      final q = o + Offset(math.cos(w) * 8 * r, math.sin(w) * 5 * r);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    s
      ..linie(p, const Color(0xFFEADFB4), 1.3)
      ..koerper(p, _wasser, h: 0, glanz: 0.3, tief: 0.12, kante: 0.2);
    for (var i = 0; i < 9; i++) {
      final a = o + Offset(s.z.zwischen(-5.4, 3.6), s.z.zwischen(-3, 3.4));
      s.linie(Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(a.dx + 0.6, a.dy - 0.4, a.dx + 1.2, a.dy)
        ..quadraticBezierTo(a.dx + 1.8, a.dy + 0.4, a.dx + 2.4, a.dy), const Color(0x99E8F6FA), 0.2);
    }
    for (final x in const [-7.4, -6.7, -6.1, 6.2, 6.9]) {
      final a = o + Offset(x, 2.4 + (x.abs() - 6) * -0.9);
      s
        ..strich(a, a - const Offset(-0.2, 2.6), const Color(0xFF6E8A3E), 0.24)
        ..strich(a - const Offset(-0.18, 2.2), a - const Offset(-0.22, 3), const Color(0xFF7A5230), 0.46);
    }
  }

  static void _baeume(Canvas c, Stift s, LandkarteSpiel spiel) {
    final z = s.z, wald = [
      for (final x in spiel.szene.text('wald').split(';'))
        if (x.split(',') case [final a, final b, final r]) (Offset(double.parse(a), double.parse(b)), double.parse(r)),
    ];
    final orte = <Offset>[];
    for (var i = 0; i < 1500; i++) {
      final o = Offset(z.zwischen(2.6, _w - 2.6), z.zwischen(18, _h - 2.4));
      final dicht = wald.any((w) => (w.$1 - o).distance < w.$2);
      if (!dicht && z.naechste() > 0.06) continue;
      if (orte.any((x) => (x.dx - o.dx).abs() < 1.15 && (x.dy - o.dy).abs() < 0.9) || !_frei(spiel, o, 1.7, 3) || !_frei(spiel, o - const Offset(0, 2.6), 0.6, 2.4)) continue;
      orte.add(o);
    }
    orte.sort((a, b) => a.dy.compareTo(b.dy));
    for (final o in orte) {
      final h = z.zwischen(2.5, 3.9), f = ton(const Color(0xFF4E7B52), z.zwischen(-0.18, 0.16));
      s.kreis(o + const Offset(0.5, 0.1), 0.7, const Color(0x332A3A20));
      s.strich(o, o - Offset(0, h * 0.3), const Color(0xFF6A4A30), 0.34);
      for (final (y, b) in const [(0.16, 1.0), (0.42, 0.78), (0.66, 0.54)]) {
        final u = o - Offset(0, h * y), sp = u - Offset(0, h * 0.42), w = h * 0.4 * b;
        c
          ..drawPath(vieleck([u - Offset(w, 0), sp, u + Offset(w, 0)]), Paint()..color = f)
          ..drawPath(vieleck([u + Offset(w * 0.1, 0), sp, u + Offset(w, 0)]), Paint()..color = ton(f, -0.22));
      }
    }
  }

  // ------------------------------------------------------------- Zeichen

  /// Wie eine Linie auf der Karte und in der Legende aussieht.
  static void linie(Canvas c, String art, List<Offset> weg, {double g = 1}) {
    final s = Stift(c, 3110), p = _zug(weg);
    void striche(double an, double aus, Color f, double b) {
      for (final m in p.computeMetrics()) {
        for (var x = 0.0; x < m.length; x += an + aus) {
          s.linie(m.extractPath(x, math.min(m.length, x + an)), f, b, rund: false);
        }
      }
    }

    switch (art) {
      case 'zug':
        s
          ..linie(p, const Color(0x99FBF3DC), 2.1 * g)
          ..linie(p, _schiene, 1.4 * g);
        striche(1.5 * g, 1.5 * g, const Color(0xFFF6EFDC), 0.7 * g);
      case 'wanderer':
        s.linie(p, const Color(0x66FBF3DC), 1.3 * g);
        striche(1.3 * g, 0.9 * g, _pfad, 0.62 * g);
      case 'boot':
        s
          ..linie(p, _wasser, 2 * g)
          ..linie(p, ton(_wasser, 0.4), 0.5 * g);
      case 'seilbahn':
        s.linie(p, _schiene, 0.34 * g);
        for (final m in p.computeMetrics()) {
          for (var x = 2.0 * g; x < m.length; x += 4.2 * g) {
            s.koerper(eckPfad(m.getTangentForOffset(x)!.position, 1.5 * g, 1.5 * g, 0.2 * g), const Color(0xFFD9A441), h: 0.1, kante: 0.2 * g);
          }
        }
    }
  }

  /// Ein Zeichen, das irgendwo steht oder unterwegs ist. [rechts]: Es sieht nach rechts. [t] bewegt es ein wenig.
  static void figur(Canvas c, String art, Offset o, double q, {bool rechts = true, double t = 0, bool wach = false}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(rechts ? q : -q, q);
    final s = Stift(c, 3111);
    switch (art) {
      case 'huette':
        s
          ..koerper(eckPfad(const Offset(0, 0.5), 3.4, 2.4, 0.1), const Color(0xFFB27A4A), h: 0.3)
          ..koerper(vieleck(const [Offset(-2.4, -0.5), Offset(0, -2.8), Offset(2.4, -0.5)]), const Color(0xFF7A4632), h: 0.2)
          ..koerper(eckPfad(const Offset(-0.8, 0.9), 0.9, 1.6, 0.1), const Color(0xFF5A3A24), h: 0)
          ..koerper(eckPfad(const Offset(0.75, 0.4), 1.1, 1, 0.1), wach ? const Color(0xFFFFE08A) : const Color(0xFF6E7E84), h: 0);
        if (wach) s.hauch(const Offset(0.75, 0.4), 3.4, golden.withValues(alpha: 0.45 + 0.08 * math.sin(t * 5)));
      case 'kirche':
        s
          ..koerper(eckPfad(const Offset(1, 0.6), 3.6, 2.2, 0.1), const Color(0xFFEDE3CC), h: 0.3)
          ..koerper(vieleck(const [Offset(-0.6, -0.5), Offset(0.4, -1.9), Offset(3, -1.9), Offset(3.2, -0.5)]), const Color(0xFF9A5A3C), h: 0.1)
          ..koerper(eckPfad(const Offset(-1.3, -0.4), 1.7, 4.2, 0.1), const Color(0xFFF4ECD8), h: 0.2)
          ..koerper(vieleck(const [Offset(-2.4, -2.4), Offset(-1.3, -5), Offset(-0.2, -2.4)]), const Color(0xFF6A4A5E), h: 0.1)
          ..kreis(const Offset(-1.3, -1.2), 0.42, wach ? const Color(0xFFFFE08A) : const Color(0xFF7E8A90));
        if (wach) s.hauch(const Offset(-1.3, -1.2), 3.4, golden.withValues(alpha: 0.4 + 0.1 * math.sin(t * 4)));
      case 'ente':
        final y = 0.16 * math.sin(t * 3);
        s
          ..koerper(
            Path()
              ..moveTo(-2.5, -0.9 + y)
              ..quadraticBezierTo(-1.8, 1.2 + y, 0, 1.1 + y)
              ..quadraticBezierTo(2, 1.1 + y, 1.8, -0.5 + y)
              ..quadraticBezierTo(0.6, -1.1 + y, -0.4, -0.7 + y)
              ..quadraticBezierTo(-1.6, -0.2 + y, -2.5, -0.9 + y)
              ..close(),
            const Color(0xFFC9A26A),
            h: 0.2,
          )
          ..koerper(ovalPfad(Offset(-0.2, 0.1 + y), 2, 1.1), const Color(0xFFE6CFA0), h: 0)
          ..koerper(kreisPfad(Offset(1.5, -1.5 + y), 0.92), const Color(0xFF3F7A5C), h: 0.1)
          ..strich(Offset(0.95, -0.75 + y), Offset(1.9, -0.75 + y), const Color(0xFFF8F2E2), 0.28)
          ..koerper(vieleck([Offset(2.2, -1.8 + y), Offset(3.5, -1.35 + y), Offset(2.25, -1.1 + y)]), const Color(0xFFE9A53A), h: 0)
          ..kreis(Offset(1.75, -1.75 + y), 0.16, const Color(0xFF14181E));
      case 'hirsch':
        const f = Color(0xFFA36C42);
        final n = 0.12 * math.sin(t * 2);
        for (final x in const [-1.4, -0.9, 0.9, 1.4]) {
          s.strich(Offset(x, 0.2), Offset(x, 2), ton(f, -0.2), 0.34);
        }
        s
          ..koerper(ovalPfad(const Offset(0, -0.2), 3.6, 1.6), f, h: 0.2)
          ..linie(Path()
            ..moveTo(1.3, -0.5)
            ..lineTo(2 + n, -2), f, 0.8)
          ..koerper(ovalPfad(Offset(2.4 + n, -2.2), 1.4, 0.8), f, h: 0.1)
          ..linie(
            Path()
              ..moveTo(2.1 + n, -2.5)
              ..lineTo(1.7 + n, -4.1)
              ..moveTo(1.9 + n, -3.3)
              ..lineTo(1.2 + n, -3.7)
              ..moveTo(2.2 + n, -2.5)
              ..lineTo(2.9 + n, -4)
              ..moveTo(2.6 + n, -3.3)
              ..lineTo(3.3 + n, -3.5),
            const Color(0xFF6A4A30),
            0.26,
          )
          ..kreis(Offset(2.5 + n, -2.35), 0.13, const Color(0xFF14181E));
      case 'zug':
        s
          ..koerper(eckPfad(Offset.zero, 4.4, 2.1, 0.7), const Color(0xFF3E7A64), h: 0.3)
          ..koerper(eckPfad(const Offset(0, -0.95), 4, 0.4, 0.2), const Color(0xFFE9DEC4), h: 0);
        for (final x in const [-1.4, 0.0, 1.35]) {
          s.koerper(eckPfad(Offset(x, -0.2), 0.95, 0.75, 0.15), const Color(0xFFFFE6A0), h: 0);
        }
        for (final x in const [-1.4, 1.4]) {
          s.kreis(Offset(x, 1.1), 0.5, const Color(0xFF2A2626));
        }
      case 'wanderer':
        final b = 0.5 * math.sin(t * 9);
        s
          ..strich(const Offset(0, -0.6), Offset(b, 1), const Color(0xFF4A5470), 0.5)
          ..strich(const Offset(0, -0.6), Offset(-b, 1), const Color(0xFF3C4560), 0.5)
          ..koerper(eckPfad(const Offset(-0.75, -1.5), 0.9, 1.4, 0.3), const Color(0xFF8A6A3A), h: 0.1)
          ..koerper(eckPfad(const Offset(0, -1.4), 1.1, 1.9, 0.45), const Color(0xFFD07A34), h: 0.1)
          ..strich(Offset(1.15 + b * 0.3, -2), Offset(1.3 + b * 0.5, 1), const Color(0xFF6A4A30), 0.2)
          ..strich(const Offset(0.2, -1.7), Offset(1.15 + b * 0.3, -1.4), const Color(0xFFD07A34), 0.4)
          ..koerper(kreisPfad(const Offset(0.05, -2.95), 0.66), const Color(0xFFE8BE96), h: 0)
          ..koerper(vieleck(const [Offset(-1, -3.2), Offset(-0.5, -4), Offset(0.5, -4), Offset(1.1, -3.2)]), const Color(0xFF55703E), h: 0);
      case 'boot':
        final w = 0.07 * math.sin(t * 2.4);
        c.rotate(w);
        s
          ..koerper(vieleck(const [Offset(-2, 0), Offset(2, 0), Offset(1.3, 1.1), Offset(-1.4, 1.1)]), const Color(0xFF9A6A40), h: 0.2)
          ..strich(const Offset(-0.1, 0), const Offset(-0.1, -3.4), const Color(0xFF5A3A24), 0.24)
          ..koerper(vieleck(const [Offset(0.15, -3.2), Offset(1.8, -0.4), Offset(0.15, -0.4)]), const Color(0xFFF6EFDC), h: 0.1)
          ..koerper(vieleck(const [Offset(-0.35, -2.8), Offset(-1.5, -0.4), Offset(-0.35, -0.4)]), const Color(0xFFE0A24A), h: 0.1);
      case 'seilbahn':
        s
          ..strich(const Offset(0, -1.4), const Offset(0, 0), const Color(0xFF3A2E2A), 0.24)
          ..koerper(eckPfad(const Offset(0, 0.9), 2.1, 1.7, 0.2), const Color(0xFFD9A441), h: 0.3)
          ..strich(const Offset(-1, 0.9), const Offset(1, 0.9), const Color(0xFF8A6424), 0.2);
    }
    c.restore();
  }

  /// Das Zeichen, wie es auf dem Schild steht: die Linie mit dem, was darauf fährt.
  static void symbol(Canvas c, String art, Offset o, double k, {double t = 0}) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    if (Zeichen.linien.contains(art)) {
      linie(c, art, const [Offset(-5.6, 1.3), Offset(5.6, 1.3)], g: 1.05);
      if (art != 'seilbahn') figur(c, art, Offset(0, art == 'wanderer' ? -0.2 : (art == 'boot' ? 0.2 : -0.7)), 0.86, t: t);
    } else {
      figur(c, art, Offset(0, art == 'kirche' ? 1.2 : (art == 'hirsch' ? 0.8 : 0.4)), art == 'kirche' || art == 'hirsch' ? 0.88 : 1.15, t: t);
    }
    c.restore();
  }

  static void schild(Canvas c, Rect r, String name, double k) {
    final s = Stift(c, 3120 + r.left.round());
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.1 * k))), const Color(0xFFF1E7CE), h: 0.7 * k, tief: 0.12)
      ..linie(Path()..addRRect(RRect.fromRectAndRadius(r.deflate(0.7 * k), Radius.circular(0.7 * k))), const Color(0xFF3E6B62), 0.22 * k);
    for (final x in [r.left + 1.5 * k, r.right - 1.5 * k]) {
      maleSchraube(s, Offset(x, r.top + 1.5 * k), 0.42 * k);
    }
    maleText(c, name, Offset(r.center.dx, r.bottom - 2.1 * k), math.min(2.1 * k, (r.width - 2.6 * k) / (name.length * 0.5)), tinte);
  }

  // ------------------------------------------------------------- Was am Ende geschieht

  /// Eine Seilbahn, die über die Kante der Karte hinausfährt. In Einheiten der Karte.
  static void hinaus(Canvas c, double x, double seit, double t) {
    final auf = (seit / 0.8).clamp(0.0, 1.0), oben = Offset(x + 5.4, -8), unten = Offset(x - 2.4, 5.2), ende = Offset.lerp(unten, oben, auf)!;
    for (final d in const [-0.7, 0.7]) {
      c.drawLine(unten + Offset(d, 0), ende + Offset(d, 0), Paint()
        ..strokeWidth = 0.3
        ..shader = ui.Gradient.linear(unten, oben, const [Color(0x003A2E2A), Color(0xFF3A2E2A)], const [0.05, 0.35]));
    }
    for (final v in const [0.0, 0.5]) {
      final a = (seit * 0.32 + v) % 1.0;
      if (seit * 0.32 + 0.02 < (v == 0 ? 0 : 0.5)) continue;
      final o = Offset.lerp(unten, oben, a)!;
      if (a > 0.12) figur(c, 'seilbahn', o + Offset(0.7, 1 + 0.1 * math.sin(t * 6)), 0.95);
    }
  }

  /// Ein Stück der Karte, das unter dem Rahmen klemmt. [wie] weit es heraus ist, von null bis eins.
  static void fetzen(Canvas c, Offset o, double wie, String wort, double t) {
    final a = Curves.easeOut.transform(wie), q = 1 + 0.75 * a, w = -0.05 - 0.05 * a + (wie == 0 ? 0.03 * math.sin(t * 3) : 0);
    c
      ..save()
      ..translate(o.dx, o.dy + 0.3 + 12.9 * a)
      ..rotate(w)
      ..scale(q);
    final s = Stift(c, 3130), p = vieleck(const [Offset(-7, -5), Offset(6.4, -5), Offset(7, 0.6), Offset(4.2, 1), Offset(2.4, 0.5), Offset(-0.6, 1.1), Offset(-3.4, 0.6), Offset(-7.2, 0.9)]);
    s.koerper(p, papier, h: 0.4 + 0.6 * a, tief: 0.14);
    c
      ..save()
      ..clipPath(p);
    s
      ..koerper(vieleck(const [Offset(-8, 2), Offset(-3.6, -4), Offset(0, 0), Offset(3.4, -3.4), Offset(8, 2)]), const Color(0xFFB9CC9A), h: 0, kante: 0)
      ..strich(const Offset(2.2, 2), const Offset(6.6, -5), _schiene, 0.24);
    c.restore();
    figur(c, 'seilbahn', const Offset(4.6, -1.4), 0.6);
    maleText(c, wort, const Offset(-1.7, -1.6), math.min(2.8, 9.4 / (wort.length * 0.5)), tinte);
    c.restore();
  }

  static void glas(Canvas c, Rect r) {
    c
      ..save()
      ..clipRect(r);
    for (final (x, b, a) in const [(0.12, 0.1, 0x14), (0.27, 0.035, 0x12), (0.72, 0.16, 0x0E)]) {
      c.drawPath(vieleck([Offset(r.left + r.width * (x + 0.3), r.top), Offset(r.left + r.width * (x + 0.3 + b), r.top), Offset(r.left + r.width * (x + b), r.bottom), Offset(r.left + r.width * x, r.bottom)]), Paint()..color = Color.fromARGB(a, 255, 255, 255));
    }
    c
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.05), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + Offset(0, r.height * 0.05), const [Color(0x66000000), Color(0x00000000)]))
      ..drawRect(Rect.fromLTWH(r.left, r.top, r.width * 0.04, r.height), Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + Offset(r.width * 0.04, 0), const [Color(0x55000000), Color(0x00000000)]))
      ..restore();
  }

  /// Verblasst: fast ohne Farbe, bräunlich und flau.
  static const verblasst = ColorFilter.matrix([0.24, 0.42, 0.1, 0, 62, 0.21, 0.42, 0.09, 0, 54, 0.17, 0.34, 0.12, 0, 42, 0, 0, 0, 1, 0]);
}
