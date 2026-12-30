import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../treppenhaus_spiel.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'stift.dart';

/// Wohnungstüren nebeneinander, am Handy auf zwei Stockwerken, darunter die Stufe mit den Sachen.
class Treppenplan {
  Treppenplan(Rect frei, this.g, TreppenhausSpiel s) : hoch = g.height > g.width * 0.9 {
    final n = s.tueren.length, m = s.dinge.length, rechts = g.width - (hoch ? 1.2 : (g.width > 118 ? 11 : 6)), links = hoch ? 1.2 : 2.0;
    final oben = hoch ? frei.top + 0.2 : math.max(11.2, frei.top - 4), unten = g.height * (hoch ? 0.797 : 0.8);
    final stufeH = hoch ? 16.5 : math.min((unten - oben) * 0.3, 14.0);
    stufe = Rect.fromLTRB(links, unten - stufeH, rechts, unten);
    haus = Rect.fromLTRB(links, oben, rechts, stufe.top - 0.8);
    reihen = hoch && n > 3 ? 2 : 1;
    final h = haus.height / reihen;
    for (var i = 0; i < n; i++) {
      final je = reihen == 1 ? n : (n / 2).ceil(), z = i ~/ je, inReihe = z == reihen - 1 ? n - je * z : je, b = haus.width / inReihe;
      final feld = Rect.fromLTWH(haus.left + (i - je * z) * b, haus.top + z * h, b, h);
      felder.add(feld);
      final boden = feld.bottom - h * 0.075, hTuer = math.min(h * 0.76, b * 0.66 / 0.54), bTuer = hTuer * 0.54;
      tueren.add(Rect.fromLTWH(feld.center.dx - bTuer / 2, boden - hTuer, bTuer, hTuer));
    }
    final b = stufe.width / m;
    for (var i = 0; i < m; i++) {
      plaetze.add(Rect.fromLTWH(stufe.left + i * b, stufe.top, b, stufe.height));
    }
  }

  static const teil = 0.6;

  final Size g;
  final bool hoch;
  late final Rect haus, stufe;
  late final int reihen;
  final felder = <Rect>[], tueren = <Rect>[], plaetze = <Rect>[];

  /// Die Milchglasscheibe und der Briefschlitz einer Tür.
  Rect glas(int i) {
    final t = tueren[i];
    return Rect.fromLTRB(t.left + t.width * 0.17, t.top + t.height * 0.09, t.right - t.width * 0.17, t.top + t.height * 0.46);
  }

  Rect schlitz(int i) {
    final t = tueren[i];
    return Rect.fromCenter(center: Offset(t.center.dx, t.top + t.height * 0.585), width: t.width * 0.52, height: t.height * 0.07);
  }

  /// Wo man das Ohr anlegt, wo die Klappe hochgeht (großzügig, für Finger).
  bool amSchlitz(int i, Offset p) => p.dy > tueren[i].top + tueren[i].height * 0.51;

  /// Hier hängt am Ende, was man gebracht hat.
  Offset haken(int i) => Offset(tueren[i].center.dx, tueren[i].top + tueren[i].height * 0.76);

  /// So groß ist ein Ding auf der Stufe und an der Tür.
  double get dingGross => math.min(plaetze.first.width * 0.86, stufe.height * 0.74);
  double get dingKlein => tueren.first.width * 0.6;

  int? tuerBei(Offset p) {
    for (final (i, f) in felder.indexed) {
      if (f.contains(p)) return i;
    }
    return null;
  }
}

