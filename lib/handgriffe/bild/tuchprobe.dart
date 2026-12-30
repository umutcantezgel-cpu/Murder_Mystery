import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../stil/stil.dart';
import '../tuchprobe_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wo die Hand liegt, wo die Tücher warten und wo die Zettel hängen.
class Tuchplan {
  Tuchplan(Rect frei, this.g, TuchSpiel s) : hoch = g.height > g.width * 0.9 {
    final Rect oben, unten;
    if (hoch) {
      m = math.min(g.width / 57, (g.height * 0.8 - frei.top) / 77);
      final y = frei.top + 1;
      oben = Rect.fromLTRB(2.4, y, g.width - 2.4, y + 17 * m);
      tisch = Rect.fromLTRB(1.6, oben.bottom + 2 * m, g.width - 1.6, oben.bottom + 43 * m);
      unten = Rect.fromLTRB(2, tisch.bottom + 2 * m, g.width - 2, tisch.bottom + 15.6 * m);
    } else {
      m = math.min(g.width / 122, g.height / 57);
      final y = math.max(10.8, math.min(frei.top, 11.6)), x = g.width * 0.37;
      oben = Rect.fromLTRB(2.4, y, x - 1.6, y + 24 * m);
      // Unten wird es am quer gehaltenen Handy dunkel, darum warten die Tücher über dem Tisch.
      unten = Rect.fromLTRB(x, y - 0.6, g.width - 10.5, y + 11.8 * m);
      tisch = Rect.fromLTRB(x, unten.bottom + 1.8 * m, g.width - 10.5, math.min(g.height - 1.6, unten.bottom + 32.6 * m));
    }
    final n = s.saetze.length, spalten = n > 3 || hoch && n > 2 ? 2 : 1, zeilen = (n / spalten).ceil(), b = oben.width / spalten, h = oben.height / zeilen;
    for (var i = 0; i < n; i++) {
      zettel.add(Rect.fromLTWH(oben.left + (i % spalten) * b, oben.top + (i ~/ spalten) * h, i == n - 1 && spalten == 2 && n.isOdd ? oben.width : b, h).deflate(0.5 * m));
    }
    final f = unten.width / s.tuecher.length;
    for (var i = 0; i < s.tuecher.length; i++) {
      faecher.add(Rect.fromLTWH(unten.left + i * f, unten.top, f, unten.height));
    }
    k = math.min(tisch.width / 54, tisch.height / 38);
    breit = tisch.width / k;
    tief = tisch.height / k;
    hand = Offset(breit * (hoch ? 0.5 : 0.48), tief * 0.56);
  }

  final Size g;
  final bool hoch;
  late final double m, k, breit, tief;
  late final Rect tisch;

  /// Auf dem Tisch wird in eigenen Einheiten gerechnet, ab der linken oberen Ecke.
  late final Offset hand;
  final zettel = <Rect>[], faecher = <Rect>[];

  static const teil = 0.36;

  Offset welt(Offset o) => tisch.topLeft + o * k;
  Offset lokal(Offset p) => (p - tisch.topLeft) / k;

  /// Hier liegt die vordere Kante, wenn man ein Tuch nimmt.
  Offset get anfang => Offset(hand.dx - 17, hand.dy);
}

