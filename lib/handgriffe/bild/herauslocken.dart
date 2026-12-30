import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/palette.dart';
import '../../stil/schriften.dart';
import '../herauslocken_spiel.dart';
import 'fensterbild.dart';
import 'fundstuecke.dart';
import 'geraet.dart';
import 'mime.dart';
import 'stift.dart';

/// Ein Haus der kleinen Straße: Fenster, Schild und Tür, davor ein Rest Schnee.
class Lockhaus {
  Lockhaus(this.r) {
    final b = r.width, seite = math.min(b * 0.49, r.height * 0.42), breite = b * 0.32;
    fenster = Rect.fromLTWH(r.left + b * 0.075, r.top + 3.7, seite, seite);
    schild = Rect.fromLTWH(fenster.left - 0.2, fenster.bottom + 0.9, fenster.width + 0.4, 3.4);
    final h = math.min(r.height * 0.6, breite * 2.1);
    tuer = Rect.fromLTWH(r.left + b * 0.615, r.bottom - 3 - h, breite, h);
  }

  final Rect r;
  late final Rect fenster, schild, tuer;
}

/// Oben die Straße, unten (quer rechts) die Karten oder die Tür ganz nah.
class Lockplan {
  Lockplan(Rect frei, this.g, int n, int karten) : hoch = g.height > g.width * 0.9 {
    if (hoch) {
      final oben = frei.top + 0.2, ende = g.height * 0.797;
      bild = Rect.fromLTRB(1.2, oben, g.width - 1.2, oben + (ende - oben) * 0.635);
      unten = Rect.fromLTRB(1.2, bild.bottom + 0.8, g.width - 1.2, ende);
    } else {
      final rechts = g.width - (g.width > 118 ? 11 : 6), oben = math.max(11.2, frei.top - 4), ende = g.height * 0.94;
      bild = Rect.fromLTRB(2, oben, rechts, oben + (ende - oben) * 0.6);
      unten = Rect.fromLTRB(2 + (rechts - 2) * 0.47, bild.bottom + 0.8, rechts, ende);
    }
    final je = hoch ? (n == 4 ? 2 : 3) : n, reihen = (n / je).ceil(), h = (bild.height - himmel) / reihen, b = bild.width / je;
    for (var i = 0; i < n; i++) {
      final z = i ~/ je, da = math.min(je, n - z * je);
      haeuser.add(Lockhaus(Rect.fromLTWH(bild.center.dx - da * b / 2 + (i % je) * b, bild.top + himmel + z * h, b, h)));
    }
    final spalten = karten > 4 ? 3 : 2, zeilen = (karten / spalten).ceil(), kb = unten.width / spalten, kh = unten.height / zeilen;
    for (var i = 0; i < karten; i++) {
      final z = i ~/ spalten, da = math.min(spalten, karten - z * spalten);
      this.karten.add(Rect.fromLTWH(unten.center.dx - da * kb / 2 + (i % spalten) * kb, unten.top + z * kh, kb, kh).deflate(0.5));
    }
    weg = Rect.fromLTWH(unten.left + 0.8, unten.top + 0.8, 5, 5);
    uhr = Offset(bild.right - 4, bild.top + 3.4);
  }

  static const teil = 0.45, himmel = 6.4;

  final Size g;
  final bool hoch;
  late final Rect bild, unten, weg;
  late final Offset uhr;
  final haeuser = <Lockhaus>[];
  final karten = <Rect>[];

  /// Die Mitte dessen, was man vor der Tür in der Hand hat.
  Offset get mitte => Offset(unten.left + unten.width * 0.42, unten.center.dy);
}

