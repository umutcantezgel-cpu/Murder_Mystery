import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart' show parseHex;
import '../../stil/stil.dart';
import '../waescheleine_spiel.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'mime.dart';
import 'profile.dart';
import 'stift.dart';

/// Oben stehen die Leute vor ihren Zelten, davor ist die Leine gespannt. Unten liegt der Sand.
class Leinenplan {
  Leinenplan(Rect frei, this.g, int leute, int bilder) : hoch = g.height > g.width * 0.9 {
    final r = hoch ? Rect.fromLTRB(0.5, frei.top - 2.1, g.width - 0.5, g.height * 0.545) : Rect.fromLTRB(1.2, math.max(10.8, frei.top - 1), g.width - 1.2, g.height * 0.61);
    final reihen = hoch && leute > 3 ? 2 : 1, h = r.height / reihen, vorn = (leute / reihen).ceil();
    for (var k = 0; k < reihen; k++) {
      final n = k == 0 ? vorn : leute - vorn, w = math.min(r.width / n, 21.0), links = r.center.dx - w * n / 2;
      reihe.add(Rect.fromLTRB(0, r.top + k * h, g.width, r.top + (k + 1) * h));
      for (var i = 0; i < n; i++) {
        zellen.add(Rect.fromLTWH(links + i * w, r.top + k * h, w, h));
      }
    }
    final z = zellen.reduce((a, b) => a.width < b.width ? a : b);
    bild = math.min(z.width * 0.68, h * 0.43 * 0.8);
    boden = r.bottom;
    final t = hoch ? Rect.fromLTRB(1.2, r.bottom + 1, g.width - 1.2, math.min(g.height * 0.797, g.height - 25.4)) : Rect.fromLTRB(g.width * (teil + 0.02), r.bottom + 0.4, g.width - 10.6, g.height - (g.height > 60 ? 4.6 : 1.2));
    var best = 0.0, spalten = 1;
    for (var s = 1; s <= bilder; s++) {
      final wert = math.min(t.width / s / 0.95, t.height / (bilder / s).ceil() / 1.1);
      if (wert > best) (best, spalten) = (wert, s);
    }
    final zeilen = (bilder / spalten).ceil(), w = math.min(t.width / spalten, best * 1.4), ho = math.min(t.height / zeilen, best * 1.3);
    karte = math.min(math.min(w * 0.78, ho * 0.84 * 0.8), 15);
    for (var i = 0; i < bilder; i++) {
      final z = i ~/ spalten, n = z == zeilen - 1 ? bilder - z * spalten : spalten;
      plaetze.add(Rect.fromLTWH(t.center.dx + (i % spalten - n / 2) * w, t.center.dy + (z - zeilen / 2) * ho, w, ho));
    }
  }

  /// So viel der Breite darf eine Meldung unten links einnehmen, wenn das Handy quer liegt.
  static const teil = 0.36;

  /// So hoch ist der Wall aus Sand, in dem die Namensschilder stecken.
  static const wall = 3.6;

  final Size g;
  final bool hoch;
  final reihe = <Rect>[], zellen = <Rect>[], plaetze = <Rect>[];

  /// Wie breit ein Bild an der Leine ist, und wie breit im Sand. Alle sind vier zu fünf.
  late final double bild, karte, boden;

  int reiheVon(int gast) => reihe.indexWhere((r) => r.center.dy == zellen[gast].center.dy);

  /// So hoch hängt die Leine bei [x].
  double leine(int k, double x, double t) {
    final u = (x / g.width).clamp(0.0, 1.0), bogen = 4 * u * (1 - u);
    return reihe[k].top + 0.9 + bogen * (0.9 + 0.22 * math.sin(t * 1.9 + k * 2));
  }

  /// Wo das Bild von [gast] an der Leine hängt: die Mitte seiner oberen Kante.
  Offset haken(int gast, double t) {
    final x = zellen[gast].center.dx;
    return Offset(x, leine(reiheVon(gast), x, t));
  }
}