/// Zeichnet Tücher, die über einen Tisch gezogen werden, und die Hand darunter.
class Tuchmaler {
  Tuchmaler(this.p, this.s, {required this.dichte, this.palazzo = false}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _tisch(c);
    });
    hand = rastere(_handmass * (p.k * dichte), (c) {
      c
        ..scale(p.k * dichte)
        ..translate(_handmass.width / 2, 27);
      flacheHand(Stift(c, 21), aermel: palazzo ? const Color(0xFF8C2A34) : const Color(0xFF4A6178), spitze: palazzo);
    });
    for (final t in s.tuecher) {
      final r = p.faecher[t.nr].size;
      gelegt.add(
        rastere(r * dichte, (c) {
          c.scale(dichte);
          _gelegt(c, t.art, r, palazzo);
        }),
      );
    }
  }

  final Tuchplan p;
  final TuchSpiel s;
  final double dichte;

  /// Ein Tisch aus Marmor, und die Hand steckt in einer Livree mit Spitze am Ärmel.
  final bool palazzo;
  late final ui.Image grund, hand;
  final gelegt = <ui.Image>[];
  static const _handmass = Size(24, 41);

  void dispose() {
    grund.dispose();
    hand.dispose();
    for (final b in gelegt) {
      b.dispose();
    }
  }

  static const farben = {
    Tuchart.boa: Color(0xFFE9B7C4),
    Tuchart.seide: Color(0xFF3FA39B),
    Tuchart.tischdecke: Color(0xFFE9E2CF),
    Tuchart.stola: Color(0xFF9A9CA2),
    Tuchart.strickschal: Color(0xFFD9A43C),
    Tuchart.spitze: Color(0xFFF3EBD8),
    Tuchart.samt: Color(0xFF2F6148),
    Tuchart.netz: Color(0xFF9A7B4E),
  };

  /// Im Palazzo ist der Samt dunkelrot wie die Vorhänge.
  static Color _farbe(Tuchart a, bool palazzo) => palazzo && a == Tuchart.samt ? const Color(0xFF6E2238) : farben[a]!;
  static const _tinte = Color(0xFF2C3352), _gold = Color(0xFFD8AF52), _haut = Color(0xFFDDAE88);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  void _tisch(Canvas c) {
    final st = Stift(c, 31), r = Offset.zero & p.g, t = p.tisch, m = p.m;
    maleHolz(st, Path()..addRect(r.inflate(1)), const Color(0xFF3A2B22), h: 0);
    c.drawRect(r, Paint()..shader = ui.Gradient.radial(t.center, p.g.longestSide * 0.7, const [Color(0x2EFFC98A), Color(0x00000000), Color(0xA6060403)], const [0, 0.45, 1]));
    final rahmen = Path()..addRRect(RRect.fromRectAndRadius(t.inflate(0.4 * m), Radius.circular(1.6 * m)));
    st.schatten(rahmen, h: 1 * m);
    c
      ..save()
      ..clipPath(rahmen);
    // Ein Kantinentisch: helle Platte mit Sprenkeln und ein Ring von einer Tasse.
    c.drawRect(t.inflate(m), Paint()..shader = ui.Gradient.radial(t.center - Offset(t.width * 0.2, t.height * 0.3), t.longestSide * 0.8, palazzo ? const [Color(0xFFD8D2CC), Color(0xFFB4ACA8), Color(0xFF77706F)] : const [Color(0xFFCBBF9F), Color(0xFFB3A583), Color(0xFF7F7359)], const [0, 0.5, 1]));
    if (palazzo) {
      // Adern im Stein.
      for (var i = 0; i < 16; i++) {
        var o = Offset(st.z.zwischen(t.left, t.right), st.z.zwischen(t.top, t.bottom));
        final weg = Path()..moveTo(o.dx, o.dy), w = st.z.zwischen(0.2, 1.1);
        for (var k = 0; k < 7; k++) {
          o += Offset.fromDirection(w + st.z.zwischen(-0.7, 0.7), st.z.zwischen(1.6, 4) * m);
          weg.lineTo(o.dx, o.dy);
        }
        st.linie(weg, i.isEven ? const Color(0x55786A70) : const Color(0x55FFFFFF), st.z.zwischen(0.12, 0.4) * m);
      }
    }
    for (var i = 0; i < 900; i++) {
      final o = Offset(st.z.zwischen(t.left, t.right), st.z.zwischen(t.top, t.bottom));
      st.strich(o, o + Offset(st.z.zwischen(-0.5, 0.5), st.z.zwischen(-0.4, 0.4)) * m, i.isEven ? const Color(0x2EFFFFFF) : const Color(0x26503A20), 0.13 * m);
    }
    final ring = t.topLeft + Offset(t.width * 0.86, t.height * 0.24);
    c
      ..drawCircle(ring, 4 * m, _z(const Color(0x33603A18), 0.5 * m))
      ..drawCircle(ring + Offset(0.3 * m, 0.2 * m), 3.8 * m, _z(const Color(0x1F603A18), 0.3 * m));
    // Ein paar Krümel vom Brot.
    for (var i = 0; i < 9; i++) {
      final o = t.topLeft + Offset(t.width * st.z.zwischen(0.68, 0.95), t.height * st.z.zwischen(0.6, 0.94));
      st.koerper(st.klecks(o, st.z.zwischen(0.25, 0.6) * m, st.z.zwischen(0.2, 0.45) * m, ecken: 7, unruhe: 0.4), palazzo ? const Color(0xFFF6F0E6) : const Color(0xFFC08A4A), h: 0.15 * m);
    }
    c.restore();
    st
      ..linie(rahmen, palazzo ? const Color(0xFFB98F3E) : const Color(0xFF6D7680), (palazzo ? 1.3 : 0.9) * m)
      ..linie(rahmen, const Color(0x80FFFFFF), 0.18 * m);
    final q = p.faecher.first.expandToInclude(p.faecher.last);
    maleHolz(st, eckPfad(q.center, q.width + 1.4 * m, q.height + 0.8 * m, 1 * m), const Color(0xFF7A5231), h: 1 * m);
    for (final f in p.faecher) {
      final innen = RRect.fromRectAndRadius(f.deflate(0.55 * m), Radius.circular(0.8 * m));
      c
        ..drawRRect(innen, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF2E2016), Color(0xFF4F3724)]))
        ..drawRRect(innen, _z(const Color(0x40FFDDB0), 0.14 * m));
    }
  }

  /// Eine flache Hand von oben, der Arm kommt von gegenüber.
  static void flacheHand(Stift st, {Color aermel = const Color(0xFF4A6178), Color haut = _haut, bool spitze = false}) {
    final c = st.c;
    // Der Ärmel einer Arbeitsjacke.
    final arm = Path()..moveTo(-5.8, -29)..lineTo(-4.6, -8.6)..quadraticBezierTo(0, -7.6, 4.6, -8.6)..lineTo(6, -29)..close();
    st.koerper(arm, aermel, h: 0.7, glanz: 0.12);
    for (final (a, b) in const [(Offset(-3.6, -20), Offset(-2.4, -10)), (Offset(1.4, -24), Offset(2.8, -11)), (Offset(-0.8, -17), Offset(0.2, -10.4)), (Offset(3.2, -27), Offset(4.2, -20)), (Offset(-2.6, -28), Offset(-1.2, -21))]) {
      st.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo((a.dx + b.dx) / 2 + 0.9, (a.dy + b.dy) / 2, b.dx, b.dy), const Color(0x40101820), 0.4);
    }
    st
      ..koerper(Path()..moveTo(-4.9, -10.6)..quadraticBezierTo(0, -9.4, 4.9, -10.6)..lineTo(4.7, -7.8)..quadraticBezierTo(0, -6.6, -4.7, -7.8)..close(), ton(aermel, -0.16), h: 0.4)
      ..kreis(const Offset(3.2, -8.7), 0.42, spitze ? const Color(0xFFE2BC62) : const Color(0xFF25313E));
    if (spitze) {
      // Goldborte und zwei Lagen Spitze, die über das Handgelenk fallen.
      st.linie(Path()..moveTo(-4.9, -10.2)..quadraticBezierTo(0, -9, 4.9, -10.2), const Color(0xFFE2BC62), 0.36);
      for (final (y, b) in const [(-7.6, 5.4), (-6.7, 5.0)]) {
        final r = Path()..moveTo(-b, y - 1.2);
        for (var i = 0; i < 7; i++) {
          final x = -b + (i + 1) * 2 * b / 7;
          r.quadraticBezierTo(x - b / 7, y + 1.7, x, y + 0.1);
        }
        st.koerper(r..lineTo(b * 0.96, y - 1.2)..quadraticBezierTo(0, y - 0.2, -b, y - 1.2)..close(), const Color(0xFFF7F2E8), h: 0.25, kante: 0.08);
        for (var i = 0; i < 7; i++) {
          st.kreis(Offset(-b + (i + 0.5) * 2 * b / 7, y + 0.3), 0.18, const Color(0x668A7A70));
        }
      }
    }
    // Die Finger, danach der Rücken darüber.
    void finger(Offset a, Offset b, Offset e, double d) {
      final w = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(b.dx, b.dy, e.dx, e.dy);
      c
        ..drawPath(w.shift(const Offset(0.45, 0.6)), _z(const Color(0x66140A04), d)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
        ..drawPath(w, _z(ton(haut, -0.34), d))
        ..drawPath(w.shift(const Offset(-0.08, -0.08)), _z(haut, d * 0.86))
        ..drawPath(w.shift(Offset(-d * 0.14, -0.1)), _z(ton(haut, 0.2).withValues(alpha: 0.7), d * 0.3)..maskFilter = MaskFilter.blur(BlurStyle.normal, d * 0.12));
      final r = (e - b).direction, n = e - Offset.fromDirection(r, d * 0.02);
      st.koerper(gedreht(eckPfad(Offset.zero, d * 0.62, d * 0.5, d * 0.22), r, n), ton(haut, 0.24), h: 0, kante: 0.1);
      for (final t in const [0.42, 0.5]) {
        final o = Offset.lerp(b, e, t - 0.2)!, u = Offset.fromDirection(r + math.pi / 2, d * 0.3);
        st.strich(o - u, o + u, const Color(0x59704028), 0.14);
      }
    }

    finger(const Offset(4, -3.4), const Offset(7.6, -0.6), const Offset(8, 3.4), 2.6);
    finger(const Offset(-3.6, 2.4), const Offset(-4.9, 6), const Offset(-5.4, 9), 2.2);
    finger(const Offset(-1.5, 3.4), const Offset(-1.9, 8), const Offset(-2, 11.8), 2.5);
    finger(const Offset(0.9, 3.4), const Offset(1.1, 8.6), const Offset(1.2, 12.6), 2.55);
    finger(const Offset(3.2, 3), const Offset(4, 7.6), const Offset(4.3, 11.2), 2.5);
    final ruecken = Path()
      ..moveTo(-3, -8.4)
      ..quadraticBezierTo(-4.9, -3, -4.8, 2.4)
      ..quadraticBezierTo(-3.9, 5.4, -0.4, 5.3)
      ..quadraticBezierTo(3.6, 5.4, 4.6, 3)
      ..quadraticBezierTo(5.6, -1.4, 3.1, -8.4)
      ..close();
    c
      ..drawPath(ruecken.shift(const Offset(0.4, 0.6)), Paint()..color = const Color(0x40140A04)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5))
      ..drawPath(ruecken, Paint()..shader = ui.Gradient.linear(const Offset(-5, -6), const Offset(5, 6), [ton(haut, 0.12), haut, ton(haut, -0.16)], const [0, 0.5, 1]));
    for (final (x, y) in const [(-3.5, 2.9), (-1.4, 3.6), (0.9, 3.7), (3.1, 3.3)]) {
      c
        ..drawCircle(Offset(x, y), 1.05, Paint()..color = ton(haut, 0.18).withValues(alpha: 0.65)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.4))
        ..drawArc(Rect.fromCircle(center: Offset(x, y), radius: 0.8), 0.4, 2.3, false, _z(const Color(0x59704028), 0.16));
    }
    // Adern, Sehnen und zwei alte Narben von der Drehbank.
    for (final (a, b, e) in const [(Offset(-1, -7), Offset(-1.8, -3), Offset(-2.6, 1.6)), (Offset(0.4, -7), Offset(0.6, -2.6), Offset(0.4, 1.8)), (Offset(1.6, -6.6), Offset(2.4, -2.8), Offset(2.6, 1.4))]) {
      final w = Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(b.dx, b.dy, e.dx, e.dy);
      c
        ..drawPath(w, _z(const Color(0x38507088), 0.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.18))
        ..drawPath(w.shift(const Offset(-0.24, 0)), _z(const Color(0x40FFFFFF), 0.2));
    }
    st
      ..strich(const Offset(-3, -2.4), const Offset(-1.7, -3.3), const Color(0xB3F6DCC8), 0.24)
      ..strich(const Offset(1.4, -0.6), const Offset(2.2, 0.5), const Color(0xB3F6DCC8), 0.2);
  }

  /// Umriss der Hand für die Beule unter dem Tuch.
  static final _beule = () {
    final w = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-4.8, -9, 5, 5), const Radius.circular(3.4)));
    for (final (x, y, l) in const [(-4.8, 7.0, 6.0), (-1.9, 8.4, 8.0), (1.1, 9.0, 8.4), (4.0, 7.8, 8.0), (7.2, 0.6, 6.0)]) {
      w.addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 2.5, height: l), const Radius.circular(1.2)));
    }
    return w;
  }();

  // Die Tücher.

  /// Ein Stück Stoff im Fach, zweimal gefaltet.
  static void _gelegt(Canvas c, Tuchart a, Size r, bool palazzo) {
    final st = Stift(c, a.index + 40), f = _farbe(a, palazzo), b = math.min(r.width * 0.74, 9.6), k = b / 9.6;
    c
      ..translate(r.width / 2, r.height * 0.35)
      ..scale(k);
    if (a == Tuchart.boa) {
      for (var i = 0; i < 4; i++) {
        _federn(c, [for (var x = 0; x < 9; x++) Offset(-4 + x + math.sin(i * 2.0) * 0.3, 2.4 - i * 1.3 + math.sin(x * 0.9 + i) * 0.5)], f, 1.5, i * 11);
      }
      return;
    }
    for (var i = 0; i < 4; i++) {
      final w = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(math.sin(i * 1.7) * 0.25, 3 - i * 1.5), width: 9.2, height: 2.5), const Radius.circular(1.1)));
      st.koerper(w, ton(f, i * 0.05 - 0.08), h: 0.5, glanz: a == Tuchart.seide ? 0.45 : 0.16);
      c
        ..save()
        ..clipPath(w);
      _muster(c, a, Rect.fromCenter(center: Offset(0, 3 - i * 1.5), width: 9.2, height: 2.5));
      c.restore();
    }
    // Was heraushängt, verrät das Ende.
    if (a.fransen > 0 && a != Tuchart.netz) {
      for (var i = 0; i < (a == Tuchart.stola ? 9 : 3); i++) {
        final x = a == Tuchart.stola ? -4 + i * 1.0 : -3.0 + i * 3;
        _franse(c, a, [Offset(x, 3.6), Offset(x + 0.06, 3.9), Offset(x, 4.2)], a == Tuchart.stola ? 0.5 : 0.36);
      }
    }
  }

  static void _muster(Canvas c, Tuchart a, Rect r) {
    switch (a) {
      case Tuchart.tischdecke:
        for (var x = r.left - 1; x < r.right; x += 1.7) {
          c.drawRect(Rect.fromLTWH(x, r.top, 0.8, r.height), Paint()..color = const Color(0x59406A9A));
        }
        c.drawRect(Rect.fromLTWH(r.left, r.center.dy - 0.4, r.width, 0.8), Paint()..color = const Color(0x59406A9A));
      case Tuchart.strickschal:
        for (var x = r.left; x < r.right; x += 0.9) {
          c.drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(const Color(0x59704A10), 0.24));
        }
      case Tuchart.spitze:
        for (var x = r.left + 0.6; x < r.right; x += 1.3) {
          c
            ..drawCircle(Offset(x, r.center.dy - 0.4), 0.34, Paint()..color = const Color(0x8C6A5638))
            ..drawCircle(Offset(x + 0.6, r.center.dy + 0.5), 0.26, Paint()..color = const Color(0x8C6A5638));
        }
      case Tuchart.netz:
        for (var x = r.left - 2; x < r.right; x += 1.1) {
          c
            ..drawLine(Offset(x, r.top), Offset(x + 2, r.bottom), _z(const Color(0x99402A10), 0.24))
            ..drawLine(Offset(x + 2, r.top), Offset(x, r.bottom), _z(const Color(0x99402A10), 0.24));
        }
      case Tuchart.stola:
        for (var x = r.left; x < r.right; x += 0.6) {
          c.drawLine(Offset(x, r.top), Offset(x + 0.6, r.bottom), _z(const Color(0x26FFFFFF), 0.16));
        }
      case _:
        break;
    }
  }

  static void _federn(Canvas c, List<Offset> weg, Color f, double r, int samen) {
    final z = math.Random(samen + 3);
    for (var lage = 0; lage < 3; lage++) {
      final farbe = [ton(f, -0.22), f, ton(f, 0.4)][lage], n = [9, 9, 6][lage];
      for (final (i, o) in weg.indexed) {
        final w = i + 1 < weg.length ? (weg[i + 1] - o).direction : (o - weg[i - 1]).direction;
        for (var k = 0; k < n; k++) {
          final q = o + Offset.fromDirection(z.nextDouble() * 6.28, z.nextDouble() * r * 0.5), a = w + (z.nextDouble() - 0.5) * 4.6 + math.pi, l = r * (0.7 + z.nextDouble() * 0.8) * (1 - lage * 0.16), e = q + Offset.fromDirection(a, l);
          c.drawPath(
            Path()
              ..moveTo(q.dx, q.dy)
              ..quadraticBezierTo(q.dx + math.cos(a + 0.5) * l * 0.6, q.dy + math.sin(a + 0.5) * l * 0.6, e.dx, e.dy),
            _z(farbe.withValues(alpha: 0.9), 0.24),
          );
        }
      }
    }
  }

  static void _franse(Canvas c, Tuchart a, List<Offset> o, double k) {
    final w = Path()..moveTo(o.first.dx, o.first.dy);
    for (var i = 1; i < o.length; i++) {
      w.lineTo(o[i].dx, o[i].dy);
    }
    final e = o.last, r = (o.last - o[o.length - 2]).direction;
    switch (a) {
      case Tuchart.stola:
        final f = farben[a]!;
        c
          ..drawPath(w.shift(const Offset(0.2, 0.3)), _z(const Color(0x4D000000), 0.7 * k))
          ..drawPath(w, _z(ton(f, -0.25), 0.74 * k))
          ..drawPath(w, _z(ton(f, 0.12), 0.5 * k));
        // Zwei Fäden, ineinander gedreht.
        for (var i = 0; i + 1 < o.length; i++) {
          for (final t in const [0.15, 0.5, 0.85]) {
            final m = Offset.lerp(o[i], o[i + 1], t)!, d = (o[i + 1] - o[i]).direction;
            c.drawLine(m + Offset.fromDirection(d + 0.7, 0.36 * k), m - Offset.fromDirection(d + 0.7, 0.36 * k), _z(ton(f, -0.42), 0.15 * k));
          }
        }
        c
          ..drawCircle(e + Offset(0.12 * k, 0.2 * k), 0.62 * k, Paint()..color = const Color(0x4D000000))
          ..drawCircle(e, 0.6 * k, Paint()..color = ton(f, -0.06))
          ..drawCircle(e - Offset(0.16 * k, 0.18 * k), 0.24 * k, Paint()..color = ton(f, 0.4));
      case Tuchart.netz:
        c
          ..drawPath(w, _z(const Color(0xFF9A7B4E), 0.34 * k))
          ..drawCircle(e, 0.62 * k, Paint()..color = const Color(0xFFB9975F))
          ..drawCircle(e, 0.62 * k, _z(const Color(0xFF5E4726), 0.14 * k));
      case Tuchart.strickschal:
        c
          ..drawPath(w, _z(const Color(0xFFB9852A), 0.4 * k))
          ..drawCircle(e + Offset(0.3 * k, 0.4 * k), 1.5 * k, Paint()..color = const Color(0x4D000000));
        for (var i = 0; i < 26; i++) {
          final d = i * 2.399, q = e + Offset.fromDirection(d, 0.4 * k + (i % 4) * 0.22 * k);
          c.drawLine(q, q + Offset.fromDirection(d + 0.2, 0.7 * k), _z(i.isEven ? const Color(0xFFE7B954) : const Color(0xFFBE8A2E), 0.34 * k));
        }
      case _:
        // Eine Quaste: Kopf, Band und viele Fäden.
        c
          ..drawPath(w.shift(const Offset(0.2, 0.3)), _z(const Color(0x4D000000), 0.5 * k))
          ..drawPath(w, _z(_gold, 0.36 * k))
          ..save()
          ..translate(e.dx, e.dy)
          ..rotate(r)
          ..scale(k);
        for (var i = 0; i < 9; i++) {
          c.drawLine(const Offset(0.5, 0), Offset(3.1 + 0.2 * math.sin(i * 3.0), (i - 4) * 0.26), _z(i.isEven ? _gold : ton(_gold, -0.28), 0.3));
        }
        c
          ..drawCircle(const Offset(0.1, 0), 0.72, Paint()..color = ton(_gold, 0.15))
          ..drawCircle(const Offset(-0.1, -0.2), 0.26, Paint()..color = ton(_gold, 0.6))
          ..drawLine(const Offset(0.8, -0.5), const Offset(0.8, 0.5), _z(ton(_gold, -0.4), 0.26))
          ..restore();
    }
  }

  /// Alles auf dem Tisch.
  void tisch(Canvas c, double zeit, {double zuck = 0}) {
    final t = p.tisch;
    c
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(t, Radius.circular(1.2 * p.m)))
      ..translate(t.left, t.top)
      ..scale(p.k)
      ..save()
      ..translate(p.hand.dx, p.hand.dy)
      ..rotate(zuck * 0.03 * math.sin(zeit * 38));
    c
      ..drawImageRect(hand, Rect.fromLTWH(0, 0, hand.width.toDouble(), hand.height.toDouble()), Rect.fromLTWH(-_handmass.width / 2, -27, _handmass.width, _handmass.height), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
    if (s.da case final d?) _tuch(c, d.art, zeit);
    c.restore();
  }

  void _tuch(Canvas c, Tuchart a, double zeit) {
    final f = s.faeden, farbe = _farbe(a, palazzo), schwer = a.gewicht == 'schwer', hub = (1 - (s.seitDa / 0.4).clamp(0.0, 1.0)) * 3;
    if (f.isEmpty) return;
    c
      ..save()
      ..translate(-hub * 3, -hub);
    if (a == Tuchart.boa) {
      final w = Path()..moveTo(f[0][0].dx, f[0][0].dy);
      for (final o in f[0]) {
        w.lineTo(o.dx, o.dy);
      }
      c.drawPath(w.shift(Offset(0.8 + hub, 1.2 + hub)), _z(const Color(0x4D000000), 5.4)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1));
      _federn(c, f[0], farbe, 3.5, 7);
      c.restore();
      return;
    }
    final n = f.length, m = a.reihen, rand = Path()..moveTo(f[0][0].dx, f[0][0].dy);
    for (var s0 = 1; s0 < n; s0++) {
      rand.lineTo(f[s0][0].dx, f[s0][0].dy);
    }
    for (var g = 1; g < m; g++) {
      rand.lineTo(f[n - 1][g].dx, f[n - 1][g].dy);
    }
    if (a == Tuchart.spitze) {
      // Ein Bogenrand.
      for (var s0 = n - 1; s0 > 0; s0--) {
        final x = f[s0][m - 1], y = f[s0 - 1][m - 1], d = f[s0][m - 1] - f[s0][m - 2], q = (x + y) / 2 + d * 1.3;
        rand.quadraticBezierTo(q.dx, q.dy, y.dx, y.dy);
      }
    } else {
      for (var s0 = n - 2; s0 >= 0; s0--) {
        rand.lineTo(f[s0][m - 1].dx, f[s0][m - 1].dy);
      }
    }
    for (var g = m - 2; g > 0; g--) {
      rand.lineTo(f[0][g].dx, f[0][g].dy);
    }
    rand.close();
    c.drawPath(rand.shift(Offset(0.5 + hub, 0.8 + hub)), Paint()..color = Color.fromRGBO(20, 12, 6, schwer ? 0.5 : 0.34)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7));
    for (var s0 = 0; s0 < n; s0 += a.strang) {
      if (a.fransen > 0) _franse(c, a, [for (var g = m - 1; g < a.glieder; g++) f[s0][g]], 1);
    }
    if (a == Tuchart.netz) {
      _netz(c, f, m);
      c.restore();
      return;
    }
    // Der Stoff selbst: Falten entstehen aus den Abständen der Fäden und aus einem ruhigen Muster.
    final punkte = <Offset>[], toene = <Color>[], ecken = <int>[], karos = [Path(), Path()];
    for (var g = 0; g < m; g++) {
      for (var s0 = 0; s0 < n; s0++) {
        final o = f[s0][g], nach = s0 + 1 < n ? (f[s0 + 1][g] - o).distance / TuchSpiel.abstand : 1.0;
        final falte = math.sin(s0 * 1.25 + g * 0.16) * (schwer ? 0.1 : 0.16) + (nach - 1).clamp(-0.6, 0.6) * 0.3;
        var x = ton(farbe, falte.clamp(-0.4, 0.4));
        if (a == Tuchart.seide) x = ton(farbe, (falte * 2.2 + 0.12 * math.sin(s0 * 2.6 - g * 0.5)).clamp(-0.35, 0.5));
        punkte.add(o);
        toene.add(a == Tuchart.spitze ? x.withValues(alpha: 0.62) : (a == Tuchart.seide ? x.withValues(alpha: 0.93) : x));
      }
    }
    for (var g = 0; g + 1 < m; g++) {
      for (var s0 = 0; s0 + 1 < n; s0++) {
        final i = g * n + s0;
        ecken.addAll([i, i + 1, i + n, i + 1, i + n + 1, i + n]);
        if (a == Tuchart.tischdecke) {
          // Karos: Streifen längs und quer, wo sie sich kreuzen, ist es dunkler.
          final k = ((s0 ~/ 2).isEven ? 1 : 0) + ((g ~/ 2).isEven ? 1 : 0);
          if (k > 0) karos[k - 1].addPolygon([f[s0][g], f[s0 + 1][g], f[s0 + 1][g + 1], f[s0][g + 1]], true);
        }
      }
    }
    final netz = ui.Vertices(ui.VertexMode.triangles, punkte, colors: toene, indices: ecken);
    c
      ..drawVertices(netz, BlendMode.dst, Paint())
      ..save()
      ..clipPath(rand);
    netz.dispose();
    if (a == Tuchart.tischdecke) {
      c
        ..drawPath(karos[0], Paint()..color = const Color(0x5C4A76A6))
        ..drawPath(karos[1], Paint()..color = const Color(0xB03D6A9C));
    }
    _gewebe(c, a, f, m);
    // Die Hand beult das Tuch aus.
    c
      ..save()
      ..translate(p.hand.dx, p.hand.dy)
      ..drawPath(_beule.shift(const Offset(0.7, 1)), Paint()..color = Color.fromRGBO(0, 0, 0, schwer ? 0.34 : 0.22)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.8))
      ..drawPath(_beule.shift(const Offset(-0.3, -0.4)), Paint()..color = Color.fromRGBO(255, 255, 255, schwer ? 0.2 : 0.14)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7))
      ..restore()
      ..restore();
    c
      ..drawPath(rand, _z(ton(farbe, -0.35).withValues(alpha: 0.7), 0.2))
      ..restore();
  }

  static Path _faden(List<Offset> o, int bis) {
    final w = Path()..moveTo(o[0].dx, o[0].dy);
    for (var g = 1; g < bis; g++) {
      w.lineTo(o[g].dx, o[g].dy);
    }
    return w;
  }

  static void _gewebe(Canvas c, Tuchart a, List<List<Offset>> f, int m) {
    switch (a) {
      case Tuchart.seide:
        for (var s = 1; s < f.length; s += 3) {
          c.drawPath(_faden(f[s], m), _z(const Color(0x4DFFFFFF), 0.5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.3));
        }
        for (final g in [1, m - 2]) {
          c.drawPath(_quer(f, g), _z(const Color(0x99F3E3B0), 0.3));
        }
      case Tuchart.stola:
        for (var g = 0; g < m; g++) {
          c.drawPath(_quer(f, g), _z(g.isEven ? const Color(0x33FFFFFF) : const Color(0x33202228), 0.3));
        }
        for (final x in f) {
          c.drawPath(_faden(x, m), _z(const Color(0x2E202228), 0.22));
        }
        for (final g in [m - 4, m - 3]) {
          c.drawPath(_quer(f, g), _z(const Color(0x8CF1EFEA), 0.42));
        }
      case Tuchart.strickschal:
        for (var s = 0; s < f.length; s++) {
          final w = _faden(f[s], m);
          c
            ..drawPath(w, _z(const Color(0x73704A10), 0.5))
            ..drawPath(w.shift(const Offset(0.3, 0.2)), _z(const Color(0x4DFFF0C0), 0.36));
          for (var g = 0; g + 1 < m; g++) {
            final o = Offset.lerp(f[s][g], f[s][g + 1], 0.5)!;
            c.drawLine(o, o + (f[s][g + 1] - f[s][g]) * 0.3 + const Offset(0.3, 0.3), _z(const Color(0x59704A10), 0.2));
          }
        }
      case Tuchart.spitze:
        for (var g = 1; g < m; g += 2) {
          for (var s = 0; s + 1 < f.length; s++) {
            final o = (f[s][g] + f[s + 1][g]) / 2;
            c
              ..drawCircle(o, 0.42, Paint()..color = const Color(0x8C4A3A22))
              ..drawCircle(o, 0.56, _z(const Color(0xFFFFFBF0), 0.2));
          }
        }
        for (var s = 0; s < f.length; s += 3) {
          c.drawPath(_faden(f[s], m), _z(const Color(0xB3FFFBF0), 0.24));
        }
      case Tuchart.tischdecke:
        for (var g = 0; g < m; g++) {
          c.drawPath(_quer(f, g), _z(const Color(0x1F3A3020), 0.18));
        }
        c.drawPath(_quer(f, m - 1), _z(_gold, 0.5));
      case Tuchart.samt:
        for (var s = 0; s < f.length; s += 2) {
          c.drawPath(_faden(f[s], m), _z(const Color(0x33B8E8C8), 0.9)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5));
        }
        c.drawPath(_quer(f, m - 1), _z(_gold, 0.6));
      case _:
        break;
    }
  }

  static Path _quer(List<List<Offset>> f, int g) {
    final w = Path()..moveTo(f[0][g].dx, f[0][g].dy);
    for (var s = 1; s < f.length; s++) {
      w.lineTo(f[s][g].dx, f[s][g].dy);
    }
    return w;
  }

  static void _netz(Canvas c, List<List<Offset>> f, int m) {
    final dunkel = _z(const Color(0x59000000), 0.4), hell = _z(const Color(0xFFB9975F), 0.36);
    for (var g = 0; g + 1 < m; g++) {
      for (var s = 0; s + 1 < f.length; s++) {
        final gerade = (s + g).isEven, a = gerade ? f[s][g] : f[s + 1][g], b = gerade ? f[s + 1][g + 1] : f[s][g + 1];
        c
          ..drawLine(a + const Offset(0.3, 0.4), b + const Offset(0.3, 0.4), dunkel)
          ..drawLine(a, b, hell);
      }
    }
    for (var g = 0; g < m; g++) {
      for (var s = g % 2; s < f.length; s += 2) {
        c.drawCircle(f[s][g], 0.4, Paint()..color = const Color(0xFFCBAA72));
      }
    }
    c
      ..drawPath(_faden(f.first, m), _z(const Color(0xFFCBAA72), 0.5))
      ..drawPath(_faden(f.last, m), _z(const Color(0xFFCBAA72), 0.5))
      ..drawPath(_quer(f, 0), _z(const Color(0xFFCBAA72), 0.6));
  }

  /// Was die Hand gerade spürt, steigt als Wort auf.
  void wort(Canvas c, String t, double seit) {
    if (seit > 1.5 || t.isEmpty) return;
    final a = (math.min(1, seit * 6) * (1 - ((seit - 1) / 0.5).clamp(0.0, 1.0))).toDouble(), o = p.welt(p.hand + Offset(0, math.min(16.4, p.tief - p.hand.dy - 1.4) - Curves.easeOut.transform(math.min(1, seit / 1.2)) * 2.4)), m = p.m;
    final b = math.max(9.0, t.length * 1.5) * m;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: b, height: 4.8 * m), Radius.circular(2.4 * m)), Paint()..color = Color.fromRGBO(24, 16, 10, 0.78 * a));
    maleText(c, t, o, 2.9 * m, Color.fromRGBO(255, 232, 190, a), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
  }

  void faecher(Canvas c, double zeit, String Function(Tuch t) name) {
    final m = p.m, grad = s.tuecher.fold(2.1 * m, (g, t) => math.min(g, p.faecher[t.nr].width * 1.7 / math.max(6, name(t).length)));
    for (final t in s.tuecher) {
      final r = p.faecher[t.nr], da = s.da == t, raus = s.saetze.any((x) => s.stand(t, x) == false), b = gelegt[t.nr];
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, da ? 0.18 : (raus ? 0.5 : 1)));
      maleText(c, name(t), Offset(r.center.dx, r.bottom - 2.2 * m), grad, raus ? const Color(0x99F3DFBC) : const Color(0xFFF3DFBC), schrift: MSchriftFamilie.papierLesen, dick: FontWeight.w600);
      if (da) c.drawRRect(RRect.fromRectAndRadius(r.deflate(0.5 * m), Radius.circular(0.8 * m)), _z(Color.fromRGBO(255, 206, 110, 0.55 + 0.25 * math.sin(zeit * 4)), 0.36 * m));
      if (raus) {
        final o = Offset(r.right - 2.6 * m, r.top + 2.6 * m);
        c
          ..drawLine(o + Offset(-1, -1) * m, o + Offset(1, 1) * m, _z(const Color(0xFFD9824E), 0.5 * m))
          ..drawLine(o + Offset(1, -1) * m, o + Offset(-1, 1) * m, _z(const Color(0xFFD9824E), 0.5 * m));
      }
    }
  }

  /// Ein Zettel mit dem, was jemand im Dunkeln gespürt hat. [neu] Sekunden ist der Haken alt.
  void zettel(Canvas c, Rect r, String text, {bool? stand, double dreh = 0, double neu = 9}) {
    final st = Stift(c, 93), m = p.m;
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(dreh);
    st
      ..papier(eckPfad(Offset.zero, r.width, r.height, 0.3 * m), stand == false ? const Color(0xFFD8CDB4) : const Color(0xFFF6EBCF), h: 0.7 * m, fasern: 16)
      ..kreis(Offset(0, -r.height / 2 + 0.9 * m), 0.65 * m, messing);
    final breit = r.width - 2.4 * m, grad = math.min(math.sqrt(breit * (r.height - 1.6 * m) / math.max(12, text.length)) * 1.32, 3 * m);
    maleText(c, text, Offset(0, 0.5 * m), grad, stand == false ? const Color(0x993A3F55) : _tinte, breite: breit, schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700, zeile: 1.02);
    if (stand != null) {
      final k = 1 + 0.9 * (1 - (neu / 0.35).clamp(0.0, 1.0));
      c
        ..translate(r.width / 2 - 1.6 * m, r.height / 2 - 1.4 * m)
        ..scale(k * m);
      if (stand) {
        st.linie(Path()..moveTo(-1.4, 0)..lineTo(-0.4, 1.2)..lineTo(1.5, -1.6), const Color(0xFF3B7A4A), 0.7);
      } else {
        st
          ..strich(const Offset(-1.2, -1.2), const Offset(1.2, 1.2), const Color(0xFFA85A34), 0.6)
          ..strich(const Offset(1.2, -1.2), const Offset(-1.2, 1.2), const Color(0xFFA85A34), 0.6);
      }
    }
    c.restore();
  }

  /// Wohin man zieht: eine gestrichelte Bahn über die Hand.
  void bahn(Canvas c, double zeit) {
    final a = p.welt(p.anfang + const Offset(3, 0)), e = p.welt(Offset(p.breit - 4, p.hand.dy)), m = p.m;
    for (var x = a.dx + (zeit * 5 * m) % (3 * m); x < e.dx; x += 3 * m) {
      c.drawLine(Offset(x, a.dy), Offset(x + 1.6 * m, a.dy), _z(Color.fromRGBO(255, 240, 200, 0.75 * math.min(1, (e.dx - x) / (6 * m))), 0.6 * m));
    }
    c.drawPath(Path()..moveTo(e.dx - 2 * m, e.dy - 2 * m)..lineTo(e.dx, e.dy)..lineTo(e.dx - 2 * m, e.dy + 2 * m), _z(const Color(0xCCFFF0C8), 0.7 * m));
  }
}
