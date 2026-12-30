import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/schriften.dart';
import '../kerzen_spiel.dart';
import 'geraet.dart';
import 'stift.dart';

/// Oben (quer links) die Kerzen auf dem Tisch, ganz links eine neue. Darunter (quer rechts) die Taschenuhr mit zwei Knöpfen.
class Kerzenplan {
  Kerzenplan(Rect frei, this.g, this.n, this.kerben) : hoch = g.height > g.width * 0.9 {
    final double links, rechts, oben;
    if (hoch) {
      links = 1.6;
      rechts = g.width - 1.6;
      oben = frei.top + 1.5;
      radius = math.min(11.4, g.width * 0.2);
      uhr = Offset(g.width / 2, g.height * 0.79 - radius - 0.6);
      boden = uhr.dy - radius - 11.4;
      knoepfe = [uhr + Offset(-radius - 7.6, 3), uhr + Offset(radius + 7.6, 3)];
      knopf = 4.6;
    } else {
      final ende = g.width - (g.width > 118 ? 11 : 5);
      links = 3;
      oben = math.max(12, frei.top - 3);
      radius = math.min(13.5, (g.height - oben) * 0.27);
      uhr = Offset(ende - radius - 5, oben + radius + 3.6);
      rechts = uhr.dx - radius - 5;
      boden = g.height * 0.7;
      knopf = 4.2;
      knoepfe = [Offset(uhr.dx - 8, uhr.dy + radius + 7), Offset(uhr.dx + 8, uhr.dy + radius + 7)];
    }
    spalte = (rechts - links) / (n + 1);
    kh = math.min(5.6, (boden - oben - halterhoehe('leuchter') - 5.5) / kerben);
    dick = math.min(4.6, spalte * 0.4);
    x = [for (var i = 0; i <= n; i++) links + spalte * (i + 0.5)];
    rand = Rect.fromLTRB(links, oben, rechts, boden + 6);
  }

  static const teil = 0.62;

  final Size g;
  final int n, kerben;
  final bool hoch;
  late final double boden, radius, spalte, kh, dick, knopf;
  late final Offset uhr;
  late final List<Offset> knoepfe;

  /// Die Mitte jeder Spalte. Die nullte ist die neue Kerze.
  late final List<double> x;
  late final Rect rand;

  static double halterhoehe(String h) => switch (h) { 'leuchter' => 6.4, 'tasse' => 4, 'griff' => 2.3, 'laterne' => 3.2, _ => 1.5 };

  Rect schild(int i) => Rect.fromCenter(center: Offset(x[i], boden + 3.6), width: spalte - 0.9, height: 5);

  /// Zum Antippen: die ganze Spalte samt Schild.
  Rect feld(int i) => Rect.fromLTRB(x[i] - spalte / 2, rand.top, x[i] + spalte / 2, schild(i).bottom);
}

