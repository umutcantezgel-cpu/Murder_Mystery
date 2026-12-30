import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../kleiderstange_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo die Stange steht, wo man das Schildchen hält und wo die Quittung liegt.
class Stangenplan {
  Stangenplan(Rect frei, this.g, StangenSpiel s) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      m = math.min(g.width / 57, (g.height * 0.81 - frei.top) / 78);
      final y = frei.top + 0.6;
      raum = Rect.fromLTRB(1.4, y, g.width - 1.4, y + 30 * m);
      karte = Rect.fromLTWH((g.width - 52 * m) / 2, raum.bottom + 1.2 * m, 52 * m, 13.6 * m);
      quittung = Rect.fromLTRB(2, karte.bottom + 1.6 * m, g.width - 2, karte.bottom + 32.4 * m);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final y = math.max(10.8, math.min(frei.top, 11.6)), x = g.width * 0.515;
      raum = Rect.fromLTRB(2, y, x - 1.6, y + 28 * m);
      quittung = Rect.fromLTRB(x, 2.2, g.width - 9.4, 2.2 + 34 * m);
      karte = Rect.fromLTWH(x, quittung.bottom + 1.8 * m, math.min(52 * m, quittung.width), 13.8 * m);
    }
    final kopf = 6.6 * m, h = (quittung.height - kopf - 1.4 * m) / s.zeilen.length;
    for (var i = 0; i < s.zeilen.length; i++) {
      zeilen.add(Rect.fromLTWH(quittung.left, quittung.top + kopf + i * h, quittung.width, h));
    }
    rohr = raum.top + 3.6 * m;
    boden = raum.bottom - 3.4 * m;
    s.luecke = (8.6 * m / (rechts - links)).clamp(0.05, 0.3);
  }

  final Size g;
  final bool hoch;
  late final double m, rohr, boden;
  late final Rect raum, karte, quittung;
  final zeilen = <Rect>[];

  static const teil = 0.4;

  double get links => raum.left + 9 * m;
  double get rechts => raum.right - 9 * m;
  Offset haken(double lage) => Offset(links + (rechts - links) * lage, rohr);
  Offset get amBoden => Offset(raum.right - 15 * m, boden + 0.6 * m);

  /// Der [n]te Platz einer Zeile.
  Offset platz(int zeile, int n) => Offset(quittung.right - (4.8 + n * 7) * m, zeilen[zeile].center.dy);
}

