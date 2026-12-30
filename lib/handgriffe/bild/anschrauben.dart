import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../anschrauben_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben das Schaltpult mit einer Spalte je Leitung, darunter die Nahaufnahme und die Ablage mit den Schildern.
class Schraubplan {
  Schraubplan(Rect frei, this.g, SchraubSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = s.orte.length, m = s.schilder.length, sp = math.min(3, m), reihen = (m / sp).ceil();
    if (hoch) {
      final oben = frei.top + 0.5, unten = g.height * 0.797, h = unten - oben, ab = math.min(reihen * 7.6 + 1, h * 0.22);
      pult = Rect.fromLTRB(1.4, oben, g.width - 1.4, oben + (h - ab) * 0.57);
      lupe = Rect.fromLTRB(1.4, pult.bottom + 1.2, g.width - 1.4, unten - ab - 0.8);
      ablage = Rect.fromLTRB(1.4, unten - ab, g.width - 1.4, unten);
    } else {
      final oben = math.max(11.2, frei.top - 4), unten = g.height * 0.8, h = unten - oben, rechts = g.width - (g.width > 118 ? 11 : 6), mitte = 2 + (rechts - 2) * 0.565, ab = reihen * math.min(6.6, h * 0.17) + 0.8;
      pult = Rect.fromLTRB(2, oben, mitte - 0.8, unten);
      lupe = Rect.fromLTRB(mitte + 0.8, oben, rechts, unten - ab - 1);
      ablage = Rect.fromLTRB(mitte + 0.8, unten - ab, rechts, unten);
    }
    final b = (pult.width - 1.6) / n;
    for (var i = 0; i < n; i++) {
      spalten.add(Rect.fromLTWH(pult.left + 0.8 + i * b, pult.top + 0.8, b, pult.height - 1.6));
    }
    final ab = ablage.deflate(0.4), db = ab.width / sp, dh = ab.height / reihen;
    for (var i = 0; i < m; i++) {
      // Eine halbe Reihe steht in der Mitte.
      final double leer = i ~/ sp == m ~/ sp ? (sp - m % sp) * db / 2 : 0;
      schilder.add(Rect.fromLTWH(ab.left + leer + (i % sp) * db, ab.top + (i ~/ sp) * dh, db, dh));
    }
    k = math.min(lupe.width / 49, lupe.height * 0.58 / 15);
    final sh = math.min(9.6, math.min(lupe.height * 0.38, lupe.width * 0.8 / form)), sb = sh * form;
    gross = Rect.fromCenter(center: Offset(lupe.center.dx, lupe.bottom - sh / 2 - 1.1), width: sb, height: sh);
    stecker = Offset(lupe.center.dx, lupe.top + 0.7 + (gross.top - lupe.top - 1) / 2);
  }

  static const teil = 0.62;

  /// Wie viel breiter als hoch ein Schild ist.
  static const form = 2.7;

  final Size g;
  final bool hoch;
  late final Rect pult, lupe, ablage, gross;
  final spalten = <Rect>[], schilder = <Rect>[];

  /// Mitte des großen Steckers in der Nahaufnahme und sein Maß.
  late final Offset stecker;
  late final double k;

  /// Lämpchen, Buchse, darunter der Platz für das Schild und die Spitze des Steckers, wenn er im Pult ruht.
  Offset lampe(int i) => Offset(spalten[i].center.dx, spalten[i].top + spalten[i].height * 0.07);
  Offset buchse(int i) => Offset(spalten[i].center.dx, spalten[i].top + spalten[i].height * 0.2);
  Rect fleck(int i) {
    final s = spalten[i], b = math.min(math.min(s.width - 0.7, 14.0), s.height * 0.19 * form);
    return Rect.fromCenter(center: Offset(s.center.dx, s.top + s.height * 0.375), width: b, height: b / form);
  }

  Offset ruht(int i) => Offset(spalten[i].center.dx, spalten[i].top + spalten[i].height * 0.49);
  double get kante => spalten.first.top + spalten.first.height * 0.86;

  /// So klein ist der Stecker auf dem Pult.
  double get klein => math.min(spalten.first.height * 0.38 / 33, spalten.first.width * 0.92 / 15);

  Offset schraube(int i) => Offset(i == 0 ? gross.left + gross.height * 0.3 : gross.right - gross.height * 0.3, gross.center.dy);
}