class Lockmaler {
  Lockmaler(this.p, this.s, {required this.dichte, required List<List<LookDef>> leute, required this.schnee}) {
    grund = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _strasse(c);
    });
    vorn = rastere(p.g * dichte, (c) {
      c.scale(dichte);
      _schneewall(c);
    });
    nah = rastere(Size(p.unten.width, p.unten.height) * dichte, (c) {
      c
        ..scale(dichte)
        ..translate(-p.unten.left, -p.unten.top);
      _nah(c);
    });
    final kopf = _kopf(p.haeuser.first);
    for (final l in leute) {
      mimen.add([for (final x in l) Mime(x, kopf, dichte * 1.1, haut: parseHex(x.skin) ?? const Color(0xFFE0B89A))]);
    }
  }

  final Lockplan p;
  final HerauslockSpiel s;
  final double dichte;
  final bool schnee;
  late final ui.Image grund, vorn, nah;
  final mimen = <List<Mime>>[];

  void dispose() {
    grund.dispose();
    vorn.dispose();
    nah.dispose();
    for (final m in mimen.expand((m) => m)) {
      m.dispose();
    }
  }

  static const _papier = Color(0xFFF5EDDA), _tinte = Color(0xFF2E2A3A), _messing = Color(0xFFCFA452), _gold = Color(0xFFFFC96B), _dunkel = Color(0xFF3A2A22);
  static const _waende = [Color(0xFF9C6B4F), Color(0xFF6F7F6A), Color(0xFF6B7690), Color(0xFFA98A58), Color(0xFF85606E), Color(0xFF8C8376)];
  static const _tueren = [Color(0xFF3F5E58), Color(0xFF7A3F33), Color(0xFF8A6A3A), Color(0xFF41506E), Color(0xFF4F6A48), Color(0xFF6A3E52)];

  /// Das längste Wort muss in eine Zeile passen.
  static double _passend(String t, double breite, double hoechstens) => math.min(hoechstens, breite / t.split(' ').fold(1, (a, w) => math.max(a, w.length)) / 0.5);

  static double _kopf(Lockhaus h) => math.min(h.r.width * 0.58, h.r.height * 0.52);

  static Paint _z(Color f, double b) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static double auf(double t, double von, double bis) => Curves.easeInOut.transform(((t - von) / (bis - von)).clamp(0.0, 1.0));
  static void bild(Canvas c, ui.Image b, Rect r, [double alpha = 1]) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(255, 255, 255, alpha));

  // --------------------------------------------------------------- Die Straße

  void _strasse(Canvas c) {
    final b = p.bild, st = Stift(c, 2600);
    c
      ..clipRRect(RRect.fromRectAndRadius(b, const Radius.circular(0.8)))
      ..drawRect(b, Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF1B2748), Color(0xFF3A4470), Color(0xFF5A5478)], const [0, 0.4, 1]));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(Offset(st.z.zwischen(b.left, b.right), st.z.zwischen(b.top, b.top + 5)), st.z.zwischen(0.06, 0.16), Paint()..color = const Color(0xAAFFFFFF));
    }
    for (final (i, h) in p.haeuser.indexed) {
      final r = h.r, wand = _waende[i % _waende.length], x = Stift(c, 2610 + i);
      final mauer = Rect.fromLTRB(r.left, r.top + 1.2, r.right, r.bottom);
      c.drawRect(mauer, Paint()..shader = ui.Gradient.linear(mauer.topCenter, mauer.bottomCenter, [ton(wand, -0.12), ton(wand, -0.3)]));
      // Ein paar Ziegel, wo der Putz fehlt.
      for (var k = 0; k < 9; k++) {
        final o = Offset(x.z.zwischen(r.left + 0.6, r.right - 2), x.z.zwischen(r.top + 3, r.bottom - 4));
        c.drawRect(Rect.fromLTWH(o.dx, o.dy, 1.4, 0.6), Paint()..color = ton(wand, x.z.zwischen(-0.42, -0.2)));
      }
      c.drawRect(Rect.fromLTWH(r.right - 0.25, r.top + 1, 0.25, r.height), Paint()..color = const Color(0x55000000));
      // Dachrinne mit Schneeresten.
      x.koerper(Path()..addRect(Rect.fromLTWH(r.left, r.top + 0.8, r.width, 1.5)), ton(wand, -0.42), h: 0.3);
      final haube = Path()..moveTo(r.left, r.top + 1);
      for (var k = 0; k < 6; k++) {
        haube.relativeQuadraticBezierTo(r.width / 12, -x.z.zwischen(0.5, 1.5), r.width / 6, 0);
      }
      x.koerper(haube..lineTo(r.right, r.top + 1.5)..lineTo(r.left, r.top + 1.5)..close(), const Color(0xFFDDE4F0), h: 0.3);
      for (var k = 0; k < 4; k++) {
        final o = Offset(r.left + r.width * (0.12 + 0.24 * k), r.top + 2.3);
        c.drawPath(Path()..moveTo(o.dx - 0.3, o.dy)..lineTo(o.dx + 0.3, o.dy)..lineTo(o.dx, o.dy + x.z.zwischen(0.6, 1.5))..close(), Paint()..color = const Color(0x99E6EEFA));
      }
      _rahmen(x, h, i);
    }
  }

  void _rahmen(Stift st, Lockhaus h, int i) {
    final f = h.fenster, t = h.tuer, c = st.c;
    st.koerper(Path()..addRect(f.inflate(0.7)), const Color(0xFFD8CDB8), h: 0.4);
    c.drawRect(f, Paint()..color = const Color(0xFF3A2A20));
    st.koerper(Path()..addRect(Rect.fromLTRB(f.left - 1, f.bottom + 0.4, f.right + 1, f.bottom + 1)), const Color(0xFFE6EBF4), h: 0.3);
    st.koerper(Path()..addRRect(RRect.fromRectAndCorners(t.inflate(0.7), topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6))), const Color(0xFFCFC3AD), h: 0.4);
    c.drawRRect(RRect.fromRectAndCorners(t, topLeft: const Radius.circular(1), topRight: const Radius.circular(1)), Paint()..shader = ui.Gradient.linear(t.topCenter, t.bottomCenter, const [Color(0xFFFFE2A0), Color(0xFFD9964A)]));
    // Ein kleines Emailleschild, wer hier wohnt.
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(h.schild, const Radius.circular(0.4))), const Color(0xFFF1ECDF), h: 0.3);
    c.drawRRect(RRect.fromRectAndRadius(h.schild.deflate(0.3), const Radius.circular(0.3)), _z(const Color(0xFF41506E), 0.14));
    final name = s.tueren[i].name;
    maleText(c, name, h.schild.center, _passend(name, h.schild.width - 0.7, 1.75), const Color(0xFF2B3550), breite: h.schild.width - 0.9, schrift: MSchriftFamilie.ui, dick: FontWeight.w700, zeilen: 2, zeile: 1.0);
  }

  void _schneewall(Canvas c) {
    c.clipRRect(RRect.fromRectAndRadius(p.bild, const Radius.circular(0.8)));
    for (final (i, h) in p.haeuser.indexed) {
      final r = h.r, st = Stift(c, 2640 + i), wall = Path()..moveTo(r.left, r.bottom - 2.2);
      final boden = Rect.fromLTRB(r.left, r.bottom - 1.6, r.right, r.bottom);
      c.drawRect(Rect.fromLTRB(r.left, r.bottom - 2.6, r.right, r.bottom), Paint()..color = const Color(0xFF3D3F52));
      for (var k = 0; k < 4; k++) {
        wall.relativeQuadraticBezierTo(r.width / 8, -st.z.zwischen(0.6, 2.4), r.width / 4, st.z.zwischen(-0.25, 0.25));
      }
      st.koerper(wall..lineTo(r.right, r.bottom - 0.8)..lineTo(r.left, r.bottom - 0.8)..close(), const Color(0xFFD5DEEE), h: 0.5);
      // Es taut: Pfützen auf dem Pflaster.
      c
        ..drawRect(Rect.fromLTRB(r.left, r.bottom - 0.8, r.right, r.bottom), Paint()..color = const Color(0xFF4A4C62))
        ..drawOval(Rect.fromLTWH(r.left + r.width * st.z.zwischen(0.1, 0.5), boden.bottom - 0.75, r.width * 0.34, 0.6), Paint()..color = const Color(0xFF8E9CC4));
    }
  }

  /// Fenster, Tür und wer schon draußen steht. [schuettelt] ist die Tür, hinter der gerade jemand den Kopf schüttelt.
  void haus(Canvas c, int i, double t, {double schuettelt = 0, double ohr = 0, double an = 0}) {
    final h = p.haeuser[i], d = s.tueren[i], f = h.fenster, offen = d.offen ? auf(d.seit, 0.35, 0.9) : 0.0, k = f.width / 20;
    // Das Licht dahinter flackert ein ganz klein wenig.
    c
      ..save()
      ..clipRect(f)
      ..drawRect(f, Paint()..shader = ui.Gradient.radial(f.center + Offset(0, f.height * 0.1), f.width * 0.8, const [Color(0xFFFFE9B4), Color(0xFFF7BE68), Color(0xFFB9722F)], const [0, 0.55, 1]));
    if (!d.offen || d.seit < 0.4) {
      c
        ..save()
        ..translate(f.center.dx + (d.offen ? d.seit * f.width : 0), f.center.dy)
        ..scale(k);
      maleFensterbild(c, d.tut, t + i * 1.7, kopf: schuettelt * math.sin(t * 13));
      c.restore();
    }
    // Der dünne Vorhang davor.
    for (var x = 0; x < 7; x++) {
      final u = f.left + f.width * (x + 0.5) / 7;
      c.drawRect(Rect.fromLTWH(u, f.top, f.width / 15, f.height), Paint()..color = const Color(0x1AFFFFFF));
    }
    c
      ..drawPath(Path()..moveTo(f.left, f.top)..lineTo(f.left + f.width * 0.26, f.top)..quadraticBezierTo(f.left + f.width * 0.2, f.top + f.height * 0.5, f.left, f.top + f.height * 0.72)..close(), Paint()..color = const Color(0x88A4543E))
      ..drawPath(Path()..moveTo(f.right, f.top)..lineTo(f.right - f.width * 0.26, f.top)..quadraticBezierTo(f.right - f.width * 0.2, f.top + f.height * 0.5, f.right, f.top + f.height * 0.72)..close(), Paint()..color = const Color(0x88A4543E))
      ..drawLine(f.topCenter, f.bottomCenter, _z(const Color(0xCCD8CDB8), 0.3))
      ..restore();
    _tuer(c, h, i, offen);
    if (d.offen) _heraus(c, h, i, t);
    if (an > 0) c.drawRRect(RRect.fromRectAndCorners(h.tuer.inflate(0.9), topLeft: const Radius.circular(1.7), topRight: const Radius.circular(1.7)), _z(_gold.withValues(alpha: an), 0.5));
    if (ohr > 0) _ohr(c, h.tuer.center + Offset(-h.tuer.width * 0.1, -h.tuer.height * 0.08), t, ohr);
  }

  void _tuer(Canvas c, Lockhaus h, int i, double offen) {
    final t = h.tuer, farbe = _tueren[i % _tueren.length], b = t.width * (1 - 0.82 * offen);
    final r = Rect.fromLTWH(t.left, t.top, b, t.height), schraeg = t.height * 0.05 * offen;
    final blatt = Path()..moveTo(r.left, r.top)..lineTo(r.right, r.top + schraeg)..lineTo(r.right, r.bottom + schraeg * 0.6)..lineTo(r.left, r.bottom)..close();
    c
      ..drawPath(blatt, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [ton(farbe, 0.1), ton(farbe, -0.22 - 0.2 * offen)]))
      ..drawPath(blatt, _z(ton(farbe, -0.5), 0.16));
    for (final (y, hh) in const [(0.09, 0.3), (0.5, 0.4)]) {
      c.drawRect(Rect.fromLTWH(r.left + b * 0.18, r.top + r.height * y, b * 0.64, r.height * hh), _z(ton(farbe, -0.4), 0.2));
    }
    c
      ..drawRect(Rect.fromCenter(center: Offset(r.left + b * 0.5, r.top + r.height * 0.45), width: b * 0.44, height: 0.5), Paint()..color = _messing)
      ..drawCircle(Offset(r.left + b * 0.86, r.top + r.height * 0.52), math.min(0.42, b * 0.1), Paint()..color = _messing);
  }

  void _heraus(Canvas c, Lockhaus h, int i, double t) {
    final d = s.tueren[i], alle = mimen[i], e = d.seit, b = _kopf(h);
    for (final (n, m) in alle.indexed) {
      final q = auf(e, 0.55 + 0.3 * n, 1.25 + 0.3 * n);
      if (q <= 0) continue;
      final ziel = Offset(alle.length == 1 ? h.r.center.dx + h.r.width * 0.12 : h.r.left + h.r.width * (n == 0 ? 0.7 : 0.3), h.r.bottom - 1.9);
      final fuss = Offset.lerp(Offset(h.tuer.center.dx, h.tuer.bottom), ziel, q)!, g = b * (0.72 + 0.28 * q), spricht = s.lage == Locklage.oeffnet && s.tuer == i && e < s.bleibt - 0.4;
      final a = ruhe(m, t + i * 2.3 + n)
        ..miene = spricht ? 'staunt' : (e < 6 ? 'schief' : 'froh')
        ..mund = spricht && n == 0 ? 0.35 + 0.35 * math.sin(e * 15).abs() : 0
        ..kopf = 0.05 * math.sin(t * 1.3 + i) + (alle.length > 1 ? (n == 0 ? -0.1 : 0.1) : 0);
      c
        ..save()
        ..clipRect(Rect.fromLTRB(h.r.left, h.r.top, h.r.right, h.r.bottom));
      m.male(c, Offset(fuss.dx - g / 2, fuss.dy - g * 1.2), g, a);
      c.restore();
    }
  }

  /// Ein Ohr an der Tür, dazu kleine Bögen.
  void _ohr(Canvas c, Offset o, double t, double da) {
    c.drawCircle(o, 2.5 * da, Paint()..color = const Color(0xF2F5EDDA));
    final f = _tinte.withValues(alpha: da);
    c
      ..drawPath(Path()..moveTo(o.dx - 0.5, o.dy + 1.3)..cubicTo(o.dx + 0.6, o.dy + 1.6, o.dx + 0.4, o.dy + 0.5, o.dx + 0.9, o.dy - 0.1)..cubicTo(o.dx + 1.5, o.dy - 1.2, o.dx + 0.3, o.dy - 1.9, o.dx - 0.5, o.dy - 1.4)..quadraticBezierTo(o.dx - 1.1, o.dy - 1, o.dx - 1, o.dy - 0.3), _z(f, 0.28))
      ..drawPath(Path()..moveTo(o.dx - 0.4, o.dy - 0.5)..quadraticBezierTo(o.dx + 0.3, o.dy - 1.1, o.dx + 0.4, o.dy - 0.3)..quadraticBezierTo(o.dx + 0.3, o.dy + 0.2, o.dx - 0.1, o.dy + 0.4), _z(f, 0.22));
    for (var i = 0; i < 3; i++) {
      final q = (t * 0.8 + i / 3) % 1;
      c.drawArc(Rect.fromCircle(center: o, radius: 2.8 + 2.2 * q), math.pi * 0.75, math.pi * 0.5, false, _z(_gold.withValues(alpha: (1 - q) * da), 0.3));
    }
  }

  /// Turmuhr und fallender Schnee, ganz zuletzt.
  void himmel(Canvas c, double t) {
    final o = p.uhr, m = s.uhr % 720, st = Stift(c, 2690);
    st.koerper(kreisPfad(o, 2.7), const Color(0xFFF7EBCB), h: 0.3);
    c.drawCircle(o, 2.7, _z(_dunkel, 0.3));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6, r = Offset(math.sin(a), -math.cos(a));
      c.drawLine(o + r * 2.1, o + r * (i % 3 == 0 ? 1.7 : 1.9), _z(_dunkel, 0.18));
    }
    Offset zeigt(double teil, double l) => o + Offset(math.sin(teil * 2 * math.pi), -math.cos(teil * 2 * math.pi)) * l;
    c
      ..drawLine(o, zeigt(m / 720, 1.15), _z(_dunkel, 0.36))
      ..drawLine(o, zeigt((m % 60) / 60, 1.8), _z(_dunkel, 0.24));
    maleText(c, '${s.uhr ~/ 60}:${'${s.uhr % 60}'.padLeft(2, '0')}', o + const Offset(-6.6, 0), 2.7, s.zuSpaet ? const Color(0xFFFF9A6B) : const Color(0xFFF5EDDA), schrift: MSchriftFamilie.titel);
    if (!schnee) return;
    c
      ..save()
      ..clipRect(p.bild);
    for (var i = 0; i < 34; i++) {
      final q = (t * (0.05 + 0.02 * (i % 4)) + i * 0.137) % 1;
      c.drawCircle(Offset(p.bild.left + (i * 0.618 % 1) * p.bild.width + math.sin(t + i) * 0.9, p.bild.top + q * p.bild.height), 0.16 + 0.05 * (i % 4), Paint()..color = const Color(0xCCFFFFFF));
    }
    c.restore();
  }

  // --------------------------------------------------------------- Die Karten

  void karte(Canvas c, int i, double t, {required double glimmt}) {
    final m = s.mittel[i], r = p.karten[i], an = s.hand == i && !m.fertig, st = Stift(c, 2700 + i);
    c
      ..save()
      ..translate(r.center.dx, r.center.dy - (an ? 0.6 : 0))
      ..rotate(const [-0.014, 0.01, -0.008, 0.014, -0.01, 0.012][i % 6])
      ..translate(-r.center.dx, -r.center.dy);
    if (an || glimmt > 0) c.drawRRect(RRect.fromRectAndRadius(r.inflate(0.6), const Radius.circular(0.9)), Paint()..color = _gold.withValues(alpha: an ? 0.95 : glimmt));
    st.papier(Path()..addRect(r), m.fertig ? const Color(0xFFCFC6B2) : _papier, h: 0.4, fasern: 8);
    final f = m.fertig ? const Color(0x99584C40) : _tinte, breit = r.width > r.height * 1.5;
    final o = breit ? Offset(r.left + r.width * 0.21, r.center.dy) : Offset(r.center.dx, r.top + r.height * 0.29), k = breit ? math.min(r.width * 0.36, r.height * 0.8) : math.min(r.width * 0.56, r.height * 0.42);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k / 12);
    if (m.fertig) c.saveLayer(const Rect.fromLTRB(-8, -8, 8, 8), Paint()..color = const Color(0x77FFFFFF));
    _zeichen(c, m, t, an ? 0.5 : 0);
    if (m.fertig) c.restore();
    c.restore();
    final platz = breit ? Rect.fromLTRB(r.left + r.width * 0.4, r.top + 0.5, r.right - 0.7, r.bottom - 0.5) : Rect.fromLTRB(r.left + 0.7, r.top + r.height * 0.49, r.right - 0.7, r.bottom - 0.5);
    maleText(c, m.text, platz.center, _passend(m.text, platz.width, math.min(2.3, platz.height * (breit ? 0.3 : 0.33))), f, breite: platz.width, schrift: MSchriftFamilie.papierHand, zeilen: 4, zeile: 1.02);
    if (m.fertig) c.drawPath(Path()..moveTo(r.center.dx - 1.8, r.center.dy)..lineTo(r.center.dx - 0.5, r.center.dy + 1.5)..lineTo(r.center.dx + 2.2, r.center.dy - 2), _z(const Color(0xFF3E8A5A), 0.7));
    c.restore();
  }

  /// Zwölf breit, die Mitte ist null. [tut] geht von null bis eins, wenn es gerade klingt.
  void _zeichen(Canvas c, Lockmittel m, double t, double tut) {
    switch (m.art) {
      case Lockart.rufen:
        // Zwei Hände am Mund, dazu Striche.
        c.drawPath(Path()..moveTo(-5.4, -1.6)..lineTo(-2.6, -1.8)..lineTo(2.6, -4.6)..lineTo(2.6, 4.6)..lineTo(-2.6, 1.8)..lineTo(-5.4, 1.6)..close(), Paint()..color = const Color(0xFFB5552F));
        c.drawPath(Path()..addOval(const Rect.fromLTRB(1.6, -4.7, 3.6, 4.7)), Paint()..color = const Color(0xFFE9A15F));
        for (final (y, l) in const [(-3.4, 1.8), (0.0, 2.4), (3.4, 1.8)]) {
          c.drawLine(Offset(4.4, y * 0.8), Offset(4.4 + l * (0.7 + 0.5 * tut), y * 1.1), _z(const Color(0xFFB5552F), 0.6));
        }
      case Lockart.klingel:
        _klingel(c, tut, t);
      case Lockart.bellen:
        _dackel(c, tut);
      case Lockart.miau:
        _katze(c, tut, t);
      case Lockart.duft:
        final f = fundstuecke[m.was];
        c
          ..save()
          ..translate(0, 1.4)
          ..scale(f == null ? 1 : math.min(11 / f.breite, 8 / f.hoehe));
        maleFundstueck(c, m.was, 2750);
        c.restore();
        for (final x in const [-2.6, 0.0, 2.6]) {
          final weg = Path()..moveTo(x, -2.6);
          for (var i = 1; i <= 8; i++) {
            weg.lineTo(x + 0.6 * math.sin(i * 0.9 + t * 2.4), -2.6 - i * 0.5);
          }
          c.drawPath(weg, _z(const Color(0x99D9A03C), 0.45));
        }
      case Lockart.spielen:
        _drehorgel(c, tut, t);
    }
  }

  void _klingel(Canvas c, double tut, double t) {
    final st = Stift(c, 2760), w = tut * 0.5 * math.sin(t * 70);
    st.koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-7, 3.2, 7, 5), const Radius.circular(0.9))), const Color(0xFF4A4E58), h: 0.4);
    c
      ..save()
      ..translate(w, 0);
    st
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-1.6, 1.6, 1.6, 3.8), const Radius.circular(0.4))), const Color(0xFF7C8088), h: 0.3)
      ..metall(Path()..moveTo(-4.8, 1.9)..cubicTo(-4.8, -5.6, 4.8, -5.6, 4.8, 1.9)..close(), const Color(0xFFC9CED8), h: 0.6);
    c
      ..drawOval(const Rect.fromLTRB(-4.8, 1.2, 4.8, 2.6), Paint()..color = const Color(0xFF8D94A2))
      ..drawPath(Path()..moveTo(-2.8, -1.4)..quadraticBezierTo(-1.8, -3.2, 0, -3.4), _z(const Color(0xCCFFFFFF), 0.5))
      ..restore()
      ..save()
      ..translate(3.6, 2.6)
      ..rotate(-0.5 + 0.7 * tut)
      ..drawLine(Offset.zero, const Offset(3.6, -1), _z(const Color(0xFF6A6E78), 0.9))
      ..drawCircle(const Offset(3.8, -1), 0.9, Paint()..color = const Color(0xFFB5552F))
      ..restore();
  }

  void _dackel(Canvas c, double tut) {
    const fell = Color(0xFF8A5230), dunkel = Color(0xFF5E3520);
    c
      ..save()
      ..translate(0, -0.6 * tut)
      // Hals und Schal.
      ..drawPath(Path()..moveTo(-4.4, 6)..quadraticBezierTo(-4, 1, -2, 0)..lineTo(1.4, 1)..quadraticBezierTo(2.4, 4, 2.2, 6)..close(), Paint()..color = fell)
      ..drawPath(Path()..moveTo(-4.3, 4.2)..quadraticBezierTo(-1, 5.6, 2.3, 4)..lineTo(2.3, 5.8)..quadraticBezierTo(-1, 7, -4.4, 5.8)..close(), Paint()..color = const Color(0xFF41506E))
      ..save()
      ..translate(-0.6, -1.4)
      ..rotate(-0.16 - 0.3 * tut)
      // Unterkiefer, dann der Kopf mit der langen Nase.
      ..save()
      ..rotate(0.5 * tut)
      ..drawPath(Path()..moveTo(0, 0.6)..lineTo(5.4, 1.3)..quadraticBezierTo(6.4, 2, 5.2, 2.3)..lineTo(0, 2.4)..close(), Paint()..color = dunkel)
      ..restore()
      ..drawPath(Path()..moveTo(-3, 1.6)..cubicTo(-4, -3.4, 0.4, -4, 1.6, -2)..cubicTo(3.6, -1.4, 6, -0.8, 6.6, 0.2)..quadraticBezierTo(6.8, 1.4, 5.4, 1.4)..lineTo(0.4, 1.8)..close(), Paint()..color = fell)
      ..drawCircle(const Offset(6.4, 0.1), 0.75, Paint()..color = const Color(0xFF241814))
      ..drawCircle(const Offset(1.4, -0.9), 0.5, Paint()..color = const Color(0xFF241814))
      ..drawCircle(const Offset(1.55, -1.05), 0.16, Paint()..color = const Color(0xFFFFFFFF))
      ..drawPath(Path()..moveTo(-2, -2.6)..cubicTo(-4.6, -2, -4.4, 3.6, -2.6, 4)..cubicTo(-0.6, 4, -0.2, -0.6, -2, -2.6)..close(), Paint()..color = dunkel)
      ..restore()
      ..restore();
    if (tut > 0.15) {
      for (final a in const [-0.6, -0.2, 0.2]) {
        c.drawLine(Offset(7.2 * math.cos(a), -2 + 7.2 * math.sin(a)), Offset((7.6 + 1.8 * tut) * math.cos(a), -2 + (7.6 + 1.8 * tut) * math.sin(a)), _z(const Color(0xFFB5552F), 0.5));
      }
    }
  }

  void _katze(Canvas c, double tut, double t) {
    const fell = Color(0xFF6E6A72), hell = Color(0xFFD8D2CC);
    final kopf = Path()..moveTo(-4.6, -1)..lineTo(-4.4, -5.6)..lineTo(-1.8, -3.9)..quadraticBezierTo(0, -4.4, 1.8, -3.9)..lineTo(4.4, -5.6)..lineTo(4.6, -1)..quadraticBezierTo(5, 4.4, 0, 4.6)..quadraticBezierTo(-5, 4.4, -4.6, -1)..close();
    c
      ..drawPath(Path()..moveTo(-3.6, 6.4)..quadraticBezierTo(-3, 3.4, 0, 3.4)..quadraticBezierTo(3, 3.4, 3.6, 6.4)..close(), Paint()..color = fell)
      ..drawPath(kopf, Paint()..color = fell)
      ..drawOval(const Rect.fromLTRB(-2.4, 0.6, 2.4, 4.2), Paint()..color = hell);
    for (final x in const [-2.2, 2.2]) {
      c
        ..drawOval(Rect.fromCenter(center: Offset(x, -0.8), width: 1.8, height: 1.7 * (1 - 0.7 * tut)), Paint()..color = const Color(0xFFE6C65A))
        ..drawOval(Rect.fromCenter(center: Offset(x, -0.8), width: 0.5, height: 1.5 * (1 - 0.7 * tut)), Paint()..color = const Color(0xFF241814));
      for (final y in const [1.6, 2.4]) {
        c.drawLine(Offset(x * 0.8, y), Offset(x * 2.7, y - 0.4 + (y - 1.6)), _z(const Color(0xAAFFFFFF), 0.16));
      }
    }
    c
      ..drawPath(Path()..moveTo(-0.6, 1.1)..lineTo(0.6, 1.1)..lineTo(0, 1.8)..close(), Paint()..color = const Color(0xFFC77B78))
      ..drawOval(Rect.fromCenter(center: Offset(0, 2.6 + 0.4 * tut), width: 0.9 + 0.8 * tut, height: 0.25 + 1.6 * tut), Paint()..color = const Color(0xFF6A3038));
  }

  void _drehorgel(Canvas c, double tut, double t) {
    final st = Stift(c, 2770), a = t * 6 * tut;
    st
      ..koerper(eckPfad(const Offset(-0.8, 0.6), 9, 7.4, 0.6), const Color(0xFF8A3F33), h: 0.5)
      ..koerper(Path()..addRect(const Rect.fromLTRB(-5.8, -3.9, 4.2, -2.9)), _messing, h: 0.3);
    for (var i = 0; i < 6; i++) {
      final x = -4.4 + 1.42 * i, h = 2.4 + 1.2 * math.sin(i * 1.1 + 0.4);
      st.metall(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 2.6 - h - 1, 1, h + 1), const Radius.circular(0.3))), const Color(0xFFE2C070), h: 0.2);
    }
    final o = const Offset(3.8, 1), e = o + Offset(math.cos(a), math.sin(a)) * 2.3;
    c
      ..drawLine(o, e, _z(const Color(0xFF6A6E78), 0.6))
      ..drawCircle(e, 0.8, Paint()..color = const Color(0xFF3A2A22))
      ..drawCircle(o, 0.5, Paint()..color = _messing);
  }

  // ------------------------------------------------------- Ganz nah an der Tür

  void _nah(Canvas c) {
    final r = p.unten, st = Stift(c, 2780);
    c.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)));
    maleHolz(st, Path()..addRect(r), const Color(0xFF6A5240), h: 0.2);
    for (var i = 1; i < 6; i++) {
      final x = r.left + r.width * i / 6;
      c
        ..drawLine(Offset(x, r.top), Offset(x, r.bottom), _z(const Color(0x77000000), 0.3))
        ..drawLine(Offset(x + 0.3, r.top), Offset(x + 0.3, r.bottom), _z(const Color(0x22FFFFFF), 0.15));
    }
    // Rechts das Schlüsselloch und der Griff.
    final o = schloss;
    st
      ..metall(eckPfad(o, 5, 9.4, 1.2), _messing, h: 0.5)
      ..metall(kreisPfad(o + const Offset(0, -2.6), 1.7), const Color(0xFFE2BC6E), h: 0.8);
    c
      ..drawCircle(o + const Offset(0, 1.4), 0.8, Paint()..color = const Color(0xFF1E1512))
      ..drawPath(Path()..moveTo(o.dx - 0.4, o.dy + 1.6)..lineTo(o.dx + 0.4, o.dy + 1.6)..lineTo(o.dx + 0.7, o.dy + 3.4)..lineTo(o.dx - 0.7, o.dy + 3.4)..close(), Paint()..color = const Color(0xFF1E1512));
  }

  Offset get schloss => Offset(p.unten.right - p.unten.width * 0.13, p.unten.center.dy);

  /// Die Tür von nahem und das, womit man davor steht. [hand] ist der Finger beim Wedeln.
  void davor(Canvas c, double t, Offset hand) {
    final m = s.nimmt, j = s.tuer;
    if (m == null || j == null) return;
    final r = p.unten, o = p.mitte, k = math.min(r.height * 0.74, r.width * 0.42) / 12, wartet = s.lage != Locklage.davor;
    bild(c, nah, r);
    // Die Farbe der Tür, vor der man steht.
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.8)), Paint()..color = _tueren[j % _tueren.length].withValues(alpha: 0.42));
    // Wer drinnen geht, wirft Licht durchs Schlüsselloch.
    if (wartet) c.drawCircle(schloss + const Offset(0, 1.6), 0.7, Paint()..color = _gold.withValues(alpha: 0.5 + 0.5 * math.sin(t * 9)));
    switch (m.art) {
      case Lockart.rufen:
        _ruf(c, m, o, t);
      case Lockart.duft:
        final da = s.kraft, wo = wartet ? o : Offset(hand.dx.clamp(r.left + 7, r.right - 7), hand.dy.clamp(r.top + 5, r.bottom - 4));
        for (var i = 0; i < 5; i++) {
          final q = (t * 0.5 + i / 5) % 1, weg = Path();
          for (var x = 0.0; x <= 1; x += 0.1) {
            final u = Offset.lerp(wo + const Offset(0, -2), schloss + const Offset(0, 1.6), (q * 0.5 + x * 0.5).clamp(0, 1))! + Offset(0, math.sin(x * 9 + i * 2 + t * 4) * 1.1 * (1 - q));
            x == 0 ? weg.moveTo(u.dx, u.dy) : weg.lineTo(u.dx, u.dy);
          }
          c.drawPath(weg, _z(_gold.withValues(alpha: 0.75 * da * math.sin(q * math.pi)), 0.55));
        }
        c
          ..save()
          ..translate(wo.dx, wo.dy)
          ..scale(k * 0.92);
        _zeichen(c, m, t, 0);
        c.restore();
        _anzeige(c, da);
      case Lockart.spielen:
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(k);
        _zeichen(c, m, t, s.haelt || wartet ? 1 : 0);
        c.restore();
        for (var i = 0; i < 4 && s.kraft > 0; i++) {
          final q = (t * 0.7 + i / 4) % 1, u = Offset.lerp(o, schloss, q)! + Offset(0, -4 * math.sin(q * math.pi) + math.sin(t * 5 + i)), f = _gold.withValues(alpha: math.sin(q * math.pi));
          c
            ..drawOval(Rect.fromCenter(center: u, width: 1.7, height: 1.2), Paint()..color = f)
            ..drawLine(u + const Offset(0.75, 0), u + const Offset(0.75, -3), _z(f, 0.3));
        }
        _anzeige(c, s.kraft);
      default:
        final tut = math.exp(-s.seitTipp * 6), hakt = m.art == Lockart.klingel && wartet;
        c
          ..save()
          ..translate(o.dx, o.dy)
          ..scale(k);
        _zeichen(c, m, t, hakt ? 0.9 : tut);
        c.restore();
        for (var i = 0; i < 3 && s.seitTipp < 1; i++) {
          final q = s.seitTipp * 1.4 - i * 0.12;
          if (q > 0 && q < 1) c.drawArc(Rect.fromCircle(center: o, radius: (6 + 7 * q) * k), -0.6, 1.2, false, _z(_gold.withValues(alpha: 1 - q), 0.5));
        }
        // So oft war es schon.
        for (var i = 0; i < s.zahl; i++) {
          c.drawCircle(Offset(o.dx - (s.zahl - 1) * 1.1 + i * 2.2, r.bottom - 1.6), 0.7, Paint()..color = _gold);
        }
    }
    if (!wartet) {
      // Zurück zur Straße.
      final w = p.weg;
      c
        ..drawCircle(w.center, 2.3, Paint()..color = const Color(0xCC1E1712))
        ..drawPath(Path()..moveTo(w.center.dx + 1.1, w.center.dy)..lineTo(w.center.dx - 1.1, w.center.dy)..moveTo(w.center.dx - 0.2, w.center.dy - 0.95)..lineTo(w.center.dx - 1.15, w.center.dy)..lineTo(w.center.dx - 0.2, w.center.dy + 0.95), _z(_papier, 0.36));
    }
  }

  void _anzeige(Canvas c, double wert) {
    final r = p.unten, b = r.width * 0.42, y = r.bottom - 1.7, x = p.mitte.dx - b / 2;
    c
      ..drawLine(Offset(x, y), Offset(x + b, y), _z(const Color(0x88000000), 1.1))
      ..drawLine(Offset(x, y), Offset(x + b * wert, y), _z(_gold, wert > 0 ? 0.8 : 0));
  }

  /// Die Sprechblase wächst, solange man Luft hat.
  void _ruf(Canvas c, Lockmittel m, Offset o, double t) {
    final r = p.unten, g = 0.42 + 0.58 * s.kraft, wartet = s.lage != Locklage.davor, bebt = (s.haelt || wartet) ? 0.22 * math.sin(t * 46) : 0.0;
    final b = r.width * 0.62 * g, h = r.height * 0.68 * g, u = Offset(r.left + r.width * 0.12 + b / 2 + 2 + bebt, r.center.dy - r.height * 0.06);
    final form = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: u, width: b, height: h), Radius.circular(h * 0.36)));
    final zipfel = Path()..moveTo(u.dx - b * 0.3, u.dy + h * 0.4)..lineTo(u.dx - b * 0.08, u.dy + h * 0.44)..lineTo(u.dx - b * 0.34, u.dy + h * 0.5 + 3.2 * g)..close();
    c
      ..drawPath(form, Paint()..color = _papier)
      ..drawPath(zipfel, Paint()..color = _papier);
    maleText(c, m.text, u, math.min(4.6, r.height * 0.21) * g, _tinte, breite: b - 2.4 * g, schrift: MSchriftFamilie.titel, zeilen: 3, zeile: 1.02);
    for (var i = 0; i < 3 && (s.haelt || wartet); i++) {
      final q = (t * 1.8 + i / 3) % 1;
      c.drawArc(Rect.fromCircle(center: u, radius: b * 0.5 + 1 + 5 * q), -0.5, 1, false, _z(_gold.withValues(alpha: (1 - q) * g), 0.5));
    }
    _anzeige(c, s.kraft);
  }
}