/// Zeichnet eine Kleiderstange im Fundus, Schildchen und die Quittung dazu.
class Stangenmaler {
  Stangenmaler(this.p, this.s, {required this.dichte, required this.kopf, this.palazzo = false}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
      _quittung(c);
    });
    buegel = [
      for (final h in s.haengen)
        rastere(Size(18, palazzo ? 25 : 12) * (p.m * dichte), (c) {
          c
            ..scale(p.m * dichte)
            ..translate(9, 3);
          if (palazzo) _umhang(Stift(c, 40 + h.nr), h.nr);
          _buegel(Stift(c, 40 + h.nr), h.nr, haken: palazzo ? const Color(0xFFD9B25A) : const Color(0xFFCFD3D7));
        }),
    ];
    reste = [
      for (final h in s.schilder)
        rastere(const Size(12, 12) * (p.m * dichte), (c) {
          c
            ..scale(p.m * dichte)
            ..translate(6, 6);
          _rest(c, h.was, h.nr);
        }),
    ];
  }

  final Stangenplan p;
  final StangenSpiel s;
  final double dichte;
  final String kopf;

  /// Die Ankleide im Palazzo: Damast, eine vergoldete Stange, lauter schwarze Umhänge und eine Bügelliste auf Bütten.
  final bool palazzo;
  late final ui.Image grund;
  late final List<ui.Image> buegel, reste;

  void dispose() {
    grund.dispose();
    for (final b in [...buegel, ...reste]) {
      b.dispose();
    }
  }

  static const _karton = Color(0xFFE8D3A2), _tinte = Color(0xFF2C3352), _faden = Color(0xFFC9803C), _papier = Color(0xFFF7F1DF), _druck = Color(0xFF4A3A34);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void _bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  void _raum(Canvas c) {
    final st = Stift(c, 17), g = p.g, r = p.raum, m = p.m;
    maleHolz(st, Path()..addRect((Offset.zero & g).inflate(1)), const Color(0xFF33261F), h: 0);
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(p.quittung.center, g.longestSide * 0.7, const [Color(0x2EFFC98A), Color(0x00000000), Color(0xA6060403)], const [0, 0.45, 1]));
    final rahmen = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(1.2 * m)));
    st.schatten(rahmen, h: 0.8 * m);
    c
      ..save()
      ..clipPath(rahmen)
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, Offset(r.center.dx, p.boden), palazzo ? const [Color(0xFF4A2030), Color(0xFF7A3A44)] : const [Color(0xFF3C4A4C), Color(0xFF5E6F6B)]));
    if (palazzo) _damast(st, r);
    // Hinten warten zugedeckte Kostüme.
    for (var i = 0; i < (palazzo ? 0 : 9); i++) {
      final x = r.left + r.width * (i + 0.5) / 9 + st.z.zwischen(-1, 1) * m, b = st.z.zwischen(2.6, 4) * m, o = r.top + st.z.zwischen(4.6, 6.6) * m, u = p.boden - st.z.zwischen(1.6, 5) * m;
      final w = Path()
        ..moveTo(x - b * 0.3, o)
        ..quadraticBezierTo(x, o - 1.6 * m, x + b * 0.3, o)
        ..quadraticBezierTo(x + b, o + 1.4 * m, x + b, o + 4 * m)
        ..lineTo(x + b * 1.05, u)
        ..quadraticBezierTo(x, u + 1 * m, x - b * 1.05, u)
        ..lineTo(x - b, o + 4 * m)
        ..quadraticBezierTo(x - b, o + 1.4 * m, x - b * 0.3, o);
      c.drawPath(w, Paint()..color = Color.fromRGBO(150, 158, 150, 0.16 + 0.05 * (i % 3)));
      for (final f in const [-0.5, 0.1, 0.6]) {
        st.strich(Offset(x + b * f, o + 3 * m), Offset(x + b * f * 1.1, u - 0.6 * m), const Color(0x1F000000), 0.4 * m);
      }
    }
    // Dielen.
    final diele = Rect.fromLTRB(r.left, p.boden - 1.4 * m, r.right, r.bottom);
    c.drawRect(diele, Paint()..shader = ui.Gradient.linear(diele.topCenter, diele.bottomCenter, const [Color(0xFF5B4230), Color(0xFF8A6647)]));
    for (var x = r.left - 4 * m; x < r.right + 6 * m; x += 5.4 * m) {
      st.strich(Offset(r.center.dx + (x - r.center.dx) * 0.9, diele.top), Offset(r.center.dx + (x - r.center.dx) * 1.14, diele.bottom), const Color(0x66301E10), 0.22 * m);
    }
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(r.center.dx, r.top + r.height * 0.35), r.width * 0.62, const [Color(0x33FFE0A8), Color(0x00000000), Color(0x80080504)], const [0, 0.5, 1]));
    // Das Gestell auf Rollen.
    final rohr = palazzo ? const Color(0xFFC79B45) : const Color(0xFFA9ADB2);
    for (final x in [r.left + 1.9 * m, r.right - 1.9 * m]) {
      st
        ..kreis(Offset(x + 0.5 * m, p.boden + 1.7 * m), 1.1 * m, const Color(0x59000000))
        ..metall(Path()..addRect(Rect.fromLTRB(x - 0.55 * m, p.rohr, x + 0.55 * m, p.boden + 0.8 * m)), rohr, h: 0.5 * m);
      if (palazzo) {
        // Vergoldete Kugeln oben, unten eine Tatze.
        st.metall(kreisPfad(Offset(x, p.rohr - 0.9 * m), 1 * m), rohr, h: 0.3 * m);
        for (final d in const [-0.9, 0.0, 0.9]) {
          st.metall(ovalPfad(Offset(x + d * m, p.boden + 1.4 * m), 1.1 * m, 1.3 * m), ton(rohr, -0.1), h: 0.2 * m);
        }
        continue;
      }
      st
        ..koerper(kreisPfad(Offset(x, p.boden + 1.3 * m), 0.95 * m), const Color(0xFF2B2B2E), h: 0.2 * m)
        ..kreis(Offset(x, p.boden + 1.3 * m), 0.34 * m, const Color(0xFFB9BDC2));
    }
    st.metall(Path()..addRRect(RRect.fromLTRBR(r.left + 0.9 * m, p.rohr - 0.6 * m, r.right - 0.9 * m, p.rohr + 0.6 * m, Radius.circular(0.6 * m))), palazzo ? rohr : const Color(0xFFC4C8CC), h: 0.7 * m);
    c.restore();
    st.linie(rahmen, const Color(0x66100A06), 0.5 * m);
  }

  void _quittung(Canvas c) {
    final st = Stift(c, 23), r = p.quittung, m = p.m, zacken = (r.width / (1.6 * m)).round();
    final w = Path()..moveTo(r.left, r.top)..lineTo(r.right, r.top)..lineTo(r.right, r.bottom - 0.7 * m);
    for (var i = 1; i <= zacken; i++) {
      // Bütten hat einen welligen Rand, eine Quittung ist abgerissen.
      w.lineTo(r.right - r.width * i / zacken, r.bottom - (palazzo ? st.z.zwischen(0.2, 0.7) : (i.isOdd ? 0 : 0.7)) * m);
    }
    st.papier(w..close(), _papier, h: 0.9 * m, fasern: 60);
    final o = Offset(r.left + 4.4 * m, r.top + 3.7 * m);
    palazzo ? _siegel(st, o, m) : _pilz(c, o, m);
    maleText(c, kopf, Offset(o.dx + 3.6 * m + (r.right - o.dx - 4.6 * m) / 2, r.top + 3.5 * m), math.min(2.7 * m, (r.width - 10 * m) * 1.72 / math.max(10, kopf.length)), _druck, schrift: palazzo ? MSchriftFamilie.papierHand : MSchriftFamilie.papierMaschine, dick: FontWeight.w700);
    st.strich(Offset(r.left + 1.6 * m, r.top + 6.6 * m), Offset(r.right - 1.6 * m, r.top + 6.6 * m), const Color(0x66503A30), 0.2 * m);
    final laengste = s.zeilen.fold(8, (a, z) => math.max(a, z.text.length)), viele = s.zeilen.fold(1, (a, z) => math.max(a, z.zahl));
    final breit = r.width - (4 + viele * 7) * m, grad = math.min(math.min(3 * m, p.zeilen.first.height * 0.66), breit * 2.05 / laengste);
    for (final (i, z) in s.zeilen.indexed) {
      final q = p.zeilen[i];
      if (i > 0) st.strich(Offset(q.left + 1.6 * m, q.top), Offset(q.right - 1.6 * m, q.top), const Color(0x38503A30), 0.12 * m);
      final t = TextPainter(
        text: TextSpan(text: z.text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, color: _tinte, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, Offset(q.left + 2 * m, q.center.dy - t.height / 2));
      t.dispose();
      for (var n = 0; n < z.zahl; n++) {
        final f = RRect.fromRectAndRadius(Rect.fromCenter(center: p.platz(i, n), width: 6.2 * m, height: math.min(3.2 * m, q.height * 0.78)), Radius.circular(0.5 * m));
        c
          ..drawRRect(f, Paint()..color = const Color(0x14503A30))
          ..drawRRect(f, _z(const Color(0x66503A30), 0.16 * m));
      }
    }
  }

  /// Ein Muster aus Palmetten, wie es auf Damast steht: nur im Licht zu sehen.
  static void _damast(Stift st, Rect r) {
    final d = r.height / 4.4;
    for (var y = r.top - d / 2, j = 0; y < r.bottom; y += d * 0.8, j++) {
      for (var x = r.left + (j.isOdd ? d / 2 : 0); x < r.right + d; x += d) {
        for (final w in const [-0.9, -0.45, 0.0, 0.45, 0.9]) {
          st.linie(gedreht(ovalPfad(Offset(0, -d * 0.2), d * 0.12, d * 0.3), w, Offset(x, y + d * 0.24)), const Color(0x2EFFB9A8), d * 0.022);
        }
      }
    }
  }

  /// Ein schwarzer Umhang auf dem Bügel. Einer sieht aus wie der andere.
  static void _umhang(Stift st, int nr) {
    const stoff = Color(0xFF221E2A);
    final z = st.z, w = Path()
      ..moveTo(-1.2, 3.6)
      ..quadraticBezierTo(-5.4, 4.6, -7.3, 7.4)
      ..quadraticBezierTo(-8.3, 13, -7.6 + z.zwischen(-0.3, 0.3), 20.4);
    for (var i = 0; i < 6; i++) {
      final x = -7.6 + (i + 1) * 2.5;
      w.quadraticBezierTo(x - 1.25, i.isEven ? 21.6 : 19.6, x, 20.4 + z.zwischen(-0.3, 0.3));
    }
    w
      ..quadraticBezierTo(8.3, 13, 7.3, 7.4)
      ..quadraticBezierTo(5.4, 4.6, 1.2, 3.6)
      ..quadraticBezierTo(0, 4.4, -1.2, 3.6)
      ..close();
    st.koerper(w, stoff, h: 0.5, glanz: 0.14, tief: 0.4, kante: 0.12);
    for (var i = 0; i < 7; i++) {
      final x = -5.4 + i * 1.8 + z.zwischen(-0.3, 0.3);
      st.linie(Path()..moveTo(x * 0.5, 5.4)..cubicTo(x * 0.9, 9, x, 15, x * 1.16, 20), i.isEven ? const Color(0x30C8BEDC) : const Color(0x66000000), 0.4);
    }
    st
      ..koerper(Path()..moveTo(-3.6, 4.6)..quadraticBezierTo(0, 7.4, 3.6, 4.6)..quadraticBezierTo(2.4, 8, 0, 8.2)..quadraticBezierTo(-2.4, 8, -3.6, 4.6)..close(), ton(stoff, 0.08), h: 0.2, kante: 0.1)
      ..metall(kreisPfad(const Offset(0, 6.6), 0.5), const Color(0xFFC4C8CC), h: 0.1, kante: 0.05);
  }

  /// Das Siegel des Hauses: rotes Wachs mit einem Krapfen darauf, denn diese Liste führt Bettina.
  static void _siegel(Stift st, Offset o, double m) {
    st
      ..koerper(st.klecks(o, 2.6 * m, 2.5 * m, unruhe: 0.1), const Color(0xFFA32A2C), h: 0.3 * m, glanz: 0.3)
      ..linie(kreisPfad(o, 1.7 * m), const Color(0x99601414), 0.2 * m)
      ..koerper(ovalPfad(o + Offset(0, 0.15 * m), 2.3 * m, 1.7 * m), const Color(0xFFBC4440), h: 0.12 * m, glanz: 0.4)
      ..kreis(o + Offset(-0.1 * m, 0), 0.3 * m, const Color(0xFF7E1C1E));
  }

  /// Der lachende Pilz des Vereins.
  static void _pilz(Canvas c, Offset o, double m) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.1)
      ..scale(m * 0.94);
    final st = Stift(c, 3), stiel = Path()..moveTo(-1.1, -0.2)..quadraticBezierTo(-1.5, 2, -1.3, 2.5)..quadraticBezierTo(0, 3, 1.3, 2.5)..quadraticBezierTo(1.5, 2, 1.1, -0.2)..close();
    final hut = Path()..moveTo(-3.1, 0.2)..cubicTo(-3.2, -3.6, 3.2, -3.6, 3.1, 0.2)..quadraticBezierTo(0, 1.1, -3.1, 0.2)..close();
    st
      ..koerper(stiel, const Color(0xFFF3E4C4), h: 0.2)
      ..koerper(hut, const Color(0xFFD9743A), h: 0.2);
    for (final (x, y, r) in const [(-1.7, -1.1, 0.5), (0.2, -1.9, 0.55), (1.8, -0.8, 0.45), (-0.4, -0.5, 0.3)]) {
      st.kreis(Offset(x, y), r, const Color(0xFFFBF1DC));
    }
    c
      ..drawCircle(const Offset(-0.5, 1.1), 0.18, Paint()..color = _druck)
      ..drawCircle(const Offset(0.5, 1.1), 0.18, Paint()..color = _druck)
      ..drawArc(Rect.fromCenter(center: const Offset(0, 1.5), width: 1.3, height: 1), 0.1, math.pi - 0.2, false, _z(_druck, 0.2))
      ..restore();
  }

  /// Ein Kleiderbügel, der Nullpunkt hängt an der Stange.
  static void _buegel(Stift st, int nr, {Color haken = const Color(0xFFCFD3D7)}) {
    final f = const [Color(0xFFB98A54), Color(0xFFA06F3E), Color(0xFFC79C68), Color(0xFF8E6440)][nr % 4];
    st
      ..linie(Path()..moveTo(0.1, 3.8)..lineTo(0.1, 1.4)..cubicTo(0.2, 0.6, 1.2, 0.6, 1.1, -0.4)..arcToPoint(const Offset(-1, -0.6), radius: const Radius.circular(1.06), clockwise: false), ton(haken, -0.46), 0.44)
      ..linie(Path()..moveTo(0, 3.8)..lineTo(0, 1.4)..cubicTo(0.1, 0.6, 1.1, 0.6, 1, -0.4)..arcToPoint(const Offset(-1, -0.6), radius: const Radius.circular(1.04), clockwise: false), haken, 0.2)
      ..strang(Path()..moveTo(-7.2, 7.2)..quadraticBezierTo(-4, 4.6, 0, 3.9)..quadraticBezierTo(4, 4.6, 7.2, 7.2), f, 1.3, h: 0.6)
      ..strang(Path()..moveTo(-6.6, 7.4)..lineTo(6.6, 7.4), f, 0.66, h: 0.5);
  }

  /// Was vom Kostüm hängen geblieben ist, höchstens sechs Einheiten groß um den Nullpunkt.
  static void _rest(Canvas c, String was, int nr) {
    final st = Stift(c, 60 + nr);
    switch (was) {
      case 'augenklappe':
        c.drawPath(Path()..moveTo(-3.6, -2.6)..quadraticBezierTo(0, -4.6, 3.6, -2.2)..quadraticBezierTo(4.4, 0.6, 0.6, 3.6), _z(const Color(0xFF17171A), 0.34));
        st
          ..koerper(Path()..moveTo(-2.2, -1.8)..quadraticBezierTo(0, -2.8, 2.2, -1.8)..quadraticBezierTo(2.5, 1.2, 0, 2.4)..quadraticBezierTo(-2.5, 1.2, -2.2, -1.8)..close(), const Color(0xFF2A2A30), h: 0.4, glanz: 0.3)
          ..linie(Path()..moveTo(-1.6, -1.3)..quadraticBezierTo(0, -2, 1.6, -1.3)..quadraticBezierTo(1.8, 0.9, 0, 1.8)..quadraticBezierTo(-1.8, 0.9, -1.6, -1.3), const Color(0x66FFFFFF), 0.12);
      case 'feder':
        // Eine große helle Hutfeder.
        final kiel = Path()..moveTo(-3.4, 3)..quadraticBezierTo(-0.6, 0.6, 3, -2.8), q = kiel.computeMetrics().first;
        for (var lage = 0; lage < 2; lage++) {
          for (var i = 6; i < 60; i++) {
            final t = q.getTangentForOffset(q.length * i / 60)!, l = 2.3 * math.sin(math.pi * math.pow(i / 60, 0.8)) + 0.3;
            for (final d in const [-1.0, 1.0]) {
              final w = -t.angle + d * (0.9 + 0.25 * math.sin(i * 1.7)), e = t.position + Offset.fromDirection(w, l * (lage == 0 ? 1.08 : 0.9));
              final b = (t.position + e) / 2 + Offset.fromDirection(w + d * 0.8, 0.3);
              c.drawPath(Path()..moveTo(t.position.dx, t.position.dy)..quadraticBezierTo(b.dx, b.dy, e.dx, e.dy), _z(lage == 0 ? const Color(0xFFA9A08C) : (i.isEven ? const Color(0xFFF6EFDF) : const Color(0xFFDDD3BE)), 0.2));
            }
          }
        }
        c.drawPath(kiel, _z(const Color(0xFF8A7A5C), 0.22));
      case 'goldkugel':
        c.drawCircle(const Offset(0.5, 0.8), 2.5, Paint()..color = const Color(0x59000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
        c.drawCircle(Offset.zero, 2.5, Paint()..shader = ui.Gradient.radial(const Offset(-0.8, -0.9), 3.4, const [Color(0xFFFFF3C4), Color(0xFFE2B03E), Color(0xFF8C5E14)], const [0, 0.45, 1]));
        st.kreis(const Offset(-0.9, -1), 0.5, const Color(0xCCFFFFFF));
      case 'russ':
        // Ein Kehrbesen in klein, mit allem, was dazugehört.
        st.hauch(const Offset(0, 0.4), 4, const Color(0x8C0C0A0A));
        for (var i = 0; i < 40; i++) {
          final w = i * 2.399, r = 1.4 + 1.8 * ((i * 7) % 10) / 10;
          st.strich(Offset(math.cos(w) * 0.5, 0.6 + math.sin(w) * 0.5), Offset(math.cos(w) * r, 0.6 + math.sin(w) * r), i.isEven ? const Color(0xFF1B1919) : const Color(0xFF39342F), 0.24);
        }
        st
          ..metall(kreisPfad(const Offset(0, 0.6), 0.8), const Color(0xFF8D9095), h: 0.2)
          ..linie(Path()..moveTo(0, -0.2)..lineTo(0, -4), const Color(0xFF8D9095), 0.3);
        for (final (x, y) in const [(-3.0, 3.0), (2.6, 3.4), (3.4, 1.8)]) {
          st.hauch(Offset(x, y), 0.8, const Color(0xB30C0A0A));
        }
      case 'briefmarke':
        final z = Path();
        for (var i = 0; i < 7; i++) {
          z
            ..addOval(Rect.fromCircle(center: Offset(-2.4 + i * 0.8, -2.9), radius: 0.26))
            ..addOval(Rect.fromCircle(center: Offset(-2.4 + i * 0.8, 2.9), radius: 0.26));
        }
        st.papier(eckPfad(Offset.zero, 5, 5.8, 0.1), const Color(0xFFF6EFDD), h: 0.4);
        c
          ..drawPath(z, Paint()..color = const Color(0x66301E10))
          ..drawRect(const Rect.fromLTRB(-1.9, -2.3, 1.9, 2.3), Paint()..color = const Color(0xFF3E7A8C));
        // Ein Posthorn.
        c
          ..drawCircle(const Offset(-0.2, -0.3), 0.95, _z(const Color(0xFFF7E3A8), 0.44))
          ..drawPath(Path()..moveTo(-1, 0.3)..quadraticBezierTo(0.4, 1.4, 1.5, 1.5)..lineTo(1.6, 0.5)..quadraticBezierTo(0.9, 0.6, 0.6, 0.1), _z(const Color(0xFFF7E3A8), 0.4))
          ..drawArc(Rect.fromCircle(center: const Offset(2.4, 2.4), radius: 2.4), 2.6, 2.6, false, _z(const Color(0x8C1E1A1A), 0.3))
          ..drawArc(Rect.fromCircle(center: const Offset(2.4, 2.4), radius: 1.7), 2.6, 2.6, false, _z(const Color(0x8C1E1A1A), 0.24));
      case 'nase':
        c.drawPath(Path()..moveTo(-3.6, -1.2)..quadraticBezierTo(0, -4.4, 3.6, -1.2), _z(const Color(0xCCF3EBD8), 0.2));
        c.drawCircle(const Offset(0.5, 0.8), 2.3, Paint()..color = const Color(0x59000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
        c.drawCircle(Offset.zero, 2.3, Paint()..shader = ui.Gradient.radial(const Offset(-0.7, -0.8), 3.2, const [Color(0xFFFFC08A), Color(0xFFEC7A2C), Color(0xFF9C4310)], const [0, 0.45, 1]));
        st.kreis(const Offset(-0.8, -0.9), 0.44, const Color(0xB3FFFFFF));
      case 'laken':
        final w = Path()..moveTo(-3, -3.4)..quadraticBezierTo(0, -4.4, 3, -3.2)..quadraticBezierTo(3.8, 0, 3, 3)..quadraticBezierTo(2.2, 2.2, 1.6, 3.4)..quadraticBezierTo(0.8, 2.4, 0, 3.6)..quadraticBezierTo(-0.9, 2.4, -1.7, 3.3)..quadraticBezierTo(-2.4, 2.2, -3.2, 3)..quadraticBezierTo(-3.8, 0, -3, -3.4)..close();
        st
          ..koerper(w, const Color(0xFFEDE8DC), h: 0.5)
          ..kreis(const Offset(-1, -0.8), 0.62, const Color(0xFF241E1C))
          ..kreis(const Offset(1.1, -0.7), 0.62, const Color(0xFF241E1C));
      case 'stachel':
        for (var i = 0; i < 11; i++) {
          final o = Offset(st.z.zwischen(-2.8, 2.8), st.z.zwischen(-2.4, 2.4)), w = st.z.zwischen(0, 6.28);
          for (var k = 0; k < 5; k++) {
            st.strich(o, o + Offset.fromDirection(w + k * 1.25, 1.1), const Color(0xFFF0E2B8), 0.14);
          }
          st.kreis(o, 0.3, const Color(0xFF5E9254));
        }
      case 'schuppe':
        for (var y = 0; y < 4; y++) {
          for (var x = 0; x < 5 - y; x++) {
            final o = Offset(-2.6 + x * 1.3 + y * 0.65, -2 + y * 1.15);
            st.koerper(kreisPfad(o, 0.95), misch(const Color(0xFF2F8F86), const Color(0xFF79C6A8), ((x + y * 2) % 4) / 4), h: 0.2, glanz: 0.5);
          }
        }
      case _:
        final f = fundstuecke[was];
        if (f == null) return maleFundstueck(c, was, 60 + nr);
        c
          ..save()
          ..scale(math.min(6.4 / f.breite, 7 / f.hoehe));
        maleFundstueck(c, was, 60 + nr);
        c.restore();
    }
  }

  /// Ein kleines Schildchen am Faden, der Nullpunkt ist das Loch.
  static void _klein(Canvas c, {bool haken = false, double k = 1}) {
    c
      ..save()
      ..scale(k);
    final w = Path()..moveTo(-1.1, -0.7)..lineTo(1.1, -0.7)..lineTo(2, 0.6)..lineTo(2, 5.4)..lineTo(-2, 5.4)..lineTo(-2, 0.6)..close();
    c
      ..drawPath(w.shift(const Offset(0.4, 0.5)), Paint()..color = const Color(0x66080504)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.35))
      ..drawPath(w, Paint()..shader = ui.Gradient.linear(const Offset(-2, -1), const Offset(2, 5), const [Color(0xFFF4E4BC), _karton]))
      ..drawPath(w, _z(const Color(0x80704E20), 0.14))
      ..drawCircle(const Offset(0, 0.3), 0.46, Paint()..color = const Color(0xFF6E4A20));
    if (haken) {
      // Das Schildchen liegt quer, der Haken steht trotzdem richtig herum.
      c.drawPath(Path()..moveTo(0.1, 4.4)..lineTo(1.1, 3.5)..lineTo(-1.3, 1.9), _z(const Color(0xFF3B7A4A), 0.6));
    } else {
      for (final (y, b) in const [(1.8, 1.3), (2.8, 1.1), (3.8, 1.4)]) {
        c.drawLine(Offset(-1.4, y), Offset(-1.4 + b * 2, y), _z(const Color(0x992C3352), 0.24));
      }
    }
    c.restore();
  }

  /// Alle Bügel. Der offene hängt ganz vorn.
  void stange(Canvas c, double zeit) {
    final m = p.m, n = s.haengen.length, k = s.offen == null ? -1 : s.haengen.indexOf(s.offen!);
    c
      ..save()
      ..clipRect(p.raum);
    for (final i in [for (var i = 0; i < n; i++) if (i != k) i, if (k >= 0) k]) {
      final h = s.haengen[i], o = p.haken(s.lage[i]), w = s.winkel[i], hell = k < 0 || i == k;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(w)
        ..scale(m);
      _bild(c, buegel[i], Rect.fromLTWH(-9, -3, 18, palazzo ? 25 : 12), palazzo && !hell ? 0.94 : 1);
      // Der Rest vom Kostüm pendelt am Faden nach.
      c
        ..save()
        ..translate(-3.8, 7.4)
        ..rotate(-w * 1.9)
        ..drawLine(Offset.zero, const Offset(0, 3), _z(const Color(0xB3E8DCC0), 0.14));
      _bild(c, reste[h.nr], const Rect.fromLTWH(-6, -0.4, 12, 12), hell ? 1 : 0.72);
      c.restore();
      if (h.sitzt == null && s.offen != h) {
        c
          ..save()
          ..translate(3.9, 7.4)
          ..rotate(-w * 1.5 + 0.05 * math.sin(zeit * 1.3 + i))
          ..drawLine(Offset.zero, const Offset(0, 2.6), _z(_faden, 0.18))
          ..translate(0, 2.4);
        _klein(c);
        c.restore();
      }
      c.restore();
    }
    for (final h in s.schilder.where((h) => h.boden && s.offen != h && h.sitzt == null)) {
      final o = p.amBoden;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(1.35)
        ..scale(m, m * 0.9);
      c.drawPath(Path()..moveTo(0, 0.2)..cubicTo(-1, -2, 1.6, -2.4, 1, -4), _z(_faden, 0.2));
      _klein(c, k: 1.05);
      c.restore();
      _bild(c, reste[h.nr], Rect.fromCenter(center: o + Offset(-9.6, 0.2) * m, width: 8 * m, height: 7 * m));
    }
    c.restore();
  }

  /// Von wo der Faden zum Schildchen in der Hand kommt.
  Offset fadenAn(Schildchen h) {
    if (h.boden) return p.amBoden;
    final i = s.haengen.indexOf(h), w = s.winkel[i];
    return p.haken(s.lage[i]) + Offset(3.9 * math.cos(w) - 7.4 * math.sin(w), 3.9 * math.sin(w) + 7.4 * math.cos(w)) * p.m;
  }

  /// Das Schildchen in der Hand, groß genug zum Lesen. [zug] ist, wie weit man es gezogen hat, [um] dreht es auf die Rückseite.
  void karte(Canvas c, Schildchen h, {Offset zug = Offset.zero, double auf = 1, double um = 0, double wackel = 0, Offset? finger}) {
    // Beim Ziehen wird es kleiner und schwebt über dem Finger, sonst verdeckt es die Zeilen.
    final m = p.m, r = p.karte, st = Stift(c, 77), a = fadenAn(h), klein = finger == null ? 0.0 : (zug.distance / (12 * m)).clamp(0.0, 1.0);
    final mitte = Offset.lerp(Offset.lerp(a, r.center, auf)! + zug, (finger ?? Offset.zero) - Offset(0, 6.4 * m), klein)!, k = (0.3 + 0.7 * auf) * (1 - 0.46 * klein);
    final loch = mitte + Offset(-r.width / 2 + 2.6 * m, 0) * k;
    if (zug == Offset.zero && um < 0.5) {
      final q = Offset.lerp(a, loch, 0.5)! + Offset(-3, 2) * m;
      st.strang(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(q.dx, q.dy, loch.dx, loch.dy), _faden, 0.34 * m, h: 0.3 * m);
    }
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..rotate(-0.015 + wackel * 0.05 + zug.dx * 0.002)
      ..scale(k * math.max(0.02, math.cos(um * math.pi).abs()), k);
    final b = r.width / 2, y = r.height / 2;
    final w = Path()..moveTo(-b, -y + 3.4 * m)..lineTo(-b + 3.4 * m, -y)..lineTo(b, -y)..lineTo(b, y)..lineTo(-b + 3.4 * m, y)..lineTo(-b, y - 3.4 * m)..close();
    st
      ..papier(w, _karton, h: 0.9 * m, fasern: 40)
      ..kreis(Offset(-b + 2.6 * m, 0), 1.15 * m, const Color(0xFFB98A54))
      ..kreis(Offset(-b + 2.6 * m, 0), 0.6 * m, const Color(0xFF2A1D12));
    if (um > 0.5) {
      // Die Rückseite, gestempelt.
      // Quer liegt rechts unten der Knopf zum Weiterspielen.
      final rand = p.hoch || p.g.height > 60 ? 0.0 : 12 * m, t = h.name.toUpperCase(), grad = math.min(5.4 * m, (r.width - 12 * m - rand) * 1.62 / math.max(5, t.length)), breit = math.min(r.width - 9 * m - rand, t.length * grad * 0.66 + 4 * m);
      c
        ..save()
        ..translate(1.4 * m - rand * 0.42, 0)
        ..rotate(-0.04)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: breit, height: grad * 1.7), Radius.circular(0.6 * m)), _z(const Color(0xCC2F4A78), 0.4 * m));
      maleText(c, t, Offset.zero, grad, const Color(0xE62F4A78), schrift: palazzo ? MSchriftFamilie.papierHand : MSchriftFamilie.papierMaschine, dick: FontWeight.w700);
      c.restore();
    } else {
      final lupe = Offset(-b + 9.6 * m, 0);
      st.kreis(lupe, 5.4 * m, const Color(0x33704E20));
      _bild(c, reste[h.nr], Rect.fromCenter(center: lupe, width: 14.4 * m, height: 14.4 * m));
      final x0 = -b + 15.8 * m, breit = b - 1.6 * m - x0, grad = math.min(3 * m, math.sqrt(breit * (r.height - 2.4 * m) / math.max(16, h.text.length)) * 1.3);
      maleText(c, h.text, Offset(x0 + breit / 2, 0), grad, _tinte, breite: breit, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeile: 1.04);
    }
    c.restore();
  }

  /// Der leere Platz, solange man kein Schildchen hält.
  void leer(Canvas c) {
    final r = RRect.fromRectAndRadius(p.karte.deflate(1.4 * p.m), Radius.circular(1.6 * p.m));
    c
      ..drawRRect(r, Paint()..color = const Color(0x26000000))
      ..drawRRect(r, _z(const Color(0x26FFE0B0), 0.24 * p.m));
  }

  /// Was schon an der Quittung steckt. [ueber] ist die Zeile unter dem Finger.
  void gesteckt(Canvas c, {int? ueber, double zeit = 0}) {
    final m = p.m;
    if (ueber != null) {
      c.drawRect(p.zeilen[ueber].deflate(0.2 * m), Paint()..color = Color.fromRGBO(226, 168, 70, 0.26 + 0.06 * math.sin(zeit * 6)));
    }
    if (s.falscheZeile case final f? when s.seitFalsch < 0.7) {
      final q = p.zeilen[f], a = 1 - s.seitFalsch / 0.7, x = q.right - 13 * m - s.zeilen[f].zahl * 5 * m;
      for (final d in const [1.0, -1.0]) {
        c.drawLine(Offset(x - 1.4 * m, q.center.dy - 1.2 * m * d), Offset(x + 1.4 * m, q.center.dy + 1.2 * m * d), _z(Color.fromRGBO(168, 90, 52, a), 0.7 * m));
      }
    }
    for (final h in s.schilder.where((h) => h.sitzt != null)) {
      final hin = p.platz(h.sitzt!, h.platz!), q = Curves.easeOutCubic.transform(math.min(1, h.seit / 0.3)), o = Offset.lerp(p.karte.center, hin, q)!, gross = math.min(1.0, p.zeilen[h.sitzt!].height / (4.3 * m));
      c
        ..save()
        ..translate(o.dx + 2.6 * m * gross, o.dy)
        ..rotate(math.pi / 2 + 0.06 * math.sin(h.nr * 2.3))
        ..scale(m * gross * (1.6 - 0.6 * q));
      _klein(c, haken: h.seit > 0.25);
      c
        ..restore()
        ..drawCircle(hin + Offset(2.3 * m * gross, 0), 0.5 * m, Paint()..color = messing);
    }
  }
}