class Schraubmaler {
  Schraubmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _raum(c);
    });
    for (final o in s.orte) {
      _stecker.add(
        rastere(_feld.size * (p.k * dichte), (c) {
          c
            ..scale(p.k * dichte)
            ..translate(-_feld.left, -_feld.top);
          _maleStecker(c, o.spur, 40 + o.nr);
        }),
      );
    }
    for (final v in s.schilder) {
      _schilder.add(
        rastere(Size(p.gross.width + 1, p.gross.height + 1) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(0.5, 0.5);
          _maleSchild(c, p.gross.size, v.name, 70 + v.nr);
        }),
      );
    }
  }

  static const _feld = Rect.fromLTRB(-24.5, -7.6, 24.5, 7.6);

  final Schraubplan p;
  final SchraubSpiel s;
  final double dichte;
  late final ui.Image grund;
  final _stecker = <ui.Image>[], _schilder = <ui.Image>[];

  void dispose() {
    for (final b in [grund, ..._stecker, ..._schilder]) {
      b.dispose();
    }
  }

  static const _tinte = Color(0xFF241A10), _messing = Color(0xFFC9A24C);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  // ----------------------------------------------------------------- Das Pult

  void _raum(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 811);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(p.pult.center, r.longestSide * 0.7, const [Color(0xFF3A3531), Color(0xFF1F1C1A), Color(0xFF0E0C0B)], const [0, 0.55, 1]));
    // Schallwände: gelochte Platten.
    for (var y = 1.2; y < r.height; y += 2.4) {
      for (var x = (y ~/ 2.4).isEven ? 1.0 : 2.2; x < r.width; x += 2.4) {
        c.drawCircle(Offset(x, y), 0.3, Paint()..color = const Color(0x40000000));
      }
    }
    final q = Path()..addRRect(RRect.fromRectAndRadius(p.pult, const Radius.circular(1.6)));
    maleHolz(st, q, const Color(0xFF6B4528), h: 1.3);
    final innen = RRect.fromRectAndRadius(p.pult.deflate(0.8), const Radius.circular(1));
    c
      ..drawRRect(innen, Paint()..shader = ui.Gradient.linear(innen.outerRect.topLeft, innen.outerRect.bottomRight, const [Color(0xFF3B3633), Color(0xFF26221F), Color(0xFF171412)], const [0, 0.5, 1]))
      ..drawRRect(innen, _z(const Color(0x66E8C98A), 0.16));
    // Unten die Leiste, in der die Stecker ruhen.
    final leiste = Rect.fromLTRB(innen.left, p.kante, innen.right, innen.bottom);
    maleHolz(st, Path()..addRect(leiste), const Color(0xFF7A5030), h: 0.6);
    for (var i = 0; i < s.orte.length; i++) {
      final sp = p.spalten[i], f = p.fleck(i), l = p.lampe(i), b = p.buchse(i);
      if (i > 0) c.drawLine(Offset(sp.left, sp.top + 0.6), Offset(sp.left, p.kante - 0.6), _z(const Color(0x33E8C98A), 0.12));
      _flecken(c, f, i, 1);
      // Fassung und Buchse aus Messing.
      st
        ..metall(kreisPfad(l, 1.75), _messing, h: 0.3)
        ..kreis(l, 1.3, const Color(0xFF1B1613))
        ..metall(kreisPfad(b, 2.1), _messing, h: 0.4)
        ..kreis(b, 1.35, const Color(0xFF2A2420))
        ..kreis(b, 0.85, const Color(0xFF050404));
      st.kreis(Offset(sp.center.dx, p.kante + 0.9), 1.3, const Color(0xFF1A110A));
    }
    // Die Nahaufnahme: eine Lupe mit Messingrahmen.
    final lu = Path()..addRRect(RRect.fromRectAndRadius(p.lupe, const Radius.circular(1.6)));
    st.metall(lu, _messing, h: 1);
    final glas = RRect.fromRectAndRadius(p.lupe.deflate(0.7), const Radius.circular(1.1));
    c.drawRRect(glas, Paint()..shader = ui.Gradient.radial(p.lupe.center - Offset(p.lupe.width * 0.2, p.lupe.height * 0.2), p.lupe.width * 0.8, const [Color(0xFF4C4641), Color(0xFF2E2A27), Color(0xFF1A1715)], const [0, 0.5, 1]));
    // Die Ablage: ein flaches Tablett mit Filz.
    maleHolz(st, Path()..addRRect(RRect.fromRectAndRadius(p.ablage, const Radius.circular(1.1))), const Color(0xFF5A3B24), h: 0.8);
    c
      ..drawRRect(RRect.fromRectAndRadius(p.ablage.deflate(0.5), const Radius.circular(0.8)), Paint()..color = const Color(0xFF3A2C3E))
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, r.longestSide * 0.66, const [Color(0x00000000), Color(0x00000000), Color(0x8C040302)], const [0, 0.62, 1]));
  }

  /// Wo ein Schild war: ein heller Fleck mit zwei Löchern. Bei einer neuen Leitung nur die Löcher und frischer Staub.
  void _flecken(Canvas c, Rect f, int i, double gross) {
    final neu = s.orte[i].spur == 'neu', h = f.height, st = Stift(c, 90 + i);
    if (!neu) c.drawRRect(RRect.fromRectAndRadius(f.deflate(h * 0.06), Radius.circular(h * 0.12)), Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomRight, const [Color(0xFF6E655E), Color(0xFF59514B)]));
    for (final x in [f.left + h * 0.3, f.right - h * 0.3]) {
      c.drawCircle(Offset(x, f.center.dy), h * 0.085, Paint()..color = const Color(0xFF0C0A09));
      if (!neu) continue;
      c.drawCircle(Offset(x, f.center.dy), h * 0.1, _z(const Color(0xFFD9B07A), h * 0.03));
      for (var k = 0; k < 26; k++) {
        final w = st.z.zwischen(0, 6.3), d = h * st.z.zwischen(0.12, 0.42);
        c.drawCircle(Offset(x + math.cos(w) * d, f.center.dy + h * 0.1 + math.sin(w).abs() * d), h * st.z.zwischen(0.008, 0.026), Paint()..color = const Color(0xCCE3BF8C));
      }
    }
  }

  // ------------------------------------------------------------- Der Stecker

  /// Ein Stecker, wie er in der Hand liegt: links die Schnur, rechts die Spitze. [spur] ist, was seine Leute daran gelassen haben.
  static void _maleStecker(Canvas c, String spur, int samen) {
    final st = Stift(c, samen), z = st.z;
    const griff = Color(0xFF2B2523);
    final matt = spur == 'handschuh', neu = spur == 'neu';
    // Was dahinter liegt.
    switch (spur) {
      case 'lavendel':
        st.papier(gedreht(eckPfad(Offset.zero, 15, 9.6, 0.2), -0.12, const Offset(-4, -0.4)), const Color(0xFF8E9FC4), h: 0.4, fasern: 30);
        for (var i = 0; i < 6; i++) {
          st.strich(Offset(-10.2, -3.2 + i * 1.25), Offset(1.6 - (i % 3), -4.6 + i * 1.25), const Color(0x66303C66), 0.2);
        }
      case 'lineal':
        maleHolz(st, gedreht(eckPfad(Offset.zero, 21, 3.4, 0.1), 0.02, const Offset(-12.6, 5)), const Color(0xFFD9B35E), h: 0.4);
        for (var i = 0; i < 20; i++) {
          st.strich(Offset(-22.6 + i, 3.2 + i * 0.02), Offset(-22.6 + i, (i % 5 == 0 ? 4.7 : 4.0) + i * 0.02), const Color(0xCC4A3414), 0.13);
        }
    }
    // Die Schnur.
    final schnur = switch (spur) {
      'lineal' => Path()..moveTo(-22.4, 1.4)..quadraticBezierTo(-15, 1.6, -9, 0),
      'knoten' => Path()..moveTo(-24.4, 2)..cubicTo(-22, -2.4, -20, 3.4, -18, 0.4)..cubicTo(-16, -3, -15, 3.2, -12.6, 0.6)..quadraticBezierTo(-11, -0.6, -9, 0),
      _ => Path()..moveTo(-24.4, 3)..cubicTo(-20, 3.4, -17, -2.6, -9, 0),
    };
    st.strang(schnur, spur == 'katze' ? const Color(0xFF7A5C48) : const Color(0xFF6E3B2C), 1.7, h: 0.5);
    final m = schnur.computeMetrics().first;
    for (var d = 0.6; d < m.length; d += 1.1) {
      final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx);
      c.drawLine(t.position - n * 0.7 - t.vector * 0.35, t.position + n * 0.7 + t.vector * 0.35, _z(const Color(0x66F0D9B0), 0.24));
    }
    if (spur == 'lineal') {
      // Sauber abgeschnitten, und daneben steht, wann.
      st.koerper(eckPfad(const Offset(-22.4, 1.4), 0.9, 2.3, 0.1), const Color(0xFFE9DFC6), h: 0.2);
      st.papier(gedreht(eckPfad(Offset.zero, 6.6, 3.2, 0.2), -0.08, const Offset(-17.2, -3.6)), const Color(0xFFF3EAD2), h: 0.3, fasern: 8);
      maleText(c, '9:14', const Offset(-17.2, -3.6), 2.7, const Color(0xFF2C3A66), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
    }
    // Der Griff.
    final g = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-10, -3.4, 9, 3.4), const Radius.circular(1.6)));
    st.koerper(g, matt ? const Color(0xFF4A4340) : (neu ? const Color(0xFF332B2A) : griff), h: 0.7, glanz: matt ? 0.08 : 0.3, tief: 0.4);
    for (final x in const [-7.8, -6.6, -5.4, 5.0, 6.2]) {
      st.strich(Offset(x, -3), Offset(x, 3), const Color(0x88000000), 0.36);
      st.strich(Offset(x + 0.34, -3), Offset(x + 0.34, 3), const Color(0x22FFFFFF), 0.14);
    }
    if (!matt) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.4, -2.5, 4.2, -1.5), const Radius.circular(0.5)), Paint()..color = Color.fromRGBO(255, 255, 255, neu ? 0.5 : 0.28));
    }
    st
      ..metall(Path()..addRect(const Rect.fromLTRB(9, -2.6, 11.4, 2.6)), _messing, h: 0.3)
      ..metall(Path()..addRect(const Rect.fromLTRB(11.4, -1.5, 17.2, 1.5)), const Color(0xFFD9B45C), h: 0.3)
      ..koerper(Path()..addRect(const Rect.fromLTRB(17.2, -1.4, 18, 1.4)), const Color(0xFF1E1A18), h: 0)
      ..metall(Path()..moveTo(18, -1.3)..lineTo(20.4, -1.3)..cubicTo(21, -0.6, 21.4, -1.5, 22.4, -1.1)..quadraticBezierTo(23.6, 0, 22.4, 1.1)..cubicTo(21.4, 1.5, 21, 0.6, 20.4, 1.3)..lineTo(18, 1.3)..close(), const Color(0xFFD9B45C), h: 0.3);
    if (neu) {
      for (final (x, y, r) in const <(double, double, double)>[(13.6, -0.7, 1.5), (-1.5, -2, 1.9)]) {
        for (var i = 0; i < 4; i++) {
          final d = Offset.fromDirection(i * math.pi / 2 + 0.2, r);
          st.strich(Offset(x, y), Offset(x, y) + d, const Color(0xCCFFF6DC), 0.22);
        }
      }
    }

    // Was davor ist oder darauf klebt.
    switch (spur) {
      case 'vogel':
        st.strich(const Offset(-1.2, 3.1), const Offset(-0.9, 4.4), const Color(0xCCE8DCC0), 0.14);
        // Ein Zaunkönig, mit der Schere geschnitten: rund, klein, der Schwanz steht hoch.
        final v = (Path()..moveTo(3.5, -0.9)..lineTo(2.2, -1.35)..cubicTo(1.6, -2.3, 0.4, -2, 0, -1.1)..cubicTo(-0.7, -0.5, -1.5, -0.6, -2, -1)..lineTo(-2.7, -3)..lineTo(-3.5, -2.7)..cubicTo(-3.3, -1, -3, 0.4, -1.9, 1.3)..cubicTo(-0.7, 2.2, 1.2, 1.9, 2, 0.4)..cubicTo(2.3, -0.1, 2.3, -0.5, 2.3, -0.8)..close()).shift(const Offset(-0.6, 5.3));
        st
          ..hauch(const Offset(-0.6, 5.4), 5.4, const Color(0x59F2DDB0))
          ..koerper(v, const Color(0xFF1B1B20), h: 0.35, glanz: 0.12)
          ..linie(v, const Color(0xE6F0E4C8), 0.12)
          ..strich(const Offset(-0.9, 7), const Offset(-1.1, 7.6), const Color(0xFF1B1B20), 0.16)
          ..strich(const Offset(-0.1, 7), const Offset(-0.1, 7.6), const Color(0xFF1B1B20), 0.16)
          ..kreis(const Offset(0.75, 3.95), 0.17, const Color(0xFFE8DCC0))
          ..linie(Path()..moveTo(-1.9, 5.1)..quadraticBezierTo(-0.7, 6.4, 0.6, 5.3), const Color(0x99E8DCC0), 0.13);
      case 'lavendel':
        for (final (x, y, w) in const <(double, double, double)>[(-5.6, 2.4, 0.16), (-5, 3.4, 0.02)]) {
          final a = Offset(x - 5, y + 1), b = a + Offset(math.cos(w), -math.sin(w)) * 17;
          st.strich(a, b, const Color(0xFF6E8A5A), 0.36);
          for (var i = 0; i < 16; i++) {
            final q = Offset.lerp(a, b, 0.5 + i / 32)! + Offset(0, (i.isEven ? -0.62 : 0.62));
            st.koerper(ovalPfad(q, 1.15, 0.85), i % 3 == 0 ? const Color(0xFF9A86CC) : const Color(0xFF7D66B4), h: 0.12, kante: 0.06);
          }
        }
        st.strang(Path()..moveTo(-3.6, -3.5)..lineTo(-3.4, 4.6), const Color(0xFFD9CDB0), 0.36);
      case 'watte':
        for (var i = 0; i < 34; i++) {
          final o = Offset(z.zwischen(7.4, 17), z.zwischen(-3.4, 3.6)), r = z.zwischen(1.1, 2.2);
          c.drawCircle(o + const Offset(0.2, 0.4), r, Paint()..color = const Color(0x14000000));
          st.hauch(o, r * 1.5, const Color(0xE6FBFAF4));
        }
        for (var i = 0; i < 26; i++) {
          final o = Offset(z.zwischen(7, 17.4), z.zwischen(-3.6, 3.6));
          c.drawArc(Rect.fromCircle(center: o, radius: z.zwischen(0.6, 1.3)), z.zwischen(0, 6), 1.8, false, _z(const Color(0x40A8A294), 0.12));
        }
      case 'handschuh':
        // Nie eine Fingerspur, nur das feine Gewebe von Handschuhen.
        c
          ..save()
          ..clipPath(g);
        for (var i = -14; i < 26; i++) {
          c
            ..drawLine(Offset(i * 0.8 - 4, -4), Offset(i * 0.8 + 3, 4), _z(const Color(0x1FFFFFFF), 0.12))
            ..drawLine(Offset(i * 0.8 + 3, -4), Offset(i * 0.8 - 4, 4), _z(const Color(0x22000000), 0.12));
        }
        c.restore();
        st.koerper(kreisPfad(const Offset(-1.6, 5.2), 1.15), const Color(0xFFF1EDE2), h: 0.4, glanz: 0.5);
        for (final d in const [Offset(-0.35, -0.3), Offset(0.35, -0.3), Offset(-0.35, 0.35), Offset(0.35, 0.35)]) {
          st.kreis(const Offset(-1.6, 5.2) + d, 0.16, const Color(0xFF6E6252));
        }
        st.linie(Path()..moveTo(-0.6, 5.5)..quadraticBezierTo(1.4, 6.6, 3.4, 5.2), const Color(0xCCF1EDE2), 0.16);
      case 'neu':
        for (final (x, y, w) in const <(double, double, double)>[(-3.4, 5.2, 0.3), (2.2, 5.7, -0.4), (6.4, 4.9, 0.8)]) {
          st.linie(gedreht(Path()..addArc(const Rect.fromLTRB(-1.5, -0.8, 1.5, 0.8), 0.3, 4.6), w, Offset(x, y)), const Color(0xFFE3BF8C), 0.42);
        }
      case 'kruemel':
        final b = Path()..moveTo(-3.2, 6.8)..cubicTo(-7, 6.4, -6.4, 2.2, -2.6, 2.8)..cubicTo(-1, 3.1, -0.6, 4.4, 0.6, 4.2)..quadraticBezierTo(0.2, 5.4, -0.6, 5.4)..quadraticBezierTo(-0.8, 6.6, -3.2, 6.8)..close();
        st.koerper(b, const Color(0xFFC98A48), h: 0.5);
        for (var i = 0; i < 46; i++) {
          final o = Offset(z.zwischen(-9, 9), z.zwischen(-3, 6.6));
          st.koerper(st.klecks(o, z.zwischen(0.18, 0.5), z.zwischen(0.16, 0.42), ecken: 6), i % 4 == 0 ? const Color(0xFF3A3430) : const Color(0xFFD9A565), h: 0.12, kante: 0.04);
        }
      case 'tinte':
        for (final (x, y, w) in const <(double, double, double)>[(-3.2, -0.6, 0.3), (0.4, 0.6, 0.1), (3.4, -0.9, -0.2)]) {
          c
            ..save()
            ..translate(x, y)
            ..rotate(w);
          for (var i = 0; i < 4; i++) {
            c.drawOval(Rect.fromCenter(center: Offset.zero, width: 2.8 - i * 0.66, height: 3.8 - i * 0.9), _z(const Color(0xE65C7FD6), 0.3));
          }
          c.restore();
        }
        st.koerper(st.klecks(const Offset(-6.6, 5.2), 1.7, 1.2), const Color(0xFF2C468F), h: 0.1, glanz: 0.4);
      case 'schleife':
        const f = Color(0xFFE58FA8);
        for (final v in const [-1.0, 1.0]) {
          st
            ..koerper(Path()..moveTo(-1, 0)..cubicTo(-1 + v * 2, -5.6, -1 + v * 7, -4.4, -1 + v * 5.6, -0.6)..cubicTo(-1 + v * 5, 1.4, -1 + v * 2, 1, -1, 0)..close(), f, h: 0.4, glanz: 0.3)
            ..koerper(Path()..moveTo(-1.4, 0)..lineTo(-0.6 + v * 3.2, 6.6)..lineTo(-0.6 + v * 1.5, 6)..lineTo(-0.8, 0.6)..close(), ton(f, -0.08), h: 0.3);
        }
        st.koerper(eckPfad(const Offset(-1, -0.2), 2.2, 2.4, 0.7), ton(f, 0.08), h: 0.3);
      case 'pflaster':
        for (final w in const [0.55, -0.55]) {
          final q = gedreht(eckPfad(Offset.zero, 11, 3, 1.5), w, const Offset(-0.6, 0.2));
          st.koerper(q, const Color(0xFFE6B88E), h: 0.25, glanz: 0.12, tief: 0.1);
          for (var i = -4; i <= 4; i++) {
            if (i.abs() < 2) continue;
            for (final y in const [-0.7, 0.7]) {
              st.kreis(const Offset(-0.6, 0.2) + Offset(i * 1.05 * math.cos(w) - y * math.sin(w), i * 1.05 * math.sin(w) + y * math.cos(w)), 0.16, const Color(0x99A8764E));
            }
          }
        }
        st.koerper(gedreht(eckPfad(Offset.zero, 2.8, 2.8, 0.3), 0.55, const Offset(-0.6, 0.2)), const Color(0xFFF3E3CC), h: 0.1);
      case 'wolle':
        c
          ..save()
          ..clipPath(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-10.6, -4.1, 7.4, 4.1), const Radius.circular(1.8))));
        for (var x = -11.0; x < 8; x += 1.0) {
          final f = const [Color(0xFFD9774E), Color(0xFFF0E4CC), Color(0xFF4F8A8B), Color(0xFFF0E4CC)][((x + 11) ~/ 2.4) % 4];
          for (var y = -4.6; y < 5; y += 1.15) {
            c
              ..drawLine(Offset(x, y), Offset(x + 0.62, y + 0.6), _z(ton(f, -0.06), 0.72))
              ..drawLine(Offset(x, y + 1.15), Offset(x + 0.62, y + 0.6), _z(ton(f, 0.1), 0.72));
          }
        }
        c
          ..drawRect(const Rect.fromLTRB(-11, -4.2, 8, 4.2), Paint()..shader = ui.Gradient.linear(const Offset(0, -4.2), const Offset(0, 4.2), const [Color(0x33FFFFFF), Color(0x00000000), Color(0x73000000)], const [0, 0.4, 1]))
          ..restore();
        st.koerper(kreisPfad(const Offset(-10.4, -3.4), 1.5), const Color(0xFFF0E4CC), h: 0.3);
      case 'farbe':
        for (final (i, (x, y, r)) in const <(double, double, double)>[(-6.4, -1.4, 1.5), (-2.2, 1.6, 1.1), (1.4, -1.6, 1.7), (5.6, 1.2, 1.3), (-9, 5.4, 1.2), (3.4, 5.6, 0.9), (12.6, 0.4, 1.0), (-14, -0.4, 1.0), (7.6, -2.4, 0.8)].indexed) {
          final f = const [Color(0xFFE3A93C), Color(0xFF4FA3B5), Color(0xFFE5785A), Color(0xFF7DB26A), Color(0xFFB98AD0)][i % 5];
          st.koerper(st.klecks(Offset(x, y), r, r * 0.85, unruhe: 0.24), f, h: 0.15, glanz: 0.4);
          st.kreis(Offset(x + r * 1.5, y - r * 0.6), r * 0.24, f);
        }
      case 'katze':
        for (final x in const [-17.6, -16.4, -15.2]) {
          st.strich(Offset(x, -2.6), Offset(x + 1.6, 2), const Color(0xFFF3DFC0), 0.36);
        }
        for (var i = 0; i < 26; i++) {
          final a = Offset(z.zwischen(-20, 12), z.zwischen(-3.6, 5.6)), w = z.zwischen(-0.8, 0.8), l = z.zwischen(2, 4.4);
          st.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(a.dx + l * 0.5, a.dy + w * 2.4, a.dx + l, a.dy + w), i.isEven ? const Color(0xE6E9A85C) : const Color(0xCCF6E3C4), 0.17);
        }
      case 'knoten':
        for (final (x, y) in const <(double, double)>[(-19.4, 1), (-15.8, -0.4), (-12.2, 0.4)]) {
          st
            ..strang(Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: 2.6, height: 3.4)), const Color(0xFF6E3B2C), 1.5, h: 0.4)
            ..strang(Path()..moveTo(x - 1.4, y + 1.2)..quadraticBezierTo(x, y - 1.6, x + 1.4, y + 0.9), const Color(0xFF7D4736), 1.4, h: 0.3);
        }
      case 'mehl':
        const o = Offset(-0.6, 0.6), f = Color(0xD9F6F1E6);
        c.drawPath(st.klecks(o, 2.7, 2.3, unruhe: 0.08), Paint()..color = f);
        for (final (w, l, d) in const <(double, double, double)>[(-2.35, 5.2, 1.15), (-1.85, 5.9, 1.2), (-1.4, 5.8, 1.15), (-0.98, 5, 1.0), (0.1, 4.4, 1.15)]) {
          c.drawLine(o + Offset.fromDirection(w, 2), o + Offset.fromDirection(w, l), _z(f, d));
        }
        st.koernung(eckPfad(Offset.zero, 24, 13), 240, const Color(0x99FFFFFF), const Color(0x55F0E8D8), r: 0.18);
      case 'noten':
        final q = Path()..addPolygon(const [Offset(-6.4, 1.6), Offset(6.4, 0.8), Offset(6.8, 6.6), Offset(-6, 7.2)], true);
        st.papier(q, const Color(0xFFF5EDD8), h: 0.4, fasern: 20);
        for (var i = 0; i < 5; i++) {
          st.strich(Offset(-5.6, 2.6 + i * 0.86), Offset(6, 2.0 + i * 0.86), const Color(0xAA4A4038), 0.12);
        }
        for (final (x, y) in const <(double, double)>[(-3.2, 5.2), (0, 3.6), (3.4, 4.6)]) {
          c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 1.4, height: 1), Paint()..color = _tinte);
          st.strich(Offset(x + 0.62, y), Offset(x + 0.62, y - 2.8), _tinte, 0.2);
        }
    }
  }

  // ------------------------------------------------------------- Die Schilder

  static void _maleSchild(Canvas c, Size g, String name, int samen) {
    final st = Stift(c, samen), r = Offset.zero & g, h = g.height;
    final q = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(h * 0.14)));
    maleBlech(st, q, const Color(0xFFD9B45C), h: h * 0.04);
    c.drawRRect(RRect.fromRectAndRadius(r.deflate(h * 0.07), Radius.circular(h * 0.09)), _z(const Color(0x88604218), h * 0.02));
    for (final x in [h * 0.3, g.width - h * 0.3]) {
      st
        ..kreis(Offset(x, h / 2), h * 0.11, const Color(0xFF1A120A))
        ..linie(kreisPfad(Offset(x, h / 2), h * 0.12), const Color(0xAAF8E4AE), h * 0.02);
    }
    final platz = g.width - h * 1.05;
    var t = h * 0.52;
    while (t > h * 0.2) {
      final m = TextPainter(text: TextSpan(text: name, style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 30, height: 1)), textDirection: TextDirection.ltr)..layout();
      final passt = m.width * t / 30 < platz;
      m.dispose();
      if (passt) break;
      t *= 0.94;
    }
    maleText(c, name, r.center + Offset(0, h * 0.025), t, const Color(0x99FFF0C4), schrift: MSchriftFamilie.titel, zeile: 1);
    maleText(c, name, r.center, t, const Color(0xFF3A2408), schrift: MSchriftFamilie.titel, zeile: 1);
  }

  /// Ein Schild an seinem Platz [r], um [w] gedreht. Mit [schrauben] sitzt es vor der Leitung.
  void schild(Canvas c, int i, Rect r, {double w = 0, List<double>? schrauben, Offset? dreh, double alpha = 1, double hell = 0}) {
    final b = _schilder[i], k = r.height / p.gross.height, um = dreh ?? r.center;
    c
      ..save()
      ..translate(um.dx, um.dy)
      ..rotate(w)
      ..translate(-um.dx, -um.dy);
    final o = Rect.fromCenter(center: r.center, width: (p.gross.width + 1) * k, height: (p.gross.height + 1) * k);
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), o, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));
    if (hell > 0.01) c.drawRRect(RRect.fromRectAndRadius(o, Radius.circular(r.height * 0.2)), _z(Color.fromRGBO(255, 236, 180, 0.9 * hell), 0.3));
    c.restore();
    if (schrauben == null) return;
    for (final (j, d) in schrauben.indexed) {
      schraube(c, Offset(j == 0 ? r.left + r.height * 0.3 : r.right - r.height * 0.3, r.center.dy), r.height * 0.17, d);
    }
  }

  /// Wie groß ein Schild auf der Ablage, in der Hand und am Pult ist.
  Rect passend(Rect platz, [double mal = 0.92]) {
    final k = math.min(platz.width / p.gross.width, platz.height / p.gross.height) * mal;
    return Rect.fromCenter(center: platz.center, width: p.gross.width * k, height: p.gross.height * k);
  }

  static void schraube(Canvas c, Offset o, double r, double d) {
    final raus = 1 - d, k = r * (1 + 0.35 * raus), h = o - Offset(raus * r * 0.3, raus * r * 0.45);
    c
      ..drawCircle(o + Offset(r * (0.15 + raus * 0.5), r * (0.25 + raus * 0.7)), k, Paint()..color = const Color(0x66000000))
      ..drawCircle(h, k, Paint()..shader = ui.Gradient.radial(h - Offset(k * 0.4, k * 0.4), k * 1.7, const [Color(0xFFF6F3EC), Color(0xFFA9A8A4), Color(0xFF55534F)], const [0, 0.5, 1]))
      ..drawCircle(h, k, _z(const Color(0x99302E2B), k * 0.1));
    final s = Offset.fromDirection(0.5 + d * SchraubSpiel.umdrehungen * 2 * math.pi, k * 0.78);
    c
      ..drawLine(h - s, h + s, _z(const Color(0xFF2A2825), k * 0.3))
      ..drawLine(h - s + Offset(0, k * 0.13), h + s + Offset(0, k * 0.13), _z(const Color(0x66FFFFFF), k * 0.08));
  }

  /// Der Schraubenzieher sitzt auf der Schraube, sein Griff dreht sich mit.
  void zieher(Canvas c, Offset o, double r, double d) {
    final e = o + Offset(r * 4.4, r * 5.2), a = Offset(r * 4.4, r * 5.2), n = Offset(-a.dy, a.dx) / a.distance, f = a / a.distance;
    c
      ..drawLine(o + const Offset(0.3, 0.6), e + const Offset(0.3, 0.6), _z(const Color(0x66000000), r * 0.7))
      ..drawLine(o, e, _z(const Color(0xFF8E9296), r * 0.62))
      ..drawLine(o - n * r * 0.1, e - n * r * 0.1, _z(const Color(0xFFE6E8EA), r * 0.18));
    final g = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, -r * 1.15, r * 6.2, r * 2.3), Radius.circular(r * 0.9)));
    c
      ..save()
      ..translate(e.dx, e.dy)
      ..rotate(math.atan2(f.dy, f.dx))
      ..drawPath(g.shift(Offset(r * 0.1, r * 0.4)), Paint()..color = const Color(0x55000000))
      ..drawPath(g, Paint()..shader = ui.Gradient.linear(Offset(0, -r * 1.15), Offset(0, r * 1.15), const [Color(0xFFF0A25A), Color(0xFFD9702E), Color(0xFF7E3A14)], const [0, 0.4, 1]))
      ..clipPath(g);
    // Die Rillen wandern, solange man dreht.
    final v = d * SchraubSpiel.umdrehungen * 2 * math.pi;
    for (var i = 0; i < 8; i++) {
      final w = (v + i * math.pi / 4) % (2 * math.pi);
      if (w > math.pi) continue;
      final y = -math.cos(w) * r * 1.1;
      c.drawLine(Offset(r * 0.8, y), Offset(r * 5.4, y), _z(Color.fromRGBO(60, 24, 6, 0.55 * math.sin(w)), r * 0.24));
    }
    c.restore();
  }

  // ------------------------------------------------------------- Bewegliches

  /// Ein Lämpchen, [an] von 0 bis 1.
  void lampe(Canvas c, int i, double an, {bool fest = false}) {
    final o = p.lampe(i), f = fest ? const Color(0xFFFFC35A) : const Color(0xFFFFF0C8);
    c.drawCircle(o, 1.25, Paint()..shader = ui.Gradient.radial(o - const Offset(0.4, 0.4), 1.9, [Color.lerp(const Color(0xFF8A7F72), const Color(0xFFFFFFFF), an)!, Color.lerp(const Color(0xFF4A433C), f, an)!, Color.lerp(const Color(0xFF26211D), ton(f, -0.3), an)!], const [0, 0.5, 1]));
    if (an > 0.02) c.drawCircle(o, 5, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 5, [f.withValues(alpha: 0.5 * an), f.withValues(alpha: 0)]));
  }

  void _bild(Canvas c, int i) {
    final b = _stecker[i];
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), _feld, Paint()..filterQuality = FilterQuality.medium);
  }

  /// Der kleine Stecker am Pult. [hoch] von 0 (ruht in der Leiste) bis 1 (steckt in der Buchse, man sieht ihm auf den Rücken).
  void klein(Canvas c, int i, double hoch, {double hell = 0}) {
    final k = p.klein, a = p.ruht(i), b = p.buchse(i), auf = Curves.easeInOut.transform((hoch * 1.7).clamp(0.0, 1.0)), rein = Curves.easeIn.transform(((hoch - 0.5) * 2).clamp(0.0, 1.0));
    final spitze = Offset.lerp(a, b, auf)!, lang = 1 - 0.94 * rein, loch = Offset(p.spalten[i].center.dx, p.kante + 0.9), ende = spitze + Offset(0, 46 * k * lang);
    if (ende.dy < loch.dy + 1) {
      final q = Path()..moveTo(ende.dx, ende.dy - 0.4)..cubicTo(ende.dx + 1 + p.spalten[i].width * 0.42 * auf, ende.dy + 2.4, loch.dx + p.spalten[i].width * 0.42 * auf, loch.dy - 6, loch.dx, loch.dy + 0.9);
      c
        ..drawPath(q.shift(const Offset(0.3, 0.5)), _z(const Color(0x59000000), 1.8 * k))
        ..drawPath(q, _z(const Color(0xFF5A2E22), 1.8 * k))
        ..drawPath(q.shift(Offset(-0.35 * k, 0)), _z(const Color(0xFFA2604A), 0.5 * k));
    }
    if (lang > 0.1) {
      c
        ..save()
        ..clipRect(Rect.fromLTRB(p.spalten[i].left, p.spalten[i].top, p.spalten[i].right, p.kante + 1.3))
        ..translate(spitze.dx, spitze.dy)
        ..rotate(-math.pi / 2)
        ..scale(k * lang, k)
        ..translate(-23, 0);
      if (hell > 0.01) c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-12, -5, 23.6, 5), const Radius.circular(4)), Paint()..color = Color.fromRGBO(255, 230, 170, 0.24 * hell));
      _bild(c, i);
      c.restore();
    }
    if (rein <= 0.4) return;
    final r = 4.2 * k * (0.7 + 0.3 * rein);
    c
      ..drawCircle(b + Offset(0.3 * r, 0.5 * r), r, Paint()..color = const Color(0x66000000))
      ..drawCircle(b, r, Paint()..shader = ui.Gradient.radial(b - Offset(r * 0.4, r * 0.4), r * 1.8, const [Color(0xFF7A6E68), Color(0xFF332B29), Color(0xFF120E0D)], const [0, 0.5, 1]))
      ..drawCircle(b, r * 0.86, _z(const Color(0x40FFFFFF), r * 0.07))
      ..drawCircle(b + Offset(r * 0.1, r * 0.1), r * 0.42, Paint()..color = const Color(0xFF5A2E22));
  }

  /// Die Nahaufnahme einer Leitung, [auf] von 0 bis 1 aufgeblendet.
  void nah(Canvas c, int i, double auf, double zeit) {
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(p.lupe.deflate(0.7), const Radius.circular(1.1)));
    _flecken(c, p.gross, i, 1);
    c
      ..save()
      ..translate(p.stecker.dx, p.stecker.dy + 0.15 * math.sin(zeit * 1.4))
      ..scale(p.k * (0.9 + 0.1 * Curves.easeOutBack.transform(auf)))
      ..rotate(-0.03);
    _bild(c, i);
    c.restore();
    if (auf < 1) c.drawRect(p.lupe, Paint()..color = Color.fromRGBO(30, 26, 24, 0.8 * (1 - auf)));
    // Glas.
    c
      ..drawPath(vieleck([p.lupe.topLeft + const Offset(3, 0), p.lupe.topLeft + const Offset(9, 0), p.lupe.bottomLeft + const Offset(-1, 0), p.lupe.bottomLeft + const Offset(-7, 0)]), Paint()..color = const Color(0x0DFFFFFF))
      ..restore();
  }

  /// Noch nichts ausgesucht: eine blasse Lupe.
  void leer(Canvas c, double zeit) {
    final o = p.lupe.center, r = math.min(p.lupe.width, p.lupe.height) * 0.2, f = Color.fromRGBO(242, 200, 119, 0.3 + 0.1 * math.sin(zeit * 2.4));
    c
      ..drawCircle(o - Offset(r * 0.3, r * 0.3), r, _z(f, r * 0.16))
      ..drawLine(o + Offset(r * 0.46, r * 0.46), o + Offset(r * 1.3, r * 1.3), _z(f, r * 0.3));
  }

  /// Ein Schein um einen Platz, an den das Schild passt.
  void leuchte(Canvas c, Rect r, double hell) => c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.3), Radius.circular(r.height * 0.16)), _z(Color.fromRGBO(255, 224, 150, 0.9 * hell), 0.3));

  /// Ein Rahmen um die Leitung, die man in der Nahaufnahme sieht.
  void rahmen(Canvas c, int i, double zeit) {
    final r = p.spalten[i];
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(r.left + 0.2, r.top + 0.2, r.right - 0.2, p.kante - 0.3), const Radius.circular(0.9)), _z(const Color(0xCCF2C877), 0.28));
  }
}