class Leinenmaler {
  Leinenmaler(this.p, this.s, LookDef? Function(int) look, {required this.dichte}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _himmel(c);
      for (final (k, r) in p.reihe.indexed) {
        _zeltreihe(c, k, r);
      }
      _sand(c);
    });
    for (final (k, r) in p.reihe.indexed) {
      waelle.add(
        rastere(Size(r.width, Leinenplan.wall + 2) * dichte, (c) {
          c
            ..scale(dichte)
            ..translate(0, -(r.bottom - Leinenplan.wall - 1));
          _wall(c, k, r);
        }),
      );
    }
    for (var i = 0; i < s.leute.length; i++) {
      final l = look(i) ?? const LookDef();
      _looks.add(l);
      mimen.add(Mime(l, p.zellen[i].width * 1.5, math.min(dichte, 13), haut: parseHex(l.skin)));
    }
    var k = 9.0;
    for (final (i, m) in mimen.indexed) {
      final r = p.zellen[i], d = m.masse;
      k = math.min(k, math.min((r.height - Leinenplan.wall - p.bild * 1.25 - 1.2) / (d.schulterY + _rand - d.oben), r.width * 1.02 / (d.schulter * 2 + 6)));
    }
    mass = k;
    for (final (i, m) in mimen.indexed) {
      final r = p.zellen[i], b = 100 * k / m.masse.mass, unten = r.bottom - Leinenplan.wall + 0.4;
      sitz.add((Offset(r.center.dx - b / 2, unten - m.imBild(Offset(50, m.masse.schulterY + _rand), Offset.zero, b).dy), b));
    }
    for (final b in s.bilder) {
      final i = s.gast(b).nr, d = dichte * 1.45, g = Size(p.karte, p.karte * 1.25), r = Rect.fromLTWH(p.karte * 0.02, p.karte * 0.02, p.karte * 0.95, p.karte * 1.2);
      vorn.add(
        rastere(g * d, (c) {
          c.scale(d);
          Seitenmaler.vorn(c, r, lagerbilder[b.wer] ?? seitenbildVon(_looks[i]));
        }),
      );
      hinten.add(
        rastere(g * d, (c) {
          c.scale(d);
          Seitenmaler.hinten(c, r);
          _schrift(c, r, b.text);
        }),
      );
    }
  }

  static const _rand = 21.0;

  final Leinenplan p;
  final LeinenSpiel s;
  final double dichte;
  late final ui.Image grund;
  late final double mass;
  final waelle = <ui.Image>[], vorn = <ui.Image>[], hinten = <ui.Image>[];
  final mimen = <Mime>[], sitz = <(Offset, double)>[], _looks = <LookDef>[];

  void dispose() {
    for (final b in [grund, ...waelle, ...vorn, ...hinten]) {
      b.dispose();
    }
    for (final m in mimen) {
      m.dispose();
    }
  }

  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) =>
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  bool get _tag => s.szene['zeit'] == 'tag';

  // ------------------------------------------------------------- Was stehen bleibt

  Color get _sandhell => _tag ? const Color(0xFFE8C98C) : const Color(0xFFC98F5E);
  Color get _sanddunkel => _tag ? const Color(0xFFB98E54) : const Color(0xFF6E4442);

  void _himmel(Canvas c) {
    final r = Offset.zero & p.g, st = Stift(c, 11), boden = p.reihe.first.top + p.reihe.first.height * 0.62;
    c.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, boden),
          _tag ? const [Color(0xFF3F7DA8), Color(0xFF8DBBC8), Color(0xFFF1DFB4)] : const [Color(0xFF231B3C), Color(0xFF7A3E5C), Color(0xFFF0A25A)],
          const [0, 0.55, 1],
        ),
    );
    if (_tag) {
      st.hauch(Offset(p.g.width * 0.8, p.reihe.first.top + 4), 9, const Color(0xCCFFF3C8));
    } else {
      for (var i = 0; i < 46; i++) {
        st.kreis(Offset(st.z.zwischen(0, p.g.width), st.z.zwischen(0, boden * 0.55)), st.z.zwischen(0.06, 0.16), Color.fromRGBO(255, 240, 214, st.z.zwischen(0.3, 0.9)));
      }
      st.hauch(Offset(p.g.width * 0.72, boden), 22, const Color(0x99FFC27A));
    }
    // Hinten Felsen und ferne Dünen.
    for (final (y, f, a) in [(0.8, _tag ? const Color(0xFFC79A6A) : const Color(0xFF6A3A4E), 3.4), (0.92, _tag ? const Color(0xFFD9B078) : const Color(0xFF8A4F4A), 2.0)]) {
      final w = Path()..moveTo(0, boden + 6);
      for (var x = 0.0; x <= p.g.width + 4; x += 4) {
        w.lineTo(x, boden * y + 1.6 - a * (0.5 + 0.5 * math.sin(x * 0.11 + a * 2)) - st.z.zwischen(0, 0.5));
      }
      c.drawPath(w..lineTo(p.g.width + 4, boden + 6)..close(), Paint()..color = f);
    }
    c.drawRect(Rect.fromLTRB(0, boden, p.g.width, p.g.height), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, p.g.height), [ton(_sandhell, 0.06), _sandhell, _sanddunkel], const [0, 0.42, 1]));
  }

  static const _tuch = [Color(0xFF8F8A62), Color(0xFFA8784C), Color(0xFF7C8A86), Color(0xFF9A6A58), Color(0xFF86795A), Color(0xFF6F7F6A), Color(0xFFA08A5A), Color(0xFF8A6272)];

  void _zeltreihe(Canvas c, int k, Rect r) {
    final st = Stift(c, 31 + k);
    if (k > 0) {
      // Eine Bodenwelle trennt die hintere Reihe von der vorderen.
      final w = Path()..moveTo(0, r.bottom);
      for (var x = 0.0; x <= p.g.width + 3; x += 3) {
        w.lineTo(x, r.top + r.height * 0.3 + math.sin(x * 0.16 + 1) * 0.9);
      }
      c.drawPath(w..lineTo(p.g.width + 3, r.bottom)..close(), Paint()..shader = ui.Gradient.linear(Offset(0, r.top + r.height * 0.3), r.bottomLeft, [ton(_sandhell, 0.1), ton(_sandhell, -0.12)]));
    }
    for (final (i, z) in p.zellen.indexed) {
      if (p.reiheVon(i) != k) continue;
      final m = z.center.dx, b = math.min(z.width * 0.53, z.height * 0.42), oben = z.top + z.height * 0.17, unten = z.bottom - 1.6, f = _tuch[i % _tuch.length];
      final zelt = Path()
        ..moveTo(m, oben)
        ..quadraticBezierTo(m - b * 0.6, oben + (unten - oben) * 0.52, m - b, unten)
        ..lineTo(m + b, unten)
        ..quadraticBezierTo(m + b * 0.6, oben + (unten - oben) * 0.52, m, oben)
        ..close();
      st
        ..strich(Offset(m, oben - 1.2), Offset(m, oben + 1), const Color(0xFF4A3524), 0.4)
        ..koerper(zelt, _tag ? ton(f, 0.12) : ton(f, -0.08), h: 0.6, glanz: 0.1, tief: 0.3);
      c
        ..save()
        ..clipPath(zelt);
      for (final x in const [-0.72, -0.4, 0.4, 0.72]) {
        c.drawPath(
          Path()
            ..moveTo(m, oben)
            ..quadraticBezierTo(m + b * 0.6 * x, oben + (unten - oben) * 0.52, m + b * x, unten),
          _z(ton(f, -0.3).withValues(alpha: 0.6), 0.18),
        );
      }
      final innen = Path()
        ..moveTo(m, oben + (unten - oben) * 0.2)
        ..quadraticBezierTo(m - b * 0.42, oben + (unten - oben) * 0.6, m - b * 0.74, unten + 1)
        ..lineTo(m + b * 0.74, unten + 1)
        ..quadraticBezierTo(m + b * 0.42, oben + (unten - oben) * 0.6, m, oben + (unten - oben) * 0.2)
        ..close();
      c.drawPath(innen, Paint()..color = const Color(0xFF2A1D1C));
      c.drawPath(innen, Paint()..shader = ui.Gradient.radial(Offset(m, unten - z.height * 0.24), b * 1.1, _tag ? const [Color(0x55E8C088), Color(0x00E8C088)] : const [Color(0xAAFFB455), Color(0x00FFB455)]));
      c.drawPath(innen, _z(ton(f, 0.28), 0.3));
      c.restore();
    }
    // Die Pfosten der Leine.
    for (final x in [0.9, p.g.width - 0.9]) {
      maleHolz(st, Path()..addRect(Rect.fromLTRB(x - 0.55, r.top - 1.4, x + 0.55, r.bottom)), const Color(0xFF6B4A2E), h: 0.5);
    }
  }

  void _sand(Canvas c) {
    final st = Stift(c, 7), r = Rect.fromLTRB(0, p.boden - 0.4, p.g.width, p.g.height);
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomLeft, [_sandhell, Color.lerp(_sandhell, _sanddunkel, 0.45)!, _sanddunkel], const [0, 0.55, 1]));
    for (var y = r.top + 1.4; y < r.bottom; y += st.z.zwischen(1.7, 2.7)) {
      final w = Path()..moveTo(-1, y), a = st.z.zwischen(0, 6);
      for (var x = 0.0; x <= p.g.width + 3; x += 3) {
        w.lineTo(x, y + 0.5 * math.sin(x * 0.24 + a) + 0.3 * math.sin(x * 0.61 + a * 2));
      }
      c
        ..drawPath(w, _z(ton(_sanddunkel, -0.05).withValues(alpha: 0.22), 0.34))
        ..drawPath(w.shift(const Offset(0, 0.34)), _z(ton(_sandhell, 0.3).withValues(alpha: 0.24), 0.22));
    }
    st.koernung(Path()..addRect(r), 900, ton(_sandhell, 0.35), ton(_sanddunkel, -0.2));
    c.drawRect(r, Paint()..shader = ui.Gradient.linear(Offset(0, r.bottom - 26), r.bottomLeft, const [Color(0x00100A10), Color(0x99100A10)]));
  }

  void _wall(Canvas c, int k, Rect r) {
    final st = Stift(c, 60 + k), o = r.bottom - Leinenplan.wall, w = Path()..moveTo(-1, r.bottom + 1.2);
    for (var x = -1.0; x <= p.g.width + 2; x += 1.5) {
      w.lineTo(x, o + 0.5 + 0.42 * math.sin(x * 0.42 + k) + 0.22 * math.sin(x * 1.3 + k * 2));
    }
    w
      ..lineTo(p.g.width + 2, r.bottom + 1.2)
      ..close();
    c.drawPath(w, Paint()..shader = ui.Gradient.linear(Offset(0, o), Offset(0, r.bottom + 1), [ton(_sandhell, 0.16), ton(_sandhell, -0.1), _sandhell.withValues(alpha: 0)], const [0, 0.7, 1]));
    st.koernung(w, 260, ton(_sandhell, 0.4), ton(_sanddunkel, -0.1));
    for (final (i, z) in p.zellen.indexed) {
      if (p.reiheVon(i) != k) continue;
      final name = s.leute[i].name, b = math.min(z.width * 0.94, math.max(8.0, name.length * 1.32 + 1.6)), m = Offset(z.center.dx, r.bottom - 1.55);
      final brett = gedreht(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: b, height: 2.7), const Radius.circular(0.4))), (i.isEven ? 1 : -1) * 0.018).shift(m);
      maleHolz(st, brett, const Color(0xFF8A6238), h: 0.4);
      var h = 1.95;
      final breit = _breite(name, h);
      if (breit > b - 1) h *= (b - 1) / breit;
      maleText(c, name, m, h, const Color(0xFFFFF3D8), schrift: MSchriftFamilie.ui);
    }
  }

  static double _breite(String t, double h) {
    final q = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, fontWeight: FontWeight.w600)), textDirection: TextDirection.ltr)..layout();
    final w = q.width * h / 30;
    q.dispose();
    return w;
  }

  /// Weißer Stift auf schwarzem Papier, so groß, wie es hineinpasst.
  static void _schrift(Canvas c, Rect r, String text) {
    if (text.isEmpty) return;
    var h = r.width * 0.215;
    TextPainter? q;
    while (true) {
      q?.dispose();
      q = TextPainter(
        text: TextSpan(text: text, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, height: 1.02, fontWeight: FontWeight.w600, color: const Color(0xF2F7F3EA))),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: r.width * 0.86 / h * 30);
      final zuBreit = text.split(' ').any((w) => _handbreite(w) * h / 30 > r.width * 0.86);
      if ((q.height * h / 30 < r.height * 0.84 && !zuBreit) || h < r.width * 0.08) break;
      h *= 0.94;
    }
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(-0.05)
      ..scale(h / 30);
    q.paint(c, Offset(-q.width / 2, -q.height / 2));
    c.restore();
    q.dispose();
  }

  static double _handbreite(String w) {
    final q = TextPainter(text: TextSpan(text: w, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 30, fontWeight: FontWeight.w600)), textDirection: TextDirection.ltr)..layout();
    final b = q.width;
    q.dispose();
    return b;
  }

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = b
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = f;

  // ------------------------------------------------------------------- Was sich bewegt

  /// Alle paar Sekunden läuft ein Windstoß die Leine entlang.
  static double stoss(int i, double t) => math.pow(math.max(0, math.sin(t * 0.85 - i * 0.5)), 14).toDouble();

  /// Ein Bild mit der Mitte seiner oberen Kante bei [oben], um [winkel] geschwenkt und um [gier] um die eigene Achse gedreht.
  void anDerLeine(Canvas c, Leinenbild b, Offset oben, double t, {double glimmt = 0}) {
    final i = b.nr, sturm = stoss(i, t), hin = b.seit < 1.4 ? math.sin(b.seit * 11) * math.exp(-b.seit * 3) * 0.22 : 0.0;
    var gier = b.dreht * math.pi;
    if (s.umdrehen && s.phase == Leinenphase.wenden && b.vorn && b.dreht == 0) {
      // Fast dreht er es herum. Fast.
      gier += sturm * 1.98 + 0.12 * math.sin(t * 1.3 + i * 2);
    } else {
      gier += 0.3 * math.sin(t * 1.1 + i * 1.7) * (0.5 + sturm);
    }
    final w = 0.035 * math.sin(t * 1.7 + i * 1.9) + 0.09 * sturm * math.sin(t * 7) + hin, h = p.bild * 1.25;
    c
      ..save()
      ..translate(oben.dx, oben.dy)
      ..rotate(w);
    if (glimmt > 0) c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-p.bild / 2, 0, p.bild, h).inflate(0.9), const Radius.circular(0.6)), Paint()..color = Color.fromRGBO(255, 214, 130, 0.75 * glimmt));
    _blatt(c, b, Offset(0, h / 2 + 0.2), p.bild, gier);
    for (final x in const [-0.36, 0.36]) {
      _klammer(c, Offset(x * p.bild * math.max(0.25, math.cos(gier).abs()), 0));
    }
    c.restore();
  }

  void _blatt(Canvas c, Leinenbild b, Offset mitte, double breite, double gier) {
    final k = math.cos(gier), h = breite * 1.25, sicht = k >= 0 ? vorn[b.nr] : hinten[b.nr];
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..scale(math.max(0.03, k.abs()), 1);
    bild(c, sicht, Rect.fromCenter(center: Offset.zero, width: breite, height: h));
    // Schräg zum Licht wird es dunkler.
    if (k.abs() < 0.96) c.drawRect(Rect.fromCenter(center: Offset(0, -h * 0.01), width: breite * 0.95, height: h * 0.96), Paint()..color = Color.fromRGBO(20, 10, 16, 0.42 * (1 - k.abs())));
    c.restore();
  }

  static void _klammer(Canvas c, Offset o) {
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: o + const Offset(0, 0.25), width: 0.62, height: 2), const Radius.circular(0.2));
    c
      ..drawRRect(r.shift(const Offset(0.12, 0.16)), Paint()..color = const Color(0x55000000))
      ..drawRRect(r, Paint()..color = const Color(0xFFD9B27A))
      ..drawRRect(r, _z(const Color(0xFF7A5630), 0.12))
      ..drawLine(o + const Offset(-0.31, 0.1), o + const Offset(0.31, 0.1), _z(const Color(0xFF6A6A6E), 0.2));
  }

  void seil(Canvas c, int k, double t) {
    final w = Path()..moveTo(0.9, p.leine(k, 0.9, t));
    for (var x = 3.0; x < p.g.width - 0.9; x += 3) {
      w.lineTo(x, p.leine(k, x, t));
    }
    w.lineTo(p.g.width - 0.9, p.leine(k, p.g.width - 0.9, t));
    c
      ..drawPath(w.shift(const Offset(0.1, 0.24)), _z(const Color(0x55000000), 0.34))
      ..drawPath(w, _z(const Color(0xFFE9DCC0), 0.32));
  }

  void leereKlammern(Canvas c, int gast, double t) {
    final o = p.haken(gast, t);
    for (final x in const [-0.36, 0.36]) {
      _klammer(c, o + Offset(x * p.bild, 0));
    }
  }

  /// Ein Bild, das im Sand liegt oder in der Hand ist.
  void lose(Canvas c, Leinenbild b, Offset mitte, double mass, double winkel, {double heben = 0, double glimmt = 0}) {
    final w = p.karte * mass, h = w * 1.25;
    if (heben > 0.02) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: mitte + Offset(1.2, 2.2) * heben, width: w, height: h), const Radius.circular(0.6)),
        Paint()
          ..color = Color.fromRGBO(20, 8, 10, 0.34 * heben)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.1 * heben),
      );
    }
    c
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..rotate(winkel);
    if (glimmt > 0) c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: h).inflate(1), const Radius.circular(0.8)), Paint()..color = Color.fromRGBO(255, 214, 130, 0.8 * glimmt));
    _blatt(c, b, Offset.zero, w, b.dreht * math.pi);
    c.restore();
  }

  /// Halb zugeweht: Der Boden selbst liegt über dem unteren Teil. Wer das Bild anfasst, lässt ihn herunterrieseln.
  void sandAuf(Canvas c, Leinenbild b, Rect platz, {double da = 1}) {
    final u = b.frei ? (b.seit / 0.75).clamp(0.0, 1.0) : 0.0, w = p.karte * 0.74, h = p.karte * 1.25, m = platz.center;
    if (u >= 1 || da <= 0) return;
    final hang = b.nr.isEven ? 0.16 : -0.14, oben = m.dy + h * (0.04 + 0.1 * ((b.nr * 0.37) % 1) + 0.42 * u + 0.6 * (1 - da));
    double y(double x) => oben + hang * p.karte * x + p.karte * (0.05 * math.sin(x * 5 + b.nr * 2) + 0.025 * math.sin(x * 13 + b.nr));
    final kante = Path()..moveTo(m.dx - w, y(-1) + p.karte * 0.3);
    for (var i = 0; i <= 14; i++) {
      final x = -1 + i / 7, rund = math.pow(x.abs(), 6) * p.karte * 0.3;
      kante.lineTo(m.dx + x * w, y(x) + rund);
    }
    // Nur wo das Bild ist, sieht man die Kante.
    final rand = Path();
    for (var i = 0; i <= 12; i++) {
      final x = -0.72 + i * 0.12, o = Offset(m.dx + x * w, y(x));
      i == 0 ? rand.moveTo(o.dx, o.dy) : rand.lineTo(o.dx, o.dy);
    }
    final decke = Path.from(kante)
      ..lineTo(m.dx + w, m.dy + h * 0.72)
      ..lineTo(m.dx - w, m.dy + h * 0.72)
      ..close();
    final dichteBild = grund.width / p.g.width;
    c
      ..drawPath(rand.shift(Offset(0, -p.karte * 0.02)), _z(Color.fromRGBO(24, 10, 12, 0.25 * (1 - u)), p.karte * 0.05))
      ..save()
      ..clipPath(decke)
      ..drawImageRect(grund, Rect.fromLTRB((m.dx - w) * dichteBild, (m.dy - h) * dichteBild, (m.dx + w) * dichteBild, (m.dy + h) * dichteBild), Rect.fromLTRB(m.dx - w, m.dy - h, m.dx + w, m.dy + h), Paint()..filterQuality = FilterQuality.low)
      ..drawPath(rand, _z(ton(_sandhell, 0.3).withValues(alpha: 0.5 * (1 - u)), p.karte * 0.07))
      ..drawPath(rand.shift(Offset(0, p.karte * 0.11)), _z(ton(_sanddunkel, 0.1).withValues(alpha: 0.2 * (1 - u)), p.karte * 0.09))
      ..restore();
  }

  /// Was vom Bild herunterrieselt, solange man es hochhebt.
  void rieselt(Canvas c, Leinenbild b, Offset mitte) {
    final u = b.seit / 0.9;
    if (!b.frei || u >= 1) return;
    for (var i = 0; i < 26; i++) {
      final x = mitte.dx + ((i * 0.618) % 1 - 0.5) * p.karte * 1.1, y = mitte.dy + ((i * 0.37) % 1 - 0.1) * p.karte * 0.8 + u * u * p.karte * (0.8 + (i % 5) * 0.2);
      c.drawCircle(Offset(x, y), 0.14 + (i % 3) * 0.06, Paint()..color = ton(_sandhell, i.isEven ? 0.35 : -0.05).withValues(alpha: 1 - u));
    }
  }

  /// Unterwegs von der Leine in den Sand.
  void fliegt(Canvas c, Leinenbild b, Offset von, Offset nach, double winkel) {
    final u = ((s.seit - b.nr * 0.09) / (LeinenSpiel.flug - 0.95)).clamp(0.0, 1.0), v = u * u * (3 - 2 * u);
    final weit = math.sin(u * math.pi), o = Offset.lerp(von + Offset(0, p.bild * 0.62), nach, v)! + Offset(weit * p.g.width * (0.16 + 0.06 * (b.nr % 3)), -weit * p.g.height * 0.05 * (1 + b.nr % 2));
    c
      ..save()
      ..translate(o.dx.clamp(3, p.g.width - 3), o.dy)
      ..rotate(winkel * v + weit * math.sin(s.seit * 5 + b.nr) * 0.9);
    _blatt(c, b, Offset.zero, p.bild + (p.karte - p.bild) * v, math.pi * (1 + 4 * (1 - v)));
    c.restore();
  }

  /// Sandkörner, die der Wind vorbeiträgt.
  void wehen(Canvas c, double t) {
    final boe = s.fliegt ? math.sin((s.seit / LeinenSpiel.flug).clamp(0, 1) * math.pi) : 0.0, n = 16 + (boe * 70).round();
    for (var i = 0; i < n; i++) {
      final v = 9 + (i % 7) * 3.2 + boe * 40, x = (i * 37.7 + t * v) % (p.g.width + 12) - 6, y = p.reihe.first.top + (i * 23.3) % (p.g.height * 0.76 - p.reihe.first.top) + math.sin(t * 2 + i) * 0.7;
      c.drawLine(Offset(x, y), Offset(x - 0.5 - boe * 2.4, y + 0.1), _z(ton(_sandhell, 0.35).withValues(alpha: 0.3 + 0.35 * boe), 0.14 + 0.06 * (i % 3)));
    }
  }

  // ------------------------------------------------------------------------ Leute

  void person(Canvas c, int i, Haltung h) => mimen[i].male(c, sitz[i].$1, sitz[i].$2, h);

  Offset vonPerson(int i, Offset q) {
    final (o, b) = sitz[i];
    return (q - o) * (100 / b);
  }

  Haltung haltung(int i, double t, {Offset? naht, bool nah = false}) {
    final m = mimen[i], q = s.leute[i], y = m.masse.schulterY, h = ruhe(m, t + i * 1.37);
    h
      ..a = Offset(27, y + 30)
      ..b = Offset(73, y + 30)
      ..kopf = 0.025 * math.sin(t * 0.7 + i * 2.1)
      ..miene = 'ruhig';
    if (s.fliegt) {
      // Alle halten fest, was sie auf dem Kopf haben.
      return h
        ..a = Offset(50 - m.masse.kopf - 1, m.masse.auge - 6 + math.sin(t * 9 + i))
        ..ha = Hand.offen.mit(w: 0.5, spreiz: 0.3)
        ..ea = const Offset(1, 0.3)
        ..miene = 'staunt'
        ..kopf = -0.08 + 0.03 * math.sin(t * 8 + i);
    }
    final spricht = 0.5 + 0.5 * math.sin(q.seit * 17) * math.sin(q.seit * 5.3 + 1), still = s.ernst;
    switch (q.laune) {
      case Leinenlaune.froh:
        h
          ..miene = still ? 'traurig' : (q.seit < 0.8 ? 'hoch' : 'froh')
          ..nick = still ? 0.5 : 0
          ..weg = still ? Offset.zero : Offset(0, -2.2 * math.sin(math.min(1, q.seit * 3) * math.pi))
          ..mund = q.dank.isEmpty || q.seit < 0.4 ? 0 : spricht;
        if (!still) {
          h
            ..b = Offset(80, y + 4 - 3 * math.sin(math.min(1, q.seit * 2) * math.pi))
            ..hb = Hand.offen.mit(w: 0.3 + 0.25 * math.sin(q.seit * 9), d: -1);
        }
      case Leinenlaune.nein:
        h
          ..miene = 'schief'
          ..kopf = 0.13 * math.sin(q.seit * 11) * math.exp(-q.seit * 1.2)
          ..mund = q.seit > 0.4 && (q.nein.isNotEmpty || q.vor.isNotEmpty) ? spricht : 0
          ..a = Offset(20, y + 6)
          ..ha = Hand.offen.mit(w: -0.2 + 0.2 * math.sin(q.seit * 12));
      case Leinenlaune.redet:
        final liest = s.phase == Leinenphase.wenden;
        h
          ..miene = liest ? 'staunt' : (still ? 'ruhig' : 'froh')
          ..mund = liest || q.vor.isEmpty ? 0 : spricht;
        if (!liest) {
          h
            ..b = Offset(79, y + 6 + 1.5 * math.sin(q.seit * 6))
            ..hb = Hand.offen.mit(w: 0.35, d: -1);
        }
      case Leinenlaune.wartet:
        if (s.bild(q)?.haengt ?? false) {
          h.miene = still ? 'runter' : 'froh';
        } else if (naht != null) {
          h.miene = 'runter';
          if (nah) {
            final v = vonPerson(i, naht), rechts = v.dx > 50, ziel = Offset(v.dx.clamp(-14, 114), v.dy.clamp(12, y + 50)), hand = Hand.offen.mit(spreiz: 0.8);
            h.miene = 'staunt';
            if (rechts) {
              h
                ..b = Offset.lerp(Offset(71, y + 20), ziel, 0.7)!
                ..hb = hand.mit(w: 0.5, d: -1);
            } else {
              h
                ..a = Offset.lerp(Offset(29, y + 20), ziel, 0.7)!
                ..ha = hand.mit(w: -0.5);
            }
          }
        }
    }
    return h;
  }
}