class Treppenmaler {
  Treppenmaler(this.p, this.s, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _haus(c);
    });
    for (final t in s.tueren) {
      final r = p.tueren[t.nr];
      _blaetter.add(rastere(r.size * dichte, (c) {
        c
          ..scale(dichte)
          ..translate(-r.left, -r.top);
        _tuerblatt(c, t, r);
      }));
    }
    for (final d in s.dinge) {
      _dinge.add(rastere(Size.square(p.dingGross) * dichte, (c) {
        c
          ..scale(p.dingGross / 12 * dichte)
          ..translate(6, 6);
        d.bild.isNotEmpty ? _fund(c, d.bild, 11, 40 + d.nr) : _blatt(c, d);
      }));
    }
    for (final t in s.tueren) {
      _drin.add(t.drin.isEmpty
          ? null
          : rastere(Size.square(p.blickGross) * dichte, (c) {
              c
                ..scale(p.blickGross / 12 * dichte)
                ..translate(6, 6);
              _fund(c, t.drin, 11.4, 70 + t.nr);
            }));
    }
  }

  final Treppenplan p;
  final TreppenhausSpiel s;
  final double dichte;
  late final ui.Image grund;
  final _blaetter = <ui.Image>[], _dinge = <ui.Image>[];
  final _drin = <ui.Image?>[];

  void dispose() {
    for (final b in [grund, ..._blaetter, ..._dinge, ..._drin.nonNulls]) {
      b.dispose();
    }
  }

  static const _messing = Color(0xFFCFA452), _wand = Color(0xFFB9C2A6), _sockel = Color(0xFF6F7F68), _papier = Color(0xFFF3EBD8);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void _voll(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  static void _fund(Canvas c, String was, double gross, int samen) {
    final f = fundstuecke[was], k = gross / math.max(f?.breite ?? 10, f?.hoehe ?? 10);
    c
      ..save()
      ..scale(k);
    maleFundstueck(c, was, samen);
    c.restore();
  }

  // ------------------------------------------------------------- Das Haus

  void _haus(Canvas c) {
    final alles = Offset.zero & p.g, st = Stift(c, 1501);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(p.haus.center, alles.longestSide * 0.7, const [Color(0xFF2E2A28), Color(0xFF171413), Color(0xFF0A0908)], const [0, 0.55, 1]));
    final h = p.haus.height / p.reihen;
    for (var z = 0; z < p.reihen; z++) {
      final r = Rect.fromLTWH(p.haus.left, p.haus.top + z * h, p.haus.width, h), boden = r.bottom - h * 0.075, sockel = boden - h * 0.3;
      c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [ton(_wand, -0.12), _wand]));
      c.drawRect(Rect.fromLTRB(r.left, sockel, r.right, boden), Paint()..color = _sockel);
      for (var i = 0; i < 22; i++) {
        final x = r.left + r.width * (i + 0.5) / 22;
        st.strich(Offset(x, sockel + 0.8), Offset(x, boden - 0.4), const Color(0x26000000), 0.16);
      }
      st
        ..koerper(Path()..addRect(Rect.fromLTRB(r.left, sockel - 0.5, r.right, sockel + 0.3)), const Color(0xFF8D9A80), h: 0.2)
        ..koerper(Path()..addRect(Rect.fromLTRB(r.left, boden, r.right, r.bottom)), const Color(0xFF9C8A74), h: 0);
      // Fliesen.
      for (var i = 0; i < 26; i++) {
        final x = r.left + r.width * i / 26;
        c.drawRect(Rect.fromLTWH(x, boden, r.width / 52, (r.bottom - boden) * 0.5), Paint()..color = const Color(0x33402C1C));
        c.drawRect(Rect.fromLTWH(x + r.width / 52, boden + (r.bottom - boden) * 0.5, r.width / 52, (r.bottom - boden) * 0.5), Paint()..color = const Color(0x33402C1C));
      }
      st.strich(Offset(r.left, boden), Offset(r.right, boden), const Color(0x59000000), 0.2);
    }
    // Zwischen den Stockwerken läuft ein Geländer.
    if (p.reihen == 2) {
      final y = p.haus.top + h;
      st.koerper(Path()..addRect(Rect.fromLTRB(p.haus.left, y - 0.35, p.haus.right, y + 0.35)), const Color(0xFF4C3A2C), h: 0.3);
    }
    for (final t in s.tueren) {
      _rahmen(st, t);
    }
    c.drawRRect(RRect.fromRectAndRadius(p.haus, const Radius.circular(0.8)), _z(const Color(0xFF2A2320), 0.7));
    // Die Stufe, auf der alles liegt.
    maleHolz(st, Path()..addRRect(RRect.fromRectAndRadius(p.stufe, const Radius.circular(0.9))), const Color(0xFF7A5434), h: 0.8);
    final laeufer = p.stufe.deflate(0.9);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(laeufer, const Radius.circular(0.5))), const Color(0xFF38506B), h: 0.2, glanz: 0.08);
    c.drawRRect(RRect.fromRectAndRadius(laeufer.deflate(0.8), const Radius.circular(0.4)), _z(const Color(0x80D8C48A), 0.26));
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(alles.center, alles.longestSide * 0.68, const [Color(0x00000000), Color(0x00000000), Color(0x80030202)], const [0, 0.62, 1]));
  }

  void _rahmen(Stift st, Wohnungstuer t) {
    final r = p.tueren[t.nr], f = p.felder[t.nr], w = r.width * 0.075;
    st
      ..koerper(Path()..addRect(Rect.fromLTRB(r.left - w, r.top - w, r.right + w, r.bottom)), const Color(0xFFE8DFC9), h: 0.4)
      ..koerper(Path()..addRect(r), const Color(0xFF2A1E16), h: 0);
    // Das Namensschild über der Tür.
    final hS = math.min(f.height * 0.085, 3.4), y = (f.top + r.top - w) / 2 + 0.1;
    final tp = TextPainter(text: TextSpan(text: t.name, style: TextStyle(fontFamily: MSchriftFamilie.papierLesen, fontSize: hS * 6.6, height: 1, color: const Color(0xFF33261A), fontWeight: FontWeight.w700)), textDirection: TextDirection.ltr)..layout();
    final k = math.min(0.1, (f.width - 3) / tp.width), bS = tp.width * k + 1.8, schild = Rect.fromCenter(center: Offset(f.center.dx, y), width: bS, height: hS);
    st.metall(Path()..addRRect(RRect.fromRectAndRadius(schild, const Radius.circular(0.4))), const Color(0xFFE2C887), h: 0.3);
    st.c
      ..save()
      ..translate(schild.center.dx - tp.width * k / 2, schild.center.dy - tp.height * k / 2)
      ..scale(k);
    tp.paint(st.c, Offset.zero);
    st.c.restore();
    tp.dispose();
    // Fußmatte, und was sonst neben der Tür steht.
    final matte = Rect.fromCenter(center: Offset(r.center.dx, r.bottom + f.height * 0.035), width: r.width * 0.94, height: f.height * 0.045);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(matte, const Radius.circular(0.3))), const [Color(0xFF8A6A3E), Color(0xFF6B7A4E), Color(0xFF7A4E5E), Color(0xFF4E6B7A), Color(0xFF8A7A3E), Color(0xFF5E5278)][t.nr % 6], h: 0.2);
    if (t.deko.isNotEmpty) {
      final platz = f.right - r.right - w - 0.6, g = math.min(platz * 1.0, f.height * 0.26);
      if (g > 1.6) {
        final d = fundstuecke[t.deko], hoch = d == null ? 1.0 : d.hoehe / math.max(d.breite, d.hoehe);
        st.c
          ..save()
          ..translate(r.right + w + 0.3 + platz / 2, r.bottom + f.height * 0.02 - g * hoch / 2);
        _fund(st.c, t.deko, g, 90 + t.nr);
        st.c.restore();
      }
    }
  }

  void _tuerblatt(Canvas c, Wohnungstuer t, Rect r) {
    final st = Stift(c, 1600 + t.nr), f = parseHex(t.farbe) ?? const Color(0xFF6B4A34), g = p.glas(t.nr), sl = p.schlitz(t.nr);
    maleHolz(st, Path()..addRect(r), f, h: 0);
    c.drawRect(r.deflate(0.15), _z(ton(f, 0.16), 0.24));
    // Unten eine Füllung.
    final fu = Rect.fromLTRB(g.left, r.top + r.height * 0.67, g.right, r.bottom - r.height * 0.07);
    c
      ..drawRect(fu, Paint()..color = ton(f, -0.1))
      ..drawRect(fu, _z(ton(f, -0.26), 0.2))
      ..drawLine(fu.bottomLeft, fu.bottomRight, _z(ton(f, 0.2), 0.16));
    // Die Scheibe bleibt offen: Licht und Schatten kommen später dahinter.
    c
      ..drawRect(g.inflate(0.5), Paint()..color = ton(f, -0.2))
      ..drawRect(g, Paint()..blendMode = BlendMode.clear);
    st
      ..metall(Path()..addRRect(RRect.fromRectAndRadius(sl.inflate(0.35), const Radius.circular(0.4))), _messing, h: 0.3)
      ..kreis(Offset(r.right - r.width * 0.1, r.top + r.height * 0.6), r.width * 0.055, const Color(0x66000000));
    maleKnauf(st, Offset(r.right - r.width * 0.1, r.top + r.height * 0.59), r.width * 0.05);
  }

  // ----------------------------------------------------------- Was lebt

  /// Eine Tür: [licht] dahinter, [takt] bewegt den Schatten, [auf] ist der Spalt, [klappe] der Briefschlitz.
  void tuer(Canvas c, int i, {required double licht, required double takt, required double auf, required double klappe, double hell = 0, bool nimmt = false}) {
    final t = s.tueren[i], r = p.tueren[i], g = p.glas(i);
    // Hinter der Tür: warmes Licht und eine Hand.
    if (auf > 0) {
      c
        ..save()
        ..clipRect(r)
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerRight, r.centerLeft, const [Color(0xFFFFE2A0), Color(0xFFE8A850)]))
        ..restore();
    }
    c.save();
    final b = 1 - 0.34 * auf;
    c
      ..translate(r.left, r.top)
      ..scale(b, 1)
      ..translate(-r.left, -r.top)
      // Die Scheibe: dunkel, oder Licht mit einem Schatten darin.
      ..drawRect(g.inflate(0.1), Paint()..color = Color.lerp(const Color(0xFF3E4A52), const Color(0xFFF4CE86), licht)!);
    if (licht > 0.02) {
      c
        ..save()
        ..clipRect(g);
      _schatten(c, t, g, takt, licht);
      c.restore();
    }
    // Geriffeltes Glas.
    for (var k = 1; k < 7; k++) {
      final x = g.left + g.width * k / 7;
      c.drawLine(Offset(x, g.top), Offset(x, g.bottom), _z(const Color(0x2EFFFFFF), 0.14));
    }
    _voll(c, _blaetter[i], r);
    c.drawLine(g.topCenter, g.bottomCenter, _z(ton(parseHex(t.farbe) ?? const Color(0xFF6B4A34), -0.12), 0.5));
    if (auf > 0) c.drawRect(r, Paint()..color = Color.fromRGBO(0, 0, 0, 0.18 * auf));
    // Die Klappe.
    final sl = p.schlitz(i);
    c.drawRect(sl, Paint()..color = const Color(0xFF14100D));
    final h = sl.height * (1 - 0.86 * klappe);
    c
      ..drawRect(Rect.fromLTWH(sl.left, sl.top, sl.width, h), Paint()..color = Color.lerp(_messing, const Color(0xFFF2DDA0), 0.3 + 0.4 * klappe)!)
      ..drawLine(Offset(sl.left, sl.top + h), Offset(sl.right, sl.top + h), _z(const Color(0x99402C0C), 0.18))
      ..restore();
    if (hell > 0) c.drawRect(r.inflate(0.5), _z(Color.fromRGBO(255, 224, 150, 0.75 * hell), 0.4));
    if (auf > 0) _hand(c, i, auf, nimmt);
  }

  void _hand(Canvas c, int i, double auf, bool nimmt) {
    final r = p.tueren[i], k = r.width / 13, o = Offset(r.right - r.width * 0.16, r.top + r.height * 0.56) + Offset(2.2 * k * (1 - auf), 0), st = Stift(c, 1700 + i);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k * (0.5 + 0.5 * auf));
    st
      ..koerper(eckPfad(const Offset(2.6, 0.4), 4.6, 3, 0.8), const [Color(0xFF5B7AA0), Color(0xFFB0705A), Color(0xFF6B8A5E), Color(0xFF8A6AA0), Color(0xFFB09A5A), Color(0xFF5E8A8A)][i % 6], h: 0.4)
      ..koerper(ovalPfad(const Offset(-0.6, 0.4), 3, 2.7), const Color(0xFFE8BE96), h: 0.3);
    for (var f = 0; f < 3; f++) {
      st.koerper(eckPfad(Offset(nimmt ? -1.9 : -2.4, -0.5 + f * 0.95), nimmt ? 1.6 : 2.4, 0.8, 0.4), const Color(0xFFE8BE96), h: 0.1);
    }
    c.restore();
  }

  /// Wer da hinter dem Glas steht. Im Takt der Geräusche wippt der Schatten.
  void _schatten(Canvas c, Wohnungstuer t, Rect g, double takt, double licht) {
    final f = Paint()..color = Color.fromRGBO(70, 38, 18, 0.72 * licht), k = g.width / 10;
    c
      ..save()
      ..translate(g.center.dx - 0.4 * k + 0.5 * k * math.sin(t.nr * 2.1), g.bottom - 0.7 * k * takt)
      ..scale(k)
      ..rotate(0.05 * takt);
    final klein = t.kopf == 'kind' ? 0.76 : 1.0;
    c
      ..scale(klein)
      ..drawOval(const Rect.fromLTRB(-3.7, -3.6, 3.7, 5), f)
      ..drawRect(const Rect.fromLTRB(-0.8, -5, 0.8, -3), f)
      ..drawOval(const Rect.fromLTRB(-1.9, -8.8, 1.9, -4.4), f);
    switch (t.kopf) {
      case 'dutt':
        c.drawCircle(const Offset(0.6, -9.4), 1.2, f);
      case 'locken':
        for (var i = 0; i < 7; i++) {
          c.drawCircle(const Offset(0, -6.9) + Offset.fromDirection(math.pi + i * math.pi / 6, 2.1), 0.95, f);
        }
      case 'muetze':
        c
          ..drawArc(const Rect.fromLTRB(-2.2, -9.6, 2.2, -5.4), math.pi, math.pi, true, f)
          ..drawRect(const Rect.fromLTRB(-3.4, -7.9, 0, -7.2), f);
      case 'hut':
        c
          ..drawRect(const Rect.fromLTRB(-3.2, -8.2, 3.2, -7.5), f)
          ..drawRect(const Rect.fromLTRB(-1.8, -10.4, 1.8, -8), f);
      case 'kind':
        for (final v in const [-1.0, 1.0]) {
          c
            ..drawCircle(Offset(v * 2.1, -7.6), 0.6, f)
            ..drawOval(Rect.fromCenter(center: Offset(v * 2.9, -6.6), width: 1.2, height: 2.6), f);
        }
      case 'zopf':
        c.drawPath(Path()..moveTo(1.4, -8.2)..cubicTo(3.6, -7.8, 3, -4.6, 2.6, -2.6)..cubicTo(2, -4.4, 1.8, -5.6, 1, -6)..close(), f);
      default:
        break;
    }
    c.restore();
  }

  /// Wellen aus der Tür: So laut ist es drinnen, [voll] sagt, wie lange man noch hinhören muss.
  void wellen(Canvas c, int i, double voll, double takt, double zeit) {
    final g = p.glas(i), m = g.center, r = p.tueren[i].width * 0.62;
    for (var k = 0; k < 3; k++) {
      final u = (zeit * 0.9 + k / 3) % 1;
      c.drawCircle(m, r * (0.35 + 0.75 * u), _z(Color.fromRGBO(255, 236, 180, 0.6 * (1 - u) * (0.35 + 0.65 * takt)), 0.36));
    }
    if (voll < 1) c.drawArc(Rect.fromCircle(center: m, radius: r * 0.62), -math.pi / 2, 2 * math.pi * voll, false, _z(const Color(0xFFFFE6A8), 0.6));
    // Das Ohr am Glas, unten in der Ecke: Der Schatten dahinter bleibt zu sehen.
    c
      ..save()
      ..translate(g.right - g.width * 0.06, g.bottom - g.height * 0.12)
      ..scale(r / 8.5);
    Stift(c, 3)
      ..koerper(Path()..moveTo(-1.4, 2.6)..cubicTo(-3.4, 0.6, -2.8, -3.4, 0.4, -3.4)..cubicTo(3.2, -3.4, 3.2, -0.2, 1.8, 0.9)..cubicTo(0.9, 1.7, 1.2, 3.4, -0.2, 3.4)..cubicTo(-0.8, 3.4, -1.1, 3, -1.4, 2.6)..close(), const Color(0xFFE8BE96), h: 0.4)
      ..linie(Path()..moveTo(-0.9, 0.8)..cubicTo(-1.8, -0.8, -0.8, -2.2, 0.5, -2.1)..cubicTo(1.8, -2, 1.6, -0.6, 0.6, -0.2), const Color(0x99703E20), 0.34);
    c.restore();
  }

  /// Der Blick durch den Schlitz, groß genug, um etwas zu erkennen.
  void blick(Canvas c, int i, double auf, double zeit) {
    if (auf <= 0.05) return;
    final sl = p.schlitz(i), b = p.blickGross * 1.7, h = p.blickGross * 1.06 * auf;
    final m = Offset(sl.center.dx.clamp(p.haus.left + b / 2 + 0.6, p.haus.right - b / 2 - 0.6), sl.center.dy - p.blickGross * 0.2), r = Rect.fromCenter(center: m, width: b, height: h), rr = RRect.fromRectAndRadius(r, Radius.circular(p.blickGross * 0.1));
    c
      ..drawRRect(rr.inflate(0.9).shift(const Offset(0.4, 0.8)), Paint()..color = const Color(0x80000000))
      ..drawRRect(rr.inflate(0.9), Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [Color(0xFFF2DDA0), Color(0xFFB88A3C), Color(0xFFE2C070)], const [0, 0.55, 1]))
      ..save()
      ..clipRRect(rr)
      ..drawRect(r, Paint()..shader = ui.Gradient.radial(r.center, b * 0.6, const [Color(0xFFFFE3A8), Color(0xFFC98C4C), Color(0xFF4C2E1A)], const [0, 0.6, 1]))
      ..drawRect(Rect.fromLTRB(r.left, m.dy + p.blickGross * 0.3, r.right, r.bottom), Paint()..color = const Color(0x66603A1C));
    if (_drin[i] case final q?) _voll(c, q, Rect.fromCenter(center: m + Offset(0.25 * math.sin(zeit * 1.3), 0), width: p.blickGross * 0.92, height: p.blickGross * 0.92));
    c.restore();
  }

  void ding(Canvas c, int i, Offset o, double gross, {double w = 0, double schatten = 0.5}) {
    final r = Rect.fromCenter(center: Offset.zero, width: gross, height: gross);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w);
    if (schatten > 0.6) c.drawOval(Rect.fromCenter(center: Offset(schatten, gross * 0.34 + schatten), width: gross * 0.8, height: gross * 0.3), Paint()..color = const Color(0x40000000));
    _voll(c, _dinge[i], r);
    c.restore();
  }

  void nadel(Canvas c, Offset o) => Stift(c, 1)
    ..kreis(o + const Offset(0.2, 0.3), 0.62, const Color(0x66000000))
    ..koerper(kreisPfad(o, 0.62), const Color(0xFF3E8584), h: 0);

  /// Ein halbes Blatt, zwölf breit: oben von einer Schere gekappt, unten das, was der Mensch sonst noch verrät.
  void _blatt(Canvas c, Treppending d) {
    final st = Stift(c, 1800 + d.nr), tinte = parseHex(d.tinte) ?? const Color(0xFF2B2622);
    const l = -5.4, r = 5.4, u = 4.4;
    final q = Path()..moveTo(l, -3.6);
    for (var i = 1; i <= 6; i++) {
      q
        ..lineTo(l + i * 1.8 - 0.1, -3.6 + (i.isEven ? 0.16 : -0.1))
        ..lineTo(l + i * 1.8, -3.6 + (i.isEven ? -0.1 : 0.16));
    }
    q
      ..lineTo(r, u)
      ..lineTo(l, u)
      ..close();
    st.papier(q, d.papier == 'rezept' ? const Color(0xFFE6EEF0) : _papier, h: 0.5, fasern: 40);
    c
      ..save()
      ..clipPath(q);
    switch (d.papier) {
      case 'noten':
        for (var z = 0; z < 2; z++) {
          for (var i = 0; i < 5; i++) {
            final y = -2.8 + z * 3.9 + i * 0.42;
            st.strich(Offset(l + 0.5, y), Offset(r - 0.5, y), const Color(0x8C3A3A44), 0.08);
          }
        }
        for (final (x, y) in const [(2.6, 2.4), (3.6, 2.8), (4.5, 2.2)]) {
          st
            ..koerper(gedreht(ovalPfad(Offset.zero, 0.62, 0.44), -0.4, Offset(x, y)), const Color(0xFF2B2B33), h: 0)
            ..strich(Offset(x + 0.28, y), Offset(x + 0.28, y - 1.5), const Color(0xFF2B2B33), 0.1);
        }
      case 'rezept':
        st
          ..strich(const Offset(l + 0.6, 3.3), const Offset(r - 0.6, 3.3), const Color(0x808AA4B4), 0.1)
          ..koerper(eckPfad(const Offset(4, 2.6), 1.5, 0.46), const Color(0xFF5E9A94), h: 0)
          ..koerper(eckPfad(const Offset(4, 2.6), 0.46, 1.5), const Color(0xFF5E9A94), h: 0);
      case 'lineal':
        for (var i = 0; i < 4; i++) {
          st.strich(Offset(l + 0.7, -1.62 + i * 1.62), Offset(r - 0.7, -1.62 + i * 1.62), const Color(0x99606A7A), 0.09);
        }
      default:
        break;
    }
    c.restore();
    final lineal = d.papier == 'lineal';
    maleText(c, d.zeile, const Offset(l + 0.8, -3), lineal ? 1.2 : 1.6, tinte, breite: 9.4, mittig: false, schrift: lineal ? MSchriftFamilie.papierMaschine : MSchriftFamilie.papierHand, dick: lineal ? FontWeight.w400 : FontWeight.w700, zeilen: 5, zeile: lineal ? 1.35 : 1.08);
  }
}

extension on Treppenplan {
  /// So groß ist, was man durch den Schlitz sieht.
  double get blickGross => math.min(12.0, haus.height / reihen * 0.4);
}