class Kerzenmaler {
  Kerzenmaler(this.p, this.s, {required this.dichte, required this.neu}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _halle(c);
    });
    davor = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      for (var i = 0; i <= p.n; i++) {
        _halter(c, i);
        _schild(c, i);
      }
      _knoepfe(c);
    });
    final r = p.radius * 1.46;
    uhrwerk = rastere(Size(2 * r, 2 * r) * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(r, r);
      _uhr(c, p.radius);
    });
  }

  final Kerzenplan p;
  final KerzenSpiel s;
  final double dichte;
  final String neu;
  late final ui.Image grund, davor, uhrwerk;
  final _zeiten = <int, TextPainter>{};

  void dispose() {
    for (final b in [grund, davor, uhrwerk]) {
      b.dispose();
    }
    for (final t in _zeiten.values) {
      t.dispose();
    }
  }

  static const _messing = Color(0xFFC9A04E), _wachs = Color(0xFFF0E4C4), _tinte = Color(0xFF2E2520);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void bild(Canvas c, ui.Image b, Rect r) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  // ------------------------------------------------------------- Was stehen bleibt

  void _halle(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 1313), kante = p.boden - 5.5;
    // Vertäfelung.
    const wand = Color(0xFF6C4F3A);
    c.drawRect(alles, Paint()..color = wand);
    final w = p.hoch ? 14.2 : 17.5;
    for (var x = -w * 0.3; x < p.g.width; x += w) {
      for (final (y, h) in [(-4.0, kante * 0.62), (kante * 0.62, kante * 0.38)]) {
        final r = Rect.fromLTWH(x + 0.7, y + 0.8, w - 1.4, h - 1.6);
        st.koerper(Path()..addRect(r), ton(wand, 0.07), h: 0.25, glanz: 0.06);
        st.koerper(Path()..addRect(r.deflate(1.7)), ton(wand, -0.04), h: -0.2, glanz: 0.05);
        for (var i = 0; i < 6; i++) {
          final u = r.left + 2 + st.z.naechste() * (r.width - 4);
          st.linie(Path()..moveTo(u, r.top + 2.4)..quadraticBezierTo(u + st.z.zwischen(-0.5, 0.5), r.center.dy, u, r.bottom - 2.4), ton(wand, -0.25).withValues(alpha: 0.35), 0.12);
        }
      }
    }
    // Der Hallentisch.
    final tisch = Rect.fromLTRB(-2, kante, p.g.width + 2, p.g.height + 2);
    st.schatten(Path()..addRect(tisch), h: 1.2, staerke: 0.8);
    const holz = Color(0xFF8B5D3B);
    c.drawRect(tisch, Paint()..shader = ui.Gradient.linear(tisch.topCenter, tisch.bottomCenter, [ton(holz, 0.1), holz, ton(holz, -0.35)], const [0, 0.3, 1]));
    c.drawRect(Rect.fromLTWH(-2, kante, p.g.width + 4, 0.35), Paint()..color = const Color(0x55FFE3B8));
    for (var i = 0; i < 46; i++) {
      final o = Offset(st.z.zwischen(-6, p.g.width), st.z.zwischen(kante + 1, p.g.height)), b = st.z.zwischen(8, 36);
      st.linie(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + b / 2, o.dy + st.z.zwischen(-0.8, 0.8), o.dx + b, o.dy), ton(holz, -0.32).withValues(alpha: st.z.zwischen(0.18, 0.45)), st.z.zwischen(0.09, 0.24));
    }
    c.drawRect(Rect.fromLTWH(0, 0, p.g.width, 24), Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 24), const [Color(0xCC060308), Color(0x00060308)]));
  }

  void _halter(Canvas c, int i) {
    final st = Stift(c, 40 + i), o = Offset(p.x[i], p.boden), art = i == 0 ? 'teller' : s.kerzen[i - 1].halter, h = Kerzenplan.halterhoehe(art), w = p.dick;
    c.drawOval(Rect.fromCenter(center: o + const Offset(0.4, 0.2), width: w * 2.4, height: 1.6), Paint()..color = const Color(0x77100806)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6));
    switch (art) {
      case 'leuchter':
        st
          ..metall(Path()..moveTo(o.dx - w * 1.05, o.dy)..quadraticBezierTo(o.dx - w * 0.9, o.dy - 1.3, o.dx - w * 0.22, o.dy - 1.5)..lineTo(o.dx + w * 0.22, o.dy - 1.5)..quadraticBezierTo(o.dx + w * 0.9, o.dy - 1.3, o.dx + w * 1.05, o.dy)..close(), _messing, h: 0.5)
          ..metall(eckPfad(o - Offset(0, h * 0.5), w * 0.42, h * 0.7, 0.4), _messing, h: 0.4)
          ..metall(ovalPfad(o - Offset(0, h * 0.5), w * 0.8, 1.2), _messing, h: 0.4)
          ..metall(eckPfad(o - Offset(0, h - 0.6), w * 1.3, 1.3, 0.5), _messing, h: 0.4);
      case 'tasse':
        const f = Color(0xFFE9E4D6);
        st
          ..linie(Path()..addArc(Rect.fromCenter(center: o + Offset(w * 0.85, -h * 0.55), width: w * 0.8, height: h * 0.6), -1.6, 3.4), f, 0.7)
          ..koerper(Path()..moveTo(o.dx - w * 0.86, o.dy - h)..lineTo(o.dx + w * 0.86, o.dy - h)..quadraticBezierTo(o.dx + w * 0.84, o.dy, o.dx + w * 0.3, o.dy)..lineTo(o.dx - w * 0.3, o.dy)..quadraticBezierTo(o.dx - w * 0.84, o.dy, o.dx - w * 0.86, o.dy - h)..close(), f, h: 0.6, glanz: 0.6)
          ..linie(Path()..moveTo(o.dx - w * 0.84, o.dy - h * 0.72)..lineTo(o.dx + w * 0.84, o.dy - h * 0.72), const Color(0xFF5E86A8), 0.32);
      case 'griff':
        st
          ..linie(Path()..addOval(Rect.fromCenter(center: o + Offset(w * 1.02, -1.2), width: 2, height: 1.9)), _messing, 0.55)
          ..metall(Path()..moveTo(o.dx - w, o.dy - 1.1)..lineTo(o.dx + w, o.dy - 1.1)..quadraticBezierTo(o.dx + w * 0.8, o.dy, o.dx + w * 0.6, o.dy)..lineTo(o.dx - w * 0.6, o.dy)..quadraticBezierTo(o.dx - w * 0.8, o.dy, o.dx - w, o.dy - 1.1)..close(), _messing, h: 0.5)
          ..metall(eckPfad(o - Offset(0, h - 0.6), w * 1.24, 1.3, 0.4), _messing, h: 0.3);
      case 'laterne':
        st
          ..koerper(eckPfad(o - Offset(0, h / 2), w * 1.7, h, 0.5), const Color(0xFF6F4A2E), h: 0.6)
          ..linie(Path()..moveTo(o.dx - w * 0.8, o.dy - h * 0.5)..lineTo(o.dx + w * 0.8, o.dy - h * 0.5), const Color(0xFF4A2F1C), 0.3);
      default:
        const f = Color(0xFFDFD8C8);
        st
          ..koerper(ovalPfad(o - const Offset(0, 0.5), w * 2.1, 1.7), f, h: 0.5, glanz: 0.4)
          ..linie(Path()..addOval(Rect.fromCenter(center: o - const Offset(0, 0.7), width: w * 1.6, height: 1)), ton(f, -0.2), 0.18);
    }
  }

  void _schild(Canvas c, int i) {
    final r = p.schild(i), st = Stift(c, 70 + i);
    st.papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.5))), i == 0 ? const Color(0xFFE4DCC8) : const Color(0xFFF6EEDB), h: 0.4, fasern: 0);
    final t = i == 0 ? neu : s.kerzen[i - 1].name;
    final tp = _text(t, p.hoch ? 1.85 : 2, r.width - 0.8, r.height - 0.4, MSchriftFamilie.ui, _tinte);
    _setze(c, tp, r.center);
    tp.dispose();
  }

  TextPainter _text(String t, double gross, double breite, double hoehe, String schrift, Color farbe) {
    TextPainter satz(double x) => TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: schrift, fontSize: x * 10, height: 1.1, fontWeight: FontWeight.w600, color: farbe)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
    )..layout(maxWidth: breite * 10);
    bool zuBreit(TextPainter tp, double x) => t.split(' ').any((w) {
      final q = TextPainter(text: TextSpan(text: w, style: tp.text!.style), textDirection: TextDirection.ltr)..layout(), z = q.width > breite * 10;
      q.dispose();
      return z;
    });
    var x = gross, tp = satz(x);
    while (x > 0.9 && (tp.didExceedMaxLines || tp.height > hoehe * 10 || zuBreit(tp, x))) {
      tp.dispose();
      tp = satz(x *= 0.94);
    }
    return tp;
  }

  static void _setze(Canvas c, TextPainter tp, Offset o) {
    c
      ..save()
      ..translate(o.dx - tp.width / 20, o.dy - tp.height / 20)
      ..scale(0.1);
    tp.paint(c, Offset.zero);
    c.restore();
  }

  void _knoepfe(Canvas c) {
    for (final (i, o) in p.knoepfe.indexed) {
      final st = Stift(c, 90 + i), r = p.knopf, v = i == 0 ? 1.0 : -1.0;
      st
        ..metall(kreisPfad(o, r), _messing, h: 0.8)
        ..koerper(kreisPfad(o, r * 0.78), const Color(0xFF4A3527), h: -0.3, glanz: 0.3);
      // Ein Pfeil im Bogen, links zurück, rechts vor.
      final b = Rect.fromCircle(center: o, radius: r * 0.42);
      c.drawArc(b, v < 0 ? -0.5 : math.pi + 0.5, v * -4.4 * -1, false, _z(const Color(0xFFF6E3B4), r * 0.13));
      final a = o + Offset.fromDirection(v < 0 ? -0.5 : math.pi + 0.5, r * 0.42);
      c.drawPath(Path()..moveTo(a.dx - v * r * 0.3 * -1 + 0, a.dy + r * 0.12)..lineTo(a.dx - v * r * 0.24, a.dy + r * 0.1)..lineTo(a.dx + v * 0.02 * r, a.dy - r * 0.32)..close(), Paint()..color = const Color(0xFFF6E3B4));
    }
  }

  static void _uhr(Canvas c, double r) {
    final st = Stift(c, 7);
    st
      ..linie(Path()..addOval(Rect.fromCenter(center: Offset(0, -r * 1.2), width: r * 0.42, height: r * 0.34)), ton(_messing, -0.05), r * 0.07)
      ..metall(eckPfad(Offset(0, -r * 1.06), r * 0.2, r * 0.16, r * 0.04), _messing, h: 0.4)
      ..schatten(kreisPfad(Offset.zero, r), h: 1.4, staerke: 0.9)
      ..metall(kreisPfad(Offset.zero, r), _messing, h: 0.9)
      ..koerper(kreisPfad(Offset.zero, r * 0.86), const Color(0xFFF7F1E1), h: 0, glanz: 0.12, tief: 0.14);
    for (var i = 0; i < 60; i++) {
      final w = i * math.pi / 30, gross = i % 5 == 0;
      st.strich(Offset.fromDirection(w, r * 0.8), Offset.fromDirection(w, r * (gross ? 0.74 : 0.77)), _tinte, r * (gross ? 0.028 : 0.012));
    }
    for (var i = 1; i <= 12; i++) {
      maleText(c, '$i', Offset.fromDirection(i * math.pi / 6 - math.pi / 2, r * 0.6), r * 0.17, _tinte, schrift: MSchriftFamilie.papierLesen);
    }
  }

  // ------------------------------------------------------------------- Was lebt

  /// Nacht, bis auf die Flammen. [hell]: Der Strom ist an.
  void dunkel(Canvas c, double hell, double blitz) {
    final alles = Offset.zero & p.g;
    c.drawRect(alles, Paint()..color = Color.fromRGBO(10, 8, 20, 0.62 * (1 - hell)));
    if (hell > 0) {
      final o = Offset(p.rand.center.dx, 0);
      c.drawRect(alles, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(o, p.g.longestSide * 0.8, [Color.fromRGBO(255, 214, 140, 0.34 * hell), Color.fromRGBO(200, 140, 70, 0.12 * hell), const Color(0x00000000)], const [0, 0.5, 1]));
    }
    if (blitz > 0) c.drawRect(alles, Paint()..color = Color.fromRGBO(214, 226, 255, 0.7 * blitz));
  }

  void schein(Canvas c, int i, double kraft, double t) {
    final o = Offset(p.x[i], spitze(i) - 2.4), r = p.spalte * 1.5 + 0.5 * math.sin(t * 7 + i * 2) + 0.3 * math.sin(t * 13 + i);
    c.drawCircle(o, r, Paint()
      ..blendMode = BlendMode.plus
      ..shader = ui.Gradient.radial(o, r, [Color.fromRGBO(255, 178, 84, 0.42 * kraft), Color.fromRGBO(230, 130, 50, 0.16 * kraft), const Color(0x00E08030)], const [0, 0.42, 1]));
  }

  /// Wo das Wachs aufhört.
  double spitze(int i) {
    final art = i == 0 ? 'teller' : s.kerzen[i - 1].halter, fehlt = i == 0 ? 0.0 : s.fehlt(s.kerzen[i - 1]);
    return p.boden - Kerzenplan.halterhoehe(art) - (p.kerben - fehlt) * p.kh;
  }

  void kerze(Canvas c, int i, double t, {double flamme = 0, double glimmt = 0}) {
    final art = i == 0 ? 'teller' : s.kerzen[i - 1].halter, unten = p.boden - Kerzenplan.halterhoehe(art) + 0.3, oben = spitze(i), w = p.dick, x = p.x[i], fehlt = i == 0 ? 0.0 : s.fehlt(s.kerzen[i - 1]);
    final r = Rect.fromLTRB(x - w / 2, oben, x + w / 2, unten), zuLang = fehlt < -0.02;
    c.save();
    if (zuLang) {
      // Zu lang: So stand sie nie da, sie schwankt.
      c
        ..translate(x, unten)
        ..rotate(0.03 * math.sin(t * 9) * math.min(1, -fehlt * 4))
        ..translate(-x, -unten);
    }
    final k = Path()..addRRect(RRect.fromRectAndCorners(r, topLeft: const Radius.circular(0.7), topRight: const Radius.circular(0.7), bottomLeft: const Radius.circular(0.3), bottomRight: const Radius.circular(0.3)));
    if (glimmt > 0) c.drawPath(k, _z(const Color(0xFFFFD36A).withValues(alpha: glimmt), 1.1));
    c.drawPath(k, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [ton(_wachs, -0.2), ton(_wachs, 0.35), _wachs, ton(_wachs, -0.34)], const [0, 0.28, 0.6, 1]));
    if (flamme > 0) {
      // Oben scheint das Licht durch das Wachs.
      final h = Rect.fromLTRB(r.left, oben, r.right, math.min(unten, oben + 5));
      c.drawRect(h.deflate(0.1), Paint()..shader = ui.Gradient.linear(h.topCenter, h.bottomCenter, [Color.fromRGBO(255, 196, 96, 0.75 * flamme), const Color(0x00FFC460)]));
    }
    // Die Kerben, von unten gezählt.
    for (var n = 1; n < p.kerben; n++) {
      final y = unten - 0.3 - n * p.kh;
      if (y < oben + 0.25) break;
      c
        ..drawPath(Path()..moveTo(r.left, y - 0.32)..lineTo(r.left + 0.75, y)..lineTo(r.left, y + 0.32)..close(), Paint()..color = const Color(0xFF5B442E))
        ..drawPath(Path()..moveTo(r.right, y - 0.32)..lineTo(r.right - 0.75, y)..lineTo(r.right, y + 0.32)..close(), Paint()..color = const Color(0xFF3C2C1E))
        ..drawLine(Offset(r.left + 0.5, y), Offset(r.right - 0.5, y), _z(const Color(0xB05B442E), 0.26))
        ..drawLine(Offset(r.left + 0.5, y + 0.24), Offset(r.right - 0.5, y + 0.24), _z(const Color(0x88FFFFFF), 0.12));
    }
    // Gebrannt heißt: Tropfen an den Seiten und oben eine Mulde.
    if (i > 0 && fehlt > 0.03) {
      final v = math.min(1.0, fehlt * 2), z = MaterialTropfen.fuer(i);
      for (final (dx, l, b) in z) {
        final u = x + dx * w / 2, ll = math.min(l * v * p.kh * 0.9, unten - oben - 0.6);
        c.drawPath(Path()..moveTo(u - b, oben + 0.1)..lineTo(u + b, oben + 0.1)..lineTo(u + b * 0.7, oben + ll)..arcToPoint(Offset(u - b * 0.7, oben + ll), radius: Radius.circular(b * 0.75))..close(), Paint()..color = ton(_wachs, dx > 0 ? -0.12 : 0.16));
      }
      c.drawOval(Rect.fromCenter(center: Offset(x, oben + 0.25), width: w * 0.86, height: 0.9), Paint()..color = flamme > 0 ? const Color(0xFFFFD98A) : ton(_wachs, -0.18));
    } else {
      c.drawOval(Rect.fromCenter(center: Offset(x, oben + 0.2), width: w * 0.9, height: 0.7), Paint()..color = ton(_wachs, 0.2));
    }
    c.drawLine(Offset(x, oben + 0.3), Offset(x + 0.12, oben - 1), _z(flamme > 0 || fehlt > 0.03 ? const Color(0xFF2A1F1A) : const Color(0xFFD9CDB0), 0.32));
    if (flamme > 0) _flamme(c, Offset(x + 0.1, oben - 0.7), flamme, t + i * 1.7);
    c.restore();
  }

  static void _flamme(Canvas c, Offset o, double kraft, double t) {
    final w = 0.3 * math.sin(t * 6) + 0.16 * math.sin(t * 15), h = (3.7 + 0.3 * math.sin(t * 11)) * kraft;
    Path f(double k, double dy) => Path()
      ..moveTo(o.dx, o.dy + dy)
      ..cubicTo(o.dx - 1.25 * k, o.dy - 0.5 * k, o.dx - 0.55 * k + w * 0.5, o.dy - h * 0.6 * k, o.dx + w, o.dy - h * k)
      ..cubicTo(o.dx + 0.6 * k + w * 0.5, o.dy - h * 0.55 * k, o.dx + 1.25 * k, o.dy - 0.5 * k, o.dx, o.dy + dy);
    c
      ..drawPath(f(1, 0.25), Paint()..color = const Color(0xFFFFA93A))
      ..drawPath(f(0.7, 0.1), Paint()..color = const Color(0xFFFFDB7C))
      ..drawPath(f(0.38, 0), Paint()..color = const Color(0xFFFFFBEA));
  }

  /// Ein Löschhütchen senkt sich über den Docht. [w] läuft von null bis eins.
  void hut(Canvas c, int i, double w) {
    if (w <= 0 || w >= 1) return;
    final auf = w < 0.35 ? 1 - w / 0.35 : (w < 0.6 ? 0.0 : (w - 0.6) / 0.4), o = Offset(p.x[i], spitze(i) - 0.4 - 7 * Curves.easeIn.transform(auf.clamp(0.0, 1.0))), st = Stift(c, 4);
    st
      ..strang(Path()..moveTo(o.dx, o.dy - 3)..quadraticBezierTo(o.dx + 3, o.dy - 5, o.dx + 9, o.dy - 6), ton(_messing, -0.15), 0.6)
      ..metall(Path()..moveTo(o.dx - 1.7, o.dy + 0.4)..lineTo(o.dx - 0.35, o.dy - 3.4)..lineTo(o.dx + 0.35, o.dy - 3.4)..lineTo(o.dx + 1.7, o.dy + 0.4)..close(), _messing, h: 0.5);
  }

  /// Um die fertige Kerze hängt ein Zettel, wann es war. Dort verdeckt ihn weder die Uhr noch eine Meldung.
  void zeit(Canvas c, int i, double da) {
    if (da <= 0) return;
    final k = s.kerzen[i - 1], q = Rect.fromCenter(center: Offset(p.x[i], p.boden - Kerzenplan.halterhoehe(k.halter) - 2.7), width: p.spalte - 0.7, height: 3.6);
    c
      ..save()
      ..translate(q.center.dx, q.center.dy)
      ..scale(da)
      ..rotate(-0.03 + 0.02 * (i % 3))
      ..translate(-q.center.dx, -q.center.dy);
    Stift(c, 60 + i).papier(Path()..addRRect(RRect.fromRectAndRadius(q, const Radius.circular(0.4))), const Color(0xFFFFE9A8), h: 0.4, fasern: 0);
    _setze(c, _zeiten[i] ??= _text(k.zeit, p.hoch ? 2.3 : 2.4, q.width - 0.6, q.height - 0.3, MSchriftFamilie.papierHand, const Color(0xFF6B2F1E)), q.center);
    c.restore();
  }

  void uhr(Canvas c, double minuten, double dreht) {
    final o = p.uhr, r = p.radius, b = r * 1.46;
    if (dreht > 0) c.drawCircle(o, r * 1.07, _z(const Color(0xFFFFD36A).withValues(alpha: dreht), 0.5));
    bild(c, uhrwerk, Rect.fromCircle(center: o, radius: b));
    void zeiger(double w, double lang, double breit) {
      final d = Offset.fromDirection(w - math.pi / 2), q = Offset(-d.dy, d.dx) * breit;
      final form = Path()..addPolygon([o - d * r * 0.12 + q, o + d * lang * 0.7 + q * 0.8, o + d * lang, o + d * lang * 0.7 - q * 0.8, o - d * r * 0.12 - q], true);
      c
        ..drawPath(form.shift(const Offset(0.25, 0.4)), Paint()..color = const Color(0x44000000))
        ..drawPath(form, Paint()..color = const Color(0xFF26324A));
    }

    zeiger(minuten / 720 * 2 * math.pi, r * 0.46, r * 0.045);
    zeiger(minuten / 60 * 2 * math.pi, r * 0.72, r * 0.03);
    c
      ..drawCircle(o, r * 0.07, Paint()..color = _messing)
      ..drawArc(Rect.fromCircle(center: o, radius: r * 0.78), 3.6, 1.1, false, _z(const Color(0x66FFFFFF), r * 0.05));
  }
}

/// Wo an welcher Kerze das Wachs heruntergelaufen ist: Seite, Länge, Breite.
abstract final class MaterialTropfen {
  static const _alle = [
    [(-0.82, 0.9, 0.42), (0.5, 1.5, 0.36), (0.9, 0.6, 0.4)],
    [(-0.5, 1.4, 0.4), (0.86, 1.0, 0.42)],
    [(-0.9, 1.7, 0.38), (-0.2, 0.7, 0.36), (0.78, 1.2, 0.42)],
    [(-0.7, 0.6, 0.4), (0.3, 1.2, 0.36), (0.92, 1.8, 0.38)],
  ];

  static List<(double, double, double)> fuer(int i) => _alle[i % _alle.length];
}
